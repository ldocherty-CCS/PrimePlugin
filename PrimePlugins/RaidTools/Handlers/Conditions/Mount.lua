-- Mount handling
function ConditionHandler:AddMountCallback(conditionName, conditionType, conditionInfo)

    if self.mountedCallbackCount == 0 then
        self.mountCallback = AddCallback(self.player, "MountChanged", function()
            self:MountedFunction()
            self:NonMountedFunction()
        end)
    end
    
    if conditionType == "Not_Mounted" then
        self.conditionTables[conditionName].StatusTable["Not_Mounted"] = not(self.player:GetMount()) and 1 or 0
        self.nonMountedCallback[conditionName] = true
    elseif conditionType == "Mounted" then
        self.conditionTables[conditionName].StatusTable["Mounted"] = self.player:GetMount() and 1 or 0
        self.mountedCallback[conditionName] = true
    end

    self.mountedCallbackCount = self.mountedCallbackCount + 1
end

function ConditionHandler:RemoveMountCallback(conditionName, conditionType, conditionInfo)
    if conditionType == "Not_Mounted" then
        self.nonMountedCallback[conditionName] = nil
    elseif conditionType == "Mounted" then
        self.mountedCallback[conditionName] = nil
    end

    self.mountedCallbackCount = self.mountedCallbackCount - 1

    if self.mountedCallbackCount == 0 and self.mountCallback then
        RemoveCallback(self.player, "MountChanged", self.mountCallback)
        self.mountCallback = nil
    end
end

function ConditionHandler:MountedFunction()
    local combatValue = self.player:GetMount()
    for key, value in pairs(self.mountedCallback) do
        if combatValue then
            self.conditionTables[key].StatusTable["Mounted"] = 1
        else
            self.conditionTables[key].StatusTable["Mounted"] = 0
        end
        self:CheckConditions(key)
    end
end

function ConditionHandler:NonMountedFunction()
    local combatValue = self.player:GetMount()
    for key, value in pairs(self.nonMountedCallback) do
        if combatValue then
            self.conditionTables[key].StatusTable["Not_Mounted"] = 0
        else
            self.conditionTables[key].StatusTable["Not_Mounted"] = 1
        end
        self:CheckConditions(key)
    end
end