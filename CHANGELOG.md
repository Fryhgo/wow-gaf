# Changelog

## v1.1.5
- Extracted shared skinning and notification-glow helpers in `Core.lua` (`NS.CreateSkinParts`, `NS.ApplyStyleToParts`, `NS.CreateMsgGlowGroup`, `NS.UpdateMsgGlowGroup`, `NS.ResolveMsgGlowColor`).
- Added dev-only `/gaf demosc` visual matrix and `/gaf demosc capture` automated screenshot sequencer (`DevDemo.lua`), gated behind `NS.DEV_DEMO_ENABLED = false` and `--@do-not-package@` / `#@do-not-package@` packager directives.
- Added `export_demosc_png.ps1` to crop captured variants into `docs/screenshots/demo/` and added a pre-deploy `NS.DEV_DEMO_ENABLED = false` guard in `test_deploy_sandbox.ps1`.

## v1.1.1
- Upgraded `/gaf` Options sub-tabs in `OptionsPanel.lua` from push buttons to native Blizzard folder tabs (`UI-OptionsFrame-ActiveTab` / `UI-OptionsFrame-InActiveTab`) inside a bordered `BackdropTemplate` container (matching `GatherMate2` / `AceGUI` tab style).
- Fixed `Soft Breath` (`Respiration douce`) notification animation in `Core.lua` by resetting `SetGradient` / `SetBlendMode("ADD")` cleanly and tuning its visible breathing range (`20%`–`42%` additive gradient).

## v1.1.0
- **Tabbed Options Panel (`OptionsPanel.lua`)**: Reorganized `/gaf` into 4 clean sub-tabs (**General**, **Frame & Colors**, **Messages & Tabs**, **Sound**) across all 10 languages.
- **All Visible Chat Tabs & Floating Windows (`Core.lua`)**: Added `checkAllChatFrames` (default enabled) scanning `ChatFrame1..NUM_CHAT_WINDOWS` and hooking `FCF_Tab_OnClick`, `FCF_DockFrame`, `FCF_UnDockFrame`, `FCF_Close`, `SetCurrentChatFrame`, `ChatFrame_AddMessageGroup`, and `ChatFrame_RemoveMessageGroup` so undocked Whisper/Guild windows suppress unread badges properly.
- **No-Spam After My Msg (`Core.lua`, `Config.lua`)**: Added configurable `postSendCooldownSec` (`Off`, `5s`–`60s`, default `15s`) tracking outgoing Guild/Officer messages and per-friend whispers (`CHAT_MSG_WHISPER_INFORM` / `CHAT_MSG_BN_WHISPER_INFORM` + `SendChatMessage`).
- **Subtle Notification Sounds (`Config.lua`, `Core.lua`)**: Added 12 curated in-game `SoundKit` chimes (default `Tell Message`) plus `LibSharedMedia-3.0` `"sound"` support, `Both`/`Guild`/`Friends` target filtering, auto-preview on selection, and a **Test Sound** button.
- **5 Discreet Notification Animations + Opacity Smooth Filter (`Core.lua`, `Config.lua`)**: Added `Bottom Glow`, `Inner Glow`, `Iridescent Shimmer`, `Border Pulse`, and `Soft Breath` styles alongside `msgGlowOpacity` (`10%`–`100%`) and `fadeSmoothness` (`Fast`, `Smooth`, `Ultra-Smooth`).

## v1.0.40
- Added AFK / DND status icons (`StatusIcon-Away`, `StatusIcon-DnD`) and an `issecretvalue(level)` guard to the online guildmate roster in `Tooltip.lua`.
- Improved Options panel cohesion in `OptionsPanel.lua` & `Core.lua`: closes any open `ColorPickerFrame` on style switch or panel hide, disables skin/border/glow controls consistently for all custom styles (`CUSTOM_STYLES`), restricts `Border Size` to flat/button styles, and syncs visible Options controls from `NS.RefreshAll()`.

## v1.0.39
- Fixed immediate font preview in `/gaf` Options by calling `NS.UpdateText(true)` from `NS.ApplyFont()` in `Core.lua` so changing font, size, outline, or shadow redraws and resizes immediately.

## v1.0.38
- Configured `X-Curse-Project-ID: 1858139` in `GuildAndFriendsStatusFrame.toc` to enable automated CurseForge uploads on tagged releases.

## v1.0.37
- Added CurseForge project link (`https://www.curseforge.com/wow/addons/gaf-guild-and-friends-status-frame`) to `README.md`, all 9 translated `docs/README.*.md` files, and `CURSEFORGE_DESCRIPTION.md`.

## v1.0.36
- Updated `CURSEFORGE_DESCRIPTION.md` to highlight the bundled native companion plugins (**EllesmereUI**, **DaylightUI**, and **PrettyTooltip**).

## v1.0.35
- Added 14 UI screenshots under `docs/screenshots/` and embedded screenshot galleries in `README.md`, all 9 translated `docs/README.*.md` files, `docs/screenshots/README.md`, and `CURSEFORGE_DESCRIPTION.md`.

## v1.0.34
- Updated `README.md` to document the 3 bundled companion plugins under `Plugins/` (`EllesmereUI`, `DaylightUI`, `PrettyTooltip`).

## v1.0.33
- Added `GIT_DEFAULT_HASH: sha256` to `.github/workflows/ci.yml` and `.github/workflows/release.yml` so `actions/checkout@v4` initializes SHA-256 repositories cleanly on GitHub Actions runners.

## v1.0.32
- Bundled all 3 companion plugins (`GuildAndFriendsStatusFrame_EllesmereUI`, `GuildAndFriendsStatusFrame_DaylightUI`, `GuildAndFriendsStatusFrame_PrettyTooltip`) under `Plugins/` with `.pkgmeta` `move-folders:` so a single `wow-gaf` release installs everything cleanly into `Interface\AddOns\`.
- Updated `.github/workflows/ci.yml` to lint all companion plugins alongside core files.

## v1.0.31
- Added optional **Roster Class Colors** (`guildTooltipClassColor = true`) and **Roster Player Level** (`guildTooltipLevel = true`) checkboxes in `Config.lua`, `OptionsPanel.lua`, `Tooltip.lua`, and all 10 languages in `Locales.lua` (auto-disabled when **Tooltip Online Roster** is set to `None`), using `C_ClassColor.GetClassColor` with `RAID_CLASS_COLORS` fallback.

## v1.0.30
- Added **Tooltip Online Roster** (`guildTooltipRoster = 5`, options `None` / `5` / `10` / `20`) in `Config.lua`, `Tooltip.lua`, `OptionsPanel.lua`, and all 10 languages in `Locales.lua` to display class-colored online guild members (with level and zone) inside the Guild hover tooltip.
- Updated `checkLongAbsent()` chat notifications (`formatDurationFull()`) in `Core.lua` and `Locales.lua` to use full localized singular/plural duration words (`1 day`, `2 days`, `1 hour`, `4 hours`, `35 minutes`) across all 10 languages.

## v1.0.29
- Added **Display Mode** dropdown (`displayMode = "both"` | `"guild"` | `"friends"`) in `Config.lua`, `Core.lua`, `OptionsPanel.lua`, and all 10 languages in `Locales.lua` so players can show **Both (Guild & Friends)**, **Guild Only**, or **Friends Only** (centering the active button, text, and bottom glow across the full bar and auto-disabling `Column Divider` when single-panel).

## v1.0.28
- Added `GAFStatusAPI:RegisterTooltipSkinner(fn)` in `Core.lua` and isolated `GAFStatusTooltip` support in `Tooltip.lua` (never mutating Blizzard's global `GameTooltip`).
- Created companion plugin **`GuildAndFriendsStatusFrame_PrettyTooltip`** (`v1.0.0`), which automatically skins GAF's tooltip with PrettyTooltip's dark warm-parchment palette (`PrettyTooltipDB.backdropAlpha`, `tooltipScale`, `band.tga` header accent) when `PrettyTooltip` is loaded, and registers an optional `"PrettyTooltip"` bar style.

## v1.0.27
- Expanded **Special Warning** (`longAbsentHours`) choices to include **`30 min`** (`0.5`), **`1h`**, **`2h`**, and **`48h`** alongside `4+`, `8+`, `12+`, `24+`, and `Off` across all 10 languages in `Locales.lua` and `Config.lua`.
- Updated `checkLongAbsent()` in `Core.lua` to format sub-hour durations in minutes (`Xm`) as well as hours (`Xh`) and days (`Xd+`).
- Updated `CURSEFORGE_DESCRIPTION.md`.

## v1.0.26
- Added **Alt+Click Guild Greetings** (`greetEnabled = true`) preference in `Config.lua`, `Core.lua`, `Tooltip.lua`, `OptionsPanel.lua`, and all 10 languages in `Locales.lua` so players can disable one-click Guild chat greetings (automatically disabling `Greeting Language`, `Custom Hello`, and `Custom Bye` in Options and hiding the `Alt+Click` tooltip hint).

## v1.0.25
- Fixed `shouldCountSender()` in `Core.lua` to only update `lastSeenSenders[channelKey][key]` when counting a message (fixed cooldown window instead of an infinitely resetting sliding window).
- Added **`1 min`** to **Seen Filter** (`NS.GetSeenFilterChoices()`, default `1 min`) across all 10 languages in `Locales.lua`, and updated `CURSEFORGE_DESCRIPTION.md`.

## v1.0.24
- Restricted Edit Mode auto-selection (`LEM:RegisterCallback("enter", ...)`) to `Ctrl + Right-Click` on the GAF frame (`NS.selectOnNextEditEnter = true`), so standard `Esc -> Edit Mode` leaves other frames untouched until GAF is clicked.
- Updated `CURSEFORGE_DESCRIPTION.md`, `README.md`, and developer guidelines.

## v1.0.23
- Added `EditModeSystemSettingsDialog:OnShow` and `EditModeManagerFrame.SelectSystem` guards in `Config.lua` so selecting another Edit Mode frame cleanly closes GAF's `LibEditMode` dialog instead of showing both panels simultaneously.
- Added `markEditModeDirty()` (`EditModeManagerFrame:SetHasActiveChanges(true)`) to Edit Mode frame dragging, settings, and preset/reset buttons so Blizzard's main **Save** button activates on changes.

## v1.0.22
- Added optional `accentFn` to `GAFStatusAPI:RegisterStyle(id, label, applyFn, accentFn)` in `Core.lua` and implemented it in both companion plugins (`EllesmereUI` `v1.0.4`, `DaylightUI` `v1.0.4`), so bottom message glow automatically follows the active UI suite's accent color (and disables `Msg Glow Color` in `OptionsPanel.lua` while suite-managed).
- Added customizable **Unread Count Color** (`unreadColor`) and **Since-Sent Count Color** (`sinceSentColor`) swatches in `OptionsPanel.lua`, `Config.lua`, `Core.lua`, `Tooltip.lua`, and all 10 locales in `Locales.lua`, with compatibility auto-disabling when `showUnread` or `since_sent` is inactive.

## v1.0.21
- Updated `computeAutoSize()` in `Core.lua` to reserve an extra character width (`extraChar = math.max(8, math.floor(fontSize * 0.85 + 0.5))`) so Auto-Size anticipates incoming count badges without jumping or clipping.
- Set **Both (Red + Orange)** (`guildMsgMode = "both"`) as the default guild message counter mode in `Config.lua` (and fallback checks across `Core.lua`, `OptionsPanel.lua`, and `Tooltip.lua`).

## v1.0.20
- Added **Both (Red + Orange)** (`"both"`) to **Guild Message Counter** (`NS.GetGuildMsgModeChoices()`) across all 10 languages in `Locales.lua`.
- Tracked `NS.unreadGuild` (Red: unread while Guild/Officer tab is hidden) and `NS.sinceSentGuild` (Orange: all guild messages since your last Guild/Officer message) independently in `Core.lua` and `Tooltip.lua`, so `"both"` displays both badges simultaneously on the bar and in the Guild tooltip.

## v1.0.19
- Added `STYLE_PRESETS` and `NS.SetFrameStyle(id)` in `Config.lua` so switching between **Blizzard Default**, **Dark Style**, **Dark Button**, and UI suite styles always applies each style's authentic original colors, borders, outline, and glow presets.
- Changed default corners to **Square (`0 px`)** (`cornerMode = "none"`, `borderSize = 1`) and capped `Auto-Scale` rounded corners at **`<= 3 px`** (`math.min(3, math.floor(math.min(w, h) * 0.12 + 0.5))`) in `Core.lua`; `Corner Radius` slider now enables only in `Custom` corner mode.

## v1.0.18
- Updated `NS.DEFAULTS` in `Config.lua` to use **Blizzard Default** parameters (`fontOutline = ""`, `bgColor`, Blizzard silver `borderColor`, `glowBorder = false`, gold `labelColor`, white `countColor`) so clicking **Reset** (`Réinitialiser`) restores the full Blizzard Default appearance.

## v1.0.17
- Changed default `frameStyle` in `NS.DEFAULTS` to `"blizzard"` (**Blizzard Default**).
- Renamed `STYLE_FLAT` to **Dark Style** across all 10 languages in `Locales.lua` (removing all EllesmereUI references from the built-in dark theme).
- Added `API:GetStyle()` and `API:AutoSelectStyle(id)` in `Core.lua` and updated both companion plugins (`EllesmereUI` `v1.0.3`, `DaylightUI` `v1.0.3`) so they only auto-activate from the default `"blizzard"` style and never overwrite **Dark Style** (`"flat"`) or change its border on `OnLooksChanged`.
- Added **Inner Glow** (`innerGlow` + `innerGlowColor`) edge-gradient vignette in `Core.lua` and `OptionsPanel.lua`.
- Added compatibility auto-disabling in `OptionsPanel.lua`: suite-managed styles disable `Font`, `Border Size`, `BG/Border Color`, `Outer/Inner Glow`, and `Rounded Corners` (plus `Font Outline` for `EllesmereUI`), `Blizzard` disables `Rounded Corners`, `Square (0 px)` disables `Corner Radius`, `Border Size = 0` disables `Border Color`, and unchecked glow toggles disable their corresponding color swatches.

## v1.0.16
- Added `Ctrl + Shift + Click` (Left or Right click) on the frame to open the **GAF Options** panel (`NS.OpenSettings()`), with `ctrl-shift-type1` / `ctrl-shift-type2 = "none"` secure attribute masking in `Core.lua`.
- Added localized `HINT_CTRL_SHIFT_OPT` across all 10 languages in `Locales.lua`, updated `Tooltip.lua`, `OptionsPanel.lua`, `CURSEFORGE_DESCRIPTION.md`, and `README.md`.

## v1.0.15
- Fixed `Ctrl + Left-Drag` not moving the frame after using Blizzard Edit Mode (or Reset to Defaults): `LibEditMode` calls `frame:SetMovable(false)` on selection reset/exit, so `Core.lua` now re-enables `frame:SetMovable(true)` on Edit Mode exit and inside `OnDragStart`.
- Updated `NS.ResetToDefaults(layoutName)` in `Config.lua` to call `NS.ApplyPosition(...)` immediately so resetting to defaults restores the frame's default `CENTER` position.

## v1.0.14
- When `frameStyle` is `"ellesmere"` (`EllesmereUI`) or `"daylight"` (`DaylightUI`), the **Font** dropdown in `OptionsPanel.lua` is now disabled and dynamically displays the actual active font face + UI suite name (e.g., `Cabin (EllesmereUI)`), resolved via `NS.GetActiveFontInfo()` in `Core.lua`.
- Updated `NS.ApplyFont()` in `Core.lua` to preserve custom UI-suite font overrides while still applying `fontSize` and `fontShadow`, and to restore `db.font` cleanly when switching back to built-in styles.

## v1.0.13
- Guarded `/gaf` (`NS.OpenSettings()`) when Blizzard Edit Mode is active (`LEM:IsInEditMode()` or `EditModeManagerFrame:IsShown()`), printing the localized instruction to exit Edit Mode first.
- Wrapped the **Options Panel** (`OptionsPanel.lua`) body in a `UIPanelScrollFrameTemplate` (`580x720` scroll child) and gave every checkbox and alpha slider a full `255 px` row so labels no longer overlap in French, German, Spanish, Russian, or other verbose locales.

## v1.0.12
- Fixed `/gaf` not opening Settings by removing the manual `category.ID` override in `OptionsPanel.lua` and adding `InCombatLockdown()` + `InterfaceOptionsFrame_OpenToCategory` fallbacks in `NS.OpenSettings()`.
- Added **Auto-Size (Font)** (`autoSize = true` by default): measures actual rendered `FontString` widths (`GetUnboundedStringWidth` / `GetStringWidth`) and `fontSize` across all 10 languages, Compact (`G / F`), and guildless Friends-only mode.

## v1.0.11
- Added `GAFStatusAPI:SetStyle(id)` in `Core.lua` and updated both companion plugins (`EllesmereUI`, `DaylightUI`) to automatically switch the active frame style on load when the corresponding UI suite is detected and enabled.

## v1.0.10
- Fixed an Edit Mode taint/error when clicking **Detailed Options (`/gaf`)** by replacing the direct `HideUIPanel(EditModeManagerFrame)` / `Settings.OpenToCategory` call with a safe localized chat instruction (`MSG_EDIT_OPEN_SETTINGS`).

## v1.0.9
- Automatically displays only the **Friends** panel (centered across the full frame with divider/guild half hidden) when the character is not in a guild, updating dynamically on `PLAYER_GUILD_UPDATE`.

## v1.0.8
- Replaced the Unicode `★` special warning glyph with standard ASCII `*` in `Core.lua` so the long-absence badge renders cleanly across all fonts.

## v1.0.7
- Auto-adjusts width to `130 px` when enabling **Compact (`G` / `F`)** mode (from `>= 180 px`), and restores `190 px` when disabling it from `130 px`.

## v1.0.6
- Streamlined the Blizzard Edit Mode (`LibEditMode`) dialog to 6 core layout/style controls (**Lock Position**, **Frame Style**, **Compact G/F**, **Width**, **Height**, **Scale**) plus **Detailed Options (`/gaf`)**, **Blizzard Preset**, and **Reset** buttons so the dialog never overflows vertically.

## v1.0.5
- Used native C-implemented `wipe()` for `lastSeenSenders` table reuse (zero GC allocation on counter resets) and added `issecretvalue` guard on `myRealm`.
- Added `.stylua.toml` formatting config (excluded via `.pkgmeta`).

## v1.0.4
- Added live visual preview on change for **Idle / Hover / Alert Alpha** (`NS.PreviewAlpha`, 2s preview even in Edit Mode) and **Msg Bottom Glow** / **Msg Glow Color** (`NS.PreviewMsgGlow`, 2.5s preview when message counts are `0`).

## v1.0.3
- Added **Compact (`G` / `F`)** label option using the localized first letter of Guild and Friends across all 10 languages, and lowered minimum frame **Width** from `100` to `60` px for ultra-compact bars.

## v1.0.2
- Added **Idle / Hover / Alert Transparency & Smooth Fade Effects** (`idleAlpha`, `hoverAlpha`, `alertAlpha` from `0%`–`100%`): hide or dim the bar when idle, fade in smoothly on mouse hover, and stay visible or flash for 4s when roster/friend updates or unread/special message alerts occur.

## v1.0.1
- Fixed self-message detection (`isSelfMessage`) for WoW Forever multi-part character names (`Name-PartA` vs `Name-PartB`) and same-realm messages.
- Reset Guild unread/special counters whenever you send a Guild/Officer message, regardless of active chat tab or counter mode.
- Added per-character SavedVariables profiles (`Name-Realm` keys), **Per-Char Profile** toggle, **Copy Profile From** selector, and per-character **Save / Recall Settings** snapshots.
- Restructured storefront description (`CURSEFORGE_DESCRIPTION.md`) and workspace directories (`GAF/`, `DFLUI/`, `Docs/`).

## v1.0.0
- Initial standalone release of **GAF — Guild And Friends status frame** by **Fryhgo** (dissociated from `DFLUI`).
- Added native Blizzard Edit Mode integration via `LibEditMode` (drag, per-layout positioning, live settings).
- Added built-in frame styles: **Flat Dark (EllesmereUI)** with pixel-snapped borders, **Dark Button**, and **Blizzard Default** (`BackdropTemplate` + Blizzard Preset), plus **Rounded Corners** (`Auto-Scale` or `1`–`16` px), DarkMode-style **Glow Border** (enabled by default), and **Column Divider**.
- Configured default dark palette: `#0F0F13` (85% opacity) background, `#030303` (95% opacity) border (`2px` rounded / `1px` square), `#B9B9BF` labels, and `#F2F2F2` counts.
- Added `LibSharedMedia-3.0` font selector, font size, outline/border, shadow, and RGB/RGBA color pickers.
- Added native Blizzard AddOn Settings canvas (`Esc -> Options -> AddOns`), **Test Messages** & **Reset Test & Count** buttons, **Save Settings** / **Recall Settings** snapshot persistence (`SavedVariables\GuildAndFriendsStatusFrame.lua`), `LibDBIcon-1.0` minimap icon, AddOn Compartment support, and `/gaf` slash commands.
- Added `Ctrl + Left-Drag` to move, `Ctrl + Right-Click` for Edit Mode, `Shift + Right-Click` to reset message counts, and `Alt + Left/Right-Click` on Guild for localized Guild chat greetings.
- Added **Guild & Whisper Message Counters**: **Unread (Red)** and **Since My Last Msg (Orange)** modes, **Seen Filter** (`Off` / `5` / `15` / `30` / `45` / `60` min, default `5 min`) to avoid repeat-sender inflation, **Special Warning** (`Off` / `4+` / `8+` / `12+` / `24+` hours, default `4+ hours`) for both Guild & Friends with cyan `★` glow + chat alert, auto-clearing on chat tab switch, `/g` chat focus, opening Guild/Friends frames, `Shift + Right-Click`, or own Guild message, plus a smoothly flashing **Msg Bottom Glow** (orange by default, customizable RGBA).
- Auto-selects the GAF frame and its settings dialog when entering Blizzard Edit Mode.
- Added localized startup chat report displaying addon version and author, with full localization across all 10 WoW client languages (`enUS`/`enGB`, `frFR`, `esES`/`esMX`, `deDE`, `ptBR`/`ptPT`, `itIT`, `ruRU`, `koKR`, `zhCN`, `zhTW`).
- Added event-driven roster/friend updates and hover tooltips with online & message count breakdowns.
- Exposed `_G.GAFStatusAPI` for Phase 2 UI suite plugins (`EllesmereUI`, `DaylightUI`).
