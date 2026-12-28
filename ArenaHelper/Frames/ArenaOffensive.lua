local _, ns = ...

local PREFIXES = { "sArenaEnemyFrame", "GladiusExButtonFramearena", "GladiusButtonFramearena", "CompactArenaFrameMember" }

local containers = {}

local function ArenaFrame(index)
    for _, prefix in ipairs(PREFIXES) do
        local frame = _G[prefix .. index]
        if frame then return frame end
    end
    return nil
end

local function Ensure(index)
    if containers[index] then return containers[index] end
    local frame = ArenaFrame(index)
    if not frame then return nil end
    local size = ns.db.arenaOffensive.size
    local root = ns.NewRoot(frame, size, "HIGH")
    root:SetPoint("LEFT", frame, "RIGHT", 4 / (size / ns.AURA_BASE), 0)
    local container = ns.NewAuraContainer(root, "RIGHT", true)
    ns.AddAuraGroup(container, "Important", "HELPFUL|IMPORTANT|!BIG_DEFENSIVE|!EXTERNAL_DEFENSIVE", 3, ns.AURA_COLORS.important)
    containers[index] = container
    ns.Log("arena offensive anchored to %s", frame:GetName())
    return container
end

function ns.RefreshArenaOffensive()
    local enabled = ns.db.arenaOffensive.enabled and ns.InArena()
    for index = 1, 3 do
        local container = containers[index]
        if enabled then
            container = container or (not InCombatLockdown() and Ensure(index))
            if container then ns.ActivateContainer(container, "arena" .. index) end
        elseif container then
            container:Hide()
        end
    end
end

ns.On("PLAYER_ENTERING_WORLD", ns.RefreshArenaOffensive)
ns.On("ARENA_PREP_OPPONENT_SPECIALIZATIONS", ns.RefreshArenaOffensive)
ns.On("ARENA_OPPONENT_UPDATE", ns.RefreshArenaOffensive)
