-- Fight handling
function ConditionHandler:AddFightCallback(conditionName, conditionType, conditionInfo)
    for key, value in pairs(conditionInfo) do

        if not self.fightData[value.Boss_Name] then self.fightData[value.Boss_Name] = {} end

        self.fightData[value.Boss_Name][conditionName] = value 
    end


    if self.fightCallbackCount == 0 then
        self.fightEventStartCallbacks = AddCallback(InstanceController, "FightEventStart", function(args)
            if self.fightData[args.Boss_Name] then
                for key, value in pairs(self.fightData[args.Boss_Name]) do
                    if value.Boss_Name == args.Boss_Name and (value.Tier_Info == true or tostring(value.Tier_Info) == args.Boss_Tier) then
                        self.conditionTables[key].StatusTable[string.format("Fight%s%s", value.Boss_Name, tostring(value.Tier_Info))] = 1
                        self:CheckConditions(key)
                    end
                end
            end
        end)

        self.fightEventEndCallbacks = AddCallback(InstanceController, "FightEventEnd", function(args)
            if self.fightData[args.Boss_Name] then
                for key, value in pairs(self.fightData[args.Boss_Name]) do
                    if value.Boss_Name == args.Boss_Name and (value.Tier_Info == true or tostring(value.Tier_Info) == args.Boss_Tier) then
                        self.conditionTables[key].StatusTable[string.format("Fight%s%s", value.Boss_Name, tostring(value.Tier_Info))] = 0
                        self:CheckConditions(key)
                    end
                end
            end
        end)
    end
    self.fightCallbackCount = self.fightCallbackCount + 1
end

function ConditionHandler:RemoveFightCallback(conditionName, conditionType, conditionInfo)

    for key, value in pairs(self.fightData) do
        for key2, value2 in pairs(value) do
            if key2 == conditionName then
                self.fightData[key][key2] = nil
            end
        end
    end

    self.fightCallbackCount = self.fightCallbackCount - 1

    if self.fightCallbackCount == 0 and self.fightEventStartCallbacks then
        if self.fightEventStartCallbacks then
            RemoveCallback(InstanceController, "FightEventStart", self.fightEventStartCallbacks)
            self.fightEventStartCallbacks = nil
        end

        if self.fightEventEndCallbacks then
            RemoveCallback(InstanceController, "FightEventEnd", self.fightEventEndCallbacks)
            self.fightEventEndCallbacks = nil
        end

    end
end