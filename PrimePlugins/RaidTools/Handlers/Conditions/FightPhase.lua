-- Fight Phase handling
function ConditionHandler:AddFightPhaseCallback(conditionName, conditionType, conditionInfo)
    for key, value in pairs(conditionInfo) do

        if not self.fightPhaseData[value.Boss_Name] then self.fightPhaseData[value.Boss_Name] = {} end

        self.fightPhaseData[value.Boss_Name][conditionName] = value 
    end


    if self.fightPhaseCallbackCount == 0 then
        self.fightEventPhaseCallbacks = AddCallback(InstanceController, "FightEventPhase", function(args)
            if self.fightPhaseData[args.Boss_Name] then
                for key, value in pairs(self.fightPhaseData[args.Boss_Name]) do
                    if value.Boss_Name == args.Boss_Name and (value.Tier_Info == true or tostring(value.Tier_Info) == args.Boss_Tier) then
                        if value.Phase == args.Phase then
                            self.conditionTables[key].StatusTable[string.format("FightPhase%s%s", value.Boss_Name, tostring(value.Tier_Info))] = 1
                        else
                            self.conditionTables[key].StatusTable[string.format("FightPhase%s%s", value.Boss_Name, tostring(value.Tier_Info))] = 0
                        end
                        self:CheckConditions(key)
                    end
                end
            end
        end)

        self.fightEventEndPhaseCallbacks = AddCallback(InstanceController, "FightEventEnd", function(args)
            if self.fightPhaseData[args.Boss_Name] then
                for key, value in pairs(self.fightPhaseData[args.Boss_Name]) do
                    if value.Boss_Name == args.Boss_Name and (value.Tier_Info == true or tostring(value.Tier_Info) == args.Boss_Tier) then
                        self.conditionTables[key].StatusTable[string.format("FightPhase%s%s", value.Boss_Name, tostring(value.Tier_Info))] = 0
                        self:CheckConditions(key)
                    end
                end
            end
        end)
    end
    self.fightPhaseCallbackCount = self.fightPhaseCallbackCount + 1
end

function ConditionHandler:RemoveFightPhaseCallback(conditionName, conditionType, conditionInfo)

    for key, value in pairs(self.fightPhaseData) do
        for key2, value2 in pairs(value) do
            if key2 == conditionName then
                self.fightPhaseData[key][key2] = nil
            end
        end
    end

    self.fightPhaseCallbackCount = self.fightPhaseCallbackCount - 1

    if self.fightPhaseCallbackCount == 0 and self.fightEventPhaseCallbacks then
        if self.fightEventPhaseCallbacks then
            RemoveCallback(InstanceController, "FightEventPhase", self.fightEventPhaseCallbacks)
            self.fightEventPhaseCallbacks = nil
        end

        if self.fightEventEndPhaseCallbacks then
            RemoveCallback(InstanceController, "FightEventEnd", self.fightEventEndPhaseCallbacks)
            self.fightEventEndPhaseCallbacks = nil
        end

    end
end