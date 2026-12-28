local home=hub:CreateTab("Home","Início")
local farm=hub:CreateTab("Farm")
local player=hub:CreateTab("Player","Jogador")
local fruit=hub:CreateTab("Fruit","Frutas")
local esp=hub:CreateTab("ESP")
hub.shopPage=hub:CreateTab("Shop","Loja")
hub.miscPage=hub:CreateTab("Misc","Mundo")
local visual=hub:CreateTab("Visual")
local settings=hub:CreateTab("Settings","Ajustes")

local me=Players.LocalPlayer
local display=me.DisplayName~="" and me.DisplayName or me.Name
local showName=true
local safeName=display:gsub("&","&amp;"):gsub("<","&lt;"):gsub(">","&gt;")
local hero=frame(home.body,U(1,0,0,94),nil,T.White,12)
local welcome, nick, online, sl
do
local heroEdge=border(hero,T.Line)
local backdrop=gradient(hero,T.Window,hex("1B1C25"),20)
local avatar=frame(hero,P(64,64),P(15,15),T.White,16)
local avatarGradient=accentGradient(avatar,45)
local initial=text(avatar,me.Name:sub(1,1):upper(),full,nil,21,true,T.White,true)
local photo=make("ImageLabel",avatar,{
    Name="Avatar",Size=full,BackgroundTransparency=1,BorderSizePixel=0,
    ScaleType=Enum.ScaleType.Crop,AutoLocalize=false,
    Image="rbxthumb://type=AvatarHeadShot&id="..tostring(me.UserId).."&w=150&h=150"
})
round(photo,16)
local function showPhoto()
    initial.Visible=not photo.IsLoaded
end
hub:on(photo:GetPropertyChangedSignal("IsLoaded"),showPhoto)
showPhoto()
welcome=text(hero,"",U(1,-187,0,24),P(93,24),16,true)
welcome.RichText=true
welcome.AutoLocalize=false
welcome.TextScaled=true
local nameSize=make("UITextSizeConstraint",welcome,{MinTextSize=10,MaxTextSize=16})
nick=text(hero,"@"..me.Name,P(100,19),P(93,50),12,false,T.Muted)
nick.AutoLocalize=false
online=text(hero,"● Online",P(65,20),U(1,-81,.5,-10),12,false,T.Good)
hub:theme(function(a)
    local ax,ay=accentPair(a)
    avatarGradient.Color=ColorSequence.new(ax,ay)
    backdrop.Color=ColorSequence.new(T.Window:Lerp(a,.15),hub.skin.End)
    heroEdge.Color=T.Line:Lerp(a,.30)
    nick.Visible=showName
    welcome.Text=showName and 'Bem-vindo, <font color="#'..a:ToHex()..'">'..safeName..'</font>' or "Bem-vindo!"
end)
hub:layout(function(m)
    avatar.Size=m and P(46,46) or P(64,64)
    avatar.Position=m and P(10,12) or P(15,15)
    nick.Size=m and U(1,-68,0,19) or U(1,-180,0,19)
    welcome.Position=m and P(64,11) or P(93,24)
    welcome.Size=m and U(1,-68,0,23) or U(1,-180,0,24)
    nameSize.MaxTextSize=m and 14 or 16
    nick.Position=m and P(64,36) or P(93,50)
    online.Position=m and P(64,60) or U(1,-81,.5,-10)
end)
local status=home:CreateSection("Status da sessão")
local sr
sr,sl=row(status,"● Tempo ativo")
sl.TextColor3=T.Good
sl.Font=T.Font
sl.TextSize=12
sl.Size=U(1,-71,1,0)
local clock=text(sr,"00:00:00",U(0,70,1,0),U(1,-70,0,0),13,true)
clock.TextXAlignment=Enum.TextXAlignment.Right
hub:theme(function(a) clock.TextColor3=a end)
local started=os.clock()
local last=-1
hub:on(RunService.Heartbeat,function()
    local t=math.floor(os.clock()-started)
    if t~=last then
        last=t
        clock.Text=string.format("%02d:%02d:%02d",math.floor(t/3600),math.floor(t/60)%60,t%60)
    end
end)
end
local extraOptions={}
local demo={}
