function Encounter:HandleHealingReceived(HitType, SkillName, Healing, Type, Source)
    
    if self.notActive then return end 
    
    table.insert(self.HealingReceivedOutput, {["Time"] = Turbine.Engine.GetGameTime() - self.CombatStartTime , ["Healing"] = Healing, ["HitType"] = HitType, ["SkillName"] = SkillName, ["Source"] = Source, ["Target"] = self.playerName, ["MPType"] = Type})
    
    if Type == "Morale" then
        self.TotalHealing = self.TotalHealing + Healing
        self.HealingHits = self.HealingHits + 1

        self.HealingReceivedHitType[HitType] = self.HealingReceivedHitType[HitType] + 1

        if not(self.HealingReceived[SkillName]) then
            self.HealingReceived[SkillName] = 0
            self.HealingRecievedSkillHits[SkillName] = 0
            self.HealingReceivedSkillHitType[SkillName] = {
                [""] = 0,
                ["critical "] = 0,
            }
        end

        self.HealingRecievedSkillHits[SkillName] = self.HealingRecievedSkillHits[SkillName] + 1
        self.HealingReceived[SkillName] = self.HealingReceived[SkillName] + Healing
        self.HealingReceivedSkillHitType[SkillName][HitType] = self.HealingReceivedSkillHitType[SkillName][HitType] + 1


        -- Target
        if not(self.HealingReceivedTotalTarget[Source]) then
            self.HealingReceivedTotalTarget[Source] = 0
            self.HealingRecievedTargetHits[Source] = 0
            self.HealingReceivedHitTypeTarget[Source] = {
                [""] = 0,
                ["critical "] = 0,
            }
            self.HealingReceivedSkillsTarget[Source] = {}
            self.HealingReceivedSkillsHitTypeTarget[Source] = {}
            self.HealingRecievedTargetSkillHits[Source] = {}
        end
        self.HealingRecievedTargetHits[Source] = self.HealingRecievedTargetHits[Source] + 1
        self.HealingReceivedTotalTarget[Source] = self.HealingReceivedTotalTarget[Source] + Healing
        self.HealingReceivedHitTypeTarget[Source][HitType] = self.HealingReceivedHitTypeTarget[Source][HitType] + 1

        if not(self.HealingReceivedSkillsTarget[Source][SkillName]) then
            self.HealingReceivedSkillsTarget[Source][SkillName] = 0
            self.HealingReceivedSkillsHitTypeTarget[Source][SkillName] = {
                [""] = 0,
                ["critical "] = 0,
            }
            self.HealingRecievedTargetSkillHits[Source][SkillName] = 0
        end

        self.HealingRecievedTargetSkillHits[Source][SkillName] = self.HealingRecievedTargetSkillHits[Source][SkillName] + 1
        self.HealingReceivedSkillsTarget[Source][SkillName] = self.HealingReceivedSkillsTarget[Source][SkillName] + Healing
        self.HealingReceivedSkillsHitTypeTarget[Source][SkillName][HitType] = self.HealingReceivedSkillsHitTypeTarget[Source][SkillName][HitType] + 1    

        if not self.HealingReceivedBreakdownMapped[self.currentCombatTime] then
            self.HealingReceivedBreakdownMapped[self.currentCombatTime] = {}
        end
    
        if not self.HealingReceivedBreakdownMapped[self.currentCombatTime][SkillName] then
            self.HealingReceivedBreakdownMapped[self.currentCombatTime][SkillName] = Healing
        else
            self.HealingReceivedBreakdownMapped[self.currentCombatTime][SkillName] = self.HealingReceivedBreakdownMapped[self.currentCombatTime][SkillName] + Healing
        end

            
        if not self.HealingReceivedBreakdownMappedTarget[self.currentCombatTime] then
            self.HealingReceivedBreakdownMappedTarget[self.currentCombatTime] = {}
        end

        if not self.HealingReceivedBreakdownMappedTarget[self.currentCombatTime][Source] then
            self.HealingReceivedBreakdownMappedTarget[self.currentCombatTime][Source] = {}
        end

        if not self.HealingReceivedBreakdownMappedTarget[self.currentCombatTime][Source][SkillName] then
            self.HealingReceivedBreakdownMappedTarget[self.currentCombatTime][Source][SkillName] = Healing
        else
            self.HealingReceivedBreakdownMappedTarget[self.currentCombatTime][Source][SkillName] = self.HealingReceivedBreakdownMappedTarget[self.currentCombatTime][Source][SkillName] + Healing
        end

    elseif Type == "Power" then
        self.PowerTotalHealing = self.PowerTotalHealing + Healing
        self.PowerHealingHits = self.PowerHealingHits + 1

        self.PowerHealingReceivedHitType[HitType] = self.PowerHealingReceivedHitType[HitType] + 1

        if not(self.PowerHealingReceived[SkillName]) then
            self.PowerHealingReceived[SkillName] = 0
            self.PowerHealingRecievedSkillHits[SkillName] = 0
            self.PowerHealingReceivedSkillHitType[SkillName] = {
                [""] = 0,
                ["critical "] = 0,
            }
        end

        self.PowerHealingRecievedSkillHits[SkillName] = self.PowerHealingRecievedSkillHits[SkillName] + 1
        self.PowerHealingReceived[SkillName] = self.PowerHealingReceived[SkillName] + Healing
        self.PowerHealingReceivedSkillHitType[SkillName][HitType] = self.PowerHealingReceivedSkillHitType[SkillName][HitType] + 1


        -- Target
        if not(self.PowerHealingReceivedTotalTarget[Source]) then
            self.PowerHealingReceivedTotalTarget[Source] = 0
            self.PowerHealingRecievedTargetHits[Source] = 0
            self.PowerHealingReceivedHitTypeTarget[Source] = {
                [""] = 0,
                ["critical "] = 0,
            }
            self.PowerHealingReceivedSkillsTarget[Source] = {}
            self.PowerHealingReceivedSkillsHitTypeTarget[Source] = {}
            self.PowerHealingRecievedTargetSkillHits[Source] = {}
        end
        self.PowerHealingRecievedTargetHits[Source] = self.PowerHealingRecievedTargetHits[Source] + 1
        self.PowerHealingReceivedTotalTarget[Source] = self.PowerHealingReceivedTotalTarget[Source] + Healing
        self.PowerHealingReceivedHitTypeTarget[Source][HitType] = self.PowerHealingReceivedHitTypeTarget[Source][HitType] + 1

        if not(self.PowerHealingReceivedSkillsTarget[Source][SkillName]) then
            self.PowerHealingReceivedSkillsTarget[Source][SkillName] = 0
            self.PowerHealingReceivedSkillsHitTypeTarget[Source][SkillName] = {
                [""] = 0,
                ["critical "] = 0,
            }
            self.PowerHealingRecievedTargetSkillHits[Source][SkillName] = 0
        end

        self.PowerHealingRecievedTargetSkillHits[Source][SkillName] = self.PowerHealingRecievedTargetSkillHits[Source][SkillName] + 1
        self.PowerHealingReceivedSkillsTarget[Source][SkillName] = self.PowerHealingReceivedSkillsTarget[Source][SkillName] + Healing
        self.PowerHealingReceivedSkillsHitTypeTarget[Source][SkillName][HitType] = self.PowerHealingReceivedSkillsHitTypeTarget[Source][SkillName][HitType] + 1    
    end
end

function Encounter:HandleHealingApplied(HitType, SkillName, Healing, Type, Target)

    if self.notActive then return end 

    table.insert(self.HealingAppliedOutput, {["Time"] = Turbine.Engine.GetGameTime() - self.CombatStartTime , ["Healing"] = Healing, ["HitType"] = HitType, ["SkillName"] = SkillName, ["Source"] = self.playerName, ["Target"] = Target, ["MPType"] = Type})

    if Type == "Morale" then

        self.TotalHealingApplied = self.TotalHealingApplied + Healing
        self.HealingHitsApplied = self.HealingHitsApplied + 1

        self.HealingReceivedHitTypeApplied[HitType] = self.HealingReceivedHitTypeApplied[HitType] + 1

        if not(self.HealingReceivedApplied[SkillName]) then
            self.HealingReceivedApplied[SkillName] = 0
            self.HealingRecievedSkillHitsApplied[SkillName] = 0
            self.HealingReceivedSkillHitTypeApplied[SkillName] = {
                [""] = 0,
                ["critical "] = 0,
            }
        end

        self.HealingRecievedSkillHitsApplied[SkillName] = self.HealingRecievedSkillHitsApplied[SkillName] + 1
        self.HealingReceivedApplied[SkillName] = self.HealingReceivedApplied[SkillName] + Healing
        self.HealingReceivedSkillHitTypeApplied[SkillName][HitType] = self.HealingReceivedSkillHitTypeApplied[SkillName][HitType] + 1


        -- Target
        if not(self.HealingReceivedTotalTargetApplied[Target]) then
            self.HealingReceivedTotalTargetApplied[Target] = 0
            self.HealingRecievedTargetHitsApplied[Target] = 0
            self.HealingReceivedHitTypeTargetApplied[Target] = {
                [""] = 0,
                ["critical "] = 0,
            }
            self.HealingReceivedSkillsTargetApplied[Target] = {}
            self.HealingReceivedSkillsHitTypeTargetApplied[Target] = {}
            self.HealingRecievedTargetSkillHitsApplied[Target] = {}
        end
        self.HealingRecievedTargetHitsApplied[Target] = self.HealingRecievedTargetHitsApplied[Target] + 1
        self.HealingReceivedTotalTargetApplied[Target] = self.HealingReceivedTotalTargetApplied[Target] + Healing
        self.HealingReceivedHitTypeTargetApplied[Target][HitType] = self.HealingReceivedHitTypeTargetApplied[Target][HitType] + 1

        if not(self.HealingReceivedSkillsTargetApplied[Target][SkillName]) then
            self.HealingReceivedSkillsTargetApplied[Target][SkillName] = 0
            self.HealingReceivedSkillsHitTypeTargetApplied[Target][SkillName] = {
                [""] = 0,
                ["critical "] = 0,
            }
            self.HealingRecievedTargetSkillHitsApplied[Target][SkillName] = 0
        end

        self.HealingRecievedTargetSkillHitsApplied[Target][SkillName] = self.HealingRecievedTargetSkillHitsApplied[Target][SkillName] + 1
        self.HealingReceivedSkillsTargetApplied[Target][SkillName] = self.HealingReceivedSkillsTargetApplied[Target][SkillName] + Healing
        self.HealingReceivedSkillsHitTypeTargetApplied[Target][SkillName][HitType] = self.HealingReceivedSkillsHitTypeTargetApplied[Target][SkillName][HitType] + 1    

        
        if not self.HealingAppliedBreakdownMapped[self.currentCombatTime] then
            self.HealingAppliedBreakdownMapped[self.currentCombatTime] = {}
        end
    
        if not self.HealingAppliedBreakdownMapped[self.currentCombatTime][SkillName] then
            self.HealingAppliedBreakdownMapped[self.currentCombatTime][SkillName] = Healing
        else
            self.HealingAppliedBreakdownMapped[self.currentCombatTime][SkillName] = self.HealingAppliedBreakdownMapped[self.currentCombatTime][SkillName] + Healing
        end

        if not self.HealingAppliedBreakdownMappedTarget[self.currentCombatTime] then
            self.HealingAppliedBreakdownMappedTarget[self.currentCombatTime] = {}
        end

        if not self.HealingAppliedBreakdownMappedTarget[self.currentCombatTime][Target] then
            self.HealingAppliedBreakdownMappedTarget[self.currentCombatTime][Target] = {}
        end

        if not self.HealingAppliedBreakdownMappedTarget[self.currentCombatTime][Target][SkillName] then
            self.HealingAppliedBreakdownMappedTarget[self.currentCombatTime][Target][SkillName] = Healing
        else
            self.HealingAppliedBreakdownMappedTarget[self.currentCombatTime][Target][SkillName] = self.HealingAppliedBreakdownMappedTarget[self.currentCombatTime][Target][SkillName] + Healing
        end

    elseif Type == "Power" then
        self.PowerTotalHealingApplied = self.PowerTotalHealingApplied + Healing
        self.PowerHealingHitsApplied = self.PowerHealingHitsApplied + 1

        self.PowerHealingReceivedHitTypeApplied[HitType] = self.PowerHealingReceivedHitTypeApplied[HitType] + 1

        if not(self.PowerHealingReceivedApplied[SkillName]) then
            self.PowerHealingReceivedApplied[SkillName] = 0
            self.PowerHealingRecievedSkillHitsApplied[SkillName] = 0
            self.PowerHealingReceivedSkillHitTypeApplied[SkillName] = {
                [""] = 0,
                ["critical "] = 0,
            }
        end

        self.PowerHealingRecievedSkillHitsApplied[SkillName] = self.PowerHealingRecievedSkillHitsApplied[SkillName] + 1
        self.PowerHealingReceivedApplied[SkillName] = self.PowerHealingReceivedApplied[SkillName] + Healing
        self.PowerHealingReceivedSkillHitTypeApplied[SkillName][HitType] = self.PowerHealingReceivedSkillHitTypeApplied[SkillName][HitType] + 1


        -- Target
        if not(self.PowerHealingReceivedTotalTargetApplied[Target]) then
            self.PowerHealingReceivedTotalTargetApplied[Target] = 0
            self.PowerHealingRecievedTargetHitsApplied[Target] = 0
            self.PowerHealingReceivedHitTypeTargetApplied[Target] = {
                [""] = 0,
                ["critical "] = 0,
            }
            self.PowerHealingReceivedSkillsTargetApplied[Target] = {}
            self.PowerHealingReceivedSkillsHitTypeTargetApplied[Target] = {}
            self.PowerHealingRecievedTargetSkillHitsApplied[Target] = {}
        end
        self.PowerHealingRecievedTargetHitsApplied[Target] = self.PowerHealingRecievedTargetHitsApplied[Target] + 1
        self.PowerHealingReceivedTotalTargetApplied[Target] = self.PowerHealingReceivedTotalTargetApplied[Target] + Healing
        self.PowerHealingReceivedHitTypeTargetApplied[Target][HitType] = self.PowerHealingReceivedHitTypeTargetApplied[Target][HitType] + 1

        if not(self.PowerHealingReceivedSkillsTargetApplied[Target][SkillName]) then
            self.PowerHealingReceivedSkillsTargetApplied[Target][SkillName] = 0
            self.PowerHealingReceivedSkillsHitTypeTargetApplied[Target][SkillName] = {
                [""] = 0,
                ["critical "] = 0,
            }
            self.PowerHealingRecievedTargetSkillHitsApplied[Target][SkillName] = 0
        end

        self.PowerHealingRecievedTargetSkillHitsApplied[Target][SkillName] = self.PowerHealingRecievedTargetSkillHitsApplied[Target][SkillName] + 1
        self.PowerHealingReceivedSkillsTargetApplied[Target][SkillName] = self.PowerHealingReceivedSkillsTargetApplied[Target][SkillName] + Healing
        self.PowerHealingReceivedSkillsHitTypeTargetApplied[Target][SkillName][HitType] = self.PowerHealingReceivedSkillsHitTypeTargetApplied[Target][SkillName][HitType] + 1    
    end
end

function Encounter:AddTemporaryMorale(Amount)

    if self.notActive then return end 

    self.TemporaryMorale = self.TemporaryMorale + Amount
end