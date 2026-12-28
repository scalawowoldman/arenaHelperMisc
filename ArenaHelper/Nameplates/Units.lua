local _, ns = ...

local Readable = ns.Readable

local nonHunterPetTypes = {
    ["Demon"] = true, ["Undead"] = true, ["Elemental"] = true,
    ["恶魔"] = true, ["亡灵"] = true, ["元素生物"] = true,
    ["惡魔"] = true, ["不死族"] = true, ["元素"] = true,
}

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
    if issecretvalue(name) or issecretvalue(realm) or not name or name == "" then return nil end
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

local function ResetArenaCache()
    wipe(arenaSlotByName)
end

ns.On("PLAYER_ENTERING_WORLD", ResetArenaCache)
ns.On("GROUP_ROSTER_UPDATE", ResetArenaCache)
ns.On("ARENA_PREP_OPPONENT_SPECIALIZATIONS", ResetArenaCache)
