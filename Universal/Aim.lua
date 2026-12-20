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
