MoveGrid = class(Turbine.UI.Window)
function MoveGrid:Constructor()
    Turbine.UI.Window.Constructor(self)
    self:SetSize(Turbine.UI.Display.GetWidth(), Turbine.UI.Display.GetHeight())
    self:SetPosition(0, 0)
    self:SetVisible(true)
    self:SetMouseVisible(false)
    self:SetZOrder(-1)
    if Settings.ShowMoveGrid then
        self:SetBackColor(Turbine.UI.Color(0.4, 1, 1, 1))
    else
        self:SetBackColor(nil)
    end

    self.count = 0

    self.BigVerticalLines = {}
    self.SmallVerticalLines = {}

    for i = 1, math.ceil(Turbine.UI.Display.GetWidth()/100), 1 do
        self.BigVerticalLines[i] = Turbine.UI.Control()
        self.BigVerticalLines[i]:SetParent(self)
        self.BigVerticalLines[i]:SetSize(2, Turbine.UI.Display.GetHeight())
        self.BigVerticalLines[i]:SetPosition((i - 1) * 100, 0)
        self.BigVerticalLines[i]:SetBackColor(Turbine.UI.Color.Black)
        self.BigVerticalLines[i]:SetMouseVisible(false)
        self.BigVerticalLines[i]:SetVisible(Settings.ShowMoveGrid)
    end

    for i = 1, math.ceil(Turbine.UI.Display.GetWidth()/10), 1 do
        self.SmallVerticalLines[i] = Turbine.UI.Control()
        self.SmallVerticalLines[i]:SetParent(self)
        self.SmallVerticalLines[i]:SetSize(1, Turbine.UI.Display.GetHeight())
        self.SmallVerticalLines[i]:SetPosition((i - 1) * 10, 0)
        self.SmallVerticalLines[i]:SetBackColor(Turbine.UI.Color.Black)
        self.SmallVerticalLines[i]:SetMouseVisible(false)
        self.SmallVerticalLines[i]:SetVisible(Settings.ShowMoveGrid)
    end

    self.BigHorizantalLines = {}
    self.SmallHorizantalLines = {}

    for i = 1, math.ceil(Turbine.UI.Display.GetHeight()/100), 1 do
        self.BigHorizantalLines[i] = Turbine.UI.Control()
        self.BigHorizantalLines[i]:SetParent(self)
        self.BigHorizantalLines[i]:SetSize(Turbine.UI.Display.GetWidth(), 2)
        self.BigHorizantalLines[i]:SetPosition(0, (i - 1) * 100)
        self.BigHorizantalLines[i]:SetBackColor(Turbine.UI.Color.Black)
        self.BigHorizantalLines[i]:SetMouseVisible(false)
        self.BigHorizantalLines[i]:SetVisible(Settings.ShowMoveGrid)
    end

    for i = 1, math.ceil(Turbine.UI.Display.GetHeight()/10), 1 do
        self.SmallHorizantalLines[i] = Turbine.UI.Control()
        self.SmallHorizantalLines[i]:SetParent(self)
        self.SmallHorizantalLines[i]:SetSize(Turbine.UI.Display.GetWidth(), 1)
        self.SmallHorizantalLines[i]:SetPosition(0, (i - 1) * 10)
        self.SmallHorizantalLines[i]:SetBackColor(Turbine.UI.Color.Black)
        self.SmallHorizantalLines[i]:SetMouseVisible(false)
        self.SmallHorizantalLines[i]:SetVisible(Settings.ShowMoveGrid)
    end

    self.settingsBoxWidth = 200
    self.settingsBoxHeight = 90
    self.collapsed = false

    self.SettingsBoxBackground = Turbine.UI.Control()
    self.SettingsBoxBackground:SetParent(self)
    self.SettingsBoxBackground:SetPosition(Turbine.UI.Display.GetWidth() / 2 - self.settingsBoxWidth / 2, 0)
    self.SettingsBoxBackground:SetSize(self.settingsBoxWidth, self.settingsBoxHeight)
    self.SettingsBoxBackground:SetBackColor(Turbine.UI.Color.Black)

    self.SettingsBox = Turbine.UI.Control()
    self.SettingsBox:SetParent(self.SettingsBoxBackground)
    self.SettingsBox:SetPosition(1, 0)
    self.SettingsBox:SetSize(self.settingsBoxWidth - 2, self.settingsBoxHeight - 1)
    self.SettingsBox:SetBackColor(Turbine.UI.Color(0.4, 0.7, 0.7, 0.7))

    self.gridBox = Turbine.UI.Lotro.CheckBox()
    self.gridBox:SetParent(self.SettingsBox)
    self.gridBox:SetPosition(20, 5)
    self.gridBox:SetSize(self.SettingsBox:GetWidth() - self.gridBox:GetLeft(), 20)
    self.gridBox:SetText("Show Grid")
    self.gridBox:SetChecked(Settings.ShowMoveGrid)
    self.gridBox:SetBackColor(Turbine.UI.Color(0.4, 0.7, 0.7, 0.7))
    self.gridBox.CheckedChanged = function()
        Settings.ShowMoveGrid = self.gridBox:IsChecked()

        for _, v in pairs(self.BigVerticalLines) do
            v:SetVisible(Settings.ShowMoveGrid)
        end
        for _, v in pairs(self.SmallVerticalLines) do
            v:SetVisible(Settings.ShowMoveGrid)
        end
        for _, v in pairs(self.BigHorizantalLines) do
            v:SetVisible(Settings.ShowMoveGrid)
        end
        for _, v in pairs(self.SmallHorizantalLines) do
            v:SetVisible(Settings.ShowMoveGrid)
        end

        if Settings.ShowMoveGrid then
            self:SetBackColor(Turbine.UI.Color(0.4, 1, 1, 1))
        else
            self:SetBackColor(nil)
        end

    end

    self.snapBox = Turbine.UI.Lotro.CheckBox()
    self.snapBox:SetParent(self.SettingsBox)
    self.snapBox:SetPosition(20, 25)
    self.snapBox:SetSize(self.SettingsBox:GetWidth() - self.snapBox:GetLeft(), 20)
    self.snapBox:SetText("Snap Mode")
    self.snapBox:SetChecked(Settings.MoveSnap)
    self.snapBox:SetBackColor(Turbine.UI.Color(0.4, 0.7, 0.7, 0.7))
    self.snapBox.CheckedChanged = function()
        Settings.MoveSnap = self.snapBox:IsChecked()
    end

    self.CollapseBox = Turbine.UI.Button()
    self.CollapseBox:SetParent(self.SettingsBox)
    self.CollapseBox:SetText("^")
    self.CollapseBox:SetSize(self.SettingsBox:GetWidth(), 20)
    self.CollapseBox:SetPosition(0, self.SettingsBox:GetHeight() - self.CollapseBox:GetHeight())
    self.CollapseBox:SetBackColor(Turbine.UI.Color(0.6, 0.3, 0.3, 0.3))
    self.CollapseBox.MouseEnter = function()
        self.CollapseBox:SetBackColor(Turbine.UI.Color(0.6, 0.6, 0.6, 0.6))
    end
    self.CollapseBox.MouseLeave = function()
        self.CollapseBox:SetBackColor(Turbine.UI.Color(0.6, 0.3, 0.3, 0.3))
    end
    self.CollapseBox.MouseClick = function()
        self.CollapseBox:SetBackColor(Turbine.UI.Color(0.9, 0.6, 0.6, 0.6))

        if self.collapsed then
            self.SettingsBoxBackground:SetSize(self.settingsBoxWidth, self.settingsBoxHeight)
            self.SettingsBox:SetSize(self.settingsBoxWidth - 2, self.settingsBoxHeight - 1)
            self.CollapseBox:SetPosition(0, self.SettingsBox:GetHeight() - self.CollapseBox:GetHeight())
            self.CollapseBox:SetText("^")
        else
            self.SettingsBoxBackground:SetSize(self.settingsBoxWidth, self.CollapseBox:GetHeight() + 1)
            self.SettingsBox:SetSize(self.settingsBoxWidth - 2, self.CollapseBox:GetHeight())
            self.CollapseBox:SetPosition(0, 0)
            self.CollapseBox:SetText("V")
        end

        self.collapsed = not self.collapsed

    end

    
    self.closeButton = Turbine.UI.Lotro.Button()
    self.closeButton:SetParent(self.SettingsBox)
    self.closeButton:SetPosition(20, 45)
    self.closeButton:SetSize(self.SettingsBox:GetWidth() - self.gridBox:GetLeft(), 20)
    self.closeButton:SetText("Close All")
    self.closeButton.Click = function()
        MoveBoxFactory.CloseAll()
    end
end

function MoveGrid:SubScribe()
    self.count = self.count + 1
    self:SetState()
end

function MoveGrid:UnSubScribe()
    self.count = self.count - 1
    self:SetState()
end

function MoveGrid:SetState()
    self:SetVisible(self.count > 0)
end
