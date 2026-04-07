OptionOptions = class(BaseOptionsWindow)
function OptionOptions:Constructor()
    local T = PrimeTheme

    -- Create option pages
    local pages = {}
    pages["Player"] = VitalOptionsWindow()
    pages["Target"] = TargetOptionsWindow()
    pages["Global"] = GlobalOptionsWindow()
    pages["Classic"] = ClassicOptionwsWindow()
    pages["Advanced"] = PlayerOptionsWindow()
    pages["Colours"] = ClassColourOptionsWindow()

    BaseOptionsWindow.Constructor(self, "Options", pages)
end

VitalOptionsWindow = class(Turbine.UI.Control)
function VitalOptionsWindow:Constructor()
    local T = PrimeTheme
    Turbine.UI.Control.Constructor(self)
    self:SetVisible(false)

    local SingleBackground = Turbine.UI.Control()
    SingleBackground:SetParent(self)
    SingleBackground:SetPosition(90 - 2, 40 - 2)
    SingleBackground:SetSize(420 + 4, 420 + 4)
    SingleBackground:SetBackColor(T.Colors.Border)

    local SingleContent = Turbine.UI.Control()
    SingleContent:SetParent(self)
    SingleContent:SetPosition(90, 40)
    SingleContent:SetSize(420, 420)
    SingleContent:SetBackColor(T.Colors.BackgroundMedium)

    local DescriptionLabel = Turbine.UI.Label()
    DescriptionLabel:SetParent(self)
    DescriptionLabel:SetTextAlignment(Turbine.UI.ContentAlignment.TopLeft)
    DescriptionLabel:SetFont(T.Fonts.Subtitle)
    DescriptionLabel:SetText("Most UI options will also affect target vitals UI when enabled")
    DescriptionLabel:SetPosition(90, 40)
    DescriptionLabel:SetSize(420, 30)

    local EffectBox1 = Turbine.UI.Lotro.CheckBox()
    EffectBox1:SetParent(SingleContent)
    EffectBox1:SetPosition(10, 50)
    EffectBox1:SetSize(200, 20)
    EffectBox1:SetChecked(Settings.EffectVersion == 1)
    EffectBox1:SetText("Lotro Effect Style")
    EffectBox1:SetVisible(true)

    local EffectBox2 = Turbine.UI.Lotro.CheckBox()
    EffectBox2:SetParent(SingleContent)
    EffectBox2:SetPosition(10, 70)
    EffectBox2:SetSize(200, 20)
    EffectBox2:SetChecked(Settings.EffectVersion == 2)
    EffectBox2:SetText("WoW Effect Style")
    EffectBox2:SetVisible(true)

    EffectBox1.CheckedChanged = function()
        if EffectBox1:IsChecked() then
            Settings.EffectVersion = 1
            EffectBox2:SetChecked(false)
        end
        Options:ChangesMade()
    end

    EffectBox2.CheckedChanged = function()
        if EffectBox2:IsChecked() then
            Settings.EffectVersion = 2
            EffectBox1:SetChecked(false)
        end
        Options:ChangesMade()
    end

    self.SplitButton = Turbine.UI.Lotro.Button()
    self.SplitButton:SetParent(SingleContent)
    self.SplitButton:SetSize(115, 40)
    self.SplitButton:SetPosition(0, 100)
    self.SplitButton:SetText("Split Preset")

    self.SplitButton.Click = function()
        FrameHandlerObject:Reload(GetSlimSplitPreset())
        ReloadPlugin()
    end

    self.BigButton = Turbine.UI.Lotro.Button()
    self.BigButton:SetParent(SingleContent)
    self.BigButton:SetSize(115, 40)
    self.BigButton:SetPosition(0, 130)
    self.BigButton:SetText("Big Preset")

    self.BigButton.Click = function()
        FrameHandlerObject:Reload(GetBigPreset())
        ReloadPlugin()
    end

    self.ColourButton = Turbine.UI.Lotro.Button()
    self.ColourButton:SetParent(SingleContent)
    self.ColourButton:SetSize(115, 40)
    self.ColourButton:SetPosition(0, 160)
    self.ColourButton:SetText("Reset Colours")

    self.ColourButton.Click = function()
        FrameHandlerObject:Reload(nil, GetColourPreset())
        ReloadPlugin()
    end
end

TargetOptionsWindow = class(Turbine.UI.Control)
function TargetOptionsWindow:Constructor()
    local T = PrimeTheme
    Turbine.UI.Control.Constructor(self)
    self:SetVisible(false)

    local SingleBackground = Turbine.UI.Control()
    SingleBackground:SetParent(self)
    SingleBackground:SetPosition(90 - 2, 40 - 2)
    SingleBackground:SetSize(420 + 4, 420 + 4)
    SingleBackground:SetBackColor(T.Colors.Border)

    local SingleContent = Turbine.UI.Control()
    SingleContent:SetParent(self)
    SingleContent:SetPosition(90, 40)
    SingleContent:SetSize(420, 420)
    SingleContent:SetBackColor(T.Colors.BackgroundMedium)

    local DescriptionLabel = Turbine.UI.Label()
    DescriptionLabel:SetParent(self)
    DescriptionLabel:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
    DescriptionLabel:SetFont(T.Fonts.Title)
    DescriptionLabel:SetText("Target Settings")
    DescriptionLabel:SetPosition(90, 40)
    DescriptionLabel:SetSize(220, 30)

    local EffectBox = Turbine.UI.Lotro.CheckBox()
    EffectBox:SetParent(SingleContent)
    EffectBox:SetPosition(10, 50)
    EffectBox:SetSize(200, 20)
    EffectBox:SetChecked(Settings.TargetEnabled)
    EffectBox:SetText("Enabled")
    EffectBox:SetVisible(true)

    EffectBox.CheckedChanged = function()
        Settings.TargetEnabled = EffectBox:IsChecked()
        Options:ChangesMade()
    end

    local WarnLabel = Turbine.UI.Label()
    WarnLabel:SetParent(SingleContent)
    WarnLabel:SetTextAlignment(Turbine.UI.ContentAlignment.TopLeft)
    WarnLabel:SetFont(T.Fonts.Subtitle)
    WarnLabel:SetText("Effect tracking on targets is not accurate due to API limitations and might impact client performance")
    WarnLabel:SetPosition(10, 70)
    WarnLabel:SetSize(370, 40)

    local EffectBox1 = Turbine.UI.Lotro.CheckBox()
    EffectBox1:SetParent(SingleContent)
    EffectBox1:SetPosition(10, 110)
    EffectBox1:SetSize(700, 20)
    EffectBox1:SetChecked(Settings.TargetBuffTracking)
    EffectBox1:SetText("Effect tracking ")
    EffectBox1:SetVisible(true)

    EffectBox1.CheckedChanged = function()
        Settings.TargetBuffTracking = EffectBox1:IsChecked()
        Options:ChangesMade()
    end

    local EffectBox2 = Turbine.UI.Lotro.CheckBox()
    EffectBox2:SetParent(SingleContent)
    EffectBox2:SetPosition(10, 130)
    EffectBox2:SetSize(700, 20)
    EffectBox2:SetChecked(Settings.BuffTracking)
    EffectBox2:SetText("Buff tracking ")
    EffectBox2:SetVisible(true)

    EffectBox2.CheckedChanged = function()
        Settings.BuffTracking = EffectBox2:IsChecked()
        Options:ChangesMade()
    end

    local EffectBox3 = Turbine.UI.Lotro.CheckBox()
    EffectBox3:SetParent(SingleContent)
    EffectBox3:SetPosition(10, 150)
    EffectBox3:SetSize(700, 20)
    EffectBox3:SetChecked(Settings.DebuffTracking)
    EffectBox3:SetText("Debuff tracking ")
    EffectBox3:SetVisible(true)

    EffectBox3.CheckedChanged = function()
        Settings.DebuffTracking = EffectBox3:IsChecked()
        Options:ChangesMade()
    end
end

GlobalOptionsWindow = class(Turbine.UI.Control)
function GlobalOptionsWindow:Constructor()
    local T = PrimeTheme
    Turbine.UI.Control.Constructor(self)
    self:SetVisible(false)

    local SingleBackground = Turbine.UI.Control()
    SingleBackground:SetParent(self)
    SingleBackground:SetPosition(90 - 2, 40 - 2)
    SingleBackground:SetSize(420 + 4, 420 + 4)
    SingleBackground:SetBackColor(T.Colors.Border)

    local SingleContent = Turbine.UI.Control()
    SingleContent:SetParent(self)
    SingleContent:SetPosition(90, 40)
    SingleContent:SetSize(420, 420)
    SingleContent:SetBackColor(T.Colors.BackgroundMedium)

    local DescriptionLabel = Turbine.UI.Label()
    DescriptionLabel:SetParent(self)
    DescriptionLabel:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
    DescriptionLabel:SetFont(T.Fonts.Title)
    DescriptionLabel:SetText("Global Settings")
    DescriptionLabel:SetPosition(90, 40)
    DescriptionLabel:SetSize(220, 30)

    local EffectBox = Turbine.UI.Lotro.CheckBox()
    EffectBox:SetParent(SingleContent)
    EffectBox:SetPosition(10, 50)
    EffectBox:SetSize(200, 20)
    EffectBox:SetChecked(Settings.PercentageShown)
    EffectBox:SetText("Percentage")
    EffectBox:SetVisible(true)

    EffectBox.CheckedChanged = function()
        Settings.PercentageShown = EffectBox:IsChecked()
        Options:ChangesMade()
    end

    local EffectBox1 = Turbine.UI.Lotro.CheckBox()
    EffectBox1:SetParent(SingleContent)
    EffectBox1:SetPosition(10, 90)
    EffectBox1:SetSize(200, 20)
    EffectBox1:SetChecked(Settings.NumberMethod == 1)
    EffectBox1:SetText("No number formatting")
    EffectBox1:SetVisible(true)

    local EffectBox2 = Turbine.UI.Lotro.CheckBox()
    EffectBox2:SetParent(SingleContent)
    EffectBox2:SetPosition(10, 110)
    EffectBox2:SetSize(200, 20)
    EffectBox2:SetChecked(Settings.NumberMethod == 2)
    EffectBox2:SetText("Normal number formatting")
    EffectBox2:SetVisible(true)

    EffectBox1.CheckedChanged = function()
        if EffectBox1:IsChecked() then
            Settings.NumberMethod = 1
            EffectBox2:SetChecked(false)
        end
        Options:ChangesMade()
    end

    EffectBox2.CheckedChanged = function()
        if EffectBox2:IsChecked() then
            Settings.NumberMethod = 2
            EffectBox1:SetChecked(false)
        end
        Options:ChangesMade()
    end

    local EffectBox3 = Turbine.UI.Lotro.CheckBox()
    EffectBox3:SetParent(SingleContent)
    EffectBox3:SetPosition(10, 150)
    EffectBox3:SetSize(200, 20)
    EffectBox3:SetChecked(Settings.Aura)
    EffectBox3:SetText("Blood aura")
    EffectBox3:SetVisible(true)

    EffectBox3.CheckedChanged = function()
        Settings.Aura = EffectBox3:IsChecked()
        Options:ChangesMade()
    end
end

ClassicOptionwsWindow = class(Turbine.UI.Control)
function ClassicOptionwsWindow:Constructor()
    local T = PrimeTheme
    Turbine.UI.Control.Constructor(self)
    self:SetVisible(false)

    local SingleBackground = Turbine.UI.Control()
    SingleBackground:SetParent(self)
    SingleBackground:SetPosition(90 - 2, 40 - 2)
    SingleBackground:SetSize(420 + 4, 420 + 4)
    SingleBackground:SetBackColor(T.Colors.Border)

    local SingleContent = Turbine.UI.Control()
    SingleContent:SetParent(self)
    SingleContent:SetPosition(90, 40)
    SingleContent:SetSize(420, 420)
    SingleContent:SetBackColor(T.Colors.BackgroundMedium)

    local DescriptionLabel = Turbine.UI.Label()
    DescriptionLabel:SetParent(self)
    DescriptionLabel:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
    DescriptionLabel:SetFont(T.Fonts.Title)
    DescriptionLabel:SetText("Classic Frame")
    DescriptionLabel:SetPosition(90, 40)
    DescriptionLabel:SetSize(220, 30)

    local EffectBox = Turbine.UI.Lotro.CheckBox()
    EffectBox:SetParent(SingleContent)
    EffectBox:SetPosition(10, 50)
    EffectBox:SetSize(200, 20)
    EffectBox:SetChecked(Settings.ClassicEnabled)
    EffectBox:SetText("Enable")
    EffectBox:SetVisible(true)

    EffectBox.CheckedChanged = function()
        Settings.ClassicEnabled = EffectBox:IsChecked()
        Options:ChangesMade()
    end

    local EffectBox1 = Turbine.UI.Lotro.CheckBox()
    EffectBox1:SetParent(SingleContent)
    EffectBox1:SetPosition(10, 90)
    EffectBox1:SetSize(200, 20)
    EffectBox1:SetChecked(Settings.ClassicOnlyShowCurrent)
    EffectBox1:SetText("Only show current value")
    EffectBox1:SetVisible(true)

    EffectBox1.CheckedChanged = function()
        Settings.ClassicOnlyShowCurrent = EffectBox1:IsChecked()
        Options:ChangesMade()
    end

    local EffectBox2 = Turbine.UI.Lotro.CheckBox()
    EffectBox2:SetParent(SingleContent)
    EffectBox2:SetPosition(10, 110)
    EffectBox2:SetSize(200, 20)
    EffectBox2:SetChecked(Settings.ClassicPercentage)
    EffectBox2:SetText("Show percentage")
    EffectBox2:SetVisible(true)

    EffectBox2.CheckedChanged = function()
        Settings.ClassicPercentage = EffectBox2:IsChecked()
        Options:ChangesMade()
    end

    -- PVP icon dropdown
    local PvpButton = Turbine.UI.Lotro.Button()
    PvpButton:SetParent(SingleContent)
    PvpButton:SetSize(300, 15)
    PvpButton:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
    PvpButton:SetMouseVisible(true)
    PvpButton:SetPosition(100, 200)
    PvpButton:SetText("PVP icon: " .. tostring(Settings.ClassicPVP))

    local pvpMenu = Turbine.UI.ContextMenu()
    local pvpMenuItems = pvpMenu:GetItems()
    local sortedPvp = {}
    for key, _ in pairs(PvpIcons) do table.insert(sortedPvp, key) end
    table.sort(sortedPvp)
    for _, name in pairs(sortedPvp) do
        local menuItem = Turbine.UI.MenuItem(name)
        menuItem.Click = function()
            Settings.ClassicPVP = name
            PvpButton:SetText("PVP icon: " .. tostring(name))
        end
        pvpMenuItems:Add(menuItem)
    end
    PvpButton.Click = function() pvpMenu:ShowMenu() end

    -- Cover dropdown
    local CoverButton = Turbine.UI.Lotro.Button()
    CoverButton:SetParent(SingleContent)
    CoverButton:SetSize(300, 15)
    CoverButton:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
    CoverButton:SetMouseVisible(true)
    CoverButton:SetPosition(100, 220)
    CoverButton:SetText("Cover: " .. tostring(Settings.ClassicCover))

    local coverMenu = Turbine.UI.ContextMenu()
    local coverMenuItems = coverMenu:GetItems()
    local sortedCovers = {}
    for key, _ in pairs(Covers) do table.insert(sortedCovers, key) end
    table.sort(sortedCovers)
    for _, name in pairs(sortedCovers) do
        local menuItem = Turbine.UI.MenuItem(name)
        menuItem.Click = function()
            Settings.ClassicCover = name
            CoverButton:SetText("Cover: " .. tostring(name))
        end
        coverMenuItems:Add(menuItem)
    end
    CoverButton.Click = function() coverMenu:ShowMenu() end

    -- Background dropdown
    local VitalButton = Turbine.UI.Lotro.Button()
    VitalButton:SetParent(SingleContent)
    VitalButton:SetSize(300, 15)
    VitalButton:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
    VitalButton:SetMouseVisible(true)
    VitalButton:SetPosition(100, 240)
    VitalButton:SetText("Background: " .. tostring(Settings.ClassicBackground))

    local bgMenu = Turbine.UI.ContextMenu()
    local bgMenuItems = bgMenu:GetItems()
    local sortedBgs = {}
    for key, _ in pairs(Backgrounds) do table.insert(sortedBgs, key) end
    table.sort(sortedBgs)
    for _, name in pairs(sortedBgs) do
        local menuItem = Turbine.UI.MenuItem(name)
        menuItem.Click = function()
            Settings.ClassicBackground = name
            VitalButton:SetText("Background: " .. tostring(name))
        end
        bgMenuItems:Add(menuItem)
    end
    VitalButton.Click = function() bgMenu:ShowMenu() end
end

plugin.GetOptionsPanel = function(self)
    local options = Turbine.UI.Control()
    options:SetSize(500, 400)

    local MasterOptionsButton = Turbine.UI.Lotro.Button()
    MasterOptionsButton:SetParent(options)
    MasterOptionsButton:SetPosition(100, 100)
    MasterOptionsButton:SetSize(200, 15)
    MasterOptionsButton:SetText("Open options panel")
    MasterOptionsButton:SetVisible(true)

    MasterOptionsButton.Click = function()
        if Options == nil then
            Options = OptionOptions()
        else
            Options:SetVisible(not(Options:IsVisible()))
        end
    end

    local MoveButton = Turbine.UI.Lotro.Button()
    MoveButton:SetParent(options)
    MoveButton:SetPosition(100, 20)
    MoveButton:SetSize(200, 15)
    MoveButton:SetText("Move")
    MoveButton:SetVisible(true)

    MoveButton.Click = function()
        if Vital then Vital:ToggleMove() end
        if TargetVital then TargetVital:ToggleMove() end
    end

    return options
end
