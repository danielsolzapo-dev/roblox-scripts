local fruitESP=esp:CreateSection("Frutas no mapa"):AddToggle("ESP de frutas",false,function() end)
do
    local shop=fruit:CreateSection("Loja de frutas")
    do
        local purchase=fruit:CreateSection("Compra aleatória")

        local info=purchase:AddParagraph("Zioles • usa a moeda do jogo. Auto tenta ao ligar e 2 h após cada compra.")
        local auto,busy,serial
        local nextTry,generation=0,0
        local started=false
        local boxId="ZiolesGacha"

        local function resultButton(button)
            if not button:IsA("GuiButton") or not button.Active or button:IsDescendantOf(hub.gui) then return end
            local camera=workspace.CurrentCamera
            if not camera then return end
            local view=camera.ViewportSize
            local center=button.AbsolutePosition+button.AbsoluteSize*0.5
            if math.abs(center.X-view.X/2)>view.X*0.095 or center.Y<view.Y*0.58 or center.Y>view.Y*0.94 then return end
            local red,close,prize=false,false,false
            local function inspect(obj)
                local name=obj.Name:lower()
                if name:find("close",1,true) or name:find("dismiss",1,true) or name=="exit" then close=true end
                if name:find("spinner",1,true) or name:find("reward",1,true) or name:find("gacha",1,true)
                    or name:find("reveal",1,true) or name:find("prize",1,true) then prize=true end
                if not obj:IsA("GuiObject") then return end
                if obj:IsA("TextButton") or obj:IsA("TextLabel") then
                    local t=obj.Text:gsub("%s","")
                    if t=="X" or t=="x" or t=="×" or t=="✕" or t=="✖" then close=true end
                end
                local function reddish(c) return c.R>0.68 and c.G<c.R*0.67 and c.B<c.R*0.67 end
                if obj.BackgroundTransparency<0.9 and reddish(obj.BackgroundColor3) then red=true end
                if (obj:IsA("ImageButton") or obj:IsA("ImageLabel")) and obj.ImageTransparency<0.9
                    and reddish(obj.ImageColor3) then red=true end
            end
            local node=button
            while node and node~=playerGui do
                if node:IsA("GuiObject") and not node.Visible then return end
                if node:IsA("ScreenGui") and not node.Enabled then return end
                inspect(node)
                node=node.Parent
            end
            if not node then return end
            for _,child in ipairs(button:GetDescendants()) do
                if child:IsA("GuiObject") and child.Visible then inspect(child) end
            end
            local size=button.AbsoluteSize
            local wide=size.X>=view.X*0.10 and size.X<=view.X*0.55 and size.Y>10 and size.X>size.Y*2
            if close and (prize or (red and wide)) or (prize and red and wide) then return center end
        end
        local function visibleResults()
            local results={}
            for _,gui in ipairs(playerGui:GetChildren()) do
                if gui~=hub.gui and gui:IsA("ScreenGui") and gui.Enabled then
                    for _,obj in ipairs(gui:GetDescendants()) do
                        if obj:IsA("GuiButton") and obj.Visible then results[obj]=resultButton(obj) end
                    end
                end
            end
            return results
        end
        local function closePrize(previous)
            local deadline=os.clock()+20
            local last
            while not hub.dead and os.clock()<deadline do
                task.wait(0.4)
                if hub.dead then return end
                local target
                for button in pairs(visibleResults()) do
                    if not previous[button] then
                        if target then return end
                        target=button
                    end
                end
                if target and target==last then
                    local pos=resultButton(target)
                    if pos then
                        local hit=playerGui:GetGuiObjectsAtPosition(pos.X,pos.Y)[1]
                        if hit and (hit==target or hit:IsDescendantOf(target)) then
                            local input=game:GetService("VirtualInputManager")
                            input:SendMouseButtonEvent(pos.X,pos.Y,0,true,game,0)
                            input:SendMouseButtonEvent(pos.X,pos.Y,0,false,game,0)
                            return
                        end
                    end
                end
                last=target
            end
        end
        local function roll(automatic)
            if busy or hub.dead then return end
            local ticket,run=serial,generation
            local function valid()
                return not hub.dead and (not automatic or (auto:Get() and run==generation and ticket==serial and ticket==hub.stopSerial))
            end
            if not valid() then return end
            busy=true
            info:Set("Zioles • consultando disponibilidade…",true)
            local stage="carregar GachaClient"
            local ok,success,message,retry=pcall(function()
                local controllers=game:GetService("ReplicatedStorage"):FindFirstChild("Controllers")
                local module=controllers and controllers:FindFirstChild("GachaClient")
                if not module then return false,"GachaClient indisponível.",60 end
                local client=require(module)
                local function lookup(name)
                    stage="consultar "..name
                    local cached=client.TryGetGacha(name)
                    if cached then return cached end
                    local found,result=pcall(client.GetGachaAsync,name)
                    if not found and not started and tostring(result):find("nil",1,true)
                        and tostring(result):find("InvokeServer",1,true) then
                        stage="iniciar GachaClient"
                        started=true
                        client.OnStart()
                        stage="consultar "..name
                        found,result=pcall(client.GetGachaAsync,name)
                    end
                    if not found then return nil,tostring(result) end
                    return result
                end
                local box,reason=lookup(boxId)
                if type(box)~="table" then
                    return false,reason or "Caixa do Zioles indisponível."
                end
                if box.BOX_NAME~=boxId or box.WINDOW~="Cousin" then
                    return false,"Caixa do Zioles não confirmada."
                end
                if not box.ENABLED then return false,"Gacha desativado pelo jogo." end
                stage="verificar disponibilidade"
                local rules=box.POLICY_SERVICE_REQUIREMENTS
                if rules and rules.ArePaidRandomItemsRestricted then
                    local policy=require(controllers.PolicyServiceClient).GetAsync()
                    if not policy or policy.ArePaidRandomItemsRestricted~=false then
                        return false,"Compra indisponível para esta conta."
                    end
                end
                local char=Players.LocalPlayer.Character
                local human=char and char:FindFirstChildOfClass("Humanoid")
                if not human or human.Health<=0 then return false,"Aguarde o personagem renascer.",30 end
                if not valid() then return false,"Cancelado." end
                stage="comprar "..box.BOX_NAME
                local captured,previous=pcall(visibleResults)
                local bought,detail=client.PurchaseGachaAsync(box.BOX_NAME)
                if bought then
                    if captured then
                        task.spawn(function()
                            local ok,err=pcall(closePrize,previous)
                            if not ok then warn("SK Gacha • fechar resultado: "..tostring(err)) end
                        end)
                    end
                    return true,"Compra confirmada. Confira a mochila."
                end
                local msg=type(detail)=="table" and detail.ErrorMessage or nil
                if bought==false and msg then return false,msg,300 end
                return false,msg or "Compra não confirmada."
            end)
            busy=false
            if hub.dead then return end
            if not ok then
                warn("SK Gacha: "..tostring(success))
                success,message=false,stage.." • "..tostring(success)
            end
            if success then nextTry=os.clock()+7200 end
            if not valid() then return end
            local suffix=""
            if automatic and not success then
                if retry then
                    nextTry=os.clock()+retry
                    suffix=" • nova tentativa em "..retry.." s"
                else
                    auto:Set(false,true)
                    suffix=" • Auto desligado"
                end
            elseif success and auto:Get() then
                suffix=" • próxima em 2 h"
            end
            info:Set("Zioles • "..tostring(message):sub(1,95)..suffix,true)
        end
        purchase:AddButton("Comprar fruta aleatória",function() roll(false) end)
        auto=purchase:AddToggle("Auto Random fruit",false,function(enabled)
            generation+=1
            serial=hub.stopSerial
            if not enabled then
                info:Set("Zioles • automático desligado.",true)
            elseif nextTry>os.clock() then
                info:Set("Zioles • próxima tentativa em "..math.ceil((nextTry-os.clock())/60).." min",true)
            end
        end)
        task.spawn(function()
            while not hub.dead do
                task.wait(1)
                if not hub.dead and auto:Get() then
                    if serial~=hub.stopSerial then auto:Set(false)
                    elseif not busy and os.clock()>=nextTry then roll(true) end
                end
            end
        end)
    end
    local storage=fruit:CreateSection("Inventário")
    local world=fruit:CreateSection("Frutas no mapa")
    local locations={
        ["1º Mar"]="Middle Town, Pirate Starter ou Marine Starter",
        ["2º Mar"]="Café ou Kingdom of Rose",
        ["3º Mar"]="Mansion ou Port Town",
    }
    local sea=({[2753915549]="1º Mar",[4442272183]="2º Mar",[7449423635]="3º Mar"})[hub:seaPlace()] or "1º Mar"
    local function guide(name)
        return "Vendedor • "..locations[name]
    end
    local panelStatus=shop:AddParagraph("Selecione Abrir loja para exibir o painel do jogo.")
    local function visualPanel(gui)
        local candidate
        for _,obj in ipairs(gui:GetDescendants()) do
            if obj.Name=="FruitShop" and (obj:IsA("GuiObject") or obj:IsA("ScreenGui")) then
                local parent=obj.Parent
                local blocked=false
                while parent and parent~=gui do
                    if (parent:IsA("GuiObject") and not parent.Visible)
                        or (parent:IsA("ScreenGui") and not parent.Enabled) then
                        blocked=true
                        break
                    end
                    parent=parent.Parent
                end
                if not blocked and parent==gui then
                    if candidate then return nil,"Há vários painéis. Abra a loja com o vendedor." end
                    candidate=obj
                end
            end
        end
        return candidate,"Painel indisponível. Fale com o vendedor indicado abaixo."
    end
    local opening=false
    local function openShopPage(active)
        local controllers=game:GetService("ReplicatedStorage"):FindFirstChild("Controllers")
        local ui=controllers and controllers:FindFirstChild("UI")
        local module=ui and ui:FindFirstChild("HUD")
        if not module or not module:IsA("ModuleScript") then return false end
        local hud=require(module)
        if not active() then return false end
        local page=hud:GetPageControllerAsync("FruitShop")
        if not active() or not page or type(page.isOpen)~="function" then return false end
        if page.isOpen() then return true end
        if not active() or type(page.open)~="function" then return false end
        page.open()
        for _=1,20 do
            if not active() then return false end
            if page.isOpen() then return true end
            task.wait(0.1)
        end
        return page.isOpen()==true
    end
    hub.openFruitShop=function()
        if opening or hub.dead then return end
        local ticket={}
        opening=ticket
        local function active() return not hub.dead and opening==ticket end
        local function finish(message)
            if not active() then return end
            opening=false
            panelStatus:Set(message,true)
        end
        panelStatus:Set("Abrindo a loja…",true)
        task.delay(8,function()
            finish("A loja não respondeu. Tente novamente ou procure o vendedor.")
        end)
        local ok,opened=pcall(openShopPage,active)
        if not active() then return end
        if ok and opened then
            finish("Loja aberta.")
            return
        end
        local panel,reason=visualPanel(playerGui)
        if not panel then finish(reason) return end
        local shown=pcall(function()
            if panel:IsA("ScreenGui") then panel.Enabled=true else panel.Visible=true end
        end)
        finish(shown and "Painel ativado. Confira o estoque no jogo." or "Não foi possível exibir o painel.")
    end
    shop:AddButton("Abrir loja de frutas",hub.openFruitShop)
    local location
    extraOptions.VendorSea=shop:AddDropdown("Localizar vendedor",{"1º Mar","2º Mar","3º Mar"},false,sea,function(name)
        if location and locations[name] then location:Set(guide(name),true) end
    end)
    location=shop:AddParagraph(guide(sea))
    local mapStatus=world:AddParagraph("Monitoramento desligado.")

    local lastMapStatus="Monitoramento desligado."
    local function setMapStatus(text)
        if text~=lastMapStatus then
            lastMapStatus=text
            mapStatus:Set(text,true)
        end
    end

    local loopWarnAt={}
    local function loopWarn(where,err)
        if os.clock()>=(loopWarnAt[where] or 0) then
            loopWarnAt[where]=os.clock()+10
            warn("[SK HUB] Frutas "..where..": "..tostring(err))
        end
    end
    local function request(...)
        local folder=game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
        local remote=folder and folder:FindFirstChild("CommF_")
        if not remote or not remote:IsA("RemoteFunction") then return false end
        return hub.invokeTimeout(remote,8,...)
    end
    do
        local sniper=fruit:CreateSection("Sniper de frutas")
        sniper:AddParagraph("Escolher uma fruta ativa a compra em Beli e substitui a fruta equipada. Selecione Desativado para cancelar.")
        local report=sniper:AddParagraph("Carregando catálogo…")
        local menu,selected
        local revision=0
        local off="Desativado"
        local lastReport="Carregando catálogo…"
        local function setReport(text)
            if text~=lastReport then
                lastReport=text
                report:Set(text,true)
            end
        end
        hub.stopSniper=function()
            revision+=1
            selected=nil
            if menu then menu:Set(off,true) setReport(off) end
        end
        local function label(id)
            local a,b=id:match("^(.+)%-(.+)$")
            return a and a==b and a or id
        end
        local function poll()
            local token=revision
            local ok,rows=request("GetFruits")
            if not ok or type(rows)~="table" or not next(rows) then
                ok,rows=request("GetFruits","BloxFruitDealer")
            end
            if hub.dead or revision~=token then return end
            local catalog={}
            if ok and type(rows)=="table" then
                for _,entry in pairs(rows) do
                    if type(entry)=="table" and type(entry.Name)=="string" and entry.Name~="" then
                        catalog[entry.Name]=entry
                    end
                end
            end
            if not next(catalog) then return setReport("Catálogo indisponível. Tentando novamente…") end
            if not menu then
                local names,ids={},{}
                for id in pairs(catalog) do
                    local name=label(id)
                    if ids[name] then name=id end
                    ids[name]=id
                    table.insert(names,name)
                end
                table.sort(names)
                table.insert(names,1,off)
                menu=sniper:AddDropdown("Fruta",names,false,off,function(name)
                    revision+=1
                    selected=ids[name]
                    setReport(selected and "Consultando "..name.."…" or "Desativado")
                end)
                return setReport("Selecione uma fruta.")
            end
            local id=selected
            if not id then return end
            local row=catalog[id]
            if not row or row.OnSale~=true then
                return setReport(label(id)..(row and row.OnSale==false and " • aguardando estoque" or " • estoque não confirmado"))
            end
            local data=Players.LocalPlayer:FindFirstChild("Data")
            local equipped=data and data:FindFirstChild("DevilFruit")
            local money=data and data:FindFirstChild("Beli")
            local function owned()
                return equipped and (equipped.Value==id or equipped.Value==label(id))
            end
            local function stop()
                selected=nil
                menu:Set(off,true)
            end
            if owned() then stop() return setReport("Fruta já equipada.") end
            if not equipped or not money then return setReport("Aguardando dados do jogador.") end
            if tonumber(row.Price) and money.Value<tonumber(row.Price) then
                return setReport(label(id).." • saldo insuficiente")
            end
            if hub.dead or revision~=token or selected~=id then return end
            stop()
            setReport("Comprando "..label(id).."…")

            request("PurchaseRawFruit",id)
            for _=1,25 do
                if hub.dead then return end
                if owned() then return setReport(label(id).." equipada.") end
                if revision~=token then
                    return setReport("Compra já enviada, confira no jogo.")
                end
                task.wait(0.2)
            end
            if not hub.dead then
                if revision==token then
                    setReport("Compra sem confirmação. Confira no jogo.")
                else
                    setReport("Compra já enviada, confira no jogo.")
                end
            end
        end
        task.spawn(function()
            local last,due=-1,0
            while not hub.dead do
                if (selected or not menu) and (last~=revision or os.clock()>=due) then
                    last=revision
                    local ok=pcall(poll)
                    if not ok then setReport("Erro ao consultar a loja.") end
                    due=os.clock()+15
                end
                task.wait(0.25)
            end
        end)
    end
    do
        local info=storage:AddParagraph("Desligado. Ao ativar, guarda frutas equipadas e da mochila.")
        local lastInfo="Desligado. Ao ativar, guarda frutas equipadas e da mochila."
        local function setInfo(text)
            if text~=lastInfo then
                lastInfo=text
                info:Set(text,true)
            end
        end
        local tried=setmetatable({}, {__mode="k"})
        local generation=0
        local enabled=false
        local function pick(container)
            if not container then return nil end
            for _,item in ipairs(container:GetChildren()) do
                if (tried[item] or 0)<=os.clock() and item:IsA("Tool") and item.Name:match(" Fruit$") then
                    return item
                end
            end
        end
        local function storeOne(item,owner,bag)
            local label=item.Name
            local id=item:GetAttribute("OriginalName")
            if type(id)~="string" or id=="" then
                local base=label:match("^(.+) Fruit$")
                if not base then return "Fruta não identificada." end
                id=base.."-"..base
            end
            setInfo("Guardando "..label.."…")

            local ok,reply=request("StoreFruit",id,item)
            if not ok then return "Falha ao solicitar o armazenamento.",true end
            if reply==false or reply==0 then return "Fruta não guardada. Confira o espaço no inventário.",true end
            local function carried()
                return item.Parent~=nil and (item.Parent==bag or item.Parent==owner.Character)
            end
            local deadline=os.clock()+2
            while carried() and not hub.dead and os.clock()<deadline do task.wait(0.1) end
            if not carried() and (reply==true or reply==1) then
                return "Fruta guardada • "..label,true
            end
            if type(reply)=="string" and reply~="" then return reply:sub(1,120),true end
            return "Sem confirmação. Confira "..label.." no inventário.",true
        end
        hub.storeFruit=storage:AddToggle("Guardar fruta automaticamente",false,function(value)
            enabled=value
            generation+=1
            if value then table.clear(tried) end
            setInfo(value and "Ativo • aguardando frutas." or "Desligado.")
        end)
        local function checkStorage()
            if not enabled or hub.dead then return end
            local owner=Players.LocalPlayer
            local bag=owner:FindFirstChildOfClass("Backpack")
            local item=pick(owner.Character) or pick(bag)
            if not item then return end

            tried[item]=os.clock()+60
            local current=generation
            local pending=true
            task.delay(10,function()
                if pending and not hub.dead and current==generation then
                    setInfo("Aguardando resposta do servidor…")
                end
            end)
            local ok,message,sent=pcall(storeOne,item,owner,bag)
            pending=false
            if hub.dead then return end
            if current~=generation then

                if ok and sent then
                    setInfo("Guardar já enviado, confira no jogo.")
                end
                return
            end
            setInfo(ok and message or "Falha ao guardar. Tentando de novo em 1 min.")
        end
        task.spawn(function()
            while not hub.dead do
                local ok,err=pcall(checkStorage)
                if not ok then loopWarn("guardar fruta",err) end
                task.wait(1)
            end
        end)
    end
    local collect=world:AddToggle("Bring All Fruit",false,function() end)
    world:AddParagraph("Coleta as frutas por proximidade e volta ao fim da rota. O Auto Farm Level pausa uma vez.")
    world:AddButton("Ir para ESP de frutas",function() hub:Select(esp) end)
    local tags={}
    local function mark(handle,name,root)
        local tag=tags[handle]
        if tag and not tag.Parent then
            pcall(function() tag:Destroy() end)
            tags[handle]=nil
            tag=nil
        end
        if not tag then
            tag=Instance.new("BillboardGui")
            tag.Name="SKFruit"
            tag.Adornee=handle
            tag.Size=UDim2.fromOffset(230,34)
            tag.StudsOffset=Vector3.new(0,2,0)
            tag.AlwaysOnTop=true
            tag.ResetOnSpawn=false
            local label=Instance.new("TextLabel")
            label.Name="Caption"
            label.Size=UDim2.fromScale(1,1)
            label.BackgroundTransparency=1
            label.Font=Enum.Font.GothamBold
            label.TextSize=14
            label.TextColor3=Color3.fromRGB(255,200,90)
            label.TextStrokeTransparency=0.2
            label.Parent=tag
            tag.Parent=playerGui
            tags[handle]=tag
        end
        local text=name..(root and (" • %d studs"):format(math.floor((root.Position-handle.Position).Magnitude)) or "")
        if tag.Caption.Text~=text then tag.Caption.Text=text end
    end
    local cooldown=setmetatable({}, {__mode="k"})
    local function scan(parent,depth,visit)
        for _,item in ipairs(parent:GetChildren()) do
            local name=item.Name:lower()
            if item:IsA("Folder") and depth<3 and (name:find("fruit",1,true)
                or name:find("drop",1,true) or name=="items" or name=="pickups") then
                scan(item,depth+1,visit)
            elseif (item:IsA("Tool") or item:IsA("Model")) and name:find("fruit",1,true)
                and not item:FindFirstChildOfClass("Humanoid") then
                local handle=item:FindFirstChild("Handle",true)
                if handle and handle:IsA("BasePart") then visit(item,handle) end
            end
        end
    end
    hub.scanFruits=scan
    hub.bringFruit=collect
    local function pickup(item,handle,root)
        local owner=Players.LocalPlayer
        local parent=item.Parent
        local function received()
            local bag=owner:FindFirstChildOfClass("Backpack")
            return (bag and item:IsDescendantOf(bag)) or (owner.Character and item:IsDescendantOf(owner.Character))
        end
        for attempt=1,2 do
            if hub.dead or not collect:Get() or not owner.Character or root.Parent~=owner.Character
                or item.Parent~=parent or not handle:IsDescendantOf(item) then break end
            local a,b=root,handle
            if attempt==2 then a,b=b,a end
            local touch=type(firetouchinterest)=="function"
            local started=not touch or pcall(firetouchinterest,a,b,0)
            if started then
                RunService.Heartbeat:Wait()
                if touch then pcall(firetouchinterest,a,b,1) end
                for _=1,6 do
                    if received() then return true end
                    if hub.dead or not collect:Get() or item.Parent~=parent then break end
                    task.wait(0.1)
                end
            end
        end
        return false
    end
    local function nearestFruit(root,visited)
        local target,part
        local nearest=math.huge
        scan(workspace,0,function(item,handle)
            if not visited[item] and (cooldown[item] or 0)<=os.clock() and (not hub:insideShip(handle.Position) or hub:shipAllowed()) then
                local distance=(root.Position-handle.Position).Magnitude
                if distance<nearest then nearest,target,part=distance,item,handle end
            end
        end)
        return target,part
    end
    local function trip(item,handle,root)
        local owner=Players.LocalPlayer
        local char=owner.Character
        local human=char and char:FindFirstChildOfClass("Humanoid")
        if not human or human.Health<=0 or root.Parent~=char then return "Aguardando personagem" end
        local origin=root.CFrame
        local serial=hub.stopSerial
        local resume=autoFarmLevel:Get()
        if resume then autoFarmLevel:Set(false,false,true) end
        local run=farmRun
        local function valid()
            return serial==hub.stopSerial and not hub.dead and run==farmRun and owner.Character==char and root.Parent==char and human.Health>0
        end
        local function approach(fruitItem,part)
            local parent=fruitItem.Parent
            local function available()
                return valid() and collect:Get() and fruitItem.Parent==parent and part:IsDescendantOf(fruitItem)
                    and fruitItem:IsDescendantOf(workspace) and not fruitItem:IsDescendantOf(char)
            end
            if not available() then return false end
            if (root.Position-part.Position).Magnitude>4 then
                tweenToQuest(root,CFrame.new(part.Position+Vector3.new(0,1,0)),available)
            end
            if not valid() then return false end
            local bag=owner:FindFirstChildOfClass("Backpack")
            if fruitItem:IsDescendantOf(char) or (bag and fruitItem:IsDescendantOf(bag)) then return true end
            if not available() or (root.Position-part.Position).Magnitude>6 then return false end
            root.CFrame=CFrame.new(part.Position)
            return pickup(fruitItem,part,root)
        end
        local visited={}
        local attempts,received=0,0
        local function route()
            while valid() and collect:Get() and item do
                visited[item]=true
                attempts+=1
                setMapStatus(("Fruta %d • %s | %d confirmadas"):format(attempts,item.Name,received))
                local ok,got=pcall(approach,item,handle)
                if ok and got then received+=1 end
                cooldown[item]=os.clock()+10
                if not valid() or not collect:Get() then break end
                task.wait(0.15)
                item,handle=nearestFruit(root,visited)
                if not item then
                    task.wait(0.5)
                    item,handle=nearestFruit(root,visited)
                end
            end
        end
        local ok=pcall(route)
        if valid() and collect:Get() and (root.Position-origin.Position).Magnitude>4 then
            setMapStatus("Fim da rota • voltando ao ponto de origem…")
            pcall(tweenToQuest,root,origin,function() return valid() and collect:Get() end)
        end
        if resume and serial==hub.stopSerial and not hub.dead and run==farmRun then autoFarmLevel:Set(true) end
        if not ok then return "Rota interrompida • nova busca em breve" end
        return ("%d de %d coletas confirmadas"):format(received,attempts)
    end
    local tracked={}

    hub.clearFruitESP=function()
        for handle,tag in pairs(tags) do
            pcall(function() tag:Destroy() end)
            tags[handle]=nil
            tracked[handle]=nil
        end
    end

    local fruitCount,fruitCountAt=0,-math.huge
    local elapsed=0
    hub:on(RunService.Heartbeat,function(dt)
        elapsed+=dt
        if elapsed<0.1 then return end
        elapsed=0
        local ok,err=pcall(function()
            local char=Players.LocalPlayer.Character
            local root=char and char:FindFirstChild("HumanoidRootPart")
            for handle,tag in pairs(tags) do
                local item=tracked[handle]
                if not fruitESP:Get() or not item or not item:IsDescendantOf(workspace)
                    or (char and item:IsDescendantOf(char)) or not handle:IsDescendantOf(item) then
                    tag:Destroy()
                    tags[handle]=nil
                    tracked[handle]=nil
                else
                    mark(handle,item.Name,root)
                end
            end
        end)
        if not ok then loopWarn("ESP de frutas",err) end
    end)
    task.spawn(function()
        while not hub.dead do
            local ok,err=pcall(function()
                local seen={}
                if fruitESP:Get() then
                    local char=Players.LocalPlayer.Character
                    local root=char and char:FindFirstChild("HumanoidRootPart")
                    local found=0
                    scan(workspace,0,function(item,handle)
                        if not seen[handle] then found+=1 end
                        seen[handle]=item
                        tracked[handle]=item
                        mark(handle,item.Name,root)
                    end)
                    fruitCount,fruitCountAt=found,os.clock()
                end
                tracked=seen
            end)
            if not ok then loopWarn("ESP de frutas",err) end
            task.wait(0.5)
        end
        for _,tag in pairs(tags) do tag:Destroy() end
        table.clear(tags)
    end)
    task.spawn(function()
        local message=""
        while not hub.dead do
            local ok,err=pcall(function()
                if not collect:Get() then message="" end
                if collect:Get() and not hub.teacherTrip and not hub.seaTrip then
                    local char=Players.LocalPlayer.Character
                    local root=char and char:FindFirstChild("HumanoidRootPart")
                    if root then
                        local target,part=nearestFruit(root,{})
                        if target then
                            hub.collectingFruit=true
                            local tripOk,result=pcall(trip,target,part,root)
                            hub.collectingFruit=nil
                            message=tripOk and result or "Falha ao iniciar rota"
                        end
                    else message="Aguardando personagem" end
                end
                if hub.dead then return end
                if collect:Get() or fruitESP:Get() then

                    local count
                    if fruitESP:Get() and os.clock()-fruitCountAt<1.5 then
                        count=fruitCount
                    else
                        count=0
                        scan(workspace,0,function() count+=1 end)
                    end
                    setMapStatus("Frutas no mapa • "..count..(collect:Get() and message~="" and " | "..message or ""))
                else setMapStatus("Monitoramento desligado.") end
            end)
            if not ok then loopWarn("Bring/contagem de frutas",err) end
            task.wait(0.5)
        end
    end)
end
