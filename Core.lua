local ADDON_NAME, NS = ...

local pcall, type, tostring, tonumber, string, math = pcall, type, tostring, tonumber, string, math
local CreateFrame = CreateFrame
local InCombatLockdown = InCombatLockdown
local UIParent = UIParent

local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
local LEM = NS.LibEditMode or (LibStub and LibStub("LibEditMode", true))

local WHITE8X8 = "Interface\\Buttons\\WHITE8X8"
local CORNER_FILL_TEX = "Interface\\AddOns\\GuildAndFriendsStatusFrame\\Media\\corner_fill"
local CORNER_BORDER_TEX = "Interface\\AddOns\\GuildAndFriendsStatusFrame\\Media\\corner_border"
local BLIZZ_BACKDROP = {
  bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
  edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
  tile = true,
  tileEdge = true,
  tileSize = 16,
  edgeSize = 14,
  insets = { left = 3, right = 3, top = 3, bottom = 3 },
}

local frame, mainParts, guildMsgGlow, friendsMsgGlow, gl, fr, btnGuild, btnFriends
local pendingLayout, pendingPosLayout, pendingButtons, pendingVis
local updateQueued = false
local lastGuildRaw, lastFriendsRaw, lastColorSig, lastInGuild
local lastSeenSenders = { guild = {}, friends = {} }
local currentTargetAlpha
local eventFlashUntil = 0
local previewAlphaGen = 0
local msgGlowPreviewUntil = 0
local previewGlowGen = 0

local function shouldCountSender(channelKey, sender, guid)
  local mins = tonumber(NS.db and NS.db.seenFilterMinutes)
  if mins == nil then mins = NS.DEFAULTS.seenFilterMinutes or 5 end
  if mins <= 0 then return true end

  local key
  if guid and not (_G.issecretvalue and _G.issecretvalue(guid)) then
    key = tostring(guid)
  elseif sender and not (_G.issecretvalue and _G.issecretvalue(sender)) then
    key = tostring(sender)
  end
  if not key then return true end

  local now = _G.GetTime and _G.GetTime() or 0
  local bucket = lastSeenSenders[channelKey]
  local prev = bucket[key]
  if prev and (now - prev) < (mins * 60) then
    return false
  end
  bucket[key] = now
  return true
end

local function formatDurationFull(diffSec)
  local L = NS.L
  if diffSec >= 86400 then
    local d = math.floor(diffSec / 86400)
    return tostring(d) .. " " .. (d == 1 and L.DUR_DAY_SING or L.DUR_DAY_PLUR)
  elseif diffSec >= 3600 then
    local h = math.floor(diffSec / 3600)
    return tostring(h) .. " " .. (h == 1 and L.DUR_HOUR_SING or L.DUR_HOUR_PLUR)
  else
    local m = math.max(1, math.floor(diffSec / 60))
    return tostring(m) .. " " .. (m == 1 and L.DUR_MINUTE_SING or L.DUR_MINUTE_PLUR)
  end
end

local function checkLongAbsent(isGuild, sender, guid, channelLabel)
  if not NS.db then return false end
  local hrs = tonumber(NS.db.longAbsentHours)
  if hrs == nil then hrs = NS.DEFAULTS.longAbsentHours or 4 end

  local key
  if guid and not (_G.issecretvalue and _G.issecretvalue(guid)) then
    key = tostring(guid)
  elseif sender and not (_G.issecretvalue and _G.issecretvalue(sender)) then
    key = tostring(sender)
  end
  if not key then return false end

  local nowEpoch = _G.time and _G.time() or 0
  if nowEpoch <= 0 then return false end
  local rootDB = _G.GAFStatusDB or NS.db
  rootDB.seenTimestamps = rootDB.seenTimestamps or {}
  local prevEpoch = rootDB.seenTimestamps[key]
  rootDB.seenTimestamps[key] = nowEpoch

  if hrs > 0 and prevEpoch and (nowEpoch - prevEpoch) >= (hrs * 3600) then
    local durText = formatDurationFull(nowEpoch - prevEpoch)
    local dispName = "?"
    if sender and not (_G.issecretvalue and _G.issecretvalue(sender)) then
      dispName = (_G.Ambiguate and _G.Ambiguate(sender, "none")) or sender
    end
    if isGuild then
      NS.specialGuild = true
      NS.specialGuildName = dispName .. " (" .. durText .. ")"
    else
      NS.specialFriends = true
      NS.specialFriendsName = dispName .. " (" .. durText .. ")"
    end
    print(string.format(NS.L.MSG_LONG_ABSENT_WARN, dispName, channelLabel, durText))
    return true
  end
  return false
end

local function pxSize(units)
  if _G.PixelUtil and _G.PixelUtil.GetNearestPixelSize and frame then
    return _G.PixelUtil.GetNearestPixelSize(units, frame:GetEffectiveScale())
  end
  if GetPhysicalScreenSize and frame then
    local _, sh = GetPhysicalScreenSize()
    local eff = frame:GetEffectiveScale()
    if sh and sh > 0 and eff and eff > 0 then
      local onePx = 768 / (sh * eff)
      return math.max(onePx, math.floor(units / onePx + 0.5) * onePx)
    end
  end
  return units
end

local function rgbHex(c)
  local r = math.floor(math.max(0, math.min(1, c.r or 1)) * 255 + 0.5)
  local g = math.floor(math.max(0, math.min(1, c.g or 1)) * 255 + 0.5)
  local b = math.floor(math.max(0, math.min(1, c.b or 1)) * 255 + 0.5)
  return string.format("|cff%02x%02x%02x", r, g, b)
end

local function makePixelTex(parent, layer, subLevel, texPath)
  local t = parent:CreateTexture(nil, layer, nil, subLevel or 0)
  t:SetTexture(texPath or WHITE8X8)
  if t.SetSnapToPixelGrid then t:SetSnapToPixelGrid(false) end
  if t.SetTexelSnappingBias then t:SetTexelSnappingBias(0) end
  return t
end

local function setTexGroupShown(tbl, shown)
  if not tbl then return end
  for _, t in pairs(tbl) do
    t:SetShown(shown)
  end
end

local function hideFlatRoundedParts(parts)
  if not parts then return end
  if parts.bgTex then parts.bgTex:Hide() end
  if parts.bgTop then parts.bgTop:Hide() end
  if parts.bgBot then parts.bgBot:Hide() end
  if parts.bgMid then parts.bgMid:Hide() end
  if parts.btnSheen then parts.btnSheen:Hide() end
  if parts.btnInnerTop then parts.btnInnerTop:Hide() end
  if parts.btnInnerBot then parts.btnInnerBot:Hide() end
  setTexGroupShown(parts.cornerFills, false)
  setTexGroupShown(parts.cornerBorders, false)
  setTexGroupShown(parts.edges, false)
end

local function resolveCornerRadius(targetFrame, db)
  local mode = db.cornerMode or "none"
  if mode == "none" then return 0 end
  local w, h = targetFrame:GetWidth(), targetFrame:GetHeight()
  local maxR = math.max(0, math.floor(math.min(w, h) / 2))
  if mode == "auto" then
    local r = math.floor(math.min(w, h) * 0.12 + 0.5)
    return math.max(1, math.min(3, math.min(r, maxR)))
  end
  local r = math.floor(tonumber(db.cornerRadius) or 3)
  return math.max(0, math.min(16, math.min(r, maxR)))
end

local function getDisplayFlags()
  local mode = (NS.db and NS.db.displayMode) or "both"
  local inGuild = (IsInGuild and IsInGuild()) and true or false
  if mode == "friends" then
    return false, true
  elseif mode == "guild" then
    return true, false
  end
  return inGuild, true
end

NS.GetDisplayFlags = getDisplayFlags

local function applyDivider(targetFrame, parts, style, bc, showDividerOverride)
  local sep = parts and parts.centerSep
  if not sep or not NS.db then return end
  local showDiv = showDividerOverride
  if showDiv == nil then
    local showGuild, showFriends = getDisplayFlags()
    showDiv = showGuild and showFriends and (NS.db.showDivider ~= false)
  end
  if not showDiv then
    sep:Hide()
    return
  end
  sep:Show()
  sep:ClearAllPoints()
  sep:SetPoint("TOP", targetFrame, "TOP", 0, -4)
  sep:SetPoint("BOTTOM", targetFrame, "BOTTOM", 0, 4)
  sep:SetWidth(pxSize(1))
  if style == "blizzard" then
    sep:SetColorTexture(0.55, 0.55, 0.58, 0.45)
  else
    local c = bc or NS.DEFAULTS.borderColor
    sep:SetColorTexture(c.r, c.g, c.b, math.max(0.35, (c.a or 1) * 0.75))
  end
end

local function applyGlow(targetFrame, parts, db, r)
  local gf = parts and parts.glowFrame
  local gr = parts and parts.glowRings
  if not gf or not gr then return end
  if not (db and db.glowBorder) then
    gf:Hide()
    return
  end
  gf:Show()
  local gc = db.glowColor or NS.DEFAULTS.glowColor
  local ga = gc.a or 0.55
  local alphas = { 0.55 * ga, 0.25 * ga }
  local offsets = { 2, 4 }

  for idx, ring in ipairs(gr) do
    local off = pxSize(offsets[idx])
    local a = alphas[idx]
    local cR = (r > 0) and (r + offsets[idx]) or 0
    for _, t in pairs(ring.edges) do
      t:SetColorTexture(gc.r, gc.g, gc.b, a)
    end
    ring.edges.top:ClearAllPoints()
    ring.edges.top:SetPoint("TOPLEFT", targetFrame, "TOPLEFT", cR - off, off)
    ring.edges.top:SetPoint("TOPRIGHT", targetFrame, "TOPRIGHT", -cR + off, off)
    ring.edges.top:SetHeight(off)

    ring.edges.bottom:ClearAllPoints()
    ring.edges.bottom:SetPoint("BOTTOMLEFT", targetFrame, "BOTTOMLEFT", cR - off, -off)
    ring.edges.bottom:SetPoint("BOTTOMRIGHT", targetFrame, "BOTTOMRIGHT", -cR + off, -off)
    ring.edges.bottom:SetHeight(off)

    ring.edges.left:ClearAllPoints()
    ring.edges.left:SetPoint("TOPLEFT", targetFrame, "TOPLEFT", -off, -cR + off)
    ring.edges.left:SetPoint("BOTTOMLEFT", targetFrame, "BOTTOMLEFT", -off, cR - off)
    ring.edges.left:SetWidth(off)

    ring.edges.right:ClearAllPoints()
    ring.edges.right:SetPoint("TOPRIGHT", targetFrame, "TOPRIGHT", off, -cR + off)
    ring.edges.right:SetPoint("BOTTOMRIGHT", targetFrame, "BOTTOMRIGHT", off, cR - off)
    ring.edges.right:SetWidth(off)

    if cR > 0 then
      setTexGroupShown(ring.corners, true)
      for _, c in pairs(ring.corners) do
        c:SetSize(cR, cR)
        c:SetVertexColor(gc.r, gc.g, gc.b, a)
      end
      ring.corners.tl:ClearAllPoints(); ring.corners.tl:SetPoint("TOPLEFT", targetFrame, "TOPLEFT", -off, off)
      ring.corners.tr:ClearAllPoints(); ring.corners.tr:SetPoint("TOPRIGHT", targetFrame, "TOPRIGHT", off, off)
      ring.corners.bl:ClearAllPoints(); ring.corners.bl:SetPoint("BOTTOMLEFT", targetFrame, "BOTTOMLEFT", -off, -off)
      ring.corners.br:ClearAllPoints(); ring.corners.br:SetPoint("BOTTOMRIGHT", targetFrame, "BOTTOMRIGHT", off, -off)
    else
      setTexGroupShown(ring.corners, false)
    end
  end
end

local function applyInnerGlow(targetFrame, parts, db, inset, hide)
  local ig = parts and parts.innerGlowEdges
  if not ig then return end
  if hide or db.innerGlow ~= true then
    setTexGroupShown(ig, false)
    return
  end

  local gc = db.innerGlowColor or NS.DEFAULTS.innerGlowColor or { r = 0, g = 0, b = 0, a = 0.55 }
  local r, g, b = gc.r or 0, gc.g or 0, gc.b or 0
  local a = gc.a ~= nil and gc.a or 0.55
  if a <= 0 then
    setTexGroupShown(ig, false)
    return
  end

  local pad = math.max(0, inset or 0)
  local depth = math.max(4, math.min(10, math.floor(((targetFrame and targetFrame:GetHeight()) or 24) * 0.35 + 0.5)))

  setTexGroupShown(ig, true)
  ig.top:ClearAllPoints()
  ig.top:SetPoint("TOPLEFT", targetFrame, "TOPLEFT", pad, -pad)
  ig.top:SetPoint("TOPRIGHT", targetFrame, "TOPRIGHT", -pad, -pad)
  ig.top:SetHeight(depth)

  ig.bottom:ClearAllPoints()
  ig.bottom:SetPoint("BOTTOMLEFT", targetFrame, "BOTTOMLEFT", pad, pad)
  ig.bottom:SetPoint("BOTTOMRIGHT", targetFrame, "BOTTOMRIGHT", -pad, pad)
  ig.bottom:SetHeight(depth)

  ig.left:ClearAllPoints()
  ig.left:SetPoint("TOPLEFT", targetFrame, "TOPLEFT", pad, -pad)
  ig.left:SetPoint("BOTTOMLEFT", targetFrame, "BOTTOMLEFT", pad, pad)
  ig.left:SetWidth(depth)

  ig.right:ClearAllPoints()
  ig.right:SetPoint("TOPRIGHT", targetFrame, "TOPRIGHT", -pad, -pad)
  ig.right:SetPoint("BOTTOMRIGHT", targetFrame, "BOTTOMRIGHT", -pad, pad)
  ig.right:SetWidth(depth)

  if ig.top.SetGradient and _G.CreateColor then
    local cEdge = _G.CreateColor(r, g, b, a)
    local cZero = _G.CreateColor(r, g, b, 0)
    pcall(ig.top.SetGradient, ig.top, "VERTICAL", cZero, cEdge)
    pcall(ig.bottom.SetGradient, ig.bottom, "VERTICAL", cEdge, cZero)
    pcall(ig.left.SetGradient, ig.left, "HORIZONTAL", cEdge, cZero)
    pcall(ig.right.SetGradient, ig.right, "HORIZONTAL", cZero, cEdge)
  else
    for _, t in pairs(ig) do
      t:SetColorTexture(r, g, b, a * 0.35)
    end
  end
end

function NS.CreateSkinParts(targetFrame, opts)
  opts = opts or {}
  local strata = targetFrame:GetFrameStrata() or "LOW"
  local gf = CreateFrame("Frame", nil, targetFrame)
  gf:SetFrameStrata(strata)
  gf:SetFrameLevel(math.max(0, targetFrame:GetFrameLevel() - 1))
  gf:SetAllPoints(targetFrame)

  local function makeGlowCorner(texPath, x1, x2, y1, y2)
    local t = makePixelTex(gf, "BACKGROUND", -8, texPath)
    t:SetTexCoord(x1, x2, y1, y2)
    return t
  end

  local gr = {}
  for i = 1, 2 do
    gr[i] = {
      edges = {
        top = makePixelTex(gf, "BACKGROUND", -8, WHITE8X8),
        bottom = makePixelTex(gf, "BACKGROUND", -8, WHITE8X8),
        left = makePixelTex(gf, "BACKGROUND", -8, WHITE8X8),
        right = makePixelTex(gf, "BACKGROUND", -8, WHITE8X8),
      },
      corners = {
        tl = makeGlowCorner(CORNER_BORDER_TEX, 0, 1, 0, 1),
        tr = makeGlowCorner(CORNER_BORDER_TEX, 1, 0, 0, 1),
        bl = makeGlowCorner(CORNER_BORDER_TEX, 0, 1, 1, 0),
        br = makeGlowCorner(CORNER_BORDER_TEX, 1, 0, 1, 0),
      },
    }
  end

  local bgT = makePixelTex(targetFrame, "BACKGROUND", -8, WHITE8X8)
  bgT:SetAllPoints()

  local ig = {
    top = makePixelTex(targetFrame, "ARTWORK", 0, WHITE8X8),
    bottom = makePixelTex(targetFrame, "ARTWORK", 0, WHITE8X8),
    left = makePixelTex(targetFrame, "ARTWORK", 0, WHITE8X8),
    right = makePixelTex(targetFrame, "ARTWORK", 0, WHITE8X8),
  }
  setTexGroupShown(ig, false)

  local function makeCorner(texPath, point, x1, x2, y1, y2, layer, sub)
    local t = makePixelTex(targetFrame, layer, sub, texPath)
    t:SetPoint(point, targetFrame, point, 0, 0)
    t:SetTexCoord(x1, x2, y1, y2)
    return t
  end

  return {
    glowFrame = gf,
    glowRings = gr,
    bgTex = bgT,
    bgTop = makePixelTex(targetFrame, "BACKGROUND", -8, WHITE8X8),
    bgBot = makePixelTex(targetFrame, "BACKGROUND", -8, WHITE8X8),
    bgMid = makePixelTex(targetFrame, "BACKGROUND", -8, WHITE8X8),
    innerGlowEdges = ig,
    cornerFills = {
      tl = makeCorner(CORNER_FILL_TEX, "TOPLEFT", 0, 1, 0, 1, "BACKGROUND", -8),
      tr = makeCorner(CORNER_FILL_TEX, "TOPRIGHT", 1, 0, 0, 1, "BACKGROUND", -8),
      bl = makeCorner(CORNER_FILL_TEX, "BOTTOMLEFT", 0, 1, 1, 0, "BACKGROUND", -8),
      br = makeCorner(CORNER_FILL_TEX, "BOTTOMRIGHT", 1, 0, 1, 0, "BACKGROUND", -8),
    },
    cornerBorders = {
      tl = makeCorner(CORNER_BORDER_TEX, "TOPLEFT", 0, 1, 0, 1, "BORDER", 0),
      tr = makeCorner(CORNER_BORDER_TEX, "TOPRIGHT", 1, 0, 0, 1, "BORDER", 0),
      bl = makeCorner(CORNER_BORDER_TEX, "BOTTOMLEFT", 0, 1, 1, 0, "BORDER", 0),
      br = makeCorner(CORNER_BORDER_TEX, "BOTTOMRIGHT", 1, 0, 1, 0, "BORDER", 0),
    },
    edges = {
      top = makePixelTex(targetFrame, "BORDER", 0, WHITE8X8),
      bottom = makePixelTex(targetFrame, "BORDER", 0, WHITE8X8),
      left = makePixelTex(targetFrame, "BORDER", 0, WHITE8X8),
      right = makePixelTex(targetFrame, "BORDER", 0, WHITE8X8),
    },
    centerSep = opts.withDivider ~= false and makePixelTex(targetFrame, "ARTWORK", 1, WHITE8X8) or nil,
    btnSheen = makePixelTex(targetFrame, "BACKGROUND", -4, WHITE8X8),
    btnInnerTop = makePixelTex(targetFrame, "ARTWORK", 0, WHITE8X8),
    btnInnerBot = makePixelTex(targetFrame, "ARTWORK", 0, WHITE8X8),
    guildText = opts.guildText,
    friendsText = opts.friendsText,
  }
end

function NS.ApplyStyleToParts(targetFrame, parts, db, styleOverride, showDividerOverride)
  if not targetFrame or not parts or not db then return end
  local style = styleOverride or db.frameStyle or "blizzard"
  local bg = db.bgColor or NS.DEFAULTS.bgColor
  local bc = db.borderColor or NS.DEFAULTS.borderColor

  local custom = NS.CUSTOM_STYLES[style]
  if custom and type(custom.applyFn) == "function" then
    if targetFrame.SetBackdrop then targetFrame:SetBackdrop(nil) end
    hideFlatRoundedParts(parts)
    applyDivider(targetFrame, parts, style, bc, showDividerOverride)
    applyGlow(targetFrame, parts, db, 0)
    applyInnerGlow(targetFrame, parts, db, 0, true)
    pcall(custom.applyFn, {
      frame = targetFrame,
      bg = parts.bgTex,
      edges = parts.edges,
      guildText = parts.guildText,
      friendsText = parts.friendsText,
    }, db)
    return
  end

  if style == "blizzard" then
    hideFlatRoundedParts(parts)
    if targetFrame.SetBackdrop then
      targetFrame:SetBackdrop(BLIZZ_BACKDROP)
      targetFrame:SetBackdropColor(bg.r, bg.g, bg.b, bg.a)
      targetFrame:SetBackdropBorderColor(bc.r, bc.g, bc.b, bc.a)
    end
    applyDivider(targetFrame, parts, style, bc, showDividerOverride)
    applyGlow(targetFrame, parts, db, 4)
    applyInnerGlow(targetFrame, parts, db, 3, false)
    return
  end

  -- Dark Style & Dark Button (Sleek bevelled)
  if targetFrame.SetBackdrop then targetFrame:SetBackdrop(nil) end
  applyDivider(targetFrame, parts, style, bc, showDividerOverride)

  local r = resolveCornerRadius(targetFrame, db)
  applyGlow(targetFrame, parts, db, r)
  local bRaw = math.max(0, math.min(3, tonumber(db.borderSize) or 1))
  local bSize = bRaw > 0 and pxSize(bRaw) or 0
  applyInnerGlow(targetFrame, parts, db, bSize, false)

  if style == "darkbutton" then
    local inset = math.max(bSize, r > 0 and math.floor(r * 0.45) or 1)
    if parts.btnSheen then
      parts.btnSheen:Show()
      parts.btnSheen:ClearAllPoints()
      parts.btnSheen:SetPoint("TOPLEFT", targetFrame, "TOPLEFT", bSize, -bSize)
      parts.btnSheen:SetPoint("BOTTOMRIGHT", targetFrame, "BOTTOMRIGHT", -bSize, bSize)
      if parts.btnSheen.SetGradient and _G.CreateColor then
        pcall(parts.btnSheen.SetGradient, parts.btnSheen, "VERTICAL", _G.CreateColor(0, 0, 0, 0.22), _G.CreateColor(1, 1, 1, 0.06))
      else
        parts.btnSheen:SetColorTexture(1, 1, 1, 0.03)
      end
    end
    if parts.btnInnerTop then
      parts.btnInnerTop:Show()
      parts.btnInnerTop:ClearAllPoints()
      parts.btnInnerTop:SetPoint("TOPLEFT", targetFrame, "TOPLEFT", inset, -bSize)
      parts.btnInnerTop:SetPoint("TOPRIGHT", targetFrame, "TOPRIGHT", -inset, -bSize)
      parts.btnInnerTop:SetHeight(pxSize(1))
      parts.btnInnerTop:SetColorTexture(1, 1, 1, 0.10)
    end
    if parts.btnInnerBot then
      parts.btnInnerBot:Show()
      parts.btnInnerBot:ClearAllPoints()
      parts.btnInnerBot:SetPoint("BOTTOMLEFT", targetFrame, "BOTTOMLEFT", inset, bSize)
      parts.btnInnerBot:SetPoint("BOTTOMRIGHT", targetFrame, "BOTTOMRIGHT", -inset, bSize)
      parts.btnInnerBot:SetHeight(pxSize(1))
      parts.btnInnerBot:SetColorTexture(0, 0, 0, 0.45)
    end
  else
    if parts.btnSheen then parts.btnSheen:Hide() end
    if parts.btnInnerTop then parts.btnInnerTop:Hide() end
    if parts.btnInnerBot then parts.btnInnerBot:Hide() end
  end

  if r <= 0 then
    parts.bgTop:Hide()
    parts.bgBot:Hide()
    parts.bgMid:Hide()
    setTexGroupShown(parts.cornerFills, false)
    setTexGroupShown(parts.cornerBorders, false)
    parts.bgTex:Show()
    parts.bgTex:SetColorTexture(bg.r, bg.g, bg.b, bg.a)
  else
    parts.bgTex:Hide()
    parts.bgTop:Show()
    parts.bgBot:Show()
    parts.bgMid:Show()
    parts.bgTop:SetColorTexture(bg.r, bg.g, bg.b, bg.a)
    parts.bgBot:SetColorTexture(bg.r, bg.g, bg.b, bg.a)
    parts.bgMid:SetColorTexture(bg.r, bg.g, bg.b, bg.a)

    parts.bgTop:ClearAllPoints()
    parts.bgTop:SetPoint("TOPLEFT", targetFrame, "TOPLEFT", r, 0)
    parts.bgTop:SetPoint("TOPRIGHT", targetFrame, "TOPRIGHT", -r, 0)
    parts.bgTop:SetHeight(r)

    parts.bgBot:ClearAllPoints()
    parts.bgBot:SetPoint("BOTTOMLEFT", targetFrame, "BOTTOMLEFT", r, 0)
    parts.bgBot:SetPoint("BOTTOMRIGHT", targetFrame, "BOTTOMRIGHT", -r, 0)
    parts.bgBot:SetHeight(r)

    parts.bgMid:ClearAllPoints()
    parts.bgMid:SetPoint("TOPLEFT", targetFrame, "TOPLEFT", 0, -r)
    parts.bgMid:SetPoint("BOTTOMRIGHT", targetFrame, "BOTTOMRIGHT", 0, r)

    setTexGroupShown(parts.cornerFills, true)
    for _, t in pairs(parts.cornerFills) do
      t:SetSize(r, r)
      t:SetVertexColor(bg.r, bg.g, bg.b, bg.a)
    end
  end

  if bSize <= 0 then
    setTexGroupShown(parts.edges, false)
    setTexGroupShown(parts.cornerBorders, false)
    return
  end

  setTexGroupShown(parts.edges, true)
  for _, t in pairs(parts.edges) do
    t:SetColorTexture(bc.r, bc.g, bc.b, bc.a)
  end

  if r <= 0 then
    setTexGroupShown(parts.cornerBorders, false)
    parts.edges.top:ClearAllPoints()
    parts.edges.top:SetPoint("TOPLEFT", targetFrame, "TOPLEFT", 0, 0)
    parts.edges.top:SetPoint("TOPRIGHT", targetFrame, "TOPRIGHT", 0, 0)
    parts.edges.top:SetHeight(bSize)

    parts.edges.bottom:ClearAllPoints()
    parts.edges.bottom:SetPoint("BOTTOMLEFT", targetFrame, "BOTTOMLEFT", 0, 0)
    parts.edges.bottom:SetPoint("BOTTOMRIGHT", targetFrame, "BOTTOMRIGHT", 0, 0)
    parts.edges.bottom:SetHeight(bSize)

    parts.edges.left:ClearAllPoints()
    parts.edges.left:SetPoint("TOPLEFT", targetFrame, "TOPLEFT", 0, -bSize)
    parts.edges.left:SetPoint("BOTTOMLEFT", targetFrame, "BOTTOMLEFT", 0, bSize)
    parts.edges.left:SetWidth(bSize)

    parts.edges.right:ClearAllPoints()
    parts.edges.right:SetPoint("TOPRIGHT", targetFrame, "TOPRIGHT", 0, -bSize)
    parts.edges.right:SetPoint("BOTTOMRIGHT", targetFrame, "BOTTOMRIGHT", 0, bSize)
    parts.edges.right:SetWidth(bSize)
  else
    setTexGroupShown(parts.cornerBorders, true)
    for _, t in pairs(parts.cornerBorders) do
      t:SetSize(r, r)
      t:SetVertexColor(bc.r, bc.g, bc.b, bc.a)
    end

    parts.edges.top:ClearAllPoints()
    parts.edges.top:SetPoint("TOPLEFT", targetFrame, "TOPLEFT", r, 0)
    parts.edges.top:SetPoint("TOPRIGHT", targetFrame, "TOPRIGHT", -r, 0)
    parts.edges.top:SetHeight(bSize)

    parts.edges.bottom:ClearAllPoints()
    parts.edges.bottom:SetPoint("BOTTOMLEFT", targetFrame, "BOTTOMLEFT", r, 0)
    parts.edges.bottom:SetPoint("BOTTOMRIGHT", targetFrame, "BOTTOMRIGHT", -r, 0)
    parts.edges.bottom:SetHeight(bSize)

    parts.edges.left:ClearAllPoints()
    parts.edges.left:SetPoint("TOPLEFT", targetFrame, "TOPLEFT", 0, -r)
    parts.edges.left:SetPoint("BOTTOMLEFT", targetFrame, "BOTTOMLEFT", 0, r)
    parts.edges.left:SetWidth(bSize)

    parts.edges.right:ClearAllPoints()
    parts.edges.right:SetPoint("TOPRIGHT", targetFrame, "TOPRIGHT", 0, -r)
    parts.edges.right:SetPoint("BOTTOMRIGHT", targetFrame, "BOTTOMRIGHT", 0, r)
    parts.edges.right:SetWidth(bSize)
  end
end

function NS.ApplySkin()
  if not frame or not mainParts or not NS.db then return end
  NS.ApplyStyleToParts(frame, mainParts, NS.db)
end

local function getFadeSmoothDurations()
  local mode = NS.db and NS.db.fadeSmoothness or "smooth"
  if mode == "fast" then
    return 0.15, 0.25, 0.65
  elseif mode == "ultra" then
    return 0.55, 0.85, 1.35
  end
  return 0.30, 0.50, 0.95
end

local function setAlertEdgesColor(edgeTbl, r, gCol, b, a)
  if not edgeTbl then return end
  for _, t in pairs(edgeTbl) do
    t:SetColorTexture(r, gCol, b, a)
  end
end

local function setAlertEdgesShown(edgeTbl, shown)
  if not edgeTbl then return end
  for _, t in pairs(edgeTbl) do
    t:SetShown(shown)
  end
end

local function setAlertInnerGradient(edgeTbl, r, gCol, b, a)
  if not edgeTbl then return end
  if _G.CreateColor and edgeTbl.top.SetGradient then
    local cOn = _G.CreateColor(r, gCol, b, a)
    local cOff = _G.CreateColor(r, gCol, b, 0)
    edgeTbl.top:SetColorTexture(1, 1, 1, 1)
    edgeTbl.bottom:SetColorTexture(1, 1, 1, 1)
    edgeTbl.left:SetColorTexture(1, 1, 1, 1)
    edgeTbl.right:SetColorTexture(1, 1, 1, 1)
    pcall(edgeTbl.top.SetGradient, edgeTbl.top, "VERTICAL", cOff, cOn)
    pcall(edgeTbl.bottom.SetGradient, edgeTbl.bottom, "VERTICAL", cOn, cOff)
    pcall(edgeTbl.left.SetGradient, edgeTbl.left, "HORIZONTAL", cOn, cOff)
    pcall(edgeTbl.right.SetGradient, edgeTbl.right, "HORIZONTAL", cOff, cOn)
  else
    setAlertEdgesColor(edgeTbl, r, gCol, b, a * 0.45)
  end
end

local function stopIridescent(g)
  if g and g:GetScript("OnUpdate") then
    g:SetScript("OnUpdate", nil)
  end
end

local function updateOneMsgGlow(g, active, r, gCol, b, a, styleOverride, opacityOverride)
  if not g then return end
  if not active then
    stopIridescent(g)
    if g.ag and g.ag:IsPlaying() then
      g.ag:Stop()
    end
    g:Hide()
    return
  end

  local db = NS.db
  local style = styleOverride or (db and db.msgGlowStyle) or "bottom"
  local op = math.max(0.10, math.min(1.0, tonumber(opacityOverride or (db and db.msgGlowOpacity)) or 0.65))
  local effA = a * op
  local _, _, animDur = getFadeSmoothDurations()
  if g.anim and g.anim.SetDuration then
    g.anim:SetDuration(animDur)
  end

  g.line:Hide()
  g.fade:Hide()
  if g.fade.SetBlendMode then g.fade:SetBlendMode("BLEND") end
  setAlertEdgesShown(g.borderEdges, false)
  setAlertEdgesShown(g.innerEdges, false)
  stopIridescent(g)

  if style == "inner" then
    setAlertEdgesShown(g.innerEdges, true)
    setAlertInnerGradient(g.innerEdges, r, gCol, b, effA * 0.55)
  elseif style == "iridescent" then
    g.fade:ClearAllPoints()
    g.fade:SetAllPoints(g)
    g.fade:Show()
    local elapsed = 0
    local function paintIridescent(phase)
      local r1 = 0.45 + 0.40 * math.sin(phase)
      local g1 = 0.60 + 0.30 * math.sin(phase + 2.09)
      local b1 = 0.70 + 0.25 * math.sin(phase + 4.18)
      local r2 = 0.45 + 0.40 * math.sin(phase + 1.57)
      local g2 = 0.60 + 0.30 * math.sin(phase + 3.66)
      local b2 = 0.70 + 0.25 * math.sin(phase + 5.75)
      if _G.CreateColor and g.fade.SetGradient then
        g.fade:SetColorTexture(1, 1, 1, 1)
        pcall(g.fade.SetGradient, g.fade, "HORIZONTAL",
          _G.CreateColor(r1, g1, b1, effA * 0.32),
          _G.CreateColor(r2, g2, b2, effA * 0.32))
      else
        g.fade:SetColorTexture(r1, g1, b1, effA * 0.26)
      end
    end
    paintIridescent(0)
    g:SetScript("OnUpdate", function(_, dt)
      elapsed = elapsed + dt
      if elapsed < 0.05 then return end
      elapsed = 0
      local t = (_G.GetTime and _G.GetTime() or 0) * 1.4
      paintIridescent(t)
    end)
  elseif style == "border" then
    setAlertEdgesShown(g.borderEdges, true)
    setAlertEdgesColor(g.borderEdges, r, gCol, b, effA * 0.85)
  elseif style == "breath" then
    g.fade:ClearAllPoints()
    g.fade:SetAllPoints(g)
    if g.fade.SetBlendMode then g.fade:SetBlendMode("ADD") end
    g.fade:Show()
    if _G.CreateColor and g.fade.SetGradient then
      local cTop = _G.CreateColor(r, gCol, b, effA * 0.20)
      local cMid = _G.CreateColor(r, gCol, b, effA * 0.42)
      g.fade:SetColorTexture(1, 1, 1, 1)
      pcall(g.fade.SetGradient, g.fade, "VERTICAL", cMid, cTop)
    else
      g.fade:SetColorTexture(r, gCol, b, effA * 0.36)
    end
  else
    -- Default: "bottom"
    g.line:Show()
    g.fade:Show()
    g.fade:ClearAllPoints()
    g.fade:SetPoint("BOTTOMLEFT", g.line, "TOPLEFT", 0, 0)
    g.fade:SetPoint("BOTTOMRIGHT", g.line, "TOPRIGHT", 0, 0)
    g.fade:SetHeight(6)
    g.line:SetColorTexture(r, gCol, b, effA)
    if _G.CreateColor and g.fade.SetGradient then
      g.fade:SetColorTexture(1, 1, 1, 1)
      pcall(g.fade.SetGradient, g.fade, "VERTICAL", _G.CreateColor(r, gCol, b, effA * 0.45), _G.CreateColor(r, gCol, b, 0))
    else
      g.fade:SetColorTexture(r, gCol, b, effA * 0.22)
    end
  end

  g:Show()
  if g.ag and not g.ag:IsPlaying() then
    g.ag:Play()
  end
end

function NS.UpdateMsgGlowGroup(g, active, r, gCol, b, a, styleOverride, opacityOverride)
  updateOneMsgGlow(g, active, r, gCol, b, a, styleOverride, opacityOverride)
end

function NS.ResolveMsgGlowColor(db, styleOverride)
  local mc = (db and db.msgGlowColor) or NS.DEFAULTS.msgGlowColor
  local r, gCol, b, a = mc.r or 1.0, mc.g or 0.60, mc.b or 0.0, mc.a or 0.90
  local style = styleOverride or (db and db.frameStyle)
  local custom = style and NS.CUSTOM_STYLES[style]
  if custom and type(custom.accentFn) == "function" then
    local ok, ar, ag, ab, aa = pcall(custom.accentFn)
    if ok and ar and ag and ab then
      r, gCol, b, a = ar, ag, ab, aa or a
    end
  end
  return r, gCol, b, a
end

local function hasActiveGuildMsg()
  local mode = NS.db and NS.db.guildMsgMode or "both"
  if mode == "since_sent" then
    return (NS.sinceSentGuild or 0) > 0
  elseif mode == "both" then
    return (NS.unreadGuild or 0) > 0 or (NS.sinceSentGuild or 0) > 0
  end
  return (NS.unreadGuild or 0) > 0
end

local function applyMsgGlow()
  local db = NS.db
  local enabled = not db or db.msgGlowEnabled ~= false
  local r, gCol, b, a = NS.ResolveMsgGlowColor(db)
  local previewing = msgGlowPreviewUntil > (_G.GetTime and _G.GetTime() or 0)
  local showGuild, showFriends = getDisplayFlags()
  local gActive = hasActiveGuildMsg()
  if NS.specialGuild then
    updateOneMsgGlow(guildMsgGlow, showGuild and enabled and (gActive or previewing), 0.0, 1.0, 0.80, 0.95)
  else
    updateOneMsgGlow(guildMsgGlow, showGuild and enabled and (gActive or previewing), r, gCol, b, a)
  end
  if NS.specialFriends then
    updateOneMsgGlow(friendsMsgGlow, showFriends and enabled and ((NS.unreadFriends or 0) > 0 or previewing), 0.0, 1.0, 0.80, 0.95)
  else
    updateOneMsgGlow(friendsMsgGlow, showFriends and enabled and ((NS.unreadFriends or 0) > 0 or previewing), r, gCol, b, a)
  end
end

function NS.PreviewMsgGlow()
  local now = _G.GetTime and _G.GetTime() or 0
  msgGlowPreviewUntil = now + 2.5
  previewGlowGen = previewGlowGen + 1
  local gen = previewGlowGen
  applyMsgGlow()
  if _G.C_Timer and _G.C_Timer.After then
    _G.C_Timer.After(2.55, function()
      if previewGlowGen == gen then
        applyMsgGlow()
      end
    end)
  end
end

function NS.PreviewAlpha(val)
  if not frame then return end
  local target = math.max(0, math.min(1, tonumber(val) or 1.0))
  frame:SetScript("OnUpdate", nil)
  frame:SetAlpha(target)
  currentTargetAlpha = target
  previewAlphaGen = previewAlphaGen + 1
  local gen = previewAlphaGen
  if _G.C_Timer and _G.C_Timer.After then
    _G.C_Timer.After(2.0, function()
      if previewAlphaGen == gen then
        currentTargetAlpha = nil
        NS.ApplyAlpha(false)
      end
    end)
  end
end

function NS.ApplyAlpha(immediate)
  if not frame or not NS.db then return end
  local db = NS.db
  local inEdit = LEM and LEM.IsInEditMode and LEM:IsInEditMode()
  local isHovered = (btnGuild and btnGuild:IsMouseOver()) or (btnFriends and btnFriends:IsMouseOver())
  local hasMsgAlert = hasActiveGuildMsg() or (NS.unreadFriends or 0) > 0 or NS.specialGuild or NS.specialFriends
  local now = _G.GetTime and _G.GetTime() or 0
  local hasEventAlert = eventFlashUntil > now

  local target
  if inEdit then
    target = 1.0
  elseif isHovered then
    target = tonumber(db.hoverAlpha)
    if target == nil then target = 1.0 end
  elseif hasMsgAlert or hasEventAlert then
    target = tonumber(db.alertAlpha)
    if target == nil then target = 1.0 end
  else
    target = tonumber(db.idleAlpha)
    if target == nil then target = 1.0 end
  end
  target = math.max(0, math.min(1, target))

  if immediate then
    frame:SetScript("OnUpdate", nil)
    frame:SetAlpha(target)
    currentTargetAlpha = target
    return
  end
  if currentTargetAlpha == target then return end
  currentTargetAlpha = target

  local startA = frame:GetAlpha() or 1
  if math.abs(startA - target) < 0.01 then
    frame:SetScript("OnUpdate", nil)
    frame:SetAlpha(target)
    return
  end
  local inDur, outDur = getFadeSmoothDurations()
  local elapsed = 0
  local dur = (target > startA) and inDur or outDur
  frame:SetScript("OnUpdate", function(self, dt)
    elapsed = elapsed + dt
    local p = math.min(1, elapsed / dur)
    local eased = p * p * (3 - 2 * p)
    self:SetAlpha(startA + (target - startA) * eased)
    if p >= 1 then
      self:SetScript("OnUpdate", nil)
      self:SetAlpha(target)
    end
  end)
end

local function triggerEventFlash()
  local now = _G.GetTime and _G.GetTime() or 0
  eventFlashUntil = now + 4.0
  NS.ApplyAlpha(false)
  if _G.C_Timer and _G.C_Timer.After then
    _G.C_Timer.After(4.05, function()
      NS.ApplyAlpha(false)
    end)
  end
end

local lastFace, lastSize, lastOutline
function NS.GetActiveFontInfo()
  local style = NS.db and NS.db.frameStyle
  local managedBy = (style == "ellesmere" and "EllesmereUI") or (style == "daylight" and "DaylightUI") or nil
  if not managedBy then return false, nil end

  local activeFace = gl and gl.GetFont and gl:GetFont()
  if not activeFace or activeFace == "" then
    return true, managedBy
  end

  local normActive = string.lower(activeFace:gsub("/", "\\"))
  local displayName
  if LSM and LSM.HashTable then
    local fonts = LSM:HashTable("font")
    if type(fonts) == "table" then
      for name, path in pairs(fonts) do
        if type(path) == "string" and string.lower(path:gsub("/", "\\")) == normActive then
          displayName = name
          break
        end
      end
    end
  end
  if not displayName then
    displayName = activeFace:match("([^\\/]+)%.[^%.]+$") or activeFace
  end
  return true, displayName .. " (" .. managedBy .. ")"
end

function NS.ApplyFont()
  if not gl or not fr or not NS.db then return end
  local db = NS.db
  local face = (LSM and LSM.Fetch and LSM:Fetch("font", db.font or "Friz Quadrata TT", true))
    or _G.STANDARD_TEXT_FONT
    or "Fonts\\FRIZQT__.TTF"
  local size = math.max(8, math.min(24, tonumber(db.fontSize) or 12))
  local outline = db.fontOutline or ""

  local isCustom = NS.CUSTOM_STYLES[db.frameStyle or "flat"] ~= nil
  if isCustom or face ~= lastFace or size ~= lastSize or outline ~= lastOutline then
    lastFace, lastSize, lastOutline = face, size, outline
    gl:SetFont(face, size, outline)
    fr:SetFont(face, size, outline)
  end

  local sa = (db.fontShadow ~= false) and 1 or 0
  gl:SetShadowColor(0, 0, 0, sa)
  gl:SetShadowOffset(1, -1)
  fr:SetShadowColor(0, 0, 0, sa)
  fr:SetShadowOffset(1, -1)

  if isCustom and NS.ApplySkin then
    lastFace, lastSize, lastOutline = nil, nil, nil
    NS.ApplySkin()
  end

  if NS.UpdateText then
    NS.UpdateText(true)
  elseif db.autoSize ~= false then
    NS.ApplyLayout()
  end
end

local function computeAutoSize()
  if not gl or not fr or not NS.db then return nil, nil end
  local fontSize = math.max(8, math.min(24, tonumber(NS.db.fontSize) or 12))
  local padX = math.max(8, math.floor(fontSize * 0.9 + 0.5))
  local padY = math.max(8, math.floor(fontSize * 0.9 + 0.5))
  local extraChar = math.max(8, math.floor(fontSize * 0.85 + 0.5))
  local gw = (gl.GetUnboundedStringWidth and gl:GetUnboundedStringWidth()) or gl:GetStringWidth() or 40
  local fw = (fr.GetUnboundedStringWidth and fr:GetUnboundedStringWidth()) or fr:GetStringWidth() or 40
  local showGuild, showFriends = getDisplayFlags()
  local autoW
  if showGuild and showFriends then
    local colW = math.max(gw, fw) + extraChar + padX * 2
    autoW = math.max(60, math.min(450, math.floor(colW * 2 + 6 + 0.5)))
  elseif showGuild then
    autoW = math.max(60, math.min(450, math.floor(gw + extraChar + padX * 2 + 0.5)))
  else
    autoW = math.max(60, math.min(450, math.floor(fw + extraChar + padX * 2 + 0.5)))
  end
  local autoH = math.max(16, math.min(60, math.floor(fontSize + padY + 0.5)))
  return autoW, autoH
end

function NS.ApplyLayout()
  if not frame or not NS.db then return end
  if InCombatLockdown() then
    pendingLayout = true
    return
  end
  local db = NS.db
  local w, h
  if db.autoSize ~= false then
    w, h = computeAutoSize()
  end
  w = math.max(60, math.min(450, tonumber(w or db.width) or 190))
  h = math.max(16, math.min(60, tonumber(h or db.height) or 24))
  local s = math.max(0.5, math.min(2.0, tonumber(db.scale) or 1.0))
  frame:SetSize(w, h)
  frame:SetScale(s)
  NS.ApplySkin()
end

function NS.ApplyPosition(layoutName)
  if not frame or not NS.db then return end
  if InCombatLockdown() then
    pendingPosLayout = layoutName or "Default"
    return
  end
  local pos = NS.GetLayoutPos(layoutName)
  frame:ClearAllPoints()
  frame:SetPoint(pos.point, UIParent, pos.point, pos.x, pos.y)
end

NS.unreadGuild = 0
NS.sinceSentGuild = 0
NS.unreadFriends = 0
NS.specialGuild = false
NS.specialFriends = false

local function formatBadge(count, isOrange, isSpecial)
  if not (NS.db and NS.db.showUnread ~= false) or not count or count <= 0 then
    return ""
  end
  local hex
  if isSpecial then
    hex = "|cff00ffcc"
  elseif isOrange then
    hex = rgbHex((NS.db and NS.db.sinceSentColor) or NS.DEFAULTS.sinceSentColor)
  else
    hex = rgbHex((NS.db and NS.db.unreadColor) or NS.DEFAULTS.unreadColor)
  end
  if count == 1 then
    return " " .. hex .. (isSpecial and "*" or "!") .. "|r"
  end
  return " " .. hex .. tostring(count) .. (isSpecial and "*" or "") .. "|r"
end

local function applyGuildPresence()
  if not frame then return end
  local showGuild, showFriends = getDisplayFlags()
  local both = showGuild and showFriends
  if gl and fr then
    if both then
      gl:Show()
      gl:ClearAllPoints()
      gl:SetPoint("TOPLEFT", frame, "TOPLEFT", 2, 0)
      gl:SetPoint("BOTTOMRIGHT", frame, "BOTTOM", -2, 0)
      fr:Show()
      fr:ClearAllPoints()
      fr:SetPoint("TOPLEFT", frame, "TOP", 2, 0)
      fr:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -2, 0)
    elseif showGuild then
      gl:Show()
      gl:ClearAllPoints()
      gl:SetPoint("TOPLEFT", frame, "TOPLEFT", 2, 0)
      gl:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -2, 0)
      fr:Hide()
    else
      gl:Hide()
      fr:Show()
      fr:ClearAllPoints()
      fr:SetPoint("TOPLEFT", frame, "TOPLEFT", 2, 0)
      fr:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -2, 0)
    end
  end
  if guildMsgGlow then
    guildMsgGlow:ClearAllPoints()
    if both then
      guildMsgGlow:SetPoint("TOPLEFT", frame, "TOPLEFT", 2, -2)
      guildMsgGlow:SetPoint("BOTTOMRIGHT", frame, "BOTTOM", -1, 2)
    else
      guildMsgGlow:SetPoint("TOPLEFT", frame, "TOPLEFT", 2, -2)
      guildMsgGlow:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -2, 2)
    end
  end
  if friendsMsgGlow then
    friendsMsgGlow:ClearAllPoints()
    if both then
      friendsMsgGlow:SetPoint("TOPLEFT", frame, "TOP", 1, -2)
      friendsMsgGlow:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -2, 2)
    else
      friendsMsgGlow:SetPoint("TOPLEFT", frame, "TOPLEFT", 2, -2)
      friendsMsgGlow:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -2, 2)
    end
  end
  if btnGuild and btnFriends then
    if InCombatLockdown() then
      pendingButtons = true
    else
      if both then
        btnGuild:Show()
        btnGuild:ClearAllPoints()
        btnGuild:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
        btnGuild:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
        btnGuild:SetPoint("RIGHT", frame, "CENTER", 0, 0)
        btnFriends:Show()
        btnFriends:ClearAllPoints()
        btnFriends:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
        btnFriends:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
        btnFriends:SetPoint("LEFT", frame, "CENTER", 0, 0)
      elseif showGuild then
        btnGuild:Show()
        btnGuild:ClearAllPoints()
        btnGuild:SetAllPoints(frame)
        btnFriends:Hide()
      else
        btnGuild:Hide()
        btnFriends:Show()
        btnFriends:ClearAllPoints()
        btnFriends:SetAllPoints(frame)
      end
    end
  end
  local sig = (showGuild and "1" or "0") .. (showFriends and "1" or "0")
  if lastInGuild ~= sig then
    lastInGuild = sig
    NS.ApplySkin()
  end
end

function NS.UpdateText(force)
  if not gl or not fr or not NS.db then return end
  applyGuildPresence()
  local L = NS.L
  local lc = NS.db.labelColor or NS.DEFAULTS.labelColor
  local cc = NS.db.countColor or NS.DEFAULTS.countColor
  local uc = NS.db.unreadColor or NS.DEFAULTS.unreadColor
  local sc = NS.db.sinceSentColor or NS.DEFAULTS.sinceSentColor
  local showU = NS.db.showUnread ~= false
  local guildMode = NS.db.guildMsgMode or "both"
  local compact = NS.db.compactLabels == true
  local colorSig = (lc.r or 1) .. "," .. (lc.g or 1) .. "," .. (lc.b or 1) .. "|"
    .. (cc.r or 1) .. "," .. (cc.g or 1) .. "," .. (cc.b or 1) .. "|"
    .. (uc.r or 1) .. "," .. (uc.g or 0.33) .. "," .. (uc.b or 0.33) .. "|"
    .. (sc.r or 1) .. "," .. (sc.g or 0.60) .. "," .. (sc.b or 0) .. "|"
    .. (showU and "1" or "0") .. "|" .. guildMode .. "|" .. (compact and "1" or "0")
  local colorChanged = force or (colorSig ~= lastColorSig)
  if colorChanged then lastColorSig = colorSig end

  local gLbl = compact and L.GUILD_SHORT or L.GUILD
  local fLbl = compact and L.FRIENDS_SHORT or L.FRIENDS

  local okg, _, online = pcall(GetNumGuildMembers)
  local guildVal = (okg and IsInGuild and IsInGuild()) and tostring(online or 0) or L.NONE
  local gKey = guildVal .. "|" .. tostring(NS.unreadGuild) .. "|" .. tostring(NS.sinceSentGuild or 0) .. "|" .. (NS.specialGuild and "1" or "0")
  if colorChanged or gKey ~= lastGuildRaw then
    lastGuildRaw = gKey
    local gBadge
    if guildMode == "since_sent" then
      gBadge = formatBadge(NS.sinceSentGuild, true, NS.specialGuild)
    elseif guildMode == "both" then
      gBadge = formatBadge(NS.unreadGuild, false, NS.specialGuild) .. formatBadge(NS.sinceSentGuild, true, false)
    else
      gBadge = formatBadge(NS.unreadGuild, false, NS.specialGuild)
    end
    gl:SetText(rgbHex(lc) .. gLbl .. "|r  " .. rgbHex(cc) .. guildVal .. "|r" .. gBadge)
  end

  local okf, nf = pcall(function() return C_FriendList and C_FriendList.GetNumOnlineFriends and C_FriendList.GetNumOnlineFriends() end)
  local okb, _, nb = pcall(BNGetNumFriends)
  local total = (okf and tonumber(nf) or 0) + (okb and tonumber(nb) or 0)
  local fKey = tostring(total) .. "|" .. tostring(NS.unreadFriends) .. "|" .. (NS.specialFriends and "1" or "0")
  if colorChanged or fKey ~= lastFriendsRaw then
    lastFriendsRaw = fKey
    fr:SetText(rgbHex(lc) .. fLbl .. "|r  " .. rgbHex(cc) .. tostring(total) .. "|r"
      .. formatBadge(NS.unreadFriends, false, NS.specialFriends))
  end
  applyMsgGlow()
  if NS.db.autoSize ~= false then
    NS.ApplyLayout()
  end
  NS.ApplyAlpha(false)
end

function NS.ApplyVisibility()
  if not frame or not NS.db then return end
  if InCombatLockdown() then
    pendingVis = true
    return
  end
  pendingVis = false
  frame:SetShown(NS.db.enabled ~= false)
end

function NS.RefreshAll()
  NS.ApplyVisibility()
  NS.ApplyLayout()
  NS.ApplySkin()
  NS.ApplyFont()
  NS.UpdateText(true)
  applyMsgGlow()
  if NS.db.autoSize ~= false then
    NS.ApplyLayout()
  end
  NS.ApplyAlpha(false)
  if NS.RefreshOptionsPanel and NS.optionsPanel and NS.optionsPanel:IsShown() then
    NS.RefreshOptionsPanel()
  end
end

function NS.TestMessages()
  NS.unreadGuild = (NS.unreadGuild or 0) + 1
  NS.sinceSentGuild = (NS.sinceSentGuild or 0) + 1
  NS.unreadFriends = (NS.unreadFriends or 0) + 1
  NS.UpdateText(true)
  local hello = NS.GetGreeting and NS.GetGreeting("GUILD_GREET_HELLO") or NS.L.GUILD_GREET_HELLO
  local bye = NS.GetGreeting and NS.GetGreeting("GUILD_GREET_BYE") or NS.L.GUILD_GREET_BYE
  print(string.format(NS.L.MSG_TEST_PREVIEW, NS.unreadGuild, NS.unreadFriends, hello, bye))
end

function NS.ResetTestMessages()
  NS.unreadGuild = 0
  NS.sinceSentGuild = 0
  NS.unreadFriends = 0
  NS.specialGuild = false
  NS.specialFriends = false
  NS.specialGuildName = nil
  NS.specialFriendsName = nil
  if _G.wipe then
    _G.wipe(lastSeenSenders.guild)
    _G.wipe(lastSeenSenders.friends)
  else
    lastSeenSenders.guild = {}
    lastSeenSenders.friends = {}
  end
  NS.UpdateText(true)
  print(NS.L.MSG_TEST_RESET)
end

local function queueTextUpdate()
  if updateQueued then return end
  updateQueued = true
  C_Timer.After(0, function()
    updateQueued = false
    NS.UpdateText(false)
  end)
end

local function clearGuildCount()
  if (NS.unreadGuild or 0) > 0 or (NS.sinceSentGuild or 0) > 0 or NS.specialGuild then
    NS.unreadGuild = 0
    NS.sinceSentGuild = 0
    NS.specialGuild = false
    NS.specialGuildName = nil
    queueTextUpdate()
  end
end

local function clearFriendsCount()
  if NS.unreadFriends > 0 or NS.specialFriends then
    NS.unreadFriends = 0
    NS.specialFriends = false
    NS.specialFriendsName = nil
    queueTextUpdate()
  end
end

local function buildClickButtons()
  if btnGuild or not frame then return end
  if InCombatLockdown() then
    pendingButtons = true
    return
  end
  pendingButtons = false

  local function makeHalf(name, side, target, onEnterFn)
    local b = CreateFrame("Button", name, frame, "SecureActionButtonTemplate")
    b:SetFrameLevel(frame:GetFrameLevel() + 5)
    if side == "LEFT" then
      b:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
      b:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
      b:SetPoint("RIGHT", frame, "CENTER", 0, 0)
    else
      b:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
      b:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
      b:SetPoint("LEFT", frame, "CENTER", 0, 0)
    end
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetPoint("TOPLEFT", b, "TOPLEFT", 2, -2)
    hl:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -2, 2)
    hl:SetColorTexture(1, 1, 1, 0.06)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:RegisterForDrag("LeftButton")
    b:SetAttribute("useOnKeyDown", false)
    b:SetAttribute("ctrl-type1", "none")
    b:SetAttribute("ctrl-shift-type1", "none")
    b:SetAttribute("ctrl-shift-type2", "none")
    b:SetAttribute("alt-type1", "none")
    b:SetAttribute("alt-type2", "none")
    b:SetAttribute("shift-type2", "none")
    if target then
      b:SetAttribute("type1", "click")
      b:SetAttribute("clickbutton1", target)
    end
    b:SetScript("OnDragStart", function()
      if IsControlKeyDown() and not IsShiftKeyDown() and not InCombatLockdown() and not (NS.db and NS.db.locked) then
        frame:SetMovable(true)
        frame:StartMoving()
      end
    end)
    b:SetScript("OnDragStop", function()
      frame:StopMovingOrSizing()
      if InCombatLockdown() then return end
      local point, _, _, x, y = frame:GetPoint(1)
      local layoutName = (LEM and LEM.GetActiveLayoutName and LEM:GetActiveLayoutName()) or "Default"
      NS.SetLayoutPos(layoutName, point, x, y)
      NS.ApplyPosition(layoutName)
    end)
    b:HookScript("OnClick", function(_, button)
      if IsControlKeyDown() and IsShiftKeyDown() then
        if NS.OpenSettings then NS.OpenSettings() end
        return
      end
      if button == "RightButton" and IsControlKeyDown() then
        if InCombatLockdown() then
          print(NS.L.MSG_COMBAT_EDIT)
          return
        end
        NS.selectOnNextEditEnter = true
        if EditModeManagerFrame and ShowUIPanel then ShowUIPanel(EditModeManagerFrame) end
      elseif button == "RightButton" and IsShiftKeyDown() then
        if NS.ResetTestMessages then
          NS.ResetTestMessages()
        else
          NS.unreadGuild = 0
          NS.unreadFriends = 0
          NS.UpdateText(true)
        end
      elseif side == "LEFT" and IsAltKeyDown() then
        if NS.db and NS.db.greetEnabled == false then return end
        if not (IsInGuild and IsInGuild()) then
          print("|cff88ccff[GAF]|r " .. NS.L.NOT_IN_GUILD)
          return
        end
        local key = (button == "RightButton") and "GUILD_GREET_BYE" or "GUILD_GREET_HELLO"
        local text = NS.GetGreeting and NS.GetGreeting(key) or NS.L[key]
        local sendFn = (C_ChatInfo and C_ChatInfo.SendChatMessage) or _G.SendChatMessage
        if sendFn and text then
          pcall(sendFn, text, "GUILD")
        end
      elseif button == "LeftButton" and not IsControlKeyDown() and not IsAltKeyDown() and not IsShiftKeyDown() then
        if side == "LEFT" then
          clearGuildCount()
        else
          clearFriendsCount()
        end
      end
    end)
    b:SetScript("OnEnter", function(self)
      NS.ApplyAlpha(false)
      if onEnterFn then onEnterFn(self) end
    end)
    b:SetScript("OnLeave", function()
      if NS.HideTooltip then
        NS.HideTooltip()
      else
        GameTooltip:Hide()
      end
      NS.ApplyAlpha(false)
    end)
    return b
  end

  local guildTarget = _G.GuildMicroButton or _G.SocialsMicroButton
  local friendsTarget = _G.QuickJoinToastButton or _G.FriendsMicroButton or _G.SocialsMicroButton
  btnGuild = makeHalf("GAFStatusFrameGuildButton", "LEFT", guildTarget, NS.ShowGuildTooltip)
  btnFriends = makeHalf("GAFStatusFrameFriendsButton", "RIGHT", friendsTarget, NS.ShowFriendsTooltip)
  applyGuildPresence()
end

function NS.CreateMsgGlowGroup(parent, anchorPointFn)
  local g = CreateFrame("Frame", nil, parent)
  g:SetFrameLevel(parent:GetFrameLevel() + 2)
  if type(anchorPointFn) == "function" then
    anchorPointFn(g, parent)
  else
    g:SetPoint("TOPLEFT", parent, "TOPLEFT", 2, -2)
    g:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -2, 2)
  end

  local line = makePixelTex(g, "ARTWORK", 1, WHITE8X8)
  line:SetPoint("BOTTOMLEFT", g, "BOTTOMLEFT", 0, 0)
  line:SetPoint("BOTTOMRIGHT", g, "BOTTOMRIGHT", 0, 0)
  line:SetHeight(pxSize(2))

  local fade = makePixelTex(g, "ARTWORK", 0, WHITE8X8)
  fade:SetPoint("BOTTOMLEFT", line, "TOPLEFT", 0, 0)
  fade:SetPoint("BOTTOMRIGHT", line, "TOPRIGHT", 0, 0)
  fade:SetHeight(6)

  local bEdge = pxSize(1)
  local borderEdges = {
    top = makePixelTex(g, "ARTWORK", 1, WHITE8X8),
    bottom = makePixelTex(g, "ARTWORK", 1, WHITE8X8),
    left = makePixelTex(g, "ARTWORK", 1, WHITE8X8),
    right = makePixelTex(g, "ARTWORK", 1, WHITE8X8),
  }
  borderEdges.top:SetPoint("TOPLEFT", g, "TOPLEFT", 0, 0)
  borderEdges.top:SetPoint("TOPRIGHT", g, "TOPRIGHT", 0, 0)
  borderEdges.top:SetHeight(bEdge)
  borderEdges.bottom:SetPoint("BOTTOMLEFT", g, "BOTTOMLEFT", 0, 0)
  borderEdges.bottom:SetPoint("BOTTOMRIGHT", g, "BOTTOMRIGHT", 0, 0)
  borderEdges.bottom:SetHeight(bEdge)
  borderEdges.left:SetPoint("TOPLEFT", g, "TOPLEFT", 0, -bEdge)
  borderEdges.left:SetPoint("BOTTOMLEFT", g, "BOTTOMLEFT", 0, bEdge)
  borderEdges.left:SetWidth(bEdge)
  borderEdges.right:SetPoint("TOPRIGHT", g, "TOPRIGHT", 0, -bEdge)
  borderEdges.right:SetPoint("BOTTOMRIGHT", g, "BOTTOMRIGHT", 0, bEdge)
  borderEdges.right:SetWidth(bEdge)

  local iDepth = 5
  local innerEdges = {
    top = makePixelTex(g, "ARTWORK", 0, WHITE8X8),
    bottom = makePixelTex(g, "ARTWORK", 0, WHITE8X8),
    left = makePixelTex(g, "ARTWORK", 0, WHITE8X8),
    right = makePixelTex(g, "ARTWORK", 0, WHITE8X8),
  }
  innerEdges.top:SetPoint("TOPLEFT", g, "TOPLEFT", 0, 0)
  innerEdges.top:SetPoint("TOPRIGHT", g, "TOPRIGHT", 0, 0)
  innerEdges.top:SetHeight(iDepth)
  innerEdges.bottom:SetPoint("BOTTOMLEFT", g, "BOTTOMLEFT", 0, 0)
  innerEdges.bottom:SetPoint("BOTTOMRIGHT", g, "BOTTOMRIGHT", 0, 0)
  innerEdges.bottom:SetHeight(iDepth)
  innerEdges.left:SetPoint("TOPLEFT", g, "TOPLEFT", 0, 0)
  innerEdges.left:SetPoint("BOTTOMLEFT", g, "BOTTOMLEFT", 0, 0)
  innerEdges.left:SetWidth(iDepth)
  innerEdges.right:SetPoint("TOPRIGHT", g, "TOPRIGHT", 0, 0)
  innerEdges.right:SetPoint("BOTTOMRIGHT", g, "BOTTOMRIGHT", 0, 0)
  innerEdges.right:SetWidth(iDepth)

  local ag = g:CreateAnimationGroup()
  ag:SetLooping("BOUNCE")
  local anim = ag:CreateAnimation("Alpha")
  anim:SetFromAlpha(0.20)
  anim:SetToAlpha(1.0)
  anim:SetDuration(0.95)
  anim:SetSmoothing("IN_OUT")

  g.line = line
  g.fade = fade
  g.borderEdges = borderEdges
  g.innerEdges = innerEdges
  g.ag = ag
  g.anim = anim
  g:Hide()
  return g
end

local function buildFrame()
  if frame then return end
  frame = CreateFrame("Frame", "GAFStatusFrame", UIParent, "BackdropTemplate")
  frame:SetFrameStrata("LOW")
  frame:SetMovable(true)
  frame:SetClampedToScreen(true)

  gl = frame:CreateFontString(nil, "OVERLAY")
  gl:SetPoint("TOPLEFT", frame, "TOPLEFT", 2, 0)
  gl:SetPoint("BOTTOMRIGHT", frame, "BOTTOM", -2, 0)
  gl:SetJustifyH("CENTER")
  gl:SetJustifyV("MIDDLE")
  gl:SetWordWrap(false)

  fr = frame:CreateFontString(nil, "OVERLAY")
  fr:SetPoint("TOPLEFT", frame, "TOP", 2, 0)
  fr:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -2, 0)
  fr:SetJustifyH("CENTER")
  fr:SetJustifyV("MIDDLE")
  fr:SetWordWrap(false)

  mainParts = NS.CreateSkinParts(frame, {
    withDivider = true,
    guildText = gl,
    friendsText = fr,
  })

  local function makeHalfGlow(side)
    return NS.CreateMsgGlowGroup(frame, function(g, p)
      if side == "LEFT" then
        g:SetPoint("TOPLEFT", p, "TOPLEFT", 2, -2)
        g:SetPoint("BOTTOMRIGHT", p, "BOTTOM", -1, 2)
      else
        g:SetPoint("TOPLEFT", p, "TOP", 1, -2)
        g:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", -2, 2)
      end
    end)
  end

  guildMsgGlow = makeHalfGlow("LEFT")
  friendsMsgGlow = makeHalfGlow("RIGHT")

  NS.ApplyVisibility()
  NS.ApplyLayout()
  NS.ApplyPosition(LEM and LEM.GetActiveLayoutName and LEM:GetActiveLayoutName() or "Default")
  NS.ApplyFont()
  NS.ApplySkin()
  NS.UpdateText(true)
  buildClickButtons()

  NS.RegisterEditModeSettings(frame)
  NS.RegisterAddonSettings()
  if NS.InitMinimapAndCompartment then NS.InitMinimapAndCompartment() end

  if LEM and LEM.RegisterCallback then
    LEM:RegisterCallback("layout", function(layoutName)
      NS.ApplyPosition(layoutName)
    end)
    LEM:RegisterCallback("enter", function()
      NS.ApplyAlpha(true)
    end)
    LEM:RegisterCallback("exit", function()
      if frame and not InCombatLockdown() then
        frame:SetMovable(true)
      end
      NS.ApplyAlpha(false)
    end)
  end

  if LSM and LSM.RegisterCallback then
    LSM.RegisterCallback(NS, "LibSharedMedia_Registered", function(_, mediaType)
      if mediaType == "font" then NS.ApplyFont() end
    end)
  end
end

function NS.GetAPIFrame()
  return {
    frame = frame,
    bg = mainParts and mainParts.bgTex or nil,
    edges = mainParts and mainParts.edges or nil,
    guildText = gl,
    friendsText = fr,
  }
end

-- Public Plugin API for Phase 2 (EllesmereUI, DaylightUI, or custom skinners)
local API = {}
function API:RegisterStyle(id, label, applyFn, accentFn)
  if type(id) ~= "string" or type(applyFn) ~= "function" then return end
  NS.CUSTOM_STYLES[id] = { label = label or id, applyFn = applyFn, accentFn = accentFn }
  if NS.db and NS.db.frameStyle == id then
    NS.RefreshAll()
  end
end
function API:RegisterTooltipSkinner(fn)
  if type(fn) == "function" then
    NS.tooltipSkinner = fn
  end
end
function API:GetFrame()
  return NS.GetAPIFrame()
end
function API:RefreshStyle()
  NS.RefreshAll()
end
function API:GetStyle()
  return NS.db and NS.db.frameStyle or "blizzard"
end
function API:SetStyle(id)
  if type(id) ~= "string" or not NS.CUSTOM_STYLES[id] or not NS.db then return end
  if NS.db.frameStyle ~= id then
    if NS.SetFrameStyle then
      NS.SetFrameStyle(id)
    else
      NS.db.frameStyle = id
      NS.RefreshAll()
    end
  end
end
function API:AutoSelectStyle(id)
  if type(id) ~= "string" or not NS.CUSTOM_STYLES[id] or not NS.db then return end
  -- Respect explicit user style choices (e.g. Dark Style); only auto-switch from default Blizzard
  if NS.db.frameStyle == nil or NS.db.frameStyle == "blizzard" then
    if NS.SetFrameStyle then
      NS.SetFrameStyle(id)
    else
      NS.db.frameStyle = id
      NS.RefreshAll()
    end
  end
end
_G.GAFStatusAPI = API

local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED")
ev:RegisterEvent("PLAYER_LOGIN")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:RegisterEvent("UI_SCALE_CHANGED")
ev:RegisterEvent("DISPLAY_SIZE_CHANGED")
ev:RegisterEvent("GUILD_ROSTER_UPDATE")
ev:RegisterEvent("PLAYER_GUILD_UPDATE")
ev:RegisterEvent("FRIENDLIST_UPDATE")
ev:RegisterEvent("BN_FRIEND_INFO_CHANGED")
ev:RegisterEvent("BN_FRIEND_ACCOUNT_ONLINE")
ev:RegisterEvent("BN_FRIEND_ACCOUNT_OFFLINE")
ev:RegisterEvent("BN_CONNECTED")
ev:RegisterEvent("BN_DISCONNECTED")
ev:RegisterEvent("CHAT_MSG_GUILD")
ev:RegisterEvent("CHAT_MSG_OFFICER")
ev:RegisterEvent("CHAT_MSG_WHISPER")
ev:RegisterEvent("CHAT_MSG_BN_WHISPER")
ev:RegisterEvent("CHAT_MSG_WHISPER_INFORM")
ev:RegisterEvent("CHAT_MSG_BN_WHISPER_INFORM")

local lastSentGuildAt = 0
local lastSentFriendAt = {}
local lastSoundAt = 0

local function recordSentFriend(sender, guid)
  local now = _G.GetTime and _G.GetTime() or 0
  if guid and not (_G.issecretvalue and _G.issecretvalue(guid)) then
    lastSentFriendAt[tostring(guid)] = now
  end
  if sender and not (_G.issecretvalue and _G.issecretvalue(sender)) then
    local s = tostring(sender):lower()
    if s ~= "" then
      lastSentFriendAt[s] = now
    end
  end
end

local function isFriendInSendCooldown(sender, guid)
  local cd = tonumber(NS.db and NS.db.postSendCooldownSec) or 0
  if cd <= 0 then return false end
  local now = _G.GetTime and _G.GetTime() or 0
  if guid and not (_G.issecretvalue and _G.issecretvalue(guid)) then
    local t = lastSentFriendAt[tostring(guid)]
    if t and (now - t) < cd then return true end
  end
  if sender and not (_G.issecretvalue and _G.issecretvalue(sender)) then
    local s = tostring(sender):lower()
    local t = lastSentFriendAt[s]
    if t and (now - t) < cd then return true end
  end
  return false
end

local function isGuildInSendCooldown()
  local cd = tonumber(NS.db and NS.db.postSendCooldownSec) or 0
  if cd <= 0 then return false end
  local now = _G.GetTime and _G.GetTime() or 0
  return (now - lastSentGuildAt) < cd
end

local function maybePlayAlertSound(channel)
  if not NS.db or NS.db.soundEnabled == false then return end
  local target = NS.db.soundTarget or "both"
  if target ~= "both" and target ~= channel then return end
  local now = _G.GetTime and _G.GetTime() or 0
  if (now - lastSoundAt) < 0.45 then return end
  lastSoundAt = now
  if NS.PlayNotificationSound then
    NS.PlayNotificationSound()
  end
end

local function frameHasMessageType(cf, msgType)
  if type(cf.messageTypeList) == "table" then
    for _, mt in ipairs(cf.messageTypeList) do
      if mt == msgType then return true end
    end
  end
  if _G.GetChatWindowMessages and cf.GetID then
    local ok, list = pcall(function() return { _G.GetChatWindowMessages(cf:GetID()) } end)
    if ok and type(list) == "table" then
      for _, mt in ipairs(list) do
        if mt == msgType then return true end
      end
    end
  end
  return false
end

local function isChatTypeViewed(msgType)
  if not NS.db or NS.db.checkAllChatFrames ~= false then
    local num = _G.NUM_CHAT_WINDOWS or 10
    for i = 1, num do
      local cf = _G["ChatFrame" .. i]
      if cf and cf.IsVisible and cf:IsVisible() then
        local alpha = (cf.GetEffectiveAlpha and cf:GetEffectiveAlpha()) or 1
        if alpha > 0.05 and frameHasMessageType(cf, msgType) then
          return true
        end
      end
    end
    return false
  end
  local cf = _G.SELECTED_CHAT_FRAME or _G.ChatFrame1
  if not cf or (cf.IsShown and not cf:IsShown()) then return false end
  return frameHasMessageType(cf, msgType)
end

local function syncUnreadWithActiveTab()
  local changed = false
  local guildMode = NS.db and NS.db.guildMsgMode or "both"
  if guildMode ~= "since_sent" and (NS.unreadGuild > 0 or NS.specialGuild) and (isChatTypeViewed("GUILD") or isChatTypeViewed("OFFICER")) then
    NS.unreadGuild = 0
    NS.specialGuild = false
    NS.specialGuildName = nil
    changed = true
  end
  if (NS.unreadFriends > 0 or NS.specialFriends) and (isChatTypeViewed("WHISPER") or isChatTypeViewed("BN_WHISPER")) then
    NS.unreadFriends = 0
    NS.specialFriends = false
    NS.specialFriendsName = nil
    changed = true
  end
  if changed then queueTextUpdate() end
end

local function isSelfMessage(sender, guid)
  if guid and not (_G.issecretvalue and _G.issecretvalue(guid)) then
    local myGuid = _G.UnitGUID and _G.UnitGUID("player")
    if myGuid and not (_G.issecretvalue and _G.issecretvalue(myGuid)) and guid == myGuid then
      return true
    end
  end
  if not sender then return false end
  if _G.issecretvalue and _G.issecretvalue(sender) then return false end
  local me, myRealm
  if _G.UnitFullName then
    me, myRealm = _G.UnitFullName("player")
  end
  if not me or me == "" then
    me = _G.UnitName and _G.UnitName("player")
  end
  if not me or (_G.issecretvalue and _G.issecretvalue(me)) then return false end
  if not myRealm or myRealm == "" then
    myRealm = (_G.GetNormalizedRealmName and _G.GetNormalizedRealmName())
      or (_G.GetRealmName and _G.GetRealmName():gsub("[%s%-]+", ""))
  end
  if myRealm and _G.issecretvalue and _G.issecretvalue(myRealm) then
    myRealm = nil
  end
  if sender == me then return true end
  if myRealm and myRealm ~= "" and sender == (me .. "-" .. myRealm) then
    return true
  end
  return false
end

local function isGuildEditBox(editBox)
  if not editBox or not editBox.GetAttribute then return false end
  local ct = editBox:GetAttribute("chatType")
  return ct == "GUILD" or ct == "OFFICER"
end

local function onGuildChatFocus(editBox)
  if ((NS.unreadGuild or 0) > 0 or (NS.sinceSentGuild or 0) > 0 or NS.specialGuild) and isGuildEditBox(editBox) then
    NS.unreadGuild = 0
    NS.sinceSentGuild = 0
    NS.specialGuild = false
    NS.specialGuildName = nil
    queueTextUpdate()
  end
end

local hooksInstalled = false
local function installChatTabHooks()
  if hooksInstalled then return end
  hooksInstalled = true
  if _G.hooksecurefunc then
    if _G.FCF_Tab_OnClick then
      _G.hooksecurefunc("FCF_Tab_OnClick", function() C_Timer.After(0, syncUnreadWithActiveTab) end)
    end
    if _G.FCF_SelectDockFrame then
      _G.hooksecurefunc("FCF_SelectDockFrame", function() C_Timer.After(0, syncUnreadWithActiveTab) end)
    end
    if _G.FCF_DockFrame then
      _G.hooksecurefunc("FCF_DockFrame", function() C_Timer.After(0, syncUnreadWithActiveTab) end)
    end
    if _G.FCF_UnDockFrame then
      _G.hooksecurefunc("FCF_UnDockFrame", function() C_Timer.After(0, syncUnreadWithActiveTab) end)
    end
    if _G.FCF_Close then
      _G.hooksecurefunc("FCF_Close", function() C_Timer.After(0, syncUnreadWithActiveTab) end)
    end
    if _G.SetCurrentChatFrame then
      _G.hooksecurefunc("SetCurrentChatFrame", function() C_Timer.After(0, syncUnreadWithActiveTab) end)
    end
    if _G.ChatFrame_AddMessageGroup then
      _G.hooksecurefunc("ChatFrame_AddMessageGroup", function() C_Timer.After(0, syncUnreadWithActiveTab) end)
    end
    if _G.ChatFrame_RemoveMessageGroup then
      _G.hooksecurefunc("ChatFrame_RemoveMessageGroup", function() C_Timer.After(0, syncUnreadWithActiveTab) end)
    end
    if _G.ChatEdit_OnEditFocusGained then
      _G.hooksecurefunc("ChatEdit_OnEditFocusGained", function(editBox)
        onGuildChatFocus(editBox)
      end)
    end
    if _G.ChatEdit_ActivateChat then
      _G.hooksecurefunc("ChatEdit_ActivateChat", function(editBox)
        onGuildChatFocus(editBox)
      end)
    end
    if _G.ChatEdit_UpdateHeader then
      _G.hooksecurefunc("ChatEdit_UpdateHeader", function(editBox)
        if editBox and editBox.HasFocus and editBox:HasFocus() then
          onGuildChatFocus(editBox)
        end
      end)
    end
    if _G.ToggleGuildFrame then
      _G.hooksecurefunc("ToggleGuildFrame", clearGuildCount)
    end
    if _G.ToggleCommunitiesFrame then
      _G.hooksecurefunc("ToggleCommunitiesFrame", clearGuildCount)
    end
    if _G.ToggleFriendsFrame then
      _G.hooksecurefunc("ToggleFriendsFrame", clearFriendsCount)
    end
    if _G.C_ChatInfo and _G.C_ChatInfo.SendChatMessage then
      _G.hooksecurefunc(_G.C_ChatInfo, "SendChatMessage", function(_, chatType, _, target)
        if type(chatType) == "string" then
          local ct = chatType:upper()
          if ct == "GUILD" or ct == "OFFICER" then
            lastSentGuildAt = _G.GetTime and _G.GetTime() or 0
            clearGuildCount()
          elseif ct == "WHISPER" and target then
            recordSentFriend(target, nil)
          end
        end
      end)
    elseif _G.SendChatMessage then
      _G.hooksecurefunc("SendChatMessage", function(_, chatType, _, target)
        if type(chatType) == "string" then
          local ct = chatType:upper()
          if ct == "GUILD" or ct == "OFFICER" then
            lastSentGuildAt = _G.GetTime and _G.GetTime() or 0
            clearGuildCount()
          elseif ct == "WHISPER" and target then
            recordSentFriend(target, nil)
          end
        end
      end)
    end
  end
  if _G.FriendsFrame and _G.FriendsFrame.HookScript then
    _G.FriendsFrame:HookScript("OnShow", clearFriendsCount)
  end
  if _G.GuildFrame and _G.GuildFrame.HookScript then
    _G.GuildFrame:HookScript("OnShow", clearGuildCount)
  end
  if _G.CommunitiesFrame and _G.CommunitiesFrame.HookScript then
    _G.CommunitiesFrame:HookScript("OnShow", clearGuildCount)
  end
end

local function checkAddOnConflicts()
  if not NS.db or NS.db.suppressConflictNotice then return end
  local isLoaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or _G.IsAddOnLoaded
  if not isLoaded then return end

  if isLoaded("DFLUI") or isLoaded("DFLUI-Mini") then
    local social = _G.DFLHunterMinimapSocial
    if social and social:IsShown() then
      print(NS.L.MSG_CONFLICT_DFLUI)
    end
  end
end

ev:SetScript("OnEvent", function(_, event, arg1, arg2, _, _, _, _, _, _, _, _, _, arg12)
  if event == "ADDON_LOADED" then
    if arg1 == ADDON_NAME then
      NS.InitDB()
    elseif arg1 == "Blizzard_GuildUI" and _G.GuildFrame and _G.GuildFrame.HookScript then
      _G.GuildFrame:HookScript("OnShow", clearGuildCount)
    elseif arg1 == "Blizzard_Communities" and _G.CommunitiesFrame and _G.CommunitiesFrame.HookScript then
      _G.CommunitiesFrame:HookScript("OnShow", clearGuildCount)
    end
  elseif event == "PLAYER_LOGIN" then
    buildFrame()
    installChatTabHooks()
    local getMeta = (C_AddOns and C_AddOns.GetAddOnMetadata) or _G.GetAddOnMetadata
    local ver = (getMeta and getMeta(ADDON_NAME, "Version")) or "1.0.0"
    local author = (getMeta and getMeta(ADDON_NAME, "Author")) or "Fryhgo"
    print(string.format(NS.L.MSG_LOADED, NS.L.ADDON_TITLE, ver, author))
    if C_GuildInfo and C_GuildInfo.GuildRoster then pcall(C_GuildInfo.GuildRoster) end
    if C_FriendList and C_FriendList.ShowFriends then pcall(C_FriendList.ShowFriends) end
    C_Timer.After(1.5, checkAddOnConflicts)
  elseif event == "CHAT_MSG_GUILD" or event == "CHAT_MSG_OFFICER" then
    local guildMode = NS.db and NS.db.guildMsgMode or "both"
    if isSelfMessage(arg2, arg12) then
      lastSentGuildAt = _G.GetTime and _G.GetTime() or 0
      if (NS.unreadGuild or 0) > 0 or (NS.sinceSentGuild or 0) > 0 or NS.specialGuild then
        NS.unreadGuild = 0
        NS.sinceSentGuild = 0
        NS.specialGuild = false
        NS.specialGuildName = nil
        queueTextUpdate()
      end
    elseif not isGuildInSendCooldown() then
      local isSpecial = checkLongAbsent(true, arg2, arg12, NS.L.GUILD)
      local viewed = isChatTypeViewed("GUILD") or isChatTypeViewed("OFFICER")
      local counted = shouldCountSender("guild", arg2, arg12) or isSpecial
      if counted then
        local changed = false
        if (guildMode == "unread" or guildMode == "both") and not viewed then
          NS.unreadGuild = (NS.unreadGuild or 0) + 1
          changed = true
        end
        if guildMode == "since_sent" or guildMode == "both" then
          NS.sinceSentGuild = (NS.sinceSentGuild or 0) + 1
          changed = true
        end
        if changed then
          maybePlayAlertSound("guild")
          queueTextUpdate()
        end
      elseif isSpecial then
        queueTextUpdate()
      end
    end
  elseif event == "CHAT_MSG_WHISPER_INFORM" or event == "CHAT_MSG_BN_WHISPER_INFORM" then
    recordSentFriend(arg2, arg12)
  elseif event == "CHAT_MSG_WHISPER" or event == "CHAT_MSG_BN_WHISPER" then
    if not isSelfMessage(arg2, arg12) and not isFriendInSendCooldown(arg2, arg12) then
      local isSpecial = checkLongAbsent(false, arg2, arg12, NS.L.FRIENDS)
      if not (isChatTypeViewed("WHISPER") or isChatTypeViewed("BN_WHISPER")) then
        if shouldCountSender("friends", arg2, arg12) or isSpecial then
          NS.unreadFriends = NS.unreadFriends + 1
          maybePlayAlertSound("friends")
          queueTextUpdate()
        end
      end
    end
  elseif event == "UI_SCALE_CHANGED" or event == "DISPLAY_SIZE_CHANGED" then
    NS.ApplySkin()
  elseif event == "PLAYER_REGEN_ENABLED" then
    if pendingButtons then
      pendingButtons = false
      buildClickButtons()
      applyGuildPresence()
    end
    if pendingVis then NS.ApplyVisibility() end
    if pendingLayout then pendingLayout = false; NS.ApplyLayout() end
    if pendingPosLayout then
      local ln = pendingPosLayout
      pendingPosLayout = nil
      NS.ApplyPosition(ln)
    end
  else
    triggerEventFlash()
    queueTextUpdate()
  end
end)
