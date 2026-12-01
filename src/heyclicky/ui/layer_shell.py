"""Apply Fedora's LayerShellQt integration to the existing Qt overlay."""

import ctypes
import logging
import sys
from functools import lru_cache
from pathlib import Path

from PyQt6 import sip
from PyQt6.QtCore import QLibraryInfo

log = logging.getLogger(__name__)


@lru_cache(maxsize=1)
def _configure_layer():
    if QLibraryInfo.path(QLibraryInfo.LibraryPath.PluginsPath) != "/usr/lib64/qt6/plugins":
        return None
    helper = Path(sys.prefix) / "lib" / "heyclicky-layer-shell.so"
    try:
        configure = ctypes.CDLL(str(helper)).heyclicky_configure_layer
    except (AttributeError, OSError) as exc:
        log.warning("KDE layer shell unavailable: %s", exc)
        return None
    configure.argtypes = [ctypes.c_void_p, ctypes.c_void_p]
    configure.restype = None
    return configure


def apply_layer_shell(window, screen) -> bool:
    configure = _configure_layer()
    if configure is None:
        return False
    configure(sip.unwrapinstance(window), sip.unwrapinstance(screen))
    return True
