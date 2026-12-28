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
