CombatWindowHandler = class(Turbine.UI.Control)
function CombatWindowHandler:Constructor()
    self.windowData = LoadTable(Turbine.DataScope.Character, "PrimeParseWindows")
    self.windows = {}
    if self.windowData == nil then
        self.windowData = {}
        self:AddWindow()
    end
    Turbine.UI.Control.Constructor(self)
    self:SetWantsKeyEvents(true)

    _G.player = Turbine.Gameplay.LocalPlayer.GetInstance()
    _G.icons = GetIconLUT(_G.player)
    _G.classIcons = GetClassLUT()

    -- DPS colour
    self.itemBarColour = Turbine.UI.Color.DarkRed
    self.itemHoverColour = Turbine.UI.Color.IndianRed

    -- Heal colour
    self.itemBarColourHeal = Turbine.UI.Color.DarkGreen
    self.itemHoverColourHeal = Turbine.UI.Color.SeaGreen

    -- Power colour
    self.itemBarColourPower = Turbine.UI.Color.DarkBlue
    self.itemHoverColourPower = Turbine.UI.Color.Blue

    -- Buff colour
    self.itemBarColourBuff = Turbine.UI.Color.Teal
    self.itemHoverColourBuff = Turbine.UI.Color(0.26,0.67,0.67)

    -- Taken colour
    self.itemBarColourTaken = Turbine.UI.Color(0.15,0.15,0.15)
    self.itemHoverColourTaken = Turbine.UI.Color(0.28,0.28,0.28)

    -- Temporary morale
    self.itemBarColourTemporary = Turbine.UI.Color.Purple
    self.itemHoverColourTemporary = Turbine.UI.Color.MediumPurple

    for key, value in pairs(self.windowData) do
        if not(self.windows[key]) then
            self.windows[key] = UI.CombatWindow(value, key)
        end
    end

    self.KeyDown = function(sender, args)
        if args.Action == 268435635 then
            for key, value in pairs(self.windows) do
                value:SetVisible(not(value:IsVisible()))
            end
        end
    end
end

function CombatWindowHandler:Unload()
    for key, value in pairs(self.windows) do
        self.windows[key] = value:Unload()
    end
    SaveTable(Turbine.DataScope.Character, "PrimeParseWindows", self.windowData)
end

function CombatWindowHandler:UpdateWindowHeaderss(currentEncounterData)
    for _, combatWindow in pairs(self.windows) do
        DisplayFunctions.HandleHeadersOnly(combatWindow, currentEncounterData)
    end
end

function CombatWindowHandler:UpdateWindows(currentEncounterData)
    for _, combatWindow in pairs(self.windows) do
        combatWindow:Clear()
        combatWindow:UpdateTitleLabel(FormatTimeStringNoMilli((currentEncounterData.CombatEndTime or currentEncounterData.oldGameTime) - currentEncounterData.CombatStartTime))
        DisplayFunctions.HanldeDisplay(combatWindow, currentEncounterData)
        combatWindow:Sort()
    end
end

function CombatWindowHandler:Clear()
    if self.windows then
        for _, combatWindow in pairs(self.windows) do
            combatWindow:Clear()
            combatWindow:UpdateTitleLabel("0:00")
        end
    end
end

function CombatWindowHandler:AddHistory(data, id)
    if self.windows then
        for key, value in pairs(self.windows) do
            value.historyWindow:CreateListBoxItem(data, id)
        end
    end
end

function CombatWindowHandler:UpdateHistory(data)
    if self.windows then
        for key, value in pairs(self.windows) do
            value.historyWindow:UpdateHistory(data)
        end
    end
end

function CombatWindowHandler:AddWindow()
    table.insert(self.windowData, {
        ["WindowWidth"] = 300,
        ["WindowHeight"] = 200,
    
        ["WindowX"] = Turbine.UI.Display.GetWidth() / 2 - Settings.SmallCombatWindowWidth / 2,
        ["WindowY"] = Turbine.UI.Display.GetHeight() / 2 - Settings.SmallCombatWindowHeight / 2,

        ["Mode"] = "Damage",
    })

    for key, value in pairs(self.windowData) do
        if not(self.windows[key]) then
            self.windows[key] = UI.CombatWindow(value, key)
        end
    end
end

function CombatWindowHandler:RemoveWindow(id)
    self.windows[id]:Unload()
    self.windows[id]:Remove()
    self.windows[id] = nil
    self.windowData[id] = nil
end
