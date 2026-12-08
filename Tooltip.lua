local _, NS = ...

local pcall, tonumber, tostring = pcall, tonumber, tostring
local CreateFrame = CreateFrame
local GameTooltip = GameTooltip
local GetTime = GetTime
local UIParent = UIParent

local customTip

local function getTooltip()
  if NS.tooltipSkinner then
    if not customTip then
      customTip = CreateFrame("GameTooltip", "GAFStatusTooltip", UIParent, "GameTooltipTemplate")
      customTip:SetFrameStrata("TOOLTIP")
    end
    return customTip
  end
  return GameTooltip
end

function NS.HideTooltip()
  if customTip then customTip:Hide() end
  if GameTooltip then GameTooltip:Hide() end
end

local function getGuildStatusMarkup(status)
  if not status or (_G.issecretvalue and _G.issecretvalue(status)) then return "" end
  if status == 1 or status == _G.CHAT_FLAG_AFK or status == "<AFK>" then
    return "|TInterface\\FriendsFrame\\StatusIcon-Away:0|t"
  elseif status == 2 or status == _G.CHAT_FLAG_DND or status == "<DND>" then
    return "|TInterface\\FriendsFrame\\StatusIcon-DnD:0|t"
  end
  return ""
end

local lastRefresh = 0
local function requestRosterRefresh()
  local now = GetTime and GetTime() or 0
  if (now - lastRefresh) < 10 then return end
  lastRefresh = now
  if C_GuildInfo and C_GuildInfo.GuildRoster then pcall(C_GuildInfo.GuildRoster) end
  if C_FriendList and C_FriendList.ShowFriends then pcall(C_FriendList.ShowFriends) end
end

function NS.ShowGuildTooltip(anchor)
  local L = NS.L
  local tip = getTooltip()
  requestRosterRefresh()
  tip:SetOwner(anchor, "ANCHOR_BOTTOM")
  tip:ClearLines()
  if IsInGuild and IsInGuild() then
    local gName = GetGuildInfo and GetGuildInfo("player") or L.GUILD
    local ok, total, online = pcall(GetNumGuildMembers)
    tip:AddLine(gName or L.GUILD, 1, 0.82, 0)
    if ok then
      tip:AddDoubleLine(L.ONLINE, tostring(online or 0) .. " / " .. tostring(total or 0), 0.75, 0.75, 0.78, 1, 1, 1)
    end
    local guildMode = NS.db and NS.db.guildMsgMode or "both"
    local uCount = NS.unreadGuild or 0
    local sCount = NS.sinceSentGuild or 0
    if not NS.db or NS.db.showUnread ~= false or uCount > 0 or sCount > 0 then
      if guildMode == "unread" or guildMode == "both" then
        local r, g, b = 0.65, 0.65, 0.68
        if uCount > 0 then
          local uc = (NS.db and NS.db.unreadColor) or NS.DEFAULTS.unreadColor
          r, g, b = uc.r or 1.0, uc.g or 0.33, uc.b or 0.33
        end
        tip:AddDoubleLine(L.UNREAD_MSG, tostring(uCount), 0.75, 0.75, 0.78, r, g, b)
      end
      if guildMode == "since_sent" or guildMode == "both" then
        local r, g, b = 0.65, 0.65, 0.68
        if sCount > 0 then
          local sc = (NS.db and NS.db.sinceSentColor) or NS.DEFAULTS.sinceSentColor
          r, g, b = sc.r or 1.0, sc.g or 0.60, sc.b or 0.0
        end
        tip:AddDoubleLine(L.SINCE_SENT_MSG, tostring(sCount), 0.75, 0.75, 0.78, r, g, b)
      end
    end
    if NS.specialGuildName then
      tip:AddDoubleLine(L.LONG_ABSENT_LABEL, NS.specialGuildName, 0.75, 0.75, 0.78, 0.0, 1.0, 0.80)
    end
    local rosterLimit = NS.db and NS.db.guildTooltipRoster ~= nil and tonumber(NS.db.guildTooltipRoster) or 5
    if rosterLimit > 0 and ok and total and total > 0 and _G.GetGuildRosterInfo then
      local listed = 0
      local totalOnlineFound = 0
      local classColors = _G.RAID_CLASS_COLORS
      local showColor = not NS.db or NS.db.guildTooltipClassColor ~= false
      local showLevel = not NS.db or NS.db.guildTooltipLevel ~= false
      for i = 1, total do
        local name, _, _, level, _, zone, _, _, isOnline, status, classFileName = _G.GetGuildRosterInfo(i)
        if isOnline and name and not (_G.issecretvalue and _G.issecretvalue(name)) then
          totalOnlineFound = totalOnlineFound + 1
          if listed < rosterLimit then
            if listed == 0 then
              tip:AddLine(" ")
              tip:AddLine(L.GUILD_ONLINE_LIST, 1, 0.82, 0)
            end
            listed = listed + 1
            local dispName = (_G.Ambiguate and _G.Ambiguate(name, "none")) or name
            local statusIcon = getGuildStatusMarkup(status)
            local r, g, b = 1, 1, 1
            if showColor and classFileName then
              local cc = (_G.C_ClassColor and _G.C_ClassColor.GetClassColor and _G.C_ClassColor.GetClassColor(classFileName))
                or (classColors and classColors[classFileName])
              if cc then r, g, b = cc.r, cc.g, cc.b end
            end
            local safeLevel = (level and not (_G.issecretvalue and _G.issecretvalue(level)) and level > 0) and level or nil
            local leftText = (showLevel and safeLevel)
              and (statusIcon .. "|cffaaaaaa" .. tostring(safeLevel) .. "|r " .. dispName)
              or (statusIcon .. dispName)
            local zoneText = (zone and not (_G.issecretvalue and _G.issecretvalue(zone))) and zone or ""
            tip:AddDoubleLine(leftText, zoneText, r, g, b, 0.65, 0.65, 0.68)
          end
        end
      end
      if totalOnlineFound > rosterLimit then
        tip:AddLine(string.format(L.MORE_ONLINE, totalOnlineFound - rosterLimit), 0.60, 0.60, 0.64)
      end
    end
  else
    tip:AddLine(L.GUILD, 1, 0.82, 0)
    tip:AddLine(L.NOT_IN_GUILD, 0.65, 0.65, 0.68)
  end
  tip:AddLine(L.CLICK_GUILD, 0.55, 0.75, 1.0)
  if not NS.db or NS.db.greetEnabled ~= false then
    tip:AddLine(L.HINT_ALT_GUILD, 0.45, 0.88, 0.55)
  end
  tip:AddLine(L.HINT_SHIFT_RESET, 0.65, 0.65, 0.68)
  tip:AddLine(L.HINT_CTRL_DRAG, 0.65, 0.65, 0.68)
  tip:AddLine(L.HINT_CTRL_SHIFT_OPT, 0.65, 0.65, 0.68)
  tip:Show()
  if NS.tooltipSkinner then pcall(NS.tooltipSkinner, tip, anchor) end
end

function NS.ShowFriendsTooltip(anchor)
  local L = NS.L
  local tip = getTooltip()
  requestRosterRefresh()
  tip:SetOwner(anchor, "ANCHOR_BOTTOM")
  tip:ClearLines()
  local okf, nf = pcall(function() return C_FriendList and C_FriendList.GetNumOnlineFriends and C_FriendList.GetNumOnlineFriends() end)
  local okb, totalBNet, onlineBNet = pcall(BNGetNumFriends)
  local charOnline = (okf and tonumber(nf)) or 0
  local bnetOnline = (okb and tonumber(onlineBNet)) or 0
  local bnetTotal = (okb and tonumber(totalBNet)) or 0

  tip:AddLine(L.FRIENDS, 1, 0.82, 0)
  tip:AddDoubleLine(L.CHARACTER, tostring(charOnline), 0.75, 0.75, 0.78, 1, 1, 1)
  tip:AddDoubleLine(L.BATTLENET, tostring(bnetOnline) .. (bnetTotal > 0 and (" / " .. tostring(bnetTotal)) or ""), 0.75, 0.75, 0.78, 0.40, 0.78, 1.0)
  tip:AddDoubleLine(L.TOTAL_ONLINE, tostring(charOnline + bnetOnline), 0.75, 0.75, 0.78, 0.30, 1.0, 0.50)
  local fCount = NS.unreadFriends or 0
  if not NS.db or NS.db.showUnread ~= false or fCount > 0 then
    local r, g, b = 0.65, 0.65, 0.68
    if fCount > 0 then
      local uc = (NS.db and NS.db.unreadColor) or NS.DEFAULTS.unreadColor
      r, g, b = uc.r or 1.0, uc.g or 0.33, uc.b or 0.33
    end
    tip:AddDoubleLine(L.UNREAD_MSG, tostring(fCount), 0.75, 0.75, 0.78, r, g, b)
  end
  if NS.specialFriendsName then
    tip:AddDoubleLine(L.LONG_ABSENT_LABEL, NS.specialFriendsName, 0.75, 0.75, 0.78, 0.0, 1.0, 0.80)
  end
  tip:AddLine(L.CLICK_FRIENDS, 0.55, 0.75, 1.0)
  tip:AddLine(L.HINT_SHIFT_RESET, 0.65, 0.65, 0.68)
  tip:AddLine(L.HINT_CTRL_DRAG, 0.65, 0.65, 0.68)
  tip:AddLine(L.HINT_CTRL_SHIFT_OPT, 0.65, 0.65, 0.68)
  tip:Show()
  if NS.tooltipSkinner then pcall(NS.tooltipSkinner, tip, anchor) end
end
