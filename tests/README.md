# MaxiUI · Test guide

[Overview](../README.md) · [Developer guide](../UI/README.md) · [Controls](../docs/Tools.md)

## Run the offline suite

From the repository root, use Python 3, Lua 5.4 and a POSIX shell. The runner also recognizes Lua 5.3 and texlua. No Roblox session or network access is required for these checks.

```sh
sh tools/check.sh
```

If you have more than one interpreter, use `LUA=lua5.4 sh tools/check.sh`. With a stale build, review the source changes, run `python3 tools/build.py` and check again. The check command itself never rewrites generated files.

| Check | What it verifies |
| --- | --- |
| [Build](../tools/build.py) | Compares the exact bytes of all nine generated files with a fresh in-memory build. |
| [Syntax](./syntax.lua) | Parses 21 complete Lua files without starting them. The fragments in src are parsed as part of the generated modules. |
| [Controls](./controls.lua) | Loads the actual Sidebar, Top and Compact files. Checks navigation, controls, cat photo and fallback, hover edges, audio and transparency. |
| [Interactions](./test.lua) | Checks five simulated viewports, touch rotation, master gates, HUD restoration, keyboard shortcuts, pointer capture, respawn, cleanup and examples. |

The 1.6.6 interaction suite reports **773 passing assertions**. The control checks run separately. The test harness replaces Roblox services with Lua objects. Both compatibility examples read the local library through a simulated HTTP call. Optional integrations use test doubles.

## Studio and device checklist

Run [MAXI_HUB_Test.lua](../dist/MAXI_HUB_Test.lua) in a LocalScript in StarterPlayerScripts. Use a separate Play session for each standalone demo to avoid conflicting camera or input controllers. Record the device, client and observed result for each manual check.

| Test | Steps | Expected result |
| --- | --- | --- |
| Home | Press Next round, enable Double reward, press Next round again | Balance moves from $1,250 to $1,300 to $1,400. Round reaches 03. |
| Session | Open Session window. Reset inside Home | Both balances return to $1,250. |
| Resize | Drag a corner vertically, then horizontally | The untouched dimension stays fixed. Text and button heights remain consistent. |
| Mobile | Rotate during use, minimize, reopen and drag a panel | Header and resize corner stay reachable. Touch targets respond. |
| Profile | Toggle Anonymous twice and inspect the profile | The brand replaces both names and the avatar, then the original profile returns. |
| FreeCam | Start with one visible and one hidden HUD. Enter flight, press F, hold and release right mouse, exit | MAXI stays usable. The previously hidden HUD stays hidden. Camera and pointer return. |
| Input | Use Mouse and Input. Hold left and right buttons outside the hub | Game input remains usable. Check the actual camera controller and click display. |
| Shortcuts | Bind Aim to G, disable its master and press G | No tracking starts while the master is off. |
| Recovery | Respawn during flight, then unload and run again | The original camera returns. No duplicate GUI or input handlers remain. |
| 3D recovery | Pause 3D, minimize and use Restore 3D. Repeat with F8, Esc and the mobile menu | The world returns each time and the switch resets. |
| Permissions | Test 3D render off and Anti-AFK where allowed | Unsupported operations show a notice. Restore 3D appears when rendering pauses. |

Rendering, asset access, CoreGui permissions and the host game's input handling need a real client. A passing offline run only covers the simulated behavior.

## Report a problem

Include the MaxiUI version, layout, platform, viewport size, steps, expected result and first relevant Output error. Remove personal data and credentials before attaching a log.
