    local server=home:CreateSection("Servidor")
    local metrics=server:AddParagraph("Medindo FPS e ping…")
    local state=server:AddParagraph("Servidor atual")
    local tp=game:GetService("TeleportService")
    local http=game:GetService("HttpService")
    local frames,elapsed=0,0
    hub:on(RunService.RenderStepped,function(dt)
        frames+=1
        elapsed+=dt
        if elapsed<1 then return end
        local fps=math.floor(frames/elapsed+0.5)
        frames,elapsed=0,0
        local ok,ping=pcall(function() return math.floor(me:GetNetworkPing()*1000+0.5) end)
        metrics:Set(("%d FPS  •  %s  •  %d/%d jogadores"):format(fps,ok and ping.." ms" or "Ping indisponível",#Players:GetPlayers(),Players.MaxPlayers),true)
    end)
    local function candidates(rows,low)
        local list={}
        for _,v in ipairs(rows) do
            if type(v)=="table" and type(v.id)=="string" and v.id~="" and v.id~=game.JobId
                and type(v.playing)=="number" and type(v.maxPlayers)=="number"
                and v.playing>=0 and v.playing<v.maxPlayers then
                table.insert(list,v)
            end
        end
        if low then
            table.sort(list,function(a,b) return a.playing<b.playing end)
        else
            for i=#list,2,-1 do
                local j=math.random(i)
                list[i],list[j]=list[j],list[i]
            end
        end
        while #list>5 do table.remove(list) end
        return list
    end
    local function summarize(err)
        local msg=tostring(err or "erro desconhecido"):gsub("%s+"," ")
        if #msg>110 then msg=msg:sub(1,110).."…" end
        return msg
    end

    local function fetchServers(url)
        local methods={}
        table.insert(methods,function() return game:HttpGet(url) end)
        local requestFn
        if type(request)=="function" then requestFn=request
        elseif type(http_request)=="function" then requestFn=http_request
        elseif type(syn)=="table" and type(syn.request)=="function" then requestFn=syn.request
        elseif type(fluxus)=="table" and type(fluxus.request)=="function" then requestFn=fluxus.request end
        if requestFn then
            table.insert(methods,function()
                local response=requestFn({Url=url,Method="GET",Headers={Accept="application/json"}})
                if type(response)=="table" then
                    local code=response.StatusCode or response.Status
                    if code and code~=200 then
                        error("HTTP "..tostring(code).." "..summarize(response.Body or response.body or ""))
                    end
                    return response.Body or response.body
                end
                return response
            end)
        end
        local lastError="sem método de consulta"
        for _,method in ipairs(methods) do
            local ok,body=pcall(method)
            if ok and type(body)=="string" and body~="" then
                local decodedOk,page=pcall(function() return http:JSONDecode(body) end)
                if decodedOk and type(page)=="table" and type(page.data)=="table" then
                    return page.data
                elseif decodedOk and type(page)=="table" and page.errors then
                    lastError=summarize(http:JSONEncode(page.errors))
                else
                    lastError="resposta inválida: "..summarize(body)
                end
            elseif not ok then
                lastError=summarize(body)
            else
                lastError="resposta vazia"
            end
        end
        return nil,lastError
    end
    local busy,pending,teleporting,retrying
    local function finish(ticket,msg)
        if hub.dead or busy~=ticket then return end
        busy=nil
        pending=nil
        state:Set(msg,true)
    end

    local function runRetry(reason,result)
        if not busy or retrying==busy or not pending or pending.ticket~=busy
            or not pending.retry then return false end
        local ticket=busy
        retrying=ticket
        local ok,err=pcall(pending.retry,reason,result)
        if retrying==ticket then retrying=nil end
        if not ok then finish(ticket,"Teleporte recusado: "..summarize(err)) end
        return true
    end

    local function attemptTeleport(ticket,placeId,target)
        if hub.dead or busy~=ticket then return end
        arm()
        state:Set("Entrando no servidor…",true)
        local ok,err=pcall(function()
            tp:TeleportToPlaceInstance(placeId,target,me)
        end)
        if not ok then

            task.defer(function()
                if pending and pending.ticket==ticket then
                    runRetry(summarize(err),"Failure")
                end
            end)
        end
    end
    local startPlace=2753915549

    local function reroute(ticket,mode,reason)
        task.spawn(function()
            if hub.dead or busy~=ticket then return end
            local viaStartDone=false
            local function viaStart(why)
                if viaStartDone or hub.dead or busy~=ticket then return end
                viaStartDone=true
                state:Set("Tentando pelo servidor inicial do jogo…",true)
                local low=mode=="low"
                local url="https://games.roblox.com/v1/games/"..startPlace.."/servers/Public?excludeFullGames=true&limit=100&sortOrder="..(low and "Asc" or "Desc")
                local rows=fetchServers(url)
                if hub.dead or busy~=ticket then return end
                local list=rows and candidates(rows,low) or {}
                local index=0
                pending={ticket=ticket}
                pending.retry=function(failReason)
                    if hub.dead or busy~=ticket then return end
                    index+=1
                    if index<=#list then
                        attemptTeleport(ticket,startPlace,list[index].id)
                    elseif index==#list+1 then
                        arm()
                        local ok,err=pcall(function() tp:Teleport(startPlace,me) end)
                        if not ok then finish(ticket,"Teleporte recusado: "..summarize(err)) end
                    else
                        finish(ticket,"Teleporte recusado: "..summarize(failReason or why or reason))
                    end
                end

                pending.retry(why)
            end
            pending={ticket=ticket,retry=function(why) viaStart(why) end}
            local sea=hub:seaPlace()
            local travelArg=({[2753915549]="TravelMain",[4442272183]="TravelDressrosa",[7449423635]="TravelZou"})[sea or 0]
            if travelArg then
                state:Set("Teleporte direto restrito • usando a rota do jogo…",true)
                arm()
                local folder=game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
                local remote=folder and folder:FindFirstChild("CommF_")
                if remote and remote:IsA("RemoteFunction") then
                    task.spawn(function() pcall(function() remote:InvokeServer(travelArg) end) end)
                    local deadline=os.clock()+8
                    while os.clock()<deadline and not hub.dead and busy==ticket and not teleporting and not viaStartDone do
                        task.wait(0.25)
                    end
                    if hub.dead or busy~=ticket or teleporting or viaStartDone then return end
                end
            end
            viaStart(reason)
        end)
    end
    local function travel(mode,target)
        if busy or hub.dead then return false end
        local ticket={}
        busy=ticket
        teleporting=false
        state:Set(mode=="rejoin" and "Reconectando…"
            or mode=="jobid" and "Entrando pelo Job ID…"
            or "Consultando servidores públicos…",true)
        task.delay(60,function() finish(ticket,"Tempo esgotado. Tente novamente.") end)
        task.spawn(function()
            local ok,err=pcall(function()
                if mode=="jobid" then

                    pending={ticket=ticket,retry=function(reason)
                        finish(ticket,"Não entrou pelo Job ID: "..summarize(reason)
                            .." • no 2º/3º Mar o jogo pode bloquear servidor específico.")
                    end}
                    attemptTeleport(ticket,game.PlaceId,target)
                    return
                end
                local sea=hub:seaPlace()

                if sea==4442272183 or sea==7449423635 then
                    return reroute(ticket,mode,"local restrito")
                end
                if mode=="hop" or mode=="low" then
                    local low=mode=="low"
                    local url="https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?excludeFullGames=true&limit=100&sortOrder="..(low and "Asc" or "Desc")
                    local rows,fetchError=fetchServers(url)
                    if hub.dead or busy~=ticket then return end
                    local list=rows and candidates(rows,low) or {}
                    if #list==0 then
                        return reroute(ticket,mode,fetchError or "nenhum outro servidor com vaga")
                    end
                    local index=0
                    pending={ticket=ticket}
                    pending.retry=function(reason,result)
                        if hub.dead or busy~=ticket then return end
                        if result=="Unauthorized" then
                            return reroute(ticket,mode,reason)
                        end
                        index+=1
                        if index>#list then
                            return reroute(ticket,mode,reason)
                        end
                        if index>1 then
                            state:Set(("Servidor recusou, tentando outro (%d/%d)…"):format(index,#list),true)
                            task.wait(0.6)
                        end
                        attemptTeleport(ticket,game.PlaceId,list[index].id)
                    end
                    runRetry()
                    return
                end
                if busy~=ticket or hub.dead then return end
                pending={ticket=ticket,retry=function(reason)
                    reroute(ticket,mode,reason)
                end}
                arm()
                state:Set("Entrando no servidor…",true)
                if mode=="reconnect" or (mode=="rejoin" and #Players:GetPlayers()==1) then
                    local okTp,errTp=pcall(function() tp:Teleport(game.PlaceId,me) end)
                    if not okTp then reroute(ticket,mode,summarize(errTp)) end
                else
                    attemptTeleport(ticket,game.PlaceId,game.JobId)
                end
            end)
            if not ok then finish(ticket,"Falha ao consultar ou entrar: "..summarize(err)) end
        end)
        return true
    end
    server:AddButton("Rejoin",function() travel("rejoin") end)
    server:AddButton("Server Hop",function() travel("hop") end)
    hub.serverHop=function() return travel("hop") end
    server:AddButton("Servidor com poucos jogadores",function() travel("low") end)

    local jobInput=server:AddInput("Job ID do servidor","",function() end)
    server:AddButton("Copiar Job ID do servidor",function()
        local id=game.JobId
        if not id or id=="" then
            return hub:Notify("warning","Job ID indisponível neste servidor.")
        end
        state:Set("Job ID atual • "..id,true)
        if type(setclipboard)=="function" and pcall(setclipboard,id) then
            hub:Notify("success","Job ID copiado.")
        else
            hub:Notify("warning","Sem área de transferência aqui • Job ID mostrado acima.")
        end
    end)
    server:AddButton("Entrar pelo Job ID",function()
        local id=tostring(jobInput:Get() or ""):gsub("^%s+",""):gsub("%s+$","")
        if not id:match("^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$") then
            return hub:Notify("warning","Cole um Job ID válido (formato com hífens).")
        end
        if id==game.JobId then
            return hub:Notify("warning","Você já está neste servidor.")
        end
        travel("jobid",id)
    end)
    hub:on(tp.TeleportInitFailed,function(who,result,errorMessage)
        if who~=me then return end
        queued=false
        teleporting=false
        local reason=errorMessage
        if not reason or reason=="" then reason=result and result.Name or "recusado" end
        if busy and pending and pending.ticket==busy then
            runRetry(reason,result and result.Name)
        elseif busy then
            finish(busy,"Teleporte recusado: "..summarize(reason))
        end
    end)
