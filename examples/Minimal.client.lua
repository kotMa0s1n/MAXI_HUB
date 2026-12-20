local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("MaxiUI"))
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
