-- Combat handling
function ConditionHandler:AddCombatCallback(conditionName, conditionType, conditionInfo)
    if self.combatCallbackCount == 0 then
        self.combatCallback = AddCallback(self.player, "InCombatChanged", function()
            self:InCombatFunction()
            self:OutCombatFunction()
        end)
    end
    
    if conditionType == "Out_Of_Combat" then
        self.conditionTables[conditionName].StatusTable["Must_Be_Out_Of_Combat"] = not(self.player:IsInCombat()) and 1 or 0
        self.combatCallbackOut[conditionName] = true
    elseif conditionType == "In_Combat" then
        self.conditionTables[conditionName].StatusTable["Must_Be_In_Combat"] = self.player:IsInCombat() and 1 or 0
        self.combatCallbackIn[conditionName] = true
    end

    self.combatCallbackCount = self.combatCallbackCount + 1
end

function ConditionHandler:RemoveCombatCallback(conditionName, conditionType, conditionInfo)
    if conditionType == "Out_Of_Combat" then
        self.combatCallbackOut[conditionName] = nil
    elseif conditionType == "In_Combat" then
        self.combatCallbackIn[conditionName] = nil
    end

    self.combatCallbackCount = self.combatCallbackCount - 1

    if self.combatCallbackCount == 0 and self.combatCallback then
        RemoveCallback(self.player, "InCombatChanged", self.combatCallback)
        self.combatCallback = nil
    end
end

function ConditionHandler:InCombatFunction()
    local combatValue = self.player:IsInCombat()
    for key, value in pairs(self.combatCallbackIn) do
        if combatValue then
            self.conditionTables[key].StatusTable["Must_Be_In_Combat"] = 1
        else
            self.conditionTables[key].StatusTable["Must_Be_In_Combat"] = 0
        end
        self:CheckConditions(key)
    end
end

function ConditionHandler:OutCombatFunction()
    local combatValue = self.player:IsInCombat()
    for key, value in pairs(self.combatCallbackOut) do
        if combatValue then
            self.conditionTables[key].StatusTable["Must_Be_Out_Of_Combat"] = 0
        else
            self.conditionTables[key].StatusTable["Must_Be_Out_Of_Combat"] = 1
        end
        self:CheckConditions(key)
    end
end