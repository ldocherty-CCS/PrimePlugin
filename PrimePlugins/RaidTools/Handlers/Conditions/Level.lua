-- Level handling
function ConditionHandler:AddLevelCallback(conditionName, conditionType, conditionInfo)
    local level = tonumber(PlayerHandlerObject:GetInfo().Player_Level)
    for key, value in pairs(conditionInfo) do
        if not self.levelThresholdTables[key] then self.levelThresholdTables[key] = {}  end
        local  name = string.format("Level%s%s%s", value.Threshold or "", value.Comparator or "<", conditionName, key)
        local thresholdValue = self.compareFunctions[value.Comparator or "<"](level, tonumber(value.Threshold) or 0)
        self.levelThresholdTables[key][conditionName] = {
            ["Threshold"] = tonumber(value.Threshold) or 0,
            ["Comparator"] = value.Comparator or "<",
            ["Value"] = thresholdValue,
            ["ConditionName"] = conditionName,
            ["Name"] = name,
        }

        self.conditionTables[conditionName].StatusTable[name] = thresholdValue and 1 or 0
    end

    if self.levelCallbackCount == 0 then
        self.levelCallback = AddCallback(PlayerHandlerObject, "LevelChanged", function(args)
            local level = tonumber(args.Player_Level)

            for key, value in pairs(self.levelThresholdTables) do
                for key2, value2 in pairs(value) do
                    local checkValue = self.compareFunctions[value2.Comparator](level, value2.Threshold)

                    if checkValue ~= self.levelThresholdTables[key][key2] then
                        self.levelThresholdTables[key][key2].Value = checkValue
                        self.conditionTables[value2.ConditionName].StatusTable[self.levelThresholdTables[key][key2].Name] = checkValue and 1 or 0
                        self:CheckConditions(value2.ConditionName)
                    end
                end
            end
        end)
    end

    self.levelCallbackCount = self.levelCallbackCount + 1
end

function ConditionHandler:RemoveLevelCallback(conditionName, conditionType, conditionInfo)
    for key, value in pairs(self.levelThresholdTables) do
        for key2, value2 in pairs(value) do
            if key2 == conditionName then
                self.levelThresholdTables[key][key2] = nil
            end
        end
    end

    self.levelCallbackCount = self.levelCallbackCount - 1

    if self.levelCallbackCount == 0 and self.levelCallback then
        RemoveCallback(PlayerHandlerObject, "LevelChanged", self.levelCallback)
        self.levelCallback = nil
    end
end