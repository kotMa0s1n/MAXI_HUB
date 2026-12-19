-- Replace only the filename to try another layout.
local UI = loadstring(game:HttpGet("https://raw.githubusercontent.com/kotMa0s1n/MAXI_HUB/maxi-ui/UI/MaxiUI.lua"))()
local window = UI:CreateWindow({Title = "My Script", Id = "MyScript"})
local tab = window:Tab({Title = "Main"})

tab:Button({
    Title = "Click me",
    Callback = function()
        window:Notify({Title = "My Script", Content = "It works!"})
    end,
})

tab:Toggle({
    Title = "Enabled",
    Default = false,
    Callback = function(state)
        print("Enabled", state)
    end,
})
