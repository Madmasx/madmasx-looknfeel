# madmasx.looknfeel

Live Hyprland appearance & display tuner plugin for the **Omarchy** shell bar (Quickshell / QML).

## Features

- **Quick Presets:** `Minimal`, `Glass`, `Zen`, and `Reset` in one click.
- **Display:**
  - Screen brightness (`5%–100%` via `brightnessctl`).
  - Software dim / Gamma (`40%–100%` via `hyprsunset`, works on external monitors too).
  - Blue light filter / Night Light (`2500K–6500K` + Day / Warm / Night presets via `hyprsunset`).
  - Window animations toggle (`animations:enabled`).
- **Blur:** ON/OFF, radius (`size`), passes, color vibrancy, contrast, brightness, glass grain (`noise`), popup blur, X-Ray, and automatic `layer_rule` for Omarchy panels.
- **Borders & Gaps:** Border width, corner rounding, inner/outer gaps, scrolling column width (`colresize all`), and window shadows.
- **Opacity:** Active/inactive window opacity (also overrides Omarchy's `transparent-window` tag live) + `dim_inactive`.
- **Keep on login:** Optionally re-applies your saved values on session start without editing `~/.config/hypr/looknfeel.lua`.

## Install

```bash
omarchy plugin add https://github.com/Madmasx/madmasx-looknfeel --enable
```

Or manually:

```bash
cp -r . ~/.config/omarchy/plugins/madmasx.looknfeel
omarchy-shell shell rescanPlugins
omarchy bar put madmasx.looknfeel --section right
omarchy-shell shell reloadPlugins
```
