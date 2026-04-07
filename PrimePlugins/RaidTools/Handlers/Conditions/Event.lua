-- Event handling
function ConditionHandler:AddEventCallback(conditionName, conditionType, conditionInfo)
    for key, value in pairs(conditionInfo) do
        local tableName = string.format("EvenTrigger|%s", value.Variable_Name)
        self.conditionTables[conditionName].SkillValue[tableName] = value.Not_Applied

        if value.Not_Applied then
            self.conditionTables[conditionName].StatusTable[tableName] = 1
        else
            self.conditionTables[conditionName].StatusTable[tableName] = 0
        end
    
        if not self.eventItemTable[key] then
            self.eventItemTable[key] = {}
        end
    
        if not self.eventItemTable[key][conditionName] then
            self.eventItemTable[key][conditionName] = {}
        end
    
        self.eventItemTable[key][conditionName][tableName] = value.Timer 
    end

    if self.eventCallbackCount == 0 then
        self.eventTriggerCallbacks = AddCallback(self, "EventTrigger", 
        function(event)
            local value = self.eventItemTable[event]
            if value then
                for conditionTableName, conditionNameTable in pairs(value) do
                    if self.eventArgsConditionName[event] == conditionTableName and conditionNameTable then
                        for tName, eventDataTableTime in pairs(conditionNameTable) do
                            if self.conditionTables[conditionTableName].SkillValue[tName] then
                                self.conditionTables[conditionTableName].StatusTable[tName] = 0
                            else
                                self.conditionTables[conditionTableName].StatusTable[tName] = 1
                            end

                            local timer = 0
                            if eventDataTableTime == true then
                                timer = tonumber(self.eventArgs[event].Timer) or 0
                            else
                                timer = eventDataTableTime
                            end
                            self.conditionTables[conditionTableName].EventItems[tName] = Turbine.Engine.GetGameTime() +  timer

                            if self.updateCount == 0 then
                                AddCallback(Updater, "ExecuteUpdate", self.updateCallback)
                            end
                            self.updateCount = self.updateCount + 1

                            self:CheckConditions(conditionTableName)
                        end
                    end
                end
            end
        end)
    end

    self.eventCallbackCount = self.eventCallbackCount + 1
    self:CheckConditions(conditionName)
end

function ConditionHandler:RemoveEventCallback(conditionName, conditionType, conditionInfo)
    for key, value in pairs(self.eventItemTable) do
        for key2, value2 in pairs(value) do
            if key2 == conditionName then
                self.eventItemTable[key][key2] = nil
            end
        end
    end

    self.eventCallbackCount = self.eventCallbackCount - 1

    if self.eventCallbackCount == 0 and self.eventTriggerCallbacks then
        RemoveCallback(self, "EventTrigger", self.eventTriggerCallbacks)
        self.eventTriggerCallbacks = nil
    end
end