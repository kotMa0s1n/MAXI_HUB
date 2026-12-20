-- For Studio, use examples/Starter.client.lua instead.
local UI = loadstring(game:HttpGet("https://raw.githubusercontent.com/kotMa0s1n/MAXI_HUB/maxi-ui/UI/MaxiUI.lua"))()
local window=UI:CreateWindow({GameName="Zero-Line",Id="LocalPreview",Layout="Sidebar"})
local home=window:Tab({Title="Home",Icon="home"})
local style=window:Tab({Title="Style",Icon="sparkle"})

-- Local example values. No game currency or server data is read or changed.
local balance,round,reward,double=1250,1,50,false
home:Section("Demo session")
local stats=home:StatRow({
    {Title="Balance",Value="$1,250"},
    {Title="Round",Value="01",Color=Color3.fromHex("#94BEFF")},
})
local summary=window:Panel({Title="Session",Width=330,Height=205})
local total=summary:Stat({Title="Balance",Value="$1,250"})
local function redraw()
    local formatted=tostring(balance):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
    stats[1]:Set("$"..formatted)
    stats[2]:Set(string.format("%02d",round))
    total:Set(stats[1]:Get())
end
local function nextRound()
    round=round+1
    balance=balance+reward*(double and 2 or 1)
    redraw()
end
local function reset() balance=1250 round=1 redraw() end
home:ButtonRow({
    {Text="Next round",Background=Color3.fromHex("#185449"),Callback=nextRound},
    {Text="Reset",Callback=reset},
})
home:Toggle({Title="Double reward",Callback=function(v) double=v end})
home:Slider({Title="Reward",Min=10,Max=200,Step=10,Default=reward,Callback=function(v) reward=v end})
home:Button({Title="Session window",Icon="layers",Callback=function() summary:ToggleWindow() end})
summary:ButtonRow({{Text="Next round",Callback=nextRound},{Text="Close",Callback=function() summary:Close() end}})
home:ButtonRow({
    {Text="Tools",Callback=function() window.Tools:Select() end},
    {Text="Credits",Callback=function() window.Credits:Select() end},
})
home:Section("More controls")
home:Input({Placeholder="Game name",Value="Zero-Line",Callback=function(text) window:SetGameName(text) end})
home:Dropdown({Title="Currency color",Values={"Mint","Blue","Gold"},Default="Mint",Callback=function(v)
    stats[1]:SetColor(Color3.fromHex(({Mint="#66E1B9",Blue="#94BEFF",Gold="#F8CA71"})[v]))
end})
home:Colorpicker({Title="Round color",Default=Color3.fromHex("#94BEFF"),Callback=function(v) stats[2]:SetColor(v) end})
local preview=home:Group({Title="Notifications"})
preview:Button({Title="Show sample",Callback=function()
    window:Notify({Title="Round "..round,Content="Current balance   "..stats[1]:Get()})
end})
style:Section("Appearance")
style:Input({Title="Game name",Value="Zero-Line",Callback=function(text) window:SetGameName(text) end})
style:Dropdown({Title="Avatar",Values={"Auto","Photo","3D"},Value="Auto",Callback=function(mode) window:SetAvatarMode(mode) end})
style:Slider({Title="Transparency",Default=2,Min=0,Max=50,Suffix="%",Callback=function(v) window:SetTransparency(v/100) end})
style:Toggle({Title="Sounds",Value=true,Callback=function(v) window:SetSoundsEnabled(v) end})
style:Slider({Title="Volume",Default=22,Min=0,Max=100,Suffix="%",Callback=function(v) window:SetSoundVolume(v/100) end})
style:Button({Title="Unload",Icon="power",Callback=function() window:Destroy() end})
return window
