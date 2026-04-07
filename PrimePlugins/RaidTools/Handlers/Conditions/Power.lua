-- Power handling
function ConditionHandler:AddPowerCallback(conditionName, conditionType, conditionInfo)
    local powerPercentagePre = tonumber(PlayerHandlerObject:GetInfo().Player_Power_Percentage)
    for key, value in pairs(conditionInfo) do
        if not self.powerThresholdTables[key] then self.powerThresholdTables[key] = {}  end
        local  name = string.format("Power%s%s%s", value.Threshold or "", value.Comparator or "<", conditionName, key)
        local thresholdValue = self.compareFunctions[value.Comparator or "<"](powerPercentagePre, tonumber(value.Threshold) or 0)
        self.powerThresholdTables[key][conditionName] = {
            ["Threshold"] = tonumber(value.Threshold) or 0,
            ["Comparator"] = value.Comparator or "<",
            ["Value"] = thresholdValue,
            ["ConditionName"] = conditionName,
            ["Name"] = name,
        }

        self.conditionTables[conditionName].StatusTable[name] = thresholdValue and 1 or 0
    end

    if self.powerCallbackCount == 0 then
        self.powerCallback = AddCallback(PlayerHandlerObject, "PowerChanged", function(args)
            local powerPercentage = tonumber(args.Player_Power_Percentage)

            for key, value in pairs(self.powerThresholdTables) do
                for key2, value2 in pairs(value) do
                    local checkValue = self.compareFunctions[value2.Comparator](powerPercentage, value2.Threshold)

                    if checkValue ~= self.powerThresholdTables[key][key2] then
                        self.powerThresholdTables[key][key2].Value = checkValue
                        self.conditionTables[value2.ConditionName].StatusTable[self.powerThresholdTables[key][key2].Name] = checkValue and 1 or 0
                        self:CheckConditions(value2.ConditionName)
                    end
                end
            end
        end)
    end

    self.powerCallbackCount = self.powerCallbackCount + 1
end

function ConditionHandler:RemovePowerCallback(conditionName, conditionType, conditionInfo)
    for key, value in pairs(self.powerThresholdTables) do
        for key2, value2 in pairs(value) do
            if key2 == conditionName then
                self.powerThresholdTables[key][key2] = nil
            end
        end
    end

    self.powerCallbackCount = self.powerCallbackCount - 1

    if self.powerCallbackCount == 0 and self.powerCallback then
        RemoveCallback(PlayerHandlerObject, "PowerChanged", self.powerCallback)
        self.powerCallback = nil
    end
end