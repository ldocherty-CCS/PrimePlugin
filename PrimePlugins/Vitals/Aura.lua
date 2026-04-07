Aura = class(Turbine.UI.Window)
function Aura:Constructor()
    Turbine.UI.Window.Constructor(self)
    self.width = 1024
    self.height = 1024
    self:SetPosition(0, 0)
    self:SetSize(self.width, self.height)
    --self:SetBackColor(GetRandomColour())
    self:SetVisible(true)
    self:SetMouseVisible(false)
    self:SetBackground(0x411AE441) --0x41000912 ice --0x411AE441 blood --0x41142E03  0x4114B070
    self:SetStretchMode(1)
    self:SetSize(Turbine.UI.Display.GetWidth(), Turbine.UI.Display.GetHeight())
    self:SetOpacity(0)

end

function Aura:Adjust(value)
    self:SetOpacity(1 - value)
end