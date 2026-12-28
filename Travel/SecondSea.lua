do
    local me=Players.LocalPlayer
    local detective=CFrame.new(4849.29883,5.65138149,719.611877)
    local cave=CFrame.new(1288.73328, 35.8959961, -1361.06274, -0.70963943, 0, -0.704565167, 0, 1, 0, 0.704565167, 0, -0.70963943)
    local captain=CFrame.new(-1166.23743,7.65220165,1728.36487)
    local function status(msg)
        if not hub.dead then hub.seaInfo:Set("Sea 2 • "..msg,true) end
    end
    local function start(token)
        local char=me.Character
        local root=char and char:FindFirstChild("HumanoidRootPart")
        local h=char and char:FindFirstChildOfClass("Humanoid")
        local folder=storage:FindFirstChild("Remotes")
        local remote=folder and folder:FindFirstChild("CommF_")
        local function valid()
            return not hub.dead and hub.seaTrip==token and extraOptions.Sea2:Get()
                and token.serial==hub.stopSerial and hub:seaPlace()==2753915549
                and char and char==me.Character and root and root.Parent==char and h and h.Health>0
        end
        if not valid() then return "Aguardando personagem" end
        if not remote or not remote:IsA("RemoteFunction") then return "Aguardando servidor" end

        local function send(...)
            if not valid() then return end
            local packed=table.pack(hub.invokeTimeout(remote,10,...))
            if not packed[1] then error("CommF_ sem resposta ("..tostring(packed[2])..")",0) end
            return table.unpack(packed,2,packed.n)
        end
        local function go(target,msg)
            if not valid() then return false end
            status(msg)
            return tweenToQuest(root,target,valid) and valid()
        end
        local function key()
            local bag=me:FindFirstChildOfClass("Backpack")
            return char:FindFirstChild("Key") or (bag and bag:FindFirstChild("Key"))
        end
        local function door()
            local map=workspace:FindFirstChild("Map")
            local ice=map and map:FindFirstChild("Ice")
            return ice and ice:FindFirstChild("Door")
        end
        local function open()
            local part=door()
            return part and part:IsA("BasePart") and not part.CanCollide and part.Transparency>=0.95
        end
        local function cleared()
            local ok,progress=pcall(send,"DressrosaQuestProgress")
            if not ok then return false end
            return type(progress)=="table" and progress.KilledIceBoss==true
        end
        local function admiral()
            local enemies=workspace:FindFirstChild("Enemies")
            if not enemies then return end
            for _,npc in ipairs(enemies:GetChildren()) do
                if npc.Name=="Ice Admiral" or npc.Name:match("^Ice Admiral %[[^%]]+%]") then
                    local life=npc:FindFirstChildOfClass("Humanoid")
                    local part=npc:FindFirstChild("HumanoidRootPart")
                    if life and life.Health>0 and part then return life,part end
                end
            end
        end
        status("Verificando progresso")
        if not cleared() then
            if not valid() then return end
            if not open() and not key() then
                if not go(detective,"Indo ao detetive") then return end
                send("DressrosaQuestProgress","Detective")
                for _=1,12 do
                    if not valid() or key() or open() then break end
                    task.wait(0.25)
                end
            end
            if not valid() then return end
            local tool=key()
            if tool and tool:IsA("Tool") then h:EquipTool(tool) end
            if not go(cave,"Abrindo a porta na ilha de gelo") then return end
            for _=1,20 do
                if not valid() then return end
                if open() then break end
                local part=door()
                if part and part:IsA("BasePart") and key() and (part.Position-root.Position).Magnitude<18 then
                    if key().Parent~=char then h:EquipTool(key()) end
                    root.CFrame=part.CFrame
                end
                task.wait(0.25)
            end
            local done=cleared()
            if not valid() then return end
            if not open() and not done then return "Porta não confirmada • nova tentativa em 15 s" end
            if not done then
                status("Aguardando Ice Admiral")
                local life,part
                local deadline=os.clock()+120
                repeat
                    if not valid() then return end
                    life,part=admiral()
                    if life then break end
                    task.wait(1)
                until os.clock()>=deadline
                if not life then return "Ice Admiral ausente • nova busca em 15 s" end
                local function fighting()
                    return valid() and life.Health>0 and part:IsDescendantOf(workspace) and life.Parent==part.Parent
                end
                local function above()
                    local p=part.Position
                    return CFrame.lookAt(p+Vector3.new(0,math.min(npcHeight,12),0.75),p)
                end
                status("Combatendo Ice Admiral")
                deadline=os.clock()+180
                local nextHit=0
                while fighting() and os.clock()<deadline do
                    local melee=hub.findMelee(hub.preferredStyle) or hub.findMelee()
                    if not melee then return "Equipe um estilo Melee" end
                    if melee.Parent~=char then h:EquipTool(melee) end
                    if (root.Position-above().Position).Magnitude>6 then
                        if not tweenToQuest(root,above(),fighting) then break end
                    end
                    if not fighting() then break end
                    root.AssemblyLinearVelocity=Vector3.zero
                    root.CFrame=above()
                    if os.clock()>=nextHit and melee.Enabled then
                        melee:Activate()
                        nextHit=os.clock()+0.32
                    end
                    RunService.Heartbeat:Wait()
                end
                if not valid() then return end
                if life.Health>0 and not cleared() then return "Vitória não confirmada" end
            end
        end
        if not go(detective,"Voltando ao detetive") then return end
        send("DressrosaQuestProgress","Detective")
        if not go(captain,"Indo ao capitão") then return end
        status("Aguardando teleporte")
        send("TravelDressrosa")
        for _=1,30 do
            if not valid() then return end
            task.wait(0.5)
        end
        return "Teleporte não confirmado • nova tentativa em 15 s"
    end

    local sea2CacheAt,sea2CacheDone=-10,false
    task.spawn(function()
        while not hub.dead do
            task.wait(0.5)
            if hub.dead then break end
            if extraOptions.Sea2:Get() then
                local data=me:FindFirstChild("Data")
                local level=data and data:FindFirstChild("Level")
                local function sea2Done()
                    if hub:seaPlace() and hub:seaPlace()~=2753915549 then return true end
                    if os.clock()-sea2CacheAt<8 then return sea2CacheDone end
                    local folder=storage:FindFirstChild("Remotes")
                    local remote=folder and folder:FindFirstChild("CommF_")
                    if not remote then return false end
                    local ok,progress=hub.invokeTimeout(remote,8,"DressrosaQuestProgress")
                    sea2CacheAt=os.clock()
                    sea2CacheDone=ok and type(progress)=="table" and progress.KilledIceBoss==true
                    return sea2CacheDone
                end
                if not hub:seaPlace() then status("Identificando mar")
                elseif sea2Done() then
                    extraOptions.Sea2:Set(false)
                    status("Você já tem o Sea 2 liberado")
                elseif not level or level.Value<700 then
                    status("Aguardando nível 700")
                elseif (hub.seaTrip and (hub.seaTrip.saber or hub.seaTrip.dark or hub.seaTrip.race)) or hub.teacherTrip or hub.collectingFruit or (hub.questTween and not demo.AutoFarmLevel) then
                    status("Aguardando fim do trajeto")
                else
                    local token=hub.seaTrip or {serial=hub.stopSerial,sea2=true}
                    hub.seaTrip=token
                    if demo.AutoFarmLevel then onFarmLevel(false) end
                    local ok,msg=pcall(start,token)
                    if not ok then warn("SK Sea 2: "..tostring(msg)) msg="Erro na missão • tentando novamente" end
                    if hub.seaTrip==token and extraOptions.Sea2:Get() and not hub.dead then
                        status(msg or "Trajeto interrompido")
                        for _=1,60 do
                            if hub.dead or hub.seaTrip~=token or not extraOptions.Sea2:Get() then break end
                            task.wait(0.25)
                        end
                    end

                end
            end
        end
    end)
end
