-- Proteções locais da Vila dos Piratas. Missões de boss continuam independentes.
do
    function hub.villageFarm(q)
        return q and q.NaemQuest=="BuggyQuest1" and not q.boss and (q.NameMon=="Brute" or q.NameMon=="Pirate")
    end
    function hub.villageBoss(name)
        local base=name:lower():gsub("%s*%[.*","")
        return base=="bobby" or base=="chef" or base=="chefe" or base=="o chef" or base=="o chefe"
    end
    function hub.villageDanger(folder)
        if not folder then return end
        for _,npc in ipairs(folder:GetChildren()) do
            if hub.villageBoss(npc.Name) then
                local h=npc:FindFirstChildOfClass("Humanoid")
                local p=npc:FindFirstChild("HumanoidRootPart")
                if h and h.Health>0 and p then return p.Position end
            end
        end
    end
    function hub.outsideBoss(p,bossPos)
        return not bossPos or (p-bossPos).Magnitude>=42
    end
    function hub.villageRoute(start,goal,blocked)
        if (goal-start).Magnitude<8 or not blocked(start,goal) then return end
        for _,rise in ipairs({24,48,80}) do
            local y=math.max(start.Y,goal.Y)+rise
            local a=Vector3.new(start.X,y,start.Z)
            local b=Vector3.new(goal.X,y,goal.Z)
            if not blocked(start,a) and not blocked(a,b) and not blocked(b,goal) then return a,b end
        end
    end
    function hub.villageWaypoints(root,target)
        local params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances={root.Parent,workspace:FindFirstChild("Enemies")}
        params.RespectCanCollide=true
        return hub.villageRoute(root.Position,target.Position,function(a,b)
            return (a-b).Magnitude>0.1 and workspace:Raycast(a,b-a,params)~=nil
        end)
    end
    -- Só a geometria do mapa entre a câmera e o combate fica translúcida.
    local faded={}
    function hub.restoreFarmView(keep)
        for part,old in pairs(faded) do
            if not keep or not keep[part] then
                if part.Parent and math.abs(part.LocalTransparencyModifier-0.97)<0.0001 then part.LocalTransparencyModifier=old end
                faded[part]=nil
            end
        end
    end
    local function addSightPoints(points,pos)
        table.insert(points,pos)
        for _,delta in ipairs({Vector3.new(0,2,0),Vector3.new(0,-2,0),Vector3.new(1.5,0,0),Vector3.new(-1.5,0,0),Vector3.new(0,0,1.5),Vector3.new(0,0,-1.5)}) do
            table.insert(points,pos+delta)
        end
    end
    local function updateView()
        local cam=workspace.CurrentCamera
        local map=workspace:FindFirstChild("Map")
        local char=Players.LocalPlayer.Character
        local root=char and char:FindFirstChild("HumanoidRootPart")
        if not demo.AutoFarmLevel or not demo.quest or demo.quest.boss or not map or not root
            or not cam or cam.CameraType~=Enum.CameraType.Custom then
            hub.restoreFarmView()
            return
        end
        local targets={}
        addSightPoints(targets,root.Position)
        local enemy=hub.farmEnemy
        local p=enemy and enemy:FindFirstChild("HumanoidRootPart")
        if p then
            addSightPoints(targets,p.Position)
            table.insert(targets,(root.Position+p.Position)*0.5)
        end
        local keep={}
        for _,part in ipairs(cam:GetPartsObscuringTarget(targets,{char})) do
            if part:IsA("BasePart") and part:IsDescendantOf(map) and part.Transparency<0.97 then
                keep[part]=true
                if part.LocalTransparencyModifier<0.97 then
                    faded[part]=faded[part] or part.LocalTransparencyModifier
                    part.LocalTransparencyModifier=0.97
                end
            end
        end
        hub.restoreFarmView(keep)
    end
    local elapsed=0
    hub:on(RunService.RenderStepped or RunService.Heartbeat,function(dt)
        elapsed+=dt
        if elapsed<0.06 or (not demo.AutoFarmLevel and not next(faded)) then return end
        elapsed=0
        if not pcall(updateView) then hub.restoreFarmView() end
    end)
end
