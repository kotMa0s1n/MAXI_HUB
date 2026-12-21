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
local function moduleKeys()
-- Keystrokes, based on the submitted ryp#5687 layout.
return function(ctx)
    local input=game:GetService("UserInputService")
    local live,card,connections=false,nil,{}
    local function on(signal,fn) connections[#connections+1]=signal:Connect(fn) end
    return function(enabled)
        live=false
        for _,connection in ipairs(connections) do connection:Disconnect() end
        connections={}
        if card then card:Destroy() card=nil end
        if not enabled then return end
        live=true
        card=ctx.panel("Keys",162,182)
        local view=ctx.bounds.AbsoluteSize
        local dx=math.clamp(view.X-196,0,math.max(0,view.X-162))
        if view.X<920 then dx=8 end
        card.Position=UDim2.fromOffset(dx,math.max(0,(view.Y-182)/2))
        local root=card
        root.Visible=true
        local keys,counts,held={}, {}, {}
        local function key(name,text,x,y,w,h)
            local label=ctx.label(root,name,text,x,y,w,h)
            label.BackgroundColor3=ctx.tile
            label.BackgroundTransparency=0.1
            keys[name]=label
        end
        local grip=ctx.label(root,"Grip","",0,0,162,16)
        grip.Active=true
        local handle=ctx.label(root,"DragHandle","",63,6,36,3)
        handle.BackgroundTransparency=0.4 handle.BackgroundColor3=ctx.white
        local drag,start,x,y
        local function clampPos(a,b)
            local v=ctx.bounds.AbsoluteSize
            root.Position=UDim2.fromOffset(math.clamp(a,0,math.max(0,v.X-root.Size.X.Offset)),math.clamp(b,0,math.max(0,v.Y-root.Size.Y.Offset)))
        end
        on(grip.InputBegan,function(io)
            if io.UserInputType==Enum.UserInputType.Touch or io.UserInputType==Enum.UserInputType.MouseButton1 then
                drag,start=io,io.Position
                x=root.AbsolutePosition.X-ctx.bounds.AbsolutePosition.X
                y=root.AbsolutePosition.Y-ctx.bounds.AbsolutePosition.Y
            end
        end)
        on(input.InputChanged,function(io)
            if drag and (io==drag or (drag.UserInputType==Enum.UserInputType.MouseButton1 and io.UserInputType==Enum.UserInputType.MouseMovement)) then
                clampPos(x+io.Position.X-start.X,y+io.Position.Y-start.Y)
            end
        end)
        key("W","W",59,16,44,32)
        for i,k in ipairs({"A","S","D"}) do key(k,k,9+(i-1)*50,53,44,32) end
        key("Space","SPACE",9,90,144,26)
        key("L","L  0 CPS",9,121,69,41)
        key("R","R  0 CPS",84,121,69,41)
        ctx.widgetGrip(root,148,174,on,function(w,h)
            grip.Size=UDim2.fromOffset(w,16)
            handle.Position=UDim2.fromOffset(math.floor(w/2)-18,6)
            local inner=w-18
            for _,k in ipairs({"W","A","S","D","Space","L","R"}) do
                local b=keys[k]
                local half=k=="L" or k=="R"
                local cw=half and (inner-6)/2 or (k=="Space" and inner or (inner-12)/3)
                local i=(k=="W" or k=="S" or k=="R") and 1 or (k=="D" and 2 or 0)
                b.Position=UDim2.fromOffset(9+i*(cw+6),b.Position.Y.Offset)
                b.Size=UDim2.fromOffset(cw,half and h-141 or b.Size.Y.Offset)
            end
        end)
        local function paint(k,down)
            keys[k].BackgroundColor3=down and ctx.accent or ctx.tile
            keys[k].TextColor3=down and ctx.dark or ctx.white
        end
        local function click(k)
            counts[k]=(counts[k] or 0)+1
            keys[k].Text=k.."  "..counts[k].." CPS"
            task.delay(1,function()
                if not live or root~=card then return end
                counts[k]=counts[k]-1
                keys[k].Text=k.."  "..counts[k].." CPS"
            end)
        end
        local function resolve(io)
            local typ=io.UserInputType
            if typ==Enum.UserInputType.Touch then return "Touch" end
            if typ==Enum.UserInputType.MouseButton1 then return "L" end
            if typ==Enum.UserInputType.MouseButton2 then return "R" end
            if typ==Enum.UserInputType.Keyboard then return io.KeyCode.Name end
        end
        local touches,taps=0,0
        local function touch()
            handle.Visible=taps==0
            grip.Text=taps>0 and (touches.." TOUCH   /   "..taps.." TPS") or ""
        end
        on(input.InputBegan,function(io)
            if input:GetFocusedTextBox() or held[io] then return end
            local k=resolve(io)
            if k=="Touch" then
                touches=touches+1 taps=taps+1 touch() held[io]=k
                task.delay(1,function()
                    if live and root==card then taps=taps-1 touch() end
                end)
            elseif keys[k] and (k~="L" and k~="R" or io.UserInputType~=Enum.UserInputType.Keyboard) then
                held[io]=k paint(k,true)
                if k=="L" or k=="R" then click(k) end
            end
        end)
        on(input.InputEnded,function(io)
            if drag==io then drag=nil end
            local k=held[io]
            held[io]=nil
            if k=="Touch" then touches=math.max(0,touches-1) touch()
            elseif k then paint(k,false) end
        end)
        on(input.WindowFocusReleased,function()
            drag=nil held={} touches=0 touch()
            for k in pairs(keys) do paint(k,false) end
        end)
    end
end

end
local factory=moduleKeys()
local name="Keys"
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
