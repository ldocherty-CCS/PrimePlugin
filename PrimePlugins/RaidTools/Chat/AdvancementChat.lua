function ChatHandler:AdvancementChatHandling(message)
    if string.find(message, "You have acquired the Class Specialization Bonus Trait:") or string.find(message, "Ihr habt diese Bonus") then
        Roles:ParseTraits(message)
    end

    --You've earned 16,908,355 XP for a total of 353,299,499 XP.

    if string.find(message, "XP") and not string.find(message, "Steed")  then
        local earned, total = string.match(message, "You've earned (.*) XP for a total of (.*) XP.")
        earned = earned:gsub(",", "")
        total = total:gsub(",", "")
        self.ChatEvent(self, self.Experience, {["Earned"] = tonumber(earned) or 0, ["Total"] = tonumber(total) or 0})
    elseif string.find(message, "EP") and not string.find(message, "Ross") then
        local earned_de, total_de = string.match(message, "Ihr habt (.*) EP erhalten und verfügt jetzt insgesamt über (.*) EP.")

        if earned_de and total_de then
            earned_de = earned_de:gsub(",", "")
            total_de = total_de:gsub(",", "")
            self.ChatEvent(self, self.Experience, {["Earned"] = tonumber(earned_de) or 0, ["Total"] = tonumber(total_de) or 0})
        end
        
    end
end