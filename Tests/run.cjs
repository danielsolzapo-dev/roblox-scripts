const fs=require('fs')
const {code:s,output}=require('../build.cjs')
if(output!==fs.readFileSync('Loader.lua','utf8'))throw Error('Loader desatualizado')
function section(a,b){let i=s.indexOf(a),j=s.indexOf(b,i);if(i<0||j<0)throw Error(a);return s.slice(i,j)}
fs.writeFileSync('test.luau',`
do
local CFrame={new=function(...)return {...}end}
${['QuestManager','Sea1','Sea2','Sea3','Result'].map(n=>fs.readFileSync('Quests/'+n+'.lua','utf8')).join('\n')}
for _,lv in ipairs({59,60,70,74,75,89,90}) do
    local q=CheckQuest(lv,2753915549)
    if lv==59 or lv==90 then assert(q.NaemQuest~="DesertQuest") else
        local bandit=lv<75
        assert(q.NaemQuest=="DesertQuest" and q.LevelQuest==(bandit and 1 or 2))
        assert(q.CFrameQuest[1]==920.7219849 and q.CFrameQuest[3]==4203.284668)
        assert(#q.patrol==4 and q.CFrameMon==q.patrol[1])
        local seen={}
        for _,p in ipairs(q.patrol) do
            assert(#p==12 and not seen[p[1]] and (p[1]<1100)==bandit)
            seen[p[1]]=true
        end
    end
end
for level=9,15 do
    local q=CheckQuest(level,2753915549)
    if level>=10 and level<=14 then
        assert(q.NameMon=="Monkey" and q.LevelQuest==1 and #q.patrol==7 and q.CFrameMon==q.patrol[1])
        local seen={}
        for _,p in ipairs(q.patrol) do
            assert(#p==12 and not seen[p[1]] and p[2]>15 and p[2]<32)
            seen[p[1]]=true
        end
    else assert(q.NameMon~="Monkey") end
end
for _,level in ipairs({190,210}) do
    local mission=CheckQuest(level,2753915549)
    local route=mission.patrol
    assert(mission.NaemQuest=="PrisonerQuest" and #route==5)
    local prison,monkeys=true,false
    local index,nextMove,lastCombatPoint,pointHeight=1,0,nil,nil
    local now,calls,label=0,0,""
    local os={clock=function()return now end}
    local root={CFrame=mission.CFrameQuest}
    local selected=20
    local hub={farmHeight=function(isPrison)assert(isPrison) return selected end,stopFarmMotion=function()end}
    local Vector3={new=function(x,y,z)return {x,y,z}end}
    local mt={}
    mt.__add=function(cf,v)return setmetatable({cf[1]+v[1],cf[2]+v[2],cf[3]+v[3]},mt)end
    for _,cf in ipairs(route) do setmetatable(cf,mt) end
    local function fighting()return true end
    local function status(msg)label=msg end
    local function tweenToQuest(_,goal)
        calls+=1
        local base=route[(calls-1)%5+1]
        assert(goal[1]==base[1] and goal[3]==base[3] and math.abs(goal[2]-base[2]-selected)<0.001)
        return true
    end
    for i=1,12 do
        local pending=i>1 and {reason="Obstáculo"} or nil
        ${section('if monkeys and route then pending=nil end','                if lastCombatPoint then\n                    local function holdPosition')}
        assert(calls==math.ceil(i/2) and label:find("ponto",1,true))
        selected=i%2==1 and 30 or 4
        ${section('local function holdPosition()', 'hoverStep=holdPosition')}
        holdPosition()
        assert(math.abs(root.CFrame[2]-route[(calls-1)%5+1][2]-selected)<0.001)
        now+=1
    end
    assert(calls==6)
end
print("PASS Prisoner patrol, configured height and live changes, cooldown and wraparound")
print("PASS DesertQuest and JungleQuest")
end
local extraOptions,hub,demo={},{},{}
${section('local function activity()', 'task.spawn(')}
assert(activity()=="Parado")
demo.AutoFarmLevel=true
assert(activity()=="Farmando level")
local mt={}
local function vec(x,y,z)return setmetatable({X=x,Y=y,Z=z,Magnitude=math.sqrt(x*x+y*y+z*z)},mt)end
mt.__sub=function(a,b)return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z)end
mt.__add=function(a,b)return vec(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end
mt.__mul=function(a,n)return vec(a.X*n,a.Y*n,a.Z*n)end
local vector={create=vec,zero=vec(0,0,0)}
local Vector3={new=vector.create,zero=vector.zero}
local CFrame={new=function(p)return {Position=p}end,lookAt=function(p)return {Position=p}end}
local workspace,Enum={}, {Material={Water="Water"}}
do
local tick
local RunService={Heartbeat={}}
function hub:on(_,fn) tick=fn end
local roof={Parent=true,Transparency=0,LocalTransparencyModifier=0.2,IsA=function()return true end,IsDescendantOf=function()return true end}
local Players={LocalPlayer={Character={FindFirstChild=function()return {Position=vector.zero}end}}}
Enum.CameraType={Custom=1}
workspace.CurrentCamera={CameraType=1,GetPartsObscuringTarget=function(_,points)
    if #points>=7 and points[2].Y==2 then return {roof} end
    return {}
end}
workspace.FindFirstChild=function()return {}end
${fs.readFileSync('Movement/Village.lua','utf8')}
demo.quest={NaemQuest="BuggyQuest1",NameMon="Brute"}
tick(0.15)
assert(roof.LocalTransparencyModifier==0.97)
demo.quest={NaemQuest="PrisonerQuest",NameMon="Prisoner"}
tick(0.15)
assert(roof.LocalTransparencyModifier==0.97)
demo.quest={NaemQuest="SnowQuest"}
tick(0.15)
assert(roof.LocalTransparencyModifier==0.97)
demo.quest.boss=true
tick(0.15)
assert(roof.LocalTransparencyModifier==0.2 and not hub.villageFarm(demo.quest))
assert(hub.villageBoss("Bobby [Lv. 55] [Boss]") and hub.villageBoss("Chef") and not hub.villageBoss("Brute"))
assert(not hub.outsideBoss(vec(12,0,0),vector.zero) and hub.outsideBoss(vec(0,54,0),vector.zero))
local life={Health=1300}
local chef={Name="Chef [Lv. 55]",FindFirstChildOfClass=function()return life end,FindFirstChild=function()return {Position=vector.zero} end}
local folder={GetChildren=function()return {chef}end}
assert(hub.villageDanger(folder)==vector.zero)
life.Health=0
assert(hub.villageDanger(folder)==nil)
local a,b=hub.villageRoute(vector.zero,vec(90,0,0),function(x,y)return x.X~=y.X and x.Y<40 end)
assert(a.Y==48 and b.Y==48)
assert(not hub.villageRoute(vector.zero,vec(90,0,0),function()return false end))
demo.quest=nil
workspace.CurrentCamera=nil
print("PASS camera restore, boss exclusion, route")
end
local wall,water=false,false
local OverlapParams={new=function()return {}end}
Enum.RaycastFilterType={Exclude=1}
local solid=false
function workspace:GetPartBoundsInBox(cf)return (solid==true or (solid=="roof" and cf.Position.X==0 and cf.Position.Y>4)) and {true} or {} end
local game,SK_HUB_VERSION={PlaceId=1},"test"
${fs.readFileSync('Utils/MotionDebug.lua','utf8')}
local sample={Position=vector.zero,AssemblyLinearVelocity=vec(70,0,0),AssemblyAngularVelocity=vector.zero}
hub.motionDebug(true)
for i=1,370 do hub.motionTrace("MODE"..i,sample,vector.zero) end
local report=hub.motionReport()
assert(#string.split(report,"\\n")==361 and string.find(report,"MODE370!") and not string.find(report,"MODE10!"))
hub.motionDebug(false)
assert(not hub.motionTrace and hub.motionReport()==report)
hub.motionDebug(true)
assert(not hub.motionReport())
hub.motionDebug(false)
function workspace:Raycast(p,d)
 if d.Y<0 then return {Normal=vec(0,1,0),Material=water and "Water" or "Grass",Instance={Name="Ground"}} end
 if wall and d.X>0 and p.X+d.X>=2 then return {Normal=vec(-1,0,0),Distance=(2-p.X)*d.Magnitude/d.X} end
end
local npcHeight,bringEnabled,bringLimit=1,true,6
local function skipActive()return false end
${section('function hub.stopFarmMotion','onFarmLevel=function')}
for _,name in ipairs({"Snow Bandit","Snow Bandits","Snow Bandit [Lv. 90]","Bandido da Neve [Nv. 90]","Bandidos da Neve"}) do assert(hub.isSnowBandit(name)) end
assert(not hub.isSnowBandit("Snowman") and not hub.isSnowBandit("Desert Bandit"))
assert(hub.needsFarmTravel(5.2,false))
for _,d in ipairs({5.2,2.9,7.6,10.5}) do assert(not hub.needsFarmTravel(d,true)) end
assert(hub.needsFarmTravel(13,true))
do
local skippedNPCs={}
local time=10
local os={clock=function()return time end}
${section('local function stalled','local npcHeight =')}
local target,life,watch={},{Health=500},{}
assert(not stalled(target,life,watch,true,true))
time=14 life.Health=450
assert(not stalled(target,life,watch,true,true))
time=19
assert(stalled(target,life,watch,true,true) and skippedNPCs[target].untilTime==22)
assert(stalled(target,life,watch,true,false) and skippedNPCs[target].untilTime==34)
local body={}
assert(hub.canAdjustMob(body,vector.zero,0))
assert(hub.canAdjustMob(body,vector.zero,0.4))
assert(not hub.canAdjustMob(body,vector.zero,0.75,false))
assert(hub.canAdjustMob(body,vector.zero,0.75,true))
print("PASS cooldown, crowding, HP progress")
end
local dummy={}
assert(hub.canAdjustMob(dummy,vector.zero,0))
assert(not hub.canAdjustMob(dummy,vector.zero,0.22))
assert(hub.canAdjustMob(dummy,vector.zero,0.44))
assert(not hub.canAdjustMob(dummy,vector.zero,0.9))
assert(hub.canAdjustMob(dummy,vec(8,0,0),0.91))
local root,part,enemy,enemies,life,skippedNPCs={},{},{},{},{Health=50},{}
enemy.Name="NPC" part.Parent=enemy enemy.Parent=enemies life.Parent=enemy
part.Position=vector.zero
local function fighting()return true end
local function inArea()return true end
local village=false
do
local village=false
local monkeys=false
local snowBandits=true
local mission={NameMon="Snow Bandits",Ms="Snow Bandit [Lv. 90]"}
local npc={Name="Bandido da Neve [Nv. 90]",FindFirstChild=function()return {Position=vector.zero}end,FindFirstChildOfClass=function()return {Health=900}end}
local enemies={GetChildren=function()return {npc}end}
local root={Position=vector.zero}
local skippedNPCs={}
local function skipActive(n)return skippedNPCs[n]~=nil end
local function selectSnow()
${section('local enemy,part,life\n            local nearest','            if not enemy then')}
return enemy,pending
end
assert(selectSnow()==npc)
skippedNPCs[npc]={untilTime=20,reason="Sem dano"}
local missing,paused=selectSnow()
assert(not missing and paused.reason=="Sem dano")
skippedNPCs[npc]=nil
assert(selectSnow()==npc)
monkeys=true snowBandits=false
mission={NameMon="Monkey",Ms="Monkey [Lv. 14]"}
npc.Name="Macaco [Nv. 14]"
assert(selectSnow()==npc)
npc.Name="Gorilla"
assert(selectSnow()==nil)
monkeys=false
mission={NaemQuest="DesertQuest",NameMon="Desert Bandit"}
npc.Name=mission.NameMon
npc.FindFirstChildOfClass=function()return {Health=900,MaxHealth=900}end
local hurt={Name=npc.Name,FindFirstChild=function()return {Position=vec(12,0,0)}end,FindFirstChildOfClass=function()return {Health=90,MaxHealth=900}end}
enemies.GetChildren=function()return {npc,hurt}end
assert(selectSnow()==hurt)
hurt.FindFirstChild=function()return {Position=vec(70,0,0)}end
assert(selectSnow()==npc)
print("PASS SnowQuest selection and pause, Desert focus")
end
local hoverStep,lastCombatPoint,pointHeight
local obstacles={}
local formation={slots={}}
wall=true
assert(hub.combatCenter(vector.zero,obstacles,inArea).X==-8)
water=true
assert(hub.combatCenter(vector.zero,obstacles,inArea).X==0)
water=false wall=false
solid="roof"
assert(hub.openFarmPoint(vector.zero,obstacles,inArea).X==5)
solid=true
assert(hub.openFarmPoint(vector.zero,obstacles,inArea)==nil)
solid=false
do
    local old=workspace.GetPartBoundsInBox
    npcHeight=20
    workspace.GetPartBoundsInBox=function(_,cf)return cf.Position.Y>=12 and {true} or {}end
    local point,height=hub.prisonPoint(vector.zero,obstacles,inArea)
    assert(not point and not height)
    workspace.GetPartBoundsInBox=old
    for _,h in ipairs({1,4,7,15,20,30}) do
        npcHeight=h
        point,height=hub.prisonPoint(vector.zero,obstacles,inArea)
        assert(point==vector.zero and height==h)
    end
    water=true
    assert(not hub.prisonPoint(vector.zero,obstacles,inArea))
    water=false
    workspace.GetPartBoundsInBox=old
    npcHeight=1
    print("PASS prison low ceiling, water rejection and saved height")
end
local function status()end
${section('local center','local watch={}')}
follow()
assert(root.CFrame.Position.Y==7 and root.AssemblyAngularVelocity==vector.zero)
part.Position=vec(4,0,0)
follow()
assert(root.CFrame.Position.X==0)
npcHeight=20
root.Position=vector.create(100,0,0)
follow()
assert(root.CFrame.Position.Y==20 and root.AssemblyLinearVelocity==vector.zero)
part.Position=vec(15,0,0)
follow()
assert(root.CFrame.Position.X==0)
bringEnabled=false
assert(not validTarget())
bringEnabled=true
part.Position=root.Position
follow()
assert(skippedNPCs[enemy] and root.CFrame.Position.X==0)
part.Position=vector.zero
do
part.Position=vec(8,0,0)
${section('local center','local watch={}')}
follow()
assert(root.CFrame.Position.X==0)
part.Position=vec(16,0,0)
follow()
assert(root.CFrame.Position.X==0)
part.Position=vec(23,0,0)
assert(not validTarget())
part.Position=vector.zero
assert(not validTarget())
end
local list={}
function enemies:GetChildren()return list end
for i=1,5 do
 local body={Position=vector.create(i+10,0,0),IsA=function()return true end}
 list[i]={Name="NPC",body=body,FindFirstChild=function()return body end,FindFirstChildOfClass=function()return life end}
end
bringSameType(enemies,enemy,part,inArea,obstacles,formation.slots)
for i,n in list do
 local p=n.body.CFrame.Position
 assert(p.Magnitude>6.9)
 for j=1,i-1 do assert((p-list[j].body.CFrame.Position).Magnitude>7) end
 n.body.Position=p
end\nfor _,n in list do n.body.CFrame=nil
end
list[1],list[5]=list[5],list[1]
bringSameType(enemies,enemy,part,inArea,obstacles,formation.slots)
for _,n in list do assert(n.body.CFrame==nil) end
do
    local a,b=list[1].body,list[2].body
    local x,y=formation.slots[a],formation.slots[b]
    a.Position,b.Position=b.Position,a.Position
    bringSameType(enemies,enemy,part,inArea,obstacles,formation.slots)
    assert(formation.slots[a]==y and formation.slots[b]==x and not a.CFrame and not b.CFrame)
    print("PASS swapped slots without extra movement")
end
-- Retirada, reposição e limite sem redistribuir sobreviventes.
local removed=table.remove(list,3)
bringSameType(enemies,enemy,part,inArea,obstacles,formation.slots)
assert(not formation.slots[removed.body])
for _,n in list do assert(n.body.CFrame==nil) end
table.insert(list,removed)
bringLimit=3
bringSameType(enemies,enemy,part,inArea,obstacles,formation.slots)
local total=0
for _ in pairs(formation.slots) do total+=1 end
assert(total==2)
water=true
bringSameType(enemies,enemy,part,inArea,obstacles,formation.slots)
assert(next(formation.slots)==nil)
water=false wall=true bringLimit=6
bringSameType(enemies,enemy,part,inArea,obstacles,formation.slots)
for _,index in pairs(formation.slots) do assert(index>=3 and index<=5) end
wall=false
solid=true
assert(not hub.clearFarmBody(vector.zero,obstacles))
local _,free,moved=bringSameType(enemies,enemy,part,inArea,obstacles,formation.slots)
assert(free==0 and moved==0)
solid=false
do
    local body={Position=vec(20,0,0),IsA=function()return true end}
    local single={GetChildren=function()return {{Name="NPC",FindFirstChild=function()return body end,FindFirstChildOfClass=function()return life end}}end}
    local anchor={Position=vector.zero,primary=vec(8,0,0)}
    local _,_,moves=bringSameType(single,enemy,anchor,inArea,obstacles,{})
    assert(moves==0 and body.CFrame==nil)
    anchor.primary=vector.zero
    local _,_,retry=bringSameType(single,enemy,anchor,inArea,obstacles,{})
    assert(retry==1)
    print("PASS occupied slot and recovery")
end
local FastAttack,Settings,seen={Distance=100},{},{}
do
local Player={DistanceFromCharacter=function(_,p)return p end}
local folder={GetChildren=function()error("unexpected global scan")end}
local group,rows={},{}
local function member(distance,hp,parent)
    local npc={Parent=parent,Humanoid={Health=hp},Head={Position=distance},FindFirstChild=function(self,k)return self[k] end}
    group[npc]=true
    return npc
end
local focus=member(10,100,folder)
member(60,100,folder)
member(61,100,folder)
member(12,0,folder)
member(12,100,nil)
${section('local function IsAlive(character)','local swingGroup = 0')}
collectGroup(rows,group,folder,focus)
assert(#rows==2 and rows[1][1]==focus)
local hoverStep=function()end
local workspace={FindFirstChild=function(_,name)assert(name=="Enemies") return folder end}
local hub={farmFollow=hoverStep,farmEnemy=focus,farmGroup=group}
local weapon={FindFirstChild=function()return nil end}
Player.Character={}
local FastAttack={Distance=100}
local calls=0
local RegisterHit={FireServer=function(_,head,hits)assert(#hits==2) calls+=1 end}
${section('local swingGroup = 0','function FastAttack:BladeHits()')}
FastAttack:AttackNearest(weapon)
assert(calls==1)
print("PASS direct group selection")
end
local RegisterHit={FireServer=function(_,head,hits)assert(head==1 and hits[1][1]==enemy and #hits<=2) if hits[2] then assert(hits[2][1]~=enemy) seen[hits[2][2]]=true end end}
${section('local swingGroup = 0','function FastAttack:AttackNearest')}
hoverStep=follow hub.farmFollow=follow hub.farmEnemy=enemy
local targets={{enemy,1}}
for i=2,6 do targets[i]={{},i} end
for i=1,5 do FastAttack:Attack(targets) targets[2],targets[5]=targets[5],targets[2] end
for i=2,6 do assert(seen[i]) end
FastAttack:Attack({{enemy,1}})
FastAttack:Attack({targets[1],targets[2]})
assert(hub.farmAttempts==7)
for n=1,6 do
    hub.farmGroup={}
    for i=1,n do hub.farmGroup[targets[i][1]]=true end
    local calls=0
    RegisterHit.FireServer=function(_,head,hits)
        calls+=1
        assert(head==hits[1][2] and #hits==n)
        local unique={}
        for _,pair in hits do
            assert(hub.farmGroup[pair[1]] and not unique[pair[1]])
            unique[pair[1]]=true
        end
    end
    table.insert(targets,targets[1])
    FastAttack:Attack(targets)
    table.remove(targets)
    assert(calls==1)
end
local clock=1000000000
for n=2,6 do
    local rows,seenFirst={},{}
    for i=1,n do rows[i]=targets[i] end
    for i=1,n do
        FastAttack:rotateGroup(rows,clock)
        local first=rows[1][1]
        assert(not seenFirst[first])
        seenFirst[first]=true
        FastAttack:rotateGroup(rows,clock+0.1)
        assert(rows[1][1]==first)
        clock+=0.125
    end
end
hub.motionDebug(true)
local a={FindFirstChildOfClass=function()return life end}
local b={FindFirstChildOfClass=function()return {Health=1450} end}
local group={[a]=true,[b]=true}
hub.groupReport(group)
life.Health-=10
hub.recordGroup({{a},{b}})
local report2=hub.groupReport(group)
assert(report2:find("delta=-10.0 envios=1 principal=1",1,true))
assert(report2:find("delta=0.0 envios=1 principal=0",1,true))
local cb,detached
life.Health=100
life.HealthChanged={Connect=function(_,fn)
    cb=fn
    return {Disconnect=function()detached=true end}
end}
hub.motionDebug(true)
hub.groupReport({[a]=true})
hub.recordGroup({{a}})
cb(70)
hub.groupReport({})
assert(not detached)
cb(80)
hub.groupReport({[a]=true})
cb(0)
hub.endObservation()
assert(detached)
cb(0)
local totals=hub.damageSummary()
assert(totals:find("envios=1 ",1,true) and totals:find("quedasHP=2",1,true))
assert(totals:find("HP perdido=110.0",1,true) and totals:find("mortes=1",1,true))
assert(totals:find("HP recuperado=10.0",1,true) and totals:find("perda líquida=100.0",1,true))
print("PASS rotation, D5 and group sizes 1-6")
print("PASS activity, motion, jump, formation, attack")
do
local hub,flags,char={},{},{}
local me={Character=char}
local a={CanCollide=true,IsA=function()return true end}
local b={CanCollide=false,IsA=a.IsA}
function char:GetDescendants()return {a,b}end
${section('local function memory()', 'local world=tab:CreateSection')}
local collision,solid=memory()
${section('local huntClip=false','toggle(body,"clip"')}
hub.travelClip(1,char)
hub.travelClip(2,char)
hub.travelClip(1)
assert(not a.CanCollide)
hub.travelClip(2)
assert(a.CanCollide and not b.CanCollide)
hub.setHuntNoclip(true)
hub.travelClip(3,char)
hub.travelClip(3)
assert(not a.CanCollide)
hub.setHuntNoclip(false)
assert(a.CanCollide)
local root={Parent=char,Position=vector.zero}
local goal={Position=vec(45,0,0)}
local Instance={new=function()return {Destroy=function()end}end}
local TweenInfo={new=function()end}
local Enum={EasingStyle={},RenderPriority={Camera={Value=5}},PlaybackState={Playing=1,Completed=2}}
local game={GetService=function()return {GenerateGUID=function()return "id"end}end}
local TweenService,mode={}
function TweenService:Create(path)
    return {Play=function(t)
        assert(not a.CanCollide)
        if mode=="error" then error("mock") end
        path.Value=goal
        t.PlaybackState=1
    end,Cancel=function(t)t.PlaybackState=3 end,Destroy=function()end}
end
local RunService={Heartbeat={}}
function RunService:BindToRenderStep(key,priority,fn)self.render=fn end
function RunService:UnbindFromRenderStep()self.render=nil end
function RunService.Heartbeat:Wait()
    RunService.render()
    hub.questTween.PlaybackState=mode=="cancel" and 3 or 2
end
${section('local function directTween','local tweenToQuest')}
for _,test in ipairs({"success","cancel","error"}) do
    mode=test
    local ok,result=pcall(directTween,root,goal,function()return true end)
    assert(ok==(mode~="error") and (not ok or result==(mode=="success")))
    assert(a.CanCollide and not b.CanCollide and not hub.questTween and not RunService.render)
end
print("PASS tween noclip, replacement, success, cancellation and error")
end
do
local hub,time,cancelled={},0,0
local os={clock=function()return time end}
local task={spawn=function(fn)local thread=coroutine.create(fn) assert(coroutine.resume(thread)) return thread end,
wait=function(dt)time+=dt end,cancel=function(t)coroutine.close(t) cancelled+=1 end}
${section('function hub.invokeTimeout','local ids={2753915549').trim().replace(/do$/,'')}
for i=1,100 do
    local ok,msg=hub.invokeTimeout({InvokeServer=function()coroutine.yield()end},0.1)
    assert(not ok and msg=="timeout")
end
assert(cancelled==100)
local ok,a,b,c=hub.invokeTimeout({InvokeServer=function()return 1,nil,3 end},1)
assert(ok and a==1 and b==nil and c==3)
print("PASS 100 local timeouts and successful response")
end
do
local time,mode=0,"timeout"
local os={clock=function()return time end}
local task={wait=function(dt)time+=dt end,spawn=function(fn)if mode=="ok" then fn() end end}
local lastSubmit={}
local function buy()return "ok" end
${section('local function submit(item,style,token,valid)','local function journey(token,id,item,style)')}
local function valid()return true end
local token={}
local result=submit({"A"},true,token,valid)
assert(token.closed and result:find("Sem confirmação",1,true))
mode="ok"
token={}
assert(submit({"B"},true,token,valid)=="ok" and not token.closed)
print("PASS shop timeout and successful follow-up")
end
`)



