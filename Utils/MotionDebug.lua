do
    local rows,serial,started,lastSample,lastEvent,previous,lastMode={},0,0,0,0,nil,nil
    local function pos(p)
        return string.format("%.1f,%.1f,%.1f",p.X,p.Y,p.Z)
    end
    local function capture(mode,root,goal,part,hp,detail)
        local now=os.clock()
        local p=root.Position
        local speed=root.AssemblyLinearVelocity.Magnitude
        local spin=root.AssemblyAngularVelocity.Magnitude
        local delta=previous and (previous-p).Magnitude or 0
        previous=p
        local peak=delta>5 or speed>55 or spin>12
        local changed=mode~=lastMode
        if not changed and now-lastSample<0.15 and not (peak and now-lastEvent>0.04) then return end
        if peak then lastEvent=now end
        lastMode,lastSample=mode,now
        local cam=workspace.CurrentCamera
        local line=string.format("%.3f %s%s pos=%s dest=%s erro=%.1f salto=%.1f vel=%.1f giro=%.1f tween=%s cam=%.1f",
            now-started,mode,peak and "!" or "",pos(p),pos(goal),(p-goal).Magnitude,delta,speed,spin,
            tostring(hub.questTween~=nil),cam and (cam.CFrame.Position-p).Magnitude or -1)
        if part then line..=" npc="..pos(part.Position).." hp="..tostring(hp) end
        if detail then line..=" "..detail end
        serial+=1
        rows[(serial-1)%360+1]=line
        hub.motionLast=line
    end
    local counters,ids
    local function stats(npc)
        local item=counters[npc]
        if not item then
            ids+=1
            item={id=ids,sent=0,first=0}
            counters[npc]=item
        end
        return item
    end
    local batches,since=0,0
    local active,summary={},nil
    local function detach(npc)
        local slot=active[npc]
        if slot.connection then slot.connection:Disconnect() end
        active[npc]=nil
    end
    local function watchGroup(members)
        for npc,slot in pairs(active) do
            if slot.life~=npc:FindFirstChildOfClass("Humanoid") then
                detach(npc)
            elseif members[npc] then
                slot.left=nil
            elseif not slot.left then
                slot.left=os.clock()
            elseif os.clock()-slot.left>=1 then
                detach(npc)
            end
        end
        for npc in pairs(members) do
            local life=npc:FindFirstChildOfClass("Humanoid")
            if life and life.HealthChanged and not active[npc] then
                local slot={life=life,hp=life.Health}
                active[npc]=slot
                local item=stats(npc)
                slot.connection=life.HealthChanged:Connect(function(hp)
                    if active[npc]~=slot then return end
                    local loss=slot.hp-hp
                    slot.hp=hp
                    if loss<0 then
                        summary.recovered-=loss
                    elseif loss>0 then
                        summary.loss+=loss
                        summary.drops+=1
                        item.loss=(item.loss or 0)+loss
                        item.drops=(item.drops or 0)+1
                        if hp<=0 and not slot.dead then slot.dead=true summary.deaths+=1 end
                    end
                end)
            end
        end
    end
    function hub.endObservation()
        for npc in pairs(active) do detach(npc) end
        if summary and summary.start then
            summary.seconds+=os.clock()-summary.start
            summary.start=nil
        end
    end
    function hub.damageSummary()
        if not summary then return nil end
        local dt=summary.seconds+(summary.start and os.clock()-summary.start or 0)
        if dt<=0 then return nil end
        return string.format("Grupo observado %.1fs | envios=%d (%.1f/s) | quedasHP=%d | HP perdido=%.1f (%.1f/s) | mortes=%d | HP recuperado=%.1f | perda líquida=%.1f",
            dt,summary.sent,summary.sent/dt,summary.drops,summary.loss,summary.loss/dt,summary.deaths,summary.recovered,summary.loss-summary.recovered)
    end
    function hub.recordGroup(hits)
        batches+=1
        if summary.start then summary.sent+=1 end
        for i,pair in ipairs(hits) do
            local item=stats(pair[1])
            item.sent+=1
            if i==1 then item.first+=1 end
        end
    end
    function hub.groupReport(members)
        if not summary.start then summary.start=os.clock() since=summary.start batches=0 end
        watchGroup(members)
        local out={}
        for npc in pairs(members) do
            local item=stats(npc)
            local life=npc:FindFirstChildOfClass("Humanoid")
            local hp=life and life.Health or -1
            table.insert(out,string.format("#%d hp=%.1f delta=%.1f envios=%d principal=%d quedas=%d perda=%.1f",
                item.id,hp,hp-(item.hp or hp),item.sent,item.first,item.drops or 0,item.loss or 0))
            item.drops,item.loss=0,0
            item.hp=hp
            item.sent,item.first=0,0
        end
        table.sort(out)
        local now=os.clock()
        local interval=now-since
        local rate=interval>0 and batches/interval or 0
        batches,since=0,now
        return string.format("envios/s=%.1f ",rate)..table.concat(out," | ")
    end
    function hub.motionDebug(on)
        hub.endObservation()
        hub.motionTrace=nil
        if not on then return end
        summary={seconds=0,recovered=0,loss=0,drops=0,deaths=0,sent=0}
        rows,serial,started,lastSample,lastEvent,previous,lastMode={},0,os.clock(),0,0,nil,nil
        batches,since=0,os.clock()
        counters,ids=setmetatable({}, {__mode="k"}),0
        hub.motionLast=nil
        hub.motionTrace=function(...)
            local ok,err=pcall(capture,...)
            if not ok then hub.motionLast="Erro de diagnóstico: "..tostring(err) end
        end
    end
    function hub.motionReport()
        if serial==0 then return hub.motionLast end
        local out={"SK Hub "..SK_HUB_VERSION.." movimento D5 | place="..game.PlaceId.." | ! = pico"}
        local totals=hub.damageSummary()
        if totals then table.insert(out,totals) end
        for i=math.max(1,serial-359),serial do table.insert(out,rows[(i-1)%360+1]) end
        return table.concat(out,"\n")
    end
end
