-- PC runtime capability discovery and server selection. No Roblox dependencies.
local PCSupport = {}
local aliases = {
    Identify = {"identifyexecutor", "getexecutorname"},
    Compile = {"loadstring"},
    Clipboard = {"setclipboard", "toclipboard", "setrbxclipboard"},
    Read = {"readfile"}, Write = {"writefile"},
    FPSGet = {"getfpscap"}, FPSSet = {"setfpscap"},
    Queue = {"queue_on_teleport", "queueonteleport"},
    Request = {"request", "http_request"},
    Click = {"mouse1click"}, Touch = {"firetouchinterest"},
    Prompt = {"fireproximityprompt"}, Detector = {"fireclickdetector"},
    Ownership = {"isnetworkowner"},
}
function PCSupport.new(environment)
    local env = type(environment) == "table" and environment or {}
    local api = {}
    function api.Resolve(name)
        for _, key in ipairs(aliases[name] or {}) do
            if type(env[key]) == "function" then return env[key], key end
        end
        if name == "Request" or name == "Queue" then
            for _, container in ipairs({"syn", "fluxus"}) do
                local group = env[container]
                local key = name == "Request" and "request" or "queue_on_teleport"
                if type(group) == "table" and type(group[key]) == "function" then
                    return group[key], container .. "." .. key
                end
            end
        end
        return nil, "indisponível"
    end
    function api.Snapshot()
        local result = {Executor = "Não identificado", Version = "", Checks = {}}
        local identify = api.Resolve("Identify")
        if identify then
            local ok, name, version = pcall(identify)
            if ok then
                result.Executor = tostring(name or "Não identificado")
                result.Version = tostring(version or "")
            end
        end
        for name in pairs(aliases) do
            local fn, alias = api.Resolve(name)
            result.Checks[#result.Checks + 1] = {Name = name, Available = fn ~= nil, Alias = alias}
        end
        table.sort(result.Checks, function(a, b) return a.Name < b.Name end)
        return result
    end
    function api.Format()
        local snapshot = api.Snapshot()
        local rows = {"Executor: " .. snapshot.Executor .. " " .. snapshot.Version}
        for _, check in ipairs(snapshot.Checks) do
            rows[#rows + 1] = (check.Available and "OK " or "-- ") .. check.Name .. ": " .. check.Alias
        end
        rows[#rows + 1] = "APIs presentes não comprovam funcionamento no jogo."
        return table.concat(rows, "\n")
    end
    function api.SetFPS(value)
        local cap = tonumber(value)
        if not cap or cap ~= cap or cap % 1 ~= 0 or cap < 30 or cap > 360 then
            return false, "Escolha um FPS inteiro entre 30 e 360."
        end
        local setter = api.Resolve("FPSSet")
        if not setter then return false, "setfpscap não está disponível." end
        local ok, err = pcall(setter, cap)
        return ok, ok and ("Limite solicitado: " .. cap .. " FPS") or tostring(err)
    end
    return api
end
local function finite(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end
function PCSupport.SelectServer(rows, currentId, visited, order, minimum, maximum)
    local candidates, seen = {}, {}
    minimum, maximum = tonumber(minimum) or 0, tonumber(maximum) or math.huge
    for _, row in ipairs(type(rows) == "table" and rows or {}) do
        if type(row) == "table" and type(row.id) == "string" and row.id ~= "" and not seen[row.id]
            and row.id ~= currentId and not (visited and visited[row.id])
            and finite(row.playing) and finite(row.maxPlayers) and row.playing % 1 == 0
            and row.maxPlayers % 1 == 0 and row.playing >= 0 and row.maxPlayers > row.playing
            and row.playing >= minimum and row.playing <= maximum then
            seen[row.id] = true
            candidates[#candidates + 1] = {Id = row.id, Playing = row.playing}
        end
    end
    table.sort(candidates, function(a, b)
        if a.Playing == b.Playing then return a.Id < b.Id end
        return order == "Desc" and a.Playing > b.Playing or order ~= "Desc" and a.Playing < b.Playing
    end)
    return candidates[1] and candidates[1].Id or nil
end
return PCSupport
