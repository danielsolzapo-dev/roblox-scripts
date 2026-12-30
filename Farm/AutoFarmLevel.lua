onFarmLevel=function(enabled)
    if not enabled then
        if customFarm.mode=="boss" or customFarm.mode=="race" then bosses.enabled=hub.includeBosses:Get() end
        if customFarm.mode=="race" then hub.raceTarget=nil restoreRaceAutoClick() end
        customFarm.mode=nil
        if materialFarmToggle then materialFarmToggle:Set(false,true) end
        if bossFarmToggle then bossFarmToggle:Set(false,true) end
        resetFarmTargetInfo()
    end
    hub.endObservation()
    farmRun=farmRun+1
    bosses.visiting,bosses.seeking=nil,nil
    busoOnSpawn=nil
    hoverStep=nil
    if hub.questTween then hub.questTween:Cancel() end
    local run=farmRun
    hub.restoreFarmView()
    demo.AutoFarmLevel=enabled
    _G.AutoAcceptQuest=enabled
    demo.quest=nil
    if not enabled then questStatus:Set("Desligado",true) return end
    local player=Players.LocalPlayer
    local function active()
        return run==farmRun and not hub.dead and _G.AutoAcceptQuest
    end

    local lastBusoCharacter
    busoOnSpawn=function(character)
        if not active() or not character or character==lastBusoCharacter then return end
        lastBusoCharacter=character
        task.spawn(function()
            for _=1,50 do
                if not active() or player.Character~=character then return end
                if character:FindFirstChild("HasBuso") then return end
                local human=character:FindFirstChildOfClass("Humanoid")
                local remotes=storage:FindFirstChild("Remotes")
                local remote=remotes and remotes:FindFirstChild("CommF_")
                if human and human.Health>0 and remote and remote:IsA("RemoteFunction") then
                    local ok,err=hub.invokeTimeout(remote,5,"Buso")
                    if not ok then warn("[SK HUB] Buso: "..tostring(err)) end
                    return
                end
                task.wait(0.1)
            end
        end)
    end
    busoOnSpawn(player.Character)
    local function status(msg)
        if active() then hub.farmLog("FARM",msg) questStatus:Set(msg,true) end
    end
    local pending
    local function canRequest()
        local hidden=questHidden()
        if hidden~=nil then return hidden end
        local main=playerGui:FindFirstChild("Main")
        return main~=nil and not main:FindFirstChild("Quest")
    end
    local mission
    local nextQuest={}

    local function bridge(character,root,human)
        local point=root.CFrame
        local function hold()
            if not active() or player.Character~=character or root.Parent~=character
                or human.Parent~=character or human.Health<=0 then
                if hoverStep==hold then hoverStep=nil end
                return
            end
            root.AssemblyLinearVelocity=Vector3.zero
            if hub.questTween then
                point=root.CFrame
            else
                if hub.motionTrace then hub.motionTrace("PAUSA",root,point.Position) end
                root.CFrame=point
            end
        end
        hoverStep=hold
        hold()
    end
    local function meleeIn(container)
        if not container then return end
        for _,item in ipairs(container:GetChildren()) do
            if item:IsA("Tool") and (item.ToolTip=="Melee" or item.Name=="Melee") then
                return item
            end
        end
    end
    local function travelToEnemy(result)
        pending=nil
        local boss=(mission or result).boss
        local deadlineBoss=os.clock()+120
        local lastHP=0
        mission=mission or result
        demo.quest=mission
        local character=player.Character
        local root=character and character:FindFirstChild("HumanoidRootPart")
        local human=character and character:FindFirstChildOfClass("Humanoid")
        if not root or not human or human.Health<=0 then return status("Aguardando personagem") end
        local function fighting()

            local panelOk=customFarm.mode=="race" or questHidden()==false
            return active() and player.Character==character and root.Parent==character
                and human.Health>0 and panelOk
                and ((boss and Settings.AutoClick and os.clock()<deadlineBoss and bosses.ready(boss))
                    or not boss)
        end
        local prison=not boss and mission.NaemQuest=="PrisonerQuest"
        local village=not boss and hub.villageFarm(mission)
        local danger,nextScan=nil,0
        local function safeZone(p)
            if not village then return true end
            if os.clock()>=nextScan then
                nextScan=os.clock()+0.25
                danger=hub.villageDanger(workspace:FindFirstChild("Enemies"))
            end
            return hub.outsideBoss(p,danger)
        end
        local monkeys=mission.NaemQuest=="JungleQuest" and mission.LevelQuest==1 and not boss
        local snowBandits=mission.NaemQuest=="SnowQuest" and mission.LevelQuest==1
        local lastCombatPoint,pointHeight
        local formation={slots={}}
        local route=mission.patrol
        local index,nextMove=1,0
        local desert=mission.NameMon=="Desert Officer"
        local groundParams
        if desert then
            groundParams=RaycastParams.new()
            groundParams.RespectCanCollide=true
            groundParams.FilterType=Enum.RaycastFilterType.Exclude
            groundParams.FilterDescendantsInstances={character,workspace:FindFirstChild("Enemies")}
        end
        local function desertGround(position)
            local hit=workspace:Raycast(position+Vector3.new(0,2,0),Vector3.new(0,-24,0),groundParams)
            if not hit or hit.Material==Enum.Material.Water then return false end
            local name=hit.Instance.Name:lower()
            return name~="water" and name~="sea" and name~="ocean" and hit.Normal.Y>=0.5
        end
        local function inArea(position)
            if not safeZone(position) then return false end
            if desert and not desertGround(position) then return false end
            if monkeys then return true end
            if not route or hub:seaPlace()~=2753915549 then return true end
            for _,point in ipairs(route) do
                if (point.Position-position).Magnitude<=100 then return true end
            end
            return false
        end
        while fighting() do
            local enemies=workspace:FindFirstChild("Enemies")
            local enemy,part,life
            local nearest=math.huge
            local pending
            local retreat=village and not safeZone(root.Position)
            if enemies and not retreat then
                for _,npc in ipairs(enemies:GetChildren()) do
                    if (boss and npc==boss.npc) or (not boss and (npc.Name==mission.NameMon or npc.Name==mission.Ms))
                        or (not boss and mission.NaemQuest=="SkyExp1Quest" and npc.Name==mission.Ms:match("^(.-) %["))
                        or (monkeys and hub.isMonkeyName(npc.Name))
                        or (not boss and snowBandits and hub.isSnowBandit(npc.Name)) then
                        local p=npc:FindFirstChild("HumanoidRootPart")
                        local h=npc:FindFirstChildOfClass("Humanoid")
                        if p and h and h.Health>0 and skipActive(npc) then
                            local pause=skippedNPCs[npc]
                            if not pending or pause.untilTime<pending.untilTime then pending=pause end
                        elseif p and h and h.Health>0 and inArea(p.Position) then
                            local distance=(root.Position-p.Position).Magnitude
                            if not boss and (village or mission.NaemQuest=="DesertQuest") and distance<65 and h.MaxHealth>0 then
                                -- Bônus limitado para finalizar alvos próximos sem penalizar os saudáveis.
                                distance-=math.min(24,65-distance)*(1-math.clamp(h.Health/h.MaxHealth,0,1))
                            end
                            if distance<nearest then
                                nearest,enemy,part,life=distance,npc,p,h
                            end
                        end
                    end
                end
            end
            if not enemy then
                formation={slots={}}
                if desert and lastCombatPoint and not desertGround(lastCombatPoint.Position-Vector3.new(0,pointHeight,0)) then
                    lastCombatPoint=nil
                end
                if retreat then
                    -- Recuo único para fora do alcance enquanto o boss ocupa a área.
                    local safeHeight=danger.Y+54
                    local away=CFrame.new(Vector3.new(root.Position.X,safeHeight,root.Position.Z))
                    status("Afastando do boss")
                    if not tweenToQuest(root,away,fighting) or not fighting() then break end
                    lastCombatPoint,pointHeight=away,hub.farmHeight()
                end
                if monkeys and route then pending=nil end
                if prison and route and pending and pending.reason=="Obstáculo" then
                    pending=nil
                    if not lastCombatPoint then nextMove=0 end
                end
                if pending then
                    status((pending.reason or "Alvo em pausa").." • nova tentativa em "..math.max(1,math.ceil(pending.untilTime-os.clock())).."s")
                else
                    status("Procurando "..mission.NameMon..(monkeys and route and (" • ponto "..index.."/"..#route) or ""))
                end
                if pending and not lastCombatPoint then
                    lastCombatPoint,pointHeight=root.CFrame,hub.farmHeight()
                elseif not pending and (not lastCombatPoint or (route and os.clock()>=nextMove)) then
                    local base=mission.CFrameMon or root.CFrame
                    if route then base=route[index] end
                    pointHeight=hub.farmHeight()
                    if prison and route then
                        local params=RaycastParams.new()
                        params.RespectCanCollide=true
                        params.FilterType=Enum.RaycastFilterType.Exclude
                        params.FilterDescendantsInstances={character,enemies,workspace:FindFirstChild("NPCs")}
                        local point,height=hub.prisonPoint(base.Position,params,inArea)
                        if not point then
                            index=index%#route+1
                            task.wait(0.25)
                            continue
                        end
                        base=CFrame.new(point)
                        pointHeight=height
                    end
                    local waitPoint=base+Vector3.new(0,pointHeight,0)
                    if not tweenToQuest(root,waitPoint,fighting) or not fighting() then break end
                    lastCombatPoint=waitPoint
                    if route then
                        index=index%#route+1
                        nextMove=os.clock()+2
                    end
                end
                if lastCombatPoint then
                    local function holdPosition()
                        if not fighting() then
                            if hoverStep==holdPosition then hoverStep=nil end
                            return
                        end
                        local goal=prison and lastCombatPoint or lastCombatPoint+Vector3.new(0,hub.farmHeight()-pointHeight,0)
                        if hub.motionTrace then hub.motionTrace("ESPERA",root,goal.Position) end
                        hub.stopFarmMotion(root)
                        root.CFrame=goal
                    end
                    hoverStep=holdPosition
                    holdPosition()
                    local deadline=os.clock()+0.5
                    repeat RunService.Heartbeat:Wait() until not fighting() or os.clock()>=deadline
                    if hoverStep==holdPosition then hoverStep=nil end
                end
            else
                local obstacles=RaycastParams.new()
                obstacles.RespectCanCollide=true
                obstacles.FilterType=Enum.RaycastFilterType.Exclude
                obstacles.FilterDescendantsInstances={character,enemies}
                local center
                local travelHeight,standOff=hub.farmHeight(),Vector3.zero
                local nextCheck,blocked=0,false
                local previous=part.Position
                local grouped=not boss and bringEnabled and bringLimit>1
                local rejected=false
                if grouped then
                    formation.slots[part]=nil
                    local old=formation.point
                    if old and (old-previous).Magnitude<=16
                        and hub.safeFarmFloor(old,obstacles,inArea)
                        and ((old-previous).Magnitude<0.1 or not workspace:Raycast(previous,old-previous,obstacles)) then
                        center=old
                    else
                        center=hub.combatCenter(previous,obstacles,inArea)
                        formation={point=center,slots={}}
                    end
                else
                    formation={slots={}}
                end
                local function validTarget()
                    if rejected or not fighting() or enemy.Parent~=enemies or part.Parent~=enemy
                        or life.Parent~=enemy or life.Health<=0 then return false end
                    if grouped~=(not boss and bringEnabled and bringLimit>1) then return false end
                    local p=part.Position
                    if not boss and ((p-previous).Magnitude>24 or (center and (p-center).Magnitude>22)) then
                        if hub.motionTrace then hub.motionTrace("RECUO",root,center or previous,part,life.Health) end
                        rejected=true
                        skippedNPCs[enemy]={reason="Recuo",untilTime=os.clock()+3,life=life,hp=life.Health}
                        return false
                    end
                    previous=p
                    if (center or prison) and os.clock()>=nextCheck then
                        nextCheck=os.clock()+0.4
                        if prison then
                            local origin=center or p
                            local point,height=hub.prisonPoint(origin,obstacles,inArea)
                            blocked=not point
                            if point then
                                travelHeight=height
                                if grouped and (point-origin).Magnitude>0.1 then
                                    center=point
                                    formation={point=center,slots={}}
                                elseif not grouped then
                                    standOff=point-origin
                                end
                            end
                        else
                            blocked=not hub.clearFarmBody(center+Vector3.new(0,hub.farmHeight(),0),obstacles)
                        end
                        if blocked and not prison then
                            local alternate=hub.openFarmPoint(p,obstacles,inArea)
                            if alternate then
                                center=alternate
                                formation={point=center,slots={}}
                                blocked=false
                            end
                        end
                        if blocked then
                            if hub.motionTrace then hub.motionTrace("OBSTACULO",root,center or p,part,life.Health) end
                            rejected=true
                            skippedNPCs[enemy]={reason="Obstáculo",untilTime=os.clock()+3,life=life,hp=life.Health}
                            formation={slots={}}
                            return false
                        end
                    end
                    if village and (not safeZone(root.Position) or (center and not safeZone(center))) then
                        if center and not safeZone(center) then skippedNPCs[enemy]={reason="Boss próximo",untilTime=os.clock()+2,life=life,hp=life.Health} end
                        formation={slots={}}
                        return false
                    end
                    return inArea(p)
                end
                status("Indo até "..enemy.Name)
                local function above()
                    return CFrame.new((center or part.Position+standOff)+Vector3.new(0,prison and travelHeight or hub.farmHeight(),0))
                end
                local function follow()
                    if not validTarget() then
                        if hoverStep==follow then hoverStep=nil end
                        if fighting() then hub.stopFarmMotion(root) end
                        return
                    end
                    lastCombatPoint,pointHeight=above(),prison and travelHeight or hub.farmHeight()
                    if hub.motionTrace then hub.motionTrace("COMBATE",root,lastCombatPoint.Position,part,life.Health) end
                    hub.stopFarmMotion(root)
                    root.CFrame=lastCombatPoint
                end
                local watch={}
                local attempts=hub.farmAttempts or 0
                while validTarget() do
                    if hub.needsFarmTravel((root.Position-above().Position).Magnitude,hoverStep==follow) then
                        watch.since=nil
                        local function transit()
                            if fighting() then hub.stopFarmMotion(root) end
                        end
                        hub.endObservation()
                        hoverStep=transit
                        tweenToQuest(root,above(),validTarget)
                        if hoverStep==transit then hoverStep=nil end
                        if not validTarget() then break end
                    end
                    if not hub.needsFarmTravel((root.Position-above().Position).Magnitude,hoverStep==follow) then
                        hoverStep=follow
                        hub.farmFollow,hub.farmEnemy=follow,enemy
                        hub.farmGroup=nil
                        follow()
                        if center and (not bringEnabled or bringLimit<=1) then
                            center=nil
                            formation={slots={}}
                        end
                        if center and validTarget() then
                            local drift=(part.Position-center).Magnitude
                            if not part.Anchored and drift>1.5
                                and not workspace:Raycast(part.Position,center-part.Position,obstacles)
                                and hub.safeFarmFloor(center,obstacles,inArea)
                                and hub.clearFarmBody(center,obstacles)
                                and hub.canAdjustMob(part,center,os.clock()) then
                                part.CFrame=part.CFrame+(center-part.Position)
                                hub.stopFarmMotion(part)
                            end
                            local count,free,moved=bringSameType(enemies,enemy,{Position=center,primary=part.Position},inArea,obstacles,formation.slots)
                            local members={[enemy]=true}
                            for body in pairs(formation.slots) do
                                if body.Parent then members[body.Parent]=true end
                            end
                            hub.farmGroup=members
                            if hub.motionTrace then
                                hub.motionTrace("BRING",root,above().Position,part,life.Health,
                                    hub.groupReport(members).." alvo="..enemy.Name.." centro="..tostring(center).." desvioNPC="..string.format("%.1f",drift).." extras="..tostring(count).." livres="..tostring(free).." movidos="..tostring(moved))
                            end
                        end
                        local tool=(hub.findMelee and (hub.findMelee(hub.preferredStyle) or hub.findMelee())) or meleeIn(character) or meleeIn(player:FindFirstChildOfClass("Backpack"))
                        if not tool then return status("Melee ausente no personagem e na mochila") end
                        if tool.Parent~=character then
                            human:EquipTool(tool)
                            task.wait(0.15)
                        end
                        if not validTarget() then break end
                        if tool.Parent~=character then return status("Não foi possível equipar Melee") end
                        if not tool.Enabled then status("Melee desativado • "..tool.Name)
                        elseif Settings.AutoClick and questStatus:Get()~="Em combate • "..enemy.Name then
                            status("Em combate • "..enemy.Name)
                        end
                        if hub.logPath and os.clock()>=lastHP then
                            lastHP=os.clock()+3
                            hub.farmLog("COMBATE",enemy.Name.." | HP="..life.Health.."/"..life.MaxHealth.." | distância="..
                                math.floor((root.Position-part.Position).Magnitude).." | arma="..tool.Name.." | ativa="..tostring(tool.Enabled))
                        end
                        if stalled(enemy,life,watch,Settings.AutoClick and tool.Enabled,village or mission.NaemQuest=="DesertQuest") then
                            if hub.motionTrace then hub.motionTrace("SEM_DANO",root,above().Position,part,life.Health,"envios="..tostring((hub.farmAttempts or 0)-attempts)) end
                            status("Sem dano • pulando "..enemy.Name)
                            if village or mission.NaemQuest=="DesertQuest" then formation={slots={}} end
                            lastCombatPoint=nil
                            nextMove=0
                            break
                        end
                    end
                    local elapsed=0
                    repeat
                        elapsed=elapsed+RunService.Heartbeat:Wait()
                    until not validTarget() or elapsed>=0.22
                end
                if hoverStep==follow then hoverStep=nil end
                if hub.farmFollow==follow then hub.endObservation() hub.farmFollow,hub.farmEnemy,hub.farmGroup=nil,nil,nil end
                hub.farmLog("ALVO",enemy.Name.." | HP final="..life.Health.." | painel oculto="..tostring(questHidden()))
                if fighting() then hub.stopFarmMotion(root) end
            end
        end
        if boss and active() and (customFarm.mode=="race" or questHidden()==false) then
            status("Missão de boss ativa • aguardando alvo ou conclusão")
            return
        end
        if active() and customFarm.mode~="race" and questHidden()~=false then
            mission=nil
            if player.Character==character and root.Parent==character and human.Health>0 then
                bridge(character,root,human)
                return nextQuest
            end
        end
    end
    local function enterCity(quest)
        local character=player.Character
        local root=character and character:FindFirstChild("HumanoidRootPart")
        local human=character and character:FindFirstChildOfClass("Humanoid")
        if not root or not human then return false end
        return hub:crossCity(root,quest.CFrameQuest,function()
            return active() and player.Character==character and root.Parent==character and human.Health>0
        end)
    end
    local bossRetry=0
    local function bossQuest(b,point)
        local base=CheckQuest(b[1]==220 and 225 or b[1],hub:seaPlace())
        if not base or not base.CFrameQuest then return end
        if b[1]==925 and b.npc and b.npc.Name:lower():find("orbitus",1,true) then base.NameMon="Orbitus" end
        if b[1]==1675 and b.npc and b.npc.Name:find("Hydra Leader",1,true) then base.NaemQuest="VenomCrewQuest" end
        local stage=({[130]=2,[220]=1,[230]=2})[b[1]] or 3
        return {boss=b,NameMon=(b[1]==925 and base.NameMon=="Orbitus") and "Orbitus" or b[3],Ms=b.npc and b.npc.Name or b[3],CFrameMon=point or (b.part and b.part.CFrame) or bosses.point(b),
            CFrameQuest=base.CFrameQuest,NaemQuest=base.NaemQuest,LevelQuest=stage}
    end
    local function resumeBoss(quest)
        local b=quest.boss
        demo.quest=quest
        if not bosses.enabled or not Settings.AutoClick then
            return status(b[3].." • ative Incluir Bosses e Auto Click")
        end
        local char=player.Character
        local root=char and char:FindFirstChild("HumanoidRootPart")
        local human=char and char:FindFirstChildOfClass("Humanoid")
        local function valid()

            return active() and bosses.enabled and Settings.AutoClick and player.Character==char
                and root and root.Parent==char and human and human.Health>0
                and (customFarm.mode=="race" or questHidden()==false)
        end
        if not valid() then return end
        if not bosses.acquire(b) then
            local point=quest.CFrameMon or bosses.point(b)
            if not point then return status(b[3].." • sem ponto de spawn cadastrado • aproxime-se") end
            status(b[3].." • voltando ao ponto de combate")
            if not tweenToQuest(root,point+Vector3.new(0,npcHeight,0),valid) then return end
            local deadline=os.clock()+8
            bridge(char,root,human)
            while valid() and not bosses.acquire(b) and os.clock()<deadline do task.wait(0.25) end
            if not valid() then return end
            if not bosses.ready(b) then return status(b[3].." • aguardando reaparecer") end
        end
        quest.CFrameMon=b.part.CFrame
        return travelToEnemy(quest)
    end
    local function lookForBoss(value,level,character,root)
        local boss=bosses.pick(value)
        if boss then hub.farmLog("BOSS","vivo: "..boss.npc.Name.." HP "..boss.life.Health) return boss end
        if not bosses.enabled then return end
        local entry=bosses.forLevel(value)
        hub.farmLog("BUSCA",not entry and ("sem boss no nível "..value) or
            (entry[3].." | ponto="..tostring(bosses.point(entry)~=nil).." | nova visita em "..math.max(0,math.ceil(bosses.nextVisitAt(entry)-os.clock())).." s"))
        if not entry or not bosses.point(entry) or os.clock()<bosses.nextVisitAt(entry) then return end
        local human=character:FindFirstChildOfClass("Humanoid")
        local function valid()
            return active() and player.Character==character and root.Parent==character
                and human and human.Health>0 and tonumber(level.Value)==value and canRequest()
                and bosses.enabled and Settings.AutoClick
        end
        if not valid() then return end
        hoverStep=nil
        bosses.visiting=run
        status("Procurando "..entry[3].." no ponto de spawn")
        local ok,found=pcall(function()
            if not tweenToQuest(root,bosses.point(entry)+Vector3.new(0,npcHeight,0),valid) then return end
            local deadline=os.clock()+5
            while valid() do
                local candidate=bosses.pick(value)
                if candidate then hub.farmLog("BOSS","encontrado: "..candidate.npc.Name) return candidate end
                if os.clock()>=deadline then break end
                task.wait(0.25)
            end
        end)
        if bosses.visiting==run then bosses.visiting=nil end
        if not ok then warn( "SK Hub | "..entry[3]..": "..tostring(found)) end
        if ok and found then return found end
        if valid() then
            bosses.markNextVisit(entry,60)
            status(entry[3].." não detectado • retomando farm")
        end
    end
    local function attempt()
        local data=player:FindFirstChild("Data")
        local level=data and data:FindFirstChild("Level")
        local value=level and tonumber(level.Value)
        if not value or value<1 then return status("Aguardando Data.Level") end

        if customFarm.mode~="race" then
            local seaNow=hub:seaPlace()
            local seaMinimum=seaNow==4442272183 and 700
                or seaNow==7449423635 and 1500 or nil
            if seaMinimum and value<seaMinimum then
                return status(("Aguardando nível %d para este mar • farm em espera (nível atual %d)")
                    :format(seaMinimum,value))
            end
        end

        local result,reason
        if customFarm.mode=="race" then
            local target=hub.raceTarget
            if not target then return status("Auto Raça • sem alvo") end
            if target.isDone and target.isDone() then

                status("Auto Raça • etapa concluída • aguardando próximo alvo")
                return
            end
            local base=CheckQuest(target.questLevel,hub:seaPlace())
            result={NameMon=target.enemy,Ms=target.ms or target.enemy,
                NaemQuest="BartiloQuest",LevelQuest=target.step,
                CFrameQuest=target.questCF,
                CFrameMon=target.point or (target.bossLevel and bosses.pointForLevel(target.bossLevel,hub:seaPlace()))
                    or (base and base.CFrameMon),
                patrol=target.patrol or (base and base.patrol)}
            if target.bossLevel then

                bosses.enabled=true
                local pool=seaBosses[hub:seaPlace()]
                local entry
                if pool then
                    for _,candidate in ipairs(pool) do

                        if candidate[1]==target.bossLevel and candidate[3]==target.enemy then
                            entry=candidate
                            break
                        end
                    end
                end
                if entry then
                    result.boss=entry
                    result.patrol=nil
                    if bosses.acquire(entry) then
                        result.Ms=entry.npc.Name
                        result.CFrameMon=entry.part.CFrame
                    else

                        result.CFrameMon=bosses.point(entry) or result.CFrameMon
                    end
                end
            end
            farmTargetInfo:Set("Auto Raça • alvo: "..target.enemy,true)
        else
            result,reason=CheckQuest(value,hub:seaPlace())
            if not result then return reason.." PlaceId "..tostring(game.PlaceId) end
        end
        if customFarm.mode=="material" then
            local sea=hub:seaPlace()
            local target=materialTargets[sea] and materialTargets[sea][materialChoice:Get()]
            if not target then return status("Material indisponível no mar atual.") end
            if value<target.level then
                local message=("Farm de material parado • nível %d necessário para %s (atual %d) • farm parado")
                    :format(target.level,target.enemy,value)
                farmTargetInfo:Set(message,true)
                return status(message)
            end
            local materialQuest,materialReason=CheckQuest(target.level,sea)
            if not materialQuest then return status(materialReason or "Missão do material indisponível.") end
            materialQuest.NameMon=materialQuest.NameMon or target.enemy
            materialQuest.Ms=materialQuest.Ms or target.enemy
            result=materialQuest
            farmTargetInfo:Set("Farm de material • "..materialChoice:Get().." • "..target.enemy,true)
        elseif customFarm.mode=="boss" then
            local sea=hub:seaPlace()
            local selected=bossChoice:Get()
            local pool=seaBosses[sea]
            if not pool then return status("Mar não reconhecido para farm de chefes.") end
            local target
            if selected=="ALL BOSS" then
                for _,entry in ipairs(pool) do
                    if bosses.acquire(entry) then target=entry break end
                end
            else
                local entry=bossByLabel[selected]
                if entry and entry.sea==sea and bosses.acquire(entry) then target=entry end
            end
            if not target then

                local timers=hub.respawnTimers and hub.respawnTimers() or {}
                local function onTimer(candidate)

                    for name in pairs(bosses.aliasNames(candidate)) do
                        if timers[name] then return timers[name] end
                    end
                end
                local entry=selected~="ALL BOSS" and bossByLabel[selected] or nil
                if entry and onTimer(entry) then
                    return status(entry[3].." • volta em "..onTimer(entry).text)
                end
                if not entry then
                    for _,candidate in ipairs(pool) do
                        if bosses.point(candidate) and not onTimer(candidate)
                            and os.clock()>=bosses.nextVisitAt(candidate) then
                            entry=candidate break
                        end
                    end
                end
                local character=player.Character
                local root=character and character:FindFirstChild("HumanoidRootPart")
                local point=entry and bosses.point(entry)
                if entry and point and root
                    and os.clock()>=bosses.nextVisitAt(entry) then
                    status("Indo até o ponto de spawn • "..entry[3])
                    local function valid()
                        return active() and customFarm.mode=="boss"
                            and player.Character==character and root.Parent==character
                    end
                    if tweenToQuest(root,point+Vector3.new(0,npcHeight,0),valid) then
                        local deadline=os.clock()+6
                        while valid() and os.clock()<deadline do
                            if bosses.acquire(entry) then target=entry break end
                            task.wait(0.25)
                        end
                    end
                    if not target then bosses.markNextVisit(entry,20) end
                end
            end
            if not target then
                local selectedEntry=selected~="ALL BOSS" and bossByLabel[selected] or nil
                if selectedEntry and selectedEntry.sea==sea and not bosses.point(selectedEntry) then
                    return status(selectedEntry[3].." • sem ponto de spawn cadastrado • aproxime-se")
                end
                if selected=="ALL BOSS" then
                    local anyPoint=false
                    for _,candidate in ipairs(pool) do
                        if bosses.point(candidate) then anyPoint=true break end
                    end
                    if not anyPoint then
                        return status("ALL BOSS • sem ponto de spawn cadastrado • aproxime-se")
                    end
                end
                return status(selected=="ALL BOSS" and "ALL BOSS • aguardando chefes aparecerem no servidor"
                    or (selected.." • aguardando aparecer no servidor"))
            end
            result.boss=target
            result.NameMon=target[3]
            result.Ms=target[3]
            result.CFrameMon=target.part.CFrame
            farmTargetInfo:Set("Farm de chefe • "..selected.." • alvo: "..target[3],true)
        end
        demo.quest=result
        local hidden,missing,panel=questHidden()

        if customFarm.mode=="race" or (customFarm.mode=="boss" and hidden==false) then mission=result end
        if hidden==false and bosses.enabled and customFarm.mode~="boss" and customFarm.mode~="race" then
            local entry=bosses.forLevel(value)
            if entry and panel and not (mission and mission.boss) then
                for _,label in ipairs(panel:GetDescendants()) do
                    if (label:IsA("TextLabel") or label:IsA("TextButton")) and label.Visible
                        and bosses.matches(entry,label.Text,true) then
                        bosses.acquire(entry)
                        mission=bossQuest(entry)
                        break
                    end
                end
            end
        end
        local destination=((hidden==false or customFarm.mode=="race") and mission) or result
        if customFarm.mode~="race" and destination.CFrameQuest and (hub:seaPlace()==2753915549 or hub:insideShip(destination.CFrameQuest.Position)) then
            if not enterCity(destination) then return end
            if tonumber(level.Value)~=value or questHidden()~=hidden then return nextQuest end
        end
        if hidden==false or customFarm.mode=="race" then
            if mission and mission.boss then return resumeBoss(mission) end
            return travelToEnemy(result)
        end
        mission=nil
        if not canRequest() then return status(missing.." • ative DEBUG") end
        if hidden==nil and pending then return status(pending) end
        pending=nil
        local character=player.Character
        local root=character and character:FindFirstChild("HumanoidRootPart")
        if not root then return status("Aguardando personagem") end
        if bosses.enabled and customFarm.mode~="race" and Settings.AutoClick and os.clock()>=bossRetry then
            local boss=lookForBoss(value,level,character,root)
            if not active() or player.Character~=character or root.Parent~=character then return end
            if tonumber(level.Value)~=value or not canRequest() then return nextQuest end
            if boss and bosses.ready(boss) then
                result=bossQuest(boss,boss.part.CFrame) or result
                if result.boss then bosses.seeking=run end
            end
        end
        demo.quest=result
        if not result.CFrameQuest then return "Missão sem coordenadas." end
        local remotes=storage:FindFirstChild("Remotes")
        local remote=remotes and remotes:FindFirstChild("CommF_")
        if not remote then return status("Aguardando Remotes.CommF_") end
        if not remote:IsA("RemoteFunction") then return "CommF_ incompatível." end
        local function valid()
            return active() and player.Character==character and root.Parent==character
                and tonumber(level.Value)==value and canRequest()
                and (not result.boss or (Settings.AutoClick and bosses.enabled and
                    (bosses.ready(result.boss) or (result.CFrameMon and not result.boss.death))))
        end
        status("Indo até o NPC • "..result.NaemQuest)
        if not tweenToQuest(root,result.CFrameQuest,valid) then
            if active() and player.Character==character and root.Parent==character
                and (tonumber(level.Value)~=value or questHidden()==false) then
                return nextQuest
            end
            return status("Trajeto interrompido • verificando missão")
        end
        local human=character:FindFirstChildOfClass("Humanoid")
        if not valid() or not human or human.Health<=0 then return end
        bridge(character,root,human)
        local distance=(root.Position-result.CFrameQuest.Position).Magnitude
        if distance>6 then
            return status(("Distância do NPC %.1f • tentando novamente"):format(distance))
        end
        status("Solicitando "..result.NaemQuest.." • "..result.LevelQuest)
        if result.boss then mission=result end
        local reply=remote:InvokeServer("StartQuest",result.NaemQuest,result.LevelQuest)
        hub.farmLog("StartQuest",result.NaemQuest.." / "..result.LevelQuest.." | "..result.NameMon.." | retorno="..tostring(reply))
        for _=1,20 do
            if not active() then return end
            if questHidden()==false then
                hub:Notify("success","Missão ativa • painel visível.")
                if result.boss then
                    if bosses.seeking==run then bosses.seeking=nil end
                    return resumeBoss(result)
                end
                return travelToEnemy(result)
            end
            task.wait(0.15)
        end
        if result.boss then bossRetry=os.clock()+30 end
        local message="Sem confirmação • "..result.NaemQuest.." • retorno: "..tostring(reply):sub(1,80)
        if questHidden()==nil then
            pending=message.." • Confira a missão antes de reativar o Auto FARM."
        end
        status(pending or message)
    end
    task.spawn(function()
        while active() do
            local ok,reason=pcall(attempt)
            if bosses.seeking==run then bosses.seeking=nil end
            if not active() then return end
            if ok and reason==nextQuest then

                continue
            end
            hoverStep=nil
            if not ok or reason then
                hub.farmLog("ERRO",reason)
                local msg=ok and reason or ("Erro • "..tostring(reason))
                status(msg)
                autoFarmLevel:Set(false,true)
                demo.AutoFarmLevel=false
                _G.AutoAcceptQuest=false

                if customFarm.mode=="material" or customFarm.mode=="boss" then
                    if customFarm.mode=="boss" then bosses.enabled=hub.includeBosses:Get() end
                    customFarm.mode=nil
                    if materialFarmToggle then materialFarmToggle:Set(false,true) end
                    if bossFarmToggle then bossFarmToggle:Set(false,true) end
                    if hub.farmModeChoice then hub.farmModeChoice:Set("Level",true) end
                end
                resetFarmTargetInfo()
                hub:Notify("warning",msg)
                return
            end
            task.wait(2)
        end
    end)
end
