function hub.stopFarmMotion(root)
    root.AssemblyLinearVelocity=Vector3.zero
    root.AssemblyAngularVelocity=Vector3.zero
end
function hub.farmHeight()
    return math.max(npcHeight,7)
end
hub.bringOrder=setmetatable({}, {__mode="k"})
hub.bringSerial=0

function hub.combatCenter(p,params,inArea)
    local best,away=10,nil
    for i=0,7 do
        local a=i*math.pi/4
        local dir=Vector3.new(math.cos(a),0,math.sin(a))
        local hit=workspace:Raycast(p,dir*10,params)
        if hit and hit.Distance<best and math.abs(hit.Normal.Y)<0.4 then
            best,away=hit.Distance,dir
        end
    end
    if away then
        local candidate=p-away*(10-best)
        if not workspace:Raycast(p,candidate-p,params) and hub.safeFarmFloor(candidate,params,inArea) then
            return candidate
        end
    end
    return p
end
function hub.safeFarmFloor(p,params,inArea)
    local hit=workspace:Raycast(p+Vector3.new(0,1,0),Vector3.new(0,-8,0),params)
    if not hit or hit.Normal.Y<0.6 or hit.Material==Enum.Material.Water then return false end
    local name=hit.Instance.Name:lower()
    return name~="water" and name~="sea" and name~="ocean" and inArea(p)
end

function hub.clearFarmBody(p,params)
    local overlap=OverlapParams.new()
    overlap.FilterType=Enum.RaycastFilterType.Exclude
    overlap.FilterDescendantsInstances=params.FilterDescendantsInstances
    overlap.RespectCanCollide=true
    overlap.MaxParts=1
    return not workspace:GetPartBoundsInBox(CFrame.new(p),Vector3.new(4,4,4),overlap)[1]
end

-- Um recuo curto não inicia uma segunda viagem enquanto o acompanhamento está ativo.
function hub.needsFarmTravel(distance,following)
    return distance>(following and 12 or 4)
end

local corrections=setmetatable({}, {__mode="k"})
function hub.canAdjustMob(body,goal,now,crowded)
    local last=corrections[body]
    if last and (goal-last.goal).Magnitude<1 and now-last.time<(crowded and 0.3 or last.delay) then return false end
    local repeatMove=last and (goal-last.goal).Magnitude<1 and now-last.time<2
    corrections[body]={goal=goal,time=now,delay=repeatMove and math.min(1.2,last.delay*2) or 0.35}
    return true
end

-- Procura local em oito direções, sem mover o personagem durante a busca.
function hub.openFarmPoint(origin,params,inArea)
    local lift=Vector3.new(0,hub.farmHeight(),0)
    if hub.clearFarmBody(origin+lift,params) then return origin end
    for _,radius in ipairs({5,10}) do
        for i=0,7 do
            local a=i*math.pi/4
            local offset=Vector3.new(math.cos(a)*radius,0,math.sin(a)*radius)
            local p=origin+offset
            if not workspace:Raycast(origin,offset,params) and hub.safeFarmFloor(p,params,inArea)
                and hub.clearFarmBody(p,params) and hub.clearFarmBody(p+lift,params) then
                return p
            end
        end
    end
end

function hub.prisonPoint(origin,params,inArea)
    local h=hub.farmHeight()
    local function clear(p)
        local ceiling=workspace:Raycast(p,Vector3.new(0,h+2,0),params)
        local height=ceiling and math.min(h,math.floor(ceiling.Distance-2.1)) or h
        while height>=7 do
            if hub.clearFarmBody(p+Vector3.new(0,height,0),params) then return height end
            if height==7 then break end
            height=math.max(7,height-4)
        end
    end
    for _,radius in ipairs({0,5,10}) do
        for i=0,(radius==0 and 0 or 7) do
            local a=i*math.pi/4
            local offset=Vector3.new(math.cos(a)*radius,0,math.sin(a)*radius)
            local p=radius==0 and origin or origin+offset
            if (radius==0 or not workspace:Raycast(origin,offset,params)) and hub.safeFarmFloor(p,params,inArea)
                and hub.clearFarmBody(p,params) then
                local height=clear(p)
                if height then return p,height end
            end
        end
    end
end
