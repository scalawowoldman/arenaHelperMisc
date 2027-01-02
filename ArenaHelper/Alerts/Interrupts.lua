local _, ns = ...

local LOCKOUT = {
    [1766] = 3, [6552] = 3, [47528] = 3, [183752] = 3, [116705] = 3, [96231] = 3,
    [78675] = 5, [106839] = 3, [147362] = 3, [187707] = 3, [2139] = 6, [57994] = 2,
    [351338] = 3, [132409] = 5, [119910] = 5, [15487] = 4,
}
local CLASS_KICK = {
    WARRIOR = 6552, DEATHKNIGHT = 47528, DEMONHUNTER = 183752, MONK = 116705, PALADIN = 96231,
    ROGUE = 1766, MAGE = 2139, SHAMAN = 57994, EVOKER = 351338, DRUID = 106839, HUNTER = 147362,
    WARLOCK = 119910, PRIEST = 15487,
}
local ARENA = { arena1 = 1, arena2 = 2, arena3 = 3 }

local lastOwnKick
local lastInterrupt = {}
local icons = {}

local function EnemyNumber(unit)
    if type(unit) ~= "string" or issecretvalue(unit) then return nil end
    if ARENA[unit] then return ARENA[unit] end
    if unit:find("^nameplate") and ns.Readable(UnitIsPlayer(unit)) and ns.IsHostile(unit) then
        return ns.ArenaIndex(unit) or unit
    end
    return nil
end

local function Kicker()
    if lastOwnKick and GetTime() - lastOwnKick.time < 1 then
        return lastOwnKick.spell
    end
    local found
    for i = 1, 2 do
        local class = ns.UnitClassToken("party" .. i)
        local spell = class and CLASS_KICK[class]
        if spell then
            if found then return nil end
            found = spell
        end
    end
    return found
end

local function PlateState(unit, number)
    if type(unit) == "string" and unit:find("^nameplate") then
        local plate = C_NamePlate.GetNamePlateForUnit(unit)
        return plate and plate.UnitFrame and ns.plateStates[plate.UnitFrame]
    end
    for _, state in pairs(ns.plateStates) do
        if state.unit and state.arenaIndex == number then return state end
    end
    return nil
end

local function EnsureIcon(state)
    local icon = icons[state]
    if icon then return icon end
    local uf = state.uf
    icon = CreateFrame("Frame", nil, uf)
    icon:SetFrameStrata("HIGH")
    icon:SetIgnoreParentAlpha(true)
    icon:EnableMouse(false)
    local border = icon:CreateTexture(nil, "BACKGROUND")
    border:SetPoint("TOPLEFT", -1.5, 1.5)
    border:SetPoint("BOTTOMRIGHT", 1.5, -1.5)
    border:SetColorTexture(0.2, 0.6, 1, 1)
    icon.texture = icon:CreateTexture(nil, "ARTWORK")
    icon.texture:SetAllPoints()
    icon.texture:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    icon.cooldown = CreateFrame("Cooldown", nil, icon, "CooldownFrameTemplate")
    icon.cooldown:SetAllPoints()
    icon.cooldown:SetReverse(true)
    icon.cooldown:SetDrawBling(false)
    icon.cooldown:SetHideCountdownNumbers(false)
    icon.cooldown:SetScript("OnCooldownDone", function() icon:Hide() end)
    icon:Hide()
    icons[state] = icon
    return icon
end

local function ShowLockout(state, spell, duration)
    local i = ns.db.interrupts
    local icon = EnsureIcon(state)
    icon:SetSize(i.size, i.size)
    icon:ClearAllPoints()
    icon:SetPoint("BOTTOMLEFT", state.uf.healthBar or state.uf, "RIGHT", i.x, i.y)
    icon.texture:SetTexture(C_Spell.GetSpellTexture(spell or 1766))
    icon.cooldown:SetCooldown(GetTime(), duration)
    icon:Show()
end

local function InterruptedBy(event, ...)
    if event == "UNIT_SPELLCAST_EMPOWER_STOP" then
        return select(5, ...)
    end
    return select(4, ...)
end

local function OnStop(event, unit, ...)
    if not (ns.db.interrupts.enabled and ns.InArena()) then return end
    local number = EnemyNumber(unit)
    if not number then return end
    local by = InterruptedBy(event, unit, ...)
    if not by then return end
    local now = GetTime()
    if lastInterrupt[number] and now - lastInterrupt[number] < 0.5 then return end
    lastInterrupt[number] = now
    local spell = Kicker()
    local duration = spell and LOCKOUT[spell] or 3
    ns.Log("interrupt %s spell=%s lockout=%s", tostring(number), spell, duration)
    if ns.SoundEnabled("interruptSuccess") then
        PlaySoundFile(ns.VoiceFile("interrupted"), "Master")
    end
    if ns.db.interrupts.lockout then
        local state = PlateState(unit, number)
        if state and state.uf then ShowLockout(state, spell, duration) end
    end
end

function ns.TestLockout()
    local plate = C_NamePlate.GetNamePlateForUnit("target")
    local state = plate and plate.UnitFrame and ns.plateStates[plate.UnitFrame]
    if not state then
        print(ns.L["|cff33ccffArenaHelper|r: target something with a nameplate first (e.g. a training dummy)"])
        return
    end
    PlaySoundFile(ns.VoiceFile("interrupted"), "Master")
    ShowLockout(state, 47528, 3)
end

ns.RegisterPlateModule({
    Remove = function(_, state)
        if icons[state] then icons[state]:Hide() end
    end,
})

for _, event in ipairs({ "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_CHANNEL_STOP", "UNIT_SPELLCAST_EMPOWER_STOP" }) do
    ns.On(event, OnStop)
end

ns.OnInit(function()
    local own = CreateFrame("Frame")
    own:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
    own:SetScript("OnEvent", function(_, _, _, _, spellID)
        local id = ns.Readable(spellID)
        if id and LOCKOUT[id] then
            lastOwnKick = { time = GetTime(), spell = id }
        end
    end)
end)
