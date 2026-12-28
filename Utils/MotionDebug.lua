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
    function hub.recordGroup(hits)
        batches+=1
        for i,pair in ipairs(hits) do
            local item=stats(pair[1])
            item.sent+=1
            if i==1 then item.first+=1 end
        end
    end
    function hub.groupReport(members)
        local out={}
        for npc in pairs(members) do
            local item=stats(npc)
            local life=npc:FindFirstChildOfClass("Humanoid")
            local hp=life and life.Health or -1
            table.insert(out,string.format("#%d hp=%.1f delta=%.1f envios=%d principal=%d",
                item.id,hp,hp-(item.hp or hp),item.sent,item.first))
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
        hub.motionTrace=nil
        if not on then return end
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
        local out={"SK Hub "..SK_HUB_VERSION.." movimento D3 | place="..game.PlaceId.." | ! = pico"}
        for i=math.max(1,serial-359),serial do table.insert(out,rows[(i-1)%360+1]) end
        return table.concat(out,"\n")
    end
end
