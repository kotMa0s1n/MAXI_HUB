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
