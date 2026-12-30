local _, ns = ...
local L = ns.L

local WINDOW = 20
local ICON = 26
local CVAR = "spellDiminishPVPEnemiesEnabled"

local IMMUNE_COLOR = CreateColor(1, 0.1, 0.1, 1)
local NORMAL_COLOR = CreateColor(1, 0.82, 0, 1)

local timers = { {}, {}, {}, preview = {} }
local displays = {}
local hookedTrays = {}
local hookedItems = {}
local generationHooked = false

local function InRound()
    return C_PvP.IsMatchConsideredArena and C_PvP.IsMatchConsideredArena()
        and C_PvP.GetActiveMatchState and C_PvP.GetActiveMatchState() == Enum.PvPMatchState.Engaged
end

local function SourceKey(source)
    local info = source.categoryInfo
    if not issecretvalue(info) and type(info) == "table" then
        local category = ns.Readable(info.category)
        if type(category) == "number" then return category end
    end
    local texture = source.Icon:GetTexture()
    if not issecretvalue(texture) and texture then return "tex:" .. tostring(texture) end
    return source
end

local function Prune(list)
    local now = GetTime()
    for key, timer in pairs(list) do
        if now >= timer.start + WINDOW then list[key] = nil end
    end
end

local function NewIcon(holder)
    local icon = CreateFrame("Frame", nil, holder, "SpellDiminishStatusTrayItemTemplate")
    icon:SetSize(ICON, ICON)
    icon:Hide()
    if icon.ImmunityIndicator then icon.ImmunityIndicator:Hide() end
    icon.border = icon:CreateTexture(nil, "BACKGROUND")
    icon.border:SetColorTexture(1, 1, 1, 1)
    icon.border:SetPoint("TOPLEFT", -1.5, 1.5)
    icon.border:SetPoint("BOTTOMRIGHT", 1.5, -1.5)
    icon.Cooldown:SetDrawEdge(false)
    icon.Cooldown:SetHideCountdownNumbers(false)
    return icon
end

local function Render(display, index)
    Prune(timers[index])
    local ordered = {}
    for _, timer in pairs(timers[index]) do
        table.insert(ordered, timer)
    end
    table.sort(ordered, function(a, b) return a.order < b.order end)
    for i, timer in ipairs(ordered) do
        local icon = display.icons[i]
        if not icon then
            icon = NewIcon(display.holder)
            icon.Cooldown:SetScript("OnCooldownDone", function()
                if display.index then Render(display, display.index) end
            end)
            display.icons[i] = icon
        end
        icon:ClearAllPoints()
        local anchor = ns.db.dr.anchor
        local step = ICON + 3
        if anchor == "LEFT" then
            icon:SetPoint("RIGHT", display.holder, "CENTER", -(i - 1) * step, 0)
        elseif anchor == "RIGHT" then
            icon:SetPoint("LEFT", display.holder, "CENTER", (i - 1) * step, 0)
        else
            icon:SetPoint("CENTER", display.holder, "CENTER", (i - (#ordered + 1) / 2) * step, 0)
        end
        icon.Icon:SetTexture(timer.texture)
        local immune = timer.immune
        if issecretvalue(immune) or type(immune) == "boolean" then
            icon.border:SetVertexColorFromBoolean(immune, IMMUNE_COLOR, NORMAL_COLOR)
        else
            icon.border:SetVertexColor(NORMAL_COLOR:GetRGBA())
        end
        icon.Cooldown:SetCooldown(timer.start, WINDOW)
        icon:Show()
    end
    for i = #ordered + 1, #display.icons do
        display.icons[i]:Hide()
    end
end

local function RenderIndex(index)
    for _, display in pairs(displays) do
        if display.index == index then Render(display, index) end
    end
end

local order = 0
local function StartTimer(index, source)
    if not ns.db.dr.enabled or source.isEditModePreview or not InRound() then return end
    local key = SourceKey(source)
    local previous = timers[index][key]
    order = order + 1
    timers[index][key] = {
        start = GetTime(),
        texture = source.Icon:GetTexture(),
        immune = source.ImmunityIndicator and source.ImmunityIndicator:IsShown(),
        order = previous and previous.order or order,
    }
    ns.Log("dr arena%d key=%s", index, key)
    RenderIndex(index)
end

local function HookItems(index, tray)
    for _, source in ipairs({ tray:GetChildren() }) do
        if source.Icon and source.Cooldown and not hookedItems[source] then
            hookedItems[source] = true
            hooksecurefunc(source.Cooldown, "SetCooldown", function()
                StartTimer(index, source)
            end)
            if source.ImmunityIndicator then
                hooksecurefunc(source.ImmunityIndicator, "SetShown", function(_, immune)
                    local timer = timers[index][SourceKey(source)]
                    if timer then
                        timer.immune = immune
                        RenderIndex(index)
                    end
                end)
            end
        end
    end
end

local function HookTrays()
    local arena = CompactArenaFrame
    if not (arena and arena.memberUnitFrames) then return end
    for index, member in ipairs(arena.memberUnitFrames) do
        local tray = member.SpellDiminishStatusTray
        if tray and tray.CreateTrayItemForCategory and not hookedTrays[tray] then
            hookedTrays[tray] = true
            hooksecurefunc(tray, "CreateTrayItemForCategory", function()
                HookItems(index, tray)
            end)
            HookItems(index, tray)
            ns.Log("dr tray hooked arena%d", index)
        end
    end
end

local function Setup()
    if not ns.db.dr.enabled then return end
    if ns.db.dr.setCVar and not InCombatLockdown() and C_CVar.GetCVar(CVAR) ~= nil and not C_CVar.GetCVarBool(CVAR) then
        C_CVar.SetCVar(CVAR, "1")
        ns.Log("cvar %s -> 1", CVAR)
    end
    if not generationHooked and CompactArenaFrame_Generate then
        generationHooked = true
        hooksecurefunc("CompactArenaFrame_Generate", HookTrays)
    end
    HookTrays()
end

ns.On("PLAYER_ENTERING_WORLD", function()
    for i = 1, 3 do wipe(timers[i]) end
    Setup()
end)
ns.On("ARENA_PREP_OPPONENT_SPECIALIZATIONS", Setup)
ns.On("ARENA_OPPONENT_UPDATE", HookTrays)
ns.On("PVP_MATCH_STATE_CHANGED", function()
    if not InRound() then
        for i = 1, 3 do wipe(timers[i]) end
    end
    HookTrays()
end)

local POINTS = {
    BOTTOM = { "BOTTOM", 0, -1 },
    TOP = { "TOP", 0, 1 },
    LEFT = { "LEFT", -1, 0 },
    RIGHT = { "RIGHT", 1, 0 },
}

local function Place(uf, holder)
    local d = ns.db.dr
    local scale = d.size / ICON
    local point = POINTS[d.anchor] or POINTS.BOTTOM
    holder:SetScale(scale)
    holder:ClearAllPoints()
    holder:SetPoint("CENTER", uf.healthBar or uf, point[1], (point[2] * ICON / 2 * scale + d.x) / scale, (point[3] * ICON / 2 * scale + d.y) / scale)
end

local function Attach(uf, index)
    local display = displays[uf]
    if not display then
        local holder = CreateFrame("Frame", nil, uf)
        holder:SetSize(1, 1)
        holder:SetFrameStrata("MEDIUM")
        holder:SetIgnoreParentAlpha(true)
        display = { holder = holder, icons = {} }
        displays[uf] = display
    end
    Place(uf, display.holder)
    display.index = index
    display.holder:Show()
    Render(display, index)
end

function ns.PreviewDR()
    local plate = C_NamePlate.GetNamePlateForUnit("target")
    if not (plate and plate.UnitFrame) then
        print(L["|cff33ccffArenaHelper|r: target something with a nameplate first (e.g. a training dummy)"])
        return
    end
    local now = GetTime()
    wipe(timers.preview)
    timers.preview[1] = { start = now, texture = C_Spell.GetSpellTexture(408), immune = false, order = 1 }
    timers.preview[2] = { start = now - 5, texture = C_Spell.GetSpellTexture(15487), immune = true, order = 2 }
    timers.preview[3] = { start = now - 10, texture = C_Spell.GetSpellTexture(118), immune = false, order = 3 }
    ns.drPreviewing = true
    Attach(plate.UnitFrame, "preview")
    C_Timer.After(20, function() ns.drPreviewing = false end)
end

local function Detach(uf)
    local display = displays[uf]
    if not display then return end
    display.index = nil
    display.holder:Hide()
end

ns.RegisterPlateModule({
    Add = function(uf, state)
        if ns.db.dr.enabled and state.kind == "enemyPlayer" and state.arenaIndex then
            Attach(uf, state.arenaIndex)
        else
            Detach(uf)
        end
    end,
    Remove = function(uf)
        Detach(uf)
    end,
    Name = function(uf, state)
        if ns.db.dr.enabled and state.kind == "enemyPlayer" and state.arenaIndex then
            if not (displays[uf] and displays[uf].index == state.arenaIndex) then
                Attach(uf, state.arenaIndex)
            end
        end
    end,
})
