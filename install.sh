#!/bin/sh
# Installs hyprcolor for the current user. It does not touch your Hyprland config.
set -eu
cd "$(dirname "$0")"
bin="$HOME/.local/bin"
apps="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
mkdir -p "$bin" "$apps"
install -m 755 hyprcolor "$bin/hyprcolor"
sed "s|^Exec=.*|Exec=$bin/hyprcolor|" io.github.hyprcolor.desktop > "$apps/io.github.hyprcolor.desktop"
echo "Installed. To restore your colors at login, add the snippet from README.md to your Hyprland config."
