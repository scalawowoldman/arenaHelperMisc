local _, ns = ...
local L = ns.L

local INDEX = { arena1 = 1, arena2 = 2, arena3 = 3 }
local NUMBERS = { "1", "2", "3" }

local lastSpoken = {}

ns.TTS_VOICES = {}

local function DefaultVoice()
    if C_TTSSettings and C_TTSSettings.GetVoiceOptionID and Enum.TtsVoiceType then
        local ok, id = pcall(C_TTSSettings.GetVoiceOptionID, Enum.TtsVoiceType.Standard)
        if ok and type(id) == "number" then return id end
    end
    return 0
end

local function VoiceID()
    local id = ns.db.castCallout.voice
    if id == nil or id < 0 then return DefaultVoice() end
    return id
end

local function Speak(text, volume)
    if not (C_VoiceChat and C_VoiceChat.SpeakText) then return false end
    local ok, err = pcall(C_VoiceChat.SpeakText, VoiceID(), text, ns.db.castCallout.rate, volume, true)
    if not ok then ns.Log("cast callout speak failed: %s", err) end
    return ok
end

local function OnCast(unit, spellID)
    local c = ns.db.castCallout
    if not c.enabled or not (ns.InArena() or ns.db.sounds.everywhere) then return end
    local index = INDEX[unit]
    if not index or spellID == nil then return end
    local now = GetTime()
    if lastSpoken[unit] and now - lastSpoken[unit] < 0.5 then return end
    lastSpoken[unit] = now
    if not (C_Spell.IsSpellCrowdControl and C_CurveUtil and C_CurveUtil.EvaluateColorValueFromBoolean) then return end
    local isCC = C_Spell.IsSpellCrowdControl(spellID)
    local volume = C_CurveUtil.EvaluateColorValueFromBoolean(isCC, c.volume, 0)
    local name = C_Spell.GetSpellName(spellID)
    if c.number then
        Speak(NUMBERS[index], volume)
    end
    Speak(name, volume)
end

function ns.TestCastCallout()
    local c = ns.db.castCallout
    Speak(NUMBERS[2], c.volume)
    Speak(C_Spell.GetSpellName(360806) or L["Sleep Walk"], c.volume)
end

ns.OnInit(function()
    table.insert(ns.TTS_VOICES, { key = -1, label = L["Game default TTS voice"] })
    if C_VoiceChat and C_VoiceChat.GetTtsVoices then
        local ok, voices = pcall(C_VoiceChat.GetTtsVoices)
        if ok and type(voices) == "table" then
            for _, voice in ipairs(voices) do
                table.insert(ns.TTS_VOICES, { key = voice.voiceID, label = voice.name })
            end
        end
    end
    for i = 1, 3, 2 do
        local watcher = CreateFrame("Frame")
        local second = i + 1 <= 3 and ("arena" .. (i + 1)) or nil
        watcher:RegisterUnitEvent("UNIT_SPELLCAST_START", "arena" .. i, second)
        watcher:RegisterUnitEvent("UNIT_SPELLCAST_CHANNEL_START", "arena" .. i, second)
        watcher:SetScript("OnEvent", function(_, _, unit, _, spellID)
            OnCast(unit, spellID)
        end)
    end
end)
