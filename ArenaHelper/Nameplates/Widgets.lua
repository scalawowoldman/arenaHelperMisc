local _, ns = ...

local Readable = ns.Readable

local CLASSIC_TEXTURE = "Interface\\TargetingFrame\\UI-TargetingFrame-BarFill"
local CLASS_ICONS = "Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES"
local TARGET_ARROW = "Interface\\Buttons\\UI-MicroStream-Red"
local FRIENDLY_NAME_COLOR = { 0.17, 1, 0.1 }
local TOTEM_COLORS = {
    psyfiend = { 0.49, 0, 1 },
    capacitor = { 1, 0.69, 0 },
    other = { 0, 1, 0.78 },
    important = { 1, 0, 1 },
}
local TOTEM_ICONS = {
    psyfiend = C_Spell.GetSpellTexture(199824),
    capacitor = C_Spell.GetSpellTexture(192058),
}
local ENEMY_KINDS = { enemyPlayer = true, enemyNpc = true, enemyPet = true, enemyTotem = true }

local targetState

local function SpecName(index)
    local specID = Readable(GetArenaOpponentSpec(index))
    if specID and specID > 0 then
        local _, name = GetSpecializationInfoByID(specID)
        return name
    end
    local info = UnitFrameUtil and UnitFrameUtil.GetArenaOpponentSpecDisplayInfo and UnitFrameUtil.GetArenaOpponentSpecDisplayInfo(index)
    if info and info.specName then
        return info.specName
    end
    return UnitClass("arena" .. index)
end

local function UpdateHealthText(state)
    local w = state.w
    local unit = state.unit
    w.health:SetText(string.format("%s - %.0f%%", AbbreviateNumbers(UnitHealth(unit)), UnitHealthPercent(unit, true, CurveConstants.ScaleTo100)))
end

local function TotemType(unit)
    if UnitChannelInfo(unit) ~= nil then
        if IsActiveBattlefieldArena() and not ns.EnemyHasClass("PRIEST") then return "other" end
        return "psyfiend"
    end
    if UnitCastingInfo(unit) ~= nil then return "capacitor" end
    return "other"
end

local function InitTotemAura(button)
    button:SetSize(32, 32)
    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints(button)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    button:SetIcon(icon)
    local cooldown = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate")
    cooldown:SetAllPoints(icon)
    cooldown:SetReverse(true)
    cooldown:SetDrawBling(false)
    cooldown:SetHideCountdownNumbers(false)
    button:SetDurationCooldown(cooldown)
    button:SetMouseMotionEnabled(false)
end

local function EnsureTotemContainer(w)
    if w.totemAuras then return w.totemAuras end
    local container = CreateFrame("AuraContainer", nil, w.overlay, "CustomAuraContainerTemplate")
    container:Hide()
    container:SetSize(1, 1)
    container:SetPoint("CENTER", w.totemIcon, "CENTER")
    if container.SetAuraProcessingPolicy and CustomAuraContainerAuraProcessingPolicy then
        container:SetAuraProcessingPolicy(CustomAuraContainerAuraProcessingPolicy.None)
    end
    container:AddAuraSlot("Important", "HELPFUL|IMPORTANT", {
        initializeFrame = function(button)
            InitTotemAura(button)
            local c = TOTEM_COLORS.important
            local glow = button:CreateTexture(nil, "BACKGROUND")
            glow:SetPoint("TOPLEFT", -3, 3)
            glow:SetPoint("BOTTOMRIGHT", 3, -3)
            glow:SetColorTexture(c[1], c[2], c[3], 1)
            local tint = button:CreateTexture(nil, "OVERLAY")
            tint:SetAllPoints(w.overlay)
            tint:SetColorTexture(c[1], c[2], c[3], 0.75)
        end,
    })
    container:AddAuraSlot("Other", "HELPFUL|!IMPORTANT", { initializeFrame = InitTotemAura })
    w.totemAuras = container
    return container
end

local function Ensure(uf, state)
    if state.w then return state.w end
    local w = {}
    local overlay = CreateFrame("Frame", nil, uf)
    overlay:SetAllPoints(uf.healthBar)
    overlay:SetFrameLevel(uf:GetFrameLevel() + 15)
    overlay:EnableMouse(false)
    w.overlay = overlay

    w.health = overlay:CreateFontString(nil, "OVERLAY")
    w.health:SetFont(STANDARD_TEXT_FONT, 9, "THICKOUTLINE")
    w.health:SetPoint("CENTER", uf.healthBar, "CENTER", 0, 0)

    w.spec = overlay:CreateFontString(nil, "OVERLAY")
    w.spec:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE")
    w.spec:SetPoint("BOTTOM", uf.healthBar, "TOP", -6, 3)

    w.id = overlay:CreateFontString(nil, "OVERLAY")
    w.id:SetFont(STANDARD_TEXT_FONT, math.floor(9 * ns.db.plates.arenaIdScale + 0.5), "OUTLINE")
    w.id:SetTextColor(1, 0.82, 0)
    w.id:SetPoint("LEFT", w.spec, "RIGHT", 4, 0)

    w.classFrame = CreateFrame("Frame", nil, uf)
    w.classFrame:SetAllPoints(uf.healthBar)
    w.classFrame:EnableMouse(false)
    w.classIcon = w.classFrame:CreateTexture(nil, "ARTWORK")
    w.classIcon:SetTexture(CLASS_ICONS)

    w.target = overlay:CreateTexture(nil, "OVERLAY")
    w.target:SetTexture(TARGET_ARROW)

    w.totemIcon = overlay:CreateTexture(nil, "ARTWORK")
    w.totemIcon:SetPoint("BOTTOM", uf.healthBar, "TOP", 0, 16)

    local castBar = ns.CastBar(uf)
    if castBar then
        w.castFrame = CreateFrame("Frame", nil, castBar)
        w.castFrame:SetAllPoints(castBar)
        w.castFrame:SetFrameLevel((castBar:GetFrameLevel() or 0) + 10)
        w.castFrame:EnableMouse(false)
        w.castId = w.castFrame:CreateFontString(nil, "OVERLAY")
        w.castId:SetFont(STANDARD_TEXT_FONT, ns.db.plates.castIdSize, "THICKOUTLINE")
        w.castId:SetTextColor(1, 0.82, 0)
        w.castId:Hide()
        w.castLine = w.castFrame:CreateFontString(nil, "OVERLAY")
        w.castLine:SetFont(STANDARD_TEXT_FONT, ns.db.plates.castLineSize, "OUTLINE")
        w.castLine:SetPoint("CENTER", castBar, "CENTER", 0, 0)
        w.castLine:Hide()
    end

    w.events = CreateFrame("Frame")
    w.events:SetScript("OnEvent", function(_, event)
        if not state.unit then return end
        if event == "UNIT_HEALTH" or event == "UNIT_MAXHEALTH" then
            UpdateHealthText(state)
        elseif state.kind == "enemyTotem" then
            ns.UpdateTotem(uf, state)
        else
            ns.UpdateCastLine(uf, state)
        end
    end)

    state.w = w
    return w
end

local function HideAll(w)
    w.health:Hide()
    w.spec:Hide()
    w.id:Hide()
    w.classIcon:Hide()
    w.target:Hide()
    w.totemIcon:Hide()
    if w.castId then w.castId:Hide() end
    if w.castLine then w.castLine:Hide() end
    if w.castTicker then
        w.castTicker:Cancel()
        w.castTicker = nil
    end
    if w.totemAuras then w.totemAuras:Hide() end
    w.events:UnregisterAllEvents()
end

local function ApplyHidden(uf, state)
    if not state.hidden then return end
    uf:SetAlpha(0)
    if uf.HealthBarsContainer then uf.HealthBarsContainer:SetAlpha(0) end
    local castBar = ns.CastBar(uf)
    if castBar then castBar:SetAlpha(0) end
end

local function RestoreHidden(uf, state)
    if not state.hidden then return end
    state.hidden = nil
    uf:SetAlpha(1)
    if uf.HealthBarsContainer then uf.HealthBarsContainer:SetAlpha(1) end
    local castBar = ns.CastBar(uf)
    if castBar then castBar:SetAlpha(1) end
end

local function ApplyBars(uf, state)
    local p = ns.db.plates
    if p.classicTexture and uf.healthBar then
        uf.healthBar:SetStatusBarTexture(CLASSIC_TEXTURE)
    end
    local container = uf.HealthBarsContainer
    if container and p.healthHeight > 0 then
        local w = state.w
        if not w.heightHooked then
            w.heightHooked = true
            hooksecurefunc(container, "SetHeight", function(self, value)
                if w.enforcing or not state.unit then return end
                local target = ns.db.plates.healthHeight
                if target > 0 and math.abs(value - target) > 0.01 then
                    w.enforcing = true
                    self:SetHeight(target)
                    w.enforcing = false
                end
            end)
        end
        container:SetHeight(p.healthHeight)
    end
    local castBar = ns.CastBar(uf)
    if castBar and castBar.Text then
        castBar.Text:SetAlpha(p.hideCastText and 0 or 1)
    end
end

local function PlaceTarget(state)
    local w = state.w
    local size = ns.db.plates.targetIndicatorSize
    w.target:SetSize(size, size)
    w.target:ClearAllPoints()
    if w.classIcon:IsShown() then
        w.target:SetPoint("BOTTOM", w.classIcon, "TOP", 0, 0)
    else
        w.target:SetPoint("BOTTOM", state.uf.name or state.uf.healthBar, "TOP", 0, 4)
    end
end

local function UpdateTarget()
    if targetState and targetState.w then
        targetState.w.target:Hide()
    end
    targetState = nil
    if not ns.db.plates.targetIndicator then return end
    local plate = C_NamePlate.GetNamePlateForUnit("target")
    local state = plate and plate.UnitFrame and ns.plateStates[plate.UnitFrame]
    if not (state and state.unit and state.w) or state.hidden then return end
    targetState = state
    PlaceTarget(state)
    state.w.target:Show()
end

local function CastInfo(unit)
    local name = UnitCastingInfo(unit)
    if name ~= nil then
        return name, UnitCastingDuration and UnitCastingDuration(unit)
    end
    name = UnitChannelInfo(unit)
    if name ~= nil then
        return name, UnitChannelDuration and UnitChannelDuration(unit)
    end
    return nil
end

function ns.UpdateCastLine(uf, state)
    local w = state.w
    if not (w and w.castLine and state.unit) then return end
    local name, duration = CastInfo(state.unit)
    local castBar = ns.CastBar(uf)
    if name == nil then
        w.castLine:Hide()
        if w.castTicker then
            w.castTicker:Cancel()
            w.castTicker = nil
        end
        if castBar and castBar.Text then castBar.Text:SetAlpha(ns.db.plates.hideCastText and 0 or 1) end
        return
    end
    if castBar and castBar.Text then castBar.Text:SetAlpha(0) end
    local index = state.arenaIndex
    if duration and duration.GetRemainingDuration then
        if index then
            w.castLine:SetFormattedText("%d  %s  %.1fs", index, name, duration:GetRemainingDuration())
        else
            w.castLine:SetFormattedText("%s  %.1fs", name, duration:GetRemainingDuration())
        end
        if not w.castTicker then
            w.castTicker = C_Timer.NewTicker(0.1, function()
                if state.unit then ns.UpdateCastLine(uf, state) end
            end)
        end
    elseif index then
        w.castLine:SetFormattedText("%d  %s", index, name)
    else
        w.castLine:SetText(name)
    end
    w.castLine:Show()
end

local function UpdateName(uf, state)
    local p = ns.db.plates
    local w = state.w
    local name = uf.name
    if not name then return end
    if state.kind == "enemyPlayer" then
        state.arenaIndex = p.arenaId and ns.ArenaIndex(state.unit) or nil
        if w.castId then
            if state.arenaIndex and p.castId then
                local castBar = ns.CastBar(uf)
                local icon = castBar and castBar.Icon
                w.castId:ClearAllPoints()
                if type(icon) == "table" and icon:IsShown() then
                    w.castId:SetPoint("CENTER", icon, "CENTER", 0, 0)
                else
                    w.castId:SetPoint("RIGHT", castBar, "LEFT", -2, 0)
                end
                w.castId:SetText(state.arenaIndex)
                w.castId:Show()
            else
                w.castId:Hide()
            end
        end
        if state.arenaIndex then
            name:SetAlpha(0)
            w.id:SetText(state.arenaIndex)
            w.id:Show()
            if p.arenaSpec then
                w.spec:SetText(SpecName(state.arenaIndex))
                w.spec:Show()
            else
                w.spec:SetText("")
                w.spec:Show()
            end
        else
            name:SetAlpha(1)
            w.id:Hide()
            w.spec:Hide()
        end
    elseif state.kind == "friendlyPlayer" and p.friendlyNameGreen then
        name:SetVertexColor(FRIENDLY_NAME_COLOR[1], FRIENDLY_NAME_COLOR[2], FRIENDLY_NAME_COLOR[3])
    elseif state.kind == "enemyTotem" and state.totemType then
        local color = TOTEM_COLORS[state.totemType]
        name:SetVertexColor(color[1], color[2], color[3])
    end
end

local function UpdateClassIcon(uf, state)
    local p = ns.db.plates
    local w = state.w
    local enemy = state.kind == "enemyPlayer" and p.enemyClassIcon
    local friendly = state.kind == "friendlyPlayer" and p.friendlyClassIcon
    local class = (enemy or friendly) and ns.UnitClassToken(state.unit)
    local coords = class and CLASS_ICON_TCOORDS[class]
    if not coords then
        w.classIcon:Hide()
        return
    end
    local size = enemy and p.enemyClassIconSize or p.friendlyClassIconSize
    w.classIcon:SetTexCoord(unpack(coords))
    w.classIcon:SetSize(size, size)
    w.classIcon:ClearAllPoints()
    if enemy then
        w.classIcon:SetPoint("BOTTOM", uf.healthBar, "TOP", 0, 20)
    else
        w.classIcon:SetPoint("BOTTOM", uf.name or uf.healthBar, "TOP", 0, 2)
    end
    w.classFrame:SetFrameStrata(friendly and "DIALOG" or "MEDIUM")
    w.classIcon:Show()
end

function ns.UpdateTotem(uf, state)
    local p = ns.db.plates
    local w = state.w
    if state.kind ~= "enemyTotem" or not p.totemIndicator then return end
    local kind = TotemType(state.unit)
    if kind == "psyfiend" and state.totemType ~= "psyfiend" and ns.SoundEnabled("psyfiend") and (ns.InArena() or ns.db.sounds.everywhere) then
        ns.PlayVoice("psyfiend")
    end
    state.totemType = kind
    local color = TOTEM_COLORS[kind]
    uf.healthBar:SetStatusBarColor(color[1], color[2], color[3])
    uf.healthBar.r, uf.healthBar.g, uf.healthBar.b = nil, nil, nil
    if uf.name then uf.name:SetVertexColor(color[1], color[2], color[3]) end
    local size = p.totemIconSize
    w.totemIcon:SetSize(size, size)
    local container = EnsureTotemContainer(w)
    if TOTEM_ICONS[kind] then
        w.totemIcon:SetTexture(TOTEM_ICONS[kind])
        w.totemIcon:Show()
        container:Hide()
    else
        w.totemIcon:Hide()
        if container:GetUnit() ~= state.unit then
            container:SetUnit(state.unit)
        end
        container:Show()
    end
end

ns.RegisterPlateModule({
    Add = function(uf, state)
        local p = ns.db.plates
        local w = Ensure(uf, state)
        HideAll(w)
        if state.kind == "self" then return end
        state.hidden = state.kind == "enemyPet" and p.hideNonHunterPets and ns.IsNonHunterPet(state.unit) or nil
        if state.hidden then
            ApplyHidden(uf, state)
            return
        end
        ApplyBars(uf, state)
        if p.castLine and state.kind == "enemyPlayer" and w.castLine then
            for _, event in ipairs({ "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_STOP", "UNIT_SPELLCAST_EMPOWER_START", "UNIT_SPELLCAST_EMPOWER_STOP" }) do
                w.events:RegisterUnitEvent(event, state.unit)
            end
        end
        if p.healthText and ENEMY_KINDS[state.kind] then
            w.events:RegisterUnitEvent("UNIT_HEALTH", state.unit)
            w.events:RegisterUnitEvent("UNIT_MAXHEALTH", state.unit)
            UpdateHealthText(state)
            w.health:Show()
        end
        if state.kind == "enemyTotem" and p.totemIndicator then
            w.events:RegisterUnitEvent("UNIT_SPELLCAST_START", state.unit)
            w.events:RegisterUnitEvent("UNIT_SPELLCAST_CHANNEL_START", state.unit)
            ns.UpdateTotem(uf, state)
            C_Timer.After(0.25, function()
                if state.unit and state.kind == "enemyTotem" then ns.UpdateTotem(uf, state) end
            end)
        end
        UpdateClassIcon(uf, state)
        UpdateName(uf, state)
        if p.castLine and state.kind == "enemyPlayer" then ns.UpdateCastLine(uf, state) end
        if C_NamePlate.GetNamePlateForUnit("target") == state.plate then
            UpdateTarget()
        end
    end,
    Remove = function(uf, state)
        local w = state.w
        if w then HideAll(w) end
        RestoreHidden(uf, state)
        if uf.name then
            uf.name:SetAlpha(1)
            uf.name:SetVertexColor(1, 1, 1)
        end
        if state.totemType and uf.healthBar then
            uf.healthBar.r, uf.healthBar.g, uf.healthBar.b = nil, nil, nil
        end
        if targetState == state then targetState = nil end
        state.arenaIndex = nil
        state.totemType = nil
    end,
    Name = function(uf, state)
        if state.hidden or not state.w then return end
        UpdateName(uf, state)
    end,
    HealthColor = function(uf, state)
        if state.kind == "enemyTotem" and state.totemType and not state.hidden then
            local color = TOTEM_COLORS[state.totemType]
            uf.healthBar:SetStatusBarColor(color[1], color[2], color[3])
            uf.healthBar.r, uf.healthBar.g, uf.healthBar.b = nil, nil, nil
        end
    end,
    Reset = function(uf, state)
        if state.hidden then
            ApplyHidden(uf, state)
        end
    end,
})

ns.On("PLAYER_TARGET_CHANGED", UpdateTarget)
