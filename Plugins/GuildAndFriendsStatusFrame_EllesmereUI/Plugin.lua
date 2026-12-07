local pairs, pcall, type = pairs, pcall, type
local CreateFrame = CreateFrame

local STYLE_ID = "ellesmere"
local STYLE_LABEL = "EllesmereUI (Live)"

local cachedS = nil

local function applyEllesmereStyle(elements)
  local frame = elements and elements.frame
  if not frame then return end

  local bgR, bgG, bgB, bgA = 0.03, 0.03, 0.04, 0.92
  local brR, brG, brB, brA = 0.14, 0.14, 0.16, 1.0

  if cachedS and type(cachedS) == "table" then
    pcall(function()
      if type(cachedS.GetPanelColor) == "function" then
        local r, g, b, a = cachedS.GetPanelColor()
        if r then bgR, bgG, bgB, bgA = r, g, b, a or bgA end
      end
      if type(cachedS.GetAccentColor) == "function" then
        local r, g, b = cachedS.GetAccentColor()
        if r then brR, brG, brB, brA = r, g, b, 0.45 end
      end
      if type(cachedS.GetFont) == "function" then
        local fontPath, outlineFlag = cachedS.GetFont()
        if fontPath then
          local curSz = 12
          if elements.guildText then
            local _, s = elements.guildText:GetFont()
            if s then curSz = s end
          end
          if elements.guildText then elements.guildText:SetFont(fontPath, curSz, outlineFlag or "") end
          if elements.friendsText then elements.friendsText:SetFont(fontPath, curSz, outlineFlag or "") end
        end
      end
    end)
  end

  if elements.bg then
    elements.bg:Show()
    elements.bg:SetColorTexture(bgR, bgG, bgB, bgA)
  end

  local edges = elements.edges
  if edges then
    for _, t in pairs(edges) do
      t:Show()
      t:SetColorTexture(brR, brG, brB, brA)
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

local function getEllesmereAccent()
  if cachedS and type(cachedS) == "table" and type(cachedS.GetAccentColor) == "function" then
    local ok, r, g, b = pcall(cachedS.GetAccentColor)
    if ok and r and g and b then
      return r, g, b, 0.90
    end
  end
  return nil
end

local function initPlugin()
  local API = _G.GAFStatusAPI
  if not API or type(API.RegisterStyle) ~= "function" then return end

  API:RegisterStyle(STYLE_ID, STYLE_LABEL, applyEllesmereStyle, getEllesmereAccent)

  local isLoaded = (_G.C_AddOns and _G.C_AddOns.IsAddOnLoaded) or _G.IsAddOnLoaded
  local elleDetected = (_G.EllesmereUI ~= nil) or (isLoaded and isLoaded("EllesmereUI"))

  if _G.EllesmereUI and type(_G.EllesmereUI.RegisterSkin) == "function" then
    _G.EllesmereUI.RegisterSkin("GuildAndFriendsStatusFrame_EllesmereUI", function(S)
      if not S or (type(S.IsEnabled) == "function" and not S.IsEnabled()) then
        return
      end
      cachedS = S
      if type(S.OnLooksChanged) == "function" then
        S.OnLooksChanged(function()
          if type(API.GetStyle) ~= "function" or API:GetStyle() == STYLE_ID then
            API:RefreshStyle()
          end
        end)
      end
      if type(API.AutoSelectStyle) == "function" then
        API:AutoSelectStyle(STYLE_ID)
      elseif type(API.SetStyle) == "function" then
        API:SetStyle(STYLE_ID)
      else
        API:RefreshStyle()
      end
    end)
  elseif elleDetected and type(API.AutoSelectStyle) == "function" then
    API:AutoSelectStyle(STYLE_ID)
  elseif elleDetected and type(API.SetStyle) == "function" then
    API:SetStyle(STYLE_ID)
  end
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function(self)
  self:UnregisterEvent("PLAYER_LOGIN")
  initPlugin()
end)
