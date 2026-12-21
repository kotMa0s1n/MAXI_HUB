-- MaxiUI 1.6.6 | Client UI module. Embedded profile media with an offline fallback.
-- Return value: UI. Call UI:CreateWindow(), then window:Tab() and tab:Button().
local DEFAULT = "Sidebar"

local UI = {Version = "1.6.6"}
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
-- Roblox Creator Store. Open / Notify: Pro Sound Effects. Close: Xellen (@X3ll3n).
local defaultSounds = {Open=9120132783, Notify=9119802009, Close=17628141786}
local Input = game:GetService("UserInputService")
local Tween = game:GetService("TweenService")
local Text = game:GetService("TextService")
local U, O, V, C = UDim2.new, UDim2.fromOffset, Vector2.new, Color3.fromHex
local layouts = {
    Sidebar = {w=594, h=418, accent="#66E1B9", base="#101518", card="#1D252B", radius=14},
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
-- Draw small icons with Roblox objects. Font coverage varies between clients.
local function edge(obj, color, alpha)
    return new("UIStroke",obj,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,
        Color=color,Thickness=1,Transparency=alpha})
end
local function shade(obj,from,to,angle)
    obj.BackgroundColor3=C("#FFFFFF")
    new("UIGradient",obj,{Color=ColorSequence.new(from,to),Rotation=angle or 0})
end
