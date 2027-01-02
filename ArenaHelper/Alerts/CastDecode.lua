local _, ns = ...

local CLIPS = {
    [33786] = "Cyclone",
    [339] = "entanglingRoots",
    [2637] = "hibernate",
    [118] = "Polymorph", [28271] = "Polymorph", [28272] = "Polymorph", [61305] = "Polymorph",
    [61721] = "Polymorph", [61780] = "Polymorph", [126819] = "Polymorph", [161353] = "Polymorph",
    [161354] = "Polymorph", [161355] = "Polymorph", [161372] = "Polymorph", [277787] = "Polymorph",
    [277792] = "Polymorph", [321395] = "Polymorph", [391622] = "Polymorph",
    [113724] = "RingofFrost",
    [51514] = "Hex", [210873] = "Hex", [211004] = "Hex", [211010] = "Hex", [211015] = "Hex",
    [269352] = "Hex", [277778] = "Hex", [277784] = "Hex", [309328] = "Hex",
    [204437] = "lightningLasso", [305483] = "lightningLasso",
    [5782] = "Fear",
    [6358] = "seduction",
    [710] = "Banish",
    [30283] = "shadowFury",
    [605] = "MindControl", [205364] = "MindControl",
    [9484] = "ShackleUndead",
    [360806] = "sleepWalk",
    [20066] = "Repentance",
    [10326] = "Turnevil",
    [1513] = "ScareBeast",
}
local UNITS = {
    arena1 = 1, arena2 = 2, arena3 = 3,
    arenapet1 = 1, arenapet2 = 2, arenapet3 = 3,
}
local READ_FRAMES = 2
local RESET_FRAMES = 2

local bank = {}
local queue = {}
local lastCast = {}
local driver
local phase = "idle"
local frames = 0
local current

local function NewBar(parent, low, high, entry, key)
    local bar = CreateFrame("StatusBar", nil, parent)
    bar:SetSize(100, 4)
    bar:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 0, 0)
    bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
    bar:SetMinMaxValues(low, high)
    bar:SetValue(low)
    local probe = CreateFrame("Frame", nil, bar)
    local fill = bar:GetStatusBarTexture()
    probe:SetPoint("TOPLEFT", fill, "TOPLEFT")
    probe:SetPoint("BOTTOMRIGHT", fill, "BOTTOMRIGHT")
    probe:SetScript("OnSizeChanged", function()
        if phase == "read" then entry[key] = true end
    end)
    return bar
end

local function Play(number, clip)
    local c = ns.db.castDecode
    local numberFile = number and (ns.SoundFile("num" .. number):gsub("%.ogg$", ".mp3"))
    local clipFile = ns.VoiceFile(clip)
    if not (c.number and numberFile) then
        PlaySoundFile(clipFile, "Master")
    elseif c.spellFirst then
        PlaySoundFile(clipFile, "Master")
        C_Timer.After(c.gap, function() PlaySoundFile(numberFile, "Master") end)
    else
        PlaySoundFile(numberFile, "Master")
        C_Timer.After(c.gap, function() PlaySoundFile(clipFile, "Master") end)
    end
end

local function Evaluate()
    local matched
    local fired = 0
    for _, entry in ipairs(bank) do
        if entry.a then fired = fired + 1 end
        if entry.a and not entry.b then
            matched = entry.id
        end
    end
    ns.Log("cast decode %s fired=%d matched=%s", current.label, fired, matched)
    if matched and current.play then
        Play(current.number, CLIPS[matched])
    end
    if current.callback then current.callback(matched) end
end

local function Reset()
    for _, entry in ipairs(bank) do
        entry.barA:SetValue(entry.id - 0.5)
        entry.barB:SetValue(entry.id + 0.5)
    end
end

local function Begin(job)
    current = job
    for _, entry in ipairs(bank) do
        entry.a, entry.b = false, false
    end
    phase = "read"
    frames = 0
    for _, entry in ipairs(bank) do
        entry.barA:SetValue(job.value)
        entry.barB:SetValue(job.value)
    end
    driver:Show()
end

local function OnUpdate()
    frames = frames + 1
    if phase == "read" and frames >= READ_FRAMES then
        Evaluate()
        phase = "reset"
        frames = 0
        Reset()
    elseif phase == "reset" and frames >= RESET_FRAMES then
        phase = "idle"
        current = nil
        local nextJob = table.remove(queue, 1)
        if nextJob then
            Begin(nextJob)
        else
            driver:Hide()
        end
    end
end

local function Submit(job)
    if not driver then return end
    if phase == "idle" then
        Begin(job)
    elseif #queue < 6 then
        table.insert(queue, job)
    end
end

local function Build()
    driver = CreateFrame("Frame", nil, UIParent)
    driver:SetSize(100, 4)
    driver:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", 0, 0)
    driver:SetAlpha(0)
    driver:EnableMouse(false)
    driver:SetFrameStrata("BACKGROUND")
    driver:SetScript("OnUpdate", OnUpdate)
    local sorted = {}
    for id in pairs(CLIPS) do table.insert(sorted, id) end
    table.sort(sorted)
    for _, id in ipairs(sorted) do
        local entry = { id = id }
        entry.barA = NewBar(driver, id - 0.5, id + 0.5, entry, "a")
        entry.barB = NewBar(driver, id + 0.5, id + 1.5, entry, "b")
        table.insert(bank, entry)
    end
    phase = "reset"
    frames = 0
    driver:Show()
end

local function Describe(value)
    if value == nil then return "nil" end
    if issecretvalue(value) then return "secret" end
    return tostring(value)
end

local function CastSpellID(unit, event)
    if event == "UNIT_SPELLCAST_CHANNEL_START" then
        return select(8, UnitChannelInfo(unit))
    end
    return select(9, UnitCastingInfo(unit))
end

local function OnCast(unit, event, spellID)
    local c = ns.db.castDecode
    if not c.enabled or not (ns.InArena() or ns.db.sounds.everywhere) then return end
    if type(unit) ~= "string" or issecretvalue(unit) then return end
    local number = UNITS[unit]
    if not number and unit:find("^nameplate") and ns.Readable(UnitIsPlayer(unit)) and ns.IsHostile(unit) then
        number = ns.ArenaIndex(unit)
    end
    if not number then return end
    local fromEvent = spellID
    if spellID == nil then spellID = CastSpellID(unit, event) end
    ns.Log("cast event %s %s event=%s info=%s", unit, event, Describe(fromEvent), Describe(spellID))
    if spellID == nil then return end
    local now = GetTime()
    if lastCast[number] and now - lastCast[number] < 0.25 then return end
    lastCast[number] = now
    Submit({ value = spellID, number = number, play = true, label = unit })
end

function ns.TestCastDecode(value)
    value = type(value) == "number" and value or 360806
    local expected = CLIPS[value] and value or nil
    Submit({ value = value, number = 2, play = true, label = "selftest", callback = function(matched)
        print("|cff33ccffArenaHelper|r: " .. (matched == expected and "cast decode OK" or ("cast decode FAILED (" .. tostring(matched) .. ")")))
    end })
end

ns.OnInit(function()
    Build()
    for _, event in ipairs({ "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_CHANNEL_START" }) do
        ns.On(event, function(name, unit, _, spellID)
            OnCast(unit, name, spellID)
        end)
    end
end)
