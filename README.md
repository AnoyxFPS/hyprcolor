# hyprcolor

Display color controls for Hyprland, in the style of AMD's Adrenalin software:
brightness, contrast, hue, saturation and color temperature, per monitor.

## Requirements

- Hyprland (written for and tested on 0.57.2 with a Lua config, on an AMD GPU)
- Python 3 with PyGObject, GTK 4 and libadwaita

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/AnoyxFPS/hyprcolor/main/install.sh | bash
```

This copies the app to `~/.local/bin` and adds a "Display Color" menu entry. Run it again to
update, then run `hyprcolor quit` and open the app so the new version takes over.

While this repo is private, that link only gives a 404. With access to the repo and the
GitHub CLI logged in, use this instead:

```sh
gh api -H "Accept: application/vnd.github.raw" repos/AnoyxFPS/hyprcolor/contents/install.sh | bash
```

From a clone, run `./install.sh`.

### Start at login

To restore your colors at login and float the window, add this to `hyprland.lua`:

```lua
hl.on("hyprland.start", function()
	hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/hyprcolor daemon")
end)
hl.window_rule({
	name = "hyprcolor-float",
	match = { class = "^io.github.hyprcolor$" },

	float = true,
	center = true,
})
```

## Command line

```sh
hyprcolor                      # open the window
hyprcolor set saturation 130   # change one setting
hyprcolor add brightness -5    # move one setting up or down
hyprcolor toggle               # all corrections on/off
hyprcolor reset                # back to the defaults
hyprcolor status               # current settings as JSON
hyprcolor quit                 # stop the daemon, colors return to normal
```

`set`, `add` and `reset` take `-m MONITOR` (for example `-m DP-1`) to change only one monitor.

| Setting     | Range         | Default |
|-------------|---------------|---------|
| brightness  | -100 to 100   | 0       |
| contrast    | 0 to 200      | 100     |
| hue         | -30 to 30     | 0       |
| saturation  | 0 to 200      | 100     |
| temperature | 4000 to 10000 | 6500    |

## How it works

A small daemon keeps the settings applied, and the window and command line talk to it.

- **Brightness, contrast, temperature** go into the GPU's gamma table through
  `wlr-gamma-control`.
- **Hue and saturation** mix the color channels, which a gamma table cannot do, and
  Hyprland's color matrix protocol refuses the negative values they need. They run as a
  Hyprland screen shader, loaded only while one of them is changed. It costs a little GPU
  time and may stop direct scanout or tearing in fullscreen games.

Screenshots and recordings keep the original colors. Only one program can control the
gamma table at a time, so tools like wlsunset or gammastep conflict with it.

Settings are saved in `~/.config/hyprcolor/settings.json`.
