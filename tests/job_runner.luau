-- Real startJob/stopJob code is inserted by run_hub.py; task scheduling is mocked.
local now=0
local os={clock=function()return now end}
local active,destroyed=true,false
local jobs,generations,flags,controls,onJobStop={},{},{},{},{}
local movementJobs={Farm=true,Boat=true}
local kaitunRuntime={}
local requestOwners={}
local stopLedger={Pending={},Names={},Record=function()end}
local fastAttackApi={ReleaseCombat=function()end}
local buttonBusy={}
local options={LightMode=false}
local events,notifications,delays={},{},{}
local function debugLog(...)events[#events+1]={...}end
local function notify(v)notifications[#notifications+1]=v end
local function stopMove()end
local task={}
function task.defer(fn)return coroutine.create(fn)end
function task.wait(delay)delays[#delays+1]=delay;now+=delay;return coroutine.yield()end
function task.cancel(thread)coroutine.close(thread)end
local function resume(thread)
    local ok,err=coroutine.resume(thread)
    assert(ok,err)
end
kaitunRuntime.Health=require("../RobloxUILibrary/JobHealth").new(os.clock)
-- INSERT JOB RUNNER
local count=0
startJob("Test",0.1,function()count+=1 end)
local first=jobs.Test
resume(first)
assert(count==1 and delays[#delays]==0.1)
stopJob("Test","user stop")
assert(jobs.Test==nil and coroutine.status(first)=="dead")
assert(kaitunRuntime.Health.Snapshot()[1].Reason=="user stop")
startJob("Fail",0.1,function()error("sample error")end)
local broken=jobs.Fail
resume(broken);assert(delays[#delays]==1)
resume(broken);assert(delays[#delays]==2)
resume(broken)
assert(jobs.Fail==nil,"failed jobs without widgets must release resources")
assert(#notifications==1,"notify only on first consecutive error")
startJob("Recovery",0.25,function()count+=1;if count==2 then error("temporary")end end)
local recovery=jobs.Recovery
resume(recovery);assert(delays[#delays]==1)
resume(recovery);assert(delays[#delays]==0.25,"success resets retry delay")
stopJob("Recovery")
controls.Farm={Set=function(on)flags.Farm=on;if not on then stopJob("Farm")end end}
flags.Farm=true
startJob("Farm",0.1,function()end)
startJob("Boat",0.1,function()end)
assert(not flags.Farm and jobs.Farm==nil and jobs.Boat,"one movement job at a time")
stopJob("Boat")
options.LightMode=true
startJob("ESP",0.25,function()end)
resume(jobs.ESP);assert(delays[#delays]==3)
stopJob("ESP")
-- A yielding callback that stops itself must not report a result into its old generation.
startJob("SelfStop",0.1,function()stopJob("SelfStop","inside callback")end)
resume(jobs.SelfStop)
assert(jobs.SelfStop==nil)
for _,r in ipairs(kaitunRuntime.Health.Snapshot())do
    if r.Name=="SelfStop"then assert(r.Attempts==0 and r.Status=="stopped")end
end
active=false
startJob("AfterUnload",0.1,function()error("must not run")end)
assert(jobs.AfterUnload==nil)
print("Job runner: stop, retry backoff, recovery, ownership, self-stop and unload passed")
