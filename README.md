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

The launcher reads [one catalog](./HUB/scripts.json) for both automatic detection and manual browsing. It checks the place ID, universe ID and interface markers in that order. Unmatched games and failed launches open the MaxiUI picker.

### Always open the picker

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/kotMa0s1n/MAXI_HUB/main/loader.lua"))("picker")
```

Open **Games** or **Universal** and search by title or feature. On **Home**, use **Copy game template** to get JSON with the current place ID. The [catalog guide](./HUB/README.md) includes examples and a validation command.

**Recover 3D rendering** with **Restore 3D**, **F8** or the Roblox menu. If an older script left you with a blank world, open the picker and choose **Home → Restore 3D**.

Building a Roblox Studio interface? Start with the [MaxiUI installation guide](https://github.com/kotMa0s1n/MAXI_HUB/blob/maxi-ui/UI/README.md#install).

## Game scripts

| Game | Launch method | Entry point |
| --- | --- | --- |
| **British Railway** | Automatic or picker | [BR/loader.lua](./BR/loader.lua) |
| **Stepford County Railway** | Automatic or picker | [SCR/loader.lua](./SCR/loader.lua) |
| **Zero Line** | Automatic or picker | [Zero-Line/Zero-Line.lua](./Zero-Line/Zero-Line.lua) |
| **Tunnel war** | Automatic or picker | [Tunnel-War/Tunnel-War.lua](./Tunnel-War/Tunnel-War.lua) |
| **[KILLSTREAK](./KILLSTREAK/README.md)** | Automatic or picker | [KILLSTREAK/KILLSTREAK.lua](./KILLSTREAK/KILLSTREAK.lua) |
| **El Paso BR** | Picker | [el-paso-br/loader.lua](./el-paso-br/loader.lua) |
| **Dragon Adventures** | Automatic or picker | [Farm loader · external repository](https://github.com/kotMa0s1n/maxi-hub/blob/master/loader.lua) |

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

1. Place the release file on `main` or use an existing HTTPS URL.
2. Add one object to [HUB/scripts.json](./HUB/scripts.json). Use `games` for games and `universal` for tools. No launcher changes are required.
3. Run `python3 HUB/check_catalog.py` from a checkout. Test both launch modes. See the [examples](./HUB/README.md).

</details>

## Support

When reporting a problem on [Discord](https://discord.gg/CYJ26HW6BU), include the game, device, entry point, steps to reproduce and the first relevant console error. Remove private session details from logs and screenshots.
