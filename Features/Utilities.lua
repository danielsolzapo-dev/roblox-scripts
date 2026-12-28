    local idle=toggle("Idle","Anti-AFK",function() end)
    hub:on(me.Idled,function()
        if not idle:Get() then return end
        local ok=pcall(function()
            local user=game:GetService("VirtualUser")
            user:CaptureController()
            user:ClickButton2(Vector2.new(0,0))
        end)
        if not ok then
            idle:Set(false,true)
            hub:Notify("warning","Anti-AFK indisponível neste ambiente.")
        end
    end)
    local lighting=game:GetService("Lighting")
    local saved=setmetatable({}, {__mode="k"})
    local links={}
    local function effect(obj)
        if obj:IsA("ParticleEmitter") or obj:IsA("Beam") or obj:IsA("Trail")
            or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") or obj:IsA("PostEffect") then
            if obj.Enabled then saved[obj]=true obj.Enabled=false end
        end
    end
    local generation=0
    local effectsOn=false
    local function effects(on)

        if on==effectsOn then return end
        effectsOn=on
        generation+=1
        local ticket=generation
        for _,c in ipairs(links) do c:Disconnect() end
        table.clear(links)
        if not on then
            for obj in pairs(saved) do pcall(function() obj.Enabled=true end) end
            table.clear(saved)
            return
        end
        for _,parent in ipairs({workspace,lighting}) do
            table.insert(links,parent.DescendantAdded:Connect(effect))
            task.spawn(function()
                for i,obj in ipairs(parent:GetDescendants()) do
                    if ticket~=generation or hub.dead then return end
                    effect(obj)
                    if i%250==0 then task.wait() end
                end
            end)
        end
    end

    local hideFxOn,boostOn=false,false
    local function refreshEffects() effects(hideFxOn or boostOn) end
    local shadows,quality,savedQuality,decoration
    local function boost(on)
        boostOn=on
        if on then
            if shadows==nil then shadows=lighting.GlobalShadows end
            lighting.GlobalShadows=false
            pcall(function()
                local rendering=settings():GetService("Rendering")
                if quality==nil then quality=rendering.QualityLevel end
                rendering.QualityLevel=Enum.QualityLevel.Level01
            end)
            pcall(function()
                local userSettings=settings():GetService("UserGameSettings")
                if savedQuality==nil then savedQuality=userSettings.SavedQualityLevel end
                userSettings.SavedQualityLevel=Enum.SavedQualitySetting.QualityLevel1
            end)
            pcall(function()
                local terrain=workspace:FindFirstChildOfClass("Terrain")
                if terrain then
                    if decoration==nil then decoration=terrain.Decoration end
                    terrain.Decoration=false
                end
            end)
        else
            if shadows~=nil then lighting.GlobalShadows=shadows shadows=nil end
            if quality~=nil then
                local previous=quality quality=nil
                pcall(function() settings():GetService("Rendering").QualityLevel=previous end)
            end
            if savedQuality~=nil then
                local previous=savedQuality savedQuality=nil
                pcall(function() settings():GetService("UserGameSettings").SavedQualityLevel=previous end)
            end
            if decoration~=nil then
                local previous=decoration decoration=nil
                pcall(function()
                    local terrain=workspace:FindFirstChildOfClass("Terrain")
                    if terrain then terrain.Decoration=previous end
                end)
            end
        end
        refreshEffects()
    end
    toggle("FPSBoost","FPS Boost • desempenho",boost)
    util:AddParagraph("Reduz qualidade gráfica, sombras, partículas e pós-processamento. Desligar restaura tudo.")

    local ultra,white,paused=false,false,false
    local overlay,ultraControl
    local function refreshScene()
        local want=ultra or white
        if paused~=want then
            local ok=pcall(function() RunService:Set3dRenderingEnabled(not want) end)
            if ok then
                paused=want
            elseif ultra then
                ultra=false
                ultraControl:Set(false,true)
                hub:Notify("warning","Este ambiente não permite pausar a renderização 3D.")
            elseif not want and not hub.dead then
                hub:Notify("warning","Não foi possível restaurar a renderização 3D.")
            end
        end
        if overlay then overlay:Destroy() overlay=nil end
        if (white or ultra) and not hub.dead then
            overlay=make("ScreenGui",playerGui,{Name=white and "SKWhite" or "SKUltra",DisplayOrder=hub.gui.DisplayOrder-1,IgnoreGuiInset=true,ResetOnSpawn=false})
            frame(overlay,U(1,0,1,0),nil,white and T.White or T.Window)
        end
    end
    ultraControl=util:AddToggle("Ultra FPS",false,function(on)
        ultra=on
        refreshScene()
    end)
    extraOptions.UltraFPS=ultraControl
    util:AddParagraph("Pausa toda a cena 3D. O Hub continua visível e as colisões são mantidas.")
    toggle("HideFX","Ocultar efeitos visuais",function(on) hideFxOn=on refreshEffects() end)
    extraOptions.WhiteScreen=util:AddToggle("Tela branca",false,function(on)
        white=on
        refreshScene()
    end)
    local supported
    local reconnect
    reconnect=toggle("Reconnect","Reconexão automática",function(on)
        if on and not supported then reconnect:Set(false,true) end
    end)
    local guiService=game:GetService("GuiService")
    local retry=false
    supported=pcall(function()
        hub:on(guiService.ErrorMessageChanged,function(message)
            if retry or not reconnect:Get() or not message or message=="" then return end
            local ok,code=pcall(function() return guiService:GetErrorCode().Value end)
            if not ok then code=tonumber(tostring(message):match("%f[%d](%d%d%d)%f[%D]")) end
            if code~=277 and code~=266 and code~=279 then return end
            retry=true
            task.delay(5,function()
                retry=false
                if not hub.dead and reconnect:Get() then travel("reconnect") end
            end)
        end)
    end)
    if not supported then util:AddParagraph("Este ambiente não expõe avisos de desconexão.") end
    local function findQueue()
        if type(queue_on_teleport)=="function" then return queue_on_teleport end
        if type(queueonteleport)=="function" then return queueonteleport end
        if type(syn)=="table" and type(syn.queue_on_teleport)=="function" then return syn.queue_on_teleport end
    end
    local auto
    auto=toggle("AutoExecute","AUTO EXECUTE",function(on)
        if on and not findQueue() then
            auto:Set(false,true)
            hub:Notify("warning","AUTO EXECUTE indisponível • ambiente sem fila de teleporte.")
            return
        end
        if not on and queued then

            local clear=type(clear_teleport_queue)=="function" and clear_teleport_queue
                or type(syn)=="table" and type(syn.clear_teleport_queue)=="function"
                    and syn.clear_teleport_queue
            if clear and pcall(clear) then
                queued=false
                hub:Notify("success","AUTO EXECUTE cancelado.")
            else
                hub:Notify("warning","AUTO EXECUTE já enfileirado • este ambiente não deixa cancelar.")
            end
        end
    end)
    arm=function()
        if queued or hub.dead or not auto:Get() then return end
        local queue=findQueue()
        if not queue then return end

        if hub.flushOptions then pcall(hub.flushOptions) end
        local snapshot=""
        if hub.snapshotOptions then
            local okSnap,snap=pcall(hub.snapshotOptions)
            if okSnap and type(snap)=="string" then snapshot=snap end
        end
        local source=([[
            if not game:IsLoaded() then game.Loaded:Wait() end
            if game.GameId~=%s then return end
            local players=game:GetService("Players")
            local deadline=os.clock()+30
            while not players.LocalPlayer and os.clock()<deadline do task.wait() end
            if not players.LocalPlayer then return end
            local player=players.LocalPlayer
            if player.UserId~=%s then return end
            local gui=player:WaitForChild("PlayerGui",30)
            if not gui or gui:FindFirstChild("SK_HUB") or shared.SK_HUB_Loading then return end
            shared.SK_HUB_Loading=true
            local ok,err=pcall(function()
                -- Release público primeiro: o repo principal é privado e o
                -- HttpGet dele falha no cliente (404). A URL antiga fica
                -- como reserva e com o texto exato, para a troca de URL do
                -- workflow de publicação continuar casando (no release ela
                -- vira a pública também, sem quebrar nada).
                local urls={
                    "https://raw.githubusercontent.com/danielsolzapo-dev/roblox-scripts/sk-hub-test/Loader.lua",
                    "https://raw.githubusercontent.com/danielsolzapo-dev/roblox-scripts/sk-hub-test/Loader.lua",
                }
                local loader,lastErr
                for attempt=1,3 do
                    for _,url in ipairs(urls) do
                        local fetched,code=pcall(function()
                            return game:HttpGet(url)
                        end)
                        if fetched and type(code)=="string" and code:find("SK_HUB_VERSION",1,true) then
                            local fn,loadErr=loadstring(code)
                            if fn then loader=fn break end
                            lastErr=loadErr
                        elseif fetched then
                            lastErr="resposta não parece o Loader do SK Hub"
                        else
                            lastErr=code
                        end
                    end
                    if loader then break end
                    task.wait(attempt)
                end
                if not loader then error("Loader indisponível após 3 tentativas ("..tostring(lastErr)..")") end
                if gui:FindFirstChild("SK_HUB") then return end
                shared.SK_HUB_Arrival={TeamChoice=%q,AutoExecute=true,Options=%q}
                loader()
            end)
            shared.SK_HUB_Loading=nil
            shared.SK_HUB_Arrival=nil
            if not ok then
                warn("SK Hub: "..tostring(err))
                pcall(function()
                    game:GetService("StarterGui"):SetCore("SendNotification",{
                        Title="SK Hub • AUTO EXECUTE",
                        Text="Não consegui reabrir o hub: "..tostring(err),
                        Duration=10,
                    })
                end)
            end
        ]]):format(tostring(game.GameId),tostring(me.UserId),selection:Get(),snapshot)
        queued=true
        local ok,result=pcall(queue,source)
        if not ok or result==false then
            queued=false
            hub:Notify("warning","Falha ao agendar AUTO EXECUTE.")
        end
    end
    hub:on(me.OnTeleport,function(phase)
        if phase==Enum.TeleportState.Failed then queued=false teleporting=false return end
        if phase==Enum.TeleportState.Started or phase==Enum.TeleportState.InProgress
            or phase==Enum.TeleportState.WaitingForServer then teleporting=true arm() end
    end)
    hub.noticeFilter={}
    for _,pair in ipairs({{"success","Sucesso"},{"warning","Avisos"},{"error","Erros"}}) do
        local kind=pair[1]
        toggle("Notice_"..kind,"Notificações • "..pair[2],function(on) hub.noticeFilter[kind]=on end,true)
    end
    hub.clearUtilities=function()
        hideFxOn=false
        boost(false)
        effects(false)
        ultra,white=false,false
        refreshScene()
    end
end
