do
    local debugPanel,debugRun,lastReport=nil,0,nil
    local function inspectQuest()
        local main=playerGui:FindFirstChild("Main")
        local hidden,missing,panel=questHidden()
        local data=Players.LocalPlayer:FindFirstChild("Data")
        local level=data and data:FindFirstChild("Level")
        local remotes=storage:FindFirstChild("Remotes")
        local remote=remotes and remotes:FindFirstChild("CommF_")
        local lines={
            "PlaceId "..game.PlaceId.." • Nível "..tostring(level and level.Value or "?"),
            "Main: "..(main and main.ClassName or "ausente"),
            "Quest: "..(missing or (hidden and "oculta" or "visível")),
            "CommF_: "..(remote and remote.ClassName or "ausente"),
        }
        table.insert(lines,"Farm="..tostring(demo.AutoFarmLevel).." • Bosses="..tostring(bosses.enabled).." • Click="..tostring(Settings.AutoClick))
        if panel then table.insert(lines,"Painel: "..panel:GetFullName()) end
        if hidden==false and panel then
            local labels={}
            for _,obj in ipairs(panel:GetDescendants()) do
                if obj:IsA("TextLabel") and obj.Visible and obj.Text~="" then
                    table.insert(labels,obj.Text:sub(1,85))
                    if #labels>=4 then break end
                end
            end
            table.insert(lines,"Objetivo: "..table.concat(labels," / "))
        end
        if demo.quest then
            table.insert(lines,"Quest: "..tostring(demo.quest.NaemQuest).." / "..tostring(demo.quest.LevelQuest).." • "..tostring(demo.quest.NameMon))
        end
        local b=bosses.forLevel(level and tonumber(level.Value) or 0)
        bosses.logEnemies(b)
        if b then
            local state=not bosses.enabled and "desligado" or not Settings.AutoClick and "Auto Click desligado"
                or bosses.seeking and "aceitando missão" or bosses.visiting and "procurando"
                or bosses.ready(b) and "vivo" or "fora de alcance ou ausente"
            table.insert(lines,"Boss: "..b[3].." • "..state)
        else
            table.insert(lines,"Boss: fora das faixas configuradas")
        end
        if hidden==nil then
            local names={}
            for _,child in ipairs((main or playerGui):GetChildren()) do
                table.insert(names,child.Name)
            end
            table.sort(names)
            table.insert(lines,(main and "Main" or "PlayerGui").." contém: "..table.concat(names,", ",1,math.min(#names,12))..(#names>12 and "…" or ""))
            local count=0
            for _,item in ipairs(playerGui:GetDescendants()) do
                if item:IsA("GuiObject") and string.find(string.lower(item.Name),"quest",1,true) and not string.find(string.lower(item.Name),"question",1,true) and not string.find(string.lower(item.Name),"request",1,true) then
                    count=count+1
                    table.insert(lines,item:GetFullName().." ["..item.ClassName.."]")
                    if count==5 then break end
                end
            end
            if count==0 then table.insert(lines,"Nenhum painel de missão identificado.") end
        end
        return table.concat(lines,"\n")
    end
    extraOptions.Debug=farmDebug:AddToggle("DEBUG",false,function(enabled)
        hub.debugFile(enabled)
        hub.motionDebug(enabled)
        debugRun=debugRun+1
        local run=debugRun
        lastReport=nil
        if not enabled then debugPanel:Set("DEBUG desligado",true) return end
        task.spawn(function()
            while run==debugRun and not hub.dead do
                local ok,report=pcall(inspectQuest)
                if not ok then report="Erro no DEBUG • "..tostring(report) end
                if hub.motionLast then report..="\n"..hub.motionLast end
                local totals=hub.damageSummary()
                if totals then report..="\n"..totals end
                local snapshot=report
                report="Log local: "..tostring(hub.logPath).."\n"..report
                if lastReport~=report then
                    hub.farmLog("ESTADO",snapshot)
                    lastReport=report
                    debugPanel:Set(report,true)
                    print("[SK HUB "..SK_HUB_VERSION.."]\n"..report)
                end
                task.wait(3)
            end
        end)
    end)
    debugPanel=farmDebug:AddParagraph("DEBUG desligado")
    farmDebug:AddButton("Copiar movimento",function()
        local data=hub.motionReport()
        if not data then return hub:Notify("warning","Ative DEBUG e inicie o farm.") end
        if type(setclipboard)=="function" and pcall(setclipboard,data) then
            hub:Notify("success","Histórico de movimento copiado.")
        else
            print(data)
            hub:Notify("warning","Histórico enviado ao console.")
        end
    end)
    farmDebug:AddButton("Copiar diagnóstico",function()
        if lastReport and type(setclipboard)=="function" then
            pcall(setclipboard,lastReport)
            hub:Notify("success","Diagnóstico copiado.")
        else
            hub:Notify("warning","Ligue o DEBUG primeiro para gerar o diagnóstico.")
        end
    end)
end
