local farmMain=farm:CreateSection("Auto Farm")
local farmSpecial=farm:CreateSection("Missões especiais")
local farmTargets=farm:CreateSection("Materiais e chefes")
local farmChests=farm:CreateSection("Baús")
hub.farmChestsSection=farmChests
local farmDebug=farm:CreateSection("Diagnóstico")
for _,section in ipairs({farmMain,farmSpecial,farmTargets,farmChests,farmDebug}) do
    section.fixedLabels=true
end
local autoFarmLevel,questStatus
