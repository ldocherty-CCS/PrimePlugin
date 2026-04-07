StringInput = class(BaseInputNode)
function StringInput:Constructor(width, text, currentValue, big, changeFunction)
    self:Initialise(width, big and 102 or 22, text)
    
    self.searchBar = Turbine.UI.Lotro.TextBox()
    self.searchBar:SetParent(self.innerBlock)
    if big then
        self.searchBar:SetSize(self.width - 150 - 50, 100)
    else
        self.searchBar:SetSize(self.width - 150 - 50, 20)
    end    
    self.searchBar:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
    self.searchBar:SetPosition(150, 0)
    self.searchBar:SetText(currentValue)
    
    self.searchBar.TextChanged = function()
        changeFunction(tostring(self.searchBar:GetText()))     
    end

    self.SizeChanged = function ()
        self.width = self:GetWidth()
        self:Format()
    end

    self:Format()
end

function StringInput:Format()
    self.innerBlock:SetSize(self:GetWidth(), self.height)
    self.searchBar:SetWidth(self.width - 150 - 50)
    self:InnerFormat()
end

function StringInput:Unload()
    self.searchBar:SetParent(nil)
    self:InnerUnload()
end