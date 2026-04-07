-- Handle a single incoming chat message by normalizing it, emitting chat events, and dispatching to auxiliary handlers (instance controller, loot handler, reload logic, and tracking alerts).
-- Nil messages are ignored.
-- The message will have newline characters removed before processing.
-- If the message contains "<rgb=#FF9900><Prime></rgb> " it is ignored.
-- If an InstanceController is present, its CheckInstanceState method will be called with the message.
-- If a LootHandler is present, its LootlockParsing method will be called with the message.
-- If the message matches any entry in `self.group_keywords` and also matches any entry in `self.specific_phrases`, `ReloadPlugin()` will be invoked.
-- If the message equals "You feel as though you are being followed..." and `self.AlertsEnabled` is true, an alert window message is posted (when available) and `StatEventHandling:AddTrack()` is called.
-- @param message The chat message to process; may be nil (nil messages are ignored).
function ChatHandler:StandardChatHandling(message)
    if message == nil then return end

    message = string.gsub(message, "\n", "")

    self.ChatEvent(self, self.Standard, message)
    self.ChatEvent(self, self.StandardInfo, { ["Message"] = message })

    if string.find(message, "<rgb=#FF9900><Prime></rgb> ") then return end

    -- Instancecontroller chat handling
    if InstanceController then InstanceController:CheckInstanceState(message) end

    -- Loot window chat handling
    if LootHandler then LootHandler:LootlockParsing(message) end

    -- Handle party change reloading
    if self:StandardKeywords(message, self.group_keywords) then
        if self:StandardKeywords(message, self.specific_phrases) then
            ReloadPlugin()
        end
    end

    -- Handle track alerts
    if message == "You feel as though you are being followed..." and self.AlertsEnabled then
        local messageWindow = EventWindows:GetAlertWindow()
        if messageWindow then
            messageWindow:Message(3, "You are being tracked!", nil, false)
        end
        StatEventHandling:AddTrack()
    end
end

function ChatHandler:StandardKeywords(message, keywords)
    for _, keyword in ipairs(keywords) do
        if string.find(message, keyword) then
            return true
        end
    end
    return false
end