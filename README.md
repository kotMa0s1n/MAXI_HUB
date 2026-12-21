<p align="center">
  <img src="./docs/assets/maxi-hub.webp" width="680" alt="MAXI HUB">
</p>

<h1 align="center">MaxiUI 1.6.6</h1>
<p align="center">
  A Roblox client UI library for desktop and touch. Build a dashboard, add live counters and open independent tool panels from one Lua module.
</p>
<p align="center">
  <a href="./dist/MAXI_HUB_Test.lua"><b>Try the demo</b></a> &nbsp; · &nbsp;
  <a href="./UI/README.md"><b>Developer guide</b></a> &nbsp; · &nbsp;
  <a href="./docs/Tools.md">Controls</a> &nbsp; · &nbsp;
  <a href="./tests/README.md">Tests</a> &nbsp; · &nbsp;
  <a href="https://discord.gg/CYJ26HW6BU">Discord</a>
</p>

## Try it in Studio

1. Open a place you control. Add a **LocalScript** to **StarterPlayer → StarterPlayerScripts**.
2. Paste [the single-file demo](./dist/MAXI_HUB_Test.lua) into it and press **Play**.
3. In **Home**, press **Next round**. Balance should change from **$1,250** to **$1,300** and Round from **01** to **02**.
4. Open **Session window**. Try **Double reward**, then drag each window by its lower-right corner. Both balances stay in sync as the windows resize independently.

The demo keeps its values in memory. It never writes to the game's economy. Press **Right Shift** to hide or restore the dashboard. On touch, tap the minus icon and then **MAXI HUB**.

## Use it in your game

Copy [MaxiUI.lua](./UI/MaxiUI.lua) into a **ModuleScript** named `MaxiUI` under **ReplicatedStorage**. Start a fresh **LocalScript** in **StarterPlayerScripts** with the following code.

```lua
local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("MaxiUI"))
local window = UI:CreateWindow({GameName = "My game", Id = "MyGame"})
local home = window:Tab({Title = "Home", Icon = "home"})
local score = home:Stat({Title = "Score", Value = 0})

home:ButtonRow({
    {Text = "Add point", Callback = function() score:Set(tonumber(score:Get()) + 1) end},
    {Text = "Reset", Callback = function() score:Set(0) end},
})
```

[Minimal project](./examples/Minimal.client.lua) &nbsp; · &nbsp; [Full dashboard](./examples/Starter.client.lua) &nbsp; · &nbsp; [Live game data](./UI/README.md#connect-a-live-value)

## Choose a layout

Every module supports all three layouts. Set `Layout` in `CreateWindow` or use the matching file to select a default.

| Layout | Desktop size | Navigation | Module |
| --- | ---: | --- | --- |
| **Sidebar** | 594 × 418 | Left · mint | [MaxiUI.lua](./UI/MaxiUI.lua) |
| **Top** | 590 × 430 | Top · violet | [MaxiUI_Top.lua](./UI/MaxiUI_Top.lua) |
| **Compact** | 438 × 345 | Bottom · blue | [MaxiUI_Compact.lua](./UI/MaxiUI_Compact.lua) |

On touch screens, navigation moves to the top. Standard rows use 36 pixels on desktop and 44 on touch. Resizing changes the available space while keeping the font and control heights steady. Very small screens can scale down to fit the minimum window.

## What's in 1.6

- **Live values** display one or two read-only stats per row. Pair them with a row of actions.
- **Floating panels** have independent positions, resize handles and close buttons.
- **Tools** includes FreeCam, input display, movement, mouse options and a configurable Aim shortcut. Built-in tools start off.
- **Profile** shows the MAXI cat in every layout. Tap it to play a meow when local media and sound are available.
- **Restore 3D** stays visible when the window is minimized. Press **F8** or open the Roblox menu to resume rendering.
- **Anonymous** replaces the hub profile with the MAXI logo and names. **Credits** keeps the community link separate from settings.

See [the controls guide](./docs/Tools.md) for key bindings, client restrictions and optional integrations. For a smaller test, run [FreeCam](./dist/FreeCam_Test.lua), [Keys](./dist/Keys_Test.lua) or [Anti-AFK](./dist/AntiAFK_Test.lua) on its own.

## Build and test

From the repository root on the `maxi-ui` branch, use Python 3 and Lua 5.4.

```sh
python3 tools/build.py
sh tools/check.sh
```

The check compares generated files with source, parses complete Lua files and runs the layouts and interaction tests against simulated Roblox services. Use the [Studio and device checklist](./tests/README.md) to verify rendering, input and permissions.

| Directory | Contents |
| --- | --- |
| [UI](./UI/) | Generated library files, compatibility examples and API guide |
| [examples](./examples/) | Editable Studio scripts |
| [dist](./dist/) | Self-contained demos |
| [src](./src/) · [Universal](./Universal/) | Interface source and tool controllers |
| [tools](./tools/) · [tests](./tests/) | Build script and offline checks |

## Publishing changes

This branch is dedicated to **MaxiUI**. Publish library source, built-in controllers, generated modules, demo projects, tests and documentation here. The previews in `dist` exercise the library’s own components.

Publish every new game script and standalone tool on [**main**](https://github.com/kotMa0s1n/MAXI_HUB/tree/main), including scripts that use MaxiUI. The launcher, picker and game catalog also live there. Publish changes to each branch separately. If a game embeds a copy of MaxiUI, rebuild that game script on `main` to pick up the update.

<p align="center">
  <a href="./docs/assets/maxi-hub.webp">Brand artwork</a> &nbsp; · &nbsp;
  <a href="./docs/assets/maxi-backdrop.webp">Clean background</a> &nbsp; · &nbsp;
  <a href="./docs/Changelog.md">Release notes</a>
</p>
