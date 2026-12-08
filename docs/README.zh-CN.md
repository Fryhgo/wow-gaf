# GAF — Guild And Friends status frame

> **作者**: Fryhgo · **界面版本**: `16001` (WoW Forever) / `120100`, `120105` (Retail) · **CurseForge**: [GAF — Guild And Friends status frame](https://www.curseforge.com/wow/addons/gaf-guild-and-friends-status-frame)  
> [English](../README.md) | [Français](README.fr.md) | [Español](README.es.md) | [Deutsch](README.de.md) | [Português](README.pt.md) | [Italiano](README.it.md) | [Русский](README.ru.md) | [한국어](README.ko.md) | **简体中文** | [繁體中文](README.zh-TW.md)

轻量、独立且支持编辑模式的 **公会与好友** 状态栏，内置 **暴雪默认**、**暗黑风格** 和 **暗黑按钮** 样式，支持 `LibSharedMedia-3.0` 字体与零污染安全点击。

## 功能特性
- **显示模式**：支持 **两者（公会与好友）**、**仅公会** 或 **仅好友**（无公会角色自动居中显示**好友**）。
- **原生编辑模式**：`Ctrl + 右键` 点击状态栏直接打开编辑模式并自动选中 GAF；`Ctrl + 拖动` 可直接移动位置。
- **消息计数**：默认 **两者（红 + 橙）**，支持 **未读（红）** 与 **自上次发言（橙）** 并可自定义颜色；支持 **检测所有可见聊天标签**（含独立浮动窗口）、**已读防刷屏过滤**（默认 `1 分钟`）、**我发言后防刷屏冷却**（`5秒`–`60秒`）及 **久未发言提醒**（`30 分钟` 至 `48+ 小时`）。
- **5 种柔和通知动画与透明度滤镜**：可选 **底部发光**、**内发光**、**虹彩微光**、**边框脉冲** 或 **柔和呼吸**，支持峰值透明度（`10%`–`100%`）与 **淡入淡出平滑度**（`快速` / `平滑` / `超平滑`）。
- **柔和通知音效**：内置 12 种精选 `SoundKit` 提示音（支持 `LibSharedMedia-3.0`），可按频道过滤（`两者` / `仅公会` / `仅好友`）。
- **4 标签原生设置面板**：`/gaf` 提供 4 个 Blizzard 标签页（**常规**、**框体与颜色**、**消息与标签**、**音效**），完整支持 10 种语言。
- **信息丰富的鼠标提示**：显示消息计数以及可选在线公会名单（`无` / `5` / `10` / `20`），支持 **职业颜色**、**玩家等级** 与 **AFK/DND 状态图标**。
- **角色配置与快照**：支持按角色保存配置（`角色名-服务器`）、一键复制配置以及 **保存** / **恢复设置**。

## 命令与快捷键
- `/gaf` 或 **`Ctrl + Shift + 点击`** — 打开设置界面
- `/gaf edit` 或 **`Ctrl + 右键`** — 打开编辑模式
- `/gaf on` / `off`、`blizz`、`test`、`testreset`、`save`、`recall`、`reset`
- **`Shift + 右键`** — 将消息计数清零
- **`Alt + 左/右键`（公会）** — 发送自定义公会问候（可在设置中关闭）

## 配套插件
- `GuildAndFriendsStatusFrame_EllesmereUI` · `GuildAndFriendsStatusFrame_DaylightUI` · `GuildAndFriendsStatusFrame_PrettyTooltip`

## 界面截图

| 暴雪默认 | 暗黑风格 | 暗黑按钮 |
| :---: | :---: | :---: |
| ![暴雪默认](screenshots/blizzard-frame.png) | ![暗黑风格](screenshots/dark-style.png) | ![暗黑按钮](screenshots/dark-button.png) |

| 计数与鼠标提示 | 编辑模式 | 设置面板 (`/gaf`) |
| :---: | :---: | :---: |
| ![计数](screenshots/unread-since-last-sent.png) | ![编辑模式](screenshots/edit-mode.png) | ![设置](screenshots/option-panel-1.png) |
