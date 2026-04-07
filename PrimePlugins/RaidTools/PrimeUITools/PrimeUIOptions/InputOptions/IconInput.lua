IconInput = class(BaseInputNode)
function IconInput:Constructor(width, text, currentValue, options, changeFunction)
    self:Initialise(width, 42, text)
    
    self.EffectTimerIconBox = Turbine.UI.Control()
    self.EffectTimerIconBox:SetParent(self.innerBlock)
    self.EffectTimerIconBox:SetPosition(50, 4)
    self.EffectTimerIconBox:SetSize(32,32)
    self.EffectTimerIconBox:SetBlendMode(Turbine.UI.BlendMode.AlphaBlend)
    pcall(self.EffectTimerIconBox.SetBackground, self.EffectTimerIconBox, tonumber(currentValue) or currentValue)
    self.EffectTimerIconBox:SetVisible(true)

    self.TimerIconTextBox = Turbine.UI.Lotro.TextBox()
    self.TimerIconTextBox:SetParent(self.innerBlock)
    self.TimerIconTextBox:SetSize(250, 20)
    self.TimerIconTextBox:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
    self.TimerIconTextBox:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold18)
    self.TimerIconTextBox:SetMouseVisible(false)
    self.TimerIconTextBox:SetPosition(90, 10)
    self.TimerIconTextBox:SetMultiline(false)
    self.TimerIconTextBox:SetText(currentValue)

    self.EffectTimerIconBox.MouseClick = function()
        local iconWindow = options:GetIconWindow()
        iconWindow:SetVisible(true) 
        iconWindow:Register(self.EffectTimerIconBox, self.TimerIconTextBox)
    end

    self.EffectTimerIconBox.MouseDoubleClick = function()
        self.EffectTimerIconBox:SetBackground(BackgroundHandler:GetBackground(0x41007F41))
        self.TimerIconTextBox:SetText(0x41007F41)
    end

    self.Button = Turbine.UI.Lotro.Button()
    self.Button:SetParent(self)
    self.Button:SetSize(130, 10)
    self.Button:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
    self.Button:SetMouseVisible(false)
    self.Button:SetPosition(345, 10)
    self.Button:SetText("Set New Icon")

    self.Button.Click = function()
        changeFunction(tostring(self.TimerIconTextBox:GetText()))
    end

    self.SizeChanged = function ()
        self.width = self:GetWidth()
        self:Format()
    end

    self:Format()
end

function IconInput:Format()
    self:InnerFormat()
end

function IconInput:Unload()
    self.TimerIconTextBox:SetParent(nil)
    self.EffectTimerIconBox:SetParent(nil)
    self.Button:SetParent(nil)
    self:InnerUnload()
end