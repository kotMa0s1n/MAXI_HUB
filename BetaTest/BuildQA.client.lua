-- LocalScript in StarterPlayerScripts, paired with Settings.server.lua.
local storage = game:GetService("ReplicatedStorage")
local remote = storage:WaitForChild("MaxiLoad",10)
if not remote then return end
storage:WaitForChild("MaxiChanged")
local settings = require(storage:WaitForChild("MaxiSettings"))
local ui = require(storage:WaitForChild("MaxiUI"))
local players = game:GetService("Players")
local me = players.LocalPlayer
local win,state,bind = settings.window(ui,remote,"BuildQA",{GameName="Build QA",AimKey=false})
if not win then return warn("Build QA preferences unavailable") end
local tab = win:Tab({Title="Build QA",Icon="home"})
tab:Section("Teams")
bind(tab,"Toggle","allies",{Title="Allies"})
bind(tab,"Toggle","enemies",{Title="Opponents"})
tab:Section("PlayerBuilds")
bind(tab,"Toggle","buildings",{Title="Show HP"})
bind(tab,"Slider","distance",{Title="Distance (studs)",Min=20,Max=1000,Step=1})
tab:Section("Local preview only")
local stats = {}
for _,key in ipairs({"KOs","WOs"}) do
    stats[key] = tab:Stat({Title=key,Value="-"})
    bind(tab,"Input",key,{ShowTitle=true,Title=key.." preview (0–999999)"})
    bind(tab,"Toggle","lock"..key,{Title="Freeze "..key.." preview"})
end
tab:Select()

local effects = Instance.new("Folder")
effects.Name = "BuildQADisplay"
effects.Parent = workspace
win:OnDestroy(function() effects:Destroy() end)
local marked,labels = {},{}
local function prune(items,seen)
    for object,gui in pairs(items) do
        if not seen[object] then gui:Destroy() items[object] = nil end
    end
end
local function teams()
    local seen = {}
    for _,other in ipairs(players:GetPlayers()) do
        local char = other.Character
        local ally = not me.Neutral and not other.Neutral and me.Team ~= nil and me.Team == other.Team
        if other ~= me and char and state[ally and "allies" or "enemies"] then
            seen[char] = true
            local marker = marked[char]
            if not marker then
                marker = Instance.new("Highlight")
                marker.Adornee = char
                marker.FillTransparency = 0.5
                marker.DepthMode = Enum.HighlightDepthMode.Occluded
                marker.Parent = effects
                marked[char] = marker
            end
            marker.FillColor = other.TeamColor.Color
            marker.OutlineColor = marker.FillColor
        end
    end
    prune(marked,seen)
end

local function buildings()
    local folder = workspace:FindFirstChild("PlayerBuilds")
    local camera = workspace.CurrentCamera
    local seen = {}
    if state.buildings and folder and camera then
        for _,build in ipairs(folder:GetChildren()) do
            local hp = build:GetAttribute("Healt")
            if hp == nil then hp = build:GetAttribute("Health") end
            local part = build:IsA("BasePart") and build or build:FindFirstChildWhichIsA("BasePart",true)
            if part and type(hp) == "number" and (part.Position-camera.CFrame.Position).Magnitude <= state.distance then
                seen[build] = true
                local gui = labels[build]
                if not gui then
                    gui = Instance.new("BillboardGui")
                    gui.Size = UDim2.fromOffset(100,24)
                    gui.StudsOffsetWorldSpace = Vector3.new(0,2,0)
                    local text = Instance.new("TextLabel")
                    text.Size = UDim2.fromScale(1,1)
                    text.BackgroundTransparency = 1
                    text.TextColor3 = Color3.new(1,1,1)
                    text.TextStrokeTransparency = 0.2
                    text.TextSize = 16
                    text.Parent = gui
                    gui.Parent = effects
                    labels[build] = gui
                end
                gui.Adornee = part
                gui.TextLabel.Text = tostring(hp)
            end
        end
    end
    prune(labels,seen)
end

while not win.Destroyed and win.Gui.Parent do
    teams()
    buildings()
    local board = me:FindFirstChild("leaderstats")
    for key,cell in pairs(stats) do
        local real = board and board:FindFirstChild(key)
        cell:Set(state["lock"..key] and state[key] or (real and real.Value or "-"))
    end
    task.wait(0.25)
end
effects:Destroy()
