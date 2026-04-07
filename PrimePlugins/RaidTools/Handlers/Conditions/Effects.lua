-- Effect handling
function ConditionHandler:AddEffectCallbacks(conditionName, conditionType, conditionInfo)
    for key, value in pairs(conditionInfo) do
        self.conditionTables[conditionName].ApplicationTable[string.format("Effects%s", key)] = value.Applications
        if value.Not_Applied == true then
            self.conditionTables[conditionName].StatusTable[string.format("Effects%s", key)] = 1
        else
            self.conditionTables[conditionName].StatusTable[string.format("Effects%s", key)] = 0
        end

        if not self.effectTables[key] then
            self.effectTables[key] = {}
        end

        self.effectTables[key][conditionName] = value.Not_Applied
    end

    for i = 1, self.player:GetEffects():GetCount(), 1 do
        local effect = self.player:GetEffects():Get(i)
        if self.effectTables[effect:GetName()] then
            local value = self.effectTables[effect:GetName()][conditionName]
            if value ~= nil then
                if value == true then
                    self.conditionTables[conditionName].StatusTable[string.format("Effects%s", effect:GetName())] =  self.conditionTables[conditionName].StatusTable[string.format("Effects%s", effect:GetName())] - 1
                else
                    self.conditionTables[conditionName].StatusTable[string.format("Effects%s", effect:GetName())] =  self.conditionTables[conditionName].StatusTable[string.format("Effects%s", effect:GetName())] + 1
                end
            end
        end
    end

    self:CheckConditions(conditionName)

    if self.effectCallbackCount == 0 then
        self.EffectAddedCallback = AddCallback(PlayerEffectsHandler, "EffectAdded", 
        function(effect)
            local effectValues = self.effectTables[effect:GetName()]
            if effectValues then
                for key, value in pairs(effectValues) do
                    if value == true then
                        self.conditionTables[key].StatusTable[string.format("Effects%s", effect:GetName())] =  self.conditionTables[key].StatusTable[string.format("Effects%s", effect:GetName())] - 1
                    else
                        self.conditionTables[key].StatusTable[string.format("Effects%s", effect:GetName())] =  self.conditionTables[key].StatusTable[string.format("Effects%s", effect:GetName())] + 1
                    end
                    self:CheckConditions(key)
                end
            end
        end)

        self.EffectRemovedCallback = AddCallback(PlayerEffectsHandler, "EffectRemoved", 
        function(effect)
            local effectValues = self.effectTables[effect:GetName()]
            if effectValues then
                for key, value in pairs(effectValues) do
                    if value == true then
                        self.conditionTables[key].StatusTable[string.format("Effects%s", effect:GetName())] =  self.conditionTables[key].StatusTable[string.format("Effects%s", effect:GetName())] + 1
                    else
                        self.conditionTables[key].StatusTable[string.format("Effects%s", effect:GetName())] =  self.conditionTables[key].StatusTable[string.format("Effects%s", effect:GetName())] - 1
                    end
                    self:CheckConditions(key)
                end

            end
        end)
    end

    self.effectCallbackCount = self.effectCallbackCount + 1
end

function ConditionHandler:RemoveEffectCallbacks(conditionName)
    self.effectCallbackCount = self.effectCallbackCount - 1

    for key, value in pairs(self.effectTables) do
        for effectConditionName, _ in pairs(value) do
            if conditionName == effectConditionName then
                self.effectTables[key][effectConditionName] = nil
                if Tablelength(self.effectTables[key]) == 0 then
                    self.effectTables[key] = nil
                end
            end
        end
    end

    if self.effectCallbackCount == 0 and self.EffectAddedCallback then
        RemoveCallback(self.player, "EffectAdded", self.EffectAddedCallback)
        self.EffectAddedCallback = nil
    end

    if self.effectCallbackCount == 0 and self.EffectRemovedCallback then
        RemoveCallback(self.player, "EffectRemoved", self.EffectRemovedCallback)
        self.EffectRemovedCallback = nil
    end
end