local function mountTools(win,tab,ctx,cfg,track)
    local settings={flySpeed=48,radius=100,smoothing=100,team=false,speed=16,jump=50}
    ctx.settings=settings
    ctx.binding=function() return win.Binding end
    local handlers,enabled,groups,windows,mirrors={},{},{},{},{}
    local function sync(k,v)
        for _,ctrl in ipairs(mirrors[k] or {}) do ctrl:Set(v,false) end
    end
    local function mirror(k,control)
        mirrors[k]=mirrors[k] or {}
        table.insert(mirrors[k],control)
    end
    settings.cursorStyle="Arrow" settings.cursorSize=24 settings.cursorId=""
    win.Groups=groups win.ToolWindows=windows
    local function notice(message)
        if not win.Destroyed then win:Notify({Title="MAXI HUB",Content=message,Duration=3}) end
    end
    ctx.status=function(_,message) notice(message) end
    ctx.hideMenu=function()
        ctx.cameraActive=true
        if ctx.cancelBinding then ctx.cancelBinding() end
    end
    ctx.returnMenu=function()
        ctx.cameraActive=false

    end
    local invite="https://discord.gg/CYJ26HW6BU"
    local open=cfg.OpenDiscord or openurl
    local copy=cfg.CopyText or setclipboard or toclipboard
    win.Credits:Section("Community")
    win.Credits:Button({Title="Discord",Desc=invite,Callback=function()
        local function try(fn)
            if type(fn)~="function" then return false end
            local ok,result=pcall(fn,invite)
            return ok and result~=false
        end
        if try(open) then notice("Discord invite requested.")
        elseif try(copy) then notice("Invite copied.")
        else
            local field=win.InviteField
            field.Parent.Visible=true
            task.defer(function()
                if win.Destroyed then return end
                field:CaptureFocus()
                field.CursorPosition=#invite+1 field.SelectionStart=1
            end)
        end
    end})
    local fieldRow=win.Credits:Input({Title="Select and copy",Value=invite})
    win.InviteField=fieldRow.Frame:FindFirstChild("Input")
    fieldRow:SetVisible(false)
    -- Reveal a selectable field on clients without an external URL or clipboard API.
    local original=win.InviteField
    original.ClearTextOnFocus=false
    original.FocusLost:Connect(function() original.Text=invite end)
    win.Credits:Section("Credits")
    win.Credits:Paragraph({Title="MAXI HUB   /   MaxiUI "..UI.Version,
        Desc="kotMa0s1n  ·  maxkiti01\nInput layout based on ryp#5687. Infinite Yield by EdgeIY and contributors."})

    local instant={Movement=true,Keys=true,AntiAFK=true,Render=true,Cursor=true}
    local function change(name,on)
        local g=groups[name]
        if not g or win.Destroyed or (on and not g.Enabled) then return false end
        if enabled[name]==on then sync(name,on) return true end
        if on and name=="FreeCam" then
            for _,other in ipairs({"Aim","Render","Cursor"}) do
                if enabled[other] then
                    if instant[other] then groups[other]:SetEnabled(false) else change(other,false) end
                    if enabled[other] then sync(name,false) return false end
                end
            end
        elseif on and (name=="Aim" or name=="Cursor" or name=="Render") and enabled.FreeCam then
            change("FreeCam",false)
        end
        local before=enabled[name]
        enabled[name]=on
        local ok,err=pcall(function()
            if not handlers[name] then handlers[name]=factories[name](ctx) end
            handlers[name](on)
        end)
        if not ok then
            enabled[name]=before
            if on and handlers[name] then pcall(handlers[name],false) end
            warn("[MaxiUI] "..name.." "..tostring(err))
            notice(name.." unavailable. Check client permissions.")
        end
        sync(name,enabled[name])
        return ok
    end
    ctx.stop=function(name,reason)
        if instant[name] then groups[name]:SetEnabled(false) else change(name,false) end
        if reason then notice(reason) end
    end
    function win:SetTool(name,on)
        if instant[name] and not on then return self:SetMaster(name,false) end
        return change(name,on==true)
    end
    function win:GetTool(name) return enabled[name]==true end
    function win:SetMaster(name,on)
        if not groups[name] or self.Destroyed then return false end
        groups[name]:SetEnabled(on==true)
        return groups[name].Enabled==(on==true)
    end
    function win:OpenTool(name)
        local panel=windows[name]
        if not panel or not groups[name].Enabled then
            notice("Enable the master switch first.")
            return false
        end
        return panel:Open()
    end
    local function toggle(target,name,title)
        mirror(name,target:Toggle({Title=title,Value=false,Callback=function(v) change(name,v) end}))
    end
    local function tune(k,v)
        settings[k]=v
        sync(k,v)
        if enabled.Movement and (k=="speed" or k=="jump") then ctx.refreshMotion() end
        if enabled.Cursor and k:sub(1,6)=="cursor" then ctx.refreshCursor() end
    end
    local function slider(target,key,title,lo,hi,step)
        mirror(key,target:Slider({Title=title,Min=lo,Max=hi,Step=step,Default=settings[key],
            Callback=function(v) tune(key,v) end}))
    end
    local function tool(name,title,activeTitle,build)
        enabled[name]=false
        local separate=name=="FreeCam" or name=="Aim" or name=="Cursor"
        local g
        local function apply(on,group)
            if win.Destroyed then return end
            if instant[name] or not on then
                change(name,on)
                if enabled[name]~=on then
                    group.Enabled=enabled[name]
                    group.Master:Set(group.Enabled,false)
                    if group.Page then group.Page.Interactable=group.Enabled end
                    on=group.Enabled
                end
            end
            if not on then
                if windows[name] then windows[name]:Close() end
                if name=="Aim" and ctx.cancelBinding then ctx.cancelBinding() end
            end
            if group.Expand then group:Expand(on) end
        end
        if not build then
            g={Enabled=false,Expanded=false}
            function g:SetEnabled(on)
                if win.Destroyed then return end
                self.Enabled=on==true
                self.Master:Set(self.Enabled,false)
                apply(self.Enabled,self)
            end
            g.Master=tab:Toggle({Title=title,Callback=function(v) g:SetEnabled(v) end})
        else
            g=tab:Group({Title=title,Key=separate and "Open" or nil,
                OnOpen=function() win:OpenTool(name) end,Callback=apply})
        end
        groups[name]=g
        local function fill(target)
            if activeTitle then toggle(target,name,activeTitle) end
            build(target)
        end
        if build then fill(g) end
        if separate then
            local panel=win:Panel({Title=title,Height=name=="FreeCam" and 244 or 315,
                Allow=function() return g.Enabled end})
            windows[name]=panel
            fill(panel)
        end
    end
    local aimKey=cfg.AimKey
    if aimKey==nil then aimKey=Enum.KeyCode.F end
    local keyButtons={}
    local function keyName(k) return k and (k.Name or tostring(k)) or "Off" end
    local function updateKey()
        for _,button in ipairs(keyButtons) do
            button:SetText(win.Binding and "Press a key  /  Esc to cancel" or "Aim key   ·   "..keyName(aimKey))
        end
    end
    ctx.cancelBinding=function() win.Binding=false updateKey() end
    function win:SetAimKey(k)
        if k and (k==Enum.KeyCode.Unknown or k==(cfg.ToggleKey or Enum.KeyCode.RightShift)) then
            notice("Choose a different key. This one is reserved.")
            ctx.cancelBinding()
            return false
        end
        aimKey=k or false
        ctx.cancelBinding()
        return true
    end
    function win:GetAimKey() return aimKey end
    tab:Section("Controls")
    tool("FreeCam","Camera","FreeCam",function(t)
        slider(t,"flySpeed","Flight speed",4,160,2)
        t:Paragraph({Title=ctx.touch and "Touch controls" or "Shift + P",
            Desc=ctx.touch and "Stick to move, swipe to look. Tap Exit camera to return." or "WASD to fly. Q / E for height. F releases the mouse. Hold RMB to look."})
    end)
    tool("Aim","Aim","Tracking",function(t)
        mirror("team",t:Toggle({Title="Skip teammates",Callback=function(v) tune("team",v) end}))
        slider(t,"radius","Radius (px)",30,320,5)
        slider(t,"smoothing","Tracking strength (%)",1,100,1)
        local key=t:TextButton({Text="Aim key   ·   "..keyName(aimKey),Callback=function()
            if win.Binding then ctx.cancelBinding() return end
            win.Binding=true updateKey()
            local generation={}
            ctx.bindingTimer=generation
            task.delay(10,function()
                if not win.Destroyed and win.Binding and ctx.bindingTimer==generation then ctx.cancelBinding() end
            end)
        end})
        keyButtons[#keyButtons+1]=key
        t:TextButton({Text="Clear shortcut",Callback=function() win:SetAimKey(false) end})
    end)
    tool("Movement","Movement",nil,function(t)
        slider(t,"speed","Walk speed",0,100,1)
        slider(t,"jump","Jump power",0,150,1)
    end)
    tool("AntiAFK","Anti-AFK")
    tool("Keys","Input")
    tool("Render","3D render off")
    tool("Cursor","Mouse",nil,function(t)
        mirror("cursorStyle",t:Dropdown({Title="Pointer",Values={"Arrow","Dot","Image"},Default="Arrow",
            Callback=function(v) tune("cursorStyle",v) end}))
        slider(t,"cursorSize","Size (px)",12,48,1)
        mirror("cursorId",t:Input({Placeholder="Roblox image ID",Callback=function(v)
            local id=v:match("^%s*(%d+)%s*$") or v:match("^rbxassetid://(%d+)$")
            if not id and v~="" then notice("Use a numeric Roblox image ID.") sync("cursorId",settings.cursorId) return end
            tune("cursorId",id or "")
        end}))
    end)
    local launched=false
    tab:Button({Title="Infinite Yield",Callback=function()
        if launched then notice("Already requested this session.") return end
        local entry=cfg.InfiniteYield
        if type(entry)~="function" then
            local m=game:GetService("ReplicatedStorage"):FindFirstChild("InfiniteYield")
            if m and m:IsA("ModuleScript") then
                entry=function()
                    local exported=require(m)
                    if type(exported)=="function" then exported() end
                end
            elseif type(isfile)=="function" and type(readfile)=="function" and type(loadstring)=="function" then
                local found,exists=pcall(isfile,"InfiniteYield.lua")
                if found and exists then
                    entry=function()
                        local chunk,reason=loadstring(readfile("InfiniteYield.lua"),"@InfiniteYield.lua")
                        assert(chunk,reason)
                        chunk()
                    end
                end
            end
        end
        if not entry then notice("Missing local InfiniteYield module or InfiniteYield.lua.") return end
        launched=true
        task.spawn(function()
            if win.Destroyed then launched=false return end
            local ok,err=pcall(entry)
            if not ok then launched=false warn("[MaxiUI] "..tostring(err)) notice("Infinite Yield failed to start.") end
        end)
    end})

    tab:Section("Interface")
    local privacy=tab:Toggle({Title="Anonymous",Value=win.Anonymous,Callback=function(v) win:SetAnonymous(v) end})
    ctx.privacy=privacy
    tab:ButtonRow({
        {Text="Reset size",Callback=function() win:ResetSize() end},
        {Text="Stop tools",Callback=function()
            for _,group in pairs(groups) do group:SetEnabled(false) end
            ctx.cancelBinding()
            ctx.closePanels()
        end},
    })
    track(Input.InputBegan,function(io,processed)
        if win.Destroyed or Input:GetFocusedTextBox() then return end
        local K=Enum.KeyCode
        if win.Binding then
            if io.UserInputType~=Enum.UserInputType.Keyboard then return end
            if io.KeyCode==K.Escape then ctx.cancelBinding()
            elseif io.KeyCode==K.Backspace then win:SetAimKey(false)
            else win:SetAimKey(io.KeyCode) end
            return
        end
        if processed then return end
        if groups.FreeCam.Enabled and io.KeyCode==K.P and (Input:IsKeyDown(K.LeftShift) or Input:IsKeyDown(K.RightShift)) then
            change("FreeCam",not enabled.FreeCam)
        elseif groups.Aim.Enabled and aimKey and io.KeyCode==aimKey and not enabled.FreeCam then
            change("Aim",not enabled.Aim)
        end
    end)
    if Input.WindowFocusReleased then track(Input.WindowFocusReleased,ctx.cancelBinding) end
    win:OnDestroy(function()
        for k,fn in pairs(handlers) do
            if enabled[k] then pcall(fn,false) enabled[k]=false end
        end
    end)
end

