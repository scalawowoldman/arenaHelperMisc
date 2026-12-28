local _, ns = ...

local category
local sliderCount = 0

local PAGES = {
    {
        name = "姓名板",
        note = "改尺寸类设置需要 /reload 才生效",
        items = {
            { key = "plates.enabled", label = "启用姓名板模块" },
            { key = "plates.width", label = "血条宽度（像素）", min = 60, max = 300, step = 1 },
            { key = "plates.classicTexture", label = "经典血条材质" },
            { key = "plates.healthHeight", label = "血条高度", min = 4, max = 30, step = 0.1 },
            { key = "plates.healthText", label = "敌方血量数字" },
            { key = "plates.hideCastText", label = "隐藏施法条文字" },
            { key = "plates.arenaId", label = "竞技场：名字替换为编号" },
            { key = "plates.arenaSpec", label = "竞技场：编号旁显示专精" },
            { key = "plates.arenaIdScale", label = "编号字号倍率", min = 1, max = 3, step = 0.1 },
            { key = "plates.enemyClassIcon", label = "敌方职业图标" },
            { key = "plates.enemyClassIconSize", label = "敌方职业图标尺寸", min = 12, max = 48, step = 1 },
            { key = "plates.targetIndicator", label = "目标指示箭头" },
            { key = "plates.targetIndicatorSize", label = "目标箭头尺寸", min = 12, max = 48, step = 1 },
            { key = "plates.totemIndicator", label = "图腾 / 灵能魔高亮" },
            { key = "plates.totemIconSize", label = "图腾图标尺寸", min = 16, max = 56, step = 1 },
            { key = "plates.hideNonHunterPets", label = "只显示猎人宠物（隐藏恶魔、食尸鬼等）" },
            { key = "plates.friendlyNameGreen", label = "友方名字绿色" },
            { key = "plates.friendlyClassIcon", label = "友方职业图标" },
            { key = "plates.friendlyClassIconSize", label = "友方职业图标尺寸", min = 16, max = 64, step = 1 },
        },
    },
    {
        name = "姓名板图标",
        items = {
            { key = "auras.enemyBig", label = "敌方大图标（被控 / 防御 / 爆发）" },
            { key = "auras.enemyBigCC", label = "  被控" },
            { key = "auras.enemyBigDisarm", label = "  缴械" },
            { key = "auras.enemyBigDefensive", label = "  大防御 / 外部减伤" },
            { key = "auras.enemyBigImportant", label = "  重要爆发" },
            { key = "auras.enemyBigSize", label = "  图标尺寸", min = 16, max = 64, step = 1 },
            { key = "auras.enemyBigMax", label = "  每组最多", min = 1, max = 8, step = 1 },
            { key = "auras.friendlyCC", label = "友方被控图标" },
            { key = "auras.friendlyCCSize", label = "  图标尺寸", min = 16, max = 64, step = 1 },
            { key = "auras.enemyBigGap", label = "  敌方图标与血条间距", min = -20, max = 60, step = 1 },
            { key = "auras.enemyBigY", label = "  敌方图标垂直偏移", min = -60, max = 60, step = 1 },
            { key = "auras.friendlyCCMax", label = "  最多", min = 1, max = 8, step = 1 },
            { key = "auras.friendlyCCX", label = "  友方图标水平偏移", min = -60, max = 100, step = 1 },
            { key = "auras.friendlyCCY", label = "  友方图标垂直偏移", min = -60, max = 60, step = 1 },
            { button = "测试模式（开 / 关）", run = "ToggleTestMode" },
            { header = "生命绽放（实验）" },
            { key = "auras.lifebloomIcon", label = "敌方生命绽放图标（实测场内被暴雪屏蔽，基本无效）" },
            { key = "auras.enemyPurgeable", label = "敌方可驱散 buff 一行（保底方案）" },
        },
    },
    {
        name = "系统 CVar",
        items = {
            { key = "cvars.enabled", label = "由 ArenaHelper 管理姓名板 CVar" },
            { key = "cvars.classColors", label = "职业颜色血条" },
            { key = "cvars.friendlyNameOnly", label = "友方只显示名字" },
            { key = "cvars.unitFilter", label = "只显示宠物和图腾（隐藏临时召唤物、友方 NPC）" },
            { key = "cvars.hideBlizzardPlayerAuras", label = "隐藏暴雪自带的玩家姓名板控制 / buff" },
            { key = "cvars.scale", label = "应用缩放设置" },
            { key = "cvars.selectedScale", label = "  目标缩放", min = 1, max = 2.5, step = 0.01 },
            { key = "cvars.minScale", label = "  最小缩放", min = 0.5, max = 2, step = 0.01 },
            { key = "cvars.maxScale", label = "  最大缩放", min = 0.5, max = 2, step = 0.01 },
        },
    },
    {
        name = "递减",
        items = {
            { key = "dr.enabled", label = "敌方姓名板递减（含沉默）" },
            { key = "dr.setCVar", label = "自动开启暴雪敌方递减数据" },
            { key = "dr.size", label = "  图标尺寸", min = 14, max = 48, step = 1 },
            { key = "dr.anchor", label = "位置", choices = "DR_ANCHORS" },
            { key = "dr.x", label = "  水平偏移", min = -150, max = 150, step = 1 },
            { key = "dr.y", label = "  垂直偏移", min = -100, max = 100, step = 1 },
            { button = "在当前目标上预览", run = "PreviewDR" },
        },
    },
    {
        name = "语音",
        note = "进竞技场时注册，战斗中修改要等脱战",
        items = {
            { key = "sounds.pack", label = "语音包", choices = "VOICE_PACKS" },
            { key = "sounds.kingsbane", label = "君王之灾（落在我方）" },
            { key = "sounds.colossusSmash", label = "巨人打击 / 战争践踏者（落在我方）" },
            { key = "sounds.feint", label = "敌方佯攻" },
            { key = "sounds.grounding", label = "敌方根基图腾" },
            { key = "sounds.psyfiend", label = "敌方灵能魔（姓名板出现时）" },
            { key = "sounds.alterTimeDown", label = "敌方时光倒流结束" },
            { key = "sounds.personal", label = "我获得预知 / 无效化护罩 / 能量灌注（气泡音）" },
            { key = "sounds.healerCC", label = "治疗被控语音" },
            { key = "sounds.everywhere", label = "竞技场外也启用（测试用）" },
        },
    },
    {
        name = "治疗被控",
        items = {
            { key = "healerCC.enabled", label = "治疗被控图标（屏幕中央）" },
            { key = "healerCC.text", label = "  显示文字" },
            { key = "healerCC.size", label = "  尺寸", min = 20, max = 120, step = 1 },
            { key = "healerCC.x", label = "  水平位置", min = -800, max = 800, step = 5 },
            { key = "healerCC.y", label = "  垂直位置", min = -500, max = 500, step = 5 },
            { button = "预览位置（8 秒）", run = "PreviewHealerCC" },
        },
    },
    {
        name = "团队框架",
        items = {
            { key = "raidCC.enabled", label = "团队框架中央显示被控图标" },
            { key = "raidCC.size", label = "  小队尺寸", min = 16, max = 64, step = 1 },
            { key = "raidCC.raidSize", label = "  团队尺寸", min = 16, max = 64, step = 1 },
            { key = "raidCC.anchor", label = "  位置", choices = "RAID_ANCHORS" },
            { key = "raidCC.x", label = "  水平偏移", min = -100, max = 100, step = 1 },
            { key = "raidCC.y", label = "  垂直偏移", min = -60, max = 60, step = 1 },
            { key = "raidHots.mode", label = "HoT 倒计时", choices = "HOT_MODES" },
            { key = "raidHots.size", label = "  自绘图标尺寸", min = 12, max = 36, step = 1 },
            { key = "raidHots.max", label = "  自绘最多", min = 1, max = 10, step = 1 },
            { key = "raidHots.x", label = "  HoT 水平偏移", min = -100, max = 30, step = 1 },
            { key = "raidHots.y", label = "  HoT 垂直偏移", min = -30, max = 60, step = 1 },
            { key = "trinket.enabled", label = "队友徽章 CD（框体右侧）" },
            { key = "trinket.size", label = "  尺寸", min = 14, max = 60, step = 1 },
            { key = "trinket.x", label = "  水平偏移", min = -60, max = 100, step = 1 },
            { key = "trinket.y", label = "  垂直偏移", min = -40, max = 40, step = 1 },
            { button = "测试模式（开 / 关）", run = "ToggleTestMode" },
            { key = "classBuff.enabled", label = "缺失职业 buff 提示" },
            { key = "classBuff.size", label = "  尺寸", min = 12, max = 48, step = 1 },
        },
    },
    {
        name = "头像 / 其他",
        items = {
            { key = "portrait.enabled", label = "头像上显示被控 / 防御" },
            { key = "portrait.player", label = "  玩家" },
            { key = "portrait.target", label = "  目标" },
            { key = "portrait.focus", label = "  焦点" },
            { key = "portrait.pet", label = "  宠物" },
            { key = "personal.enabled", label = "个人 buff 图标（预知 / 无效化护罩 / 能量灌注）" },
            { key = "personal.size", label = "  尺寸", min = 20, max = 80, step = 1 },
            { key = "personal.x", label = "  水平位置", min = -800, max = 800, step = 5 },
            { key = "personal.y", label = "  垂直位置", min = -500, max = 500, step = 5 },
            { key = "arenaOffensive.enabled", label = "sArena 框体旁显示敌方爆发" },
            { key = "arenaOffensive.size", label = "  尺寸", min = 16, max = 60, step = 1 },
        },
    },
    {
        name = "调试",
        items = {
            { key = "debug", label = "记录调试日志（/reload 后在 SavedVariables 里）" },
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
    elseif section == "trinket" then
        ns.RefreshTrinkets()
    elseif section == "raidCC" then
        ns.RefreshRaidCC()
    elseif section == "raidHots" then
        ns.RefreshRaidHots()
    elseif section == "classBuff" then
        ns.RefreshClassBuff()
    elseif section == "portrait" then
        ns.RefreshPortraits()
    elseif section == "personal" then
        ns.RefreshPersonal()
    elseif section == "arenaOffensive" then
        ns.RefreshArenaOffensive()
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

ns.DR_ANCHORS = {
    { key = "BOTTOM", label = "血条下方" },
    { key = "TOP", label = "血条上方" },
    { key = "LEFT", label = "血条左侧" },
    { key = "RIGHT", label = "血条右侧" },
}

ns.RAID_ANCHORS = {
    { key = "CENTER", label = "中间" },
    { key = "LEFT", label = "左侧" },
    { key = "RIGHT", label = "右侧" },
    { key = "TOP", label = "上方" },
    { key = "BOTTOM", label = "下方" },
    { key = "TOPLEFT", label = "左上角" },
    { key = "BOTTOMLEFT", label = "左下角" },
}

ns.HOT_MODES = {
    { key = "blizzard", label = "暴雪原生 + 显示倒计时数字" },
    { key = "custom", label = "自绘（完整 HoT 列表）" },
    { key = "off", label = "不处理" },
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
    local main = BuildPage("ArenaHelper", "左侧选择功能分类。命令：/ah debug  /ah dump  /ah cpu  /ah test", {})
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
