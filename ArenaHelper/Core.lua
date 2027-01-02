local addonName, ns = ...

ns.name = addonName

local handlers = {}
local initCallbacks = {}
local driver = CreateFrame("Frame")

driver:SetScript("OnEvent", function(_, event, ...)
    for _, fn in ipairs(handlers[event]) do
        fn(event, ...)
    end
end)

function ns.On(event, fn)
    if not handlers[event] then
        handlers[event] = {}
        driver:RegisterEvent(event)
    end
    table.insert(handlers[event], fn)
end

function ns.OnInit(fn)
    table.insert(initCallbacks, fn)
end

function ns.Readable(value)
    if issecretvalue(value) then return nil end
    return value
end

function ns.Log(fmt, ...)
    if not (ns.db and ns.db.debug) then return end
    local count = select("#", ...)
    local args = { ... }
    for i = 1, count do
        args[i] = issecretvalue(args[i]) and "<secret>" or tostring(args[i])
    end
    local log = ArenaHelperDB.log
    table.insert(log, date("%H:%M:%S") .. string.format(" %.2f ", GetTime()) .. string.format(fmt, unpack(args, 1, count)))
    if #log > 3000 then
        table.remove(log, 1)
    end
end

local function Merge(target, defaults)
    for key, value in pairs(defaults) do
        if type(value) == "table" then
            if type(target[key]) ~= "table" then
                target[key] = {}
            end
            Merge(target[key], value)
        elseif target[key] == nil then
            target[key] = value
        end
    end
end

ns.On("ADDON_LOADED", function(_, loaded)
    if loaded ~= addonName then return end
    ArenaHelperDB = ArenaHelperDB or {}
    ArenaHelperDB.profile = ArenaHelperDB.profile or {}
    ArenaHelperDB.log = ArenaHelperDB.log or {}
    Merge(ArenaHelperDB.profile, ns.defaults)
    ns.Migrate(ArenaHelperDB)
    ns.db = ArenaHelperDB.profile
    ns.ApplyLanguage(ns.db.language)
    for _, fn in ipairs(initCallbacks) do
        fn()
    end
    ns.Log("loaded %s", C_AddOns.GetAddOnMetadata(addonName, "Version"))
end)

local function PrintCpu()
    if not (C_AddOnProfiler and C_AddOnProfiler.GetAddOnMetric and Enum.AddOnProfilerMetric) then
        print("|cff33ccffArenaHelper|r: addon profiler unavailable")
        return
    end
    local rows = {}
    for i = 1, C_AddOns.GetNumAddOns() do
        local name = C_AddOns.GetAddOnInfo(i)
        if C_AddOns.IsAddOnLoaded(i) then
            local ok, recent = pcall(C_AddOnProfiler.GetAddOnMetric, name, Enum.AddOnProfilerMetric.RecentAverageTime)
            local _, peak = pcall(C_AddOnProfiler.GetAddOnMetric, name, Enum.AddOnProfilerMetric.PeakTime)
            if ok and type(recent) == "number" then
                table.insert(rows, { name = name, recent = recent, peak = type(peak) == "number" and peak or 0 })
            end
        end
    end
    table.sort(rows, function(a, b) return a.recent > b.recent end)
    print("|cff33ccffArenaHelper|r CPU (recent avg ms / peak ms):")
    for i = 1, math.min(15, #rows) do
        print(string.format("%2d. %-28s %.3f / %.2f", i, rows[i].name, rows[i].recent, rows[i].peak))
        ns.Log("cpu %s %.3f %.2f", rows[i].name, rows[i].recent, rows[i].peak)
    end
end

SLASH_ARENAHELPER1 = "/ah"
SLASH_ARENAHELPER2 = "/arenahelper"
local HELP = {
    { "/ah", "Open settings" },
    { "/ah help", "Show this list" },
    { "/ah test", "Toggle test mode (placeholder icons for layout, auto-off in 2 minutes)" },
    { "/ah debug  /  /ah debug off", "Turn debug log on / off" },
    { "/ah clearlog", "Clear the debug log" },
    { "/ah dump", "Write current nameplate state to the log" },
    { "/ah cpu", "CPU usage of loaded addons" },
}

local function PrintHelp()
    local L = ns.L
    print("|cff33ccffArenaHelper|r " .. (C_AddOns.GetAddOnMetadata(addonName, "Version") or "") .. "  " .. L["commands"] .. ":")
    for _, row in ipairs(HELP) do
        print("  |cffffd100" .. row[1] .. "|r  " .. L[row[2]])
    end
    print("  " .. L["The log is written to SavedVariables/ArenaHelper.lua on /reload or logout."])
end

SlashCmdList.ARENAHELPER = function(msg)
    local cmd, arg = strsplit(" ", strtrim(msg or ""):lower(), 2)
    if cmd == "debug" then
        ns.db.debug = arg ~= "off"
        print("|cff33ccffArenaHelper|r: debug " .. (ns.db.debug and "on" or "off"))
    elseif cmd == "clearlog" or cmd == "clear" then
        wipe(ArenaHelperDB.log)
        print("|cff33ccffArenaHelper|r: log cleared")
    elseif cmd == "cpu" then
        PrintCpu()
    elseif cmd == "test" then
        ns.ToggleTestMode()
    elseif cmd == "dump" then
        if ns.DumpPlates then ns.DumpPlates() end
    elseif cmd == "" then
        ns.OpenSettings()
    else
        PrintHelp()
    end
end
