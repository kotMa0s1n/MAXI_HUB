-- MaxiUI 1.6.6 | Client UI module. Embedded profile media with an offline fallback.
-- Return value: UI. Call UI:CreateWindow(), then window:Tab() and tab:Button().
local DEFAULT = "Sidebar"

local UI = {Version = "1.6.6"}
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
-- Roblox Creator Store. Open / Notify: Pro Sound Effects. Close: Xellen (@X3ll3n).
local defaultSounds = {Open=9120132783, Notify=9119802009, Close=17628141786}
local Input = game:GetService("UserInputService")
local Tween = game:GetService("TweenService")
local Text = game:GetService("TextService")
local U, O, V, C = UDim2.new, UDim2.fromOffset, Vector2.new, Color3.fromHex
local layouts = {
    Sidebar = {w=594, h=418, accent="#66E1B9", base="#101518", card="#1D252B", radius=14},
    Top = {w=590, h=430, accent="#BBA5FF", base="#15131F", card="#252336", radius=16},
    Compact = {w=438, h=345, accent="#77CAFF", base="#0E1620", card="#192739", radius=9},
}
local white, dim, ink = C("#F1F5FC"), C("#A5B1C2"), C("#0D1520")
local bold, plain = Enum.Font.GothamBold, Enum.Font.Gotham
local function new(kind, parent, props, radius)
    local obj = Instance.new(kind)
    if obj:IsA("GuiObject") then
        obj.BorderSizePixel = 0
        obj.BackgroundTransparency = props.BackgroundColor3 and 0 or 1
        if obj:IsA("GuiButton") then obj.AutoButtonColor = false end
    end
    for k,v in pairs(props) do obj[k] = v end
    if radius then new("UICorner", obj, {CornerRadius=UDim.new(0,radius)}) end
    obj.Parent = parent
    return obj
end
local function box(parent, name, size, pos, fill, r)
    return new("Frame",parent,{Name=name, Size=size, Position=pos, BackgroundColor3=fill},r)
end
local function word(parent, name, title, size, pos, fontSize, color, heavy, action)
    return new(action and "TextButton" or "TextLabel",parent,{
        Name=name, Size=size, Position=pos, Text=title, TextSize=fontSize,
        TextColor3=color, Font=heavy and bold or plain, TextTruncate=Enum.TextTruncate.AtEnd,
        TextXAlignment=action and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
    })
end
local function roundedButton(parent, name, title, size, pos, fill, color)
    local b = word(parent,name,title,size,pos,13,color,true,true)
    b.BackgroundTransparency,b.BackgroundColor3 = 0,fill
    new("UICorner",b,{CornerRadius=UDim.new(0,9)})
    return b
end
-- Draw small icons with Roblox objects. Font coverage varies between clients.
local function edge(obj, color, alpha)
    return new("UIStroke",obj,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,
        Color=color,Thickness=1,Transparency=alpha})
end
local function shade(obj,from,to,angle)
    obj.BackgroundColor3=C("#FFFFFF")
    new("UIGradient",obj,{Color=ColorSequence.new(from,to),Rotation=angle or 0})
end
-- Native 32px mark sampled from MH-1.webp. No asset fetch.
local logoRows={
    {7,6,1,"#07b9a2"},
    {24,6,1,"#05d7ba"},
    {6,7,4,"#04b7a0"},
    {22,7,3,"#04d9bc"},
    {6,8,5,"#03b8a2"},
    {21,8,4,"#04dabc"},
    {6,9,6,"#03b8a3"},
    {20,9,5,"#03d9ba"},
    {6,10,8,"#03baa4"},
    {18,10,7,"#04d6b9"},
    {6,11,9,"#03b9a4"},
    {17,11,8,"#04d3b7"},
    {6,12,19,"#03c3ab"},
    {6,13,19,"#03c1a9"},
    {6,14,19,"#03bca6"},
    {6,15,4,"#03a493"},
    {12,15,7,"#03bca5"},
    {21,15,4,"#04cbb0"},
    {6,16,4,"#04a090"},
    {14,16,4,"#03b8a3"},
    {21,16,4,"#04c8af"},
    {6,17,4,"#049a8c"},
    {15,17,2,"#06b29c"},
    {21,17,4,"#03c3ab"},
    {6,18,4,"#039487"},
    {21,18,4,"#04bea8"},
    {6,19,4,"#038e83"},
    {21,19,4,"#05b9a4"},
    {6,20,4,"#03887f"},
    {21,20,4,"#04b3a0"},
    {6,21,4,"#048379"},
    {14,21,4,"#05998b"},
    {21,21,4,"#05ae9b"},
    {7,22,3,"#027f77"},
    {13,22,6,"#049789"},
    {21,22,4,"#04a897"},
    {7,23,3,"#047c75"},
    {14,23,11,"#039b8d"},
    {9,24,1,"#047871"},
    {15,24,10,"#03998b"},
    {16,25,9,"#039588"},
    {18,26,6,"#039386"},
    {19,27,3,"#048f82"}
}
local function contextFor(player,gui,bounds,accent)
    local ctx={player=player,gui=gui,bounds=bounds,id=gui.Name,accent=accent,dark=ink,
        white=white,tile=C("#253239"),touch=Input.TouchEnabled==true}
    function ctx.panel(name,w,h)
        local p=box(bounds,name,O(w,h),O(0,0),C("#10191E"),12)
        p.BackgroundTransparency=0.06
        p.ZIndex=3
        edge(p,accent,0.65)
        return p
    end
    function ctx.overlay(name)
        local p=box(bounds,name,U(1,0,1,0),O(0,0))
        p.ZIndex=12
        return p
    end
    function ctx.label(root,name,title,x,y,w,h)
        local b=word(root,name,title,O(w,h),O(x,y),12,white,true)
        b.TextXAlignment=Enum.TextXAlignment.Center
        new("UICorner",b,{CornerRadius=UDim.new(0,7)})
        return b
    end
    function ctx.button(root,name,title,pos,size)
        local b=roundedButton(root,name,title,size,pos,ctx.tile,white)
        if title~="" then edge(b,accent,0.45) end
        return b
    end
    -- Tiny stand-alone widgets have no full window controller.
    function ctx.widgetGrip(frame,minW,minH,connect,changed)
        local g=word(frame,"Resize","",O(22,22),U(1,-22,1,-22),12,white,false,true)
        g.ZIndex=7
        for i=1,3 do
            local mark=box(g,"Corner",O(i*3,2),U(1,-5-i*3,1,-4-i*2),accent,1)
            mark.Rotation=-45
        end
        local active,origin,startW,startH,x,y
        local function handle(io)
            local view=bounds.AbsoluteSize
            local w=math.floor(math.clamp(startW+io.Position.X-origin.X,minW,math.max(minW,view.X-x)))
            local h=math.floor(math.clamp(startH+io.Position.Y-origin.Y,minH,math.max(minH,view.Y-y)))
            frame.Size=O(w,h)
            if changed then changed(w,h) end
        end
        connect(g.InputBegan,function(io)
            if io.UserInputType~=Enum.UserInputType.Touch and io.UserInputType~=Enum.UserInputType.MouseButton1 then return end
            active,origin=io,io.Position
            startW,startH=frame.Size.X.Offset,frame.Size.Y.Offset
            x,y=frame.AbsolutePosition.X-bounds.AbsolutePosition.X,frame.AbsolutePosition.Y-bounds.AbsolutePosition.Y
            frame.Position=O(x,y)
        end)
        connect(Input.InputChanged,function(io)
            if active and (io==active or (active.UserInputType==Enum.UserInputType.MouseButton1 and io.UserInputType==Enum.UserInputType.MouseMovement)) then handle(io) end
        end)
        connect(Input.InputEnded,function(io) if active==io then active=nil end end)
        connect(Input.WindowFocusReleased,function() active=nil end)
        connect(bounds:GetPropertyChangedSignal("AbsoluteSize"),function()
            active=nil
            local v=bounds.AbsoluteSize
            local w,h=math.max(minW,math.min(v.X,frame.Size.X.Offset)),math.max(minH,math.min(v.Y,frame.Size.Y.Offset))
            frame.Position=O(math.clamp(frame.AbsolutePosition.X-bounds.AbsolutePosition.X,0,math.max(0,v.X-w)),
                math.clamp(frame.AbsolutePosition.Y-bounds.AbsolutePosition.Y,0,math.max(0,v.Y-h)))
            frame.Size=O(w,h)
            if changed then changed(w,h) end
        end)
    end
    return ctx
end
local function brand(parent,pos)
    local badge=box(parent,"Mark",O(32,32),pos,C("#061A23"),16)
    edge(badge,C("#20C9B0"),0.55)
    for i,r in ipairs(logoRows) do
        box(badge,"MH"..i,O(r[3],1),O(r[1],r[2]),C(r[4]))
    end
    return badge
end
local function moduleFreeCam()
-- Free camera. Only HUD elements hidden by this session are restored.
return function(ctx)
    local input=game:GetService("UserInputService")
    local run=game:GetService("RunService")
    local actions=game:GetService("ContextActionService")
    local saved,layer,links=nil,nil,{}
    local function watch(s,fn) links[#links+1]=s:Connect(fn) end
    local action="MaxiCam_"..ctx.id
    local hidden,core={},{}
    local function hideHUD()
        local pg=ctx.gui.Parent
        local function hide(item)
            if not saved or item==ctx.gui or not item:IsA("ScreenGui") then return end
            if item.Name:match("^MaxiUI_") or item.Name:match("^MaxiMini_") or item.Name:match("^MaxiCursor_") then return end
            if item.Enabled then hidden[item]=true item.Enabled=false end
        end
        if pg then
            for _,item in ipairs(pg:GetChildren()) do hide(item) end
            if pg.ChildAdded then watch(pg.ChildAdded,hide) end
        end
        -- Leave the Roblox system menu alone. Some clients forbid CoreGui control.
        pcall(function()
            local starter=game:GetService("StarterGui")
            for _,k in ipairs({"Health","Backpack","Chat","PlayerList","EmotesMenu"}) do
                pcall(function()
                    local t=Enum.CoreGuiType[k]
                    if starter:GetCoreGuiEnabled(t) then
                        starter:SetCoreGuiEnabled(t,false)
                        core[t]=starter
                    end
                end)
            end
        end)
    end
    local function showHUD()
        for item in pairs(hidden) do
            pcall(function() if item.Parent then item.Enabled=true end end)
        end
        for t,starter in pairs(core) do pcall(function() starter:SetCoreGuiEnabled(t,true) end) end
        hidden={} core={}
    end
    local function release()
        for _,c in ipairs(links) do c:Disconnect() end
        links={}
        showHUD()
        if layer then layer:Destroy() layer=nil end
        ctx.freeLook=nil
        if not saved then return end
        local state=saved
        saved=nil
        pcall(function() actions:UnbindAction(action) end)
        pcall(function()
            state.camera.CFrame=state.cf
            state.camera.Focus=state.focus
            state.camera.FieldOfView=state.fov
            state.camera.CameraType=state.kind
        end)
        input.MouseBehavior=state.mouse
        input.MouseIconEnabled=state.icon
        ctx.returnMenu()
    end
    return function(enable)
        release()
        if not enable then return end
        local cam=assert(workspace.CurrentCamera,"Camera unavailable")
        local touch=input.TouchEnabled
        saved={camera=cam,cf=cam.CFrame,focus=cam.Focus,kind=cam.CameraType,
            fov=cam.FieldOfView,mouse=input.MouseBehavior,icon=input.MouseIconEnabled}
        local pitch,yaw=cam.CFrame:ToOrientation()
        local pos=cam.CFrame.Position
        local vel=Vector3.new()
        local zoom,target=cam.FieldOfView,cam.FieldOfView
        local nav=1
        local down,presses={},{}
        local stick,look,knob,base,move
        local vx,vz,dx,dy=0,0,0,0
        local function reset()
            down={} presses={} stick=nil look=nil
            vx,vz,dx,dy=0,0,0,0
            vel=Vector3.new()
            if knob then knob.Position=UDim2.fromOffset(38,38) end
        end
        local function key(k) return down[k] and 1 or 0 end
        local function capture(_,state,io)
            if input:GetFocusedTextBox() then down[io.KeyCode.Name]=nil return Enum.ContextActionResult.Pass end
            down[io.KeyCode.Name]=state==Enum.UserInputState.Begin or state==Enum.UserInputState.Change
            return Enum.ContextActionResult.Sink
        end
        local K=Enum.KeyCode
        actions:BindActionAtPriority(action,capture,false,3001,K.W,K.S,K.A,K.D,K.E,K.Q,K.Up,K.Down,K.U,K.J,K.H,K.K,K.Y,K.I,
            K.Thumbstick1,K.Thumbstick2,K.ButtonL2,K.ButtonR2,K.ButtonX,K.ButtonY)
        cam.CameraType=Enum.CameraType.Scriptable
        hideHUD()
        ctx.hideMenu()
        local free,right=false,false
        local function applyMouse()
            if not input.MouseEnabled and touch then return end
            local pointing=free and not right
            input.MouseBehavior=pointing and Enum.MouseBehavior.Default or Enum.MouseBehavior.LockCenter
            input.MouseIconEnabled=pointing
            dx,dy=0,0
        end
        ctx.freeLook=function(value)
            free=value
            applyMouse()
        end
        watch(input.InputBegan,function(io,processed)
            if processed or input:GetFocusedTextBox() then return end
            if io.KeyCode==K.F and not (ctx.binding and ctx.binding()) then
                free=not free
                applyMouse()
            elseif io.UserInputType==Enum.UserInputType.MouseButton2 then
                right=true applyMouse()
            end
        end)
        watch(input.WindowFocusReleased,function() right=false applyMouse() end)
        if touch then
            layer=ctx.overlay("FreeCam")
            layer.ZIndex=1
            local pad=ctx.button(layer,"Pan","",UDim2.fromScale(0,0),UDim2.fromScale(1,1))
            pad.BackgroundTransparency=1
            pad.Active=true
            watch(pad.InputBegan,function(io)
                if io.UserInputType==Enum.UserInputType.Touch and not look then look=io end
            end)
            base=ctx.button(layer,"Stick","",UDim2.new(0,22,1,-136),UDim2.fromOffset(116,116))
            base.BackgroundTransparency=0.28
            base:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(1,0)
            knob=ctx.label(base,"Knob","",38,38,40,40)
            knob.BackgroundColor3=ctx.accent knob.BackgroundTransparency=0
            knob:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(1,0)
            move=function(io)
                local x=(io.Position.X-base.AbsolutePosition.X-58)/38
                local y=(io.Position.Y-base.AbsolutePosition.Y-58)/38
                local len=math.max(1,math.sqrt(x*x+y*y))
                vx,vz=x/len,y/len
                knob.Position=UDim2.fromOffset(38+38*vx,38+38*vz)
            end
            watch(base.InputBegan,function(io)
                if io.UserInputType==Enum.UserInputType.Touch and not stick then stick=io move(io) end
            end)
            for i,k in ipairs({"UP","DOWN","IN","OUT"}) do
                local x=i<=2 and -80 or -148
                local y=i%2==1 and -132 or -74
                local b=ctx.button(layer,k,k,UDim2.new(1,x,1,y),UDim2.fromOffset(62,52))
                watch(b.InputBegan,function(io)
                    if io.UserInputType==Enum.UserInputType.Touch then presses[io]=k down[k]=true end
                end)
            end
            local exit=ctx.button(layer,"Exit","Exit camera",UDim2.new(1,-132,0,10),UDim2.fromOffset(120,46))
            watch(exit.Activated,function() ctx.stop("FreeCam") end)
        else
            applyMouse()
            ctx.status("FreeCam","F for cursor   /   Shift + P to exit")
        end
        watch(input.InputEnded,function(io)
            if io.UserInputType==Enum.UserInputType.MouseButton2 then right=false applyMouse() end
            if io==look then look=nil end
            if io==stick then stick=nil vx,vz=0,0 knob.Position=UDim2.fromOffset(38,38) end
            if presses[io] then down[presses[io]]=nil presses[io]=nil end
        end)
        watch(input.InputChanged,function(io,processed)
            if io==stick then
                move(io)
            elseif io==look or (io.UserInputType==Enum.UserInputType.MouseMovement and (not free or right)) then
                dx=dx+io.Delta.X dy=dy+io.Delta.Y
            elseif io.UserInputType==Enum.UserInputType.MouseWheel and not processed then
                target=math.clamp(target-io.Position.Z*4,5,120)
            end
        end)
        watch(input.WindowFocusReleased,reset)
        watch(ctx.player.CharacterRemoving,function() ctx.stop("FreeCam") end)
        watch(workspace:GetPropertyChangedSignal("CurrentCamera"),function()
            if workspace.CurrentCamera~=cam then ctx.stop("FreeCam") end
        end)
        local function axis(n)
            return math.sign(n)*math.max(0,math.abs(n)-0.12)/0.88
        end
        local function step(dt)
            dt=math.min(dt,0.08)
            local sx,sy,rx,ry,rise=0,0,0,0,0
            if input.GamepadEnabled then
                for _,obj in ipairs(input:GetGamepadState(Enum.UserInputType.Gamepad1)) do
                    local p=obj.Position
                    if obj.KeyCode==K.Thumbstick1 then sx,sy=axis(p.X),axis(p.Y)
                    elseif obj.KeyCode==K.Thumbstick2 then rx,ry=axis(p.X),axis(p.Y)
                    elseif obj.KeyCode==K.ButtonR2 then rise=rise+p.Z
                    elseif obj.KeyCode==K.ButtonL2 then rise=rise-p.Z end
                end
            end
            nav=math.clamp(nav+dt*(key("Up")-key("Down")),0.05,4)
            local slow=input:IsKeyDown(K.LeftShift) or input:IsKeyDown(K.RightShift)
            local speed=ctx.settings.flySpeed*nav*(slow and 0.25 or 1)
            local goal=Vector3.new(vx+sx+key("D")-key("A")+key("K")-key("H"),
                rise+key("E")-key("Q")+key("I")-key("Y")+key("UP")-key("DOWN"),
                vz-sy+key("S")-key("W")+key("J")-key("U"))
            if goal.Magnitude>1 then goal=goal.Unit end
            vel=vel:Lerp(goal*speed,1-math.exp(-11*dt))
            target=math.clamp(target+dt*42*(key("OUT")-key("IN")+key("ButtonX")-key("ButtonY")),5,120)
            zoom=zoom+(target-zoom)*(1-math.exp(-14*dt))
            local gain=math.tan(math.rad(zoom*0.5))/math.tan(math.rad(35))
            yaw=yaw-(dx*0.004+rx*dt*2.7)*gain
            pitch=math.clamp(pitch-(dy*0.004-ry*dt*2.7)*gain,-1.56,1.56)
            dx,dy=0,0
            local rot=CFrame.fromOrientation(pitch,yaw,0)
            pos=pos+rot:VectorToWorldSpace(vel)*dt
            local cf=CFrame.new(pos)*rot
            cam.CFrame=cf
            cam.FieldOfView=zoom
            local hit=workspace:Raycast(pos,cf.LookVector*512)
            cam.Focus=cf*CFrame.new(0,0,-(hit and math.max(0.5,hit.Distance) or 512))
        end
        watch(run.RenderStepped,function(dt)
            if not saved then return end
            local ok,err=pcall(step,dt)
            if not ok then ctx.stop("FreeCam",tostring(err)) end
        end)
    end
end

end
local factory=moduleFreeCam()
local name="FreeCam"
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
