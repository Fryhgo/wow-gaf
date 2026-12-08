# GAF — Guild And Friends status frame

> **Author**: Fryhgo  
> **Interface**: `16001` (WoW Forever) / `120100`, `120105` (Retail)  
> **CurseForge**: [GAF — Guild And Friends status frame](https://www.curseforge.com/wow/addons/gaf-guild-and-friends-status-frame)  
> **Languages**: **English** | [Français](docs/README.fr.md) | [Español](docs/README.es.md) | [Deutsch](docs/README.de.md) | [Português](docs/README.pt.md) | [Italiano](docs/README.it.md) | [Русский](docs/README.ru.md) | [한국어](docs/README.ko.md) | [简体中文](docs/README.zh-CN.md) | [繁體中文](docs/README.zh-TW.md)

A lightweight, standalone, Edit Mode-movable **Guild & Friends** status bar with **Blizzard Default**, **Dark Style**, and **Dark Button** themes, full `LibSharedMedia-3.0` font customization, and zero-taint click handling.

## Features
- **Native Edit Mode**: Drag, snap, and resize live inside Blizzard Edit Mode (`Esc -> Edit Mode -> Guild & Friends`); **`Ctrl + Right-Click`** on the bar opens Edit Mode with GAF auto-selected.
- **Three Built-In Styles**:
  - **Blizzard Default** *(Default)*: Classic Blizzard tooltip/dialog chrome + 1-click **Blizzard Preset**.
  - **Dark Style**: Crisp solid dark background with pixel-snapped `0`–`3` px border, optional rounded corners (`Auto-Scale` or `1`–`16` px), and optional **Inner Glow** vignette.
  - **Dark Button**: Sleek bevelled dark-button surface with subtle sheen and inner highlight/shadow.
- **Centered Columns, Outer/Inner Glow & Divider**: Centered Guild/Friends labels with a toggleable `1px` vertical column divider, outer **Glow Border**, and optional **Inner Glow** edge vignette.
- **Blizzard Default & Dark Styles**: Classic **Blizzard Default** out of the box, plus **Dark Style** and **Dark Button** with independent presets, square (`0 px`) or `<= 3 px` auto-scaled rounded corners, outer glow, and optional 4-edge **Inner Glow**.
- **Typography**: Any font from `LibSharedMedia-3.0` (`SharedMedia`, `EllesmereUI`, `ElvUI`, `Details`, `DFLUI`), configurable size (`8`–`24` px), outline/border, drop shadow, and custom colors.
- **Display Mode & Zero-Taint Clicks**: Choose **Both (Guild & Friends)**, **Guild Only**, or **Friends Only** (`SecureActionButtonTemplate`). In **Both** mode, unguilded characters automatically show **Friends** centered across the full bar.
- **Guild & Whisper Message Counters**:
  - **Both (Red + Orange) *(Default)***, **Unread (Red)**, or **Since My Last Msg (Orange)** with customizable badge colors.
  - **Seen Filter**: Anti-spam deduplication (`Off`, `1`, `5`, `15`, `30`, `45`, `60` min — default `1 min`) so repeat messages from someone already seen within X minutes don't inflate the count.
  - **Long-Absence Special Warning**: Configurable `30 min` / `1h` / `2h` / `4+` / `8+` / `12+` / `24+` / `48+` hours alert (default `4+ hours`, persisted across sessions) — highlights in cyan (`*`) and prints a localized full-word duration alert (`1 day`, `4 hours`, `35 minutes`).
  - **Bottom Message Glow**: Smoothly flashing bottom highlight (customizable RGBA, or synced to **EllesmereUI** / **DaylightUI** accent colors) on Guild or Friends whenever message counts are `> 0`.
  - **Shift + Right-Click** on the frame resets message counters to `0`; **Ctrl + Shift + Click** opens GAF Options.
- **Save & Recall Settings**: Save a snapshot of your configuration to `SavedVariables\GuildAndFriendsStatusFrame.lua` and recall it anytime in-game or via `/gaf save` / `/gaf recall`.
- **Smart Transparency & Fade Effects**: Independent **Idle Alpha**, **Hover Alpha**, and **Alert Alpha** (`0%`–`100%`) sliders—keep the bar hidden (`0%`) or dimmed until you hover over it or an update/message alert occurs.
- **Ultra-Compact Mode (`G` / `F`) & Auto-Size**: **Auto-Size (Font)** (enabled by default) measures your actual rendered text width/height + 1 extra badge character in any language or font size; toggle **Compact (`G / F`)** for single-letter labels or switch off Auto-Size to manually resize down to `60 px`.
- **Multi-Language Support**: Full localization for `enUS`/`enGB`, `frFR`, `esES`/`esMX`, `deDE`, `ptBR`/`ptPT`, `itIT`, `ruRU`, `koKR`, `zhCN`, and `zhTW`.
- **Event-Driven & Rich Tooltips**: Updates on roster/friend events without background polling; hover for online & message count breakdown plus an optional **Online Guild Roster** (`None` / `5` / `10` / `20`) with toggleable **Class Colors**, **Player Level**, and **AFK / DND status icons**.

## Usage
- `/gaf` — Open AddOn Settings (`Esc -> Options -> AddOns -> GAF — Guild And Friends status frame`)
- `/gaf on` / `off` (`show` / `hide`) — Toggle visibility
- `/gaf edit` — Open Blizzard Edit Mode
- `/gaf blizz` — Apply Blizzard Default preset
- `/gaf test` / `testreset` — Preview message badges or reset test & message counts
- `/gaf save` / `recall` — Save or recall settings snapshot (`SavedVariables`)
- `/gaf reset` — Reset position and visual settings to defaults
- **Ctrl + Left-Drag** — Move frame directly (when unlocked)
- **Ctrl + Right-Click** — Open Blizzard Edit Mode
- **Ctrl + Shift + Click** — Open GAF Options panel
- **Shift + Right-Click** — Reset message counters to `0`
- **Alt + Left-Click (Guild)** — Send localized *"Hello!"* to Guild chat
- **Alt + Right-Click (Guild)** — Send localized *"Bon jeu ++"* / *"Have a good game ++"* to Guild chat

## Screenshots

| Blizzard Default | Dark Style | Dark Button |
| :---: | :---: | :---: |
| ![Blizzard Default](docs/screenshots/blizzard-frame.png) | ![Dark Style](docs/screenshots/dark-style.png) | ![Dark Button](docs/screenshots/dark-button.png) |

| Custom Font & Colors | Inner & Outer Glow | Unread & Since-Sent Badges |
| :---: | :---: | :---: |
| ![Custom Font](docs/screenshots/Custom-Font.png) | ![Custom Glows](docs/screenshots/custom-inner-outer-glows-colors1.png) | ![Counters & Tooltip](docs/screenshots/unread-since-last-sent.png) |

| EllesmereUI Plugin | DaylightUI Plugin | PrettyTooltip Plugin |
| :---: | :---: | :---: |
| ![EllesmereUI](docs/screenshots/ellesmereui-default-plugin-handler.png) | ![DaylightUI](docs/screenshots/daylightui-default-plugin-handler.png) | ![PrettyTooltip](docs/screenshots/PrettyTooltip-style.png) |

| Compact Edit Mode (`Ctrl + Right-Click`) | Options Panel (`/gaf`) |
| :---: | :---: |
| ![Edit Mode](docs/screenshots/edit-mode.png) | ![Options Panel](docs/screenshots/option-panel-1.png) |

## Companion Plugins (Included in `Plugins/`)
All 3 companion plugins are bundled in the release package (`Plugins/` &rarr; extracted to `Interface\AddOns\GuildAndFriendsStatusFrame_*`) and only activate when the matching UI or tooltip addon is loaded:
- **[`GuildAndFriendsStatusFrame_EllesmereUI`](Plugins/GuildAndFriendsStatusFrame_EllesmereUI/Plugin.lua)** — Live `EllesmereUI.RegisterSkin` integration (panel color, accent border, UI font, and message glow sync).
- **[`GuildAndFriendsStatusFrame_DaylightUI`](Plugins/GuildAndFriendsStatusFrame_DaylightUI/Plugin.lua)** — Live `DaylightUI.API` integration (`API.Skin`, `API.Accent`, Palette & message glow sync).
- **[`GuildAndFriendsStatusFrame_PrettyTooltip`](Plugins/GuildAndFriendsStatusFrame_PrettyTooltip/Plugin.lua)** — PrettyTooltip integration (`PrettyTooltipDB` alpha/scale, dark warm-parchment tooltip & bar style).

## Using Alongside DFLUI
If you use `DFLUI`, open `/dfl` &rarr; **Top bar** &rarr; uncheck **"Guild and friends under the map"** to avoid duplicate bars.

## Credits
- **Original Idea & Inspiration**: **DaForgeLayer**, author of [**DFL UI**](https://www.curseforge.com/wow/addons/dfl-hunter) (`DFLHunterMinimapSocial` widget & zero-taint secure click pattern).
- **Libraries**: `LibEditMode` (p3lim), `LibSharedMedia-3.0` (Elkano), `LibDBIcon-1.0`, `LibDataBroker-1.1`, `LibStub`, `CallbackHandler-1.0`.
