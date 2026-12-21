# Universal Hub · Catalog guide

[Catalog](./scripts.json) · [Launcher](../loader.lua) · [MaxiUI](https://github.com/kotMa0s1n/MAXI_HUB/tree/maxi-ui)

The launcher reads `HUB/scripts.json` on startup. The array order is the display order. Each object becomes a searchable button. You can edit the catalog directly on GitHub.

## Add a game

1. Put the release file in a folder on `main`, for example `MyGame/loader.lua`.
2. Run the launcher with `("picker")`. Choose **Home → Copy game template** in the intended Roblox place. Without clipboard support, read the template in the console.
3. Replace the sample title, description and path. Append the object inside `games`. Separate entries with a comma. Leave the last entry without a trailing comma.

```json
{
  "name": "My game",
  "short": "Route planner and session stats",
  "path": "MyGame/loader.lua",
  "places": [123456789, 987654321],
  "icon": "rbxassetid://123456789"
}
```

Replace the example IDs. You can omit `icon`. Omit all detection fields for manual launch only.

## Add a universal tool

Append this object inside `universal` and set the real file path.

```json
{
  "name": "Session timer",
  "short": "Track the current session",
  "path": "Tools/Timer.lua"
}
```

## Fields

| Key | Meaning |
| --- | --- |
| `name` | Required button title. Keep it short. |
| `short` | Optional searchable description. |
| `path` | File relative to the repository root on main. Paths are case sensitive. Use folders without spaces. |
| `url` | Direct HTTPS script URL instead of `path`. Use only trusted sources. |
| `icon` | Optional Roblox image URI or HTTPS PNG, JPEG or WebP. Web images need local file and asset support. An arrow is the fallback. |
| `places` | Game only. Array of unique Roblox place IDs. Highest priority. |
| `universe` | Game only. One experience ID matching all its places. Lower priority than an explicit place. |
| `gui` | Optional legacy detector for existing railway entries. Keep `railway` and `drive` unique. |

Use exactly one of `path` and `url`. Universal tools run only on selection. A game with no detection fields still appears in Games. The catalog is public. Never put tokens or private source in it.

## Verify a change

From the repository root, run `python3 HUB/check_catalog.py`. Python 3 uses only the standard library. The checker reads the catalog and local paths without downloading or running scripts.

- Open the [picker](./hub.lua) and search for the new entry. Check its icon and launch it.
- Run the [normal launcher](../loader.lua) in a matching place and an unrelated place.
- To disable automatic launch, remove the detection fields. To remove an entry, delete its object.

If a script fails at runtime, check the console before retrying. It may have already changed state. The launcher tries mirrors only before execution. Invalid JSON, conflicting routes or an unavailable catalog can prevent startup. Check the console for the failing path or field.

The picker uses the separate `maxi-ui/UI/MaxiUI.lua` branch module. Legacy UI files are retained for existing scripts. No library edits are needed to add an entry.
