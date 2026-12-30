-- @include Core/Services.lua
-- @include UI/Library.lua
-- @include UI/Window.lua
-- @include Core/Session.lua
-- @include UI/Home.lua
-- @include Features/Teams.lua
-- @include Features/Server.lua
-- @include UI/Dashboard.lua
-- @include Features/Utilities.lua
-- @include Core/Preferences.lua
-- @include Movement/Player.lua
-- @include Travel/Codes.lua
-- @include Features/AutoStats.lua
-- @include UI/Themes.lua
-- @include Quests/QuestManager.lua
-- @include Quests/Sea1.lua
-- @include Quests/Sea2.lua
-- @include Quests/Sea3.lua
-- @include Quests/Result.lua
-- @include Farm/Controls.lua
-- @include Utils/Logger.lua
-- @include Utils/MotionDebug.lua
-- @include Movement/Village.lua
-- @include Movement/Hover.lua
-- @include Movement/Tween.lua
-- @include Farm/Mode.lua
-- @include Farm/Bosses.lua
-- @include Farm/Materials.lua
-- @include Farm/Damage.lua
-- @include Farm/FastAttack.lua
-- @include Farm/BringControls.lua
-- @include Movement/Position.lua
-- @include Farm/BringMob.lua
-- @include Farm/AutoFarmLevel.lua
-- @include Utils/Debug.lua
-- @include Features/AutoChest.lua
-- @include Features/Fruit.lua
-- @include Features/ESP.lua
-- @include UI/Icon.lua
-- @include Features/Shop.lua
-- @include Features/Misc.lua
-- @include Travel/SecondSea.lua
-- @include Quests/Saber.lua
-- @include Travel/ThirdSea.lua
-- @include Features/Race.lua
-- @include Travel/Islands.lua

local function guarded(name,fn)
    local ok,err=pcall(fn)
    if not ok then warn("[SK HUB] "..name..": "..tostring(err)) end
end
guarded("restorePreferences",restorePreferences)
guarded("fx.update",fx.update)
hub.persist=savePreferences

guarded("fit",function() hub:fit() end)
guarded("Select",function() hub:Select(home) end)
extraOptions.IncludeBosses=hub.includeBosses
extraOptions.FruitESP=fruitESP
extraOptions.StoreFruit=hub.storeFruit
extraOptions.CollectFruit=hub.bringFruit
extraOptions.AutoFarm=autoFarmLevel
guarded("restoreOptions",restoreOptions)
