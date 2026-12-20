-- MaxiUI 1.3.1 | Client UI module. Only Roblox content IDs for media.
-- Return value: UI. Call UI:CreateWindow(), then window:Tab() and tab:Button().
local DEFAULT = "Sidebar"

local UI = {Version = "1.3.1"}
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
-- Roblox Creator Store. Open / Notify: Pro Sound Effects. Close: Xellen (@X3ll3n).
local defaultSounds = {Open=9120132783, Notify=9119802009, Close=17628141786}
local Input = game:GetService("UserInputService")
local Tween = game:GetService("TweenService")
local Text = game:GetService("TextService")
local U, O, V, C = UDim2.new, UDim2.fromOffset, Vector2.new, Color3.fromHex
local layouts = {
    Sidebar = {w=630, h=440, accent="#66E1B9", base="#101518", card="#1D252B", radius=14},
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

function UI:CreateWindow(options)
    local cfg = options or {}
    local layout = cfg.Layout or DEFAULT
    local spec = assert(layouts[layout],"Use Sidebar, Top or Compact")
    local compact = layout=="Compact"
    local title = cfg.Title or "MaxiUI"
    local accent = cfg.Accent or C(spec.accent)
    local base,card = C(spec.base),C(spec.card)
    local light = card:Lerp(white,0.09)
    local secondary = cfg.Secondary or accent:Lerp(C("#78A6FF"),0.54)
    local tint = base:Lerp(accent,0.16)
    local player = Players.LocalPlayer
    local parent = cfg.Parent or assert(player,"MaxiUI needs a client"):WaitForChild("PlayerGui")
    local id = "MaxiUI_"..(cfg.Id or cfg.guiName or title)
    local old = parent:FindFirstChild(id)
    if old and old:IsA("ScreenGui") then old:Destroy() end
    local gui = new("ScreenGui",parent,{Name=id,ResetOnSpawn=false,DisplayOrder=cfg.DisplayOrder or 40,
        ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
    local bounds = box(gui,"Bounds",U(1,0,1,0),O(0,0))
    local small = bounds.AbsoluteSize.X>0 and bounds.AbsoluteSize.X<505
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
    local pad,head = compact and 10 or 14,compact and 46 or 56
    local sidebar = side and math.clamp(cfg.SideBarWidth or 146,112,w-316) or 0
    local pageW = w-sidebar-2*pad
    -- Keep the left stroke inside the scrolling viewport and preserve the right gutter.
    local inset=3
    local rowWidth=pageW-6-inset
    local footerH = showProfile and 48 or 0
    local pageH = h-head-pad-(side and 0 or 48+footerH)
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
        local divider=box(face,"SidebarLine",O(1,pageH-6),O(sidebar+3,head+3),dim)
        divider.BackgroundTransparency=0.87
    end
    local px,py
    local function place(x,y)
        local view = bounds.AbsoluteSize
        local dx,dy = math.max(0,view.X-w*scale.Scale),math.max(0,view.Y-h*scale.Scale)
        px,py=math.clamp(x or dx/2,0,dx),math.clamp(y or dy/2,0,dy)
        root.Position=O(px,py)
    end
    local function fit()
        local v=bounds.AbsoluteSize
        if v.X<=0 or v.Y<=0 then return end
        scale.Scale=math.max(0.05,math.min(1,(v.X-12)/w,(v.Y-12)/h))
        place()
    end
    fit()
    bounds:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
    local function begin(io,move)
        if pointer(io) and not win.Closed then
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
    local bar = box(root,"Header",O(w-96,head),O(0,0))
    bar.Active=true
    bar.InputBegan:Connect(function(io)
        local x,y=px or 0,py or 0
        local start=io.Position
        begin(io,function(p) place(x+p.X-start.X,y+p.Y-start.Y) end)
    end)
    local badge=box(bar,"Mark",O(30,30),U(0,pad,0.5,-15),accent,10)
    shade(badge,accent,secondary,45)
    edge(badge,white,0.77)
    local mark=word(badge,"Initial",cfg.Mark or title:match("%w") or "M",U(1,0,1,0),O(0,0),16,ink,true)
    mark.TextXAlignment=Enum.TextXAlignment.Center
    local function image(parentObj,uri,size,position)
        if type(uri)=="number" then uri="rbxassetid://"..tostring(uri) end
        if type(uri)~="string" or not uri:match("^rbx[%w]+://") then return false end
        new("ImageLabel",parentObj,{Name="Icon",Image=uri,Size=size,Position=position,ScaleType=Enum.ScaleType.Crop},8)
        return true
    end
    if image(badge,cfg.Icon,O(30,30),O(0,0)) then
        mark.Visible=false
    elseif paths[cfg.Icon] then
        mark.Visible=false
        glyph(badge,"Symbol",cfg.Icon,O(6,6),ink)
    end
    local subtitle=cfg.Author and cfg.Author~=""
    local caption=word(bar,"Title",title,U(1,-pad-46,0,21),U(0,pad+40,0.5,subtitle and -18 or -10),16,white,true)
    if subtitle then word(bar,"Author",cfg.Author,U(1,-pad-46,0,15),U(0,pad+40,0.5,2),11,dim) end
    function win:SetTitle(str) caption.Text=str end
    local function windowButton(name,kind,x,hover)
        local b=roundedButton(root,name,"",O(34,30),U(1,x,0,math.floor((head-30)/2)),card,white)
        glyph(b,"Symbol",kind,O(8,6),white)
        b.MouseEnter:Connect(function() animate(b,{BackgroundColor3=hover}) end)
        b.MouseLeave:Connect(function() animate(b,{BackgroundColor3=card}) end)
        return b
    end
    local minimize=windowButton("Hide","minus",-86,tint)
    local close=windowButton("Close","close",-46,C("#AC4059"))
    local op=type(cfg.OpenButton)=="table" and cfg.OpenButton or {}
    local reopen=roundedButton(bounds,"Restore",op.Title or title,O(128,38),U(0,12,0.5,-19),accent,ink)
    reopen.Visible=false
    function win:Open()
        if self.Destroyed or not self.Closed then return end
        self.Closed,root.Visible,reopen.Visible=false,true,false
        play("Open")
    end
    function win:Close()
        if self.Destroyed or self.Closed then return end
        self.Closed,root.Visible,drag=true,false,nil
        play("Close")
        reopen.Visible=op.Enabled~=false and (not op.OnlyMobile or Input.TouchEnabled)
    end
    function win:Toggle() if self.Closed then self:Open() else self:Close() end end
    minimize.Activated:Connect(function() win:Close() end)
    reopen.Activated:Connect(function() win:Open() end)
    close.Activated:Connect(function() win:Destroy() end)
    track(Input.InputBegan,function(io,processed)
        if not processed and not Input:GetFocusedTextBox() and io.KeyCode==(cfg.ToggleKey or Enum.KeyCode.RightShift) then
            win:Toggle()
        end
    end)

    local nav=scroll(root,"Tabs",not side,side and O(sidebar-pad, pageH-footerH) or O(w-pad*2,42),
        O(pad,compact and h-pad-40 or head),6)
    local content=box(root,"Pages",O(pageW,pageH),O(pad+sidebar,head+((side or compact) and 0 or 48)))
    content.ClipsDescendants=true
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
        local x=41
        local labelWidth=width-x-5
        word(panel,"DisplayName",player.DisplayName,O(labelWidth,16),O(x,5),12,white,true)
        word(panel,"Username","@"..player.Name,O(labelWidth,14),O(x,21),11,dim)
        local show=word(panel,"ShowNames","",U(1,0,1,0),O(0,0),12,white,false,true)
        show.ZIndex=4
        show.Activated:Connect(function()
            win:Notify({Title=player.DisplayName,Content="@"..player.Name,Sound=false})
        end)
    end

    function win:Tab(t)
        if type(t)=="string" then t={Title=t} end
        local i=#self.Tabs+1
        local name=t.Title or ("Tab "..i)
        local showIcon=t.Icon~=false
        local labelOffset=showIcon and 36 or 12
        local nw=side and sidebar-pad-5 or math.clamp(Text:GetTextSize(name,13,bold,V(1000,30)).X+labelOffset+14,78,192)
        local link=roundedButton(nav,"Tab"..i,"",O(nw,36),O(0,0),tint,dim)
        link.LayoutOrder,link.BackgroundTransparency=i,1
        local label=word(link,"TabTitle",name,U(1,-labelOffset-6,1,0),O(labelOffset,0),13,dim,true)
        local indicator=box(link,"Indicator",side and O(3,18) or U(1,-24,0,3),
            side and O(0,9) or O(12,compact and 0 or 33),accent,2)
        indicator.BackgroundTransparency=1
        local icon
        if showIcon and not image(link,t.Icon,O(18,18),O(11,9)) then
            local fallback=({"home","settings","chart","layers"})[i] or "layers"
            icon=glyph(link,"Symbol",paths[t.Icon] and t.Icon or fallback,O(11,9),dim)
        end
        local page=scroll(content,"Page"..i,false,U(1,0,1,0),O(0,0),compact and 6 or 9)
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
        self.Tabs[i]=tab
        function tab:Select() return win:SelectTab(self) end
        link.Activated:Connect(function() tab:Select() end)
        if i==1 then tab:Select() end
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
            local top=compact and 10 or 14
            local rh=2*top+20+dh
            local frame=box(page,"Row",O(width,rh+(extra or 0)),O(0,0),card,spec.radius-3)
            translucent(frame)
            frame.LayoutOrder=nextOrder()
            local rim=edge(frame,white,0.925)
            local titleObj=word(frame,"Title",c.Title or "",O(inner,20),O(12,top),14,white,true)
            if hasDesc then
                local d=word(frame,"Desc",desc,O(inner,dh),O(12,top+21),12,dim)
                d.TextWrapped=true
                d.TextYAlignment=Enum.TextYAlignment.Top
            end
            local ctrl={Frame=frame,Locked=false}
            function ctrl:SetTitle(value) titleObj.Text=value end
            function ctrl:Lock() self.Locked=true titleObj.TextColor3=dim end
            function ctrl:Unlock() self.Locked=false titleObj.TextColor3=white end
            function ctrl:Get() return self.Value end
            function ctrl:SetVisible(value) frame.Visible=value==true end
            function ctrl:Destroy() frame:Destroy() end
            function ctrl:emit(v,silent)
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
            b.Activated:Connect(function() if not ctrl.Locked then fn() end end)
        end
        function tab:Section(c)
            local titleText=type(c)=="string" and c or c.Title
            local titleRow=word(page,"Section",titleText,U(1,-8,0,26),O(0,0),13,accent,true)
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
            local tile=box(ctrl.Frame,"Action",O(28,28),U(1,-39,0.5,-14),tint,8)
            if not image(tile,c.Icon,O(18,18),O(5,5)) then
                glyph(tile,"Symbol",paths[c.Icon] and c.Icon or "arrow",O(5,5),accent)
            end
            ctrl.Frame.MouseEnter:Connect(function()
                if not ctrl.Locked then animate(tile,{Position=U(1,-36,0.5,-14)}) end
            end)
            ctrl.Frame.MouseLeave:Connect(function() animate(tile,{Position=U(1,-39,0.5,-14)}) end)
            hit(ctrl,function() invoke(c.Callback) end)
            return ctrl
        end
        function tab:Toggle(c)
            local ctrl=row(c,55)
            local trackBox=box(ctrl.Frame,"Switch",O(42,24),U(1,-55,0.5,-12),light,12)
            edge(trackBox,white,0.85)
            local knob=box(trackBox,"Thumb",O(18,18),O(3,3),white,9)
            ctrl.draw=function(v)
                animate(trackBox,{BackgroundColor3=v and accent or light})
                animate(knob,{Position=O(v and 21 or 3,3),BackgroundColor3=v and ink or white})
            end
            function ctrl:Set(v,fire) self:emit(v==true,fire) end
            local initial=c.Value
            if initial==nil then initial=c.Default end
            ctrl:Set(initial,false)
            hit(ctrl,function() ctrl:Set(not ctrl.Value) end)
            return ctrl
        end
        function tab:Slider(c)
            local range=type(c.Value)=="table" and c.Value or c
            local lo,hi=range.Min or 0,range.Max or 100
            local step=c.Step or range.Step or 1
            assert(hi>lo and step>0,"Slider requires Max > Min and Step > 0")
            local ctrl,rh=row(c,70,26)
            local value=word(ctrl.Frame,"Value","",O(70,20),U(1,-82,0,compact and 10 or 14),13,accent,true)
            value.TextXAlignment=Enum.TextXAlignment.Center
            value.BackgroundTransparency,value.BackgroundColor3=0,tint
            new("UICorner",value,{CornerRadius=UDim.new(0,7)})
            local zone=word(ctrl.Frame,"Drag","",U(1,-36,0,30),O(18,rh-7),12,white,false,true)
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
                if ctrl.Locked then return end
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
                if not ctrl.Locked then animate(border,{Color=accent,Transparency=0.22}) end
            end)
            input.FocusLost:Connect(function() animate(border,{Color=dim,Transparency=0.84}) end)
            input:GetPropertyChangedSignal("Text"):Connect(function()
                if ctrl.Locked then input:ReleaseFocus() end
            end)
            return input
        end
        function tab:Input(c)
            local ctrl=row(c,0,44)
            local input=field(ctrl,"",c.Placeholder)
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
            selector.Activated:Connect(function() if not ctrl.Locked then expand(not opened) end end)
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
        return tab
    end
    UI.LastWindow=win
    play("Open")
    return win
end

function UI:Notify(message)
    if self.LastWindow then self.LastWindow:Notify(message) end
end
return UI
