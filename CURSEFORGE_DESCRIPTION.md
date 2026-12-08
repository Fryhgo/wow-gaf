# GAF — Guild And Friends status frame

**A sleek, customizable bar that keeps your Guild, Friends, and unread messages one glance away—without cluttering your screen.**

---

## 🌟 Why Use GAF?

Never miss a message from your guild and friends again!

Whether you're raiding, running dungeons, or leveling an alt, keeping track of your guild and friends shouldn't mean opening menus or missing messages because you're on the wrong chat tab.

* **See Who's Online at a Glance**: Shows your online Guild members and total Friends (Character + Battle.net) in one clean, compact bar—or switch **Display Mode** to **Guild Only** or **Friends Only** (and automatically switches to **Friends-only** on unguilded characters).
* **Never Miss Important Messages**: Even when your Guild or Whisper chat tab is hidden, GAF shows a clear badge (**`!`** → `2`, `3`...) and a gentle pulsing glow along the bottom of the bar so you know someone is talking.
* **Spot Returning Friends & Guildmates**: If someone who hasn't spoken in 30 min to 48+ hours finally says something, GAF highlights it with a special cyan alert (`*`) so you don't miss them.
* **No Spam Inflation**: If one person sends 10 lines in a row within 1 minute (configurable `1`–`60` min), GAF's **Seen Filter** counts them once instead of blowing up your badge.
* **Greet Your Guild in One Click**: Hold `Alt` and click the Guild side to instantly say *"Hello!"* or *"Have a good game ++"* in your language—or write your own custom phrases (can be toggled on/off in Options).
* **Matches Your UI Effortlessly**: Starts with Blizzard's classic style out of the box (plus **Dark Style** and **Dark Button**), square or subtle rounded corners (`<= 3 px`), custom colors, your favorite fonts, **smart fade transparency** (hide or dim the bar until you hover or an alert arrives), and **included native companion plugins** for **EllesmereUI**, **DaylightUI**, and **PrettyTooltip**.
* **Safe & Lag-Free**: Never blocks your Guild or Friends buttons in combat, and never slows down your game with background scanning.

---

## 📖 How to Use GAF

### 1. First-Time Setup (30 Seconds)
1. Install and enable **GAF** in your AddOns menu.
2. **Move & Resize**:
   * **`Ctrl + Right-Click`** on the bar to open **Edit Mode** with GAF **automatically selected** so you can drag it and adjust its look right away (standard `Esc` → **Edit Mode** leaves other frames untouched until you click GAF).
   * **Or** hold `Ctrl + Left-Drag` anywhere on the bar to move it directly.
3. **Open Full Settings**: Type **`/gaf`** in chat, press **`Ctrl + Shift + Click`** on the bar, or click the Minimap / AddOn Compartment icon to open the **4-tab Options panel** (**General**, **Frame & Colors**, **Messages & Tabs**, **Sound**).

### 2. Mouse & Keyboard Shortcuts

| Action | What It Does |
| :--- | :--- |
| **Left-Click (Guild)** | Opens the Guild window and clears the Guild message counter. |
| **Left-Click (Friends)** | Opens the Friends list and clears the Friends message counter. |
| **Alt + Left-Click (Guild)** | Sends *"Hello!"* (or your custom message) to Guild chat. |
| **Alt + Right-Click (Guild)** | Sends *"Have a good game ++"* / *"Bon jeu ++"* (or your custom message) to Guild chat. |
| **Shift + Right-Click** | Manually resets the message counters back to `0`. |
| **Ctrl + Left-Drag** | Moves the bar directly (when position isn't locked). |
| **Ctrl + Right-Click** | Opens Blizzard **Edit Mode**. |
| **Ctrl + Shift + Click** | Opens the full **GAF Options** panel. |
| **Hover Mouse** | Shows Guild online/total, optional online guildmate roster (`None` / `5` / `10` / `20` with optional class colors & level), Character vs. Battle.net Friends, current message count, and shortcut hints. |

### 3. Understanding Message Counters & Alerts
* **Both (Red + Orange) *(Default)***: Shows **both** unread messages while the tab is hidden (Red) and all guildmate messages since you last spoke (Orange) at the same time—each with customizable colors.
* **Unread Mode (Red)**: Counts messages that arrive while your Guild or Whisper chat tab is not selected.
* **Since My Last Msg Mode (Orange)**: Counts how many guildmate messages have been sent since *you* last spoke in Guild chat—great for busy guilds.
* **Automatic Reset**: Counters automatically clear to `0` as soon as you switch to that chat tab, focus `/g` or `/o` to type, send a message in Guild chat, or open the Guild/Friends window.
* **Seen Filter** *(default: 1 min)*: Ignores repeat messages from someone who already spoke within the last `1` / `5` / `15` / `30` / `45` / `60` minutes (or turn `Off` to count every message).
* **Special Warning** *(default: 4+ hours)*: Alerts you in chat and highlights the bar in cyan (`*`) when someone speaks after being silent for `30 min`, `1h`, `2h`, `4+`, `8+`, `12+`, `24+` or `48+` hours.
* **Bottom & Discreet Notification Animations**: Choose **Bottom Glow**, **Inner Glow**, **Iridescent Shimmer**, **Border Pulse**, or **Soft Breath** with a **Notification Opacity** cap, **Fade Smooth Filter** (`Fast` / `Smooth` / `Ultra-Smooth`), and automatic **EllesmereUI** / **DaylightUI** accent sync.
* **Subtle Sound Alerts & Visible Chat Tab Awareness**: Plays a gentle SMS-style in-game chime (12 built-in sounds + `LibSharedMedia-3.0` support) when counters increase, respects **all visible & undocked floating chat windows**, and includes a **No-Spam After My Msg** (`5s`–`60s`) cooldown after you message your guild or a specific friend.

### 4. Customizing, Saving & Alts
* **Your Own Greetings**: In `/gaf`, leave the custom greeting boxes blank to use automatic translations, or type your own **Alt+Left** and **Alt+Right** guild messages.
* **10 Languages Built In**: Automatically adapts to English, French, Spanish, German, Portuguese, Italian, Russian, Korean, Simplified Chinese, and Traditional Chinese.
* **Per-Character Profiles**: Each character keeps its own look and position by default—or use **Copy Profile From** in `/gaf` to copy another character's setup in one click.
* **Save & Recall**: Click **Save Settings** to lock in a backup snapshot, and **Recall Settings** anytime if you want to revert experiments.
* **Transparency & Fade Effects**: Set **Idle Alpha** (`0%`–`100%`), **Hover Alpha**, and **Alert Alpha** independently—for example, set Idle to `0%` so the bar stays invisible until you hover over it or a roster/message alert fades it in smoothly.
* **Ultra-Compact Mode (`G` / `F`) & Auto-Size**: **Auto-Size (Font)** is on by default so the bar automatically fits your font, size, and language cleanly; enable **Compact (`G / F`)** for single-letter labels or disable Auto-Size to manually resize down to `60 px`.
* **Test Buttons**: Use **Test Messages** and **Reset Test & Count** in `/gaf` to preview badges, glows, and greetings anytime.

### 5. Slash Commands
* `/gaf` — Open Settings
* `/gaf edit` — Open Blizzard Edit Mode
* `/gaf on` / `/gaf off` (`show` / `hide`) — Show or hide the bar
* `/gaf blizz` — Apply the classic Blizzard preset
* `/gaf test` / `/gaf testreset` — Preview badges & greetings or reset counters
* `/gaf save` / `/gaf recall` — Save or recall your settings snapshot
* `/gaf reset` — Reset to default settings

### 6. Included Native Companion Plugins & DFL UI Note
Three **native companion plugins** are **bundled directly in the GAF download** (no separate download required—just enable the ones you want in your AddOns menu):
* **GAF — EllesmereUI** *(Native Plugin)*: Automatically syncs with your `/eui` theme, panel colors, accent border, and font (when selected or on default style).
* **GAF — DaylightUI** *(Native Plugin)*: Automatically syncs with your active Daylight UI Palette, opacity, and accent color.
* **GAF — PrettyTooltip** *(Native Plugin)*: Automatically skins GAF's tooltip with PrettyTooltip's dark warm-parchment style (`backdropAlpha`, `tooltipScale`, and header band) without touching Blizzard's global tooltip, plus adds an optional **PrettyTooltip** bar style.
* **Using DFL UI?** Open `/dfl` → **Top bar** → uncheck **"Guild and friends under the map"** so you don't see two bars.

---

## 📸 Screenshots

| Blizzard Default | Dark Style | Dark Button |
| :---: | :---: | :---: |
| ![Blizzard Default](https://raw.githubusercontent.com/Fryhgo/wow-gaf/main/docs/screenshots/blizzard-frame.png) | ![Dark Style](https://raw.githubusercontent.com/Fryhgo/wow-gaf/main/docs/screenshots/dark-style.png) | ![Dark Button](https://raw.githubusercontent.com/Fryhgo/wow-gaf/main/docs/screenshots/dark-button.png) |

| Custom Font | Inner & Outer Glow | Counters & Tooltip |
| :---: | :---: | :---: |
| ![Custom Font](https://raw.githubusercontent.com/Fryhgo/wow-gaf/main/docs/screenshots/Custom-Font.png) | ![Custom Glows](https://raw.githubusercontent.com/Fryhgo/wow-gaf/main/docs/screenshots/custom-inner-outer-glows-colors1.png) | ![Counters & Tooltip](https://raw.githubusercontent.com/Fryhgo/wow-gaf/main/docs/screenshots/unread-since-last-sent.png) |

| EllesmereUI Plugin | DaylightUI Plugin | PrettyTooltip Plugin |
| :---: | :---: | :---: |
| ![EllesmereUI](https://raw.githubusercontent.com/Fryhgo/wow-gaf/main/docs/screenshots/ellesmereui-default-plugin-handler.png) | ![DaylightUI](https://raw.githubusercontent.com/Fryhgo/wow-gaf/main/docs/screenshots/daylightui-default-plugin-handler.png) | ![PrettyTooltip](https://raw.githubusercontent.com/Fryhgo/wow-gaf/main/docs/screenshots/PrettyTooltip-style.png) |

| Compact Edit Mode | Full Options Panel (`/gaf`) |
| :---: | :---: |
| ![Edit Mode](https://raw.githubusercontent.com/Fryhgo/wow-gaf/main/docs/screenshots/edit-mode.png) | ![Options Panel](https://raw.githubusercontent.com/Fryhgo/wow-gaf/main/docs/screenshots/option-panel-1.png) |

---

## 🛠️ Technical Details (For Power Users & UI Builders)

* **Author**: **Fryhgo**
* **Supported Clients**: World of Warcraft Forever (`## Interface: 16001`) & Retail (`120100`, `120105`).
* **Zero-Taint Click Path**: Left and right halves use `SecureActionButtonTemplate` (`useOnKeyDown = false`, `type1 = "click"`) targeting `_G.GuildMicroButton` and `_G.QuickJoinToastButton` (with fallbacks to `FriendsMicroButton` / `SocialsMicroButton`), avoiding `ADDON_ACTION_FORBIDDEN` taint from insecure `ToggleGuildFrame()` calls. Modifier clicks (`ctrl-type1`, `ctrl-shift-type1/2`, `alt-type1/2`, `shift-type2`) are masked to `"none"` and handled safely in `HookScript("OnClick", ...)`.
* **Event-Driven Architecture**: Zero polling tickers. Updates strictly on `GUILD_ROSTER_UPDATE`, `FRIENDLIST_UPDATE`, `BN_FRIEND_INFO_CHANGED`, `BN_FRIEND_ACCOUNT_ONLINE/OFFLINE`, `CHAT_MSG_GUILD`, `CHAT_MSG_OFFICER`, `CHAT_MSG_WHISPER`, and `CHAT_MSG_BN_WHISPER`, with `issecretvalue` checks and `InCombatLockdown()` deferral (`PLAYER_REGEN_ENABLED`).
* **Pixel-Perfect Rendering & Animations**:
  * Built-in styles: **Blizzard Default** (default), **Dark Style** (`#0F0F13` @ `85%` bg, `#030303` @ `95%` border, outer dark glow), and **Dark Button** (bevelled surface + inner vignette), with **Square (`0 px`)** corners by default and `Auto-Scale` rounded corners capped at `<= 3 px`.
  * `WHITE8X8` textures with `SetSnapToPixelGrid(false)`, `SetTexelSnappingBias(0)`, `PixelUtil.GetNearestPixelSize`, `64x64` anti-aliased corner textures (`corner_fill.tga`, `corner_border.tga`), and 4-edge gradient **Inner Glow**.
  * 5 discreet notification animations (**Bottom Glow**, **Inner Glow**, **Iridescent Shimmer**, **Border Pulse**, **Soft Breath**) use native `AnimationGroup` (`BOUNCE`, `IN_OUT`, `Fade Smooth Filter`) + `SetGradient("VERTICAL" / "HORIZONTAL", ...)` with configurable `msgGlowOpacity`.
  * `/gaf` Options uses native Blizzard folder tabs (`UI-OptionsFrame-ActiveTab` / `UI-OptionsFrame-InActiveTab`) inside a bordered `BackdropTemplate` container with `UIPanelScrollFrameTemplate` across 4 sub-tabs (**General**, **Frame & Colors**, **Messages & Tabs**, **Sound**).
* **Full Multi-Part Name & SavedVariables Handling**:
  * Profiles and snapshots in `GAFStatusDB` are keyed by complete `Name-Realm` (`UnitFullName("player")` / `GetNormalizedRealmName()`), and `isSelfMessage` matches `UnitGUID("player")`, exact `me`, or exact `me .. "-" .. myRealm` so characters with identical first parts and different second parts never collide.
  * `Save Settings` writes `GAFStatusDB.savedSnapshots[charKey]` (including a sorted Lua-literal `exported` string) to `WTF\Account\<ACCOUNT>\SavedVariables\GuildAndFriendsStatusFrame.lua` on `/reload` or logout.
* **Embedded Libraries & Plugin API**:
  * Bundles `LibStub`, `CallbackHandler-1.0`, `LibEditMode` (with `Ctrl + Right-Click` auto-selection, panel exclusivity, and main Save sync), `LibSharedMedia-3.0`, `LibDataBroker-1.1`, and `LibDBIcon-1.0`.
  * Exposes `_G.GAFStatusAPI` (`RegisterStyle`, `RegisterTooltipSkinner`, `GetFrame`, `GetStyle`, `RefreshStyle`, `SetStyle`, `AutoSelectStyle`) for external theme & tooltip plugins.
* **Source & Releases**: [GitHub (`Fryhgo/wow-gaf`)](https://github.com/Fryhgo/wow-gaf) · [CurseForge (`gaf-guild-and-friends-status-frame`)](https://www.curseforge.com/wow/addons/gaf-guild-and-friends-status-frame)
* **Credits**: Original concept & zero-taint micro-menu pattern inspired by **DaForgeLayer** ([DFL UI](https://www.curseforge.com/wow/addons/dfl-hunter)).