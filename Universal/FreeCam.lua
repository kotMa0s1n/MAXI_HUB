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
