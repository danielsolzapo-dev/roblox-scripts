do
    local me=Players.LocalPlayer
    local cafe=CFrame.new(-387.483887,93.6090851,247.419769,0,0,-1,1,0,0,0,-1,0)
    local function status(s)
        if not hub.dead then hub.raceInfo:Set("Raça • "..s,true) end
    end
    local function raceName()
        local data=me:FindFirstChild("Data")
        local race=data and data:FindFirstChild("Race")
        return race and race.Value or "?"
    end
    local function run(token)
        local char=me.Character
        local root=char and char:FindFirstChild("HumanoidRootPart")
        local h=char and char:FindFirstChildOfClass("Humanoid")
        local function valid()
            return not hub.dead and hub.seaTrip==token and token.serial==hub.stopSerial
                and extraOptions["Race"..token.race]:Get() and char and char==me.Character
                and root and root.Parent==char and h and h.Health>0
                and hub:seaPlace()==4442272183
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
        local function progress()
            local ok,p=pcall(send,"BartiloQuestProgress")
            if ok and type(p)=="table" then return p end
            return {}
        end
        local function go(cf,msg)
            if not valid() then return false end
            status(raceName().." • "..msg)
            if (root.Position-cf.Position).Magnitude>4 and not tweenToQuest(root,cf,valid) then return false end
            return valid()
        end

        local bartiloPivot=CFrame.new(-461.54007,73.4366226,300.35965,0.726900399,-0.00175719988,-0.686740816,-0.0287919026,0.999039471,-0.0330319032,0.686139166,0.043783471,0.726151586)
        local function bartiloCF()
            local folder=workspace:FindFirstChild("NPCs")
            local npc=folder and folder:FindFirstChild("Bartilo")
            if npc then
                local ok,pivot=pcall(function() return npc:GetPivot() end)
                if ok and pivot and (pivot.Position-bartiloPivot.Position).Magnitude<200 then
                    return pivot*CFrame.new(0,2,4)
                end
            end
            return bartiloPivot*CFrame.new(0,2,4)
        end
        local function questPanelVisible()
            local gui=me:FindFirstChildOfClass("PlayerGui")
            local window=gui and gui:FindFirstChild("QuestWindow",true)
            if window and window:IsA("GuiObject") then return window.Visible end
            local main=gui and gui:FindFirstChild("Main")
            local panel=main and main:FindFirstChild("Quest")
            return panel and panel:IsA("GuiObject") and panel.Visible or false
        end
        local function panelMentions(word)
            local gui=me:FindFirstChildOfClass("PlayerGui")
            local window=gui and gui:FindFirstChild("QuestWindow",true)
            local main=gui and gui:FindFirstChild("Main")
            local panel=window or (main and main:FindFirstChild("Quest"))
            if not panel then return false end
            for _,obj in ipairs(panel:GetDescendants()) do
                if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.Visible
                    and obj.Text:find(word,1,true) then return true end
            end
            return false
        end

        local function ensureQuest(step)
            if not go(bartiloCF(),"falando com Bartilo") then return false end
            send("BartiloQuestProgress","Bartilo")
            task.wait(0.5)
            if not valid() then return false end
            send("StartQuest","BartiloQuest",step)
            task.wait(0.8)
            if valid() and questPanelVisible()
                and not panelMentions(step==1 and "Swan" or "Jeremy") then
                send("AbandonQuest")
                task.wait(0.5)
                if not valid() then return false end
                send("BartiloQuestProgress","Bartilo")
                task.wait(0.5)
                if not valid() then return false end
                send("StartQuest","BartiloQuest",step)
                task.wait(0.8)
            end
            return valid()
        end

        local function panelCount()
            local gui=me:FindFirstChildOfClass("PlayerGui")
            local window=gui and gui:FindFirstChild("QuestWindow",true)
            local main=gui and gui:FindFirstChild("Main")
            local panel=window or (main and main:FindFirstChild("Quest"))
            if not panel then return end
            for _,obj in ipairs(panel:GetDescendants()) do
                if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.Visible then
                    local done,total=obj.Text:match("(%d+)%s*/%s*(%d+)")
                    if done then return tonumber(done),tonumber(total) end
                end
            end
        end

        local function farmStage(target,label,doneKey,checkFn,questCF,deadlineSecs)
            if not hub.startRaceFarm then return false end
            local function isDone()
                if checkFn then return checkFn()==true end
                return progress()[doneKey]==true
            end
            target.questCF=questCF or bartiloCF()
            target.isDone=isDone
            hub.startRaceFarm(target)
            local deadline=os.clock()+(deadlineSecs or 1800)
            local done=false
            while valid() and os.clock()<deadline do
                if isDone() then done=true break end
                local count,total=panelCount()
                local remaining=math.max(0,math.ceil(deadline-os.clock()))
                status(raceName().." • "..label..
                    (count and (" "..count.."/"..total) or "")..
                    (target.note and (" • "..target.note) or " • verificando chefe")..
                    (" • limite "..remaining.."s"))
                for _=1,8 do
                    if not valid() then break end
                    task.wait(0.25)
                end
            end
            if hub.stopRaceFarm then hub.stopRaceFarm() end
            if not done and valid() and isDone() then done=true end
            return done
        end

        local alchemistPivot=CFrame.new(-2774.84717,72.4184265,-3568.69531,0.989235342,0.0114415335,-0.145885527,-0.0024385096,0.998089135,0.0617430024,0.14631319,-0.0607226193,0.987372935)

        local flowerTool={red="flower 2",blue="flower 1",yellow="flower 3"}
        local function hasFlower(color)
            local want=flowerTool[color] or color
            for _,container in ipairs({me:FindFirstChildOfClass("Backpack"),char}) do
                if container then
                    for _,item in ipairs(container:GetChildren()) do
                        local n=item.Name:lower()
                        if n==want or (n:find("flower",1,true) and n:find(color,1,true)) then return true end
                    end
                end
            end
            return false
        end
        local function touchAt(pos,part)
            root.CFrame=CFrame.new(pos+Vector3.new(0,1,0))
            root.AssemblyLinearVelocity=Vector3.zero
            root.AssemblyAngularVelocity=Vector3.zero
            if part and part:IsA("BasePart") and type(firetouchinterest)=="function" then
                pcall(firetouchinterest,root,part,0)
                task.wait(0.15)
                pcall(firetouchinterest,root,part,1)
            end
        end
        local function collectFlower(color,label,objName,fallback,daytime)
            for _=1,6 do
                if not valid() or hasFlower(color) then return hasFlower(color) end
                local clock=game:GetService("Lighting").ClockTime
                local isDay=clock>=6 and clock<18
                if isDay~=daytime then return false end

                local obj=workspace:FindFirstChild(objName)
                if not obj then
                    for _,cand in ipairs(workspace:GetDescendants()) do
                        if cand.Name==objName then obj=cand break end
                    end
                end
                local part=obj and (obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart",true))
                local pos=part and part.Position or fallback
                if not go(CFrame.new(pos+Vector3.new(0,4,0)),"Alchemist • flor "..label) then return false end
                if not valid() then return false end
                touchAt(pos,part)
                for _=1,8 do
                    if not valid() or hasFlower(color) then break end
                    task.wait(0.25)
                end
            end
            return hasFlower(color)
        end
        local function farmYellow(limit)
            if hasFlower("yellow") or not hub.startRaceFarm then return hasFlower("yellow") end
            if limit and limit<=0 then return false end

            local target={enemy="Swan Pirate",ms="Swan Pirate [Lv. 775]",questLevel=775,step=1}
            target.questCF=alchemistPivot*CFrame.new(0,2,4)
            target.isDone=function() return hasFlower("yellow") end
            hub.startRaceFarm(target)
            local deadline=os.clock()+math.min(900,limit or 900)
            while valid() and os.clock()<deadline and not hasFlower("yellow") do
                status(raceName().." • Alchemist • flor amarela (farmando NPC)")

                local drop
                for _,obj in ipairs(workspace:GetChildren()) do
                    local n=obj.Name:lower()
                    if n:find("flower",1,true) and n:find("yellow",1,true) then drop=obj break end
                end
                if drop then
                    if hub.stopRaceFarm then hub.stopRaceFarm() end
                    local part=drop:IsA("BasePart") and drop or drop:FindFirstChildWhichIsA("BasePart",true)
                    if part and go(CFrame.new(part.Position+Vector3.new(0,3,0)),"Alchemist • pegando flor amarela") then
                        touchAt(part.Position,part)
                        task.wait(1)
                    end
                    return hasFlower("yellow")
                end
                for _=1,8 do
                    if not valid() then break end
                    task.wait(0.25)
                end
            end
            if hub.stopRaceFarm then hub.stopRaceFarm() end
            return hasFlower("yellow")
        end

        local function alchemistNPC()
            local folder=workspace:FindFirstChild("NPCs")
            local npc=folder and folder:FindFirstChild("Alchemist")
            if not npc and folder then
                for _,cand in ipairs(folder:GetChildren()) do
                    if cand.Name:lower():find("alchemist",1,true) then npc=cand break end
                end
            end
            if not npc then return end
            local ok,pivot=pcall(function() return npc:GetPivot() end)
            if ok and pivot and (pivot.Position-alchemistPivot.Position).Magnitude<200 then
                return npc,pivot
            end
        end
        local function talkAlchemist(label)
            if not go(alchemistPivot*CFrame.new(0,2,4),label) then return false end

            local npc,pivot
            local waitDeadline=os.clock()+8
            while valid() and os.clock()<waitDeadline do
                npc,pivot=alchemistNPC()
                if npc then break end
                status(raceName().." • Alchemist • aguardando NPC carregar")
                task.wait(0.5)
            end
            if not valid() then return false end
            if npc and pivot then

                if (root.Position-pivot.Position).Magnitude>12 then
                    if not go(pivot*CFrame.new(0,2,4),label) then return false end
                end
                if hub.farmLog then
                    hub.farmLog("RACA","Alchemist carregado • distância "..
                        string.format("%.1f",(root.Position-pivot.Position).Magnitude))
                end
            elseif hub.farmLog then
                hub.farmLog("RACA","Alchemist não detectado no workspace • falando no ponto fixo")
            end
            for attempt=1,2 do
                if not valid() then return false end

                if npc then
                    pcall(function()
                        local talk=game:GetService("ReplicatedStorage")
                            :WaitForChild("Remotes"):WaitForChild("OnTalkToNPC")
                        talk:FireServer(npc)
                    end)
                    task.wait(0.5)
                end
                status(raceName().." • falando com Alchemist"..
                    (attempt>1 and " (tentativa 2)" or ""))
                local ok1,r1=pcall(send,"Alchemist","1")
                task.wait(0.8)
                if not valid() then return false end
                local ok2,r2=pcall(send,"Alchemist","2")
                task.wait(1)
                if hub.farmLog then
                    hub.farmLog("RACA","Alchemist conversa "..attempt..
                        " • retorno 1="..tostring(ok1 and r1 or "erro")..
                        " 2="..tostring(ok2 and r2 or "erro"))
                end

                if (ok1 and r1~=nil) or (ok2 and r2~=nil) then break end
                if attempt==1 then
                    status(raceName().." • Alchemist • conversa sem retorno, repetindo")
                    task.wait(1)
                end
            end
            return valid()
        end
        local function alchemistStage()

            local deadline=os.clock()+3600
            if not talkAlchemist("falando com Alchemist") then return end
            local redPos=Vector3.new(-2657.8,69.8,-2916.0)
            local bluePos=Vector3.new(-5124.9,57.8,2427.4)
            while valid() and os.clock()<deadline do
                local clock=game:GetService("Lighting").ClockTime
                local isDay=clock>=6 and clock<18
                if not hasFlower("red") and isDay then
                    collectFlower("red","vermelha","Flower2",redPos,true)
                elseif not hasFlower("blue") and not isDay then
                    collectFlower("blue","azul","Flower1",bluePos,false)
                elseif not hasFlower("yellow") then
                    if not farmYellow(deadline-os.clock()) and valid() then
                        return "Alchemist • flor amarela não dropou • retomando depois",false,true
                    end
                elseif not hasFlower("red") or not hasFlower("blue") then

                    if (root.Position-cafe.Position).Magnitude>60 then
                        go(cafe,"Alchemist • esperando no Café (área safe)")
                    end
                    status(raceName().." • Alchemist • aguardando "..(hasFlower("red") and "noite (flor azul)" or "dia (flor vermelha)").." • no Café")
                    for _=1,20 do
                        if not valid() then break end
                        task.wait(0.25)
                    end
                else
                    break
                end
            end
            if not valid() then return end
            if not (hasFlower("red") and hasFlower("blue") and hasFlower("yellow")) then
                return "Alchemist • prazo da etapa esgotado aguardando flores • retomando depois",false,true
            end
            if not talkAlchemist("voltando ao Alchemist") then return end

            local data=me:FindFirstChild("Data")
            local beli=data and data:FindFirstChild("Beli")
            if beli and tonumber(beli.Value) and beli.Value<500000 then
                return "Alchemist • flores prontas • faltam Beli (500 mil)",false,true
            end
            for _=1,2 do
                if not valid() then return end
                status(raceName().." • Alchemist • entregando flores (V2)")
                send("Alchemist","1")
                task.wait(0.5)
                if not valid() then return end
                send("Alchemist","2")
                task.wait(0.8)
                if not valid() then return end
                send("Alchemist","3")
                for _=1,12 do
                    if not valid() then return end
                    if not hasFlower("red") and not hasFlower("blue")
                        and not hasFlower("yellow") then
                        return "Raça V2 obtido",true
                    end
                    task.wait(0.25)
                end
            end
            return "Alchemist • entrega não confirmada • confira as flores",false,true
        end

        local function zProgress()
            local ok,z=pcall(send,"ZQuestProgress")
            if ok and type(z)=="table" then return z end
            return {}
        end

        local arowePivot=CFrame.new(-1988.91467,124.960747,-70.8963623,0.578770697,-0.0452852063,0.814231873,0.00118156755,0.998502433,0.0546939224,-0.815489411,-0.030693166,0.577957511)
        local function aroweCF()
            local folder=workspace:FindFirstChild("NPCs")
            local npc=folder and (folder:FindFirstChild("arowe") or folder:FindFirstChild("Arowe"))
            if npc then
                local ok,pivot=pcall(function() return npc:GetPivot() end)
                if ok and pivot and (pivot.Position-arowePivot.Position).Magnitude<200 then
                    return pivot*CFrame.new(0,2,4)
                end
            end
            return arowePivot*CFrame.new(0,2,4)
        end
        local function bossTimer(bossName)
            if not hub.respawnTimers then return end
            local ok,timers=pcall(hub.respawnTimers)
            if not ok or type(timers)~="table" then return end
            local key=bossName:lower():gsub("[^%w]","")
            if timers[key] then return timers[key] end
            for name,timer in pairs(timers) do
                if name:find(key,1,true) or key:find(name,1,true) then
                    return timer
                end
            end
        end
        local function donSwanTimer() return bossTimer("Don Swan") end

        local function bossAlive(bossName)
            local want=bossName:lower()
            local function check(npc)
                if type(npc)~="Instance" or not npc:IsA("Model") then return false end
                if not npc.Name:lower():find(want,1,true) then return false end
                local life=npc:FindFirstChildOfClass("Humanoid")
                return life~=nil and life.Health>0
            end
            for _,folderName in ipairs({"Enemies","Characters"}) do
                local folder=workspace:FindFirstChild(folderName)
                if folder then
                    for _,npc in ipairs(folder:GetChildren()) do
                        if check(npc) then return true end
                    end
                end
            end
            for _,npc in ipairs(workspace:GetChildren()) do
                if check(npc) then return true end
            end
            return false
        end
        local function donSwanAlive() return bossAlive("Don Swan") end

        local function bossObserve(bossName)
            local want=bossName:lower()
            local dead,deadPos
            local function check(npc)
                if type(npc)~="Instance" or not npc:IsA("Model") then return end
                if not npc.Name:lower():find(want,1,true) then return end
                local life=npc:FindFirstChildOfClass("Humanoid")
                if not life then return end
                local part=npc:FindFirstChild("HumanoidRootPart")
                    or npc.PrimaryPart
                    or npc:FindFirstChildWhichIsA("BasePart")
                local pos=part and part.Position
                if life.Health>0 then return npc,pos end
                dead,deadPos=npc,pos
            end
            for _,folderName in ipairs({"Enemies","Characters"}) do
                local folder=workspace:FindFirstChild(folderName)
                if folder then
                    for _,npc in ipairs(folder:GetChildren()) do
                        local alive,pos=check(npc)
                        if alive then return alive,pos,false end
                    end
                end
            end
            for _,npc in ipairs(workspace:GetChildren()) do
                local alive,pos=check(npc)
                if alive then return alive,pos,false end
            end
            return dead,deadPos,dead~=nil
        end

        local fruitOver1M={Buddha=true,Phoenix=true,Portal=true,Rumble=true,
            Pain=true,Gravity=true,Mammoth=true,["T-Rex"]=true,Dough=true,
            Shadow=true,Venom=true,Control=true,Gas=true,Spirit=true,
            Dragon=true,Leopard=true,Kitsune=true,Yeti=true,Tiger=true,
            Sound=true,Creation=true}
        local function refreshFruitValues()
            local ok,rows=pcall(send,"GetFruits")
            if not ok or type(rows)~="table" then return end
            local found={}
            for _,entry in pairs(rows) do
                if type(entry)=="table" and type(entry.Name)=="string"
                    and tonumber(entry.Price) and tonumber(entry.Price)>1000000 then

                    local half=(#entry.Name-1)/2
                    local base=entry.Name:sub(1,half)==entry.Name:sub(half+2)
                        and entry.Name:sub(1,half)
                        or entry.Name:match("^(.+)%-.+$") or entry.Name
                    found[base]=tonumber(entry.Price)
                end
            end
            if next(found) then fruitOver1M=found end
        end
        local function fruitBase(name)
            if type(name)~="string" then return end

            if fruitOver1M[name] then return name end
            local whole=name:match("^(.+) Fruit$")
            if whole and fruitOver1M[whole] then return whole end
            local half=(#name-1)/2
            local base=name:match("^(.+) Fruit$")
                or (name:sub(1,half)==name:sub(half+2) and name:sub(1,half))
                or name:match("^(.+)%-.+$") or name
            if fruitOver1M[base] then return base end
        end
        local function findFruitOver1M()
            refreshFruitValues()
            if not valid() then return end

            local best,bestPrice,bestTool
            for _,container in ipairs({me:FindFirstChildOfClass("Backpack"),char}) do
                if container then
                    for _,item in ipairs(container:GetChildren()) do
                        if item:IsA("Tool") then
                            local base=fruitBase(item:GetAttribute("OriginalName"))
                                or fruitBase(item.Name)
                            if base then
                                local price=tonumber(fruitOver1M[base]) or math.huge
                                if not best or price<bestPrice then
                                    best,bestPrice,bestTool=base,price,item
                                end
                            end
                        end
                    end
                end
            end
            if best then return best,"backpack",bestTool end

            local ok,inv=pcall(send,"GetFruitData")
            if not ok or type(inv)~="table" then
                ok,inv=pcall(send,"getInventoryFruits")
            end
            if ok and type(inv)=="table" then
                local function scan(t,depth)
                    if depth>3 then return end
                    for k,v in pairs(t) do
                        local base=fruitBase(type(v)=="string" and v
                            or type(v)=="table" and v.Name or k)
                        if base then return base end
                        if type(v)=="table" then
                            local inner=scan(v,depth+1)
                            if inner then return inner end
                        end
                    end
                end
                local base=scan(inv,1)
                if base then return base,"stored" end
            end

            local gui=me:FindFirstChildOfClass("PlayerGui")
            if gui then
                for _,rootName in ipairs({"Inventory","Main"}) do
                    local rootGui=gui:FindFirstChild(rootName)
                    local scope=rootGui
                    if rootName=="Main" then
                        scope=rootGui and rootGui:FindFirstChild("FruitInventory")
                    end
                    if scope then
                        for _,obj in ipairs(scope:GetDescendants()) do
                            if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                                local base=fruitBase(obj.Text)
                                if base then return base,"stored" end
                            end
                        end
                    end
                end
            end
        end

        local trevorPivot=CFrame.new(-337.387726,332.108459,643.476074,0.176266477,-0.172126472,0.969176233,0.0619539618,0.984580398,0.163594529,-0.982390881,0.0312080774,0.184212431)
        local function v3Stage(forceDon)
            local race=raceName()
            if race~="Human" and race~="Mink" and race~="Skypiea" then
                local steps={Fishman="derrotar um Sea Beast",
                    Skypiea="PvP manual (derrotar jogadores)"}
                local step=steps[race]
                if not step then

                    return "V3 de "..race.." ainda não mapeado",true
                end

                local ok,res=pcall(send,"Wenlocktoad","1")
                if ok and res==-2 then
                    return "V3 "..race.." já obtido (checker Wenlocktoad '1' = -2)",true
                end
                local seen
                if not ok then seen="checker Wenlocktoad '1' sem resposta"
                elseif type(res)=="table" then seen="checker Wenlocktoad '1' respondeu uma tabela"
                else seen="checker Wenlocktoad '1' = "..tostring(res):sub(1,40) end
                return "V3 "..race.." • etapa: "..step.." • faça manualmente e ligue de novo • "
                    ..seen.." • pagamento de 2M não automatizado (sem Wenlocktoad '2'/'3')",true
            end

            local v3Bosses={
                {enemy="Jeremy",ms="Jeremy [Lv. 850]",questLevel=850,step=1,bossLevel=850},

                {enemy="Orbitus",ms="Orbitus [Lv. 925]",questLevel=925,step=1,bossLevel=925,
                    point=CFrame.new(-2138.483887,73.39208984,-4326.455078,
                        -0.9562698603,7.272631564e-08,0.2924858332,
                        9.829623338e-08,1,7.272630853e-08,
                        -0.2924858332,9.829623338e-08,-0.9562698603)},
                {enemy="Diamond",ms="Diamond [Lv. 750]",questLevel=750,step=1,bossLevel=750},
            }
            local function wenlockState()

                local ok,res=pcall(send,"Wenlocktoad","1")
                if ok and type(res)=="number" then return res end
                return nil
            end

            local function deliverV3()
                if not go(aroweCF(),"voltando ao Arowe") then
                    return "Arowe • trajeto interrompido • retomando"
                end
                if not valid() then return end
                local data=me:FindFirstChild("Data")
                local beli=data and data:FindFirstChild("Beli")
                local beliBefore=beli and tonumber(beli.Value)
                if beliBefore and beliBefore<2000000 then
                    return "Arowe • chefes mortos • faltam Beli (2M)",false,true
                end
                for _=1,2 do
                    if not valid() then return end
                    status(raceName().." • Arowe • entregando quest (V3)")
                    send("Wenlocktoad","1")
                    task.wait(0.5)
                    if not valid() then return end
                    send("Wenlocktoad","3")
                    for _=1,12 do
                        if not valid() then return end
                        if wenlockState()==-2 then
                            if extraOptions.ChestFarm and extraOptions.ChestFarm:Get() then extraOptions.ChestFarm:Set(false) end
                            return "Raça V3 obtido",true
                        end
                        local now=beli and tonumber(beli.Value)
                        if beliBefore and now and beliBefore-now>=1900000 then
                            if extraOptions.ChestFarm and extraOptions.ChestFarm:Get() then extraOptions.ChestFarm:Set(false) end
                            return "Raça V3 obtido",true
                        end
                        task.wait(0.25)
                    end
                end
                return "Arowe • entrega do V3 não confirmada • confira o Beli",false,true
            end
            local function flamingoAccess()
                local ok,unlock=pcall(send,"GetUnlockables")
                return ok and type(unlock)=="table"
                    and unlock.FlamingoAccess==true
            end
            local function panelQuestActive()
                for _,boss in ipairs(v3Bosses) do
                    if panelMentions(boss.enemy) then return true end
                end
                return false
            end
            local state=wenlockState()
            if not valid() then return end
            if state==-2 then
                return "V3 Human já obtido (checker Wenlocktoad '1' = -2)",true
            end
            if state==2 then
                return deliverV3()
            end

            local donDone=zProgress().KilledIndraBoss==true
                or state~=nil or panelQuestActive() or flamingoAccess()
            local donRan=false
            if not donDone then
                donRan=true
                local timer=donSwanTimer()
                if timer then

                    return "V3 Human • Don Swan liberado • volta em "..timer.text.." • aguardando respawn"
                end

                local unlocked=false
                local okU,unlock=pcall(send,"GetUnlockables")
                if okU and type(unlock)=="table" and unlock.FlamingoAccess then
                    unlocked=true
                end
                if not unlocked and not donSwanAlive() then

                    local fruit,source,tool=findFruitOver1M()
                    if not valid() then return end
                    if not fruit then
                        return "Trevor • falta fruta de 1M+ pra liberar o Don Swan (se tiver guardada, abra o inventário uma vez ou ponha na mochila)",true
                    end
                    if source~="backpack" or not tool then

                        status(raceName().." • Trevor • tirando "..fruit.." do storage")
                        pcall(send,"LoadFruit",fruit.."-"..fruit)
                        task.wait(1)
                        local f2,s2,t2=findFruitOver1M()
                        if s2~="backpack" or not t2 then
                            pcall(send,"LoadFruit",fruit)
                            task.wait(1)
                            f2,s2,t2=findFruitOver1M()
                        end
                        if s2=="backpack" and t2 then
                            fruit,source,tool=f2,s2,t2
                        else
                            return "Trevor • "..fruit.." guardada • ponha na mochila e ligue de novo",true
                        end
                    end
                    if not go(trevorPivot*CFrame.new(0,2,4),"indo ao Trevor") then return end

                    if tool.Parent~=char then pcall(function() h:EquipTool(tool) end) end
                    task.wait(0.5)
                    if not valid() then return end
                    status(raceName().." • Trevor • entregando "..fruit)
                    send("TalkTrevor","1")
                    for _=1,20 do
                        if not valid() then return end
                        if donSwanAlive() or donSwanTimer() then
                            return v3Stage()
                        end
                        if not tool.Parent then

                            return "Trevor • "..fruit.." entregue • ligue de novo pra matar o Don Swan",true
                        end
                        task.wait(0.5)
                    end
                    return "Trevor • dê a "..fruit.." e grave o comando",true
                end

                local donSeenAlive,donDeadSince,donCheckAt,donCached=false,nil,0,false
                local function donSwanDone()
                    if donCached then return true end
                    local now=os.clock()
                    if now-donCheckAt<1 then return false end
                    donCheckAt=now
                    if zProgress().KilledIndraBoss then
                        donCached=true
                        return true
                    end
                    if donSwanAlive() then
                        donSeenAlive,donDeadSince=true,nil
                        return false
                    end
                    if donSeenAlive and donSwanTimer() then
                        donDeadSince=donDeadSince or now
                        if now-donDeadSince>=6 then
                            donCached=true
                            return true
                        end
                    end
                    return false
                end
                local done=farmStage(
                    {enemy="Don Swan",ms="Don Swan [Lv. 1000]",questLevel=1000,step=1,
                        bossLevel=1000,point=CFrame.new(2289.929932,14.40269852,662.6209717)},
                    "V3 Human • Don Swan",nil,
                    donSwanDone,
                    aroweCF())
                if not valid() then return end
                if not done then
                    local timer2=donSwanTimer()
                    if timer2 then
                        return "V3 Human • Don Swan volta em "..timer2.text.." • aguardando respawn"
                    end
                    return "V3 Human • Don Swan não confirmado • retomando"
                end
            end
            if not valid() then return end

            state=wenlockState()
            if not valid() then return end
            if state==-2 then
                return "V3 Human já obtido (checker Wenlocktoad '1' = -2)",true
            end
            if state==2 then
                return deliverV3()
            end

            local questActive=state==1 or panelQuestActive()

            if not questActive then

                if not go(aroweCF(),"indo ao Arowe") then
                    return "Arowe • trajeto interrompido • retomando"
                end
                status(raceName().." • Arowe • aceitando a quest V3")
                send("Wenlocktoad","1")
                task.wait(0.5)
                if not valid() then return end
                send("Wenlocktoad","2")
                task.wait(0.8)
                if not valid() then return end
                state=wenlockState()
                if state==-2 then
                    return "V3 Human já obtido (checker Wenlocktoad '1' = -2)",true
                end
                if state==2 then
                    return deliverV3()
                end
                if race=="Skypiea" and state~=1 then

                    for _=1,6 do
                        task.wait(0.4)
                        if not valid() then return end
                        state=wenlockState()
                        if state==1 or state==2 then break end
                    end
                    if state==2 then return deliverV3() end
                    if state~=1 then
                        return "Arowe • quest V3 Skypiea nao ativou (checker="
                            ..tostring(state)..") • retomando aceite",false,false
                    end
                    questActive=true
                end
                if state==nil and not panelQuestActive() and not donDone then

                    if not donRan then return v3Stage(true) end
                    return "Arowe • quest V3 não confirmou • confira se o Don Swan foi derrotado",true
                end
            end

            if race=="Mink" then
                if extraOptions.ChestFarm and not extraOptions.ChestFarm:Get() then
                    extraOptions.ChestFarm:Set(true)
                end
                return "V3 Mink • abrindo baús com o Farm de Baú • retomando pra conferir",false,true
            end

            if race=="Skypiea" then

                local Players=game:GetService("Players")
                local huntStartedAt=os.clock()
                local deadline=huntStartedAt+150
                local stickTarget,lockedTarget

                hub.huntIgnoreUntil=hub.huntIgnoreUntil or {}
                local ignoreUntil=hub.huntIgnoreUntil
                for plr,untilAt in pairs(ignoreUntil) do
                    if untilAt<=os.clock() or plr.Parent~=Players then
                        ignoreUntil[plr]=nil
                    end
                end
                local trackTarget,trackHp,trackSince=nil,nil,0
                local lastClickAt=0
                local function isSkypiea(plr)
                    local ok,raceValue=pcall(function()
                        return plr.Data.Race.Value
                    end)
                    return ok and raceValue=="Skypiea"
                end

                local function raceUnknown(plr)
                    local ok,raceValue=pcall(function()
                        return plr.Data.Race.Value
                    end)
                    return not ok or raceValue==nil or raceValue==""
                end

                local silentHook
                local hookOk,hookErr=pcall(function()
                    assert(type(getrawmetatable)=="function","getrawmetatable indisponível")
                    assert(type(setreadonly)=="function","setreadonly indisponível")
                    assert(type(newcclosure)=="function","newcclosure indisponível")
                    local mouse=me:GetMouse()
                    local mt=getrawmetatable(mouse)
                    assert(type(mt)=="table","metatable do Mouse indisponível")
                    local oldIndex=mt.__index
                    local installedIndex
                    installedIndex=newcclosure(function(self,key)
                        local targetPlayer=hub.pvpTarget
                        local targetCharacter=targetPlayer and targetPlayer.Character
                        local validTarget=targetPlayer and targetPlayer.Parent==Players
                            and isSkypiea(targetPlayer) and stickTarget
                            and stickTarget.Parent and targetCharacter
                            and stickTarget:IsDescendantOf(targetCharacter)
                        if validTarget and (key=="Hit" or key=="Target") then
                            local aimPart=targetCharacter:FindFirstChild("Head")
                                or targetCharacter:FindFirstChild("HumanoidRootPart")
                            if aimPart then
                                if key=="Hit" then return aimPart.CFrame end
                                return aimPart
                            end
                        end
                        if type(oldIndex)=="function" then
                            return oldIndex(self,key)
                        elseif type(oldIndex)=="table" then
                            return oldIndex[key]
                        end
                        return nil
                    end)
                    setreadonly(mt,false)
                    local assigned,assignErr=pcall(function() mt.__index=installedIndex end)
                    pcall(setreadonly,mt,true)
                    if not assigned then error(assignErr) end
                    silentHook=function()
                        pcall(function()
                            setreadonly(mt,false)

                            if mt.__index==installedIndex then
                                mt.__index=oldIndex
                            end
                            setreadonly(mt,true)
                        end)
                    end
                end)
                if not hookOk then
                    warn("[SK HUB] Aimbot silencioso indisponível: "..tostring(hookErr))
                    status(raceName().." • V3 Skypiea • caça ativa; Aimbot indisponível")
                end
                local stickConn=game:GetService("RunService").Heartbeat:Connect(function(dt)
                    local c=me.Character
                    local r=c and c:FindFirstChild("HumanoidRootPart")
                    local targetPlayer=hub.pvpTarget
                    if not (r and stickTarget and stickTarget.Parent
                        and targetPlayer and targetPlayer.Parent==Players
                        and isSkypiea(targetPlayer)) then return end
                    local dist=(r.Position-stickTarget.Position).Magnitude
                    if dist<250 then
                        r.CFrame=CFrame.lookAt(stickTarget.Position+Vector3.new(0,2,0)+stickTarget.CFrame.LookVector*4,stickTarget.Position)
                        r.AssemblyLinearVelocity=Vector3.zero
                    else

                        local dest=stickTarget.Position+Vector3.new(0,4,0)
                        local delta=dest-r.Position
                        local step=math.min(180*math.min(dt or 0.016,0.1),delta.Magnitude)
                        local pos=r.Position+delta.Unit*step
                        r.CFrame=CFrame.lookAt(pos,dest)
                        r.AssemblyLinearVelocity=Vector3.zero
                        r.AssemblyAngularVelocity=Vector3.zero
                    end
                end)
                local savedClick=Settings.AutoClick
                Settings.AutoClick=true
                local function restoreClick() Settings.AutoClick=savedClick end

                if hub.setHuntNoclip then hub.setHuntNoclip(true) end
                local huntCleaned=false
                local function cleanupHunt()
                    if huntCleaned then return end
                    huntCleaned=true
                    if hub.cleanupHunt==cleanupHunt then hub.cleanupHunt=nil end
                    hub.pvpTarget=nil
                    if silentHook then pcall(silentHook) end
                    stickConn:Disconnect()
                    restoreClick()
                    if hub.setHuntNoclip then hub.setHuntNoclip(false) end
                end
                hub.cleanupHunt=cleanupHunt
                local prevTarget,prevHum,lastStateCheck=nil,nil,0
                local function checkDeliver(retries)
                    for i=1,retries do
                        local st=wenlockState()
                        if st==2 then return true end
                        if i<retries then task.wait(0.3) end
                        if not valid() then return false end
                    end
                    return false
                end
                local huntOk,huntA,huntB,huntC=pcall(function()
                while valid() and os.clock()<deadline do

                    if prevTarget and (prevTarget.Parent~=Players
                        or not prevHum or not prevHum.Parent
                        or prevHum.Health<=0) then
                        status(raceName().." • V3 Skypiea • Angel derrotado • conferindo quest")
                        local dead=prevTarget
                        prevTarget,prevHum,lockedTarget,stickTarget=nil,nil,nil,nil
                        hub.pvpTarget=nil
                        if checkDeliver(10) then cleanupHunt() return deliverV3() end
                        status(raceName().." • V3 Skypiea • quest ainda nao completou apos matar "
                            ..dead.Name.." • seguindo caca")
                    end
                    if os.clock()-lastStateCheck>=0.5 then
                        lastStateCheck=os.clock()
                        if wenlockState()==2 then cleanupHunt() return deliverV3() end
                    end

                    local now=os.clock()
                    local myC=me.Character
                    local myR=myC and myC:FindFirstChild("HumanoidRootPart")
                    local near,nearRoot,nearHum,nearDist
                    local lockRoot,lockHum,lockDist
                    for _,plr in ipairs(Players:GetPlayers()) do
                        if plr~=me and isSkypiea(plr)
                            and not (ignoreUntil[plr] and ignoreUntil[plr]>now) then
                            local c=plr.Character
                            local r=c and c:FindFirstChild("HumanoidRootPart")
                            local h=c and c:FindFirstChildOfClass("Humanoid")
                            if r and h and h.Health>0 and myR then
                                local dist=(r.Position-myR.Position).Magnitude

                                if dist<20000 then
                                    if plr==lockedTarget then
                                        lockRoot,lockHum,lockDist=r,h,dist
                                    end
                                    if not nearDist or dist<nearDist then
                                        near,nearRoot,nearHum,nearDist=plr,r,h,dist
                                    end
                                end
                            end
                        end
                    end
                    local target,targetRoot,targetHum,bestDist
                    if lockedTarget and lockRoot
                        and (lockDist<=80 or not near or near==lockedTarget
                            or nearDist>=lockDist-150) then
                        target,targetRoot,targetHum,bestDist=
                            lockedTarget,lockRoot,lockHum,lockDist
                    elseif near then
                        target,targetRoot,targetHum,bestDist=
                            near,nearRoot,nearHum,nearDist
                    end

                    if not target and lockedTarget and myR
                        and isSkypiea(lockedTarget)
                        and lockedTarget.Parent==Players
                        and not (ignoreUntil[lockedTarget]
                            and ignoreUntil[lockedTarget]>now) then
                        local c=lockedTarget.Character
                        local r=c and c:FindFirstChild("HumanoidRootPart")
                        local h=c and c:FindFirstChildOfClass("Humanoid")
                        if r and h and h.Health>0 then
                            local dist=(r.Position-myR.Position).Magnitude
                            if dist<20000 then
                                target,targetRoot,targetHum,bestDist=
                                    lockedTarget,r,h,dist
                            end
                        end
                    end
                    if not target then

                        local ignoredNear,ignoredUntil
                        if myR then
                            for _,plr in ipairs(Players:GetPlayers()) do
                                if plr~=me and isSkypiea(plr)
                                    and ignoreUntil[plr]
                                    and ignoreUntil[plr]>now then
                                    local c=plr.Character
                                    local r=c and c:FindFirstChild("HumanoidRootPart")
                                    local h=c and c:FindFirstChildOfClass("Humanoid")
                                    if r and h and h.Health>0
                                        and (r.Position-myR.Position).Magnitude<1000 then
                                        ignoredNear,ignoredUntil=plr,ignoreUntil[plr]
                                        break
                                    end
                                end
                            end
                        end
                        if ignoredNear then
                            ignoreUntil[ignoredNear]=math.min(ignoredUntil,now+20)
                            cleanupHunt()
                            while valid() and os.clock()<ignoreUntil[ignoredNear] do
                                status(raceName().." • V3 Skypiea • Angel perto ("
                                    ..ignoredNear.Name..") sem tomar dano • aguardando pra tentar de novo")
                                if ignoredNear.Parent~=Players then break end
                                local c=ignoredNear.Character
                                local h=c and c:FindFirstChildOfClass("Humanoid")
                                if not h or h.Health<=0 then break end
                                task.wait(0.5)
                            end
                            return "V3 Skypiea • retomando caça",false,false
                        end

                        if myR and now-huntStartedAt<8 then
                            local unknownNear=false
                            for _,plr in ipairs(Players:GetPlayers()) do
                                if plr~=me and raceUnknown(plr) then
                                    local c=plr.Character
                                    local r=c and c:FindFirstChild("HumanoidRootPart")
                                    local h=c and c:FindFirstChildOfClass("Humanoid")
                                    if r and h and h.Health>0
                                        and (r.Position-myR.Position).Magnitude<2000 then
                                        unknownNear=true
                                        break
                                    end
                                end
                            end
                            if unknownNear then
                                status(raceName().." • V3 Skypiea • aguardando raça dos players replicar")
                                task.wait(0.5)
                                continue
                            end
                        end
                        cleanupHunt()

                        local attempt=0
                        while valid() do
                            attempt+=1
                            status(raceName().." • V3 Skypiea • nenhum Angel neste servidor • trocando (tentativa "..attempt..")")
                            if hub.serverHop then
                                local requested=hub.serverHop()
                                if requested==false then
                                    status(raceName().." • V3 Skypiea • Server Hop já está em andamento")
                                end
                            else
                                status(raceName().." • V3 Skypiea • Server Hop indisponível")
                            end
                            local hopDeadline=os.clock()+15
                            while valid() and os.clock()<hopDeadline do
                                task.wait(0.5)
                                local c=me.Character
                                local r=c and c:FindFirstChild("HumanoidRootPart")
                                if r then
                                    for _,plr in ipairs(Players:GetPlayers()) do
                                        if plr~=me and isSkypiea(plr) then
                                            local pc=plr.Character
                                            local pr=pc and pc:FindFirstChild("HumanoidRootPart")
                                            local ph=pc and pc:FindFirstChildOfClass("Humanoid")
                                            if pr and ph and ph.Health>0 then
                                                local dist=(pr.Position-r.Position).Magnitude
                                                local ignored=ignoreUntil[plr]
                                                    and ignoreUntil[plr]>os.clock()

                                                if dist<1000 or (not ignored and dist<20000) then
                                                    if ignored then
                                                        ignoreUntil[plr]=math.min(ignoreUntil[plr],os.clock()+20)
                                                    end
                                                    return "V3 Skypiea • Angel apareceu • retomando caça",false,false
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                        end
                        return
                    end

                    if trackTarget~=target or not trackHp
                        or targetHum.Health<trackHp-0.5 then
                        trackTarget,trackHp,trackSince=
                            target,targetHum.Health,now
                    elseif now-trackSince>((bestDist and bestDist<=70) and 12 or 60) then
                        ignoreUntil[target]=now+120
                        status(raceName().." • V3 Skypiea • "..target.Name
                            .." não toma dano • indo pro próximo")
                        lockedTarget,stickTarget=nil,nil
                        hub.pvpTarget=nil
                        trackTarget,trackHp=nil,nil
                        task.wait(0.1)
                        continue
                    elseif targetHum.Health>trackHp then
                        trackHp=targetHum.Health
                    end
                    stickTarget=targetRoot hub.pvpTarget=target lockedTarget=target
                    prevTarget,prevHum=target,targetHum
                    status(raceName().." • V3 Skypiea • caçando "..target.Name
                        .." • "..math.floor(bestDist or 0).."m")
                    local myChar=me.Character
                    local myRoot=myChar and myChar:FindFirstChild("HumanoidRootPart")
                    local myHum=myChar and myChar:FindFirstChildOfClass("Humanoid")
                    if myRoot and myHum and myHum.Health>0 then
                        if (myRoot.Position-targetRoot.Position).Magnitude>250 then

                            if hub.questTween then hub.questTween:Cancel() end
                        elseif (myRoot.Position-targetRoot.Position).Magnitude>60 then
                            myRoot.CFrame=targetRoot.CFrame*CFrame.new(0,4,6)
                            myRoot.AssemblyLinearVelocity=Vector3.zero
                        else
                            myRoot.CFrame=targetRoot.CFrame*CFrame.new(0,3,5)
                            myRoot.AssemblyLinearVelocity=Vector3.zero

                            local pack=me:FindFirstChild("Backpack")
                            local tools={}
                            for _,holder in ipairs({myChar,pack}) do
                                if holder then
                                    for _,tool in ipairs(holder:GetChildren()) do
                                        if tool:IsA("Tool") then tools[#tools+1]=tool end
                                    end
                                end
                            end
                            if #tools>0 then
                                local idx=math.floor(os.clock()/1.2)%#tools+1
                                if tools[idx].Parent~=myChar then
                                    pcall(function() myHum:EquipTool(tools[idx]) end)
                                end
                            end
                            if not myChar:FindFirstChild("HasBuso") then
                            local remote=game:GetService("ReplicatedStorage")
                                :WaitForChild("Remotes"):WaitForChild("CommF_")
                            task.spawn(function()
                                pcall(function() remote:InvokeServer("Buso") end)
                            end)
                        end

                        local vim=game:GetService("VirtualInputManager")
                        if os.clock()-lastClickAt>=0.25 then
                            lastClickAt=os.clock()
                            local equipped=myChar:FindFirstChildOfClass("Tool")
                            if equipped then
                                pcall(function() equipped:Activate() end)
                            end
                            pcall(function()
                                local cam=workspace.CurrentCamera
                                local size=cam and cam.ViewportSize or Vector2.new(1000,800)
                                vim:SendMouseButtonEvent(size.X/2,size.Y/3,0,true,game,0)
                                vim:SendMouseButtonEvent(size.X/2,size.Y/3,0,false,game,0)
                            end)
                        end
                            for _,key in ipairs({Enum.KeyCode.Z,Enum.KeyCode.X,Enum.KeyCode.C,Enum.KeyCode.V,Enum.KeyCode.F}) do
                                pcall(function()
                                    vim:SendKeyEvent(true,key,false,game)
                                    vim:SendKeyEvent(false,key,false,game)
                                end)
                            end
                        end
                    end
                    task.wait(0.1)
                end
                if not valid() then return end
                return "V3 Skypiea • caça PvP retomando",false,true
                end)
                cleanupHunt()
                if not huntOk then error(huntA,0) end
                return huntA,huntB,huntC
            end

            local killed={}
            local allKilled=false
            for round=1,6 do
                if not valid() then return end
                if wenlockState()==2 then break end
                local waiting={}
                local progressed=false
                for _,boss in ipairs(v3Bosses) do
                    if not valid() then return end
                    if not killed[boss.enemy] then
                        local timer=bossTimer(boss.enemy)
                        if timer and not bossAlive(boss.enemy) then
                            waiting[#waiting+1]=boss.enemy.." "..timer.text
                        else
                            local seenAlive,deadSince,checkAt,cached=false,nil,0,false
                            local lastPos,goneSince,wenlockAt=nil,nil,0

                            local timerArmed=timer==nil
                            local panelHad=panelMentions(boss.enemy)
                            local function bossDone()
                                if cached then return true end
                                local now=os.clock()
                                if now-checkAt<0.5 then return false end
                                checkAt=now

                                if now-wenlockAt>=5 then
                                    wenlockAt=now
                                    if wenlockState()==2 then cached=true return true end
                                end
                                if panelHad and not panelMentions(boss.enemy) then
                                    cached=true return true
                                end
                                local respawn=bossTimer(boss.enemy)
                                if not respawn then
                                    timerArmed=true
                                    deadSince=nil
                                end
                                local model,pos,isDead=bossObserve(boss.enemy)
                                if model and not isDead then
                                    seenAlive,deadSince,goneSince=true,nil,nil
                                    lastPos=pos or lastPos
                                    boss.note="chefe vivo"
                                    return false
                                end
                                local myChar=me.Character
                                local myRoot=myChar and myChar:FindFirstChild("HumanoidRootPart")
                                local function nearPoint(point)
                                    return point and myRoot
                                        and (myRoot.Position-point).Magnitude<=200
                                end

                                if model and isDead then
                                    if seenAlive then
                                        boss.note="morto confirmado"
                                        cached=true return true
                                    end
                                    if nearPoint(pos) then
                                        goneSince=goneSince or now
                                        boss.note="corpo morto, confirmando a morte"
                                        if now-goneSince>=3 then
                                            boss.note="morto confirmado"
                                            cached=true return true
                                        end
                                        return false
                                    end
                                end

                                if respawn and timerArmed then
                                    deadSince=deadSince or now
                                    boss.note="respawn "..respawn.text..
                                        ", confirmando a morte"
                                    if now-deadSince>=3 then
                                        boss.note="morto confirmado (timer)"
                                        cached=true return true
                                    end
                                    return false
                                end
                                if not seenAlive then

                                    if not respawn and boss.point
                                        and nearPoint(boss.point.Position) then
                                        goneSince=goneSince or now
                                        boss.note="ausente no ponto, confirmando a morte"
                                        if now-goneSince>=8 then
                                            boss.note="morto confirmado (ausente no ponto)"
                                            cached=true return true
                                        end
                                        return false
                                    end
                                    goneSince=nil
                                    boss.note=respawn
                                        and ("respawn "..respawn.text)
                                        or "procurando o chefe"
                                    return false
                                end

                                if nearPoint(lastPos) then
                                    goneSince=goneSince or now
                                    boss.note="sumiu, confirmando a morte"
                                    if now-goneSince>=3 then
                                        boss.note="morto confirmado"
                                        cached=true return true
                                    end
                                else
                                    goneSince=nil
                                    boss.note="chefe fora de vista"
                                end
                                return false
                            end
                            boss.note=nil
                            local done=farmStage(boss,"V3 Human • "..boss.enemy,
                                nil,bossDone,aroweCF(),90)
                            if not valid() then return end
                            if done then
                                killed[boss.enemy]=true
                                progressed=true
                            else
                                local t2=bossTimer(boss.enemy)
                                waiting[#waiting+1]=boss.enemy..
                                    (t2 and (" • respawn "..t2.text) or " • etapa não confirmada em 90s")
                            end
                        end
                    end
                end
                allKilled=true
                for _,boss in ipairs(v3Bosses) do
                    if not killed[boss.enemy] then allKilled=false break end
                end
                if allKilled then break end
                if not progressed then

                    return "V3 Human • aguardando respawn: "..
                        table.concat(waiting," • ")
                end
            end
            if not valid() then return end
            if not allKilled and wenlockState()~=2 then
                return "V3 Human • chefes ainda não confirmados • retomando"
            end

            return deliverV3()
        end

        local function afterBartilo()
            local ok,res=pcall(send,"Alchemist","1")

            if not ok then return "Alchemist • checker sem resposta • retomando depois",false,true end
            if token.race=="V2" then
                if res==-2 then return "V2 já obtido",true end
                return alchemistStage()
            end
            if res~=-2 then return "V3 • precisa do V2 primeiro (liga o Auto Raça V2)",true end
            return v3Stage()
        end

        if token.race=="V3" then
            local ok,res=pcall(send,"Alchemist","1")
            if ok and res~=-2 then return "V3 • precisa do V2 primeiro (liga o Auto Raça V2)",true end
            if not ok then return "Alchemist • checker sem resposta • retomando depois",false,true end
        end
        local p=progress()
        if not valid() then return end
        if p.KilledBandits and p.KilledSpring and p.DidPlates then
            return afterBartilo()
        end
        if not p.KilledBandits then
            if not ensureQuest(1) then return end
            local done=farmStage(
                {enemy="Swan Pirate",ms="Swan Pirate [Lv. 775]",questLevel=775,step=1},
                "Bartilo • Swan Pirates","KilledBandits")
            if not valid() then return end
            if not done then return "Bartilo • Swan Pirates • retomando" end
            p=progress()
        end
        if p.KilledBandits and not p.KilledSpring then
            if not ensureQuest(2) then return end
            local done=farmStage(
                {enemy="Jeremy",ms="Jeremy [Lv. 850]",questLevel=850,step=2,bossLevel=850},
                "Bartilo • Jeremy","KilledSpring")
            if not valid() then return end
            if not done then return "Bartilo • Jeremy não confirmado • retomando" end
            p=progress()
        end
        if p.KilledSpring and not p.DidPlates then

            if not go(bartiloCF(),"falando com Bartilo") then return end
            send("BartiloQuestProgress","Bartilo")
            task.wait(0.5)
            local platePos={
                Vector3.new(-1850.5,13.2,1750.9),Vector3.new(-1858.9,19.4,1712.0),
                Vector3.new(-1803.9,16.6,1750.9),Vector3.new(-1858.6,16.9,1724.8),
                Vector3.new(-1869.5,16.0,1681.0),Vector3.new(-1800.1,16.5,1684.5),
                Vector3.new(-1819.3,14.8,1717.9),Vector3.new(-1813.5,14.9,1724.8),
            }
            local function findPlates()
                local map=workspace:FindFirstChild("Map")
                local dress=map and map:FindFirstChild("Dressrosa")
                return dress and dress:FindFirstChild("BartiloPlates")
            end
            for attempt=1,2 do
                if not valid() then return end

                if not go(CFrame.new(-1835,22,1716),"Bartilo • placas do Colosseum") then return end
                local plates=findPlates()
                for i=1,8 do
                    if not valid() then return end
                    status(raceName().." • Bartilo • placas "..i.."/8")
                    local plate=plates and plates:FindFirstChild("Plate"..i)
                    local pos=plate and plate:IsA("BasePart") and plate.Position or platePos[i]

                    root.CFrame=CFrame.new(pos+Vector3.new(0,1,0))
                    root.AssemblyLinearVelocity=Vector3.zero
                    root.AssemblyAngularVelocity=Vector3.zero
                    if not valid() then return end
                    if plate and plate:IsA("BasePart") and type(firetouchinterest)=="function" then
                        pcall(firetouchinterest,root,plate,0)
                        task.wait(0.15)
                        pcall(firetouchinterest,root,plate,1)
                    end
                    task.wait(0.4)
                end
                task.wait(1)
                if not valid() then return end
                if progress().DidPlates then
                    return afterBartilo()
                end
                if attempt==1 then
                    status(raceName().." • Bartilo • placas não confirmaram, tentando de novo")
                    task.wait(1)
                end
            end
            return "Bartilo • placas não liberaram • confere a ordem na mesa da mansão",false,true
        end
        if progress().DidPlates then
            return afterBartilo()
        end
        return "Bartilo • verificando progresso"
    end
    task.spawn(function()
        while not hub.dead do
            task.wait(0.5)
            local mode=extraOptions.RaceV2:Get() and "V2" or extraOptions.RaceV3:Get() and "V3" or nil
            if hub.dead or not mode then continue end
            local data=me:FindFirstChild("Data")
            local level=data and data:FindFirstChild("Level")
            if not hub:seaPlace() then status(raceName().." • identificando mar")
            elseif hub:seaPlace()~=4442272183 then

                status(raceName().." • disponível apenas no segundo mar")
            elseif not level or level.Value<850 then status(raceName().." • aguardando nível 850")
            elseif hub.teacherTrip or hub.collectingFruit or (hub.seaTrip and not hub.seaTrip.race)
                or (hub.questTween and not demo.AutoFarmLevel) then status(raceName().." • aguardando fim do trajeto")
            else
                local token={serial=hub.stopSerial,race=mode}
                hub.seaTrip=token
                if demo.AutoFarmLevel then onFarmLevel(false) end
                local ok,msg,done,longWait=pcall(run,token)
                if hub.stopRaceFarm then hub.stopRaceFarm() end
                if hub.dead or hub.seaTrip~=token then continue end
                hub.seaTrip=nil
                if not done and autoFarmLevel:Get() then onFarmLevel(true) end
                if not ok then warn("SK Raça: "..tostring(msg)) if hub.farmLog then hub.farmLog("RACA","erro: "..tostring(msg)) end msg="erro na missão: "..tostring(msg):sub(1,80) end
                if done then
                    extraOptions["Race"..mode]:Set(false)
                    status(raceName().." • "..tostring(msg))
                else
                    status(raceName().." • "..tostring(msg or "retomando missão"))
                    local waits=longWait and 240 or 30
                    for _=1,waits do
                        if hub.dead or not extraOptions["Race"..mode]:Get() then break end
                        task.wait(0.25)
                    end
                end
            end
        end
    end)
end
