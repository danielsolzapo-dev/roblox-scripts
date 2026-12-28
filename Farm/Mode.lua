local customFarm={mode=nil}
do
    local info=farmMain:AddParagraph("Identificando mar…")
    task.spawn(function()
        repeat
            local sea=({[2753915549]=1,[4442272183]=2,[7449423635]=3})[hub:seaPlace()]
            info:Set(sea and ("Mar atual • "..sea.."º Mar") or ("Identificando mar • ID "..game.PlaceId),true)
            if sea then break end
            task.wait(1)
        until hub.dead
    end)
end
autoFarmLevel=farmMain:AddToggle("Auto Farm",false,function(enabled)
    if not hub.seaTrip then onFarmLevel(enabled) end
end)

hub.farmModeChoice=farmMain:AddDropdown("Modo do Auto Farm",
    {"Level","Material","Chefe"},false,"Level",function(mode)
        if hub.setFarmMode then hub.setFarmMode(mode) end
    end)

hub.stopAutoFarm=function()

    if customFarm.mode=="race" or hub.raceTarget
        or (hub.seaTrip and hub.seaTrip.race) then return end
    if autoFarmLevel:Get() then autoFarmLevel:Set(false) end
end
extraOptions.Sea2=farmSpecial:AddToggle("Auto Quest Sea 2",false,function(enabled)
    if not enabled and hub.seaTrip and hub.seaTrip.sea2 then
        hub.seaTrip=nil
        if hub.questTween then hub.questTween:Cancel() end
        if autoFarmLevel:Get() then onFarmLevel(true) end
    end
    hub.seaInfo:Set(enabled and "Sea 2 • verificando nível" or "Missão do Sea 2 • desligada",true)
end)
hub.seaInfo=farmSpecial:AddParagraph("Missão do Sea 2 • desligada")
hub.saberInfo=farmSpecial:AddParagraph("Saber • desligado")
extraOptions.Saber=farmSpecial:AddToggle("Auto Saber",false,function(enabled)
    if not enabled and hub.seaTrip and hub.seaTrip.saber then
        hub.seaTrip=nil
        if hub.questTween then hub.questTween:Cancel() end
        if autoFarmLevel:Get() then onFarmLevel(true) end
    end
    hub.saberInfo:Set(enabled and "Saber • verificando nível" or "Saber • desligado",true)
end)
hub.darkToggle=farmSpecial:AddToggle("Auto Darkbeard",false,function(value)
    hub:toggleDark(value)
end)
hub.darkInfo=farmSpecial:AddParagraph("Darkbeard • usa o Fist of Darkness se o boss estiver ausente.")
hub.raceInfo=farmSpecial:AddParagraph("Raça • desligado")

local function raceToggle(mode)
    return function(enabled)
        if enabled then
            local other=mode=="V2" and extraOptions.RaceV3 or extraOptions.RaceV2
            if other and other:Get() then other:Set(false) end
        elseif hub.seaTrip and hub.seaTrip.race==mode then
            if hub.stopRaceFarm then hub.stopRaceFarm() end
            hub.seaTrip=nil
            if hub.questTween then hub.questTween:Cancel() end
            if autoFarmLevel:Get() then onFarmLevel(true) end
        end
        hub.raceInfo:Set(enabled and ("Raça "..mode.." • verificando") or "Raça • desligado",true)
    end
end
extraOptions.RaceV2=farmSpecial:AddToggle("Auto Raça V2",false,raceToggle("V2"))
extraOptions.RaceV3=farmSpecial:AddToggle("Auto Raça V3",false,raceToggle("V3"))

do
    local sea=hub:seaPlace()
    local sea1=sea==2753915549
    local sea2=sea==4442272183
    if sea then
        extraOptions.Sea2:SetVisible(sea1)
        hub.seaInfo:SetVisible(sea1)
        hub.saberInfo:SetVisible(sea1)
        extraOptions.Saber:SetVisible(sea1)
        hub.darkToggle:SetVisible(sea2)
        hub.darkInfo:SetVisible(sea2)
        hub.raceInfo:SetVisible(sea2)
        extraOptions.RaceV2:SetVisible(sea2)
        extraOptions.RaceV3:SetVisible(sea2)
    end
end
