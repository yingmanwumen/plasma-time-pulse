# Time Pulse

English | [中文](README.zh.md)

A KDE Plasma 6 widget that displays progress for the current day, week, month, and year.

![Time Pulse preview](assets/preview.png)

## Requirements

- KDE Plasma 6.0+ (Qt 6, Kirigami 6)

## Installation

### From Release

Download `com.ymwm.timepulse.plasmoid` from [Releases](https://github.com/yingmanwumen/plasma-time-pulse/releases), then install it with `kpackagetool6`:

```bash
kpackagetool6 -t Plasma/Applet -i com.ymwm.timepulse.plasmoid
```

To upgrade an existing installation:

```bash
kpackagetool6 -t Plasma/Applet -u com.ymwm.timepulse.plasmoid
```

Alternatively, right-click the desktop, open **Add or Manage Widgets → Get New... → Install Widget From Local File...**, and select the `.plasmoid` file.

### From Source

```bash
git clone https://github.com/yingmanwumen/plasma-time-pulse.git
kpackagetool6 -t Plasma/Applet -i plasma-time-pulse
```

### Usage

Right-click the desktop, open **Add or Manage Widgets**, search for **Time Pulse**, and drag it onto the desktop or a panel. When placed in a panel, it collapses to today's percentage and expands on click.

To test in a standalone window:

```bash
plasmawindowed com.ymwm.timepulse
```

## Configuration

Right-click the widget and select **Configure Time Pulse**.

| Option | Default | Values |
| --- | --- | --- |
| Language | Auto | Auto (system locale), `zh`, `en`, `ja`, `fr` |
| Time zone | System | System time zone, preset IANA zones, or custom IANA / `UTC±HH:MM` |
| Workday progress | Off | Optional off-work bar shown Mon–Fri during configured work hours (`09:00`–`18:00` default) |
| Holiday effects | On | Automatic seasonal overlays on holiday dates: New Year's Eve (Dec 31 with live countdown), New Year (Jan 1–2), Spring Festival (Lunar Eve–Day 6), Dragon Boat Festival, Halloween (Oct 30–31), Christmas (Dec 24–26) |
| Color theme | Vivid Gradient | Vivid Gradient, System Accent, Monochrome, Catppuccin Mocha, Nord, Tokyo Night, Dracula, Gruvbox Dark, Rosé Pine |
| Details | Remaining only | Progress + Remaining, Progress only, Remaining only, Hidden |
| Header | Off | Show current date and time |
| Week starts | Monday | Monday, Sunday |
| Decimal places | `2` | `0`–`2` |
| Refresh interval | `1s` | `1s`, `5s`, `10s`, `30s`, `1m`, `5m` |
| Bar thickness | `8px` | `4`–`16` |
| Card corner radius | `18px` | `0`–`32` |
| Background opacity | `78%` | `0`–`100` (`0` disables the card background) |

## Implementation Notes

- Uses `PlasmaCore.Types.NoBackground` on the desktop and draws its own antialiased `Rectangle` card to avoid SVG 9-slice corner artifacts on certain third-party Plasma themes.
- Caches calendar boundary timestamps per day, pauses the update `Timer` when `visible` is false, and avoids per-tick animations.
- Holiday overlays are loaded through a QML `Loader` only on matching holiday dates, incurring no scene-graph or animation overhead on regular days.
- Day-of-year calculations use UTC timestamps to prevent off-by-one errors across DST transitions.
- If changes do not appear after upgrading, reload `plasmashell` to clear the QML cache:
  ```bash
  systemctl --user restart plasma-plasmashell.service
  ```

## Uninstall

```bash
kpackagetool6 -t Plasma/Applet -r com.ymwm.timepulse
```

## License

[MIT](LICENSE)
