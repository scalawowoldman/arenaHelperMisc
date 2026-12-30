local _, ns = ...

local CVAR = "raidFramesDisplayDebuffs"

local containers = {}
local roots = {}

local function Place(frame)
    local d = ns.db.raidDebuffs
    local root = roots[frame]
    local scale = d.size / ns.AURA_BASE
    root:SetScale(scale)
    root:ClearAllPoints()
    root:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", d.x / scale, d.y / scale + ns.AURA_BASE / 2)
end

local function Ensure(frame)
    if containers[frame] then return containers[frame] end
    local d = ns.db.raidDebuffs
    local root = ns.NewRoot(frame, d.size, frame:GetFrameStrata())
    root:SetFrameLevel(frame:GetFrameLevel() + 6)
    roots[frame] = root
    local upper = CreateFrame("Frame", nil, root)
    upper:SetSize(1, 1)
    upper:SetPoint("CENTER", root, "CENTER", 0, ns.AURA_BASE + 2)
    local lower = ns.NewAuraContainer(root, "RIGHT", false)
    if d.ccFirst then
        ns.AddAuraGroup(lower, "CrowdControl", "HARMFUL|CROWD_CONTROL", 2, ns.AURA_COLORS.cc)
    end
    ns.AddAuraGroup(lower, "Dispellable", "HARMFUL|!CROWD_CONTROL|RAID", d.max, ns.AURA_COLORS.external)
    containers[frame] = { lower }
    if d.other ~= "off" then
        local top = ns.NewAuraContainer(upper, "RIGHT", false)
        local filter = d.other == "all" and "HARMFUL|!CROWD_CONTROL|!RAID" or "HARMFUL|IMPORTANT|!CROWD_CONTROL|!RAID"
        ns.AddAuraGroup(top, "Other", filter, d.max, ns.AURA_COLORS.important, { maxDuration = 60 })
        table.insert(containers[frame], top)
    end
    return containers[frame]
end

local function Update(frame)
    local list = containers[frame]
    if not ns.IsGroupFrame(frame) or not ns.db.raidDebuffs.enabled then
        if list then
            for _, container in ipairs(list) do container:Hide() end
        end
        if not ns.IsGroupFrame(frame) then return end
    else
        list = Ensure(frame)
        Place(frame)
        for _, container in ipairs(list) do ns.ActivateContainer(container, frame.unit) end
    end
    if ns.testMode and ns.db.raidDebuffs.enabled then
        ns.ShowPlaceholders(roots[frame], { 589, 172, 8921 }, "RIGHT", ns.AURA_COLORS.external)
    elseif roots[frame] then
        ns.HidePlaceholders(roots[frame])
    end
end

function ns.RefreshRaidDebuffs()
    if not InCombatLockdown() and C_CVar.GetCVar(CVAR) ~= nil then
        local wanted = ns.db.raidDebuffs.enabled and "0" or "1"
        if C_CVar.GetCVar(CVAR) ~= wanted then
            C_CVar.SetCVar(CVAR, wanted)
        end
    end
    ns.ForEachGroupFrame(Update)
end

if CompactUnitFrame_SetUnit then
    hooksecurefunc("CompactUnitFrame_SetUnit", function(frame)
        if ns.db then Update(frame) end
    end)
end

ns.OnTestMode(function() ns.ForEachGroupFrame(Update) end)
ns.On("PLAYER_ENTERING_WORLD", ns.RefreshRaidDebuffs)
ns.On("GROUP_ROSTER_UPDATE", function() ns.ForEachGroupFrame(Update) end)
