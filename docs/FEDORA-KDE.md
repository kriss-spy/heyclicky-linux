# Set up HeyClicky on Fedora 44 KDE

Use this workflow on Fedora 44 x86_64 with KDE Plasma Wayland. The runtime checks use one monitor at 200% scale. Other environments and mixed-scale monitor layouts need their own validation.

## Install

Install the Fedora dependencies:

```sh
sudo dnf install uv gcc-c++ pkgconf-pkg-config qt6-qtbase-devel qt6-qtwayland \
  layer-shell-qt-devel python3-pyqt6-base python3-gobject pipewire-gstreamer \
  gstreamer1-plugins-base xdg-desktop-portal-kde spectacle pulseaudio-utils \
  ffmpeg-free speech-dispatcher desktop-file-utils
```

Run the user installer:

```sh
./install.sh
heyclicky --doctor
```

The virtual environment uses Fedora's system Python, Qt, and PyGObject. The installer builds a small LayerShellQt bridge and registers `io.github.kriss_spy.HeyClicky.desktop`. Run `./install.sh --autostart` to start it at login. Run `./uninstall.sh` to remove the desktop entries and launcher while keeping settings.

If you have matching LayerShellQt headers in an unpacked Fedora package, set `HEYCLICKY_LAYER_HEADERS` to its `usr/include` directory before installing. The runtime still uses Fedora's installed LayerShellQt library.

## Run a screen question

1. Launch **HeyClicky (Fedora)**.
2. Open **Settings → Models**. Select OpenRouter and enter an [OpenRouter key](https://openrouter.ai/keys).
3. Select the vision model `google/gemma-4-26b-a4b-it:free`.
4. In **Settings → Voice**, select **Local faster-whisper** and **Speech Dispatcher**.
5. In **Settings → Shortcuts & capture**, select `cli` on a single-monitor setup. The backend uses Spectacle on KDE.
6. Hold the shortcut shown in the panel. Ask about a visible control.
7. Release the shortcut. Check the transcript, spoken answer, and pointing ring.

Run `./install.sh --local-stt` to add Whisper. The first request downloads the multilingual `base` model. To download it before launching, run:

```sh
.venv/bin/python -c 'from faster_whisper.utils import download_model; download_model("base")'
```

Local Whisper keeps the recording on the machine. OpenRouter receives the transcript and screenshot. Speech Dispatcher reads the answer locally. To keep credentials in a separate file, place `OPENROUTER_API_KEY=...` in `${XDG_CONFIG_HOME:-$HOME/.config}/heyclicky/.env` and set mode `0600`. The desktop launcher loads this file even without a terminal environment.

Gemini is an alternative for both vision and transcription. Add a key from [Google AI Studio](https://aistudio.google.com/apikey), then select **Gemini** in **Models** and **Gemini audio** in **Voice**. This profile sends audio and captured images to Google. A successful model-list request can still be followed by a billing or quota error when you send a question.

Plasma manages the shortcut after its first assignment. If the portal cannot assign a key, check **System Settings → Keyboard → Shortcuts**. Use the tray or panel's listening button while troubleshooting.

An existing OpenAI-compatible proxy can take the place of the public OpenRouter endpoint. Set `llm.openrouter.base_url` and `llm.openrouter.model` in `config.json`. Use `HEYCLICKY_OPENROUTER_API_KEY` for that server's credential. This variable takes precedence over the general OpenRouter key. Use a model and route that accept image input and stream chat completions.

## Capture backends

- **`cli`** uses KDE Spectacle. This is the confirmed path on the single-monitor machine.
- **`screencast`** opens the Plasma share picker and reads the selected frame through the portal's PipeWire remote. A declined share stops the request.
- **`auto`** prefers ScreenCast when its dependencies are available. Choose `cli` explicitly if the ScreenCast path fails on this setup.

Run `heyclicky --capture-test` to save a local capture. Use a screen without private data for this check.

## Verify a change

Run the same build and unit tests as the Fedora CI job:

```sh
./install.sh --dev --venv-only
QT_QPA_PLATFORM=offscreen .venv/bin/python -m pytest
```

The headless job checks the Python code and builds the native bridge. It cannot exercise a Plasma session. On the target machine, check hold and release, native screenshot content, local playback, click-through and focus, and point placement at the display's current scale. Check both capture permission cancellation and a fresh capture after granting access when using ScreenCast.

## Technical resources

- [Plasma shortcut portal](https://flatpak.github.io/xdg-desktop-portal/docs/doc-org.freedesktop.portal.GlobalShortcuts.html)
- [Portal identity for installed desktop apps](https://flatpak.github.io/xdg-desktop-portal/docs/doc-org.freedesktop.host.portal.Registry.html)
- [ScreenCast and PipeWire remote](https://flatpak.github.io/xdg-desktop-portal/docs/doc-org.freedesktop.portal.ScreenCast.html)
- [Fedora LayerShellQt package](https://packages.fedoraproject.org/pkgs/layer-shell-qt/layer-shell-qt/)
- [Gemini image input](https://ai.google.dev/gemini-api/docs/image-understanding)
- [Whisper base weights](https://huggingface.co/Systran/faster-whisper-base)
- [OpenRouter Gemma 4 vision model](https://openrouter.ai/google/gemma-4-26b-a4b-it:free)
