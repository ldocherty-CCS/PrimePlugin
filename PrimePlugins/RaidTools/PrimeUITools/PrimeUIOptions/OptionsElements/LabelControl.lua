LabelControl = class(Turbine.UI.Control)
function LabelControl:Constructor(parent, width, y, args, number)
    Turbine.UI.Control.Constructor(self)
    self:SetParent(parent)
    self:SetMouseVisible(false)
    self:SetPosition(0, y)
    self:SetBackColorBlendMode(Turbine.UI.BlendMode.Overlay)
    self:SetWidth(width)
    self.width = width
    self.number = number

    self.label = Turbine.UI.Label()
    self.label:SetParent(self)
    self.label:SetPosition(5, 0)
    self.label:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold18)
    self.label:SetFontStyle(Turbine.UI.FontStyle.Outline)
    self.label:SetOutlineColor(Turbine.UI.Color.Black)
    self.label:SetForeColor(Turbine.UI.Color.White)
    self.label:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleLeft)
    self.label:SetText(args.Text)

    self:Format()
end

function LabelControl:ValueChanged()

end

function LabelControl:Format()
    self:SetHeight(30)
    self.label:SetSize(self:GetWidth() * .3, 30)
end

function LabelControl:GetValue()
    return nil
end

function LabelControl:SetValue(value)
    
end