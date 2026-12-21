# MaxiUI · Developer guide

[Overview](../README.md) · [Examples](../examples/) · [Tools](../docs/Tools.md) · [Tests](../tests/README.md)

## Install

In Studio, put [MaxiUI.lua](./MaxiUI.lua) in a ModuleScript named `MaxiUI` in ReplicatedStorage. Use a LocalScript in StarterPlayerScripts for the calling code. The module returns the library when required. The first call to `CreateWindow` builds the interface.

```lua
local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("MaxiUI"))
local window = UI:CreateWindow({
    Id = "RoundDashboard",
    GameName = "Training Grounds",
    Layout = "Sidebar",
    ToggleKey = Enum.KeyCode.RightShift,
    AimKey = false,
    Sounds = {Enabled = true, Volume = 0.22},
})
local home = window:Tab({Title = "Home", Icon = "home"})
```

Use a unique `Id` for each simultaneous window. Reusing the ID replaces the previous GUI. `GameName` appears next to the MAXI HUB logo. The older `Title` field also works. The library places Tools and Credits after your tabs.

<details>
<summary>Existing raw URL integrations</summary>

The original files stay at the same paths. [Starter.lua](./Starter.lua) and [Example.lua](./Example.lua) are compatibility examples for clients with HTTP and dynamic Lua loading enabled. They fetch the current branch version when run. Use the ModuleScript above in Studio. For repeatable builds, vendor a reviewed file or replace the branch name in the URL with a specific commit SHA.

- [Sidebar](https://raw.githubusercontent.com/kotMa0s1n/MAXI_HUB/maxi-ui/UI/MaxiUI.lua)
- [Top](https://raw.githubusercontent.com/kotMa0s1n/MAXI_HUB/maxi-ui/UI/MaxiUI_Top.lua)
- [Compact](https://raw.githubusercontent.com/kotMa0s1n/MAXI_HUB/maxi-ui/UI/MaxiUI_Compact.lua)

</details>

## Connect a live value

Add this after creating `home`. The example assumes your game creates a numeric `leaderstats.Money` value for the local player. Change the names to match your own data model.

```lua
local player = game:GetService("Players").LocalPlayer
local money = player:WaitForChild("leaderstats"):WaitForChild("Money")
local cells = home:StatRow({
    {Title = "Balance", Value = "$0"},
    {Title = "Round", Value = "01", Color = Color3.fromHex("#94BEFF")},
})
local function refresh()
    cells[1]:Set("$" .. tostring(money.Value))
end
local link = money:GetPropertyChangedSignal("Value"):Connect(refresh)
window:OnDestroy(function() link:Disconnect() end)
refresh()
```

Each stat is a read-only label. Use `Set` or `SetText` to change the value, `SetTitle` to rename it and `SetColor` to change its value color. `Get()` returns the displayed **string**. Keep the underlying game data in your own model.

## Add a panel and two actions

```lua
local panel = window:Panel({Title = "Session", Width = 340, Height = 200})
local status = panel:Stat({Title = "State", Value = "Ready"})
local buttons = home:ButtonRow({
    {Text = "Session", Panel = panel},
    {Text = "Reset", Callback = function() status:Set("Ready") end},
})
buttons[1]:SetStyle({Background = Color3.fromHex("#185449"), Radius = 9})
panel:TextButton({Text = "Close", Callback = function() panel:Close() end})
```

Use `Stat` or `TextButton` for a single full-width cell. `StatRow` and `ButtonRow` accept one or two entries and return an indexed list of handles. A button can open a panel with `Panel` or run a `Callback`. Change its label with `SetText` and its appearance with `SetStyle`. Available fields include Background, Color, Border, Size, Font, Align, Radius and Transparency.

Floating panels support `Open()`, `Close()`, `ToggleWindow()`, `SetTitle(text)` and `SetSize(width, height)`. Below 680 pixels of available width, opening a panel closes the other floating panels.

## Group related settings

```lua
local options = home:Group({
    Title = "Round alerts",
    Callback = function(enabled)
        print("Alerts enabled", enabled)
    end,
})
options:Button({
    Title = "Preview alert",
    Callback = function()
        window:Notify({Title = "Next round", Content = "Starting in 10 seconds"})
    end,
})
```

The arrow opens the settings. The master switch enables their callbacks. `Expand(true)` opens the group, `SetEnabled(true)` enables it and `Run(fn, ...)` runs a function while enabled. Disconnect any listeners you create when the group turns off or the window is destroyed.

## Control reference

| Method | Common options | Callback value |
| --- | --- | --- |
| `Section`, `Paragraph` | Section name or paragraph with Title and Desc | Display only |
| `Button` | Title, Desc, Icon | Click |
| `Toggle` | Title, Default | Boolean |
| `Slider` | Title, Min, Max, Step, Default, Suffix | Number |
| `Dropdown` | Title, Values, Default | Selected option |
| `Input` | Placeholder, Value, ShowTitle | Text on focus loss |
| `Colorpicker` | Title, Default | Color3 |

For value controls, `Get()` reads the value and `Set(value)` updates it. Use `Set(value, false)` to synchronize another control without firing its callback. Standard control rows support `Lock()`, `Unlock()`, `SetTitle(text)`, `SetVisible(bool)` and `Destroy()`.

## Window reference

| Task | Methods |
| --- | --- |
| Navigate | `home:Select()`, `window:SelectTab(1)`, `window.Tools:Select()` |
| Show or hide | `Open()`, `Close()`, `Toggle()` |
| Resize | `SetSize(width, height)`, `ResetSize()` |
| Customize | `SetGameName(text)`, `SetAnonymous(bool)`, `SetTransparency(0.02)` |
| Sound | `SetSoundsEnabled(bool)`, `SetSoundVolume(0.22)` |
| Shortcuts | `SetAimKey(Enum.KeyCode.G)`, `GetAimKey()`, `SetAimKey(false)` |
| End a session | `OnDestroy(fn)`, `Destroy()` |

All layouts use the same cat portrait. When local assets are supported, the library caches the embedded picture and sound as `MAXI_Kitten_162.png` and `MAXI_Meow_1220.mp3`. Tapping the picture plays the sound. Without those APIs, the profile uses a small pixel preview and a text response. No player thumbnail is requested.

Windows use a high `DisplayOrder` in PlayerGui by default. Pass a custom value to coordinate with other game windows. Roblox system menus remain separate. Opening the Roblox menu while 3D is paused resumes rendering.

Set `Anonymous = true` to show the branded card from startup. Set `Profile = false` to omit the card. Hiding a window keeps its tools running. Call `window:Destroy()` to unload. Save preferences in your own project if you want them to persist between sessions.
