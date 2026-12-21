-- Local module smoke test with no network. Run from UI's parent directory.
local function signal()
    local t={callbacks={}}
    function t:Connect(fn)
        local k={}
        self.callbacks[k]=fn
        function k.Disconnect() t.callbacks[k]=nil end
        return k
    end
    function t:fire(...) for _,fn in pairs(self.callbacks) do fn(...) end end
    return t
end
local function vec(x,y) return {X=x,Y=y} end
local function axis(s,o) return {Scale=s,Offset=o} end
local function rect(a,b,c,d) return vec(axis(a,b),axis(c,d)) end
local function color(hex)
    return {kind="Color3",ToHex=function()return hex:gsub("#","") end,Lerp=function(c) return c end}
end
local function instance(kind)
    local obj={class=kind,children={},events={},AbsoluteSize=vec(width or 1200,height or 800),AbsolutePosition=vec(0,0)}
    for _,k in ipairs({"Destroying","MouseEnter","MouseLeave","InputBegan","Activated","FocusLost","Focused","InputChanged","InputEnded"}) do obj[k]=signal() end
    function obj:IsA(key) return key==kind or (key=="GuiObject" and (kind:match("^Text") or kind=="Frame" or kind=="ScrollingFrame" or kind=="ImageLabel")) or (key=="GuiButton" and kind=="TextButton") end
    function obj:GetChildren() return self.children end
    function obj:FindFirstChild(name) for _,v in ipairs(self.children) do if v.Name==name and v.Parent then return v end end end
    function obj:WaitForChild(name) return assert(self:FindFirstChild(name)) end
    function obj:GetPropertyChangedSignal(n) if not self.events[n] then self.events[n]=signal() end return self.events[n] end
    function obj:FindFirstChildOfClass(k) for _,v in ipairs(self.children) do if v.class==k then return v end end end
    function obj:CaptureFocus() self.focused=true end
    function obj:Destroy() self.Destroying:fire() self.Parent=nil end
    return setmetatable(obj,{__newindex=function(t,k,v)
        if k=="Parent" and v then v.children[#v.children+1]=t end
        rawset(t,k,v)
    end})
end
local function enum() return setmetatable({},{__index=function(_,k)return k end}) end
local parent=instance("PlayerGui")
parent.ChildAdded=signal()
local hud=instance("ScreenGui") hud.Name="HUD" hud.Enabled=true hud.Parent=parent
local hidden=instance("ScreenGui") hidden.Name="Map" hidden.Enabled=false hidden.Parent=parent
local otherHub=instance("ScreenGui") otherHub.Name="MaxiMini_Keys" otherHub.Enabled=true otherHub.Parent=parent
local input={InputBegan=signal(),InputChanged=signal(),InputEnded=signal(),GetFocusedTextBox=function()end}
local played={}
local services={
    GuiService={MenuOpened=signal()},
    SoundService={PlayLocalSound=function(_,s) played[#played+1]={id=s.SoundId,volume=s.Volume} end},
    Players={LocalPlayer={Name="example_user_1234567",DisplayName="Example User",UserId=555,WaitForChild=function()return parent end}},UserInputService=input,
    TweenService={Create=function(_,o,_,p)return{Play=function()for k,v in pairs(p)do o[k]=v end end}end},
    TextService={GetTextSize=function(_,t)return vec(#t*7,16) end}
}
local warnings={}
local requests,delayed={},{}
local function runNext()
    local fn=table.remove(delayed,1)
    assert(fn,"no pending thumbnail retry")
    fn()
end
function services.Players:GetUserThumbnailAsync(id,kind,size)
    assert(id==555 and kind=="HeadShot")
    requests[#requests+1]=size
    if size=="Size150x150" then error("simulate unavailable size") end
    if size=="Size100x100" then return "pending",false end
    return "rbxassetid://555000",true
end
local env=setmetatable({
    game={GetService=function(_,k)return assert(services[k],k)end,HttpGet=function() error("Network not allowed") end},
    Enum=setmetatable({},{__index=function()return enum() end}), Instance={new=instance}, Color3={fromHex=color,fromRGB=function()return color("123456")end},
    ColorSequence={new=function(a,b) return {a,b} end},UDim2={new=rect,fromOffset=function(x,y)return rect(0,x,0,y)end},UDim={new=axis},Vector2={new=vec},TweenInfo={new=function()return{}end},
    task={
        spawn=function(f,...) f(...) end,defer=function(f) f() end,
        delay=function(dt,fn) if dt==1.5 or dt==3 then delayed[#delayed+1]=fn end end
    },warn=function(m)warnings[#warnings+1]=m end,print=function()end,
    typeof=function(v)return type(v)=="table" and v.kind or type(v)end
},{__index=_G})
math.clamp=function(v,a,b) assert(a<=b) return math.max(a,math.min(v,b)) end
local function child(obj,name)return assert(obj:FindFirstChild(name),name)end
local function click(control) child(control.Frame,"Hitbox").Activated:fire()end
local passed=0
local function check(x,msg)
    assert(x,msg)
    passed=passed+1
end
math.sign=function(n) return n<0 and -1 or n>0 and 1 or 0 end
math.atan2=math.atan2 or math.atan
env.UDim2.fromScale=function(x,y)return rect(x,0,y,0)end
input.WindowFocusReleased=signal()
input.MouseEnabled=true
function input:GetMouseLocation() return vec(300,300) end
input.MouseBehavior="Default" input.MouseIconEnabled=true
function input:IsKeyDown(k)return k=="LeftShift" and self.shift end
local me=services.Players.LocalPlayer
me.Idled=signal() me.CharacterAdded=signal() me.CharacterRemoving=signal()
local rs={RenderStepped=signal(),rendering=true}
function rs:Set3dRenderingEnabled(v) if self.block then error("denied") end self.rendering=v end
function rs:Is3dRenderingEnabled()return self.rendering end
services.RunService=rs
local cas={}
function cas:BindActionAtPriority(name,fn) self.action=fn end
function cas:UnbindAction() self.action=nil end
services.ContextActionService=cas
local count=0
services.VirtualUser={CaptureController=function()end,ClickButton2=function() count=count+1 end}
services.ReplicatedStorage=instance("ReplicatedStorage")
local vt={}
local function v(x,y,z)return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},vt) end
function vt.__add(a,b)return v(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
function vt.__sub(a,b)return v(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
function vt.__mul(a,b)return v(a.X*b,a.Y*b,a.Z*b) end
function vt.__index(a,b)
    if b=="Magnitude" then return math.sqrt(a.X^2+a.Y^2+a.Z^2) end
    if b=="Unit" then return a*(1/a.Magnitude) end
    if b=="Lerp" then return function(p,q,t)return p+(q-p)*t end end
end
env.Vector3={new=v}
local mt={}
local function cf(p,y,z)return setmetatable({Position=type(p)=="table" and p or v(p,y,z),LookVector=v(0,0,-1)},mt)end
mt.__index=mt
function mt:ToOrientation()return 0,0,0 end
function mt:VectorToWorldSpace(val)return val end
function mt.__mul(a,b)return cf(a.Position+b.Position) end
function mt:Lerp(b,t)self.aim=b.point return self end
env.CFrame={new=cf,fromOrientation=function(x,y) env.rot=y return cf() end,lookAt=function(a,b)return {point=b}end}
env.RaycastParams={new=function()return{}end}
local cam={CameraType="Custom",FieldOfView=71,CFrame=cf(),Focus=cf(),ViewportSize=vec(800,600)}
function cam:WorldToViewportPoint(p)return {X=p.X+400,Y=300},true end
local world=instance("Workspace")
world.CurrentCamera=cam world.Gravity=196.2
function world:Raycast()return self.hit end
env.workspace=world
local function character()
    local ch=instance("Model")
    local h=instance("Humanoid")
    h.Parent=ch h.Health=100 h.WalkSpeed=18 h.UseJumpPower=true h.JumpPower=42 h.JumpHeight=7
    return ch,h
end
local hum
me.Character,hum=character()
local other={Character=character()}
local head=instance("BasePart") head.Parent=other.Character head.Name="Head" head.Position=v(20,0,-100)
function services.Players:GetPlayers()return{me,other}end
local function load(name)return assert(loadfile(name,"t",env))()end
local UI=load("UI/MaxiUI.lua")
local function getrow(page,k)
    for _,r in ipairs(page.children) do
        local n=r:FindFirstChild("Title")
        if n and n.Text==k then return r end
    end
end
local function press(w,title)
    local page=w.Tools.Page
    if title=="Discord" then page=w.Credits.Page end

    local element=getrow(page,title)
    if not element then
        for _,g in pairs(w.Groups) do element=g.Page and getrow(g.Page,title) if element then break end end
    end
    child(assert(element,title),"Hitbox").Activated:fire()
end
local function key(s)input.InputBegan:fire({UserInputType="Keyboard",KeyCode=s},false)end
local function clean()
    for _,s in ipairs({services.GuiService.MenuOpened,rs.RenderStepped,input.InputBegan,input.InputEnded,input.InputChanged,input.WindowFocusReleased,me.CharacterAdded,me.CharacterRemoving,me.Idled}) do
        check(not next(s.callbacks),"listener leak")
    end
    check(not cas.action and rs.rendering and cam.CameraType=="Custom","session residue")
end
for _,size in ipairs({{1280,720,false},{390,844,true},{844,340,true},{320,568,true},{1024,768,false}}) do
    width,height,input.TouchEnabled=table.unpack(size)
    local w=load("dist/MAXI_HUB_Test.lua")
    local b=child(w.Gui,"Bounds")
    local root=child(b,"Window")
    local bar=child(root,"Header")
    check(child(bar,"Brand").Text=="MAXI HUB","brand")
    check(child(bar,"GameName").Text=="Zero-Line","name")
    check(#child(bar,"Mark").children>=43,"logo")
    for i=1,7 do
        local t=w:Tab("Added "..i)
        check(t.Index==i+2 and w.Tools==w.Tabs[#w.Tabs-1] and w.Tools.Index==#w.Tabs-1 and w.Credits==w.Tabs[#w.Tabs],"tab order")
    end
    check(w.Active.Index==1,"first page")
    child(root,"Tools").Activated:fire()
    check(w.Active==w.Tools and w.Tools.Page.Visible,"tools")
    child(root,"Hide").Activated:fire()
    check(w.Closed and child(b,"Restore").Visible,"hidden")
    child(b,"Restore").Activated:fire()
    check(not w.Closed and root.Visible,"restored")
    if input.TouchEnabled then
        local function fits()
            local scale=root:FindFirstChildOfClass("UIScale").Scale
            check(root.Size.X.Offset*scale<=b.AbsoluteSize.X and root.Size.Y.Offset*scale<=b.AbsoluteSize.Y,"size")
            check(child(root,"Pages").Size.Y.Offset>=120,"page height")
        end
        fits()
        b.AbsoluteSize=vec(height,width)
        b:GetPropertyChangedSignal("AbsoluteSize"):fire()
        fits()
    end
    check(not w:GetTool("AntiAFK"),"off")
    check(child(root,"Tools").Parent==root,"fixed tools outside scrolling list")
    check(child(bar,"GameName").TextSize<child(bar,"Brand").TextSize,"title contrast")
    w:SetTitle("Example")
    check(child(bar,"GameName").Text=="Example" and child(bar,"Brand").Text=="MAXI HUB","invariant logo")
    local grip=child(root,"Resize")
    local before=root:FindFirstChildOfClass("UIScale").Scale
    local oldW,oldH=root.Size.X.Offset,root.Size.Y.Offset
    local page=w.Tabs[1].Page
    local vals=child(page,"StatRow")
    local balance=child(child(vals,"Stat1"),"Value")
    local rnd=child(child(vals,"Stat2"),"Value")
    check(balance.class=="TextLabel" and balance.Text=="$1,250","read only stat")
    local button=child(child(page,"ButtonRow"),"Cell1")
    button.Activated:fire()
    check(balance.Text=="$1,300" and rnd.Text=="02","stats update")
    child(getrow(page,"Double reward"),"Hitbox").Activated:fire()
    button.Activated:fire()
    check(balance.Text=="$1,400","toggle demo")
    local oldText,oldHeight=button.TextSize,button.Size.Y.Offset
    local point={Position=vec(400,300),UserInputType=input.TouchEnabled and "Touch" or "MouseButton1"}
    grip.InputBegan:fire(point)
    point.Position=vec(400,270)
    input.InputChanged:fire(point)
    input.InputEnded:fire(point)
    check(root:FindFirstChildOfClass("UIScale").Scale==before and root.Size.X.Offset==oldW and root.Size.Y.Offset<oldH,"independent height")
    w:SetSize(oldW-40,oldH)
    check(root.Size.Y.Offset==oldH and root.Size.X.Offset<=oldW,"independent width")
    check(button.Size.Y.Offset==oldHeight and button.TextSize==oldText,"constant control height and font")
    w:ResetSize()
    local profile=child(root,"Profile")
    press(w,"Anonymous")
    check(not child(profile,"Portrait").Visible and child(profile,"Mark").Visible and child(profile,"DisplayName").Text=="MAXI HUB" and child(profile,"Username").Text=="@MAXI_HUB","anonymous brand")
    press(w,"Anonymous") check(child(profile,"Portrait").Visible and child(profile,"Username").Text=="@"..me.Name,"restore username")
    child(root,"Credits").Activated:fire()
    check(w.Active==w.Credits and not w.Tools.Page.Visible,"separate credits")
    w.Tools:Select()
    for name,g in pairs(w.Groups) do
        check(not g.Expanded and not g.Enabled and not w:SetTool(name,true),"gated "..name)
        if name~="Movement" then check(not w:OpenTool(name),"panel locked") end
    end
    key("F") input.shift=true key("P") input.shift=false
    check(not w:GetTool("Aim") and not w:GetTool("FreeCam") and not next(rs.RenderStepped.callbacks),"shortcuts blocked")
    local a=w.Groups.Aim
    child(a.Master.Frame,"Expand").Activated:fire()
    check(a.Expanded and a.Body.Visible and not a.Enabled,"inspect without activation")
    press(w,"Tracking")
    check(not w:GetTool("Aim"),"no click bypass")
    press(w,"Aim")
    check(a.Enabled and not w:GetTool("Aim"),"master only")
    child(a.Master.Frame,"OpenPanel").Activated:fire()
    local pop=w.ToolWindows.Aim
    check(not pop.Closed,"tool panel")
    child(getrow(pop.Page,"Tracking"),"Hitbox").Activated:fire()
    check(w:GetTool("Aim") and a.Children[1]:Get(),"mirrored action")
    press(w,"Aim")
    check(not a.Enabled and not w:GetTool("Aim") and pop.Closed,"immediate shutdown")
    local called=false
    a:Run(function() called=true end)
    check(not called and not a.Page.Interactable,"off blocks extension")
    check(not w.ToolWindows.Movement and w.Groups.Movement,"movement inline only")
    check(not getrow(w.Tools.Page,"Discord") and getrow(w.Credits.Page,"Discord"),"discord placement")
    check(not getrow(w.Tabs[2].Page,"Game name"):FindFirstChild("Title").Visible,"input caption removed")
    key("F") check(not w:GetTool("Aim"),"no restart")
    check(not w.SizeSettings and not w.ToolWindows.AntiAFK and not w.ToolWindows.Render and not w.ToolWindows.Keys,"no duplicate windows")
    check(not getrow(w.Groups.Movement.Page,"Custom movement"),"one movement switch")
    local demo=w:Tab("Custom")
    local panel=w:Panel({Title="Dynamic text"})
    local text=panel:TextButton({Text="A",Size=14})
    text:SetText("B") text:SetStyle({Size=17,Radius=10})
    check(text.Frame.Text=="B" and text.Frame.TextSize==17,"editable cell")
    local row=demo:ButtonRow({{Text="1",Panel=panel},{Text="2"}})
    row[1].Frame.Activated:fire()
    check(not panel.Closed and #row==2,"panel from text button")
    check(not pcall(function() demo:ButtonRow({{},{},{}}) end),"three cells rejected")
    local panelW,panelH=panel.Frame.Size.X.Offset,panel.Frame.Size.Y.Offset
    local drag={Position=vec(300,300),UserInputType="MouseButton1"}
    child(panel.Frame,"Resize").InputBegan:fire(drag)
    drag.Position=vec(300,266) input.InputChanged:fire(drag) input.InputEnded:fire(drag)
    check(panel.Frame.Size.X.Offset==panelW and panel.Frame.Size.Y.Offset<panelH and text.Frame.TextSize==17,"floating resize")
    panel:Close()
    local g=demo:Group({Title="Future"})
    local fired=0
    local act=g:Toggle({Title="Test",Callback=function(v) fired=fired+(v and 1 or -1) end})
    click(act) check(fired==0,"future group locked")
    g:SetEnabled(true) click(act) check(fired==1,"future group enabled")
    g:SetEnabled(false) check(fired==0 and not act:Get(),"future group teardown")
    w:SetMaster("Cursor",true)
    check(w:SetTool("Cursor",true) and not input.MouseIconEnabled,"custom pointer")
    local mouse=child(parent,"MaxiCursor_"..w.Gui.Name)
    check(child(mouse,"Pointer").Position.X.Offset==301,"pointer hotspot")
    w.Groups.Cursor.Children[1]:Set("Image")
    w.Groups.Cursor.Children[3]:Set("123")
    check(child(child(mouse,"Pointer"),"Image").Image=="rbxassetid://123","custom image id")
    local rb={UserInputType="MouseButton2"}
    input.InputBegan:fire(rb,false)
    rs.RenderStepped:fire(0.01)
    check(not child(mouse,"Unlock").Modal and input.MouseBehavior=="LockCurrentPosition","cursor permits held RMB")
    input.InputBegan:fire({UserInputType="MouseButton1"},false)
    check(not child(mouse,"Unlock").Modal,"left click does not re-lock")
    input.InputEnded:fire(rb)
    check(child(mouse,"Unlock").Modal and input.MouseBehavior=="Default","cursor restored on mouse up")
    local leftHold={UserInputType="MouseButton1"}
    input.InputBegan:fire(leftHold,false)
    input.MouseBehavior="LockCenter"
    rs.RenderStepped:fire(0.01)
    check(input.MouseBehavior=="LockCenter","game capture during LMB")
    input.InputEnded:fire(leftHold)
    rs.RenderStepped:fire(0.01)
    check(input.MouseBehavior=="Default","pointer resumes after LMB")
    w:SetMaster("Cursor",false)
    check(input.MouseIconEnabled and not mouse.Parent,"pointer restore")
    for _,name in ipairs({"FreeCam","Aim"}) do w:SetMaster(name,true) end
    press(w,"Anti-AFK") me.Idled:fire()
    local old=count
    check(old>0 and w:GetTool("AntiAFK"),"idle")
    press(w,"Anti-AFK") me.Idled:fire() check(count==old,"disable idle")
    press(w,"Discord") check(w.InviteField.Parent.Visible and w.InviteField.focused,"invite fallback")
    press(w,"Input")
    local keys=child(b,"Keys")
    check(keys.Visible,"instant HUD")
    check(child(keys,"Grip").Text=="","no overlay caption")
    local resizeKeys={UserInputType="Touch",Position=vec(260,240)}
    local glyphSize=child(keys,"W").TextSize
    child(keys,"Resize").InputBegan:fire(resizeKeys)
    resizeKeys.Position=vec(250,240)
    input.InputChanged:fire(resizeKeys) input.InputEnded:fire(resizeKeys)
    check(keys.Size.X.Offset==152 and keys.Size.Y.Offset==182,"independent keys sizing")
    check(child(keys,"W").TextSize==glyphSize,"keys font fixed")
    local click1={UserInputType="MouseButton1"}
    input.InputBegan:fire(click1)
    check(child(keys,"L").Text=="L  1 CPS","left click")
    input.InputEnded:fire(click1)
    input.InputBegan:fire({UserInputType="MouseButton2"})
    check(child(keys,"R").Text=="R  1 CPS","right click")
    input.WindowFocusReleased:fire()
    press(w,"Input")
    check(not keys.Parent,"keys stopped")
    press(w,"Movement")
    check(hum.WalkSpeed==16 and hum.JumpPower==50,"motion")
    local orig=hum
    me.Character,hum=character()
    me.CharacterAdded:fire(me.Character)
    check(orig.WalkSpeed==18 and hum.WalkSpeed==16,"respawn")
    press(w,"Movement") check(hum.WalkSpeed==18 and hum.JumpPower==42,"restore")
    press(w,"3D render off")
    check(not rs.rendering and child(b,"Restore3D").Modal,"render off")
    check(w.Gui.DisplayOrder>2000000000,"high layer")
    for _,trigger in ipairs({"F8","Escape","MenuOpened"}) do
        if trigger=="MenuOpened" then services.GuiService.MenuOpened:fire() else key(trigger) end
        check(rs.rendering and not w:GetTool("Render") and not b:FindFirstChild("Restore3D"),trigger)
        check(not next(services.GuiService.MenuOpened.callbacks),"menu listener detached")
        press(w,"3D render off")
    end
    w:Close()
    check(child(b,"Restore3D").Parent==b,"restore outside minimized window")
    w:Open()
    child(b,"Restore3D").Activated:fire() check(rs.rendering,"render restore")
    rs.rendering=false
    press(w,"3D render off")
    check(rs.rendering and not w:GetTool("Render"),"recover legacy state")
    key("F") rs.RenderStepped:fire(0.016)
    check(w:GetTool("Aim") and cam.CFrame.aim==head.Position,"F aim")
    key("F") check(not w:GetTool("Aim"),"F again")
    local bind=child(child(a.Page,"ButtonRow"),"Cell1")
    bind.Activated:fire() key("G")
    check(w:GetAimKey()=="G" and not w.Binding,"user rebinding")
    key("F") check(not w:GetTool("Aim"),"old key removed")
    key("G") check(w:GetTool("Aim"),"new key works")
    key("G")
    bind.Activated:fire() key("Escape") check(w:GetAimKey()=="G","cancel")
    w:SetAimKey("F")
    local oldFrame=cam.CFrame
    w:OpenTool("FreeCam")
    press(w,"FreeCam")
    check(not w.Closed and cam.CameraType=="Scriptable" and not w.ToolWindows.FreeCam.Closed,"camera keeps window")
    check(not hud.Enabled and not hidden.Enabled and otherHub.Enabled,"game HUD only")
    local late=instance("ScreenGui") late.Name="Inventory" late.Enabled=true late.Parent=parent parent.ChildAdded:fire(late)
    check(not late.Enabled,"new HUD hidden")
    key("F")
    check(input.MouseBehavior=="Default" and input.MouseIconEnabled and not w:GetTool("Aim"),"F priority")
    input.InputBegan:fire(rb,false) check(input.MouseBehavior=="LockCenter","RMB look")
    input.InputEnded:fire(rb) check(input.MouseBehavior=="Default","RMB release")
    key("F")
    check(input.MouseBehavior=="LockCenter" and w:GetTool("FreeCam"),"resume free look")
    w:Close() w:Open() check(w:GetTool("FreeCam"),"menu independent of flight")
    if input.TouchEnabled then
        local layer=child(b,"FreeCam")
        local io={UserInputType="Touch",Position=vec(58,20)}
        child(layer,"Stick").InputBegan:fire(io)
        local look={UserInputType="Touch",Delta=vec(30,0)}
        child(layer,"Pan").InputBegan:fire(look)
        input.InputChanged:fire(look)
        child(layer,"UP").InputBegan:fire({UserInputType="Touch"})
        child(layer,"IN").InputBegan:fire({UserInputType="Touch"})
        rs.RenderStepped:fire(0.016)
        check(cam.CFrame.Position.Z<0 and cam.CFrame.Position.Y>0,"two control axes")
        check(env.rot<0 and cam.FieldOfView<71,"swipe and zoom")
        input.InputEnded:fire(io)
        child(layer,"Exit").Activated:fire()
    else
        cas.action(nil,"Begin",{KeyCode={Name="W"}})
        rs.RenderStepped:fire(0.016)
        check(cam.CFrame.Position.Z<0,"W moves")
        input.shift=true key("P") input.shift=false
    end
    check(not w.Closed and not w:GetTool("FreeCam") and cam.CFrame==oldFrame and cam.FieldOfView==71,"camera restored")
    check(hud.Enabled and late.Enabled and not hidden.Enabled and otherHub.Enabled,"HUD restored exactly")
    press(w,"FreeCam") me.CharacterRemoving:fire()
    check(cam.CameraType=="Custom","death restore")
    press(w,"Anti-AFK") press(w,"3D render off") press(w,"Input")
    w:Destroy()
    check(#warnings==0,warnings[1])
    clean()
end
for _,variant in ipairs({"Top","Compact","Sidebar"}) do
    local w=UI:CreateWindow({Title="Demo",Layout=variant,AimKey=false,Profile=false})
    local r=child(child(w.Gui,"Bounds"),"Window")
    local tab=w:Tab("Demo")
    check(w.Tabs[2]==w.Tools and w.Active==tab,variant.." pinned")
    key("F") check(not w:GetTool("Aim"),"host can reserve F")
    check(not r:FindFirstChild("Profile"),"profile hidden")
    w:Destroy() clean()
end
-- Run both Studio examples and the two compatibility wrappers against the local build.
-- The HTTP double only serves the expected URL and never opens a connection.
local module=instance("ModuleScript")
module.Name="MaxiUI" module.Parent=services.ReplicatedStorage
function services.ReplicatedStorage:WaitForChild(name) return child(self,name) end
env.require=function(obj) assert(obj==module) return UI end
local blocked=env.game.HttpGet
env.game.HttpGet=function(_,url)
    assert(url=="https://raw.githubusercontent.com/kotMa0s1n/MAXI_HUB/maxi-ui/UI/MaxiUI.lua")
    local file=assert(io.open("UI/MaxiUI.lua"))
    local source=file:read("*a") file:close()
    return source
end
env.loadstring=function(source) return _G.load(source,"MaxiUI","t",env) end
for _,file in ipairs({"examples/Minimal.client.lua","UI/Starter.lua","examples/Starter.client.lua","UI/Example.lua"}) do
    local preview=load(file)
    local page=preview.Tabs[1].Page
    local stat=child(child(child(page,"StatRow"),"Stat1"),"Value")
    local simple=stat.Text=="0"
    local actions=child(page,"ButtonRow")
    child(actions,"Cell1").Activated:fire()
    check(stat.Text==(simple and "1" or "$1,300"),file.." increment")
    child(actions,"Cell2").Activated:fire()
    check(stat.Text==(simple and "0" or "$1,250"),file.." reset")
    preview:Destroy() clean()
end
env.game.HttpGet=blocked
env.loadstring=nil env.require=nil
local started,copied=0,nil
local w=UI:CreateWindow({Title="Example",InfiniteYield=function()started=started+1 end,CopyText=function(v)copied=v end})
press(w,"Infinite Yield") press(w,"Infinite Yield")
check(started==1,"local plugin once")
press(w,"Discord") check(copied=="https://discord.gg/CYJ26HW6BU","copy")
rs.block=true press(w,"3D render off")
check(#warnings==1 and not w:GetTool("Render"),"rollback")
rs.block=false warnings={}
w:Destroy() clean()
for _,tool in ipairs({"AntiAFK","FreeCam","Keys"}) do
    local gui=load("dist/"..tool.."_Test.lua")
    local panel=child(child(gui,"Bounds"),"Mini")
    local toggle=child(panel,"Toggle")
    local drag={UserInputType="Touch",Position=vec(150,90)}
    child(panel,"Resize").InputBegan:fire(drag)
    drag.Position=vec(150,108) input.InputChanged:fire(drag) input.InputEnded:fire(drag)
    check(panel.Size.X.Offset==300 and panel.Size.Y.Offset==88 and toggle.Size.Y.Offset==44,tool.." mini resize")
    input.shift=true key("P") input.shift=false
    check(cam.CameraType=="Custom" and toggle.Text=="OFF","mini gate")
    toggle.Activated:fire() check(toggle.Text=="ON",tool)
    toggle.Activated:fire() check(toggle.Text=="OFF",tool)
    toggle.Activated:fire()
    gui:Destroy() clean()
end
check(#warnings==0,warnings[1])
print("Passed",passed)
