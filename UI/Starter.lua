-- For Studio, use examples/Minimal.client.lua instead.
local UI = loadstring(game:HttpGet("https://raw.githubusercontent.com/kotMa0s1n/MAXI_HUB/maxi-ui/UI/MaxiUI.lua"))()
local window = UI:CreateWindow({GameName = "My game", Id = "MyGame"})
local home = window:Tab({Title = "Home", Icon = "home"})
local count = 0
local rounds = home:Stat({Title = "Rounds", Value = count})

local function setRounds(value)
    count = value
    rounds:Set(value)
end

home:ButtonRow({
    {Text = "Next round", Callback = function() setRounds(count + 1) end},
    {Text = "Reset", Callback = function() setRounds(0) end},
})
return window
