local _, ns = ...

local BUFFS = {
    DRUID = { icon = 1126, ids = { 1126 } },
    EVOKER = { icon = 381748, ids = { 381748, 381732, 381758, 381741, 381746, 381749, 381750, 381751, 381752, 381753, 381754, 381756, 381757 } },
    MAGE = { icon = 1459, ids = { 1459 } },
    PRIEST = { icon = 21562, ids = { 21562 } },
    SHAMAN = { icon = 462854, ids = { 462854 } },
    WARRIOR = { icon = 6673, ids = { 6673 } },
}

local marks = {}
local buff
local watchers = {}

local function HasBuff(unit)
    if C_Secrets and C_Secrets.ShouldAurasBeSecret and C_Secrets.ShouldAurasBeSecret() then return nil end
    for _, id in ipairs(buff.ids) do
        local aura = C_UnitAuras.GetUnitAuraBySpellID(unit, id)
        if issecretvalue(aura) then return nil end
        if aura then return true end
    end
    return false
end

local function Mark(frame)
    local mark = marks[frame]
    if not mark then
        mark = frame:CreateTexture(nil, "OVERLAY")
        mark:SetTexture(C_Spell.GetSpellTexture(buff.icon))
        mark:SetDesaturated(true)
        mark:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        marks[frame] = mark
    end
    local size = ns.db.classBuff.size
    mark:SetSize(size, size)
    mark:ClearAllPoints()
    mark:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -2, -2)
    return mark
end

local function UpdateFrame(frame)
    if issecretvalue(frame) or frame:IsForbidden() then return end
    local unit = frame.unit
    if not unit or issecretvalue(unit) or not ns.Readable(UnitExists(unit)) then
        if marks[frame] then marks[frame]:Hide() end
        return
    end
    local connected = ns.Readable(UnitIsConnected(unit))
    local rangeValue, rangeChecked = UnitInRange(unit)
    local inRange = unit == "player" or ns.Readable(rangeChecked) == false or ns.Readable(rangeValue) ~= false
    local dead = ns.Readable(UnitIsDeadOrGhost(unit))
    local has = nil
    if connected and inRange and not dead then
        has = HasBuff(unit)
    end
    local missing = has == false
    if (marks[frame] and marks[frame]:IsShown() or false) ~= missing then
        ns.Log("classbuff %s missing=%s connected=%s range=%s dead=%s", unit, missing, connected, inRange, dead)
    end
    if not missing then
        if marks[frame] then marks[frame]:Hide() end
    else
        Mark(frame):Show()
    end
end

local function UpdateAll()
    if buff and ns.testMode and ns.db.classBuff.enabled then
        ns.ForEachGroupFrame(function(frame) Mark(frame):Show() end)
        return
    end
    if not (buff and ns.db.classBuff.enabled) then
        for _, mark in pairs(marks) do mark:Hide() end
        return
    end
    ns.ForEachGroupFrame(UpdateFrame)
end

local scheduled = false
local function Schedule()
    if scheduled then return end
    scheduled = true
    C_Timer.After(0.3, function()
        scheduled = false
        UpdateAll()
    end)
end

ns.RefreshClassBuff = UpdateAll
ns.OnTestMode(function(on)
    if not on then
        for _, mark in pairs(marks) do mark:Hide() end
    end
    UpdateAll()
end)

ns.OnInit(function()
    buff = BUFFS[select(2, UnitClass("player"))]
    if not buff then return end
    local pairsOfUnits = { { "player", "party1" }, { "party2", "party3" }, { "party4" } }
    for _, units in ipairs(pairsOfUnits) do
        local watcher = CreateFrame("Frame")
        watcher:RegisterUnitEvent("UNIT_AURA", units[1], units[2])
        watcher:RegisterUnitEvent("UNIT_IN_RANGE_UPDATE", units[1], units[2])
        watcher:RegisterUnitEvent("UNIT_CONNECTION", units[1], units[2])
        watcher:RegisterUnitEvent("UNIT_FLAGS", units[1], units[2])
        watcher:SetScript("OnEvent", function()
            Schedule()
        end)
        table.insert(watchers, watcher)
    end
end)

for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "GROUP_ROSTER_UPDATE", "PLAYER_REGEN_ENABLED" }) do
    ns.On(event, Schedule)
end
