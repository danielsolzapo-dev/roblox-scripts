local Support = require("../RobloxUILibrary/PCSupport")
local callbacks, buttons, toggles = {}, {}, {}
local stopped, toggled, teleports, queued, requests, clicks = 0, 0, 0, 0, 0, 0
local cleanup, pc, worker
local focused = false
local queueResponse = {}
local capturedCaps = {}
local globals = {
    identifyexecutor=function()return "Potassium","mock"end,
    getfpscap=function()return 60 end,
    setfpscap=function(cap)capturedCaps[#capturedCaps+1]=cap end,
    queueonteleport=function()queued+=1 end,
    request=function()
        requests+=1
        if queueResponse.Wait then coroutine.yield() end
        return {StatusCode=queueResponse.Code or 200,Body=tostring(requests)}
    end,
}
local function getgenv()return globals end
local task={
    defer=function(fn)worker=coroutine.create(fn);return worker end,
    wait=function()coroutine.yield()end,
    cancel=function(thread)coroutine.close(thread)end,
}
local Enum={TeleportState={Started="started"},KeyCode={F8="F8",F9="F9"}}
local Vector2={new=function()return{}end}
local workspace={CurrentCamera={CFrame={}},GetChildren=function()return{}end}
local services={
    TeleportService={TeleportInitFailed="failed",TeleportToPlaceInstance=function(_,_,id)assert(id=="target");teleports+=1 end},
    RunService={Heartbeat="heartbeat"},
    HttpService={UrlEncode=function(_,s)return s end,JSONDecode=function()
        return requests==1 and {data={},nextPageCursor="page2"}or{data={{id="target",playing=2,maxPlayers=12}}}
    end},
    VirtualUser={CaptureController=function()end,Button2Down=function()clicks+=1 end,Button2Up=function()clicks+=1 end},
}
local game={JobId="self",PlaceId=2753915549,GetService=function(_,name)return services[name]end}
local shared={}
local player={Idled="idle",OnTeleport="teleport"}
local ctx={
    Tab=function()return{}end,Label=function(_,text)return{Text=text}end,
    Button=function(_,name,fn)buttons[name]=fn end,
    Toggle=function(_,name,default,fn)
        local value=default
        local control={Set=function(on)value=on;fn(on)end,Get=function()return value end}
        toggles[name]=control;return control
    end,
    Dropdown=function()end,Slider=function()end,
    Bind=function(signal,fn)callbacks[signal]=fn end,Track=function()end,
    Player=player,Shared=shared,Input={InputBegan="input",GetFocusedTextBox=function()return focused end},
    StopAll=function()stopped+=1;pc.Stop()end,ToggleUI=function()toggled+=1 end,
    Notify=function()end,Visible=function()return true end,Functions=function()return{}end,
    Cleanup=function(fn)cleanup=fn end,
}
-- INSERT PC SUITE
pc=initPCSuite(ctx,Support)
assert(requests==0 and stopped==0 and queued==0 and #capturedCaps==0,"passive startup")
callbacks.idle();assert(clicks==0)
toggles["Anti-inatividade"].Set(true);callbacks.idle();assert(clicks==2)
callbacks.input({KeyCode="F8"},true);assert(stopped==0)
focused=true;callbacks.input({KeyCode="F8"},false);assert(stopped==0)
focused=false;callbacks.input({KeyCode="F9"},false);assert(toggled==1)
callbacks.input({KeyCode="F8"},false);assert(stopped==1 and not toggles["Anti-inatividade"].Get())
toggles["Reabrir hub após teleporte"].Set(true)
callbacks.teleport("started");callbacks.teleport("started");assert(queued==1,"one queue per source job")
callbacks.failed(player,nil,"full");assert(shared._XerecaQueuedJob==nil)
assert(pc.ServerHop())
local first=worker
assert(not pc.ServerHop(),"one server request at a time")
assert(coroutine.resume(first));assert(requests==1 and teleports==0)
assert(coroutine.resume(first));assert(requests==2 and teleports==1 and stopped==2)
assert(toggles["Reabrir hub após teleporte"].Get(),"server hop preserves explicit reopen preference")
buttons["Aplicar limite de FPS"]();assert(capturedCaps[1]==120)
cleanup();assert(capturedCaps[2]==60,"restore FPS on unload")
callbacks.input({KeyCode="F8"},false);assert(stopped==2,"no input after unload")
-- Cancellation must invalidate an HTTP response suspended inside the executor.
requests=0;queueResponse={Wait=true};pc=initPCSuite(ctx,Support)
assert(pc.ServerHop());local suspended=worker
assert(coroutine.resume(suspended));assert(requests==1)
pc.Stop();assert(coroutine.status(suspended)=="dead" and teleports==1)
cleanup()
-- HTTP failure is handled without a teleport or an uncaught callback exception.
requests=0;queueResponse={Code=429};pc=initPCSuite(ctx,Support)
assert(pc.ServerHop());assert(coroutine.resume(worker));assert(teleports==1)
cleanup()
print("PCSuite: passive startup, idle toggle, hotkeys, queue guard, pagination, hop and cleanup passed")
