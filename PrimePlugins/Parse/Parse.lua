ChatHandler = class(Turbine.Object)
function ChatHandler:Constructor(combatHandler)
    Turbine.Object.Constructor(self)

    self.combatHandler = combatHandler
    self.player = Turbine.Gameplay.LocalPlayer.GetInstance()
    self.playerName = self.player:GetName()

    self.DamageEvent = function(sender, event, args)
        if type(event)=="function" then
            event(args)
        else
            if type(event)=="table" then
                for i=1,#event do
                    if type(event[i])=="function" then
                        event[i](args)
                    end
                end
            end
        end
    end

    Turbine.Chat.Received = function(sender, args)
        if args.ChatType == Turbine.ChatType.Standard then
            local encounter, instance, tier = string.match(args.Message, "<rgb=#FF9900><Prime></rgb> <rgb=#f79000>Started encounter \"(.*)\" <(.*)> on Tier (.*) difficulty, good luck!")
            
            if encounter then
                self.combatHandler:SetEncounter(encounter, instance, tier)
            end

            local completed, _ = string.match(args.Message, "<rgb=#f79000>Completed encounter (.*) in (.*) difficulty!")
            local wiped = string.match(args.Message, "<rgb=#f79000>Wiped after (.*) difficulty.")

            if wiped or completed then
                self.combatHandler:StopEncounter(completed ~= nil)
            end
        elseif args.ChatType == Turbine.ChatType.Say then
            local cleanedMessage = ""
            local source = ""
            if string.find(args.Message, "You say, ") then
                source = self.playerName
                cleanedMessage = string.match(string.match(args.Message, "You say, '(.*)'") or "", "^'?(.*)'?$")
            elseif string.find(args.Message, "Select:IID:") then
                local name, _, mes = string.match(args.Message, "<Select:IID:.*>(.*)<\\Select> (.*) '(.*)'")
                source = name
                cleanedMessage = string.match(mes, "^'?(.*)'?$")
            else
                cleanedMessage = string.match(args.Message, "^'?(.*)'?$")
            end

            self.combatHandler:UpdateSayHistory(source, cleanedMessage)
            
            
        elseif args.ChatType == Turbine.ChatType.PlayerCombat then

            -- Remove all colour 
            local removedColours = string.gsub(string.gsub(args.Message,"<rgb=#......>(.*)</rgb>","%1"),"^%s*(.-)%s*$", "%1")

            -- Damage case
            if string.find(removedColours, "hit with") then
                local Source, HitType, SkillName, Target, Damage, damageType = string.match(removedColours,"^(.*) scored a (.*)hit with (.*) on (.*) for (.-) (.*)%.$")
                --Rolorion reflected 1,106 Fire damage to the Morale of the Training Snowman.
                --Rolorion scored a hit with Defiant Challenge Retaliation on the Training Snowman for 10,249 damage to Morale.
                --Snorpel scored a hit with Fist of the Valar on the Training Snowman for 126,779 (68,461 from 3 Mettle) Beleriand damage to Morale.
                -- MrMits scored a hit with Benediction of the Raven on the Training Snowman. buff/debuff
                -- Rotorin applied a benefit with Writ of Health on Rotorin.

        
                if Damage then
                    if string.find(damageType, "%(") then
                        
                        local Extra, Type, MP = string.match(damageType, "%((.*)%) (.*)%sdamage to (.*)$")

                        if MP ~= "Morale" and Type then return end

                        self.combatHandler:HandleDamage(tonumber(Damage:gsub(",", ""), 10), Type or "", HitType, SkillName, string.gsub(Target,"^[Tt]he ",""), Source)
                        return
                    else
                        
                        local Type, MP = string.match(damageType, "(.*)%sdamage to (.*)$")

                        if MP ~= "Morale" and Type then return end

                        self.combatHandler:HandleDamage(tonumber(Damage:gsub(",", ""), 10), Type or "", HitType, SkillName, string.gsub(Target,"^[Tt]he ",""), Source)
                        return
                    end

                end

                local Source, HitType, SkillName, Target = string.match(removedColours,"^(.*) scored a (.*)hit with (.*) on (.*)%.$")

                if SkillName then
                    self.combatHandler:HandleDamage(0, "", HitType, SkillName, string.gsub(Target,"^[Tt]he ",""), Source)
                end
                return
            elseif string.find(removedColours, "heal with ") then

                -- Rotorin applied a critical heal with Writ of Health - Tier 1 to Testobject restoring 23,187 points to Morale. other
                local Source, HitType, SkillName, Target, Healing, MPType = string.match(removedColours,"^(.*) applied a (.*)heal with (.*) to (.*) restoring (.*) points to (.*)%.$")

                if Target == self.playerName then
                    self.combatHandler:HandleHealingReceived(HitType, SkillName, tonumber(Healing:gsub(",", ""), 10), MPType, string.gsub(Source,"^[Tt]he ",""))
                end

                if Source == self.playerName then
                    self.combatHandler:HandleHealingApplied(HitType, SkillName, tonumber(Healing:gsub(",", ""), 10), MPType, string.gsub(Target,"^[Tt]he ",""))
                    return
                end

                --The Training-dummy reflected 794 points restored to the Morale of Bazaquezufegs.
            elseif string.find(removedColours, "points restored to the") then

                local Source, Amount, Target = string.match(removedColours,"^(.*) reflected (.*) points restored to the Morale of (.*)%.$")

                if Source and Target == self.playerName then
                    self.combatHandler:HandleHealingReceived("", "Reflect", tonumber(Amount:gsub(",", ""), 10), "Morale", string.gsub(Source,"^[Tt]he ",""))
                    return
                end

            elseif string.find(removedColours, "heal to ") then

                -- Writ of Health - Tier 1 applied a critical heal to Rotorin restoring 22,990 points to Morale. self
                local SkillName, HitType, Target, Healing, MPType = string.match(removedColours,"^(.*) applied a (.*)heal to (.*) restoring (.*) points to (.*)%.$")

                if Target == self.playerName then
                    self.combatHandler:HandleHealingReceived(HitType, SkillName, tonumber(Healing:gsub(",", ""), 10), MPType, self.playerName)

                    self.combatHandler:HandleHealingApplied(HitType, SkillName, tonumber(Healing:gsub(",", ""), 10), MPType, self.playerName)
                    return
                else
                end
                return
            elseif string.find(removedColours, "points of temporary Morale!") then

                local Amount = string.match(removedColours,"^You have lost (.*) points of temporary Morale!$")

                --You have lost 32 points of temporary Morale!
                self.combatHandler:AddTemporaryMorale(tonumber(Amount:gsub(",", ""), 10))

            elseif string.find(removedColours, "applied a benefit with") then
                             -- Rotorin applied a benefit with Writ of Health on Rotorin.
                local Source, SkillName, Target = string.match(removedColours,"^(.*) applied a benefit with (.*) on (.*)%.$")

                if Target == self.playerName then
                    self.combatHandler:HandleBuffSource(string.gsub(Source,"^[Tt]he ",""), SkillName, string.gsub(Target,"^[Tt]he ",""))
                end
                if Source == self.playerName then
                    self.combatHandler:HandleBuffTarget(string.gsub(Source,"^[Tt]he ",""), SkillName, string.gsub(Target,"^[Tt]he ",""))
                    return
                end
                return
            elseif string.find(removedColours, "reflected") then
                local Source, Damage, Type, Target = string.match(removedColours,"^(.*) reflected (.*) (.*) damage to the Morale of (.*)%.$")

                if Damage then
                    if Target == self.playerName then
                        self.combatHandler:HandleDamageTaken(tonumber(Damage:gsub(",", ""), 10), Type or "", "", "Reflect", string.gsub(Source,"^[Tt]he ",""), Target)
                    else
                        self.combatHandler:HandleDamage(tonumber(Damage:gsub(",", ""), 10), Type or "", "", "Reflect", string.gsub(Target,"^[Tt]he ",""), Source)
                    end
                    
                end
                return
            elseif string.find(removedColours, "dispelled") then
                local effectName, target = string.match(removedColours, "You have dispelled (.*) from (.*).")
                if effectName then
                    self.combatHandler:HandleCorruption(effectName, target)
                    return
                end
                return
            elseif string.find(removedColours, "tried to") then
                --Rolorion tried to use Warden's Taunt on the High Sorceress but she resisted the attempt.
                --The Angmarim tried to use a melee double attack on Rolorion but he parried the attempt.
                -- Rolorion tried to use Marked Target on the Errant Winds but they resisted the attempt.
                --Bazaquezufegs tried to use Induce Dazed on Umshûra the Glutton but he was immune to the attempt.

                if string.find(removedColours, " but it ") then
                    local Source, SkillName, Target, FailType = string.match(removedColours,"^(.*) tried to use (.*) on (.*) but it (.*) the attempt.$")

                    if string.find(FailType, "was immune to") then
                        FailType = "immune"
                    end

                    if Source then
                        self.combatHandler:HandleDamage(0, "", FailType, SkillName, string.gsub(Target,"^[Tt]he ",""), Source)
                        return
                    end
                elseif string.find(removedColours, " but they ") then
                    local Source, SkillName, Target, FailType = string.match(removedColours,"^(.*) tried to use (.*) on (.*) but they (.*) the attempt.$")

                    if string.find(FailType, "was immune to") then
                        FailType = "immune"
                    end

                    if Source then
                        self.combatHandler:HandleDamage(0, "", FailType, SkillName, string.gsub(Target,"^[Tt]he ",""), Source)
                        return
                    end
                else
                    local Source, SkillName, Target, FailType = string.match(removedColours,"^(.*) tried to use (.*) on (.*) but s?he (.*) the attempt.$")


                    if FailType and string.find(FailType, "was immune to") then
                        FailType = "immune"
                    end
                    
                    if Source then
                        self.combatHandler:HandleDamage(0, "", FailType, SkillName, string.gsub(Target,"^[Tt]he ",""), Source)
                        return
                    end
                end
                return
            elseif string.find(removedColours, "missed trying to use") then
                local Source, SkillName, Target = string.match(removedColours, "^(.*) missed trying to use (.*) on (.*).$")

                if Source and Source == self.playerName then
                    self.combatHandler:HandleDamageTaken(0, "", "missed", SkillName, string.gsub(Target,"^[Tt]he ",""), Source)
                    return
                end
            end
        elseif args.ChatType == Turbine.ChatType.Death then
            local removedColours = string.gsub(string.gsub(args.Message,"<rgb=#......>(.*)</rgb>","%1"),"^%s*(.-)%s*$", "%1")
            if string.find(removedColours, "defeated") then
                local Source, Target = string.match(removedColours,"^(.*) defeated (.*)%.$")

                if Source then
                    if Source == "Your mighty blow" then
                        Source = self.playerName
                    end

                    self.combatHandler:HandleKB(string.gsub(Source,"^[Tt]he ",""), string.gsub(Target,"^[Tt]he ",""))
                    return
                end
            end

            if string.find(removedColours, "freed") then
                local culprit, target, ccType = string.match(removedColours, "(.*) ha[sv]e? freed (.*) from a (.*)!")
                self.combatHandler:HandleCCBreak(string.gsub(culprit, "You", self.player:GetName()), string.gsub(target,"^[Tt]he ",""), ccType)
            elseif string.find(removedColours, "released") then
                local culprit, target = string.match(removedColours, " (.*) ha[sv]e? released (.*) from being immobilized!")
                if culprit and target then
                    self.combatHandler:HandleCCBreak(string.gsub(culprit, "You", self.player:GetName()), string.gsub(target,"^[Tt]he ",""), "root")
                end
            end

            --Your attack has broken Guldur Warg-keeper of their fear!
        elseif args.ChatType == Turbine.ChatType.EnemyCombat then
            local removedColours = string.gsub(string.gsub(args.Message,"<rgb=#......>(.*)</rgb>","%1"),"^%s*(.-)%s*$", "%1")
            -- Damage case
            if string.find(removedColours, "hit with") then
                local Source, HitType, SkillName, Target, Damage, damageType = string.match(removedColours,"^(.*) scored a (.*)hit with (.*) on (.*) for (.-) (.*)%.$")
                --Rolorion reflected 1,106 Fire damage to the Morale of the Training Snowman.
                --Rolorion scored a hit with Defiant Challenge Retaliation on the Training Snowman for 10,249 damage to Morale.
                --Snorpel scored a hit with Fist of the Valar on the Training Snowman for 126,779 (68,461 from 3 Mettle) Beleriand damage to Morale.

        
                if Damage and self.playerName == Target then
                    if string.find(damageType, "%(") then
                        
                        local Extra, Type, MP = string.match(damageType, "%((.*)%) (.*)%sdamage to (.*)$")

                        if MP ~= "Morale" and Type then return end

                        self.combatHandler:HandleDamageTaken(tonumber(Damage:gsub(",", ""), 10), Type or "", HitType, SkillName, string.gsub(Source,"^[Tt]he ",""), Target)
                    else
                        
                        local Type, MP = string.match(damageType, "(.*)%sdamage to (.*)$")

                        if MP ~= "Morale" and Type then return end

                        self.combatHandler:HandleDamageTaken(tonumber(Damage:gsub(",", ""), 10), Type or "", HitType, SkillName, string.gsub(Source,"^[Tt]he ",""), Target)
                    end

                end
                return
            elseif string.find(removedColours, "tried to") then
                --Rolorion tried to use Warden's Taunt on the High Sorceress but she resisted the attempt.
                --The Angmarim tried to use a melee double attack on Rolorion but he parried the attempt.

                if string.find(removedColours, " but it ") then
                    local Source, SkillName, Target, FailType = string.match(removedColours,"^(.*) tried to use (.*) on (.*) but it (.*) the attempt.$")

                    if string.find(FailType, "was immune to") then
                        FailType = "immune"
                    end

                    if Target and Target == self.playerName then
                        self.combatHandler:HandleDamageTaken(0, "", FailType, SkillName, string.gsub(Source,"^[Tt]he ",""), Target)
                        return
                    end
                else
                    local Source, SkillName, Target, FailType = string.match(removedColours,"^(.*) tried to use (.*) on (.*) but s?he (.*) the attempt.$")

                    if string.find(FailType, "was immune to") then
                        FailType = "immune"
                    end
                    
                    if Target and Target == self.playerName then
                        self.combatHandler:HandleDamageTaken(0, "", FailType, SkillName, string.gsub(Source,"^[Tt]he ",""), Target)
                        return
                    end
                end
            elseif string.find(removedColours, "missed trying to use") then
                local Source, SkillName, Target = string.match(removedColours, "^(.*) missed trying to use (.*) on (.*).$")

                if Target and Target == self.playerName then
                    self.combatHandler:HandleDamageTaken(0, "", "missed", SkillName, string.gsub(Source,"^[Tt]he ",""), Target)
                    return
                end
            elseif string.find(removedColours, "reflected") then
                local Source, Damage, Type, Target = string.match(removedColours,"^(.*) reflected (.*) (.*) damage to the Morale of (.*)%.$")

                if Damage then
                    if Source == self.playerName then
                        self.combatHandler:HandleDamage(tonumber(Damage:gsub(",", ""), 10), Type, "", "Reflect", string.gsub(Target,"^[Tt]he ",""), Source)
                    else
                        self.combatHandler:HandleDamageTaken(tonumber(Damage:gsub(",", ""), 10), Type, "", "Reflect", string.gsub(Source,"^[Tt]he ",""), Target)
                    end
                    return
                end
            elseif string.find(removedColours, "heal with ") then

                -- Rotorin applied a critical heal with Writ of Health - Tier 1 to Testobject restoring 23,187 points to Morale. other
                local Source, HitType, SkillName, Target, Healing, MPType = string.match(removedColours,"^(.*) applied a (.*)heal with (.*) to (.*) restoring (.*) points to (.*)%.$")

                if Target == self.playerName then
                    self.combatHandler:HandleHealingReceived(HitType, SkillName, tonumber(Healing:gsub(",", ""), 10), MPType, string.gsub(Source,"^[Tt]he ",""))
                end

                if Source == self.playerName then
                    self.combatHandler:HandleHealingApplied(HitType, SkillName, tonumber(Healing:gsub(",", ""), 10), MPType, string.gsub(Target,"^[Tt]he ",""))
                    return
                end
            end
            --ChatOutput(removedColours)
            --Rothog applied a heal with Boon of Vigour to Bazaquezufegs restoring 65,581 points to Morale.
        end
    end
end


