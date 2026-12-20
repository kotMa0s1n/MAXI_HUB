-- Parse complete scripts without starting any Roblox code.
local count=0
for _,file in ipairs(arg) do
    assert(loadfile(file,"t"))
    count=count+1
end
assert(count>0,"Pass Lua source paths")
print("Syntax OK",count)
