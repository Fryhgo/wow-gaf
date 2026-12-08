# GAF — Guild And Friends status frame

> **作者**: Fryhgo · **介面版本**: `16001` (WoW Forever) / `120100`, `120105` (Retail) · **CurseForge**: [GAF — Guild And Friends status frame](https://www.curseforge.com/wow/addons/gaf-guild-and-friends-status-frame)  
> [English](../README.md) | [Français](README.fr.md) | [Español](README.es.md) | [Deutsch](README.de.md) | [Português](README.pt.md) | [Italiano](README.it.md) | [Русский](README.ru.md) | [한국어](README.ko.md) | [简体中文](README.zh-CN.md) | **繁體中文**

輕量、獨立且支援編輯模式的 **公會與好友** 狀態列，內建 **暴雪預設**、**暗黑風格** 與 **暗黑按鈕** 樣式，支援 `LibSharedMedia-3.0` 字體與零污染安全點擊。

## 功能特色
- **顯示模式**：支援 **兩者（公會與好友）**、**僅公會** 或 **僅好友**（無公會角色自動置中顯示**好友**）。
- **原生編輯模式**：`Ctrl + 右鍵` 點擊狀態列直接開啟編輯模式並自動選取 GAF；`Ctrl + 拖曳` 可直接移動位置。
- **訊息計數**：預設 **兩者（紅 + 橙）**，支援 **未讀（紅）** 與 **自上次發言（橙）** 並可自訂顏色；支援 **偵測所有可見聊天分頁**（含獨立浮動視窗）、**已讀防洗頻過濾**（預設 `1 分鐘`）、**我發言後防洗頻冷卻**（`5秒`–`60秒`）及 **久未發言提醒**（`30 分鐘` 至 `48+ 小時`）。
- **5 種柔和通知動畫與透明度濾鏡**：可選 **底部發光**、**內發光**、**虹彩微光**、**邊框脈衝** 或 **柔和呼吸**，支援峰值透明度（`10%`–`100%`）與 **淡入淡出平滑度**（`快速` / `平滑` / `超平滑`）。
- **柔和通知音效**：內建 12 種精選 `SoundKit` 提示音（支援 `LibSharedMedia-3.0`），可依頻道過濾（`兩者` / `僅公會` / `僅好友`）。
- **4 分頁原生設定面板**：`/gaf` 提供 4 個 Blizzard 分頁（**一般**、**框架與顏色**、**訊息與分頁**、**音效**），完整支援 10 種語言。
- **詳盡的滑鼠提示**：顯示訊息計數以及可選在線公會名單（`無` / `5` / `10` / `20`），支援 **職業顏色**、**玩家等級** 與 **AFK/DND 狀態圖示**。
- **角色設定與快照**：支援依角色儲存設定（`角色名-伺服器`）、一鍵複製設定以及 **儲存** / **召回設定**。

## 指令與快捷鍵
- `/gaf` 或 **`Ctrl + Shift + 點擊`** — 開啟設定介面
- `/gaf edit` 或 **`Ctrl + 右鍵`** — 開啟編輯模式
- `/gaf on` / `off`、`blizz`、`test`、`testreset`、`save`、`recall`、`reset`
- **`Shift + 右鍵`** — 將訊息計數歸零
- **`Alt + 左/右鍵`（公會）** — 發送自訂公會問候（可在設定中停用）

## 配套外掛
- `GuildAndFriendsStatusFrame_EllesmereUI` · `GuildAndFriendsStatusFrame_DaylightUI` · `GuildAndFriendsStatusFrame_PrettyTooltip`

## 介面截圖

| 暴雪預設 | 暗黑風格 | 暗黑按鈕 |
| :---: | :---: | :---: |
| ![暴雪預設](screenshots/blizzard-frame.png) | ![暗黑風格](screenshots/dark-style.png) | ![暗黑按鈕](screenshots/dark-button.png) |

| 計數與滑鼠提示 | 編輯模式 | 設定面板 (`/gaf`) |
| :---: | :---: | :---: |
| ![計數](screenshots/unread-since-last-sent.png) | ![編輯模式](screenshots/edit-mode.png) | ![設定](screenshots/option-panel-1.png) |
