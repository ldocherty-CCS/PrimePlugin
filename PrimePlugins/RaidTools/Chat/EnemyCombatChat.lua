function ChatHandler:EnemyCombatHandling(message)
    --local source, _, skillName, rest = string.match(string.gsub(string.gsub(message,"<rgb=#......>(.*)</rgb>","%1"),"^%s*(.-)%s*$", "%1"),"^(.*) scored a (.*)hit with (.*) on (.*) for (.-) (.*)%.$")
    local cleanedMessage = string.gsub(string.gsub(message,"<rgb=#......>(.*)</rgb>","%1"),"^%s*(.-)%s*$", "%1")

    local source, hitType, skillName, rest = string.match(cleanedMessage,"^(.*) scored a (.*)hit with (.*) on (.*)%.$")
    if skillName == "Steadfast Barrage" then
        local messageWindow = EventWindows:GetAlertWindow()
        if messageWindow then
            messageWindow:Message(2, "Barrage from: <rgb=#FF0000>".. source .. "</rgb>", "PrimePlugins/RaidTools/Images/Tyrant.tga", false)
        end
    end
    --Bazaquezufegs tried to use Wind-lore on the DPS target dummy but it resisted the attempt.

    if skillName then
        if rest then
            local target, _ = string.match(rest,"^(.*) for (.*)$")
            if target then
                self.ChatEvent(self, self.EnemyCombat, {["SkillName"] = skillName, ["Target"] = string.gsub(target, "^[Tt]he ", ""), ["Source"] = string.gsub(source, "^[Tt]he ", ""), ["Critical"] = hitType == "critical ", ["Devastating"] = hitType == "devastating "})
            else
                self.ChatEvent(self, self.EnemyCombat, {["SkillName"] = skillName, ["Target"] = string.gsub(rest, "^[Tt]he ", ""), ["Source"] = string.gsub(source, "^[Tt]he ", ""), ["Critical"] = hitType == "critical ", ["Devastating"] = hitType == "devastating "})
            end
            return
        else
            self.ChatEvent(self, self.EnemyCombat, {["SkillName"] = skillName, ["Target"] = "", ["Critical"] = hitType == "critical ", ["Devastating"] = hitType == "devastating "})
            return
        end
    end  

    if string.find(cleanedMessage, "tried to") then
        --Rolorion tried to use Warden's Taunt on the High Sorceress but she resisted the attempt.
        --The Angmarim tried to use a melee double attack on Rolorion but he parried the attempt.

        if string.find(cleanedMessage, " but it ") then
            local Source, SkillName, Target, FailType = string.match(cleanedMessage,"^(.*) tried to use (.*) on (.*) but it (.*) the attempt.$")

            if string.find(FailType, "was immune to") then
                FailType = "immune"
            end

            if Target and Target == self.playerName then
                self.ChatEvent(self, self.EnemyCombat, {["Source"] = string.gsub(Source, "^[Tt]he ", ""), ["SkillName"] = SkillName, ["Target"] = string.gsub(Target, "^[Tt]he ", ""), ["Failed"] = true, ["FailType"] = FailType})
                return
            end
        else
            local Source, SkillName, Target, FailType = string.match(cleanedMessage,"^(.*) tried to use (.*) on (.*) but s?he (.*) the attempt.$")

            if string.find(FailType, "was immune to") then
                FailType = "immune"
            end
            
            if Target and Target == self.playerName then
                self.ChatEvent(self, self.EnemyCombat, {["Source"] = string.gsub(Source, "^[Tt]he ", ""), ["SkillName"] = SkillName, ["Target"] = string.gsub(Target, "^[Tt]he ", ""), ["Failed"] = true, ["FailType"] = FailType})
                return
            end
        end
    elseif string.find(cleanedMessage, "missed trying to use") then
        local Source, SkillName, Target = string.match(cleanedMessage, "^(.*) missed trying to use (.*) on (.*).$")

        if Target and Target == self.playerName then
            self.ChatEvent(self, self.EnemyCombat, {["Source"] = string.gsub(Source, "^[Tt]he ", ""), ["SkillName"] = SkillName, ["Target"] = string.gsub(Target, "^[Tt]he ", ""), ["Failed"] = true, ["FailType"] = "missed"})
            return
        end
    end
end