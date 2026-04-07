function Encounter:HandleCorruption(name, target)

    if self.notActive then return end 

    if not(self.CorruptionBreakdown[name]) then
        self.CorruptionBreakdown[name] = 0
    end

    self.CorruptionTotal = self.CorruptionTotal + 1

    self.CorruptionBreakdown[name] = self.CorruptionBreakdown[name] + 1

    -- Corruptoin -> target
    if not(self.CorruptionTargetBreakdown[name]) then
        self.CorruptionTargetBreakdown[name] = {}
    end

    if not(self.CorruptionsTargetTotal[target]) then
        self.CorruptionsTargetTotal[target] = 0
    end

    self.CorruptionsTargetTotal[target] = self.CorruptionsTargetTotal[target] + 1

    if not(self.CorruptionTargetBreakdown[name][target]) then
        self.CorruptionTargetBreakdown[name][target] = 0
    end

    self.CorruptionTargetBreakdown[name][target] = self.CorruptionTargetBreakdown[name][target] + 1


    -- Target -> corrutpion
    if not(self.TargetCorruptionBreakdown[target]) then
        self.TargetCorruptionBreakdown[target] = {}
    end

    if not(self.TargetCorruptionBreakdown[target][name]) then
        self.TargetCorruptionBreakdown[target][name] = 0
    end

    self.TargetCorruptionBreakdown[target][name] = self.TargetCorruptionBreakdown[target][name] + 1
end

function Encounter:UpdateKB(Source, Target)

    if self.notActive then return end 

    if not(self.KillingBlows[Source]) then
        self.KillingBlows[Source] = {}
        self.TotalKillingBlows[Source] = 0
    end

    self.TotalKillingBlows[Source] = self.TotalKillingBlows[Source] + 1

    if not(self.KillingBlows[Source][Target]) then
        self.KillingBlows[Source][Target] = 0
    end

    self.KillingBlows[Source][Target] = self.KillingBlows[Source][Target] + 1

    if not(self.Kills[Target]) then
        self.Kills[Target] = 0
    end

    self.Kills[Target] = self.Kills[Target] + 1

    
    if not self.KillBreakdown[self.currentCombatTime] then
        self.KillBreakdown[self.currentCombatTime] = {}
    end

    table.insert(self.KillBreakdown[self.currentCombatTime], {["Killer"] = Source, ["Killed"] = Target})
end

function Encounter:HandleSkillUse(skillname)

    if self.notActive then return end 

    if self.player:IsInCombat() then
        if not self.SkillsMapped[skillname] then
            self.SkillsMapped[skillname] = {}
        end

        table.insert(self.SkillsMapped[skillname], Turbine.Engine.GetGameTime() - self.CombatStartTime)
    end
end

function Encounter:HandleCCBreak(Culprit, Target, CCType)

    if self.notActive then return end 

    if not self.CCCauseTable[Culprit] then
        self.CCCauseTable[Culprit] = 0
    end
    self.CCCauseTable[Culprit] = self.CCCauseTable[Culprit] + 1

    if not self.CCCauseTargetTable[Culprit] then
        self.CCCauseTargetTable[Culprit] = {}
    end
    if not self.CCCauseTargetTable[Culprit][Target] then
        self.CCCauseTargetTable[Culprit][Target] = 0
    end
    self.CCCauseTargetTable[Culprit][Target] = self.CCCauseTargetTable[Culprit][Target] + 1

    if not self.CCTargetTable[Target] then
        self.CCTargetTable[Target] = 0
    end
    self.CCTargetTable[Target] = self.CCTargetTable[Target] + 1

    if not self.CCTargetCauseTable[Target] then
        self.CCTargetCauseTable[Target] = {}
    end
    if not self.CCTargetCauseTable[Target][Culprit] then
        self.CCTargetCauseTable[Target][Culprit] = 0
    end
    self.CCTargetCauseTable[Target][Culprit] = self.CCTargetCauseTable[Target][Culprit] + 1
end

function Encounter:HandleClassResource(Resource)
    self.ResourceOutput[Turbine.Engine.GetGameTime() - self.CombatStartTime] = Resource
end

function Encounter:UpdateSayHistory(Source, Message)

    if self.notActive then return end 

    table.insert(self.SayOutput, {["Time"] = Turbine.Engine.GetGameTime() - self.CombatStartTime,  ["Source"] = Source, ["Message"] = Message})
end