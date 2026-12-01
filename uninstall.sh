#!/usr/bin/env bash
# Remove the user-level desktop integration (config is kept).
set -euo pipefail

rm -f "$HOME/.local/bin/heyclicky"
data_dir="${XDG_DATA_HOME:-$HOME/.local/share}"
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}"
rm -f "$data_dir/applications/io.github.kriss_spy.HeyClicky.desktop"
rm -f "$data_dir/icons/hicolor/scalable/apps/heyclicky.svg"
rm -f "$config_dir/autostart/io.github.kriss_spy.HeyClicky.desktop"

if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "$data_dir/applications" >/dev/null 2>&1 || true
fi

echo "Removed desktop entry, icon and launcher."
echo "Your config is still at ${XDG_CONFIG_HOME:-$HOME/.config}/heyclicky/config.json"
echo "Remove it manually if you also want to delete API keys and preferences."
