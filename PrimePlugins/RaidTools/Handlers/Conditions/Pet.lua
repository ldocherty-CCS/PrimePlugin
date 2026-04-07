-- Mount handling
function ConditionHandler:AddPetCallback(conditionName, conditionType, conditionInfo)

    if self.petCallbackCount == 0 then
        self.petCallbackFunction = AddCallback(self.player, "PetChanged", function()
            self:PetFunction()
            self:NonPetFunction()
        end)
    end
    
    if conditionType == "No Pet Summoned" then
        self.conditionTables[conditionName].StatusTable["No Pet Summoned"] = not(self.player:GetPet()) and 1 or 0
        self.nonPetCallback[conditionName] = true
    elseif conditionType == "Pet Summoned" then
        self.conditionTables[conditionName].StatusTable["Pet Summoned"] = self.player:GetPet() and 1 or 0
        self.petCallback[conditionName] = true
    end

    self.petCallbackCount = self.petCallbackCount + 1
end

function ConditionHandler:RemovePetCallback(conditionName, conditionType, conditionInfo)
    if conditionType == "No Pet Summoned" then
        self.nonPetCallback[conditionName] = nil
    elseif conditionType == "Pet Summoned" then
        self.petCallback[conditionName] = nil
    end

    self.petCallbackCount = self.petCallbackCount - 1

    if self.petCallbackCount == 0 and self.petCallbackFunction then
        RemoveCallback(self.player, "PetChanged", self.petCallbackFunction)
        self.petCallbackFunction = nil
    end
end

function ConditionHandler:PetFunction()
    local combatValue = self.player:GetPet()
    for key, value in pairs(self.petCallback) do
        if combatValue then
            self.conditionTables[key].StatusTable["Pet Summoned"] = 1
        else
            self.conditionTables[key].StatusTable["Pet Summoned"] = 0
        end
        self:CheckConditions(key)
    end
end

function ConditionHandler:NonPetFunction()
    local combatValue = self.player:GetPet()
    for key, value in pairs(self.nonPetCallback) do
        if combatValue then
            self.conditionTables[key].StatusTable["No Pet Summoned"] = 0
        else
            self.conditionTables[key].StatusTable["No Pet Summoned"] = 1
        end
        self:CheckConditions(key)
    end
end