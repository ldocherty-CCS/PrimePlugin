-- Morale handling
function ConditionHandler:AddMoraleCallback(conditionName, conditionType, conditionInfo)
    local moralePercentagePre = tonumber(PlayerHandlerObject:GetInfo().Player_Morale_Percentage)
    for key, value in pairs(conditionInfo) do
        if not self.moraleThresholdTables[key] then self.moraleThresholdTables[key] = {}  end
        local  name = string.format("Morale%s%s%s", value.Threshold or "", value.Comparator or "<", conditionName, key)
        local thresholdValue = self.compareFunctions[value.Comparator or "<"](moralePercentagePre, tonumber(value.Threshold) or 0)
        self.moraleThresholdTables[key][conditionName] = {
            ["Threshold"] = tonumber(value.Threshold) or 0,
            ["Comparator"] = value.Comparator or "<",
            ["Value"] = thresholdValue,
            ["ConditionName"] = conditionName,
            ["Name"] = name,
        }

        self.conditionTables[conditionName].StatusTable[name] = thresholdValue and 1 or 0
    end

    if self.moraleCallbackCount == 0 then
        self.moraleCallback = AddCallback(PlayerHandlerObject, "MoraleChanged", function(args)
            local moralePercentage = tonumber(args.Player_Morale_Percentage)

            for key, value in pairs(self.moraleThresholdTables) do
                for key2, value2 in pairs(value) do
                    local checkValue = self.compareFunctions[value2.Comparator](moralePercentage, value2.Threshold)

                    if checkValue ~= self.moraleThresholdTables[key][key2] then
                        self.moraleThresholdTables[key][key2].Value = checkValue
                        self.conditionTables[value2.ConditionName].StatusTable[self.moraleThresholdTables[key][key2].Name] = checkValue and 1 or 0
                        self:CheckConditions(value2.ConditionName)
                    end
                end
            end
        end)
    end

    self.moraleCallbackCount = self.moraleCallbackCount + 1
end

function ConditionHandler:RemoveMoraleCallback(conditionName, conditionType, conditionInfo)
    for key, value in pairs(self.moraleThresholdTables) do
        for key2, value2 in pairs(value) do
            if key2 == conditionName then
                self.moraleThresholdTables[key][key2] = nil
            end
        end
    end

    self.moraleCallbackCount = self.moraleCallbackCount - 1

    if self.moraleCallbackCount == 0 and self.moraleCallback then
        RemoveCallback(PlayerHandlerObject, "MoraleChanged", self.moraleCallback)
        self.moraleCallback = nil
    end
end