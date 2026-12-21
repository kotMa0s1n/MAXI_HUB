local paths={
    eye={{1,9,5,5},{5,5,9,4},{9,4,13,5},{13,5,17,9},{17,9,13,13},{13,13,9,14},{9,14,5,13},{5,13,1,9},{9,8,9,10}},
    crosshair={{4,6,6,4},{12,4,14,6},{14,12,12,14},{4,12,6,14},{9,1,9,5},{9,13,9,17},{1,9,5,9},{13,9,17,9},{9,9,9,9}},
    globe={{2,9,4,4},{4,4,9,2},{9,2,14,4},{14,4,16,9},{16,9,14,14},{14,14,9,16},{9,16,4,14},{4,14,2,9},{2,9,16,9},{9,2,7,9},{7,9,9,16},{9,2,11,9},{11,9,9,16}},
    power={{9,2,9,9},{5,4,2,8},{2,8,3,13},{3,13,9,16},{9,16,15,13},{15,13,16,8},{16,8,13,4}},
    radar={{2,9,4,4},{4,4,9,2},{9,2,12,3},{15,6,16,9},{16,9,14,14},{14,14,9,16},{9,16,4,14},{4,14,2,9},{9,9,16,2},{6,8,7,7},{10,12,11,11}},
    down={{4,7,9,12},{9,12,14,7}},
    arrow={{3,9,15,9},{10,4,15,9},{10,14,15,9}},
    minus={{4,9,14,9}},
    close={{4,4,14,14},{14,4,4,14}},
    check={{3,9,7,13},{7,13,15,5}},
    home={{2,8,9,2},{9,2,16,8},{4,7,4,15},{14,7,14,15},{4,15,14,15},{9,15,9,11}},
    settings={{2,4,16,4},{2,9,16,9},{2,14,16,14},{6,2,6,6},{12,7,12,11},{7,12,7,16}},
    chart={{4,10,4,15},{9,3,9,15},{14,7,14,15}},
    plus={{3,9,15,9},{9,3,9,15}},
    layers={{2,6,9,2},{9,2,16,6},{16,6,9,10},{9,10,2,6},{2,11,9,15},{9,15,16,11}},
    sparkle={{9,1,11,7},{11,7,17,9},{17,9,11,11},{11,11,9,17},{9,17,7,11},{7,11,1,9},{1,9,7,7},{7,7,9,1}},
}
paths["sliders-horizontal"]=paths.settings
local function glyph(parent,name,kind,pos,color)
    local holder=box(parent,name,O(18,18),pos)
    for i,coords in ipairs(paths[kind] or paths.layers) do
        local x,y,x2,y2=table.unpack(coords)
        local dx,dy=x2-x,y2-y
        local line=box(holder,"Line"..i,O(math.sqrt(dx*dx+dy*dy)+1,2),O((x+x2)/2,(y+y2)/2),color,1)
        line.AnchorPoint=V(0.5,0.5)
        line.Rotation=math.deg(math.atan2(dy,dx))
    end
    return holder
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

