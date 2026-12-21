return function(ctx)
    local run=game:GetService("RunService")
    local input=game:GetService("UserInputService")
    local menus=game:GetService("GuiService")
    local disabled,restore=false,nil
    local connections={}
    local function clear()
        for _,c in ipairs(connections) do c:Disconnect() end
        connections={}
        if restore then restore:Destroy() restore=nil end
    end
    local function resume()
        if disabled then ctx.stop("Render") end
    end
    return function(enable)
        if not enable then
            -- Leave recovery controls attached if the client refuses to resume.
            if disabled then run:Set3dRenderingEnabled(true) end
            disabled=false
            clear()
            return
        end
        if disabled then return end
        if menus.MenuIsOpen then error("Close the Roblox menu first.") end
        -- Outside the window so it also works while minimized and on touch.
        restore=ctx.button(ctx.bounds,"Restore3D","Restore 3D  /  F8",UDim2.new(0.5,-81,0,8),UDim2.fromOffset(162,46))
        restore.ZIndex=100
        restore.Modal=true
        connections[1]=restore.Activated:Connect(resume)
        connections[2]=input.InputBegan:Connect(function(io)
            if io.KeyCode==Enum.KeyCode.F8 or io.KeyCode==Enum.KeyCode.Escape then resume() end
        end)
        connections[3]=menus.MenuOpened:Connect(resume)
        local ok,active=pcall(function() return run:Is3dRenderingEnabled() end)
        if ok and active==false then
            -- Take over a prior session without leaving the user on a blank screen.
            run:Set3dRenderingEnabled(true)
            clear()
            ctx.stop("Render","3D rendering restored.")
            return
        end
        run:Set3dRenderingEnabled(false)
        disabled=true
    end
end
