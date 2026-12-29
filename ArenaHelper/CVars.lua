local _, ns = ...

local pending = false

local function Set(name, value)
    local current = C_CVar.GetCVar(name)
    if current == nil then
        ns.Log("cvar missing %s", name)
        return
    end
    local text = tostring(value)
    if current ~= text then
        C_CVar.SetCVar(name, text)
        ns.Log("cvar %s %s -> %s", name, current, text)
    end
end

local function ClearBit(name, index)
    if index ~= nil and C_CVar.GetCVar(name) ~= nil and C_CVar.GetCVarBitfield(name, index) then
        C_CVar.SetCVarBitfield(name, index, false)
        ns.Log("cvar bit %s[%s] cleared", name, index)
    end
end

function ns.ApplyPlateSize()
    local p = ns.db.plates
    if not (p.enabled and C_NamePlate.SetNamePlateSize) then return end
    if InCombatLockdown() then
        pending = true
        return
    end
    C_NamePlate.SetNamePlateSize(p.width, p.boxHeight)
end

function ns.ApplyCVars()
    local c = ns.db.cvars
    if not c.enabled then return end
    if InCombatLockdown() then
        pending = true
        return
    end
    pending = false

    if c.classColors then
        Set("nameplateShowClassColor", 1)
        Set("nameplateShowFriendlyClassColor", 1)
        Set("pvpFramesDisplayClassColor", 1)
    end
    if c.friendlyNameOnly then
        Set("nameplateShowOnlyNameForFriendlyPlayerUnits", 1)
    end
    if c.unitFilter then
        Set("nameplateShowEnemyMinions", 1)
        Set("nameplateShowEnemyPets", 1)
        Set("nameplateShowEnemyTotems", 1)
        Set("nameplateShowEnemyGuardians", 0)
        Set("nameplateShowEnemyMinus", 0)
        Set("nameplateShowFriendlyPlayerMinions", 0)
        Set("nameplateShowFriendlyPlayerGuardians", 0)
        Set("nameplateShowFriendlyPlayerPets", 0)
        Set("nameplateShowFriendlyPlayerTotems", 0)
        Set("nameplateShowFriendlyNpcs", 0)
    end
    if c.scale then
        Set("nameplateSelectedScale", c.selectedScale)
        Set("nameplateMinScale", c.minScale)
        Set("nameplateMaxScale", c.maxScale)
        Set("nameplateMinAlpha", c.minAlpha)
        Set("nameplateOccludedAlphaMult", c.occludedAlpha)
        Set("nameplateOverlapH", c.overlapH)
        Set("nameplateOverlapV", c.overlapV)
    end
    Set("nameplateSimplifiedScale", 1)
    if Enum.NamePlateSimplifiedType then
        ClearBit("nameplateSimplifiedTypes", Enum.NamePlateSimplifiedType.Minion)
    end
    if c.hideBlizzardPlayerAuras and Enum.NamePlateEnemyPlayerAuraDisplay then
        ClearBit("nameplateEnemyPlayerAuraDisplay", Enum.NamePlateEnemyPlayerAuraDisplay.LossOfControl)
        ClearBit("nameplateEnemyPlayerAuraDisplay", Enum.NamePlateEnemyPlayerAuraDisplay.Buffs)
    end
    if c.hideBlizzardPlayerAuras and Enum.NamePlateFriendlyPlayerAuraDisplay then
        ClearBit("nameplateFriendlyPlayerAuraDisplay", Enum.NamePlateFriendlyPlayerAuraDisplay.LossOfControl)
    end
end

ns.On("PLAYER_ENTERING_WORLD", function()
    ns.ApplyCVars()
    ns.ApplyPlateSize()
end)

ns.On("PLAYER_REGEN_ENABLED", function()
    if pending then
        ns.ApplyCVars()
        ns.ApplyPlateSize()
    end
end)
