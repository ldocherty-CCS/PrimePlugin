function PrimeUI:CounterGroup(data, parent)
    local valuebar = CounterGroup(parent, data)
    valuebar:SetTriggers(parent, data)

    local width = valuebar:GetWidth()
    local height = valuebar:GetHeight()


    if self.groupMode then
        valuebar:SetupSplitMode(data,  self.metaData.Anchor_Advanced_X, self.metaData.Anchor_Advanced_Y)
    else
        valuebar:SetPosition(self:ContentAlignement(data["Alignment"], width), self.currentHeight)
    end

    self.lookup[data.NickName or ""] = valuebar

    self.currentHeight = self.currentHeight + height
    self.heightSize = self.heightSize + height

    return valuebar, nil
end