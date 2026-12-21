-- MAXI HUB | Universal loader
-- Install as loader.lua in the root of kotMa0s1n/MAXI_HUB.
local VERSION = "3.0"
local RAW = "https://raw.githubusercontent.com/kotMa0s1n/MAXI_HUB/main/"
local CDN = "https://cdn.jsdelivr.net/gh/kotMa0s1n/MAXI_HUB@main/"
local PREFIX = "[MAXI HUB " .. VERSION .. "] "
local mode = ...
local byPlace, byUniverse, byGui = {}, {}, {}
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
    local urls = entry.mirrors or {}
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

local function catalog()
    return fetch({path="HUB/scripts.json"},function(body)
        local data=game:GetService("HttpService"):JSONDecode(body)
        local places,universes,markers={},{},{}
        local function claim(map,key,entry)
            assert(not map[key],"Duplicate route "..tostring(key))
            map[key]=entry
        end
        local function id(value)
            local number=tonumber(value)
            assert(number and number>0 and number%1==0 and number<=9007199254740991,"Invalid Roblox ID")
            return number
        end
        local function array(items)
            assert(type(items)=="table","Expected an array")
            for k in pairs(items) do assert(type(k)=="number" and k>=1 and k<=#items,"Invalid array") end
        end
        for _,group in ipairs({"games","universal"}) do
            local entries=data[group]
            array(entries)
            for _,e in ipairs(entries) do
                assert(type(e.name)=="string" and e.name:find("%S"),"Missing title")
                assert(not e.mirrors and (e.path~=nil)~=(e.url~=nil),"Use path or url for "..e.name)
                if e.path then
                    assert(type(e.path)=="string" and e.path:match("^[%w_./%-]+$") and not e.path:find("..",1,true)
                        and e.path:sub(1,1)~="/" and e.path~="loader.lua" and e.path~="HUB/hub.lua","Invalid path for "..e.name)
                else
                    assert(type(e.url)=="string" and e.url:match("^https://[^%s]+$"),"Invalid URL for "..e.name)
                end
                assert(not e.short or type(e.short)=="string","Invalid description")
                if group=="games" then
                    array(e.places or {})
                    for _,place in ipairs(e.places or {}) do claim(places,id(place),e) end
                    if e.universe then claim(universes,id(e.universe),e) end
                    if e.gui then
                        assert(e.gui=="railway" or e.gui=="drive","Unknown GUI marker")
                        claim(markers,e.gui,e)
                    end
                else
                    assert(not (e.places or e.universe or e.gui),"Universal tools are manual only")
                end
            end
        end
        byPlace,byUniverse,byGui=places,universes,markers
        return data
    end)
end

local function launch(entry)
    local chunk,reason=compile(entry)
    if not chunk then return false,reason end
    return pcall(chunk)
end

local function picker(data,match,failure)
    local chunk,reason=compile({name="MaxiUI",mirrors={
        "https://raw.githubusercontent.com/kotMa0s1n/MAXI_HUB/maxi-ui/UI/MaxiUI.lua",
        "https://cdn.jsdelivr.net/gh/kotMa0s1n/MAXI_HUB@maxi-ui/UI/MaxiUI.lua"
    }})
    assert(chunk,reason)
    local ui=chunk()
    assert(type(ui)=="table" and type(ui.CreateWindow)=="function","Invalid MaxiUI module")
    local win=ui:CreateWindow({GameName="Universal Hub",Id="UniversalPicker",Layout="Sidebar"})
    local home=win:Tab({Title="Home",Icon="home"})
    local games=win:Tab({Title="Games",Icon="radar"})
    local tools=win:Tab({Title="Universal",Icon="globe"})
    local function stop()
        if env.MaxiHubPickerStop==stop then env.MaxiHubPickerStop=nil end
        if not win.Destroyed then win:Destroy() end
    end
    env.MaxiHubPickerStop=stop
    local busy=false
    local function start(e)
        if busy or win.Destroyed then return end
        busy=true
        win:Notify({Title=e.name,Content="Loading..."})
        task.defer(function()
            local fn,err=compile(e)
            if win.Destroyed then return end
            if fn then
                win:Close()
                local ok
                ok,err=pcall(fn)
                if ok then stop() return end
                if not win.Destroyed then win:Open() end
            end
            busy=false
            warn(PREFIX..e.name.." | "..tostring(err))
            if not win.Destroyed then win:Notify({Title="Launch failed",Content=e.name.." | Check the console and retry."}) end
        end)
    end
    home:StatRow({{Title="Games",Value=#data.games},{Title="Universal tools",Value=#data.universal}})
    home:Section("Current experience")
    if match then
        home:Button({Title=(failure and "Retry " or "Launch ")..match.name,Desc=match.short,Callback=function() start(match) end})
    else
        home:Paragraph({Title="Manual selection",Desc="No automatic match. Browse games or use a universal tool."})
    end
    home:ButtonRow({{Text="Browse games",Callback=function() games:Select() end},
                    {Text="Universal tools",Callback=function() tools:Select() end}})
    home:Section("Developer")
    local ids=string.format("Place %.0f  /  Universe %.0f",game.PlaceId,game.GameId)
    home:Button({Title="Copy current IDs",Desc=ids,Callback=function()
        local ok=type(setclipboard)=="function" and pcall(setclipboard,ids)
        win:Notify({Title=ok and "Copied" or "Current IDs",Content=ids})
    end})
    home:Button({Title="Copy game template",Desc="JSON for this place. Edit the name and path before adding it to games.",Callback=function()
        local template=string.format([[{
  "name": "My game",
  "short": "What this script does",
  "path": "MyGame/loader.lua",
  "places": [%.0f]
}]],game.PlaceId)
        local ok=type(setclipboard)=="function" and pcall(setclipboard,template)
        if not ok then print(template) end
        win:Notify({Title="Game template",Content=ok and "Copied to clipboard" or "Printed to console"})
    end})
    local function list(tab,entries,hint)
        local rows={}
        local function filter(value)
            local q=value:lower():match("^%s*(.-)%s*$")
            local count=0
            for _,row in ipairs(rows) do
                local show=row.text:find(q,1,true)~=nil
                row.item:SetVisible(show)
                if show then count=count+1 end
            end
            if rows.empty then rows.empty:SetVisible(count==0) end
        end
        local field=tab:Input({Placeholder=hint,Value="",Callback=filter})
        local input=field.Frame:FindFirstChild("Input")
        if input then input:GetPropertyChangedSignal("Text"):Connect(function() filter(input.Text) end) end
        for index,e in ipairs(entries) do
            local item=tab:Button({Title=e.name,Desc=e.short,Icon=e.icon or "arrow",Callback=function() start(e) end})
            rows[index]={text=(e.name.." "..(e.short or "")):lower(),item=item}
            local asset=getcustomasset or getsynasset
            if type(e.icon)=="string" and e.icon:match("^https://") and type(asset)=="function" and type(writefile)=="function" then
                task.spawn(function()
                    pcall(function()
                        local bytes=download(e.icon)
                        if not bytes or #bytes>2500000 or win.Destroyed then return end
                        local ext=bytes:sub(1,4)=="\137PNG" and ".png" or bytes:sub(1,2)=="\255\216" and ".jpg"
                            or bytes:sub(9,12)=="WEBP" and ".webp"
                        if not ext then return end
                        local path="MaxiHubIcon_"..tab.Title.."_"..index..ext
                        writefile(path,bytes)
                        local uri=asset(path)
                        local tile=item.Frame:FindFirstChild("Action")
                        if not uri or not tile or win.Destroyed then return end
                        local image=Instance.new("ImageLabel")
                        image.Size=UDim2.fromScale(1,1)
                        image.BackgroundTransparency=1
                        image.ScaleType=Enum.ScaleType.Crop
                        image.Image=uri
                        image.ZIndex=3
                        image.Parent=tile
                        local corner=Instance.new("UICorner")
                        corner.CornerRadius=UDim.new(0,7)
                        corner.Parent=image
                    end)
                end)
            end
        end
        rows.empty=tab:Paragraph({Title="No matches",Desc="Clear the search or try another word."})
        filter("")
    end
    list(games,data.games,"Search games or features")
    list(tools,data.universal,"Search universal tools")
    home:Select()
    if failure then win:Notify({Title="Automatic launch failed",Content="Retry here or choose another script."}) end
    return win
end

local function main()
    if type(env.MaxiHubPickerStop)=="function" then pcall(env.MaxiHubPickerStop) end
    local data,err=catalog()
    assert(data,err)
    env.MaxiHubScriptCatalog=data
    if not game:IsLoaded() then game.Loaded:Wait() end
    local entry=detect()
    local failed=false
    if entry and mode~="picker" then
        local ok,reason=launch(entry)
        if ok then return end
        failed=true
        warn(PREFIX..entry.name.." | "..tostring(reason))
    end
    return picker(data,entry,failed)
end
local ok,result=pcall(main)
if not ok then warn(PREFIX..tostring(result)) return end
return result
