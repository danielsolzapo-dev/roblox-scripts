do
    local section=hub.farmChestsSection or farm:CreateSection("Baús")
    local kindLabels={silver="prata",gold="ouro",diamond="diamante",
        fragment="fragmento",mirage="miragem",cursed="amaldiçoado",unknown="baú"}
    local filterKinds={Todos=nil,Prata="silver",Ouro="gold",
        Diamante="diamond",Fragmento="fragment"}

    local routePoints={
        [2753915549]={

            {island="Fountain City (Freezeburg)",kind="gold",cf=CFrame.new(5347.5927734375,79.7255630493164,4386.453125,-0.1024627685546875,0,-0.9947368502616882,0,1,0,0.9947368502616882,0,-0.1024627685546875)},
            {island="Fountain City (Freezeburg)",kind="gold",cf=CFrame.new(5799.904296875,74.06066131591797,4888.84423828125,-0.3151329755783081,0.00022366642951965332,0.9490478038787842,-0.004423589911311865,0.9999887347221375,-0.0017045317217707634,-0.9490375518798828,-0.004735351074486971,-0.3151284456253052)},
            {island="Fountain City (Freezeburg)",kind="gold",cf=CFrame.new(6112.1826171875,5.458276271820068,5114.02734375,-0.8391296863555908,0,0.5439314842224121,0,1,0,-0.5439314842224121,0,-0.8391296863555908)},

            {island="Prison",kind="gold",cf=CFrame.new(5329.23193359375,182.93756103515625,839.0126342773438,-0.9961918592453003,0,0.08718843013048172,0,1,0,-0.08718843013048172,0,-0.9961918592453003)},
            {island="Prison",kind="gold",cf=CFrame.new(5408.291015625,272.1651916503906,719.70947265625,0.1951228380203247,0,-0.9807788133621216,0,1,0,0.9807788133621216,0,0.1951228380203247)},
            {island="Prison",kind="gold",cf=CFrame.new(5058.60400390625,131.78018188476562,736.381103515625,0,0,1,0,1,0,-1,0,0)},

            {island="Pirate Starter",kind="silver",cf=CFrame.new(1193.789794921875,12.340662002563477,1285.8099365234375,-0.399263858795166,0,0.9168360233306885,0,1,0,-0.9168360233306885,0,-0.399263858795166)},
            {island="Pirate Starter",kind="silver",cf=CFrame.new(971.4595336914062,12.340677261352539,1372.0516357421875,0.6159374713897705,0,-0.7877950072288513,0,1,0,0.7877950072288513,0,0.6159374713897705)},

            {island="Frozen Village",kind="gold",cf=CFrame.new(1250.2247314453125,43.15254592895508,-1238.841796875,0.9761707186698914,0,0.2170039415359497,0,1,0,-0.2170039415359497,0,0.9761707186698914)},

            {island="Middle Town",kind="silver",cf=CFrame.new(-329.5613098144531,-1.8855650424957275,1646.08544921875,0.2588643431663513,0,-0.965913712978363,0,1,0,0.965913712978363,0,0.2588643431663513)},
            {island="Middle Town",kind="silver",cf=CFrame.new(-624.4141845703125,6.817891597747803,1402.474609375,-0.37005865573883057,0,-0.9290084838867188,0,1,0,0.9290084838867188,0,-0.37005865573883057)},
            {island="Middle Town",kind="silver",cf=CFrame.new(-1303.2935791015625,-1.8857176303863525,1608.2939453125,-0.2588644027709961,0,0.965913712978363,0,1,0,-0.965913712978363,0,-0.2588644027709961)},
            {island="Middle Town",kind="gold",cf=CFrame.new(-871.0201416015625,82.57191467285156,1632.0157470703125,0.20396947860717773,0.00098838668782264,-0.9789767265319824,0.00031863441108725965,0.9999993443489075,0.0010759987635537982,0.9789772033691406,-0.000531406607478857,0.2039690613746643)},

            {island="Jungle",kind="silver",cf=CFrame.new(-1747.3359375,28.252073287963867,345.3132629394531,-0.462687611579895,0,0.8865213990211487,0,1,0,-0.8865213990211487,0,-0.462687611579895)},
            {island="Jungle",kind="diamond",cf=CFrame.new(-1714.0299072265625,18.29701042175293,175.38534545898438,-0.03484940528869629,0,-0.999392569065094,0,1,0,0.999392569065094,0,-0.03484940528869629)},
        },
        [4442272183]={

            {island="Kingdom of Rose",kind="silver",cf=CFrame.new(-850.720703125,70.8125991821289,1032.1109619140625,1,0,0,0,1,0,0,0,1)},
            {island="Kingdom of Rose",kind="silver",cf=CFrame.new(-813.5057373046875,70.8125991821289,1283.2742919921875,0,0,1,0,1,0,-1,0,0)},
            {island="Kingdom of Rose",kind="gold",cf=CFrame.new(-607.0263671875,70.8125991821289,1254.073486328125,1,0,0,0,1,8.632201206637546e-05,0,-8.632201206637546e-05,1)},
            {island="Kingdom of Rose",kind="gold",cf=CFrame.new(-615.1392822265625,70.8106460571289,1233.3404541015625,-0.9961918592453003,3.7667282413167413e-06,0.08718843013048172,-3.7667282413167413e-06,1,-8.623979374533519e-05,-0.08718843013048172,-8.623979374533519e-05,-0.9961918592453003)},
            {island="Kingdom of Rose",kind="gold",cf=CFrame.new(-626.3663330078125,70.8116226196289,1246.54443359375,-1.1920928955078125e-07,0,-1.0000001192092896,0,1,0,1.0000001192092896,0,-1.1920928955078125e-07)},
            {island="Kingdom of Rose",kind="gold",cf=CFrame.new(-168.1741943359375,120.7647476196289,1454.306884765625,-1.1920928955078125e-07,0,-1.0000001192092896,0,1,0,1.0000001192092896,0,-1.1920928955078125e-07)},
            {island="Kingdom of Rose",kind="silver",cf=CFrame.new(-884.484619140625,6.012795925140381,1843.1259765625,1,0,0,0,1,0,0,0,1)},
            {island="Kingdom of Rose",kind="silver",cf=CFrame.new(-40.812744140625,45.812599182128906,2125.583251953125,-0.9939433336257935,0,-0.1098937913775444,0,1,0,0.1098937913775444,0,-0.9939433336257935)},
            {island="Kingdom of Rose",kind="diamond",cf=CFrame.new(-1939.382080078125,239.48057556152344,1750.6524658203125,0.30906087160110474,0,0.9510422348976135,0,1,0,-0.9510422348976135,0,0.30906087160110474)},
            {island="Kingdom of Rose",kind="silver",cf=CFrame.new(-1014.435302734375,70.8125991821289,850.7462768554688,0,0,1,0,1,0,-1,0,0)},
            {island="Kingdom of Rose",kind="gold",cf=CFrame.new(-387.3927001953125,132.87315368652344,368.85650634765625,-1,0,0,0,1,0,0,0,-1)},
            {island="Kingdom of Rose",kind="silver",cf=CFrame.new(-134.7222900390625,70.8125991821289,355.7315368652344,-0.7313846349716187,0,-0.681965172290802,0,1,0,0.681965172290802,0,-0.7313846349716187)},
            {island="Kingdom of Rose",kind="gold",cf=CFrame.new(-413.65069580078125,13.964944839477539,258.1788330078125,-0.017380952835083008,6.156705057946965e-05,-0.9998490214347839,6.156705057946965e-05,1,6.050609954399988e-05,0.9998490214347839,-6.050609954399988e-05,-0.017380952835083008)},
            {island="Kingdom of Rose",kind="silver",cf=CFrame.new(853.4723510742188,70.8125991821289,1459.309814453125,0,0,1,0,1,0,-1,0,0)},
            {island="Kingdom of Rose",kind="gold",cf=CFrame.new(840.367431640625,119.4346694946289,1240.2703857421875,-1.1920928955078125e-07,0,-1.0000001192092896,0,1,0,1.0000001192092896,0,-1.1920928955078125e-07)},
            {island="Kingdom of Rose",kind="silver",cf=CFrame.new(881.522216796875,70.8125991821289,1197.310546875,0,0,-1,0,1,0,1,0,0)},
            {island="Kingdom of Rose",kind="silver",cf=CFrame.new(-1794.01171875,147.31260681152344,361.6994934082031,-0.05987071990966797,-5.918346141697839e-05,0.9982061982154846,5.918346141697839e-05,1,6.283954280661419e-05,-0.9982061982154846,6.283954280661419e-05,-0.05987071990966797)},
            {island="Kingdom of Rose",kind="silver",cf=CFrame.new(-353.50390625,70.9229507446289,371.27154541015625,1,0,0,0,1,0,0,0,1)},
            {island="Kingdom of Rose",kind="silver",cf=CFrame.new(-411.2218017578125,70.9229507446289,371.271484375,1,0,0,0,1,0,0,0,1)},
            {island="Kingdom of Rose",kind="silver",cf=CFrame.new(-466.776611328125,70.8125991821289,1406.135009765625,0,0,1,0,1,0,-1,0,0)},

            {island="Graveyard",kind="gold",cf=CFrame.new(-5220.9609375,476.6109924316406,-923.6680297851562,-0.9205106496810913,0,0.3907175064086914,0,1,0,-0.3907175064086914,0,-0.9205106496810913)},
            {island="Graveyard",kind="gold",cf=CFrame.new(-5342.53564453125,361.1451416015625,-401.10455322265625,-0.7193479537963867,-0.010467199608683586,0.6945709586143494,0.0021437392570078373,0.9998482465744019,0.017287947237491608,-0.6946465373039246,0.013925029896199703,-0.7192164659500122)},
            {island="Graveyard",kind="gold",cf=CFrame.new(-5650.4560546875,264.27154541015625,-758.480712890625,-0.6151840686798096,0.03277385234832764,0.7877020239830017,0.029595715925097466,0.9993913173675537,-0.01846775785088539,-0.7878277897834778,0.011951534077525139,-0.6157796382904053)},

            {island="Hot and Cold",kind="gold",cf=CFrame.new(-6509.916015625,303.14129638671875,-4625.787109375,0.9998725056648254,0,-0.015969064086675644,0,1,0,0.015969064086675644,0,0.9998725056648254)},
            {island="Hot and Cold",kind="gold",cf=CFrame.new(-6366.19970703125,303.22845458984375,-4841.3603515625,-0.9999988079071045,0,0.001726440037600696,0,1,0,-0.001726440037600696,0,-0.9999988079071045)},
            {island="Hot and Cold",kind="silver",cf=CFrame.new(-6588.06005859375,308.1105041503906,-4792.91064453125,-0.5756690502166748,0,-0.8176828026771545,0,1,0,0.8176828026771545,0,-0.5756690502166748)},
            {island="Hot and Cold",kind="gold",cf=CFrame.new(-5203.3359375,172.8458251953125,-5459.65869140625,-0.9743667840957642,0,-0.22496700286865234,0,1,0,0.22496700286865234,0,-0.9743667840957642)},
            {island="Hot and Cold",kind="gold",cf=CFrame.new(-5408.53173828125,217.2200927734375,-5756.14453125,-0.8191560506820679,0,-0.5735712647438049,0,1,0,0.5735712647438049,0,-0.8191560506820679)},
            {island="Hot and Cold",kind="gold",cf=CFrame.new(-6729.763671875,33.60082244873047,-5911.63720703125,0.47531944513320923,0,0.8798132538795471,0,1,0,-0.8798132538795471,0,0.47531944513320923)},
            {island="Hot and Cold",kind="gold",cf=CFrame.new(-4865.556640625,503.2345275878906,-5565.57763671875,-0.9062966108322144,8.427559077972546e-05,0.4226420819759369,8.427559077972546e-05,1,-1.8684611859498546e-05,-0.4226420819759369,1.8684611859498546e-05,-0.9062966108322144)},
            {island="Hot and Cold",kind="gold",cf=CFrame.new(-5238.79931640625,111.73799133300781,-6258.2392578125,0.9995565414428711,0,0.02977779135107994,0,1,0,-0.02977779135107994,0,0.9995565414428711)},

            {island="Forgotten Island",kind="silver",cf=CFrame.new(-2923.9580078125,4.101998805999756,-9755.9814453125,-0.8660074472427368,0,0.5000314116477966,0,1,0,-0.5000314116477966,0,-0.8660074472427368)},
            {island="Forgotten Island",kind="gold",cf=CFrame.new(-3263.39697265625,236.69900512695312,-10363.4521484375,1,0,0,0,1,0,0,0,1)},
            {island="Forgotten Island",kind="silver",cf=CFrame.new(-2911.89599609375,113.6989974975586,-10004.3779296875,-1,0,0,0,1,0,0,0,-1)},
            {island="Forgotten Island",kind="gold",cf=CFrame.new(-3510.263916015625,237.260009765625,-10571.521484375,0,0,1,0,1,0,-1,0,0)},
            {island="Forgotten Island",kind="gold",cf=CFrame.new(-2732.0810546875,236.69900512695312,-10255.28125,1,0,0,0,1,0,0,0,1)},
            {island="Forgotten Island",kind="gold",cf=CFrame.new(-3178.4970703125,236.69900512695312,-10753.7529296875,-0.9743667840957642,0,0.22496700286865234,0,1,0,-0.22496700286865234,0,-0.9743667840957642)},
            {island="Forgotten Island",kind="silver",cf=CFrame.new(-3831.823974609375,103.71599578857422,-11399.8046875,0.45397257804870605,0,-0.8910156488418579,0,1,0,0.8910156488418579,0,0.45397257804870605)},
            {island="Forgotten Island",kind="diamond",cf=CFrame.new(-3497.177001953125,121.1469955444336,-11540.9130859375,-0.37460410594940186,0,0.9271848797798157,0,1,0,-0.9271848797798157,0,-0.37460410594940186)},
            {island="Forgotten Island",kind="gold",cf=CFrame.new(-3729.177978515625,104.7249984741211,-11774.9521484375,-0.9271798133850098,0,-0.37461769580841064,0,1,0,0.37461769580841064,0,-0.9271798133850098)},

            {island="Snow Mountain",kind="gold",cf=CFrame.new(858.6981201171875,74.70892333984375,-5862.9833984375,-0.6392542123794556,0.024289391934871674,-0.7686118483543396,0.0449453666806221,0.9989725351333618,-0.005811881273984909,0.7676809430122375,-0.0382608100771904,-0.6396892070770264)},
            {island="Snow Mountain",kind="silver",cf=CFrame.new(593.2050170898438,399.40301513671875,-5652.4208984375,0.9335875511169434,0,0.3583495020866394,0,1,0,-0.3583495020866394,0,0.9335875511169434)},
            {island="Snow Mountain",kind="gold",cf=CFrame.new(1440.2760009765625,281.281005859375,-5352.88720703125,0.08713138103485107,0,-0.9961968660354614,0,1,0,0.9961968660354614,0,0.08713138103485107)},
            {island="Snow Mountain",kind="gold",cf=CFrame.new(741.6981811523438,158.6926727294922,-4793.98095703125,0.17102134227752686,-0.03016176074743271,0.9848055243492126,0.17365604639053345,0.9848063588142395,4.678964614868164e-06,-0.9698428511619568,0.1710166484117508,0.17366069555282593)},
            {island="Snow Mountain",kind="silver",cf=CFrame.new(1488.6090087890625,427.2749938964844,-5048.244140625,-0.6427637338638306,0,-0.7660649418830872,0,1,0,0.7660649418830872,0,-0.6427637338638306)},

            {island="Dark Arena",kind="silver",cf=CFrame.new(3382.39306640625,11.135004043579102,-3448.089111328125,-0.9993922710418701,0,0.03486879914999008,0,1,0,-0.03486879914999008,0,-0.9993922710418701)},
            {island="Dark Arena",kind="silver",cf=CFrame.new(3775.69140625,23.922210693359375,-3966.290283203125,-0.10526728630065918,-0.11259883642196655,0.9880487322807312,-0.04491378739476204,0.9930934906005859,0.10838859528303146,-0.9934292435646057,-0.03296724706888199,-0.10959744453430176)},
            {island="Dark Arena",kind="silver",cf=CFrame.new(3841.97998046875,11.034997940063477,-3011.337890625,-0.24195349216461182,0,0.9702878594398499,0,1,0,-0.9702878594398499,0,-0.24195349216461182)},
            {island="Dark Arena",kind="silver",cf=CFrame.new(4069.118896484375,11.185998916625977,-3119.032958984375,0.42259299755096436,0,-0.9063196182250977,0,1,0,0.9063196182250977,0,0.42259299755096436)},

            {island="Ice Castle",kind="gold",cf=CFrame.new(5839.1318359375,144.3070068359375,-6113.7529296875,0.8191556930541992,0,0.5735712647438049,0,1,0,-0.5735712647438049,0,0.8191556930541992)},
            {island="Ice Castle",kind="silver",cf=CFrame.new(5502.6630859375,26.045007705688477,-6497,-0.29242146015167236,0,0.956289529800415,0,1,0,-0.956289529800415,0,-0.29242146015167236)},
            {island="Ice Castle",kind="gold",cf=CFrame.new(5135.85791015625,142.90701293945312,-6796.90576171875,0.190845787525177,0,-0.9816200137138367,0,1,0,0.9816200137138367,0,0.190845787525177)},
            {island="Ice Castle",kind="silver",cf=CFrame.new(5986.52099609375,162.6070098876953,-6616.7451171875,-0.46946704387664795,0,0.8829500079154968,0,1,0,-0.8829500079154968,0,-0.46946704387664795)},
            {island="Ice Castle",kind="gold",cf=CFrame.new(5598.826171875,153.2550048828125,-7015.39697265625,0.6560627818107605,0,0.7547063231468201,0,1,0,-0.7547063231468201,0,0.6560627818107605)},
            {island="Ice Castle",kind="gold",cf=CFrame.new(6256.375,298.5760192871094,-6925.85498046875,-0.8385415077209473,-8.276434527942911e-05,-0.5448376536369324,-8.276434527942911e-05,1,-2.4526578272343613e-05,0.5448376536369324,2.4526578272343613e-05,-0.8385415077209473)},
            {island="Ice Castle",kind="silver",cf=CFrame.new(6302.19580078125,298.5790100097656,-6955.126953125,-0.8385415077209473,-8.276434527942911e-05,-0.5448376536369324,-8.276434527942911e-05,1,-2.4526578272343613e-05,0.5448376536369324,2.4526578272343613e-05,-0.8385415077209473)},
            {island="Ice Castle",kind="gold",cf=CFrame.new(6270.67822265625,298.5769958496094,-6934.86181640625,-0.8385415077209473,-8.276434527942911e-05,-0.5448376536369324,-8.276434527942911e-05,1,-2.4526578272343613e-05,0.5448376536369324,2.4526578272343613e-05,-0.8385415077209473)},
            {island="Ice Castle",kind="diamond",cf=CFrame.new(6611.828125,519.1500244140625,-6929.26708984375,-0.2588644027709961,0,-0.965913712978363,0,1,0,0.965913712978363,0,-0.2588644027709961)},
        },
    }
    local info
    local run=0
    local visited={}
    local cooldown=setmetatable({},{__mode="k"})

    local collectedAt={}

    local function pruneCollected()
        for index=#collectedAt,1,-1 do
            if os.clock()-collectedAt[index].time>600 then
                table.remove(collectedAt,index)
            end
        end
    end
    local function recentlyCollected(position)

        local sea=hub:seaPlace()
        for _,entry in ipairs(collectedAt) do
            if entry.sea==sea and os.clock()-entry.time<=600
                and (entry.position-position).Magnitude<15 then
                return true
            end
        end
        return false
    end
    local function wantedKind()
        return filterKinds[extraOptions.ChestType:Get()]
    end
    local toggle
    toggle=section:AddToggle("Farm de Baú",false,function(enabled)
        run+=1
        visited={}
        if enabled then

            if demo.AutoFarmLevel and hub.stopAutoFarm then hub.stopAutoFarm() end
            info:Set("Farm de baú ativo • procurando baús spawnados",true)
        else

            if hub.questTween and not hub.seaTrip and not hub.teacherTrip
                and not hub.collectingFruit then
                hub.questTween:Cancel()
            end
            info:Set("Farm de baú desligado",true)
        end
    end)
    extraOptions.ChestFarm=toggle
    extraOptions.ChestType=section:AddDropdown("Tipo de baú",
        {"Todos","Prata","Ouro","Diamante","Fragmento"},false,"Todos",function()
            visited={}
        end)

    extraOptions.ChestSpawnedOnly=section:AddToggle("Só baús spawnados (sem rota)",false,function()
        visited={}
    end)
    info=section:AddParagraph("Farm de baú desligado")

    local chestGrades={chest1="silver",chest2="gold",chest3="diamond"}
    local chestKeywords={"fragment","diamond","mirage","cursed",
        "legendary","gold","silver"}
    local cache={}
    local function chestKind(item)
        if not (item:IsA("BasePart") or item:IsA("Model")) then return end
        local name=item.Name:lower()
        local kind=chestGrades[name] or chestGrades[name:match("chest[123]") or ""]
        if not kind then

            local inModels=false
            if not name:find("chest",1,true) then
                local models=workspace:FindFirstChild("ChestModels")
                inModels=models and item:IsDescendantOf(models) or false
                if not inModels then return end
            end
            local haystacks={name}
            for _,value in pairs(item:GetAttributes()) do
                if type(value)=="string" then haystacks[#haystacks+1]=value:lower() end
            end
            for _,text in ipairs(haystacks) do
                for _,word in ipairs(chestKeywords) do
                    if text:find(word,1,true) then
                        kind=word=="legendary" and "gold" or word
                        break
                    end
                end
                if kind then break end
            end
            if kind and not name:find("chest",1,true) and not inModels then
                kind=nil
            end
        end
        if not kind and name:find("chest",1,true) then kind="unknown" end
        if not kind then return end
        local ancestor=item.Parent
        while ancestor and ancestor~=workspace do
            if cache[ancestor] then return end
            if ancestor:IsA("Model") and ancestor:FindFirstChildOfClass("Humanoid") then return end
            ancestor=ancestor.Parent
        end
        return kind
    end
    local function noteChest(item)
        if cache[item] and cache[item]~="unknown" then return end
        local kind=chestKind(item)
        if kind then cache[item]=kind end
    end
    hub:on(workspace.DescendantAdded,function(item)
        if toggle:Get() then noteChest(item) end
    end)
    local rescanAt=0
    local function spawned(root)
        pruneCollected()

        if os.clock()>=rescanAt then
            rescanAt=os.clock()+2
            local models=workspace:FindFirstChild("ChestModels")
            if models then
                for _,item in ipairs(models:GetDescendants()) do noteChest(item) end
            end
            for _,item in ipairs(workspace:GetChildren()) do noteChest(item) end
        end
        local wanted=wantedKind()
        local list,total={},0
        for item,kind in pairs(cache) do
            if not item:IsDescendantOf(workspace) then
                cache[item]=nil
            else
                local part=item:IsA("BasePart") and item
                    or item:FindFirstChildWhichIsA("BasePart",true)

                if part and item:GetAttribute("IsDisabled")~=true then
                    total+=1
                    if (not wanted or kind==wanted)
                        and (cooldown[item] or 0)<=os.clock()
                        and not recentlyCollected(part.Position) then
                        table.insert(list,{item=item,part=part,kind=kind,
                            distance=root and (part.Position-root.Position).Magnitude or 0})
                    end
                end
            end
        end
        table.sort(list,function(a,b) return a.distance<b.distance end)
        return list,total
    end

    local lastStatus
    local function status(message)
        if message~=lastStatus then
            lastStatus=message
            info:Set(message,true)
        end
    end
    local function pointsHere()
        if extraOptions.ChestSpawnedOnly and extraOptions.ChestSpawnedOnly:Get() then
            return {}
        end
        local all=routePoints[hub:seaPlace()] or {}
        local wanted=wantedKind()
        if not wanted then return all end
        local filtered={}
        for _,point in ipairs(all) do
            if point.kind==wanted then table.insert(filtered,point) end
        end
        return filtered
    end

    task.spawn(function()
        while not hub.dead do
            if not toggle:Get() then

                if next(cache) then table.clear(cache) end
                task.wait(0.5)
                continue
            end
            local myRun=run
            local character=Players.LocalPlayer.Character
            local root=character and character:FindFirstChild("HumanoidRootPart")
            local human=character and character:FindFirstChildOfClass("Humanoid")
            if not root or not human or human.Health<=0 then
                status("Farm de baú • aguardando personagem")
                task.wait(0.5)
                continue
            end

            local function baseValid()
                return myRun==run and toggle:Get() and not hub.dead
                    and Players.LocalPlayer.Character==character
                    and root.Parent==character and human.Health>0
                    and not demo.AutoFarmLevel and not hub.seaTrip
                    and not hub.teacherTrip and not hub.collectingFruit
            end
            if not baseValid() then
                status("Farm de baú pausado • outra automação ativa")
                task.wait(0.5)
                continue
            end
            local ok,err=pcall(function()
                local list,total=spawned(root)
                local points=pointsHere()

                local head=("Baús spawnados agora: %d • elegíveis: %d • pontos na rota: %d")
                    :format(total,#list,#points)
                if #list>0 then

                    local target=list[1]
                    status(head.." • indo ao baú de "..(kindLabels[target.kind] or "baú"))
                    local arrived=hub.tweenTravel(root,
                        CFrame.new(target.part.Position+Vector3.new(0,2,0)),
                        function()
                            return baseValid() and target.item:IsDescendantOf(workspace)
                                and target.part.Parent~=nil
                                and target.item:GetAttribute("IsDisabled")~=true
                        end)
                    if arrived and baseValid() then

                        if target.part.Parent then
                            root.CFrame=CFrame.new(target.part.Position
                                +Vector3.new(0,1,0))
                        end

                        local deadline=os.clock()+0.35

                        while baseValid() and target.item:IsDescendantOf(workspace)
                            and target.item:GetAttribute("IsDisabled")~=true
                            and os.clock()<deadline do
                            task.wait(0.05)
                        end
                        cooldown[target.item]=os.clock()+30

                        if not target.item:IsDescendantOf(workspace)
                            or target.item:GetAttribute("IsDisabled")==true then
                            table.insert(collectedAt,
                                {position=target.part.Position,time=os.clock(),
                                    sea=hub:seaPlace()})
                        end
                    end
                elseif #points>0 then

                    local best,bestIndex,bestDistance
                    for index,point in ipairs(points) do
                        if not visited[point]
                            and not recentlyCollected(point.cf.Position) then
                            local distance=(point.cf.Position-root.Position).Magnitude
                            if not bestDistance or distance<bestDistance then
                                best,bestIndex,bestDistance=point,index,distance
                            end
                        end
                    end
                    if not best then
                        visited={}

                        status(head.." • aguardando baús respawnarem")
                        task.wait(5)
                        return
                    end
                    status(head.." • rota: "..best.island)
                    local spawnCheckAt,spawnCount=0,0
                    local arrived=hub.tweenTravel(root,
                        CFrame.new(best.cf.Position+Vector3.new(0,2,0)),
                        function()

                            if os.clock()>=spawnCheckAt then
                                spawnCheckAt=os.clock()+0.25
                                spawnCount=#spawned(root)
                            end
                            return baseValid() and spawnCount==0
                        end)
                    if arrived then
                        visited[best]=true

                        local deadline=os.clock()+0.6
                        while baseValid() and os.clock()<deadline do
                            if #spawned(root)>0 then break end
                            task.wait(0.1)
                        end
                    elseif baseValid() and #spawned(root)==0 then

                        visited[best]=true
                    end
                else
                    status(head.." • aguardando baú spawnar neste mar")
                    task.wait(2)
                end
            end)
            if not ok then
                warn("[SK HUB] Farm de Baú: "..tostring(err))
                task.wait(1)
            end
            task.wait(0.05)
        end
    end)
end
