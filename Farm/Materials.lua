local materialTargets={
    [2753915549]={
        ["Leather"]={level=30,enemy="Pirate"},
        ["Scrap Metal"]={level=40,enemy="Brute"},
        ["Angel Wings"]={level=450,enemy="God's Guard"},
        ["Fish Tail"]={level=375,enemy="Fishman Warrior"},
        ["Magma Ore"]={level=300,enemy="Military Soldier"},
    },
    [4442272183]={
        ["Leather"]={level=725,enemy="Mercenary"},
        ["Scrap Metal"]={level=725,enemy="Mercenary"},
        ["Radioactive Material"]={level=800,enemy="Factory Staff"},
        ["Magma Ore"]={level=1200,enemy="Lava Pirate"},
        ["Ectoplasm"]={level=1250,enemy="Ship Deckhand"},
        ["Mystic Droplet"]={level=1450,enemy="Water Fighter"},
    },
    [7449423635]={
        ["Leather"]={level=1500,enemy="Pirate Millionaire"},
        ["Scrap Metal"]={level=1500,enemy="Pirate Millionaire"},
        ["Dragon Scale"]={level=1575,enemy="Dragon Crew Warrior"},
        ["Fish Tail"]={level=1775,enemy="Fishman Raider"},
    },
}

local currentSea=hub:seaPlace()
local materialNames={}
for _,name in ipairs({"Leather","Scrap Metal","Angel Wings","Fish Tail","Magma Ore","Radioactive Material","Ectoplasm","Mystic Droplet","Dragon Scale"}) do
    if not currentSea or (materialTargets[currentSea] and materialTargets[currentSea][name]) then
        table.insert(materialNames,name)
    end
end
local materialChoice=farmTargets:AddDropdown("Material",materialNames,false,materialNames[1] or "Leather",function() end)
local bossNames={"ALL BOSS"}
local bossByLabel={}
for sea,entries in pairs(seaBosses) do
    local seaLabel=sea==2753915549 and "1º Mar" or (sea==4442272183 and "2º Mar" or "3º Mar")
    for _,entry in ipairs(entries) do
        entry.sea=sea
        bossByLabel[seaLabel.." • "..entry[3]]=entry
    end
end

for sea,entries in pairs(seaBosses) do
    if not currentSea or sea==currentSea then
        local seaLabel=sea==2753915549 and "1º Mar" or (sea==4442272183 and "2º Mar" or "3º Mar")
        for _,entry in ipairs(entries) do
            table.insert(bossNames,seaLabel.." • "..entry[3])
        end
    end
end
local bossChoice=farmTargets:AddDropdown("Chefe do mar atual",bossNames,false,"ALL BOSS",function() end)
local bossAliveInfo=farmTargets:AddParagraph("Chefes vivos neste mar: verificando…")
local farmTargetInfoDefault="Escolha um material ou chefe. As opções dependem do mar atual."
local farmTargetInfo=farmTargets:AddParagraph(farmTargetInfoDefault)
hub.farmTargetInfo=farmTargetInfo

local function resetFarmTargetInfo()
    farmTargetInfo:Set(farmTargetInfoDefault,true)
end

do

    local seaLabel=currentSea==2753915549 and "1º Mar" or (currentSea==4442272183 and "2º Mar" or "3º Mar")
    local entries=currentSea and seaBosses[currentSea] or nil
    local wanted={}
    if entries then
        for _,entry in ipairs(entries) do
            wanted[seaLabel.." • "..entry[3]]={entry=entry,names=bosses.aliasNames(entry)}
        end
    end
    local function isAliveBoss(npc)
        if not npc:IsA("Model") then return nil end
        if Players:GetPlayerFromCharacter(npc) then return nil end
        local life=npc:FindFirstChildOfClass("Humanoid")
        if life then
            if life.Health<=0 then return nil end
        elseif not (npc.PrimaryPart or npc:FindFirstChild("HumanoidRootPart")) then
            return nil
        end

        local candidates={}
        for _,value in ipairs({npc.Name,life and life.DisplayName,
            npc:GetAttribute("DisplayName"),npc:GetAttribute("Name")}) do
            local name=cleanBossName(value)
            if name~="" then candidates[#candidates+1]={raw=value,name=name} end
        end
        for label,data in pairs(wanted) do
            for _,candidate in ipairs(candidates) do
                local name=candidate.name
                if (data.names[name] or data.names[name:gsub("boss$","")]
                        or bosses.matches(data.entry,candidate.raw)) then

                    if life or data.entry[3]=="Leviathan" or data.entry[3]=="Terrorshark" then
                        return label
                    end
                end
            end
        end
        return nil
    end
    local function scanAlive()
        local alive={}
        if not entries then return alive end
        local seen={}
        local function visit(npc)
            if seen[npc] then return end
            seen[npc]=true
            local label=isAliveBoss(npc)
            if label then alive[label]=true end
        end
        for _,folderName in ipairs({"Enemies","Characters"}) do
            local folder=workspace:FindFirstChild(folderName)
            if folder then
                for _,npc in ipairs(folder:GetChildren()) do
                    visit(npc)
                    if npc:IsA("Model") and not npc:FindFirstChildOfClass("Humanoid") then
                        for _,child in ipairs(npc:GetChildren()) do visit(child) end
                    end
                end
            end
        end
        for _,npc in ipairs(workspace:GetChildren()) do visit(npc) end
        return alive
    end

    local function respawnTimers()
        local timers={}
        local origin=workspace:FindFirstChild("_WorldOrigin")
        if not origin then return timers end
        for _,marker in ipairs(origin:GetChildren()) do
            local bossName=marker.Name:match("^(.-) Respawn Marker$")
            local gui=marker:FindFirstChild("RespawnTimer")
            local frame=gui and gui:FindFirstChild("Frame")
            local label=frame and frame:FindFirstChild("Timer")
            if bossName and label and label:IsA("TextLabel") then
                local text=(label.Text or ""):gsub("<[^>]*>","")
                local minutes,seconds=text:match("(%d+):(%d%d)")
                if minutes then
                    timers[cleanBossName(bossName)]={name=bossName,
                        total=tonumber(minutes)*60+tonumber(seconds),text=text}
                end
            end
        end
        return timers
    end
    hub.respawnTimers=respawnTimers
    local function timerSuffix(timers)
        local list={}
        for _,timer in pairs(timers) do list[#list+1]=timer end
        table.sort(list,function(a,b) return a.total<b.total end)
        local parts={}
        for _,timer in ipairs(list) do
            parts[#parts+1]=("%s %s"):format(timer.name,timer.text)
        end
        if #parts==0 then return "" end
        return " • voltam: "..table.concat(parts," • ")
    end

    local englishBossNames={
        Diamante="Diamond",["Almirante da Fumaça"]="Smoke Admiral",
        ["Capitão Amaldiçoado"]="Cursed Captain",Ordem="Order",
        ["Guardião das Marés"]="Tide Keeper",["Barba Negra"]="Darkbeard",
        ["Almirante de Gelo Despertado"]="Awakened Ice Admiral",
    }
    local lastLabelSignature
    local function refreshBossLabels(timers)
        local labels={["ALL BOSS"]="ALL BOSS"}
        local parts={}
        for label,data in pairs(wanted) do
            local timer
            for name in pairs(data.names) do
                if timers[name] then timer=timers[name] break end
            end
            local display=englishBossNames[data.entry[3]] or data.entry[3]
            labels[label]=timer and (display.." - "..timer.text) or display
            parts[#parts+1]=label.."="..labels[label]
        end

        table.sort(parts)
        local signature=table.concat(parts,"|")
        if signature~=lastLabelSignature then
            lastLabelSignature=signature
            bossChoice:SetItemLabels(labels)
        end
    end
    task.spawn(function()
        local lastSignature
        while not hub.dead do

            local timers=respawnTimers()
            pcall(refreshBossLabels,timers)
            local suffix=timerSuffix(timers)
            local ok,alive=pcall(scanAlive)
            if ok then
                local count=0
                for _ in pairs(alive) do count+=1 end
                local selected=bossChoice:Get()
                local signature
                if not entries then
                    signature="sem-mar"..suffix
                    if signature~=lastSignature then
                        bossChoice:SetVisibleItems(nil)
                        bossAliveInfo:Set("Chefes vivos: mar não reconhecido • mostrando todos"..suffix,true)
                    end
                elseif count==0 then
                    signature="fallback:"..selected..suffix
                    if signature~=lastSignature then
                        bossChoice:SetVisibleItems(nil)
                        bossAliveInfo:Set("Chefes vivos neste mar: nenhum detectado por perto • mostrando todos do mar"..suffix,true)
                    end
                else
                    local visible={["ALL BOSS"]=true}
                    local labels={}
                    for label in pairs(alive) do
                        visible[label]=true
                        table.insert(labels,label)
                    end
                    if selected~="ALL BOSS" then visible[selected]=true end
                    table.sort(labels)
                    signature=table.concat(labels,",").."|"..selected..suffix
                    if signature~=lastSignature then
                        bossChoice:SetVisibleItems(visible)
                        bossAliveInfo:Set(("Chefes vivos neste mar: %d de %d"):format(count,#entries)..suffix,true)
                    end
                end
                lastSignature=signature
            end
            task.wait(2.5)
        end
    end)
end
local materialFarmToggle,bossFarmToggle
local function startCustomFarm(mode)
    if customFarm.mode=="race" then
        if hub.farmModeChoice then hub.farmModeChoice:Set("Level",true) end
        return
    end
    local sea=hub:seaPlace()
    local previousMode=customFarm.mode
    local function reject(message,notice)
        farmTargetInfo:Set(message,true)
        hub:Notify("warning",notice)

        customFarm.mode=previousMode
        if materialFarmToggle then materialFarmToggle:Set(previousMode=="material",true) end
        if bossFarmToggle then bossFarmToggle:Set(previousMode=="boss",true) end
        bosses.enabled=previousMode=="boss" or hub.includeBosses:Get()
        if hub.farmModeChoice then
            hub.farmModeChoice:Set(previousMode=="material" and "Material"
                or previousMode=="boss" and "Chefe" or "Level",true)
        end
    end
    if not materialTargets[sea] or not seaBosses[sea] then
        reject("Mar não reconhecido para essas opções.","Este mar ainda não tem alvos configurados.")
        return
    end
    if mode=="material" and not materialTargets[sea][materialChoice:Get()] then
        reject(materialChoice:Get().." não está configurado neste mar.","Selecione um material disponível no mar atual.")
        return
    end
    if mode=="boss" and bossChoice:Get()~="ALL BOSS" then
        local target=bossByLabel[bossChoice:Get()]
        if not target or target.sea~=sea then

            bossChoice:Set("ALL BOSS",true)
        end
    end
    if customFarm.mode=="boss" and mode~="boss" then
        bosses.enabled=hub.includeBosses:Get()
    end
    customFarm.mode=mode
    if mode=="boss" then bosses.enabled=true end
    farmTargetInfo:Set(mode=="material"
        and ("Farm de material ativo • "..materialChoice:Get())
        or ("Farm de chefe ativo • "..bossChoice:Get()),true)
    if autoFarmLevel:Get() then
        if onFarmLevel then onFarmLevel(true) end
    else
        autoFarmLevel:Set(true)
    end
end
local function hiddenToggle(callback)
    local value=false
    local control={}
    function control:Get() return value end
    function control:Set(v,silent)
        value=v and true or false
        if not silent then callback(value) end
    end
    return control
end
materialFarmToggle=hiddenToggle(function(enabled)
    if enabled then
        if bossFarmToggle then bossFarmToggle:Set(false,true) end
        startCustomFarm("material")
    elseif customFarm.mode=="material" then
        if autoFarmLevel:Get() then autoFarmLevel:Set(false)
        else customFarm.mode=nil resetFarmTargetInfo() end
    end
end)
hub.setFarmMode=function(mode)
    if customFarm.mode=="race" then
        if hub.farmModeChoice then hub.farmModeChoice:Set("Level",true) end
        return
    end
    if mode=="Material" then
        if materialFarmToggle then materialFarmToggle:Set(true) end
    elseif mode=="Chefe" then
        if bossFarmToggle then bossFarmToggle:Set(true) end
    else
        if materialFarmToggle then materialFarmToggle:Set(false,true) end
        if bossFarmToggle then bossFarmToggle:Set(false,true) end
        if customFarm.mode then
            if customFarm.mode=="boss" then bosses.enabled=hub.includeBosses:Get() end
            customFarm.mode=nil
            resetFarmTargetInfo()
            if autoFarmLevel:Get() then onFarmLevel(true) end
        else
            resetFarmTargetInfo()
        end
    end
end
bossFarmToggle=hiddenToggle(function(enabled)
    if enabled then
        if materialFarmToggle then materialFarmToggle:Set(false,true) end
        startCustomFarm("boss")
    elseif customFarm.mode=="boss" then
        if autoFarmLevel:Get() then autoFarmLevel:Set(false)
        else
            bosses.enabled=hub.includeBosses:Get()
            customFarm.mode=nil
            resetFarmTargetInfo()
        end
    end
end)

hub.startRaceFarm=function(target)
    if materialFarmToggle then materialFarmToggle:Set(false,true) end
    if bossFarmToggle then bossFarmToggle:Set(false,true) end
    hub.raceTarget=target
    customFarm.mode="race"

    if raceSavedAutoClick==nil then raceSavedAutoClick=Settings.AutoClick end
    Settings.AutoClick=true
    bosses.enabled=target.bossLevel~=nil
    farmTargetInfo:Set("Auto Raça • alvo: "..target.enemy,true)
    if onFarmLevel then onFarmLevel(true) end
end
hub.stopRaceFarm=function()
    if customFarm.mode=="race" then customFarm.mode=nil end
    hub.raceTarget=nil
    restoreRaceAutoClick()
    bosses.enabled=hub.includeBosses:Get()
    resetFarmTargetInfo()
    if demo.AutoFarmLevel and onFarmLevel then onFarmLevel(false) end
end
