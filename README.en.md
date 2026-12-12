# Time Pulse

[中文](README.md) | [English](README.en.md)

A lightweight, native **KDE Plasma 6** desktop widget (Plasmoid) that displays **Today, This Week, This Month, and This Year** progress with clean gradient progress bars and remaining time.

<p align="center">
  <img src="assets/preview.png" alt="Time Pulse Preview" width="360">
</p>

## Features

- **Four Time Horizons**: Tracks today, this week, this month, and this year with tabular numerals (`tnum`, zero digit jitter) and remaining time.
- **Crisp GPU-Antialiased Card**: Renders a clean rounded card directly in Qt Quick to avoid jagged SVG 9-slice corners on third-party Plasma themes, with configurable corner radius and background opacity (`0%` for fully transparent).
- **Minimal Resource Footprint**: Pure QML with no background daemon; caches calendar boundary timestamps, pauses the `Timer` when hidden, avoids sub-pixel animation wakeups and unnecessary `clip` batch breaks, and supports configurable refresh intervals.
- **Built-in i18n**: Supports **Chinese, English, Japanese, and French**, automatically matching your system locale by default or selectable manually in settings.
- **Desktop & Panel Support**: Shows the full card on the desktop and switches to a compact today-progress pill when placed in a Plasma panel (click to expand).
- **Configurable via Right-Click → Configure**:
  - Language (Auto / 中文 / English / 日本語 / Français)
  - Color themes (Vivid Gradient / System Accent / Monochrome / Catppuccin Mocha / Nord / Tokyo Night / Dracula / Gruvbox Dark / Rosé Pine)
  - Details display (Progress + Remaining / Progress only / Remaining only / Hidden)
  - Optional date & clock header
  - Week start day (Monday / Sunday)
  - Decimal places (`0`–`2`)
  - Refresh interval (`1s` / `5s` / `10s` / `30s` / `1m` / `5m`)
  - Bar thickness, card corner radius, and background opacity

## Requirements

- KDE Plasma 6.0+ (Qt 6 / Kirigami 6)

## Installation

### Option 1: Install from GitHub Release (Recommended)

1. Download the latest `com.ymwm.timepulse.plasmoid` from [Releases](https://github.com/yingmanwumen/plasma-time-pulse/releases).
2. Install via CLI or GUI:
   - **CLI**:
     ```bash
     kpackagetool6 -t Plasma/Applet -i com.ymwm.timepulse.plasmoid
     ```
     To upgrade an existing installation:
     ```bash
     kpackagetool6 -t Plasma/Applet -u com.ymwm.timepulse.plasmoid
     ```
   - **GUI**: Right-click Desktop → **Add or Manage Widgets** → **Get New...** → **Install Widget From Local File...** → select the downloaded `.plasmoid` file.

### Option 2: Install from Source

```bash
git clone https://github.com/yingmanwumen/plasma-time-pulse.git
kpackagetool6 -t Plasma/Applet -i plasma-time-pulse
```

### Add to Desktop

Right-click the desktop → **Add or Manage Widgets** → search for **Time Pulse** → drag it onto your desktop.

For a standalone preview window:

```bash
plasmawindowed com.ymwm.timepulse
```

## Uninstall

```bash
kpackagetool6 -t Plasma/Applet -r com.ymwm.timepulse
```

## License

[MIT](LICENSE)
