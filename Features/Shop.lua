do
    local function setupShop()
    local tab=hub.shopPage
    local catalog={
        {"Habilidades e Hakis",{
            {"Geppo • Skyjump",10000,"BuyHaki","Geppo"},
            {"Buso • Aura",25000,"BuyHaki","Buso"},
            {"Soru • Flash Step",100000,"BuyHaki","Soru"},
            {"Ken • Instinto",750000,"KenTalk","Buy"},
        }},
        {"Estilos de luta",{
            {"Dark Step",150000,"BuyBlackLeg"},{"Electric",500000,"BuyElectro"},
            {"Water Kung Fu",750000,"BuyFishmanKarate"},{"Dragon Breath",0,"BlackbeardReward","DragonClaw",1500},
            {"Superhuman",3000000,"BuySuperhuman"},{"Death Step",2500000,"BuyDeathStep",nil,5000},
            {"Sharkman Karate",2500000,"BuySharkmanKarate",nil,5000},
            {"Electric Claw",3000000,"BuyElectricClaw",nil,5000},{"Dragon Talon",3000000,"BuyDragonTalon",nil,5000},
            {"Godhuman",5000000,"BuyGodhuman",nil,5000},
        }},
        {"Espadas",{
            {"Katana",1000},{"Cutlass",1000},{"Dual Katana",12000},{"Iron Mace",25000},
            {"Triple Katana",60000},{"Pipe",100000},{"Dual-Headed Blade",400000},
            {"Soul Cane",750000},{"Bisento",1000000},
        }},
        {"Armas",{
            {"Slingshot",5000},{"Musket",8000},{"Flintlock",10500},{"Refined Slingshot",30000},
            {"Cannon",100000},{"Kabucha",0,"BlackbeardReward","Slingshot",1500},
        }},
        {"Acessórios",{{"Black Cape",50000},{"Swordsman Hat",150000},{"Tomoe Ring",500000}}},
        {"Outros itens e serviços",{{"Redefinir atributos",0,"BlackbeardReward","Refund",2500}}},
    }
    local busy
    local lastSubmit={}
    local function money(n)
        return (tostring(n):reverse():gsub("(%d%d%d)","%1."):reverse():gsub("^%.",""))
    end
    local function price(item)
        local a=item[2]>0 and money(item[2]).." Beli" or ""
        return a..(item[5] and ((a=="" and "" or " + ")..money(item[5]).." frag.") or "")
    end
    local function balance(key)
        local data=me:FindFirstChild("Data")
        local value=data and data:FindFirstChild(key)
        return value and tonumber(value.Value)
    end
    local aliases={blackleg="darkstep",passosombrio="darkstep",passoescuro="darkstep",pernanegra="darkstep",
        electro="electric",eletrico="electric",fishmankarate="waterkungfu",kungfudaagua="waterkungfu",
        dragonclaw="dragonbreath",soprododragao="dragonbreath",passodamorte="deathstep",
        garraeletrica="electricclaw",superhumano="superhuman",garradodragao="dragontalon"}
    local function key(name)
        if type(name)~="string" then return "" end
        local k=name:lower():gsub("é","e"):gsub("á","a"):gsub("ã","a"):gsub("%W","")
        return aliases[k] or k
    end
    local known={combat=true,melee=true}
    for _,style in ipairs(catalog[2][2]) do known[key(style[1])]=true end
    local function identify(tool)
        local id=key(tool.Name)
        if known[id] and id~="melee" then return id end
        for _,attr in ipairs({"OriginalName","FightingStyle","Style"}) do
            local value=key(tool:GetAttribute(attr))
            if known[value] then return value end
        end
        if id=="melee" or tool.ToolTip=="Melee" then return id end
    end
    function hub.findMelee(wanted)
        local function find(container)
            if not container then return end
            for _,tool in ipairs(container:GetChildren()) do
                if tool:IsA("Tool") then
                    local id=identify(tool)
                    if id and (not wanted or id==wanted) then return tool end
                end
            end
        end
        return find(me.Character) or find(me:FindFirstChildOfClass("Backpack"))
    end
    local function equipStyle(tool,item,token)
        local char=me.Character
        local human=char and char:FindFirstChildOfClass("Humanoid")
        if not human or human.Health<=0 then return "Estilo encontrado. Aguarde o personagem." end
        if tool.Parent~=char then human:EquipTool(tool) end
        for _=1,8 do
            if hub.dead or busy~=token or token.closed or token.cancel then return end
            if tool.Parent==char then
                hub.preferredStyle=key(item[1])
                return "Equipado • "..tool.Name
            end
            task.wait(0.1)
        end
        return "Estilo encontrado, mas não equipado."
    end
    local function buy(item,style,token)
        local owned=style and hub.findMelee(key(item[1]))
        if owned then return equipStyle(owned,item,token) end
        local beli,frag=balance("Beli"),balance("Fragments")
        if not style and ((item[2]>0 and (not beli or beli<item[2])) or (item[5] and (not frag or frag<item[5]))) then
            return "Confira o saldo de Beli e fragmentos."
        end
        local folder=game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
        local remote=folder and folder:FindFirstChild("CommF_")
        if not remote then return "Loja indisponível." end
        local answer
        if item[3]=="BlackbeardReward" then
            remote:InvokeServer(item[3],item[4],"1")
            if hub.dead or busy~=token or token.closed or token.cancel then return end
            answer=remote:InvokeServer(item[3],item[4],"2")
        elseif item[3] then
            if item[4] then answer=remote:InvokeServer(item[3],item[4])
            else answer=remote:InvokeServer(item[3]) end
        else answer=remote:InvokeServer("BuyItem",item[1]) end
        if style then
            for _=1,30 do
                if hub.dead or busy~=token or token.closed or token.cancel then return end
                local received=hub.findMelee(key(item[1]))
                if received then return equipStyle(received,item,token) end
                task.wait(0.2)
            end
            if type(answer)=="string" and answer~="" then return answer:sub(1,100) end
            if (beli and beli<item[2]) or (item[5] and frag and frag<item[5]) then
                return "Sem confirmação. Confira o saldo e os requisitos."
            end
            local b,f=balance("Beli"),balance("Fragments")
            if (beli and b and b<beli) or (frag and f and f<frag) then
                return "Saldo alterado. Confira a mochila antes de repetir."
            end
            local current=hub.findMelee()
            return ("Não confirmado (%s) • Melee: %s • Beli: %s"):format(tostring(answer):sub(1,12),current and current.Name or "ausente",b and money(b) or "?")
        end
        if type(answer)=="string" and answer~="" then return answer:sub(1,120) end
        if answer==false then return "Pedido recusado. Confira os requisitos." end
        for _=1,10 do
            if hub.dead then return end
            local b,f=balance("Beli"),balance("Fragments")
            if (item[2]==0 or (b and b<=beli-item[2])) and (not item[5] or (f and f<=frag-item[5])) then
                return "Débito identificado • "..item[1]
            end
            task.wait(0.2)
        end
        return "Sem confirmação. Confira o inventário, o saldo e os requisitos."
    end
    local teachers={
        BuyBlackLeg={"Dark Step Teacher",CFrame.new(-990.7269897,26.02799988,4025.687012,-0.1429755688,0,0.9897263646,0,1,0,-0.9897263646,0,-0.1429755688)},
        BuyElectro={"Mad Scientist",CFrame.new(-4628.887695,12.12992859,-355.7177734,-0.9910492897,0,0.1334993988,0,1,0,-0.1334993988,0,-0.9910492897)},
        BuyFishmanKarate={"Water Kung-fu Teacher",CFrame.new(61715.23438,52.99867249,871.9291992,-0.9334620237,0,-0.3586772978,0,1,0,0.3586772978,0,-0.9334620237)},
        BuyHaki={"Ability Teacher",CFrame.new(1445.473022,22.28899956,-1404.287964,-0.4566636086,0,-0.8896395564,0,1,0,0.8896395564,0,-0.4566636086)},
        KenTalk={"Instinct Teacher",CFrame.new(-7374.396484,5791.681152,383.1656494,0.8819259405,0,-0.4713879526,0,1,0,0.4713879526,0,0.8819259405)},
    }
    local function locate(entry)
        local folder=workspace:FindFirstChild("NPCs")
        if not folder then return end
        for _,npc in ipairs(folder:GetChildren()) do
            local name=key(npc.Name)
            if name==key(entry[1]) or (entry==teachers.BuyBlackLeg and name=="blacklegteacher") then
                local part=npc:FindFirstChild("HumanoidRootPart") or npc.PrimaryPart or npc:FindFirstChild("Head")
                if part and (part.Position-entry[2].Position).Magnitude<45 then return npc end
            end
        end
    end
    local function submit(item,style,token,valid)

        if not valid() then return "Cancelado." end

        if os.clock()<(lastSubmit[item[1]] or 0) then
            return "Compra recente sem confirmação. Confira a mochila antes de repetir."
        end
        local stamp=os.clock()+20
        lastSubmit[item[1]]=stamp
        local done,ok,answer=false,false,nil
        task.spawn(function()
            if not valid() then
                if lastSubmit[item[1]]==stamp then lastSubmit[item[1]]=nil end
                ok,answer,done=true,"Cancelado.",true
                return
            end
            ok,answer=pcall(buy,item,style,token)
            done=true
        end)
        local deadline=os.clock()+15
        while not done and valid() and os.clock()<deadline do task.wait(0.1) end
        token.closed=not done or not ok
        if not done then return "Sem confirmação. Confira a mochila antes de repetir." end
        return ok and answer or "Erro ao solicitar compra."
    end
    local function journey(token,id,item,style)
        local function progress(msg)
            if not hub.dead and token.info then token.info:Set(msg,true) end
        end
        local entry=teachers[id]
        local char=me.Character
        local human=char and char:FindFirstChildOfClass("Humanoid")
        local root=char and char:FindFirstChild("HumanoidRootPart")
        if hub:seaPlace()~=2753915549 then return "Viagem disponível no 1º Mar." end
        if not human or human.Health<=0 or not root then return "Aguardando personagem." end
        local resume=autoFarmLevel:Get()
        if hub.seaTrip or hub.collectingFruit or hub.teacherTrip or (not resume and (hub.whirlpoolRun or hub.questTween)) then
            return "Outro trajeto em andamento."
        end
        local origin=root.CFrame
        local serial=hub.stopSerial
        hub.teacherTrip=token
        if resume then autoFarmLevel:Set(false,false,true) end
        local run=farmRun
        local function valid()
            return not hub.dead and busy==token and not token.closed and not token.cancel and hub.stopSerial==serial
                and me.Character==char and root.Parent==char and human.Health>0 and run==farmRun
        end
        local function go()
            progress("Indo até "..entry[1])
            local goal=entry[2]*CFrame.new(0,0,-4)
            if not tweenToQuest(root,goal,valid) or not valid() then return "Trajeto interrompido." end
            if id=="BuyHaki" then
                for _=1,20 do
                    if not valid() then return "Cancelado." end
                    if locate(entry) then break end
                    task.wait(0.25)
                end
                if not locate(entry) then return "Ability Teacher indisponível. Compra não enviada." end
            end
            if not valid() then return "Cancelado." end
            if (root.Position-entry[2].Position).Magnitude>9 then return "Professor distante. Pedido cancelado." end
            progress("Solicitando "..item[1])
            local msg=submit(item,style,token,valid)
            if not valid() then return msg end

            if id=="BuyElectro" and valid() and not hub.findMelee(key(item[1])) then
                progress("Procurando nuvem carregada...")

                tweenToQuest(root,CFrame.new(-5300,780,-780),valid)

                local cloud
                for _=1,120 do
                    if not valid() then break end
                    local darkest=0.75
                    for _,obj in ipairs(workspace:GetDescendants()) do
                        if obj:IsA("BasePart") and obj.Name=="cloud" then
                            local bright=(obj.Color.R+obj.Color.G+obj.Color.B)/3
                            if bright<darkest then
                                darkest=bright
                                cloud=obj
                            end
                        end
                    end
                    if cloud then break end
                    task.wait(0.5)
                end
                if not cloud then return msg.." • nuvem carregada não achada" end
                progress("Quebrando a nuvem...")
                local spot=cloud.Position+Vector3.new(0,4,14)
                if not tweenToQuest(root,CFrame.lookAt(spot,cloud.Position),valid) or not valid() then return "Trajeto interrompido." end
                root.CFrame=CFrame.lookAt(root.Position,cloud.Position)
                root.Anchored=true

                local cloudOk,cloudErr=pcall(function()
                local vim=game:GetService("VirtualInputManager")

                local tool=hub.findMelee and nil
                local pack=me:FindFirstChildOfClass("Backpack")
                local meleeNames={"Black Leg","Electric","Water Kung Fu","Dragon Breath","Superhuman","Death Step","Sharkman Karate","Electric Claw","Dragon Talon","Godhuman","Sanguine Art"}
                for _,name in ipairs(meleeNames) do
                    tool=(pack and pack:FindFirstChild(name)) or char:FindFirstChild(name)
                    if tool then break end
                end
                if not tool then tool=char:FindFirstChildOfClass("Tool") or (pack and pack:FindFirstChildOfClass("Tool")) end
                if tool and tool.Parent~=char then human:EquipTool(tool) end
                task.wait(0.4)
                for i=1,24 do
                    if not valid() or not cloud.Parent then break end
                    pcall(function()
                        if tool and tool.Parent==char then
                            local remote=tool:FindFirstChild("LeftClickRemote")
                            if remote then
                                remote:FireServer((cloud.Position-root.Position).Unit,1)
                            else
                                tool:Activate()
                            end
                        end
                        local cam=workspace.CurrentCamera
                        local size=cam and cam.ViewportSize or Vector2.new(1000,800)
                        vim:SendMouseButtonEvent(size.X/2,size.Y/3,0,true,game,0)
                        task.wait(0.05)
                        vim:SendMouseButtonEvent(size.X/2,size.Y/3,0,false,game,0)
                    end)
                    task.wait(0.4)
                end
                end)
                pcall(function() root.Anchored=false end)
                if not cloudOk then warn("SK Electric nuvem",cloudErr) end

                for _=1,10 do
                    local drop
                    for _,obj in ipairs(workspace:GetDescendants()) do
                        if obj:IsA("BasePart") and obj.Name:lower():find("lightning",1,true) then
                            drop=obj
                            break
                        end
                    end
                    if not drop then break end
                    progress("Pegando o raio...")
                    tweenToQuest(root,CFrame.new(drop.Position),valid)
                    task.wait(0.6)
                    if not drop.Parent then break end
                end
                task.wait(0.8)
                if not valid() then return "Cancelado." end
                progress("Voltando ao Mad Scientist...")
                if not tweenToQuest(root,goal,valid) or not valid() then return "Trajeto interrompido." end

                local folder=game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
                local remote=folder and folder:FindFirstChild("CommF_")
                if remote then
                    hub.invokeTimeout(remote,8,"ElectroTalk")
                    task.wait(0.5)
                    hub.invokeTimeout(remote,8,"ElectroTalk","1")
                    task.wait(0.5)
                end
                progress("Solicitando "..item[1])
                msg=submit(item,style,token,valid)
            end
            return msg
        end
        local ok,result=pcall(go)
        local returned=true
        if hub.teacherTrip==token then hub.teacherTrip=nil end

        local msg=ok and result or "Falha no trajeto. Confira o professor."
        if token.cancel or serial~=hub.stopSerial then msg="Viagem cancelada." end
        if not returned then msg=msg.." Retorno interrompido." end
        progress(msg)
        return msg
    end

    local teachersSea2={
        BuyElectro={"Mad Scientist",CFrame.new(-4866.27002,34.677002,-4767.07422,0.211853266,0.15380615,-0.9651227,0.0560744591,0.983998477,0.169123128,0.975691438,-0.0899480134,0.199838668)},
    }
    local function blinkBuy(item,style,token,entry)
        local char=me.Character
        local human=char and char:FindFirstChildOfClass("Humanoid")
        local root=char and char:FindFirstChild("HumanoidRootPart")
        if not human or human.Health<=0 or not root then return "Aguardando personagem." end

        local owned=style and hub.findMelee(key(item[1]))
        if owned then return equipStyle(owned,item,token) end
        local origin=root.CFrame
        local function valid()
            return not hub.dead and busy==token and not token.cancel
                and me.Character==char and root.Parent==char and human.Health>0
        end

        hub.teacherTrip=token
        local msg="Cancelado."
        local ok,err=pcall(function()
            root.CFrame=entry[2]*CFrame.new(0,0,-4)
            root.Anchored=true
            task.wait(0.8)
            if not valid() then return end
            local folder=game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
            local remote=folder and folder:FindFirstChild("CommF_")
            local answer,answered=nil,false
            if remote then
                task.spawn(function()
                    local okCall,res=pcall(function() return remote:InvokeServer(item[3]) end)
                    answer=okCall and res or nil
                    answered=true
                end)
            else
                answered=true
            end

            for _=1,25 do
                if hub.findMelee(key(item[1])) then break end
                if answered and _>5 then break end
                if not valid() then break end
                task.wait(0.2)
            end
            local got=hub.findMelee(key(item[1]))
            msg=got and ("Equipado • "..got.Name)
                or ("Não confirmado ("..tostring(answer)..") • confira a mochila")
            if got and got.Parent~=char and valid() then human:EquipTool(got) end
        end)
        if not ok then
            warn("SK blinkBuy",err)
            msg="Falha na compra • confira a mochila"
        end
        pcall(function() root.Anchored=false end)
        pcall(function() if me.Character==char and root.Parent==char then root.CFrame=origin end end)
        if hub.teacherTrip==token then hub.teacherTrip=nil end
        return msg
    end
    local function order(item,style,token)
        if teachers[item[3]] then
            if hub:seaPlace()==2753915549 then
                return journey(token,item[3],item,style)
            elseif hub:seaPlace()==4442272183 and teachersSea2[item[3]] then
                return blinkBuy(item,style,token,teachersSea2[item[3]])
            end
        end
        return submit(item,style,token,function() return not hub.dead and busy==token end)
    end
    tab:CreateSection("Loja"):AddParagraph("Valores de referência. Algumas compras exigem nível, maestria, materiais ou missões. Estilos de luta usam um toque. Para outros itens, toque duas vezes.")
    for _,group in ipairs(catalog) do
        local sec=tab:CreateSection(group[1])
        local pending,expires
        local style=group[1]=="Estilos de luta"
        local info=sec:AddParagraph(style and "Um toque compra ou reequipa o estilo. A primeira compra gasta o valor indicado." or "Selecione um item.")
        for _,item in ipairs(group[2]) do
            local caption=item[1].."  ·  "..price(item)
            local purchaseButton,last
            purchaseButton=sec:AddButton(caption,function()
                if busy then return hub:Notify("warning","Já existe um pedido em andamento.") end
                if not style and (item~=pending or os.clock()>expires) then
                    pending,expires=item,os.clock()+6
                    info:Set("Confirme em até 6 s • "..caption,true)
                    local id=expires
                    task.delay(6,function()
                        if not hub.dead and expires==id and pending then pending=nil info:Set("Selecione um item.",true) end
                    end)
                    return
                end
                pending=nil
                local token={info=info}
                busy=token
                last=token
                info:Set("Aguardando servidor…",true)
                if style then purchaseButton.Text=item[1].." • aguardando…" end
                local function finish(msg)
                    if busy~=token then return end
                    token.closed=true
                    busy=nil
                    if hub.dead then return end
                    info:Set(msg,true)
                    if style then
                        purchaseButton.Text=item[1].." • "..(#msg>52 and "Ver detalhes acima" or msg)
                        hub:Notify(msg:find("^Equipado") and "success" or "warning",item[1].." • "..msg)
                        task.delay(5,function()
                            if not hub.dead and last==token then purchaseButton.Text=caption end
                        end)
                    end
                end
                task.spawn(function()
                    if hub.dead or busy~=token or token.closed or token.cancel then return end
                    local ok,msg=pcall(order,item,style,token)
                    finish(ok and msg or "Erro no pedido. Confira no jogo.")
                end)
            end)
            if style then purchaseButton.AutoLocalize=false end
            purchaseButton.TextTruncate=Enum.TextTruncate.None
            purchaseButton.TextScaled=true
            make("UITextSizeConstraint",purchaseButton,{MinTextSize=8,MaxTextSize=13})
        end
    end
    local raceSec=tab:CreateSection("Raça")
    local rerollInfo=raceSec:AddParagraph("Roletar raça gasta fragmentos.")

    local rerollBusy=false
    rerollInfo:Set("Um clique roleta uma vez e gasta fragmentos.",true)
    raceSec:AddButton("Roletar raça (fragmentos)",function()
        if rerollBusy or hub.dead then return end
        rerollBusy=true
        task.spawn(function()
            local function dataValue(key)
                local data=me:FindFirstChild("Data")
                local value=data and data:FindFirstChild(key)
                return value and value.Value
            end
            local raceBefore=dataValue("Race")
            local fragBefore=tonumber(dataValue("Fragments"))
            rerollInfo:Set(("Raça • %s • fragmentos: %s • roletando..."):format(
                tostring(raceBefore or "?"),fragBefore and tostring(fragBefore) or "?"),true)
            local folder=game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
            local remote=folder and folder:FindFirstChild("CommF_")
            local ok,answer=false,nil
            if remote then
                ok=pcall(function() remote:InvokeServer("BlackbeardReward","Reroll","1") end)
                if ok and not hub.dead then
                    ok,answer=pcall(function()
                        return remote:InvokeServer("BlackbeardReward","Reroll","2")
                    end)
                end
            end

            local raceAfter,fragAfter
            for _=1,15 do
                if hub.dead then break end
                raceAfter=dataValue("Race")
                fragAfter=tonumber(dataValue("Fragments"))
                if raceAfter~=raceBefore
                    or (fragBefore and fragAfter and fragAfter<fragBefore) then break end
                task.wait(0.2)
            end
            rerollBusy=false
            if hub.dead then return end
            local spent=fragBefore and fragAfter and fragBefore-fragAfter
            if ok and raceAfter and raceAfter~=raceBefore then
                local msg=("Raça • %s → %s"):format(tostring(raceBefore),tostring(raceAfter))
                    ..(spent and spent>0 and (" • -"..spent.." fragmentos") or "")
                rerollInfo:Set(msg,true)
                hub:Notify("success","Raça nova: "..tostring(raceAfter))
            elseif ok and spent and spent>0 then
                rerollInfo:Set(("Raça • %s (mesma) • -%d fragmentos"):format(
                    tostring(raceAfter or raceBefore or "?"),spent),true)
                hub:Notify("warning","Roletou e caiu na mesma raça: "
                    ..tostring(raceAfter or raceBefore or "?"))
            else
                rerollInfo:Set("Raça • roletar não confirmado • confira raça/fragmentos"
                    ..(answer and (" ("..tostring(answer):sub(1,60)..")") or ""),true)
                hub:Notify("warning","Roletar raça não confirmado. Confira antes de repetir.")
            end
        end)
    end)
    local color=tab:CreateSection("Cores de Haki")
    local colorInfo=color:AddParagraph("Compra uma cor quando o vendedor informar o preço escolhido em fragmentos. Desliga após uma tentativa.")
    local choice,revision=nil,0
    local options={["Rara • 1.500 frag."]=1500,["Lendária • 7.500 frag."]=7500}
    choice=color:AddDropdown("Auto comprar cor",{"Desativado","Rara • 1.500 frag.","Lendária • 7.500 frag."},false,"Desativado",function(v)
        revision+=1
        colorInfo:Set(options[v] and "Consultando o vendedor de cores…" or "Desativado.",true)
    end)
    hub.stopColors=function() choice:Set("Desativado") end
    local function watchColor()
        local id=revision
        local cost=options[choice:Get()]
        if not cost or busy then return end
        local folder=game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
        local remote=folder and folder:FindFirstChild("CommF_")
        if not remote then return end
        local offerOk,offer=hub.invokeTimeout(remote,8,"ColorsDealer","1")
        if not offerOk then return end
        if id~=revision or hub.dead or busy then return end
        local amount=type(offer)=="table" and tonumber(offer.Fragments or (offer.Currency=="Fragments" and offer.Price))
        if amount~=cost then return colorInfo:Set("Sem oferta com preço confirmado. Nova consulta em 30 s.",true) end
        local prior=balance("Fragments")
        if not prior or prior<cost then return colorInfo:Set("Saldo de fragmentos insuficiente.",true) end
        choice:Set("Desativado")
        busy=choice

        local sent=hub.invokeTimeout(remote,8,"ColorsDealer","2")
        busy=nil
        task.wait(1)
        if not hub.dead and revision==id+1 then
            local now=balance("Fragments")
            colorInfo:Set(sent and now and now<=prior-cost and "Débito confirmado." or "Compra sem confirmação. Confira no jogo.",true)
        end
    end
    task.spawn(function()
        local last=-1
        local due=0
        while not hub.dead do
            if options[choice:Get()] and (last~=revision or os.clock()>=due) then
                last=revision
                if not pcall(watchColor) then colorInfo:Set("Vendedor indisponível.",true) end
                due=os.clock()+30
            end
            task.wait(1)
        end
    end)
    end
    setupShop()
end
