do
    local side=home:CreateSection("Escolha um lado")
    local sides={Piratas="Pirates",Marinheiros="Marines"}
    local sideInfo,selection
    local generationSide=0
    local function chooseSide(label)
        generationSide+=1
        local ticket=generationSide
        local wanted=sides[label]
        if not wanted then sideInfo:Set("Escolha manual no jogo.",true) return end
        local function valid()
            return not hub.dead and generationSide==ticket
        end
        local function confirmed()
            if me.Team and me.Team.Name==wanted then
                sideInfo:Set("Time confirmado • "..label,true)
                return true
            end
            return false
        end
        if confirmed() then return end
        sideInfo:Set("Aguardando entrada • "..label,true)
        task.spawn(function()
            local attempts=0
            local pending=false
            for tick=1,120 do
                if not valid() or confirmed() then return end
                local folder=game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
                local remote=folder and folder:FindFirstChild("CommF_")
                if remote and remote:IsA("RemoteFunction") and not pending and attempts<3 and tick%20==1 then
                    attempts+=1
                    pending=true
                    task.spawn(function()
                        if valid() and not confirmed() then
                            hub.invokeTimeout(remote,8,"SetTeam",wanted)

                            if valid() then confirmed() end
                        end
                        pending=false
                    end)
                end
                task.wait(0.25)
            end
            if valid() and not confirmed() then sideInfo:Set("Time não confirmado. Selecione novamente ou use a tela do jogo.",true) end
        end)
    end
    selection=side:AddDropdown("Time",{"Manual","Piratas","Marinheiros"},false,"Manual",chooseSide)
    extraOptions.TeamChoice=selection
    sideInfo=side:AddParagraph("Escolha manual no jogo.")
    hub:on(me:GetPropertyChangedSignal("Team"),function()
        local label=selection:Get()
        if sides[label] and (not me.Team or me.Team.Name==sides[label]) then chooseSide(label) end
    end)
    local arm,queued
