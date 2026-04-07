function PrimeUI:PrimeUIGambitBar(data, parent)
    local valuebar = GambitBar(parent, data)
    local x = self:ContentAlignement(data["Alignment"], (data.Width + 2 * data["BorderSize"]))
    local y = self.currentHeight
    if self.groupMode then
        valuebar:SetPosition(data.X + self.metaData.Anchor_Advanced_X, data.Y + self.metaData.Anchor_Advanced_Y)
    else
        valuebar:SetPosition(x, y)
    end
    self.lookup[data.NickName or ""] = valuebar
    if self.groupMode then
        valuebar.savePosition = function()
            MoveBoxFactory.Create(valuebar, {["Width"] = data["Width"] * data["Scale"], ["Height"] = data["Height"] * data["Scale"], ["Name"] = data["NickName"] or "Gambit Bar"}, function(newX, newY)
            data.X = newX - self.metaData.Anchor_Advanced_X
            data.Y = newY - self.metaData.Anchor_Advanced_Y
            valuebar:SetPosition(newX, newY)
            end)
        end
    end

    self.currentHeight = self.currentHeight + data["Height"]
    self.heightSize = self.heightSize + data["Height"]
    
    return valuebar, nil
end