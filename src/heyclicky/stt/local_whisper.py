"""Optional fully-local transcription via faster-whisper.

This backend is only used when the user explicitly selects it or when no cloud
speech key exists and ``faster-whisper`` is installed. Keeping it optional keeps
the default install small.
"""

from __future__ import annotations

import io
import threading
import wave

import numpy as np

from .base import STTEngine, STTError


def _whisper_samples(wav_bytes: bytes) -> np.ndarray:
    """Decode the recorder's signed 16-bit PCM to Whisper's 16 kHz input."""
    try:
        with wave.open(io.BytesIO(wav_bytes), "rb") as audio:
            if audio.getsampwidth() != 2:
                raise STTError("local transcription requires 16-bit PCM audio")
            rate = audio.getframerate()
            channels = audio.getnchannels()
            pcm = audio.readframes(audio.getnframes())
    except (EOFError, wave.Error) as exc:
        raise STTError(f"invalid audio recording: {exc}") from exc
    samples = np.frombuffer(pcm, dtype="<i2").reshape(-1, channels)
    mono = samples.mean(axis=1, dtype=np.float32) / 32768
    if rate == 16000 or not mono.size:
        return mono
    positions = np.arange(round(mono.size * 16000 / rate)) * (rate / 16000)
    return np.interp(positions, np.arange(mono.size), mono).astype(np.float32)


class LocalWhisperSTT(STTEngine):
    id = "local"
    display_name = "Local Whisper"

    _model_lock = threading.Lock()
    _models: dict[str, object] = {}

    def __init__(self, model_size: str = "base") -> None:
        self.model_size = model_size

    @staticmethod
    def available() -> bool:
        try:
            import faster_whisper  # noqa: F401
        except ImportError:
            return False
        return True

    def health(self) -> tuple[bool, str]:
        if not self.available():
            return False, "faster-whisper is not installed (pip install faster-whisper)"
        return True, f"Local Whisper ready ({self.model_size})"

    def _load_model(self):
        if not self.available():
            raise STTError(
                "Local transcription needs faster-whisper. Install it with "
                "`pip install faster-whisper` or choose Groq/Gemini in Settings."
            )
        with self._model_lock:
            model = self._models.get(self.model_size)
            if model is None:
                from faster_whisper import WhisperModel

                try:
                    model = WhisperModel(self.model_size, device="cpu", compute_type="int8")
                except (OSError, RuntimeError, ValueError) as exc:
                    raise STTError(f"Could not load the local Whisper model: {exc}") from exc
                self._models[self.model_size] = model
            return model

    def transcribe(self, wav_bytes: bytes, keyterms: list[str], language: str | None = None) -> str:
        if len(wav_bytes) <= 44:
            return ""
        samples = _whisper_samples(wav_bytes)
        if not samples.size:
            return ""
        model = self._load_model()
        try:
            segments, _info = model.transcribe(
                samples,
                language=language,
                initial_prompt=", ".join(keyterms[:40]) if keyterms else None,
                vad_filter=True,
                beam_size=5,
            )
            text = " ".join(segment.text.strip() for segment in segments)
        except (RuntimeError, ValueError) as exc:
            raise STTError(f"local transcription failed: {exc}") from exc
        return self.clean(text)
