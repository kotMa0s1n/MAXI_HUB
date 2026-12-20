#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
if [ -z "${LUA:-}" ]; then
    for cmd in lua5.4 lua5.3 texlua lua; do
        if command -v "$cmd" >/dev/null 2>&1; then
            LUA="$cmd"
            break
        fi
    done
fi
: "${LUA:?Install Lua 5.4 or set LUA to your Lua executable}"
python3 tools/build.py --check
"$LUA" tests/syntax.lua UI/*.lua examples/*.lua Universal/*.lua dist/*.lua tests/*.lua
"$LUA" tests/controls.lua
"$LUA" tests/test.lua
