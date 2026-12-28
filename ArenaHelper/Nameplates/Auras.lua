local _, ns = ...

local COLORS = ns.AURA_COLORS
local DISARM_IDS = ns.SetSpellSet({ 207777, 236077, 233759, 407031, 407032, 209749 })
local LIFEBLOOM_IDS = ns.SetSpellSet({ 33763, 188550 })
local TEST_LEFT = { 642, 6940, 31884 }
local TEST_RIGHT = { 118, 236077 }
local TEST_FRIENDLY = { 853, 5782 }

local function PurgeableFilter()
    if AuraUtil and AuraUtil.CreateFilterString and AuraUtil.AuraFilters and AuraUtil.AuraFilters.Dispellable then
        return AuraUtil.CreateFilterString(AuraUtil.AuraFilters.Helpful, AuraUtil.AuraFilters.Dispellable)
    end
    return nil
end

local function NewRoot(uf)
    local root = ns.NewRoot(uf, ns.AURA_BASE)
    root:SetIgnoreParentAlpha(true)
    return root
end

local function PlaceSide(uf, root, side)
    local a = ns.db.auras
    local scale = a.enemyBigSize / ns.AURA_BASE
    local anchor = uf.healthBar or uf
    root:SetScale(scale)
    root:ClearAllPoints()
    if side == "LEFT" then
        root:SetPoint("RIGHT", anchor, "LEFT", (-a.enemyBigGap) / scale, a.enemyBigY / scale)
    else
        root:SetPoint("LEFT", anchor, "RIGHT", a.enemyBigGap / scale, a.enemyBigY / scale)
    end
end

local function PlaceFriendly(uf, root)
    local a = ns.db.auras
    local scale = a.friendlyCCSize / ns.AURA_BASE
    root:SetScale(scale)
    root:ClearAllPoints()
    root:SetPoint("LEFT", uf.name or uf, "RIGHT", a.friendlyCCX / scale, a.friendlyCCY / scale)
end

local function EnsureEnemy(state)
    if state.enemyAuras then return state.enemyAuras end
    local a = ns.db.auras
    local uf = state.uf
    local leftRoot, rightRoot = NewRoot(uf), NewRoot(uf)
    local left = ns.NewAuraContainer(leftRoot, "LEFT", true)
    local right = ns.NewAuraContainer(rightRoot, "RIGHT", false)
    local max = a.enemyBigMax
    if a.enemyBigDefensive then
        ns.AddAuraGroup(left, "BigDefensive", "HELPFUL|BIG_DEFENSIVE", max, COLORS.defensive)
        ns.AddAuraGroup(left, "ExternalDefensive", "HELPFUL|EXTERNAL_DEFENSIVE|!BIG_DEFENSIVE", max, COLORS.external)
    end
    if a.enemyBigImportant then
        ns.AddAuraGroup(left, "Important", "HELPFUL|IMPORTANT|!BIG_DEFENSIVE|!EXTERNAL_DEFENSIVE", max, COLORS.important)
    end
    if a.lifebloomIcon then
        ns.AddAuraGroup(left, "Lifebloom", "HELPFUL", 1, COLORS.buff, { includeSpellIDs = LIFEBLOOM_IDS })
    end
    local purgeable = a.enemyPurgeable and PurgeableFilter()
    if purgeable then
        ns.AddAuraGroup(left, "Purgeable", purgeable, 3, COLORS.external, { maxDuration = 60 })
    end
    if a.enemyBigCC then
        ns.AddAuraGroup(right, "CrowdControl", "HARMFUL|CROWD_CONTROL", max, COLORS.cc)
    end
    if a.enemyBigDisarm then
        ns.AddAuraGroup(right, "Disarm", "HARMFUL|!CROWD_CONTROL", 1, COLORS.disarm, { includeSpellIDs = DISARM_IDS })
    end
    state.enemyAuras = { left, right }
    state.enemyRoots = { LEFT = leftRoot, RIGHT = rightRoot }
    return state.enemyAuras
end

local function EnsureFriendly(state)
    if state.friendlyAuras then return state.friendlyAuras end
    local a = ns.db.auras
    local root = NewRoot(state.uf)
    local container = ns.NewAuraContainer(root, "RIGHT", false)
    ns.AddAuraGroup(container, "CrowdControl", "HARMFUL|CROWD_CONTROL", a.friendlyCCMax, COLORS.cc)
    state.friendlyAuras = { container }
    state.friendlyRoot = root
    return state.friendlyAuras
end

local function PlaceAll(state)
    if state.enemyRoots then
        PlaceSide(state.uf, state.enemyRoots.LEFT, "LEFT")
        PlaceSide(state.uf, state.enemyRoots.RIGHT, "RIGHT")
    end
    if state.friendlyRoot then
        PlaceFriendly(state.uf, state.friendlyRoot)
    end
end

local function Activate(containers, unit)
    for _, container in ipairs(containers) do
        ns.ActivateContainer(container, unit)
    end
end

local function Deactivate(containers)
    if not containers then return end
    for _, container in ipairs(containers) do
        container:Hide()
    end
end

local function ShowTest(state)
    if state.kind == "friendlyPlayer" then
        EnsureFriendly(state)
        PlaceAll(state)
        ns.ShowPlaceholders(state.friendlyRoot, TEST_FRIENDLY, "RIGHT", COLORS.cc)
    else
        EnsureEnemy(state)
        PlaceAll(state)
        ns.ShowPlaceholders(state.enemyRoots.LEFT, TEST_LEFT, "LEFT", COLORS.defensive)
        ns.ShowPlaceholders(state.enemyRoots.RIGHT, TEST_RIGHT, "RIGHT", COLORS.cc)
    end
end

local function HideTest(state)
    if state.enemyRoots then
        ns.HidePlaceholders(state.enemyRoots.LEFT)
        ns.HidePlaceholders(state.enemyRoots.RIGHT)
    end
    if state.friendlyRoot then
        ns.HidePlaceholders(state.friendlyRoot)
    end
end

ns.RegisterPlateModule({
    Add = function(_, state)
        local a = ns.db.auras
        if not state.hidden then
            if state.kind == "enemyPlayer" and a.enemyBig then
                Activate(EnsureEnemy(state), state.unit)
            elseif state.kind == "friendlyPlayer" and a.friendlyCC then
                Activate(EnsureFriendly(state), state.unit)
            end
        end
        PlaceAll(state)
        if ns.testMode and state.kind ~= "self" and not state.hidden then
            ShowTest(state)
        end
    end,
    Remove = function(_, state)
        Deactivate(state.enemyAuras)
        Deactivate(state.friendlyAuras)
        HideTest(state)
    end,
})

ns.OnTestMode(function(on)
    for _, state in pairs(ns.plateStates) do
        if state.unit and on and state.kind ~= "self" and not state.hidden then
            ShowTest(state)
        else
            HideTest(state)
        end
    end
end)

ns.On("PLAYER_ENTERING_WORLD", function()
    if C_Secrets and C_Secrets.GetSpellAuraSecrecy then
        for id in pairs(LIFEBLOOM_IDS) do
            ns.Log("lifebloom secrecy %d = %s", id, C_Secrets.GetSpellAuraSecrecy(id))
        end
    end
end)
