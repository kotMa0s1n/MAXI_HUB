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
        gui.DisplayOrder=2147483520 gui.ScreenInsets=Enum.ScreenInsets.None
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
