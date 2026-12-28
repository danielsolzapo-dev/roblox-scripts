do
    local section=player:CreateSection("Movimento")
    local water,boost,speed=false,false,32
    local floor,tracked,original,applied
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Exclude
    params.IgnoreWater=false
    local function removeFloor()
        if floor then floor:Destroy() floor=nil end
    end
    local speedLink,patched
    local function resetSpeed()
        if speedLink then speedLink:Disconnect() speedLink=nil end
        local old,base,last=tracked,original,applied
        tracked,original,applied=nil,nil,nil
        if old and old.Parent and old.WalkSpeed==last then old.WalkSpeed=base end
    end
    local function applySpeed(h)
        if not boost or hub.dead or h~=tracked or not h.Parent or h.Health<=0 or h.Sit then return end
        applied=speed
        if h.WalkSpeed~=speed then h.WalkSpeed=speed end
    end
    local function updateSpeed(h)
        if tracked~=h then resetSpeed() end
        if not boost or not h then return end
        if not tracked then
            tracked,original=h,h.WalkSpeed
            speedLink=h:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
                if tracked~=h or patched or h.WalkSpeed==speed then return end

                patched=true
                applySpeed(h)
            end)
        end
        patched=false
        applySpeed(h)
    end
    local function surface(char,pos)
        params.FilterDescendantsInstances=floor and {char,floor} or {char}
        local hit=workspace:Raycast(pos+Vector3.new(0,48,0),Vector3.new(0,-72,0),params)
        if hit then
            local name=hit.Instance.Name:lower()
            if hit.Material==Enum.Material.Water or name=="water" or name=="sea" or name=="ocean" then
                return hit.Position.Y
            end
        end
        local map=workspace:FindFirstChild("Map")
        local plane=(map and map:FindFirstChild("WaterBase-Plane")) or workspace:FindFirstChild("WaterBase-Plane")
        if plane and plane:IsA("BasePart") then

            local y=plane.Position.Y+math.max(plane.Size.Y,112)/2
            if hit and hit.Instance~=plane and hit.Position.Y>=y then return end
            return y
        end
        if hit and hit.Instance.Name:lower()=="waterbase" then return hit.Position.Y end
        local base=(map and map:FindFirstChild("WaterBase")) or workspace:FindFirstChild("WaterBase")
        if base and base:IsA("BasePart") and base.CFrame.UpVector.Y>0.99 then
            local p=base.CFrame:PointToObjectSpace(pos)
            local y=base.Position.Y+base.Size.Y/2
            if math.abs(p.X)<=base.Size.X/2 and math.abs(p.Z)<=base.Size.Z/2
                and (not hit or hit.Position.Y<y) then return y end
        end
    end
    local function step()
        if not water and not boost then return end
        local char=Players.LocalPlayer.Character
        local h=char and char:FindFirstChildOfClass("Humanoid")
        local root=char and char:FindFirstChild("HumanoidRootPart")
        if not h or not root or h.Health<=0 then
            resetSpeed()
            removeFloor()
            return
        end
        if boost then updateSpeed(h) end
        if not water or h.Sit or hub.questTween or hub.whirlpoolRun or hub.dead then removeFloor() return end
        local pos=root.Position
        local y=surface(char,pos)
        if not y or pos.Y-y>14 or pos.Y-y< -45 then removeFloor() return end
        if not floor then
            floor=Instance.new("Part")
            floor.Name="SKWaterSurface"
            floor.Size=Vector3.new(28,1,28)
            floor.Anchored=true
            floor.Transparency=1
            floor.CastShadow=false
            floor.CanTouch=false
            floor.CanCollide=true
        end
        local top=y+0.65
        if pos.Y<top+1.5 then
            if hub.motionTrace then hub.motionTrace("AGUA",root,root.Position) end
            local v=root.AssemblyLinearVelocity
            root.AssemblyLinearVelocity=Vector3.new(v.X,math.max(0,v.Y),v.Z)
            root.CFrame=root.CFrame+Vector3.new(0,top+math.max(3,h.HipHeight+root.Size.Y/2)-pos.Y,0)
            if h:GetState()==Enum.HumanoidStateType.Swimming then h:ChangeState(Enum.HumanoidStateType.GettingUp) end
        end
        floor.CFrame=CFrame.new(pos.X,top-0.5,pos.Z)
        if not floor.Parent then floor.Parent=workspace end
    end
    extraOptions.WalkWater=section:AddToggle("Andar sobre a água",false,function(v)
        water=v
        if not v then removeFloor() end
    end)
    extraOptions.SpeedBoost=section:AddToggle("Aumentar velocidade",false,function(v)
        boost=v
        if v then step() else resetSpeed() end
    end)
    extraOptions.WalkSpeed=section:AddSlider("Velocidade",16,150,speed,function(v)
        speed=v
        if boost and tracked then applySpeed(tracked) end
    end)
    hub:on(RunService.PreSimulation,step)
    hub.clearMovement=function()
        water,boost=false,false
        removeFloor()
        resetSpeed()
    end
end
