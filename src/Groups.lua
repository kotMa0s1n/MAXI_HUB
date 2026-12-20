        -- Plain text actions can be edited in place. Each cell has its own style.
        function tab:ButtonRow(items)
            assert(#items>=1 and #items<=2,"Use one or two buttons per row")
            local height=touch and 44 or 35
            for _,item in ipairs(items) do height=math.max(height,item.Height or 0) end
            local line=box(page,"ButtonRow",O(rowWidth,height),O(0,0))
            line.LayoutOrder=nextOrder()
            local result={Frame=line}
            local gap=6
            reflow(function(span) line.Size=O(span,height) end)
            for i,item in ipairs(items) do
                local x=math.floor((rowWidth+gap)*(i-1)/#items)
                local width=math.floor((rowWidth+gap)*i/#items)-x-gap
                local b=roundedButton(line,"Cell"..i,item.Text or item.Title or "",O(width,height),O(x,0),card,white)
                reflow(function(span)
                    local left=math.floor((span+gap)*(i-1)/#items)
                    b.Position=O(left,0)
                    b.Size=O(math.floor((span+gap)*i/#items)-left-gap,height)
                end)
                local border=edge(b,accent,0.65)
                local cell={Frame=b}
                function cell:SetText(text) b.Text=tostring(text) end
                cell.SetTitle=cell.SetText
                function cell:SetStyle(style)
                    if style.Background then b.BackgroundColor3=style.Background end
                    if style.Color then b.TextColor3=style.Color end
                    if style.Size then b.TextSize=math.clamp(style.Size,10,26) end
                    if style.Border then border.Color=style.Border end
                    if style.Font then b.Font=style.Font end
                    if style.Align then b.TextXAlignment=style.Align end
                    if style.Radius then b:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(0,style.Radius) end
                    if style.Transparency then b.BackgroundTransparency=math.clamp(style.Transparency,0,1) end
                end
                cell:SetStyle(item)
                b.Activated:Connect(function()
                    if not allowed() then return end
                    if item.Panel then item.Panel:ToggleWindow() end
                    invoke(item.Callback,cell)
                end)
                b.MouseEnter:Connect(function() animate(border,{Transparency=0.1}) end)
                b.MouseLeave:Connect(function() animate(border,{Transparency=0.65}) end)
                result[i]=cell
            end
            return result
        end
        function tab:TextButton(item)
            return self:ButtonRow({item})[1]
        end

        -- Read-only values with no hitboxes or input handlers.
        function tab:StatRow(items)
            assert(#items>=1 and #items<=2,"Use one or two values per row")
            local height=touch and 62 or 56
            local line=box(page,"StatRow",O(rowWidth,height),O(0,0))
            line.LayoutOrder=nextOrder()
            reflow(function(span) line.Size=O(span,height) end)
            local cells={Frame=line}
            for i,item in ipairs(items) do
                local gap=#items==2 and 3 or 0
                local part=box(line,"Stat"..i,U(1/#items,-gap,1,0),U((i-1)/#items,i==2 and gap or 0,0,0),item.Background or card,9)
                translucent(part)
                edge(part,white,0.91)
                local name=word(part,"Label",item.Title or "",U(1,-22,0,15),O(11,6),11,dim,true)
                local value=word(part,"Value",tostring(item.Value or ""),U(1,-22,0,25),O(11,22),item.Size or 18,item.Color or accent,true)
                local cell={Frame=part}
                function cell:Set(v) value.Text=tostring(v) end
                cell.SetText=cell.Set
                function cell:Get() return value.Text end
                function cell:SetTitle(v) name.Text=tostring(v) end
                function cell:SetColor(v) value.TextColor3=v end
                cells[i]=cell
            end
            return cells
        end
        function tab:Stat(item) return self:StatRow({item})[1] end

        -- Master and disclosure are separate. Opening settings never starts a tool.
        function tab:Group(c)
            local group={Enabled=false,Expanded=false}
            local master=self:Toggle({Title=c.Title,Desc=c.Desc,Right=c.Key and 169 or 104,
                Callback=function(on) group:SetEnabled(on) end})
            group.Master=master
            local header=master.Frame
            local faceButton=header:FindFirstChild("Hitbox")
            faceButton.Size=O(59,header.Size.Y.Offset)
            faceButton.Position=U(1,-59,0,0)
            local arrow=word(header,"Expand","",U(1,c.Key and -128 or -60,1,0),O(0,0),12,white,false,true)
            arrow.ZIndex=4
            local icon=glyph(arrow,"Chevron","down",U(1,-32,0.5,-9),accent)
            if c.Key then
                local k=roundedButton(header,"OpenPanel",c.Key,O(63,touch and 36 or 28),U(1,-125,0.5,touch and -18 or -14),base,accent)
                k.ZIndex=5
                k.Activated:Connect(function()
                    if group.Enabled and allowed() then invoke(c.OnOpen,group)
                    elseif not win.Destroyed then win:Notify({Title=c.Title,Content="Enable the master switch first."}) end
                end)
                k.TextColor3=dim group.KeyButton=k
            end
            local body=box(page,"GroupBody",O(rowWidth,0),O(0,0))
            body.LayoutOrder=nextOrder()
            body.ClipsDescendants=true
            body.Visible=false
            local inner=box(body,"Items",O(rowWidth-16,0),O(13,2))
            inner.Interactable=false
            local list=new("UIListLayout",inner,{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
            local strip=box(body,"Accent",U(0,2,1,-6),O(2,3),accent,1)
            strip.BackgroundTransparency=0.5
            local token=0
            local function measure()
                local sum=0
                for _,obj in ipairs(inner:GetChildren()) do
                    if obj:IsA("GuiObject") and obj.Visible~=false then
                        sum=sum+obj.Size.Y.Offset+6
                    end
                end
                sum=math.max(0,sum-2)
                inner.Size=O(rowWidth-16,sum)
                if group.Expanded then animate(body,{Size=O(rowWidth,sum)}) end
            end
            list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(measure)
            function group:Expand(on)
                token=token+1
                local id=token
                self.Expanded=on==true
                animate(icon,{Rotation=self.Expanded and 180 or 0})
                if self.Expanded then body.Visible=true measure()
                else
                    animate(body,{Size=O(rowWidth,0)})
                    local function hide() if id==token and body.Parent then body.Visible=false end end
                    if cfg.Animations==false then hide() else task.delay(0.17,hide) end
                end
            end
            function group:SetEnabled(on)
                on=on==true
                if on and not allowed() then master:Set(false,false) return false end
                local changed=self.Enabled~=on
                self.Enabled=on
                if not win.Destroyed then
                    master:Set(on,false)
                    inner.Interactable=on
                end
                if not win.Destroyed and self.KeyButton then self.KeyButton.TextColor3=on and accent or dim end
                if changed then
                    if not on then
                        for _,ctrl in ipairs(self.Children) do
                            if ctrl.Kind=="Toggle" and ctrl:Get() then
                                if not win.Destroyed then ctrl:Set(false,false) end
                                invoke(ctrl.Off,false)
                            end
                        end
                    end
                    invoke(c.Callback,on,self)
                end
                return self.Enabled
            end
            win:OnDestroy(function()
                if group.Enabled then group:SetEnabled(false) end
            end)
            function group:Run(fn,...)
                if not self.Enabled or not allowed() then return false end
                invoke(fn,...)
                return true
            end
            arrow.Activated:Connect(function() group:Expand(not group.Expanded) end)
            group.Page=inner group.Body=body group.Children={}
            attach(group,inner,rowWidth-16,function() return allowed() and group.Enabled end)
            reflow(function(span)
                body.Size=O(span,body.Size.Y.Offset)
                group:Reflow(span-16)
                measure()
            end)
            if c.Expanded then group:Expand(true) end
            return group
        end
