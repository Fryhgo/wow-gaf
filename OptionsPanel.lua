local _, NS = ...

local ipairs, math, pcall, tostring = ipairs, math, pcall, tostring
local CreateFrame = CreateFrame
local InCombatLockdown = InCombatLockdown

local LEM = NS.LibEditMode or (LibStub and LibStub("LibEditMode", true))

local refreshCallbacks = {}

local function refreshControls()
  for _, fn in ipairs(refreshCallbacks) do
    pcall(fn)
  end
end

local function closeColorPicker()
  local cpf = _G.ColorPickerFrame
  if cpf and cpf.IsShown and cpf:IsShown() then
    cpf.cancelFunc = nil
    cpf:Hide()
  end
end

NS.RefreshOptionsPanel = refreshControls

local function makeEditBox(parent, x, y, w, label, getFn, setFn)
  local title = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  title:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
  title:SetText(label)

  local eb = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
  eb:SetPoint("TOPLEFT", parent, "TOPLEFT", x + 5, y - 14)
  eb:SetSize(w - 5, 20)
  eb:SetAutoFocus(false)
  eb:SetMaxLetters(120)
  eb.title = title
  eb:SetScript("OnEnterPressed", function(self)
    setFn(self:GetText() or "")
    self:ClearFocus()
  end)
  eb:SetScript("OnEditFocusLost", function(self)
    setFn(self:GetText() or "")
  end)
  eb:SetScript("OnEscapePressed", function(self)
    self:SetText(getFn() or "")
    self:ClearFocus()
  end)
  refreshCallbacks[#refreshCallbacks + 1] = function()
    if not eb:HasFocus() then
      eb:SetText(getFn() or "")
    end
  end
  return eb
end

local function makeCheckbox(parent, x, y, label, getFn, setFn)
  local cb = CreateFrame("CheckButton", nil, parent, "InterfaceOptionsCheckButtonTemplate")
  cb:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
  if cb.Text then
    cb.Text:SetText(label)
    cb.Text:SetFontObject("GameFontHighlight")
  end
  cb:SetScript("OnClick", function(self)
    setFn(self:GetChecked() and true or false)
  end)
  refreshCallbacks[#refreshCallbacks + 1] = function()
    cb:SetChecked(getFn() and true or false)
  end
  return cb
end

local function makeSlider(parent, x, y, w, label, minV, maxV, step, suffix, getFn, setFn)
  local title = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  title:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)

  local sl = CreateFrame("Slider", nil, parent, "MinimalSliderTemplate")
  sl:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y - 14)
  sl:SetSize(w, 16)
  sl:SetMinMaxValues(minV, maxV)
  sl:SetValueStep(step)
  sl:SetObeyStepOnDrag(true)
  sl.title = title

  local ignore = false
  local function updateLabel(val)
    title:SetText(label .. ": |cffffd100" .. tostring(val) .. (suffix or "") .. "|r")
  end

  sl:SetScript("OnValueChanged", function(_, v)
    if ignore then return end
    local rounded = math.floor(v / step + 0.5) * step
    updateLabel(rounded)
    setFn(rounded)
  end)

  refreshCallbacks[#refreshCallbacks + 1] = function()
    ignore = true
    local v = getFn() or minV
    sl:SetValue(v)
    updateLabel(v)
    ignore = false
  end
  return sl
end

local function makeDropdown(parent, x, y, w, label, choicesFn, getFn, setFn)
  local title = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  title:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
  title:SetText(label)

  local btn = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  btn:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y - 14)
  btn:SetSize(w, 22)
  btn.title = title

  local function currentText()
    local cur = getFn()
    for _, item in ipairs(choicesFn()) do
      if item.value == cur then return item.text end
    end
    return tostring(cur or "")
  end

  btn:SetScript("OnClick", function(self)
    if _G.MenuUtil and _G.MenuUtil.CreateContextMenu then
      _G.MenuUtil.CreateContextMenu(self, function(_, root)
        for _, item in ipairs(choicesFn()) do
          root:CreateRadio(item.text, function() return getFn() == item.value end, function()
            setFn(item.value)
            btn:SetText(currentText())
          end)
        end
      end)
    else
      -- Cycle fallback if MenuUtil is unavailable
      local list = choicesFn()
      local cur = getFn()
      local nextIdx = 1
      for i, item in ipairs(list) do
        if item.value == cur then
          nextIdx = (i % #list) + 1
          break
        end
      end
      if list[nextIdx] then
        setFn(list[nextIdx].value)
        btn:SetText(currentText())
      end
    end
  end)

  refreshCallbacks[#refreshCallbacks + 1] = function()
    btn:SetText(currentText())
  end
  return btn
end

local function makeColorSwatch(parent, x, y, label, hasAlpha, getFn, setFn)
  local btn = CreateFrame("Button", nil, parent)
  btn:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
  btn:SetSize(220, 20)

  local border = btn:CreateTexture(nil, "BACKGROUND")
  border:SetSize(18, 18)
  border:SetPoint("LEFT", btn, "LEFT", 0, 0)
  border:SetColorTexture(0.35, 0.35, 0.38, 1)

  local swatch = btn:CreateTexture(nil, "ARTWORK")
  swatch:SetSize(14, 14)
  swatch:SetPoint("CENTER", border, "CENTER", 0, 0)

  local txt = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  txt:SetPoint("LEFT", border, "RIGHT", 8, 0)
  txt:SetText(label)
  btn.title = txt

  local function paint()
    local c = getFn()
    swatch:SetColorTexture(c.r or 1, c.g or 1, c.b or 1, hasAlpha and (c.a or 1) or 1)
  end

  btn:SetScript("OnClick", function()
    local c = getFn()
    local orig = { r = c.r or 1, g = c.g or 1, b = c.b or 1, a = c.a or 1 }
    if _G.ColorPickerFrame and _G.ColorPickerFrame.SetupColorPickerAndShow then
      local info = {
        r = orig.r,
        g = orig.g,
        b = orig.b,
        opacity = orig.a,
        hasOpacity = hasAlpha,
        swatchFunc = function()
          local r, g, b = _G.ColorPickerFrame:GetColorRGB()
          local a = hasAlpha and _G.ColorPickerFrame:GetColorAlpha() or 1
          setFn(r, g, b, a)
          paint()
        end,
        opacityFunc = function()
          local r, g, b = _G.ColorPickerFrame:GetColorRGB()
          local a = hasAlpha and _G.ColorPickerFrame:GetColorAlpha() or 1
          setFn(r, g, b, a)
          paint()
        end,
        cancelFunc = function()
          setFn(orig.r, orig.g, orig.b, orig.a)
          paint()
        end,
      }
      _G.ColorPickerFrame:SetupColorPickerAndShow(info)
    end
  end)

  refreshCallbacks[#refreshCallbacks + 1] = paint
  return btn
end

function NS.RegisterAddonSettings()
  if not (_G.Settings and _G.Settings.RegisterCanvasLayoutCategory) then return end

  local L = NS.L
  local panel = CreateFrame("Frame", "GAFStatusOptionsPanel")
  panel.name = L.ADDON_TITLE

  local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", panel, "TOPLEFT", 16, -16)
  title:SetText(L.ADDON_TITLE)

  local sub = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
  sub:SetText("Fryhgo  |  /gaf  |  Ctrl + Drag: Move  |  Ctrl + Right-Click: Edit Mode  |  Ctrl + Shift + Click: Options")
  sub:SetTextColor(0.7, 0.7, 0.75)

  local sf = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
  sf:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -52)
  sf:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -28, 8)

  local function setControlEnabled(ctrl, enabled)
    if not ctrl then return end
    if enabled then
      if ctrl.Enable then ctrl:Enable() end
      if ctrl.EnableMouse then ctrl:EnableMouse(true) end
      ctrl:SetAlpha(1.0)
      if ctrl.title then ctrl.title:SetAlpha(1.0) end
    else
      if ctrl.Disable then ctrl:Disable() end
      if ctrl.ClearFocus then ctrl:ClearFocus() end
      if ctrl.EnableMouse then ctrl:EnableMouse(false) end
      ctrl:SetAlpha(0.45)
      if ctrl.title then ctrl.title:SetAlpha(0.45) end
    end
  end

  local content = CreateFrame("Frame", nil, sf)
  content:SetSize(580, 935)
  sf:SetScrollChild(content)

  local L_COL, R_COL = 16, 306
  local W = 255

  -- Left Column: Behavior & Layout
  makeCheckbox(content, L_COL, -8, L.OPT_ENABLED,
    function() return NS.db.enabled ~= false end,
    function(v) NS.db.enabled = v; if NS.ApplyVisibility then NS.ApplyVisibility() end end)

  makeCheckbox(content, L_COL, -32, L.OPT_LOCKED,
    function() return NS.db.locked == true end,
    function(v) NS.db.locked = v end)

  makeCheckbox(content, L_COL, -56, L.OPT_MINIMAP_ICON,
    function() return not (NS.db.minimap and NS.db.minimap.hide) end,
    function(v)
      NS.db.minimap = NS.db.minimap or {}
      NS.db.minimap.hide = not v
      local LDBIcon = LibStub and LibStub("LibDBIcon-1.0", true)
      if LDBIcon then
        if v then LDBIcon:Show("GuildAndFriendsStatusFrame") else LDBIcon:Hide("GuildAndFriendsStatusFrame") end
      end
    end)

  makeCheckbox(content, L_COL, -80, L.OPT_SUPPRESS_CONFLICT,
    function() return NS.db.suppressConflictNotice == true end,
    function(v) NS.db.suppressConflictNotice = v end)

  makeCheckbox(content, L_COL, -104, L.OPT_UNREAD,
    function() return NS.db.showUnread ~= false end,
    function(v) NS.db.showUnread = v; if NS.UpdateText then NS.UpdateText(true) end; refreshControls() end)

  makeCheckbox(content, L_COL, -128, L.OPT_PER_CHAR,
    function() return NS.IsPerCharProfile and NS.IsPerCharProfile() end,
    function(v)
      if NS.SetPerCharProfile then
        NS.SetPerCharProfile(v)
        refreshControls()
      end
    end)

  makeDropdown(content, L_COL, -158, W, L.OPT_DISPLAY_MODE, NS.GetDisplayModeChoices,
    function() return NS.db.displayMode or "both" end,
    function(v)
      NS.db.displayMode = v
      if NS.RefreshAll then NS.RefreshAll() end
      refreshControls()
    end)

  makeDropdown(content, L_COL, -202, W, L.OPT_GUILD_TOOLTIP_ROSTER, NS.GetGuildTooltipRosterChoices,
    function() return NS.db.guildTooltipRoster ~= nil and tonumber(NS.db.guildTooltipRoster) or 5 end,
    function(v) NS.db.guildTooltipRoster = tonumber(v) or 0; refreshControls() end)

  local rosterColorCheckbox = makeCheckbox(content, L_COL, -244, L.OPT_TOOLTIP_CLASS_COLOR,
    function() return NS.db.guildTooltipClassColor ~= false end,
    function(v) NS.db.guildTooltipClassColor = v end)

  local rosterLevelCheckbox = makeCheckbox(content, L_COL, -268, L.OPT_TOOLTIP_LEVEL,
    function() return NS.db.guildTooltipLevel ~= false end,
    function(v) NS.db.guildTooltipLevel = v end)

  makeDropdown(content, L_COL, -298, W, L.OPT_GUILD_MSG_MODE, NS.GetGuildMsgModeChoices,
    function() return NS.db.guildMsgMode or "both" end,
    function(v)
      NS.db.guildMsgMode = v
      NS.unreadGuild = 0
      NS.sinceSentGuild = 0
      if NS.UpdateText then NS.UpdateText(true) end
      refreshControls()
    end)

  makeDropdown(content, L_COL, -342, 123, L.OPT_SEEN_FILTER, NS.GetSeenFilterChoices,
    function() return NS.db.seenFilterMinutes ~= nil and tonumber(NS.db.seenFilterMinutes) or 1 end,
    function(v) NS.db.seenFilterMinutes = tonumber(v) or 0 end)

  makeDropdown(content, L_COL + 131, -342, 124, L.OPT_LONG_ABSENT, NS.GetLongAbsentChoices,
    function() return NS.db.longAbsentHours ~= nil and tonumber(NS.db.longAbsentHours) or 4 end,
    function(v) NS.db.longAbsentHours = tonumber(v) or 0 end)

  makeCheckbox(content, L_COL, -386, L.OPT_GREET_ENABLED,
    function() return NS.db.greetEnabled ~= false end,
    function(v) NS.db.greetEnabled = v; refreshControls() end)

  local greetLangDropdown = makeDropdown(content, L_COL, -414, W, L.OPT_GREET_LANG, NS.GetGreetLangChoices,
    function() return NS.db.greetLang or "auto" end,
    function(v) NS.db.greetLang = v end)

  local helloEditBox = makeEditBox(content, L_COL, -458, 123, L.OPT_CUSTOM_HELLO,
    function() return NS.db.customHello or "" end,
    function(v) NS.db.customHello = v end)

  local byeEditBox = makeEditBox(content, L_COL + 131, -458, 124, L.OPT_CUSTOM_BYE,
    function() return NS.db.customBye or "" end,
    function(v) NS.db.customBye = v end)

  makeCheckbox(content, L_COL, -504, L.OPT_COMPACT_LABELS,
    function() return NS.db.compactLabels == true end,
    function(v)
      if NS.SetCompactLabels then NS.SetCompactLabels(v) end
      refreshControls()
    end)

  makeCheckbox(content, L_COL, -528, L.OPT_AUTO_SIZE,
    function() return NS.db.autoSize ~= false end,
    function(v)
      NS.db.autoSize = v
      if NS.ApplyLayout then NS.ApplyLayout() end
    end)

  makeSlider(content, L_COL, -558, W, L.OPT_WIDTH, 60, 450, 2, " px",
    function() return NS.db.width end,
    function(v) NS.db.autoSize = false; NS.db.width = v; if NS.ApplyLayout then NS.ApplyLayout() end end)

  makeSlider(content, L_COL, -598, W, L.OPT_HEIGHT, 16, 60, 1, " px",
    function() return NS.db.height end,
    function(v) NS.db.autoSize = false; NS.db.height = v; if NS.ApplyLayout then NS.ApplyLayout() end end)

  makeSlider(content, L_COL, -638, W, L.OPT_SCALE, 50, 200, 5, "%",
    function() return math.floor((NS.db.scale or 1) * 100 + 0.5) end,
    function(v) NS.db.scale = v / 100; if NS.ApplyLayout then NS.ApplyLayout() end end)

  -- Action Buttons (Left bottom)
  local btnEdit = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
  btnEdit:SetPoint("TOPLEFT", content, "TOPLEFT", L_COL, -676)
  btnEdit:SetSize(123, 24)
  btnEdit:SetText("Edit Mode")
  btnEdit:SetScript("OnClick", function()
    if InCombatLockdown() then print(L.MSG_COMBAT_EDIT); return end
    if _G.EditModeManagerFrame and _G.ShowUIPanel then _G.ShowUIPanel(_G.EditModeManagerFrame) end
  end)

  local btnBlizz = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
  btnBlizz:SetPoint("LEFT", btnEdit, "RIGHT", 8, 0)
  btnBlizz:SetSize(124, 24)
  btnBlizz:SetText(L.BTN_BLIZZ_PRESET)
  btnBlizz:SetScript("OnClick", function()
    NS.ApplyBlizzardPreset()
    refreshControls()
  end)

  local btnReset = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
  btnReset:SetPoint("TOPLEFT", btnEdit, "BOTTOMLEFT", 0, -8)
  btnReset:SetSize(123, 24)
  btnReset:SetText(L.BTN_RESET)
  btnReset:SetScript("OnClick", function()
    NS.ResetToDefaults(LEM and LEM.GetActiveLayoutName and LEM:GetActiveLayoutName() or "Default")
    refreshControls()
  end)

  local btnTest = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
  btnTest:SetPoint("LEFT", btnReset, "RIGHT", 8, 0)
  btnTest:SetSize(124, 24)
  btnTest:SetText(L.BTN_TEST_MSG)
  btnTest:SetScript("OnClick", function()
    if NS.TestMessages then NS.TestMessages() end
  end)

  local btnTestReset = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
  btnTestReset:SetPoint("TOPLEFT", btnReset, "BOTTOMLEFT", 0, -8)
  btnTestReset:SetSize(255, 24)
  btnTestReset:SetText(L.BTN_TEST_RESET)
  btnTestReset:SetScript("OnClick", function()
    if NS.ResetTestMessages then NS.ResetTestMessages() end
  end)

  local btnSave = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
  btnSave:SetPoint("TOPLEFT", btnTestReset, "BOTTOMLEFT", 0, -8)
  btnSave:SetSize(123, 24)
  btnSave:SetText(L.BTN_SAVE_SETTINGS)
  btnSave:SetScript("OnClick", function()
    if NS.SaveSettingsSnapshot then NS.SaveSettingsSnapshot() end
  end)

  local btnRecall = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
  btnRecall:SetPoint("LEFT", btnSave, "RIGHT", 8, 0)
  btnRecall:SetSize(124, 24)
  btnRecall:SetText(L.BTN_RECALL_SETTINGS)
  btnRecall:SetScript("OnClick", function()
    if NS.RecallSettingsSnapshot and NS.RecallSettingsSnapshot() then
      refreshControls()
    end
  end)

  makeDropdown(content, L_COL, -810, W, L.OPT_COPY_PROFILE, NS.GetProfileChoices,
    function() return NS.activeProfileKey or "Default" end,
    function(v)
      if NS.CopyProfileFrom and NS.CopyProfileFrom(v) then
        refreshControls()
      end
    end)

  -- Right Column: Skin, Font & Colors
  makeDropdown(content, R_COL, -8, W, L.OPT_STYLE, NS.GetStyleChoices,
    function() return NS.db.frameStyle or "blizzard" end,
    function(v)
      closeColorPicker()
      if NS.SetFrameStyle then
        NS.SetFrameStyle(v)
      else
        NS.db.frameStyle = v
        if NS.RefreshAll then NS.RefreshAll() end
      end
      refreshControls()
    end)

  local fontDropdown = makeDropdown(content, R_COL, -52, W, L.OPT_FONT, NS.GetFontChoices,
    function() return NS.db.font end,
    function(v) NS.db.font = v; if NS.ApplyFont then NS.ApplyFont() end end)

  makeSlider(content, R_COL, -96, W, L.OPT_FONT_SIZE, 8, 24, 1, " px",
    function() return NS.db.fontSize end,
    function(v) NS.db.fontSize = v; if NS.ApplyFont then NS.ApplyFont() end end)

  local outlineDropdown = makeDropdown(content, R_COL, -138, W, L.OPT_OUTLINE, NS.GetOutlineChoices,
    function() return NS.db.fontOutline or "" end,
    function(v) NS.db.fontOutline = v; if NS.ApplyFont then NS.ApplyFont() end end)

  makeCheckbox(content, R_COL, -182, L.OPT_SHADOW,
    function() return NS.db.fontShadow ~= false end,
    function(v) NS.db.fontShadow = v; if NS.ApplyFont then NS.ApplyFont() end end)

  local dividerCheckbox = makeCheckbox(content, R_COL, -206, L.OPT_DIVIDER,
    function() return NS.db.showDivider ~= false end,
    function(v) NS.db.showDivider = v; if NS.ApplySkin then NS.ApplySkin() end end)

  local borderSizeSlider = makeSlider(content, R_COL, -236, W, L.OPT_BORDER_SIZE, 0, 3, 1, " px",
    function() return NS.db.borderSize end,
    function(v) NS.db.borderSize = v; if NS.ApplySkin then NS.ApplySkin() end; refreshControls() end)

  local cornerModeDropdown = makeDropdown(content, R_COL, -276, W, L.OPT_CORNER_MODE, NS.GetCornerChoices,
    function() return NS.db.cornerMode or "none" end,
    function(v)
      NS.db.cornerMode = v
      NS.db.borderSize = 1
      if NS.ApplySkin then NS.ApplySkin() end
      refreshControls()
    end)

  local cornerRadiusSlider = makeSlider(content, R_COL, -320, W, L.OPT_CORNER_RADIUS, 1, 16, 1, " px",
    function() return NS.db.cornerRadius or 3 end,
    function(v) NS.db.cornerRadius = v; if NS.ApplySkin then NS.ApplySkin() end end)

  local glowBorderCheckbox = makeCheckbox(content, R_COL, -362, L.OPT_GLOW_BORDER,
    function() return NS.db.glowBorder == true end,
    function(v) NS.db.glowBorder = v; if NS.ApplySkin then NS.ApplySkin() end; refreshControls() end)

  local innerGlowCheckbox = makeCheckbox(content, R_COL, -386, L.OPT_INNER_GLOW,
    function() return NS.db.innerGlow == true end,
    function(v) NS.db.innerGlow = v; if NS.ApplySkin then NS.ApplySkin() end; refreshControls() end)

  makeCheckbox(content, R_COL, -410, L.OPT_MSG_GLOW,
    function() return NS.db.msgGlowEnabled ~= false end,
    function(v)
      NS.db.msgGlowEnabled = v
      if v and NS.PreviewMsgGlow then NS.PreviewMsgGlow() elseif NS.UpdateText then NS.UpdateText(true) end
      refreshControls()
    end)

  -- Color Swatches
  local bgColorSwatch = makeColorSwatch(content, R_COL, -438, L.OPT_BG_COLOR, true,
    function() return NS.db.bgColor end,
    function(r, g, b, a) NS.db.bgColor = { r = r, g = g, b = b, a = a }; if NS.ApplySkin then NS.ApplySkin() end end)

  local borderColorSwatch = makeColorSwatch(content, R_COL, -460, L.OPT_BORDER_COLOR, true,
    function() return NS.db.borderColor end,
    function(r, g, b, a) NS.db.borderColor = { r = r, g = g, b = b, a = a }; if NS.ApplySkin then NS.ApplySkin() end end)

  local glowColorSwatch = makeColorSwatch(content, R_COL, -482, L.OPT_GLOW_COLOR, true,
    function() return NS.db.glowColor or NS.DEFAULTS.glowColor end,
    function(r, g, b, a) NS.db.glowColor = { r = r, g = g, b = b, a = a }; if NS.ApplySkin then NS.ApplySkin() end end)

  local innerGlowColorSwatch = makeColorSwatch(content, R_COL, -504, L.OPT_INNER_GLOW_COLOR, true,
    function() return NS.db.innerGlowColor or NS.DEFAULTS.innerGlowColor end,
    function(r, g, b, a) NS.db.innerGlowColor = { r = r, g = g, b = b, a = a }; if NS.ApplySkin then NS.ApplySkin() end end)

  makeColorSwatch(content, R_COL, -526, L.OPT_LABEL_COLOR, false,
    function() return NS.db.labelColor end,
    function(r, g, b) NS.db.labelColor = { r = r, g = g, b = b }; if NS.UpdateText then NS.UpdateText(true) end end)

  makeColorSwatch(content, R_COL, -548, L.OPT_COUNT_COLOR, false,
    function() return NS.db.countColor end,
    function(r, g, b) NS.db.countColor = { r = r, g = g, b = b }; if NS.UpdateText then NS.UpdateText(true) end end)

  local msgGlowColorSwatch = makeColorSwatch(content, R_COL, -570, L.OPT_MSG_GLOW_COLOR, true,
    function() return NS.db.msgGlowColor or NS.DEFAULTS.msgGlowColor end,
    function(r, g, b, a) NS.db.msgGlowColor = { r = r, g = g, b = b, a = a }; if NS.PreviewMsgGlow then NS.PreviewMsgGlow() elseif NS.UpdateText then NS.UpdateText(true) end end)

  local unreadColorSwatch = makeColorSwatch(content, R_COL, -592, L.OPT_UNREAD_COLOR, false,
    function() return NS.db.unreadColor or NS.DEFAULTS.unreadColor end,
    function(r, g, b) NS.db.unreadColor = { r = r, g = g, b = b }; if NS.UpdateText then NS.UpdateText(true) end end)

  local sinceSentColorSwatch = makeColorSwatch(content, R_COL, -614, L.OPT_SINCE_SENT_COLOR, false,
    function() return NS.db.sinceSentColor or NS.DEFAULTS.sinceSentColor end,
    function(r, g, b) NS.db.sinceSentColor = { r = r, g = g, b = b }; if NS.UpdateText then NS.UpdateText(true) end end)

  -- Fade / Transparency Sliders
  makeSlider(content, R_COL, -646, W, L.OPT_IDLE_ALPHA, 0, 100, 5, "%",
    function() return math.floor(((NS.db.idleAlpha ~= nil and NS.db.idleAlpha or 1.0)) * 100 + 0.5) end,
    function(v) NS.db.idleAlpha = v / 100; if NS.PreviewAlpha then NS.PreviewAlpha(NS.db.idleAlpha) elseif NS.ApplyAlpha then NS.ApplyAlpha(true) end end)

  makeSlider(content, R_COL, -686, W, L.OPT_HOVER_ALPHA, 0, 100, 5, "%",
    function() return math.floor(((NS.db.hoverAlpha ~= nil and NS.db.hoverAlpha or 1.0)) * 100 + 0.5) end,
    function(v) NS.db.hoverAlpha = v / 100; if NS.PreviewAlpha then NS.PreviewAlpha(NS.db.hoverAlpha) elseif NS.ApplyAlpha then NS.ApplyAlpha(true) end end)

  makeSlider(content, R_COL, -726, W, L.OPT_ALERT_ALPHA, 0, 100, 5, "%",
    function() return math.floor(((NS.db.alertAlpha ~= nil and NS.db.alertAlpha or 1.0)) * 100 + 0.5) end,
    function(v) NS.db.alertAlpha = v / 100; if NS.PreviewAlpha then NS.PreviewAlpha(NS.db.alertAlpha) elseif NS.ApplyAlpha then NS.ApplyAlpha(true) end end)

  -- Compatibility & Suite-Managed State Refresh
  refreshCallbacks[#refreshCallbacks + 1] = function()
    local style = (NS.db and NS.db.frameStyle) or "blizzard"
    local isSuite = (style == "ellesmere" or style == "daylight")
    local customDef = NS.CUSTOM_STYLES and NS.CUSTOM_STYLES[style]
    local isCustom = isSuite or (customDef ~= nil)
    local hasAccentFn = isCustom and customDef and type(customDef.accentFn) == "function"
    local isFlatLike = (style == "flat" or style == "darkbutton")
    local showU = NS.db.showUnread ~= false
    local gMode = NS.db.guildMsgMode or "both"

    local managed, displayText
    if NS.GetActiveFontInfo then
      managed, displayText = NS.GetActiveFontInfo()
    end
    setControlEnabled(fontDropdown, not managed)
    if managed and displayText then
      fontDropdown:SetText(displayText)
    end

    setControlEnabled(outlineDropdown, style ~= "ellesmere")
    setControlEnabled(cornerModeDropdown, isFlatLike)
    setControlEnabled(cornerRadiusSlider, isFlatLike and (NS.db.cornerMode or "none") == "custom")
    setControlEnabled(borderSizeSlider, isFlatLike)
    setControlEnabled(bgColorSwatch, not isCustom)
    setControlEnabled(borderColorSwatch, (style == "blizzard") or (isFlatLike and (tonumber(NS.db.borderSize) or 0) > 0))
    setControlEnabled(glowBorderCheckbox, not isCustom)
    setControlEnabled(glowColorSwatch, (not isCustom) and NS.db.glowBorder == true)
    setControlEnabled(innerGlowCheckbox, not isCustom)
    setControlEnabled(innerGlowColorSwatch, (not isCustom) and NS.db.innerGlow == true)
    setControlEnabled(msgGlowColorSwatch, (not isSuite) and (not hasAccentFn) and NS.db.msgGlowEnabled ~= false)
    setControlEnabled(unreadColorSwatch, showU)
    setControlEnabled(sinceSentColorSwatch, showU and (gMode == "since_sent" or gMode == "both"))
    local greetOn = NS.db.greetEnabled ~= false
    setControlEnabled(greetLangDropdown, greetOn)
    setControlEnabled(helloEditBox, greetOn)
    setControlEnabled(byeEditBox, greetOn)
    local showG, showF = true, true
    if NS.GetDisplayFlags then
      showG, showF = NS.GetDisplayFlags()
    end
    setControlEnabled(dividerCheckbox, showG and showF)
    local rosterOn = (NS.db.guildTooltipRoster ~= nil and tonumber(NS.db.guildTooltipRoster) or 5) > 0
    setControlEnabled(rosterColorCheckbox, rosterOn)
    setControlEnabled(rosterLevelCheckbox, rosterOn)
  end

  panel:SetScript("OnShow", refreshControls)
  panel:SetScript("OnHide", closeColorPicker)

  NS.optionsPanel = panel
  if _G.Settings and _G.Settings.RegisterCanvasLayoutCategory then
    local category = _G.Settings.RegisterCanvasLayoutCategory(panel, L.ADDON_TITLE)
    _G.Settings.RegisterAddOnCategory(category)
    NS.settingsCategory = category
  elseif _G.InterfaceOptions_AddCategory then
    _G.InterfaceOptions_AddCategory(panel)
  end
end
