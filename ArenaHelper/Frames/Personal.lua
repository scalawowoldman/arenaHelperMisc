local _, ns = ...

local IDS = ns.SetSpellSet({ 377362, 378464, 10060 })

local container

local function Ensure()
    if container then return container end
    local p = ns.db.personal
    local root = ns.NewRoot(UIParent, p.size)
    local scale = p.size / ns.AURA_BASE
    root:SetPoint("CENTER", UIParent, "CENTER", p.x / scale, p.y / scale)
    container = ns.NewAuraContainer(root, "CENTER", true)
    ns.AddAuraGroup(container, "Personal", "HELPFUL", 3, ns.AURA_COLORS.buff, { includeSpellIDs = IDS })
    return container
end

function ns.RefreshPersonal()
    if ns.db.personal.enabled then
        ns.ActivateContainer(Ensure(), "player")
    elseif container then
        container:Hide()
    end
end

ns.On("PLAYER_ENTERING_WORLD", ns.RefreshPersonal)
