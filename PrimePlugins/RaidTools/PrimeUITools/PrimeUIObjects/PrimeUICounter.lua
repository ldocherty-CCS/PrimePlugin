function PrimeUI:Counter(data, parent)
    local x = self:ContentAlignement(data["Alignment"], (data["Width"] + 2 * data["BorderSize"]) * data["Scale"])
    local y = self.currentHeight
    if self.groupMode then
        x = data["X"] + self.metaData.Anchor_Advanced_X
        y = data["Y"] + self.metaData.Anchor_Advanced_Y
    end
    local valuebar = PrimeUITools.CounterListBox(parent, data.Width, data.Height, data.ItemHeight, x, y, Turbine.UI.ContentAlignment[data.TextAlignment], self:FontToFont(data.Text_Font), self:ColourTupleToTurbineColour(data.Text_Font_Colour), Turbine.UI.ContentAlignment[data.Count_TextAlignment], self:FontToFont(data.Count_Font), self:ColourTupleToTurbineColour(data.Count_Font_Colour), data.Item_BorderSize, self:ColourTupleToTurbineColour(data.Item_BorderColour), self:ColourTupleToTurbineColour(data.Item_BackgroundColour), data.Text_Width, data.Count_Width, nil, data.Hide_While_Not_Active)
    self.lookup[data.NickName or ""] = valuebar
    if self.groupMode then
        valuebar.savePosition = function()
            MoveBoxFactory.Create(valuebar, {["Width"] = data["Width"] * data["Scale"], ["Height"] = data["Height"] * data["Scale"], ["Name"] = data["NickName"] or "Counter"}, function(newX, newY)
            data.X = newX - self.metaData.Anchor_Advanced_X
            data.Y = newY - self.metaData.Anchor_Advanced_Y
            valuebar:SetPosition(newX, newY)
            end)
        end
    end

    if tablelength(data["Start_Keyword"]) > 0 then
        valuebar:SetupStartmode(true)
        table.insert(self.eventTriggerCallbacks, AddCallback(self, "EventTrigger", 
        function(event)
            if data["Start_Keyword"][event] then
                valuebar:ToggleStartValue(true)
            end
        end))
    end

    if tablelength(data["End_Keyword"]) > 0 then
        valuebar:SetupStartmode(true)
        table.insert(self.eventTriggerCallbacks, AddCallback(self, "EventTrigger", 
        function(event)
            if data["End_Keyword"][event] then
                valuebar:ToggleStartValue(false)
            end
        end))
    end

    if tablelength(data["Reset_Keyword"]) > 0 then
        table.insert(self.eventTriggerCallbacks, AddCallback(self, "EventTrigger", 
        function(event)
            if data["Reset_Keyword"][event] then
                valuebar:Reset()
            end
        end))
    end

    valuebar.UpdateItems = {}
    valuebar.ItemValue = {}
    valuebar.SkillID = {}
    valuebar.UpdateCount = 0

    valuebar.updateCallback = function(delta)
        for key, value in pairs(valuebar.UpdateItems) do
            valuebar.UpdateItems[key] = valuebar.UpdateItems[key] - delta
            if valuebar.UpdateItems[key] < 0 then
                local counterValue = valuebar.ItemValue[key]
                valuebar:Trigger(counterValue.Text, counterValue.Decrement, counterValue.Number)
                valuebar.ItemValue[key] = nil
                valuebar.UpdateItems[key] = nil
                valuebar.UpdateCount = valuebar.UpdateCount  - 1
            end
        end

        if valuebar.UpdateCount == 0 then
            RemoveCallback(Updater, "ExecuteUpdate", valuebar.updateCallback)
        end
    end

    valuebar.counterFunc = function(text, decrement, number, conditionName, timer)
        if conditionName and conditionName ~= "" then
            if not(valuebar.ItemValue[conditionName]) then
                if timer and timer > 0 then
                    valuebar.UpdateItems[conditionName] = timer
                    valuebar.ItemValue[conditionName] = {["Text"] = text, ["Decrement"] = not(decrement), ["Number"] = number}
        
                    if valuebar.UpdateCount == 0 then
                        AddCallback(Updater, "ExecuteUpdate", valuebar.updateCallback)
                    end
                    valuebar.UpdateCount = valuebar.UpdateCount + 1
                end
                valuebar:Trigger(text, decrement, number)
            else
                valuebar:Trigger(text, decrement, valuebar.ItemValue[conditionName].Number + (number - valuebar.ItemValue[conditionName].Number))
                --valuebar.ItemValue[conditionName] = {["Text"] = text, ["Decrement"] = not(decrement), ["Number"] = number}
                valuebar.UpdateItems[conditionName] = timer
            end
        else
            valuebar:Trigger(text, decrement, number)
        end
    end

    valuebar.triggerFunction = function(value, args)
        valuebar.counterFunc(value.Counter_Text or value.Text, not(value.Decrement), value.Number, value.Condition_Name, value.Use_Time_From_Trigger and ((value.Time == true or value.Time_From_Trigger == true) and args.Trigger_Time or tonumber(value.Time) or 0) or 0)
    end

    valuebar.externalTriggerFunction = function(value, args)
        if not args.SpecialEffectsTrigger then
            valuebar.triggerFunction(value.Trigger, args)
        end
    end

    local triggers = ConstructTriggerTable(data)
    
    PrimeUITriggerFunctions.SetTriggers(self, triggers, valuebar.externalTriggerFunction)

    for _, triggerData in pairs(triggers) do
        for _, v in pairs(triggerData) do
            for _, triggerValues in pairs(v) do 
                if (triggerValues.Trigger.Counter_Text or triggerValues.Trigger.Text) and triggerValues.Trigger.StartCount and triggerValues.Trigger.MinVis and triggerValues.Trigger.MaxVis then
                    valuebar:AddItem(triggerValues.Trigger.Counter_Text or triggerValues.Trigger.Text, triggerValues.Trigger.StartCount, triggerValues.Trigger.MinVis, triggerValues.Trigger.MaxVis)
                end
            end
        end
    end

    if tablelength(data["Effects"]) > 0 then
        for _, itemData in pairs(data["Effects"]) do
            valuebar:AddItem(itemData.Counter_Text or itemData.Text, itemData.StartCount, itemData.MinVis, itemData.MaxVis)
        end
        valuebar.effectFunction = function(effect)
            local name = effect:GetName()
            if data["Effects"][name] then
                local value = data["Effects"][name]
                valuebar.counterFunc(value.Counter_Text or value.Text, not(value.Decrement), value.Number)
                local ID = effect:GetID()
                valuebar.SkillID[ID] = {["Number"] = value.Number, ["Decrement"] = value.Decrement, ["Text"] = value.Text}
            end
        end

        for i = 1, self.player:GetEffects():GetCount() do
            valuebar.effectFunction(self.player:GetEffects():Get(i))
        end

        table.insert(self.effectAddedCallbacks, AddCallback(PlayerEffectsHandler, "EffectAdded", valuebar.effectFunction))

        table.insert(self.effectRemovedCallbacks, AddCallback(PlayerEffectsHandler, "EffectRemoved", 
        function(effect)
            local ID = effect:GetID()
            if valuebar.SkillID[ID] then
                local value = valuebar.SkillID[ID]
                valuebar:Trigger(value.Counter_Text or value.Text, value.Decrement, value.Number)
            end

        end))
    end

    if data["Reset_On_Retarget"] then
        table.insert(self.targetInfoCallbacks, TargetHandlerObject:AddTargetInfoCallback(function(value) 
            if valuebar.UpdateCount > 0 then
                for key, _ in pairs(valuebar.UpdateItems) do
                    valuebar.UpdateItems[key] = nil
                    valuebar.ItemValue[key] = nil
                    valuebar.UpdateCount = valuebar.UpdateCount - 1
                end
    
                valuebar:Reset()
                
                valuebar.UpdateItems = {}
                valuebar.ItemValue = {}
    
                if valuebar.UpdateCount == 0 then
                    RemoveCallback(Updater, "ExecuteUpdate", valuebar.updateCallback) 
                end
            end
        end))
    end


    if tablelength(data["Target_HealthThreshold"]) > 0 then
        for _, itemData in pairs(data["Target_HealthThreshold"]) do
            valuebar:AddItem(itemData.Counter_Text or itemData.Text, itemData.StartCount, itemData.MinVis, itemData.MaxVis)
        end
        valuebar.targetHealthThresholdCooldowns = {}
        valuebar.targetHealthThresholdPercentage = {}
        valuebar.targetMaxHealth = 0
        local health = self.player:GetMorale() / self.player:GetMaxMorale() * 100
        for key, value in pairs(data["Target_HealthThreshold"]) do
            valuebar.targetHealthThresholdCooldowns[key .. tostring(value["Number"]) .. tostring(value["Operator"])] = Turbine.Engine.GetGameTime() - 1000
            valuebar.targetHealthThresholdPercentage[key .. tostring(value["Number"]) .. tostring(value["Operator"])] = true
        end

        table.insert(self.targetInfoCallbacks, TargetHandlerObject:AddTargetInfoCallback(function(value) 
            if value then
                valuebar.targetMaxHealth = value["MaxMorale"]
                valuebar.TargetName = value["Name"]
            else
                valuebar.targetMaxHealth = 0
                valuebar.TargetName = ""
            end
        end))

        table.insert(self.healthTargetCallbacks, TargetHandlerObject:AddHealthCallback(function(value)
            if valuebar.targetMaxHealth > 0 then
                local percentage = value.Morale / valuebar.targetMaxHealth * 100
                local time = Turbine.Engine.GetGameTime()
                for key, value in pairs(data["Target_HealthThreshold"]) do
                    if key == valuebar.TargetName then
                        if self.compareFunctions[value["Operator"]](percentage, value["Number"]) then
                            local id = key .. tostring(value["Number"]) .. tostring(value["Operator"])
                            if valuebar.targetHealthThresholdCooldowns[id] < time and valuebar.targetHealthThresholdPercentage[id] then
                                valuebar.targetHealthThresholdPercentage[id] = false
                                valuebar.counterFunc(value.Counter_Text or value.Text, not(value.Decrement), value.Number, value.Condition_Name, value.Time)
                                valuebar.targetHealthThresholdCooldowns[id] = time + 6
                            end
                        else
                            valuebar.targetHealthThresholdPercentage[key .. tostring(value["Number"]) .. tostring(value["Operator"])] = true
                        end
                    end
                end
            end
        end))

        table.insert(self.combatCallbacks, AddCallback(self.player, "InCombatChanged", function()
            if not(self.player:IsInCombat()) then
                for key, value in pairs(data["Target_HealthThreshold"]) do
                    valuebar.targetHealthThresholdCooldowns[key .. tostring(value["Number"]) .. tostring(value["Operator"])] = Turbine.Engine.GetGameTime() - 1000
                    valuebar.targetHealthThresholdPercentage[key .. tostring(value["Number"]) .. tostring(value["Operator"])] = true
                end 
            end
        end))
    end    

    self.currentHeight = self.currentHeight + data["Height"] + 2 * data["BorderSize"]
    self.heightSize = self.heightSize + data["Height"] + 2 * data["BorderSize"]
    
    
    return valuebar, nil
end