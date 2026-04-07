function ChatHandler:PlayerCombatChatHandling(message)
    local cleanedMessage = string.gsub(string.gsub(message,"<rgb=#......>(.*)</rgb>","%1"),"^%s*(.-)%s*$", "%1")

    --if self.tools then
    --    self.tools:ParseUpdate(cleanedMessage)
    --end

    --for key, value in pairs(self.subscribers) do key:ParseUpdate(cleanedMessage) end

 
    --Fighter of Shadow applied a heal to Rogrim restoring 34,476 points to Morale.
    --Mending Verse applied a heal to Rotorin restoring 2,946 points to Morale.
    --Rotorin applied a benefit with Mending Verse on Rotorin.
    --You have dispelled Vile Fury from The Watcher.
    if string.find(cleanedMessage, "hit") then
        --local source,_,skillName,target,_ = string.match(cleanedMessage,"^(.*) scored a (.*)hit with (.*) on (.*) for (.-) (.*)%.$")
        local source, hitType, skillName, rest = string.match(cleanedMessage,"^(.*) scored a (.*)hit with (.*) on (.*)%.$")

        if skillName then
            if rest then
                local target, _ = string.match(rest,"^(.*) for (.*)$")
                if target then
                    self.ChatEvent(self, self.PlayerCombat, {["SkillName"] = skillName, ["Target"] = string.gsub(target, "^[Tt]he ", ""), ["Source"] = string.gsub(source, "^[Tt]he ", ""), ["Critical"] = hitType == "critical ", ["Devastating"] = hitType == "devastating "})
                else
                    self.ChatEvent(self, self.PlayerCombat, {["SkillName"] = skillName, ["Target"] = string.gsub(rest, "^[Tt]he ", ""), ["Source"] = string.gsub(source, "^[Tt]he ", ""), ["Critical"] = hitType == "critical ", ["Devastating"] = hitType == "devastating "})
                end
            else
                self.ChatEvent(self, self.PlayerCombat, {["SkillName"] = skillName, ["Target"] = "", ["Source"] = string.gsub(source, "^[Tt]he ", ""), ["Critical"] = hitType == "critical ", ["Devastating"] = hitType == "devastating "})
            end
            return
        end  
    elseif string.find(cleanedMessage, "heal") then
        local skillName, hitType, target, _ = string.match(cleanedMessage,"^(.*) applied a (.*)heal to (.*) restoring (.*) points to Morale%.$")
        if skillName then
            self.ChatEvent(self, self.PlayerHeal, {["SkillName"] = skillName, ["Target"] = string.gsub(target, "^[Tt]he ", ""), ["Source"] = "", ["Critical"] = hitType == "critical ", ["Devastating"] = hitType == "devastating "})
            return
        end 
        
        -- source, type, skillName, target, number
        local source, hitType, skillName, target, _ = string.match(cleanedMessage, "^(.*) applied a (.*)heal with (.*) to (.*) restoring (.*) points to Morale%.$")
        if skillName then
            self.ChatEvent(self, self.PlayerHeal, {["SkillName"] = skillName, ["Target"] = string.gsub(target, "^[Tt]he ", ""), ["Source"] = string.gsub(source, "^[Tt]he ", ""), ["Critical"] = hitType == "critical ", ["Devastating"] = hitType == "devastating "})
            return
        end
    elseif string.find(cleanedMessage, "benefit") then
        local source, hitType, skillName, target = string.match(cleanedMessage,"^(.*) applied a (.*)benefit with (.*) on (.*)%.$")
        if skillName then
            self.ChatEvent(self, self.PlayerBenefit, {["SkillName"] = skillName, ["Target"] = string.gsub(target, "^[Tt]he ", ""), ["Source"] = source, ["Critical"] = hitType == "critical ", ["Devastating"] = hitType == "devastating "})
            return
        end 
    elseif string.find(cleanedMessage, "dispelled") then
        local effectName, target = string.match(cleanedMessage, "You have dispelled (.*) from (.*).")
        if effectName then
            self.ChatEvent(self, self.PlayerDispell, {["EffectName"] = effectName, ["Target"] = string.gsub(target, "^[Tt]he ", ""), ["Source"] = self.playerName})
            return
        end
    elseif string.find(cleanedMessage, "tried to") then
        --Rolorion tried to use Warden's Taunt on the High Sorceress but she resisted the attempt.
        --The Angmarim tried to use a melee double attack on Rolorion but he parried the attempt.

        if string.find(cleanedMessage, " but it ") then
            local Source, SkillName, Target, FailType = string.match(cleanedMessage,"^(.*) tried to use (.*) on (.*) but it (.*) the attempt.$")

            if string.find(FailType, "was immune to") then
                FailType = "immune"
            end

            if Source then
                self.ChatEvent(self, self.PlayerCombat, {["SkillName"] = SkillName, ["Target"] = string.gsub(Target, "^[Tt]he ", ""), ["Failed"] = true, ["FailType"] = FailType, ["Source"] = string.gsub(Source, "^[Tt]he ", "")})
                return
            end
        else
            local Source, SkillName, Target, FailType = string.match(cleanedMessage,"^(.*) tried to use (.*) on (.*) but s?he (.*) the attempt.$")

            if FailType and string.find(FailType, "was immune to") then
                FailType = "immune"
            end
            
            if Source then
                self.ChatEvent(self, self.PlayerCombat, {["SkillName"] = SkillName, ["Target"] = string.gsub(Target, "^[Tt]he ", ""), ["Failed"] = true, ["FailType"] = FailType, ["Source"] = string.gsub(Source, "^[Tt]he ", "")})
                return
            end
        end
        return
    elseif string.find(cleanedMessage, "missed trying to use") then
        local Source, SkillName, Target = string.match(cleanedMessage, "^(.*) missed trying to use (.*) on (.*).$")

        if Source and Source == self.playerName then
            --self.combatHandler:HandleDamageTaken(0, "", "missed", SkillName, string.gsub(Target,"^[Tt]he ",""))
            return
        end
    end
end