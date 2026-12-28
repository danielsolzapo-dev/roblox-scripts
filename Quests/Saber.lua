do
    local me=Players.LocalPlayer
    local function status(s)
        if not hub.dead then hub.saberInfo:Set("Saber • "..s,true) end
    end
    local function run(token)
        local char=me.Character
        local root=char and char:FindFirstChild("HumanoidRootPart")
        local h=char and char:FindFirstChildOfClass("Humanoid")
        local function valid()
            return not hub.dead and hub.seaTrip==token and token.serial==hub.stopSerial
                and extraOptions.Saber:Get() and char and char==me.Character and root and root.Parent==char and h and h.Health>0
        end
        if not valid() then return "Aguardando personagem" end
        local folder=storage:FindFirstChild("Remotes")
        local remote=folder and folder:FindFirstChild("CommF_")
        if not remote then return "Aguardando servidor" end

        local function send(...)
            if not valid() then return end
            local packed=table.pack(hub.invokeTimeout(remote,10,...))
            if not packed[1] then error("CommF_ sem resposta ("..tostring(packed[2])..")",0) end
            return table.unpack(packed,2,packed.n)
        end
        local function tool(name)
            local bag=me:FindFirstChildOfClass("Backpack")
            return char:FindFirstChild(name) or (bag and bag:FindFirstChild(name))
        end
        local function equip(name)
            local t=tool(name)
            if t and valid() and t.Parent~=char then h:EquipTool(t) end
            return t
        end
        local function owns()
            if tool("Saber") then return true end
            local inv=send("getInventoryWeapons")
            if type(inv)=="table" then
                for _,v in pairs(inv) do
                    if type(v)=="table" and v.Name=="Saber" then return true end
                end
            end
            return false
        end
        local function go(cf,msg)
            if not valid() then return false end
            status(msg)
            if (root.Position-cf.Position).Magnitude>2 and not tweenToQuest(root,cf,valid) then return false end
            if not valid() then return false end
            root.CFrame=cf
            task.wait(0.5)
            return valid()
        end
        local function fight(name,cf)
            if not go(cf,"Procurando "..name) then return false end
            local enemies=workspace:FindFirstChild("Enemies")
            local life,part
            for _,npc in ipairs(enemies and enemies:GetChildren() or {}) do
                if npc.Name==name or npc.Name:sub(1,#name+2)==name.." [" then
                    local hp=npc:FindFirstChildOfClass("Humanoid")
                    local p=npc:FindFirstChild("HumanoidRootPart")
                    if hp and hp.Health>0 and p then life,part=hp,p break end
                end
            end
            if not life then return false end
            local function alive()
                return valid() and life.Health>0 and part:IsDescendantOf(workspace) and life.Parent==part.Parent
            end
            status("Combatendo "..name)
            local untilTime=os.clock()+180
            while alive() and os.clock()<untilTime do
                local m=hub.findMelee(hub.preferredStyle) or hub.findMelee()
                if not m then status("Equipe um estilo Melee") task.wait(3) return false,"Equipe um estilo Melee pra lutar com "..name end
                if m.Parent~=char then h:EquipTool(m) end
                local pos=part.Position
                local cf2=CFrame.lookAt(pos+Vector3.new(0,math.min(npcHeight,10),0.75),pos)
                if (root.Position-pos).Magnitude>20 and not tweenToQuest(root,cf2,alive) then break end
                if not alive() then break end
                root.CFrame=cf2
                root.AssemblyLinearVelocity=Vector3.zero
                if m.Enabled then m:Activate() end
                task.wait(0.32)
            end
            task.wait(1)
            return valid() and life.Health<=0
        end
        if owns() then return "Concluído",true end
        local rich=CFrame.new(-939.3389893,26.02799988,4114.77002)
        local jungleCF=CFrame.new(-1612,36,149)
        local function path(...)
            local node=workspace:FindFirstChild("Map")
            for _,name in ipairs({...}) do node=node and node:FindFirstChild(name) end
            return node
        end
        local function opened(part)
            return part and part:IsA("BasePart") and part.Transparency>=0.99
        end
        local function progress(...)
            return send("ProQuestProgress",...)
        end
        local state=progress()
        if type(state)~="table" then state={} end
        local function finalOpen()
            return opened(path("Jungle","Final","Part")) or state.UsedRelic==true
        end
        if state.UsedCup==true or state.KilledMob==true then token.rich=true end
        if not finalOpen() and not tool("Relic") and not token.rich and state.UsedCup~=true then
            if not tool("Cup") and not tool("Torch") and not go(jungleCF,"Verificando templo") then return end
            if not finalOpen() and not tool("Cup") then
                local plates=path("Jungle","QuestPlates")
                if not tool("Torch") and not opened(plates and plates:FindFirstChild("Door")) then
                    for i=1,5 do
                        local plate=plates and plates:FindFirstChild("Plate"..i)
                        local button=plate and plate:FindFirstChild("Button")
                        if not button then return "Aguardando placa "..i end
                        if button.BrickColor.Name~="Camo" and not go(button.CFrame,"Placa "..i.."/5") then return end
                    end
                end
                local torchCF=CFrame.new(-1679.81262, 20.5439339, 170.780991, 0.264557958, -1.05883489e-08, -0.964369774, 2.09609485e-09, 1, -1.04045252e-08, 0.964369774, 7.31189442e-10, 0.264557958)
                local strawCF=CFrame.new(1120.94153, 1.02812576, 4387.9834, -0.0684731305, -0.0874967054, 0.993808687, -0.997558713, -0.00768715143, -0.069408305, 0.013712585, -0.996135116, -0.086756736)
                if not opened(path("Desert","Burn","Part")) then
                    if not tool("Torch") and not go(torchCF,"Pegando tocha") then return end
                    for _=1,12 do
                        if not valid() then return end
                        if tool("Torch") then break end
                        task.wait(0.2)
                    end
                    if not equip("Torch") then return "Aguardando tocha" end
                end
                if not go(strawCF,"Queimando palha") then return end
                for _=1,15 do
                    if not valid() then return end
                    local burn=path("Desert","Burn","Part")
                    if opened(burn) then break end
                    if tool("Torch") then equip("Torch") end
                    task.wait(0.2)
                end
                local burn=path("Desert","Burn","Part")
                if burn and burn:IsA("BasePart") and not opened(burn) and burn.CanCollide then
                    return "Aguardando abertura da passagem"
                end
                if not go(CFrame.new(1109.47107, 2.21040726, 4402.89355, -0.816527843, 0.0858049318, 0.570893884, 0.0615852065, 0.996196389, -0.0616446063, -0.574011803, -0.0151759237, -0.818706393),"Pegando cálice") then return end
                if not tool("Cup") then progress("GetCup") end
                for _=1,15 do
                    if not valid() then return end
                    if tool("Cup") then break end
                    task.wait(0.2)
                end
                if not valid() then return end
                if not tool("Cup") then return "Coleta do cálice não confirmada" end
            end
            if not finalOpen() then
                local cup=equip("Cup")
                if not cup then return "Copo não encontrado" end
                if not go(CFrame.new(1397.23,37.35,-1321.64),"Enchendo copo") then return end
                progress("FillCup",cup)
                if not go(CFrame.new(1503.404053,77.34981537,-1297.551025),"Sick Man") then return end
                progress("SickMan")
                task.wait(0.5)
                if tool("Cup") then return "Entrega do copo não confirmada" end
                token.rich=true
            end
        end
        if not finalOpen() and not tool("Relic") then
            if not go(rich,"Rich Man") then return end
            local reply=progress("RichSon")
            task.wait(0.5)
            if not tool("Relic") and reply~=1 then
                if reply==nil then token.rich=false return "Verificando entrega do copo" end
                local fought,why=fight("Mob Leader",CFrame.new(-2880.716064,3.42840147,5430.853027))
                if not fought then return why or "Aguardando Mob Leader" end
                if not go(rich,"Buscando relíquia") then return end
                progress("RichSon")
            elseif not tool("Relic") then progress("RichSon") end
            task.wait(0.6)
        end
        if not finalOpen() then
            if not equip("Relic") then return "Relíquia não confirmada" end
            if not go(CFrame.new(-1462.52417, 44.4989624, 44.7893066, 0.0011812672, -0.866007507, -0.500029266, -0.999999106, -0.00133916037, -4.29490428e-05, -0.000632529438, 0.500028968, -0.86600858),"Colocando relíquia") then return end
            progress("PlaceRelic")
            task.wait(0.8)
            if not finalOpen() then return "Aguardando abertura do templo" end
        end
        local fought,why=fight("Saber Expert",CFrame.new(-1527.203979,35.4548912,-33.16014481))
        if not fought then return why or "Aguardando Saber Expert" end
        if owns() then return "Concluído",true end
        return "Verificando inventário"
    end

    local saberCacheAt,saberCacheOwned=-10,false
    local function ownsSaber()
        local bag=me:FindFirstChildOfClass("Backpack")
        local char=me.Character
        if (char and char:FindFirstChild("Saber")) or (bag and bag:FindFirstChild("Saber")) then return true end
        if os.clock()-saberCacheAt<8 then return saberCacheOwned end
        local folder=storage:FindFirstChild("Remotes")
        local remote=folder and folder:FindFirstChild("CommF_")
        if not remote then return false end
        local ok,inv=hub.invokeTimeout(remote,8,"getInventoryWeapons")
        local owned=false
        if ok and type(inv)=="table" then
            for _,v in pairs(inv) do
                if type(v)=="table" and v.Name=="Saber" then owned=true break end
            end
        end
        saberCacheAt,saberCacheOwned=os.clock(),owned
        return owned
    end
    task.spawn(function()
        while not hub.dead do
            task.wait(0.5)
            if hub.dead or not extraOptions.Saber:Get() then continue end
            if ownsSaber() then
                extraOptions.Saber:Set(false)
                status("Você já tem a Saber")
                continue
            end
            local data=me:FindFirstChild("Data")
            local level=data and data:FindFirstChild("Level")
            if not hub:seaPlace() then status("Identificando mar")
            elseif hub:seaPlace()~=2753915549 then

                status("Disponível apenas no primeiro mar")
            elseif not level or level.Value<200 then status("Aguardando nível 200")
            elseif hub.teacherTrip or hub.collectingFruit or (hub.seaTrip and not hub.seaTrip.saber)
                or (hub.questTween and not demo.AutoFarmLevel) then status("Aguardando fim do trajeto")
            else
                local token=hub.seaTrip or {serial=hub.stopSerial,saber=true}
                hub.seaTrip=token
                if demo.AutoFarmLevel then onFarmLevel(false) end
                local ok,msg,done=pcall(run,token)
                if hub.dead or hub.seaTrip~=token then continue end
                if not ok then warn("SK Saber: "..tostring(msg)) msg="Erro na missão" end
                if done then
                    extraOptions.Saber:Set(false)
                    status("Saber no inventário")
                else
                    status(msg or "Retomando missão")
                    for _=1,30 do
                        if hub.dead or hub.seaTrip~=token then break end
                        task.wait(0.25)
                    end
                end
            end
        end
    end)
end
