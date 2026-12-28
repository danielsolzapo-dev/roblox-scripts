do
    local sea=({[2753915549]=1,[4442272183]=2,[7449423635]=3})[hub:seaPlace()]
    local routes=({
        [1]={
            {"Pirate Starter",1071,16,1427},{"Marine Starter",-2573,7,2047},
            {"Middle Town",-656,8,1437},{"Jungle",-1680,50,176},
            {"Pirate Village",-1140,5,3825},{"Desert",897,6,4389},
            {"Frozen Village",1401,78,-1311},{"Marine Fortress",-4699,6,4228},
            {"Skypiea 1",-5406,411,-694},{"Prison",5208,19,737},
            {"Colosseum",-1342,12,-2929},{"Magma Village",-5317,12,8517},
            {"Underwater City",61406,26,1627},{"Skypiea 2",-4309,1087,-556},
            {"Skypiea 3",-5949,5468,2087},
            {"Fountain City (Freezeburg)",5263,75,4088},{"Jean-Luc / Mob Island",-2849,8,5342}
        },
        [2]={
            {"Kingdom of Rose",-424,73,1837},
            {"Green Zone",-2443,73,-3219},{"Graveyard",-5493,49,-794},
            {"Snow Mountain",605,401,-5372},{"Hot and Cold • Ice",-6060,16,-4905},
            {"Hot and Cold • Fire",-5431,16,-5297},{"Cursed Ship",1038,125,32912},
            {"Ice Castle",5669,28,-6483},{"Forgotten Island",-3053,237,-10148},
            {"Usoap's Island",4749,9,2850},{"Dark Arena",3777,16,-3498},
            {"Mini Sky Island",-260,49326,-35259},{"Indra Island"},{"Cave Island"},{"Remote Island"}
        },
        [3]={
            {"Port Town",-290,43,5582},{"Hydra Island",5449,602,751},
            {"Great Tree",2181,28,-6742},{"Floating Turtle",-10582,331,-8761},
            {"Castle on the Sea",-5478,314,-2808},
            {"Haunted Castle",-9516,142,5537},{"Peanut Island (Sea of Treats)",-2104,38,-10194},
            {"Ice Cream Island",-821,66,-10966},{"Cake Loaf",-2022,38,-12028},
            {"Chocolate Island",231,24,-12202},{"Candy Cane Island",-1149,14,-14446},
            {"Tiki Outpost",-16549,56,-173},{"Submerged Island"},
            {"Mirage Island","MysticIsland"},{"Kitsune Island","KitsuneIsland"},
            {"Prehistoric Island","PrehistoricIsland"}
        }
    })[sea] or {}

    local names={"Escolha uma ilha"}
    local destinations={}
    local function add(row)
        if destinations[row[1]] then return end
        destinations[row[1]]=row
        table.insert(names,row[1])
    end
    for _,row in ipairs(routes) do add(row) end
    local function locations()
        local origin=workspace:FindFirstChild("_WorldOrigin")
        return origin and origin:FindFirstChild("Locations")
    end
    local function resolve(row)
        if typeof(row[2])=="CFrame" then return row[2]*CFrame.new(0,2,5) end
        if type(row[2])=="number" then return CFrame.new(row[2],row[3]+4,row[4]) end
        local map=workspace:FindFirstChild("Map")
        local loc=locations()
        local obj=(loc and (loc:FindFirstChild(row[1]) or loc:FindFirstChild(row[2] or row[1])))
            or (map and (map:FindFirstChild(row[2] or row[1]) or map:FindFirstChild(row[1])))
        if not obj or not (obj:IsA("BasePart") or obj:IsA("Model")) then return end
        local pos=obj:GetPivot().Position
        if not map then return end
        local params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Include
        params.FilterDescendantsInstances={map,workspace.Terrain}
        params.RespectCanCollide=true
        for _,offset in ipairs({Vector3.zero,Vector3.new(42,0,0),Vector3.new(-42,0,0),Vector3.new(0,0,42),Vector3.new(0,0,-42)}) do
            local hit=workspace:Raycast(pos+offset+Vector3.new(0,500,0),Vector3.new(0,-1000,0),params)
            if hit and hit.Normal.Y>0.65 and hit.Material~=Enum.Material.Water and hit.Instance.Name:lower()~="water" then
                return CFrame.new(hit.Position+Vector3.new(0,5,0))
            end
        end
    end
    local section=player:CreateSection("Teleport para ilhas • "..tostring(sea or "?").."º Mar")
    local choice=section:AddDropdown("Ilha",names,false,names[1],function() end)
    local message=section:AddParagraph("Escolha o destino. A viagem pausa o farm até você reativá-lo.")
    local function report(msg) if not hub.dead then message:Set(msg,true) end end
    local function goDestination(name)
        local row=destinations[name]
        if not row then return report("Selecione uma ilha primeiro.") end
        if hub.teacherTrip or hub.seaTrip or hub.whirlpoolRun or hub.collectingFruit or (hub.questTween and not demo.AutoFarmLevel) then
            return report("Já existe um trajeto em andamento.")
        end
        local me=Players.LocalPlayer
        local char=me.Character
        local root=char and char:FindFirstChild("HumanoidRootPart")
        local h=char and char:FindFirstChildOfClass("Humanoid")
        if not root or not h or h.Health<=0 then return report("Aguarde o personagem renascer.") end
        local target=resolve(row)
        if target and hub:insideShip(target.Position) and not hub:shipAllowed() then return report("Cursed Ship • requer nível 1000.") end
        if not target then return report(name.." • ilha indisponível ou sem chão carregado.") end
        local token={island=true,serial=hub.stopSerial}
        hub.teacherTrip=token
        local function valid()
            return not hub.dead and not token.cancel and hub.teacherTrip==token and token.serial==hub.stopSerial
                and me.Character==char and root.Parent==char and h.Health>0 and not demo.AutoFarmLevel
        end
        local ok,arrived=pcall(function()
            if autoFarmLevel:Get() then autoFarmLevel:Set(false,false,true) end
            if not valid() then return false end
            report(name=="Cursed Ship" and "Cursed Ship • indo pela entrada…" or "Viajando para "..name.."…")
            return tweenToQuest(root,target,valid)
        end)
        if hub.teacherTrip==token then hub.teacherTrip=nil end
        if not ok then warn("SK Ilhas: "..tostring(arrived)) end
        if token.cancel or token.serial~=hub.stopSerial then report("Viagem cancelada.")
        elseif ok and arrived and root.Parent==char and (root.Position-target.Position).Magnitude<=12 then
            report("Chegou em "..name..".")
        elseif name=="Cursed Ship" and not hub:insideShip(root.Position) then report("Entrada do Cursed Ship não confirmada.")
        else report("Trajeto interrompido • "..name) end
    end
    section:AddButton("Ir para ilha",function() goDestination(choice:Get()) end)

end
