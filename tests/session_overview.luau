local Home={}
local Main={Visible=true}
local destroyed=false
local currentTime=0
local os={clock=function()return currentTime end}
local callbacks,labels,buttons={},{},{}
local api={}
local stopLedger={Names={Farm="Level Farm"}}
local LocalPlayer={Name="TestUser"}
local seaTabPages={Farm={},Kaitun={},Progresso={}}
local fluentTabs={}
for _,page in pairs(seaTabPages)do fluentTabs[page]={_XerecaIndex=1}end
local selected,opened,stops=0,0,0
local FluentWindow={SelectTab=function()selected+=1 end}
local function setOpen()opened+=1 end
local function notify()end
local function runDebug()return {Checks={{Passed=true}}}end
local function stopEverything()stops+=1 end
local function addSection()end
local function addLabel(_,value)local label={Text=value};labels[#labels+1]=label;return label end
local function addBtn(_,name,fn)buttons[name]=fn end
local function bind(_,fn)callbacks[#callbacks+1]=fn end
local game={GetService=function()return {Heartbeat={}}end}
local samples=0
local light=false
local importedFeatures={
    GetJobHealth=function()return {}end,
    IsLightMode=function()return light end,
    GetState=function()
        samples+=1
        return {Sea=1,Mode="Level",Farm={Phase="idle"},Progress={Level=100},
            Movement={Phase="idle"},JobHealth={{Name="Farm",Status="running"},{Name="Past",Status="stopped",LastError="failure"}}}
    end,
}
-- INSERT SESSION OVERVIEW
initSessionOverview()
assert(stops==0 and selected==0,"overview must not start or stop features at load")
assert(labels[2].Text:find("Tarefas ativas: 1",1,true))
assert(labels[2].Text:find("falha registrada: 1",1,true))
assert(labels[3].Text=="Level Farm • em execução")
buttons["Abrir Level Farm"]();assert(selected==1 and opened==1)
buttons["Parar tudo nesta sessão"]();assert(stops==1)
local baseline=samples
Main.Visible=false;currentTime=10;callbacks[1]();assert(samples==baseline,"hidden UI does not refresh")
Main.Visible=true;callbacks[1]();assert(samples==baseline+1)
callbacks[1]();assert(samples==baseline+1,"debounce repeated frame")
light=true;currentTime=12;callbacks[1]();assert(samples==baseline+1)
currentTime=14;callbacks[1]();assert(samples==baseline+2,"economic refresh every 4s")
destroyed=true;currentTime=20;callbacks[1]();assert(samples==baseline+2)
print("Session overview: passive load, navigation, stop, counters and refresh passed")
