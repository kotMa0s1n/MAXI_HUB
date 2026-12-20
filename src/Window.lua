function UI:CreateWindow(options)
    local cfg = options or {}
    local layout = cfg.Layout or DEFAULT
    local spec = assert(layouts[layout],"Use Sidebar, Top or Compact")
    local compact = layout=="Compact"
    local title = cfg.GameName or cfg.Title or "Universal"
    local accent = cfg.Accent or C(spec.accent)
    local base,card = C(spec.base),C(spec.card)
    local light = card:Lerp(white,0.09)
    local secondary = cfg.Secondary or accent:Lerp(C("#78A6FF"),0.54)
    local tint = base:Lerp(accent,0.16)
    local player = Players.LocalPlayer
    if UI.LastWindow and not UI.LastWindow.Destroyed and UI.LastWindow.Gui.Name=="MaxiUI_"..(cfg.Id or cfg.guiName or title) then
        UI.LastWindow:Destroy()
    end
    local parent = cfg.Parent or assert(player,"MaxiUI needs a client"):WaitForChild("PlayerGui")
    local id = "MaxiUI_"..(cfg.Id or cfg.guiName or title)
    local old = parent:FindFirstChild(id)
    if old and old:IsA("ScreenGui") then old:Destroy() end
    local gui = new("ScreenGui",parent,{Name=id,ResetOnSpawn=false,DisplayOrder=cfg.DisplayOrder or 40,
        ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
    local bounds = box(gui,"Bounds",U(1,0,1,0),O(0,0))
    local touch=Input.TouchEnabled==true
    local small = touch or (bounds.AbsoluteSize.X>0 and bounds.AbsoluteSize.X<505)
    if touch then compact=false end
    local side = layout=="Sidebar" and not small
    local user = type(cfg.User)=="table" and cfg.User or {}
    local showProfile = player and cfg.Profile~=false and cfg.User~=false
        and user.Enabled~=false and not user.Anonymous
    local sz = cfg.Size
    local function pixels(axis,length,default)
        if not axis then return default end
        return math.floor(axis.Scale*length+axis.Offset+0.5)
    end
    local w = math.max(side and 470 or 340,pixels(sz and sz.X,bounds.AbsoluteSize.X,small and 365 or spec.w))
    local h = math.max(260,pixels(sz and sz.Y,bounds.AbsoluteSize.Y,spec.h))
    if touch then w=math.clamp(math.floor(bounds.AbsoluteSize.X-12),340,394) end
    local pad,head = (touch or compact) and 10 or 14,compact and 46 or 56
    local sidebar = side and math.clamp(cfg.SideBarWidth or 146,112,w-316) or 0
    local pageW = w-sidebar-2*pad
    -- Keep the left stroke inside the scrolling viewport and preserve the right gutter.
    local inset=3
    local rowWidth=pageW-6-inset
    local footerH = showProfile and 48 or 0
    local function pageHeight()
        return h-head-pad-(side and 0 or 48+footerH)
    end
    local pageH = pageHeight()
    local resizeContent
    local win = {Tabs={},Destroyed=false,Closed=false,Gui=gui}
    local links,hooks,drag = {},{},nil
    local function track(signal,fn)
        links[#links+1]=signal:Connect(fn)
    end
    local function animate(obj,props)
        if cfg.Animations==false then
            for key,val in pairs(props) do obj[key]=val end
        else
            Tween:Create(obj,TweenInfo.new(0.16,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),props):Play()
        end
    end
    -- PlayLocalSound plays an independent copy, so closing the GUI can't cut it off.
    local sounds=type(cfg.Sounds)=="table" and cfg.Sounds or {}
    local enabled=cfg.Sounds~=false and sounds.Enabled~=false
    local volume=math.clamp(tonumber(cfg.SoundVolume or sounds.Volume) or 0.22,0,1)
    local lastNotify=-math.huge
    local function play(event)
        if not enabled or volume<=0 or win.Destroyed then return end
        local asset=sounds[event]
        if asset==nil then asset=defaultSounds[event] end
        if not asset or asset=="" then return end
        if event=="Notify" then
            local now=os.clock()
            if now-lastNotify<0.35 then return end
            lastNotify=now
        end
        if tonumber(asset) then asset="rbxassetid://"..tostring(asset) end
        if type(asset)~="string" then return end
        local sound=Instance.new("Sound")
        local ok,err=pcall(function()
            sound.SoundId=asset
            sound.Volume=volume
            SoundService:PlayLocalSound(sound)
        end)
        sound:Destroy()
        if not ok then warn("[MaxiUI] "..event.." sound: "..tostring(err)) end
    end
    function win:SetSoundVolume(v) volume=math.clamp(tonumber(v) or volume,0,1) end
    function win:SetSoundsEnabled(on) enabled=on==true end
    local function cleanup()
        if win.Destroyed then return end
        win.Destroyed=true
        drag=nil
        for _,c in ipairs(links) do c:Disconnect() end
        if UI.LastWindow==win then UI.LastWindow=nil end
        for _,f in ipairs(hooks) do invoke(f) end
    end
    gui.Destroying:Connect(cleanup)
    function win:OnDestroy(fn) hooks[#hooks+1]=fn end
    function win:Destroy()
        if self.Destroyed then return end
        self.ExplicitDestroy=true
        if not self.Closed then play("Close") end
        cleanup()
        gui:Destroy()
    end
    local root = box(bounds,"Window",O(w,h),O(0,0))
    root.Active=true
    root.ZIndex=2
    local scale = new("UIScale",root,{Scale=1})
    for _,spread in ipairs({10,5,2}) do
        local shadow=box(root,"Shadow",U(1,2*spread,1,2*spread),O(-spread,5-spread),C("#000000"),spec.radius+4+spread)
        shadow.BackgroundTransparency=0.94-spread*0.004
    end
    local face=box(root,"Surface",U(1,0,1,0),O(0,0),base,spec.radius+4)
    shade(face,base:Lerp(accent,0.072),base,72)
    edge(face,accent,0.73)
    -- Only blend the surfaces. Text, controls and avatar stay opaque.
    local glass=math.clamp(tonumber(cfg.Transparency) or (cfg.Transparent==false and 0 or 0.02),0,0.5)
    local surfaces=setmetatable({},{__mode="k"})
    local function panelAlpha() return math.min(glass*2,0.55) end
    local function translucent(obj)
        surfaces[obj]=true
        obj.BackgroundTransparency=panelAlpha()
    end
    face.BackgroundTransparency=glass
    function win:SetTransparency(value)
        if self.Destroyed then return end
        glass=math.clamp(tonumber(value) or glass,0,0.5)
        face.BackgroundTransparency=glass
        for obj in pairs(surfaces) do
            if obj.Parent then obj.BackgroundTransparency=panelAlpha() end
        end
    end
    local rule=box(face,"HeaderLine",U(1,-pad*2,0,1),O(pad,head-5),accent)
    shade(rule,accent,secondary)
    rule.BackgroundTransparency=0.73
    if side then
        local divider=box(face,"SidebarLine",U(0,1,1,-head-pad-6),O(sidebar+3,head+3),dim)
        divider.BackgroundTransparency=0.87
    end
    local px,py
    local defaultW,defaultH=w,h
    local wantedW,wantedH=w,h
    local customized=false
    local function place(x,y)
        local view = bounds.AbsoluteSize
        local dx,dy = math.max(0,view.X-w*scale.Scale),math.max(0,view.Y-h*scale.Scale)
        px,py=math.clamp(x or dx/2,0,dx),math.clamp(y or dy/2,0,dy)
        root.Position=O(px,py)
    end
    -- Width and height change independently. Only use UIScale for undersized screens.
    local function fit(anchored)
        local v=bounds.AbsoluteSize
        if v.X<=0 or v.Y<=0 then return end
        local minW=side and sidebar+324 or 310
        local minH=side and 276 or 282
        local availW,availH=math.max(1,v.X-8),math.max(1,v.Y-8)
        scale.Scale=math.min(1,availW/minW,availH/minH)
        local l=anchored and (px or 0) or 0
        local top=anchored and (py or 0) or 0
        if touch and not customized then
            wantedW=math.min(404,availW)
            wantedH=math.min(500,availH)
        end
        w=math.floor(math.clamp(wantedW,minW,math.max(minW,math.min(availW,v.X-l)/scale.Scale)))
        h=math.floor(math.clamp(wantedH,minH,math.max(minH,math.min(availH,v.Y-top)/scale.Scale)))
        pageW=w-sidebar-2*pad
        pageH=pageHeight()
        rowWidth=pageW-6-inset
        root.Size=O(w,h)
        if resizeContent then resizeContent() end
        place(px,py)
    end
    function win:SetSize(width,height)
        wantedW,wantedH=tonumber(width) or w,tonumber(height) or h
        customized=true
        fit(false)
    end
    function win:ResetSize()
        wantedW,wantedH=defaultW,defaultH
        customized=false px,py=nil,nil
        fit(false)
    end
    fit(false)
    bounds:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() drag=nil fit(false) end)
    local function begin(io,move)
        if pointer(io) and not win.Destroyed then
            drag={input=io,move=move,touch=io.UserInputType==Enum.UserInputType.Touch}
            move(io.Position)
        end
    end
    track(Input.InputChanged,function(io)
        if drag and (io==drag.input or (not drag.touch and io.UserInputType==Enum.UserInputType.MouseMovement)) then
            drag.move(io.Position)
        end
    end)
    track(Input.InputEnded,function(io)
        if drag and (io==drag.input or (not drag.touch and io.UserInputType==Enum.UserInputType.MouseButton1)) then drag=nil end
    end)
    local function resizeHandle(parent,resize)
        local grip=word(parent,"Resize","",O(touch and 32 or 23,touch and 32 or 23),U(1,0,1,0),12,white,false,true)
        grip.AnchorPoint=V(1,1) grip.ZIndex=8
        for i=1,3 do
            local stripe=box(grip,"Grip",O(3*i+1,2),U(1,-6-3*i,1,-5-2*i),accent,1)
            stripe.Rotation=-45
        end
        grip.InputBegan:Connect(function(io)
            local pos=io.Position
            local a,b=parent.Size.X.Offset,parent.Size.Y.Offset
            local factor=parent:FindFirstChildOfClass("UIScale").Scale
            begin(io,function(p)
                resize(a+(p.X-pos.X)/factor,b+(p.Y-pos.Y)/factor)
            end)
        end)
    end
    resizeHandle(root,function(width,height)
        customized=true wantedW,wantedH=width,height
        fit(true)
    end)
    local bar = box(root,"Header",U(1,-96,0,head),O(0,0))
    bar.Active=true
    bar.InputBegan:Connect(function(io)
        local x,y=px or 0,py or 0
        local start=io.Position
        begin(io,function(p) place(x+p.X-start.X,y+p.Y-start.Y) end)
    end)
    brand(bar,U(0,pad,0.5,-16))
    local function image(parentObj,uri,size,position)
        if type(uri)=="number" then uri="rbxassetid://"..tostring(uri) end
        if type(uri)~="string" or not uri:match("^rbx[%w]+://") then return false end
        new("ImageLabel",parentObj,{Name="Icon",Image=uri,Size=size,Position=position,ScaleType=Enum.ScaleType.Crop},8)
        return true
    end
    local brandWidth=math.ceil(Text:GetTextSize("MAXI HUB",16,bold,V(1000,30)).X)+4
    local start=pad+42
    word(bar,"Brand","MAXI HUB",O(brandWidth,26),U(0,start,0.5,-13),16,white,true)
    local gx=start+brandWidth+6
    local caption=word(bar,"GameName",title,U(1,-gx-2,0,24),U(0,gx,0.5,-11),12,dim)
    function win:SetTitle(str) caption.Text=tostring(str) end
    win.SetGameName=win.SetTitle
    local function windowButton(name,kind,x,hover)
        local b=roundedButton(root,name,"",O(touch and 42 or 34,touch and 44 or 30),U(1,x,0,math.floor((head-(touch and 44 or 30))/2)),card,white)
        glyph(b,"Symbol",kind,U(0.5,-9,0.5,-9),white)
        b.MouseEnter:Connect(function() animate(b,{BackgroundColor3=hover}) end)
        b.MouseLeave:Connect(function() animate(b,{BackgroundColor3=card}) end)
        return b
    end
    local minimize=windowButton("Hide","minus",touch and -94 or -86,tint)
    local close=windowButton("Close","close",touch and -48 or -46,C("#AC4059"))
    local op=type(cfg.OpenButton)=="table" and cfg.OpenButton or {}
    local reopen=roundedButton(bounds,"Restore","MAXI HUB",O(122,46),U(0,8,0.5,-23),base,white)
    edge(reopen,accent,0.32)
    reopen.ZIndex=7
    reopen.Visible=false
    local ctx=contextFor(player,gui,bounds,accent)
    ctx.menu=root
    ctx.restore=reopen
    ctx.canReopen=op.Enabled~=false and not op.OnlyMobile
    function win:Open()
        if self.Destroyed or not self.Closed then return end
        self.Closed,root.Visible,reopen.Visible=false,true,false
        play("Open")
    end
    function win:Close()
        if self.Destroyed or self.Closed then return end
        if ctx.cancelBinding then ctx.cancelBinding() end
        self.Closed,root.Visible,drag=true,false,nil
        play("Close")
        reopen.Visible=touch or ctx.canReopen
    end
    function win:Toggle() if self.Closed then self:Open() else self:Close() end end
    minimize.Activated:Connect(function() win:Close() end)
    reopen.Activated:Connect(function() win:Open() end)
    close.Activated:Connect(function() win:Destroy() end)
    track(Input.InputBegan,function(io,processed)
        if not win.Binding and not processed and not Input:GetFocusedTextBox() and io.KeyCode==(cfg.ToggleKey or Enum.KeyCode.RightShift) then
            win:Toggle()
        end
    end)

    local nav=scroll(root,"Tabs",not side,side and O(sidebar-pad, math.max(38,pageH-footerH-92)) or O(w-pad*2-157,44),
        O(pad,compact and h-pad-40 or head),6)
    local content=box(root,"Pages",O(pageW,pageH),O(pad+sidebar,head+((side or compact) and 0 or 48)))
    content.ClipsDescendants=true
    resizeContent=function()
        content.Size=O(pageW,pageH)
        nav.Size=side and O(sidebar-pad,math.max(38,pageH-footerH-92)) or O(w-pad*2-157,44)
        nav.Position=O(pad,compact and h-pad-40 or head)
        local profile=root:FindFirstChild("Profile")
        if profile then profile.Position=O(pad,h-pad-(footerH-8)-(compact and 48 or 0)) end
        for _,tab in ipairs(win.Tabs) do
            if tab==win.Tools or tab==win.Credits then
                local first=tab==win.Tools
                tab.Nav.Position=side and O(pad,h-pad-footerH-(first and 85 or 42))
                    or O(w-pad-73-(first and 79 or 0),compact and h-pad-40 or head)
            end
            tab:Reflow(rowWidth)
        end
    end
    function win:SelectTab(index)
        local target=type(index)=="number" and self.Tabs[index] or index
        if type(target)~="table" or self.Tabs[target.Index]~=target then return false end
        for _,tab in ipairs(self.Tabs) do
            local selected=tab==target
            tab.Page.Visible=selected
            animate(tab.Nav,{BackgroundTransparency=selected and 0 or 1})
            animate(tab.Label,{TextColor3=selected and white or dim})
            animate(tab.Indicator,{BackgroundTransparency=selected and 0 or 1})
            if tab.Icon then
                for _,segment in ipairs(tab.Icon:GetChildren()) do
                    animate(segment,{BackgroundColor3=selected and accent or dim})
                end
            end
        end
        self.Active=target
        target.Page.Position=O(0,7)
        animate(target.Page,{Position=O(0,0)})
        return true
    end
    function win:Notify(config)
        if self.Destroyed then return end
        local t=type(config)=="string" and {Content=config} or config
        if t.Sound~=false then play("Notify") end
        local prior=bounds:FindFirstChild("Notice")
        if prior then prior:Destroy() end
        local toast=box(bounds,"Notice",O(math.max(160,math.min(318,bounds.AbsoluteSize.X-24)),76),U(1,-14,1,0),card,12)
        toast.AnchorPoint,toast.ZIndex=V(1,1),10
        edge(toast,accent,0.58)
        box(toast,"Accent",O(3,44),O(0,16),accent,2)
        word(toast,"Title",t.Title or title,U(1,-28,0,20),O(14,9),14,accent,true)
        local msg=word(toast,"Content",t.Content or t.Desc or "",U(1,-28,0,36),O(14,30),12,white)
        msg.TextWrapped=true
        animate(toast,{Position=U(1,-14,1,-14)})
        task.delay(t.Duration or 3,function() if toast.Parent then toast:Destroy() end end)
    end

    function win:SetAnonymous(hidden)
        self.Anonymous=hidden==true
        if ctx.privacy then ctx.privacy:Set(self.Anonymous,false) end
        local profile=root:FindFirstChild("Profile")
        if profile then
            profile:FindFirstChild("Portrait").Visible=not self.Anonymous
            profile:FindFirstChild("Mark").Visible=self.Anonymous
            profile:FindFirstChild("DisplayName").Text=self.Anonymous and "MAXI HUB" or player.DisplayName
            profile:FindFirstChild("Username").Text=self.Anonymous and "@MAXI_HUB" or "@"..player.Name
        end
        local notice=bounds:FindFirstChild("Notice")
        if self.Anonymous and notice then notice:Destroy() end
    end
    if showProfile then
        local width=side and sidebar-pad-5 or math.min(188,pageW-6)
        local height=footerH-8
        local y=h-pad-height-(compact and 48 or 0)
        local panel=box(root,"Profile",O(width,height),O(pad,y),card,10)
        translucent(panel)
        edge(panel,accent,0.82)
        local avatar=box(panel,"Portrait",O(28,28),O(6,6),tint,14)
        edge(avatar,accent,0.32)

        -- A neutral silhouette is visible only while Roblox has no loaded portrait.
        local placeholder=box(avatar,"Placeholder",U(1,0,1,0),O(0,0))
        box(placeholder,"Head",O(8,8),O(10,5),dim,4)
        box(placeholder,"Shoulders",O(16,7),O(6,15),dim,4)
        bindPortrait(win,player,avatar,placeholder,track,cfg.AvatarMode or "Auto")
        local logo=brand(panel,O(4,4))
        logo.Visible=false
        local x=41
        local labelWidth=width-x-5
        word(panel,"DisplayName",player.DisplayName,O(labelWidth,16),O(x,5),12,white,true)
        word(panel,"Username","@"..player.Name,O(labelWidth,14),O(x,21),11,dim)
        local show=word(panel,"ShowNames","",U(1,0,1,0),O(0,0),12,white,false,true)
        show.ZIndex=4
        show.Activated:Connect(function()
            if win.Anonymous then return end
            win:Notify({Title=player.DisplayName,Content="@"..player.Name,Sound=false})
        end)
    end

    win:SetAnonymous(cfg.Anonymous==true)
    local attach
    function win:Tab(t,system)
        if type(t)=="string" then t={Title=t} end
        local i=system and #self.Tabs+1 or (#self.Tabs-1)
        local name=t.Title or ("Tab "..i)
        local showIcon=t.Icon~=false and (not system or side)
        local labelOffset=showIcon and 36 or 12
        local nw=side and sidebar-pad-5 or math.clamp(Text:GetTextSize(name,13,bold,V(1000,30)).X+labelOffset+14,78,192)
        local tabH=touch and 42 or 36
        if system and not side then nw=73 end
        local link=roundedButton(system and root or nav,system or "Tab"..i,"",O(nw,tabH),O(0,0),tint,dim)
        if system then
            local first=system=="Tools"
            link.Position=side and O(pad,h-pad-footerH-(first and 85 or 42)) or O(w-pad-nw-(first and 79 or 0),compact and h-pad-40 or head)
            edge(link,accent,0.65)
        end
        link.LayoutOrder,link.BackgroundTransparency=i,1
        local label=word(link,"TabTitle",name,U(1,-labelOffset-6,1,0),O(labelOffset,0),13,dim,true)
        local indicator=box(link,"Indicator",side and O(3,18) or U(1,-24,0,3),
            side and O(0,9) or O(12,compact and 0 or tabH-3),accent,2)
        indicator.BackgroundTransparency=1
        local icon
        if showIcon and not image(link,t.Icon,O(18,18),O(11,(tabH-18)/2)) then
            local fallback=({"home","settings","chart","layers"})[i] or "layers"
            icon=glyph(link,"Symbol",paths[t.Icon] and t.Icon or fallback,O(11,(tabH-18)/2),dim)
        end
        local page=scroll(content,system and (system.."Page") or "Page"..i,false,U(1,0,1,0),O(0,0),touch and 6 or 5)
        new("UIPadding",page,{
            Name="StrokeInset",PaddingLeft=UDim.new(0,inset),
            PaddingTop=UDim.new(0,inset),PaddingBottom=UDim.new(0,inset),
        })
        page.Visible=false
        local tab={Index=i,Nav=link,Page=page,Title=name,Label=label,Indicator=indicator,Icon=icon}
        link.MouseEnter:Connect(function()
            if win.Active~=tab then animate(link,{BackgroundTransparency=0.48}) end
        end)
        link.MouseLeave:Connect(function()
            if win.Active~=tab then animate(link,{BackgroundTransparency=1}) end
        end)
        table.insert(self.Tabs,i,tab)
        if self.Credits then self.Tools.Index=#self.Tabs-1 self.Credits.Index=#self.Tabs end
        function tab:Select() return win:SelectTab(self) end
        link.Activated:Connect(function() tab:Select() end)
        if i==1 then tab:Select() end
        attach(tab,page,rowWidth,function() return not win.Destroyed end)
        return tab
    end
    attach=function(tab,page,rowWidth,allowed)
        local pageW=rowWidth+9
        local layouts={}
        local function reflow(fn) layouts[#layouts+1]=fn end
        function tab:Reflow(width)
            if rowWidth==width then return end
            rowWidth=width pageW=width+9
            for _,f in ipairs(layouts) do f(width) end
        end
        local order=0
        local function nextOrder()
            order=order+1
            return order
        end
        local function row(c,right,extra)
            local width=rowWidth
            local inner=width-24-(right or 0)
            local desc=c.Desc or c.Description
            local hasDesc=type(desc)=="string" and #desc>0
            local dh=hasDesc and math.ceil(Text:GetTextSize(desc,12,plain,V(inner-3,10000)).Y)+6 or 0
            local top=touch and 12 or (compact and 6 or 8)
            local rh=2*top+20+dh
            local frame=box(page,"Row",O(width,rh+(extra or 0)),O(0,0),card,spec.radius-3)
            translucent(frame)
            frame.LayoutOrder=nextOrder()
            local rim=edge(frame,white,0.925)
            local titleObj=word(frame,"Title",c.Title or "",O(inner,20),O(12,top),13,white,true)
            local d
            if hasDesc then
                d=word(frame,"Desc",desc,O(inner,dh),O(12,top+21),12,dim)
                d.TextWrapped=true
                d.TextYAlignment=Enum.TextYAlignment.Top
            end
            reflow(function(span)
                if not frame.Parent then return end
                local innerW=math.max(32,span-24-(right or 0))
                titleObj.Size=O(innerW,20)
                local newH=frame.Size.Y.Offset
                if d then
                    local lines=math.ceil(Text:GetTextSize(desc,12,plain,V(innerW-3,10000)).Y)+6
                    d.Size=O(innerW,lines)
                    newH=newH+lines-dh
                    dh=lines
                end
                frame.Size=O(span,newH)
            end)
            local ctrl={Frame=frame,Locked=false,Off=c.Callback}
            if tab.Children then table.insert(tab.Children,ctrl) end
            function ctrl:SetTitle(value) titleObj.Text=value end
            function ctrl:Lock() self.Locked=true titleObj.TextColor3=dim end
            function ctrl:Unlock() self.Locked=false titleObj.TextColor3=white end
            function ctrl:Get() return self.Value end
            function ctrl:SetVisible(value) frame.Visible=value==true end
            function ctrl:Destroy() frame:Destroy() end
            function ctrl:emit(v,silent)
                if silent~=false and not allowed() then
                    if self.draw and self.Value~=nil then self.draw(self.Value) end
                    return
                end
                local changed=self.Value~=v
                self.Value=v
                if self.draw then self.draw(v) end
                if changed and silent~=false then invoke(c.Callback,v) end
            end
            if c.Locked then ctrl:Lock() end
            frame.MouseEnter:Connect(function()
                if ctrl.Locked then return end
                animate(frame,{BackgroundColor3=card:Lerp(accent,0.055)})
                animate(rim,{Color=accent,Transparency=0.52})
            end)
            frame.MouseLeave:Connect(function()
                animate(frame,{BackgroundColor3=card})
                animate(rim,{Color=white,Transparency=0.925})
            end)
            return ctrl,rh
        end
        local function hit(ctrl,fn)
            local b=word(ctrl.Frame,"Hitbox","",U(1,0,1,0),O(0,0),12,white,false,true)
            b.ZIndex=4
            b.Activated:Connect(function() if not ctrl.Locked and allowed() then fn() end end)
        end
        function tab:Section(c)
            local titleText=type(c)=="string" and c or c.Title
            local titleRow=word(page,"Section",titleText,U(1,-8,0,26),O(0,0),13,accent,true)
            titleRow.Size=U(1,-8,0,21)
            titleRow.LayoutOrder=nextOrder()
            local start=Text:GetTextSize(titleText,13,bold,V(10000,30)).X+12
            if start<pageW-32 then
                local line=box(titleRow,"Rule",U(1,-start,0,1),O(start,13),accent)
                line.BackgroundTransparency=0.8
            end
            return self
        end
        function tab:Paragraph(c)
            local ctrl=row(c)
            return ctrl
        end
        function tab:Button(c)
            local ctrl=row(c,38)
            local tile=box(ctrl.Frame,"Action",O(24,24),U(1,-37,0.5,-12),tint,8)
            if not image(tile,c.Icon,O(18,18),O(3,3)) then
                glyph(tile,"Symbol",paths[c.Icon] and c.Icon or "arrow",O(3,3),accent)
            end
            ctrl.Frame.MouseEnter:Connect(function()
                if not ctrl.Locked then animate(tile,{Position=U(1,-35,0.5,-12)}) end
            end)
            ctrl.Frame.MouseLeave:Connect(function() animate(tile,{Position=U(1,-37,0.5,-12)}) end)
            hit(ctrl,function() invoke(c.Callback) end)
            return ctrl
        end
        function tab:Toggle(c)
            local ctrl=row(c,c.Right or 49)
            ctrl.Kind="Toggle"
            local trackBox=box(ctrl.Frame,"Switch",O(36,20),U(1,-48,0.5,-10),light,10)
            edge(trackBox,white,0.85)
            local knob=box(trackBox,"Thumb",O(14,14),O(3,3),white,7)
            ctrl.draw=function(v)
                animate(trackBox,{BackgroundColor3=v and accent or light})
                animate(knob,{Position=O(v and 19 or 3,3),BackgroundColor3=v and ink or white})
            end
            function ctrl:Set(v,fire) self:emit(v==true,fire) end
            local initial=c.Value
            if initial==nil then initial=c.Default end
            if tab.Children then initial=false end
            ctrl:Set(initial,false)
            hit(ctrl,function() ctrl:Set(not ctrl.Value) end)
            return ctrl
        end
        function tab:Slider(c)
            local range=type(c.Value)=="table" and c.Value or c
            local lo,hi=range.Min or 0,range.Max or 100
            local step=c.Step or range.Step or 1
            assert(hi>lo and step>0,"Slider requires Max > Min and Step > 0")
            local ctrl,rh=row(c,70,23)
            local value=word(ctrl.Frame,"Value","",O(70,20),U(1,-82,0,touch and 12 or (compact and 6 or 8)),13,accent,true)
            value.TextXAlignment=Enum.TextXAlignment.Center
            value.BackgroundTransparency,value.BackgroundColor3=0,tint
            new("UICorner",value,{CornerRadius=UDim.new(0,7)})
            local zone=word(ctrl.Frame,"Drag","",U(1,-36,0,30),U(0,18,1,-30),12,white,false,true)
            local rail=box(zone,"Track",U(1,0,0,6),U(0,0,0.5,-3),light,3)
            local fill=box(rail,"Fill",U(0,0,1,0),O(0,0),accent,3)
            shade(fill,secondary,accent)
            local handle=box(fill,"Handle",O(14,14),U(1,-7,0.5,-7),white,7)
            edge(handle,accent,0.18)
            box(handle,"Core",O(6,6),O(4,4),accent,3)
            ctrl.draw=function(v)
                value.Text=string.format("%.7g",v)..(c.Suffix or "")
                fill.Size=U((v-lo)/(hi-lo),0,1,0)
            end
            function ctrl:Set(v,fire)
                v=math.clamp(tonumber(v) or lo,lo,hi)
                local snapped=lo+math.floor((v-lo)/step+0.5)*step
                self:emit(v==hi and hi or math.clamp(snapped,lo,hi),fire)
            end
            ctrl:Set(range.Default or c.Default or tonumber(c.Value) or lo,false)
            zone.InputBegan:Connect(function(io)
                if ctrl.Locked or not allowed() then return end
                begin(io,function(p)
                    if ctrl.Locked or not ctrl.Frame.Parent or zone.AbsoluteSize.X<=0 then return end
                    ctrl:Set(lo+(hi-lo)*(p.X-zone.AbsolutePosition.X)/zone.AbsoluteSize.X)
                end)
            end)
            return ctrl
        end
        local function field(ctrl,initial,placeholder)
            local input=new("TextBox",ctrl.Frame,{
                Name="Input",Text=initial,PlaceholderText=placeholder or "",ClearTextOnFocus=false,
                TextColor3=white,PlaceholderColor3=dim,Font=plain,TextSize=13,
                Size=U(1,-24,0,32),Position=U(0,12,1,-42),BackgroundColor3=base,
            },8)
            local border=edge(input,dim,0.84)
            input.Focused:Connect(function()
                if ctrl.Locked or not allowed() then input:ReleaseFocus() return end
                animate(border,{Color=accent,Transparency=0.22})
            end)
            input.FocusLost:Connect(function() animate(border,{Color=dim,Transparency=0.84}) end)
            input:GetPropertyChangedSignal("Text"):Connect(function()
                if ctrl.Locked or not allowed() then input:ReleaseFocus() end
            end)
            return input
        end
        function tab:Input(c)
            local ctrl=row(c,0,44)
            local input=field(ctrl,"",c.Placeholder or c.Title)
            if not c.ShowTitle and not c.Desc and not c.Description then
                ctrl.Frame:FindFirstChild("Title").Visible=false
                ctrl.Frame.Size=O(rowWidth,touch and 50 or 44)
            end
            if not c.ShowTitle and not c.Desc and not c.Description then
                input.Position=U(0,12,0.5,-16)
            end
            ctrl.draw=function(v) input.Text=v end
            function ctrl:Set(v,fire) self:emit(tostring(v or ""),fire) end
            ctrl:Set(c.Value or c.Default,false)
            input.FocusLost:Connect(function()
                if ctrl.Locked then input.Text=ctrl.Value else ctrl:Set(input.Text) end
            end)
            return ctrl
        end
        function tab:Dropdown(c)
            local values=c.Values or c.Options or {}
            assert(#values>0,"Dropdown requires at least one choice")
            local ctrl,rh=row(c,0,44)
            local selector=roundedButton(ctrl.Frame,"Choice","",U(1,-24,0,32),O(12,rh+2),base,accent)
            local border=edge(selector,dim,0.84)
            local caption=word(selector,"Selected","",U(1,-52,1,0),O(12,0),13,accent,true)
            local chevron=glyph(selector,"Chevron","down",U(1,-29,0.5,-9),accent)
            local height=math.min(4,#values)*36
            local list=scroll(ctrl.Frame,"Choices",false,U(1,-24,0,0),O(12,rh+40),4)
            list.Visible=false
            local choices,opened={},false
            local function expand(on)
                opened=on
                list.Visible=on
                if on then list.Size=U(1,-24,0,0) end
                animate(chevron,{Rotation=on and 180 or 0})
                animate(border,{Color=on and accent or dim,Transparency=on and 0.25 or 0.84})
                animate(list,{Size=U(1,-24,0,on and height or 0)})
                animate(ctrl.Frame,{Size=O(rowWidth,rh+44+(on and height or 0))})
            end
            ctrl.draw=function(v)
                caption.Text=tostring(v)
                for k,entry in ipairs(choices) do
                    local selected=values[k]==v
                    entry.tick.Visible=selected
                    entry.label.TextColor3=selected and accent or white
                    animate(entry.button,{BackgroundColor3=selected and tint or light})
                end
            end
            function ctrl:Set(v,fire)
                for _,item in ipairs(values) do
                    if item==v then
                        if opened then expand(false) end
                        self:emit(v,fire)
                        return true
                    end
                end
                return false
            end
            selector.Activated:Connect(function() if not ctrl.Locked and allowed() then expand(not opened) end end)
            for k,v in ipairs(values) do
                local opt=roundedButton(list,"Option"..k,"",U(1,-6,0,32),O(0,0),light,white)
                opt.LayoutOrder=k
                choices[k]={button=opt,
                    label=word(opt,"Label",tostring(v),U(1,-48,1,0),O(12,0),13,white,true),
                    tick=glyph(opt,"Check","check",U(1,-28,0.5,-9),accent)}
                opt.Activated:Connect(function() if not ctrl.Locked then ctrl:Set(v) end end)
                opt.MouseEnter:Connect(function()
                    if not ctrl.Locked then animate(opt,{BackgroundColor3=card:Lerp(accent,0.23)}) end
                end)
                opt.MouseLeave:Connect(function()
                    animate(opt,{BackgroundColor3=ctrl.Value==v and tint or light})
                end)
            end
            if not ctrl:Set(c.Value or c.Default,false) then ctrl:Set(values[1],false) end
            return ctrl
        end
        function tab:Colorpicker(c)
            local ctrl,rh=row(c,40,44)
            local preview=box(ctrl.Frame,"Color",O(27,24),U(1,-40,0,math.floor(rh/2)-12),accent,7)
            local input=field(ctrl,"","#RRGGBB")
            input.Size=O(92,32)
            local palette={"#FF737C","#FFD76D","#66E1B9","#77CAFF","#BBA5FF","#F1F5FC"}
            local swatches={}
            for k,code in ipairs(palette) do
                local color=C(code)
                local b=roundedButton(ctrl.Frame,"Swatch"..k,"",O(23,28),O(111+(k-1)*28,rh+4),color,white)
                swatches[k]=glyph(b,"Check","check",U(0.5,-9,0.5,-9),ink)
                b.Activated:Connect(function() if not ctrl.Locked then ctrl:Set(color) end end)
            end
            ctrl.draw=function(v)
                preview.BackgroundColor3=v
                input.Text="#"..v:ToHex()
                for k,tick in ipairs(swatches) do tick.Visible=input.Text:upper()==palette[k] end
            end
            function ctrl:Set(v,fire)
                if type(v)=="string" and v:match("^#?%x%x%x%x%x%x$") then v=C(v) end
                if typeof(v)~="Color3" then return false end
                self:emit(v,fire)
                return true
            end
            if not ctrl:Set(c.Default or c.Value or accent,false) then ctrl:Set(accent,false) end
            input.FocusLost:Connect(function()
                if ctrl.Locked or not ctrl:Set(input.Text) then ctrl.draw(ctrl.Value) end
            end)
            return ctrl
        end
        tab.ColorPicker=tab.Colorpicker
        --[[GROUPS]]
    end
    --[[PANELS]]
    win.Tools=win:Tab({Title="Tools",Icon="settings"},"Tools")
    win.Credits=win:Tab({Title="Credits",Icon="sparkle"},"Credits")
    mountTools(win,win.Tools,ctx,cfg,track)
    UI.LastWindow=win
    play("Open")
    return win
end

function UI:Notify(message)
    if self.LastWindow then self.LastWindow:Notify(message) end
end
return UI
