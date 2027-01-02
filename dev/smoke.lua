local root = arg[1] or "ArenaHelper"
local unknown = {}

local function Permissive(name)
    local obj = { __name = name }
    return setmetatable(obj, {
        __index = function(t, k)
            local child = function(self, ...)
                if k:match("^Get") or k:match("^Is") then return nil end
                if k == "CreateTexture" or k == "CreateFontString" or k == "CreateMaskTexture" then
                    return Permissive(name .. "." .. k)
                end
                return nil
            end
            rawset(t, k, child)
            return child
        end,
    })
end

local frames = {}
local NewFrame
function NewFrame(kind, name, parent, template)
    local f = Permissive(kind)
    f.scripts = {}
    f.events = {}
    f.SetScript = function(self, script, fn) self.scripts[script] = fn end
    f.GetScript = function(self, script) return self.scripts[script] end
    f.RegisterEvent = function(self, e) self.events[e] = true end
    f.RegisterUnitEvent = function(self, e) self.events[e] = true end
    f.UnregisterAllEvents = function(self) self.events = {} end
    f.GetUnit = function(self) return self.unit end
    f.SetUnit = function(self, u) self.unit = u end
    f.GetName = function() return name end
    f.GetFrameLevel = function() return 1 end
    f.GetID = function() return 1 end
    f.IsShown = function(self) return self.shown end
    f.Show = function(self) self.shown = true end
    f.Hide = function(self) self.shown = false end
    f.IsForbidden = function() return false end
    f.AddAuraGroup = function(self, key, filter, opts)
        assert(type(key) == "string" and type(filter) == "string" and type(opts) == "table", "AddAuraGroup args")
        if opts.initializeFrame then opts.initializeFrame(Permissive("AuraButton")) end
    end
    f.AddAuraSlot = function(self, key, filter, opts)
        if opts.initializeFrame then opts.initializeFrame(Permissive("AuraButton")) end
    end
    f.Text = Permissive("Text")
    if kind == "StatusBar" then
        f.fill = { owner = f, width = 0 }
        f.SetMinMaxValues = function(self, lo, hi) self.lo, self.hi = lo, hi end
        f.GetStatusBarTexture = function(self) return self.fill end
        f.SetValue = function(self, v)
            local frac = math.max(0, math.min(1, (v - self.lo) / (self.hi - self.lo)))
            local w = frac * 100
            if w ~= self.fill.width then
                self.fill.width = w
                for _, probe in ipairs(self.fill.probes or {}) do
                    if probe.scripts.OnSizeChanged then probe.scripts.OnSizeChanged(probe, w, 4) end
                end
            end
        end
    end
    f.SetPoint = function(self, point, rel)
        if type(rel) == "table" and type(rawget(rel, "owner")) == "table" then
            rel.probes = rel.probes or {}
            table.insert(rel.probes, self)
        end
    end
    if template == "SpellDiminishStatusTrayItemTemplate" then
        f.Icon = Permissive("Icon")
        f.Cooldown = NewFrame("Cooldown")
        f.ImmunityIndicator = NewFrame("Frame")
    end
    if name then _G[name] = f; _G[name .. "Text"] = Permissive("t"); _G[name .. "Low"] = Permissive("t"); _G[name .. "High"] = Permissive("t") end
    table.insert(frames, f)
    return f
end

local function Fire(event, ...)
    for _, f in ipairs(frames) do
        if f.events[event] and f.scripts.OnEvent then
            f.scripts.OnEvent(f, event, ...)
        end
    end
end

local plates = {}
local function NewPlate(unit)
    local uf = NewFrame("UnitFrame")
    uf.unit = unit
    uf.healthBar = Permissive("healthBar")
    uf.name = Permissive("name")
    uf.HealthBarsContainer = Permissive("HealthBarsContainer")
    uf.castBar = Permissive("castBar")
    uf.castBar.Text = Permissive("castText")
    local plate = NewFrame("NamePlate")
    plate.UnitFrame = uf
    plates[unit] = plate
    return plate
end

local hooks = {}
local units = {
    nameplate1 = { player = true, hostile = true, class = "ROGUE", name = "Enemy", realm = "R" },
    nameplate2 = { player = true, hostile = false, class = "PRIEST", name = "Friend", realm = "R" },
    nameplate3 = { minion = true, hostile = true, channel = true },
    nameplate4 = { pet = true, hostile = true, ctype = "Demon" },
    nameplate5 = { pet = true, hostile = true, ctype = "Beast" },
    nameplate6 = { hostile = true },
    arena1 = { player = true, hostile = true, class = os.getenv("AH_ARENA1") or "ROGUE", name = "Enemy", realm = "R" },
    player = { player = true, class = "MAGE", name = "Me", realm = "R" },
    party1 = { player = true, class = "PRIEST", name = "Heal", realm = "R" },
}

local env = {
    issecretvalue = function() return false end,
    hooksecurefunc = function(a, b, c)
        if type(a) == "string" then hooks[a] = b else
            local original = a[b]
            a[b] = function(self, ...) if original then original(self, ...) end c(self, ...) end
        end
    end,
    CreateFrame = NewFrame,
    C_Timer = { After = function(_, fn) fn() end, NewTicker = function() return { Cancel = function() end } end, NewTimer = function() return { Cancel = function() end } end },
    C_AddOns = { GetAddOnMetadata = function() return "0.1.0" end, GetNumAddOns = function() return 0 end },
    C_CVar = {
        GetCVar = function(n) return "0" end,
        SetCVar = function() end,
        GetCVarBitfield = function() return true end,
        SetCVarBitfield = function() end,
    },
    C_Spell = { GetSpellTexture = function(id) return id end },
    C_NamePlate = {
        GetNamePlateForUnit = function(u) return plates[u] end,
    },
    Enum = {
        NamePlateSimplifiedType = { Minion = 1 },
        NamePlateEnemyPlayerAuraDisplay = { LossOfControl = 1, Buffs = 2 },
        NamePlateFriendlyPlayerAuraDisplay = { LossOfControl = 1 },
    },
    AnchorUtil = { FlowLayoutAxis = { Horizontal = 1 }, FlowDirection = { Left = 1, Right = 2, Down = 3 } },
    AuraContainerSortMethod = { Default = 1 },
    AuraContainerSortDirection = { Normal = 1 },
    CustomAuraContainerAuraProcessingPolicy = { None = 0, ProcessAura = 1 },
    CurveConstants = { ScaleTo100 = 1 },
    RAID_CLASS_COLORS = { WARRIOR = { r = 1, g = 0.5, b = 0.2 }, MAGE = { r = 0.2, g = 0.8, b = 1 } },
    C_ClassColor = { GetClassColor = function() return { r = 1, g = 1, b = 1 } end },
    UnitClassBase = function(u) return "ROGUE" end,
    CLASS_ICON_TCOORDS = { ROGUE = { 0, 1, 0, 1 }, PRIEST = { 0, 1, 0, 1 } },
    STANDARD_TEXT_FONT = "font",
    Settings = {
        RegisterCanvasLayoutCategory = function() return { GetID = function() return 1 end } end,
        RegisterAddOnCategory = function() end,
        RegisterCanvasLayoutSubcategory = function() return {} end,
        OpenToCategory = function() end,
    },
    SlashCmdList = {},
    InCombatLockdown = function() return false end,
    IsInInstance = function() return true, "arena" end,
    IsActiveBattlefieldArena = function() return true end,
    issecure = function() return false end,
    GetTime = function() return 1 end,
    GetNormalizedRealmName = function() return "R" end,
    GetArenaOpponentSpec = function() return 259 end,
    GetSpecializationInfoByID = function() return 259, "Assassination" end,
    UnitIsUnit = function(a, b) return a == b end,
    UnitIsPlayer = function(u) return units[u] and units[u].player or false end,
    UnitReaction = function(u) return units[u] and units[u].hostile and 2 or 5 end,
    UnitIsOtherPlayersPet = function(u) return units[u] and units[u].pet or false end,
    UnitIsMinion = function(u) return units[u] and (units[u].minion or units[u].pet) or false end,
    UnitCreatureType = function(u) return units[u] and units[u].ctype end,
    UnitClass = function(u) return "Class", units[u] and units[u].class end,
    UnitName = function(u) return units[u] and units[u].name, units[u] and units[u].realm end,
    UnitHealth = function() return 1000 end,
    UnitHealthPercent = function() return 50 end,
    UnitChannelInfo = function(u) return units[u] and units[u].channel and "Psyfiend" or nil end,
    UnitCastingInfo = function(u) return (u == "nameplate1" and os.getenv("AH_CASTING")) and "Cyclone" or nil end,
    UnitCastingDuration = function() return { GetRemainingDuration = function() return 1.1 end } end,
    UnitChannelDuration = function() return nil end,
    AbbreviateNumbers = function(n) return tostring(n) end,
    date = os.date,
    print = print,
    strsplit = function(sep, s, limit)
        local out = {}
        for part in (s .. sep):gmatch("(.-)%" .. sep) do table.insert(out, part) end
        return table.unpack(out)
    end,
    strtrim = function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end,
    wipe = function(t) for k in pairs(t) do t[k] = nil end return t end,
    unpack = table.unpack,
    PlaySoundFile = function() end,
    UnitInRange = function() return true, true end,
    UnitIsConnected = function() return true end,
    GetLocale = function() return os.getenv("AH_LOCALE") or "enUS" end,
    CreateColor = function(r, g, b, a) return { GetRGBA = function() return r, g, b, a end } end,
}
local soundHandles = 0
env.C_UnitAuras = {
    AddAuraSound = function(trigger, info)
        assert(trigger and info.unitToken and info.spellID and info.soundFileName, "AddAuraSound args")
        soundHandles = soundHandles + 1
        return soundHandles
    end,
    RemoveAuraSound = function() end,
    GetUnitAuraBySpellID = function() return nil end,
}
env.Enum.UnitAuraSoundTrigger = { Added = 1, Removed = 2 }
local spoken = {}
env.C_VoiceChat = {
    SpeakText = function(voice, text, rate, volume) table.insert(spoken, tostring(text) .. "@" .. tostring(volume)) end,
    GetTtsVoices = function() return { { voiceID = 0, name = "Huihui" }, { voiceID = 1, name = "Zira" } } end,
}
env.C_CurveUtil = { EvaluateColorValueFromBoolean = function(b, t, f) return b and t or f end }
env.C_Spell.GetSpellName = function(id) return id == 360806 and "Sleep Walk" or ("spell" .. id) end
env.Enum.PvPMatchState = { Engaged = 3 }
env.C_PvP = { IsMatchConsideredArena = function() return true end, GetActiveMatchState = function() return 3 end }
env.C_Spell.IsSpellCrowdControl = function(id) return id % 2 == 0 end
env.C_Secrets = { ShouldAurasBeSecret = function() return false end, GetSpellAuraSecrecy = function() return 0 end }
env.C_CVar.GetCVarBool = function() return false end
env.UnitGroupRolesAssigned = function(u) return u == "party1" and "HEALER" or "DAMAGER" end
env.UnitExists = function(u) return u == "party1" or u == "party2" or u == "player" end
env.UnitIsDeadOrGhost = function() return false end
env.GetPlayerInfoByGUID = function() return "Rogue", "ROGUE", "Human", "Human", 2, "Kicker", "R" end
env.UIParent = NewFrame("UIParent")
for _, n in ipairs({ "PlayerFrame", "TargetFrame", "FocusFrame", "PetFrame" }) do
    local f = NewFrame("UnitFrame", n)
    f.portrait = Permissive("portrait")
    f.portrait.GetWidth = function() return 60 end
end
for i = 1, 3 do
    local f = NewFrame("Frame", "CompactPartyFrameMember" .. i)
    f.unit = i == 1 and "player" or ("party" .. (i - 1))
    f.buffFrames = { { cooldown = NewFrame("Cooldown") } }
    NewFrame("Frame", "sArenaEnemyFrame" .. i)
end
local trayItem = NewFrame("Frame")
trayItem.Icon = Permissive("Icon")
trayItem.Cooldown = NewFrame("Cooldown")
trayItem.ImmunityIndicator = NewFrame("Frame")
trayItem.categoryInfo = { category = 7 }
trayItem.isEditModePreview = false
local tray = NewFrame("Frame")
tray.GetChildren = function() return trayItem end
tray.CreateTrayItemForCategory = function() end
env.CompactArenaFrame = { memberUnitFrames = { { SpellDiminishStatusTray = tray } } }
env.CompactArenaFrame_Generate = function() end
env.CompactUnitFrame_UtilSetBuff = function() end
env.CompactUnitFrame_UpdateAuras = function() end
env.CompactUnitFrame_SetUnit = function() end
if os.getenv("AH_FRAMESORT_RESTO") then
    env.FrameSortApi = { v3 = { Enemy = {
        GetAssignments = function() return { { Unit = "arena1", Role = "HEALER", SpecId = 105, Source = "Manual" } } end,
        RegisterAssignmentsChangedCallback = function() return true end,
    } } }
end
env.CompactUnitFrame_UpdateName = function() end
env.CompactUnitFrame_UpdateHealthColor = function() end
env.CompactUnitFrame_UpdateCenterStatusIcon = function() end
env.DefaultCompactUnitFrameSetup = function() end
env.DefaultCompactMiniFrameSetup = function() end

setmetatable(env, {
    __index = function(_, k)
        local v = rawget(_G, k)
        if v == nil then unknown[k] = true end
        return v
    end,
})
env._G = env

local ns = {}
local toc = io.open(root .. "/ArenaHelper.toc"):read("a")
for file in toc:gmatch("\n([%w_/]+%.lua)") do
    local chunk = assert(loadfile(root .. "/" .. file, "t", env))
    chunk("ArenaHelper", ns)
end

Fire("ADDON_LOADED", "ArenaHelper")
ns.db.debug = true
Fire("PLAYER_ENTERING_WORLD")
for unit in pairs(units) do
    if unit:find("^nameplate") then
        NewPlate(unit)
        Fire("NAME_PLATE_UNIT_ADDED", unit)
    end
end
plates.target = plates.nameplate1
Fire("PLAYER_TARGET_CHANGED")
Fire("ARENA_OPPONENT_UPDATE")
for name, fn in pairs(hooks) do
    for _, plate in pairs(plates) do fn(plate.UnitFrame) end
end
trayItem.Cooldown.SetCooldown(trayItem.Cooldown, 1, 20)
Fire("UNIT_SPELLCAST_INTERRUPTED", "player", "guid", 123, "kickerGUID")
Fire("UNIT_SPELLCAST_SUCCEEDED", "player", "g", 1766)
Fire("UNIT_SPELLCAST_INTERRUPTED", "arena1", "guid", 456, "meGUID")
Fire("PLAYER_TARGET_CHANGED")
Fire("PLAYER_FOCUS_CHANGED")
Fire("UNIT_TARGET", "arena1")

Fire("GROUP_ROSTER_UPDATE")
Fire("UNIT_AURA", "player")
ns.db.raidHots.mode = "custom"
ns.RefreshRaidHots()
for _, fn in pairs({ ns.RefreshSounds, ns.RefreshClassBuff, ns.RefreshPortraits, ns.RefreshPersonal }) do fn() end
env.C_NamePlate.SetNamePlateSize = function(w, h) assert(w and h) end
ns.ApplyPlateSize()
ns.PreviewHealerCC()
ns.RefreshHealerCC()
ns.PreviewDR()
ns.db.dr.anchor = "LEFT"
ns.PreviewDR()
env.C_PvP.GetArenaCrowdControlDuration = function() return {} end
env.C_Timer.NewTimer = function(_, fn) return { Cancel = function() end } end
ns.SetTestMode(true)
ns.RefreshPlates()
ns.RefreshTrinkets()
ns.SetTestMode(false)
print("sound handles registered: " .. soundHandles)
env.SlashCmdList.ARENAHELPER("dump")
env.SlashCmdList.ARENAHELPER("cpu")
env.SlashCmdList.ARENAHELPER("help")
ns.TestCastDecode()
ns.TestCastDecode(161356)
ns.TestCastDecode(118)
ns.TestCastDecode(5)
ns.TestCastDecode(999999)
Fire("UNIT_SPELLCAST_START", "arena2", "guid", 360806)
Fire("UNIT_SPELLCAST_START", "nameplate1", "guid", 118)
for _, fr in ipairs(frames) do
    if fr.scripts.OnUpdate then
        for _ = 1, 40 do fr.scripts.OnUpdate(fr, 0.016) end
    end
end
for _, plate in pairs(plates) do
    plate.UnitFrame.HealthBarsContainer.SetHeight(plate.UnitFrame.HealthBarsContainer, 5)
end
for unit in pairs(units) do
    if unit:find("^nameplate") then Fire("NAME_PLATE_UNIT_REMOVED", unit) end
end
ns.RefreshPlates()

for _, line in ipairs(env.ArenaHelperDB.log) do print(line) end
local missing = {}
for k in pairs(unknown) do table.insert(missing, k) end
table.sort(missing)
print("unknown globals: " .. table.concat(missing, ", "))
print("SMOKE OK")
