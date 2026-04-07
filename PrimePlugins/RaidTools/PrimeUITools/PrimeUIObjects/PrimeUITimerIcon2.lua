function PrimeUI:SetupTimerIcon(data, parent)
    local valuebar = TimerIcon2(self, 0, self.currentHeight, data, nil)

    --innerbar:SetPosition(data["BorderSize"] * data["Scale"], data["BorderSize"] * data["Scale"])
    if self.groupMode then
        valuebar:SetupSplitMode(data, self.metaData.Anchor_Advanced_X, self.metaData.Anchor_Advanced_Y)
    else
        valuebar:SetPosition(self:ContentAlignement(data["Alignment"], data.Width or 0) + (data.OffsetX or 0), self.currentHeight)
    end

    if Tablelength(data.Triggers) > 0 then
        local newTrigger = false
        for k, v in pairs(data.Triggers) do
            if type(k) == "number" then
                newTrigger = true
                break
            end
        end
        if newTrigger then
            data["OldDataVersion"] = false

            local triggers = ConstructTriggerTable(data)

            PrimeUITriggerFunctions.SetTriggers(self, triggers, 
            function(value, args) 
                self:debugOutput("TimerIcon2 TriggerFunction")
                if self.debugMode then
                    PrintTable(value)
                    PrintTable(args)
                end
                valuebar:Trigger(value.Trigger, args) 
            end)
        else
            data["OldDataVersion"] = true
            table.insert(self.eventTriggerCallbacks, AddCallback(self, "EventTrigger", 
            function(event)
                local value = data["Triggers"][event]
                if value then
                    valuebar:Trigger(value, self.args[event] or {})
                end
            end))
        end
    end

    self.lookup[data.NickName or ""] = valuebar

    self.currentHeight = self.currentHeight + (data["Height"] + data["BorderSize"] * 2) * data["Scale"]
    self.heightSize = self.heightSize + (data["Height"] + data["BorderSize"] * 2) * data["Scale"]

    return valuebar, nil
end