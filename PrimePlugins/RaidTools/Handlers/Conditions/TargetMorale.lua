-- Morale handling
function ConditionHandler:AddTargetMoraleCallback(conditionName, conditionType, conditionInfo)
    for key, value in pairs(conditionInfo) do
        if not self.moraleTargetThresholdTables[key] then self.moraleTargetThresholdTables[key] = {}  end
        local  name = string.format("TargetMorale%s%s%s", value.Threshold or "", value.Comparator or "<", conditionName, key)
        self.moraleTargetThresholdTables[key][conditionName] = {
            ["Threshold"] = tonumber(value.Threshold) or 0,
            ["Comparator"] = value.Comparator or "<",
            ["Value"] = 0,
            ["ConditionName"] = conditionName,
            ["Name"] = name,
        }

        self.conditionTables[conditionName].StatusTable[name] = 0
    end

    if self.targetMoraleCallbackCount == 0 then
        self.targetMoraleCallback = TargetHandlerObject:AddHealthCallback(function(args)
            if self.targetMaxMorale then
                local moralePercentage = args.Morale / self.targetMaxMorale * 100

                self:TargetMoraleCheck(moralePercentage)
            end
        end)

        self.targetInfoTargetMoraleCallback = TargetHandlerObject:AddTargetInfoCallback(function(args)
            if args and args.MaxMorale then
                self.targetMaxMorale = args.MaxMorale
                self:TargetMoraleCheck(args.Morale / args.MaxMorale * 100)
            else
                self.targetMaxMorale = -1

                for key, value in pairs(self.moraleTargetThresholdTables) do
                    for key2, value2 in pairs(value) do
                        self.conditionTables[value2.ConditionName].StatusTable[self.moraleTargetThresholdTables[key][key2].Name] = 0
                    end
                end
            end
        end)
    end

    self.moraleCallbackCount = self.moraleCallbackCount + 1
end

function ConditionHandler:TargetMoraleCheck(moralePercentage)
    for key, value in pairs(self.moraleTargetThresholdTables) do
        for key2, value2 in pairs(value) do
            local checkValue = self.compareFunctions[value2.Comparator](moralePercentage, value2.Threshold)

            if checkValue ~= self.moraleTargetThresholdTables[key][key2] then
                self.moraleTargetThresholdTables[key][key2].Value = checkValue
                self.conditionTables[value2.ConditionName].StatusTable[self.moraleTargetThresholdTables[key][key2].Name] = checkValue and 1 or 0
                self:CheckConditions(value2.ConditionName)
            end
        end
    end
end

function ConditionHandler:RemoveTargetMoraleCallback(conditionName, conditionType, conditionInfo)
    for key, value in pairs(self.moraleTargetThresholdTables) do
        for key2, value2 in pairs(value) do
            if key2 == conditionName then
                self.moraleTargetThresholdTables[key][key2] = nil
            end
        end
    end

    self.moraleCallbackCount = self.moraleCallbackCount - 1

    if self.targetMoraleCallbackCount == 0 and self.targetMoraleCallback then
        TargetHandlerObject:RemoveHealthCallback(self.targetMoraleCallback)
        self.targetMoraleCallback = nil

        if self.targetInfoTargetMoraleCallback then
            TargetHandlerObject:RemoveTargetInfoCallback(self.targetInfoTargetMoraleCallback)
            self.targetInfoTargetMoraleCallback = nil
        end
    end
end