-- Run from BetaTest with Lua 5.3+.
assert(loadfile("BuildQA.client.lua"))
local settings = dofile("MaxiSettings.lua")
settings.schemas.Other = {enemies=true}
assert(not settings.validate("BuildQA","KOs",0/0))
assert(not settings.validate("BuildQA","distance",1001))
assert(not settings.validate("BuildQA","WOs",-1))
assert(settings.restore("BuildQA",{enemies=false}).enemies == false)

local db, remotes, hooks = {}, {}, {}
local function signal(name)
    return {Connect=function(_,cb) hooks[name]=cb end}
end
local store = {
    GetAsync=function(_,key) return db[key] end,
    UpdateAsync=function(_,key,fn) db[key]=fn(db[key]) end,
}
local services = {
    Players={PlayerRemoving=signal("leave")},
    RunService={IsStudio=function() return false end},
    ReplicatedStorage={WaitForChild=function() return settings end},
    DataStoreService={GetDataStore=function() return store end}
}
local env = setmetatable({
    game={PlaceId=42,GameId=9,GetService=function(_,k) return services[k] end,
        BindToClose=function(_,cb) hooks.close=cb end},
    Instance={new=function(class)
        local r={OnServerEvent=signal("change")}
        remotes[class]=r
        return r
    end},
    task={wait=function() return false end,spawn=function(fn,...) fn(...) end},
    require=function(x) return x end
},{__index=_G})
assert(loadfile("Settings.server.lua","t",env))()
assert(not next(remotes))
services.RunService.IsStudio=function() return true end
assert(loadfile("Settings.server.lua","t",env))()
local read=remotes.RemoteFunction.OnServerInvoke
local a,b={UserId=1},{UserId=2}
assert(read(a,"BuildQA").enemies and read(a,"Other").enemies)
assert(read(a,"missing")==nil)
hooks.change(a,"BuildQA","enemies",false)
hooks.change(a,"BuildQA","KOs",24)
hooks.change(a,"BuildQA","KOs","invalid")
assert(read(b,"BuildQA").enemies and read(a,"Other").enemies)
hooks.leave(a)
assert(read(a,"BuildQA").KOs==24 and not read(a,"BuildQA").enemies)
hooks.change(a,"BuildQA","KOs",0)
hooks.close()
assert(db["42:1:BuildQA"].KOs==0)
print("QA settings checks passed")
