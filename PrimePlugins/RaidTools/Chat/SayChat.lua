function ChatHandler:SayChatHandling(message)
    
    local cleanedMessage = ""
    local source = ""
    if string.find(message, self:GetLine("yousay")) then
        source = self.playerName
        cleanedMessage = string.match(message, string.format("%s'(.*)'", self:GetLine("yousay")))
    elseif string.find(message, "Select:IID:") then
        source, _, cleanedMessage = string.match(message, "<Select:IID:.*>(.*)<\\Select> (.*) '(.*)'")
    else
        cleanedMessage = string.match(message, "^'?(.*)'?$")
    end

    -- strip characters
    if cleanedMessage then
        cleanedMessage = string.gsub(cleanedMessage, "\n", "")
        cleanedMessage = string.trimWithChar(cleanedMessage, "'")
    end

    self.ChatEvent(self, self.Say, message or "")
    self.ChatEvent(self, self.SayLine, cleanedMessage or "")
    self.ChatEvent(self, self.SayInfo, {["Source"] = source or "", ["Message"] = cleanedMessage or ""})
end