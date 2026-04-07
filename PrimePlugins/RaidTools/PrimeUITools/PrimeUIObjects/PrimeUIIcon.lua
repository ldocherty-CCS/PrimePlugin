function PrimeUI:Icon(data, parent)
    local valuebar = IconUI(parent, data)

    if self.groupMode then
        valuebar:SetupSplitMode(data,  self.metaData.Anchor_Advanced_X, self.metaData.Anchor_Advanced_Y)
    else
        valuebar:SetPosition(self:ContentAlignement(data["Alignment"], data.Width), self.currentHeight)
    end

    self.lookup[data.NickName or ""] = valuebar.innerbar

    local tableFunction = tablelength

    if data["Visibilty_Event"] and data["Invisibility_Event"] then
        table.insert(self.eventTriggerCallbacks, AddCallback(self, "EventTrigger", 
        function(event)
            if data["Visibilty_Event"][event] then
                valuebar:SetVisible(true)
            end
            
            if data["Invisibility_Event"][event] then
                valuebar:SetVisible(false)
            end
        end))
    end

    valuebar.statusTable = {}
    for key, value in pairs(data["Effects"]) do
        if value == false then
            valuebar.statusTable[key] = 1
        else
            valuebar.statusTable[key] = 0
        end
    end

    valuebar.togglefunction = function()
        local tableValue = 0
        for key, value in pairs(valuebar.statusTable) do
            if value > 0 then
                tableValue = tableValue + 1
            end
        end
        local visibilityValue = tableValue >= valuebar.minCount
        valuebar:SetVisible(visibilityValue)
        if valuebar.innerbar.highlight then valuebar.innerbar.highlight:Toggle(visibilityValue) end
    end

    valuebar.count = 0
    if data["Conjuction"] then
        valuebar.minCount = tableFunction(data["Effects"]) + tableFunction(data["HealthThreshold"])
    else
        valuebar.minCount = 1
    end

    if data["AlwaysVisible"] then
        valuebar:SetVisible(true)
        if valuebar.innerbar.highlight then valuebar.innerbar.highlight:Toggle(true) end
    else
        for i = 1, self.player:GetEffects():GetCount(), 1 do
            local effect = self.player:GetEffects():Get(i)
            local name = effect:GetName()
            if data["Effects"][name] == true then
                valuebar.statusTable[name] = valuebar.statusTable[name] + 1
            elseif data["Effects"][name] == false then
                valuebar.statusTable[name] = valuebar.statusTable[name] - 1
            end
        end


    
        if tableFunction(data["Effects"]) then
            table.insert(self.effectAddedCallbacks, AddCallback(PlayerEffectsHandler, "EffectAdded", 
            function(effect)
                local name = effect:GetName()
                local value = data["Effects"][name]

                if value ~= nil then
                    if value == true then
                        valuebar.statusTable[name] = valuebar.statusTable[name] + 1
                    else
                        valuebar.statusTable[name] = valuebar.statusTable[name] - 1
                    end
                    valuebar.togglefunction()
                end
            end))
    
            table.insert(self.effectRemovedCallbacks, AddCallback(PlayerEffectsHandler, "EffectRemoved", 
            function(effect)
                local name = effect:GetName()
                local value = data["Effects"][name]
                if value ~= nil then
                    if value == true then
                        valuebar.statusTable[name] = valuebar.statusTable[name] - 1
                    else
                        valuebar.statusTable[name] = valuebar.statusTable[name] + 1
                    end

                    valuebar.togglefunction()
                end
            end))
        end

        if tableFunction(data["HealthThreshold"]) > 0 then
            local health = self.player:GetMorale() / self.player:GetMaxMorale() * 100
            valuebar.healthThresholdPercentage = {}
            for key, value in pairs(data["HealthThreshold"]) do
                local checkValue = (self.compareFunctions[value["Operator"]](health, key) and 1) or 0
                valuebar.statusTable[tostring(key) .. tostring(value["Operator"])] = checkValue
                valuebar.healthThresholdPercentage[tostring(key) .. tostring(value["Operator"])] = checkValue
            end
            table.insert(self.playerHealthCallbacks, AddCallback(self.player, "MoraleChanged", function()
                local percentage = self.player:GetMorale() / self.player:GetMaxMorale() * 100
                for key, value in pairs(data["HealthThreshold"]) do
                    local id = tostring(key) .. tostring(value["Operator"])
                    if self.compareFunctions[value["Operator"]](percentage, key) then
                        if valuebar.healthThresholdPercentage[id] == 0 then
                            if valuebar.healthThresholdPercentage[id] == 0 then
                                valuebar.healthThresholdPercentage[id] = 1
                                valuebar.statusTable[tostring(key) .. tostring(value["Operator"])] = valuebar.statusTable[tostring(key) .. tostring(value["Operator"])] + 1
                            end
                        end
                    else
                        if valuebar.healthThresholdPercentage[id] == 1 then
                            valuebar.healthThresholdPercentage[id] = 0
                            valuebar.statusTable[tostring(key) .. tostring(value["Operator"])] = valuebar.statusTable[tostring(key) .. tostring(value["Operator"])] - 1
                        end
                    end
                end
                valuebar.togglefunction()        
            end))
        end

        valuebar.togglefunction()
    end

    self.currentHeight = self.currentHeight +  ((data["Height"] * data["Scale"] + 2 * data["BorderSize"]))
    self.heightSize = self.heightSize + ((data["Height"] * data["Scale"] + 2 * data["BorderSize"]))
    --if valuebar.textbar then table.insert(self.UI, valuebar.textLabel) end
    
    return valuebar, nil
end