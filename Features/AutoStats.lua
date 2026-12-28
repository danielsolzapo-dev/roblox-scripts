do
    local stats=player:CreateSection("Auto Stats")
    local attributes={"Melee","Defense","Sword","Gun","Demon Fruit"}
    local toggles={}
    for index,name in ipairs(attributes) do
        local control=stats:AddToggle(name=="Demon Fruit" and "Devil Fruit" or name,false,function() end)
        toggles[index]=control
        extraOptions["Stats_"..name]=control
    end
    local amount=stats:AddSlider("Pontos por vez",1,100,1,function() end)
    extraOptions.StatsAmount=amount
    local storage=game:GetService("ReplicatedStorage")
    local cursor=1
    local function distribute()
        local selected
        for offset=0,#attributes-1 do
            local i=(cursor+offset-1)%#attributes+1
            if toggles[i]:Get() then selected=i break end
        end
        if not selected then return end
        local data=Players.LocalPlayer:FindFirstChild("Data")
        local points=data and data:FindFirstChild("Points")
        local available=points and tonumber(points.Value) or 0
        local count=math.min(amount:Get(),available)
        if count<=0 then return end
        local remotes=storage:FindFirstChild("Remotes")
        local remote=remotes and remotes:FindFirstChild("CommF_")
        if not remote or not remote:IsA("RemoteFunction") then return end
        cursor=selected%#attributes+1
        hub.invokeTimeout(remote,5,"AddPoint",attributes[selected],count)
    end
    task.spawn(function()
        while task.wait(0.4) and not hub.dead do
            local ok,err=pcall(distribute)
            if not ok then
                warn("[SK HUB] Auto Stats: "..tostring(err))
                task.wait(2)
            end
        end
    end)
end
