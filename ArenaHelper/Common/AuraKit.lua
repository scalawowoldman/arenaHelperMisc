local _, ns = ...
local L = ns.L

local BASE = 32
local CIRCLE_MASK = "Interface/Masks/CircleMaskScalable"

ns.AURA_BASE = BASE
ns.AURA_COLORS = {
    cc = { 1, 0.1, 0.1 },
    defensive = { 1, 0.82, 0 },
    external = { 0.2, 0.8, 1 },
    important = { 0.8, 0.3, 1 },
    disarm = { 1, 0.5, 0 },
    buff = { 0.3, 1, 0.3 },
    none = { 0, 0, 0 },
}

function ns.InitAuraButton(button, color, opts)
    opts = opts or {}
    button:SetSize(BASE, BASE)
    button:SetMouseMotionEnabled(false)
    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints(button)
    if opts.circle then
        local mask = button:CreateMaskTexture()
        mask:SetTexture(CIRCLE_MASK)
        mask:SetAllPoints(icon)
        icon:AddMaskTexture(mask)
    else
        icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        local backdrop = button:CreateTexture(nil, "BACKGROUND")
        backdrop:SetPoint("TOPLEFT", -1.5, 1.5)
        backdrop:SetPoint("BOTTOMRIGHT", 1.5, -1.5)
        backdrop:SetColorTexture(color[1], color[2], color[3], 1)
    end
    if opts.desaturate then
        icon:SetDesaturated(true)
    end
    button:SetIcon(icon)
    local cooldown = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate")
    cooldown:SetAllPoints(icon)
    cooldown:SetDrawBling(false)
    cooldown:SetDrawEdge(false)
    cooldown:SetReverse(true)
    if opts.circle then
        cooldown:SetSwipeTexture(CIRCLE_MASK)
    end
    cooldown:SetSwipeColor(0, 0, 0, 0.55)
    cooldown:SetHideCountdownNumbers(opts.hideNumbers == true)
    button:SetDurationCooldown(cooldown)
    if opts.label then
        local label = button:CreateFontString(nil, "OVERLAY")
        label:SetFont(STANDARD_TEXT_FONT, opts.labelSize or 14, "OUTLINE")
        label:SetTextColor(1, 0.2, 0.2)
        label:SetPoint("TOP", button, "BOTTOM", 0, -2)
        label:SetText(opts.label)
    end
end

function ns.NewAuraContainer(parent, side, buffs)
    local container = CreateFrame("AuraContainer", nil, parent, "CustomAuraContainerTemplate")
    container:Hide()
    local anchor = side == "LEFT" and "RIGHT" or (side == "CENTER" and "CENTER" or "LEFT")
    container:SetPoint(anchor, parent, anchor)
    container:SetFlowLayoutAxis(AnchorUtil.FlowLayoutAxis.Horizontal)
    container:SetFlowLayoutAnchorPoint(anchor)
    container:SetFlowLayoutGrowthDirection(side == "LEFT" and AnchorUtil.FlowDirection.Left or AnchorUtil.FlowDirection.Right, AnchorUtil.FlowDirection.Down)
    if container.SetAuraProcessingPolicy and CustomAuraContainerAuraProcessingPolicy then
        if buffs then
            container:SetAuraProcessingPolicy(CustomAuraContainerAuraProcessingPolicy.None)
        else
            container:SetAuraProcessingPolicy(CustomAuraContainerAuraProcessingPolicy.ProcessAura, {
                displayOnlyDispellableDebuffs = false,
                ignoreBuffs = false,
                ignoreDebuffs = false,
                ignoreDispelDebuffs = false,
            })
        end
    end
    return container
end

function ns.AddAuraGroup(container, key, filter, max, color, candidateFilters, opts)
    container:AddAuraGroup(key, filter, {
        maxFrameCount = max,
        candidateFilters = candidateFilters,
        sortMethod = AuraContainerSortMethod.Default,
        sortDirection = AuraContainerSortDirection.Normal,
        initializeFrame = function(button) ns.InitAuraButton(button, color, opts) end,
        layout = {
            elementSpacing = 2,
            groupSpacing = 2,
            lineSpacing = 0,
            elementWidth = BASE,
            elementHeight = BASE,
        },
    })
end

function ns.AddAuraSlot(container, key, filter, color, opts, candidateFilters)
    container:AddAuraSlot(key, filter, {
        candidateFilters = candidateFilters,
        sortMethod = AuraContainerSortMethod.Default,
        sortDirection = AuraContainerSortDirection.Normal,
        initializeFrame = function(button)
            ns.InitAuraButton(button, color, opts)
            button:SetPoint("CENTER", container, "CENTER")
        end,
    })
end

function ns.NewRoot(parent, size, strata)
    local root = CreateFrame("Frame", nil, parent)
    root:SetSize(1, 1)
    root:SetFrameStrata(strata or "HIGH")
    root:EnableMouse(false)
    root:SetScale(size / BASE)
    return root
end

function ns.ActivateContainer(container, unit)
    if container:GetUnit() ~= unit then
        container:SetUnit(unit)
    elseif container.UpdateAllAuras then
        container:UpdateAllAuras()
    end
    container:Show()
end

function ns.SetSpellSet(list)
    local set = {}
    for _, id in ipairs(list) do
        set[id] = true
    end
    return set
end

function ns.InArena()
    local _, instanceType = IsInInstance()
    return instanceType == "arena"
end

function ns.IsGroupFrame(frame)
    if issecretvalue(frame) or frame:IsForbidden() then return false end
    local name = frame:GetName()
    if not name or not (name:find("^CompactPartyFrameMember%d") or name:find("^CompactRaidFrame%d") or name:find("^CompactRaidGroup%dMember%d")) then return false end
    local unit = frame.unit
    if not unit or issecretvalue(unit) then return false end
    return unit == "player" or unit:find("^party%d+$") ~= nil or unit:find("^raid%d+$") ~= nil
end

function ns.ForEachGroupFrame(fn)
    for i = 1, 5 do
        local frame = _G["CompactPartyFrameMember" .. i]
        if frame and frame.unit then fn(frame) end
    end
    for i = 1, 40 do
        local frame = _G["CompactRaidFrame" .. i]
        if frame and frame.unit then fn(frame) end
    end
end

local testCallbacks = {}
local testTimer

function ns.OnTestMode(fn)
    table.insert(testCallbacks, fn)
end

function ns.SetTestMode(on)
    ns.testMode = on and true or false
    if testTimer then
        testTimer:Cancel()
        testTimer = nil
    end
    if ns.testMode then
        testTimer = C_Timer.NewTimer(120, function() ns.SetTestMode(false) end)
    end
    for _, fn in ipairs(testCallbacks) do
        fn(ns.testMode)
    end
    print(L["|cff33ccffArenaHelper|r: test mode "] .. (ns.testMode and L["on (auto-off in 2 minutes)"] or L["off"]))
end

function ns.ToggleTestMode()
    ns.SetTestMode(not ns.testMode)
end

local placeholders = {}

function ns.ShowPlaceholders(root, spellIds, side, color)
    local list = placeholders[root]
    if not list then
        list = {}
        placeholders[root] = list
    end
    for i, id in ipairs(spellIds) do
        local frame = list[i]
        if not frame then
            frame = CreateFrame("Frame", nil, root)
            frame:SetSize(BASE, BASE)
            frame.border = frame:CreateTexture(nil, "BACKGROUND")
            frame.border:SetPoint("TOPLEFT", -1.5, 1.5)
            frame.border:SetPoint("BOTTOMRIGHT", 1.5, -1.5)
            frame.icon = frame:CreateTexture(nil, "ARTWORK")
            frame.icon:SetAllPoints()
            frame.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            frame.cooldown = CreateFrame("Cooldown", nil, frame, "CooldownFrameTemplate")
            frame.cooldown:SetAllPoints()
            frame.cooldown:SetReverse(true)
            frame.cooldown:SetHideCountdownNumbers(false)
            list[i] = frame
        end
        frame.border:SetColorTexture(color[1], color[2], color[3], 1)
        frame.icon:SetTexture(C_Spell.GetSpellTexture(id))
        frame:ClearAllPoints()
        local offset = (i - 1) * (BASE + 2)
        if side == "LEFT" then
            frame:SetPoint("RIGHT", root, "CENTER", -offset, 0)
        elseif side == "RIGHT" then
            frame:SetPoint("LEFT", root, "CENTER", offset, 0)
        else
            frame:SetPoint("CENTER", root, "CENTER", (i - (#spellIds + 1) / 2) * (BASE + 2), 0)
        end
        frame.cooldown:SetCooldown(GetTime() - i * 3, 30)
        frame:Show()
    end
    for i = #spellIds + 1, #list do
        list[i]:Hide()
    end
end

function ns.HidePlaceholders(root)
    local list = root and placeholders[root]
    if not list then return end
    for _, frame in ipairs(list) do
        frame:Hide()
    end
end
