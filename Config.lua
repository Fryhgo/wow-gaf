local _, NS = ...

local pairs, ipairs, math, pcall, type = pairs, ipairs, math, pcall, type
local InCombatLockdown = InCombatLockdown

local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
local LEM = NS.LibEditMode or (LibStub and LibStub("LibEditMode", true))

NS.DEV_DEMO_ENABLED = false -- Toggle true for local dev; MUST be false for GitHub/CurseForge releases

NS.DEFAULTS = {
  dbVersion = 1,
  enabled = true,
  displayMode = "both", -- "both" | "guild" | "friends"
  locked = false,
  frameStyle = "blizzard", -- "blizzard" | "flat" | "darkbutton" | custom plugin id
  width = 190,
  height = 24,
  autoSize = true,
  compactLabels = false,
  scale = 1.0,
  idleAlpha = 1.0,
  hoverAlpha = 1.0,
  alertAlpha = 1.0,
  paddingX = 8,
  font = "Friz Quadrata TT",
  fontSize = 12,
  fontOutline = "",
  fontShadow = true,
  bgColor = { r = 0.05, g = 0.05, b = 0.07, a = 0.92 },
  borderSize = 1,
  borderColor = { r = 0.72, g = 0.72, b = 0.76, a = 1.0 },
  cornerMode = "none", -- "none" | "auto" | "custom"
  cornerRadius = 3,
  showDivider = true,
  glowBorder = false,
  glowColor = { r = 0.0, g = 0.0, b = 0.0, a = 0.75 },
  innerGlow = false,
  innerGlowColor = { r = 0.0, g = 0.0, b = 0.0, a = 0.55 },
  showUnread = true,
  guildMsgMode = "both", -- "unread" | "since_sent" | "both"
  guildTooltipRoster = 5, -- 0 | 5 | 10 | 20
  guildTooltipClassColor = true,
  guildTooltipLevel = true,
  seenFilterMinutes = 1, -- 0 | 1 | 5 | 15 | 30 | 45 | 60
  longAbsentHours = 4, -- 0 | 0.5 | 1 | 2 | 4 | 8 | 12 | 24 | 48
  checkAllChatFrames = true,
  postSendCooldownSec = 15, -- 0 | 5 | 10 | 15 | 30 | 45 | 60
  msgGlowEnabled = true,
  msgGlowStyle = "bottom", -- "bottom" | "inner" | "iridescent" | "border" | "breath"
  msgGlowOpacity = 0.65,
  fadeSmoothness = "smooth", -- "fast" | "smooth" | "ultra"
  msgGlowColor = { r = 1.0, g = 0.60, b = 0.0, a = 0.90 },
  soundEnabled = true,
  soundTarget = "both", -- "both" | "guild" | "friends"
  soundId = "tell",
  unreadColor = { r = 1.0, g = 0.33, b = 0.33 },
  sinceSentColor = { r = 1.0, g = 0.60, b = 0.0 },
  labelColor = { r = 1.0, g = 0.82, b = 0.0 },
  countColor = { r = 1.0, g = 1.0, b = 1.0 },
  minimap = { hide = false },
  suppressConflictNotice = false,
  greetEnabled = true,
  greetLang = "auto",
  customHello = "",
  customBye = "",
  layouts = {},
}

NS.CUSTOM_STYLES = {}

local function copyDefaults(dst, src)
  for k, v in pairs(src) do
    if type(v) == "table" then
      if type(dst[k]) ~= "table" then dst[k] = {} end
      copyDefaults(dst[k], v)
    elseif dst[k] == nil then
      dst[k] = v
    end
  end
end

local function deepCopy(src)
  if type(src) ~= "table" then return src end
  local dst = {}
  for k, v in pairs(src) do
    dst[k] = deepCopy(v)
  end
  return dst
end

function NS.GetCharacterKey()
  local name, realm
  if _G.UnitFullName then
    name, realm = _G.UnitFullName("player")
  end
  if not name or name == "" then
    name = (_G.UnitName and _G.UnitName("player")) or "Unknown"
  end
  if not realm or realm == "" then
    realm = (_G.GetNormalizedRealmName and _G.GetNormalizedRealmName())
      or (_G.GetRealmName and _G.GetRealmName():gsub("%s+", ""))
      or "Unknown"
  end
  return name .. "-" .. realm
end

local function getActiveProfileKey()
  local root = _G.GAFStatusDB
  local charKey = NS.GetCharacterKey()
  if root and root.charUseOwn and root.charUseOwn[charKey] == false then
    return "Default"
  end
  return charKey
end

function NS.InitDB()
  if type(_G.GAFStatusDB) ~= "table" then _G.GAFStatusDB = {} end
  local root = _G.GAFStatusDB
  if type(root.profiles) ~= "table" then root.profiles = {} end
  if type(root.charUseOwn) ~= "table" then root.charUseOwn = {} end
  if type(root.savedSnapshots) ~= "table" then root.savedSnapshots = {} end

  -- Migrate legacy flat root settings into Default profile on first run
  if type(root.profiles["Default"]) ~= "table" then
    local legacy = {}
    for k in pairs(NS.DEFAULTS) do
      if root[k] ~= nil then
        legacy[k] = deepCopy(root[k])
      end
    end
    copyDefaults(legacy, NS.DEFAULTS)
    root.profiles["Default"] = legacy
  else
    copyDefaults(root.profiles["Default"], NS.DEFAULTS)
  end

  local charKey = NS.GetCharacterKey()
  if root.charUseOwn[charKey] == nil then
    root.charUseOwn[charKey] = true
  end
  if type(root.profiles[charKey]) ~= "table" then
    root.profiles[charKey] = deepCopy(root.profiles["Default"])
  else
    copyDefaults(root.profiles[charKey], NS.DEFAULTS)
  end

  local activeKey = getActiveProfileKey()
  NS.activeProfileKey = activeKey
  NS.db = root.profiles[activeKey]
end

function NS.IsPerCharProfile()
  local root = _G.GAFStatusDB
  local charKey = NS.GetCharacterKey()
  return not (root and root.charUseOwn and root.charUseOwn[charKey] == false)
end

function NS.SetPerCharProfile(enabled)
  local root = _G.GAFStatusDB
  if not root or type(root.profiles) ~= "table" then return end
  local charKey = NS.GetCharacterKey()
  root.charUseOwn = root.charUseOwn or {}
  root.charUseOwn[charKey] = enabled and true or false
  if enabled and type(root.profiles[charKey]) ~= "table" then
    root.profiles[charKey] = deepCopy(root.profiles["Default"] or NS.DEFAULTS)
  end
  local activeKey = getActiveProfileKey()
  NS.activeProfileKey = activeKey
  NS.db = root.profiles[activeKey]
  copyDefaults(NS.db, NS.DEFAULTS)
  if NS.RefreshAll then NS.RefreshAll() end
end

function NS.GetProfileChoices()
  local root = _G.GAFStatusDB
  local list = {}
  if not root or type(root.profiles) ~= "table" then return list end
  local activeKey = NS.activeProfileKey or getActiveProfileKey()
  local keys = {}
  for k in pairs(root.profiles) do
    if k ~= activeKey then
      keys[#keys + 1] = k
    end
  end
  table.sort(keys)
  for _, k in ipairs(keys) do
    list[#list + 1] = { text = k, value = k }
  end
  if #list == 0 then
    list[1] = { text = activeKey, value = activeKey }
  end
  return list
end

function NS.CopyProfileFrom(sourceKey)
  local root = _G.GAFStatusDB
  if not root or type(root.profiles) ~= "table" or not sourceKey then return false end
  local src = root.profiles[sourceKey]
  if type(src) ~= "table" or src == NS.db then return false end
  for k in pairs(NS.DEFAULTS) do
    if src[k] ~= nil then
      NS.db[k] = deepCopy(src[k])
    end
  end
  copyDefaults(NS.db, NS.DEFAULTS)
  if NS.RefreshAll then NS.RefreshAll() end
  print(string.format(NS.L.MSG_PROFILE_COPIED, tostring(sourceKey)))
  return true
end

function NS.GetLayoutPos(layoutName)
  local key = layoutName or "Default"
  local layouts = NS.db and NS.db.layouts
  if layouts and layouts[key] then return layouts[key] end
  return { point = "CENTER", x = 0, y = 0 }
end

function NS.SetLayoutPos(layoutName, point, x, y)
  local key = layoutName or "Default"
  NS.db.layouts[key] = {
    point = point or "CENTER",
    x = math.floor((x or 0) + 0.5),
    y = math.floor((y or 0) + 0.5),
  }
end

function NS.SetCompactLabels(enabled)
  local db = NS.db
  if not db then return end
  db.compactLabels = enabled and true or false
  if db.compactLabels then
    if (tonumber(db.width) or 190) >= 180 then
      db.width = 130
    end
  else
    if tonumber(db.width) == 130 then
      db.width = NS.DEFAULTS.width
    end
  end
  if NS.ApplyLayout then NS.ApplyLayout() end
  if NS.UpdateText then NS.UpdateText(true) end
end

local STYLE_PRESETS = {
  blizzard = {
    font = "Friz Quadrata TT",
    fontSize = 12,
    fontOutline = "",
    fontShadow = true,
    bgColor = { r = 0.05, g = 0.05, b = 0.07, a = 0.92 },
    borderSize = 1,
    borderColor = { r = 0.72, g = 0.72, b = 0.76, a = 1.0 },
    cornerMode = "none",
    cornerRadius = 3,
    glowBorder = false,
    innerGlow = false,
    labelColor = { r = 1.0, g = 0.82, b = 0.0 },
    countColor = { r = 1.0, g = 1.0, b = 1.0 },
  },
  flat = {
    fontOutline = "OUTLINE",
    fontShadow = true,
    bgColor = { r = 0.0588, g = 0.0588, b = 0.0745, a = 0.85 }, -- #0F0F13 @ 85%
    borderSize = 1,
    borderColor = { r = 0.0118, g = 0.0118, b = 0.0118, a = 0.95 }, -- #030303 @ 95%
    cornerMode = "none",
    cornerRadius = 3,
    glowBorder = true,
    glowColor = { r = 0.0, g = 0.0, b = 0.0, a = 0.75 },
    innerGlow = false,
    labelColor = { r = 0.7255, g = 0.7255, b = 0.7490 }, -- #B9B9BF
    countColor = { r = 0.9490, g = 0.9490, b = 0.9490 }, -- #F2F2F2
  },
  darkbutton = {
    fontOutline = "OUTLINE",
    fontShadow = true,
    bgColor = { r = 0.08, g = 0.08, b = 0.10, a = 0.92 },
    borderSize = 1,
    borderColor = { r = 0.18, g = 0.18, b = 0.22, a = 1.0 },
    cornerMode = "none",
    cornerRadius = 3,
    glowBorder = true,
    glowColor = { r = 0.0, g = 0.0, b = 0.0, a = 0.75 },
    innerGlow = true,
    innerGlowColor = { r = 0.0, g = 0.0, b = 0.0, a = 0.45 },
    labelColor = { r = 0.84, g = 0.84, b = 0.88 },
    countColor = { r = 1.0, g = 1.0, b = 1.0 },
  },
  _suite = {
    fontOutline = "OUTLINE",
    fontShadow = true,
    cornerMode = "none",
    cornerRadius = 3,
    glowBorder = false,
    innerGlow = false,
    labelColor = { r = 0.7255, g = 0.7255, b = 0.7490 },
    countColor = { r = 0.9490, g = 0.9490, b = 0.9490 },
  },
}

function NS.SetFrameStyle(id)
  local db = NS.db
  if not db or type(id) ~= "string" then return end
  db.frameStyle = id
  local preset = STYLE_PRESETS[id] or STYLE_PRESETS._suite
  if preset then
    for k, v in pairs(preset) do
      if type(v) == "table" then
        db[k] = {}
        copyDefaults(db[k], v)
      else
        db[k] = v
      end
    end
  end
  if NS.RefreshAll then NS.RefreshAll() end
end

function NS.ApplyBlizzardPreset()
  NS.SetFrameStyle("blizzard")
end

local function serializeValue(v)
  local t = type(v)
  if t == "string" then
    return string.format("%q", v)
  elseif t == "number" or t == "boolean" then
    return tostring(v)
  elseif t == "table" then
    local parts = {}
    local keys = {}
    for k in pairs(v) do keys[#keys + 1] = k end
    table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
    for _, k in ipairs(keys) do
      local ks = type(k) == "string" and k:match("^[%a_][%w_]*$") and k or ("[" .. serializeValue(k) .. "]")
      parts[#parts + 1] = ks .. "=" .. serializeValue(v[k])
    end
    return "{" .. table.concat(parts, ",") .. "}"
  end
  return "nil"
end

function NS.SaveSettingsSnapshot()
  local db = NS.db
  local root = _G.GAFStatusDB
  if not db or not root then return end
  local snap = {}
  for k in pairs(NS.DEFAULTS) do
    if db[k] ~= nil then
      snap[k] = deepCopy(db[k])
    end
  end
  local charKey = NS.GetCharacterKey()
  local stamp = _G.date and _G.date("%Y-%m-%d %H:%M:%S") or ""
  local exported = serializeValue(snap)
  root.savedSnapshots = root.savedSnapshots or {}
  root.savedSnapshots[charKey] = {
    data = snap,
    savedAt = stamp,
    savedBy = charKey,
    exported = exported,
  }
  db.savedSnapshot = snap
  db.savedAt = stamp
  db.savedExport = exported
  print(string.format(NS.L.MSG_SETTINGS_SAVED, charKey .. " @ " .. stamp))
end

function NS.RecallSettingsSnapshot()
  local db = NS.db
  local root = _G.GAFStatusDB
  if not db then return false end
  local charKey = NS.GetCharacterKey()
  local entry = root and root.savedSnapshots and root.savedSnapshots[charKey]
  local snap = entry and entry.data or db.savedSnapshot
  local stamp = (entry and entry.savedAt) or db.savedAt or ""
  if type(snap) ~= "table" then
    print(NS.L.MSG_NO_SAVED_SETTINGS)
    return false
  end
  for k in pairs(NS.DEFAULTS) do
    if snap[k] ~= nil then
      db[k] = deepCopy(snap[k])
    end
  end
  if NS.RefreshAll then NS.RefreshAll() end
  print(string.format(NS.L.MSG_SETTINGS_RECALLED, charKey .. (stamp ~= "" and (" @ " .. stamp) or "")))
  return true
end

function NS.ResetToDefaults(layoutName)
  local db = NS.db
  if not db then return end
  for k, v in pairs(NS.DEFAULTS) do
    if k ~= "layouts" then
      if type(v) == "table" then
        db[k] = {}
        copyDefaults(db[k], v)
      else
        db[k] = v
      end
    end
  end
  if layoutName then
    db.layouts[layoutName] = nil
  else
    db.layouts = {}
  end
  if NS.ApplyPosition then
    NS.ApplyPosition(layoutName or (LEM and LEM.GetActiveLayoutName and LEM:GetActiveLayoutName()) or "Default")
  end
  if NS.RefreshAll then NS.RefreshAll() end
end

function NS.GetStyleChoices()
  local L = NS.L
  local list = {
    { text = L.STYLE_FLAT, value = "flat" },
    { text = L.STYLE_DARK_BUTTON, value = "darkbutton" },
    { text = L.STYLE_BLIZZ, value = "blizzard" },
  }
  for id, info in pairs(NS.CUSTOM_STYLES) do
    list[#list + 1] = { text = info.label or id, value = id }
  end
  return list
end

function NS.GetFontChoices()
  local list = {}
  if LSM and LSM.List then
    for _, name in ipairs(LSM:List("font")) do
      list[#list + 1] = { text = name, value = name }
    end
  end
  if #list == 0 then
    list = {
      { text = "Friz Quadrata TT", value = "Friz Quadrata TT" },
      { text = "Arial Narrow", value = "Arial Narrow" },
      { text = "Morpheus", value = "Morpheus" },
      { text = "Skurri", value = "Skurri" },
    }
  end
  return list
end

function NS.GetOutlineChoices()
  local L = NS.L
  return {
    { text = L.OUTLINE_NONE, value = "" },
    { text = L.OUTLINE_OUTLINE, value = "OUTLINE" },
    { text = L.OUTLINE_THICK, value = "THICKOUTLINE" },
    { text = L.OUTLINE_MONO, value = "MONOCHROME" },
    { text = L.OUTLINE_MONO_OUTLINE, value = "MONOCHROME, OUTLINE" },
  }
end

function NS.GetCornerChoices()
  local L = NS.L
  return {
    { text = L.CORNER_NONE, value = "none" },
    { text = L.CORNER_AUTO, value = "auto" },
    { text = L.CORNER_CUSTOM, value = "custom" },
  }
end

function NS.GetGreetLangChoices()
  return {
    { text = NS.L.LANG_AUTO, value = "auto" },
    { text = "English", value = "enUS" },
    { text = "Français", value = "frFR" },
    { text = "Español", value = "esES" },
    { text = "Deutsch", value = "deDE" },
    { text = "Português", value = "ptBR" },
    { text = "Italiano", value = "itIT" },
    { text = "Русский", value = "ruRU" },
    { text = "한국어", value = "koKR" },
    { text = "简体中文", value = "zhCN" },
    { text = "繁體中文", value = "zhTW" },
  }
end

function NS.GetDisplayModeChoices()
  local L = NS.L
  return {
    { text = L.DISPLAY_BOTH, value = "both" },
    { text = L.DISPLAY_GUILD_ONLY, value = "guild" },
    { text = L.DISPLAY_FRIENDS_ONLY, value = "friends" },
  }
end

function NS.GetGuildTooltipRosterChoices()
  local L = NS.L
  return {
    { text = L.ROSTER_NONE, value = 0 },
    { text = "5", value = 5 },
    { text = "10", value = 10 },
    { text = "20", value = 20 },
  }
end

function NS.GetGuildMsgModeChoices()
  local L = NS.L
  return {
    { text = L.GUILD_MODE_UNREAD, value = "unread" },
    { text = L.GUILD_MODE_SINCE_SENT, value = "since_sent" },
    { text = L.GUILD_MODE_BOTH, value = "both" },
  }
end

function NS.GetSeenFilterChoices()
  local L = NS.L
  return {
    { text = L.SEEN_FILTER_OFF, value = 0 },
    { text = L.SEEN_FILTER_1, value = 1 },
    { text = L.SEEN_FILTER_5, value = 5 },
    { text = L.SEEN_FILTER_15, value = 15 },
    { text = L.SEEN_FILTER_30, value = 30 },
    { text = L.SEEN_FILTER_45, value = 45 },
    { text = L.SEEN_FILTER_60, value = 60 },
  }
end

function NS.GetLongAbsentChoices()
  local L = NS.L
  return {
    { text = L.SEEN_FILTER_OFF, value = 0 },
    { text = L.ABSENT_30M, value = 0.5 },
    { text = L.ABSENT_1H, value = 1 },
    { text = L.ABSENT_2H, value = 2 },
    { text = L.ABSENT_4H, value = 4 },
    { text = L.ABSENT_8H, value = 8 },
    { text = L.ABSENT_12H, value = 12 },
    { text = L.ABSENT_24H, value = 24 },
    { text = L.ABSENT_48H, value = 48 },
  }
end

function NS.GetPostSendCooldownChoices()
  local L = NS.L
  return {
    { text = L.SEEN_FILTER_OFF, value = 0 },
    { text = L.COOLDOWN_5S, value = 5 },
    { text = L.COOLDOWN_10S, value = 10 },
    { text = L.COOLDOWN_15S, value = 15 },
    { text = L.COOLDOWN_30S, value = 30 },
    { text = L.COOLDOWN_45S, value = 45 },
    { text = L.COOLDOWN_60S, value = 60 },
  }
end

function NS.GetMsgGlowStyleChoices()
  local L = NS.L
  return {
    { text = L.GLOW_STYLE_BOTTOM, value = "bottom" },
    { text = L.GLOW_STYLE_INNER, value = "inner" },
    { text = L.GLOW_STYLE_IRIDESCENT, value = "iridescent" },
    { text = L.GLOW_STYLE_BORDER, value = "border" },
    { text = L.GLOW_STYLE_BREATH, value = "breath" },
  }
end

function NS.GetFadeSmoothnessChoices()
  local L = NS.L
  return {
    { text = L.FADE_FAST, value = "fast" },
    { text = L.FADE_SMOOTH, value = "smooth" },
    { text = L.FADE_ULTRA, value = "ultra" },
  }
end

function NS.GetSoundTargetChoices()
  local L = NS.L
  return {
    { text = L.SOUND_TARGET_BOTH, value = "both" },
    { text = L.SOUND_TARGET_GUILD, value = "guild" },
    { text = L.SOUND_TARGET_FRIENDS, value = "friends" },
  }
end

NS.SOUND_LIST = {
  { value = "tell", kit = "TELL_MESSAGE", fallback = 3081, text = "Tell Message (SMS)" },
  { value = "bnet", kit = "UI_BNET_TOAST", fallback = 18019, text = "BNet Toast" },
  { value = "ping", kit = "MAP_PING", fallback = 3175, text = "Map Ping" },
  { value = "tick", kit = "IG_CHAT_SCROLL_UP", fallback = 1115, text = "Chat Tick" },
  { value = "pop", kit = "IG_MAINMENU_OPTION_CHECKBOX_ON", fallback = 856, text = "Soft Pop" },
  { value = "quest", kit = "IG_QUEST_LIST_COMPLETE", fallback = 878, text = "Quest Ding" },
  { value = "ready", kit = "READY_CHECK", fallback = 8960, text = "Ready Check" },
  { value = "auction", kit = "AUCTION_WINDOW_OPEN", fallback = 5274, text = "Auction Bell" },
  { value = "bell", kit = "ALARM_CLOCK_WARNING_3", fallback = 12889, text = "Gentle Bell" },
  { value = "garrison", kit = "UI_GARRISON_TOAST_MISSION_COMPLETE", fallback = 44294, text = "Garrison Chime" },
  { value = "page", kit = "UI_QUEST_ROLLING_FORWARD_01", fallback = 43937, text = "Page Turn Chime" },
  { value = "shimmer", kit = "UI_EPICLOOT_TOAST", fallback = 31578, text = "Shimmer Chime" },
}

local SOUND_BY_KEY = {}
for _, s in ipairs(NS.SOUND_LIST) do
  SOUND_BY_KEY[s.value] = s
end

function NS.GetSoundChoices()
  local list = {}
  for _, s in ipairs(NS.SOUND_LIST) do
    list[#list + 1] = { text = s.text, value = s.value }
  end
  if LSM and LSM.List then
    local ok, shared = pcall(LSM.List, LSM, "sound")
    if ok and type(shared) == "table" then
      for _, name in ipairs(shared) do
        if type(name) == "string" and name ~= "" and name ~= "None" then
          list[#list + 1] = { text = "LSM: " .. name, value = "lsm:" .. name }
        end
      end
    end
  end
  return list
end

function NS.PlayNotificationSound(overrideKey)
  local key = overrideKey or (NS.db and NS.db.soundId) or "tell"
  if type(key) == "string" and key:sub(1, 4) == "lsm:" then
    if LSM and LSM.Fetch and _G.PlaySoundFile then
      local ok, path = pcall(LSM.Fetch, LSM, "sound", key:sub(5), true)
      if ok and (type(path) == "string" or type(path) == "number") then
        pcall(_G.PlaySoundFile, path, "Master")
        return
      end
    end
  end
  local entry = SOUND_BY_KEY[key] or SOUND_BY_KEY["tell"]
  local kit = entry and ((_G.SOUNDKIT and _G.SOUNDKIT[entry.kit]) or entry.fallback)
  if kit and _G.PlaySound then
    pcall(_G.PlaySound, kit, "Master")
  end
end

local function markEditModeDirty()
  if LEM and LEM.IsInEditMode and LEM:IsInEditMode()
    and _G.EditModeManagerFrame and _G.EditModeManagerFrame.SetHasActiveChanges then
    pcall(_G.EditModeManagerFrame.SetHasActiveChanges, _G.EditModeManagerFrame, true)
  end
end

function NS.RegisterEditModeSettings(frame)
  if not LEM or not LEM.AddFrame then return end
  local defaultPos = NS.GetLayoutPos("Default")

  LEM:AddFrame(frame, function(_, layoutName, point, x, y)
    NS.SetLayoutPos(layoutName, point, x, y)
    if NS.ApplyPosition then NS.ApplyPosition(layoutName) end
    markEditModeDirty()
  end, defaultPos, "Guild & Friends")

  local L = NS.L
  local ST = LEM.SettingType
  local settings = {
    {
      kind = ST.Checkbox,
      name = L.OPT_LOCKED,
      desc = L.OPT_LOCKED_DESC,
      default = false,
      get = function() return NS.db.locked == true end,
      set = function(_, v) NS.db.locked = v; markEditModeDirty() end,
    },
    {
      kind = ST.Dropdown,
      name = L.OPT_STYLE,
      desc = L.OPT_STYLE_DESC,
      default = "blizzard",
      values = NS.GetStyleChoices,
      get = function() return NS.db.frameStyle or "blizzard" end,
      set = function(_, v)
        if NS.SetFrameStyle then
          NS.SetFrameStyle(v)
        else
          NS.db.frameStyle = v
          if NS.RefreshAll then NS.RefreshAll() end
        end
        markEditModeDirty()
      end,
    },
    {
      kind = ST.Checkbox,
      name = L.OPT_COMPACT_LABELS,
      desc = L.OPT_COMPACT_LABELS_DESC,
      default = false,
      get = function() return NS.db.compactLabels == true end,
      set = function(_, v)
        if NS.SetCompactLabels then NS.SetCompactLabels(v) end
        markEditModeDirty()
      end,
    },
    {
      kind = ST.Checkbox,
      name = L.OPT_AUTO_SIZE,
      desc = L.OPT_AUTO_SIZE_DESC,
      default = true,
      get = function() return NS.db.autoSize ~= false end,
      set = function(_, v)
        NS.db.autoSize = v
        if NS.ApplyLayout then NS.ApplyLayout() end
        markEditModeDirty()
      end,
    },
    {
      kind = ST.Slider,
      name = L.OPT_WIDTH,
      default = NS.DEFAULTS.width,
      minValue = 60,
      maxValue = 450,
      valueStep = 2,
      hidden = function() return not NS.db or NS.db.autoSize ~= false end,
      get = function() return NS.db.width end,
      set = function(_, v)
        NS.db.autoSize = false
        NS.db.width = v
        if NS.ApplyLayout then NS.ApplyLayout() end
        markEditModeDirty()
      end,
      formatter = function(v) return v .. " px" end,
    },
    {
      kind = ST.Slider,
      name = L.OPT_HEIGHT,
      default = NS.DEFAULTS.height,
      minValue = 16,
      maxValue = 60,
      valueStep = 1,
      hidden = function() return not NS.db or NS.db.autoSize ~= false end,
      get = function() return NS.db.height end,
      set = function(_, v)
        NS.db.autoSize = false
        NS.db.height = v
        if NS.ApplyLayout then NS.ApplyLayout() end
        markEditModeDirty()
      end,
      formatter = function(v) return v .. " px" end,
    },
    {
      kind = ST.Slider,
      name = L.OPT_SCALE,
      default = 100,
      minValue = 50,
      maxValue = 200,
      valueStep = 5,
      get = function() return math.floor((NS.db.scale or 1) * 100 + 0.5) end,
      set = function(_, v)
        NS.db.scale = v / 100
        if NS.ApplyLayout then NS.ApplyLayout() end
        markEditModeDirty()
      end,
      formatter = function(v) return v .. "%" end,
    },
  }

  pcall(LEM.AddFrameSettings, LEM, frame, settings)
  if LEM.AddFrameSettingsButtons then
    pcall(LEM.AddFrameSettingsButtons, LEM, frame, {
      {
        text = L.BTN_ALL_SETTINGS,
        click = function()
          -- HideUIPanel(EditModeManagerFrame) / Settings.OpenToCategory cannot be called
          -- safely while Edit Mode is active without UIPanel taint; guide the user instead.
          print(L.MSG_EDIT_OPEN_SETTINGS)
        end,
      },
      { text = L.BTN_BLIZZ_PRESET, click = function() NS.ApplyBlizzardPreset(); markEditModeDirty() end },
      { text = L.BTN_RESET, click = function() NS.ResetToDefaults(LEM:GetActiveLayoutName()); markEditModeDirty() end },
    })
  end

  local function closeGafDialogIfSelected()
    local sel = LEM.frameSelections and LEM.frameSelections[frame]
    if sel and sel.isSelected and _G.EventRegistry and _G.EventRegistry.TriggerEvent then
      _G.EventRegistry:TriggerEvent("EditModeExternal.hideDialog")
    end
  end

  if _G.EditModeSystemSettingsDialog then
    _G.EditModeSystemSettingsDialog:HookScript("OnShow", closeGafDialogIfSelected)
  end
  if _G.EditModeManagerFrame and _G.hooksecurefunc then
    _G.hooksecurefunc(_G.EditModeManagerFrame, "SelectSystem", closeGafDialogIfSelected)
  end

  if LEM.RegisterCallback then
    LEM:RegisterCallback("enter", function()
      if not NS.selectOnNextEditEnter then return end
      NS.selectOnNextEditEnter = false
      C_Timer.After(0, function()
        if InCombatLockdown() or not (LEM.IsInEditMode and LEM:IsInEditMode()) then return end
        local sel = LEM.frameSelections and LEM.frameSelections[frame]
        if sel and not sel.isSelected then
          local onDown = sel:GetScript("OnMouseDown")
          if onDown then pcall(onDown, sel) end
        end
      end)
    end)
    LEM:RegisterCallback("exit", function()
      NS.selectOnNextEditEnter = false
    end)
  end
end

function NS.OpenSettings()
  if InCombatLockdown() then
    print(NS.L.MSG_COMBAT_EDIT)
    return
  end
  if (LEM and LEM.IsInEditMode and LEM:IsInEditMode())
    or (_G.EditModeManagerFrame and _G.EditModeManagerFrame:IsShown()) then
    print(NS.L.MSG_EDIT_OPEN_SETTINGS)
    return
  end
  if _G.Settings and _G.Settings.OpenToCategory and NS.settingsCategory then
    local id = (NS.settingsCategory.GetID and NS.settingsCategory:GetID()) or NS.settingsCategory.ID
    if id then
      pcall(_G.Settings.OpenToCategory, id)
      return
    end
  end
  if _G.InterfaceOptionsFrame_OpenToCategory and NS.optionsPanel then
    pcall(_G.InterfaceOptionsFrame_OpenToCategory, NS.optionsPanel)
    pcall(_G.InterfaceOptionsFrame_OpenToCategory, NS.optionsPanel)
    return
  end
  print(NS.L.MSG_COMMANDS)
end

function NS.InitMinimapAndCompartment()
  local L = NS.L
  local LDB = LibStub and LibStub("LibDataBroker-1.1", true)
  local LDBIcon = LibStub and LibStub("LibDBIcon-1.0", true)
  local iconPath = "Interface\\AddOns\\GuildAndFriendsStatusFrame\\Media\\icon"

  local function onClick(_, button)
    if button == "RightButton" then
      if InCombatLockdown() then
        print(L.MSG_COMBAT_EDIT)
        return
      end
      if EditModeManagerFrame and ShowUIPanel then ShowUIPanel(EditModeManagerFrame) end
    else
      NS.OpenSettings()
    end
  end

  local function populateTooltip(tt)
    tt:AddLine(L.ADDON_TITLE, 1, 0.82, 0)
    tt:AddLine(L.MM_LEFT_CLICK, 0.85, 0.85, 0.88)
    tt:AddLine(L.MM_RIGHT_CLICK, 0.85, 0.85, 0.88)
  end

  if LDB then
    local dataObj = LDB:NewDataObject("GuildAndFriendsStatusFrame", {
      type = "launcher",
      text = L.GUILD .. " & " .. L.FRIENDS,
      icon = iconPath,
      OnClick = onClick,
      OnTooltipShow = populateTooltip,
    })
    if LDBIcon and dataObj then
      LDBIcon:Register("GuildAndFriendsStatusFrame", dataObj, NS.db.minimap)
    end
  end

  _G.GAFStatus_OnAddonCompartmentClick = function(_, buttonName)
    onClick(nil, buttonName)
  end
  _G.GAFStatus_OnAddonCompartmentEnter = function(_, menuButton)
    GameTooltip:SetOwner(menuButton, "ANCHOR_LEFT")
    populateTooltip(GameTooltip)
    GameTooltip:Show()
  end
  _G.GAFStatus_OnAddonCompartmentLeave = function()
    GameTooltip:Hide()
  end
end

SLASH_GAFSTATUS1 = "/gaf"
SlashCmdList["GAFSTATUS"] = function(msg)
  local L = NS.L
  local cmd = (msg or ""):lower():match("^%s*(%S*)")
  if cmd == "on" or cmd == "show" then
    NS.db.enabled = true
    if NS.ApplyVisibility then NS.ApplyVisibility() end
    print(InCombatLockdown() and L.MSG_COMBAT_VIS or L.MSG_SHOWN)
  elseif cmd == "off" or cmd == "hide" then
    NS.db.enabled = false
    if NS.ApplyVisibility then NS.ApplyVisibility() end
    print(InCombatLockdown() and L.MSG_COMBAT_VIS or L.MSG_HIDDEN)
  elseif cmd == "edit" then
    if InCombatLockdown() then
      print(L.MSG_COMBAT_EDIT)
      return
    end
    if EditModeManagerFrame and ShowUIPanel then ShowUIPanel(EditModeManagerFrame) end
  elseif cmd == "reset" or cmd == "default" then
    NS.ResetToDefaults(LEM and LEM.GetActiveLayoutName and LEM:GetActiveLayoutName() or "Default")
    print(L.MSG_RESET)
  elseif cmd == "blizz" or cmd == "blizzard" then
    NS.ApplyBlizzardPreset()
    print(L.MSG_BLIZZ)
  elseif cmd == "test" then
    if NS.TestMessages then NS.TestMessages() end
  elseif cmd == "testreset" or cmd == "cleartest" then
    if NS.ResetTestMessages then NS.ResetTestMessages() end
  elseif cmd == "save" then
    if NS.SaveSettingsSnapshot then NS.SaveSettingsSnapshot() end
  elseif cmd == "recall" or cmd == "load" then
    if NS.RecallSettingsSnapshot then NS.RecallSettingsSnapshot() end
  elseif cmd == "demosc" and NS.DEV_DEMO_ENABLED and NS.OpenDemoShowcase then
    local sub = (msg or ""):lower():match("^%s*%S+%s+(%S*)")
    if sub == "capture" and NS.StartDemoCapture then
      NS.StartDemoCapture()
    else
      NS.OpenDemoShowcase()
    end
  elseif cmd == "help" or cmd == "?" then
    print(L.MSG_COMMANDS)
  else
    NS.OpenSettings()
  end
end
