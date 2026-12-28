local function bringSameType(folder,target,anchor,inArea,params)
    if not bringEnabled or bringLimit<=1 then return end
    local nearby={}
    for _,npc in ipairs(folder:GetChildren()) do
        if npc~=target and npc.Name==target.Name and not skipActive(npc) then
            local body=npc:FindFirstChild("HumanoidRootPart")
            local health=npc:FindFirstChildOfClass("Humanoid")
            if body and body:IsA("BasePart") and not body.Anchored and health and health.Health>0 then
                local distance=(body.Position-anchor.Position).Magnitude
                if distance<=400 and inArea(body.Position) then
                    if not hub.bringOrder[body] then
                        hub.bringSerial+=1
                        hub.bringOrder[body]=hub.bringSerial
                    end
                    table.insert(nearby,{body=body,distance=distance})
                end
            end
        end
    end
    table.sort(nearby,function(a,b) return a.distance<b.distance end)
    local count=math.min(#nearby,bringLimit-1)

    for i=#nearby,count+1,-1 do nearby[i]=nil end
    table.sort(nearby,function(a,b) return hub.bringOrder[a.body]<hub.bringOrder[b.body] end)
    local radius=7
    for index=1,count do
        local entry=nearby[index]
        local angle=(index-1)/count*math.pi*2
        local spot=anchor.Position+Vector3.new(math.cos(angle)*radius,0,math.sin(angle)*radius)

        if (entry.body.Position-spot).Magnitude>1 and inArea(spot)
            and (not params or (not workspace:Raycast(anchor.Position,spot-anchor.Position,params)
                and hub.safeFarmFloor(spot,params,inArea))) then
            entry.body.CFrame=CFrame.lookAt(spot,Vector3.new(anchor.Position.X,spot.Y,anchor.Position.Z))
            entry.body.AssemblyLinearVelocity=Vector3.zero
            entry.body.AssemblyAngularVelocity=Vector3.zero
        end
    end
end
