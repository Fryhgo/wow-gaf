local pairs, pcall, type = pairs, pcall, type
local CreateFrame = CreateFrame

local STYLE_ID = "daylight"
local STYLE_LABEL = "DaylightUI (Live)"

local function getDaylightAPI()
  local dl = _G.DaylightUI
  local dApi = dl and dl.API
  if not dApi or dApi.major ~= 1 then return nil end
  return dApi
end

local function applyDaylightStyle(elements)
  local frame = elements and elements.frame
  if not frame then return end

  local dApi = getDaylightAPI()
  if dApi and type(dApi.Skin) == "function" then
    pcall(dApi.Skin, frame)
    pcall(function()
      if type(dApi.Accent) == "function" and elements.edges then
        local ar, ag, ab = dApi.Accent()
        if ar then
          for _, t in pairs(elements.edges) do
            t:Show()
            t:SetColorTexture(ar, ag, ab, 0.45)
          end
        end
      end
    end)
    return
  end

  -- Fallback soft minimal palette if DaylightUI is not loaded
  if elements.bg then
    elements.bg:Show()
    elements.bg:SetColorTexture(0.08, 0.09, 0.11, 0.84)
  end

  local edges = elements.edges
  if edges then
    for _, t in pairs(edges) do
      t:Show()
      t:SetColorTexture(0.24, 0.26, 0.30, 0.65)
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

local function getDaylightAccent()
  local dApi = getDaylightAPI()
  if dApi and type(dApi.Accent) == "function" then
    local ok, ar, ag, ab = pcall(dApi.Accent)
    if ok and ar and ag and ab then
      return ar, ag, ab, 0.90
    end
  end
  return nil
end

local function initPlugin()
  local API = _G.GAFStatusAPI
  if not API or type(API.RegisterStyle) ~= "function" then return end

  local dApi = getDaylightAPI()
  if dApi and type(dApi.For) == "function" then
    pcall(dApi.For, "GuildAndFriendsStatusFrame_DaylightUI")
  end

  API:RegisterStyle(STYLE_ID, STYLE_LABEL, applyDaylightStyle, getDaylightAccent)

  local isLoaded = (_G.C_AddOns and _G.C_AddOns.IsAddOnLoaded) or _G.IsAddOnLoaded
  local dlDetected = (dApi ~= nil) or (_G.DaylightUI ~= nil) or (isLoaded and isLoaded("DaylightUI"))
  if dlDetected and type(API.AutoSelectStyle) == "function" then
    API:AutoSelectStyle(STYLE_ID)
  elseif dlDetected and type(API.SetStyle) == "function" then
    API:SetStyle(STYLE_ID)
  end
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function(self)
  self:UnregisterEvent("PLAYER_LOGIN")
  initPlugin()
end)
