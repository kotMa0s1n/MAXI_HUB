-- Self-contained preview. Start this file alone.
local function getUI()
-- MaxiUI 1.6.0 | Client UI module. Only Roblox content IDs for media.
-- Return value: UI. Call UI:CreateWindow(), then window:Tab() and tab:Button().
local DEFAULT = "Sidebar"

local UI = {Version = "1.6.0"}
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
local paths={
    eye={{1,9,5,5},{5,5,9,4},{9,4,13,5},{13,5,17,9},{17,9,13,13},{13,13,9,14},{9,14,5,13},{5,13,1,9},{9,8,9,10}},
    crosshair={{4,6,6,4},{12,4,14,6},{14,12,12,14},{4,12,6,14},{9,1,9,5},{9,13,9,17},{1,9,5,9},{13,9,17,9},{9,9,9,9}},
    globe={{2,9,4,4},{4,4,9,2},{9,2,14,4},{14,4,16,9},{16,9,14,14},{14,14,9,16},{9,16,4,14},{4,14,2,9},{2,9,16,9},{9,2,7,9},{7,9,9,16},{9,2,11,9},{11,9,9,16}},
    power={{9,2,9,9},{5,4,2,8},{2,8,3,13},{3,13,9,16},{9,16,15,13},{15,13,16,8},{16,8,13,4}},
    radar={{2,9,4,4},{4,4,9,2},{9,2,12,3},{15,6,16,9},{16,9,14,14},{14,14,9,16},{9,16,4,14},{4,14,2,9},{9,9,16,2},{6,8,7,7},{10,12,11,11}},
    down={{4,7,9,12},{9,12,14,7}},
    arrow={{3,9,15,9},{10,4,15,9},{10,14,15,9}},
    minus={{4,9,14,9}},
    close={{4,4,14,14},{14,4,4,14}},
    check={{3,9,7,13},{7,13,15,5}},
    home={{2,8,9,2},{9,2,16,8},{4,7,4,15},{14,7,14,15},{4,15,14,15},{9,15,9,11}},
    settings={{2,4,16,4},{2,9,16,9},{2,14,16,14},{6,2,6,6},{12,7,12,11},{7,12,7,16}},
    chart={{4,10,4,15},{9,3,9,15},{14,7,14,15}},
    plus={{3,9,15,9},{9,3,9,15}},
    layers={{2,6,9,2},{9,2,16,6},{16,6,9,10},{9,10,2,6},{2,11,9,15},{9,15,16,11}},
    sparkle={{9,1,11,7},{11,7,17,9},{17,9,11,11},{11,11,9,17},{9,17,7,11},{7,11,1,9},{1,9,7,7},{7,7,9,1}},
}
paths["sliders-horizontal"]=paths.settings
local function glyph(parent,name,kind,pos,color)
    local holder=box(parent,name,O(18,18),pos)
    for i,coords in ipairs(paths[kind] or paths.layers) do
        local x,y,x2,y2=table.unpack(coords)
        local dx,dy=x2-x,y2-y
        local line=box(holder,"Line"..i,O(math.sqrt(dx*dx+dy*dy)+1,2),O((x+x2)/2,(y+y2)/2),color,1)
        line.AnchorPoint=V(0.5,0.5)
        line.Rotation=math.deg(math.atan2(dy,dx))
    end
    return holder
end
local function invoke(fn,...)
    if type(fn) ~= "function" then return end
    local ok,err = pcall(fn,...)
    if not ok then warn("[MaxiUI] "..tostring(err)) end
end
local function pointer(io)
    return io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch
end
local function scroll(parent,name,horizontal,size,pos,gap)
    local s = new("ScrollingFrame",parent,{
        Name=name, Size=size, Position=pos, CanvasSize=O(0,0), ScrollBarThickness=3,
        ScrollBarImageColor3=dim, ScrollBarImageTransparency=0.55,
        ScrollingDirection=horizontal and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y,
        AutomaticCanvasSize=horizontal and Enum.AutomaticSize.X or Enum.AutomaticSize.Y,
    })
    new("UIListLayout",s,{Padding=UDim.new(0,gap), SortOrder=Enum.SortOrder.LayoutOrder,
        FillDirection=horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical})
    return s
end

-- Build a static portrait without touching the live character or first-person camera.
-- Only render geometry, meshes and textures. Never put character scripts in PlayerGui.
local function makePortrait(avatar,character)
    local head=character and character:FindFirstChild("Head")
    if not head or not head:IsA("BasePart") then return end
    local view=new("ViewportFrame",nil,{
        Name="Portrait3D", Size=U(1,0,1,0), Visible=false, ZIndex=2,
        Ambient=C("#D8DFEA"), LightColor=C("#FFF8EC"), LightDirection=Vector3.new(-1,-1,1),
    })
    local ok=pcall(function()
        new("UICorner",view,{CornerRadius=UDim.new(1,0)})
        local world=new("WorldModel",view,{Name="PortraitModel"})
        local function copy(part)
            local mesh=part:Clone()
            if not mesh then return false end
            for _,item in ipairs(mesh:GetDescendants()) do
                if not (item:IsA("DataModelMesh") or item:IsA("Decal")
                    or item:IsA("SurfaceAppearance") or item:IsA("Bone")
                    or item:IsA("FaceControls")) then
                    item:Destroy()
                elseif item:IsA("Decal") then
                    item.Transparency=0
                    pcall(function() item.LocalTransparencyModifier=0 end)
                end
            end
            mesh.Anchored=true
            mesh.CanCollide=false
            mesh.LocalTransparencyModifier=0
            mesh.Transparency=0
            mesh.CFrame=head.CFrame:ToObjectSpace(part.CFrame)
            mesh.Parent=world
            return true
        end
        assert(copy(head),"Could not copy head")
        for _,item in ipairs(character:GetChildren()) do
            if item:IsA("Accessory") then
                local handle=item:FindFirstChild("Handle")
                if handle and handle:IsA("BasePart") then
                    local joint=handle:FindFirstChild("AccessoryWeld")
                    local attached=joint and joint:IsA("Weld") and joint.Part1==head
                    for _,point in ipairs(handle:GetChildren()) do
                        if point:IsA("Attachment") and head:FindFirstChild(point.Name) then
                            attached=true
                            break
                        end
                    end
                    if attached then pcall(copy,handle) end
                end
            end
        end
        local size=head.Size
        local center=Vector3.new(0,size.Y*0.1,0)
        local dist=math.max(size.X*1.14,size.Y*1.72,size.Z)*1.87+size.Z*0.36
        local camera=new("Camera",view,{Name="PortraitCamera",FieldOfView=30,
            CFrame=CFrame.lookAt(center+Vector3.new(0,0,-dist),center)})
        view.CurrentCamera=camera
        view.Parent=avatar
    end)
    if ok then return view end
    view:Destroy()
end

local function bindPortrait(win,player,avatar,placeholder,track,mode)
    if mode~="Photo" and mode~="3D" then mode="Auto" end
    local id=player.UserId
    local photo,view
    local confirmed,allowRaw,building=false,false,false
    local function live()
        return not win.Destroyed and win.Gui.Parent and avatar.Parent
    end
    local function ready()
        return photo and photo.IsLoaded and (confirmed or allowRaw or mode=="Photo")
    end
    local function refresh()
        if not live() then return end
        local showPhoto=ready() and (not view or mode=="Photo" or (confirmed and mode=="Auto"))
        if photo then photo.ImageTransparency=showPhoto and 0 or 1 end
        if view then view.Visible=not showPhoto end
        placeholder.Visible=not (showPhoto or view)
    end
    local function portrait(force)
        if not live() or (view and not force) or (ready() and (mode=="Photo" or (confirmed and mode=="Auto"))) then return end
        local function install(character)
            if not live() then return false end
            local ok,model=pcall(makePortrait,avatar,character)
            if not ok or not model then return false end
            if view then view:Destroy() end
            view=model
            refresh()
            return true
        end
        if install(player.Character) or id<=0 or building then return end
        -- A custom character can have no Head, or a head that disallows cloning.
        building=true
        task.spawn(function()
            local ok,model=pcall(function() return Players:CreateHumanoidModelFromUserIdAsync(id) end)
            building=false
            if ok and model then
                if not view and live() then
                    install(model)
                end
                model:Destroy()
            end
        end)
    end
    function win:SetAvatarMode(value)
        if self.Destroyed or (value~="Auto" and value~="3D" and value~="Photo") then return false end
        mode=value
        if value=="3D" then portrait(true) end
        refresh()
        return true
    end
    if id>0 then
        photo=new("ImageLabel",avatar,{
            Name="Avatar",Size=U(1,0,1,0),ScaleType=Enum.ScaleType.Crop,ZIndex=2,ImageTransparency=1,
            Image=("rbxthumb://type=AvatarHeadShot&id=%.0f&w=150&h=150"):format(id),
        })
        new("UICorner",photo,{CornerRadius=UDim.new(1,0)})
        track(photo:GetPropertyChangedSignal("IsLoaded"),refresh)
        local sizes={Enum.ThumbnailSize.Size150x150,Enum.ThumbnailSize.Size100x100,Enum.ThumbnailSize.Size352x352}
        local function requestPhoto(attempt)
            if not live() or (confirmed and ready()) then return end
            local ok,url,complete=pcall(function()
                return Players:GetUserThumbnailAsync(id,Enum.ThumbnailType.HeadShot,sizes[attempt])
            end)
            if not live() or (confirmed and ready()) then return end
            if ok and complete and type(url)=="string" and url~="" then
                photo.Image=url
                confirmed=true
                refresh()
            end
            if attempt<#sizes and not (confirmed and ready()) then
                task.delay(attempt*1.5,function() requestPhoto(attempt+1) end)
            end
        end
        task.spawn(requestPhoto,1)
        task.delay(2,function()
            if not live() then return end
            allowRaw=true
            refresh()
        end)
    end
    if player.CharacterAdded then
        track(player.CharacterAdded,function()
            task.delay(0.65,function() portrait(true) end)
        end)
    end
    if player.CharacterAppearanceLoaded then
        track(player.CharacterAppearanceLoaded,function(char)
            if char==player.Character then portrait(true) end
        end)
    end
    refresh()
    task.delay((mode=="3D" or id<=0) and 0 or 0.65,function() portrait(false) end)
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
local function moduleAntiAFK()
-- Based on the supplied MAXI HUB anti-idle script. No polling.
return function(ctx)
    local idle
    return function(on)
        if idle then idle:Disconnect() idle=nil end
        if not on then return end
        local device=game:GetService("VirtualUser")
        idle=ctx.player.Idled:Connect(function()
            local ok=pcall(function()
                device:CaptureController()
                device:ClickButton2(Vector2.new(0,0))
            end)
            if not ok then
                ctx.stop("AntiAFK","Idle input is unavailable on this client.")
            else
                ctx.status("AntiAFK","Idle input sent")
            end
        end)
    end
end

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
local function moduleMovement()
return function(ctx)
    local current,added,watching
    local saved,last={},{}
    local function restore()
        if watching then watching:Disconnect() watching=nil end
        if current and current.Parent then
            for k,v in pairs(saved) do
                if current[k]==last[k] then current[k]=v end
            end
        end
        current=nil saved={} last={}
    end
    local function apply()
        if not current then return end
        local function set(k,v)
            if saved[k]==nil then saved[k]=current[k] end
            current[k]=v last[k]=v
        end
        set("WalkSpeed",ctx.settings.speed)
        if current.UseJumpPower then
            set("JumpPower",ctx.settings.jump)
        else
            set("JumpHeight",ctx.settings.jump^2/(2*math.max(workspace.Gravity,1)))
        end
    end
    local function bind(character)
        restore()
        if not character then return end
        local function attach(h)
            if not h:IsA("Humanoid") then return end
            if watching then watching:Disconnect() watching=nil end
            current=h
            apply()
        end
        local h=character:FindFirstChildOfClass("Humanoid")
        if h then attach(h) else watching=character.ChildAdded:Connect(attach) end
    end
    ctx.refreshMotion=apply
    return function(enable)
        if added then added:Disconnect() added=nil end
        restore()
        if enable then
            added=ctx.player.CharacterAdded:Connect(bind)
            bind(ctx.player.Character)
        end
    end
end

end
local function moduleAim()
-- Based on the readable AIM-BOT.lua in maxkiti01. One input handler in the host.
return function(ctx)
    local players=game:GetService("Players")
    local run=game:GetService("RunService")
    local signal,screen
    return function(enable)
        if signal then signal:Disconnect() signal=nil end
        if screen then screen:Destroy() screen=nil end
        if not enable then return end
        local cfg=ctx.settings
        screen=Instance.new("ScreenGui")
        screen.Name="MaxiAim_"..ctx.id
        screen.ResetOnSpawn=false
        screen.ScreenInsets=Enum.ScreenInsets.None
        screen.DisplayOrder=ctx.gui.DisplayOrder-1
        screen.Parent=ctx.gui.Parent
        local circle=Instance.new("Frame")
        circle.Name="Radius"
        circle.AnchorPoint=Vector2.new(0.5,0.5)
        circle.Position=UDim2.fromScale(0.5,0.5)
        circle.BackgroundTransparency=1
        circle.Parent=screen
        local rounding=Instance.new("UICorner")
        rounding.CornerRadius=UDim.new(1,0) rounding.Parent=circle
        local stroke=Instance.new("UIStroke")
        stroke.Color=ctx.accent stroke.Transparency=0.25 stroke.Thickness=1.5 stroke.Parent=circle
        local filter=RaycastParams.new()
        filter.FilterType=Enum.RaycastFilterType.Exclude
        local radius
        local function step(dt)
            local cam=workspace.CurrentCamera
            if not cam then return end
            if cfg.radius~=radius then
                radius=cfg.radius
                circle.Size=UDim2.fromOffset(radius*2,radius*2)
            end
            local view=cam.ViewportSize
            local nearest,point=radius*radius,nil
            local origin=cam.CFrame.Position
            filter.FilterDescendantsInstances={cam,ctx.player.Character}
            for _,p in ipairs(players:GetPlayers()) do
                local ch=p.Character
                local team=cfg.team and not p.Neutral and not ctx.player.Neutral and p.Team and p.Team==ctx.player.Team
                if p~=ctx.player and ch and not team then
                    local head=ch:FindFirstChild("Head")
                    local hum=ch:FindFirstChildOfClass("Humanoid")
                    if head and head:IsA("BasePart") and hum and hum.Health>0 then
                        local v,visible=cam:WorldToViewportPoint(head.Position)
                        local d=(v.X-view.X*0.5)^2+(v.Y-view.Y*0.5)^2
                        if visible and d<nearest then
                            local hit=workspace:Raycast(origin,head.Position-origin,filter)
                            if not hit or hit.Instance:IsDescendantOf(ch) then
                                point,nearest=head.Position,d
                            end
                        end
                    end
                end
            end
            if point and (point-origin).Magnitude>0.01 then
                cam.CFrame=cam.CFrame:Lerp(CFrame.lookAt(origin,point),1-(1-cfg.smoothing/100)^(60*dt))
            end
        end
        signal=run.RenderStepped:Connect(function(dt)
            local ok,err=pcall(step,dt)
            if not ok then ctx.stop("Aim",tostring(err)) end
        end)
    end
end

end
local function moduleRender()
return function(ctx)
    local run=game:GetService("RunService")
    local disabled=false
    local restore
    return function(enable)
        if enable then
            if disabled then return end
            local ok,active=pcall(function() return run:Is3dRenderingEnabled() end)
            if ok and active==false then error("3D was already disabled outside this window.") end
            run:Set3dRenderingEnabled(false)
            disabled=true
            restore=ctx.button(ctx.bounds,"Restore3D","Restore 3D",UDim2.new(0.5,-63,0,6),UDim2.fromOffset(126,46))
            restore.ZIndex=20
            restore.Activated:Connect(function() ctx.stop("Render") end)
        elseif disabled then
            run:Set3dRenderingEnabled(true)
            disabled=false
            if restore then restore:Destroy() restore=nil end
        end
    end
end

end
local function moduleCursor()
-- Local overlay. Mouse capture and the game cursor are restored together.
return function(ctx)
    local input=game:GetService("UserInputService")
    local run=game:GetService("RunService")
    local gui,conn,old
    local mouseLinks={}
    local config=ctx.settings
    local function draw()
        if not gui then return end
        local prev=gui:FindFirstChild("Pointer")
        if prev then prev:Destroy() end
        local function item(kind,parent,name,x,y,w,h,fill)
            local p=Instance.new(kind)
            p.Name=name
            p.Size=UDim2.fromOffset(w,h)
            p.Position=UDim2.fromOffset(x,y)
            p.BorderSizePixel=0
            p.BackgroundTransparency=fill and 0 or 1
            if fill then p.BackgroundColor3=fill end
            p.Active=false
            p.Interactable=false
            p.Parent=parent
            return p
        end
        local p=item("Frame",gui,"Pointer",0,0,24,24)
        local scale=Instance.new("UIScale")
        scale.Scale=config.cursorSize/24 scale.Parent=p
        local fg,bg=ctx.accent,ctx.dark
        local mark=item("Frame",p,"Fallback",0,0,24,24)
        if config.cursorStyle=="Dot" then
            local dot=item("Frame",mark,"Dot",0,0,9,9,fg)
            local round=Instance.new("UICorner") round.CornerRadius=UDim.new(1,0) round.Parent=dot
            local line=Instance.new("UIStroke") line.Color=bg line.Parent=dot
        else
            local widths={1,2,3,4,5,6,7,8,9,10,11,12,13,14,9,7,6,5,3,2}
            for i,width in ipairs(widths) do
                item("Frame",mark,"Outline",0,i-1,width+2,1,bg)
                if i>2 and i<19 then item("Frame",mark,"Fill",1,i-1,math.max(1,width-1),1,fg) end
            end
            if config.cursorStyle=="Image" and config.cursorId~="" then
                local img=item("ImageLabel",p,"Image",0,0,24,24)
                img:GetPropertyChangedSignal("IsLoaded"):Connect(function() mark.Visible=not img.IsLoaded end)
                img.Image="rbxassetid://"..config.cursorId
                mark.Visible=not img.IsLoaded
            end
        end
    end
    ctx.refreshCursor=draw
    return function(active)
        for _,c in ipairs(mouseLinks) do c:Disconnect() end
        mouseLinks={}
        if conn then conn:Disconnect() conn=nil end
        if gui then gui:Destroy() gui=nil end
        if old then
            input.MouseBehavior=old.mode input.MouseIconEnabled=old.icon old=nil
        end
        if not active then return end
        assert(input.MouseEnabled,"A mouse is required")
        old={mode=input.MouseBehavior,icon=input.MouseIconEnabled}
        gui=Instance.new("ScreenGui")
        gui.Name="MaxiCursor_"..ctx.id gui.ResetOnSpawn=false
        gui.DisplayOrder=1000000 gui.ScreenInsets=Enum.ScreenInsets.None
        gui.Parent=ctx.gui.Parent
        local modal=Instance.new("TextButton")
        modal.Name="Unlock" modal.Size=UDim2.fromOffset(1,1)
        modal.Position=UDim2.fromOffset(-8,-8)
        modal.BackgroundTransparency=1 modal.Text="" modal.Modal=true modal.Parent=gui
        -- The overlay never consumes mouse buttons. During RMB the game controls capture.
        local held,left=false,false
        local function hold(v)
            held=v
            modal.Modal=not held
            input.MouseBehavior=held and (old.mode==Enum.MouseBehavior.Default and Enum.MouseBehavior.LockCurrentPosition or old.mode) or Enum.MouseBehavior.Default
            local pointer=gui:FindFirstChild("Pointer")
            if pointer then pointer.Visible=not held end
        end
        mouseLinks[1]=input.InputBegan:Connect(function(io,processed)
            if processed then return end
            if io.UserInputType==Enum.UserInputType.MouseButton2 then hold(true)
            elseif io.UserInputType==Enum.UserInputType.MouseButton1 then left=true end
        end)
        mouseLinks[2]=input.InputEnded:Connect(function(io)
            if io.UserInputType==Enum.UserInputType.MouseButton1 then left=false end
            if io.UserInputType==Enum.UserInputType.MouseButton2 and held then hold(false) end
        end)
        mouseLinks[3]=input.WindowFocusReleased:Connect(function() left=false hold(false) end)
        draw()
        local function update()
            if not gui or held then return end
            if not left and input.MouseBehavior~=Enum.MouseBehavior.Default then input.MouseBehavior=Enum.MouseBehavior.Default end
            if input.MouseIconEnabled then input.MouseIconEnabled=false end
            local p=gui:FindFirstChild("Pointer")
            if p then
                local pos=input:GetMouseLocation()
                local offset=config.cursorStyle=="Dot" and -config.cursorSize*4.5/24 or 1
                p.Position=UDim2.fromOffset(pos.X+offset,pos.Y+offset)
            end
        end
        update()
        conn=run.RenderStepped:Connect(update)
    end
end

end
local factories={AntiAFK=moduleAntiAFK(),Keys=moduleKeys(),FreeCam=moduleFreeCam(),Movement=moduleMovement(),Aim=moduleAim(),Render=moduleRender(),Cursor=moduleCursor()}
local function mountTools(win,tab,ctx,cfg,track)
    local settings={flySpeed=48,radius=100,smoothing=100,team=false,speed=16,jump=50}
    ctx.settings=settings
    ctx.binding=function() return win.Binding end
    local handlers,enabled,groups,windows,mirrors={},{},{},{},{}
    local function sync(k,v)
        for _,ctrl in ipairs(mirrors[k] or {}) do ctrl:Set(v,false) end
    end
    local function mirror(k,control)
        mirrors[k]=mirrors[k] or {}
        table.insert(mirrors[k],control)
    end
    settings.cursorStyle="Arrow" settings.cursorSize=24 settings.cursorId=""
    win.Groups=groups win.ToolWindows=windows
    local function notice(message)
        if not win.Destroyed then win:Notify({Title="MAXI HUB",Content=message,Duration=3}) end
    end
    ctx.status=function(_,message) notice(message) end
    ctx.hideMenu=function()
        ctx.cameraActive=true
        if ctx.cancelBinding then ctx.cancelBinding() end
    end
    ctx.returnMenu=function()
        ctx.cameraActive=false

    end
    local invite="https://discord.gg/CYJ26HW6BU"
    local open=cfg.OpenDiscord or openurl
    local copy=cfg.CopyText or setclipboard or toclipboard
    win.Credits:Section("Community")
    win.Credits:Button({Title="Discord",Desc=invite,Callback=function()
        local function try(fn)
            if type(fn)~="function" then return false end
            local ok,result=pcall(fn,invite)
            return ok and result~=false
        end
        if try(open) then notice("Discord invite requested.")
        elseif try(copy) then notice("Invite copied.")
        else
            local field=win.InviteField
            field.Parent.Visible=true
            task.defer(function()
                if win.Destroyed then return end
                field:CaptureFocus()
                field.CursorPosition=#invite+1 field.SelectionStart=1
            end)
        end
    end})
    local fieldRow=win.Credits:Input({Title="Select and copy",Value=invite})
    win.InviteField=fieldRow.Frame:FindFirstChild("Input")
    fieldRow:SetVisible(false)
    -- Reveal a selectable field on clients without an external URL or clipboard API.
    local original=win.InviteField
    original.ClearTextOnFocus=false
    original.FocusLost:Connect(function() original.Text=invite end)
    win.Credits:Section("Credits")
    win.Credits:Paragraph({Title="MAXI HUB   /   MaxiUI "..UI.Version,
        Desc="kotMa0s1n  ·  maxkiti01\nInput layout based on ryp#5687. Infinite Yield by EdgeIY and contributors."})

    local instant={Movement=true,Keys=true,AntiAFK=true,Render=true,Cursor=true}
    local function change(name,on)
        local g=groups[name]
        if not g or win.Destroyed or (on and not g.Enabled) then return false end
        if enabled[name]==on then sync(name,on) return true end
        if on and name=="FreeCam" then
            for _,other in ipairs({"Aim","Render","Cursor"}) do
                if enabled[other] then
                    if instant[other] then groups[other]:SetEnabled(false) else change(other,false) end
                    if enabled[other] then sync(name,false) return false end
                end
            end
        elseif on and (name=="Aim" or name=="Cursor" or name=="Render") and enabled.FreeCam then
            change("FreeCam",false)
        end
        local before=enabled[name]
        enabled[name]=on
        local ok,err=pcall(function()
            if not handlers[name] then handlers[name]=factories[name](ctx) end
            handlers[name](on)
        end)
        if not ok then
            enabled[name]=before
            if on and handlers[name] then pcall(handlers[name],false) end
            warn("[MaxiUI] "..name.." "..tostring(err))
            notice(name.." unavailable. Check client permissions.")
        end
        sync(name,enabled[name])
        return ok
    end
    ctx.stop=function(name,reason)
        if instant[name] then groups[name]:SetEnabled(false) else change(name,false) end
        if reason then notice(reason) end
    end
    function win:SetTool(name,on)
        if instant[name] and not on then return self:SetMaster(name,false) end
        return change(name,on==true)
    end
    function win:GetTool(name) return enabled[name]==true end
    function win:SetMaster(name,on)
        if not groups[name] or self.Destroyed then return false end
        groups[name]:SetEnabled(on==true)
        return groups[name].Enabled==(on==true)
    end
    function win:OpenTool(name)
        local panel=windows[name]
        if not panel or not groups[name].Enabled then
            notice("Enable the master switch first.")
            return false
        end
        return panel:Open()
    end
    local function toggle(target,name,title)
        mirror(name,target:Toggle({Title=title,Value=false,Callback=function(v) change(name,v) end}))
    end
    local function tune(k,v)
        settings[k]=v
        sync(k,v)
        if enabled.Movement and (k=="speed" or k=="jump") then ctx.refreshMotion() end
        if enabled.Cursor and k:sub(1,6)=="cursor" then ctx.refreshCursor() end
    end
    local function slider(target,key,title,lo,hi,step)
        mirror(key,target:Slider({Title=title,Min=lo,Max=hi,Step=step,Default=settings[key],
            Callback=function(v) tune(key,v) end}))
    end
    local function tool(name,title,activeTitle,build)
        enabled[name]=false
        local separate=name=="FreeCam" or name=="Aim" or name=="Cursor"
        local g
        local function apply(on,group)
            if win.Destroyed then return end
            if instant[name] or not on then
                change(name,on)
                if enabled[name]~=on then
                    group.Enabled=enabled[name]
                    group.Master:Set(group.Enabled,false)
                    if group.Page then group.Page.Interactable=group.Enabled end
                    on=group.Enabled
                end
            end
            if not on then
                if windows[name] then windows[name]:Close() end
                if name=="Aim" and ctx.cancelBinding then ctx.cancelBinding() end
            end
            if group.Expand then group:Expand(on) end
        end
        if not build then
            g={Enabled=false,Expanded=false}
            function g:SetEnabled(on)
                if win.Destroyed then return end
                self.Enabled=on==true
                self.Master:Set(self.Enabled,false)
                apply(self.Enabled,self)
            end
            g.Master=tab:Toggle({Title=title,Callback=function(v) g:SetEnabled(v) end})
        else
            g=tab:Group({Title=title,Key=separate and "Open" or nil,
                OnOpen=function() win:OpenTool(name) end,Callback=apply})
        end
        groups[name]=g
        local function fill(target)
            if activeTitle then toggle(target,name,activeTitle) end
            build(target)
        end
        if build then fill(g) end
        if separate then
            local panel=win:Panel({Title=title,Height=name=="FreeCam" and 244 or 315,
                Allow=function() return g.Enabled end})
            windows[name]=panel
            fill(panel)
        end
    end
    local aimKey=cfg.AimKey
    if aimKey==nil then aimKey=Enum.KeyCode.F end
    local keyButtons={}
    local function keyName(k) return k and (k.Name or tostring(k)) or "Off" end
    local function updateKey()
        for _,button in ipairs(keyButtons) do
            button:SetText(win.Binding and "Press a key  /  Esc to cancel" or "Aim key   ·   "..keyName(aimKey))
        end
    end
    ctx.cancelBinding=function() win.Binding=false updateKey() end
    function win:SetAimKey(k)
        if k and (k==Enum.KeyCode.Unknown or k==(cfg.ToggleKey or Enum.KeyCode.RightShift)) then
            notice("Choose a different key. This one is reserved.")
            ctx.cancelBinding()
            return false
        end
        aimKey=k or false
        ctx.cancelBinding()
        return true
    end
    function win:GetAimKey() return aimKey end
    tab:Section("Controls")
    tool("FreeCam","Camera","FreeCam",function(t)
        slider(t,"flySpeed","Flight speed",4,160,2)
        t:Paragraph({Title=ctx.touch and "Touch controls" or "Shift + P",
            Desc=ctx.touch and "Stick to move, swipe to look. Tap Exit camera to return." or "WASD to fly. Q / E for height. F releases the mouse. Hold RMB to look."})
    end)
    tool("Aim","Aim","Tracking",function(t)
        mirror("team",t:Toggle({Title="Skip teammates",Callback=function(v) tune("team",v) end}))
        slider(t,"radius","Radius (px)",30,320,5)
        slider(t,"smoothing","Tracking strength (%)",1,100,1)
        local key=t:TextButton({Text="Aim key   ·   "..keyName(aimKey),Callback=function()
            if win.Binding then ctx.cancelBinding() return end
            win.Binding=true updateKey()
            local generation={}
            ctx.bindingTimer=generation
            task.delay(10,function()
                if not win.Destroyed and win.Binding and ctx.bindingTimer==generation then ctx.cancelBinding() end
            end)
        end})
        keyButtons[#keyButtons+1]=key
        t:TextButton({Text="Clear shortcut",Callback=function() win:SetAimKey(false) end})
    end)
    tool("Movement","Movement",nil,function(t)
        slider(t,"speed","Walk speed",0,100,1)
        slider(t,"jump","Jump power",0,150,1)
    end)
    tool("AntiAFK","Anti-AFK")
    tool("Keys","Input")
    tool("Render","3D render off")
    tool("Cursor","Mouse",nil,function(t)
        mirror("cursorStyle",t:Dropdown({Title="Pointer",Values={"Arrow","Dot","Image"},Default="Arrow",
            Callback=function(v) tune("cursorStyle",v) end}))
        slider(t,"cursorSize","Size (px)",12,48,1)
        mirror("cursorId",t:Input({Placeholder="Roblox image ID",Callback=function(v)
            local id=v:match("^%s*(%d+)%s*$") or v:match("^rbxassetid://(%d+)$")
            if not id and v~="" then notice("Use a numeric Roblox image ID.") sync("cursorId",settings.cursorId) return end
            tune("cursorId",id or "")
        end}))
    end)
    local launched=false
    tab:Button({Title="Infinite Yield",Callback=function()
        if launched then notice("Already requested this session.") return end
        local entry=cfg.InfiniteYield
        if type(entry)~="function" then
            local m=game:GetService("ReplicatedStorage"):FindFirstChild("InfiniteYield")
            if m and m:IsA("ModuleScript") then
                entry=function()
                    local exported=require(m)
                    if type(exported)=="function" then exported() end
                end
            elseif type(isfile)=="function" and type(readfile)=="function" and type(loadstring)=="function" then
                local found,exists=pcall(isfile,"InfiniteYield.lua")
                if found and exists then
                    entry=function()
                        local chunk,reason=loadstring(readfile("InfiniteYield.lua"),"@InfiniteYield.lua")
                        assert(chunk,reason)
                        chunk()
                    end
                end
            end
        end
        if not entry then notice("Missing local InfiniteYield module or InfiniteYield.lua.") return end
        launched=true
        task.spawn(function()
            if win.Destroyed then launched=false return end
            local ok,err=pcall(entry)
            if not ok then launched=false warn("[MaxiUI] "..tostring(err)) notice("Infinite Yield failed to start.") end
        end)
    end})

    tab:Section("Interface")
    local privacy=tab:Toggle({Title="Anonymous",Value=win.Anonymous,Callback=function(v) win:SetAnonymous(v) end})
    ctx.privacy=privacy
    tab:ButtonRow({
        {Text="Reset size",Callback=function() win:ResetSize() end},
        {Text="Stop tools",Callback=function()
            for _,group in pairs(groups) do group:SetEnabled(false) end
            ctx.cancelBinding()
            ctx.closePanels()
        end},
    })
    track(Input.InputBegan,function(io,processed)
        if win.Destroyed or Input:GetFocusedTextBox() then return end
        local K=Enum.KeyCode
        if win.Binding then
            if io.UserInputType~=Enum.UserInputType.Keyboard then return end
            if io.KeyCode==K.Escape then ctx.cancelBinding()
            elseif io.KeyCode==K.Backspace then win:SetAimKey(false)
            else win:SetAimKey(io.KeyCode) end
            return
        end
        if processed then return end
        if groups.FreeCam.Enabled and io.KeyCode==K.P and (Input:IsKeyDown(K.LeftShift) or Input:IsKeyDown(K.RightShift)) then
            change("FreeCam",not enabled.FreeCam)
        elseif groups.Aim.Enabled and aimKey and io.KeyCode==aimKey and not enabled.FreeCam then
            change("Aim",not enabled.Aim)
        end
    end)
    if Input.WindowFocusReleased then track(Input.WindowFocusReleased,ctx.cancelBinding) end
    win:OnDestroy(function()
        for k,fn in pairs(handlers) do
            if enabled[k] then pcall(fn,false) enabled[k]=false end
        end
    end)
end

function UI:CreateWindow(options)
    local cfg = options or {}
    local layout = cfg.Layout or DEFAULT
    local spec = assert(layouts[layout],"Use Sidebar, Top or Compact")
    local compact = layout=="Compact"
    local title = cfg.GameName or cfg.Title or "Universal"
    local accent = cfg.Accent or C(spec.accent)
    local base,card = C(spec.base),C(spec.card)
    local light = card:Lerp(white,0.09)
    local secondary = cfg.Secondary or accent:Lerp(C("#78A6FF"),0.54)
    local tint = base:Lerp(accent,0.16)
    local player = Players.LocalPlayer
    if UI.LastWindow and not UI.LastWindow.Destroyed and UI.LastWindow.Gui.Name=="MaxiUI_"..(cfg.Id or cfg.guiName or title) then
        UI.LastWindow:Destroy()
    end
    local parent = cfg.Parent or assert(player,"MaxiUI needs a client"):WaitForChild("PlayerGui")
    local id = "MaxiUI_"..(cfg.Id or cfg.guiName or title)
    local old = parent:FindFirstChild(id)
    if old and old:IsA("ScreenGui") then old:Destroy() end
    local gui = new("ScreenGui",parent,{Name=id,ResetOnSpawn=false,DisplayOrder=cfg.DisplayOrder or 40,
        ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
    local bounds = box(gui,"Bounds",U(1,0,1,0),O(0,0))
    local touch=Input.TouchEnabled==true
    local small = touch or (bounds.AbsoluteSize.X>0 and bounds.AbsoluteSize.X<505)
    if touch then compact=false end
    local side = layout=="Sidebar" and not small
    local user = type(cfg.User)=="table" and cfg.User or {}
    local showProfile = player and cfg.Profile~=false and cfg.User~=false
        and user.Enabled~=false and not user.Anonymous
    local sz = cfg.Size
    local function pixels(axis,length,default)
        if not axis then return default end
        return math.floor(axis.Scale*length+axis.Offset+0.5)
    end
    local w = math.max(side and 470 or 340,pixels(sz and sz.X,bounds.AbsoluteSize.X,small and 365 or spec.w))
    local h = math.max(260,pixels(sz and sz.Y,bounds.AbsoluteSize.Y,spec.h))
    if touch then w=math.clamp(math.floor(bounds.AbsoluteSize.X-12),340,394) end
    local pad,head = (touch or compact) and 10 or 14,compact and 46 or 56
    local sidebar = side and math.clamp(cfg.SideBarWidth or 146,112,w-316) or 0
    local pageW = w-sidebar-2*pad
    -- Keep the left stroke inside the scrolling viewport and preserve the right gutter.
    local inset=3
    local rowWidth=pageW-6-inset
    local footerH = showProfile and 48 or 0
    local function pageHeight()
        return h-head-pad-(side and 0 or 48+footerH)
    end
    local pageH = pageHeight()
    local resizeContent
    local win = {Tabs={},Destroyed=false,Closed=false,Gui=gui}
    local links,hooks,drag = {},{},nil
    local function track(signal,fn)
        links[#links+1]=signal:Connect(fn)
    end
    local function animate(obj,props)
        if cfg.Animations==false then
            for key,val in pairs(props) do obj[key]=val end
        else
            Tween:Create(obj,TweenInfo.new(0.16,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),props):Play()
        end
    end
    -- PlayLocalSound plays an independent copy, so closing the GUI can't cut it off.
    local sounds=type(cfg.Sounds)=="table" and cfg.Sounds or {}
    local enabled=cfg.Sounds~=false and sounds.Enabled~=false
    local volume=math.clamp(tonumber(cfg.SoundVolume or sounds.Volume) or 0.22,0,1)
    local lastNotify=-math.huge
    local function play(event)
        if not enabled or volume<=0 or win.Destroyed then return end
        local asset=sounds[event]
        if asset==nil then asset=defaultSounds[event] end
        if not asset or asset=="" then return end
        if event=="Notify" then
            local now=os.clock()
            if now-lastNotify<0.35 then return end
            lastNotify=now
        end
        if tonumber(asset) then asset="rbxassetid://"..tostring(asset) end
        if type(asset)~="string" then return end
        local sound=Instance.new("Sound")
        local ok,err=pcall(function()
            sound.SoundId=asset
            sound.Volume=volume
            SoundService:PlayLocalSound(sound)
        end)
        sound:Destroy()
        if not ok then warn("[MaxiUI] "..event.." sound: "..tostring(err)) end
    end
    function win:SetSoundVolume(v) volume=math.clamp(tonumber(v) or volume,0,1) end
    function win:SetSoundsEnabled(on) enabled=on==true end
    local function cleanup()
        if win.Destroyed then return end
        win.Destroyed=true
        drag=nil
        for _,c in ipairs(links) do c:Disconnect() end
        if UI.LastWindow==win then UI.LastWindow=nil end
        for _,f in ipairs(hooks) do invoke(f) end
    end
    gui.Destroying:Connect(cleanup)
    function win:OnDestroy(fn) hooks[#hooks+1]=fn end
    function win:Destroy()
        if self.Destroyed then return end
        self.ExplicitDestroy=true
        if not self.Closed then play("Close") end
        cleanup()
        gui:Destroy()
    end
    local root = box(bounds,"Window",O(w,h),O(0,0))
    root.Active=true
    root.ZIndex=2
    local scale = new("UIScale",root,{Scale=1})
    for _,spread in ipairs({10,5,2}) do
        local shadow=box(root,"Shadow",U(1,2*spread,1,2*spread),O(-spread,5-spread),C("#000000"),spec.radius+4+spread)
        shadow.BackgroundTransparency=0.94-spread*0.004
    end
    local face=box(root,"Surface",U(1,0,1,0),O(0,0),base,spec.radius+4)
    shade(face,base:Lerp(accent,0.072),base,72)
    edge(face,accent,0.73)
    -- Only blend the surfaces. Text, controls and avatar stay opaque.
    local glass=math.clamp(tonumber(cfg.Transparency) or (cfg.Transparent==false and 0 or 0.02),0,0.5)
    local surfaces=setmetatable({},{__mode="k"})
    local function panelAlpha() return math.min(glass*2,0.55) end
    local function translucent(obj)
        surfaces[obj]=true
        obj.BackgroundTransparency=panelAlpha()
    end
    face.BackgroundTransparency=glass
    function win:SetTransparency(value)
        if self.Destroyed then return end
        glass=math.clamp(tonumber(value) or glass,0,0.5)
        face.BackgroundTransparency=glass
        for obj in pairs(surfaces) do
            if obj.Parent then obj.BackgroundTransparency=panelAlpha() end
        end
    end
    local rule=box(face,"HeaderLine",U(1,-pad*2,0,1),O(pad,head-5),accent)
    shade(rule,accent,secondary)
    rule.BackgroundTransparency=0.73
    if side then
        local divider=box(face,"SidebarLine",U(0,1,1,-head-pad-6),O(sidebar+3,head+3),dim)
        divider.BackgroundTransparency=0.87
    end
    local px,py
    local defaultW,defaultH=w,h
    local wantedW,wantedH=w,h
    local customized=false
    local function place(x,y)
        local view = bounds.AbsoluteSize
        local dx,dy = math.max(0,view.X-w*scale.Scale),math.max(0,view.Y-h*scale.Scale)
        px,py=math.clamp(x or dx/2,0,dx),math.clamp(y or dy/2,0,dy)
        root.Position=O(px,py)
    end
    -- Width and height change independently. Only use UIScale for undersized screens.
    local function fit(anchored)
        local v=bounds.AbsoluteSize
        if v.X<=0 or v.Y<=0 then return end
        local minW=side and sidebar+324 or 310
        local minH=side and 276 or 282
        local availW,availH=math.max(1,v.X-8),math.max(1,v.Y-8)
        scale.Scale=math.min(1,availW/minW,availH/minH)
        local l=anchored and (px or 0) or 0
        local top=anchored and (py or 0) or 0
        if touch and not customized then
            wantedW=math.min(404,availW)
            wantedH=math.min(500,availH)
        end
        w=math.floor(math.clamp(wantedW,minW,math.max(minW,math.min(availW,v.X-l)/scale.Scale)))
        h=math.floor(math.clamp(wantedH,minH,math.max(minH,math.min(availH,v.Y-top)/scale.Scale)))
        pageW=w-sidebar-2*pad
        pageH=pageHeight()
        rowWidth=pageW-6-inset
        root.Size=O(w,h)
        if resizeContent then resizeContent() end
        place(px,py)
    end
    function win:SetSize(width,height)
        wantedW,wantedH=tonumber(width) or w,tonumber(height) or h
        customized=true
        fit(false)
    end
    function win:ResetSize()
        wantedW,wantedH=defaultW,defaultH
        customized=false px,py=nil,nil
        fit(false)
    end
    fit(false)
    bounds:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() drag=nil fit(false) end)
    local function begin(io,move)
        if pointer(io) and not win.Destroyed then
            drag={input=io,move=move,touch=io.UserInputType==Enum.UserInputType.Touch}
            move(io.Position)
        end
    end
    track(Input.InputChanged,function(io)
        if drag and (io==drag.input or (not drag.touch and io.UserInputType==Enum.UserInputType.MouseMovement)) then
            drag.move(io.Position)
        end
    end)
    track(Input.InputEnded,function(io)
        if drag and (io==drag.input or (not drag.touch and io.UserInputType==Enum.UserInputType.MouseButton1)) then drag=nil end
    end)
    local function resizeHandle(parent,resize)
        local grip=word(parent,"Resize","",O(touch and 32 or 23,touch and 32 or 23),U(1,0,1,0),12,white,false,true)
        grip.AnchorPoint=V(1,1) grip.ZIndex=8
        for i=1,3 do
            local stripe=box(grip,"Grip",O(3*i+1,2),U(1,-6-3*i,1,-5-2*i),accent,1)
            stripe.Rotation=-45
        end
        grip.InputBegan:Connect(function(io)
            local pos=io.Position
            local a,b=parent.Size.X.Offset,parent.Size.Y.Offset
            local factor=parent:FindFirstChildOfClass("UIScale").Scale
            begin(io,function(p)
                resize(a+(p.X-pos.X)/factor,b+(p.Y-pos.Y)/factor)
            end)
        end)
    end
    resizeHandle(root,function(width,height)
        customized=true wantedW,wantedH=width,height
        fit(true)
    end)
    local bar = box(root,"Header",U(1,-96,0,head),O(0,0))
    bar.Active=true
    bar.InputBegan:Connect(function(io)
        local x,y=px or 0,py or 0
        local start=io.Position
        begin(io,function(p) place(x+p.X-start.X,y+p.Y-start.Y) end)
    end)
    brand(bar,U(0,pad,0.5,-16))
    local function image(parentObj,uri,size,position)
        if type(uri)=="number" then uri="rbxassetid://"..tostring(uri) end
        if type(uri)~="string" or not uri:match("^rbx[%w]+://") then return false end
        new("ImageLabel",parentObj,{Name="Icon",Image=uri,Size=size,Position=position,ScaleType=Enum.ScaleType.Crop},8)
        return true
    end
    local brandWidth=math.ceil(Text:GetTextSize("MAXI HUB",16,bold,V(1000,30)).X)+4
    local start=pad+42
    word(bar,"Brand","MAXI HUB",O(brandWidth,26),U(0,start,0.5,-13),16,white,true)
    local gx=start+brandWidth+6
    local caption=word(bar,"GameName",title,U(1,-gx-2,0,24),U(0,gx,0.5,-11),12,dim)
    function win:SetTitle(str) caption.Text=tostring(str) end
    win.SetGameName=win.SetTitle
    local function windowButton(name,kind,x,hover)
        local b=roundedButton(root,name,"",O(touch and 42 or 34,touch and 44 or 30),U(1,x,0,math.floor((head-(touch and 44 or 30))/2)),card,white)
        glyph(b,"Symbol",kind,U(0.5,-9,0.5,-9),white)
        b.MouseEnter:Connect(function() animate(b,{BackgroundColor3=hover}) end)
        b.MouseLeave:Connect(function() animate(b,{BackgroundColor3=card}) end)
        return b
    end
    local minimize=windowButton("Hide","minus",touch and -94 or -86,tint)
    local close=windowButton("Close","close",touch and -48 or -46,C("#AC4059"))
    local op=type(cfg.OpenButton)=="table" and cfg.OpenButton or {}
    local reopen=roundedButton(bounds,"Restore","MAXI HUB",O(122,46),U(0,8,0.5,-23),base,white)
    edge(reopen,accent,0.32)
    reopen.ZIndex=7
    reopen.Visible=false
    local ctx=contextFor(player,gui,bounds,accent)
    ctx.menu=root
    ctx.restore=reopen
    ctx.canReopen=op.Enabled~=false and not op.OnlyMobile
    function win:Open()
        if self.Destroyed or not self.Closed then return end
        self.Closed,root.Visible,reopen.Visible=false,true,false
        play("Open")
    end
    function win:Close()
        if self.Destroyed or self.Closed then return end
        if ctx.cancelBinding then ctx.cancelBinding() end
        self.Closed,root.Visible,drag=true,false,nil
        play("Close")
        reopen.Visible=touch or ctx.canReopen
    end
    function win:Toggle() if self.Closed then self:Open() else self:Close() end end
    minimize.Activated:Connect(function() win:Close() end)
    reopen.Activated:Connect(function() win:Open() end)
    close.Activated:Connect(function() win:Destroy() end)
    track(Input.InputBegan,function(io,processed)
        if not win.Binding and not processed and not Input:GetFocusedTextBox() and io.KeyCode==(cfg.ToggleKey or Enum.KeyCode.RightShift) then
            win:Toggle()
        end
    end)

    local nav=scroll(root,"Tabs",not side,side and O(sidebar-pad, math.max(38,pageH-footerH-92)) or O(w-pad*2-157,44),
        O(pad,compact and h-pad-40 or head),6)
    local content=box(root,"Pages",O(pageW,pageH),O(pad+sidebar,head+((side or compact) and 0 or 48)))
    content.ClipsDescendants=true
    resizeContent=function()
        content.Size=O(pageW,pageH)
        nav.Size=side and O(sidebar-pad,math.max(38,pageH-footerH-92)) or O(w-pad*2-157,44)
        nav.Position=O(pad,compact and h-pad-40 or head)
        local profile=root:FindFirstChild("Profile")
        if profile then profile.Position=O(pad,h-pad-(footerH-8)-(compact and 48 or 0)) end
        for _,tab in ipairs(win.Tabs) do
            if tab==win.Tools or tab==win.Credits then
                local first=tab==win.Tools
                tab.Nav.Position=side and O(pad,h-pad-footerH-(first and 85 or 42))
                    or O(w-pad-73-(first and 79 or 0),compact and h-pad-40 or head)
            end
            tab:Reflow(rowWidth)
        end
    end
    function win:SelectTab(index)
        local target=type(index)=="number" and self.Tabs[index] or index
        if type(target)~="table" or self.Tabs[target.Index]~=target then return false end
        for _,tab in ipairs(self.Tabs) do
            local selected=tab==target
            tab.Page.Visible=selected
            animate(tab.Nav,{BackgroundTransparency=selected and 0 or 1})
            animate(tab.Label,{TextColor3=selected and white or dim})
            animate(tab.Indicator,{BackgroundTransparency=selected and 0 or 1})
            if tab.Icon then
                for _,segment in ipairs(tab.Icon:GetChildren()) do
                    animate(segment,{BackgroundColor3=selected and accent or dim})
                end
            end
        end
        self.Active=target
        target.Page.Position=O(0,7)
        animate(target.Page,{Position=O(0,0)})
        return true
    end
    function win:Notify(config)
        if self.Destroyed then return end
        local t=type(config)=="string" and {Content=config} or config
        if t.Sound~=false then play("Notify") end
        local prior=bounds:FindFirstChild("Notice")
        if prior then prior:Destroy() end
        local toast=box(bounds,"Notice",O(math.max(160,math.min(318,bounds.AbsoluteSize.X-24)),76),U(1,-14,1,0),card,12)
        toast.AnchorPoint,toast.ZIndex=V(1,1),10
        edge(toast,accent,0.58)
        box(toast,"Accent",O(3,44),O(0,16),accent,2)
        word(toast,"Title",t.Title or title,U(1,-28,0,20),O(14,9),14,accent,true)
        local msg=word(toast,"Content",t.Content or t.Desc or "",U(1,-28,0,36),O(14,30),12,white)
        msg.TextWrapped=true
        animate(toast,{Position=U(1,-14,1,-14)})
        task.delay(t.Duration or 3,function() if toast.Parent then toast:Destroy() end end)
    end

    function win:SetAnonymous(hidden)
        self.Anonymous=hidden==true
        if ctx.privacy then ctx.privacy:Set(self.Anonymous,false) end
        local profile=root:FindFirstChild("Profile")
        if profile then
            profile:FindFirstChild("Portrait").Visible=not self.Anonymous
            profile:FindFirstChild("Mark").Visible=self.Anonymous
            profile:FindFirstChild("DisplayName").Text=self.Anonymous and "MAXI HUB" or player.DisplayName
            profile:FindFirstChild("Username").Text=self.Anonymous and "@MAXI_HUB" or "@"..player.Name
        end
        local notice=bounds:FindFirstChild("Notice")
        if self.Anonymous and notice then notice:Destroy() end
    end
    if showProfile then
        local width=side and sidebar-pad-5 or math.min(188,pageW-6)
        local height=footerH-8
        local y=h-pad-height-(compact and 48 or 0)
        local panel=box(root,"Profile",O(width,height),O(pad,y),card,10)
        translucent(panel)
        edge(panel,accent,0.82)
        local avatar=box(panel,"Portrait",O(28,28),O(6,6),tint,14)
        edge(avatar,accent,0.32)

        -- A neutral silhouette is visible only while Roblox has no loaded portrait.
        local placeholder=box(avatar,"Placeholder",U(1,0,1,0),O(0,0))
        box(placeholder,"Head",O(8,8),O(10,5),dim,4)
        box(placeholder,"Shoulders",O(16,7),O(6,15),dim,4)
        bindPortrait(win,player,avatar,placeholder,track,cfg.AvatarMode or "Auto")
        local logo=brand(panel,O(4,4))
        logo.Visible=false
        local x=41
        local labelWidth=width-x-5
        word(panel,"DisplayName",player.DisplayName,O(labelWidth,16),O(x,5),12,white,true)
        word(panel,"Username","@"..player.Name,O(labelWidth,14),O(x,21),11,dim)
        local show=word(panel,"ShowNames","",U(1,0,1,0),O(0,0),12,white,false,true)
        show.ZIndex=4
        show.Activated:Connect(function()
            if win.Anonymous then return end
            win:Notify({Title=player.DisplayName,Content="@"..player.Name,Sound=false})
        end)
    end

    win:SetAnonymous(cfg.Anonymous==true)
    local attach
    function win:Tab(t,system)
        if type(t)=="string" then t={Title=t} end
        local i=system and #self.Tabs+1 or (#self.Tabs-1)
        local name=t.Title or ("Tab "..i)
        local showIcon=t.Icon~=false and (not system or side)
        local labelOffset=showIcon and 36 or 12
        local nw=side and sidebar-pad-5 or math.clamp(Text:GetTextSize(name,13,bold,V(1000,30)).X+labelOffset+14,78,192)
        local tabH=touch and 42 or 36
        if system and not side then nw=73 end
        local link=roundedButton(system and root or nav,system or "Tab"..i,"",O(nw,tabH),O(0,0),tint,dim)
        if system then
            local first=system=="Tools"
            link.Position=side and O(pad,h-pad-footerH-(first and 85 or 42)) or O(w-pad-nw-(first and 79 or 0),compact and h-pad-40 or head)
            edge(link,accent,0.65)
        end
        link.LayoutOrder,link.BackgroundTransparency=i,1
        local label=word(link,"TabTitle",name,U(1,-labelOffset-6,1,0),O(labelOffset,0),13,dim,true)
        local indicator=box(link,"Indicator",side and O(3,18) or U(1,-24,0,3),
            side and O(0,9) or O(12,compact and 0 or tabH-3),accent,2)
        indicator.BackgroundTransparency=1
        local icon
        if showIcon and not image(link,t.Icon,O(18,18),O(11,(tabH-18)/2)) then
            local fallback=({"home","settings","chart","layers"})[i] or "layers"
            icon=glyph(link,"Symbol",paths[t.Icon] and t.Icon or fallback,O(11,(tabH-18)/2),dim)
        end
        local page=scroll(content,system and (system.."Page") or "Page"..i,false,U(1,0,1,0),O(0,0),touch and 6 or 5)
        new("UIPadding",page,{
            Name="StrokeInset",PaddingLeft=UDim.new(0,inset),
            PaddingTop=UDim.new(0,inset),PaddingBottom=UDim.new(0,inset),
        })
        page.Visible=false
        local tab={Index=i,Nav=link,Page=page,Title=name,Label=label,Indicator=indicator,Icon=icon}
        link.MouseEnter:Connect(function()
            if win.Active~=tab then animate(link,{BackgroundTransparency=0.48}) end
        end)
        link.MouseLeave:Connect(function()
            if win.Active~=tab then animate(link,{BackgroundTransparency=1}) end
        end)
        table.insert(self.Tabs,i,tab)
        if self.Credits then self.Tools.Index=#self.Tabs-1 self.Credits.Index=#self.Tabs end
        function tab:Select() return win:SelectTab(self) end
        link.Activated:Connect(function() tab:Select() end)
        if i==1 then tab:Select() end
        attach(tab,page,rowWidth,function() return not win.Destroyed end)
        return tab
    end
    attach=function(tab,page,rowWidth,allowed)
        local pageW=rowWidth+9
        local layouts={}
        local function reflow(fn) layouts[#layouts+1]=fn end
        function tab:Reflow(width)
            if rowWidth==width then return end
            rowWidth=width pageW=width+9
            for _,f in ipairs(layouts) do f(width) end
        end
        local order=0
        local function nextOrder()
            order=order+1
            return order
        end
        local function row(c,right,extra)
            local width=rowWidth
            local inner=width-24-(right or 0)
            local desc=c.Desc or c.Description
            local hasDesc=type(desc)=="string" and #desc>0
            local dh=hasDesc and math.ceil(Text:GetTextSize(desc,12,plain,V(inner-3,10000)).Y)+6 or 0
            local top=touch and 12 or (compact and 6 or 8)
            local rh=2*top+20+dh
            local frame=box(page,"Row",O(width,rh+(extra or 0)),O(0,0),card,spec.radius-3)
            translucent(frame)
            frame.LayoutOrder=nextOrder()
            local rim=edge(frame,white,0.925)
            local titleObj=word(frame,"Title",c.Title or "",O(inner,20),O(12,top),13,white,true)
            local d
            if hasDesc then
                d=word(frame,"Desc",desc,O(inner,dh),O(12,top+21),12,dim)
                d.TextWrapped=true
                d.TextYAlignment=Enum.TextYAlignment.Top
            end
            reflow(function(span)
                if not frame.Parent then return end
                local innerW=math.max(32,span-24-(right or 0))
                titleObj.Size=O(innerW,20)
                local newH=frame.Size.Y.Offset
                if d then
                    local lines=math.ceil(Text:GetTextSize(desc,12,plain,V(innerW-3,10000)).Y)+6
                    d.Size=O(innerW,lines)
                    newH=newH+lines-dh
                    dh=lines
                end
                frame.Size=O(span,newH)
            end)
            local ctrl={Frame=frame,Locked=false,Off=c.Callback}
            if tab.Children then table.insert(tab.Children,ctrl) end
            function ctrl:SetTitle(value) titleObj.Text=value end
            function ctrl:Lock() self.Locked=true titleObj.TextColor3=dim end
            function ctrl:Unlock() self.Locked=false titleObj.TextColor3=white end
            function ctrl:Get() return self.Value end
            function ctrl:SetVisible(value) frame.Visible=value==true end
            function ctrl:Destroy() frame:Destroy() end
            function ctrl:emit(v,silent)
                if silent~=false and not allowed() then
                    if self.draw and self.Value~=nil then self.draw(self.Value) end
                    return
                end
                local changed=self.Value~=v
                self.Value=v
                if self.draw then self.draw(v) end
                if changed and silent~=false then invoke(c.Callback,v) end
            end
            if c.Locked then ctrl:Lock() end
            frame.MouseEnter:Connect(function()
                if ctrl.Locked then return end
                animate(frame,{BackgroundColor3=card:Lerp(accent,0.055)})
                animate(rim,{Color=accent,Transparency=0.52})
            end)
            frame.MouseLeave:Connect(function()
                animate(frame,{BackgroundColor3=card})
                animate(rim,{Color=white,Transparency=0.925})
            end)
            return ctrl,rh
        end
        local function hit(ctrl,fn)
            local b=word(ctrl.Frame,"Hitbox","",U(1,0,1,0),O(0,0),12,white,false,true)
            b.ZIndex=4
            b.Activated:Connect(function() if not ctrl.Locked and allowed() then fn() end end)
        end
        function tab:Section(c)
            local titleText=type(c)=="string" and c or c.Title
            local titleRow=word(page,"Section",titleText,U(1,-8,0,26),O(0,0),13,accent,true)
            titleRow.Size=U(1,-8,0,21)
            titleRow.LayoutOrder=nextOrder()
            local start=Text:GetTextSize(titleText,13,bold,V(10000,30)).X+12
            if start<pageW-32 then
                local line=box(titleRow,"Rule",U(1,-start,0,1),O(start,13),accent)
                line.BackgroundTransparency=0.8
            end
            return self
        end
        function tab:Paragraph(c)
            local ctrl=row(c)
            return ctrl
        end
        function tab:Button(c)
            local ctrl=row(c,38)
            local tile=box(ctrl.Frame,"Action",O(24,24),U(1,-37,0.5,-12),tint,8)
            if not image(tile,c.Icon,O(18,18),O(3,3)) then
                glyph(tile,"Symbol",paths[c.Icon] and c.Icon or "arrow",O(3,3),accent)
            end
            ctrl.Frame.MouseEnter:Connect(function()
                if not ctrl.Locked then animate(tile,{Position=U(1,-35,0.5,-12)}) end
            end)
            ctrl.Frame.MouseLeave:Connect(function() animate(tile,{Position=U(1,-37,0.5,-12)}) end)
            hit(ctrl,function() invoke(c.Callback) end)
            return ctrl
        end
        function tab:Toggle(c)
            local ctrl=row(c,c.Right or 49)
            ctrl.Kind="Toggle"
            local trackBox=box(ctrl.Frame,"Switch",O(36,20),U(1,-48,0.5,-10),light,10)
            edge(trackBox,white,0.85)
            local knob=box(trackBox,"Thumb",O(14,14),O(3,3),white,7)
            ctrl.draw=function(v)
                animate(trackBox,{BackgroundColor3=v and accent or light})
                animate(knob,{Position=O(v and 19 or 3,3),BackgroundColor3=v and ink or white})
            end
            function ctrl:Set(v,fire) self:emit(v==true,fire) end
            local initial=c.Value
            if initial==nil then initial=c.Default end
            if tab.Children then initial=false end
            ctrl:Set(initial,false)
            hit(ctrl,function() ctrl:Set(not ctrl.Value) end)
            return ctrl
        end
        function tab:Slider(c)
            local range=type(c.Value)=="table" and c.Value or c
            local lo,hi=range.Min or 0,range.Max or 100
            local step=c.Step or range.Step or 1
            assert(hi>lo and step>0,"Slider requires Max > Min and Step > 0")
            local ctrl,rh=row(c,70,23)
            local value=word(ctrl.Frame,"Value","",O(70,20),U(1,-82,0,touch and 12 or (compact and 6 or 8)),13,accent,true)
            value.TextXAlignment=Enum.TextXAlignment.Center
            value.BackgroundTransparency,value.BackgroundColor3=0,tint
            new("UICorner",value,{CornerRadius=UDim.new(0,7)})
            local zone=word(ctrl.Frame,"Drag","",U(1,-36,0,30),U(0,18,1,-30),12,white,false,true)
            local rail=box(zone,"Track",U(1,0,0,6),U(0,0,0.5,-3),light,3)
            local fill=box(rail,"Fill",U(0,0,1,0),O(0,0),accent,3)
            shade(fill,secondary,accent)
            local handle=box(fill,"Handle",O(14,14),U(1,-7,0.5,-7),white,7)
            edge(handle,accent,0.18)
            box(handle,"Core",O(6,6),O(4,4),accent,3)
            ctrl.draw=function(v)
                value.Text=string.format("%.7g",v)..(c.Suffix or "")
                fill.Size=U((v-lo)/(hi-lo),0,1,0)
            end
            function ctrl:Set(v,fire)
                v=math.clamp(tonumber(v) or lo,lo,hi)
                local snapped=lo+math.floor((v-lo)/step+0.5)*step
                self:emit(v==hi and hi or math.clamp(snapped,lo,hi),fire)
            end
            ctrl:Set(range.Default or c.Default or tonumber(c.Value) or lo,false)
            zone.InputBegan:Connect(function(io)
                if ctrl.Locked or not allowed() then return end
                begin(io,function(p)
                    if ctrl.Locked or not ctrl.Frame.Parent or zone.AbsoluteSize.X<=0 then return end
                    ctrl:Set(lo+(hi-lo)*(p.X-zone.AbsolutePosition.X)/zone.AbsoluteSize.X)
                end)
            end)
            return ctrl
        end
        local function field(ctrl,initial,placeholder)
            local input=new("TextBox",ctrl.Frame,{
                Name="Input",Text=initial,PlaceholderText=placeholder or "",ClearTextOnFocus=false,
                TextColor3=white,PlaceholderColor3=dim,Font=plain,TextSize=13,
                Size=U(1,-24,0,32),Position=U(0,12,1,-42),BackgroundColor3=base,
            },8)
            local border=edge(input,dim,0.84)
            input.Focused:Connect(function()
                if ctrl.Locked or not allowed() then input:ReleaseFocus() return end
                animate(border,{Color=accent,Transparency=0.22})
            end)
            input.FocusLost:Connect(function() animate(border,{Color=dim,Transparency=0.84}) end)
            input:GetPropertyChangedSignal("Text"):Connect(function()
                if ctrl.Locked or not allowed() then input:ReleaseFocus() end
            end)
            return input
        end
        function tab:Input(c)
            local ctrl=row(c,0,44)
            local input=field(ctrl,"",c.Placeholder or c.Title)
            if not c.ShowTitle and not c.Desc and not c.Description then
                ctrl.Frame:FindFirstChild("Title").Visible=false
                ctrl.Frame.Size=O(rowWidth,touch and 50 or 44)
            end
            if not c.ShowTitle and not c.Desc and not c.Description then
                input.Position=U(0,12,0.5,-16)
            end
            ctrl.draw=function(v) input.Text=v end
            function ctrl:Set(v,fire) self:emit(tostring(v or ""),fire) end
            ctrl:Set(c.Value or c.Default,false)
            input.FocusLost:Connect(function()
                if ctrl.Locked then input.Text=ctrl.Value else ctrl:Set(input.Text) end
            end)
            return ctrl
        end
        function tab:Dropdown(c)
            local values=c.Values or c.Options or {}
            assert(#values>0,"Dropdown requires at least one choice")
            local ctrl,rh=row(c,0,44)
            local selector=roundedButton(ctrl.Frame,"Choice","",U(1,-24,0,32),O(12,rh+2),base,accent)
            local border=edge(selector,dim,0.84)
            local caption=word(selector,"Selected","",U(1,-52,1,0),O(12,0),13,accent,true)
            local chevron=glyph(selector,"Chevron","down",U(1,-29,0.5,-9),accent)
            local height=math.min(4,#values)*36
            local list=scroll(ctrl.Frame,"Choices",false,U(1,-24,0,0),O(12,rh+40),4)
            list.Visible=false
            local choices,opened={},false
            local function expand(on)
                opened=on
                list.Visible=on
                if on then list.Size=U(1,-24,0,0) end
                animate(chevron,{Rotation=on and 180 or 0})
                animate(border,{Color=on and accent or dim,Transparency=on and 0.25 or 0.84})
                animate(list,{Size=U(1,-24,0,on and height or 0)})
                animate(ctrl.Frame,{Size=O(rowWidth,rh+44+(on and height or 0))})
            end
            ctrl.draw=function(v)
                caption.Text=tostring(v)
                for k,entry in ipairs(choices) do
                    local selected=values[k]==v
                    entry.tick.Visible=selected
                    entry.label.TextColor3=selected and accent or white
                    animate(entry.button,{BackgroundColor3=selected and tint or light})
                end
            end
            function ctrl:Set(v,fire)
                for _,item in ipairs(values) do
                    if item==v then
                        if opened then expand(false) end
                        self:emit(v,fire)
                        return true
                    end
                end
                return false
            end
            selector.Activated:Connect(function() if not ctrl.Locked and allowed() then expand(not opened) end end)
            for k,v in ipairs(values) do
                local opt=roundedButton(list,"Option"..k,"",U(1,-6,0,32),O(0,0),light,white)
                opt.LayoutOrder=k
                choices[k]={button=opt,
                    label=word(opt,"Label",tostring(v),U(1,-48,1,0),O(12,0),13,white,true),
                    tick=glyph(opt,"Check","check",U(1,-28,0.5,-9),accent)}
                opt.Activated:Connect(function() if not ctrl.Locked then ctrl:Set(v) end end)
                opt.MouseEnter:Connect(function()
                    if not ctrl.Locked then animate(opt,{BackgroundColor3=card:Lerp(accent,0.23)}) end
                end)
                opt.MouseLeave:Connect(function()
                    animate(opt,{BackgroundColor3=ctrl.Value==v and tint or light})
                end)
            end
            if not ctrl:Set(c.Value or c.Default,false) then ctrl:Set(values[1],false) end
            return ctrl
        end
        function tab:Colorpicker(c)
            local ctrl,rh=row(c,40,44)
            local preview=box(ctrl.Frame,"Color",O(27,24),U(1,-40,0,math.floor(rh/2)-12),accent,7)
            local input=field(ctrl,"","#RRGGBB")
            input.Size=O(92,32)
            local palette={"#FF737C","#FFD76D","#66E1B9","#77CAFF","#BBA5FF","#F1F5FC"}
            local swatches={}
            for k,code in ipairs(palette) do
                local color=C(code)
                local b=roundedButton(ctrl.Frame,"Swatch"..k,"",O(23,28),O(111+(k-1)*28,rh+4),color,white)
                swatches[k]=glyph(b,"Check","check",U(0.5,-9,0.5,-9),ink)
                b.Activated:Connect(function() if not ctrl.Locked then ctrl:Set(color) end end)
            end
            ctrl.draw=function(v)
                preview.BackgroundColor3=v
                input.Text="#"..v:ToHex()
                for k,tick in ipairs(swatches) do tick.Visible=input.Text:upper()==palette[k] end
            end
            function ctrl:Set(v,fire)
                if type(v)=="string" and v:match("^#?%x%x%x%x%x%x$") then v=C(v) end
                if typeof(v)~="Color3" then return false end
                self:emit(v,fire)
                return true
            end
            if not ctrl:Set(c.Default or c.Value or accent,false) then ctrl:Set(accent,false) end
            input.FocusLost:Connect(function()
                if ctrl.Locked or not ctrl:Set(input.Text) then ctrl.draw(ctrl.Value) end
            end)
            return ctrl
        end
        tab.ColorPicker=tab.Colorpicker
                -- Plain text actions can be edited in place. Each cell has its own style.
        function tab:ButtonRow(items)
            assert(#items>=1 and #items<=2,"Use one or two buttons per row")
            local height=touch and 44 or 35
            for _,item in ipairs(items) do height=math.max(height,item.Height or 0) end
            local line=box(page,"ButtonRow",O(rowWidth,height),O(0,0))
            line.LayoutOrder=nextOrder()
            local result={Frame=line}
            local gap=6
            reflow(function(span) line.Size=O(span,height) end)
            for i,item in ipairs(items) do
                local x=math.floor((rowWidth+gap)*(i-1)/#items)
                local width=math.floor((rowWidth+gap)*i/#items)-x-gap
                local b=roundedButton(line,"Cell"..i,item.Text or item.Title or "",O(width,height),O(x,0),card,white)
                reflow(function(span)
                    local left=math.floor((span+gap)*(i-1)/#items)
                    b.Position=O(left,0)
                    b.Size=O(math.floor((span+gap)*i/#items)-left-gap,height)
                end)
                local border=edge(b,accent,0.65)
                local cell={Frame=b}
                function cell:SetText(text) b.Text=tostring(text) end
                cell.SetTitle=cell.SetText
                function cell:SetStyle(style)
                    if style.Background then b.BackgroundColor3=style.Background end
                    if style.Color then b.TextColor3=style.Color end
                    if style.Size then b.TextSize=math.clamp(style.Size,10,26) end
                    if style.Border then border.Color=style.Border end
                    if style.Font then b.Font=style.Font end
                    if style.Align then b.TextXAlignment=style.Align end
                    if style.Radius then b:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(0,style.Radius) end
                    if style.Transparency then b.BackgroundTransparency=math.clamp(style.Transparency,0,1) end
                end
                cell:SetStyle(item)
                b.Activated:Connect(function()
                    if not allowed() then return end
                    if item.Panel then item.Panel:ToggleWindow() end
                    invoke(item.Callback,cell)
                end)
                b.MouseEnter:Connect(function() animate(border,{Transparency=0.1}) end)
                b.MouseLeave:Connect(function() animate(border,{Transparency=0.65}) end)
                result[i]=cell
            end
            return result
        end
        function tab:TextButton(item)
            return self:ButtonRow({item})[1]
        end

        -- Read-only values with no hitboxes or input handlers.
        function tab:StatRow(items)
            assert(#items>=1 and #items<=2,"Use one or two values per row")
            local height=touch and 62 or 56
            local line=box(page,"StatRow",O(rowWidth,height),O(0,0))
            line.LayoutOrder=nextOrder()
            reflow(function(span) line.Size=O(span,height) end)
            local cells={Frame=line}
            for i,item in ipairs(items) do
                local gap=#items==2 and 3 or 0
                local part=box(line,"Stat"..i,U(1/#items,-gap,1,0),U((i-1)/#items,i==2 and gap or 0,0,0),item.Background or card,9)
                translucent(part)
                edge(part,white,0.91)
                local name=word(part,"Label",item.Title or "",U(1,-22,0,15),O(11,6),11,dim,true)
                local value=word(part,"Value",tostring(item.Value or ""),U(1,-22,0,25),O(11,22),item.Size or 18,item.Color or accent,true)
                local cell={Frame=part}
                function cell:Set(v) value.Text=tostring(v) end
                cell.SetText=cell.Set
                function cell:Get() return value.Text end
                function cell:SetTitle(v) name.Text=tostring(v) end
                function cell:SetColor(v) value.TextColor3=v end
                cells[i]=cell
            end
            return cells
        end
        function tab:Stat(item) return self:StatRow({item})[1] end

        -- Master and disclosure are separate. Opening settings never starts a tool.
        function tab:Group(c)
            local group={Enabled=false,Expanded=false}
            local master=self:Toggle({Title=c.Title,Desc=c.Desc,Right=c.Key and 169 or 104,
                Callback=function(on) group:SetEnabled(on) end})
            group.Master=master
            local header=master.Frame
            local faceButton=header:FindFirstChild("Hitbox")
            faceButton.Size=O(59,header.Size.Y.Offset)
            faceButton.Position=U(1,-59,0,0)
            local arrow=word(header,"Expand","",U(1,c.Key and -128 or -60,1,0),O(0,0),12,white,false,true)
            arrow.ZIndex=4
            local icon=glyph(arrow,"Chevron","down",U(1,-32,0.5,-9),accent)
            if c.Key then
                local k=roundedButton(header,"OpenPanel",c.Key,O(63,touch and 36 or 28),U(1,-125,0.5,touch and -18 or -14),base,accent)
                k.ZIndex=5
                k.Activated:Connect(function()
                    if group.Enabled and allowed() then invoke(c.OnOpen,group)
                    elseif not win.Destroyed then win:Notify({Title=c.Title,Content="Enable the master switch first."}) end
                end)
                k.TextColor3=dim group.KeyButton=k
            end
            local body=box(page,"GroupBody",O(rowWidth,0),O(0,0))
            body.LayoutOrder=nextOrder()
            body.ClipsDescendants=true
            body.Visible=false
            local inner=box(body,"Items",O(rowWidth-16,0),O(13,2))
            inner.Interactable=false
            local list=new("UIListLayout",inner,{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
            local strip=box(body,"Accent",U(0,2,1,-6),O(2,3),accent,1)
            strip.BackgroundTransparency=0.5
            local token=0
            local function measure()
                local sum=0
                for _,obj in ipairs(inner:GetChildren()) do
                    if obj:IsA("GuiObject") and obj.Visible~=false then
                        sum=sum+obj.Size.Y.Offset+6
                    end
                end
                sum=math.max(0,sum-2)
                inner.Size=O(rowWidth-16,sum)
                if group.Expanded then animate(body,{Size=O(rowWidth,sum)}) end
            end
            list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(measure)
            function group:Expand(on)
                token=token+1
                local id=token
                self.Expanded=on==true
                animate(icon,{Rotation=self.Expanded and 180 or 0})
                if self.Expanded then body.Visible=true measure()
                else
                    animate(body,{Size=O(rowWidth,0)})
                    local function hide() if id==token and body.Parent then body.Visible=false end end
                    if cfg.Animations==false then hide() else task.delay(0.17,hide) end
                end
            end
            function group:SetEnabled(on)
                on=on==true
                if on and not allowed() then master:Set(false,false) return false end
                local changed=self.Enabled~=on
                self.Enabled=on
                if not win.Destroyed then
                    master:Set(on,false)
                    inner.Interactable=on
                end
                if not win.Destroyed and self.KeyButton then self.KeyButton.TextColor3=on and accent or dim end
                if changed then
                    if not on then
                        for _,ctrl in ipairs(self.Children) do
                            if ctrl.Kind=="Toggle" and ctrl:Get() then
                                if not win.Destroyed then ctrl:Set(false,false) end
                                invoke(ctrl.Off,false)
                            end
                        end
                    end
                    invoke(c.Callback,on,self)
                end
                return self.Enabled
            end
            win:OnDestroy(function()
                if group.Enabled then group:SetEnabled(false) end
            end)
            function group:Run(fn,...)
                if not self.Enabled or not allowed() then return false end
                invoke(fn,...)
                return true
            end
            arrow.Activated:Connect(function() group:Expand(not group.Expanded) end)
            group.Page=inner group.Body=body group.Children={}
            attach(group,inner,rowWidth-16,function() return allowed() and group.Enabled end)
            reflow(function(span)
                body.Size=O(span,body.Size.Y.Offset)
                group:Reflow(span-16)
                measure()
            end)
            if c.Expanded then group:Expand(true) end
            return group
        end

    end
        local panels={}
    local topZ=12
    function win:Panel(options)
        local opt=options or {}
        local pw=math.clamp(opt.Width or 344,320,620)
        local ph=math.clamp(opt.Height or 330,126,640)
        local panel={Closed=true,Title=opt.Title or "Panel"}
        local frame=box(bounds,"Panel",O(pw,ph),O(0,0),base,15)
        frame.Visible=false frame.Active=true frame.ZIndex=9
        edge(frame,accent,0.45)
        local ps=new("UIScale",frame,{Scale=1})
        local handle=word(frame,"Header",panel.Title,U(1,-68,0,42),O(14,0),15,white,true)
        handle.Active=true
        local closePanel=roundedButton(frame,"Close","",O(38,34),U(1,-46,0,4),card,white)
        glyph(closePanel,"CloseIcon","close",O(10,8),white)
        local area=scroll(frame,"Content",false,U(1,-16,1,-57),O(10,42),5)
        new("UIPadding",area,{PaddingLeft=UDim.new(0,3),PaddingTop=UDim.new(0,3),PaddingBottom=UDim.new(0,4)})
        panel.Frame=frame panel.Page=area
        local x,y
        local wantW,wantH=pw,ph
        local function placePanel(a,b)
            local v=bounds.AbsoluteSize
            if v.X<1 or v.Y<1 then return end
            ps.Scale=math.min(1,math.max(0.1,(v.X-8)/310),math.max(0.1,(v.Y-8)/122))
            pw=math.floor(math.clamp(wantW,310,math.max(310,(v.X-8)/ps.Scale)))
            ph=math.floor(math.clamp(wantH,122,math.max(122,(v.Y-8)/ps.Scale)))
            frame.Size=O(pw,ph)
            if panel.Reflow then panel:Reflow(pw-26) end
            local dx=math.max(0,v.X-pw*ps.Scale)
            local dy=math.max(0,v.Y-ph*ps.Scale)
            x=math.clamp(a or (v.X>=900 and dx-14 or dx/2),0,dx) y=math.clamp(b or dy/2,0,dy)
            frame.Position=O(x,y)
        end
        function panel:SetSize(width,height)
            wantW,wantH=tonumber(width) or pw,tonumber(height) or ph
            placePanel(x,y)
        end
        resizeHandle(frame,function(width,height)
            local view=bounds.AbsoluteSize
            panel:SetSize(math.min(width,(view.X-(x or 0))/ps.Scale),math.min(height,(view.Y-(y or 0))/ps.Scale))
        end)
        function panel:Close()
            self.Closed=true frame.Visible=false
        end
        function panel:Open()
            if win.Destroyed or (opt.Allow and not opt.Allow()) then return false end
            if bounds.AbsoluteSize.X<680 then
                for _,other in ipairs(panels) do if other~=self then other:Close() end end
            end
            topZ=topZ+1 frame.ZIndex=topZ
            self.Closed=false frame.Visible=true placePanel(x,y)
            return true
        end
        function panel:ToggleWindow() if self.Closed then self:Open() else self:Close() end end
        function panel:SetTitle(t) handle.Text=t self.Title=t end
        closePanel.Activated:Connect(function() panel:Close() end)
        bounds:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() placePanel(x,y) end)
        handle.InputBegan:Connect(function(io)
            if not pointer(io) then return end
            topZ=topZ+1 frame.ZIndex=topZ
            local a,b,pos=x,y,io.Position
            drag={input=io,touch=io.UserInputType==Enum.UserInputType.Touch,move=function(v)
                placePanel(a+v.X-pos.X,b+v.Y-pos.Y)
            end}
        end)
        panels[#panels+1]=panel
        attach(panel,area,pw-26,function() return not win.Destroyed and (not opt.Allow or opt.Allow()) end)

        return panel
    end
    ctx.closePanels=function() for _,p in ipairs(panels) do p:Close() end end

    win.Tools=win:Tab({Title="Tools",Icon="settings"},"Tools")
    win.Credits=win:Tab({Title="Credits",Icon="sparkle"},"Credits")
    mountTools(win,win.Tools,ctx,cfg,track)
    UI.LastWindow=win
    play("Open")
    return win
end

function UI:Notify(message)
    if self.LastWindow then self.LastWindow:Notify(message) end
end
return UI

end
local UI=getUI()
local window=UI:CreateWindow({GameName="Zero-Line",Id="LocalPreview",Layout="Sidebar"})
local home=window:Tab({Title="Home",Icon="home"})
local style=window:Tab({Title="Style",Icon="sparkle"})

-- Local example values. No game currency or server data is read or changed.
local balance,round,reward,double=1250,1,50,false
home:Section("Demo session")
local stats=home:StatRow({
    {Title="Balance",Value="$1,250"},
    {Title="Round",Value="01",Color=Color3.fromHex("#94BEFF")},
})
local summary=window:Panel({Title="Session",Width=330,Height=205})
local total=summary:Stat({Title="Balance",Value="$1,250"})
local function redraw()
    local formatted=tostring(balance):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
    stats[1]:Set("$"..formatted)
    stats[2]:Set(string.format("%02d",round))
    total:Set(stats[1]:Get())
end
local function nextRound()
    round=round+1
    balance=balance+reward*(double and 2 or 1)
    redraw()
end
local function reset() balance=1250 round=1 redraw() end
home:ButtonRow({
    {Text="Next round",Background=Color3.fromHex("#185449"),Callback=nextRound},
    {Text="Reset",Callback=reset},
})
home:Toggle({Title="Double reward",Callback=function(v) double=v end})
home:Slider({Title="Reward",Min=10,Max=200,Step=10,Default=reward,Callback=function(v) reward=v end})
home:Button({Title="Session window",Icon="layers",Callback=function() summary:ToggleWindow() end})
summary:ButtonRow({{Text="Next round",Callback=nextRound},{Text="Close",Callback=function() summary:Close() end}})
home:ButtonRow({
    {Text="Tools",Callback=function() window.Tools:Select() end},
    {Text="Credits",Callback=function() window.Credits:Select() end},
})
home:Section("More controls")
home:Input({Placeholder="Game name",Value="Zero-Line",Callback=function(text) window:SetGameName(text) end})
home:Dropdown({Title="Currency color",Values={"Mint","Blue","Gold"},Default="Mint",Callback=function(v)
    stats[1]:SetColor(Color3.fromHex(({Mint="#66E1B9",Blue="#94BEFF",Gold="#F8CA71"})[v]))
end})
home:Colorpicker({Title="Round color",Default=Color3.fromHex("#94BEFF"),Callback=function(v) stats[2]:SetColor(v) end})
local preview=home:Group({Title="Notifications"})
preview:Button({Title="Show sample",Callback=function()
    window:Notify({Title="Round "..round,Content="Current balance   "..stats[1]:Get()})
end})
style:Section("Appearance")
style:Input({Title="Game name",Value="Zero-Line",Callback=function(text) window:SetGameName(text) end})
style:Dropdown({Title="Avatar",Values={"Auto","Photo","3D"},Value="Auto",Callback=function(mode) window:SetAvatarMode(mode) end})
style:Slider({Title="Transparency",Default=2,Min=0,Max=50,Suffix="%",Callback=function(v) window:SetTransparency(v/100) end})
style:Toggle({Title="Sounds",Value=true,Callback=function(v) window:SetSoundsEnabled(v) end})
style:Slider({Title="Volume",Default=22,Min=0,Max=100,Suffix="%",Callback=function(v) window:SetSoundVolume(v/100) end})
style:Button({Title="Unload",Icon="power",Callback=function() window:Destroy() end})
return window
