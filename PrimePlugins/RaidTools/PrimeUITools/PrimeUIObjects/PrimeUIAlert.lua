function PrimeUI:Alert(data, parent)
    local valuebar = AlertPrimeUI(parent, data)
    valuebar:SetTriggers(parent, data)

    if self.groupMode then
        valuebar:SetupSplitMode(data, self.metaData.Anchor_Advanced_X, self.metaData.Anchor_Advanced_Y)
    else
        valuebar:SetPosition(self:ContentAlignement(data["Alignment"], data.Width), self.currentHeight)
    end

    self.lookup[data.NickName or ""] = valuebar
    
    self.currentHeight = self.currentHeight + data["Height"] * data.Scale + 2 * data["BorderSize"]
    self.heightSize = self.heightSize + data["Height"] * data.Scale + 2 * data["BorderSize"]

    return valuebar, nil
end