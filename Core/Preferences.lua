local changes=home:CreateSection("Novidades   "..SK_HUB_VERSION)
for i,str in ipairs({"Servidor e Utilidades na Home","AUTO EXECUTE após teleporte","Filtros de notificações"}) do
    local item=frame(changes.body,U(1,0,0,33))
    if i>1 then frame(item,U(1,0,0,1),nil,T.Line) end
    local draw=icon(item,i==3 and "check" or "plus",U(0,9,.5,0))
    hub:theme(function(a) draw(a,false) end)
    local detail=text(item,str,U(1,-28,1,0),P(28,0))
    detail.TextWrapped=true
    hub:layout(function(m) item.Size=U(1,0,0,m and 44 or 33) end)
end
local function restoreOptions()
    local key=storageKey.."_options"
    local function decode(raw)
        if type(raw)~="string" or raw=="" or #raw>=65536 then return nil end
        local ok,result=pcall(function() return game:GetService("HttpService"):JSONDecode(raw) end)
        if ok and type(result)=="table" then return result end
        return nil
    end

    local data,stamp=nil,-1
    local function consider(raw)
        local decoded=decode(raw)
        if not decoded then return end
        local at=tonumber(decoded._savedAt) or 0
        if at>=stamp then data,stamp=decoded,at end
    end
    consider(shared[key])
    if type(readfile)=="function" then
        local ok,result=pcall(readfile,key..".txt")
        if ok then consider(result) end
    end
    pcall(function()
        if type(getgenv)=="function" then consider(getgenv()[key]) end
    end)
    local previousRaw=shared.SK_HUB_PreviousOptions
    if not previousRaw then
        pcall(function()
            if type(getgenv)=="function" then
                previousRaw=getgenv().SK_HUB_PreviousOptions
            end
        end)
    end
    local previousData=decode(previousRaw)
    if previousData then data=previousData end
    shared.SK_HUB_PreviousOptions=nil
    pcall(function()
        if type(getgenv)=="function" then
            getgenv().SK_HUB_PreviousOptions=nil
        end
    end)
    local readOk=data~=nil
    data=data or {}

    local fileData={}
    for name,value in pairs(data) do fileData[name]=value end
    local arrival=shared.SK_HUB_Arrival
    local arrived=false
    local arrivedOptions=false
    if type(arrival)=="table" and arrival.AutoExecute then
        arrived=true

        local snap=decode(arrival.Options)
        if snap then
            arrivedOptions=true
            for name,value in pairs(snap) do data[name]=value end
        end
        data.AutoExecute=true
        if arrival.TeamChoice~=nil then data.TeamChoice=arrival.TeamChoice end
        shared.SK_HUB_Arrival=nil
    end

    local names={}
    for name in pairs(extraOptions) do names[#names+1]=name end
    table.sort(names,function(a,b)
        local noticeA=a:sub(1,7)=="Notice_"
        local noticeB=b:sub(1,7)=="Notice_"
        if noticeA~=noticeB then return noticeA end
        return a<b
    end)

    local restoredTrue={}
    local direct=hub.directPaint
    hub.directPaint=true
    for _,name in ipairs(names) do
        local item=extraOptions[name]
        local value=data[name]
        if name=="VendorSea" and data.SourceSea~=hub:seaPlace() then value=item.Default end
        if typeof(item.Default)=="Color3" and type(value)=="string" and value:match("^%x%x%x%x%x%x$") then
            value=hex(value)
        end
        if name~="AutoFarm" and typeof(value)==typeof(item.Default) then
            local ok,err=pcall(function() item:Set(value) end)
            if not ok then warn("[SK HUB] restaurar "..name..": "..tostring(err)) end
            if value==true then restoredTrue[name]=true end
        end
    end
    if data.AutoFarm==true then
        local ok,err=pcall(function() extraOptions.AutoFarm:Set(true) end)
        if not ok then warn("[SK HUB] restaurar AutoFarm: "..tostring(err)) end
        restoredTrue.AutoFarm=true
    end
    hub.directPaint=direct
    local restoredList={}
    for name in pairs(restoredTrue) do
        if extraOptions[name] and extraOptions[name]:Get()==true then
            restoredList[#restoredList+1]=name
        end
    end
    table.sort(restoredList)
    warn("[SK HUB] opções restauradas ligadas: "..table.concat(restoredList,", "))
    local saved={}
    local dirty=false
    local function flush()
        if not dirty or hub.dead then return end
        dirty=false
        saved.SourceSea=hub:seaPlace()
        saved._savedAt=os.time()
        hub:storeData(key,game:GetService("HttpService"):JSONEncode(saved))
    end
    hub.flushOptions=flush

    hub.snapshotOptions=function()
        local snap={SourceSea=hub:seaPlace(),_savedAt=os.time()}
        for name,item in pairs(extraOptions) do
            local v=item:Get()
            snap[name]=typeof(v)=="Color3" and v:ToHex() or v
        end
        return game:GetService("HttpService"):JSONEncode(snap)
    end
    local touched={}
    local restoreAt=os.clock()
    for name,item in pairs(extraOptions) do
        local id=name
        local function encode(v)
            return typeof(v)=="Color3" and v:ToHex() or v
        end
        saved[id]=encode(item:Get())
        item.saveOption=function(value)
            local v=encode(value)

            if os.clock()-restoreAt<4 and v~=data[id] then touched[id]=true end
            if saved[id]==v then return end
            saved[id]=v
            dirty=true
            if not hub.dragging then flush() end
        end
    end

    task.spawn(function()
        for _,delay in ipairs({0.5,2}) do
            task.wait(delay)
            if hub.dead then return end
            local directPaint=hub.directPaint
            hub.directPaint=true
            for name in pairs(restoredTrue) do
                local item=extraOptions[name]
                if item and name~="Saber" and name~="Sea2" and not touched[name]
                    and item:Get()~=true then
                    warn("[SK HUB] religando opção restaurada: "..name)
                    pcall(function() item:Set(true) end)
                end
            end
            hub.directPaint=directPaint
        end
    end)

    local function sameValue(a,b)
        if type(a)~="table" or type(b)~="table" then return a==b end
        if #a~=#b then return false end
        for i,v in ipairs(a) do if v~=b[i] then return false end end
        return true
    end
    for name in pairs(extraOptions) do
        local forced=arrived and (name=="AutoExecute" or name=="TeamChoice")
        if (fileData[name]~=nil or forced) and not sameValue(saved[name],fileData[name]) then
            dirty=true
            break
        end
    end

    if dirty and (readOk or arrivedOptions) then flush() else dirty=false end
    hub:on(Players.LocalPlayer.OnTeleport,flush)
end

local profile=settings:CreateSection("Perfil")
local function changed()
    if hub.persist then hub.persist() end
end
local alias=profile:AddInput("Apelido",display,changed)
local show=profile:AddToggle("Exibir nome",true,changed)
local presets,presetLabel=row(profile,"Presets")
local disabled=button(hub,presets,"Importar",P(89,32),U(1,-180,.5,-16),nil,"disabled")
local function applyProfile(silent)
    local name=alias:Get():match("^%s*(.-)%s*$")
    if name=="" then name=display; alias:Set(name,true) end
    safeName=name:gsub("&","&amp;"):gsub("<","&lt;"):gsub(">","&gt;")
    showName=show:Get()
    welcome.Text=showName and 'Bem-vindo, <font color="#'..hub.accent:ToHex()..'">'..safeName..'</font>' or "Bem-vindo!"
    nick.Visible=showName
    if not silent then hub:Notify("success","Perfil atualizado na Home.") end
end
local apply=button(hub,presets,"Aplicar",P(80,32),U(1,-80,.5,-16),function() call(applyProfile) end,"fill")
hub:layout(function(m)
    presets.Size=U(1,0,0,m and 80 or 46)
    presetLabel.Size=U(1,0,0,m and 28 or 46)
    disabled.Position=m and P(0,29) or U(1,-180,.5,-16)
    apply.Position=m and U(1,-80,0,29) or U(1,-80,.5,-16)
    disabled.Size=P(89,m and 44 or 32)
    apply.Size=P(80,m and 44 or 32)
end)
