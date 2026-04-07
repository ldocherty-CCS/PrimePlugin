local logger = PrimePlugins.PrimeCore.ErrorHandling.CreateOrGetLogger("PrimeUIObject", PrimePlugins.PrimeCore.ErrorHandling.LoggerType.PrimeUI)

PrimeUI = class(PrimePlugins.PrimeCore.Handlers.UI.PrimeWindow)
function PrimeUI:Constructor(metadata, codeData)
    PrimePlugins.PrimeCore.Handlers.UI.PrimeWindow.Constructor(self)
    self:SetMouseVisible(false)

    logger:Debug(string.format("Creating PrimeUIObject %s", metadata.Name))

    self.debugMode = metadata["Debug Mode"] or false

    self.debugOutput = function(sender, message)
        if self.debugMode then DirectChatOutput("<rgb=#00FF00>" .. tostring(message) .. "</rgb>") end
    end

    self:debugOutput("Loading PrimeUI \"" .. tostring(metadata.Name) .. "\" in debug mode")

    self.data = metadata.PrimeUI
    self.metaData = metadata
    self.width = 0
    self.height = 300
    self.currentHeight = 0
    self.groupMode = metadata.AdvancedMode

    self.moveMode = false

    self.player = Turbine.Gameplay.LocalPlayer.GetInstance()
    self.playerClass = self.player:GetClass()
    self.ClassAttr = self.player:GetClassAttributes()

    if self.groupMode then
        self:SetSize(Turbine.UI.Display.GetWidth(), Turbine.UI.Display.GetHeight())
    else
        self:SetPosition(metadata.X, metadata.Y)
    end

    self:SetVisible(true)
    self:SetMouseVisible(false)
    
    self.hideState = {}

    self.codeData = codeData or {}
    self.codeSessionData = {}
    self.userVars = {}
    self.loaded = false

    self.loadedElements = {}

    self.FireEventTrigger = function(sender, event, args)
        if type(event)=="function" then
            event(args)
        else
            if type(event)=="table" then
                for i=1,#event do
                    if type(event[i])=="function" then
                        event[i](args)
                    end
                end
            end
        end
    end

    self.ooc = metadata.OOCLoad
    self.ic = metadata.ICLoad

    self.callbacks = {}
    self.eventCallbacks = {}
    self.skillCallbacks = {}
    self.playerCallbacks = {}
    self.attrCallbacks = {}
    self.effectAddedCallbacks = {}
    self.effectRemovedCallbacks = {}
    self.playerChatCallback = {}
    self.enemyChatCallback = {}
    self.sayChatCallback = {}
    self.sayInfoChatCallback = {}
    self.partyChatCallback = {}
    self.partyInfoChatCallback = {}
    self.ccbreakCallback = {}
    self.standardChatCallback = {}
    self.playerHealthCallbacks = {}
    self.healthThresholdCooldowns = {}
    self.healthThresholdPercentage = {}
    self.effectAddedGroupCallbacks = {}
    self.deathChatCallbacks = {}
    self.instanceEventCallbacks = {}
    self.fightEventStartCallbacks = {}
    self.fightEventPhaseCallback = {}
    self.fightEventEndCallbacks = {}
    self.effectTargetAddedCallbacks = {}
    self.healthTargetCallbacks = {}
    self.temporaryHealthTargetCallbacks = {}
    self.powerTargetCallbacks = {}
    self.targetInfoCallbacks = {}
    self.combatCallbacks = {}
    self.playerBenefitCallbacks = {}
    self.playerHealCallbacks = {}
    self.playerMoraleHandlerCallbacks = {}
    self.playerMaxMoraleHandlerCallbacks = {}
    self.playerPowerHandlerCallbacks = {}
    self.playerMaxPowerHandlerCallbacks = {}
    self.playerTemporaryMoraleHandlerCallbacks = {}
    self.playerTemporaryPowerHandlerCallbacks = {}
    self.playerLevelHandlerCallbacks = {}
    self.playerCombatHandlerCallbacks = {}
    self.petMoraleCallbacks = {}
    self.petTemporaryMoraleCallbacks = {}
    self.petInfoCallbacks = {}
    self.eventTriggerCallbacks = {}
    self.defeatEventCallback = {}
    self.effectCategoryAddedCallback = {}
    self.effectCategoryRemovedCallback = {}
    self.dnfAppliedCallbacks = {}
    self.dnfRemovedCallbacks = {}
    self.playerDispellCallback = {}
    self.QuestAcceptedCallbacks = {}
    self.QuestOrDeedCompletedCallbacks = {}
    self.QuestOrDeedProgress = {}
    self.NewDeedCallbacks = {}
    self.pvpCallbacks = {}
    self.locationCallbacks = {}
    self.delvingEventCallbacks = {}
    self.actionCallbacks = {}
    self.experienceCallbacks = {}
    self.experienceTimeCallbacks = {}
    self.conditionTokens = {}
    self.targetEffectForwardingCallbacks = {}

    self.args = {}

    self.combatState = self.player:IsInCombat()

    self.alignments = {
        ["BottomCenter"] = Turbine.UI.ContentAlignment.BottomCenter,
        ["BottomLeft"] = Turbine.UI.ContentAlignment.BottomLeft,
        ["BottomRight"]	= Turbine.UI.ContentAlignment.BottomRight,
        ["MiddleCenter"] = Turbine.UI.ContentAlignment.MiddleCenter,
        ["MiddleLeft"] = Turbine.UI.ContentAlignment.MiddleLeft,
        ["MiddleRight"] = Turbine.UI.ContentAlignment.MiddleRight,
        ["TopCenter"] = Turbine.UI.ContentAlignment.TopCenter,
        ["TopLeft"] = Turbine.UI.ContentAlignment.TopLeft,
        ["TopRight"] = Turbine.UI.ContentAlignment.TopRight,
    }

    self.fortificationTable = {
        ["Improved Fortification I"] = 1,
        ["Improved Fortification II"] = 2,
        ["Improved Fortification III"] = 3,
        ["Improved Fortification IV"] = 4,
        ["Improved Fortification V"] = 5,
    }

    self.keyWordCategories = {
        -- Morale keywords
        ["Player_Morale"] = "Player_Morale",
        ["Player_Max_Morale"] = "Player_Morale",
        ["Player_Base_Max_Morale"] = "Player_Morale",
        ["Player_Morale_Percentage"] = "Player_Morale",

        -- Temp Morale Keywords
        ["Player_Temporary_Morale"] = "Player_Temporary_Morale",
        ["Player_Max_Temporary_Morale"] = "Player_Temporary_Morale",

        ["Pet_Morale"] = "Pet_Morale",
        ["Pet_Max_Morale"] = "Pet_Morale",
        ["Pet_Morale_Percentage"] = "Pet_Morale",

        -- Temp Morale Keywords
        ["Pet_Temporary_Morale"] = "Pet_Temporary_Morale",
        ["Pet_Max_Temporary_Morale"] = "Pet_Temporary_Morale",

        ["Pet_Name"] = "Pet_Info",

        -- Power keywords
        ["Player_Power"] = "Player_Power",
        ["Player_Max_Power"] = "Player_Power",
        ["Player_Base_Max_Power"] = "Player_Power",
        ["Player_Power_Percentage"] = "Player_Power",

        -- Temp Power Keywords
        ["Player_Temporary_Power"] = "Player_Temporary_Power",
        ["Player_Max_Temporary_Power"] = "Player_Temporary_Power",

        -- Level keyword
        ["Player_Level"] = "Player_Level",

        -- Combat keywords
        ["Player_Is_In_Combat"] = "Player_Is_In_Combat",
        
        -- Target Morale keywords
        ["Target_Morale"] = "Target_Morale",
        ["Target_Max_Morale"] = "Target_Morale",
        ["Target_Base_Max_Morale"] = "Target_Morale",
        ["Target_Name"] = "Target_Level",
        ["Target_Morale_Percentage"] = "Target_Morale",

        -- Target Temp Morale Keywords
        ["Target_Temporary_Morale"] = "Target_Temporary_Morale",
        ["Target_Max_Temporary_Morale"] = "Target_Temporary_Morale",

        -- Target Power keywords
        ["Target_Power"] = "Target_Power",
        ["Target_Max_Power"] = "Target_Power",
        ["Target_Base_Max_Power"] = "Target_Power",

        -- Target Temp Power Keywords
        ["Target_Temporary_Power"] = "Target_Temporary_Power",
        ["Target_Max_Temporary_Power"] = "Target_Temporary_Power",

        -- Target Level keyword
        ["Target_Level"] = "Target_Level",

        ["Killstreak"] = "PvP",
        ["Daily_KBs"] = "PvP",
        ["Daily_Deaths"] = "PvP",
        ["Last_KB"] = "PvP",
        ["Last_KB_KC"] = "PvP",
        ["Last_KB_Deaths"] = "PvP",

        ["Location"] = "Location",

        ["Experience_Progress"] = "Experience",
        ["Experience_Total"] = "Experience",
        ["Experience_Total_Needed"] = "Experience",
        ["Experience_Relative_Current"] = "Experience",
        ["Experience_Time_On_Level"] = "Experience_Time",

        -- Pvp
        ["KB_Name"] = "KB", 
        ["KB_Source"] = "KB",
        ["Daily_Killcount"] = "KB", 
        ["Killed_By_Count"] = "KB", 
        ["Killcount"] = "KB",
        ["Killstreak"] = "KB",
    }

    self.compareFunctions = {
        ["<="] = function(percentage, value) return percentage <= value end,
        [">="] = function(percentage, value) return percentage >= value end,
    }

    self.fortificationID = 0
    self.battleFlowID = 0
    self.venomID = 0

    self.name = metadata.Name

    -- All tools are contained here
    self.tools = {}
    self.UI = {}
    self.timers = {}
    self.icons = {}
    self.timerCount = 0
    self.lookup = {}

    self.ExecuteUpdate = function(delta)    
        --We had an update
        for key, value in pairs(self.timers) do 
            if key:UpdateText(delta) == true then 
                if key.highlight then key.highlight:Toggle(false) end
                key.currentEffect = ""
                key.textLabel:SetVisible(not value.Hide_Text_While_Inactive)
                key:SetOpacity(value.Opacity_While_Inactive or 1)
                key.effectIcon:SetOpacity(value.Opacity_While_Inactive or 1)
                self.timers[key] = nil
                if tablelength(self.timers) == 0 and tablelength(self.icons) == 0 then
                    if self.updateCallback then RemoveCallback(Updater, "ExecuteUpdate", self.updateCallback) end
                    self.updateCallback = nil
                end
            end
        end

        for key,_ in pairs(self.icons) do
            if key:ExecuteUpdate(delta) == true then 
                if key.highlight then key.highlight:Toggle(key.highlightWhileOff) end
                self.icons[key] = nil
                if tablelength(self.timers) == 0 and tablelength(self.icons) == 0 then
                    if self.updateCallback then RemoveCallback(Updater, "ExecuteUpdate", self.updateCallback) end
                    self.updateCallback = nil
                end
            end
        end
    end

    self.Update = function()
        if Turbine.Engine.GetGameTime() > self.reloadTime then
            self:UnloadObject()
            self:Setup()
            self:SetWantsUpdates(false)
            if not(self.ooc) or not(self.ic) then
                table.insert(self.combatCallbacks, AddCallback(self.player, "InCombatChanged", function()
                    self.combatVisibility()
                end))
            end
        end
    end

    self.combatVisibility = function()
        if self.player:IsInCombat() then
            if self.ic then
                self:SetVisible(true)
            else
                self:SetVisible(false)
            end
        else
            if self.ooc then
                self:SetVisible(true)
            else
                self:SetVisible(false)
            end

        end
    end

    if not(self.ooc) or not(self.ic) then
        table.insert(self.combatCallbacks, AddCallback(self.player, "InCombatChanged", function()
            self.combatVisibility()
        end))
    end

    self.combatUpdateSet = false

    self.combatVisibility()
    self:Setup()

    self:debugOutput("Finished Loading PrimeUI \"" .. tostring(metadata.Name) .. "\"")
end

function PrimeUI:ReloadWithDelay()
    logger:Debug(string.format("Reloading with delay PrimeUIObject %s", self.name))
    if self.skills or self:RecheckElementPermissions() then
        self.reloadTime = Turbine.Engine.GetGameTime() + 5
        self:SetWantsUpdates(true)
    end
end

function PrimeUI:RecheckElementPermissions()
    logger:Debug(string.format("RecheckElementPermissions PrimeUIObject %s", self.name))
    for toolName, data in spairs(self.data, function(t, a, b) return t[a]["Order"] < t[b]["Order"] end) do
        if not(data["Load Parameters"]) or PrimeUIHandlerObject:ElementPermission(data["Load Parameters"]) then
            if not self.loadedElements[toolName] then
                logger:Debug(string.format("Element Permission PrimeUIObject %s [%s]", self.name, tostring(true)))
                return true
            end
        else
            if self.loadedElements[toolName] then
                logger:Debug(string.format("Element Permission PrimeUIObject %s [%s]", self.name, tostring(true)))
                return true
            end
        end
    end

    logger:Debug(string.format("Element Permission PrimeUIObject %s [%s]", self.name, tostring(false)))
    return false
end

function PrimeUI:Setup(newData)
    if newData then self.data = newData end

    logger:Debug(string.format("Running setup for PrimeUIObject %s", self.name))

    self:debugOutput("Starting Setup PrimeUI \"" .. tostring(self.name) .. "\"")

    self.currentHeight = 0
    self.heightSize = 0
    self.currentOrder = 0
    self.sameOrderOffset = 0
    self.width = 0

    
    for toolName, data in spairs(self.data, function(t, a, b) return t[a]["Order"] < t[b]["Order"] end) do
        self:CalculateNewBiggestWidth(data)
    end

    if not self.groupMode then
        self:SetSize(self.width, self.height)
    end

    self.loadedElements = {}

    -- Setup all the tools
    for toolIndex, data in spairs(self.data, function(t, a, b) return t[a]["Order"] < t[b]["Order"] end) do
        
        if not self.combatUpdateSet and data["Load Parameters"] and (not data["Load Parameters"]["ICLoad"] or not data["Load Parameters"]["OOCLoad"]) then
            self.combatUpdateSet = true

            table.insert(self.combatCallbacks, AddCallback(self.player, "InCombatChanged", function()
                if self:RecheckElementPermissions() then
                    self.reloadTime = Turbine.Engine.GetGameTime()
                    self:SetWantsUpdates(true)
                end
            end))
        end

        if not(data["Load Parameters"]) or PrimeUIHandlerObject:ElementPermission(data["Load Parameters"]) then
            self.loadedElements[toolIndex] = true

            -- Make sure we udpate offset before creating tool
            self.currentHeight = self.currentHeight + (data["OffsetAbove"] or 0)

            -- Tools, UI

            -- Setup dynamic skill bar
            if data["Type"] == "Skills" then
                self.tools[toolIndex], self.UI[toolIndex] = self:SetupSkillBar(data, self)
            end

            if data["Type"] == "MoraleBar" then
                self.tools[toolIndex], self.UI[toolIndex] = self:SetupMoraleBar(data, self)
            end

            if data["Type"] == "PetMoraleBar" then
                self.tools[toolIndex], self.UI[toolIndex] = self:SetupPetMoraleBar(data, self)
            end

            if data["Type"] == "MoraleBar_Target" then
                self.tools[toolIndex], self.UI[toolIndex] = self:SetupTargetMoraleBar(data, self)
            end

            if data["Type"] == "PowerBar" then
                self.tools[toolIndex], self.UI[toolIndex] = self:SetupPowerBar(data, self)
            end

            if data["Type"] == "PowerBar_Target" then
                self.tools[toolIndex], self.UI[toolIndex] = self:SetupTargetPowerBar(data, self)
            end

            if data["Type"] == "WrathBar" then
                self.tools[toolIndex], self.UI[toolIndex] = self:SetupWrathBar(data, self)
            end

            if data["Type"] == "ResourceBar" then
                self.tools[toolIndex], self.UI[toolIndex] = self:ResourceBar(data, self)
            end

            if data["Type"] == "ResourceBar2" then
                self.tools[toolIndex], self.UI[toolIndex] = self:ResourceBar2(data, self)
            end

            if data["Type"] == "ValueBar" then
                self.tools[toolIndex], self.UI[toolIndex] = self:ValueBar(data, self)
            end

            if data["Type"] == "ValueBar2" then
                self.tools[toolIndex], self.UI[toolIndex] = self:ValueBar2(data, self)
            end

            if data["Type"] == "BuffBar" then
                self.tools[toolIndex], self.UI[toolIndex] = self:BuffBar(data, self)
            end

            if data["Type"] == "BuffBar2" then
                self.tools[toolIndex], self.UI[toolIndex] = self:BuffBar2(data, self)
            end

            if data["Type"] == "BuffBar_Target" then
                self.tools[toolIndex], self.UI[toolIndex] = self:TargetBuffBar(data, self)
            end
            
            if data["Type"] == "Icon" then
                self.tools[toolIndex], self.UI[toolIndex] = self:Icon(data, self)
            end

            if data["Type"] == "TimerIcon" then
                self.tools[toolIndex], self.UI[toolIndex] = self:TimerIcon(data, self)
            end

            if data["Type"] == "Timer" then
                self.tools[toolIndex], self.UI[toolIndex] = self:Timer(data, self)
            end

            if data["Type"] == "Text" then
                self.tools[toolIndex], self.UI[toolIndex] = self:Text(data, self)
            end

            if data["Type"] == "Countdown" then
                self.tools[toolIndex], self.UI[toolIndex] = self:Countdown(data, self)
            end

            if data["Type"] == "Sound" then
                self.tools[toolIndex], self.UI[toolIndex] = self:Sound(data, self)
            end

            if data["Type"] == "TimerGroup" then
                self.tools[toolIndex], self.UI[toolIndex] = self:TimerGroup(data, self)
            end

            if data["Type"] == "SkillLabel" then
                self.tools[toolIndex], self.UI[toolIndex] = self:SkillLabel(data, self)
            end

            if data["Type"] == "Alert" then
                self.tools[toolIndex], self.UI[toolIndex] = self:Alert(data, self)
            end

            if data["Type"] == "AlertGroup" then
                self.tools[toolIndex], self.UI[toolIndex] = self:AlertGroup(data, self)
            end

            if data["Type"] == "Ballad Bar" then
                self.tools[toolIndex], self.UI[toolIndex] = self:BalladBar(data, self)
            end

            if data["Type"] == "Circle Timer" then
                self.tools[toolIndex], self.UI[toolIndex] = self:CircleTimer(data, self)
                self:SetRotation({x=0, y=0, z=0})
            end

            if data["Type"] == "Note Event" then
                self.tools[toolIndex], self.UI[toolIndex] = self:NoteEvent(data, self)
            end

            if data["Type"] == "Note Activation" then
                self.tools[toolIndex], self.UI[toolIndex] = self:NoteActivation(data, self)
            end

            if data["Type"] == "Effect Listbox" then
                self.tools[toolIndex], self.UI[toolIndex] = self:EffectListBox(data, self)
            end

            if data["Type"] == "Counter" then
                self.tools[toolIndex], self.UI[toolIndex] = self:Counter(data, self)
            end

            if data["Type"] == "CounterGroup" then
                self.tools[toolIndex], self.UI[toolIndex] = self:CounterGroup(data, self)
            end

            if data["Type"] == "Conditions" then
                self.tools[toolIndex], self.UI[toolIndex] = self:Conditions(data, self)
            end

            if data["Type"] == "Conditions2" then
                self.tools[toolIndex], self.UI[toolIndex] = self:Conditions2(data, self)
            end

            if data["Type"] == "Event Keyword" then
                self.tools[toolIndex], self.UI[toolIndex] = self:EventKeyword(data, self)
            end

            if data["Type"] == "Figures" then
                self.tools[toolIndex], self.UI[toolIndex] = self:Figures(data, self)
            end

            if data["Type"] == "Gambit Bar" then
                self.tools[toolIndex], self.UI[toolIndex] = self:PrimeUIGambitBar(data, self)
            end

            if data["Type"] == "Code" then
                self.tools[toolIndex], self.UI[toolIndex] = self:Code(data, self.codeSessionData)
            end

            if data["Type"] == "User Variables" then
                self.tools[toolIndex], self.UI[toolIndex] = self:Variables(data, self)
            end

            if data["Type"] == "SkillBar" then
                self.tools[toolIndex], self.UI[toolIndex] = self:SetupSkillBar2(data, self)
            end

            if data["Type"] == "TimerIcon2" then
                self.tools[toolIndex], self.UI[toolIndex] = self:SetupTimerIcon(data, self)
            end

            if data["Type"] == "Party_Event" then
                self.tools[toolIndex], self.UI[toolIndex] = self:PartyEvent(data, self)
            end

            if data["Type"] == "TimerIconGroup" then
                self.tools[toolIndex], self.UI[toolIndex] = self:TimerIconGroupWindow(data, self)
            end

            if data["Type"] == "TimerGroup2" then
                self.tools[toolIndex], self.UI[toolIndex] = self:TimerGroup2(data, self)
            end

            -- Make sure we update offset after creating tool
            self.currentHeight = self.currentHeight + (data["OffsetBelow"] or 0)
        else
            self.loadedElements[toolIndex] = false
        end
    end
    if self.currentHeight < 10 then self.currentHeight = 100 end
    if not self.groupMode then
        self:SetSize(self.width, self.heightSize)
    end
    --self.moveBox = MoveBoxFactory.Create(self, {["Width"] = (self.width or 100), ["Height"] = (self.currentHeight or 100), ["Name"] = self.name}, nil)

    for _, tool in pairs(self.tools) do
        if tool.Initialise then
            tool:Initialise()
        end
    end

    if not(self.loaded) then
        self:FireTrigger("LOAD", PlayerHandlerObject:GetInfo())
        self.loaded = true
    end

    logger:Debug(string.format("Finished setup for PrimeUIObject %s {Height: %s, LoadedElements Count: %s}", self.name, self.currentHeight, tablelength(self.loadedElements)))
    self:debugOutput("Finished Setup PrimeUI \"" .. tostring(self.name) .. "\"")
end

function PrimeUI:CalculateNewBiggestWidth(data)
    local width = 100

    if data["Width"] and data["Width"] > 32 then width = data["Width"] end
    if data["BorderSize"] then width = width + 2 * data["BorderSize"] end
    if data["Scale"] then width = width * data["Scale"] end

    if self.width < width then self.width = width end

end

function PrimeUI:FireTrigger(event, args)
    if not self.args then
        self.args = {}
    end
    if args then
        self.args[event] = args
    end

    self:debugOutput("Event Trigger \"" .. tostring(event) .. "\"")
    if self.debugMode then
        PrintTable(args or {})
    end
    self.FireEventTrigger(self, self.EventTrigger, event)
end

function PrimeUI:FireCountTrigger(event, args)
    if not self.countArgs then
        self.countArgs = {}
    end
    if args then
        self.countArgs[event] = args
    end
    self:debugOutput("Count Trigger \"" .. tostring(event) .. "\"")
    if self.debugMode then
        PrintTable(args or {})
    end
    self.FireEventTrigger(self, self.CounterTrigger, event)
end

function PrimeUI:Hide(hide)
    if not(hide) then
        for key, value in pairs(self.UI) do
            self.hideState[key] = value:IsVisible()
            value:SetVisible(false)
        end

        for key, value in pairs(self.tools) do
            self.hideState[key] = value:IsVisible()
            value:SetVisible(false)
        end
    else
        for key, value in pairs(self.tools) do
            if self.hideState[key] then
                self.tools[key]:SetVisible(true)
            end
        end

        for key, value in pairs(self.UI) do
            if self.hideState[key] then
                self.UI[key]:SetVisible(true)
            end
        end
        
        self.hideState = {}
    end
end

function PrimeUI:PatternMatchFunction(patterns, args)
    for key, value in pairs(patterns) do
        local matches = args or {}
        local index = 1

        if args and args.Message then
            for capture in string.gmatch(args.Message, key) do
                matches[string.format("Match$%s", index)] = capture
                matches[string.format("$%s", index)] = capture
                index = index + 1
            end
        end

        if index > 1 then
            for keyword in string.gmatch(value["Event"], "([^,]+)") do
                self:FireTrigger(keyword, value.Args and matches)
            end
        end
    end
end
--...dTools\PrimeUITools\PrimeUIObjects\PrimeUIObject.lua:559: attempt to index field 'args' (a nil value)
function PrimeUI:PatternMatchFunctionGroup(patterns, args)
    for key, value in pairs(patterns) do
        local matches = args or {}
        local index = 1

        if args and args.Message then
            for capture in string.gmatch(args.Message, key) do
                matches[string.format("Match$%s", index)] = capture
                matches[string.format("$%s", index)] = capture
                index = index + 1
            end
        end

        if index > 1 then
            GroupVitalsHandlerObject:FireEvent(args.Source, value, args)
        end
    end
end

function PrimeUI:GetUIElement(name)
    return self.lookup and self.lookup[name]
end