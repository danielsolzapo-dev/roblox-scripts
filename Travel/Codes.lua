do
    local section=player:CreateSection("Códigos e viagens")

    local codes={
        "EASTEREXP","CHANDLER","SUB2CAPTAINMAUI","Enyu_is_Pro","Starcodeheo",
        "Sub2Fer999","Magicbus","JCWK","kittgaming","Bluxxy","fudd10_v2",
        "SUB2GAMERROBOT_EXP1","Axiore","Sub2Daigrock","Bignews","Sub2NoobMaster123",
        "StrawHatMaine","TantaiGaming","TheGreatAce","Fudd10","Sub2OfficialNoobie",
        "KITT_RESET","SUB2GAMERROBOT_RESET1","Sub2UncleKizaru",
    }
    section:AddParagraph("Inclui bônus de XP e 3 códigos que podem redefinir seus atributos.")
    local caption="Resgatar todos os códigos"
    local busy,btn=false,nil
    local function redeem()
        local folder=game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
        local remote=folder and folder:FindFirstChild("Redeem")
        if not remote or not remote:IsA("RemoteFunction") then
            hub:Notify("warning","Resgate de códigos indisponível.")
            return
        end
        local confirmed,failed=0,0
        local serial=hub.stopSerial
        for i,code in ipairs(codes) do
            if hub.dead or serial~=hub.stopSerial then return end
            btn.Text=("Resgatando %d/%d"):format(i,#codes)
            local done,ok,reply=false,false,nil
            task.spawn(function()
                ok,reply=pcall(function() return remote:InvokeServer(code) end)
                done=true
            end)
            local deadline=os.clock()+10
            while not done and not hub.dead and os.clock()<deadline do task.wait(0.1) end
            if hub.dead then return end
            if not done then
                hub:Notify("warning",("Sem resposta em %d/%d. Confirmados: %d."):format(i,#codes,confirmed))
                return
            end
            if not ok then failed+=1
            elseif reply==true then confirmed+=1 end
            if i<#codes then task.wait(1) end
        end
        hub:Notify(confirmed>0 and "success" or "info",
            ("Confirmados: %d • Sem confirmação: %d • Erros: %d"):format(confirmed,#codes-confirmed-failed,failed))
    end
    hub.redeemCodes=function()
        if busy or hub.dead then return end
        busy=true
        local ok,err=pcall(redeem)
        busy=false
        if hub.dead then return end
        btn.Text=caption
        if not ok then
            warn("SK HUB | "..tostring(err))
            hub:Notify("warning","Resgate interrompido.")
        end
    end
    btn=section:AddButton(caption,hub.redeemCodes)
    section:AddButton("Cancelar viagem",function()
        if hub.seaTrip and hub.seaTrip.dark then
            hub.darkToggle:Set(false)
            hub:Notify("warning","Auto Darkbeard cancelado.")
        elseif hub.seaTrip and hub.seaTrip.saber then
            extraOptions.Saber:Set(false)
            hub:Notify("warning","Auto Saber cancelado.")
        elseif hub.seaTrip and hub.seaTrip.race then
            extraOptions.RaceV2:Set(false)
            extraOptions.RaceV3:Set(false)
            hub:Notify("warning","Auto Raça cancelado.")
        elseif hub.seaTrip then
            extraOptions.Sea2:Set(false)
            hub:Notify("warning","Viagem ao Sea 2 cancelada.")
        elseif hub.teacherTrip then
            hub.teacherTrip.cancel=true
            hub:Notify("warning",hub.teacherTrip.island and "Cancelando viagem à ilha…" or "Cancelando viagem ao professor…")
        else
            hub:Notify("warning","Nenhuma viagem em andamento.")
        end
    end)
end
