local _, ns = ...

local HOT_IDS = {
    774, 155777, 8936, 33763, 188550, 48438, 102352, 200389, 207386, 391891, 383193, 102342, 157982,
    366155, 364343, 355941, 373267, 409895,
    139, 194384, 17, 41635, 77489,
    61295, 974, 383648, 382024,
    119611, 124682, 115175, 450769, 116849,
    53563, 156910, 287280, 200025,
}

local function SpellSet()
    local set = ns.SetSpellSet(HOT_IDS)
    for id in tostring(ns.db.raidHots.extraIds or ""):gmatch("%d+") do
        set[tonumber(id)] = true
    end
    return set
end

local containers = {}
local roots = {}
local blizzardHooked = false

local function IsGroupFrame(frame)
    if issecretvalue(frame) or frame:IsForbidden() then return false end
    local name = frame:GetName()
    if not name or not (name:find("^CompactPartyFrameMember%d") or name:find("^CompactRaidFrame%d") or name:find("^CompactRaidGroup%dMember%d")) then return false end
    local unit = frame.unit
    if not unit or issecretvalue(unit) then return false end
    return unit == "player" or unit:find("^party%d+$") ~= nil or unit:find("^raid%d+$") ~= nil
end

local function ShowNumbers(buffFrame)
    local cooldown = buffFrame and buffFrame.cooldown
    if type(cooldown) ~= "table" or issecretvalue(cooldown) or cooldown:IsForbidden() then return end
    local ok, err = pcall(cooldown.SetHideCountdownNumbers, cooldown, false)
    if not ok and not buffFrame.ahLogged then
        buffFrame.ahLogged = true
        ns.Log("raid buff countdown failed: %s", err)
    end
end

local function ShowFrameNumbers(frame)
    if ns.db.raidHots.mode ~= "blizzard" or not IsGroupFrame(frame) then return end
    if frame.buffFrames then
        for _, buffFrame in ipairs(frame.buffFrames) do
            ShowNumbers(buffFrame)
        end
    end
end

local function EnsureCustom(frame)
    if containers[frame] then return containers[frame] end
    local r = ns.db.raidHots
    local root = ns.NewRoot(frame, r.size, frame:GetFrameStrata())
    root:SetFrameLevel(frame:GetFrameLevel() + 5)
    roots[frame] = root
    local container = ns.NewAuraContainer(root, "LEFT", false)
    ns.AddAuraGroup(container, "Hots", "HELPFUL|PLAYER", r.max, ns.AURA_COLORS.none, {
        includeSpellIDs = SpellSet(),
        isFromPlayerOrPlayerPet = true,
    })
    containers[frame] = container
    return container
end

local function Place(frame)
    local r = ns.db.raidHots
    local root = roots[frame]
    local scale = r.size / ns.AURA_BASE
    root:SetScale(scale)
    root:ClearAllPoints()
    root:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", r.x / scale, r.y / scale + ns.AURA_BASE / 2)
end

local function UpdateCustom(frame)
    if not IsGroupFrame(frame) then
        if containers[frame] then containers[frame]:Hide() end
        return
    end
    if ns.db.raidHots.mode == "custom" then
        local container = EnsureCustom(frame)
        Place(frame)
        ns.ActivateContainer(container, frame.unit)
    elseif containers[frame] then
        containers[frame]:Hide()
    end
    if ns.testMode and ns.db.raidHots.mode == "custom" then
        ns.ShowPlaceholders(roots[frame], { 774, 33763, 8936 }, "LEFT", ns.AURA_COLORS.none)
    elseif roots[frame] then
        ns.HidePlaceholders(roots[frame])
    end
end

local function Setup()
    local mode = ns.db.raidHots.mode
    if mode == "blizzard" and not blizzardHooked then
        blizzardHooked = true
        if CompactUnitFrame_UtilSetBuff then
            hooksecurefunc("CompactUnitFrame_UtilSetBuff", ShowNumbers)
        end
        if CompactUnitFrame_UpdateAuras then
            hooksecurefunc("CompactUnitFrame_UpdateAuras", ShowFrameNumbers)
        end
        ns.Log("raid hots blizzard hooks: setbuff=%s updateauras=%s countdownForCooldowns=%s", CompactUnitFrame_UtilSetBuff ~= nil, CompactUnitFrame_UpdateAuras ~= nil, C_CVar.GetCVar("countdownForCooldowns"))
    end
    if not InCombatLockdown() and C_CVar.GetCVar("raidFramesDisplayBuffs") ~= nil then
        local wanted = mode == "custom" and "0" or "1"
        if C_CVar.GetCVar("raidFramesDisplayBuffs") ~= wanted then
            C_CVar.SetCVar("raidFramesDisplayBuffs", wanted)
        end
    end
    ns.Log("raid hots mode=%s raidFramesDisplayBuffs=%s", mode, C_CVar.GetCVar("raidFramesDisplayBuffs"))
    ns.ForEachGroupFrame(function(frame)
        ShowFrameNumbers(frame)
        UpdateCustom(frame)
    end)
end

ns.RefreshRaidHots = Setup
ns.OnTestMode(function()
    ns.ForEachGroupFrame(UpdateCustom)
end)

if CompactUnitFrame_SetUnit then
    hooksecurefunc("CompactUnitFrame_SetUnit", function(frame)
        if ns.db and ns.db.raidHots.mode == "custom" then UpdateCustom(frame) end
    end)
end

ns.On("PLAYER_ENTERING_WORLD", Setup)
ns.On("GROUP_ROSTER_UPDATE", function()
    if not InCombatLockdown() then Setup() end
end)
