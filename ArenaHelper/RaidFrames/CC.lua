local _, ns = ...

local containers = {}
local roots = {}

function ns.IsGroupFrame(frame)
    if issecretvalue(frame) or frame:IsForbidden() then return false end
    local name = frame:GetName()
    if not name or not (name:find("^CompactPartyFrameMember%d") or name:find("^CompactRaidFrame%d") or name:find("^CompactRaidGroup%dMember%d")) then return false end
    local unit = frame.unit
    if not unit or issecretvalue(unit) then return false end
    return unit == "player" or unit:find("^party%d+$") ~= nil or unit:find("^raid%d+$") ~= nil
end

local function Place(frame)
    local r = ns.db.raidCC
    local root = roots[frame]
    local name = frame:GetName() or ""
    local size = name:find("^CompactRaid") and r.raidSize or r.size
    local scale = size / ns.AURA_BASE
    local half = ns.AURA_BASE / 2 + 1
    local dx = (r.anchor:find("LEFT") and half) or (r.anchor:find("RIGHT") and -half) or 0
    local dy = (r.anchor:find("TOP") and -half) or (r.anchor:find("BOTTOM") and half) or 0
    root:SetScale(scale)
    root:ClearAllPoints()
    root:SetPoint(r.anchor, frame, r.anchor, r.x / scale + dx, r.y / scale + dy)
end

local function Ensure(frame)
    if containers[frame] then return containers[frame] end
    local root = ns.NewRoot(frame, ns.db.raidCC.size, frame:GetFrameStrata())
    root:SetFrameLevel(frame:GetFrameLevel() + 8)
    roots[frame] = root
    local container = ns.NewAuraContainer(root, "CENTER", false)
    ns.AddAuraSlot(container, "CrowdControl", "HARMFUL|CROWD_CONTROL", ns.AURA_COLORS.cc)
    containers[frame] = container
    return container
end

local function Update(frame)
    if not ns.IsGroupFrame(frame) then
        if containers[frame] then containers[frame]:Hide() end
        return
    end
    if ns.db.raidCC.enabled and not (ns.db.raidDebuffs.enabled and ns.db.raidDebuffs.ccFirst) then
        local container = Ensure(frame)
        Place(frame)
        ns.ActivateContainer(container, frame.unit)
    elseif containers[frame] then
        containers[frame]:Hide()
    end
    if ns.testMode then
        Ensure(frame)
        Place(frame)
        ns.ShowPlaceholders(roots[frame], { 118 }, "CENTER", ns.AURA_COLORS.cc)
    elseif roots[frame] then
        ns.HidePlaceholders(roots[frame])
    end
end

function ns.RefreshRaidCC()
    ns.ForEachGroupFrame(Update)
end

if CompactUnitFrame_SetUnit then
    hooksecurefunc("CompactUnitFrame_SetUnit", function(frame)
        if ns.db then Update(frame) end
    end)
end

ns.OnTestMode(ns.RefreshRaidCC)
ns.On("PLAYER_ENTERING_WORLD", ns.RefreshRaidCC)
ns.On("GROUP_ROSTER_UPDATE", ns.RefreshRaidCC)
