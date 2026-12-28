local busoOnSpawn
hub:on(Players.LocalPlayer.CharacterAdded,function(character)
    if busoOnSpawn then busoOnSpawn(character) end
end)
local bringEnabled,bringLimit=false,3
extraOptions.Bring=farmMain:AddToggle("Bring Mob",false,function(value)
    bringEnabled=value
end)
extraOptions.Limit=farmMain:AddSlider("NPC Máximo",1,6,bringLimit,function(value)
    bringLimit=math.clamp(math.round(value),1,6)
end)
