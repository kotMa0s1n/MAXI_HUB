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
