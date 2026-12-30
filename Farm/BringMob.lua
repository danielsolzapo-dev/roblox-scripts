function hub.isMonkeyName(name)
    local base=name:lower():gsub("%s*%[[^%]]*%]%s*$",""):gsub("%s+$","")
    return base=="monkey" or base=="monkeys" or base=="macaco" or base=="macacos"
end
function hub.isSnowBandit(name)
    local base=name:lower():gsub("%s*%[[^%]]*%]%s*$",""):gsub("%s+$","")
    return base=="snow bandit" or base=="snow bandits" or base=="bandido da neve" or base=="bandidos da neve"
end
local function bringSameType(folder,target,anchor,inArea,params,slots)
    if not bringEnabled or bringLimit<=1 then return end
    local nearby={}
    for _,npc in ipairs(folder:GetChildren()) do
        if npc~=target and (npc.Name==target.Name or (hub.isMonkeyName(target.Name) and hub.isMonkeyName(npc.Name)) or (hub.isSnowBandit(target.Name) and hub.isSnowBandit(npc.Name))) and not skipActive(npc) then
            local body=npc:FindFirstChild("HumanoidRootPart")
            local health=npc:FindFirstChildOfClass("Humanoid")
            if body and body:IsA("BasePart") and not body.Anchored and health and health.Health>0 then
                local distance=(body.Position-anchor.Position).Magnitude
                if distance<=250 and inArea(body.Position) then
                    if not hub.bringOrder[body] then
                        hub.bringSerial+=1
                        hub.bringOrder[body]=hub.bringSerial
                    end
                    table.insert(nearby,{body=body,distance=distance})
                end
            end
        end
    end
    slots=slots or {}
    table.sort(nearby,function(a,b)
        local x,y=slots[a.body],slots[b.body]
        if (x~=nil)~=(y~=nil) then return x~=nil end
        if a.distance==b.distance then return hub.bringOrder[a.body]<hub.bringOrder[b.body] end
        return a.distance<b.distance
    end)
    local spots,used,keep={},{},{}
    local free,moved=0,0
    -- Geometria independente da quantidade de sobreviventes.
    for i=1,6 do
        local a=(i-1)*math.pi/3
        local offset=Vector3.new(math.cos(a)*8,0,math.sin(a)*8)
        local p=anchor.Position+offset
        if inArea(p) and not workspace:Raycast(anchor.Position,offset,params)
            and hub.safeFarmFloor(p,params,inArea) and hub.clearFarmBody(p,params) then
            spots[i]=p
            free+=1
        end
    end
    local count=math.min(#nearby,bringLimit-1)
    -- Se dois NPCs trocaram de lugar, preserve as posições físicas válidas.
    for i=1,count do
        local body=nearby[i].body
        for index=1,6 do
            if spots[index] and not used[index] and (body.Position-spots[index]).Magnitude<4 then
                slots[body]=index
                keep[body]=true
                used[index]=true
                break
            end
        end
    end
    for i=1,count do
        local body=nearby[i].body
        local index=slots[body]
        if not keep[body] and index and spots[index] and not used[index] then
            keep[body]=true
            used[index]=true
        end
    end
    for body in pairs(slots) do
        if not keep[body] then slots[body]=nil end
    end
    for i=1,count do
        local body=nearby[i].body
        if not slots[body] then
            for _,index in ipairs({1,4,2,5,3,6}) do
                if spots[index] and not used[index] then
                    slots[body]=index
                    used[index]=true
                    break
                end
            end
        end
        local spot=spots[slots[body]]
        local crowded=false
        local occupied=false
        if spot then
            occupied=anchor.primary and (anchor.primary-spot).Magnitude<4
            crowded=(body.Position-anchor.Position).Magnitude<5
            for j=1,count do
                if j~=i then
                    local other=nearby[j].body.Position
                    if (body.Position-other).Magnitude<5 then crowded=true end
                    if (spot-other).Magnitude<4 then occupied=true end
                end
            end
        end
        if spot and not occupied and (body.Position-spot).Magnitude>(crowded and 1 or 1.75)
            and hub.canAdjustMob(body,spot,os.clock(),crowded) then
            body.CFrame=CFrame.lookAt(spot,anchor.Position)
            hub.stopFarmMotion(body)
            moved+=1
        end
    end
    return count,free,moved
end
