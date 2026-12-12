# Time Pulse

[中文](README.md) | [English](README.en.md)

一个轻量、原生的 **KDE Plasma 6** 桌面小组件（Plasmoid），用直观的进度条实时展示 **今天、本周、本月、今年** 的时间进度与剩余时间。

<p align="center">
  <img src="assets/preview.png" alt="Time Pulse Preview" width="360">
</p>

## 特性

- **四维度时间进度**：同时展示今天、本周、本月、今年的进度条、精确百分比（等宽数字 `tnum`，数值变化不抖动）和剩余时间。
- **GPU 抗锯齿圆角卡片**：绕开部分第三方 Plasma 主题 SVG 9-slice 的圆角锯齿，支持自定义卡片圆角半径与背景不透明度（设为 `0%` 即纯透明）。
- **极低资源占用**：纯 QML 实现，无额外后台进程；缓存日期边界时间戳、隐藏时自动暂停 `Timer`、无高频冗余动画、无多余 `clip` 断批，刷新间隔可按需调节。
- **多语言自动适配**：支持 **中文 / English / 日本語 / Français**，默认跟随系统 Locale 自动切换，也可在配置中手动指定。
- **桌面与面板双形态**：放在桌面直接显示完整卡片；拖入 Panel 任务栏时自动切换为今日进度紧凑视图，点击展开完整面板。
- **丰富的右键配置**：
  - 语言（自动跟随系统 / 中文 / English / 日本語 / Français）
  - 配色主题（Vivid 霓虹渐变 / System 跟随系统主题色 / Monochrome 极简黑白 / Catppuccin Mocha / Nord / Tokyo Night / Dracula / Gruvbox Dark / Rosé Pine）
  - 详情显示（天数进度 + 剩余时间 / 仅天数进度 / 仅剩余时间 / 隐藏）
  - 顶部日期与时间栏开关
  - 每周起始日（周一 / 周日）
  - 百分比小数位数（`0`–`2`）
  - 刷新间隔（`1 秒` / `5 秒` / `10 秒` / `30 秒` / `1 分钟` / `5 分钟`）
  - 进度条粗细、卡片圆角与背景不透明度

## 环境要求

- KDE Plasma 6.0 及以上（Qt 6 / Kirigami 6）

## 安装方式

### 方式一：通过 GitHub Release 安装（推荐）

1. 前往 [Releases](https://github.com/yingmanwumen/plasma-time-pulse/releases) 下载最新的 `com.ymwm.timepulse.plasmoid`。
2. 任选一种方式安装：
   - **命令行安装**：
     ```bash
     kpackagetool6 -t Plasma/Applet -i com.ymwm.timepulse.plasmoid
     ```
     升级已有版本：
     ```bash
     kpackagetool6 -t Plasma/Applet -u com.ymwm.timepulse.plasmoid
     ```
   - **图形界面安装**：桌面右键 → **添加或管理部件 (Add or Manage Widgets)** → **获取新部件 (Get New...)** → **从本地文件安装部件 (Install Widget From Local File...)** → 选择下载的 `.plasmoid` 文件。

### 方式二：从源码安装

```bash
git clone https://github.com/yingmanwumen/plasma-time-pulse.git
kpackagetool6 -t Plasma/Applet -i plasma-time-pulse
```

### 添加到桌面

安装完成后，在桌面右键 → **添加或管理部件** → 搜索 **Time Pulse** → 拖到桌面即可。

如需独立窗口预览：

```bash
plasmawindowed com.ymwm.timepulse
```

## 卸载

```bash
kpackagetool6 -t Plasma/Applet -r com.ymwm.timepulse
```

## License

[MIT](LICENSE)
