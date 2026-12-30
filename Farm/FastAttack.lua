task.spawn(function()

local function SafeWaitForChild(parent, childName)
    if not parent then return nil end

    local success, result = pcall(function()
        return parent:WaitForChild(childName, 10)
    end)
    if not success or not result then
        warn("Falha ao obter: " .. childName)
    end
    return result
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Player = Players.LocalPlayer

if not Player then
    hub.fastAttackReady=false
    warn("Nenhum jogador local encontrado.")
    return
end

local Characters = SafeWaitForChild(workspace, "Characters")
local Enemies = SafeWaitForChild(workspace, "Enemies")

local Modules = SafeWaitForChild(ReplicatedStorage, "Modules")
local Net = SafeWaitForChild(Modules, "Net")

local Module = {}

Module.FastAttack = (function()
    local FastAttack = {
        Distance = 100,
        attackMobs = true,
        attackPlayers = true,
        Equipped = nil
    }

    local RegisterAttack = SafeWaitForChild(Net, "RE/RegisterAttack")
    local RegisterHit = SafeWaitForChild(Net, "RE/RegisterHit")
    hub.fastAttackReady=RegisterAttack~=nil and RegisterHit~=nil
    if not hub.fastAttackReady then
        local missing=RegisterAttack==nil and RegisterHit==nil
            and "RegisterAttack/RegisterHit" or RegisterAttack==nil
            and "RegisterAttack" or "RegisterHit"
        hub.fastAttackStatus="Fast Attack indisponível • "..missing.." ausente"
        warn("[SK HUB] "..hub.fastAttackStatus)
        if questStatus then questStatus:Set(hub.fastAttackStatus,true) end
    else
        hub.fastAttackStatus=nil
    end

    local function IsAlive(character)
        return character and character:FindFirstChild("Humanoid") and character.Humanoid.Health > 0
    end

    local function ProcessEnemies(OthersEnemies, Folder)
        if not Folder then return end
        for _, Enemy in Folder:GetChildren() do
            if demo.AutoFarmLevel and not hub.pvpTarget and hub.villageFarm(demo.quest) and hub.villageBoss(Enemy.Name) then continue end
            local Head = Enemy:FindFirstChild("Head")
            if Head and IsAlive(Enemy) then
                local distance = Player:DistanceFromCharacter(Head.Position)
                if distance < FastAttack.Distance then
                    if Enemy ~= Player.Character and not skipActive(Enemy)
                        and (not hub.pvpTarget or Enemy==hub.pvpTarget.Character) then
                        table.insert(OthersEnemies, { Enemy, Head, distance })
                    end
                end
            end
        end
    end

    local function collectGroup(rows,group,folder,focus)
        if not folder then return end
        for npc in pairs(group) do
            if npc.Parent==folder and npc~=Player.Character and IsAlive(npc) and not skipActive(npc) then
                local head=npc:FindFirstChild("Head")
                if head then
                    local distance=Player:DistanceFromCharacter(head.Position)
                    if distance<=60 and distance<FastAttack.Distance then
                        table.insert(rows,{npc,head,distance})
                        if npc==focus then rows[1],rows[#rows]=rows[#rows],rows[1] end
                    end
                end
            end
        end
    end
    local swingGroup = 0
    local turns=setmetatable({}, {__mode="k"})
    local leader,untilTime,turn=nil,0,0
    function FastAttack:rotateGroup(hits,now)
        local chosen=1
        for i,row in ipairs(hits) do
            if now<untilTime and row[1]==leader then
                chosen=i
                break
            end
            if (turns[row[1]] or 0)<(turns[hits[chosen][1]] or 0) then chosen=i end
        end
        if now>=untilTime or hits[chosen][1]~=leader then
            turn+=1
            leader=hits[chosen][1]
            turns[leader]=turn
            untilTime=now+0.12
        end
        hits[1],hits[chosen]=hits[chosen],hits[1]
    end
    function FastAttack:Attack(OthersEnemies)
        if #OthersEnemies == 0 then return end

        local focus=hoverStep and hoverStep==hub.farmFollow and hub.farmEnemy
        local members=focus and not hub.pvpTarget and hub.farmGroup
        local hits={}
        if members and members[focus] then
            local seen={}
            for _,row in ipairs(OthersEnemies) do
                if members[row[1]] and not seen[row[1]] then
                    seen[row[1]]=true
                    table.insert(hits,{row[1],row[2]})
                end
            end
            if not seen[focus] then return end
            if #hits>1 then self:rotateGroup(hits,os.clock()) end
        else
            local groups = math.ceil(#OthersEnemies / 2)
            swingGroup = swingGroup % groups + 1
            for index = (swingGroup - 1) * 2 + 1, math.min(swingGroup * 2, #OthersEnemies) do
                table.insert(hits, { OthersEnemies[index][1], OthersEnemies[index][2] })
            end
            if focus and #OthersEnemies>2 and OthersEnemies[1][1]==focus then
                self.lastPartner=self.lastPartner or setmetatable({}, {__mode="k"})
                local other=OthersEnemies[2]
                for i=3,#OthersEnemies do
                    local candidate=OthersEnemies[i]
                    if (self.lastPartner[candidate[1]] or 0)<(self.lastPartner[other[1]] or 0) then
                        other=candidate
                    end
                end
                self.sequence=(self.sequence or 0)+1
                self.lastPartner[other[1]]=self.sequence
                hits={{focus,OthersEnemies[1][2]},{other[1],other[2]}}
            end
        end
        local first=hits[1]
        if RegisterAttack then RegisterAttack:FireServer(Settings.ClickDelay or 0) end
        if RegisterHit then
            RegisterHit:FireServer(first[2],hits)
            if members and hub.motionTrace then hub.recordGroup(hits) end
            if focus and (members or first[1]==focus) then hub.farmAttempts=(hub.farmAttempts or 0)+1 end
        end
    end

    function FastAttack:AttackNearest(equippedWeapon)
        local OthersEnemies = {}

        local character=Player.Character
        if not character then return end
        equippedWeapon=equippedWeapon or character:FindFirstChildOfClass("Tool")
        local custom=equippedWeapon and equippedWeapon:FindFirstChild("LeftClickRemote")
        local focus=hoverStep and hoverStep==hub.farmFollow and hub.farmEnemy
        local folder=workspace:FindFirstChild("Enemies") or Enemies
        if focus and not custom and not hub.pvpTarget and hub.farmGroup and hub.farmGroup[focus] then
            collectGroup(OthersEnemies,hub.farmGroup,folder,focus)
            if #OthersEnemies>0 then self:Attack(OthersEnemies) end
            return
        end
        ProcessEnemies(OthersEnemies,folder)
        ProcessEnemies(OthersEnemies, workspace:FindFirstChild("Characters") or Characters)

        if hub.pvpTarget and hub.pvpTarget.Character then
            local enemy=hub.pvpTarget.Character
            local head=enemy:FindFirstChild("Head")
            local seen=false
            for _,data in ipairs(OthersEnemies) do
                if data[1]==enemy then seen=true break end
            end
            if head and not seen and IsAlive(enemy) then
                local distance=Player:DistanceFromCharacter(head.Position)
                if distance<FastAttack.Distance then
                    table.insert(OthersEnemies,{enemy,head,distance})
                end
            end
        end
        if focus and not hub.pvpTarget then
            local seen={}
            for i=#OthersEnemies,1,-1 do
                local row=OthersEnemies[i]
                if seen[row[1]] or row[3]>60 or (hub.farmGroup and not hub.farmGroup[row[1]] and not custom) then
                    table.remove(OthersEnemies,i)
                else
                    seen[row[1]]=true
                end
            end
        end
        table.sort(OthersEnemies, function(a,b)
            if focus and (a[1]==focus)~=(b[1]==focus) then return a[1]==focus end
            return a[3]<b[3]
        end)

        for index = #OthersEnemies, 13, -1 do
            OthersEnemies[index] = nil
        end

        if custom then

            swingGroup = swingGroup % math.max(#OthersEnemies, 1) + 1
            for offset = 0, #OthersEnemies - 1 do
                local enemyData = OthersEnemies[(swingGroup - 1 + offset) % #OthersEnemies + 1]
                local enemy = enemyData[1]
                local root = enemy:FindFirstChild("HumanoidRootPart")
                if root then
                    local direction = (root.Position - character:GetPivot().Position).Unit
                    pcall(function()
                        equippedWeapon.LeftClickRemote:FireServer(direction, 1)
                    end)
                end
            end
        elseif #OthersEnemies > 0 then

            self:Attack(OthersEnemies)
        end
    end

    function FastAttack:BladeHits()
        local Equipped = IsAlive(Player.Character) and Player.Character:FindFirstChildOfClass("Tool")
        if Equipped and Equipped.ToolTip ~= "Gun" then
            self:AttackNearest(Equipped)
        end
    end

    task.spawn(function()
        while task.wait(Settings.ClickDelay) and not hub.dead and _G.rz_FastAttack == FastAttack do
            if Settings.AutoClick and (hub.pvpTarget or (not hub.teacherTrip and not bosses.visiting and not bosses.seeking)) then
                local ok,err=pcall(FastAttack.BladeHits,FastAttack)
                if not ok then
                    warn("Fast Attack: "..tostring(err))
                    task.wait(0.5)
                end
            end
        end
    end)

    if not hub.dead then _G.rz_FastAttack = FastAttack end
    return FastAttack
end)()

print("Fast Attack carregado! AutoClick:", Settings.AutoClick, "Ready:", hub.fastAttackReady)
end)
end
