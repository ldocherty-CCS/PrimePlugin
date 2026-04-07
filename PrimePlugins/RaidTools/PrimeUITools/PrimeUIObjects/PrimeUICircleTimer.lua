function PrimeUI:CircleTimer(data, parent)
    local valuebar = CircleTimer(parent, data)
    valuebar:SetTriggers(parent, data)

    valuebar.debugMode = self.debugMode

    local width = valuebar:GetWidth()
    local height = valuebar:GetHeight()

    if self.groupMode then
        valuebar:SetupSplitMode(data,  self.metaData.Anchor_Advanced_X, self.metaData.Anchor_Advanced_Y)
    else
        valuebar:SetPosition(self:ContentAlignement(data["Alignment"], width), self.currentHeight)
    end

    self.lookup[data.NickName or ""] = valuebar
    valuebar.targetMaxHealth = 0
    valuebar.TargetName = ""

    self.currentHeight = self.currentHeight + height
    self.heightSize = self.heightSize + height

    return valuebar, nil
end