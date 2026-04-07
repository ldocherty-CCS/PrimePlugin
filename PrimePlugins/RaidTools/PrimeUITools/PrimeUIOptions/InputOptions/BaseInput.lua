BaseInputNode = abstract_class(Turbine.UI.TreeNode)
function BaseInputNode:Initialise(width, height, text)
    Turbine.UI.TreeNode.Constructor(self)
    self.width = width
    self.height = height
    self.borderSize = 1

    self:SetSize(self.width, self.height)
    self:SetPosition(0, 0)
    self:SetMouseVisible(false)
    self:SetBackColor(Turbine.UI.Color.Black)

    self.innerBlock = Turbine.UI.Control()
    self.innerBlock:SetParent(self)
    self.innerBlock:SetSize(self.width, self.height - 2 * self.borderSize)
    self.innerBlock:SetPosition(1, 1)
    self.innerBlock:SetBackColor(Turbine.UI.Color(0.01,0.31,0.31))

    self.label = Turbine.UI.Label()
    self.label:SetParent(self.innerBlock)
    self.label:SetSize(250, self.height - 2 * self.borderSize)
    self.label:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold18)
    self.label:SetFontStyle(Turbine.UI.FontStyle.Outline)
    self.label:SetOutlineColor(Turbine.UI.Color.Black)
    self.label:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleLeft)
    self.label:SetText(text)
end

function BaseInputNode:InnerFormat()
    self.innerBlock:SetSize(self:GetWidth(), self.height)
    if self.SelectButton then
        self.SelectButton:SetLeft(self:GetWidth() - 16)
    end
end

function BaseInputNode:InnerUnload()
    local controlList = self:GetControls()
    for i = 1, controlList:GetCount() do
        controlList:RemoveAt(1)
    end
    for key, _ in pairs(self) do
        self[key] = nil
    end
end