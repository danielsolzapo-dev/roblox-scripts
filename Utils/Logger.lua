do
    local file,buffer,previous,count,part,session
    local function openPart()
        part=part+1
        file=session.."-"..part..".txt"
        buffer=""
        previous=nil
        count=0
        hub.logPath=file
    end
    function hub.farmLog(kind,detail)
        if not file then return end
        local msg=kind.." | "..tostring(detail):gsub("[%c]+"," "):sub(1,650)
        if msg==previous then return end
        if count>=3000 then openPart() end
        previous=msg
        count=count+1
        local line=os.date("%H:%M:%S").." | "..msg.."\n"
        local ok=pcall(function()
            if count==1 then
                buffer="SK HUB "..SK_HUB_VERSION.." | PlaceId "..game.PlaceId.."\n"..line
                writefile(file,buffer)
            elseif type(appendfile)=="function" then
                appendfile(file,line)
            else
                buffer=buffer..line
                writefile(file,buffer)
            end
        end)
        if not ok then
            file=nil
            hub.logPath="Falha de gravação • consulte o console"
        end
    end
    function hub.debugFile(enabled)
        if file then hub.farmLog("DEBUG","fim") end
        file=nil
        if not enabled then hub.logPath=nil return end
        if type(writefile)~="function" then hub.logPath="Sem writefile • somente console" return end
        local path="SK-Hub/Logs/"
        local function folder(name)
            if type(isfolder)=="function" and isfolder(name) then return end
            makefolder(name)
        end
        if not pcall(function() folder("SK-Hub") folder("SK-Hub/Logs") end) then path="" end
        session=path.."Farm-"..os.date("%Y%m%d-%H%M%S").."-"..game:GetService("HttpService"):GenerateGUID(false):sub(1,6)
        part=0
        openPart()
        hub.farmLog("DEBUG","início")
        if not file and path~="" then
            session=session:sub(#path+1)
            openPart()
            hub.farmLog("DEBUG","início")
        end
    end
end
