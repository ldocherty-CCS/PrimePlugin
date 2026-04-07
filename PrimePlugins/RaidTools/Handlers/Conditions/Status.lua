-- Status handling
function ConditionHandler:AddStatusCallback(conditionName, conditionType, conditionInfo)
    if not self.statusData[conditionName] then self.statusData[conditionName] = {} end
    for key, value in pairs(conditionInfo) do
        if not self.statusData[key] then self.statusData[key] = {} end
        self.statusData[key][conditionName] = true
    end

    if self.statusCallbackCount == 0 then
        self.statusAddedCallback = AddCallback(PlayerHandlerObject, "CategoryAdded", function(args)
            if self.statusData[args.Type] then
                for key, _ in pairs(self.statusData[args.Type]) do
                    self.conditionTables[key].StatusTable[string.format("CategoryStatus%s", args.Type)] = 1
                    self:CheckConditions(key)
                end
            end
        end)

        self.statusRemovedCallback = AddCallback(PlayerHandlerObject, "CategoryRemoved", function(args)
            if self.statusData[args.Type] then
                for key, _ in pairs(self.statusData[args.Type]) do
                    self.conditionTables[key].StatusTable[string.format("CategoryStatus%s", args.Type)] = 0
                    self:CheckConditions(key)
                end
            end
        end)
    end

    self.statusCallbackCount = self.statusCallbackCount + 1
end

function ConditionHandler:RemoveStatusCallback(conditionName, conditionType, conditionInfo)
    for key, value in pairs(self.statusData) do
        for key2, value2 in pairs(value) do
            if key2 == conditionName then
                self.statusData[key][key2] = nil
            end
        end
    end

    self.statusCallbackCount = self.statusCallbackCount - 1

    if self.statusCallbackCount == 0 then
        if self.statusAddedCallback then
            RemoveCallback(PlayerHandler, "CategoryAdded", self.statusAddedCallback)
            self.statusAddedCallback = nil
        end

        if self.statusRemovedCallback then
            RemoveCallback(PlayerHandler, "CategoryRemoved", self.statusRemovedCallback)
            self.statusRemovedCallback = nil
        end
    end
end
