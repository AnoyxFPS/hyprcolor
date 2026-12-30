#!/bin/sh
# Installs hyprcolor for the current user, from a clone (./install.sh) or straight from GitHub:
#   curl -fsSL https://raw.githubusercontent.com/AnoyxFPS/hyprcolor/main/install.sh | bash
# It does not touch your Hyprland config.
set -eu

repo="AnoyxFPS/hyprcolor"
raw="https://raw.githubusercontent.com/$repo/main"

fetch() {  # fetch FILE DEST
	curl -fsSL "$raw/$1" -o "$2" 2>/dev/null && return
	# a private repo is not visible to plain curl, so try the GitHub CLI's login
	if command -v gh >/dev/null 2>&1; then
		gh api -H "Accept: application/vnd.github.raw" "repos/$repo/contents/$1" > "$2" 2>/dev/null && return
	fi
	echo "Could not download $1 from github.com/$repo" >&2
	exit 1
}

# Everything runs from here, called on the last line, so a cut-off download does nothing.
main() {
	bin="$HOME/.local/bin"
	apps="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
	desktop="io.github.hyprcolor.desktop"
	tmp="$(mktemp -d)"
	trap 'rm -rf "$tmp"' EXIT

	case "$0" in
	*install.sh)
		here="$(dirname "$0")"
		cp "$here/hyprcolor" "$here/$desktop" "$tmp/"
		;;
	*)
		echo "Downloading hyprcolor..."
		fetch hyprcolor "$tmp/hyprcolor"
		fetch "$desktop" "$tmp/$desktop"
		;;
	esac

	mkdir -p "$bin" "$apps"
	install -m 755 "$tmp/hyprcolor" "$bin/hyprcolor"
	sed "s|^Exec=.*|Exec=$bin/hyprcolor|" "$tmp/$desktop" > "$apps/$desktop"
	echo "Installed. Open \"Display Color\" from your app launcher, or run: $bin/hyprcolor"

	python3 - 2>/dev/null <<'PY' || echo "Missing requirements: install Python 3 with PyGObject, GTK 4 and libadwaita." >&2
import gi
gi.require_version("Gtk", "4.0")
gi.require_version("Adw", "1")
PY
	echo "To restore your colors at login, add the snippet from https://github.com/$repo#start-at-login"
}

main
