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
    for i = 1, 3 do
        if ns.UnitClassToken("arena" .. i) == class then return true end
    end
    return false
end

function ns.EnemyHasRestoDruid()
    for i = 1, 3 do
        local unit = "arena" .. i
        if ns.UnitClassToken(unit) == "DRUID" then
            local role = ns.Readable(UnitGroupRolesAssigned(unit))
            if role == nil or role == "NONE" or role == "HEALER" then return true end
        end
    end
    return false
end

local function ResetArenaCache()
    wipe(arenaSlotByName)
end

ns.On("PLAYER_ENTERING_WORLD", ResetArenaCache)
ns.On("GROUP_ROSTER_UPDATE", ResetArenaCache)
ns.On("ARENA_PREP_OPPONENT_SPECIALIZATIONS", ResetArenaCache)
