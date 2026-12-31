local _, ns = ...

local MAX_OPPONENTS = 3
local MARKER_SIZE = 16
local MARKER_GAP = 1
local CIRCLE_MASK = "Interface/Masks/CircleMaskScalable"
local PULSE_PERIOD = 0.75
local PREVIEW_COLORS = {
    RAID_CLASS_COLORS.WARRIOR,
    RAID_CLASS_COLORS.MAGE,
}
local markersByFrame = setmetatable({}, { __mode = "k" })
local opponentTokens = {}
local targetSources = {}
for i = 1, MAX_OPPONENTS do
    local enemy = "arena" .. i
    opponentTokens[enemy] = true
    targetSources[enemy] = true
    targetSources["party" .. i] = true
end
local refreshReasons = { seen = true, unseen = true, destroyed = true, cleared = true }

local function NameKey(unit)
    local name, realm = UnitName(unit)
    if issecretvalue(name) or issecretvalue(realm) or not name or name == "" then return end
    if not realm or realm == "" then
        realm = ns.Readable(GetNormalizedRealmName())
        if not realm then return end
    end
    return name .. "\031" .. realm
end

local function CollectTargets()
    local colorsByTarget = {}
    for i = 1, MAX_OPPONENTS do
        local enemy = "arena" .. i
        if ns.Readable(UnitExists(enemy)) then
            local target = NameKey(enemy .. "target")
            if target then
                local class = UnitClassBase(enemy)
                local color
                if issecretvalue(class) or class then color = C_ClassColor.GetClassColor(class) end
                if color then
                    local colors = colorsByTarget[target]
                    if not colors then
                        colors = {}
                        colorsByTarget[target] = colors
                    end
                    colors[#colors + 1] = color
                end
            end
        end
    end
    return colorsByTarget
end

local function FrameUnit(frame)
    if issecretvalue(frame) or ns.Readable(frame:IsForbidden()) ~= false then return end
    local unit = ns.Readable(frame.displayedUnit)
    if type(unit) ~= "string" then unit = ns.Readable(frame.unit) end
    if type(unit) ~= "string" then return end
    if unit == "player" or unit:match("^party%d+$") or unit:match("^raid%d+$") then return unit end
end

local function PulseMarkers(lane)
    local phase = GetTime() * 2 * math.pi / PULSE_PERIOD
    lane:SetAlpha(0.84 + 0.16 * math.cos(phase))
end

local function ShowMarkers(frame, colors)
    local lane = markersByFrame[frame]
    if not lane and #colors == 0 then return end
    if not lane then
        lane = CreateFrame("Frame", nil, frame)
        lane:SetSize(1, 1)
        lane:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -1, -1)
        lane:SetFrameLevel(frame:GetFrameLevel() + 20)
        lane:EnableMouse(false)
        lane.markers = {}
        markersByFrame[frame] = lane
    end
    for i, color in ipairs(colors) do
        local marker = lane.markers[i]
        if not marker then
            local outline = lane:CreateTexture(nil, "BACKGROUND")
            outline:SetSize(MARKER_SIZE, MARKER_SIZE)
            outline:SetPoint("TOPRIGHT", lane, "TOPRIGHT", -(i - 1) * (MARKER_SIZE + MARKER_GAP), 0)
            outline:SetTexture(CIRCLE_MASK)
            outline:SetVertexColor(0.06, 0.06, 0.06, 1)
            local fill = lane:CreateTexture(nil, "ARTWORK")
            fill:SetPoint("TOPLEFT", outline, "TOPLEFT", 1, -1)
            fill:SetPoint("BOTTOMRIGHT", outline, "BOTTOMRIGHT", -1, 1)
            fill:SetColorTexture(1, 1, 1, 1)
            local mask = lane:CreateMaskTexture()
            mask:SetTexture(CIRCLE_MASK, "CLAMP", "CLAMP")
            mask:SetAllPoints(fill)
            fill:AddMaskTexture(mask)
            marker = { outline = outline, fill = fill }
            lane.markers[i] = marker
        end
        marker.fill:SetVertexColor(color.r, color.g, color.b, 1)
        marker.outline:Show()
        marker.fill:Show()
    end
    for i = #colors + 1, #lane.markers do
        lane.markers[i].outline:Hide()
        lane.markers[i].fill:Hide()
    end
    lane:SetAlpha(1)
    lane:SetScript("OnUpdate", #colors == MAX_OPPONENTS and PulseMarkers or nil)
    lane:SetShown(#colors > 0)
end

function ns.RefreshEnemyTargets()
    if not ns.db then return end
    local enabled = ns.db.enemyTargets.enabled
    local active = enabled and IsActiveBattlefieldArena()
    local preview = enabled and not active and ns.testMode
    for _, lane in pairs(markersByFrame) do lane:Hide() end
    if not (preview or active) then return end

    local colorsByTarget = active and CollectTargets()
    local previewShown = false
    local visited = {}
    local function Visit(frame)
        if issecretvalue(frame) or not frame or visited[frame] then return end
        visited[frame] = true
        local unit = FrameUnit(frame)
        if not unit or not frame:IsVisible() then return end
        if preview then
            if not previewShown then ShowMarkers(frame, PREVIEW_COLORS) end
            previewShown = true
            return
        end
        local colors = colorsByTarget[NameKey(unit)]
        if colors then ShowMarkers(frame, colors) end
    end
    if CompactPartyFrame and CompactPartyFrame.memberUnitFrames then
        for _, frame in ipairs(CompactPartyFrame.memberUnitFrames) do Visit(frame) end
    end
    if CompactRaidFrameContainer and CompactRaidFrameContainer.ApplyToFrames then
        CompactRaidFrameContainer:ApplyToFrames("all", Visit)
    end
    ns.ForEachGroupFrame(Visit)
end

ns.On("UNIT_TARGET", function(_, unit)
    if targetSources[ns.Readable(unit)] then ns.RefreshEnemyTargets() end
end)
ns.On("ARENA_OPPONENT_UPDATE", function(_, unit, reason)
    if opponentTokens[ns.Readable(unit)] and refreshReasons[ns.Readable(reason)] then
        ns.RefreshEnemyTargets()
    end
end)
for _, event in ipairs({
    "PLAYER_ENTERING_WORLD", "ARENA_PREP_OPPONENT_SPECIALIZATIONS",
    "PVP_MATCH_STATE_CHANGED", "GROUP_ROSTER_UPDATE", "PLAYER_REGEN_ENABLED",
}) do
    ns.On(event, ns.RefreshEnemyTargets)
end
ns.OnTestMode(ns.RefreshEnemyTargets)
if CompactUnitFrame_SetUnit then
    hooksecurefunc("CompactUnitFrame_SetUnit", function(frame)
        if not ns.db or issecretvalue(frame) then return end
        if markersByFrame[frame] or (IsActiveBattlefieldArena() and FrameUnit(frame)) then
            ns.RefreshEnemyTargets()
        end
    end)
end
