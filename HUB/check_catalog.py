"""Validate the public launcher catalog without executing any scripts."""
import json
import re
import sys
from pathlib import Path
from urllib.parse import urlsplit

ROOT = Path(__file__).resolve().parents[1]


def validate(data, root=ROOT):
    used = {}
    if not isinstance(data, dict) or set(data) != {"games", "universal"}:
        raise ValueError("Expected games and universal arrays")
    for group, items in data.items():
        if not isinstance(items, list):
            raise ValueError(f"{group} must be an array")
        for index, item in enumerate(items, 1):
            label = f"{group}[{index}]"

            def check(ok, message):
                if not ok:
                    raise ValueError(f"{label} - {message}")

            def claim(kind, value):
                if kind != "gui":
                    check(type(value) is int and 0 < value < 2**53, f"invalid {kind}")
                key = (kind, value)
                check(key not in used, f"{kind} {value} already assigned to {used.get(key)}")
                used[key] = label

            fields = {"name", "short", "tool", "path", "url"}
            if group == "games":
                fields.update({"places", "universe", "gui"})
            check(isinstance(item, dict), "expected an object")
            check(not set(item) - fields, f"unknown fields {sorted(set(item) - fields)}")
            check("name" in item, "missing name")
            for key in ("name", "short", "tool", "path", "url"):
                if key in item:
                    check(isinstance(item[key], str) and item[key].strip(), f"invalid {key}")
            check(sum(k in item for k in ("path", "url", "tool")) == 1, "provide one source")
            if "tool" in item:
                check(group == "universal" and item["tool"] == "Render", "invalid built-in tool")
            elif "path" in item:
                path = item["path"]
                check(re.fullmatch(r"[a-zA-Z0-9_./-]+", path) and ".." not in path
                      and not path.startswith("/"), "invalid path")
                target = (root / path).resolve()
                check(root in target.parents and target not in (root / "loader.lua", root / "HUB/hub.lua"),
                      "invalid or recursive entry point")
                check(target.is_file(), f"missing {path}")
            else:
                url = item["url"]
                check(url.startswith("https://") and urlsplit(url).hostname and not re.search(r"\s", url),
                      "invalid HTTPS URL")
            check(isinstance(item.get("places", []), list), "places must be an array")
            for place in item.get("places", []):
                claim("place", place)
            if "universe" in item:
                claim("universe", item["universe"])
            if "gui" in item:
                check(item["gui"] in ("railway", "drive"), "unknown gui")
                claim("gui", item["gui"])


if __name__ == "__main__":
    try:
        catalog = json.loads((ROOT / "HUB/scripts.json").read_text(encoding="utf-8"))
        validate(catalog)
    except (ValueError, OSError) as exc:
        sys.exit(str(exc))
    print(f"OK - {len(catalog['games'])} games, {len(catalog['universal'])} universal tools")
