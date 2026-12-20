<p align="center">
  <img src="./.github/assets/maxi-hub.webp" width="680" alt="MAXI HUB">
</p>

<h1 align="center">MAXI HUB</h1>
<p align="center">
  One launcher for game scripts and standalone tools.
</p>
<p align="center">
  <a href="./loader.lua"><b>Launcher</b></a> &nbsp; · &nbsp;
  <a href="#game-scripts"><b>Game scripts</b></a> &nbsp; · &nbsp;
  <a href="./HUB/scripts.json">Catalog</a> &nbsp; · &nbsp;
  <a href="https://github.com/kotMa0s1n/MAXI_HUB/tree/maxi-ui">MaxiUI</a> &nbsp; · &nbsp;
  <a href="https://discord.gg/CYJ26HW6BU">Discord</a>
</p>

## Quick start

Use [the universal loader](./loader.lua) in a client environment that supports HTTP requests and dynamic Lua loading. Review the [current source](https://raw.githubusercontent.com/kotMa0s1n/MAXI_HUB/main/loader.lua) before running it. The URL follows the latest version on `main`.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/kotMa0s1n/MAXI_HUB/main/loader.lua"))()
```

The launcher checks the current place, experience and supported interface markers. If it finds a match, it starts that game’s script. If detection or loading fails, it opens the game picker. Use the picker to browse games or switch to **Universal** for individual tools.

Building a Roblox Studio interface? Start with the [MaxiUI installation guide](https://github.com/kotMa0s1n/MAXI_HUB/blob/maxi-ui/UI/README.md#install).

## Game scripts

| Game | Launch method | Entry point |
| --- | --- | --- |
| **British Railway** | Automatic or picker | [BR/loader.lua](./BR/loader.lua) |
| **Stepford County Railway** | Automatic or picker | [SCR/loader.lua](./SCR/loader.lua) |
| **Zero Line** | Automatic or picker | [Zero-Line/Zero-Line.lua](./Zero-Line/Zero-Line.lua) |
| **El Paso BR** | Picker | [el-paso-br/loader.lua](./el-paso-br/loader.lua) |
| **Dragon Adventures** | Automatic or picker | [Farm loader · external repository](https://github.com/kotMa0s1n/maxi-hub/blob/master/loader.lua) |

The **MAXI HUB Farm** catalog entry and **Dragon Adventures** share a loader. The picker combines [catalog entries](./HUB/scripts.json) with routes in [loader.lua](./loader.lua), so some games appear through the launcher even when their names are missing from the JSON file.

## Universal tools

Browse the [tool catalog](./HUB/scripts.json) for the current entry points. Some tools load from separate repositories.

| Category | Tools |
| --- | --- |
| Camera and playback | Freecam, Rewind player |
| Input and display | UI Keyboard, 3D Render |
| Session and character | Anti AFK, Inviz |
| Utilities | UNC Check, Infinite Yield, Dex Explorer |

## Where to publish changes

| Branch | What belongs here |
| --- | --- |
| [**main**](https://github.com/kotMa0s1n/MAXI_HUB/tree/main) | All new game scripts and standalone tools, the launcher, game picker, catalog and icons |
| [**maxi-ui**](https://github.com/kotMa0s1n/MAXI_HUB/tree/maxi-ui) | The shared MaxiUI library, its built-in controllers, examples, previews, tests, build tools and documentation |

A game script that uses MaxiUI still belongs on `main`. Keep the library on `maxi-ui` and reference its [published module](https://raw.githubusercontent.com/kotMa0s1n/MAXI_HUB/maxi-ui/UI/MaxiUI.lua). For changes spanning both branches, publish the library first and then update the consuming scripts separately. Keep the two branch histories independent when shipping updates.

<details>
<summary><b>Adding a game or standalone tool</b></summary>

1. Add the new script to `main`. Keep existing public file paths stable.
2. For automatic detection, add the game route in [loader.lua](./loader.lua). Check that its place IDs are unique.
3. For a picker card, update [HUB/scripts.json](./HUB/scripts.json). Use `games` for games and `universal` for standalone tools. Store local artwork in [HUB/icons](./HUB/icons/).
4. Check the direct entry point, automatic routing where applicable, the picker and its fallback behavior. Update the table above.

</details>

## Support

When reporting a problem on [Discord](https://discord.gg/CYJ26HW6BU), include the game, device, entry point, steps to reproduce and the first relevant console error. Remove private session details from logs and screenshots.
