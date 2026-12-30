local _, ns = ...
local L = ns.L

local PARTY = { "party1", "party2" }

local root
local containers = {}
local soundIds

local function IsHealer(unit)
    local exists = ns.Readable(UnitExists(unit))
    if not exists then return false end
    return ns.Readable(UnitGroupRolesAssigned(unit)) == "HEALER"
end

local function Place()
    local h = ns.db.healerCC
    local scale = h.size / ns.AURA_BASE
    root:SetScale(scale)
    root:ClearAllPoints()
    root:SetPoint("CENTER", UIParent, "CENTER", h.x / scale, h.y / scale)
end

local function EnsureRoot()
    if root then return root end
    root = ns.NewRoot(UIParent, ns.db.healerCC.size)
    Place()
    return root
end

local function EnsureContainer(unit)
    if containers[unit] then return containers[unit] end
    local container = ns.NewAuraContainer(EnsureRoot(), "CENTER", false)
    local opts = { circle = true, label = ns.db.healerCC.text and L["Healer CC'd!"] or nil, labelSize = 10 }
    ns.AddAuraSlot(container, "CrowdControl", "HARMFUL|CROWD_CONTROL", ns.AURA_COLORS.cc, opts)
    containers[unit] = container
    return container
end

local function Refresh()
    local enabled = ns.db.healerCC.enabled and (ns.InArena() or ns.db.sounds.everywhere)
    for _, unit in ipairs(PARTY) do
        if enabled and IsHealer(unit) then
            if not (containers[unit] and containers[unit]:IsShown()) then
                ns.Log("healer cc watching %s", unit)
            end
            ns.ActivateContainer(EnsureContainer(unit), unit)
        elseif containers[unit] then
            containers[unit]:Hide()
        end
    end
end

function ns.RefreshHealerCC()
    if root then Place() end
    Refresh()
end

local preview
function ns.PreviewHealerCC()
    EnsureRoot()
    Place()
    if not preview then
        preview = CreateFrame("Frame", nil, root)
        preview:SetSize(ns.AURA_BASE, ns.AURA_BASE)
        preview:SetPoint("CENTER", root, "CENTER")
        local icon = preview:CreateTexture(nil, "ARTWORK")
        icon:SetAllPoints()
        icon:SetTexture(C_Spell.GetSpellTexture(118))
        local mask = preview:CreateMaskTexture()
        mask:SetTexture("Interface/Masks/CircleMaskScalable")
        mask:SetAllPoints(icon)
        icon:AddMaskTexture(mask)
        local label = preview:CreateFontString(nil, "OVERLAY")
        label:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
        label:SetTextColor(1, 0.2, 0.2)
        label:SetPoint("TOP", preview, "BOTTOM", 0, -2)
        label:SetText(L["Healer CC'd! (preview)"])
    end
    preview:Show()
    C_Timer.After(8, function() preview:Hide() end)
end

local function CrowdControlSoundIds()
    if soundIds then return soundIds end
    soundIds = {}
    for _, id in ipairs(ns.CrowdControlIds) do
        local isCC = C_Spell.IsSpellCrowdControl and C_Spell.IsSpellCrowdControl(id)
        if ns.Readable(isCC) then
            table.insert(soundIds, id)
        end
    end
    ns.Log("healer cc sound ids: %d of %d", #soundIds, #ns.CrowdControlIds)
    return soundIds
end

ns.RegisterSoundProvider(function()
    if not (ns.db.healerCC.enabled and ns.SoundEnabled("healerCC")) then return end
    local file = ns.VoiceFile("HealerCcAlert")
    for _, unit in ipairs(PARTY) do
        if IsHealer(unit) then
            for _, id in ipairs(CrowdControlSoundIds()) do
                ns.AddAuraSound(unit, id, file)
            end
        end
    end
end)

for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "GROUP_ROSTER_UPDATE", "ARENA_PREP_OPPONENT_SPECIALIZATIONS", "PLAYER_ROLES_ASSIGNED" }) do
    ns.On(event, function()
        if not InCombatLockdown() then Refresh() end
    end)
end
