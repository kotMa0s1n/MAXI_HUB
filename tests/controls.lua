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
    local obj={class=kind,children={},events={},AbsoluteSize=vec(1200,800),AbsolutePosition=vec(0,0)}
    for _,k in ipairs({"Destroying","MouseEnter","MouseLeave","InputBegan","Activated","FocusLost","Focused"}) do obj[k]=signal() end
    function obj:IsA(key) return key==kind or (key=="GuiObject" and (kind:match("^Text") or kind=="Frame" or kind=="ScrollingFrame" or kind=="ImageLabel")) or (key=="GuiButton" and kind=="TextButton") end
    function obj:GetChildren() return self.children end
    function obj:FindFirstChild(name) for _,v in ipairs(self.children) do if v.Name==name and v.Parent then return v end end end
    function obj:WaitForChild(name) return assert(self:FindFirstChild(name)) end
    function obj:GetPropertyChangedSignal(n) if not self.events[n] then self.events[n]=signal() end return self.events[n] end
    function obj:Destroy() self.Destroying:fire() self.Parent=nil end
    return setmetatable(obj,{__newindex=function(t,k,v)
        if k=="Parent" and v then v.children[#v.children+1]=t end
        rawset(t,k,v)
    end})
end
local function enum() return setmetatable({},{__index=function(_,k)return k end}) end
local parent=instance("PlayerGui")
local input={InputBegan=signal(),InputChanged=signal(),InputEnded=signal(),GetFocusedTextBox=function()end}
local played={}
local services={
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
    game={GetService=function(_,k)return assert(services[k],k)end,HttpGet=function()return "mock" end},
    Enum=setmetatable({},{__index=function()return enum() end}), Instance={new=instance}, Color3={fromHex=color,fromRGB=function()return color("123456")end},
    ColorSequence={new=function(a,b) return {a,b} end},UDim2={new=rect,fromOffset=function(x,y)return rect(0,x,0,y)end},UDim={new=axis},Vector2={new=vec},TweenInfo={new=function()return{}end},
    task={
        spawn=function(f,...) f(...) end,
        delay=function(dt,fn) if dt==1.5 or dt==3 then delayed[#delayed+1]=fn end end
    },warn=function(m)warnings[#warnings+1]=m end,print=function()end,
    typeof=function(v)return type(v)=="table" and v.kind or type(v)end
},{__index=_G})
math.clamp=function(v,a,b) assert(a<=b) return math.max(a,math.min(v,b)) end
local function child(obj,name)return assert(obj:FindFirstChild(name),name)end
local function click(control) child(control.Frame,"Hitbox").Activated:fire()end
for _,fn in ipairs({"MaxiUI","MaxiUI_Top","MaxiUI_Compact"})do
    local f=assert(io.open("UI/"..fn..".lua"))
    local txt=f:read("*a") f:close()
    local layout=fn:match("_(%w+)") or "Sidebar"
    assert(txt:find('local DEFAULT = "'..layout..'"',1,true),fn.." layout")
    local UI=assert(load(txt,fn,"t",env))()
    assert(UI.Version=="1.6.0")
    local w=UI:CreateWindow({Title="Test",Animations=false})
    local t=w:Tab("One")
    local other=w:Tab({Title="Two"})
    other:Select()
    assert(other.Page.Visible and not t.Page.Visible)
    assert(w:SelectTab(1) and not w:SelectTab(5))
    local calls=0
    local b=t:Button({Title="A",Callback=function()calls=calls+1 end})
    b:Lock() click(b) assert(calls==0) b:Unlock() click(b) assert(calls==1)
    local toggle=t:Toggle({Title="T",Default=true,Callback=function(v)calls=calls+1 end})
    assert(calls==1 and toggle:Get())
    click(toggle) assert(not toggle:Get() and calls==2)
    toggle:Set(true,false) assert(toggle:Get() and calls==2)
    local slider=t:Slider({Title="S",Value={Min=0,Max=4,Default=1},Step=0.5})
    slider:Set(1.7) assert(slider:Get()==1.5)
    slider:Set(6) assert(slider:Get()==4)
    local zone=child(slider.Frame,"Drag")
    local io={UserInputType="Touch",Position=vec(300,0)}
    zone.InputBegan:fire(io) assert(slider:Get()==1)
    io.Position=vec(900,0) input.InputChanged:fire(io) assert(slider:Get()==3)
    input.InputEnded:fire(io)
    local result={}
    local drop=t:Dropdown({Title="Quality",Values={"Low","Medium","High"}, Value="Medium",
        Callback=function(v) result[#result+1]=v end})
    local selector=child(drop.Frame,"Choice")
    local label=child(selector,"Selected")
    local chevron=child(selector,"Chevron")
    local list=child(drop.Frame,"Choices")
    local function checked(i)return child(child(list,"Option"..i),"Check").Visible end
    assert(selector.Text=="" and label.Text=="Medium" and #chevron:GetChildren()==2 and not list.Visible)
    assert(#result==0 and checked(2) and not checked(1))
    selector.Activated:fire()
    assert(list.Visible and chevron.Rotation==180 and list.Size.Y.Offset==108)
    child(list,"Option3").Activated:fire()
    assert(drop:Get()=="High" and label.Text=="High" and not drop:Set("Other"))
    assert(not list.Visible and chevron.Rotation==0 and result[1]=="High")
    selector.Activated:fire()
    assert(checked(3) and not checked(2))
    drop:Set("Medium",false)
    assert(not list.Visible and #result==1 and checked(2))
    drop:Lock() selector.Activated:fire() assert(not list.Visible)
    drop:Unlock()
    for i=1,8 do selector.Activated:fire() end
    assert(not list.Visible and chevron.Rotation==0)
    assert(t.Indicator.BackgroundTransparency==0 and other.Indicator.BackgroundTransparency==1)
    assert(child(child(b.Frame,"Action"),"Symbol"))
    assert(child(child(child(w.Gui,"Bounds"),"Window"),"Hide").Text=="")
    local many=other:Dropdown({Title="Large",Values={"1","2","3","4","5","6"}})
    child(many.Frame,"Choice").Activated:fire()
    assert(child(many.Frame,"Choices").Size.Y.Offset==144)
    local field=t:Input({Title="I"})
    local textbox=child(field.Frame,"Input")
    textbox.Focused:fire()
    textbox.Text="foo" textbox.FocusLost:fire() assert(field:Get()=="foo")
    local picker=t:Colorpicker({Title="C"})
    child(picker.Frame,"Swatch3").Activated:fire()
    assert(child(child(picker.Frame,"Swatch3"),"Check").Visible)
    assert(picker:Set("#aAbb00") and picker:Get():ToHex()=="aAbb00" and not picker:Set("bad"))
    input.InputBegan:fire({KeyCode="RightShift"},false) assert(w.Closed)
    child(child(w.Gui,"Bounds"),"Restore").Activated:fire() assert(not w.Closed)
    w:OnDestroy(function()calls=calls+1 end)
    local w2=UI:CreateWindow({Title="Test"})
    assert(w.Destroyed and calls==3)
    w2:Destroy()
    for _,event in pairs({input.InputBegan,input.InputChanged,input.InputEnded})do assert(next(event.callbacks)==nil) end
    local function expect(event,level)
        local entry=played[#played]
        assert(entry and entry.id=="rbxassetid://"..event and entry.volume==level,"sound "..event)
    end
    local function windowRoot(win) return child(child(win.Gui,"Bounds"),"Window") end
    delayed={} requests={}
    local ww=UI:CreateWindow({Title="Profile",Id="beta",SoundVolume=0.25})
    expect(9120132783,0.25)
    local root=windowRoot(ww)
    local profile=child(root,"Profile")
    local portrait=child(profile,"Portrait")
    assert(child(profile,"DisplayName").Text=="Example User" and child(profile,"Username").Text=="@example_user_1234567")
    local avatar=child(portrait,"Avatar")
    assert(avatar.Image=="rbxthumb://type=AvatarHeadShot&id=555&w=150&h=150")
    assert(profile.Size.Y.Offset==40 and portrait.Size.X.Offset==28 and portrait.Size.Y.Offset==28)
    assert(portrait.Position.X.Offset==6 and child(profile,"DisplayName").Position.X.Offset>34)
    assert(avatar.children[1].CornerRadius.Scale==1 and not portrait:FindFirstChild("Initial"))
    assert(child(portrait,"Placeholder").Visible and #requests==1)
    runNext() assert(avatar.Image~="pending" and #requests==2)
    runNext() assert(avatar.Image=="rbxassetid://555000" and #requests==3)
    avatar.IsLoaded=true
    avatar:GetPropertyChangedSignal("IsLoaded"):fire()
    assert(not child(portrait,"Placeholder").Visible)
    local nav=child(root,"Tabs")
    local pages=child(root,"Pages")
    if fn=="MaxiUI" then
        assert(nav.Position.Y.Offset+nav.Size.Y.Offset < profile.Position.Y.Offset and profile.Size.X.Offset<=pages.Position.X.Offset-14)
    else
        assert(pages.Position.Y.Offset+pages.Size.Y.Offset < profile.Position.Y.Offset)
        if fn=="MaxiUI_Compact" then assert(profile.Position.Y.Offset+profile.Size.Y.Offset<nav.Position.Y.Offset) end
    end
    local n=#played
    child(profile,"ShowNames").Activated:fire()
    assert(child(child(child(ww.Gui,"Bounds"),"Notice"),"Content").Text=="@example_user_1234567")
    assert(#played==n)
    assert(child(root,"Surface").BackgroundTransparency==0.02)
    local p=ww:Tab("ProfileTest")
    local button=p:Button({Title="Button"})
    assert(button.Frame.BackgroundTransparency==0.04)
    local pad=child(p.Page,"StrokeInset")
    assert(pad.PaddingLeft.Offset==3 and pad.PaddingTop.Offset==3 and pad.PaddingBottom.Offset==3)
    local right=pages.Size.X.Offset-button.Frame.Size.X.Offset-pad.PaddingLeft.Offset
    assert(right==6)
    button.Frame.MouseEnter:fire()
    local outline
    for _,v in ipairs(button.Frame.children) do if v.class=="UIStroke" then outline=v end end
    assert(outline and outline.Transparency==0.52 and outline.Thickness<pad.PaddingLeft.Offset)
    button.Frame.MouseLeave:fire()
    assert(outline.Transparency==0.925)
    local dropdown=p:Dropdown({Title="Hover",Values={"One","Two"}})
    child(dropdown.Frame,"Choice").Activated:fire()
    assert(dropdown.Frame.Size.X.Offset==button.Frame.Size.X.Offset)
    ww:SetTransparency(0)
    assert(button.Frame.BackgroundTransparency==0 and profile.BackgroundTransparency==0)
    ww:SetTransparency(0.7)
    assert(child(root,"Surface").BackgroundTransparency==0.5 and p:Paragraph({Title="New"}).Frame.BackgroundTransparency==0.55)
    ww:SetSoundVolume(0.36)
    ww:Open()
    assert(#played==n)
    ww:Notify("message")
    expect(9119802009,0.36)
    ww:Notify("more")
    assert(#played==n+1)
    ww:Close() ww:Close()
    expect(17628141786,0.36)
    assert(#played==n+2)
    ww:Open()
    expect(9120132783,0.36)
    ww:Destroy() ww:Destroy()
    assert(#played==n+4)
    expect(17628141786,0.36)
    n=#played
    ww=UI:CreateWindow({Profile=false,Sounds=false})
    assert(not windowRoot(ww):FindFirstChild("Profile"))
    ww:Notify("muted") ww:Close() ww:Destroy()
    assert(#played==n)
    ww=UI:CreateWindow({User={Anonymous=true},Sounds={Open=123,Notify=false,Close="rbxassetid://777"}})
    assert(not windowRoot(ww):FindFirstChild("Profile"))
    expect(123,0.22)
    ww:Notify("muted") ww:Close() ww:Destroy()
    expect(777,0.22)
    assert(#played==n+2)
    services.Players.LocalPlayer.UserId=-1
    ww=UI:CreateWindow({SoundVolume=0})
    assert(not child(child(windowRoot(ww),"Profile"),"Portrait"):FindFirstChild("Avatar"))
    ww:Destroy()
    assert(#played==n+2)
    services.Players.LocalPlayer.UserId=555
    delayed={} requests={}
    ww=UI:CreateWindow({Sounds=false})
    ww:Destroy()
    runNext()
    assert(#requests==1)
    delayed={} requests={}
    ww=UI:CreateWindow({Sounds=false})
    local fast=child(child(child(windowRoot(ww),"Profile"),"Portrait"),"Avatar")
    fast.IsLoaded=true
    runNext()
    assert(#requests==2 and fast.Image:match("^rbxthumb:"))
    ww:Destroy()
    print(fn.." compact profile, thumbnail retries, hover edges, audio and transparency OK")
    assert(#warnings==0,warnings[1])
    print(fn.." OK")
end
