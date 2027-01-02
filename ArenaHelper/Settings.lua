local _, ns = ...
local L = ns.L

local category
local sliderCount = 0

local PAGES = {
    {
        name = "Nameplates",
        note = "Size changes may need /reload",
        items = {
            { key = "plates.enabled", label = "Enable nameplate module" },
            { key = "plates.width", label = "Health bar width (px)", min = 60, max = 300, step = 1 },
            { key = "plates.classicTexture", label = "Classic health bar texture" },
            { key = "plates.healthHeight", label = "Health bar height", min = 4, max = 30, step = 0.1 },
            { key = "plates.healthText", label = "Enemy health numbers" },
            { key = "plates.hideCastText", label = "Hide cast bar text" },
            { key = "plates.arenaId", label = "Arena: replace name with arena number" },
            { key = "plates.arenaSpec", label = "Arena: show spec next to number" },
            { key = "plates.arenaIdScale", label = "Arena number font scale", min = 1, max = 3, step = 0.1 },
            { key = "plates.castId", label = "Arena number on cast bar" },
            { key = "plates.castIdSize", label = "  Cast bar number size (/reload)", min = 8, max = 30, step = 1 },
            { key = "plates.castLine", label = "Cast bar text: number, spell, time left" },
            { key = "plates.castLineSize", label = "  Cast bar text size (/reload)", min = 7, max = 20, step = 1 },
            { key = "plates.enemyClassIcon", label = "Enemy class icon" },
            { key = "plates.enemyClassIconSize", label = "Enemy class icon size", min = 12, max = 48, step = 1 },
            { key = "plates.targetIndicator", label = "Target arrow" },
            { key = "plates.targetIndicatorSize", label = "Target arrow size", min = 12, max = 48, step = 1 },
            { key = "plates.totemIndicator", label = "Totem / Psyfiend highlight" },
            { key = "plates.totemIconSize", label = "Totem icon size", min = 16, max = 56, step = 1 },
            { key = "plates.hideNonHunterPets", label = "Only show hunter pets (hide demons, ghouls, ...)" },
            { key = "plates.friendlyNameGreen", label = "Green friendly names" },
            { key = "plates.friendlyClassIcon", label = "Friendly class icon" },
            { key = "plates.friendlyClassIconSize", label = "Friendly class icon size", min = 16, max = 64, step = 1 },
        },
    },
    {
        name = "Nameplate icons",
        items = {
            { key = "auras.enemyBig", label = "Enemy big icons (CC / defensives / offensives)" },
            { key = "auras.enemyBigCC", label = "  Crowd control" },
            { key = "auras.enemyBigDisarm", label = "  Disarms" },
            { key = "auras.enemyBigDefensive", label = "  Big / external defensives" },
            { key = "auras.enemyBigImportant", label = "  Important offensives" },
            { key = "auras.enemyBigSize", label = "  Icon size", min = 16, max = 64, step = 1 },
            { key = "auras.enemyBigMax", label = "  Max per group", min = 1, max = 8, step = 1 },
            { key = "auras.friendlyCC", label = "Friendly CC icons" },
            { key = "auras.friendlyCCSize", label = "  Icon size", min = 16, max = 64, step = 1 },
            { key = "auras.enemyBigGap", label = "  Enemy icon gap from bar", min = -20, max = 60, step = 1 },
            { key = "auras.enemyBigY", label = "  Enemy icon Y offset", min = -60, max = 60, step = 1 },
            { key = "auras.friendlyCCMax", label = "  Max icons", min = 1, max = 8, step = 1 },
            { key = "auras.friendlyCCX", label = "  Friendly icon X offset", min = -60, max = 100, step = 1 },
            { key = "auras.friendlyCCY", label = "  Friendly icon Y offset", min = -60, max = 60, step = 1 },
            { button = "Test mode (on / off)", run = "ToggleTestMode" },
            { header = "Interrupt lockout (after our kick)" },
            { key = "interrupts.enabled", label = "Track our interrupts" },
            { key = "interrupts.lockout", label = "  Lockout timer next to enemy CC icons" },
            { key = "interrupts.size", label = "  Icon size", min = 14, max = 48, step = 1 },
            { key = "interrupts.x", label = "  X offset", min = -60, max = 100, step = 1 },
            { key = "interrupts.y", label = "  Y offset", min = -60, max = 60, step = 1 },
            { button = "Preview on current target", run = "TestLockout" },
            { header = "Purgeable buffs (Lifebloom)" },
            { key = "auras.purgeMode", label = "Show", choices = "PURGE_MODES" },
            { key = "auras.purgeSize", label = "  Icon size", min = 14, max = 48, step = 1 },
            { key = "auras.purgeMax", label = "  Max icons", min = 1, max = 6, step = 1 },
            { key = "auras.purgeX", label = "  X offset", min = -150, max = 150, step = 1 },
            { key = "auras.purgeY", label = "  Y offset", min = -60, max = 120, step = 1 },
        },
    },
    {
        name = "System CVars",
        items = {
            { key = "cvars.enabled", label = "Let ArenaHelper manage nameplate CVars" },
            { key = "cvars.classColors", label = "Class-colored health bars" },
            { key = "cvars.friendlyNameOnly", label = "Friendly name-only plates" },
            { key = "cvars.unitFilter", label = "Only pets and totems (hide guardians, friendly NPCs)" },
            { key = "cvars.hideBlizzardPlayerAuras", label = "Hide Blizzard player nameplate CC / buffs" },
            { key = "cvars.scale", label = "Apply scale settings" },
            { key = "cvars.selectedScale", label = "  Target scale", min = 1, max = 2.5, step = 0.01 },
            { key = "cvars.minScale", label = "  Min scale", min = 0.5, max = 2, step = 0.01 },
            { key = "cvars.maxScale", label = "  Max scale", min = 0.5, max = 2, step = 0.01 },
        },
    },
    {
        name = "Diminishing returns",
        items = {
            { key = "dr.enabled", label = "Enemy nameplate DR (incl. silence)" },
            { key = "dr.setCVar", label = "Enable Blizzard enemy DR data automatically" },
            { key = "dr.size", label = "  Icon size", min = 14, max = 48, step = 1 },
            { key = "dr.anchor", label = "Position", choices = "DR_ANCHORS" },
            { key = "dr.x", label = "  X offset", min = -150, max = 150, step = 1 },
            { key = "dr.y", label = "  Y offset", min = -100, max = 100, step = 1 },
            { button = "Preview on current target", run = "PreviewDR" },
        },
    },
    {
        name = "Voice",
        voice = true,
        note = "Registered on entering arena; changes in combat apply after combat",
        items = {
            { key = "sounds.pack", label = "Voice pack", choices = "VOICE_PACKS" },
            { header = "Enemy hardcast CC (experimental), e.g. \"2 Sleep Walk\"" },
            { key = "castDecode.enabled", label = "Announce enemy CC casts" },
            { key = "castDecode.number", label = "  Say arena number" },
            { key = "castDecode.spellFirst", label = "  Spell first, then number (faster)" },
            { key = "castDecode.gap", label = "  Gap between number and spell (s)", min = 0, max = 0.5, step = 0.05 },
            { button = "Self-test", run = "TestCastDecode" },
            { header = "Custom alerts" },
            { key = "sounds.customEnemy", label = "Enemy gains (spell IDs)", text = true },
            { key = "sounds.customFriendly", label = "My team gains (spell IDs)", text = true },
            { key = "sounds.customSound", label = "Sound", choices = "CUSTOM_SOUNDS" },
            { key = "sounds.everywhere", label = "Also enable outside arena (testing)" },
        },
    },
    {
        name = "Healer in CC",
        items = {
            { key = "healerCC.enabled", label = "Healer-in-CC icon (center screen)" },
            { key = "healerCC.text", label = "  Show text" },
            { key = "healerCC.size", label = "  Size", min = 20, max = 120, step = 1 },
            { key = "healerCC.x", label = "  X position", min = -800, max = 800, step = 5 },
            { key = "healerCC.y", label = "  Y position", min = -500, max = 500, step = 5 },
            { button = "Preview position (8s)", run = "PreviewHealerCC" },
        },
    },
    {
        name = "Group frames",
        items = {
            { key = "enemyTargets.enabled", label = "Enemy target markers on group frames" },
            { key = "raidDebuffs.enabled", label = "Own debuff rows: CC, dispellable, important (replaces Blizzard debuffs)" },
            { key = "raidDebuffs.other", label = "  Upper row", choices = "DEBUFF_OTHER_MODES" },
            { key = "raidDebuffs.size", label = "  Size", min = 14, max = 48, step = 1 },
            { key = "raidDebuffs.max", label = "  Max per row", min = 1, max = 6, step = 1 },
            { key = "raidDebuffs.x", label = "  X offset", min = -30, max = 100, step = 1 },
            { key = "raidDebuffs.y", label = "  Y offset", min = -30, max = 60, step = 1 },
            { key = "raidHots.mode", label = "HoT countdown", choices = "HOT_MODES" },
            { key = "raidHots.extraIds", label = "  Extra spell IDs (comma separated, /reload)", text = true },
            { key = "raidHots.size", label = "  Custom icon size", min = 12, max = 36, step = 1 },
            { key = "raidHots.max", label = "  Custom max icons", min = 1, max = 10, step = 1 },
            { key = "raidHots.x", label = "  HoT X offset", min = -100, max = 30, step = 1 },
            { key = "raidHots.y", label = "  HoT Y offset", min = -30, max = 60, step = 1 },
            { key = "trinket.enabled", label = "Teammate trinket CD (right of frame)" },
            { key = "trinket.size", label = "  Size", min = 14, max = 60, step = 1 },
            { key = "trinket.x", label = "  X offset", min = -60, max = 100, step = 1 },
            { key = "trinket.y", label = "  Y offset", min = -40, max = 40, step = 1 },
            { button = "Test mode (on / off)", run = "ToggleTestMode" },
            { key = "classBuff.enabled", label = "Missing class buff reminder" },
            { key = "classBuff.size", label = "  Size", min = 12, max = 48, step = 1 },
        },
    },
    {
        name = "Portraits / misc",
        items = {
            { key = "portrait.enabled", label = "CC / defensives on portraits" },
            { key = "portrait.player", label = "  Player" },
            { key = "portrait.target", label = "  Target" },
            { key = "portrait.focus", label = "  Focus" },
            { key = "portrait.pet", label = "  Pet" },
            { key = "personal.enabled", label = "Personal buff icons (Precognition / Nullifying Shroud / Power Infusion)" },
            { key = "personal.size", label = "  Size", min = 20, max = 80, step = 1 },
            { key = "personal.x", label = "  X position", min = -800, max = 800, step = 5 },
            { key = "personal.y", label = "  Y position", min = -500, max = 500, step = 5 },
        },
    },
    {
        name = "Debug",
        items = {
            { key = "debug", label = "Write debug log (saved to SavedVariables on /reload)" },
        },
    },
}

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
    if path == "language" then
        print("|cff33ccffArenaHelper|r: " .. L["Language changes apply after /reload."])
        return
    end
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
    box.Text:SetText(L[item.label])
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
    _G[slider:GetName() .. "Text"]:SetText(L[item.label])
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

ns.LANGUAGES = {
    { key = "auto", label = "Auto (client language)" },
    { key = "zhCN", label = "中文" },
    { key = "enUS", label = "English" },
}

ns.DEBUFF_OTHER_MODES = {
    { key = "important", label = "Important debuffs only" },
    { key = "all", label = "All debuffs under 60s" },
    { key = "off", label = "Disabled" },
}

ns.PURGE_MODES = {
    { key = "auto", label = "When enemy has a Resto Druid" },
    { key = "always", label = "Always" },
    { key = "off", label = "Disabled" },
}

ns.DR_ANCHORS = {
    { key = "BOTTOM", label = "Below bar" },
    { key = "TOP", label = "Above bar" },
    { key = "LEFT", label = "Left of bar" },
    { key = "RIGHT", label = "Right of bar" },
}

ns.RAID_ANCHORS = {
    { key = "CENTER", label = "Center" },
    { key = "LEFT", label = "Left" },
    { key = "RIGHT", label = "Right" },
    { key = "TOP", label = "Top" },
    { key = "BOTTOM", label = "Bottom" },
    { key = "TOPLEFT", label = "Top left" },
    { key = "BOTTOMLEFT", label = "Bottom left" },
}

ns.HOT_MODES = {
    { key = "blizzard", label = "Blizzard frames + countdown numbers" },
    { key = "custom", label = "Custom (full HoT list)" },
    { key = "off", label = "Off" },
}

local function Choice(parent, item, y)
    local list = ns[item.choices]
    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetSize(240, 22)
    button:SetPoint("TOPLEFT", 160, y)
    local label = parent:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    label:SetPoint("RIGHT", button, "LEFT", -8, 0)
    label:SetText(L[item.label])
    local function Current()
        local value = Get(item.key)
        for i, entry in ipairs(list) do
            if entry.key == value then return i, entry end
        end
        return 1, list[1]
    end
    local function Paint()
        local _, entry = Current()
        button:SetText(L[entry.label])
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
    label:SetText(L[item.label])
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
    button:SetText(L[item.button])
    button:SetScript("OnClick", function() ns[item.run]() end)
    return 30
end

local function BuildPage(name, note, items)
    local panel = CreateFrame("Frame")
    panel.name = L[name]
    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalHuge")
    title:SetPoint("TOPLEFT", 16, -12)
    title:SetText(L[name])
    local hint = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    hint:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
    hint:SetText(note and L[note] or "")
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
            header:SetText(L[item.header])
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

local function ExpandVoicePage()
    for _, page in ipairs(PAGES) do
        if page.voice then
            local items = { page.items[1] }
            for _, section in ipairs(ns.ALERT_SECTIONS) do
                table.insert(items, { header = section.name })
                table.insert(items, { key = "sounds." .. section.toggle, label = "Enable this group" })
                for _, entry in ipairs(section.keys) do
                    table.insert(items, { key = "sounds." .. entry[1], label = entry[2] })
                end
            end
            for i = 2, #page.items do
                table.insert(items, page.items[i])
            end
            page.items = items
        end
    end
end

local function Build()
    ExpandVoicePage()
    local main = BuildPage("ArenaHelper", "Pick a category on the left. Type /ah help for commands.", { { key = "language", label = "Language (/reload)", choices = "LANGUAGES" } })
    category = Settings.RegisterCanvasLayoutCategory(main, main.name)
    for _, page in ipairs(PAGES) do
        local panel = BuildPage(page.name, page.note, page.items)
        Settings.RegisterCanvasLayoutSubcategory(category, panel, L[page.name])
    end
    Settings.RegisterAddOnCategory(category)
end

function ns.OpenSettings()
    if category then
        Settings.OpenToCategory(category:GetID())
    end
end

ns.OnInit(Build)
