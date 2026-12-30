local farmRun=0
local hoverStep
hub:on(RunService.Heartbeat,function()
    if hoverStep then hoverStep() end
end)
local storage=game:GetService("ReplicatedStorage")
_G.AutoAcceptQuest=false

local questHiddenCache={at=-1}
local function questHidden()
    local now=os.clock()
    local cached=questHiddenCache
    if now-cached.at<0.2 and (not cached.panel
        or (cached.panel.Parent and cached.panel:IsDescendantOf(playerGui))) then
        return cached.hidden,cached.missing,cached.panel
    end
    local hidden,missing,panel
    local window=playerGui:FindFirstChild("QuestWindow",true)
    if window and window:IsA("GuiObject") and window.Parent and window.Parent.Name=="CoreSafeArea" then
        hidden,panel=not window.Visible,window
    else
        local main=playerGui:FindFirstChild("Main")
        panel=main and main:FindFirstChild("Quest")
        if not main then missing="Main ausente em PlayerGui" panel=nil
        elseif not panel then missing="Quest ausente em Main"
        elseif not panel:IsA("GuiObject") then
            missing="Quest incompatível • "..panel.ClassName panel=nil
        else hidden=panel.Visible==false end
    end
    questHiddenCache={at=now,hidden=hidden,missing=missing,panel=panel}
    return hidden,missing,panel
end
local function directTween(root,target,valid,arrivedElsewhere)
    local distance=(root.Position-target.Position).Magnitude
    if distance<=4 then return valid() end
    if not valid() then return false end

    local path=Instance.new("CFrameValue")
    path.Value=root.CFrame
    local tween=TweenService:Create(path,TweenInfo.new(distance/(extraOptions.TweenSpeed and extraOptions.TweenSpeed:Get() or 300),Enum.EasingStyle.Linear),
        {Value=target})
    local key="SKTravel_"..game:GetService("HttpService"):GenerateGUID(false)
    local parent=root.Parent
    local function apply()
        if hub.dead or hub.questTween~=tween or not parent or root.Parent~=parent then return end
        if arrivedElsewhere and arrivedElsewhere() then return end
        if hub.motionTrace then hub.motionTrace("TWEEN",root,path.Value.Position) end
        root.AssemblyLinearVelocity=Vector3.zero
        root.AssemblyAngularVelocity=Vector3.zero
        root.CFrame=path.Value
    end
    if hub.questTween then hub.questTween:Cancel() end
    hub.questTween=tween
    local ok,arrived=pcall(function()
        if hub.travelClip then hub.travelClip(tween,parent) end
        RunService:BindToRenderStep(key,Enum.RenderPriority.Camera.Value-1,apply)
        tween:Play()
        while tween.PlaybackState==Enum.PlaybackState.Playing do
            RunService.Heartbeat:Wait()
            if hub.dead or hub.questTween~=tween or root.Parent~=parent or not valid() then
                return false
            end
        end
        if tween.PlaybackState~=Enum.PlaybackState.Completed or hub.questTween~=tween then return false end
        apply()
        return valid()
    end)
    if hub.travelClip then hub.travelClip(tween) end
    RunService:UnbindFromRenderStep(key)
    if hub.questTween==tween then hub.questTween=nil end
    if tween.PlaybackState==Enum.PlaybackState.Playing then tween:Cancel() end
    tween:Destroy()
    path:Destroy()
    if not ok then error(arrived,0) end
    return arrived
end
