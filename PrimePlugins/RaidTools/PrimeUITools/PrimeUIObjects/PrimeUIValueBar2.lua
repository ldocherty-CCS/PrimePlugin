function PrimeUI:ValueBar2(data, parent)
	local valuebar = ValueBar(parent, data)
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
    
    self.currentHeight = self.currentHeight + data["Height"] + 2 * data["BorderSize"]
    self.heightSize = self.heightSize + data["Height"] + 2 * data["BorderSize"]

    return  valuebar, nil
end