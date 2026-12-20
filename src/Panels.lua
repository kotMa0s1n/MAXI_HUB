    local panels={}
    local topZ=12
    function win:Panel(options)
        local opt=options or {}
        local pw=math.clamp(opt.Width or 344,320,620)
        local ph=math.clamp(opt.Height or 330,126,640)
        local panel={Closed=true,Title=opt.Title or "Panel"}
        local frame=box(bounds,"Panel",O(pw,ph),O(0,0),base,15)
        frame.Visible=false frame.Active=true frame.ZIndex=9
        edge(frame,accent,0.45)
        local ps=new("UIScale",frame,{Scale=1})
        local handle=word(frame,"Header",panel.Title,U(1,-68,0,42),O(14,0),15,white,true)
        handle.Active=true
        local closePanel=roundedButton(frame,"Close","",O(38,34),U(1,-46,0,4),card,white)
        glyph(closePanel,"CloseIcon","close",O(10,8),white)
        local area=scroll(frame,"Content",false,U(1,-16,1,-57),O(10,42),5)
        new("UIPadding",area,{PaddingLeft=UDim.new(0,3),PaddingTop=UDim.new(0,3),PaddingBottom=UDim.new(0,4)})
        panel.Frame=frame panel.Page=area
        local x,y
        local wantW,wantH=pw,ph
        local function placePanel(a,b)
            local v=bounds.AbsoluteSize
            if v.X<1 or v.Y<1 then return end
            ps.Scale=math.min(1,math.max(0.1,(v.X-8)/310),math.max(0.1,(v.Y-8)/122))
            pw=math.floor(math.clamp(wantW,310,math.max(310,(v.X-8)/ps.Scale)))
            ph=math.floor(math.clamp(wantH,122,math.max(122,(v.Y-8)/ps.Scale)))
            frame.Size=O(pw,ph)
            if panel.Reflow then panel:Reflow(pw-26) end
            local dx=math.max(0,v.X-pw*ps.Scale)
            local dy=math.max(0,v.Y-ph*ps.Scale)
            x=math.clamp(a or (v.X>=900 and dx-14 or dx/2),0,dx) y=math.clamp(b or dy/2,0,dy)
            frame.Position=O(x,y)
        end
        function panel:SetSize(width,height)
            wantW,wantH=tonumber(width) or pw,tonumber(height) or ph
            placePanel(x,y)
        end
        resizeHandle(frame,function(width,height)
            local view=bounds.AbsoluteSize
            panel:SetSize(math.min(width,(view.X-(x or 0))/ps.Scale),math.min(height,(view.Y-(y or 0))/ps.Scale))
        end)
        function panel:Close()
            self.Closed=true frame.Visible=false
        end
        function panel:Open()
            if win.Destroyed or (opt.Allow and not opt.Allow()) then return false end
            if bounds.AbsoluteSize.X<680 then
                for _,other in ipairs(panels) do if other~=self then other:Close() end end
            end
            topZ=topZ+1 frame.ZIndex=topZ
            self.Closed=false frame.Visible=true placePanel(x,y)
            return true
        end
        function panel:ToggleWindow() if self.Closed then self:Open() else self:Close() end end
        function panel:SetTitle(t) handle.Text=t self.Title=t end
        closePanel.Activated:Connect(function() panel:Close() end)
        bounds:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() placePanel(x,y) end)
        handle.InputBegan:Connect(function(io)
            if not pointer(io) then return end
            topZ=topZ+1 frame.ZIndex=topZ
            local a,b,pos=x,y,io.Position
            drag={input=io,touch=io.UserInputType==Enum.UserInputType.Touch,move=function(v)
                placePanel(a+v.X-pos.X,b+v.Y-pos.Y)
            end}
        end)
        panels[#panels+1]=panel
        attach(panel,area,pw-26,function() return not win.Destroyed and (not opt.Allow or opt.Allow()) end)

        return panel
    end
    ctx.closePanels=function() for _,p in ipairs(panels) do p:Close() end end
