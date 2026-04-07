BoolInput = class(BaseInputNode)
function BoolInput:Constructor(width, text, currentValue, changeFunction, backgroundColour)
    self:Initialise(width, 22, "")

    self.checkBox = Turbine.UI.Lotro.CheckBox()
    self.checkBox:SetParent(self.innerBlock)
    self.checkBox:SetSize(width, 20)
    self.checkBox:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold18)
    self.checkBox:SetFontStyle(Turbine.UI.FontStyle.Outline)
    self.checkBox:SetOutlineColor(Turbine.UI.Color.Black)
    self.checkBox:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleLeft)
    self.checkBox:SetText(text)
    self.checkBox:SetChecked(currentValue)
    self.checkBox:SetForeColor(currentValue and Turbine.UI.Color(100/255, 255/255, 90/255) or Turbine.UI.Color(255/255, 150/255, 50/255))
    
    self.checkBox.CheckedChanged = function()
        changeFunction(self.checkBox:IsChecked())    
        self.checkBox:SetForeColor(self.checkBox:IsChecked() and Turbine.UI.Color(100/255, 255/255, 90/255) or Turbine.UI.Color(255/255, 150/255, 50/255))
    end

    self.SizeChanged = function ()
        self.width = self:GetWidth()
        self:Format()
    end

    self:Format()
end

function BoolInput:Format()
    self.innerBlock:SetSize(self:GetWidth(), self.height)
    self.checkBox:SetSize(self:GetWidth(), self.height)
    self:InnerFormat()
end

function BoolInput:SetChecked(value)
    if self.checkBox then self.checkBox:SetChecked(value) end
end

function BoolInput:IsChecked()
    return self.checkBox:IsChecked()
end

function BoolInput:Unload()
    self.checkBox:SetParent(nil)
    self.innerBlock:SetParent(nil)
    self:InnerUnload()
end