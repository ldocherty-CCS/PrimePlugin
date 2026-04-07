IconUI = class(PrimeUIBaseUIElement)
function IconUI:Constructor(parent, data)
    PrimeUIBaseUIElement.Constructor(self, parent, data)

    self:SetSize(data.Width  * data.Scale + 2 * data.BorderSize, data.Height * data.Scale + 2 * data.BorderSize)
    self:SetMouseVisible(false)
    self:SetBackColor(self:ColourTupleToTurbineColour(data.BorderColour))
    self:SetVisible(data.Visible_On_Load or data.Visible_On_Load == nil)

    self.innerbar = Turbine.UI.Control()
    self.innerbar:SetParent(self)
    self.innerbar:SetPosition(data.BorderSize, data.BorderSize)
    self.innerbar:SetBackground(tonumber(data.Icon) or data.Icon)
    self.innerbar:SetSize(data.Width, data.Height)
    self.innerbar:SetMouseVisible(false)
    self.innerbar:SetBlendMode(Turbine.UI.BlendMode.AlphaBlend)

    if data.Text and string.len(data.Text) > 0 then
        self.textbar = Turbine.UI.Label()
        self.textbar:SetParent(self)
        self.textbar:SetPosition(data.BorderSize, data.BorderSize)
        self.textbar:SetSize(data.Width, data.Height)
        self.textbar:SetMouseVisible(false)
        self.textbar:SetBlendMode(Turbine.UI.BlendMode.AlphaBlend)
        self.textbar:SetFont(Turbine.UI.Lotro.Font[data.Font] or Turbine.UI.Lotro.Font.FixedSys15)
        self.textbar:SetForeColor(self:ColourTupleToTurbineColour(data.Font_Colour))
        self.textbar:SetTextAlignment(Turbine.UI.ContentAlignement[data.TextAlignment])
        self.textbar:SetText(data.Text)
    end

    if self.Scale ~= 1 then
        self.innerbar:SetStretchMode(1)
        self.innerbar:SetSize(data.Width * data.Scale, data.Height * data.Scale)
    end

    if data.Highlight then
        self.innerbar.highlight = ClassSpecificTools.HighlightFrame2(self.innerbar, data.Scale)
        self.innerbar.highlight:Toggle(true) 
    end
end

function IconUI:Initialise()
    
end

function IconUI:Unload()
    if self.textbar then self.textbar:SetParent(nil) end
    if self.innerbar.highlight then
        self.innerbar.highlight:Unload()
    end
    self.innerbar:SetStretchMode(nil)
    self.innerbar:SetSize(0, 0)
    self.innerbar:SetParent(nil)
    

    PrimeUIBaseElement.Unload(self)
end

