local _, ns = ...

local states = {}
local modules = {}
local restricted = { party = true, raid = true }

ns.plateStates = states

function ns.RegisterPlateModule(module)
    table.insert(modules, module)
end

function ns.CastBar(uf)
    return uf.castBar or (uf.CastBarsContainer and uf.CastBarsContainer.castBar)
end

local function Forbidden(frame)
    return issecretvalue(frame) or frame:IsForbidden()
end

local function Call(hook, uf, state)
    for _, module in ipairs(modules) do
        local fn = module[hook]
        if fn then fn(uf, state) end
    end
end

local function Remove(uf)
    local state = states[uf]
    if not (state and state.unit) then return end
    Call("Remove", uf, state)
    state.unit = nil
    state.kind = nil
end

local function Add(unit)
    if not ns.db.plates.enabled then return end
    if restricted[select(2, IsInInstance())] then return end
    local plate = C_NamePlate.GetNamePlateForUnit(unit)
    local uf = plate and plate.UnitFrame
    if not uf or Forbidden(uf) then return end
    Remove(uf)
    local state = states[uf] or { plate = plate, uf = uf }
    states[uf] = state
    state.unit = unit
    state.kind = ns.Classify(unit)
    Call("Add", uf, state)
end

function ns.RefreshPlates()
    for uf, state in pairs(states) do
        if state.unit then
            local unit = state.unit
            Remove(uf)
            Add(unit)
        end
    end
end

function ns.DumpPlates()
    local count = 0
    for _, state in pairs(states) do
        if state.unit then
            count = count + 1
            ns.Log("plate %s kind=%s arena=%s hidden=%s", state.unit, state.kind, state.arenaIndex, state.hidden)
        end
    end
    print("|cff33ccffArenaHelper|r: " .. count .. " active plates written to log")
end

ns.On("NAME_PLATE_UNIT_ADDED", function(_, unit)
    Add(unit)
end)

ns.On("NAME_PLATE_UNIT_REMOVED", function(_, unit)
    local plate = C_NamePlate.GetNamePlateForUnit(unit, issecure())
    if plate and plate.UnitFrame then
        Remove(plate.UnitFrame)
    end
end)

ns.On("UNIT_FACTION", function(_, unit)
    if unit and unit:find("^nameplate") then
        Add(unit)
    end
end)

ns.On("ARENA_OPPONENT_UPDATE", function()
    for uf, state in pairs(states) do
        if state.unit and state.kind == "enemyPlayer" then
            Call("Name", uf, state)
        end
    end
end)

local function Hook(name, hook)
    if not _G[name] then return end
    hooksecurefunc(name, function(frame)
        local state = states[frame]
        if state and state.unit then
            Call(hook, frame, state)
        end
    end)
end

Hook("CompactUnitFrame_UpdateName", "Name")
Hook("CompactUnitFrame_UpdateHealthColor", "HealthColor")
Hook("CompactUnitFrame_UpdateCenterStatusIcon", "Reset")
Hook("DefaultCompactUnitFrameSetup", "Reset")
Hook("DefaultCompactMiniFrameSetup", "Reset")
