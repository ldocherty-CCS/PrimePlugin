NumericalInput = class(BaseInputNode)
function NumericalInput:Constructor(width, text, currentValue, changeFunction)
    self:Initialise(width, 22, text)
    
    self.searchBar = Turbine.UI.Lotro.TextBox()
    self.searchBar:SetParent(self.innerBlock)
    self.searchBar:SetSize(100, 20)
    self.searchBar:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
    self.searchBar:SetPosition(250, 0)
    self.searchBar:SetText(currentValue)
    
    self.searchBar.TextChanged = function()
        if tonumber(self.searchBar:GetText()) then
            changeFunction(tonumber(self.searchBar:GetText())) 
        end        
    end

    self.SizeChanged = function ()
        self.width = self:GetWidth()
        self:Format()
    end

    self:Format()
end

function NumericalInput:Format()
    self.searchBar:SetSize(self:GetWidth() - self.searchBar:GetLeft() - 16, self.height - 2 * self.borderSize)
    self:InnerFormat()
end

function NumericalInput:SetValue(value)
    self.searchBar:SetText(tonumber(tostring(value)))
end

function NumericalInput:Unload()
    self.searchBar:SetParent(nil)
    self:InnerUnload()
end