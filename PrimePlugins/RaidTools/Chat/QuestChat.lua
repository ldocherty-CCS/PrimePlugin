function ChatHandler:QuestChatHandling(message)
    -- Instance controller handling
    if InstanceController then InstanceController:CheckInstanceState(message) end

    -- Loot window handling
    if string.sub(message, 1, string.find(message, "%s") - 1) == "Completed:" then
        LootHandler:QuestParsing(string.sub(message, string.find(message, "%s") + 1, string.len(message) - 1))
    end

    -- Failed: Tier 01: Delving Zircon
    if string.find(message, "Failed:") then
        local questName = string.match(message, "Failed: (.*)")
        if questName then
            self.ChatEvent(self, self.QuestFailed, {["Name"] = questName})
            return
        end
    end

    if string.find(message, "New Quest") then
        local questName = string.match(message, "New Quest: (.*)")
        if questName then
            self.ChatEvent(self, self.QuestAccepted, {["Name"] = questName})
            return
        end
    end

    if string.find(message, "New Deed") then
        local deedName = string.match(message, "New Deed: (.*)")
        if deedName then
            self.ChatEvent(self, self.NewDeed, {["Name"] = deedName})
            return
        end
    end

    if string.find(message, "Completed:") then
        local questName = string.match(message, "Completed:\n(.*)\n")
        if questName then
            self.ChatEvent(self, self.QuestOrDeedCompleted, {["Name"] = questName})
            return
        end
    end

    if string.match(message, "(.*) %((%d+)/(%d+)%)") then
        local name, progress, total = string.match(message, "(.*) %((%d+)/(%d+)%)")
        self.ChatEvent(self, self.QuestOrDeedProgress, {["Name"] = name, ["Progress"] = progress, ["Total"] = total})
        return
    end
end