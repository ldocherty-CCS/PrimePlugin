function ConditionHandler:CheckConditions(conditionName)
    if conditionName then
        self.conditionsToBeChecked[conditionName] = true
    end

    if not self.checking then
        self.checking = true
        AddCallback(Updater, "ExecuteUpdate", self.checkCallback)
    end
end

-- Class handling
function ConditionHandler:HandleClassConditions(conditionName, conditionType, conditionInfo)
    local getClassName = ClassObjectToNameLUT[self.player:GetClass()]

    if not getClassName then
        ThrowException("Invalid class object passed to conditionhandler")
    end

    if conditionInfo["Class_Match"][getClassName] then
        if not self.conditionTables[conditionName].StatusTable["Class"] then self.conditionTables[conditionName].StatusTable["Class"] = 0 end
        self.conditionTables[conditionName].StatusTable["Class"] = self.conditionTables[conditionName].StatusTable["Class"] + 1
    end
end

-- Race handling
function ConditionHandler:HandleRaceConditions(conditionName, conditionType, conditionInfo)
    local getRaceName = self.raceObjectsToName[self.player:GetRace()]

    if not getRaceName then
        ThrowException("Invalid race object passed to conditionhandler")
    end

    if conditionInfo[getRaceName] then
        if not self.conditionTables[conditionName].StatusTable["Race"] then self.conditionTables[conditionName].StatusTable["Race"] = 0 end
        self.conditionTables[conditionName].StatusTable["Race"] = self.conditionTables[conditionName].StatusTable["Race"] + 1
    end
end

-- Role handling
function ConditionHandler:HandleRoleConditions(conditionName, conditionType, conditionInfo)
    local roleString = Roles:GetRoleText()

    if not roleString then
        ThrowException("Invalid role object passed to conditionhandler")
    end

    if conditionInfo[roleString] then
        self.conditionTables[conditionName].StatusTable["Role"] = 1
    end
end

-- Role handling
function ConditionHandler:HandleLineConditions(conditionName, conditionType, conditionInfo)
    local lineString = Roles:GetLineText()

    if not lineString then
        ThrowException("Invalid line object passed to conditionhandler")
    end

    if conditionInfo[lineString] then
        self.conditionTables[conditionName].StatusTable["Line"] = 1
    end
end