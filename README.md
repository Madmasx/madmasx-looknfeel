<div align="center">

![Look & Feel for Omarchy](preview.png)

# Look & Feel (`madmasx.looknfeel`)

**Live Hyprland appearance & display tuner right from the Omarchy bar.**

[![Omarchy 4.5+](https://img.shields.io/badge/Omarchy-4.5%2B%20%2F%20Qt%206.12-a855f7?style=flat-square)](https://omarchy.org)
[![Hyprland](https://img.shields.io/badge/Hyprland-Live%20IPC%20Tuner-6366f1?style=flat-square)](#)
[![License: MIT](https://img.shields.io/badge/License-MIT-00ff66?style=flat-square)](LICENSE)

</div>

---

## Features

- **Quick Presets:** `Minimal`, `Glass`, `Zen`, and `Reset` in one click.
- **Display:**
  - Screen brightness (`5%–100%` via `brightnessctl`).
  - Software dim / Gamma (`40%–100%` via `hyprsunset`, works on external monitors too).
  - Blue light filter / Night Light (`2500K–6500K` + Day / Warm / Night presets via `hyprsunset`).
  - Window animations toggle (`animations:enabled`).
- **Blur:** ON/OFF, radius (`size`), passes, color vibrancy, contrast, brightness, glass grain (`noise`), popup blur, X-Ray, and live `layer_rule` for Omarchy panels.
- **Borders & Gaps:** Border width, menu border width, corner rounding, inner/outer gaps, scrolling column width (`colresize all`), and window shadows.
- **Opacity:** Active/inactive window opacity, **Terminals only** mode (keeps browsers and other apps 100% opaque while making terminals translucent), and `dim_inactive`.
- **Keep on login:** Re-applies your saved visual settings on session start cleanly via `~/.local/state/omarchy/plugins/madmasx.looknfeel/`.
- **Horizontal & Vertical Bar Ready:** Compatible with Omarchy 4.5 / 4.6+ (Qt 6.12).

---

## Dependencies

- **Omarchy 4.5 / 4.6+** (`omarchy-shell` / Quickshell, Qt 6.12)
- **Hyprland** (`hyprctl`)
- Optional (preinstalled on Omarchy): `brightnessctl` (backlight slider) and `hyprsunset` (gamma & night light)

No root privileges or background daemons required.

---

## Installation

### Via Omarchy CLI

```bash
omarchy plugin install https://github.com/Madmasx/madmasx-looknfeel
omarchy bar put madmasx.looknfeel --section right
```

### Manual

```bash
git clone https://github.com/Madmasx/madmasx-looknfeel ~/.config/omarchy/plugins/madmasx.looknfeel
omarchy-shell shell rescanPlugins
omarchy bar put madmasx.looknfeel --section right
```

---

## Usage

- **Click** the bar icon (`󰘮`) to open the Look & Feel panel.
- Switch between **Display**, **Blur**, **Borders**, and **Opacity** tabs, or use **Minimal / Glass / Zen / Reset** presets.
- Enable **Keep on login** to persist your visual tweaks across reboots.

---

## Removal

```bash
omarchy bar remove madmasx.looknfeel
rm -rf ~/.config/omarchy/plugins/madmasx.looknfeel ~/.local/state/omarchy/plugins/madmasx.looknfeel
omarchy-shell shell rescanPlugins
```

---

## License

MIT — see [LICENSE](LICENSE).
