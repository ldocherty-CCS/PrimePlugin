function PrimeUI:PartyEvent(data, parent)
    local valuebar = Turbine.UI.Control()
    valuebar:SetParent(parent)
    valuebar:SetVisible(false)
    self.lookup[data.NickName or ""] = valuebar
    valuebar.Active = true

    if tablelength(data["Start_Keyword"]) > 0 then
        valuebar.Active = false
        table.insert(self.eventTriggerCallbacks, AddCallback(self, "EventTrigger", 
        function(event)
            if data["Start_Keyword"][event] then
                valuebar.Active = true
            end
        end))
    end

    if tablelength(data["End_Keyword"]) > 0 then
        table.insert(self.eventTriggerCallbacks, AddCallback(self, "EventTrigger", 
        function(event)
            if data["End_Keyword"][event] then
                valuebar.Active = false
            end
        end))
    end

    local triggers = PrimeUITriggerFunctions.GetEmptyTriggerTable()

    if data.Triggers then
        for _, trigger in pairs(data.Triggers) do
            if triggers[trigger.Trigger_Type] then
                if not triggers[trigger.Trigger_Type][trigger.Trigger_Key] then triggers[trigger.Trigger_Type][trigger.Trigger_Key] = {} end
                table.insert(triggers[trigger.Trigger_Type][trigger.Trigger_Key], {["Trigger"] = trigger})
            end
        end
    else
        for key, value in pairs(data) do
            if triggers[key] then
                for trigger_key, trigger_data in pairs(value) do
                    if not triggers[key][trigger_key] then triggers[key][trigger_key] = {} end
                    table.insert(triggers[key][trigger_key], {["Trigger"] = trigger_data})
                end
            end
        end
    end

    PrimeUITriggerFunctions.SetTriggers(self, triggers, function(value, args)
        GroupVitalsHandlerObject:FireEvent(args.Source, value.Trigger, args)
    end)

    -- Morale threshold
    -- Party Morale threshold

    return nil, valuebar
end