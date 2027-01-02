local _, ns = ...

local Readable = ns.Readable

local nonHunterPetTypes = {
    ["Demon"] = true, ["Undead"] = true,
    ["恶魔"] = true, ["亡灵"] = true, ["元素生物"] = true,
    ["惡魔"] = true, ["不死族"] = true, ["元素"] = true,
    ["Dämon"] = true, ["Untoter"] = true, ["Elementar"] = true,
    ["Démon"] = true, ["Mort-vivant"] = true, ["Élémentaire"] = true,
    ["Demonio"] = true, ["No-muerto"] = true,
    ["Demônio"] = true, ["Morto-vivo"] = true, ["Elemental"] = true,
    ["Демон"] = true, ["Нежить"] = true, ["Элементаль"] = true,
    ["악마"] = true, ["언데드"] = true, ["정령"] = true,
}

ns.OnInit(function()
    if not (C_CreatureInfo and C_CreatureInfo.GetCreatureTypeInfo) then return end
    for _, typeID in ipairs({ 3, 4, 6 }) do
        local info = C_CreatureInfo.GetCreatureTypeInfo(typeID)
        if info and info.name then
            nonHunterPetTypes[info.name] = true
        end
    end
end)

local arenaSlotByName = {}

function ns.IsHostile(unit)
    local reaction = UnitReaction(unit, "player")
    if issecretvalue(reaction) then return true end
    return (not reaction) or reaction < 5
end

function ns.Classify(unit)
    if Readable(UnitIsUnit(unit, "player")) then return "self" end
    local hostile = ns.IsHostile(unit)
    if Readable(UnitIsPlayer(unit)) then
        return hostile and "enemyPlayer" or "friendlyPlayer"
    end
    if not hostile then return "friendlyNpc" end
    if Readable(UnitIsOtherPlayersPet(unit)) then return "enemyPet" end
    if Readable(UnitIsMinion(unit)) then return "enemyTotem" end
    return "enemyNpc"
end

function ns.IsNonHunterPet(unit)
    local creatureType = Readable(UnitCreatureType(unit))
    return creatureType ~= nil and nonHunterPetTypes[creatureType] == true
end

function ns.UnitClassToken(unit)
    local _, class = UnitClass(unit)
    return Readable(class)
end

local function NameKey(unit)
    local name, realm = UnitName(unit)
    if issecretvalue(name) or issecretvalue(realm) or not name or name == "" or name == UNKNOWNOBJECT or name == UNKNOWN then return nil end
    if not realm or realm == "" then
        realm = GetNormalizedRealmName()
        if issecretvalue(realm) or not realm then return nil end
    end
    return name .. "-" .. realm
end

function ns.ArenaIndex(unit)
    if not IsActiveBattlefieldArena() then return nil end
    local key = NameKey(unit)
    if not key then return nil end
    local cached = arenaSlotByName[key]
    if cached then return cached end
    for i = 1, 3 do
        if NameKey("arena" .. i) == key then
            arenaSlotByName[key] = i
            ns.Log("arena match %s -> arena%d", key, i)
            return i
        end
    end
    return nil
end

function ns.EnemyHasClass(class)
    local unknown = false
    for i = 1, 3 do
        local unit = "arena" .. i
        local token = ns.UnitClassToken(unit)
        if token == class then return true end
        if token == nil and ns.Readable(UnitExists(unit)) ~= false then unknown = true end
    end
    return unknown
end

local function FrameSortAssignments()
    local api = FrameSortApi and FrameSortApi.v3 and FrameSortApi.v3.Enemy
    if not (api and api.GetAssignments) then return nil end
    local ok, list = pcall(api.GetAssignments, api)
    if not ok or type(list) ~= "table" then return nil end
    local byUnit = {}
    for _, entry in ipairs(list) do
        if type(entry) == "table" and entry.Unit then
            byUnit[entry.Unit] = entry
        end
    end
    return byUnit
end

function ns.EnemyHasRestoDruid()
    local assignments = FrameSortAssignments()
    for i = 1, 3 do
        local unit = "arena" .. i
        local entry = assignments and assignments[unit]
        local specId = entry and ns.Readable(entry.SpecId)
        local role = entry and ns.Readable(entry.Role)
        if specId == 105 then return true end
        local class = ns.UnitClassToken(unit)
        if class == nil and ns.Readable(UnitExists(unit)) ~= false and role ~= "DAMAGER" and role ~= "TANK" then return true end
        if class == "DRUID" then
            if role == nil then
                role = ns.Readable(UnitGroupRolesAssigned(unit))
            end
            if role == nil or role == "NONE" or role == "HEALER" then return true end
        end
    end
    return false
end

ns.OnInit(function()
    local api = FrameSortApi and FrameSortApi.v3 and FrameSortApi.v3.Enemy
    if api and api.RegisterAssignmentsChangedCallback then
        pcall(api.RegisterAssignmentsChangedCallback, api, function()
            if ns.RefreshPurge then ns.RefreshPurge() end
        end)
    end
end)

function ns.FrameNumber(index)
    local api = FrameSortApi and FrameSortApi.v3 and FrameSortApi.v3.Frame
    if index and api and api.FrameNumberForUnit then
        local ok, number = pcall(api.FrameNumberForUnit, api, "arena" .. index)
        number = ok and ns.Readable(number)
        if type(number) == "number" and number > 0 then return number end
    end
    return index
end

local function ResetArenaCache()
    wipe(arenaSlotByName)
end

ns.On("PLAYER_ENTERING_WORLD", ResetArenaCache)
ns.On("GROUP_ROSTER_UPDATE", ResetArenaCache)
ns.On("ARENA_PREP_OPPONENT_SPECIALIZATIONS", ResetArenaCache)
