local _, ns = ...

local TRINKET_ICON = C_Spell.GetSpellTexture(336126)

local icons = {}

local function Ensure(frame)
    if icons[frame] then return icons[frame] end
    local icon = CreateFrame("Frame", nil, frame)
    icon:SetSize(ns.AURA_BASE, ns.AURA_BASE)
    icon:SetFrameLevel(frame:GetFrameLevel() + 8)
    local border = icon:CreateTexture(nil, "BACKGROUND")
    border:SetPoint("TOPLEFT", -1.5, 1.5)
    border:SetPoint("BOTTOMRIGHT", 1.5, -1.5)
    border:SetColorTexture(0, 0, 0, 1)
    icon.texture = icon:CreateTexture(nil, "ARTWORK")
    icon.texture:SetAllPoints()
    icon.texture:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    icon.texture:SetTexture(TRINKET_ICON)
    icon.cooldown = CreateFrame("Cooldown", nil, icon, "CooldownFrameTemplate")
    icon.cooldown:SetAllPoints()
    icon.cooldown:SetReverse(false)
    icon.cooldown:SetDrawBling(false)
    icon.cooldown:SetHideCountdownNumbers(false)
    icon:Hide()
    icons[frame] = icon
    return icon
end

local function Place(frame, icon)
    local t = ns.db.trinket
    local scale = t.size / ns.AURA_BASE
    icon:SetScale(scale)
    icon:ClearAllPoints()
    icon:SetPoint("LEFT", frame, "RIGHT", t.x / scale, t.y / scale)
end

local function Duration(unit)
    if not (C_PvP and C_PvP.GetArenaCrowdControlDuration) then return nil end
    local ok, duration = pcall(C_PvP.GetArenaCrowdControlDuration, unit)
    if not ok then
        ns.Log("trinket %s error: %s", unit, duration)
        return nil
    end
    return duration
end

local function Update(frame)
    local icon = icons[frame]
    local displayed = frame.displayedUnit
    local unit = ns.IsGroupFrame(frame) and ((type(displayed) == "string" and not issecretvalue(displayed)) and displayed or frame.unit)
    local active = unit and ns.db.trinket.enabled and (ns.InArena() or ns.testMode)
    if not active then
        if icon then icon:Hide() end
        return
    end
    icon = Ensure(frame)
    Place(frame, icon)
    if ns.testMode then
        icon.cooldown:SetCooldown(GetTime() - 20, 90)
        icon:Show()
        return
    end
    local duration = Duration(unit)
    if (duration ~= nil) ~= icon.hadDuration then
        icon.hadDuration = duration ~= nil
        ns.Log("trinket %s frame=%s duration=%s", unit, frame:GetName(), icon.hadDuration)
    end
    if duration and icon.cooldown.SetCooldownFromDurationObject then
        icon.cooldown:SetCooldownFromDurationObject(duration, true)
    else
        icon.cooldown:Clear()
    end
    icon:Show()
end

function ns.RefreshTrinkets()
    ns.ForEachGroupFrame(Update)
end

for _, name in ipairs({ "CompactUnitFrame_SetUnit", "CompactUnitFrame_UpdateAll" }) do
    if _G[name] then
        hooksecurefunc(name, function(frame)
            if ns.db then Update(frame) end
        end)
    end
end

ns.OnTestMode(ns.RefreshTrinkets)
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "GROUP_ROSTER_UPDATE", "ARENA_COOLDOWNS_UPDATE", "PVP_MATCH_STATE_CHANGED" }) do
    ns.On(event, ns.RefreshTrinkets)
end
