local name="FEATURE"
local title=({AntiAFK="Anti-AFK",FreeCam="FreeCam",Keys="Keys"})[name]
local player=Players.LocalPlayer
local parent=player:WaitForChild("PlayerGui")
local id="MaxiMini_"..name
local old=parent:FindFirstChild(id)
if old then old:Destroy() end
local gui=new("ScreenGui",parent,{Name=id,ResetOnSpawn=false,DisplayOrder=2147483392,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local bounds=box(gui,"Bounds",U(1,0,1,0),O(0,0))
local accent=C("#42DEBD")
local ctx=contextFor(player,gui,bounds,accent)
ctx.settings={flySpeed=48}
local panel=ctx.panel("Mini",300,70)
panel.Position=U(0.5,-150,0,10)
brand(panel,O(10,15))
word(panel,"Brand","MAXI HUB",O(78,22),O(50,9),14,white,true)
word(panel,"Tool",title,O(64,20),O(123,10),11,dim)
local status=word(panel,"Status",name=="FreeCam" and "Tap to start" or "Ready",O(137,19),O(50,32),11,dim)
local toggle=roundedButton(panel,"Toggle","OFF",O(54,44),U(1,-107,0,6),ctx.tile,white)
local exit=roundedButton(panel,"Exit","X",O(42,44),U(1,-48,0,6),ctx.tile,white)
local gripLinks={}
ctx.widgetGrip(panel,296,66,function(event,fn)
    gripLinks[#gripLinks+1]=event:Connect(fn)
end)
local active,dead=false,false
local armed=false
local key
ctx.hideMenu=function() panel.Visible=true end
ctx.returnMenu=function() if not dead then panel.Visible=true end end
ctx.status=function(_,msg) status.Text=msg end
local handler=factory(ctx)
local function set(v)
    if dead or v==active then return end
    local ok,err=pcall(handler,v)
    if not ok then
        warn("[MAXI HUB] "..tostring(err))
        pcall(handler,false)
        v=false
    end
    active=v
    toggle.Text=v and "ON" or "OFF"
    toggle.BackgroundColor3=v and accent or ctx.tile
    toggle.TextColor3=v and ink or white
    status.Text=not ok and "Unavailable" or (v and (name=="FreeCam" and "F cursor / Shift+P exit" or "Active") or "Stopped")
end
ctx.stop=function(_,msg) armed=false set(false) if msg then status.Text=msg end end
toggle.Activated:Connect(function() armed=not armed set(armed) armed=active end)
if name=="FreeCam" then
    key=Input.InputBegan:Connect(function(io,processed)
        local K=Enum.KeyCode
        if armed and not processed and not Input:GetFocusedTextBox() and io.KeyCode==K.P and (Input:IsKeyDown(K.LeftShift) or Input:IsKeyDown(K.RightShift)) then armed=false set(false) end
    end)
end
gui.Destroying:Connect(function()
    dead=true
    for _,c in ipairs(gripLinks) do c:Disconnect() end
    if key then key:Disconnect() end
    if active then pcall(handler,false) end
end)
exit.Activated:Connect(function() gui:Destroy() end)
return gui
