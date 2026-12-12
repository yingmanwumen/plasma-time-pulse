# Time Pulse

[English](README.md) | 中文

用于 KDE Plasma 6 的桌面小组件，以进度条显示今天、本周、本月和今年的经过比例与剩余时间。

![Time Pulse 预览](assets/preview.png)

## 环境要求

- KDE Plasma 6.0+（Qt 6、Kirigami 6）

## 安装

### 从 Release 安装

在 [Releases](https://github.com/yingmanwumen/plasma-time-pulse/releases) 下载 `com.ymwm.timepulse.plasmoid`，执行：

```bash
kpackagetool6 -t Plasma/Applet -i com.ymwm.timepulse.plasmoid
```

覆盖升级：

```bash
kpackagetool6 -t Plasma/Applet -u com.ymwm.timepulse.plasmoid
```

也可以在桌面右键进入 **添加或管理部件 → 获取新部件 → 从本地文件安装部件**，选择下载的 `.plasmoid` 文件。

### 从源码安装

```bash
git clone https://github.com/yingmanwumen/plasma-time-pulse.git
kpackagetool6 -t Plasma/Applet -i plasma-time-pulse
```

### 使用

桌面右键打开 **添加或管理部件**，搜索 **Time Pulse** 并拖到桌面或面板。拖入面板时会自动折叠为今日百分比，点击展开完整视图。

独立窗口预览：

```bash
plasmawindowed com.ymwm.timepulse
```

## 配置项

右键小组件打开 **配置 Time Pulse**。

| 选项 | 默认值 | 可选值 |
| --- | --- | --- |
| 语言 | 自动跟随系统 | 自动（按系统 Locale）、中文、English、日本語、Français |
| 时区 | 跟随系统 | 系统时区、常用 IANA 时区预设，或自定义 IANA / `UTC±HH:MM` |
| 下班进度 | 关闭 | 可选开关，开启后仅在周一至周五的设定上下班时间段内显示（默认 `09:00`–`18:00`） |
| 节日特效 | 开启 | 仅在节日期间自动启用：跨年（12/31，含实时倒计时与烟花）、元旦（1/1–1/2）、春节（除夕–初六）、端午节、万圣节（10/30–10/31）、圣诞节（12/24–12/26） |
| 配色主题 | Vivid 霓虹渐变 | Vivid、System 跟随系统主题色、Monochrome 极简黑白、Catppuccin Mocha、Nord、Tokyo Night、Dracula、Gruvbox Dark、Rosé Pine |
| 详情显示 | 仅剩余时间 | 天数进度 + 剩余时间、仅天数进度、仅剩余时间、隐藏 |
| 顶部栏 | 关闭 | 显示当前日期与时间 |
| 每周起始 | 周一 | 周一、周日 |
| 百分比小数位 | `2` | `0`–`2` |
| 刷新间隔 | `1 秒` | 1 秒、5 秒、10 秒、30 秒、1 分钟、5 分钟 |
| 进度条粗细 | `8px` | `4`–`16` |
| 卡片圆角 | `18px` | `0`–`32` |
| 背景不透明度 | `78%` | `0`–`100`（设为 `0` 时隐藏卡片底色） |

## 实现说明

- 桌面模式下使用 `PlasmaCore.Types.NoBackground` 并由 Qt Quick 自行绘制抗锯齿圆角卡片，避免部分第三方 Plasma 主题的 SVG 9-slice 圆角锯齿。
- 按日期缓存起止时间戳，隐藏时自动停止 `Timer`，不启用每秒宽度补间动画。
- 节日特效通过 `Loader` 按需加载，仅在对应节日期间实例化，非节日期间零节点与动画开销。
- 年内天数差基于 UTC 计算，避免夏令时切换产生 1 天偏移。
- 升级后若未生效，重启 `plasmashell` 清除 QML 缓存：
  ```bash
  systemctl --user restart plasma-plasmashell.service
  ```

## 卸载

```bash
kpackagetool6 -t Plasma/Applet -r com.ymwm.timepulse
```

## License

[MIT](LICENSE)
