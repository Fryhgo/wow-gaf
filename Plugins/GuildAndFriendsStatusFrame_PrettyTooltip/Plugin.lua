local pairs, pcall, type = pairs, pcall, type
local CreateFrame = CreateFrame

local STYLE_ID = "prettytooltip"
local STYLE_LABEL = "PrettyTooltip"

local function getPrettyPalette()
  local db = type(_G.PrettyTooltipDB) == "table" and _G.PrettyTooltipDB or nil
  local alpha = (db and type(db.backdropAlpha) == "number") and db.backdropAlpha or 0.90
  local scale = (db and type(db.tooltipScale) == "number") and db.tooltipScale or 1.0
  return {
    bg = { r = 0.06, g = 0.055, b = 0.05, a = alpha },
    border = { r = 0.28, g = 0.23, b = 0.16, a = 0.95 },
    accent = { r = 0.96, g = 0.80, b = 0.35, a = 0.90 },
    title = { r = 0.96, g = 0.92, b = 0.84 },
    scale = scale,
  }
end

local function ensureTooltipChrome(tip)
  if tip._gafPrettyChrome then return tip._gafPrettyChrome end

  local chrome = {}
  local bg = tip:CreateTexture(nil, "BACKGROUND", nil, -8)
  bg:SetTexture("Interface\\Buttons\\WHITE8X8")
  bg:SetAllPoints(tip)
  if bg.SetSnapToPixelGrid then bg:SetSnapToPixelGrid(false) end
  if bg.SetTexelSnappingBias then bg:SetTexelSnappingBias(0) end
  chrome.bg = bg

  local function makeEdge()
    local e = tip:CreateTexture(nil, "BORDER", nil, 0)
    e:SetTexture("Interface\\Buttons\\WHITE8X8")
    if e.SetSnapToPixelGrid then e:SetSnapToPixelGrid(false) end
    if e.SetTexelSnappingBias then e:SetTexelSnappingBias(0) end
    return e
  end

  chrome.edges = {
    top = makeEdge(),
    bottom = makeEdge(),
    left = makeEdge(),
    right = makeEdge(),
  }

  local topBand = tip:CreateTexture(nil, "ARTWORK", nil, 1)
  topBand:SetTexture("Interface\\AddOns\\PrettyTooltip\\art\\band")
  topBand:SetPoint("TOPLEFT", tip, "TOPLEFT", 1, -1)
  topBand:SetPoint("TOPRIGHT", tip, "TOPRIGHT", -1, -1)
  topBand:SetHeight(24)
  topBand:SetAlpha(0.32)
  chrome.topBand = topBand

  tip._gafPrettyChrome = chrome
  return chrome
end

local function skinTooltip(tip)
  if not tip then return end
  local pal = getPrettyPalette()

  if tip.SetBackdrop then tip:SetBackdrop(nil) end
  if tip.NineSlice and tip.NineSlice.SetAlpha then
    tip.NineSlice:SetAlpha(0)
  end

  local chrome = ensureTooltipChrome(tip)
  chrome.bg:SetColorTexture(pal.bg.r, pal.bg.g, pal.bg.b, pal.bg.a)

  local e = chrome.edges
  for _, tex in pairs(e) do
    tex:Show()
    tex:SetColorTexture(pal.border.r, pal.border.g, pal.border.b, pal.border.a)
  end
  e.top:ClearAllPoints()
  e.top:SetPoint("TOPLEFT", tip, "TOPLEFT", 0, 0)
  e.top:SetPoint("TOPRIGHT", tip, "TOPRIGHT", 0, 0)
  e.top:SetHeight(1)

  e.bottom:ClearAllPoints()
  e.bottom:SetPoint("BOTTOMLEFT", tip, "BOTTOMLEFT", 0, 0)
  e.bottom:SetPoint("BOTTOMRIGHT", tip, "BOTTOMRIGHT", 0, 0)
  e.bottom:SetHeight(1)

  e.left:ClearAllPoints()
  e.left:SetPoint("TOPLEFT", tip, "TOPLEFT", 0, -1)
  e.left:SetPoint("BOTTOMLEFT", tip, "BOTTOMLEFT", 0, 1)
  e.left:SetWidth(1)

  e.right:ClearAllPoints()
  e.right:SetPoint("TOPRIGHT", tip, "TOPRIGHT", 0, -1)
  e.right:SetPoint("BOTTOMRIGHT", tip, "BOTTOMRIGHT", 0, 1)
  e.right:SetWidth(1)

  if tip.SetScale and pal.scale and pal.scale > 0 then
    pcall(tip.SetScale, tip, pal.scale)
  end

  local t1 = _G[tip:GetName() .. "TextLeft1"]
  if t1 and t1.SetTextColor then
    t1:SetTextColor(pal.title.r, pal.title.g, pal.title.b)
  end
end

local function applyPrettyBarStyle(elements)
  local frame = elements and elements.frame
  if not frame then return end
  local pal = getPrettyPalette()

  if elements.bg then
    elements.bg:Show()
    elements.bg:SetColorTexture(pal.bg.r, pal.bg.g, pal.bg.b, pal.bg.a)
  end

  local edges = elements.edges
  if edges then
    for _, t in pairs(edges) do
      t:Show()
      t:SetColorTexture(pal.border.r, pal.border.g, pal.border.b, pal.border.a)
    end
    edges.top:ClearAllPoints()
    edges.top:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    edges.top:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
    edges.top:SetHeight(1)

    edges.bottom:ClearAllPoints()
    edges.bottom:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
    edges.bottom:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
    edges.bottom:SetHeight(1)

    edges.left:ClearAllPoints()
    edges.left:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, -1)
    edges.left:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 1)
    edges.left:SetWidth(1)

    edges.right:ClearAllPoints()
    edges.right:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, -1)
    edges.right:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 1)
    edges.right:SetWidth(1)
  end
end

local function getPrettyAccent()
  local pal = getPrettyPalette()
  return pal.accent.r, pal.accent.g, pal.accent.b, pal.accent.a
end

local function initPlugin()
  local API = _G.GAFStatusAPI
  if not API or type(API.RegisterStyle) ~= "function" then return end

  API:RegisterStyle(STYLE_ID, STYLE_LABEL, applyPrettyBarStyle, getPrettyAccent)

  local isLoaded = (_G.C_AddOns and _G.C_AddOns.IsAddOnLoaded) or _G.IsAddOnLoaded
  local prettyLoaded = (type(_G.PrettyTooltipDB) == "table") or (isLoaded and isLoaded("PrettyTooltip"))
  if prettyLoaded and type(API.RegisterTooltipSkinner) == "function" then
    API:RegisterTooltipSkinner(skinTooltip)
  end
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function(self)
  self:UnregisterEvent("PLAYER_LOGIN")
  initPlugin()
end)
