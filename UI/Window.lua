function Library:CreateWindow()
    local previous=shared.SK_HUB_Window
    if type(previous)=="table" and previous.Destroy then

        if previous.snapshotOptions then
            local okSnap,snap=pcall(previous.snapshotOptions)
            if okSnap and type(snap)=="string" and snap~="" then
                shared.SK_HUB_PreviousOptions=snap
                pcall(function()
                    if type(getgenv)=="function" then
                        getgenv().SK_HUB_PreviousOptions=snap
                    end
                end)
            end
        end
        if previous.flushOptions then pcall(previous.flushOptions) end
        previous:Destroy()
    end
    local old=playerGui:FindFirstChild("SK_HUB")
    if old then
        local shutdown=old:FindFirstChild("Shutdown")
        if shutdown and shutdown:IsA("BindableEvent") then shutdown:Fire() end
        if old.Parent then old:Destroy() end
    end
    local w=setmetatable({events={},tweens={},layouts={},painters={},tabs={},zoom=1,searchIndex={},
        accent=T.Teal,accentName="HEX",key=Enum.KeyCode.RightControl,baseSize=V(T.Width,T.Height),pos=V(0,0)},Window)
    table.clear(bindings)
    setPalette(classic)
    w.skin=skins[classic]
    local gui=make("ScreenGui",playerGui,{Name="SK_HUB",ResetOnSpawn=false,DisplayOrder=100,
        ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
    w.windowPos=loadPosition("windowPos")
    w.iconPos=loadPosition("iconPos")
    w.gui=gui
    shared.SK_HUB_Window=w
    w:on(make("BindableEvent",gui,{Name="Shutdown"}).Event,function() w:Destroy() end)
    w:on(gui.Destroying,function() w.removing=true; w:Destroy() end)

    local ok, destroying = pcall(function()
        return script and script.Destroying
    end)
    if ok and typeof(destroying) == "RBXScriptSignal" then
        w:on(destroying, function() w:Destroy() end)
    end
    local root=frame(gui,full)
    w.root=root
    local shell=frame(root,P(T.Width,T.Height))
    w.shell=shell
    w.scale=make("UIScale",shell)
    local holder=frame(shell,full,U(.5,0,.5,0))
    holder.AnchorPoint=V(.5,.5)
    w.motion=make("UIScale",holder)
    local panel=frame(holder,full,nil,T.White,T.Radius)
    panel.ClipsDescendants=true
    w.panel=panel
    w.cards={}
    w.dust=frame(panel,U(1,-28,1,-28),P(14,14))
    w.dust.Visible=false
    panel.Active=true
    w.rim=border(panel,T.Line)
    w.glass=gradient(panel,hex("0B0F16"),hex("06080C"),90)
    local header=frame(panel,U(1,0,0,T.Header))
    w.header=header
    frame(header,U(1,0,0,1),U(0,0,1,-1),T.Line)
    local accentLine=frame(header,U(1,0,0,2),U(0,0,1,-2),T.White)
    local accentLineGradient=accentGradient(accentLine,0)
    w:theme(function(a)
        local x,y=accentPair(a)
        accentLineGradient.Color=ColorSequence.new(x,y)
    end)
    local logo=frame(header,P(38,38),P(14,9),T.White,11)
    local logoGradient=accentGradient(logo,45)
    local monogram=text(logo,"SK",full,nil,16,true,T.White,true)
    monogram.Font=Enum.Font.GothamBlack
    local title=text(header,"SK HUB",P(90,24),P(62,8),17,true)
    local version=frame(header,P(168,18),P(62,32),T.Panel2,9)
    border(version,T.Line)
    text(version,"Aurora Premium Black",full,nil,11,true,T.Muted,true)
    local moved=false
    w.iconW,w.iconH=54,50
    w.floating=button(w,root,"",P(54,50),U(0,22,1,-72),function() if not moved then w:visible(true) end end,"custom")
    w.floating.BackgroundColor3=T.White
    w.floating.BackgroundTransparency=0
    round(w.floating,25)
    w.floatingGradient=accentGradient(w.floating,45)
    w.floatingLabel=text(w.floating,"SK",full,nil,17,true,T.White,true)
    w.floatingLabel.Font=Enum.Font.GothamBlack
    w.floating.Visible=false
    w:theme(function(a)
        local x,y=accentPair(a)
        logoGradient.Color=ColorSequence.new(x,y)
        w.floatingGradient.Color=ColorSequence.new(x,y)
    end)
    local modal=make("TextButton",panel,{Size=full,Text="",AutoButtonColor=false,BackgroundColor3=hex("050509")})
    round(modal,T.Radius)
    modal.BackgroundTransparency=.45
    modal.Visible=false
    modal.ZIndex=9
    modal.Active=true
    w.modal=modal
    local dialog=frame(modal,U(1,-20,0,140),U(.5,0,.5,0),T.Panel2,14)
    dialog.AnchorPoint=V(.5,.5)
    make("UISizeConstraint",dialog,{MaxSize=V(300,140)})
    border(dialog,T.Line)
    text(dialog,"Fechar o SK HUB?",U(1,-40,0,24),P(20,14),16,true)
    local desc=text(dialog,"Você pode reabrir o hub depois.",U(1,-40,0,33),P(20,39),12,false,T.Muted)
    desc.TextWrapped=true
    button(w,dialog,"Cancelar",P(92,38),P(20,84),function() modal.Visible=false end)
    button(w,dialog,"Fechar",P(92,38),U(1,-112,0,84),function() w:visible(false,true) end,"fill")

    local downX,downY,baseX,baseY
    local function placeIcon(x,y)
        local size=root.AbsoluteSize
        w.floating.Position=P(math.clamp(x,0,math.max(0,size.X-w.iconW)),
            math.clamp(y,0,math.max(0,size.Y-w.iconH)))
    end
    w:drag(w.floating,function(p)
        local dx,dy=p.X-downX,p.Y-downY
        if not moved and dx*dx+dy*dy<36 then return end
        moved=true
        placeIcon(baseX+dx,baseY+dy)
    end,function()
        if moved then
            local pos=w.floating.Position
            w:savePosition("iconPos",pos.X.Offset,pos.Y.Offset,w.iconW,w.iconH)
        end
    end,function(p)
        if w.busy or not w.floating.Visible then return false end
        moved=false
        downX,downY=p.X,p.Y
        local pos=w.floating.Position
        baseX=root.AbsoluteSize.X*pos.X.Scale+pos.X.Offset
        baseY=root.AbsoluteSize.Y*pos.Y.Scale+pos.Y.Offset
        return true
    end)
    local function restoreIcon()
        local pos=w.iconPos
        if pos then placeIcon((root.AbsoluteSize.X-w.iconW)*pos.X,(root.AbsoluteSize.Y-w.iconH)*pos.Y) end
    end
    w.restoreIcon=function()
        if w.iconPos then restoreIcon() else w.floating.Position=U(0,22,1,-w.iconH-22) end
    end
    restoreIcon()
    w:on(root:GetPropertyChangedSignal("AbsoluteSize"),restoreIcon)
    local function cancelCapture()
        if w.capture then w.capture:Set(w.capture:Get(),true) end
    end
    local searchBox=input(header,"Buscar opção…",P(244,34),U(1,-509,0,11))
    round(searchBox,17)
    pad(searchBox,14,0)
    w.searchBox=searchBox

    local gearMenu=auto(frame(panel,P(180,0),U(1,-259,0,T.Header+6),T.Panel2,12))
    gearMenu.Visible=false
    gearMenu.ZIndex=50
    border(gearMenu,T.Line)
    stack(gearMenu,2)
    pad(gearMenu,6,6)
    for order,name in ipairs({"Mundo","Visual","Ajustes"}) do
        local gb=button(w,gearMenu,"  "..name,U(1,0,0,36),nil,function()
            gearMenu.Visible=false
            for _,tab in ipairs(w.tabs) do
                if tab.title==name then w:Select(tab) break end
            end
        end,"custom")
        gb.BackgroundTransparency=0
        gb.BackgroundColor3=T.Panel
        gb.TextXAlignment=Enum.TextXAlignment.Left
        gb.LayoutOrder=order
        gb.ZIndex=51
    end
    local gearBtn=button(w,header,"⚙",P(40,34),U(1,-212,0,11),function()
        gearMenu.Visible=not gearMenu.Visible
    end)
    gearBtn.TextSize=18
    w.gearBtn=gearBtn
    w.gearMenu=gearMenu
    local blackBtn=button(w,header,"Preto",P(58,34),U(1,-152,0,11),function()
        w:Notify("success","Aurora Premium Black — visual preto ativo.")
    end)
    local mini=button(w,header,"–",P(40,34),U(1,-88,0,11),function()
        cancelCapture(); w:visible(false)
    end)
    local exit=button(w,header,"×",P(40,34),U(1,-42,0,11),function()
        cancelCapture()
        w:closeMenu()
        modal.Visible=true
        dialog.Position=U(.5,0,.5,7)
        w:animate(dialog,{Position=U(.5,0,.5,0)},T.Slide)
    end)

    local searchResults=auto(frame(panel,P(300,0),U(1,-491,0,T.Header+6),T.Panel2,12))
    searchResults.Visible=false
    searchResults.ZIndex=50
    border(searchResults,T.Line)
    stack(searchResults,2)
    pad(searchResults,6,6)
    w.searchResults=searchResults
    local function clearSearch()
        for _,child in ipairs(searchResults:GetChildren()) do
            if child:IsA("TextButton") then child:Destroy() end
        end
    end
    w:on(searchBox:GetPropertyChangedSignal("Text"),function()
        clearSearch()
        local query=fold(searchBox.Text)
        if query=="" then searchResults.Visible=false return end
        local shown=0
        for _,entry in ipairs(w.searchIndex) do
            if shown>=8 then break end
            if string.find(entry.folded or fold(entry.name),query,1,true) then
                shown+=1
                local b=button(w,searchResults,"  "..entry.name.."  •  "..(entry.tab.title or entry.tab.name),
                    U(1,0,0,34),nil,function()
                        searchResults.Visible=false
                        searchBox.Text=""
                        searchBox:ReleaseFocus()
                        w:Select(entry.tab)
                        task.defer(function()
                            if w.dead then return end
                            local page=entry.tab.page
                            local y=(entry.row.AbsolutePosition.Y-page.AbsolutePosition.Y)/w.scale.Scale
                                +page.CanvasPosition.Y-24
                            page.CanvasPosition=V(0,math.max(0,y))
                            local flash=border(entry.row,w.accent)
                            flash.Thickness=2
                            task.delay(1.4,function() flash:Destroy() end)
                        end)
                    end,"custom")
                b.BackgroundTransparency=0
                b.BackgroundColor3=T.Panel
                b.TextXAlignment=Enum.TextXAlignment.Left
                b.LayoutOrder=shown
                b.ZIndex=51
            end
        end
        searchResults.Visible=shown>0
    end)
    local origin,offset
    w:drag(header,function(p)
        w:place(origin.X+p.X-offset.X,origin.Y+p.Y-offset.Y)
    end,function()
        local size=w.baseSize*w.scale.Scale
        w:savePosition("windowPos",w.pos.X,w.pos.Y,size.X,size.Y)
    end,function(p)
        if inside(mini,p) or inside(exit,p) or inside(blackBtn,p) or inside(gearBtn,p) or inside(searchBox,p) or w.busy then return false end
        origin,offset=w.pos,p
        w:closeMenu()
        return true
    end)
    local side=frame(panel,U(0,T.Sidebar,1,-(T.Header+T.Footer)),P(0,T.Header))
    w.side=side
    frame(side,U(0,1,1,0),U(1,-1,0,0),T.Line)
    local nav=make("ScrollingFrame",side,{Size=U(1,-2,1,0),BackgroundTransparency=1,
        BorderSizePixel=0,ScrollBarThickness=0,CanvasSize=P(0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y})
    w.nav=nav
    local navPad=make("UIPadding",nav)
    local navList=stack(nav,5)
    local content=frame(panel,U(1,-T.Sidebar,1,-(T.Header+T.Footer)),P(T.Sidebar,T.Header))
    w.content=content

    local footer=frame(panel,U(1,0,0,T.Footer),U(0,0,1,-T.Footer))
    w.footer=footer
    frame(footer,U(1,0,0,1),nil,T.Line)
    local footerLabel=text(footer,SK_HUB_VERSION.."  •  Aurora Premium Black",P(260,1),P(16,0),12,false,T.Muted)
    footerLabel.Size=U(0,260,1,0)
    local stopAll=button(w,footer,"Desligar todas as automações",P(300,34),U(1,-316,0,7),function()
        if w.stopAll then w.stopAll() end
    end,"custom")
    stopAll.BackgroundTransparency=0
    stopAll.BackgroundColor3=hex("2A1218")
    stopAll.TextColor3=T.Error
    round(stopAll,17)
    local stopEdge=border(stopAll,T.Error)
    stopEdge.Transparency=.45
    w:on(stopAll.MouseEnter,function() stopAll.BackgroundColor3=hex("3A1620") end)
    w:on(stopAll.MouseLeave,function() stopAll.BackgroundColor3=hex("2A1218") end)
    w.stopAllButton=stopAll
    w.footerLabel=footerLabel
    w:layout(function(m)
        local width=m and 60 or T.Sidebar
        nav.CanvasPosition=V(0,0)
        side.Size=U(0,width,1,-(T.Header+T.Footer))
        content.Size=U(1,-width,1,-(T.Header+T.Footer))
        content.Position=P(width,T.Header)
        logo.Position=P(m and 8 or 14,9)
        title.Position=P(m and 54 or 62,8)
        version.Position=P(m and 54 or 62,32)
        version.Visible=not m
        searchBox.Visible=not m

        gearBtn.Visible=true
        gearBtn.Position=m and U(1,-132,0,11) or U(1,-212,0,11)
        gearMenu.Position=m and U(1,-192,0,T.Header+6) or U(1,-259,0,T.Header+6)
        blackBtn.Visible=not m
        if m then searchResults.Visible=false end
        footerLabel.Visible=not m
        stopAll.Size=m and U(1,-24,0,34) or P(300,34)
        stopAll.Position=m and P(12,7) or U(1,-316,0,7)
        navPad.PaddingLeft=UDim.new(0,m and 6 or 10)
        navPad.PaddingRight=navPad.PaddingLeft
        navPad.PaddingTop=UDim.new(0,m and 6 or 14)
        navPad.PaddingBottom=UDim.new(0,10)
    end)
    initNotices(w)
    w:on(UIS.InputBegan,function(i,processed)
        if pointer(i) then
            if w.menu then
                for _,a in ipairs(w.menu.areas) do if inside(a,i.Position) then return end end
                w:closeMenu()
            end

            if gearMenu.Visible and not inside(gearMenu,i.Position)
                and not inside(gearBtn,i.Position) then
                gearMenu.Visible=false
            end
            if searchResults.Visible and not inside(searchResults,i.Position)
                and not inside(searchBox,i.Position) then
                searchResults.Visible=false
            end
        end
        if i.UserInputType~=Enum.UserInputType.Keyboard then return end

        if i.KeyCode==Enum.KeyCode.Escape then
            cancelCapture(); w:closeMenu(); modal.Visible=false; searchResults.Visible=false; gearMenu.Visible=false; return
        end
        if UIS:GetFocusedTextBox() then return end
        if processed or modal.Visible then return end
        if w.capture then w.capture:Set(i.KeyCode)
        elseif i.KeyCode==w.key then w:visible(not shell.Visible) end
    end)
    w:on(UIS.InputChanged,function(i)
        local d=w.dragging
        if d and (i==d.input or (d.input.UserInputType==Enum.UserInputType.MouseButton1
            and i.UserInputType==Enum.UserInputType.MouseMovement)) then d.move(i.Position) end
    end)
    local function release()
        local d=w.dragging
        if not d then return end
        w.dragging=nil
        if d.scroll then d.scroll.ScrollingEnabled=true end
        if d.finish then d.finish() end
        if w.flushOptions then w.flushOptions() end
        if w.dirty and w.persist then w.persist(true) end
    end
    w:on(UIS.InputEnded,function(i) if w.dragging and i==w.dragging.input then release() end end)
    w:on(UIS.WindowFocusReleased,release)
    w:on(root:GetPropertyChangedSignal("AbsoluteSize"),function() w:fit() end)
    w:fit()
    w:visible(true)
    return w
end

function Window:Select(tab)
    self:closeMenu()
    self:closePopups()
    if self.capture then self.capture:Set(self.capture:Get(),true) end
    self.current=tab
    for _,entry in ipairs(self.tabs) do
        entry.page.Visible=entry==tab
        entry.paint(self.accent)
    end
    tab.page.CanvasPosition=V(0,0)
    tab.page.Position=P(0,7)
    self:animate(tab.page,{Position=P(0,0)},T.Switch)
end
function Window:CreateTab(name,title)
    title=title or name
    local w=self
    local tab=setmetatable({w=w,name=name,title=title,count=0},Tab)
    table.insert(w.tabs,tab)
    local b=button(w,w.nav,"",U(1,0,0,40),nil,function() w:Select(tab) end,"custom")
    b.Name=name
    tab.navButton=b
    if title=="Mundo" or title=="Visual" or title=="Ajustes" then b.Visible=false end
    b.LayoutOrder=#w.tabs
    round(b,11)
    local btnGradient=accentGradient(b,0)
    btnGradient.Enabled=false
    local dot=frame(b,P(8,8),P(12,16),T.Off,4)
    local label=text(b,title,U(1,-64,1,0),P(28,0),13,true,T.Muted)
    label.AutoLocalize=false
    local pill=frame(b,P(30,18),U(1,-38,.5,-9),T.Panel2,9)
    border(pill,T.Line)
    local countLabel=text(pill,"0",full,nil,11,true,T.Muted,true)
    tab.countLabel=countLabel
    local page=make("ScrollingFrame",w.content,{Name=name,Size=full,BackgroundTransparency=1,
        ScrollBarThickness=4,ScrollBarImageColor3=T.Off,BorderSizePixel=0,
        AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=P(0,0),Visible=false})
    tab.page=page
    local body=auto(frame(page,U(1,-28,0,0),P(14,14)))
    stack(body,16)
    tab.body=body
    local heading=text(body,title,U(1,0,0,30),nil,19,true)
    heading.AutoLocalize=false
    heading.TextYAlignment=Enum.TextYAlignment.Top
    local bottom=frame(body,U(1,0,0,20))
    bottom.LayoutOrder=10000
    local over=false
    function tab.paint(a)
        local selected=w.current==tab
        local x,y=accentPair(a)
        btnGradient.Color=ColorSequence.new(x,y)
        btnGradient.Enabled=selected
        dot.BackgroundColor3=selected and T.White or T.Off
        label.TextColor3=selected and T.White or T.Muted
        pill.BackgroundTransparency=selected and .75 or 0
        countLabel.TextColor3=selected and T.White or T.Muted
        b.BackgroundColor3=selected and T.White or T.Panel2
        b.BackgroundTransparency=(selected or over) and 0 or 1
    end
    w:theme(tab.paint)
    w:on(b.MouseEnter,function() over=true; tab.paint(w.accent) end)
    w:on(b.MouseLeave,function() over=false; tab.paint(w.accent) end)
    w:layout(function(m)

        label.Visible=true
        label.Text=m and title:sub(1,2) or title
        label.Position=m and U(.5,-14,.5,2) or P(28,0)
        label.Size=m and P(28,16) or U(1,-64,1,0)
        label.TextXAlignment=m and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
        pill.Visible=not m
        b.Size=U(1,0,0,m and 46 or 40)
        dot.Position=m and U(.5,-4,0,7) or P(12,16)
        body.Size=U(1,m and -20 or -28,0,0)
        body.Position=m and P(10,13) or P(14,14)
        tab.paint(w.accent)
    end)
    if not w.current then w:Select(tab) end
    return tab
end
function Tab:CreateSection(name,plain)
    local w=self.w

    local card=auto(frame(self.body,U(1,0,0,0),nil,T.Panel2,16))
    local edge=border(card,T.Edge)
    edge.Thickness=1.5
    table.insert(w.cards,card)
    local body=auto(frame(card,U(1,0,0,0)))
    stack(body,6)
    if name and name~="" then
        local titleRow=frame(body,U(1,0,0,34))
        local dot=frame(titleRow,P(9,9),P(0,7),T.White,5)
        local dotGradient=accentGradient(dot,45)
        w:theme(function(a)
            local x,y=accentPair(a)
            dotGradient.Color=ColorSequence.new(x,y)
        end)
        local heading=text(titleRow,name,U(1,-20,0,24),P(18,0),15,true)
        heading.AutoLocalize=false
        frame(titleRow,U(1,0,0,1),U(0,0,1,-1),T.Line)
    end
    w:layout(function(m)
        local x=m and 12 or 16
        local y=m and 12 or 14
        body.Position=P(x,y)
        body.Size=U(1,-2*x,0,0)
    end)
    return setmetatable({w=w,tab=self,card=card,body=body,count=0},Section)
end
