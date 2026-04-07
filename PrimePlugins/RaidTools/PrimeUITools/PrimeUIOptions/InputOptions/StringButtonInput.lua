StringButtonInput = class(BaseInputNode)
function StringButtonInput:Constructor(width, text, currentValue, changeFunction)
    self:Initialise(width, 400, text)
    
    self.searchBar = Turbine.UI.Lotro.TextBox()
    self.searchBar:SetParent(self.innerBlock)
    self.searchBar:SetSize(400, 400) 
    self.searchBar:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
    self.searchBar:SetPosition(100, 0)
    self.searchBar:SetText(currentValue)

    self.inputButton = Turbine.UI.Lotro.Button()
    self.inputButton:SetParent(self.innerBlock)
	self.inputButton:SetSize(100, 20)
	self.inputButton:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
	self.inputButton:SetPosition(0, 20)
    self.inputButton:SetText("Change")

    self.inputButton.Click = function()
        changeFunction(tostring(self.searchBar:GetText()))
    end

    self.SizeChanged = function ()
        self.width = self:GetWidth()
        self:Format()
    end

    self:Format()
end

function StringButtonInput:Format()
    self.innerBlock:SetSize(self:GetWidth(), self.height)
    self.searchBar:SetWidth(self.width - 100 - 100)
    self.inputButton:SetPosition(self.searchBar:GetLeft() + self.searchBar:GetWidth(), 0)
    self:InnerFormat()
end

function StringButtonInput:Unload()
    self.searchBar:SetParent(nil)
    self.inputButton:SetParent(nil)
    self:InnerUnload()
end