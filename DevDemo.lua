--@do-not-package@
local _, NS = ...

if not NS.DEV_DEMO_ENABLED then
  return
end

local ipairs, pairs, pcall, table = ipairs, pairs, pcall, table
local wipe = _G.wipe
local CreateFrame = CreateFrame
local C_Timer = C_Timer
local GetPhysicalScreenSize = GetPhysicalScreenSize
local LibStub = LibStub
local UIParent = UIParent

local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)

local BACKDROPS = {
  { id = "dark", label = "Dark Mode (#0E0E13)", r = 14 / 255, g = 14 / 255, b = 19 / 255, textR = 0.90, textG = 0.90, textB = 0.94 },
  { id = "daylight", label = "Daylight Mode (#ECE7DC)", r = 236 / 255, g = 231 / 255, b = 220 / 255, textR = 0.16, textG = 0.15, textB = 0.13 },
}

local MOTIONS = {
  { id = "bottom", label = "Bottom Glow" },
  { id = "inner", label = "Inner Glow" },
  { id = "iridescent", label = "Iridescent" },
  { id = "border", label = "Border Pulse" },
  { id = "breath", label = "Soft Breath" },
}

local BASE_STYLES = {
  { id = "blizzard", label = "Blizzard Default" },
  { id = "flat", label = "Dark Style" },
  { id = "darkbutton", label = "Dark Button" },
}

local function getStyleList()
  local list = {}
  for _, s in ipairs(BASE_STYLES) do
    list[#list + 1] = s
  end
  local preferred = { "ellesmere", "daylight", "prettytooltip" }
  local seen = {}
  for _, id in ipairs(preferred) do
    local info = NS.CUSTOM_STYLES and NS.CUSTOM_STYLES[id]
    if info then
      list[#list + 1] = { id = id, label = info.label or id }
      seen[id] = true
    end
  end
  if NS.CUSTOM_STYLES then
    for id, info in pairs(NS.CUSTOM_STYLES) do
      if not seen[id] then
        list[#list + 1] = { id = id, label = info.label or id }
      end
    end
  end
  return list
end

local function makePreviewCard(parent, width, height)
  local card = CreateFrame("Frame", nil, parent, _G.BackdropTemplateMixin and "BackdropTemplate" or nil)
  card:SetSize(width, height)

  local gl = card:CreateFontString(nil, "OVERLAY")
  gl:SetPoint("TOPLEFT", card, "TOPLEFT", 2, 0)
  gl:SetPoint("BOTTOMRIGHT", card, "BOTTOM", -2, 0)
  gl:SetJustifyH("CENTER")
  gl:SetJustifyV("MIDDLE")
  gl:SetWordWrap(false)

  local fr = card:CreateFontString(nil, "OVERLAY")
  fr:SetPoint("TOPLEFT", card, "TOP", 2, 0)
  fr:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -2, 0)
  fr:SetJustifyH("CENTER")
  fr:SetJustifyV("MIDDLE")
  fr:SetWordWrap(false)

  local parts = NS.CreateSkinParts(card, {
    withDivider = true,
    guildText = gl,
    friendsText = fr,
  })

  local gGlow = NS.CreateMsgGlowGroup(card, function(g, p)
    g:SetPoint("TOPLEFT", p, "TOPLEFT", 2, -2)
    g:SetPoint("BOTTOMRIGHT", p, "BOTTOM", -1, 2)
  end)
  local fGlow = NS.CreateMsgGlowGroup(card, function(g, p)
    g:SetPoint("TOPLEFT", p, "TOP", 1, -2)
    g:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", -2, 2)
  end)

  card._parts = parts
  card._gl = gl
  card._fr = fr
  card._gGlow = gGlow
  card._fGlow = fGlow
  return card
end

local function applyDemoVariant(card, styleId, motionId)
  local baseDb = NS.db or NS.DEFAULTS
  local dbCopy = {}
  for k, v in pairs(baseDb) do
    dbCopy[k] = v
  end
  dbCopy.frameStyle = styleId
  dbCopy.msgGlowStyle = motionId
  dbCopy.displayMode = "both"
  dbCopy.showDivider = true

  local face = (LSM and LSM.Fetch and LSM:Fetch("font", dbCopy.font or "Friz Quadrata TT", true))
    or _G.STANDARD_TEXT_FONT
    or "Fonts\\FRIZQT__.TTF"
  local size = 12
  local outline = dbCopy.fontOutline or ""
  card._gl:SetFont(face, size, outline)
  card._fr:SetFont(face, size, outline)
  local sa = (dbCopy.fontShadow ~= false) and 1 or 0
  card._gl:SetShadowColor(0, 0, 0, sa)
  card._gl:SetShadowOffset(1, -1)
  card._fr:SetShadowColor(0, 0, 0, sa)
  card._fr:SetShadowOffset(1, -1)

  NS.ApplyStyleToParts(card, card._parts, dbCopy, styleId, true)

  card._gl:SetText("|cffffd200Guild:|r |cffffffff5|r |cffff5555!2|r")
  card._fr:SetText("|cffffd200Friends:|r |cffffffff3|r |cffff9900*1|r")

  local r, gCol, b, a = NS.ResolveMsgGlowColor(dbCopy, styleId)
  local op = dbCopy.msgGlowOpacity or 0.65
  NS.UpdateMsgGlowGroup(card._gGlow, true, r, gCol, b, a, motionId, op)
  NS.UpdateMsgGlowGroup(card._fGlow, true, r, gCol, b, a, motionId, op)
end

local demoFrame
local demoRowsContainer
local demoCells = {}

local function rebuildDemoGrid()
  if not demoFrame or not demoRowsContainer then return end
  for _, c in ipairs(demoCells) do
    if c.card then
      NS.UpdateMsgGlowGroup(c.card._gGlow, false)
      NS.UpdateMsgGlowGroup(c.card._fGlow, false)
      c.card:Hide()
    end
    if c.holder then c.holder:Hide() end
  end
  wipe(demoCells)

  local styles = getStyleList()
  local cardW, cardH = 166, 26
  local colW, rowH = 178, 38
  local leftLabelW = 118
  local zoneGap = 14
  local zoneHeaderH = 24
  local colHeaderH = 20

  local zoneH = zoneHeaderH + colHeaderH + (#styles * rowH) + 10
  local totalW = leftLabelW + (#MOTIONS * colW) + 28
  local totalH = 54 + (#BACKDROPS * zoneH) + zoneGap + 18

  demoFrame:SetSize(totalW, totalH)
  demoRowsContainer:SetSize(totalW - 24, totalH - 64)

  local yCursor = 0
  for _, bd in ipairs(BACKDROPS) do
    local zone = CreateFrame("Frame", nil, demoRowsContainer)
    zone:SetPoint("TOPLEFT", demoRowsContainer, "TOPLEFT", 0, -yCursor)
    zone:SetSize(totalW - 24, zoneH)

    local bg = zone:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(bd.r, bd.g, bd.b, 0.98)

    local zTitle = zone:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    zTitle:SetPoint("TOPLEFT", zone, "TOPLEFT", 10, -6)
    zTitle:SetTextColor(bd.textR, bd.textG, bd.textB)
    zTitle:SetText(bd.label)

    for cIdx, m in ipairs(MOTIONS) do
      local cLbl = zone:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
      cLbl:SetPoint("TOP", zone, "TOPLEFT", leftLabelW + (cIdx - 0.5) * colW, -24)
      cLbl:SetTextColor(bd.textR, bd.textG, bd.textB, 0.85)
      cLbl:SetText(m.label)
    end

    for rIdx, st in ipairs(styles) do
      local rowY = zoneHeaderH + colHeaderH + (rIdx - 1) * rowH
      local rLbl = zone:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
      rLbl:SetPoint("LEFT", zone, "TOPLEFT", 10, -(rowY + rowH * 0.5))
      rLbl:SetWidth(leftLabelW - 14)
      rLbl:SetJustifyH("LEFT")
      rLbl:SetTextColor(bd.textR, bd.textG, bd.textB)
      rLbl:SetText(st.label)

      for cIdx, m in ipairs(MOTIONS) do
        local cellX = leftLabelW + (cIdx - 1) * colW + math.floor((colW - cardW) * 0.5)
        local cellY = rowY + math.floor((rowH - cardH) * 0.5)
        local card = makePreviewCard(zone, cardW, cardH)
        card:SetPoint("TOPLEFT", zone, "TOPLEFT", cellX, -cellY)
        applyDemoVariant(card, st.id, m.id)
        demoCells[#demoCells + 1] = { holder = zone, card = card }
      end
    end

    demoCells[#demoCells + 1] = { holder = zone }
    yCursor = yCursor + zoneH + zoneGap
  end
end

local function ensureDemoFrame()
  if demoFrame then return demoFrame end
  demoFrame = CreateFrame("Frame", "GAFDemoShowcaseFrame", UIParent, _G.BackdropTemplateMixin and "BackdropTemplate" or nil)
  demoFrame:SetFrameStrata("DIALOG")
  demoFrame:SetPoint("CENTER")
  demoFrame:SetMovable(true)
  demoFrame:EnableMouse(true)
  demoFrame:RegisterForDrag("LeftButton")
  demoFrame:SetClampedToScreen(true)
  demoFrame:SetScript("OnDragStart", function(self) self:StartMoving() end)
  demoFrame:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)

  if demoFrame.SetBackdrop then
    demoFrame:SetBackdrop({
      bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
      edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
      tile = true,
      tileSize = 32,
      edgeSize = 24,
      insets = { left = 6, right = 6, top = 6, bottom = 6 },
    })
  end

  local title = demoFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", demoFrame, "TOPLEFT", 16, -14)
  title:SetText("GAF Dev Showcase (/gaf demosc)")

  local closeBtn = CreateFrame("Button", nil, demoFrame, "UIPanelCloseButton")
  closeBtn:SetPoint("TOPRIGHT", demoFrame, "TOPRIGHT", -6, -6)

  local capBtn = CreateFrame("Button", nil, demoFrame, "UIPanelButtonTemplate")
  capBtn:SetSize(140, 22)
  capBtn:SetPoint("RIGHT", closeBtn, "LEFT", -6, 0)
  capBtn:SetText("Capture All PNGs")
  capBtn:SetScript("OnClick", function()
    if NS.StartDemoCapture then NS.StartDemoCapture() end
  end)

  demoRowsContainer = CreateFrame("Frame", nil, demoFrame)
  demoRowsContainer:SetPoint("TOPLEFT", demoFrame, "TOPLEFT", 12, -46)

  if _G.UISpecialFrames then
    table.insert(_G.UISpecialFrames, "GAFDemoShowcaseFrame")
  end

  demoFrame:Hide()
  return demoFrame
end

function NS.OpenDemoShowcase()
  ensureDemoFrame()
  rebuildDemoGrid()
  demoFrame:Show()
end

-- Mode B: Automated Screenshot Sequence (/gaf demosc capture)
local captureStage, captureCard, captureBg, captureQueue, captureIndex, captureActive
local capturePrevFormat, captureTimeoutTimer

local function finishDemoCapture(aborted)
  captureActive = false
  if captureTimeoutTimer and captureTimeoutTimer.Cancel then
    captureTimeoutTimer:Cancel()
    captureTimeoutTimer = nil
  end
  if captureStage then
    captureStage:UnregisterAllEvents()
    if captureCard then
      NS.UpdateMsgGlowGroup(captureCard._gGlow, false)
      NS.UpdateMsgGlowGroup(captureCard._fGlow, false)
    end
    captureStage:Hide()
  end
  if capturePrevFormat and _G.SetCVar then
    pcall(_G.SetCVar, "screenshotFormat", capturePrevFormat)
    capturePrevFormat = nil
  end
  local count = (_G.GAFStatusDB and _G.GAFStatusDB.demoCaptureManifest and #_G.GAFStatusDB.demoCaptureManifest) or 0
  if aborted then
    print("|cff00ccffGAF Demo:|r Capture aborted (" .. count .. " recorded).")
  else
    print("|cff00ccffGAF Demo:|r Capture finished (" .. count .. " variants). Run /reload then export_demosc_png.ps1.")
  end
end

local function stepDemoCapture()
  if not captureActive then return end
  captureIndex = captureIndex + 1
  local item = captureQueue[captureIndex]
  if not item then
    finishDemoCapture(false)
    return
  end

  captureBg:SetColorTexture(item.bd.r, item.bd.g, item.bd.b, 1.0)
  applyDemoVariant(captureCard, item.style.id, item.motion.id)

  C_Timer.After(0.30, function()
    if not captureActive then return end
    local left, bottom, width, height = captureCard:GetRect()
    local uiScale = UIParent:GetEffectiveScale() or 1
    local screenW, screenH = 1920, 1080
    if GetPhysicalScreenSize then
      screenW, screenH = GetPhysicalScreenSize()
    end

    _G.GAFStatusDB = _G.GAFStatusDB or {}
    _G.GAFStatusDB.demoCaptureManifest = _G.GAFStatusDB.demoCaptureManifest or {}
    table.insert(_G.GAFStatusDB.demoCaptureManifest, {
      filename = item.bd.id .. "-" .. item.style.id .. "-" .. item.motion.id .. ".png",
      backdrop = item.bd.id,
      style = item.style.id,
      motion = item.motion.id,
      left = left or 0,
      bottom = bottom or 0,
      width = width or 190,
      height = height or 28,
      uiScale = uiScale,
      screenW = screenW,
      screenH = screenH,
    })

    if captureTimeoutTimer and captureTimeoutTimer.Cancel then
      captureTimeoutTimer:Cancel()
    end
    captureTimeoutTimer = C_Timer.NewTimer(2.0, function()
      if captureActive then
        stepDemoCapture()
      end
    end)

    if _G.Screenshot then
      _G.Screenshot()
    elseif _G.TakeScreenshot then
      _G.TakeScreenshot()
    else
      finishDemoCapture(true)
    end
  end)
end

function NS.StartDemoCapture()
  if captureActive then return end
  if demoFrame and demoFrame:IsShown() then
    demoFrame:Hide()
  end

  if not captureStage then
    captureStage = CreateFrame("Frame", "GAFDemoCaptureStage", UIParent)
    captureStage:SetFrameStrata("FULLSCREEN_DIALOG")
    captureStage:SetSize(320, 120)
    captureStage:SetPoint("CENTER")

    captureBg = captureStage:CreateTexture(nil, "BACKGROUND")
    captureBg:SetAllPoints()

    captureCard = makePreviewCard(captureStage, 190, 28)
    captureCard:SetPoint("CENTER")

    captureStage:SetScript("OnEvent", function(_, event)
      if not captureActive then return end
      if event == "SCREENSHOT_SUCCEEDED" or event == "SCREENSHOT_FAILED" then
        if captureTimeoutTimer and captureTimeoutTimer.Cancel then
          captureTimeoutTimer:Cancel()
          captureTimeoutTimer = nil
        end
        stepDemoCapture()
      end
    end)
  end

  captureQueue = {}
  local styles = getStyleList()
  for _, bd in ipairs(BACKDROPS) do
    for _, st in ipairs(styles) do
      for _, m in ipairs(MOTIONS) do
        captureQueue[#captureQueue + 1] = { bd = bd, style = st, motion = m }
      end
    end
  end

  _G.GAFStatusDB = _G.GAFStatusDB or {}
  _G.GAFStatusDB.demoCaptureManifest = {}

  if _G.GetCVar and _G.SetCVar then
    capturePrevFormat = _G.GetCVar("screenshotFormat")
    if capturePrevFormat ~= "png" then
      pcall(_G.SetCVar, "screenshotFormat", "png")
    end
  end

  captureIndex = 0
  captureActive = true
  captureStage:RegisterEvent("SCREENSHOT_SUCCEEDED")
  captureStage:RegisterEvent("SCREENSHOT_FAILED")
  captureStage:Show()

  print("|cff00ccffGAF Demo:|r Capturing " .. #captureQueue .. " variants...")
  stepDemoCapture()
end
--@end-do-not-package@
