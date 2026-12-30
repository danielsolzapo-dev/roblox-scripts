local Library, Window, Tab, Section = {}, {}, {}, {}
Window.__index, Tab.__index, Section.__index = Window, Tab, Section

local classic="Aurora Premium Black"
local defaultText=T.Text
local skins={
    [classic]={Window=T.Window,Panel=T.Panel,Input=T.Input,Line=T.Line,Edge=T.Edge,
        Muted=T.Muted,Off=T.Off,Accent=T.Teal,Base=0,Card=0,End=hex("0B0F16")},
}
local roles,bindings={},{}
local function setPalette(name)
    local skin=skins[name] or skins[classic]
    T.Text=skin.Text or defaultText
    table.clear(roles)
    roles[T.Text]="Text"
    for _,role in ipairs({"Window","Panel","Input","Line","Edge","Muted","Off"}) do
        T[role]=skin[role]
        roles[T[role]]=role
    end
    for _,item in ipairs(bindings) do item[1][item[2]]=T[item[3]] end
end
setPalette(classic)

local function make(class,parent,props)
    local o=Instance.new(class)
    for k,v in pairs(props or {}) do
        o[k]=v
        if (k=="BackgroundColor3" or k=="TextColor3" or k=="Color" or k=="PlaceholderColor3") and roles[v] then
            table.insert(bindings,{o,k,roles[v]})
        end
    end
    o.Parent=parent
    return o
end
local function round(o,r)
    local corner=o:FindFirstChildOfClass("UICorner")
    if corner then corner.CornerRadius=UDim.new(0,r)
    else make("UICorner",o,{CornerRadius=UDim.new(0,r)}) end
end
local function border(o,color)
    return make("UIStroke",o,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=color,Thickness=1})
end
local function frame(parent,size,pos,color,r)
    local f=make("Frame",parent,{BorderSizePixel=0,Size=size,Position=pos or P(0,0),
        BackgroundColor3=color or T.Panel,BackgroundTransparency=color and 0 or 1})
    if r then round(f,r) end
    return f
end
local function text(parent,str,size,pos,px,bold,color,center)
    return make("TextLabel",parent,{Text=str,AutoLocalize=false,Size=size,Position=pos or P(0,0),TextSize=px or 13,
        Font=bold and T.Bold or T.Font,TextColor3=color or T.Text,BackgroundTransparency=1,
        TextXAlignment=center and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
        TextTruncate=Enum.TextTruncate.AtEnd})
end
local function stack(o,gap)
    return make("UIListLayout",o,{Padding=UDim.new(0,gap or 0),SortOrder=Enum.SortOrder.LayoutOrder})
end
local function pad(o,x,y)
    make("UIPadding",o,{PaddingLeft=UDim.new(0,x),PaddingRight=UDim.new(0,x),
        PaddingTop=UDim.new(0,y),PaddingBottom=UDim.new(0,y)})
end
local function gradient(o,a,b,angle)
    return make("UIGradient",o,{Color=ColorSequence.new(a,b),Rotation=angle or 0})
end

local function accentPair(a)
    local h,sat,v=a:ToHSV()
    return a,Color3.fromHSV((h+.23)%1,math.max(sat,.55),v)
end
local function accentGradient(o,angle)
    local g=gradient(o,T.Teal,T.Violet,angle)
    return g
end

local foldMap={["á"]="a",["à"]="a",["â"]="a",["ã"]="a",["ä"]="a",
    ["é"]="e",["è"]="e",["ê"]="e",["ë"]="e",["í"]="i",["ì"]="i",
    ["î"]="i",["ó"]="o",["ò"]="o",["ô"]="o",["õ"]="o",["ö"]="o",
    ["ú"]="u",["ù"]="u",["û"]="u",["ü"]="u",["ç"]="c",["ñ"]="n",
    ["Á"]="a",["À"]="a",["Â"]="a",["Ã"]="a",["É"]="e",["Ê"]="e",
    ["Í"]="i",["Ó"]="o",["Ô"]="o",["Õ"]="o",["Ú"]="u",["Ç"]="c"}
local function fold(str)
    return (string.lower(str):gsub("[%z\1-\127\194-\244][\128-\191]*",
        function(ch) return foldMap[ch] or ch end))
end
local function auto(o)
    o.AutomaticSize=Enum.AutomaticSize.Y
    return o
end
local function input(parent,hint,size,pos)
    local i=make("TextBox",parent,{Text="",AutoLocalize=false,PlaceholderText=hint,PlaceholderColor3=T.Muted,
        Size=size,Position=pos or P(0,0),Font=T.Font,TextSize=13,TextColor3=T.Text,
        BackgroundColor3=T.Input,BorderSizePixel=0,ClearTextOnFocus=false,ClipsDescendants=true})
    round(i,10)
    border(i,T.Line)
    return i
end
function Window:on(signal,fn)
    local c=signal:Connect(fn)
    table.insert(self.events,c)
    return c
end
function Window:animate(o,props,duration,done)
    if self.dead then return end
    if self.directPaint and not done then
        for key,value in pairs(props) do o[key]=value end
        return
    end
    local tween=TweenService:Create(o,TweenInfo.new((duration or T.Hover)/(self.speed or 1),Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props)
    self.tweens[tween]=true
    tween.Completed:Once(function(state)
        self.tweens[tween]=nil
        if done and not self.dead and state==Enum.PlaybackState.Completed then done() end
    end)
    tween:Play()
    return tween
end
function Window:theme(fn)
    table.insert(self.painters,fn)
    fn(self.accent)
end
function Window:layout(fn)
    table.insert(self.layouts,fn)
    fn(self.mobile)
end
function Window:SetAccent(name)
    if not T.Colors[name] then return end
    if self.choosePreset then self.choosePreset(name) end
    self.accent=T.Colors[name]
    self.accentName=name
    if self.persist then self.persist() end
    for _,fn in ipairs(self.painters) do fn(self.accent) end
end
local function inkFor(a)
    if a.R and (.299*a.R+.587*a.G+.114*a.B)<.48 then return T.White end
    return T.Ink
end
local function button(w,parent,str,size,pos,fn,kind)
    local b=make("TextButton",parent,{Size=size,Position=pos or P(0,0),Text=str,AutoLocalize=false,
        Font=T.Bold,TextSize=13,TextColor3=T.Text,AutoButtonColor=false,BorderSizePixel=0,
        TextTruncate=Enum.TextTruncate.AtEnd,BackgroundColor3=T.Input})
    round(b,10)
    if kind==nil or kind=="disabled" then border(b,T.Line) end
    local fillGradient,fillLabel
    if kind=="fill" then
        b.Text=""
        b.BackgroundColor3=T.White
        fillGradient=accentGradient(b,0)
        fillLabel=text(b,str,full,nil,13,true,T.White,true)
    end
    if kind=="disabled" then
        b.TextTransparency=.58
        b.BackgroundTransparency=.58
        b.Active=false
        b.Selectable=false
        return b
    end
    if kind~="custom" then
        local over=false
        local function paint(a)
            local filled=kind=="fill"
            if filled then
                local x,y=accentPair(over and a:Lerp(T.White,.13) or a)
                fillGradient.Color=ColorSequence.new(x,y)
                b.BackgroundColor3=T.White
                return
            end
            w:animate(b,{BackgroundColor3=over and T.Panel2:Lerp(a,.15) or T.Input,
                BackgroundTransparency=(kind=="clear" and not over) and 1 or 0,
                TextColor3=over and a or (kind=="clear" and T.Muted or T.Text)})
        end
        w:theme(paint)
        w:on(b.MouseEnter,function() over=true; paint(w.accent) end)
        w:on(b.MouseLeave,function() over=false; paint(w.accent) end)
    else b.BackgroundTransparency=1 end
    local scale=make("UIScale",b,{Scale=1})
    w:on(b.MouseButton1Down,function() w:animate(scale,{Scale=.96}) end)
    local function up() w:animate(scale,{Scale=1}) end
    w:on(b.MouseButton1Up,up)
    w:on(b.MouseLeave,up)
    w:on(b.Activated,function() up(); if fn then fn(b) end end)
    return b
end
local function pointer(i)
    return i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1
end
local function inside(o,p)
    local a,s=o.AbsolutePosition,o.AbsoluteSize
    return p.X>=a.X and p.Y>=a.Y and p.X<=a.X+s.X and p.Y<=a.Y+s.Y
end
function Window:closeMenu()
    local menu=self.menu
    self.menu=nil
    if menu then menu.close() end
end
function Window:closePopups()
    if self.gearMenu then self.gearMenu.Visible=false end
    if self.searchResults then self.searchResults.Visible=false end
end
function Window:drag(area,move,finish,start)
    area.Active=true
    self:on(area.InputBegan,function(i)
        if not pointer(i) or self.dragging or self.modal.Visible then return end
        if start and start(i.Position)==false then return end
        local scroll=self.current and self.current.page
        if scroll then scroll.ScrollingEnabled=false end
        self.dragging={input=i,move=move,finish=finish,scroll=scroll}
        move(i.Position)
    end)
end
local function call(fn,v)
    if fn then
        local ok,err=pcall(fn,v)
        if not ok then warn("SK HUB | "..tostring(err)) end
    end
end
local function copy(v)
    if type(v)=="table" then return table.clone(v) end
    return v
end

local function control(w,default,callback,render,normalize)
    local c={Default=copy(default)}
    local value
    function c:Get() return copy(value) end
    function c:Set(v,silent,temporary)
        if w.dead then return end
        if normalize then v=normalize(v) end
        if v==nil then return end
        value=copy(v)
        render(value)
        if self.saveOption and not temporary then call(self.saveOption,self:Get()) end
        if not silent then call(callback,self:Get()) end
    end
    c:Set(default,true)
    return c
end

local function row(section,name,height)
    local w=section.w
    local r=frame(section.body,U(1,0,0,height or 46))
    section.count+=1
    if section.tab then
        section.tab.count=(section.tab.count or 0)+1
        if section.tab.countLabel then section.tab.countLabel.Text=tostring(section.tab.count) end
        if name and name~="" and w.searchIndex then
            table.insert(w.searchIndex,{name=name,folded=fold(name),tab=section.tab,row=r})
        end
    end
    local label=text(r,name,U(.51,0,1,0),nil,13,true)
    if section.fixedLabels or name=="Ultra FPS" then label.AutoLocalize=false end
    w:layout(function(m) r.Size=U(1,0,0,m and math.max(54,height or 0) or (height or 46)) end)
    return r,label
end
function Section:AddButton(name,callback,style)
    local r=row(self,"")

    if name and name~="" and self.tab and self.w.searchIndex then
        table.insert(self.w.searchIndex,{name=name,folded=fold(name),tab=self.tab,row=r})
    end
    local b=button(self.w,r,name,U(1,0,1,-12),P(0,6),function() call(callback) end,style)
    return b
end
function Section:AddToggle(name,default,callback)
    local w=self.w
    local r=row(self,name)
    local c,over,mobile
    local hit=button(w,r,"",U(0,56,1,0),U(1,-56,0,0),function() c:Set(not c:Get()) end,"custom")
    local track=frame(hit,P(48,26),U(1,0,.5,0),T.Off,13)
    track.AnchorPoint=V(1,.5)
    local knob=frame(track,P(20,20),nil,T.White,10)
    local function paint(v)
        local bg=v and w.accent or T.Off
        w:animate(track,{BackgroundColor3=over and bg:Lerp(T.White,.13) or bg})
        local gap=3
        w:animate(knob,{Position=P(gap+(v and 22 or 0),gap),
            BackgroundColor3=v and inkFor(w.accent) or T.White},T.Slide)
    end
    c=control(w,default==true,callback,paint,function(v) return v==true end)
    w:layout(function(m)
        mobile=m
        track.Size=P(48,26)
        knob.Size=P(20,20)

        local direct=w.directPaint
        w.directPaint=true
        paint(c:Get())
        w.directPaint=direct
    end)
    w:theme(function() paint(c:Get()) end)
    w:on(hit.MouseEnter,function() over=true; paint(c:Get()) end)
    w:on(hit.MouseLeave,function() over=false; paint(c:Get()) end)
    c.row=r
    function c:SetVisible(v) r.Visible=v==true end
    return c
end
function Section:AddSlider(name,low,high,default,callback,onRelease)
    assert(high>low,"Intervalo inválido")
    local w=self.w
    local r,label=row(self,name)
    local area=frame(r,P(144,32))
    local track=frame(area,U(1,0,0,6),U(0,0,.5,-3),T.Off,3)
    local fill=frame(track,full,nil,T.White,3)
    local fillGradient=accentGradient(fill,0)
    local dot=frame(track,P(18,18),nil,T.White,9)
    dot.AnchorPoint=V(.5,.5)
    local dotEdge=border(dot,w.accent)
    dotEdge.Thickness=2
    local out=text(r,"",P(43,24),nil,13,false,w.accent)
    out.TextXAlignment=Enum.TextXAlignment.Right
    w:theme(function(a) local x,y=accentPair(a); fillGradient.Color=ColorSequence.new(x,y); dotEdge.Color=a; out.TextColor3=a end)
    w:layout(function(m)
        r.Size=U(1,0,0,m and 78 or 46)
        label.Size=U(1,m and 0 or -210,0,m and 30 or 46)
        area.Size=m and U(1,-60,0,44) or P(144,36)
        area.Position=m and P(7,29) or U(1,-201,0,5)
        out.Position=U(1,-43,0,m and 39 or 11)
    end)
    local function render(v)
        local x=(v-low)/(high-low)
        fill.Size=U(x,0,1,0)
        dot.Position=U(x,0,.5,0)
        out.Text=tostring(v)
    end
    local function clamp(v) return math.clamp(math.round(tonumber(v) or low),low,high) end
    local c=control(w,default or low,callback,render,clamp)
    local pending
    w:drag(area,function(p)
        local v=clamp(low+(p.X-area.AbsolutePosition.X)/math.max(1,area.AbsoluteSize.X)*(high-low))
        if onRelease then pending=v; render(v) elseif v~=c:Get() then c:Set(v) end
    end,function() if pending then c:Set(pending); pending=nil end end)
    return c
end
function Section:AddInput(name,default,callback)
    local r=row(self,name)
    local box=input(r,"",U(.48,0,1,-12),U(.52,0,0,6))
    local c=control(self.w,default or "",callback,function(v) box.Text=v end,tostring)
    self.w:on(box.FocusLost,function() c:Set(box.Text) end)
    return c
end
function Section:AddKeybind(name,default,callback)
    local w=self.w
    local r=row(self,name)
    local c
    local b=button(w,r,"",U(.47,0,1,-12),U(.53,0,0,6),function(obj)
        if w.capture then w.capture:Set(w.capture:Get(),true) end
        w.capture=c
        obj.Text="Pressione uma tecla…"
    end)
    c=control(w,default or Enum.KeyCode.RightControl,callback,function(v)
        b.Text=v.Name
        if w.capture==c then w.capture=nil end
    end,function(v)
        if typeof(v)=="EnumItem" and v.EnumType==Enum.KeyCode and v~=Enum.KeyCode.Unknown then return v end
        return nil
    end)

    local rawSet=c.Set
    function c:Set(v,silent,temporary)
        if v==Enum.KeyCode.Unknown then
            rawSet(c,c:Get(),true,true)
            return
        end
        rawSet(c,v,silent,temporary)
    end
    return c
end
function Section:AddDropdown(name,items,multi,default,callback)
    local w=self.w
    local r,label=row(self,name)
    local list=auto(frame(self.body,U(1,0,0,0)))
    list.Visible=false
    stack(list,4)
    local search=input(list,"Buscar...",U(1,0,0,32))
    local options={}
    local c
    local function open(b)
        if list.Visible then w:closeMenu(); return end
        w:closeMenu()
        w.menu={areas={b,list},close=function()
            list.Visible=false
            search:ReleaseFocus()
            search.Text=""
        end}
        list.Visible=true
        local scale=list:FindFirstChildOfClass("UIScale")
        scale.Scale=.92
        w:animate(scale,{Scale=1},T.Slide)
        if not w.mobile then search:CaptureFocus() end
        task.defer(function()
            if w.dead or not list.Visible then return end
            local page=w.current.page
            local delta=list.AbsolutePosition.Y+list.AbsoluteSize.Y-page.AbsolutePosition.Y-page.AbsoluteSize.Y
            if list.AbsoluteSize.Y>page.AbsoluteSize.Y then delta=list.AbsolutePosition.Y-page.AbsolutePosition.Y-60*w.scale.Scale end
            if delta>0 then page.CanvasPosition+=V(0,delta/w.scale.Scale+8) end
        end)
    end
    make("UIScale",list)
    local selectButton=button(w,r,"",U(.48,0,1,-12),U(.52,0,0,6),open)
    selectButton.AutoLocalize=false
    make("UIPadding",selectButton,{PaddingLeft=UDim.new(0,7),PaddingRight=UDim.new(0,24)})
    local left=frame(selectButton,P(7,2),U(1,4,.5,-1),T.Muted,1)
    local right=frame(selectButton,P(7,2),U(1,9,.5,-1),T.Muted,1)
    left.Rotation=42
    right.Rotation=-42
    local function normalize(v)
        if not multi then return table.find(items,v) and v or nil end
        local result={}
        if type(v)=="table" then
            for _,item in ipairs(items) do if table.find(v,item) then table.insert(result,item) end end
        end
        return result
    end
    local itemLabels
    local function render(v)
        local str=multi and table.concat(v,", ") or (itemLabels and itemLabels[v]) or v or ""
        selectButton.Text=(str=="" and "Selecionar" or str)
        for i,b in ipairs(options) do
            local yes=multi and table.find(v,items[i])~=nil or v==items[i]
            b.TextColor3=yes and w.accent or T.Text
            b.BackgroundColor3=yes and T.Panel2:Lerp(w.accent,.15) or T.Input
        end
    end
    for index,item in ipairs(items) do
        local b=button(w,list,item,U(1,0,0,32),nil,function()
            if multi then
                local v=c:Get()
                local at=table.find(v,item)
                if at then table.remove(v,at) else table.insert(v,item) end
                c:Set(v)
            else w:closeMenu(); c:Set(item) end
        end,"custom")
        b.BackgroundTransparency=0
        b.AutoLocalize=false
        b.TextXAlignment=Enum.TextXAlignment.Left
        pad(b,10,0)
        options[index]=b
        w:on(b.MouseEnter,function() b.BackgroundColor3=T.Panel2:Lerp(w.accent,.2) end)
        w:on(b.MouseLeave,function() render(c:Get()) end)
    end
    c=control(w,default or (multi and {} or items[1]),callback,render,normalize)

    local visibleSet
    local function applyVisibility()
        local query=string.lower(search.Text)
        for i,b in ipairs(options) do
            b.Visible=(not visibleSet or visibleSet[items[i]]==true)
                and string.find(string.lower(items[i]),query,1,true)~=nil
        end
    end
    function c:SetVisibleItems(set)
        visibleSet=set
        applyVisibility()
    end

    function c:SetItemLabels(map)
        itemLabels=map
        for i,b in ipairs(options) do
            b.Text=(map and map[items[i]]) or items[i]
        end
        render(c:Get())
    end
    w:theme(function() render(c:Get()) end)
    w:layout(function(m)
        search.Size=U(1,0,0,m and 44 or 32)
        for _,b in ipairs(options) do b.Size=search.Size end
        r.Size=U(1,0,0,m and 82 or 46)
        label.Size=m and U(1,0,0,30) or U(.51,0,1,0)
        selectButton.Size=m and U(1,0,0,44) or U(.48,0,1,-12)
        selectButton.Position=m and P(0,30) or U(.52,0,0,6)
    end)
    w:on(search:GetPropertyChangedSignal("Text"),applyVisibility)
    return c
end

function Section:AddColorPicker(name,default,callback)
    local w=self.w
    local r,label=row(self,name)
    label.Size=U(1,-48,1,0)
    local panel=frame(w.root,P(202,268),nil,T.Panel,12)
    panel.ZIndex=12
    panel.Visible=false
    panel.Active=true
    border(panel,T.Line)
    local zoom=make("UIScale",panel)
    local plane=frame(panel,P(176,176),P(13,13),T.White,7)
    local function shade(color,angle)
        local f=frame(plane,full,nil,color,7)
        make("UIGradient",f,{Transparency=NumberSequence.new(1,0),Rotation=angle})
    end
    shade(T.White,180)
    shade(T.Black,90)
    local hue=frame(panel,P(176,28),P(13,194))
    local rainbow=frame(hue,P(176,10),P(0,9),T.White,6)
    local stops={}
    for i=0,6 do table.insert(stops,ColorSequenceKeypoint.new(i/6,Color3.fromHSV(i/6,1,1))) end
    make("UIGradient",rainbow,{Color=ColorSequence.new(stops)})
    local function marker(area)
        local m=frame(area,P(13,13),nil,nil,8)
        m.AnchorPoint=V(.5,.5)
        border(m,T.White).Thickness=2
        return m
    end
    local aim,thumb=marker(plane),marker(hue)
    local code=input(panel,"#A78BFA",P(176,30),P(13,225))
    local H,S,B=0,0,0
    local c,swatch
    local function position(b)
        local origin=w.root.AbsolutePosition
        local p=b.AbsolutePosition-origin
        local size=w.root.AbsoluteSize
        local k=math.min(1,(size.Y-12)/268,(size.X-12)/202)
        local y=p.Y+b.AbsoluteSize.Y+6
        if y+268*k>size.Y-6 then y=p.Y-268*k-6 end
        panel.Position=P(math.clamp(p.X+b.AbsoluteSize.X-202*k,6,math.max(6,size.X-202*k-6)),
            math.clamp(y,6,math.max(6,size.Y-268*k-6)))
        return k
    end
    local trigger=button(w,r,"",U(0,44,1,0),U(1,-44,0,0),function(b)
        if panel.Visible then w:closeMenu(); return end
        w:closeMenu()
        local k=position(b)
        panel.Visible=true
        zoom.Scale=k*.96
        w:animate(zoom,{Scale=k},T.Slide)
        w.menu={areas={b,panel},close=function() code:ReleaseFocus(); panel.Visible=false end}
    end,"custom")
    swatch=frame(trigger,P(23,23),U(.5,0,.5,0),T.White,6)
    swatch.AnchorPoint=V(.5,.5)
    local edge=border(swatch,T.Edge)
    w:on(trigger.MouseEnter,function() edge.Color=T.White end)
    w:on(trigger.MouseLeave,function() edge.Color=T.Edge end)
    local picking=false
    local function render(v)
        if not picking then H,S,B=v:ToHSV() end
        swatch.BackgroundColor3=v
        plane.BackgroundColor3=Color3.fromHSV(H,1,1)
        aim.Position=U(S,0,1-B,0)
        thumb.Position=U(H,0,.5,0)
        thumb.BackgroundTransparency=0
        thumb.BackgroundColor3=plane.BackgroundColor3
        code.Text="#"..v:ToHex():upper()
    end
    c=control(w,default or T.Colors.Roxo,callback,render,function(v)
        if typeof(v)=="Color3" then return v end
        return nil
    end)
    local function update()
        picking=true
        c:Set(Color3.fromHSV(H,S,B))
        picking=false
    end
    local function fraction(a,p)
        return math.clamp((p.X-a.AbsolutePosition.X)/math.max(a.AbsoluteSize.X,1),0,1)
    end
    w:drag(plane,function(p)
        S=fraction(plane,p)
        B=1-math.clamp((p.Y-plane.AbsolutePosition.Y)/math.max(plane.AbsoluteSize.Y,1),0,1)
        update()
    end)
    w:drag(hue,function(p) H=fraction(hue,p); update() end)
    w:on(code.FocusLost,function()
        local value=code.Text:match("^#?(%x%x%x%x%x%x)$")
        if value then c:Set(hex(value)) else render(c:Get()) end
    end)
    w:on(self.tab.page:GetPropertyChangedSignal("CanvasPosition"),function()
        if panel.Visible then w:closeMenu() end
    end)
    return c
end
function Section:AddParagraph(str,callback)
    local label=auto(text(self.body,"",U(1,0,0,24),nil,12,false,T.Muted))
    if self.tab then
        self.tab.count=(self.tab.count or 0)+1
        if self.tab.countLabel then self.tab.countLabel.Text=tostring(self.tab.count) end
        if self.w.searchIndex and str and str~="" then
            table.insert(self.w.searchIndex,{name=str,folded=fold(str),tab=self.tab,row=label})
        end
    end
    label.TextWrapped=true
    label.TextTruncate=Enum.TextTruncate.None
    pad(label,0,6)
    local c=control(self.w,str,callback,function(v) label.Text=v end,tostring)
    c.row=label
    function c:SetVisible(v) label.Visible=v==true end
    return c
end
function Section:AddProgress(name,default,callback)
    local r,label=row(self,name,58)
    label.Size=U(1,-50,0,36)
    local out=text(r,"",U(0,48,0,36),U(1,-48,0,0))
    out.TextXAlignment=Enum.TextXAlignment.Right
    local fill=frame(frame(r,U(1,0,0,6),P(0,37),T.Off,6),P(0,6),nil,T.White,6)
    self.w:theme(function(a) fill.BackgroundColor3=a; out.TextColor3=a end)
    return control(self.w,default or 0,callback,function(v)
        out.Text=tostring(v).."%"
        self.w:animate(fill,{Size=U(v/100,0,1,0)},T.Switch)
    end,function(v) return math.clamp(math.round(tonumber(v) or 0),0,100) end)
end

local function line(parent,x,y,a,b,color,thick)
    local dx,dy=a-x,b-y
    local f=frame(parent,P(math.sqrt(dx*dx+dy*dy)+1,thick or 1.6),P((x+a)/2,(y+b)/2),color,2)
    f.AnchorPoint=V(.5,.5)
    f.Rotation=math.deg(math.atan2(dy,dx))
    return f
end
local paths={
    Shop={{2,3,5,3,8,16,19,16,22,7,6,7},{9,19,10,19,10,21,9,21,9,19},{17,19,18,19,18,21,17,21,17,19}},
    Misc={{3,6,8,6},{13,6,21,6},{8,4,13,4,13,8,8,8,8,4},{3,17,13,17},{18,17,21,17},{13,15,18,15,18,19,13,19,13,15}},
    Home={{2,10,12,2,22,10,21,10,21,21,15,21,15,14,9,14,9,21,3,21,3,10}},
    Player={{4,21,4,18,6,15,10,14,14,14,18,15,20,18,20,21}},
    Visual={{2,12,6,7,12,5,18,7,22,12,18,17,12,19,6,17,2,12}},
    Settings={{3,6,21,6},{3,12,21,12},{3,18,21,18},{9,4,9,8},{16,10,16,14},{7,16,7,20}},
    Farm={{12,21,12,10,15,5,22,3,20,9,16,12,12,12},{12,16,6,14,2,7,9,9,12,16},{6,21,18,21}},
    ESP={{3,9,3,3,9,3},{15,3,21,3,21,9},{21,15,21,21,15,21},{9,21,3,21,3,15}},
    Fruit={{12,8,6,7,3,10,3,14,6,20,9,21,12,20,15,21,18,20,21,14,21,10,18,7,12,8,13,4,18,2,16,6,12,8}},
    minus={{5,12,19,12}},close={{6,6,18,18},{18,6,6,18}},
    plus={{5,12,19,12},{12,5,12,19}},check={{4,12,10,18,20,6}},
}
local function icon(parent,name,pos)
    local base=frame(parent,P(24,24),pos)
    base.AnchorPoint=V(.5,.5)
    local scale=make("UIScale",base,{Scale=.75})
    local parts={}
    for _,points in ipairs(paths[name] or {}) do
        for i=1,#points-2,2 do
            table.insert(parts,line(base,points[i],points[i+1],points[i+2],points[i+3],T.Muted,2))
        end
    end
    local ring
    if name=="Visual" or name=="ESP" or name=="Player" then
        local head=name=="Player"
        ring=border(frame(base,head and P(8,8) or P(6,6),head and P(8,3) or P(9,9),nil,6),T.Muted)
        ring.Thickness=1.8
    end
    return function(color,mobile)
        for _,part in ipairs(parts) do part.BackgroundColor3=color end
        if ring then ring.Color=color end
        scale.Scale=mobile and .875 or .75
    end
end

function Window:Destroy()
    if self.dead or self.destroying then return end
    self.destroying=true

    local function guarded(name,fn)
        if not fn then return end
        local ok,err=pcall(fn)
        if not ok then warn("[SK HUB] Destroy "..name..": "..tostring(err)) end
    end
    guarded("restoreFarmView",self.restoreFarmView)
    guarded("endObservation",self.endObservation)
    guarded("flushOptions",self.flushOptions)
    if self.dirty and self.persist then
        guarded("persist",function() self.persist(true) end)
    end
    guarded("cleanupHunt",self.cleanupHunt)
    guarded("clearMisc",self.clearMisc)
    self.dead=true
    guarded("clearUtilities",self.clearUtilities)
    guarded("clearMovement",self.clearMovement)
    guarded("clearESP",self.clearESP)
    if self.questTween then
        guarded("questTween",function() self.questTween:Cancel() end)
    end
    if shared.SK_HUB_Window==self then shared.SK_HUB_Window=nil end
    for _,connection in ipairs(self.events) do
        pcall(function() connection:Disconnect() end)
    end
    for tween in pairs(table.clone(self.tweens)) do
        pcall(function() tween:Cancel() end)
    end
    table.clear(self.events)
    table.clear(self.tweens)
    self.dragging=nil
    self.menu=nil
    self.capture=nil
    if not self.removing then
        pcall(function() self.gui:Destroy() end)
    end
end

local notices={
    success={"Sucesso","62DEB1","078768"},
    warning={"Aviso","FFC466","B56B00"},
    error={"Erro","FF707B","D33552"},
}
local lifetime=4.5
local function styleNotice(w,n)
    local info=notices[n.kind]
    local accent=hex(info[2])
    local bg=hex("0D1117")
    n.card.BackgroundColor3=T.White
    n.tint.Color=ColorSequence.new(bg:Lerp(accent,.09),bg)
    n.edge.Color=T.Line
    n.badge.BackgroundColor3=bg:Lerp(accent,.15)
    n.title.TextColor3=T.White
    n.body.TextColor3=hex("CDD3DC")
    n.cross(n.body.TextColor3,false)
    n.bar.BackgroundColor3=accent
    for k,group in pairs(n.symbols) do
        group.Visible=n.kind==k
        for _,part in ipairs(n.segments[k]) do part.BackgroundColor3=accent end
    end
end
function Window:refreshNotices()
    for _,n in ipairs(self.alerts) do styleNotice(self,n) end
end
local function positionNotices(w)
    local offset=16
    for i=#w.alerts,1,-1 do
        local n=w.alerts[i]
        if not n.leaving then w:animate(n.card,{Position=U(1,-16,1,-offset)},T.Toast) end
        offset+=n.height+9
    end
end
local function dismiss(w,n)
    local i=table.find(w.alerts,n)
    if not i or n.leaving then return end
    n.leaving=true
    local serial=n.serial
    w:animate(n.card,{Position=U(1,335,1,n.card.Position.Y.Offset)},.18,function()
        if serial~=n.serial then return end
        local index=table.find(w.alerts,n)
        if index then table.remove(w.alerts,index) end
        n.card.Visible=false
        n.leaving=false
        n.hover=false
        positionNotices(w)
    end)
end
local function initNotices(w)
    w.alerts={}
    w.slots={}
    local drawings={
        success={{5,12,10,17},{10,17,19,7}},
        warning={{12,3,22,20},{22,20,2,20},{2,20,12,3},{12,9,12,13},{12,16,12,16.5}},
        error={{7,7,17,17},{17,7,7,17}},
    }
    for index=1,3 do
        local n={serial=0,segments={},symbols={}}
        w.slots[index]=n
        local card=frame(w.root,U(1,-32,0,72),U(1,-16,1,-16),T.White,14)
        n.card=card
        card.Name="Notification"..index
        card.Visible=false
        card.Active=true
        card.AnchorPoint=V(1,1)
        card.ZIndex=20
        make("UISizeConstraint",card,{MaxSize=V(320,240)})
        n.edge=border(card,T.Line)
        n.tint=gradient(card,T.White,T.White,15)
        n.badge=frame(card,P(36,36),U(0,14,.5,-19),T.White,12)
        for id,pathsForIcon in pairs(drawings) do
            local group=frame(n.badge,P(24,24),P(6,6))
            n.symbols[id]=group
            n.segments[id]={}
            for _,coords in ipairs(pathsForIcon) do
                table.insert(n.segments[id],line(group,coords[1],coords[2],coords[3],coords[4],T.White,2))
            end
        end
        n.title=text(card,"",U(1,-107,0,19),P(62,13),14,true,T.White)
        n.body=text(card,"",U(1,-107,1,-41),P(62,33),12,false,hex("CDD3DC"))
        n.body.TextYAlignment=Enum.TextYAlignment.Top
        n.body.TextWrapped=true
        n.body.TextTruncate=Enum.TextTruncate.AtEnd
        n.title.AutoLocalize=false
        n.body.AutoLocalize=false
        n.close=make("TextButton",card,{BackgroundTransparency=1,Text="",Size=P(42,44),
            Position=U(1,-43,.5,-22),AutoButtonColor=false})
        n.cross=icon(n.close,"close",U(.5,0,.5,0))
        local track=frame(card,U(1,-18,0,3),U(0,9,1,-3))
        n.bar=frame(track,full,nil,T.White,2)
        w:on(n.close.Activated,function() dismiss(w,n) end)
        w:on(card.MouseEnter,function() n.hover=not UIS.TouchEnabled or UIS.MouseEnabled end)
        w:on(card.MouseLeave,function() n.hover=false end)
    end
    w:on(RunService.Heartbeat,function(dt)
        if #w.alerts==0 then return end
        for i=#w.alerts,1,-1 do
            local n=w.alerts[i]
            if not n.leaving and not n.hover then
                n.remaining=math.max(0,n.remaining-dt)
                n.bar.Size=U(n.remaining/lifetime,0,1,0)
                if n.remaining<=0 then dismiss(w,n) end
            end
        end
    end)
end
function Window:Notify(kind,message)
    if self.dead then return end
    kind=notices[kind] and kind or "warning"
    if self.noticeFilter and self.noticeFilter[kind]==false then return end
    local title=notices[kind][1]
    local body=tostring(message or ""):gsub("^"..title.." *• *","")
    local n
    for _,slot in ipairs(self.slots) do
        if not slot.card.Visible then n=slot; break end
    end
    if not n then
        local reuse=1
        for i,v in ipairs(self.alerts) do if v.leaving then reuse=i; break end end
        n=table.remove(self.alerts,reuse)
    end
    n.serial+=1
    n.remaining=lifetime
    n.hover=false
    n.leaving=false
    n.kind=kind
    n.title.Text=title
    n.body.Text=body
    local width=math.max(80,math.min(self.root.AbsoluteSize.X-32,320)-107)
    local bounds=game:GetService("TextService"):GetTextSize(body,12,T.Font,V(width,180))
    n.height=math.clamp(54+bounds.Y,72,220)
    n.card.Size=U(1,-32,0,n.height)
    n.bar.Size=full
    n.card.Position=U(1,20,1,-16)
    n.card.Visible=true
    table.insert(self.alerts,n)
    styleNotice(self,n)
    positionNotices(self)
end

local storageKey="SK_HUB_"..tostring(Players.LocalPlayer.UserId).."_"..tostring(game.GameId~=0 and game.GameId or game.PlaceId)
local function loadPosition(id)
    local key=storageKey.."_"..id
    local raw=shared[key]
    if type(readfile)=="function" then
        local ok,data=pcall(readfile,key..".txt")

        if ok and type(data)=="string" and data~="" then raw=data end
    end
    if type(raw)~="string" or raw=="" or #raw>64 then return nil end
    local a,b=raw:match("^([%d.]+),([%d.]+)$")
    local x,y=tonumber(a),tonumber(b)
    if x and y and x>=0 and x<=1 and y>=0 and y<=1 then return V(x,y) end
    return nil
end
function Window:savePosition(id,x,y,width,height)
    local size=self.root.AbsoluteSize
    local prev=self[id] or V(.5,.5)
    local rx=size.X>width and math.clamp(x/(size.X-width),0,1) or prev.X
    local ry=size.Y>height and math.clamp(y/(size.Y-height),0,1) or prev.Y
    self[id]=V(rx,ry)
    local key=storageKey.."_"..id
    local data=string.format("%.10f,%.10f",rx,ry)
    self:storeData(key,data)
end
function Window:storeData(key,data)
    shared[key]=data

    pcall(function()
        if type(getgenv)=="function" then getgenv()[key]=data end
    end)
    local saved=false
    if type(writefile)=="function" and type(readfile)=="function" then
        saved=pcall(function()
            writefile(key..".txt",data)
            assert(readfile(key..".txt")==data)
        end)
    end
    if not saved and not self.storageWarning then
        self.storageWarning=true
        self:Notify("warning","Salvo apenas nesta sessão.")
    end
end
function Window:place(x,y)
    local dim=self.root.AbsoluteSize
    local size=self.baseSize*self.scale.Scale
    self.pos=V(math.clamp(x,0,math.max(0,dim.X-size.X)),math.clamp(y,0,math.max(0,dim.Y-size.Y)))
    self.shell.Position=P(self.pos.X,self.pos.Y)
end
function Window:fit()
    local size=self.root.AbsoluteSize
    if size.X<30 or size.Y<30 then return end
    self:closeMenu()
    local mobile=size.X<630 or size.Y<470 or (UIS.TouchEnabled and size.X<=960)
    self.mobile=mobile
    local k=math.min(self.zoom,(size.X-12)/T.Width,(size.Y-12)/T.Height)
    local width,height=T.Width,T.Height
    if mobile then
        k=math.min(math.max(.95,self.zoom),(size.X-12)/300,(size.Y-12)/240)
        width=math.min(720,math.floor((size.X-12)/k))
        height=math.min(900,math.floor((size.Y-12)/k))
    end
    self.baseSize=V(width,height)
    self.shell.Size=P(width,height)
    self.scale.Scale=k
    local spot=self.windowPos or V(.5,.5)
    self:place((size.X-width*k)*spot.X,(size.Y-height*k)*spot.Y)
    for _,fn in ipairs(self.layouts) do fn(mobile) end
end
function Window:visible(show,closing)
    if self.busy or self.dead then return end
    self:closeMenu()
    if not show then self:closePopups() end
    self.modal.Visible=false
    if self.capture then self.capture:Set(self.capture:Get(),true) end
    self.busy=true
    self.floating.Visible=false
    self.shell.Visible=true
    if show then self.motion.Scale=.90 end
    self:animate(self.motion,{Scale=show and 1 or .9},show and T.Open or T.Switch,function()
        self.busy=false
        if closing then self:Destroy(); return end
        self.shell.Visible=show
        self.floating.Visible=not show
    end)
end
