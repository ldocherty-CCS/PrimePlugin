local logger = PrimePlugins.PrimeCore.ErrorHandling.CreateOrGetLogger("InstanceController", PrimePlugins.PrimeCore.ErrorHandling.LoggerType.Instances)

InstanceHub = class(Turbine.UI.Control)
function InstanceHub:Constructor()
    Turbine.UI.Control.Constructor(self)
    self.InstanceSwitch = function(sender, event, args)
        if type(event)=="function" then
            event(args)
        else
            if type(event)=="table" then
                for i = 1, #event do
                    if type(event[i])=="function" then
                        event[i](args)
                    end
                end
            end
        end
    end

    self:CreateTables()

    --self.mplus = MythicPlus()
    --self.mplusViewer = MythicPlusViewer(self.nameTable, self.mplus:GetDungeonData())
    --self.button = MythicButton(self.mplusViewer)
--
    self.TEQStats = LoadTable(Turbine.DataScope.Character, "PrimeTEQData") or  {
        ["PearPoints"] = 0,
    }

    self.fightHandler = Instances.FightHandler(self:GetRaidInfo(), self.nameTable)

    if Turbine.Gameplay.LocalPlayer.GetInstance():GetAlignment() == 2 then
        Settings.EttenmoorsState = true
        self.switchAction[4]()
        Settings.InstanceVersion = 4
    end

    if Settings.EttenmoorsState and Turbine.Gameplay.LocalPlayer.GetInstance():GetAlignment() < 2 then
        self.switchAction[5]()
        Settings.InstanceVersion = 5
    end
    --ChatOutput(Settings.InstanceVersion)
    
    self:ExecuteInstanceSwitch()

    --[[
    if Settings.DelvingTier > 0 and Settings.MissionQuest ~= "" and Settings.DelvingMissionActive then
        self:DelvingHandling(true)
    end

    self.questCompleteCallback = AddCallback(ChatEventHandler, "QuestOrDeedCompleted", function(args)
        if Settings.DelvingMissionActive and string.match(args.Name, "Mission: (.*)\n") == Settings.MissionQuest then
            self:UpdateDelvingData(true)
            self:DelvingHandling(false)
        end
    end)
    --]]
end

function InstanceHub:EnterNewInstance(line, id, tier)
    Settings.InstanceState = true
    Settings.InstanceVersion = id
    if tier then
        Settings.InstanceTier = tier
    elseif line then
        line = string.gsub(line, "+", "")
        Settings.InstanceTier = string.sub(line, string.len(line), string.len(line))
    else
        Settings.InstanceTier = "?"
    end

    --ChatOutput(id)
    if Target and Settings.InstanceState then 
        ChatOutput("<rgb=#FF0000>Target window is enabled, this might impact performance on some raid bosses!</rgb>")
    end

    self:ExecuteInstanceSwitch()
    if PrimeUIHandlerObject then PrimeUIHandlerObject:RecheckPermissions(PrimeUITools.PrimeUIPermissionType.InstanceSpace) end
end

-- Provide current instance status including the active flag, the selected instance name, and the instance tier.
-- @return A table with:
--   `State` — `true` if an instance is active, `false` otherwise;
--   `Instance_Name` — the display name for the current instance version (or `nil` if unknown);
--   `Instance_Tier` — the current instance tier value.
function InstanceHub:GetInitialData()
    return {
        ["State"] = Settings.InstanceState, 
        ["Instance_Name"] = self.nameTable[Settings.InstanceVersion], 
        ["Instance_Tier"] = Settings.InstanceTier
    }
end

function InstanceHub:ExecuteInstanceSwitch()
    logger:Debug(string.format("Starting ExecuteInstanceSwitch {InstanceVersion: %s, InstanceState: %s, EttenmoorsState: %s & Tier: %s}", tostring(Settings.InstanceVersion), tostring(Settings.InstanceState),  tostring(Settings.EttenmoorsState),  tostring(Settings.InstanceTier)))

    if self.switchAction[Settings.InstanceVersion] then self.switchAction[Settings.InstanceVersion]() end

    if Settings.InstanceVersion == 0 then Settings.InstanceState = false end
    
    if Settings.InstanceState then
        --self.mplus:LoadDungeon(Settings.InstanceVersion, Settings.InstanceTier)

        PluginsManager:LoadRaidPlugins()

        if Auras then Auras:HandleRaidLoads(Settings.InstanceState) end

        if TargetHandlerObject then
            if TargetHandlerObject:IsTargetActive() then
                if TargetHandlerObject:IsTargetEffectActive() then
                    ChatOutput("You have target effect tracking events active which can severly impact client performance. To easily disable go to options panel > settings > disable target effect tracking")
                else
                    ChatOutput("You have target tracking events active which can impact client performance. To easily disable go to options panel > settings > disable target tracking")
                end
            end
        end
        _G.EventHandler:GetEvent(PrimePlugins.PrimeCore.Events.EventType.Instance_Entered)({
            ["InstanceVersion"] = tostring(Settings.InstanceVersion), ["InstanceState"] = tostring(Settings.InstanceState), ["EttenmoorsState"] = tostring(Settings.EttenmoorsState), ["InstanceTier"] = tostring(Settings.InstanceTier)
        })
    else
        _G.EventHandler:GetEvent(PrimePlugins.PrimeCore.Events.EventType.Instance_Left)({})
    end
    logger:Debug(string.format("Completed ExecuteInstanceSwitch {InstanceVersion: %s, InstanceState: %s, EttenmoorsState: %s & Tier: %s}", tostring(Settings.InstanceVersion), tostring(Settings.InstanceState),  tostring(Settings.EttenmoorsState),  tostring(Settings.InstanceTier)))
    self.InstanceSwitch(self, self.InstanceEvent, {["PvMP_State"] = Settings.EttenmoorsState, ["State"] = Settings.InstanceState, ["Instance_Name"] = self.nameTable[Settings.InstanceVersion], ["Instance_Tier"] = Settings.InstanceTier})
end

function InstanceHub:ParsePlus(line)
    --self.mplus:Parse(line)
end

function InstanceHub:DelvingHandling(active)
    if active then
        --if not(Settings.DelvingMissionActive) then
            Settings.MissionStartTime = Turbine.Engine.GetGameTime()
        --end
        Settings.DelvingMissionActive = true
        Settings.InstanceState = true
        self.InstanceSwitch(self, self.DelvingEvent, {["DelvingMissionActive"] = Settings.DelvingMissionActive, ["Mission_Name"] = Settings.MissionQuest, ["Delving_Tier"] = Settings.DelvingTier})
    else
        self.InstanceSwitch(self, self.DelvingEvent, {["DelvingMissionActive"] = Settings.DelvingMissionActive, ["Mission_Name"] = Settings.MissionQuest, ["Delving_Tier"] = Settings.DelvingTier})
        Settings.DelvingTier = 0
        Settings.DelvingMissionActive = false
        Settings.InstanceState = false       
    end

    if PrimeUIHandlerObject then PrimeUIHandlerObject:RecheckPermissions(PrimeUITools.PrimeUIPermissionType.InstanceSpace) end
end

function InstanceHub:CheckInstanceState(line)
    if string.find(line, "malice spreads through the area") then
        if Settings.DelvingTier > 0 and Settings.MissionQuest ~= "" then
            self:DelvingHandling(true)
        end
    end

    if string.find(line, "Failed: Tier") then
        self:UpdateDelvingData(false)
        self:DelvingHandling(false)
    end

    if string.find(line, "Quest") then
        local strippedLine = ""
        if string.find(line, "New Quest: Mission:") then
            if self.delvingMissions[line] then
                Settings.MissionQuest = self.delvingMissionsNames[self.delvingMissions[line]]
            end
        elseif string.find(line, ": Delving") then
            -- New Quest: Tier 3: Delving Bloodstone
            --Failed: Tier 3: Delving Bloodstone
            -- A formidable malice spreads through the area... 5
            Settings.DelvingTier = tonumber(string.match(line, "%d+"))
        elseif string.find(line, "Tier") then
            if string.find(line, "- ") then
                strippedLine = string.sub(line, 1, string.find(line, "- ") - 2)
                if self.questLines[strippedLine] then self:EnterNewInstance(line, self.questLines[strippedLine]) end
            end

            if string.match(line, "(.*) %(Tier [1-5]%)") then
                local instance, tier = string.match(string.gsub(line, "+", ""), "(.*) %(Tier (.*)%)")
                if self.questLines[instance] then self:EnterNewInstance(instance, self.questLines[instance], tier) end
            end


        elseif string.find(line, "Solo") or string.find(line, "Duo") then
            local instance = string.match(line, "(.*)%-%- Solo") or string.match(line, "(.*)%-%- Duo")

            if instance then
                if self.questLines[instance] then self:EnterNewInstance(instance, self.questLines[instance], 0) end
            end
        end

        if self.questLines[line] then 
            self:EnterNewInstance(line, self.questLines[line], "?") 
        end
    end

    if string.find(line, "Entered the") then
        if Settings.EttenmoorsState and not(string.find(line, "Ettenmoors" )) then
            Settings.EttenmoorsState = false
            if self.KillTracker then self.KillTracker:SetVisible(false) end
            PluginsManager:UnloadEttenmoorsPlugins()
            if Auras then Auras:HandlePvpLoads(false) end
            if PrimeUIHandlerObject then PrimeUIHandlerObject:RecheckPermissions(PrimeUITools.PrimeUIPermissionType.InstanceSpace) end
        end

        if string.match(line, "Entered the (.*) %- Regional channel.") then
            if Settings.EEnabled and Settings.InstanceState then
                --effectsWindow:Message(8, "<rgb=#0008CFF>Leaving so soon?</rgb>",nil,false)
            end
            Settings.InstanceState = false
            Settings.InstanceVersion = 0
            --Settings.InstanceTier = 0
            self:ExecuteInstanceSwitch()
            PluginsManager:UnloadRaidPlugins()
            if Auras then Auras:HandleRaidLoads(false) end
            --self.mplus:LoadDungeon(0, 0)
            if PrimeUIHandlerObject then PrimeUIHandlerObject:RecheckPermissions(PrimeUITools.PrimeUIPermissionType.InstanceSpace) end
            

            self.InstanceSwitch(self, self.InstanceEvent, {["PvMP_State"] = Settings.EttenmoorsState, ["State"] = Settings.InstanceState, ["Instance_Name"] = self.nameTable[Settings.InstanceVersion], ["Instance_Tier"] = Settings.InstanceTier})
        end

        if combatTimer then
            combatTimer:ChangeMode(false)
        end
    end

    if string.find(line, "Entered the Ettenmoors") and not(Settings.EttenmoorsState) then
        Settings.EttenmoorsState = true

        if Settings.InstanceState then 
            PluginsManager:UnloadRaidPlugins() 
            if Auras then Auras:HandleRaidLoads(false) end
        end
        Settings.InstanceState = false
        if Turbine.Gameplay.LocalPlayer.GetInstance():GetAlignment() == 1 then
            self.switchAction[5]()
            Settings.InstanceVersion = 5
        elseif Turbine.Gameplay.LocalPlayer.GetInstance():GetAlignment() == 2 then
            Settings.InstanceVersion = 4
            self.switchAction[4]()
        end
        if self.KillTracker then self.KillTracker:SetVisible(true) end
        PluginsManager:LoadEttenmoorsPlugins()
        if Auras then Auras:HandlePvpLoads(true) end
    end

    if string.find(line, "resets") then
        -- DG
        if string.find(line, "Dâr Narbugud resets in") then
            Settings.InstanceState = true
            if Settings.EEnabled and Settings.InstanceVersion ~= 2 then
                --effectsWindow:Message(8, "<rgb=#0008CFF>Welcome to Dâr Narbugud! </rgb>",nil,false)
            end
            self:EnterNewInstance(line, 2)
        end

        -- Rift
        if string.find(line, "The Rift of Nûrz Ghâshu resets in") then
            Settings.InstanceState = true
            if Settings.EEnabled and Settings.InstanceVersion ~= 3 then
                --effectsWindow:Message(8, "<rgb=#0008CFF>Welcome to The Rift of Nûrz Ghâshu! </rgb>",nil,false)
            end
            self:EnterNewInstance(line, 3)
        end

        -- Throne
        if string.find(line, "Throne of the Dread Terror resets in") then
            Settings.InstanceState = true
            if Settings.EEnabled and Settings.InstanceVersion ~= 8 then
                --effectsWindow:Message(8, "<rgb=#0008CFF>Welcome to Throne! </rgb>",nil,false)
            end
            self:EnterNewInstance(line, 8)
        end

        -- Filikul
        if string.find(line, "Filikul resets in") then
            Settings.InstanceState = true
            if Settings.EEnabled and Settings.InstanceVersion ~= 8 then
                --effectsWindow:Message(8, "<rgb=#0008CFF>Welcome to Filikul!</rgb>",nil,false)
            end
            self:EnterNewInstance(line, 30)
        end

        -- Watcher
        if string.find(line, "The Vile Maw resets in") then
            Settings.InstanceState = true
            if Settings.EEnabled and Settings.InstanceVersion ~= 8 then
                --effectsWindow:Message(8, "<rgb=#0008CFF>Welcome to The Vile Maw!</rgb>",nil,false)
            end
            self:EnterNewInstance(line, 31)
        end

    end
end

function InstanceHub:CreateTables()
    self:GetQuestLines()
    self:GetInstanceNameTable()
    self:GetDelvingLines()
    self:GetDelvingNameTable()

    

    -- Go away >:(
    self.pearStrings = {
        [10] = {0x4113B26F, "Pear Start", "A good start, Pear Man will watch your career with great interest."},
        [20] = {0x4113B26F, "To Pear or not to Pear", "To Pear or not to Pear is a dumb question, you should always Pear!"},
        [30] = {0x4113B26F, "Surrender your mind", "To surrender your mind to the Pear is to achieve true happiness!"},
        [40] = {0x4113B26F, "Path of the Pear", "Following the path of the Pear is to achieve true meaning in life!"},
        [50] = {0x4113B26F, "Pear Notice", "The Pear Man is noticing your good work!"},
        [80] = {0x4113B26F, "Rotten Apple", "A rotten apple spoils the barrel, but the Pear is not affected."},
        [100] = {0x4113B26F, "A Pear Day", "A Pear a day keeps the darkness and dread of the all-consuming void away!"},
        [130] = {0x4113B26F, "Pear side of life", "Always look on the Pear side of life!"},
        [150] = {0x4113B26F, "Pear Pathway", "The Pear side is a pathway to many abilities, some considered to be unnatural."},
        [180] = {0x4113B26F, "Pearternal", "Civilizations rise and fall but Pear is eternal"},
        [200] = {0x4113B26F, "Inner Pear", "To find your inner Pear is to find balance in your mind, soul and body."},
        [230] = {0x4113B26F, "The Pear Side", "Love is a powerful force, but nothing compared to the power of the Pear side"},
        [250] = {0x4113B26F, "Teachings of the Pear", "The teachings of the Pear give power to only the worthy!"},
        [300] = {0x4113B26F, "The way of the Pear", "The way of the Pear is a noble pursuit, you are making good progess!"},
        [350] = {0x4113B26F, "Knowledge of Pear", "The pathway to true power can only be walked with the knowledge of the Pear."},
        [400] = {0x4113B26F, "Master the way", "To master the way of the Pear one has to master all aspects of life."},
        [420] = {0x4113B26F, "Master the Pear", "You have truly mastered the way of the Pear, you have become a true Pear Warrior. You have earned the respect of the Pear Man!"}
    }

    self.switchAction = {
        -- DefaultState
        [0] = 
        function()
    
        end,
        -- Remmorchant
        [1] = 
        function()

            --Player alerts
        end,
        -- Ettenmoors Creep
        [4] = 
        function()
            
            self.switchAction[6]()
        end,
        -- Ettenmoors Freep
        [5] =
        function()
            self.switchAction[6]()
        end,
        -- Ettenmoors both factions
        [6] =
        function()
            if self.KillTracker == nil then
                --self.KillTracker = KillCounter(self)
            end
        end,
        [7] =
        function()
            if Settings.EEnabled then
                --effectsWindow:Message(8, "<rgb=#0008CFF>Welcome to the Bloody Threshold! </rgb>",nil,false)
            end
            --TDamage["Thrash"] = {55, "Thrash"}
            --TDamage[""]
            -- Let's see how they handle bardhrukh, or as my boys call him... THE KILLBEAST! -- Start on boss 1 + X seconds
            --Gorgar the Ruthless says  Look at that! The dwarves killed the Killbeast! -- kill on boss 1
            -- Good warg. To battle! -- Start boss 2
            --The warg chieftain is victorious! I guess you get to live, mongrel! -- Wipe on boss 2
            -- Prince Durin shouts Well done, heroes! -- Kill on boss 2
        end,
        -- Throne
        [999] =
        function()

        end,
    }
end

function InstanceHub:Unload()
    --Settings.MythicPlusX, Settings.MythicPlusY = self.mplus:GetPosition()
    SaveTable(Turbine.DataScope.Character, "PrimeTEQData", self.TEQStats)
end

function InstanceHub:GetDungeonNameTable()
    return self.nameTable
end

function InstanceHub:GetDelvingTable()
    return self.delvingMissionsNames
end

function InstanceHub:FightStart(data)
    self.InstanceSwitch(self, self.FightEventStart, data)
end

function InstanceHub:FightEnd(data)
    self.InstanceSwitch(self, self.FightEventEnd, data)
end

function InstanceHub:FightPhase(data)
    self.InstanceSwitch(self, self.FightEventPhase, data)
end

function InstanceHub:PvpInfoDump(data)
    self.InstanceSwitch(self, self.PvpInfo, data)
end

function InstanceHub:FightStatus()
    if self.fightHandler then
        return self.fightHandler:FightStatus()
    end
end

function InstanceHub:GetPvpData()
    if self.KillTracker then
        return self.KillTracker:GetInfo()
    else
        return {}
    end
end

function InstanceHub:GetMPlusTable()
    --return self.mplus:GetDungeonData()
end

function InstanceHub:GetKillTracker()
    return self.KillTracker
end

function InstanceHub:GetFightNames()
    local nameTable = {}
    for BossName, bossTable in pairs(self:GetRaidInfo()) do
        for startString, bossInfo in pairs(bossTable) do
            nameTable[bossInfo.Boss_Name] = true
        end
    end
    return nameTable
end

function InstanceHub:GetFightNames2()
    local nameTable = {}
    for BossName, bossTable in pairs(self:GetRaidInfo()) do
        for startString, bossInfo in pairs(bossTable) do
            nameTable[bossInfo.Boss_Name] = true
        end
    end
    return nameTable
end

function InstanceHub:UpdateDelvingData(completed)
    -- Setup variables
    local mission = Settings.MissionQuest
    local delvingTier = Settings.DelvingTier
    local startTime = Settings.MissionStartTime
    local endTime = Turbine.Engine.GetGameTime()
    local time = endTime - startTime
    local timeString = FormatTimeStringNoMilli(time)

    -- Null checks
    if not(self.TEQStats[mission]) then
        self.TEQStats[mission] = {
            ["PearPoints"] = 0,
        }
    end

    if not(self.TEQStats[mission][delvingTier]) then
        self.TEQStats[mission][delvingTier] = {
            ["Completions"] = 0,
            ["TotalTime"] = 0,
            ["Fails"] = 0,
            ["Fastest"] = -1,
            ["Slowest"] = -1,
            ["Tries"] = 0,
        }
    end

    -- Completion types
    if completed then
        self.TEQStats[mission][delvingTier]["Completions"] = self.TEQStats[mission][delvingTier]["Completions"] + 1

        --Chat Message completion + time
        ChatOutput(string.format("%sYou have completed the delving: %s in %s. You have completed this mission on this delving tier %d times. %s", "<rgb=#0008CFF>", mission, timeString, self.TEQStats[mission][delvingTier]["Completions"], "</rgb>"))

        -- Update pear points if first completion of this delving tier on this mission
        if self.TEQStats[mission][delvingTier]["Completions"] == 1 then
            local currentHighestTier = self.TEQStats[mission]["PearPoints"]
            if currentHighestTier < delvingTier then
                self.TEQStats["PearPoints"] = self.TEQStats["PearPoints"] + (delvingTier - currentHighestTier)

                -- Pear points update
                ChatOutput(string.format("%sYou have gained %d Pear Points, bringing your Top End Quester Score to %d!%s", "<rgb=#f79000>", (delvingTier - currentHighestTier), self.TEQStats["PearPoints"], "</rgb>"))
    
                self:PearValueCheck(self.TEQStats["PearPoints"], (delvingTier - currentHighestTier))
            end
        end
        
        -- General times
        self.TEQStats[mission][delvingTier]["Tries"] = self.TEQStats[mission][delvingTier]["Tries"] + 1
        self.TEQStats[mission][delvingTier]["TotalTime"] = self.TEQStats[mission][delvingTier]["TotalTime"] + time

        local averageTimeString = FormatTimeStringNoMilli(self.TEQStats[mission][delvingTier]["TotalTime"] / self.TEQStats[mission][delvingTier]["Completions"])

        -- Fastest time
        if self.TEQStats[mission][delvingTier]["Fastest"] == -1 or self.TEQStats[mission][delvingTier]["Fastest"] > time then
            self.TEQStats[mission][delvingTier]["Fastest"] = time

            -- Fastest time update
            ChatOutput(string.format("%sYour time %s is your fastest completion for this delving on this tier! Your average completion time is %s.%s", "<rgb=#0008CFF>", timeString, averageTimeString, "</rgb>"))
        else
            -- Average time update
            ChatOutput(string.format("%sYour average completion time for this mission on this delving tier is %s.%s", "<rgb=#0008CFF>", averageTimeString, "</rgb>"))
        end

        -- Slowest time
        if self.TEQStats[mission][delvingTier]["Slowest"] == -1 or self.TEQStats[mission][delvingTier]["Slowest"] < time then
            self.TEQStats[mission][delvingTier]["Slowest"] = time
        end
    else
        self.TEQStats[mission][delvingTier]["Fails"] = self.TEQStats[mission][delvingTier]["Fails"] + 1

        -- Chat message failure
        ChatOutput(string.format("%sTotal time for this undertaking was %s.%s", "<rgb=#0008CFF>", timeString, "</rgb>"))
    end
end

function InstanceHub:PearValueCheck(PearPoints, delvingTier)
    for index, message in spairs(self.pearStrings, function(t, a, b) return a < b end) do
        if index > (PearPoints - delvingTier) and index <= PearPoints then
            ChatOutput(string.format("%s%s%s", "<rgb=#f79000>", message[3], "</rgb>"))
            if AchievementsPopup then
                AchievementsPopup:AddItem(message[1], "Pear Points Earned", message[2], message[3], PearPoints)
            end
            break
        end
    end

    -- 10 per mission 42 missions
end