-- Pure local bookkeeping; this module never starts tasks or touches Roblox services.
local JobHealth = {}
function JobHealth.new(clock)
    local records = {}
    local api = {}
    function api.Start(name, generation)
        records[name] = {Name=name, Generation=generation, Status="running", StartedAt=clock(),
            UpdatedAt=clock(), Attempts=0, ConsecutiveErrors=0, TotalErrors=0}
    end
    function api.Result(name, generation, ok, failure)
        local record = records[name]
        if not record or record.Generation~=generation or record.Status=="stopped" then return nil end
        record.Attempts+=1
        record.UpdatedAt=clock()
        if ok then
            record.ConsecutiveErrors=0
            record.Status="running"
        else
            record.ConsecutiveErrors+=1
            record.TotalErrors+=1
            record.Status="retrying"
            record.LastError=tostring(failure):sub(1,400)
        end
        return record.ConsecutiveErrors
    end
    function api.Stop(name, reason)
        local record = records[name]
        if not record or record.Status=="stopped" then return end
        record.Status="stopped"
        record.UpdatedAt=clock()
        record.StoppedAt=clock()
        record.Reason=tostring(reason or "Parado")
    end
    function api.Snapshot()
        local list = {}
        for _, record in pairs(records) do
            local copy = table.clone(record)
            copy.Elapsed=math.max(0,(record.StoppedAt or clock())-record.StartedAt)
            list[#list+1]=copy
        end
        table.sort(list,function(a,b)return a.Name<b.Name end)
        return list
    end
    return api
end
return JobHealth
