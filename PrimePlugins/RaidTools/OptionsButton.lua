OptionsButton=class(Turbine.UI.Window) 
function OptionsButton:Constructor()
    Turbine.UI.Window.Constructor(self)
    self:SetSize(120, 20)
    self:SetPosition(Settings.OX, Settings.OY)
    self:SetMouseVisible(false)
    self:SetZOrder(100)

    if Settings.OptionsButton == 1 then
    
        self.toggleButton = Turbine.UI.Lotro.Button()
        self.toggleButton:SetParent(self)
        self.toggleButton:SetText("Options")
        self.toggleButton:SetVisible(true)
        self.toggleButton:SetSize(120, 20)
    else
        self:SetSize(32, 32)
        self.toggleButton = Turbine.UI.Control()
        self.toggleButton:SetParent(self)
        self.toggleButton:SetVisible(true)
        self.toggleButton:SetBackground("PrimePlugins/RaidTools/Images/Primelogo.tga")
        self.toggleButton:SetStretchMode(2)
        self.toggleButton:SetStretchMode(1)
        self.toggleButton:SetSize(32, 32)
        --self.toggleButton:SetBackColor(Turbine.UI.Color.Red)
        --self.toggleButton:SetSize(24, 24)
    end

    self:SetVisible(true)

    self.VisibleChanged = function()
        self.toggleButton:SetVisible(self:IsVisible())
    end

    local menu = Turbine.UI.ContextMenu()
    local menuItems = menu:GetItems()

    local toggleMenu = Turbine.UI.ContextMenu()
    local toggleMenuItems = toggleMenu:GetItems()

    local windowMenu = Turbine.UI.ContextMenu()
    local windowMenuItems = windowMenu:GetItems()

    
    local actionMenu = Turbine.UI.ContextMenu()
    local actionMenuItems = actionMenu:GetItems()

    local moveMenu = Turbine.UI.ContextMenu()
    local moveMenuItems = moveMenu:GetItems()

    self.player = Turbine.Gameplay.LocalPlayer.GetInstance()
    self.party = self.player:GetParty()

    -- TOGGLE MENU

    -- Leader Window
    if Settings.LWEnabled then
        local leaderItem = Turbine.UI.MenuItem("Leader Window")
        toggleMenuItems:Add(leaderItem)

        leaderItem.Click = function(sender, args)
            leaderWindow:SetVisible(not leaderWindow:IsVisible())
        end
    end

    -- Log Window
    if Settings.LEnabled then
        local logItem = Turbine.UI.MenuItem("Log Window")
        toggleMenuItems:Add(logItem)

        logItem.Click = function(sender, args)
            logWindow:SetVisible(not logWindow:IsVisible())
        end
    end

    -- Skill Window
    --[[
    if tablelength(SkillAlerts.PlayerEffects[Player:GetClass()]) > 0 then
        local skillItem = Turbine.UI.MenuItem("Skill Window")
        toggleMenuItems:Add(skillItem)

        skillItem.Click = function(sender, args)
            skillWindow:SetVisible(not skillWindow:IsVisible())
        end
    end
    --]]
    
    -- Scroll Window
    local ScrollWindow = Turbine.UI.MenuItem("Party Window")
    toggleMenuItems:Add(ScrollWindow)
    ScrollWindow.Click = function()
        if self.party ~= nil then
            if not(ReadyCheck:IsVisible()) then
                ReadyCheck:SetVisible(true)
                ReadyCheck:MakeNewReadyCheck()
            end
        else
            ChatOutput("You are not in a party!")
        end
    end

    local Item = Turbine.UI.MenuItem("KBTracker")
    toggleMenuItems:Add(Item)
    Item.Click = function()
        if InstanceController:GetKillTracker() ~= nil then 
            Settings.KBVisible = not(Settings.KBVisible)
            InstanceController:GetKillTracker():SetVisible(Settings.KBVisible) 
        end
    end

    -- Close menu
    local toggleCloseItem = Turbine.UI.MenuItem("Close")
    toggleMenuItems:Add(toggleCloseItem)
    toggleCloseItem.Click = function(sender, args)
        toggleMenu:Close()
    end

    --

    -- WINDOW MENU

    --
	local loadedLembasData = LoadTable(Turbine.DataScope.Account, "PrimeLembasClickers")
    local toggleMenuItem = Turbine.UI.MenuItem("LembasClicker")
    windowMenuItems:Add(toggleMenuItem)
    toggleMenuItem.Click = function()
        if Lembas == nil then
            Lembas = Games.LembasClickerWindow(loadedLembasData)
            --Windows["StatWindow"] = Statwindow
        else
            Lembas:SetVisible(not(Lembas:IsVisible()))
        end
    end


    local toggleMenuItem = Turbine.UI.MenuItem("ColourGame")
    windowMenuItems:Add(toggleMenuItem)
    toggleMenuItem.Click = function()
        if IamBored == nil then
            IamBored = Iambored()
            --Windows["StatWindow"] = Statwindow
        else
            IamBored:SetVisible(not(IamBored:IsVisible()))
        end
    end

    local toggleMenuItem = Turbine.UI.MenuItem("Achievements")
    windowMenuItems:Add(toggleMenuItem)
    toggleMenuItem.Click = function()
        if AchievementWIndowInstance == nil then
            import "PrimePlugins.RaidTools.Achievements.AchievementWindow"
            AchievementWIndowInstance = PrimePlugins.RaidTools.Achievements.AchievementShowWindow()
            --Windows["StatWindow"] = Statwindow
        else
            AchievementWIndowInstance:SetVisible(not(AchievementWIndowInstance:IsVisible()))
        end
    end
    

    local toggleMenuItem = Turbine.UI.MenuItem("Stats")
    windowMenuItems:Add(toggleMenuItem)
    toggleMenuItem.Click = function()
        if Statwindow == nil then
            Statwindow = StatsUtils.Stats()
            --Windows["StatWindow"] = Statwindow
        else
            Statwindow:SetVisible(not(Statwindow:IsVisible()))
        end
    end
    
    -- Loot Window
    if Settings.LOEnabled then
        local lootItem = Turbine.UI.MenuItem("Instance Window")
        windowMenuItems:Add(lootItem)

        lootItem.Click = function(sender, args)
            if InstanceWindow then
                InstanceWindow:SetVisible(true)
            else
                InstanceWindow = Instances.InstanceInfoWindow()
            end
        end
    end

    -- Close menu
    local toggleCloseItem = Turbine.UI.MenuItem("Close")
    windowMenuItems:Add(toggleCloseItem)
    toggleCloseItem.Click = function(sender, args)
        windowMenu:Close()
    end

    --

    -- ACTION MENU

    --
    local toggleMenuItem = Turbine.UI.MenuItem("Clear Countdown")
    actionMenuItems:Add(toggleMenuItem)
    toggleMenuItem.Click = function()
        _G.countdownWindow:Countdown(-1)
    end

    local ReadyCheckItem = Turbine.UI.MenuItem("Ready Check")
    actionMenuItems:Add(ReadyCheckItem)
    ReadyCheckItem.Click = function()
        if self.party ~= nil then
            if self.party:GetLeader():GetName() == self.player:GetName() then
                ReadyHandler:ToggleButton(true)
            else
                ChatOutput("You are not the party leader!")
            end
        else
            ChatOutput("You are not in a party!")
        end
    end

    local ReloadItem = Turbine.UI.MenuItem("Force Reload")
    actionMenuItems:Add(ReloadItem)
    ReloadItem.Click = function()
        if self.party ~= nil then
            if self.party:GetLeader():GetName() == self.player:GetName() then
                RButton:SetVisible(not(RButton:IsVisible()))
            else
                ChatOutput("You are not the party leader!")
            end
        else
            ChatOutput("You are not in a party!")
        end
    end

    
    -- Close menu
    local closeItem = Turbine.UI.MenuItem("Close")
    actionMenuItems:Add(closeItem)
    closeItem.Click = function(sender, args)
        actionMenu:Close()
    end

    --

    -- MOVE MENU

    --

    -- Move Action Bars
    local moveActionItem = Turbine.UI.MenuItem("Move Action Bars")
    moveMenuItems:Add(moveActionItem)

    moveActionItem.Click = function(sender, args)
        if moveActionItem:GetText() == "Move Action Bars" then
            moveActionItem:SetText("Lock Action Bars")
        else
            moveActionItem:SetText("Move Action Bars")
        end
        MoveActionBars()
    end

    -- Move Windows
    local moveItems = Turbine.UI.MenuItem("Move Windows")
    moveMenuItems:Add(moveItems)

    moveItems.Click = function(sender, args)
        local mode = false
        if moveItems:GetText() == "Move Windows" then
            moveItems:SetText("Lock Windows")
            mode = true
        else
            moveItems:SetText("Move Windows")
        end
        MoveWindows(mode)
    end

    -- Move Timers
    local moveItems = Turbine.UI.MenuItem("Move Timers")
    moveMenuItems:Add(moveItems)

    moveItems.Click = function(sender, args)
        if moveItems:GetText() == "Move Timers" then
            moveItems:SetText("Lock Timers")
        else
            moveItems:SetText("Move Timers")
        end
        MoveTimers()
    end

    -- Move Timers
    local moveItems = Turbine.UI.MenuItem("Move PrimeUIs")
    moveMenuItems:Add(moveItems)

    moveItems.Click = function(sender, args)
        if moveItems:GetText() == "Move PrimeUIs" then
            moveItems:SetText("Lock PrimeUIs")
        else
            moveItems:SetText("Move PrimeUIs")
        end
        PrimeUIHandlerObject:MoveAll()
    end

    -- Move Timers
    local moveItems = Turbine.UI.MenuItem("Move All")
    moveMenuItems:Add(moveItems)

    moveItems.Click = function(sender, args)
        local mode = false
        if moveItems:GetText() == "Move All" then
            moveItems:SetText("Lock All")
            mode = true
        else
            moveItems:SetText("Move All")
        end
        MoveWindow(mode)
    end

    -- Close menu
    local closeItem = Turbine.UI.MenuItem("Close")
    moveMenuItems:Add(closeItem)
    closeItem.Click = function(sender, args)
        moveMenu:Close()
    end

    --

    --MAIN MENU

    --
    
    -- Reload plugin
    local reloadItem = Turbine.UI.MenuItem( "Reload plugin" )
    menuItems:Add(reloadItem)

    reloadItem.Click = function()
        if reloadWindow ~= nil then
            reloadWindow:SetVisible(not(reloadWindow:IsVisible()))
        end
        if reloadWindow:IsVisible() then
            reloadWindow:SetZOrder(1)
        end
    end

    local toggleMenuItem = Turbine.UI.MenuItem("Toggles")
    menuItems:Add(toggleMenuItem)
    toggleMenuItem.Click = function()
        toggleMenu:ShowMenu()
    end

    local toggleMenuItem = Turbine.UI.MenuItem("Windows")
    menuItems:Add(toggleMenuItem)
    toggleMenuItem.Click = function()
        windowMenu:ShowMenu()
    end

    local toggleMenuItem = Turbine.UI.MenuItem("PrimeUI")
    menuItems:Add(toggleMenuItem)
    toggleMenuItem.Click = function()
        if not(PUIO) then
            PUIO = PrimeUITools.PrimeUIOptions.PrimeUIOptions()
        end

        if PUIO then
            PUIO:SetVisible(true)
        end
    end

    local toggleMenuItem = Turbine.UI.MenuItem("Loot")
    menuItems:Add(toggleMenuItem)
    toggleMenuItem.Click = function()
        if LootWindow then
            LootWindow:SetVisible(true)
        else
            LootWindow = LootUtils.TableWindow(LootHandler)
        end
    end

    local travelMenuItem = Turbine.UI.MenuItem("Travels")
    menuItems:Add(travelMenuItem)
    travelMenuItem.Click = function()
        if _G.TravelSkillWindow then
            _G.TravelSkillWindow:SetVisible(true)
        else
            _G.TravelSkillWindow = Data.TravelWindow()
        end
    end


    local toggleMenuItem = Turbine.UI.MenuItem("Options")
    menuItems:Add(toggleMenuItem)
    toggleMenuItem.Click = function()
        if MasterOptions == nil then
            MasterOptions = OptionOptions(false)
            --Windows["OptionsWindow"] = MasterOptions
        else
            MasterOptions:SetVisible(not(MasterOptions:IsVisible()))
        end
    end

    local toggleMenuItem = Turbine.UI.MenuItem("Old Options")
    menuItems:Add(toggleMenuItem)
    toggleMenuItem.Click = function()
        if OldOptions == nil then
            OldOptions = OptionOptions(true)
            --Windows["OptionsWindow"] = MasterOptions
        else
            OldOptions:SetVisible(not(OldOptions:IsVisible()))
        end
    end

    local toggleMenuItem = Turbine.UI.MenuItem("Actions")
    menuItems:Add(toggleMenuItem)
    toggleMenuItem.Click = function()
        actionMenu:ShowMenu()
    end

    local toggleMenuItem = Turbine.UI.MenuItem("Move")
    menuItems:Add(toggleMenuItem)
    toggleMenuItem.Click = function()
        moveMenu:ShowMenu()
    end

    -- Close menu
    local closeItem = Turbine.UI.MenuItem("Close")
    menuItems:Add(closeItem)
    closeItem.Click = function(sender, args)
        menu:Close()
    end

    
    -- Rat Tracker
    --if Settings.REnabled then
    --    local ratItem = Turbine.UI.MenuItem( "Toggle Rat Tracker")
    --    menuItems:Add(ratItem)

    --    ratItem.Click = function(sender, args)
    --        ratTracker:SetVisible(not ratTracker:IsVisible())
    --    end
    --end

    -- Plugin Options
    --local pluginOptionsItem = Turbine.UI.MenuItem("Open Plugin Options")
    --menuItems:Add(pluginOptionsItem)
    --pluginOptionsItem.Click = function(sender, args)
    --    Turbine.PluginManager.ShowOptions(plugin)
    --end

    

    if Settings.OptionsButton == 1 then
        self.toggleButton.Click = function()
            menu:ShowMenu()
        end
    else
        self.toggleButton.MouseClick = function()
            menu:ShowMenu()
        end
    end

    self.Moving = false

    self.toggleButton.MouseDown = function(sender,args)
        self.MoveX = args.X
        self.MoveY = args.Y
        self.Moving = true
    end

    self.toggleButton.MouseUp = function()
        self.Moving = false
    end

    self.toggleButton.MouseMove = function(sender,args)
        if self.Moving then
          local newLeft = self:GetLeft() - (self.MoveX - args.X)
          local newTop = self:GetTop() - (self.MoveY - args.Y)
          if newLeft < 0 then newLeft = 0 end
          if newTop < 0 then newTop = 0 end
          if newLeft > (Turbine.UI.Display.GetWidth() - self:GetWidth()) then
            newLeft = Turbine.UI.Display.GetWidth() - self:GetWidth() end
          if newTop > (Turbine.UI.Display.GetHeight() - self:GetHeight()) then
            newTop = Turbine.UI.Display.GetHeight() - self:GetHeight() end
          self:SetPosition(newLeft,newTop)
          Settings.OX = newLeft
          Settings.OY = newTop
        end
    end
end

ReloadWindow = class(Turbine.UI.Lotro.Window)
function ReloadWindow:Constructor()
    Turbine.UI.Lotro.Window.Constructor(self)
    local width = 400
    local height = 150
    self:SetSize(width,height)
    self:SetPosition( math.floor(Turbine.UI.Display.GetWidth() / 2 - (width/2)), math.floor(Turbine.UI.Display.GetHeight() / 2 - (height /2) - 2))
    self:SetWantsKeyEvents(true)
    self:SetText("Reload")
    self:SetVisible(false)
    self:SetZOrder(1)

    self.confirmLabel = Turbine.UI.Label()
    self.confirmLabel:SetVisible(true)
    --self.confirmLabel:SetFont(labelFont)
    self.confirmLabel:SetText("Are you sure you want to reload the plugin?")
    self.confirmLabel:SetForeColor(Turbine.UI.Color(1, 1, 1))
    self.confirmLabel:SetParent(self)
    self.confirmLabel:SetSize(400, 40)
    self.confirmLabel:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
    self.confirmLabel:SetPosition(0, 40)

    self.reloadButton = Turbine.UI.Lotro.Button()
    --self.reloadButton:SetPosition(self:GetWidth()/3*2 - self.clearButton:GetWidth()/2, 160)
    self.reloadButton:SetText("Yes [Enter]")
    self.reloadButton:SetWidth(100)
    self.reloadButton:SetParent(self)
    self.reloadButton:SetPosition(100, 100)

    self.reloadButton.Click = function()
        ReloadPlugin(true)
    end

    self.cancelButton = Turbine.UI.Lotro.Button()
    --self.cancelButton:SetPosition(self:GetWidth()/3*2 - self.clearButton:GetWidth()/2, 160)
    self.cancelButton:SetText("No [ESC]")
    self.cancelButton:SetWidth(100)
    self.cancelButton:SetParent(self)
    self.cancelButton:SetPosition(200, 100)

    self.cancelButton.Click = function()
        self:SetVisible(false)
    end

    self.KeyDown = function(sender, args)
        if self:IsVisible() then
            if args["Action"] == 145 then
                if self:IsVisible() then self:SetVisible(false) end
            elseif args["Action"] == 162 then
                ReloadPlugin(true)
            end
        end
    end

end


ReloadButton = class(Turbine.UI.Window)
function ReloadButton:Constructor()
    local buttonUpdate = Turbine.Engine.GetGameTime()
    Turbine.UI.Window.Constructor(self)
    self:SetSize(32, 32)
    --self:SetBackColor(Turbine.UI.Color(0, 0, 0))
    self:SetVisible(false)
    self:SetPosition(math.floor( Turbine.UI.Display.GetWidth() / 2 - 16), math.floor( Turbine.UI.Display.GetHeight() / 2 - 16))
    self:SetMouseVisible(true)
    self:SetWantsKeyEvents(true)
    --self:SetWantsUpdates(true)

    self.readyButton = Turbine.UI.Lotro.Quickslot()
    self.readyButton:SetParent(self)
    self.readyButton:SetUseOnRightClick(false)
    self.readyButton:SetShortcut()
    self.readyButton:SetParent(self)
    self.readyButton:SetMouseVisible(true)
    self.readyButton:SetWantsKeyEvents(true)
    self.readyButton:SetSize(32, 32)
    self.readyButton:SetWantsUpdates(true)

    self.VisibleChanged = function()
        if Party ~= nil then 
            local channel = "f"
            if Party:GetMemberCount() > 6 then
                channel = "ra"
            end
            self.readyButton:SetShortcut(Turbine.UI.Lotro.Shortcut(Turbine.UI.Lotro.ShortcutType.Alias, "/" .. channel .. " " .. " Force Reload"))
        end
    end
end