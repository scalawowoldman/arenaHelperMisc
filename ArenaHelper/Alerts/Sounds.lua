local _, ns = ...
local L = ns.L

local ROOT = "Interface\\AddOns\\ArenaHelper\\Sounds\\"
local FRIENDLY = { "player", "party1", "party2" }
local ENEMY = { "arena1", "arena2", "arena3" }
local ENEMY_PETS = { "arenapet1", "arenapet2", "arenapet3" }
local ENEMY_ALL = { "arena1", "arena2", "arena3", "arenapet1", "arenapet2", "arenapet3" }

ns.CUSTOM_SOUNDS = {
    { key = "PS_Alert", label = "Alert" },
    { key = "PS_Chime", label = "Chime" },
    { key = "PS_Horn", label = "Horn" },
    { key = "PS_Impact", label = "Impact" },
    { key = "PS_Ping", label = "Ping" },
    { key = "PS_Pop", label = "Pop" },
    { key = "PS_Radar", label = "Radar" },
    { key = "PS_Shock", label = "Shock" },
    { key = "PS_Swoosh", label = "Swoosh" },
    { key = "PS_Warm", label = "Warm" },
}

ns.VOICE_PACKS = {
    { key = "xyk", label = "Xia Yike (zh)" },
    { key = "xyk125", label = "Xia Yike (zh) 1.25x" },
    { key = "xyk150", label = "Xia Yike (zh) 1.5x" },
    { key = "xx", label = "Xiaoxiao (zh)" },
    { key = "xx125", label = "Xiaoxiao (zh) 1.25x" },
    { key = "xx150", label = "Xiaoxiao (zh) 1.5x" },
    { key = "en", label = "English female" },
    { key = "en125", label = "English female 1.25x" },
    { key = "en150", label = "English female 1.5x" },
}

local ALERTS = {
    { key = "kingsbane", units = FRIENDLY, ids = { 385627 }, voice = "kingsbane" },
    { key = "colossusSmash", units = FRIENDLY, ids = { 208086 }, voice = "colossusSmash" },
    { key = "feint", units = ENEMY, ids = { 1966 }, voice = "Feint" },
    { key = "grounding", units = ENEMY, ids = { 8178 }, voice = "Grounding" },
    { key = "devastatingWind", units = ENEMY, ids = { 466772 }, voice = "devastatingWind" },
    { key = "darkTransformation", units = ENEMY_PETS, ids = { 1233448 }, voice = "DarkTransformation" },
    { key = "darkTransformation", units = ENEMY, ids = { 377588, 1242654 }, voice = "DarkTransformation" },
    { key = "alterTimeDown", units = ENEMY, ids = { 342246, 110909 }, voice = "alterTimeDown", removed = true },
    { key = "personal", units = { "player" }, ids = { 377362, 378464, 10060 }, file = "PS_Pop" },
    { key = "trinket", units = ENEMY, ids = { 336126, 42292, 195710, 208683 }, voice = "Trinket" },
    { key = "shadowmeld", units = ENEMY, ids = { 58984 }, voice = "Shadowmeld" },
    { key = "stoneform", units = ENEMY, ids = { 65116, 20594 }, voice = "Stoneform" },
    { key = "fireblood", units = ENEMY, ids = { 265221 }, voice = "Fireblood" },
    { key = "willOfTheForsaken", units = ENEMY, ids = { 7744 }, voice = "WillOfTheForsaken" },
    { key = "everyMan", units = ENEMY, ids = { 59752 }, voice = "everyMan" },
    { key = "sanctuary", units = ENEMY, ids = { 210256 }, voice = "sanctuary" },
    { key = "feralFrenzy", units = FRIENDLY, ids = { 274837, 274838, 1244079 }, voice = "FeralFrenzy" },
    { key = "naturesSwiftness", units = ENEMY, ids = { 378081, 443454 }, voice = "NaturesSwiftness" },
    { key = "havoc", units = FRIENDLY, ids = { 80240 }, voice = "havoc" },
    { key = "psyfiend", units = FRIENDLY, ids = { 199845 }, voice = "psyfiend" },
}

ns.ALERT_SECTIONS = {
    { name = "General", toggle = "groupGeneral", keys = {
        { "trinket", "Enemy PvP trinket" },
        { "shadowmeld", "Enemy Shadowmeld" },
        { "stoneform", "Enemy Stoneform" },
        { "fireblood", "Enemy Fireblood" },
        { "willOfTheForsaken", "Enemy Will of the Forsaken (may not trigger)" },
        { "everyMan", "Enemy Every Man for Himself (may not trigger)" },
        { "personal", "I gain Precognition / Nullifying Shroud / Power Infusion (pop)" },
        { "healerCC", "Healer-in-CC voice" },
        { "interruptSuccess", "Interrupt success (our team)" },
    } },
    { name = "Warrior", toggle = "groupWarrior", keys = { { "colossusSmash", "Colossus Smash / Warbreaker (on my team)" } } },
    { name = "Paladin", toggle = "groupPaladin", keys = { { "sanctuary", "Enemy Blessing of Sanctuary" } } },
    { name = "Death Knight", toggle = "groupDeathKnight", keys = { { "darkTransformation", "Enemy Dark Transformation" } } },
    { name = "Rogue", toggle = "groupRogue", keys = { { "feint", "Enemy Feint" }, { "kingsbane", "Kingsbane (on my team)" } } },
    { name = "Druid", toggle = "groupDruid", keys = { { "feralFrenzy", "Feral Frenzy (on my team)" } } },
    { name = "Shaman", toggle = "groupShaman", keys = {
        { "grounding", "Enemy Grounding Totem" },
        { "naturesSwiftness", "Enemy Nature's Swiftness" },
        { "devastatingWind", "Enemy Devastating Wind" },
    } },
    { name = "Priest", toggle = "groupPriest", keys = { { "psyfiend", "Psyfiend (Psyflay on my team)" } } },
    { name = "Warlock", toggle = "groupWarlock", keys = { { "havoc", "Havoc (on my team)" } } },
    { name = "Mage", toggle = "groupMage", keys = { { "alterTimeDown", "Enemy Alter Time ends" } } },
}

local sectionByKey = {}
for _, section in ipairs(ns.ALERT_SECTIONS) do
    for _, entry in ipairs(section.keys) do
        sectionByKey[entry[1]] = section.toggle
    end
end

function ns.SoundEnabled(key)
    local s = ns.db.sounds
    local group = sectionByKey[key]
    return s[key] and (group == nil or s[group] ~= false)
end

local handles = {}
local providers = {}
local pending = false
local scheduled = false

function ns.VoiceFile(name)
    return ROOT .. ns.db.sounds.pack .. "\\" .. name .. ".ogg"
end

function ns.SoundFile(name)
    return ROOT .. name .. ".ogg"
end

local lastPlayed = {}
function ns.PlayVoice(name)
    local now = GetTime()
    if lastPlayed[name] and now - lastPlayed[name] < 3 then return end
    lastPlayed[name] = now
    PlaySoundFile(ns.VoiceFile(name), "Master")
end

function ns.RegisterSoundProvider(fn)
    table.insert(providers, fn)
end

function ns.AddAuraSound(unit, spellID, file, removed)
    if not (C_UnitAuras and C_UnitAuras.AddAuraSound and Enum.UnitAuraSoundTrigger) then return end
    local trigger = removed and Enum.UnitAuraSoundTrigger.Removed or Enum.UnitAuraSoundTrigger.Added
    if trigger == nil then return end
    local ok, handle = pcall(C_UnitAuras.AddAuraSound, trigger, {
        unitToken = unit,
        spellID = spellID,
        soundFileName = file,
        outputChannel = "Master",
    })
    if ok and handle then
        table.insert(handles, handle)
    elseif not ok then
        ns.Log("AddAuraSound failed %s %s: %s", unit, spellID, handle)
    end
end

local function Clear()
    for i = #handles, 1, -1 do
        C_UnitAuras.RemoveAuraSound(handles[i])
        handles[i] = nil
    end
end

local function Refresh()
    if InCombatLockdown() then
        pending = true
        return
    end
    pending = false
    Clear()
    local s = ns.db.sounds
    if not (ns.InArena() or s.everywhere) then
        ns.Log("sounds cleared (not in arena)")
        return
    end
    for _, alert in ipairs(ALERTS) do
        if ns.SoundEnabled(alert.key) then
            local file = alert.voice and ns.VoiceFile(alert.voice) or ns.SoundFile(alert.file)
            for _, unit in ipairs(alert.units) do
                for _, id in ipairs(alert.ids) do
                    ns.AddAuraSound(unit, id, file, alert.removed)
                end
            end
        end
    end
    local customFile = ns.SoundFile(s.customSound or "PS_Alert")
    for id in tostring(s.customEnemy or ""):gmatch("%d+") do
        for _, unit in ipairs(ENEMY_ALL) do
            ns.AddAuraSound(unit, tonumber(id), customFile)
        end
    end
    for id in tostring(s.customFriendly or ""):gmatch("%d+") do
        for _, unit in ipairs(FRIENDLY) do
            ns.AddAuraSound(unit, tonumber(id), customFile)
        end
    end
    for _, provider in ipairs(providers) do
        provider()
    end
    ns.Log("sounds registered: %d handles", #handles)
end

function ns.RefreshSounds()
    if scheduled then return end
    scheduled = true
    C_Timer.After(0, function()
        scheduled = false
        Refresh()
    end)
end

for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "ARENA_PREP_OPPONENT_SPECIALIZATIONS", "GROUP_ROSTER_UPDATE", "PVP_MATCH_STATE_CHANGED" }) do
    ns.On(event, ns.RefreshSounds)
end

ns.On("PLAYER_REGEN_ENABLED", function()
    if pending then ns.RefreshSounds() end
end)
