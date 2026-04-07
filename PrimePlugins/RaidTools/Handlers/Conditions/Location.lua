-- Location handling
function ConditionHandler:AddLocationCallback(conditionName, conditionType, conditionInfo)
    for key, value in pairs(conditionInfo) do
        if not self.locationTables[key] then self.locationTables[key] = {}  end
        self.locationTables[key][conditionName] = true
    end

    if self.locationCallbackCount == 0 then
        self.locationCallback = AddCallback(LocationHandler, "Location", function(args)
            local result = self.locationTables[args.Location]
            if result then
                for key, value in pairs(result) do
                    if self.locationTables[args.Location][key] then
                        self.conditionTables[key].StatusTable["Location"] = 1
                        self:CheckConditions(key)
                    else
                        self.conditionTables[key].StatusTable["Location"] = 0
                        self:CheckConditions(key)
                    end
                end

            end

        end)
    end

    self.locationCallbackCount = self.locationCallbackCount + 1

    self.conditionTables[conditionName].StatusTable["Location"] = self.locationTables[LocationHandler:GetCurrentLocation()] and self.locationTables[LocationHandler:GetCurrentLocation()][conditionName] and 1 or 0
end

function ConditionHandler:RemoveLocationCallback(conditionName, conditionType, conditionInfo)
    self.locationCallbackCount = self.locationCallbackCount - 1

    if self.locationCallbackCount == 0 and self.locationCallback then
        RemoveCallback(LocationHandler, "Location", self.locationCallback)
        self.locationCallback = nil
    end
end