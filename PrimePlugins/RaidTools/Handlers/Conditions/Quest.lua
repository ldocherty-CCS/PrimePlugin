-- Quest handling
function ConditionHandler:AddQuestCallback(conditionName, conditionType, conditionInfo)
    for key, value in pairs(conditionInfo) do

        if not self.questTable[key] then self.questTable[key] = {} end

        self.questTable[key][conditionName] = value.Not_Applied

        local lootValue = QuestHandlerObject:IsAcceptedQuest(key)

        --true is used | false is available or not detected

        self.conditionTables[conditionName].StatusTable[string.format("Quest%s", key)] = lootValue and value.Not_Applied and 1 or not lootValue and not value.Not_Applied and 1 or 0
    end

    if self.questCallbackCount == 0 then
        self.acceptedCallback = AddCallback(QuestHandlerObject, "QuestAccepted", function(args)
            if self.questTable[args.Name] then

                for key, value in pairs(self.questTable[args.Name]) do
                    self.conditionTables[key].StatusTable[string.format("Quest%s", args.Name)] = not value and 1 or 0
                    self:CheckConditions(key)
                end
            end
        end)

        self.failedCallback = AddCallback(QuestHandlerObject, "QuestFailed", function(args)
            if self.questTable[args.Name] then

                for key, value in pairs(self.questTable[args.Name]) do
                    self.conditionTables[key].StatusTable[string.format("Quest%s", args.Name)] =  value and 1 or 0
                    self:CheckConditions(key)
                end
            end
        end)

        self.completedCallback = AddCallback(QuestHandlerObject, "QuestCompleted", function(args)
            if self.questTable[args.Name] then

                for key, value in pairs(self.questTable[args.Name]) do
                    self.conditionTables[key].StatusTable[string.format("Quest%s", args.Name)] = value and 1 or 0
                    self:CheckConditions(key)
                end
            end
        end)
    end

    self.questCallbackCount = self.questCallbackCount + 1
end

function ConditionHandler:RemoveQuestCallback(conditionName, conditionType, conditionInfo)
    for key, value in pairs(self.questTable) do
        for key2, value2 in pairs(value) do
            if key2 == conditionName then
                self.questTable[key][key2] = nil
            end
        end
    end

    self.questCallbackCount = self.questCallbackCount - 1

    if self.questCallbackCount == 0 then
        if self.acceptedCallback then
            RemoveCallback(QuestHandlerObject, "QuestAccepted", self.acceptedCallback)
            self.acceptedCallback = nil
        end

        if self.failedCallback then
            RemoveCallback(QuestHandlerObject, "QuestFailed", self.failedCallback)
            self.failedCallback = nil
        end

        if self.completedCallback then
            RemoveCallback(QuestHandlerObject, "QuestCompleted", self.completedCallback)
            self.completedCallback = nil
        end
    end
end