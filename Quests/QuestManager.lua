local function CheckQuest(MyLevel,placeId)
    local OldWorld=placeId==2753915549
    local NewWorld=placeId==4442272183
    local ThreeWorld=placeId==7449423635
    local Ms,NaemQuest,LevelQuest,NameMon,CFrameQuest,CFrameMon,patrol
    if not OldWorld and not NewWorld and not ThreeWorld then
        return nil,"Mundo não reconhecido."
    end
    if type(MyLevel)~="number" or MyLevel<1 then
        return nil,"Nível indisponível. Tente novamente após o carregamento."
    end
