    local util=home:CreateSection("Utilidades")
    local function toggle(id,title,fn,default)
        local c=util:AddToggle(title,default==true,fn)
        extraOptions[id]=c
        return c
    end

    do
        local box=frame(hub.gui,P(238,150),P(18,90),hex("07090D"),12)
        box.BackgroundTransparency=0.08
        box.Active=true
        box.ZIndex=50
        border(box,hex("223047"))
        local bar=frame(box,U(1,0,0,3),nil,T.White,0)
        bar.ZIndex=51
        local barGrad=accentGradient(bar,0)
        hub:theme(function(a) local x,y=accentPair(a) barGrad.Color=ColorSequence.new(x,y) end)
        local logo=frame(box,P(23,23),P(10,10),T.White,7)
        logo.ZIndex=51
        accentGradient(logo,45)
        local lg=text(logo,"SK",full,nil,10,true,T.White,true) lg.ZIndex=52
        local ttl=text(box,"SK HUB • STATUS",P(150,16),P(40,13),11,true) ttl.ZIndex=51
        local dot=text(box,"●",P(16,16),U(1,-24,0,12),11,true,T.Good) dot.ZIndex=51
        local act=text(box,"Parado",U(1,-20,0,20),P(10,38),14,true) act.ZIndex=51
        act.TextTruncate=Enum.TextTruncate.AtEnd
        local det=text(box,"Nenhuma automação ligada",U(1,-20,0,30),P(10,58),11,false,T.Muted) det.ZIndex=51
        det.TextWrapped=true det.TextYAlignment=Enum.TextYAlignment.Top
        local cells={}
        for i,label in ipairs({"LEVEL","RAÇA","BELI","FRAGMENTOS"}) do
            local x=(i-1)%2 local y=math.floor((i-1)/2)
            local cell=frame(box,U(.5,-1,0,27),U(x*.5,0,0,92+y*28),hex("090D14"),0)
            cell.ZIndex=51
            local k=text(cell,label,U(1,-16,0,11),P(10,3),9,false,T.Muted) k.ZIndex=52
            local v=text(cell,"—",U(1,-16,0,14),P(10,13),12,true) v.ZIndex=52
            v.TextTruncate=Enum.TextTruncate.AtEnd
            cells[i]=v
        end

        local dragging,offset=nil,nil
        local UIS=game:GetService("UserInputService")
        hub:on(box.InputBegan,function(input)
            if input.UserInputType==Enum.UserInputType.MouseButton1
                or input.UserInputType==Enum.UserInputType.Touch then
                dragging=input
                offset=Vector2.new(input.Position.X-box.AbsolutePosition.X,
                    input.Position.Y-box.AbsolutePosition.Y)
            end
        end)
        hub:on(UIS.InputChanged,function(input)
            if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement
                or input.UserInputType==Enum.UserInputType.Touch) then
                box.Position=UDim2.fromOffset(input.Position.X-offset.X,
                    input.Position.Y-offset.Y)
            end
        end)
        hub:on(UIS.InputEnded,function(input)
            if input==dragging then dragging=nil end
        end)
        local startBeli,startFrag
        local function fmt(n)
            n=math.floor(tonumber(n) or 0)
            local sign=n<0 and "-" or ""
            local t=tostring(math.abs(n)):reverse():gsub("(%d%d%d)","%1."):reverse()
            return sign..t:gsub("^%.","")
        end
        local function activity()
            local raceOn=(extraOptions.RaceV2 and extraOptions.RaceV2:Get() and "V2")
                or (extraOptions.RaceV3 and extraOptions.RaceV3:Get() and "V3")
            if raceOn then
                return "Farmando raça "..raceOn,
                    hub.raceInfo and tostring(hub.raceInfo:Get()) or ""
            end
            if extraOptions.ChestFarm and extraOptions.ChestFarm:Get() then
                return "Farmando baús","Farm de baú ativo"
            end
            if demo and demo.AutoFarmLevel then
                local mode=hub.farmModeChoice and hub.farmModeChoice:Get() or "Level"
                local detail=hub.questStatus and tostring(hub.questStatus:Get()) or ""
                if mode~="Level" and hub.farmTargetInfo then
                    detail=tostring(hub.farmTargetInfo:Get())
                end
                return "Farmando "..mode:lower(),detail
            end
            if hub.seaTrip then return "Em viagem","Missão especial em andamento" end
            return "Parado","Nenhuma automação ligada"
        end
        task.spawn(function()
            while not hub.dead do
                if box.Visible then
                    local ok,err=pcall(function()
                        local a,d=activity()
                        act.Text=a det.Text=d
                        local data=me:FindFirstChild("Data")
                        local function val(name)
                            local v=data and data:FindFirstChild(name)
                            return v and v.Value
                        end
                        local beli,frag=val("Beli"),val("Fragments")
                        startBeli=startBeli or beli startFrag=startFrag or frag
                        cells[1].Text=fmt(val("Level") or 0)
                        cells[2].Text=tostring(val("Race") or "—")
                        cells[3].Text=fmt(beli or 0)
                            ..(beli and startBeli and beli>startBeli
                                and "  +"..fmt(beli-startBeli) or "")
                        cells[4].Text=fmt(frag or 0)
                            ..(frag and startFrag and frag>startFrag
                                and "  +"..fmt(frag-startFrag) or "")
                    end)
                    if not ok then warn("SK StatusHUD",err) end
                end
                task.wait(0.5)
            end
        end)
        box.Visible=true
        toggle("StatusHud","Status do script",function(on)
            box.Visible=on==true
        end,true)
        util:AddParagraph("Mostra o que o hub está fazendo agora, com ganhos da sessão. Arrasta pra mover.")
    end
