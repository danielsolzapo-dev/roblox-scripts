local function stalled(npc,life,watch,attacking,village)
    local now,hp=os.clock(),life.Health
    if not attacking or hp<=0 then
        watch.since=nil
    elseif not watch.since or hp<watch.hp then
        watch.since=now
    elseif now-watch.since>=5 then
        skippedNPCs[npc]={reason="Sem dano",untilTime=now+(village and 3 or 15),life=life,hp=hp}
        return true
    end
    watch.hp=hp
    return false
end
local npcHeight = 20
do
local farmKey = storageKey.."_farm_controls"
local raw = shared[farmKey]
if raw == nil and type(readfile) == "function" then
    local ok, data = pcall(readfile, farmKey..".txt")
    if ok then raw = data end
end
if type(raw) == "string" then
    local height, click = raw:match("^(%d+)|([01])$")
    if height then
        npcHeight = math.clamp(tonumber(height), 1, 30)
        Settings.AutoClick = click == "1"
    end
end
local function saveFarmControls()

    local click=raceSavedAutoClick
    if click==nil then click=Settings.AutoClick end
    hub:storeData(farmKey, tostring(npcHeight).."|"..(click and "1" or "0"))
end
hub.farmClick=farmMain:AddToggle("Auto Click", Settings.AutoClick, function(enabled)
    if raceSavedAutoClick~=nil then

        raceSavedAutoClick=enabled
        Settings.AutoClick=true
    else
        Settings.AutoClick = enabled
    end
    saveFarmControls()
end)

extraOptions.TweenSpeed=farmMain:AddSlider("Velocidade do Tween",50,500,300,function() end)

farmMain:AddSlider("NPC Altura Acima",1,30,npcHeight,function(value)
    npcHeight = value
    saveFarmControls()
end)
