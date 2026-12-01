#!/usr/bin/env bash
# Run heyclicky straight from the source tree.
set -euo pipefail
cd "$(dirname "$0")"

if [[ ! -x .venv/bin/python ]]; then
  echo "Run ./install.sh to set up the Fedora KDE build." >&2
  exit 1
fi

echo "Starting Clicky… the panel opens in a moment."
echo "Tip: if it is hidden, run './run.sh --show-panel'."
exec env PYTHONPATH="$PWD/src${PYTHONPATH:+:$PYTHONPATH}" .venv/bin/python -m heyclicky "$@"
