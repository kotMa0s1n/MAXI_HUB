-- Always show the catalog, including in recognized experiences.
local url="https://raw.githubusercontent.com/kotMa0s1n/MAXI_HUB/main/loader.lua"
return assert(loadstring(game:HttpGet(url.."?v="..os.time(),true),"@loader.lua"))("picker")
