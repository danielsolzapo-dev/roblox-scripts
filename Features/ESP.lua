

do
    local kinds={
        players={color=hex("A78BFA"),tags={}},
        chests={color=hex("FFC466"),tags={}},
        bosses={color=hex("FF707B"),tags={}},
        flowers={color=hex("F9A8D4"),tags={}},
    }
    local function clearKind(kind)
        for key,tag in pairs(kinds[kind].tags) do
            tag.gui:Destroy()
            tag.glow:Destroy()
            kinds[kind].tags[key]=nil
        end
    end
    local toggles={}
    local infos={}
    local function addToggle(kind,section,title,description)
        local toggle=section:AddToggle(title,false,function(on)
            if not on then clearKind(kind) end
        end)
        infos[kind]={panel=section:AddParagraph(description),text=description,count=-1}
        toggles[kind]=toggle
        return toggle
    end

    local function setCount(kind,label,count)
        local info=infos[kind]
        if info and info.count~=count then
            info.count=count
            info.label=label
            info.panel:Set(info.text.." "..label..": "..count,true)
        end
    end
    extraOptions.PlayerESP=addToggle("players",esp:CreateSection("Jogadores"),"ESP de jogadores",
        "Nome, vida e distância dos outros jogadores, com destaque através das paredes.")
    extraOptions.ChestESP=addToggle("chests",esp:CreateSection("Baús"),"ESP de baús",
        "Marca os baús do mapa (prata, ouro, diamante e fragmento), cada tipo na sua cor, com a distância.")
    extraOptions.BossESP=addToggle("bosses",esp:CreateSection("Chefes"),"ESP de chefes",
        "Nome, vida e distância dos chefes que estiverem vivos no servidor.")

    local nearOnly=false
    extraOptions.ESPNear=esp:CreateSection("Alcance"):AddToggle("ESP só perto (500 studs)",false,function(on)
        nearOnly=on
    end)

    extraOptions.FlowerESP=addToggle("flowers",esp:CreateSection("Flores"),"ESP de flores",
        "Marca Flower1 (azul), Flower2 (vermelha) e Flower3 (amarela) no workspace, com a distância. Útil na quest do Alchemist (V2).")

    local function cleanName(value)

        return tostring(value or ""):lower():gsub("<[^>]+>",""):gsub("%b[]"," ")
            :gsub("%b()"," "):gsub("%W","")
    end
    local bossNames={}
    for _,name in ipairs({
        "The Gorilla King","Gorilla King","Bobby","Chef","The Saw","Yeti",
        "Mob Boss","Vice Admiral","Saber Expert","Warden","Chief Warden",
        "Swan","Megalo Guard","Magma General","Magma Admiral","Fishman Lord",
        "Sky Warlord","Wysper","Wisper","Lightning God","Thunder God",
        "Cyborg","Ciborgue","Ice Admiral","Greybeard","Diamond","Jeremy",
        "Fajita","Orbitus","Don Swan","Darkbeard","Smoke Admiral","Order",
        "Cursed Captain","Awakened Ice Admiral","Tide Keeper","rip_indra",
        "Stone","Hydra Leader","Island Empress","Kilo Admiral",
        "Captain Elephant","Beautiful Pirate","Longma","Cursed Skeleton Boss",
        "Soul Reaper","Cake Queen","Heaven's Guardian","Hell's Messenger",
        "Cake Prince","Dough King","Tyrant of the Skies","Terrorshark",
        "Leviathan",
    }) do bossNames[cleanName(name)]=true end

    local chestTypes={
        silver={label="Baú",color=hex("C7CEDA")},
        gold={label="Baú",color=hex("FFC466")},
        diamond={label="Baú",color=hex("67E8F9")},
        fragment={label="Baú",color=hex("E879F9")},
        mirage={label="Baú",color=hex("818CF8")},
        cursed={label="Baú",color=hex("9333EA")},
        unknown={label="Baú",color=hex("FFC466")},
    }
    local chestGrades={chest1=chestTypes.silver,chest2=chestTypes.gold,chest3=chestTypes.diamond}
    local chestKeywords={
        {"fragment",chestTypes.fragment},{"diamond",chestTypes.diamond},
        {"mirage",chestTypes.mirage},{"cursed",chestTypes.cursed},
        {"legendary",chestTypes.gold},{"gold",chestTypes.gold},
        {"silver",chestTypes.silver},
    }

    local function makeTag(kind,key,adornee,offsetY,withBar,colorOverride)
        local tag=kinds[kind].tags[key]
        if tag and (not tag.gui.Parent or not tag.glow.Parent) then

            pcall(function() tag.gui:Destroy() end)
            pcall(function() tag.glow:Destroy() end)
            kinds[kind].tags[key]=nil
            tag=nil
        end
        if tag then
            if tag.gui.Adornee~=adornee then tag.gui.Adornee=adornee end
            if tag.glow.Adornee~=adornee then tag.glow.Adornee=adornee end
            if colorOverride and tag.color~=colorOverride then
                tag.color=colorOverride
                tag.stroke.Color=colorOverride
                tag.label.TextColor3=colorOverride
                tag.glow.FillColor=colorOverride
                tag.glow.OutlineColor=colorOverride
            end
            return tag
        end
        local color=colorOverride or kinds[kind].color
        local gui=Instance.new("BillboardGui")
        gui.Name="SKESP"
        gui.Adornee=adornee

        if kind=="chests" or kind=="flowers" then
            gui.Size=UDim2.fromOffset(88,54)
        else
            gui.Size=UDim2.fromOffset(withBar and 158 or 138,withBar and 52 or 46)
        end
        gui.StudsOffset=Vector3.new(0,offsetY,0)
        gui.AlwaysOnTop=true
        gui.ResetOnSpawn=false
        local pill=Instance.new("Frame")
        pill.Name="Pill"
        pill.AnchorPoint=Vector2.new(0.5,0.5)
        pill.Position=UDim2.fromScale(0.5,0.5)
        pill.Size=UDim2.new(1,-12,1,-6)
        pill.BackgroundColor3=hex("07090D")
        pill.BackgroundTransparency=0.35
        pill.BorderSizePixel=0
        pill.Parent=gui
        local corner=Instance.new("UICorner")
        corner.CornerRadius=UDim.new(0,9)
        corner.Parent=pill
        local stroke=Instance.new("UIStroke")
        stroke.Color=color
        stroke.Thickness=1
        stroke.Transparency=0.45
        stroke.Parent=pill
        local label=Instance.new("TextLabel")
        label.Name="Caption"
        label.Position=UDim2.fromOffset(4,5)
        label.Size=UDim2.new(1,-8,0,18)
        label.BackgroundTransparency=1
        label.Font=Enum.Font.GothamBold
        label.TextSize=13
        label.TextColor3=color
        label.TextStrokeTransparency=0.55
        label.TextTruncate=Enum.TextTruncate.AtEnd
        label.Parent=pill
        local dist=Instance.new("TextLabel")
        dist.Name="Distance"
        dist.BackgroundTransparency=1
        dist.Font=Enum.Font.Gotham
        dist.TextSize=12
        dist.TextColor3=hex("E6EAF2")
        dist.TextStrokeTransparency=0.55
        dist.Parent=pill
        local back,fill
        if withBar then
            back=Instance.new("Frame")
            back.Name="HealthBack"
            back.Position=UDim2.new(0.5,-56,0,34)
            back.Size=UDim2.fromOffset(64,5)
            back.BackgroundColor3=hex("FFFFFF")
            back.BackgroundTransparency=0.82
            back.BorderSizePixel=0
            back.Parent=pill
            local backCorner=Instance.new("UICorner")
            backCorner.CornerRadius=UDim.new(1,0)
            backCorner.Parent=back
            fill=Instance.new("Frame")
            fill.Name="HealthFill"
            fill.Size=UDim2.fromScale(1,1)
            fill.BackgroundColor3=hex("34D399")
            fill.BorderSizePixel=0
            fill.Parent=back
            local fillCorner=Instance.new("UICorner")
            fillCorner.CornerRadius=UDim.new(1,0)
            fillCorner.Parent=fill
            dist.Position=UDim2.new(0.5,12,0,27)
            dist.Size=UDim2.fromOffset(48,16)
            dist.TextXAlignment=Enum.TextXAlignment.Left
        else
            dist.Position=UDim2.fromOffset(4,(kind=="chests" or kind=="flowers") and 27 or 24)
            dist.Size=UDim2.new(1,-8,0,15)
        end
        gui.Parent=playerGui
        local glow=Instance.new("Highlight")
        glow.Name="SKESPGlow"
        glow.Adornee=adornee
        glow.FillColor=color
        glow.FillTransparency=0.78
        glow.OutlineColor=color
        glow.OutlineTransparency=0.25
        glow.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
        glow.Parent=playerGui
        tag={gui=gui,glow=glow,label=label,dist=dist,pill=pill,stroke=stroke,back=back,fill=fill,color=color}
        kinds[kind].tags[key]=tag
        return tag
    end
    local function dropTag(kind,key)
        local tag=kinds[kind].tags[key]
        if tag then
            tag.gui:Destroy()
            tag.glow:Destroy()
            kinds[kind].tags[key]=nil
        end
    end
    local function paint(tag,title,part,root,human)
        if tag.label.Text~=title then tag.label.Text=title end
        local distance=root and part and math.floor((root.Position-part.Position).Magnitude)
        local distText=distance and (distance.."m") or ""
        if tag.dist.Text~=distText then tag.dist.Text=distText end
        if human and tag.fill then
            local ratio=human.MaxHealth>0 and math.clamp(human.Health/human.MaxHealth,0,1) or 0
            tag.fill.Size=UDim2.fromScale(ratio,1)
            tag.fill.BackgroundColor3=ratio>0.5 and hex("34D399") or (ratio>0.25 and hex("FFC466") or hex("FF707B"))
        end
        local hidden=nearOnly and distance~=nil and distance>500
        if tag.hidden~=hidden then
            tag.hidden=hidden
            tag.gui.Enabled=not hidden
            tag.glow.Enabled=not hidden
        end
        local far=distance~=nil and distance>1000
        if tag.far~=far then
            tag.far=far
            tag.pill.BackgroundTransparency=far and 0.62 or 0.35
            tag.stroke.Transparency=far and 0.75 or 0.45
            tag.label.TextTransparency=far and 0.3 or 0
            tag.dist.TextTransparency=far and 0.3 or 0
            tag.glow.FillTransparency=far and 0.92 or 0.78
            tag.glow.OutlineTransparency=far and 0.65 or 0.25
            if tag.back then tag.back.Visible=not far end
        end
    end
    local function rootPart(model)
        return model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head")
            or model:FindFirstChildWhichIsA("BasePart")
    end

    local function scanPlayers(root)
        local seen,count={},0
        for _,other in ipairs(Players:GetPlayers()) do
            local char=other~=Players.LocalPlayer and other.Character
            local human=char and char:FindFirstChildOfClass("Humanoid")
            local part=char and rootPart(char)
            if human and part and human.Health>0 then
                seen[other]=true
                count+=1
                paint(makeTag("players",other,char,3.2,true),other.DisplayName,part,root,human)
            end
        end
        for key in pairs(kinds.players.tags) do
            if not seen[key] then dropTag("players",key) end
        end
        setCount("players","Jogadores encontrados",count)
    end

    local chestCache={}
    local function chestGrade(item)
        if not (item:IsA("BasePart") or item:IsA("Model")) then return end
        local name=item.Name:lower()
        local grade=chestGrades[name] or chestGrades[name:match("chest[123]") or ""]
        if not grade then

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
                for _,pair in ipairs(chestKeywords) do
                    if text:find(pair[1],1,true) then grade=pair[2] break end
                end
                if grade then break end
            end
            if grade and not name:find("chest",1,true) and not inModels then
                grade=nil
            end
        end
        if not grade and name:find("chest",1,true) then grade=chestTypes.unknown end
        if not grade then return end

        local ancestor=item.Parent
        while ancestor and ancestor~=workspace do
            if chestCache[ancestor] then return end
            if ancestor:IsA("Model") and ancestor:FindFirstChildOfClass("Humanoid") then return end
            ancestor=ancestor.Parent
        end
        return grade
    end
    local function noteChest(item)
        if chestCache[item] and chestCache[item]~=chestTypes.unknown then return end
        local grade=chestGrade(item)
        if grade then chestCache[item]=grade end
    end
    local chestRescanAt=0
    local function refreshChests()
        local models=workspace:FindFirstChild("ChestModels")
        if models then
            for _,item in ipairs(models:GetDescendants()) do noteChest(item) end
        end
        for _,item in ipairs(workspace:GetChildren()) do noteChest(item) end
    end
    hub:on(workspace.DescendantAdded,function(item)
        if toggles.chests:Get() then noteChest(item) end
    end)
    local function scanChests(root)
        if os.clock()>=chestRescanAt then
            chestRescanAt=os.clock()+2
            refreshChests()
        end
        local seen,count={},0
        for item,grade in pairs(chestCache) do
            if not item:IsDescendantOf(workspace) then
                chestCache[item]=nil
            elseif item:GetAttribute("IsDisabled")==true then

            else
                local part=item:IsA("BasePart") and item
                    or item:FindFirstChildWhichIsA("BasePart",true)
                if part then
                    seen[item]=true
                    count+=1
                    paint(makeTag("chests",item,part,2.4,false,grade.color),grade.label,part,root)
                end
            end
        end
        for key in pairs(kinds.chests.tags) do
            if not seen[key] then dropTag("chests",key) end
        end
        setCount("chests","Baús encontrados",count)
    end
    local function isBoss(npc,human)
        for _,holder in ipairs({npc,human}) do
            if holder:GetAttribute("Boss")==true or holder:GetAttribute("IsBoss")==true then
                return true
            end
        end
        for _,value in ipairs({npc.Name,human.DisplayName,npc:GetAttribute("DisplayName"),npc:GetAttribute("Name")}) do
            if type(value)=="string" then
                local clean=cleanName(value)
                if clean~="" and not clean:find("swanpirate",1,true)
                    and (bossNames[clean] or bossNames[clean:gsub("^boss","")]
                        or bossNames[clean:gsub("boss$","")]
                        or clean:find("boss",1,true)) then
                    return true
                end
            end
        end
        return false
    end

    local bossCache=setmetatable({},{__mode="k"})
    local function scanBosses(root)
        local seen,count={},0
        local function visit(npc,nest)
            if seen[npc] or not npc:IsA("Model") or Players:GetPlayerFromCharacter(npc) then return end
            local human=npc:FindFirstChildOfClass("Humanoid")
            if not human then

                if nest then
                    for _,child in ipairs(npc:GetChildren()) do visit(child,false) end
                end
                return
            end
            local part=rootPart(npc)
            local boss=bossCache[npc]
            if boss==nil then
                boss=isBoss(npc,human)
                if boss then bossCache[npc]=true end
            end
            if part and human.Health>0 and boss then
                seen[npc]=true
                count+=1
                local title=(human.DisplayName~="" and human.DisplayName or npc.Name)
                    :gsub("%b[]",""):gsub("^%s+",""):gsub("%s+$","")
                paint(makeTag("bosses",npc,npc,3.6,true),title,part,root,human)
            end
        end
        for _,folderName in ipairs({"Enemies","Characters"}) do
            local folder=workspace:FindFirstChild(folderName)
            if folder then
                for _,npc in ipairs(folder:GetChildren()) do visit(npc,true) end
            end
        end

        for _,npc in ipairs(workspace:GetChildren()) do visit(npc,false) end
        for key in pairs(kinds.bosses.tags) do
            if not seen[key] then dropTag("bosses",key) end
        end
        setCount("bosses","Chefes encontrados",count)
    end

    local flowerKinds={
        Flower1={label="Flor azul",color=hex("60A5FA")},
        ["Flower 1"]={label="Flor azul",color=hex("60A5FA")},
        Flower2={label="Flor vermelha",color=hex("F87171")},
        ["Flower 2"]={label="Flor vermelha",color=hex("F87171")},
        Flower3={label="Flor amarela",color=hex("FACC15")},
        ["Flower 3"]={label="Flor amarela",color=hex("FACC15")},
    }
    local function scanFlowers(root)
        local seen,count={},0
        for _,item in ipairs(workspace:GetChildren()) do
            local kind=flowerKinds[item.Name]
            if kind then
                local part=item:IsA("BasePart") and item
                    or item:FindFirstChildWhichIsA("BasePart",true)
                if part then
                    seen[item]=true
                    count+=1
                    paint(makeTag("flowers",item,part,2.4,false,kind.color),kind.label,part,root)
                end
            end
        end
        for key in pairs(kinds.flowers.tags) do
            if not seen[key] then dropTag("flowers",key) end
        end
        setCount("flowers","Flores encontradas",count)
    end

    local scanners={players=scanPlayers,chests=scanChests,bosses=scanBosses,flowers=scanFlowers}
    local scanWarnAt={}
    local elapsed=0
    hub:on(RunService.Heartbeat,function(dt)
        if hub.dead then return end
        elapsed+=dt
        if elapsed<0.15 then return end
        elapsed=0
        local char=Players.LocalPlayer.Character
        local root=char and char:FindFirstChild("HumanoidRootPart")
        for kind,scan in pairs(scanners) do
            if toggles[kind]:Get() then

                local ok,err=pcall(scan,root)
                if not ok and os.clock()>=(scanWarnAt[kind] or 0) then
                    scanWarnAt[kind]=os.clock()+10
                    warn("[SK HUB] ESP "..kind..": "..tostring(err))
                end
            else
                if next(kinds[kind].tags) then clearKind(kind) end

                if kind=="chests" and next(chestCache) then
                    table.clear(chestCache)
                end
                local info=infos[kind]
                if info and info.label and info.count>0 then
                    setCount(kind,info.label,0)
                end
            end
        end
    end)
    hub.clearESP=function()
        for kind in pairs(kinds) do clearKind(kind) end
        table.clear(chestCache)

        if hub.clearFruitESP then pcall(hub.clearFruitESP) end
    end
end
