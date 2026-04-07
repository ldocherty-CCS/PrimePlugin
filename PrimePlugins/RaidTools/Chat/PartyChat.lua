-- [[
function ChatHandler:FellowshipChatHandling(message)
    if string.find(message, string.format("%%[To %s%%]", self:GetLine("fellowship"))) then
        self:PartyChatHandling(self.playerName, string.match(message, string.format("%%[To %s%%] (.*)", self:GetLine("fellowship"))))
    else
        local name, message = string.match(message, string.format("%%[%s%%] <Select:IID:.*>(.*)<\\Select>: (.*)", self:GetLine("fellowship")))
        self:PartyChatHandling(name, message)
    end
end

function ChatHandler:RaidChatHandling(message)
    if string.find(message, string.format("%%[To %s%%]", self:GetLine("raid"))) then
        self:PartyChatHandling(self.playerName, string.match(message, string.format("%%[To %s%%] (.*)", self:GetLine("raid"))))
    else
        local name, message = string.match(message, string.format("%%[%s%%] <Select:IID:.*>(.*)<\\Select>: (.*)", self:GetLine("raid")))
        self:PartyChatHandling(name, message)
    end
end

function ChatHandler:PartyChatHandling(name, message)
    if message == nil then return end
    message = string.gsub(message, "\n", "")
    self.ChatEvent(self, self.Party, message)
    self.ChatEvent(self, self.PartyInfo, {["Message"] = message, ["Source"] = name})

    if self.party == nil then return end

    -- Handle raid commands
    if name == self.leader or self.playerName == self.leader then   

        -- Countdown command        
        if string.find(message, "countdown") then
            local number = tonumber(string.sub(message, string.find(message, "countdown") + 10, string.len(message)))
            if number then                 
                _G.countdownWindow:Countdown(number)
            end
        end

        -- Note commands
        if string.find(message, "note") then
            -- Add command
            if(string.find(message, "noteAdd")) then
                NoteHandler:AddText(string.sub(message, string.find(message, "noteAdd") + 8, string.len(message)))
            end

            -- Clear command
            if(string.match(message, "noteClear")) then
                NoteHandler:ClearText()
            end
        end

        -- Ready check events start
        if(string.find(message, "Initiate Readycheck")) then
            ReadyHandler:MakeNewReadyCheck()
            ReadyHandler:ReadyUpdate(name, true)
        end

        -- Reload
        if(string.find(message, " Force Reload")) then
            ReloadPlugin()
        end
    end

    -- Handle readycheck udpates
    if ReadyHandler:ReadyCheckActive() then
        if string.match(message, "^[Rr]eady$") then
            ReadyHandler:ReadyUpdate(name, true)

            if name == self.player:GetName() then
                ReadyHandler:ShowOverview()
            end
        end

        if string.match(message, "^[Nn]ot [Rr]eady$") then
            ReadyHandler:ReadyUpdate(name, false)

            if name == self.player:GetName() then
                ReadyHandler:ShowOverview()
            end
        end
    end
end