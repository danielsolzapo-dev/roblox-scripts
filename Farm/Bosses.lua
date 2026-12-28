local Settings = { AutoClick = true, ClickDelay = 0 }

local raceSavedAutoClick
local function restoreRaceAutoClick()
    if raceSavedAutoClick~=nil then
        Settings.AutoClick=raceSavedAutoClick
        raceSavedAutoClick=nil
    end
end
local bosses={enabled=false,nextVisit={}}

local bossAliasGroups={
    {"Magma General","Magma Admiral"},
    {"Sky Warlord","Wysper","Wisper"},
    {"Lightning God","Thunder God"},
    {"Orbitus","Fajita"},
    {"Cursed Skeleton Boss","Cursed Skeleton"},
    {"The Gorilla King","Gorilla King"},
    {"Cyborg","Ciborgue"},
    {"Hydra Leader","Island Empress"},
    {"Awakened Ice Admiral","Ice Admiral"},
    {"rip_indra","rip_indra True Form"},
}
local function cleanBossName(value)
    return tostring(value or ""):lower():gsub("<[^>]+>",""):gsub("%b[]"," "):gsub("%b()"," "):gsub("%W","")
end
local bossAliasSets,bossCanonical={},{}
for _,group in ipairs(bossAliasGroups) do
    local set={}
    for _,name in ipairs(group) do
        local cleaned=cleanBossName(name)
        set[cleaned]=true
        set[cleaned.."boss"]=true
        bossCanonical[cleaned]=cleanBossName(group[1])
    end
    for _,name in ipairs(group) do bossAliasSets[cleanBossName(name)]=set end
end

function bosses.aliasNames(entryOrName)
    local name=type(entryOrName)=="table" and entryOrName[3] or entryOrName
    local cleaned=cleanBossName(name)
    local set=bossAliasSets[cleaned]
    if set then return set end
    return {[cleaned]=true,[cleaned.."boss"]=true}
end

function bosses.identity(entry)
    local sea=entry.sea or (entry[1]<700 and 2753915549
        or (entry[1]<1500 and 4442272183 or 7449423635))
    local cleaned=cleanBossName(entry[3])
    return sea..":"..(bossCanonical[cleaned] or cleaned)
end
function bosses.point(entry)
    return entry and bosses.points[bosses.identity(entry)] or nil
end
function bosses.nextVisitAt(entry)
    return bosses.nextVisit[bosses.identity(entry)] or 0
end
function bosses.markNextVisit(entry,seconds)
    bosses.nextVisit[bosses.identity(entry)]=os.clock()+seconds
end
hub.includeBosses=farmMain:AddToggle("Incluir Bosses",false,function(value)

    if customFarm.mode=="race" then
        bosses.enabled=hub.raceTarget~=nil and hub.raceTarget.bossLevel~=nil
    elseif customFarm.mode=="boss" then

        bosses.enabled=true
    else
        bosses.enabled=value
    end
    if value then bosses.nextVisit={} end
end)
questStatus=farmMain:AddParagraph("Desligado")
hub.questStatus=questStatus
local skippedNPCs=setmetatable({}, {__mode="k"})
local function skipActive(npc)
    local entry=skippedNPCs[npc]
    if not entry then return false end
    if os.clock()>=entry.untilTime or entry.life.Parent~=npc or entry.life.Health<entry.hp then
        skippedNPCs[npc]=nil
        return false
    end
    return true
end
do
    local panel=farmMain:AddParagraph("Bosses • desligado")

    local ranges={
        {25,30,"The Gorilla King",4},{55,60,"Bobby",10},
        {110,120,"Yeti",5},{130,150,"Vice Admiral",7},
        {220,230,"Warden",5},{230,240,"Chief Warden",10},{240,250,"Swan",30},
        {350,375,"Magma Admiral",8},{425,450,"Fishman Lord",20},
        {500,525,"Wysper",20},{575,625,"Thunder God",30},{675,700,"Cyborg",35},
        {750,800,"Diamond",15},{850,875,"Jeremy",15},{925,950,"Fajita",15},
        {1150,1175,"Smoke Admiral",20},{1400,1425,"Awakened Ice Admiral",20},
        {1475,1500,"Tide Keeper",30},{1550,1575,"Stone",20},
        {1675,1700,"Island Empress",25},{1750,1775,"Kilo Admiral",30},
        {1875,1900,"Captain Elephant",30},{1950,1975,"Beautiful Pirate",45}
    }
    function bosses.isCyborg(text)
        local n=tostring(text or ""):lower():gsub("<[^>]+>",""):gsub("%b[]"," ")
        return n:find("%f[%a]cyborg%f[%A]")~=nil or n:find("%f[%a]ciborgue%f[%A]")~=nil
    end
    bosses.names={Orbitus=true,["Ciborgue"]=true,["Gorilla King"]=true,["Hydra Leader"]=true,["Ice Admiral"]=true}
    for _,b in ipairs(ranges) do bosses.names[b[3]]=true end

    for _,group in ipairs(bossAliasGroups) do
        for _,name in ipairs(group) do bosses.names[name]=true end
    end
    local function match(level)
        local sea=hub:seaPlace()
        for _,b in ipairs(ranges) do
            local place=b[1]<700 and 2753915549 or (b[1]<1500 and 4442272183 or 7449423635)
            local lastFirstSea=b[1]==675 and not extraOptions.Sea2:Get()
            if sea==place and level>=b[1] and (level<b[2] or lastFirstSea) then return b end
        end
    end
    bosses.forLevel=match
    bosses.points={
        ["4442272183:awakenediceadmiral"]=CFrame.new(6551.793945, 320.8293457, -6989.898926, -0.5450034738, 3.088514688e-08, 0.8384338021, 1.041833642e-07, 1, 3.088514688e-08, -0.8384338021, 1.041833642e-07, -0.5450034738),
        ["7449423635:captainelephant"]=CFrame.new(-13365.5293, 321.2309875, -8484.990234, -0.9978424311, 0, 0.06565561146, 0, 1, 0, -0.06565561146, 0, -0.9978424311),
        ["4442272183:diamond"]=CFrame.new(-1711.371094, 199.2304688, -97.08203125, -0.6945234537, 1.055190069e-07, -0.7194700241, 4.262092901e-08, 0.9999997616, 1.055189998e-07, 0.7194700241, 4.262092901e-08, -0.6945232749),
        ["4442272183:jeremy"]=CFrame.new(2338, 448.1333618, 700.109375, -0.1909555197, 0, 0.9815986753, 0, 1, 0, -0.9815986753, 0, -0.1909555197),
        ["4442272183:orbitus"]=CFrame.new(-2138.483887, 73.39208984, -4326.455078, -0.9562698603, 7.272631564e-08, 0.2924858332, 9.829623338e-08, 1, 7.272630853e-08, -0.2924858332, 9.829623338e-08, -0.9562698603),
        ["4442272183:smokeadmiral"]=CFrame.new(-4857.358398, 233.2382812, -5583.243164, -0.9062717557, -6.484917492e-08, 0.4226954579, -1.018023852e-07, 0.9999999404, -6.484917492e-08, -0.4226954579, -1.018023852e-07, -0.9062716961),
        ["2753915549:cyborg"]=CFrame.new(6252.394531, 8.06741333, 4941.384277, 0.6379313469, -1.837906161e-09, 0.7700932622, 8.326841794e-08, 1, -6.659145413e-08, -0.7700932622, 1.066052207e-07, 0.6379313469),
        ["2753915549:fishmanlord"]=CFrame.new(61352.90234,64.53473663,1029.11084,-0.9999099374,8.80055353e-08,-0.01342199929,8.683214503e-08,1,8.800554241e-08,0.01342199929,8.683215924e-08,-0.9999099374),
        ["2753915549:skywarlord"]=CFrame.new(-6271.558594, 5472.773438, 1887.770508, 0.2588643432, 0, -0.965913713, 0, 1, 0, 0.965913713, 0, 0.2588643432),
        ["2753915549:lightninggod"]=CFrame.new(-7125.414551, 5593.58252, 111.5186996, -0.9961918592, 0, 0.08718843013, 0, 1, 0, -0.08718843013, 0, -0.9961918592),
    }
    local function alive(b)
        return b.npc and b.npc.Parent==workspace:FindFirstChild("Enemies")
            and b.npc.Parent~=nil and b.life.Parent==b.npc and b.life.Health>0
            and b.part.Parent==b.npc
    end
    local tracked,connection
    local function clear()
        if connection then connection:Disconnect() connection=nil end

        tracked=nil
    end
    function bosses.matches(b,value,subtitle)
        local name=cleanBossName(value)
        if name=="" then return false end
        if b[1]==675 and bosses.isCyborg(value) then return true end

        local canonical=bossCanonical[cleanBossName(b[3])] or cleanBossName(b[3])
        if canonical=="warden" and name:find("chiefwarden",1,true) then return false end
        if canonical=="swan" and name:find("swanpirate",1,true) then return false end
        for alias in pairs(bosses.aliasNames(b)) do
            if subtitle then
                if name:find(alias,1,true) then return true end
            elseif name==alias or name=="boss"..alias then
                return true
            end
        end
        return false
    end
    local function scan(b)
        if tracked==b and alive(b) then return true end
        if tracked and tracked.life.Health<=0 and not tracked.death then
            tracked.death=os.clock()
        end
        clear()
        local folder=workspace:FindFirstChild("Enemies")
        if not folder then return false end
        for _,npc in ipairs(folder:GetChildren()) do
            local life=npc:FindFirstChildOfClass("Humanoid")
            if life and (bosses.matches(b,npc.Name) or bosses.matches(b,life.DisplayName)
                or bosses.matches(b,npc:GetAttribute("DisplayName")) or bosses.matches(b,npc:GetAttribute("Name"))) then
                local part=npc:FindFirstChild("HumanoidRootPart")
                if life and life.Health>0 and part then
                    if b.death then
                        local sample=os.clock()-b.death
                        if sample>=30 and sample<=3600 then b.period=sample end
                        b.death=nil
                    end
                    tracked=b
                    b.npc,b.life,b.part=npc,life,part
                    connection=life.Died:Connect(function()
                        if b.life==life then b.death=os.clock() end
                    end)
                    return true
                end
            end
        end
        return false
    end
    function bosses.logEnemies(b)
        local folder=workspace:FindFirstChild("Enemies")
        if not folder then return hub.farmLog("NPC","pasta Enemies ausente") end
        local list={}
        local root=Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local children=folder:GetChildren()
        for _,npc in ipairs(children) do
            local life=npc:FindFirstChildOfClass("Humanoid")
            local part=npc:FindFirstChild("HumanoidRootPart")
            if (b and bosses.matches(b,npc.Name)) or bosses.names[npc.Name] or npc.Name:lower():find("boss",1,true)
                or npc:GetAttribute("Boss")==true or npc:GetAttribute("IsBoss")==true then
                table.insert(list,npc.Name.." HP="..tostring(life and life.Health).." dist="..
                    tostring(part and root and math.floor((part.Position-root.Position).Magnitude)))
            end
        end
        hub.farmLog("NPC","carregados="..#children.." | "..(#list>0 and table.concat(list," / ") or "nenhum boss identificado"))
    end
    function bosses.acquire(b)
        if not bosses.enabled or not scan(b) then return false end
        return not skipActive(b.npc)
    end
    function bosses.ready(b)

        return bosses.enabled and alive(b) and not skipActive(b.npc)
    end
    function bosses.pick(level)
        if not bosses.enabled then return end
        local b=match(level)
        if b and bosses.acquire(b) then return b end
    end
    local function describe()
        if not bosses.enabled or not demo.AutoFarmLevel then
            if tracked then clear() end
            for _,b in ipairs(ranges) do b.death=nil end
            return bosses.enabled and "Bosses • aguardando Auto Farm" or "Bosses • desligado"
        end
        local data=Players.LocalPlayer:FindFirstChild("Data")
        local level=data and data:FindFirstChild("Level")
        local b=match(level and tonumber(level.Value) or 0)
        if not b then clear() return "Sem boss nesta faixa de nível" end
        local title=b[3].." • "
        if not Settings.AutoClick then return title..(scan(b) and "vivo • ative Auto Click" or "ative Auto Click") end
        if scan(b) then
            if skipActive(b.npc) then return title.."sem dano • nova tentativa em breve" end
            return title..(demo.quest and demo.quest.boss==b and "missão de boss" or "vivo • próximo após missão")
        end
        if bosses.point(b) and not b.death then
            local left=math.ceil(bosses.nextVisitAt(b)-os.clock())
            if bosses.visiting then return title.."verificando local" end
            if left>0 then return title.."nova busca em "..left.." s" end
            return title.."busca após a missão atual"
        end
        if not b.death then
            if not bosses.point(b) then
                return title.."sem ponto de spawn cadastrado • aproxime-se"
            end
            return title.."sem morte observada"
        end
        local left=math.ceil((b.period or b[4]*60)-(os.clock()-b.death))
        if left<=0 then return title.."aguardando confirmação" end
        return title..("estimativa %02d:%02d"):format(math.floor(left/60),left%60)
    end
    task.spawn(function()
        local previous
        while not hub.dead do
            local message=describe()
            if previous~=message then panel:Set(message,true) previous=message end
            task.wait(1)
        end
        clear()
    end)
end
local seaBosses={
    [2753915549]={
        {25,30,"The Gorilla King",4},{55,60,"Chef",5},{100,105,"The Saw",75},
        {110,120,"Yeti",3},{120,130,"Mob Boss",1},{130,150,"Vice Admiral",5},
        {200,225,"Saber Expert",20},{220,230,"Warden",7},{250,275,"Megalo Guard",0},
        {350,375,"Magma General",8},{425,450,"Fishman Lord",8},{500,525,"Sky Warlord",10},
        {575,625,"Lightning God",10},{675,700,"Cyborg",12},{700,725,"Ice Admiral",1},
        {750,775,"Greybeard",0},
    },
    [4442272183]={
        {750,800,"Diamond",15},{850,875,"Jeremy",15},{925,950,"Orbitus",15},
        {1000,1025,"Don Swan",30},{1150,1175,"Smoke Admiral",20},

        {1400,1425,"Awakened Ice Admiral",20},{1475,1500,"Tide Keeper",30},
    },
    [7449423635]={
        {1550,1575,"Stone",20},{1675,1700,"Hydra Leader",30},{1750,1775,"Kilo Admiral",30},
        {1875,1900,"Captain Elephant",30},{1950,1975,"Beautiful Pirate",45},
        {2000,2025,"Longma",30},{2025,2050,"Cursed Skeleton Boss",0},
        {2100,2125,"Soul Reaper",0},{2175,2200,"Cake Queen",30},
        {2200,2225,"Heaven's Guardian",0},{2200,2225,"Hell's Messenger",0},
        {2300,2325,"Cake Prince",0},{2300,2325,"Dough King",0},
        {2600,2625,"Tyrant of the Skies",0},
        {2000,2025,"Terrorshark",0},{3000,3025,"Leviathan",0},
    },
}

function bosses.pointForLevel(level,sea)
    local pool=seaBosses[sea or hub:seaPlace()]
    if not pool then return nil end
    for _,entry in ipairs(pool) do
        if entry[1]==level then return bosses.point(entry) end
    end
    return nil
end
