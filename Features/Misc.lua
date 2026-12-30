function hub:setupMisc()
    local tab=hub.miscPage
    local lighting=game:GetService("Lighting")
    local rep=game:GetService("ReplicatedStorage")
    local flags={}
    local cleanup={}
    local function toggle(sec,id,label,fn)
        local c=sec:AddToggle(label,false,function(on)
            flags[id]=on
            if fn then fn(on) end
        end)
        cleanup[id]=c
        extraOptions["Misc_"..id]=c
        return c
    end
    local function parts()
        local char=me.Character
        return char,char and char:FindFirstChildOfClass("Humanoid"),char and char:FindFirstChild("HumanoidRootPart")
    end
    local function memory()
        local old=setmetatable({}, {__mode="k"})
        local function set(obj,k,v)
            if not obj then return end
            local record=old[obj] or {}
            old[obj]=record
            if record[k]==nil then record[k]=obj[k] end
            if obj[k]~=v then obj[k]=v end
        end
        local function reset()
            for obj,record in pairs(old) do
                for k,v in pairs(record) do pcall(function() obj[k]=v end) end
            end
            table.clear(old)
        end
        return set,reset
    end
    local world=tab:CreateSection("Mundo")
    local bright,undoBright=memory()
    local fog,undoFog=memory()
    local clock,undoClock=memory()
    local waves,undoWaves=memory()
    local rain,undoRain=memory()
    local function dry(obj)
        if not flags.rain or not (obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")) then return end
        local parent=obj
        for _=1,4 do
            if not parent then break end
            if parent.Name:lower():find("rain",1,true) and not parent.Name:lower():find("terrain",1,true) then
                rain(obj,"Enabled",false)
                return
            end
            parent=parent.Parent
        end
    end
    local period=world:AddDropdown("Horário",{"Original","Sempre dia","Sempre noite"},false,"Original",function(v)
        undoClock()
        flags.time=v=="Sempre dia" and 12 or (v=="Sempre noite" and 0 or nil)
    end)
    toggle(world,"light","Full Bright",function(on) if not on then undoBright() end end)
    toggle(world,"fog","Remover neblina",function(on) if not on then undoFog() end end)
    toggle(world,"rain","Ocultar chuva",function(on)
        if not on then undoRain() return end
        task.spawn(function()
            for i,obj in ipairs(workspace:GetDescendants()) do
                if hub.dead or not flags.rain then break end
                dry(obj)
                if i%300==0 then task.wait() end
            end
        end)
    end)
    hub:on(workspace.DescendantAdded,dry)
    toggle(world,"sea","Remover efeitos do mar",function(on) if not on then undoWaves() end end)
    local function environment()
        if flags.light then
            bright(lighting,"Brightness",3)
            bright(lighting,"Ambient",Color3.fromRGB(220,220,220))
            bright(lighting,"OutdoorAmbient",Color3.fromRGB(220,220,220))
        end
        if flags.time then clock(lighting,"ClockTime",flags.time) end
        if flags.fog then
            fog(lighting,"FogEnd",1000000)
            local atm=lighting:FindFirstChildOfClass("Atmosphere")
            fog(atm,"Density",0)
            fog(atm,"Haze",0)
        end
        if flags.sea then
            waves(workspace.Terrain,"WaterWaveSize",0)
            waves(workspace.Terrain,"WaterWaveSpeed",0)
            waves(workspace.Terrain,"WaterReflectance",0)
        end
    end
    local body=tab:CreateSection("Personagem")
    local collision,solid=memory()
    local jump,undoJump=memory()
    local height=15
    toggle(body,"infinite","Pulo infinito")
    hub:on(UIS.JumpRequest,function()
        local _,h=parts()
        if flags.infinite and h and h.Health>0 and not h.Sit then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end)
    toggle(body,"jump","Altura personalizada",function(on) if not on then undoJump() end end)
    extraOptions.JumpHeight=body:AddSlider("Altura do pulo",4,120,height,function(v) height=v end)

    local huntClip=false
    local clipOwner,clipChar
    local function applyClip(char)
        for _,p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then collision(p,"CanCollide",false) end
        end
    end
    function hub.travelClip(owner,char)
        if char then
            if char~=me.Character then return end
            clipOwner,clipChar=owner,char
            applyClip(char)
        elseif owner==clipOwner then
            clipOwner,clipChar=nil,nil
            if not huntClip and not flags.clip then solid() end
        end
    end
    hub.setHuntNoclip=function(on)
        huntClip=on and true or false
        if not huntClip and not flags.clip and not clipOwner then solid() end
    end
    toggle(body,"clip","Noclip",function(on) if not on and not huntClip and not clipOwner then solid() end end)
    hub:on(RunService.PreSimulation,function()
        if not clipOwner and not flags.clip and not huntClip and not flags.jump then return end
        local char,h=parts()
        if not h or h.Health<=0 or h.Sit then if not huntClip then solid() end return end
        if clipOwner and clipChar==char or huntClip then
            applyClip(char)
        elseif flags.clip then
            for _,p in ipairs(char:GetChildren()) do
                if p:IsA("BasePart") and p.CanCollide then collision(p,"CanCollide",false) end
            end
        end
        if flags.jump then
            if h.UseJumpPower then jump(h,"JumpPower",math.sqrt(2*workspace.Gravity*height))
            else jump(h,"JumpHeight",height) end
        end
    end)

    local abilityState={haki={delay=5,nextAt=0},ken={delay=5,nextAt=0},race={delay=10,nextAt=0}}
    local function resetAbility(name)
        local s=abilityState[name]
        s.delay,s.nextAt=name=="race" and 10 or 5,0
    end
    toggle(body,"haki","Auto Haki • Buso",function(on) if on then resetAbility("haki") end end)
    toggle(body,"ken","Auto Ken • Instinto",function(on) if on then resetAbility("ken") end end)

    toggle(body,"racev3","Ativar Raça V3 automaticamente",function(on) if on then resetAbility("race") end end)
    local equip=body:AddDropdown("Auto Equip",{"Desativado","Melee","Sword","Gun","Blox Fruit"},false,"Desativado",function() end)
    local function equipment()
        local char,h=parts()
        if not h or h.Health<=0 then return end
        local category=equip:Get()
        if category=="Desativado" or demo.AutoFarmLevel or hub.teacherTrip or hub.seaTrip then return end
        if category=="Melee" then
            local tool=hub.findMelee(hub.preferredStyle) or hub.findMelee()
            if tool and tool.Parent~=char then h:EquipTool(tool) end
            return
        end
        local bag=me:FindFirstChildOfClass("Backpack")
        if not bag then return end
        for _,container in ipairs({char,bag}) do
            for _,tool in ipairs(container:GetChildren()) do
                if tool:IsA("Tool") and (tool.ToolTip==category or (category=="Blox Fruit" and tool.ToolTip=="Fruit")) then
                    if container==bag then h:EquipTool(tool) end
                    return
                end
            end
        end
    end
    local function abilities()
        local char,h=parts()
        local remotes=rep:FindFirstChild("Remotes")
        if not char or not h or h.Health<=0 or not remotes then return end
        local observe=remotes:FindFirstChild("CommE_")
        if flags.racev3 and observe and os.clock()>=abilityState.race.nextAt then
            abilityState.race.nextAt=os.clock()+abilityState.race.delay
            pcall(function() observe:FireServer("ActivateAbility") end)
        end
        if flags.ken and observe then
            if char:FindFirstChild("Ken") or char:FindFirstChild("HasKen") then
                resetAbility("ken")
            elseif os.clock()>=abilityState.ken.nextAt then
                observe:FireServer("Ken",true)
                abilityState.ken.nextAt=os.clock()+abilityState.ken.delay
                abilityState.ken.delay=math.min(abilityState.ken.delay*2,60)
            end
        end
        local remote=remotes:FindFirstChild("CommF_")
        if flags.haki and remote then
            if char:FindFirstChild("HasBuso") then
                resetAbility("haki")
            elseif os.clock()>=abilityState.haki.nextAt then
                hub.invokeTimeout(remote,5,"Buso")
                abilityState.haki.nextAt=os.clock()+abilityState.haki.delay
                abilityState.haki.delay=math.min(abilityState.haki.delay*2,60)
            end
        end
    end
    local resetAt=-10
    body:AddButton("Reiniciar personagem",function()
        local _,h=parts()
        if not h then return end
        if os.clock()-resetAt>4 then resetAt=os.clock() return hub:Notify("warning","Toque novamente para reiniciar.") end
        resetAt=-10
        h.Health=0
    end)
    local cam=tab:CreateSection("Câmera")
    local fov,undoFov=memory()
    local zoom,undoZoom=memory()
    local offset,undoOffset=memory()
    local angle,range=70,300
    local pose,oldType,yaw,pitch,mouse,view,beforeShake
    local renderKey="SKMisc_"..game:GetService("HttpService"):GenerateGUID(false)
    local actions=game:GetService("ContextActionService")
    local function stopFree()
        if view then
            actions:UnbindAction(renderKey)
            view.CameraType=oldType
            view.CFrame=pose
            UIS.MouseBehavior=mouse
            view=nil
        end
    end
    local function startFree()
        stopFree()
        local c=workspace.CurrentCamera
        if not c then return end
        pose,oldType,mouse=c.CFrame,c.CameraType,UIS.MouseBehavior
        pitch,yaw=pose:ToOrientation()
        view=c
        c.CameraType=Enum.CameraType.Scriptable
        actions:BindActionAtPriority(renderKey,function() return Enum.ContextActionResult.Sink end,false,3000,Enum.KeyCode.W,Enum.KeyCode.A,Enum.KeyCode.S,Enum.KeyCode.D,Enum.KeyCode.Q,Enum.KeyCode.E)
    end
    toggle(cam,"fov","FOV personalizado",function(on) if not on then undoFov() end end)
    extraOptions.CameraFov=cam:AddSlider("Campo de visão",40,120,70,function(v) angle=v end)
    toggle(cam,"zoom","Zoom ampliado",function(on) if not on then undoZoom() end end)
    extraOptions.CameraZoom=cam:AddSlider("Zoom máximo",30,1200,300,function(v) range=v end)
    toggle(cam,"steady","Reduzir tremores",function(on) if not on then undoOffset() beforeShake=nil end end)
    toggle(cam,"free","Freecam",function(on) if on then startFree() else stopFree() end end)
    cam:AddParagraph("Freecam • WASD para mover, Q/E para descer e subir. Segure o botão direito para olhar.")
    local function restoreCamera()
        for _,k in ipairs({"free","steady","fov","zoom"}) do cleanup[k]:Set(false) end
    end
    cam:AddButton("Restaurar câmera",restoreCamera)
    local function key(k) return UIS:IsKeyDown(Enum.KeyCode[k]) and 1 or 0 end
    RunService:BindToRenderStep(renderKey,Enum.RenderPriority.Camera.Value+1,function()
        if hub.dead then return end
        local c=workspace.CurrentCamera
        if not c then return end
        if flags.steady and not flags.free and c.CameraType==Enum.CameraType.Custom then
            local _,h=parts()
            offset(h,"CameraOffset",Vector3.zero)
            beforeShake=c.CFrame
        else beforeShake=nil end
    end)
    RunService:BindToRenderStep(renderKey.."End",Enum.RenderPriority.Last.Value,function(dt)
        if hub.dead then return end
        local c=workspace.CurrentCamera
        if not c then return end
        if flags.fov then fov(c,"FieldOfView",angle) end
        if flags.zoom then zoom(me,"CameraMaxZoomDistance",range) end
        if beforeShake and flags.steady and not flags.free and c.CameraType==Enum.CameraType.Custom then c.CFrame=beforeShake end
        if not flags.free then return end
        if c~=view then startFree() end
        if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
            UIS.MouseBehavior=Enum.MouseBehavior.LockCurrentPosition
            local delta=UIS:GetMouseDelta()
            pitch=math.clamp(pitch-delta.Y*0.003,-1.54,1.54)
            yaw-=delta.X*0.003
        else UIS.MouseBehavior=mouse end
        local axis=UIS:GetFocusedTextBox() and Vector3.zero or Vector3.new(key("D")-key("A"),key("E")-key("Q"),key("S")-key("W"))
        if axis.Magnitude>1 then axis=axis.Unit end
        c.CFrame=CFrame.new(c.CFrame.Position)*CFrame.fromOrientation(pitch,yaw,0)*CFrame.new(axis*dt*60)
    end)
    local loc=tab:CreateSection("Localização")
    local coords=loc:AddParagraph("Aguardando personagem…")
    local saved,trip
    local homePoint=loc:AddParagraph("Nenhuma posição salva nesta sessão.")
    loc:AddButton("Salvar posição",function()
        local _,_,root=parts()
        if not root then return end
        saved=root.CFrame
        local p=saved.Position
        homePoint:Set(("Posição salva • %.1f, %.1f, %.1f"):format(p.X,p.Y,p.Z),true)
    end)
    loc:AddButton("Voltar pelo Tween",function()
        if not saved then return hub:Notify("warning","Salve uma posição primeiro.") end
        if trip or hub.seaTrip or hub.teacherTrip or hub.questTween or hub.whirlpoolRun or demo.AutoFarmLevel or hub.bringFruit:Get() then
            return hub:Notify("warning","Pause o farm e a coleta antes de voltar.")
        end
        local char,h,root=parts()
        if not root or not h then return end
        trip={}
        local token=trip
        local function valid()
            return trip==token and not hub.dead and me.Character==char and root.Parent==char and h.Health>0 and not demo.AutoFarmLevel and not hub.bringFruit:Get()
        end
        local ok,arrived=pcall(tweenToQuest,root,saved,valid)
        if trip==token then
            trip=nil
            if not ok or not arrived then hub:Notify("warning","Trajeto interrompido.") end
        end
    end)
    loc:AddButton("Cancelar retorno",function() trip=nil end)
    local alerts=tab:CreateSection("Alertas")
    toggle(alerts,"boss","Boss apareceu")
    toggle(alerts,"fruit","Fruta apareceu")
    toggle(alerts,"near","Jogador próximo")
    local radius=100
    extraOptions.AlertRadius=alerts:AddSlider("Raio em studs",20,1000,100,function(v) radius=v end)
    toggle(alerts,"moon","Lua cheia")
    toggle(alerts,"mirage","Ilha Mirage")
    local previous={}
    local function checkAlerts()
        local current={}
        local function seen(key,msg)
            current[key]=true
            if not previous[key] then hub:Notify("success",msg) end
        end
        local _,_,root=parts()
        if flags.near and root then
            for _,p in ipairs(Players:GetPlayers()) do
                local part=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                if p~=me and part and (root.Position-part.Position).Magnitude<=radius then
                    seen(p,"Jogador próximo • "..p.DisplayName)
                end
            end
        end
        local enemies=flags.boss and workspace:FindFirstChild("Enemies")
        if enemies then
            for _,npc in ipairs(enemies:GetChildren()) do
                local h=npc:FindFirstChildOfClass("Humanoid")
                local name=npc.Name:gsub("%s*%[.*$","")
                if h and h.Health>0 and (bosses.names[name] or bosses.isCyborg(npc.Name) or npc.Name:lower():find("boss",1,true)) then seen(npc,"Boss • "..name) end
            end
        end
        if flags.fruit then hub.scanFruits(workspace,0,function(item) seen(item,"Fruta • "..item.Name) end) end
        local sky=flags.moon and lighting:FindFirstChildOfClass("Sky")
        if sky and sky.MoonTextureId:match("%d+")== "9709149431" then seen("moon","Lua cheia detectada") end
        local map=flags.mirage and workspace:FindFirstChild("Map")
        if map and (map:FindFirstChild("MysticIsland") or map:FindFirstChild("Mirage Island")) then seen("mirage","Ilha Mirage detectada") end
        previous=current
    end
    local util=tab:CreateSection("Atalhos")
    local hide,undoHide=memory()
    local function hideGui(obj)
        if flags.ui and obj:IsA("ScreenGui") and not obj.Name:match("^SK") then hide(obj,"Enabled",false) end
    end
    hub:on(playerGui.ChildAdded,hideGui)
    toggle(util,"ui","Ocultar interface do jogo",function(on)
        if not on then undoHide() return end
        for _,obj in ipairs(playerGui:GetChildren()) do hideGui(obj) end
    end)
    util:AddButton("Resgatar todos os códigos",hub.redeemCodes)
    util:AddButton("Abrir loja de frutas",function()
        cleanup.ui:Set(false)
        hub.openFruitShop()
    end)
    util:AddButton("Abrir inventário",function()
        cleanup.ui:Set(false)
        local main=playerGui:FindFirstChild("Main")
        local panel=main and (main:FindFirstChild("Inventory") or main:FindFirstChild("InventoryContainer"))
        if panel and panel:IsA("GuiObject") then panel.Visible=true return end
        local ok=pcall(function()
            local hud=require(rep.Controllers.UI.HUD)
            local page=hud:GetPageControllerAsync("Inventory")
            page.open()
        end)
        if not ok then hub:Notify("warning","Inventário indisponível nesta interface.") end
    end)

    local npcs=tab:CreateSection("NPCs e verificações")

    local npcPoints={
        Trevor=Vector3.new(-337.478,331.133,643.445),
        Arowe=Vector3.new(-1988.877,124.841,-70.867),
        Bartilo=Vector3.new(-461.533,72.348,300.311),
        Alchemist=Vector3.new(-2774.856,71.664,-3568.650),
    }
    extraOptions.NpcTeleport=npcs:AddDropdown("NPC de destino",
        {"Trevor","Arowe","Bartilo","Alchemist"},false,"Trevor",function() end)
    npcs:AddButton("Ir até o NPC (Tween)",function()
        local name=extraOptions.NpcTeleport:Get()
        local point=npcPoints[name]
        if not point then return end
        if trip or hub.seaTrip or hub.teacherTrip or hub.questTween or hub.whirlpoolRun or demo.AutoFarmLevel or hub.bringFruit:Get() then
            return hub:Notify("warning","Pause o farm e a coleta antes de ir ao NPC.")
        end
        local char,h,root=parts()
        if not root or not h or h.Health<=0 then
            return hub:Notify("warning","Aguardando personagem vivo.")
        end
        trip={}
        local token=trip
        local function valid()
            return trip==token and not hub.dead and me.Character==char and root.Parent==char and h.Health>0 and not demo.AutoFarmLevel and not hub.bringFruit:Get()
        end
        hub:Notify("success","Indo até "..name.."…")
        local ok,arrived=pcall(tweenToQuest,root,CFrame.new(point+Vector3.new(0,3,0)),valid)
        if trip==token then
            trip=nil
            if not ok or not arrived then hub:Notify("warning","Trajeto até "..name.." interrompido.") end
        end
    end)
    npcs:AddParagraph("Só desloca pelo Tween do hub; não fala com o NPC nem gasta Beli/fruta.")

    local checkInfo=npcs:AddParagraph("Verificação ainda não feita.")
    npcs:AddButton("Verificar (somente leitura)",function()
        local lines={"Elite Hunter • verifique no NPC (sem chamada, pra não aceitar quest)"}
        local data=me:FindFirstChild("Data")
        local bones
        if data then
            for _,child in ipairs(data:GetChildren()) do
                if child.Name:lower():find("bone",1,true) and tonumber(child.Value) then
                    bones=tonumber(child.Value)
                    break
                end
            end
        end
        lines[#lines+1]="Bones • "..(bones and tostring(bones) or "não legível no Data")
        local cake
        local function visitCake(npc)
            if cake or not npc:IsA("Model") then return end
            if not npc.Name:lower():find("cake prince",1,true) then return end
            local life=npc:FindFirstChildOfClass("Humanoid")
            if life and life.Health>0 then cake="vivo neste servidor" end
        end
        for _,folderName in ipairs({"Enemies","Characters"}) do
            local folder=workspace:FindFirstChild(folderName)
            if folder then for _,npc in ipairs(folder:GetChildren()) do visitCake(npc) end end
        end
        for _,npc in ipairs(workspace:GetChildren()) do visitCake(npc) end
        if not cake and hub.respawnTimers then
            local ok,timers=pcall(hub.respawnTimers)
            if ok and type(timers)=="table" then
                for key,timer in pairs(timers) do
                    if tostring(key):lower():gsub("%W",""):find("cakeprince",1,true) then
                        cake="morto • volta em "..tostring(timer.text)
                        break
                    end
                end
            end
        end
        if not cake then
            cake=hub:seaPlace()==7449423635 and "não detectado (morto ou fora de alcance)"
                or "é chefe do 3º Mar"
        end
        lines[#lines+1]="Cake Prince • "..cake
        checkInfo:Set(table.concat(lines,"\n"),true)
    end)
    extraOptions.WorldTime=period
    extraOptions.AutoEquip=equip
    local function stopMisc()
        clipOwner,clipChar=nil,nil
        trip=nil
        for _,c in pairs(cleanup) do if c:Get() then c:Set(false) end end
        period:Set("Original")
        equip:Set("Desativado")
        undoClock()
        undoHide()
        solid()
        undoJump()
        stopFree()
        undoZoom()
        undoFov()
        undoOffset()
        undoBright()
        undoFog()
        undoRain()
        undoWaves()
    end
    local function stopAllAutomations()
        hub.stopSerial=(hub.stopSerial or 0)+1
        stopMisc()

        for _,c in ipairs({autoFarmLevel,extraOptions.ChestFarm,extraOptions.RaceV2,extraOptions.RaceV3,hub.bringFruit,hub.storeFruit,hub.farmClick,hub.includeBosses,extraOptions.Bring,extraOptions.Debug,extraOptions.Idle,extraOptions.Reconnect,extraOptions.AutoExecute,extraOptions.WalkWater,extraOptions.SpeedBoost}) do
            if c:Get() then c:Set(false) end
        end
        extraOptions.Sea2:Set(false)
        extraOptions.Saber:Set(false)
        hub.darkToggle:Set(false)
        autoFarmLevel:Set(false,true)
        for k,c in pairs(extraOptions) do if k:match("^Stats_") and c:Get() then c:Set(false) end end
        extraOptions.TeamChoice:Set("Manual")
        if hub.stopSniper then hub.stopSniper() end
        hub.stopColors()
        if hub.questTween then hub.questTween:Cancel() end
        hub:Notify("success","Automações desligadas.")
    end
    hub.stopAll=stopAllAutomations
    util:AddButton("Desligar todas as automações",stopAllAutomations)
    hub.clearMisc=function()
        RunService:UnbindFromRenderStep(renderKey)
        RunService:UnbindFromRenderStep(renderKey.."End")
        stopMisc()
    end
    hub:on(me.CharacterAdded,function()
        clipOwner,clipChar=nil,nil
        resetAbility("haki")
        resetAbility("ken")
        resetAbility("race")
        solid()
        undoJump()
        undoOffset()
        if flags.free then cleanup.free:Set(false) end
    end)
    local function worker(delay,fn)
        task.spawn(function()
            while not hub.dead do
                local ok,err=pcall(fn)
                if not ok then warn("SK Misc",err) end
                task.wait(delay)
            end
        end)
    end
    worker(0.4,function()
        if hub.current==tab then
            local _,_,root=parts()
            if root then
                local p=root.Position
                coords:Set(("X %.1f   •   Y %.1f   •   Z %.1f"):format(p.X,p.Y,p.Z),true)
            end
        end
        environment()
        equipment()
    end)
    worker(2,checkAlerts)
    worker(5,abilities)
end
hub:setupMisc()
