local _, ns = ...
local L = ns.L

local category
local sliderCount = 0

local PAGES = {
    {
        name = L["Nameplates"],
        note = L["Size changes may need /reload"],
        items = {
            { key = "plates.enabled", label = L["Enable nameplate module"] },
            { key = "plates.width", label = L["Health bar width (px)"], min = 60, max = 300, step = 1 },
            { key = "plates.classicTexture", label = L["Classic health bar texture"] },
            { key = "plates.healthHeight", label = L["Health bar height"], min = 4, max = 30, step = 0.1 },
            { key = "plates.healthText", label = L["Enemy health numbers"] },
            { key = "plates.hideCastText", label = L["Hide cast bar text"] },
            { key = "plates.arenaId", label = L["Arena: replace name with arena number"] },
            { key = "plates.arenaSpec", label = L["Arena: show spec next to number"] },
            { key = "plates.arenaIdScale", label = L["Arena number font scale"], min = 1, max = 3, step = 0.1 },
            { key = "plates.castId", label = L["Arena number on cast bar"] },
            { key = "plates.castIdSize", label = L["  Cast bar number size (/reload)"], min = 8, max = 30, step = 1 },
            { key = "plates.castLine", label = L["Cast bar text: number, spell, time left"] },
            { key = "plates.castLineSize", label = L["  Cast bar text size (/reload)"], min = 7, max = 20, step = 1 },
            { key = "plates.enemyClassIcon", label = L["Enemy class icon"] },
            { key = "plates.enemyClassIconSize", label = L["Enemy class icon size"], min = 12, max = 48, step = 1 },
            { key = "plates.targetIndicator", label = L["Target arrow"] },
            { key = "plates.targetIndicatorSize", label = L["Target arrow size"], min = 12, max = 48, step = 1 },
            { key = "plates.totemIndicator", label = L["Totem / Psyfiend highlight"] },
            { key = "plates.totemIconSize", label = L["Totem icon size"], min = 16, max = 56, step = 1 },
            { key = "plates.hideNonHunterPets", label = L["Only show hunter pets (hide demons, ghouls, ...)"] },
            { key = "plates.friendlyNameGreen", label = L["Green friendly names"] },
            { key = "plates.friendlyClassIcon", label = L["Friendly class icon"] },
            { key = "plates.friendlyClassIconSize", label = L["Friendly class icon size"], min = 16, max = 64, step = 1 },
        },
    },
    {
        name = L["Nameplate icons"],
        items = {
            { key = "auras.enemyBig", label = L["Enemy big icons (CC / defensives / offensives)"] },
            { key = "auras.enemyBigCC", label = L["  Crowd control"] },
            { key = "auras.enemyBigDisarm", label = L["  Disarms"] },
            { key = "auras.enemyBigDefensive", label = L["  Big / external defensives"] },
            { key = "auras.enemyBigImportant", label = L["  Important offensives"] },
            { key = "auras.enemyBigSize", label = L["  Icon size"], min = 16, max = 64, step = 1 },
            { key = "auras.enemyBigMax", label = L["  Max per group"], min = 1, max = 8, step = 1 },
            { key = "auras.friendlyCC", label = L["Friendly CC icons"] },
            { key = "auras.friendlyCCSize", label = L["  Icon size"], min = 16, max = 64, step = 1 },
            { key = "auras.enemyBigGap", label = L["  Enemy icon gap from bar"], min = -20, max = 60, step = 1 },
            { key = "auras.enemyBigY", label = L["  Enemy icon Y offset"], min = -60, max = 60, step = 1 },
            { key = "auras.friendlyCCMax", label = L["  Max icons"], min = 1, max = 8, step = 1 },
            { key = "auras.friendlyCCX", label = L["  Friendly icon X offset"], min = -60, max = 100, step = 1 },
            { key = "auras.friendlyCCY", label = L["  Friendly icon Y offset"], min = -60, max = 60, step = 1 },
            { button = L["Test mode (on / off)"], run = "ToggleTestMode" },
            { header = L["Purgeable buffs (Lifebloom)"] },
            { key = "auras.purgeMode", label = L["Show"], choices = "PURGE_MODES" },
            { key = "auras.purgeSize", label = L["  Icon size"], min = 14, max = 48, step = 1 },
            { key = "auras.purgeMax", label = L["  Max icons"], min = 1, max = 6, step = 1 },
            { key = "auras.purgeX", label = L["  X offset"], min = -150, max = 150, step = 1 },
            { key = "auras.purgeY", label = L["  Y offset"], min = -60, max = 120, step = 1 },
        },
    },
    {
        name = L["System CVars"],
        items = {
            { key = "cvars.enabled", label = L["Let ArenaHelper manage nameplate CVars"] },
            { key = "cvars.classColors", label = L["Class-colored health bars"] },
            { key = "cvars.friendlyNameOnly", label = L["Friendly name-only plates"] },
            { key = "cvars.unitFilter", label = L["Only pets and totems (hide guardians, friendly NPCs)"] },
            { key = "cvars.hideBlizzardPlayerAuras", label = L["Hide Blizzard player nameplate CC / buffs"] },
            { key = "cvars.scale", label = L["Apply scale settings"] },
            { key = "cvars.selectedScale", label = L["  Target scale"], min = 1, max = 2.5, step = 0.01 },
            { key = "cvars.minScale", label = L["  Min scale"], min = 0.5, max = 2, step = 0.01 },
            { key = "cvars.maxScale", label = L["  Max scale"], min = 0.5, max = 2, step = 0.01 },
        },
    },
    {
        name = L["Diminishing returns"],
        items = {
            { key = "dr.enabled", label = L["Enemy nameplate DR (incl. silence)"] },
            { key = "dr.setCVar", label = L["Enable Blizzard enemy DR data automatically"] },
            { key = "dr.size", label = L["  Icon size"], min = 14, max = 48, step = 1 },
            { key = "dr.anchor", label = L["Position"], choices = "DR_ANCHORS" },
            { key = "dr.x", label = L["  X offset"], min = -150, max = 150, step = 1 },
            { key = "dr.y", label = L["  Y offset"], min = -100, max = 100, step = 1 },
            { button = L["Preview on current target"], run = "PreviewDR" },
        },
    },
    {
        name = L["Voice"],
        voice = true,
        note = L["Registered on entering arena; changes in combat apply after combat"],
        items = {
            { key = "sounds.pack", label = L["Voice pack"], choices = "VOICE_PACKS" },
            { header = L["Enemy hardcast CC callout (TTS, e.g. \"2 Sleep Walk\")"] },
            { key = "castCallout.enabled", label = L["Announce enemy CC casts"] },
            { key = "castCallout.number", label = L["  Say arena number first"] },
            { key = "castCallout.voice", label = L["  TTS voice"], choices = "TTS_VOICES" },
            { key = "castCallout.volume", label = L["  Volume"], min = 10, max = 100, step = 5 },
            { key = "castCallout.rate", label = L["  Speed"], min = -5, max = 5, step = 1 },
            { button = L["Test callout"], run = "TestCastCallout" },
            { header = L["Custom alerts"] },
            { key = "sounds.customEnemy", label = L["Enemy gains (spell IDs)"], text = true },
            { key = "sounds.customFriendly", label = L["My team gains (spell IDs)"], text = true },
            { key = "sounds.customSound", label = L["Sound"], choices = "CUSTOM_SOUNDS" },
            { key = "sounds.everywhere", label = L["Also enable outside arena (testing)"] },
        },
    },
    {
        name = L["Healer in CC"],
        items = {
            { key = "healerCC.enabled", label = L["Healer-in-CC icon (center screen)"] },
            { key = "healerCC.text", label = L["  Show text"] },
            { key = "healerCC.size", label = L["  Size"], min = 20, max = 120, step = 1 },
            { key = "healerCC.x", label = L["  X position"], min = -800, max = 800, step = 5 },
            { key = "healerCC.y", label = L["  Y position"], min = -500, max = 500, step = 5 },
            { button = L["Preview position (8s)"], run = "PreviewHealerCC" },
        },
    },
    {
        name = L["Group frames"],
        items = {
            { key = "enemyTargets.enabled", label = L["Enemy target markers on group frames"] },
            { key = "raidDebuffs.enabled", label = L["Own debuff rows: CC, dispellable, important (replaces Blizzard debuffs)"] },
            { key = "raidDebuffs.other", label = L["  Upper row"], choices = "DEBUFF_OTHER_MODES" },
            { key = "raidDebuffs.size", label = L["  Size"], min = 14, max = 48, step = 1 },
            { key = "raidDebuffs.max", label = L["  Max per row"], min = 1, max = 6, step = 1 },
            { key = "raidDebuffs.x", label = L["  X offset"], min = -30, max = 100, step = 1 },
            { key = "raidDebuffs.y", label = L["  Y offset"], min = -30, max = 60, step = 1 },
            { key = "raidHots.mode", label = L["HoT countdown"], choices = "HOT_MODES" },
            { key = "raidHots.extraIds", label = L["  Extra spell IDs (comma separated, /reload)"], text = true },
            { key = "raidHots.size", label = L["  Custom icon size"], min = 12, max = 36, step = 1 },
            { key = "raidHots.max", label = L["  Custom max icons"], min = 1, max = 10, step = 1 },
            { key = "raidHots.x", label = L["  HoT X offset"], min = -100, max = 30, step = 1 },
            { key = "raidHots.y", label = L["  HoT Y offset"], min = -30, max = 60, step = 1 },
            { key = "trinket.enabled", label = L["Teammate trinket CD (right of frame)"] },
            { key = "trinket.size", label = L["  Size"], min = 14, max = 60, step = 1 },
            { key = "trinket.x", label = L["  X offset"], min = -60, max = 100, step = 1 },
            { key = "trinket.y", label = L["  Y offset"], min = -40, max = 40, step = 1 },
            { button = L["Test mode (on / off)"], run = "ToggleTestMode" },
            { key = "classBuff.enabled", label = L["Missing class buff reminder"] },
            { key = "classBuff.size", label = L["  Size"], min = 12, max = 48, step = 1 },
        },
    },
    {
        name = L["Portraits / misc"],
        items = {
            { key = "portrait.enabled", label = L["CC / defensives on portraits"] },
            { key = "portrait.player", label = L["  Player"] },
            { key = "portrait.target", label = L["  Target"] },
            { key = "portrait.focus", label = L["  Focus"] },
            { key = "portrait.pet", label = L["  Pet"] },
            { key = "personal.enabled", label = L["Personal buff icons (Precognition / Nullifying Shroud / Power Infusion)"] },
            { key = "personal.size", label = L["  Size"], min = 20, max = 80, step = 1 },
            { key = "personal.x", label = L["  X position"], min = -800, max = 800, step = 5 },
            { key = "personal.y", label = L["  Y position"], min = -500, max = 500, step = 5 },
        },
    },
    {
        name = L["Debug"],
        items = {
            { key = "debug", label = L["Write debug log (saved to SavedVariables on /reload)"] },
        },
    },
}

for _, page in ipairs(PAGES) do
    if page.voice then
        local items = { page.items[1] }
        for _, section in ipairs(ns.ALERT_SECTIONS) do
            table.insert(items, { header = L[section.name] })
            table.insert(items, { key = "sounds." .. section.toggle, label = L["Enable this group"] })
            for _, entry in ipairs(section.keys) do
                table.insert(items, { key = "sounds." .. entry[1], label = L[entry[2]] })
            end
        end
        for i = 2, #page.items do
            table.insert(items, page.items[i])
        end
        page.items = items
    end
end

local function Get(path)
    local node = ns.db
    for part in path:gmatch("[^%.]+") do
        node = node[part]
    end
    return node
end

local function Set(path, value)
    local node = ns.db
    local parts = { strsplit(".", path) }
    for i = 1, #parts - 1 do
        node = node[parts[i]]
    end
    node[parts[#parts]] = value
    if InCombatLockdown() then return end
    local section = path:match("^(%w+)")
    if section == "cvars" then
        ns.ApplyCVars()
    elseif path == "plates.width" then
        ns.ApplyPlateSize()
    elseif section == "plates" or section == "auras" or section == "dr" then
        ns.RefreshPlates()
        if path:find("^dr%.") and ns.drPreviewing then ns.PreviewDR() end
    elseif section == "healerCC" then
        ns.RefreshHealerCC()
    elseif section == "sounds" then
        ns.RefreshSounds()
        if path == "sounds.customSound" then
            PlaySoundFile(ns.SoundFile(value), "Master")
        elseif path == "sounds.pack" then
            PlaySoundFile(ns.VoiceFile("HealerCcAlert"), "Master")
        end
    elseif section == "enemyTargets" then
        ns.RefreshEnemyTargets()
    elseif section == "raidDebuffs" then
        ns.RefreshRaidDebuffs()
    elseif section == "trinket" then
        ns.RefreshTrinkets()
    elseif section == "raidHots" then
        ns.RefreshRaidHots()
    elseif section == "classBuff" then
        ns.RefreshClassBuff()
    elseif section == "portrait" then
        ns.RefreshPortraits()
    elseif section == "personal" then
        ns.RefreshPersonal()
    end
end

local function Checkbox(parent, item, y)
    local box = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    box:SetSize(24, 24)
    box:SetPoint("TOPLEFT", 16, y)
    box.Text:SetFontObject("GameFontHighlight")
    box.Text:SetText(item.label)
    box:SetChecked(Get(item.key) and true or false)
    box:SetScript("OnClick", function(self)
        local value = not Get(item.key)
        Set(item.key, value)
        self:SetChecked(value)
    end)
    return 28
end

local function Slider(parent, item, y)
    sliderCount = sliderCount + 1
    local slider = CreateFrame("Slider", "ArenaHelperSlider" .. sliderCount, parent, "OptionsSliderTemplate")
    slider:SetPoint("TOPLEFT", 24, y - 16)
    slider:SetWidth(260)
    slider:SetMinMaxValues(item.min, item.max)
    slider:SetValueStep(item.step)
    slider:SetObeyStepOnDrag(true)
    slider:SetValue(Get(item.key))
    _G[slider:GetName() .. "Text"]:SetText(item.label)
    _G[slider:GetName() .. "Low"]:SetText(item.min)
    _G[slider:GetName() .. "High"]:SetText(item.max)
    local value = slider:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    value:SetPoint("LEFT", slider, "RIGHT", 10, 0)
    value:SetText(Get(item.key))
    slider:SetScript("OnValueChanged", function(_, v, userInput)
        if userInput == false then return end
        local rounded = math.floor(v / item.step + 0.5) * item.step
        value:SetText(string.format(item.step < 1 and "%.2f" or "%d", rounded))
        Set(item.key, rounded)
    end)
    return 48
end

ns.DEBUFF_OTHER_MODES = {
    { key = "important", label = L["Important debuffs only"] },
    { key = "all", label = L["All debuffs under 60s"] },
    { key = "off", label = L["Disabled"] },
}

ns.PURGE_MODES = {
    { key = "auto", label = L["When enemy has a Resto Druid"] },
    { key = "always", label = L["Always"] },
    { key = "off", label = L["Disabled"] },
}

ns.DR_ANCHORS = {
    { key = "BOTTOM", label = L["Below bar"] },
    { key = "TOP", label = L["Above bar"] },
    { key = "LEFT", label = L["Left of bar"] },
    { key = "RIGHT", label = L["Right of bar"] },
}

ns.RAID_ANCHORS = {
    { key = "CENTER", label = L["Center"] },
    { key = "LEFT", label = L["Left"] },
    { key = "RIGHT", label = L["Right"] },
    { key = "TOP", label = L["Top"] },
    { key = "BOTTOM", label = L["Bottom"] },
    { key = "TOPLEFT", label = L["Top left"] },
    { key = "BOTTOMLEFT", label = L["Bottom left"] },
}

ns.HOT_MODES = {
    { key = "blizzard", label = L["Blizzard frames + countdown numbers"] },
    { key = "custom", label = L["Custom (full HoT list)"] },
    { key = "off", label = L["Off"] },
}

local function Choice(parent, item, y)
    local list = ns[item.choices]
    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetSize(240, 22)
    button:SetPoint("TOPLEFT", 160, y)
    local label = parent:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    label:SetPoint("RIGHT", button, "LEFT", -8, 0)
    label:SetText(item.label)
    local function Current()
        local value = Get(item.key)
        for i, entry in ipairs(list) do
            if entry.key == value then return i, entry end
        end
        return 1, list[1]
    end
    local function Paint()
        local _, entry = Current()
        button:SetText(entry.label)
    end
    button:SetScript("OnClick", function()
        local i = Current()
        Set(item.key, list[i % #list + 1].key)
        Paint()
    end)
    Paint()
    return 30
end

local function TextBox(parent, item, y)
    local label = parent:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    label:SetPoint("TOPLEFT", 20, y - 4)
    label:SetText(item.label)
    local box = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
    box:SetSize(220, 20)
    box:SetPoint("LEFT", label, "RIGHT", 10, 0)
    box:SetAutoFocus(false)
    box:SetText(Get(item.key) or "")
    local function Commit(self)
        Set(item.key, self:GetText())
        self:ClearFocus()
    end
    box:SetScript("OnEnterPressed", Commit)
    box:SetScript("OnEditFocusLost", function(self) Set(item.key, self:GetText()) end)
    box:SetScript("OnEscapePressed", function(self)
        self:SetText(Get(item.key) or "")
        self:ClearFocus()
    end)
    return 30
end

local function ActionButton(parent, item, y)
    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetSize(160, 22)
    button:SetPoint("TOPLEFT", 20, y)
    button:SetText(item.button)
    button:SetScript("OnClick", function() ns[item.run]() end)
    return 30
end

local function BuildPage(name, note, items)
    local panel = CreateFrame("Frame")
    panel.name = name
    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalHuge")
    title:SetPoint("TOPLEFT", 16, -12)
    title:SetText(name)
    local hint = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    hint:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
    hint:SetText(note or "")
    local scroll = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 0, -56)
    scroll:SetPoint("BOTTOMRIGHT", -28, 8)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(600, 10)
    scroll:SetScrollChild(content)
    local y = -4
    for _, item in ipairs(items) do
        if item.header then
            local header = content:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
            header:SetPoint("TOPLEFT", 12, y - 6)
            header:SetText(item.header)
            y = y - 32
        elseif item.choices then
            y = y - Choice(content, item, y)
        elseif item.text then
            y = y - TextBox(content, item, y)
        elseif item.button then
            y = y - ActionButton(content, item, y)
        elseif item.min then
            y = y - Slider(content, item, y)
        else
            y = y - Checkbox(content, item, y)
        end
    end
    content:SetHeight(-y + 20)
    return panel
end

local function Build()
    local main = BuildPage("ArenaHelper", L["Pick a category on the left. Type /ah help for commands."], {})
    category = Settings.RegisterCanvasLayoutCategory(main, main.name)
    for _, page in ipairs(PAGES) do
        local panel = BuildPage(page.name, page.note, page.items)
        Settings.RegisterCanvasLayoutSubcategory(category, panel, page.name)
    end
    Settings.RegisterAddOnCategory(category)
end

function ns.OpenSettings()
    if category then
        Settings.OpenToCategory(category:GetID())
    end
end

ns.OnInit(Build)
