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

