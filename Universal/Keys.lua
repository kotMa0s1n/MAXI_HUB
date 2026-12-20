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
