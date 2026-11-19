-- PC controls; dependencies are supplied by the standalone at initialization.
return function(ctx, Support)
    local env = getfenv()
    if type(getgenv) == "function" then
        local ok, globals = pcall(getgenv)
        if ok and type(globals) == "table" then env = setmetatable({}, {__index = function(_, key)
            local value = globals[key]
            if value ~= nil then return value end
            return getfenv()[key]
        end}) end
    end
    local runtime = Support.new(env)
    local page = ctx.Tab("PC / Potassium")
    local status = ctx.Label(page, "PC pronto. Execute o diagnóstico para identificar as APIs disponíveis.")
    local function inform(text) status.Text = tostring(text); return text end
    local function result(ok, detail) inform(detail); return ok, detail end
    ctx.Label(page, "F8: parar tudo. F9: mostrar/ocultar. Atalhos ignoram chat e caixas de texto.")
    local live, antiIdle, fruitAlerts, queueEnabled = true, false, false, false
    local worker, busy, generation, nextSearch = nil, false, 0, 0
    local visited = {[game.JobId] = true}
    local order, minimum, maximum = "Asc", 0, 11
    local alertSeen = setmetatable({}, {__mode = "k"})
    local originalFPS, changedFPS
    local getCap = runtime.Resolve("FPSGet")
    if getCap then
        local ok, value = pcall(getCap)
        if ok and type(value) == "number" and value == value and math.abs(value) < math.huge then originalFPS = value end
    end
    local function copy(text)
        local fn = runtime.Resolve("Clipboard")
        if not fn then return result(false, "Clipboard indisponível; consulte o relatório nesta aba.") end
        local ok, err = pcall(fn, text)
        return result(ok, ok and "Relatório copiado." or tostring(err))
    end
    ctx.Button(page, "Diagnóstico PC / Potassium", function() inform(runtime.Format()) end)
    ctx.Button(page, "Copiar diagnóstico PC", function() copy(runtime.Format()) end)
    local cap = 120
    ctx.Dropdown(page, "Limite de FPS", {"30", "60", "90", "120", "144", "165", "240", "360"}, "120", function(value) cap = tonumber(value) end)
    ctx.Button(page, "Aplicar limite de FPS", function()
        local ok, message = runtime.SetFPS(cap)
        if ok then changedFPS = true end
        result(ok, message)
    end)
    local function restoreFPS()
        if not changedFPS then return true, "Limite de FPS não foi alterado." end
        local setter = runtime.Resolve("FPSSet")
        if not setter or originalFPS == nil then return false, "Limite original indisponível; ajuste no executor." end
        local ok, err = pcall(setter, originalFPS)
        if ok then changedFPS = false end
        return ok, ok and "Limite de FPS original restaurado." or tostring(err)
    end
    ctx.Button(page, "Restaurar FPS original", function() result(restoreFPS()) end)
    local idleControl = ctx.Toggle(page, "Anti-inatividade", false, function(on) antiIdle = on end)
    ctx.Bind(ctx.Player.Idled, function()
        if not live or not antiIdle then return end
        local user = game:GetService("VirtualUser")
        local camera = workspace.CurrentCamera
        if not camera then return end
        local ok, err = pcall(function()
            user:CaptureController()
            user:Button2Down(Vector2.new(), camera.CFrame)
            user:Button2Up(Vector2.new(), camera.CFrame)
        end)
        if not ok then
            pcall(function() user:Button2Up(Vector2.new(), camera.CFrame) end)
            idleControl.Set(false); inform("Anti-inatividade indisponível: " .. tostring(err))
        end
    end, "pc.idle")
    local fruitControl = ctx.Toggle(page, "Avisar frutas observadas no chão", false, function(on)
        fruitAlerts = on
        alertSeen = setmetatable({}, {__mode = "k"})
    end)
    local queueControl = ctx.Toggle(page, "Reabrir hub após teleporte", false, function(on)
        queueEnabled = on
        if on and not runtime.Resolve("Queue") then inform("Fila de teleporte indisponível neste executor.") end
    end)
    ctx.Label(page, "Reabrir após teleporte carrega somente a interface; farms precisam ser iniciados novamente.")
    ctx.Bind(ctx.Player.OnTeleport, function(state)
        if not live or not queueEnabled or state ~= Enum.TeleportState.Started then return end
        local queue = runtime.Resolve("Queue")
        if not queue then inform("Fila de teleporte indisponível."); return end
        -- Guard shared across reloads: do not clear unrelated scripts from the executor queue.
        if ctx.Shared._XerecaQueuedJob == game.JobId then return end
        local source = 'loadstring(game:HttpGet("https://raw.githubusercontent.com/danielsolzapo-dev/roblox-scripts/main/main.lua"))()'
        local ok, err = pcall(queue, source)
        if ok then ctx.Shared._XerecaQueuedJob = game.JobId else inform("Falha ao enfileirar: " .. tostring(err)) end
    end, "pc.teleport.queue")
    ctx.Bind(game:GetService("TeleportService").TeleportInitFailed, function(player, _, message)
        if player == ctx.Player then
            ctx.Shared._XerecaQueuedJob = nil
            if live then inform("Teleporte recusado: " .. tostring(message)) end
        end
    end, "pc.teleport.failure")
    ctx.Dropdown(page, "Ordem dos servidores", {"Menos jogadores", "Mais jogadores"}, "Menos jogadores", function(value)
        order = value == "Mais jogadores" and "Desc" or "Asc"
    end)
    ctx.Slider(page, {Name = "Mínimo de jogadores", Min = 0, Max = 30, Step = 1, Default = 0, Callback = function(value) minimum = value end})
    ctx.Slider(page, {Name = "Máximo de jogadores", Min = 1, Max = 30, Step = 1, Default = 11, Callback = function(value) maximum = value end})
    local function stopSearch()
        generation += 1; busy = false
        local running = worker; worker = nil
        if running and running ~= coroutine.running() then pcall(task.cancel, running) end
    end
    local function serverHop()
        if busy then return result(false, "Busca de servidor já em andamento.") end
        if minimum > maximum then return result(false, "Mínimo de jogadores maior que o máximo.") end
        if os.clock() < nextSearch then return result(false, "Aguarde antes de repetir a busca de servidores.") end
        nextSearch = os.clock() + 15
        busy = true; generation += 1
        local ticket, selectedOrder, minPlayers, maxPlayers = generation, order, minimum, maximum
        inform("Buscando servidor público...")
        worker = task.defer(function()
            local ok, message = xpcall(function()
                local http = game:GetService("HttpService")
                local cursor, seenCursors = nil, {}
                for _ = 1, 5 do
                    if not live or ticket ~= generation then return "Busca cancelada." end
                    local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=" .. selectedOrder .. "&limit=100"
                    if cursor then url ..= "&cursor=" .. http:UrlEncode(cursor) end
                    local request = runtime.Resolve("Request")
                    local body
                    if request then
                        local response = request({Url = url, Method = "GET"})
                        if type(response) ~= "table" or tonumber(response.StatusCode) ~= 200 or type(response.Body) ~= "string" then
                            error("API de servidores não retornou HTTP 200; tente novamente mais tarde.", 0)
                        end
                        body = response.Body
                    else body = game:HttpGet(url) end
                    if not live or ticket ~= generation then return "Busca cancelada." end
                    local data = http:JSONDecode(body)
                    if type(data) ~= "table" or type(data.data) ~= "table" then error("Resposta inválida da API de servidores.", 0) end
                    local id = Support.SelectServer(data.data, game.JobId, visited, selectedOrder, minPlayers, maxPlayers)
                    if id then
                        local reopen = queueEnabled
                        ctx.StopAll()
                        -- StopAll invalidates this search; the chosen teleport is intentional.
                        ticket = generation
                        if not live then return "Hub descarregado." end
                        queueControl.Set(reopen)
                        visited[id] = true
                        game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, id, ctx.Player)
                        return "Teleporte solicitado; aguarde a confirmação do Roblox."
                    end
                    cursor = data.nextPageCursor
                    if type(cursor) ~= "string" or cursor == "" or seenCursors[cursor] then break end
                    seenCursors[cursor] = true
                    task.wait(1)
                end
                return "Nenhum servidor elegível nas cinco páginas consultadas."
            end, function(err) return tostring(err) end)
            if live and ticket == generation then
                busy = false; worker = nil; inform(message)
            end
        end)
        ctx.Track(worker)
        return true
    end
    ctx.Button(page, "Buscar e entrar em outro servidor", serverHop)
    ctx.Button(page, "Cancelar busca de servidor", function() stopSearch(); inform("Busca cancelada.") end)
    ctx.Button(page, "Limpar servidores visitados", function() table.clear(visited); visited[game.JobId] = true; inform("Histórico de servidores limpo.") end)
    ctx.Button(page, "Copiar PlaceId e JobId", function() copy("PlaceId: " .. game.PlaceId .. "\nJobId: " .. game.JobId) end)
    ctx.Button(page, "Copiar catálogo de funções", function()
        local rows = {"XERECA HUB • catálogo disponível neste mar"}
        for _, record in ipairs(ctx.Functions()) do rows[#rows + 1] = record.Tab .. " | " .. record.Kind .. " | " .. record.Name end
        copy(table.concat(rows, "\n"))
    end)
    ctx.Bind(ctx.Input.InputBegan, function(input, processed)
        if not live or processed or ctx.Input:GetFocusedTextBox() then return end
        if input.KeyCode == Enum.KeyCode.F8 then ctx.StopAll(); inform("Automações interrompidas por F8.")
        elseif input.KeyCode == Enum.KeyCode.F9 then ctx.ToggleUI() end
    end, "pc.hotkeys")
    local frames, elapsed, scanElapsed = 0, 0, 0
    local metrics = ctx.Label(page, "FPS observado: aguardando amostra.")
    ctx.Bind(game:GetService("RunService").Heartbeat, function(dt)
        if not live then return end
        frames += 1; elapsed += dt; scanElapsed += dt
        if elapsed >= 1 then
            if ctx.Visible() then metrics.Text = string.format("FPS observado: %.0f | Servidor: %s", frames / elapsed, game.JobId) end
            frames = 0; elapsed = 0
        end
        if fruitAlerts and scanElapsed >= 3 then
            scanElapsed = 0
            for _, object in ipairs(workspace:GetChildren()) do
                if (object:IsA("Tool") or object:IsA("Model")) and object.Name:lower():find("fruit", 1, true)
                    and object:FindFirstChild("Handle", true) and not alertSeen[object] then
                    alertSeen[object] = true
                    ctx.Notify({Title = "Fruta observada", Text = object.Name .. " no servidor atual."})
                end
            end
        end
    end, "pc.metrics")
    local api = {Snapshot = runtime.Snapshot, Report = runtime.Format, ServerHop = serverHop}
    function api.Stop()
        stopSearch(); idleControl.Set(false); fruitControl.Set(false); queueControl.Set(false)
    end
    ctx.Cleanup(function() api.Stop(); live = false; restoreFPS() end)
    return api
end
