ButtonInput = class(BaseInputNode)
function ButtonInput:Constructor(width, text, func)
    self:Initialise(width, 22, "")
    
    self.button = Turbine.UI.Lotro.Button()
    self.button:SetParent(self.innerBlock)
    self.button:SetSize(300, 20)
    self.button:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
    self.button:SetPosition(150, 0)
    
    self.button.Click = function()
        func()     
    end

    self.SizeChanged = function ()
        self.width = self:GetWidth()
        self:Format()
    end

    self:Format()
end

function ButtonInput:SetText(text)
    self.button:SetText(text)
end

function ButtonInput:GetText()
    return self.button:GetText()
end


function ButtonInput:Format()
    self.innerBlock:SetSize(self:GetWidth(), 20)
    self:InnerFormat()
end

function ButtonInput:Unload()
    self.label:SetParent(nil)
    self.innerBlock:SetParent(nil)
    self.button:SetParent(nil)
    local controlList = self:GetControls()
    for i = 1, controlList:GetCount() do
        controlList:RemoveAt(1)
    end
    for key, _ in pairs(self) do
        self[key] = nil
    end
end