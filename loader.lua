-- MAXI HUB | Universal loader
-- Install as loader.lua in the root of kotMa0s1n/MAXI_HUB.
local VERSION = "2.1"
local RAW = "https://raw.githubusercontent.com/kotMa0s1n/MAXI_HUB/main/"
local CDN = "https://cdn.jsdelivr.net/gh/kotMa0s1n/MAXI_HUB@main/"
local ZERO_LINE = "https://raw.githubusercontent.com/kotMa0s1n/MAXI_HUB/refs/heads/main/Zero-Line/Zero-Line.lua"
local PREFIX = "[MAXI HUB " .. VERSION .. "] "

-- Custom square card images. Use the card title from Games or Universal.
-- Paste a direct HTTPS image URL, a Roblox image URI or a file in HUB/icons.
-- Remove a line to use its original catalog image.
local ICONS = {
    ["Zero Line"] = "https://tr.rbxcdn.com/180DAY-b4eb534804d451d3039257bb09d793a4/768/432/Image/Webp/noFilter",
    ["British Railway"] = "https://tr.rbxcdn.com/180DAY-125445a32fd17dfa65ef8a5c03909c54/768/432/Image/Webp/noFilter",
    ["Dragon Adventures"] = "https://tr.rbxcdn.com/180DAY-4d1f4a28803e296a1795d1e3b02ed092/768/432/Image/Webp/noFilter",
	["Stepford County Railway"] = "https://tr.rbxcdn.com/180DAY-fd6e4e00a55759af453ffd0c7d64c7be/768/432/Image/Webp/noFilter",
}

-- One entry per game. The same records drive both automatic routing and the picker.
local games = {
    {
        name = "British Railway", path = "BR/loader.lua",
        places = {10082031223}, gui = "railway",
        short = "Autopilot, doors, AWS, auto next route", icon = "br.png",
    },
    {
        name = "Stepford County Railway", path = "SCR/loader.lua",
        places = {696347899, 7049848150, 3647330858}, gui = "drive",
        short = "Autopilot, doors, AWS, auto next leg", icon = "scr.png",
    },
    {
        name = "Dragon Adventures",
        url = "https://raw.githubusercontent.com/kotMa0s1n/maxi-hub/master/loader.lua",
        places = {2668101271}, short = "AFK trees, stones, auto-sell", icon = "farm.png",
    },
    {
        name = "Zero Line", url = ZERO_LINE, path = "Zero-Line/Zero-Line.lua",
        places = {132631375778013}, universe = 10772119043,
        short = "DroneScope | Visuals, Assist, World, Style",
    },
}

local byPlace, byUniverse, byGui = {}, {}, {}
for _, entry in ipairs(games) do
    for _, id in ipairs(entry.places) do
        assert(not byPlace[id], PREFIX .. "Duplicate PlaceId " .. tostring(id))
        byPlace[id] = entry
    end
    if entry.universe then byUniverse[entry.universe] = entry end
    if entry.gui then byGui[entry.gui] = entry end
end

local env = type(getgenv) == "function" and getgenv() or _G
env.MaxiHubUniversalVersion = VERSION
env.MaxiHubSkipKey = true

local function detect()
    local known = byPlace[tonumber(game.PlaceId)] or byUniverse[tonumber(game.GameId)]
    if known then return known end
    local player = game:GetService("Players").LocalPlayer
    local pg = player and player:FindFirstChild("PlayerGui")
    if not pg then return nil end
    local ui = pg:FindFirstChild("UI")
    if ui and (ui:FindFirstChild("Drive") or ui:FindFirstChild("Spawn") or ui:FindFirstChild("RoutePicker")) then
        return byGui.railway
    end
    if pg:FindFirstChild("DriveGui") then return byGui.drive end
    return nil
end

local function sources(entry)
    local urls = {}
    if entry.url then urls[#urls + 1] = entry.url end
    if entry.path then
        urls[#urls + 1] = RAW .. entry.path
        urls[#urls + 1] = CDN .. entry.path
    end
    return urls
end

local function clean(body)
    if type(body) ~= "string" then return nil, "no response body" end
    body = body:gsub("^\239\187\191", "")
    if not body:find("%S") then return nil, "empty response" end
    local head = body:sub(1, 256):lower():gsub("^%s+", "")
    if head:sub(1, 1) == "<" then return nil, "received markup instead of source" end
    if head:match("^%d%d%d:%s") or head:match("^bad gateway") or head:match("^not found") then
        return nil, "HTTP error page"
    end
    return body
end

local requestFn = (type(syn) == "table" and syn.request) or request or http_request
local function download(url)
    local ok, body = pcall(function() return game:HttpGet(url, true) end)
    local reason
    if ok then
        local text, problem = clean(body)
        if text then return text end
        reason = problem
    else
        reason = tostring(body)
    end
    if type(requestFn) ~= "function" then return nil, reason end
    local sent, response = pcall(requestFn, {Url = url, Method = "GET"})
    if not sent or type(response) ~= "table" then return nil, reason end
    local status = tonumber(response.StatusCode or response.Status)
    if response.Success == false or (status and (status < 200 or status >= 300)) then
        return nil, "HTTP " .. tostring(status or "request failed")
    end
    return clean(response.Body)
end

-- Validate each mirror before choosing it. Only retry before code starts running.
local function fetch(entry, parse)
    local failures = {}
    local token = tostring(os.time()) .. "-" .. tostring(math.random(1000, 9999))
    for _, url in ipairs(sources(entry)) do
        local separator = url:find("?", 1, true) and "&" or "?"
        local body, problem = download(url .. separator .. "v=" .. token)
        if body then
            local ok, value, err = pcall(parse, body)
            if ok and value then return value end
            problem = ok and err or value
        end
        failures[#failures + 1] = url .. " - " .. tostring(problem or "invalid content")
    end
    return nil, table.concat(failures, "\n")
end

local function compile(entry)
    local name = "@" .. (entry.path or entry.name)
    return fetch(entry, function(body) return loadstring(body, name) end)
end

local function normalize(name)
    return (tostring(name or ""):lower():gsub("[%s_%-]", ""))
end

local customIcons = {}
for name, image in pairs(ICONS) do customIcons[normalize(name)] = image end

local function setCardIcon(item, entry)
    local src = customIcons[normalize(item.name)]
    if not src or src == "" then src = item.icon end
    if type(src) ~= "string" or src == "" then src = entry and entry.icon end
    if type(src) == "string" and src ~= "" then
        src = src:match("^%s*(.-)%s*$")
        if not src:find("://", 1, true) then src = RAW .. "HUB/icons/" .. src end
        item.icon = src
    end
    if entry and not item.iconFallback then
        item.iconFallback = ("rbxthumb://type=GameThumbnail&id=%.0f&w=768&h=432"):format(entry.places[1])
    end
end

local function catalog()
    local http = game:GetService("HttpService")
    local data, err = fetch({path = "HUB/scripts.json"}, function(body)
        local result = http:JSONDecode(body)
        if type(result) == "table" and type(result.games) == "table" then return result end
        return nil, "missing games list"
    end)
    if not data then
        warn(PREFIX .. "Using the built-in game list.\n" .. err)
        data = {games = {}}
    end

    -- Keep custom descriptions, icons, unknown games and universal tools.
    local merged, seen, known = {}, {}, {}
    for _, entry in ipairs(games) do known[normalize(entry.name)] = entry end
    local function append(item)
        if type(item) ~= "table" or type(item.name) ~= "string" then return end
        local key = normalize(item.name)
        local entry = known[key]
        if entry then
            if seen[entry] then return end
            seen[entry] = true
            item.name = entry.name
            if entry.url == ZERO_LINE or type(item.url) ~= "string" or item.url == "" then
                item.url = entry.url or RAW .. entry.path
            end
            item.short = item.short or entry.short
        end
        setCardIcon(item, entry)
        if type(item.url) == "string" and item.url ~= "" then merged[#merged + 1] = item end
    end
    for _, item in ipairs(data.games) do append(item) end
    for _, entry in ipairs(games) do append({name = entry.name}) end
    data.games = merged
    if type(data.universal) == "table" then
        for _, item in ipairs(data.universal) do
            if type(item) == "table" then setCardIcon(item) end
        end
    end
    return data
end

local function showPicker()
    local ui, uiError = compile({path = "HUB/maxi-hub-ui.lua"})
    if not ui then
        local backup, err = compile({path = "BR/maxi-hub-ui.lua"})
        if not backup then return false, uiError .. "\n" .. err end
        ui = backup
    end
    local hub, err = compile({path = "HUB/hub.lua"})
    if not hub then return false, err end
    local ok, library = pcall(ui)
    if not ok then return false, "UI initialization failed. " .. tostring(library) end
    if type(library) ~= "table" or type(library.create) ~= "function" then
        return false, "The UI library did not return a create function."
    end
    env._MaxiHubUILibrary = library
    env.MaxiHubScriptCatalog = catalog()
    return pcall(hub)
end

local function main()
    if type(loadstring) ~= "function" then
        warn(PREFIX .. "This environment does not provide loadstring.")
        return
    end
    local entry = detect()
    if not entry and not game:IsLoaded() then
        game.Loaded:Wait()
        entry = detect()
    end
    if entry then
        local chunk, problem = compile(entry)
        if chunk then
            print(PREFIX .. "Starting " .. entry.name)
            local success, runtimeError = pcall(chunk)
            if not success then
                warn(PREFIX .. entry.name .. " stopped during execution. " .. tostring(runtimeError))
            end
            return
        end
        warn(PREFIX .. entry.name .. " could not load. Opening Games.\n" .. problem)
    end
    local opened, problem = showPicker()
    if not opened then warn(PREFIX .. "Could not open Games. " .. tostring(problem)) end
end

local success, problem = pcall(main)
if not success then warn(PREFIX .. tostring(problem)) end
