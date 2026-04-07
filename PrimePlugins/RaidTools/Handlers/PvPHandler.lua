PvpHandler = class()
function PvpHandler:Constructor()

    self.FireEvent = function(sender, event, args)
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
    self.LastKillTime = 0
    self.KillMessages = {
        [2] = "Double Kill",
        [3] = "Triple Kill",
        [4] = "Quadra Kill",
        [5] = "Penta Kill",
    }

    self.HighestMultiKill = 0
    self.KillAmount = 0
    self.playerName = ""

    self.CharStats, self.AccStats = StatEventHandling:GetData()
    self.KillStreak = Settings.PVMPKillStreak or 0

    self.charKBs = 0
    if self.CharStats.DailyKB ~= nil then self.charKBs = self.CharStats.DailyKB end
    if Settings.LastKBReset ~= Turbine.Engine.GetDate().DayOfYear then 
        self.CharStats.DailyKB = 0
        self.CharStats.DailyDeaths = 0
        Settings.LastKBReset = Turbine.Engine.GetDate().DayOfYear
        self.charKBs = 0
    end

    self.defeatFunction = function(args)
        if args.Killing_Blow and Settings.EttenmoorsState then
            self.KillStreak = self.KillStreak + 1
            Settings.LastKBName = args.Name
            self.FireEvent(self, self.KB, 
            { 
                ["KB_Name"] = args.Name, 
                ["KB_Source"] = args.Source,
                ["Daily_Killcount"] = self.charKBs, 
                ["Killed_By_Count"] = self.CharStats["KilledBy"][args.Name] or 0, 
                ["Killcount"] = self.CharStats["KB"][args.Name] or 1,
                ["Killstreak"] = self.KillStreak
            })
            if AchievementHandler then
                if Turbine.Gameplay.LocalPlayer.GetInstance():GetAlignment() == 2 then
                    AchievementHandler:CheckAchievementProgress("Creep", self.KillAmount)
                else
                    AchievementHandler:CheckAchievementProgress("Freep", self.KillAmount)
                end
            end

            if self.KillStreak % 5 == 0 then 
                local effectsWindow = EventWindows:GetEffectWindow()
                if effectsWindow then
                    effectsWindow:Message(7, self.KillStreak .. " Kill Streak", "PrimePlugins/RaidTools/Images/skullstack.tga", false, "Killstreak Message") 
                end
            end

            if Turbine.Engine.GetGameTime() - self.LastKillTime < (30 + 10 * (self.KillAmount or 0)) then
                self.KillAmount = self.KillAmount + 1
                local effectsWindow = EventWindows:GetEffectWindow()
                if self.KillAmount > 1 and effectsWindow then
                    local message = nil
                    local icon
                    if self.KillAmount > 5 then
                        message = "Domination"
                        icon = "PrimePlugins/RaidTools/Images/skullgold100.tga"
                    else
                        message = self.KillMessages[self.KillAmount]
                    end            
        
                    effectsWindow:Message(4, message, icon, false, "Kill Message")
                end
        
                if AchievementHandler then
                    if Turbine.Gameplay.LocalPlayer.GetInstance():GetAlignment() == 2 then
                        AchievementHandler:CheckAchievementProgress("Creep", self.KillAmount)
                    else
                        AchievementHandler:CheckAchievementProgress("Freep", self.KillAmount)
                    end
                end
            else
                self.KillAmount = 1
            end
            if self.HighestMultiKill < self.KillAmount then self.HighestMultiKill = self.KillAmount end
            self.LastKillTime = Turbine.Engine.GetGameTime()
        end

        if Settings.EttenmoorsState and args.Name == self.playerName then
            self.KillStreak = 0
            self.FireEvent(self, self.PvPDeath, 
            { 
                ["KB_Name"] = args.Name, 
                ["KB_Source"] = args.Source,
                ["Daily_Killcount"] = self.charKBs, 
                ["Killed_By_Count"] = self.CharStats["KilledBy"][args.Name] or 1, 
                ["Killcount"] = self.CharStats["KB"][args.Name] or 0,
                ["Killstreak"] = self.KillStreak
            })
        end
    end

    self:AddCallbacks()
end

function PvpHandler:GetInfo()
    return {
        ["KB_Name"] = Settings.LastKBName, 
        ["KB_Source"] = "",
        ["Daily_Killcount"] = self.charKBs, 
        ["Killed_By_Count"] = self.CharStats["KilledBy"] and self.CharStats["KilledBy"][Settings.LastKBName] or 0, 
        ["Killcount"] = self.CharStats["KB"] and self.CharStats["KB"][Settings.LastKBName] or 0,
        ["Killstreak"] = self.KillStreak
    }
end

function PvpHandler:AddCallbacks()
    if ChatEventHandler then
        self.defeatEvent = AddCallback(ChatEventHandler, "Defeated", self.defeatFunction)
    end
end

function PvpHandler:RemoveCallbacks()
   RemoveCallback(ChatEventHandler, "Defeated", self.defeatEvent)
   self.defeatEvent = nil
end

function PvpHandler:Unload()
    self:RemoveCallbacks()
end