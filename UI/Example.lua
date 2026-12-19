-- Only this line picks a library. Replace MaxiUI.lua with MaxiUI_Top.lua or MaxiUI_Compact.lua.
local UI = loadstring(game:HttpGet("https://raw.githubusercontent.com/kotMa0s1n/MAXI_HUB/maxi-ui/UI/MaxiUI.lua"))()

-- In Roblox Studio replace the line above with the following line, without the two dashes.
-- local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("MaxiUI"))

local window = UI:CreateWindow({
    Title = "My Project",
    Author = "by kotMa0s1n",
    Id = "MyProject",
    Icon = "layers",
    Profile = true,
    Transparency = 0.16,
    SoundVolume = 0.22,
    ToggleKey = Enum.KeyCode.RightShift,
})

local main = window:Tab({Title = "Home", Icon = "home"})
local settings = window:Tab({Title = "Settings", Icon = "settings"})

main:Section({Title = "Quick actions"})
local clicks = 0
local counter = main:Paragraph({Title = "Clicks: 0", Desc = "Use the button below to update the counter."})
main:Button({
    Title = "Add one", Icon = "plus",
    Callback = function()
        clicks = clicks + 1
        counter:SetTitle("Clicks: " .. clicks)
    end,
})
local show = main:Toggle({
    Title = "Show counter",
    Value = true,
    Callback = function(enabled)
        counter:SetVisible(enabled)
    end,
})
main:Button({
    Title = "Reset",
    Callback = function()
        clicks = 0
        counter:SetTitle("Clicks: 0")
        show:Set(true)
        window:Notify({Title = "Home", Content = "Counter reset."})
    end,
})

settings:Section("Preferences")
settings:Slider({
    Title = "UI volume", Step = 1, Suffix = "%",
    Value = {Min = 0, Max = 100, Default = 22},
    Callback = function(value) window:SetSoundVolume(value / 100) end,
})
settings:Button({
    Title = "Test notification",
    Callback = function()
        window:Notify({Title = "MaxiUI", Content = "This is a sample message."})
    end,
})
settings:Slider({
    Title = "Background transparency", Step = 1, Suffix = "%",
    Value = {Min = 0, Max = 50, Default = 16},
    Callback = function(value) window:SetTransparency(value / 100) end,
})
settings:Dropdown({
    Title = "Quality", Values = {"Low", "Medium", "High"}, Value = "Medium",
    Callback = function(value) print("Quality", value) end,
})
settings:Input({
    Title = "Window title", Placeholder = "Enter a new title",
    Callback = function(value)
        if value ~= "" then window:SetTitle(value) end
    end,
})
settings:Colorpicker({
    Title = "Sample color", Default = Color3.fromRGB(102, 225, 185),
    Callback = function(color) print("Color", color:ToHex()) end,
})
settings:Button({Title = "Close window", Icon = "close", Callback = function() window:Destroy() end})
window:OnDestroy(function() print("Window closed") end)
