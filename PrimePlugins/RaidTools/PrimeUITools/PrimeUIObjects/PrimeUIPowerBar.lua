function PrimeUI:SetupPowerBar(data, parent)
    local valuebar = Turbine.UI.Control()
    valuebar:SetParent(parent)
    if self.groupMode then
        valuebar:SetPosition(data["X"] + self.metaData.Anchor_Advanced_X, data["Y"] + self.metaData.Anchor_Advanced_Y)
        valuebar.savePosition = function()
            MoveBoxFactory.Create(valuebar, {["Width"] = data["Width"] + 2 * data["BorderSize"], ["Height"] = data["Height"] + 2 * data["BorderSize"], ["Name"] = data["NickName"] or "Power Bar"}, function(newX, newY)
            data.X = newX - self.metaData.Anchor_Advanced_X
            data.Y = newY - self.metaData.Anchor_Advanced_Y
            valuebar:SetPosition(newX, newY)
            end)
        end
    else
        valuebar:SetPosition(self:ContentAlignement(data["Alignment"], data["Width"] + 2 * data["BorderSize"]), self.currentHeight)
    end
    valuebar:SetSize(data["Width"] + 2 * data["BorderSize"], data["Height"] + 2 * data["BorderSize"])
    valuebar:SetMouseVisible(false)
    valuebar:SetBackColor(self:ColourTupleToTurbineColour(data["BorderColour"]))

    -- args (parent, x, y, width, height, textFormat, textAlignment, barAlignment, barColours, barbackground)
    local powerbar = ClassSpecificTools.PermanentBar(valuebar, data["BorderSize"], data["BorderSize"], data["Width"], data["Height"], data["Text"], Turbine.UI.ContentAlignment[data.TextAlignment], data["Alignment"], self:ColourTupleToTurbineColour(data["Colours"]), "bar25", self:FontToFont(data["Font"]), self:ColourTupleToTurbineColour(data["Interval_Colour"]), data["Intervals"], self:ColourTupleToTurbineColour(data.Gradient_Colour), data.Use_Gradient)
    powerbar:SetMaxValue(self.player:GetMaxPower())
    powerbar:SetCurrentValue(self.player:GetPower())
    self.lookup[data.NickName or ""] = powerbar
    if data["Smooth"] then
        table.insert(self.playerPowerHandlerCallbacks, AddCallback(PlayerHandlerObject, "PowerChanged", function(args) powerbar:SetCurrentValue(tonumber(args.Player_Power) or 0) end))
    else
        table.insert(self.playerPowerHandlerCallbacks, AddCallback(PlayerHandlerObject, "PowerChanged", function(args) powerbar:SetCurrentValueImmediate(tonumber(args.Player_Power) or 0) end))
    end
    table.insert(self.playerMaxPowerHandlerCallbacks, AddCallback(PlayerHandlerObject, "MaxPowerChanged", function(args) powerbar:SetMaxValue(args.Player_Max_Power) end))
    table.insert(self.playerTemporaryPowerHandlerCallbacks, AddCallback(PlayerHandlerObject, "TemporaryPowerChanged", function(args) powerbar:SetTempValue(args.Player_Temporary_Power) end))
    powerbar:SetCurrentValue(self.player:GetPower())
    powerbar:SetMaxValue(self.player:GetMaxPower())

    self.currentHeight = self.currentHeight + data["Height"] + 2 * data["BorderSize"]
    self.heightSize = self.heightSize + data["Height"] + 2 * data["BorderSize"]

    return powerbar, valuebar
end