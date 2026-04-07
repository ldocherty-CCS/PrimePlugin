-- Loot handling
function ConditionHandler:AddLootCallback(conditionName, conditionType, conditionInfo)
    for key, value in pairs(conditionInfo) do

        if not self.lockTable[key] then self.lockTable[key] = {} end

        self.lockTable[key][conditionName] = value.Not_Applied

        local lootValue = LootHandler:GetLockStatus(key)

        if not lootValue then
            lootValue = false
        else
            lootValue = (tonumber(lootValue) or 0) <= 0
        end

        --true is used | false is available or not detected

        self.conditionTables[conditionName].StatusTable[string.format("Lock%s", key)] = lootValue and value.Not_Applied and 1 or not lootValue and not value.Not_Applied and 1 or 0
    end

    if self.lockCallbackCount == 0 then
        self.lootCallback = AddCallback(LootHandler, "LootLockChanged", function(args)
            if self.lockTable[args.Token] then
                local lootValue = LootHandler:GetLockStatus(args.Token)
                if not lootValue then
                    lootValue = false
                else
                    lootValue = (tonumber(lootValue) or 0) <= 0
                end



                for key, value in pairs(self.lockTable[args.Token]) do
                    self.conditionTables[key].StatusTable[string.format("Lock%s", args.Token)] = lootValue and value and 1 or not lootValue and not value and 1 or 0
                    self:CheckConditions(key)
                end
            end
        end)
    end

    self.lockCallbackCount = self.lockCallbackCount + 1
end

function ConditionHandler:RemoveLootCallback(conditionName, conditionType, conditionInfo)
    for key, value in pairs(self.lockTable) do
        for key2, value2 in pairs(value) do
            if key2 == conditionName then
                self.lockTable[key][key2] = nil
            end
        end
    end

    self.lockCallbackCount = self.lockCallbackCount - 1

    if self.lockCallbackCount == 0 and self.lootCallback then
        RemoveCallback(LootHandler, "LootLockChanged", self.lootCallback)
        self.lootCallback = nil
    end
end