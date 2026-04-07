function PrimeUI:AlertGroup(data, parent)
    local x = data.X + self.metaData.Anchor_Advanced_X
    local y = data.Y + self.metaData.Anchor_Advanced_Y
    if not(self.groupMode) then
        x = self:ContentAlignement(data["Alignment"], (data["Width"] + 2 * data["BorderSize"]) * data["Scale"])
        y = self.currentHeight
    end

    local valuebar = AlertGroupPrimeUI(parent, x, y, data.Width, data.Height, data.BorderSize, data.Scale, self:ColourTupleToTurbineColour(data.BorderColour), self:ColourTupleToTurbineColour(data.BackgroundColour), self:ColourTupleToTurbineColour(data.AlertBackgroundColour), self:ColourTupleToTurbineColour(data.AlertBorderColour), self:ColourTupleToTurbineColour(data.Font_Colour), self:FontToFont(data.Font), Turbine.UI.ContentAlignment[data.TextAlignment], self:FontToFont(data.Duration_Font), data.Show_Duration, Turbine.UI.ContentAlignment[data.DurationTextAlignment], data.Decimal_Threshold, self:ColourTupleToTurbineColour(data.Outline_Colour), data.AlertHeight, data.AlertBorderSize, data.ReverseFill)
    self.lookup[data.NickName or ""] = valuebar    
    valuebar.nameFunction = function(text, name, args)
        return ReplaceTokens(string.gsub(text, "<name>", NameHandlerObject:GetName(name, true, "PrimeUITimerGroup", "")), args or {})
    end
    --function AlertGroupPrimeUI:Constructor(parent, x, y, width, height, borderSize, scale, borderColour, backgroundColour, alertBackgroundColour, alertBorderColour, fontColour, font, alignment, durationFont, showDuration, durationAlignment, decimalThreshold, outlineColour, alertHeight)
    if self.groupMode then
        valuebar.savePosition = function()
            MoveBoxFactory.Create(valuebar, {["Width"] = data["Width"], ["Height"] = data["Height"], ["Name"] = data["NickName"] or "AlertGroup"}, function(newX, newY)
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
                valuebar:Clear()
            end
        end))
    end

    valuebar.triggerFunction = function(value, args)
        self:debugOutput("Alertgroup TriggerFunction")
        if self.debugMode then
            PrintTable(value)
            PrintTable(args)
        end

        local duration = 0
        local icon = 0
        if value.Trigger.Timer == nil then
            if value.Trigger.Countdown == true then
                duration = args.Trigger_Time or 0
            else
                duration = value.Trigger.Countdown or 0
            end

            if value.Trigger.Show_Icon == true then
                if value.Trigger.Icon == true then
                    icon = args.Icon or args.IconValue or nil
                else
                    icon = value.Trigger.Icon or nil
                end
            end
        elseif value.Trigger.Timer == true then
            if value.Trigger.Special_Trigger then
                duration = args.Trigger_Time or 0
            else
                duration = value.Trigger.Timer_Duration or 0
            end

            if value.Trigger.Show_Icon == true then
                if value.Trigger.Use_Icon_From_Effect then
                    icon = args.Icon or args.IconValue or nil
                else
                    icon = value.Trigger.Icon or nil
                end
            end
        end

        if value.Trigger.Unique and valuebar:HasID(value.Trigger.Trigger_ID) then
            return nil
        end

        if value.Trigger.Override and valuebar:OverrideID(value.Trigger.Trigger_ID) then
            return nil
        end

        valuebar:AddAlert(icon, duration, ReplaceTokens(value.Trigger.Text, args, 0), value.Trigger.Show_Icon, value.Trigger.Trigger_ID, value.Trigger.Event_Keyword and function() self:FireTrigger(value.Trigger.Event_Keyword) end)
    end

    local triggers = ConstructTriggerTable(data)

    PrimeUITriggerFunctions.SetTriggers(self, triggers, valuebar.triggerFunction)
    
    self.currentHeight = self.currentHeight + data["Height"] + 2 * data["BorderSize"]
    self.heightSize = self.heightSize + data["Height"] + 2 * data["BorderSize"]

    return valuebar, nil
end