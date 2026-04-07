-- Event Variable handling
function ConditionHandler:AddEventVariableCallback(conditionName, conditionType, conditionInfo)
    for key, value in pairs(conditionInfo) do
        local tableName = string.format("EvenVariable|%s", key)
    
        if not self.eventVariableTable[key] then
            self.eventVariableTable[key] = {}
        end
    
        if not self.eventVariableTable[key][conditionName] then
            self.eventVariableTable[key][conditionName] = {}
        end
    
        self.eventVariableTable[key][conditionName][tableName] = 
        {
            ["Value"] = value.Variable_Value and 1 or 0,
            ["Variable"] = value.Variable_Name,
        }
    end

    if self.eventVariableCallbackCount == 0 then
        self.eventVariableTriggerCallbacks = AddCallback(self, "EventTrigger", 
        function(event)
            local value = self.eventVariableTable[event]
            if value then
                for conditionTableName, conditionNameTable in pairs(value) do
                    if conditionNameTable then
                        for tName, eventTableVariable in pairs(conditionNameTable) do
                            self.conditionTables[conditionTableName].StatusTable[tName] = eventTableVariable.Value
                            self:CheckConditions(conditionName)
                        end
                    end
                end
            end
        end)
    end

    self.eventVariableCallbackCount = self.eventVariableCallbackCount + 1
    self:CheckConditions(conditionName)
end

function ConditionHandler:RemoveEventVariableCallback(conditionName, conditionType, conditionInfo)
    for key, value in pairs(self.eventVariableTable) do
        for key2, value2 in pairs(value) do
            if key2 == conditionName then
                self.eventVariableTable[key][key2] = nil
            end
        end
    end

    self.eventVariableCallbackCount = self.eventVariableCallbackCount - 1

    if self.eventVariableCallbackCount == 0 and self.eventVariableTriggerCallbacks then
        RemoveCallback(self, "EventTrigger", self.eventVariableTriggerCallbacks)
        self.eventVariableTriggerCallbacks = nil
    end
end