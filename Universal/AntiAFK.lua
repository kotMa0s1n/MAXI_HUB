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
