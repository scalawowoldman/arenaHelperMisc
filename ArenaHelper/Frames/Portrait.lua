local _, ns = ...

local UNITS = {
    { unit = "player", frame = "PlayerFrame" },
    { unit = "target", frame = "TargetFrame", event = "PLAYER_TARGET_CHANGED" },
    { unit = "focus", frame = "FocusFrame", event = "PLAYER_FOCUS_CHANGED" },
    { unit = "pet", frame = "PetFrame", event = "UNIT_PET" },
}

local LAYERS = {
    { key = "Important", filter = "HELPFUL|IMPORTANT|!BIG_DEFENSIVE|!EXTERNAL_DEFENSIVE", buffs = true, color = "important" },
    { key = "Defensive", filter = "HELPFUL|BIG_DEFENSIVE", buffs = true, color = "defensive" },
    { key = "External", filter = "HELPFUL|EXTERNAL_DEFENSIVE|!BIG_DEFENSIVE", buffs = true, color = "external" },
    { key = "CrowdControl", filter = "HARMFUL|CROWD_CONTROL", buffs = false, color = "cc" },
}

local built = {}

local function Build(entry)
    local frame = _G[entry.frame]
    local portrait = frame and frame.portrait
    if not portrait then
        ns.Log("portrait missing %s", entry.frame)
        return nil
    end
    local size = math.max(portrait:GetWidth(), 20)
    local list = {}
    for i, layer in ipairs(LAYERS) do
        local root = ns.NewRoot(frame, size, frame:GetFrameStrata())
        root:SetFrameLevel(frame:GetFrameLevel() + 10 + i)
        root:SetPoint("CENTER", portrait, "CENTER", 0, 0)
        local container = ns.NewAuraContainer(root, "CENTER", layer.buffs)
        ns.AddAuraSlot(container, layer.key, layer.filter, ns.AURA_COLORS[layer.color], { circle = true })
        table.insert(list, container)
    end
    return list
end

local function Update(entry)
    local p = ns.db.portrait
    local enabled = p.enabled and p[entry.unit]
    local list = built[entry.unit]
    if enabled and not list then
        if InCombatLockdown() then return end
        list = Build(entry)
        built[entry.unit] = list
    end
    if not list then return end
    for _, container in ipairs(list) do
        if enabled then
            ns.ActivateContainer(container, entry.unit)
        else
            container:Hide()
        end
    end
end

function ns.RefreshPortraits()
    for _, entry in ipairs(UNITS) do
        Update(entry)
    end
end

ns.On("PLAYER_ENTERING_WORLD", ns.RefreshPortraits)
for _, entry in ipairs(UNITS) do
    if entry.event then
        ns.On(entry.event, function(_, unit)
            if entry.event == "UNIT_PET" and unit ~= "player" then return end
            Update(entry)
        end)
    end
end
