local tweenToQuest
do
    local whirlpool=CFrame.new(4050.31104, -1.68800354, -1814.12402, -0.989758849, 0, -0.142773837, 0, 1, 0, 0.142773837, 0, -0.989758849)
    local exit=CFrame.new(61170.0469, -2, 1952.83398, -0.954693377, 0, 0.297590584, 0, 1, 0, -0.297590584, 0, -0.954693377)
    local function city(point)
        return (point-exit.Position).Magnitude<3000
    end
    local gate=CFrame.new(-6496.89795, 89.0350037, -116.509003, 0.819155693, 0, -0.573571265, 0, -1.00000024, -0, -0.573571265, 0, -0.819156051)
    function hub:shipAllowed()
        local data=Players.LocalPlayer:FindFirstChild("Data")
        local level=data and data:FindFirstChild("Level")
        return (level and tonumber(level.Value) or 0)>=1000
    end
    function hub:insideShip(pos)
        return self:seaPlace()==4442272183 and (pos-Vector3.new(1038,125,32912)).Magnitude<3000
    end
    function hub:enterShip(root,valid)
        if not self:shipAllowed() or not valid() then return false end
        if self:insideShip(root.Position) then return true end
        local parent=root.Parent
        local token={}
        self.whirlpoolRun=token
        local function alive()
            return not self.dead and self.whirlpoolRun==token and parent and root.Parent==parent and valid() and self:shipAllowed()
        end
        local function inside() return self:insideShip(root.Position) end
        local function moving() return alive() and not inside() end
        local ok,result=pcall(function()
            hoverStep=nil
            if demo.AutoFarmLevel then questStatus:Set("Cursed Ship • indo à entrada",true) end
            local reached=directTween(root,gate,moving,inside)
            if not alive() then return false end
            if inside() then return true end
            if not reached then return false end
            root.CFrame=gate
            local limit=os.clock()+8
            while moving() and os.clock()<limit do task.wait(0.1) end
            if alive() and not inside() and demo.AutoFarmLevel then questStatus:Set("Cursed Ship • entrada não confirmada",true) end
            return alive() and inside()
        end)
        if self.whirlpoolRun==token then self.whirlpoolRun=nil end
        if not ok then error(result,0) end
        return result
    end
    function hub:crossCity(root,target,valid)
        if self:insideShip(target.Position) then return self:enterShip(root,valid) end
        if hub:seaPlace()~=2753915549 then return valid() end
        local entering=city(target.Position)
        if city(root.Position)==entering then return valid() end
        local portal=entering and whirlpool or exit
        local token={}
        local parent=root.Parent
        hoverStep=nil
        self.whirlpoolRun=token
        local function alive()
            return self.whirlpoolRun==token and not self.dead and parent and root.Parent==parent and valid()
        end
        local function crossed()
            return city(root.Position)==entering
        end
        local function moving()
            return alive() and not crossed()
        end
        local ok,result=pcall(function()
            for attempt=1,2 do
                if not alive() then return false end
                if crossed() then return true end
                if demo.AutoFarmLevel then
                    questStatus:Set(entering and "Indo ao redemoinho de entrada" or "Saindo pelo redemoinho",true)
                end
                local reached=directTween(root,portal,moving,crossed)
                if not alive() then return false end
                if crossed() then return true end
                if not reached then return false end
                root.CFrame=portal
                local deadline=os.clock()+8
                while moving() and os.clock()<deadline do task.wait(0.1) end
                if not alive() then return false end
                if crossed() then return true end
            end
            return false
        end)
        if self.whirlpoolRun==token then self.whirlpoolRun=nil end
        if not ok then error(result,0) end
        return result
    end
    tweenToQuest=function(root,target,valid)
        if not hub:crossCity(root,target,valid) then return false end
        hub.farmLog("TWEEN",tostring(root.Position).." -> "..tostring(target.Position))
        if demo.AutoFarmLevel and hub.villageFarm(demo.quest) and not hub.teacherTrip and not hub.pvpTarget
            and (root.Position-target.Position).Magnitude<650 then
            local a,b=hub.villageWaypoints(root,target)
            if a then
                for _,p in ipairs({a,b}) do
                    if not valid() or not directTween(root,CFrame.new(p),valid) then return false end
                end
            end
        end
        local arrived=directTween(root,target,valid)
        hub.farmLog("TWEEN",arrived and "chegou" or "interrompido")
        return arrived
    end

    hub.tweenTravel=tweenToQuest
end
local onFarmLevel
