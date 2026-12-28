do
local hovering=false
local previewGradient=accentGradient(preview,45)
local function paintIcon(onlyFloating)
    local a=hub.accent
    local x,y=accentPair(hovering and a:Lerp(T.White,.13) or a)
    local transparency=1-fx.opacity:Get()/100
    if not onlyFloating then
        previewGradient.Color=ColorSequence.new(x,y)
        preview.BackgroundTransparency=transparency
        previewLabel.TextTransparency=transparency
    end
    hub.floatingGradient.Color=ColorSequence.new(x,y)
    hub.floating.BackgroundTransparency=transparency
    hub.floatingLabel.TextTransparency=transparency
end
hub:on(hub.floating.MouseEnter,function() hovering=true; paintIcon() end)
hub:on(hub.floating.MouseLeave,function() hovering=false; paintIcon() end)
hub:theme(paintIcon)
function fx.paint(a)
    hub.accent=a
    hub.directPaint=true

    for _,fn in ipairs(hub.painters) do
        local ok,err=pcall(fn,a)
        if not ok then warn("[SK HUB] paint: "..tostring(err)) end
    end
    hub.directPaint=false
end
hub.choosePreset=function(name)
    fx.rgb:Set(false,true)
    fx.color:Set(T.Colors[name],true)
end
local dots={}
for i=1,22 do
    local d=frame(hub.dust,P(2+i%3,2+i%3),nil,hub.accent,3)
    d.BackgroundTransparency=.52+(i%4)*.08
    dots[i]=d
end
hub:theme(function(a)
    for _,dot in ipairs(dots) do dot.BackgroundColor3=a end
end)
local elapsed,delayTime,hueTime=0,0,0
local shellHidden=false
hub:on(RunService.Heartbeat,function(dt)
    local rgb=fx.rgb:Get()
    if not hub.shell.Visible then
        shellHidden=true
    elseif shellHidden then

        shellHidden=false
        if rgb then fx.paint(hub.accent) end
    end
    local dust=fx.particles:Get() and hub.shell.Visible
    if not rgb and not dust then return end
    delayTime+=dt
    if delayTime<1/24 then return end
    elapsed+=delayTime
    hueTime+=delayTime
    delayTime=0
    if rgb and hueTime>=.09 then
        hueTime=0
        local color=Color3.fromHSV((elapsed/14)%1,.52,1)
        if hub.shell.Visible then
            fx.paint(color)
        else

            hub.accent=color
            paintIcon(true)
        end
    end
    if dust then
        for i,dot in ipairs(dots) do
            dot.Position=U(.04+.92*((i*.618)%1)+.025*math.sin(elapsed*.5+i),0,
                (i*.379-elapsed*(.022+.005*(i%5)))%1,0)
        end
    end
end)
local function corners(obj,n)
    local corner=obj:FindFirstChildOfClass("UICorner")
    if corner then corner.CornerRadius=UDim.new(0,n) end
end

local gloss={}
for _,card in ipairs(hub.cards) do
    local sheen=gradient(card,T.White,hex("BCC9F5"),60)
    sheen.Enabled=false
    table.insert(gloss,sheen)
end
function fx.setSkin(name)

    hub.skin=skins[classic]
    setPalette(classic)
    hub.glass.Enabled=true
    hub.glass.Color=ColorSequence.new(hex("0B0F16"),hex("06080C"))
    hub.panel.BackgroundColor3=T.White
    hub.rim.Transparency=0
    hub:refreshNotices()
    online.TextColor3=T.Good
    sl.TextColor3=T.Good
    for _,surface in ipairs({hub.header,hub.side,hub.footer}) do
        surface.BackgroundTransparency=1
    end
    for _,layout in ipairs(hub.layouts) do layout(hub.mobile) end
    for _,sheen in ipairs(gloss) do sheen.Enabled=false end
    hub.panel.BackgroundTransparency=transparency:Get()/100
    hub.accentName="HEX"
    fx.rgb:Set(false,true)
    fx.color:Set(T.Teal,true)
    fx.paint(T.Teal)
    fx.update()
end
function fx.update()
    hub.speed=fx.speed:Get()/100
    hub.dust.Visible=fx.particles:Get()
    local r=fx.radius:Get()
    corners(hub.panel,r)
    corners(hub.modal,r)
    for _,card in ipairs(hub.cards) do
        corners(card,math.round(r*.75))
        card.BackgroundTransparency=fx.alpha:Get()/100
    end
    corners(hero,math.round(r*.75))
    hero.BackgroundTransparency=fx.alpha:Get()/100
    local n,shape=fx.size:Get(),fx.shape:Get()
    hub.iconW,hub.iconH=shape=="Arredondado" and n+4 or n,n
    for _,obj in ipairs({preview,hub.floating}) do
        obj.Size=P(hub.iconW,n)
        corners(obj,shape=="Círculo" and n/2 or (shape=="Quadrado" and 6 or math.round(n*.28)))
    end
    previewLabel.TextSize=math.round(n*.34)
    hub.floatingLabel.TextSize=math.round(n*.34)
    hub.restoreIcon()
    paintIcon()
    if not fx.rgb:Get() and hub.accent~=fx.color:Get() then fx.paint(fx.color:Get()) end
end
function fx.reset()
    for _,c in ipairs({fx.color,fx.rgb,fx.particles,fx.speed,fx.radius,fx.alpha,fx.size,fx.shape,fx.opacity,
        transparency,zoomControl}) do c:Set(c.Default,true) end
    fx.setSkin(classic)
    hub.panel.BackgroundTransparency=0
    hub.zoom=1
    hub:fit()
    fx.update()
    fx.paint(T.Teal)
    hub:Notify("success","Visual padrão restaurado.")
    changed()
end
end

local prefKey=storageKey.."_preferences"
local function savePreferences(force)
    if hub.dragging and not force then
        hub.dirty=true
        return
    end
    hub.dirty=false
    local data=table.concat({
        "SK4",show:Get() and "1" or "0",hub.accentName or "Roxo",
        tostring(transparency:Get()),tostring(zoomControl:Get()),shortcut:Get().Name,
        fx.color:Get():ToHex(),fx.rgb:Get() and "1" or "0",fx.particles:Get() and "1" or "0",
        tostring(fx.speed:Get()),tostring(fx.radius:Get()),tostring(fx.alpha:Get()),
        tostring(fx.size:Get()),fx.shape:Get(),tostring(fx.opacity:Get()),classic,alias:Get():gsub("[\r\n]"," "):gsub("%%","%%25"):gsub("|","%%7C")..""
    },"|")
    hub:storeData(prefKey,data)
end
local function restorePreferences()
    local raw=shared[prefKey]
    if type(readfile)=="function" then
        local ok,data=pcall(readfile,prefKey..".txt")

        if ok and type(data)=="string" and data~="" then raw=data end
    end
    if type(raw)~="string" or raw=="" or #raw>8192 or not utf8.len(raw) then return end
    local fields=string.split(raw,"|")
    local legacy=fields[1]=="SK1" and #fields==11
    local prev=fields[1]=="SK2" and #fields==16
    local current=(fields[1]=="SK3" or fields[1]=="SK4") and #fields==17
    if not (legacy or prev or current) then return end

    local migrated=current and fields[16]~=classic
    fx.setSkin(classic)
    local nickname=fields[#fields]:gsub("%%7C","|"):gsub("%%25","%%")
    alias:Set(nickname,true)
    show:Set(fields[2]~="0",true)
    if not migrated then hub:SetAccent(fields[3]) end
    transparency:Set(tonumber(fields[4]) or 0)
    zoomControl:Set(tonumber(fields[5]) or 100)
    if fields[1]~="SK4" and fields[6]=="Insert" then fields[6]="RightControl" end
    local ok,key=pcall(function() return Enum.KeyCode[fields[6]] end)
    if ok and key~=Enum.KeyCode.Escape then shortcut:Set(key) end
    if not legacy then
        if not migrated and fields[3]=="HEX" and fields[7]:match("^%x%x%x%x%x%x$") then
            hub.accentName="HEX"
            fx.color:Set(hex(fields[7]),true)
            fx.paint(fx.color:Get())
        end
        fx.rgb:Set(fields[8]=="1",true)
        fx.particles:Set(fields[9]=="1",true)
        fx.speed:Set(tonumber(fields[10]) or 100,true)
        fx.radius:Set(tonumber(fields[11]) or 18,true)
        fx.alpha:Set(tonumber(fields[12]) or 0,true)
        fx.size:Set(tonumber(fields[13]) or 50,true)
        fx.shape:Set(fields[14],true)
        fx.opacity:Set(tonumber(fields[15]) or 100,true)
    end
    applyProfile(true)
end
