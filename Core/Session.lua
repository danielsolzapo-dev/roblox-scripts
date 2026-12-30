local hub=Library:CreateWindow()

function hub.invokeTimeout(remote,seconds,...)
    local args=table.pack(...)
    local done,ok,result=false,false,nil
    local worker=task.spawn(function()
        local packed=table.pack(pcall(function()
            return remote:InvokeServer(table.unpack(args,1,args.n))
        end))
        ok=packed[1]
        result=packed
        done=true
    end)
    local deadline=os.clock()+(seconds or 8)
    while not done and not hub.dead and os.clock()<deadline do task.wait(0.05) end
    if not done then
        pcall(task.cancel,worker)
        return false,hub.dead and "cancelled" or "timeout"
    end
    return ok,table.unpack(result,2,result.n)
end
do
    local ids={2753915549,4442272183,7449423635}
    local marks={
        {"Jungle","Pirate Village","Middle Town","Frozen Village","Marine Starter","Pirate Starter","Skylands","Upper Skylands","Fountain City","Underwater City"},
        {"Kingdom of Rose","Green Zone","Cursed Ship","Hot and Cold","Ice Castle","Forgotten Island","Cafe"},
        {"Port Town","Hydra Island","Floating Turtle","Castle on the Sea","Great Tree","Tiki Outpost"}
    }
    local cached,raw
    function hub:seaPlace()
        local id=game.PlaceId
        if id==79091703265657 then return 4442272183 end
        if id==100117331123089 then return 7449423635 end
        if raw~=id then cached=nil raw=id end
        if cached then return cached end
        for _,known in ipairs(ids) do if id==known then return id end end
        local origin=workspace:FindFirstChild("_WorldOrigin")
        local locations=origin and origin:FindFirstChild("Locations")
        local map=workspace:FindFirstChild("Map")
        for i,list in ipairs(marks) do
            for _,name in ipairs(list) do
                if (locations and locations:FindFirstChild(name)) or (map and map:FindFirstChild(name)) then
                    cached=ids[i]
                    return cached
                end
            end
        end
        return nil
    end
    local limit=os.clock()+8
    while not hub.dead and not hub:seaPlace() and os.clock()<limit do task.wait(0.2) end

    if hub.dead then return end
end
