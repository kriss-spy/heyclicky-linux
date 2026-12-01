#!/usr/bin/env bash
# Install the Fedora 44 KDE Wayland build for the current user.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_ID=io.github.kriss_spy.HeyClicky
VENV="$ROOT/.venv"
DEV=0
LOCAL_STT=0
DESKTOP=1
AUTOSTART=0
LAYER_HEADERS="${HEYCLICKY_LAYER_HEADERS:-/usr/include}"
for arg in "$@"; do
  case "$arg" in
    --dev) DEV=1 ;;
    --local-stt) LOCAL_STT=1 ;;
    --venv-only) DESKTOP=0 ;;
    --autostart) AUTOSTART=1 ;;
    -h|--help)
      echo 'Usage: ./install.sh [--dev] [--local-stt] [--venv-only] [--autostart]'
      exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 2 ;;
  esac
done

. /etc/os-release
if [[ "$ID" != fedora || "$VERSION_ID" != 44 || "$(uname -m)" != x86_64 ]]; then
  echo 'This installer targets Fedora 44 x86_64 with KDE Plasma Wayland.' >&2
  exit 1
fi
if ! command -v uv >/dev/null; then
  echo 'Install uv before running this script. See docs/FEDORA-KDE.md.' >&2
  exit 1
fi
if ! /usr/bin/python3 -c 'import gi; from PyQt6.QtWidgets import QApplication'; then
  echo 'Install Fedora python3-gobject and python3-pyqt6-base. See docs/FEDORA-KDE.md.' >&2
  exit 1
fi
if [[ ! -f "$LAYER_HEADERS/LayerShellQt/Window" ]]; then
  echo 'LayerShellQt headers are missing. Install layer-shell-qt-devel. See docs/FEDORA-KDE.md.' >&2
  exit 1
fi

if [[ ! -f "$VENV/pyvenv.cfg" ]] ||
   ! grep -q '^include-system-site-packages = true$' "$VENV/pyvenv.cfg"; then
  uv venv --python /usr/bin/python3 --system-site-packages --allow-existing "$VENV"
fi
mapfile -t dependencies < <(/usr/bin/python3 - "$ROOT/pyproject.toml" "$DEV" "$LOCAL_STT" <<'PY'
import sys
import tomllib

with open(sys.argv[1], "rb") as source:
    project = tomllib.load(source)["project"]
for dependency in project["dependencies"]:
    if not dependency.startswith("PyQt6"):
        print(dependency)
if sys.argv[2] == "1":
    print(*project["optional-dependencies"]["dev"], sep="\n")
if sys.argv[3] == "1":
    print(*project["optional-dependencies"]["local-stt"], sep="\n")
PY
)
uv pip install --python "$VENV/bin/python" "${dependencies[@]}"
uv pip install --python "$VENV/bin/python" --no-deps --editable "$ROOT"
"$VENV/bin/python" - <<'PY'
from PyQt6.QtCore import QLibraryInfo

if QLibraryInfo.path(QLibraryInfo.LibraryPath.PluginsPath) != "/usr/lib64/qt6/plugins":
    raise SystemExit("Use Fedora's PyQt6. Recreate .venv if it has a PyPI copy of Qt.")
PY
read -r -a qt_flags <<< "$(pkg-config --cflags --libs Qt6Gui)"
"${CXX:-c++}" -std=c++17 -fPIC -shared -Wall -Wextra -I"$LAYER_HEADERS" \
  "$ROOT/packaging/layer-shell.cpp" "${qt_flags[@]}" -l:libLayerShellQtInterface.so.6 \
  -o "$VENV/lib/heyclicky-layer-shell.so"

if (( DESKTOP == 0 )); then
  exit 0
fi

BIN_DIR="$HOME/.local/bin"
APP_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
ICON_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/icons/hicolor/scalable/apps"
AUTOSTART_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/autostart"
mkdir -p "$BIN_DIR" "$APP_DIR" "$ICON_DIR"

EXEC="$BIN_DIR/heyclicky"
ln -sfn "$VENV/bin/heyclicky" "$EXEC"
install -m 644 "$ROOT/packaging/heyclicky.svg" "$ICON_DIR/heyclicky.svg"
sed "s|@EXEC@|$EXEC|g" "$ROOT/packaging/heyclicky.desktop.in" > "$APP_DIR/$APP_ID.desktop"
if command -v desktop-file-validate >/dev/null; then
  desktop-file-validate "$APP_DIR/$APP_ID.desktop"
fi
if (( AUTOSTART )); then
  mkdir -p "$AUTOSTART_DIR"
  sed "s|@EXEC@|$EXEC|g" "$ROOT/packaging/heyclicky-autostart.desktop.in" > "$AUTOSTART_DIR/$APP_ID.desktop"
fi
printf 'Installed. Run %s --doctor or launch HeyClicky from Plasma.\n' "$EXEC"
