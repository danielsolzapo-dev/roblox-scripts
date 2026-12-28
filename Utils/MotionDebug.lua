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
    function hub.motionDebug(on)
        hub.motionTrace=nil
        if not on then return end
        rows,serial,started,lastSample,lastEvent,previous,lastMode={},0,os.clock(),0,0,nil,nil
        hub.motionLast=nil
        hub.motionTrace=function(...)
            local ok,err=pcall(capture,...)
            if not ok then hub.motionLast="Erro de diagnóstico: "..tostring(err) end
        end
    end
    function hub.motionReport()
        if serial==0 then return hub.motionLast end
        local out={"SK Hub "..SK_HUB_VERSION.." movimento D1 | place="..game.PlaceId.." | ! = pico"}
        for i=math.max(1,serial-359),serial do table.insert(out,rows[(i-1)%360+1]) end
        return table.concat(out,"\n")
    end
end
