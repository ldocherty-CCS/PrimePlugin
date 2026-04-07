function PrimeUI:TimerGroup2(data, parent)
    local valuebar = TimerGroupWindow2(self, data, valuebar)

    valuebar:SetTriggers(parent, data)

    if self.groupMode then
        valuebar:SetupSplitMode(data, self.metaData.Anchor_Advanced_X, self.metaData.Anchor_Advanced_Y)
    else
        valuebar:SetPosition(self:ContentAlignement(data["Alignment"], data.Width or 0) + (data.OffsetX or 0), self.currentHeight)
    end

	valuebar.PrimeUITriggerFunction = function(triggerInfo, eventArgs)
        self:debugOutput("TimerGroup2 TriggerFunction")
        if self.debugMode then
            PrintTable(triggerInfo)
            PrintTable(eventArgs)
        end
	end

    self.currentHeight = self.currentHeight + data["Height"]
    self.heightSize = self.heightSize + data["Height"]

    
    return valuebar, nil
end