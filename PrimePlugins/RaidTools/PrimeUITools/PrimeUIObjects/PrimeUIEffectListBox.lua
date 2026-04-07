function PrimeUI:EffectListBox(data, parent)
    local x = self:ContentAlignement(data["Listbox_Alignment"], (data["Width"] + 2 * data["BorderSize"]) * data["Scale"])
    local y = self.currentHeight
    if self.groupMode then
        x = data["X"] + self.metaData.Anchor_Advanced_X
        y = data["Y"] + self.metaData.Anchor_Advanced_Y
    end

    local valuebar = PrimeUITools.PrimeUIEffectListBox(parent, data)
    valuebar:SetTriggers(parent, data)
    if self.groupMode then
        valuebar:SetupSplitMode(data,  self.metaData.Anchor_Advanced_X, self.metaData.Anchor_Advanced_Y)
    else
        valuebar:SetPosition(self:ContentAlignement(data["Alignment"], width), self.currentHeight)
    end

    self.lookup[data.NickName or ""] = valuebar

    if not data.Track_Target then
        for i = 1, self.player:GetEffects():GetCount() do
            valuebar:EffectAddedFunction(self.player:GetEffects():Get(i))
        end
    end

    
    self.currentHeight = self.currentHeight + data["Height"]
    self.heightSize = self.heightSize + data["Height"]
    
    return valuebar, nil

end