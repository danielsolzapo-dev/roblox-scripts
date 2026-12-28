do
    local me=Players.LocalPlayer
    local altar=CFrame.new(3778.69604,14.8899994,-3499.44092,0.000052511692,0.99452728,-0.104477406,1,-0.0000525712967,0.00000275298953,-0.00000275298953,-0.104477406,-0.99452734)
    local spawnPoint=Vector3.new(3777.859375,21.8515625,-3498.484375)
    local function status(text)
        if not hub.dead then hub.darkInfo:Set("Darkbeard • "..text,true) end
    end
    local function locate()
        local folder=workspace:FindFirstChild("Enemies")
        if not folder then return nil,nil,true end
        local loading=false
        for _,npc in ipairs(folder:GetChildren()) do
            local name=npc.Name:lower():gsub("%b[]",""):gsub("%s","")
            if name=="darkbeard" then
                local hp=npc:FindFirstChildOfClass("Humanoid")
                local part=npc:FindFirstChild("HumanoidRootPart")
                if hp and hp.Health>0 and part then return hp,part,false end
                if not hp or hp.Health>0 then loading=true end
            end
        end
        return nil,nil,loading
    end
    local function run(token)
        local char=me.Character
        local h=char and char:FindFirstChildOfClass("Humanoid")
        local root=char and char:FindFirstChild("HumanoidRootPart")
        local function valid()
            return not hub.dead and hub.seaTrip==token and hub.stopSerial==token.serial and hub.darkToggle:Get()
                and me.Character==char and root and root.Parent==char and h and h.Health>0 and hub:seaPlace()==4442272183
        end
        if not valid() then return "Personagem indisponível" end
        local function item()
            local bag=me:FindFirstChildOfClass("Backpack")
            local t=char:FindFirstChild("Fist of Darkness") or (bag and bag:FindFirstChild("Fist of Darkness"))
            if t and t:IsA("Tool") then return t end
        end
        local function melee()
            return hub.findMelee(hub.preferredStyle) or hub.findMelee()
        end
        local function waitBoss(seconds)
            local deadline=os.clock()+seconds
            repeat
                if not valid() then return end
                local life,part=locate()
                if life then return life,part end
                task.wait(0.25)
            until os.clock()>=deadline
            if valid() then return locate() end
        end
        if not melee() then return "Equipe um estilo Melee" end
        local hp,part,loading=locate()
        if not hp then
            status("Verificando Dark Arena")
            if char:FindFirstChild("Fist of Darkness") then h:UnequipTools() end
            local approach=CFrame.new(spawnPoint+Vector3.new(0,12,30))
            if not tweenToQuest(root,approach,valid) or not valid() then return "Viagem interrompida" end
            hp,part,loading=waitBoss(4)
            if not valid() then return "Interrompido" end
        end
        if not hp then
            if loading then return "Arena não carregada • item preservado" end
            local fist=item()
            if not fist then return "Boss ausente • sem Fist of Darkness" end
            if not melee() then return "Equipe um estilo Melee" end
            status("Aproximando do altar")
            local function free()
                local life,_,pending=locate()
                return valid() and not life and not pending
            end
            local arrived=tweenToQuest(root,CFrame.new(altar.Position+Vector3.new(0,5,0)),free)
            if not valid() then return "Interrompido" end
            hp,part,loading=locate()
            if not hp then
                if not arrived or loading or item()~=fist or (root.Position-altar.Position).Magnitude>12 then
                    return "Altar não confirmado"
                end
                token.fist=fist
                status("Invocando • tentativa única")
                h:EquipTool(fist)
                if free() and fist.Parent==char then root.CFrame=altar end
                hp,part=waitBoss(15)
                if not hp then return "Invocação não confirmada • verifique o item" end
            end
        end
        local function alive()
            return valid() and hp.Health>0 and hp.Parent==part.Parent and part:IsDescendantOf(workspace)
        end
        local deadline=os.clock()+300
        local update=0
        while alive() and os.clock()<deadline do
            local m=melee()
            if not m then return "Estilo Melee indisponível" end
            if m.Parent~=char then h:EquipTool(m) end
            if os.clock()>=update then
                status(("Em combate • %.0f HP"):format(hp.Health))
                update=os.clock()+1
            end
            local function above()
                local p=part.Position
                return CFrame.lookAt(p+Vector3.new(0,math.min(npcHeight,10),0.75),p)
            end
            if (root.Position-part.Position).Magnitude>20 and not tweenToQuest(root,above(),alive) then break end
            if not alive() then break end
            root.AssemblyLinearVelocity=Vector3.zero
            root.CFrame=above()
            if m.Enabled then m:Activate() end
            task.wait(0.32)
        end
        return hp.Health<=0 and "Derrotado" or "Combate interrompido • derrota não confirmada"
    end
    local function finish(token,msg)
        if hub.dead or hub.seaTrip~=token then return end
        hub.seaTrip=nil
        if hub.questTween then hub.questTween:Cancel() end
        if token.fist and me.Character and token.fist.Parent==me.Character then
            local h=me.Character:FindFirstChildOfClass("Humanoid")
            if h then pcall(function() h:UnequipTools() end) end
        end
        hub.darkToggle:Set(false,true)
        status(msg)
        if autoFarmLevel:Get() and token.serial==hub.stopSerial then onFarmLevel(true) end
    end
    function hub:toggleDark(enabled)
        if not enabled then
            if self.seaTrip and self.seaTrip.dark then finish(self.seaTrip,"Cancelado") end
            return
        end
        local function reject(msg)
            self.darkToggle:Set(false,true)
            status(msg)
        end
        if self:seaPlace()~=4442272183 then return reject("Disponível no 2º Mar") end
        if self.seaTrip or self.teacherTrip or self.whirlpoolRun or self.collectingFruit or (self.questTween and not demo.AutoFarmLevel) then
            return reject("Aguarde o trajeto atual")
        end
        local token={dark=true,serial=self.stopSerial}
        self.seaTrip=token
        if demo.AutoFarmLevel then onFarmLevel(false) end
        task.spawn(function()
            local ok,msg=pcall(run,token)
            if not ok then warn("SK Darkbeard: "..tostring(msg)) msg="Erro • confira o console" end
            finish(token,msg)
        end)
    end
end
