local Support = require("../RobloxUILibrary/PCSupport")
local calls = 0
local runtime = Support.new({
    identifyexecutor = function() return "Potassium", "mock" end,
    setfpscap = function(value) calls += 1; assert(value == 144) end,
    queueonteleport = function() end,
    syn = {request = function() end},
})
assert(runtime.Snapshot().Executor == "Potassium")
assert(runtime.Resolve("Queue") ~= nil)
local _, alias = runtime.Resolve("Request")
assert(alias == "syn.request")
for _, value in ipairs({-1, 0, 29, 361, 60.5, math.huge, "bad", 0/0}) do
    assert(not runtime.SetFPS(value))
end
assert(calls == 0)
assert(runtime.SetFPS(144) and calls == 1)
assert(not Support.new({}).SetFPS(60))
assert(Support.new({identifyexecutor = function() error("unsupported") end}).Snapshot().Executor == "Não identificado")
local rows = {
    {id="self",playing=0,maxPlayers=12}, {id="full",playing=12,maxPlayers=12},
    {id="visited",playing=0,maxPlayers=12}, {id="small",playing=1,maxPlayers=12},
    {id="large",playing=10,maxPlayers=12}, {id="bad",playing=-1,maxPlayers=12},
    {id="nan",playing=0/0,maxPlayers=12}, {id="float",playing=1.5,maxPlayers=12},
    {id="",playing=0,maxPlayers=12}, {id="zero",playing=0,maxPlayers=0},
}
assert(Support.SelectServer(rows,"self",{visited=true},"Asc",0,11)=="small")
assert(Support.SelectServer(rows,"self",{visited=true},"Desc",0,11)=="large")
assert(Support.SelectServer(rows,"self",{visited=true},"Asc",2,9)==nil)
assert(Support.SelectServer({},"self",{},"Asc")==nil)
print("PCSupport: capability aliases, missing APIs, FPS validation and server filtering passed")
