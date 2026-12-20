-- Native 32px mark sampled from MH-1.webp. No asset fetch.
local logoRows={
    {7,6,1,"#07b9a2"},
    {24,6,1,"#05d7ba"},
    {6,7,4,"#04b7a0"},
    {22,7,3,"#04d9bc"},
    {6,8,5,"#03b8a2"},
    {21,8,4,"#04dabc"},
    {6,9,6,"#03b8a3"},
    {20,9,5,"#03d9ba"},
    {6,10,8,"#03baa4"},
    {18,10,7,"#04d6b9"},
    {6,11,9,"#03b9a4"},
    {17,11,8,"#04d3b7"},
    {6,12,19,"#03c3ab"},
    {6,13,19,"#03c1a9"},
    {6,14,19,"#03bca6"},
    {6,15,4,"#03a493"},
    {12,15,7,"#03bca5"},
    {21,15,4,"#04cbb0"},
    {6,16,4,"#04a090"},
    {14,16,4,"#03b8a3"},
    {21,16,4,"#04c8af"},
    {6,17,4,"#049a8c"},
    {15,17,2,"#06b29c"},
    {21,17,4,"#03c3ab"},
    {6,18,4,"#039487"},
    {21,18,4,"#04bea8"},
    {6,19,4,"#038e83"},
    {21,19,4,"#05b9a4"},
    {6,20,4,"#03887f"},
    {21,20,4,"#04b3a0"},
    {6,21,4,"#048379"},
    {14,21,4,"#05998b"},
    {21,21,4,"#05ae9b"},
    {7,22,3,"#027f77"},
    {13,22,6,"#049789"},
    {21,22,4,"#04a897"},
    {7,23,3,"#047c75"},
    {14,23,11,"#039b8d"},
    {9,24,1,"#047871"},
    {15,24,10,"#03998b"},
    {16,25,9,"#039588"},
    {18,26,6,"#039386"},
    {19,27,3,"#048f82"}
}
local function contextFor(player,gui,bounds,accent)
    local ctx={player=player,gui=gui,bounds=bounds,id=gui.Name,accent=accent,dark=ink,
        white=white,tile=C("#253239"),touch=Input.TouchEnabled==true}
    function ctx.panel(name,w,h)
        local p=box(bounds,name,O(w,h),O(0,0),C("#10191E"),12)
        p.BackgroundTransparency=0.06
        p.ZIndex=3
        edge(p,accent,0.65)
        return p
    end
    function ctx.overlay(name)
        local p=box(bounds,name,U(1,0,1,0),O(0,0))
        p.ZIndex=12
        return p
    end
    function ctx.label(root,name,title,x,y,w,h)
        local b=word(root,name,title,O(w,h),O(x,y),12,white,true)
        b.TextXAlignment=Enum.TextXAlignment.Center
        new("UICorner",b,{CornerRadius=UDim.new(0,7)})
        return b
    end
    function ctx.button(root,name,title,pos,size)
        local b=roundedButton(root,name,title,size,pos,ctx.tile,white)
        if title~="" then edge(b,accent,0.45) end
        return b
    end
    -- Tiny stand-alone widgets have no full window controller.
    function ctx.widgetGrip(frame,minW,minH,connect,changed)
        local g=word(frame,"Resize","",O(22,22),U(1,-22,1,-22),12,white,false,true)
        g.ZIndex=7
        for i=1,3 do
            local mark=box(g,"Corner",O(i*3,2),U(1,-5-i*3,1,-4-i*2),accent,1)
            mark.Rotation=-45
        end
        local active,origin,startW,startH,x,y
        local function handle(io)
            local view=bounds.AbsoluteSize
            local w=math.floor(math.clamp(startW+io.Position.X-origin.X,minW,math.max(minW,view.X-x)))
            local h=math.floor(math.clamp(startH+io.Position.Y-origin.Y,minH,math.max(minH,view.Y-y)))
            frame.Size=O(w,h)
            if changed then changed(w,h) end
        end
        connect(g.InputBegan,function(io)
            if io.UserInputType~=Enum.UserInputType.Touch and io.UserInputType~=Enum.UserInputType.MouseButton1 then return end
            active,origin=io,io.Position
            startW,startH=frame.Size.X.Offset,frame.Size.Y.Offset
            x,y=frame.AbsolutePosition.X-bounds.AbsolutePosition.X,frame.AbsolutePosition.Y-bounds.AbsolutePosition.Y
            frame.Position=O(x,y)
        end)
        connect(Input.InputChanged,function(io)
            if active and (io==active or (active.UserInputType==Enum.UserInputType.MouseButton1 and io.UserInputType==Enum.UserInputType.MouseMovement)) then handle(io) end
        end)
        connect(Input.InputEnded,function(io) if active==io then active=nil end end)
        connect(Input.WindowFocusReleased,function() active=nil end)
        connect(bounds:GetPropertyChangedSignal("AbsoluteSize"),function()
            active=nil
            local v=bounds.AbsoluteSize
            local w,h=math.max(minW,math.min(v.X,frame.Size.X.Offset)),math.max(minH,math.min(v.Y,frame.Size.Y.Offset))
            frame.Position=O(math.clamp(frame.AbsolutePosition.X-bounds.AbsolutePosition.X,0,math.max(0,v.X-w)),
                math.clamp(frame.AbsolutePosition.Y-bounds.AbsolutePosition.Y,0,math.max(0,v.Y-h)))
            frame.Size=O(w,h)
            if changed then changed(w,h) end
        end)
    end
    return ctx
end
local function brand(parent,pos)
    local badge=box(parent,"Mark",O(32,32),pos,C("#061A23"),16)
    edge(badge,C("#20C9B0"),0.55)
    for i,r in ipairs(logoRows) do
        box(badge,"MH"..i,O(r[3],1),O(r[1],r[2]),C(r[4]))
    end
    return badge
end
