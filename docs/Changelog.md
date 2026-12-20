# MaxiUI 1.6.0

[Overview](../README.md) · [API](../UI/README.md) · [Testing](../tests/README.md)

## Upgrading from 1.3.x

The three module names and the Starter and Example URLs are unchanged. Studio projects can replace their ModuleScript once and use `Layout` to choose Sidebar, Top or Compact. If your game bundles MaxiUI, regenerate that bundle separately.

- **Window geometry** now follows the available width and height. Standard desktop rows shrink from 48 to 36 pixels. Touch rows use 44 pixels.
- **Home** demonstrates live readouts, paired actions and a synchronized Session panel. Use one or two entries per row.
- **Tools and Credits** are added at the end of the tab list. Keep a reference to each custom tab when selecting it.
- **Camera and Aim** use master switches. FreeCam keeps MAXI windows visible. F controls its pointer during flight. Set `AimKey = false` if another part of your game uses F outside flight.
- **Profile privacy** is available through `Anonymous = true`. The older `User = {Anonymous = true}` option omits the profile area.
- **Examples and tests** now share a single source build. Edit the source and regenerate the published files using [the test guide](../tests/README.md).

The artwork is stored in [docs/assets](./assets/) for the documentation. It adds no image downloads to the Lua interface.
