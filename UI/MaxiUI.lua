-- MaxiUI 1.0 | Client UI module. No downloads, catalog, or game logic.
-- Return value: UI. Call UI:CreateWindow(), then window:Tab() and tab:Button().
local DEFAULT = "Sidebar"

local UI = {Version = "1.0.0"}
local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local Tween = game:GetService("TweenService")
local Text = game:GetService("TextService")
local U, O, V, C = UDim2.new, UDim2.fromOffset, Vector2.new, Color3.fromHex
local layouts = {
    Sidebar = {w=630, h=440, accent="#66E1B9", base="#101518", card="#1D252B", radius=14},
    Top = {w=590, h=430, accent="#BBA5FF", base="#15131F", card="#252336", radius=16},
    Compact = {w=438, h=345, accent="#77CAFF", base="#0E1620", card="#192739", radius=9},
}
local white, dim, ink = C("#F1F5FC"), C("#A5B1C2"), C("#0D1520")
local bold, plain = Enum.Font.GothamBold, Enum.Font.Gotham
local function new(kind, parent, props, radius)
    local obj = Instance.new(kind)
    if obj:IsA("GuiObject") then
        obj.BorderSizePixel = 0
        obj.BackgroundTransparency = props.BackgroundColor3 and 0 or 1
        if obj:IsA("GuiButton") then obj.AutoButtonColor = false end
    end
    for k,v in pairs(props) do obj[k] = v end
    if radius then new("UICorner", obj, {CornerRadius=UDim.new(0,radius)}) end
    obj.Parent = parent
    return obj
end
local function box(parent, name, size, pos, fill, r)
    return new("Frame",parent,{Name=name, Size=size, Position=pos, BackgroundColor3=fill},r)
end
local function word(parent, name, title, size, pos, fontSize, color, heavy, action)
    return new(action and "TextButton" or "TextLabel",parent,{
        Name=name, Size=size, Position=pos, Text=title, TextSize=fontSize,
        TextColor3=color, Font=heavy and bold or plain, TextTruncate=Enum.TextTruncate.AtEnd,
        TextXAlignment=action and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
    })
end
local function roundedButton(parent, name, title, size, pos, fill, color)
    local b = word(parent,name,title,size,pos,13,color,true,true)
    b.BackgroundTransparency,b.BackgroundColor3 = 0,fill
    new("UICorner",b,{CornerRadius=UDim.new(0,9)})
    return b
end
local function invoke(fn,...)
    if type(fn) ~= "function" then return end
    local ok,err = pcall(fn,...)
    if not ok then warn("[MaxiUI] "..tostring(err)) end
end
local function pointer(io)
    return io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch
end
local function scroll(parent,name,horizontal,size,pos,gap)
    local s = new("ScrollingFrame",parent,{
        Name=name, Size=size, Position=pos, CanvasSize=O(0,0), ScrollBarThickness=3,
        ScrollBarImageColor3=dim, ScrollBarImageTransparency=0.55,
        ScrollingDirection=horizontal and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y,
        AutomaticCanvasSize=horizontal and Enum.AutomaticSize.X or Enum.AutomaticSize.Y,
    })
    new("UIListLayout",s,{Padding=UDim.new(0,gap), SortOrder=Enum.SortOrder.LayoutOrder,
        FillDirection=horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical})
    return s
end

function UI:CreateWindow(options)
    local cfg = options or {}
    local layout = cfg.Layout or DEFAULT
    local spec = assert(layouts[layout],"Use Sidebar, Top or Compact")
    local compact = layout=="Compact"
    local title = cfg.Title or "MaxiUI"
    local accent = cfg.Accent or C(spec.accent)
    local base,card = C(spec.base),C(spec.card)
    local light = card:Lerp(white,0.07)
    local player = Players.LocalPlayer
    local parent = cfg.Parent or assert(player,"MaxiUI needs a client"):WaitForChild("PlayerGui")
    local id = "MaxiUI_"..(cfg.Id or cfg.guiName or title)
    local old = parent:FindFirstChild(id)
    if old and old:IsA("ScreenGui") then old:Destroy() end
    local gui = new("ScreenGui",parent,{Name=id,ResetOnSpawn=false,DisplayOrder=cfg.DisplayOrder or 40,
        ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
    local bounds = box(gui,"Bounds",U(1,0,1,0),O(0,0))
    local small = bounds.AbsoluteSize.X>0 and bounds.AbsoluteSize.X<505
    local side = layout=="Sidebar" and not small
    local sz = cfg.Size
    local function pixels(axis,length,default)
        if not axis then return default end
        return math.floor(axis.Scale*length+axis.Offset+0.5)
    end
    local w = math.max(side and 470 or 340,pixels(sz and sz.X,bounds.AbsoluteSize.X,small and 365 or spec.w))
    local h = math.max(260,pixels(sz and sz.Y,bounds.AbsoluteSize.Y,spec.h))
    local pad,head = compact and 10 or 14,compact and 46 or 56
    local sidebar = side and math.clamp(cfg.SideBarWidth or 146,112,w-316) or 0
    local pageW = w-sidebar-2*pad
    local pageH = h-head-pad-(side and 0 or 48)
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
        cleanup()
        gui:Destroy()
    end
    local root = box(bounds,"Window",O(w,h),O(0,0),base,spec.radius+4)
    root.Active=true
    local scale = new("UIScale",root,{Scale=1})
    new("UIStroke",root,{Color=accent,Thickness=1,Transparency=0.78})
    local px,py
    local function place(x,y)
        local view = bounds.AbsoluteSize
        local dx,dy = math.max(0,view.X-w*scale.Scale),math.max(0,view.Y-h*scale.Scale)
        px,py=math.clamp(x or dx/2,0,dx),math.clamp(y or dy/2,0,dy)
        root.Position=O(px,py)
    end
    local function fit()
        local v=bounds.AbsoluteSize
        if v.X<=0 or v.Y<=0 then return end
        scale.Scale=math.max(0.05,math.min(1,(v.X-12)/w,(v.Y-12)/h))
        place()
    end
    fit()
    bounds:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
    local function begin(io,move)
        if pointer(io) and not win.Closed then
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
    local bar = box(root,"Header",O(w-96,head),O(0,0))
    bar.Active=true
    bar.InputBegan:Connect(function(io)
        local x,y=px or 0,py or 0
        local start=io.Position
        begin(io,function(p) place(x+p.X-start.X,y+p.Y-start.Y) end)
    end)
    local badge=box(bar,"Mark",O(30,30),U(0,pad,0.5,-15),accent,10)
    local mark=word(badge,"Initial",cfg.Mark or title:match("%w") or "M",U(1,0,1,0),O(0,0),16,ink,true)
    mark.TextXAlignment=Enum.TextXAlignment.Center
    local function image(parentObj,uri,size,position)
        if type(uri)=="number" then uri="rbxassetid://"..tostring(uri) end
        if type(uri)~="string" or not uri:match("^rbx[%w]+://") then return false end
        new("ImageLabel",parentObj,{Name="Icon",Image=uri,Size=size,Position=position,ScaleType=Enum.ScaleType.Crop},8)
        return true
    end
    if image(badge,cfg.Icon,O(30,30),O(0,0)) then mark.Visible=false end
    local subtitle=cfg.Author and cfg.Author~=""
    local caption=word(bar,"Title",title,U(1,-pad-46,0,21),U(0,pad+40,0.5,subtitle and -18 or -10),16,white,true)
    if subtitle then word(bar,"Author",cfg.Author,U(1,-pad-46,0,15),U(0,pad+40,0.5,2),11,dim) end
    function win:SetTitle(str) caption.Text=str end
    local minimize=roundedButton(root,"Hide","–",O(34,30),U(1,-86,0,math.floor((head-30)/2)),card,white)
    local close=roundedButton(root,"Close","×",O(34,30),U(1,-46,0,math.floor((head-30)/2)),card,white)
    minimize.TextSize,close.TextSize=20,19
    local op=type(cfg.OpenButton)=="table" and cfg.OpenButton or {}
    local reopen=roundedButton(bounds,"Restore",op.Title or title,O(128,38),U(0,12,0.5,-19),accent,ink)
    reopen.Visible=false
    function win:Open()
        if self.Destroyed then return end
        self.Closed,root.Visible,reopen.Visible=false,true,false
    end
    function win:Close()
        if self.Destroyed then return end
        self.Closed,root.Visible,drag=true,false,nil
        reopen.Visible=op.Enabled~=false and (not op.OnlyMobile or Input.TouchEnabled)
    end
    function win:Toggle() if self.Closed then self:Open() else self:Close() end end
    minimize.Activated:Connect(function() win:Close() end)
    reopen.Activated:Connect(function() win:Open() end)
    close.Activated:Connect(function() win:Destroy() end)
    track(Input.InputBegan,function(io,processed)
        if not processed and not Input:GetFocusedTextBox() and io.KeyCode==(cfg.ToggleKey or Enum.KeyCode.RightShift) then
            win:Toggle()
        end
    end)

    local nav=scroll(root,"Tabs",not side,side and O(sidebar-pad, pageH) or O(w-pad*2,42),
        O(pad,compact and h-pad-40 or head),6)
    local content=box(root,"Pages",O(pageW,pageH),O(pad+sidebar,head+((side or compact) and 0 or 48)))
    content.ClipsDescendants=true
    function win:SelectTab(index)
        local target=type(index)=="number" and self.Tabs[index] or index
        if type(target)~="table" or self.Tabs[target.Index]~=target then return false end
        for _,tab in ipairs(self.Tabs) do
            local selected=tab==target
            tab.Page.Visible=selected
            animate(tab.Nav,{BackgroundTransparency=selected and 0 or 1,TextColor3=selected and accent or dim})
        end
        self.Active=target
        target.Page.Position=O(0,7)
        animate(target.Page,{Position=O(0,0)})
        return true
    end
    function win:Notify(config)
        if self.Destroyed then return end
        local t=type(config)=="string" and {Content=config} or config
        local prior=bounds:FindFirstChild("Notice")
        if prior then prior:Destroy() end
        local toast=box(bounds,"Notice",O(math.max(160,math.min(318,bounds.AbsoluteSize.X-24)),76),U(1,-14,1,0),card,12)
        toast.AnchorPoint,toast.ZIndex=V(1,1),10
        word(toast,"Title",t.Title or title,U(1,-28,0,20),O(14,9),14,accent,true)
        local msg=word(toast,"Content",t.Content or t.Desc or "",U(1,-28,0,36),O(14,30),12,white)
        msg.TextWrapped=true
        animate(toast,{Position=U(1,-14,1,-14)})
        task.delay(t.Duration or 3,function() if toast.Parent then toast:Destroy() end end)
    end

    function win:Tab(t)
        if type(t)=="string" then t={Title=t} end
        local i=#self.Tabs+1
        local name=t.Title or ("Tab "..i)
        local nw=side and sidebar-pad-5 or math.clamp(Text:GetTextSize(name,13,bold,V(1000,30)).X+46,78,185)
        local link=roundedButton(nav,"Tab"..i,name,O(nw,36),O(0,0),base:Lerp(accent,0.14),dim)
        link.LayoutOrder,link.BackgroundTransparency=i,1
        if side then
            link.TextXAlignment=Enum.TextXAlignment.Left
            new("UIPadding",link,{PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,6)})
            if image(link,t.Icon,O(18,18),U(0,0,0.5,-9)) then link.Text="       "..name end
        end
        local page=scroll(content,"Page"..i,false,U(1,0,1,0),O(0,0),compact and 6 or 9)
        page.Visible=false
        local tab={Index=i,Nav=link,Page=page,Title=name}
        self.Tabs[i]=tab
        function tab:Select() return win:SelectTab(self) end
        link.Activated:Connect(function() tab:Select() end)
        if i==1 then tab:Select() end
        local order=0
        local function nextOrder()
            order=order+1
            return order
        end
        local function row(c,right,extra)
            local width=pageW-6
            local inner=width-24-(right or 0)
            local desc=c.Desc or c.Description
            local hasDesc=type(desc)=="string" and #desc>0
            local dh=hasDesc and math.ceil(Text:GetTextSize(desc,12,plain,V(inner-3,10000)).Y)+6 or 0
            local top=compact and 10 or 14
            local rh=2*top+20+dh
            local frame=box(page,"Row",O(width,rh+(extra or 0)),O(0,0),card,spec.radius-3)
            frame.LayoutOrder=nextOrder()
            local titleObj=word(frame,"Title",c.Title or "",O(inner,20),O(12,top),14,white,true)
            if hasDesc then
                local d=word(frame,"Desc",desc,O(inner,dh),O(12,top+21),12,dim)
                d.TextWrapped=true
                d.TextYAlignment=Enum.TextYAlignment.Top
            end
            local ctrl={Frame=frame,Locked=false}
            function ctrl:SetTitle(value) titleObj.Text=value end
            function ctrl:Lock() self.Locked=true titleObj.TextColor3=dim end
            function ctrl:Unlock() self.Locked=false titleObj.TextColor3=white end
            function ctrl:Get() return self.Value end
            function ctrl:SetVisible(value) frame.Visible=value==true end
            function ctrl:Destroy() frame:Destroy() end
            function ctrl:emit(v,silent)
                local changed=self.Value~=v
                self.Value=v
                if self.draw then self.draw(v) end
                if changed and silent~=false then invoke(c.Callback,v) end
            end
            if c.Locked then ctrl:Lock() end
            frame.MouseEnter:Connect(function()
                if not ctrl.Locked then animate(frame,{BackgroundColor3=card:Lerp(accent,0.055)}) end
            end)
            frame.MouseLeave:Connect(function() animate(frame,{BackgroundColor3=card}) end)
            return ctrl,rh
        end
        local function hit(ctrl,fn)
            local b=word(ctrl.Frame,"Hitbox","",U(1,0,1,0),O(0,0),12,white,false,true)
            b.ZIndex=4
            b.Activated:Connect(function() if not ctrl.Locked then fn() end end)
        end
        function tab:Section(c)
            local titleText=type(c)=="string" and c or c.Title
            local titleRow=word(page,"Section",titleText,U(1,-8,0,26),O(0,0),13,accent,true)
            titleRow.LayoutOrder=nextOrder()
            return self
        end
        function tab:Paragraph(c)
            local ctrl=row(c)
            return ctrl
        end
        function tab:Button(c)
            local ctrl=row(c,38)
            local arrow=word(ctrl.Frame,"Action","→",O(24,28),U(1,-36,0.5,-14),19,accent,true)
            arrow.TextXAlignment=Enum.TextXAlignment.Center
            hit(ctrl,function() invoke(c.Callback) end)
            return ctrl
        end
        function tab:Toggle(c)
            local ctrl=row(c,55)
            local trackBox=box(ctrl.Frame,"Switch",O(42,24),U(1,-55,0.5,-12),light,12)
            local knob=box(trackBox,"Thumb",O(18,18),O(3,3),white,9)
            ctrl.draw=function(v)
                animate(trackBox,{BackgroundColor3=v and accent or light})
                animate(knob,{Position=O(v and 21 or 3,3),BackgroundColor3=v and ink or white})
            end
            function ctrl:Set(v,fire) self:emit(v==true,fire) end
            local initial=c.Value
            if initial==nil then initial=c.Default end
            ctrl:Set(initial,false)
            hit(ctrl,function() ctrl:Set(not ctrl.Value) end)
            return ctrl
        end
        function tab:Slider(c)
            local range=type(c.Value)=="table" and c.Value or c
            local lo,hi=range.Min or 0,range.Max or 100
            local step=c.Step or range.Step or 1
            assert(hi>lo and step>0,"Slider requires Max > Min and Step > 0")
            local ctrl,rh=row(c,70,26)
            local value=word(ctrl.Frame,"Value","",O(70,20),U(1,-82,0,compact and 10 or 14),13,accent,true)
            value.TextXAlignment=Enum.TextXAlignment.Right
            local zone=word(ctrl.Frame,"Drag","",U(1,-36,0,30),O(18,rh-7),12,white,false,true)
            local rail=box(zone,"Track",U(1,0,0,6),U(0,0,0.5,-3),light,3)
            local fill=box(rail,"Fill",U(0,0,1,0),O(0,0),accent,3)
            box(fill,"Handle",O(14,14),U(1,-7,0.5,-7),white,7)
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
                if ctrl.Locked then return end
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
            input:GetPropertyChangedSignal("Text"):Connect(function()
                if ctrl.Locked then input:ReleaseFocus() end
            end)
            return input
        end
        function tab:Input(c)
            local ctrl=row(c,0,44)
            local input=field(ctrl,"",c.Placeholder)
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
            local height=math.min(4,#values)*36
            local list=scroll(ctrl.Frame,"Choices",false,U(1,-24,0,height),O(12,rh+40),4)
            list.Visible=false
            local function expand(on)
                list.Visible=on
                ctrl.Frame.Size=O(pageW-6,rh+44+(on and height or 0))
            end
            ctrl.draw=function(v) selector.Text=tostring(v).."   ▾" end
            function ctrl:Set(v,fire)
                for _,item in ipairs(values) do
                    if item==v then expand(false) self:emit(v,fire) return true end
                end
                return false
            end
            selector.Activated:Connect(function() if not ctrl.Locked then expand(not list.Visible) end end)
            for k,v in ipairs(values) do
                local opt=roundedButton(list,"Option"..k,tostring(v),U(1,-6,0,32),O(0,0),light,white)
                opt.LayoutOrder=k
                opt.Activated:Connect(function() if not ctrl.Locked then ctrl:Set(v) end end)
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
            for k,code in ipairs(palette) do
                local color=C(code)
                local b=roundedButton(ctrl.Frame,"Swatch"..k,"",O(23,28),O(111+(k-1)*28,rh+4),color,white)
                b.Activated:Connect(function() if not ctrl.Locked then ctrl:Set(color) end end)
            end
            ctrl.draw=function(v) preview.BackgroundColor3=v input.Text="#"..v:ToHex() end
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
        return tab
    end
    UI.LastWindow=win
    return win
end

function UI:Notify(message)
    if self.LastWindow then self.LastWindow:Notify(message) end
end
return UI
