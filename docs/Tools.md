# MaxiUI · Controls

[Overview](../README.md) · [API](../UI/README.md) · [Test checklist](../tests/README.md)

## Window basics

Drag the header to move a window. Drag the lower-right corner to change width and height independently. If you run out of room on the right, move the window left first. **Tools → Reset size** restores the main window. The minus button hides it. The X button on the main window unloads the library.

| Action | Desktop | Touch |
| --- | --- | --- |
| Hide or restore | Right Shift or minus | Minus, then MAXI HUB |
| Open settings | Click the arrow | Tap the arrow |
| Enable a tool | Click its master switch | Tap its master switch |
| Detach settings | Open on Camera, Aim or Mouse | Tap Open |
| End built-in tools | Tools → Stop tools | Same |

Opening settings leaves the tool off. Camera and Aim have a master switch plus a separate action. Closing a floating settings panel leaves its tool active. **Stop tools** disables the built-in tools and closes floating panels.

## Camera

Enable **Camera**, then turn on **FreeCam**. The camera keeps MAXI windows visible and temporarily hides enabled game screens in the same PlayerGui. It also tries to hide supported Roblox HUD elements. The system menu remains available.

| Action | Keyboard and mouse | Touch |
| --- | --- | --- |
| Start or stop flight | Shift + P with Camera enabled | FreeCam or Exit camera |
| Move and look | WASD and mouse | Stick and swipe |
| Change height | Q down, E up | DOWN and UP |
| Zoom | Mouse wheel | IN and OUT |
| Use the hub during flight | F releases the pointer. Hold right mouse to look | Tap the hub directly |

Hold Shift to slow down or use the up and down arrows to adjust speed. On small screens, minimize the dashboard for more room to swipe. Exiting flight restores the saved camera state and the HUD elements hidden by this session. A character removal or camera replacement also ends flight.

Flight turns off tracking, Mouse and 3D render off. Turning one of those features on during flight exits FreeCam. Re-enable the previous settings manually when needed.

## Aim

**Tools → Aim → Aim key** listens for a keyboard key for ten seconds. Press Esc to cancel or Backspace to clear. The menu key is reserved. The default shortcut is F. During FreeCam, F belongs to the camera. On a touch device, use **Tracking**. The universal controller uses player characters, a radius around screen center, tracking strength and an optional team filter.

## Other tools

| Tool | Behavior |
| --- | --- |
| Movement | One switch applies walk speed and jump settings. When disabled, values still controlled by the tool return to their prior settings. Game rules may override local movement. |
| Input | Toggles a movable keyboard and mouse overlay. Drag its top handle to move it. The bottom corner resizes the frame. |
| Mouse | Select Arrow, Dot or Image and set the size from 12 to 48 pixels. Image accepts a Roblox image asset ID. Hold the right mouse button outside the UI to give the game camera control. |
| Anti-AFK | Listens for idle events. The client must allow the required input methods. |
| 3D render off | Pauses world rendering where available. Tap Restore 3D, press F8, open the Roblox menu or turn the toggle off to resume. The button stays outside the window when minimized. |
| Anonymous | Shows the brand mark, MAXI HUB and @MAXI_HUB in this window. Your Roblox identity and in-game chat remain unchanged. |

## Optional integrations

**Infinite Yield** is a launcher for a separately supplied local component. Its lookup order is a function in the window's `InfiniteYield` option, a ModuleScript named `InfiniteYield` in ReplicatedStorage, then a local `InfiniteYield.lua` where file loading is available. The project includes no copy of that component. Missing sources produce a notice. A successful launch is limited to once per window. Manage the external component separately.

**Credits → Discord** uses an available URL opener or clipboard function. When neither is available, the window shows the [invite](https://discord.gg/CYJ26HW6BU) for manual copying. The host can provide `OpenDiscord` or `CopyText` callbacks.
