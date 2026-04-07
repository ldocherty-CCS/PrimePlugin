local logger = PrimePlugins.PrimeCore.ErrorHandling.CreateOrGetLogger("FightHandler", PrimePlugins.PrimeCore.ErrorHandling.LoggerType.Instances)

FightHandler = class(Turbine.UI.Control)
-- Initializes the FightHandler with fight definitions and instance names and registers chat callbacks to detect and handle encounter events.
-- @param fightData Table mapping encounter names and trigger lines to fight configuration data.
-- @param instanceNames Table mapping instance IDs to human-readable instance names.
function FightHandler:Constructor(fightData, instanceNames)
    self.player = Turbine.Gameplay.LocalPlayer.GetInstance()

    self.FightLines = fightData
    self.InstanceNames = instanceNames

    if not(self.chatCallback) then
        self.chatCallback = AddCallback(ChatEventHandler, "SayInfo", function(args)
            self:HandleInitialise(args)

            self:Parse(args)
        end)
    end

    if not(self.defeatCallback) then
        self.defeatCallback = AddCallback(ChatEventHandler, "Retreat", function(args)
            if self.InFight then
                self:HanldeEnd("", args.Name, nil)
            end
        end)
    end

    if not(self.killCallback) then
        self.killCallback = AddCallback(ChatEventHandler, "Defeated", function(args)
            if self.InFight then
                self:HanldeEnd("", nil, args.Name)
            end
        end)
    end
end

function FightHandler:HandleInitialise(args)
    if self.FightLines[args.Source] and self.FightLines[args.Source][args.Message] then
        self:Initialise(self.FightLines[args.Source][args.Message])
    end
end

function FightHandler:Initialise(fightLines)
    self:Clean()

    logger:Debug("Initialise Fight Data")

    self.InstanceTier = Settings.InstanceTier
    self.InstanceID =  fightLines.Instance_ID
end

function FightHandler:Clean()
    logger:Debug("Cleaning Fight Data")
    self.InFight = false

    self.BossID = nil
    self.BossName = nil
    self.PhaseLines = nil
    self.EndLines = nil

    self.CurrentPhase = nil
    self.MaxPhases = nil

    self.StartTime = nil
    self.PhaseStartTime = nil
    --collectgarbage()
end

function FightHandler:Parse(args)
    local name = args.Source
    local cleanedLine = args.Message 
    if self.FightLines[name] and self.FightLines[name][cleanedLine] then
        if (not(self.InFight) or (self.InFight and not(self.player:IsInCombat()))) then
            self:HandleStart(name, cleanedLine)
        end
    elseif self.InFight then
        self:HandleFight(cleanedLine)
    end
end

function FightHandler:HandleStart(name, cleanedLine)
    logger:Debug(string.format("Handle Fight Start"))

    --Find if the fight is starting
    if (not(self.InFight) or (self.InFight and not(self.player:IsInCombat()))) and self.FightLines[name] and self.FightLines[name][cleanedLine] then
        self:SetupStart(name, cleanedLine)
        return
    end

    self:HandleFight(cleanedLine)
end
        --[[
        [""] = {
            ["Boss_ID"] = 1,
            ["Phase_Lines"] = {},
            ["End_Lines"] = {},
            ["Boss_Name"] = "",
            ["Boss_Count"] = 1,
        },
        --]]
function FightHandler:SetupStart(name, cleanedLine)
    -- [1] Boss ID [2] Phases lines [3] End Line
    local RaidInfo = self.FightLines[name][cleanedLine]
    self.BossID = RaidInfo.Boss_ID
    self.PhaseLines = RaidInfo.Phase_Lines
    self.PhaseCount = tablelength(self.PhaseLines)
    self.EndLines = RaidInfo.End_Lines
    self.BossName = RaidInfo.Boss_Name
    self.InstanceID = RaidInfo.Instance_ID
    self.InstanceName = self.InstanceNames[RaidInfo.Instance_ID] or ""
    self.MaxPhases = tablelength(self.PhaseLines)
    self.StartTime = Turbine.Engine.GetGameTime()
    self.PhaseStartTime = Turbine.Engine.GetGameTime()
    self.InFight = true
    self.CurrentPhase = 1
    self.SuccessCount = 0
    local succesLines = 0
    for key, value in pairs(RaidInfo.End_Lines) do
        if value[3] then
            succesLines = succesLines + 1
        end
    end
    self.LinesOnly = succesLines == self.BossCount

    -- Update line for group parse
    if Roles then Roles:OutputLine() end

    --self.BossTable = RaidInfo[6] and (RaidInfo[6].All or RaidInfo[6][self.InstanceTier] or nil) or nil

    --self.BossCount = self.BossTable and tablelength(self.BossTable) or RaidInfo[5] or 1

    self.BossCount = RaidInfo.Boss_Count or 1
    if combatTimer then
        combatTimer:ChangeMode(true)
    end

    if InstanceController then
        InstanceController:FightStart({["Boss_Name"] = self.BossName, ["Boss_Tier"] = self.InstanceTier})
        InstanceController:FightPhase({["Boss_Name"] = self.BossName, ["Boss_Tier"] = self.InstanceTier, ["Phase"] = self.CurrentPhase})
    end

    logger:Debug(string.format("Setup Fight {Name: %s, ID: %s, Tier: %s, MaxPhases: %s}", self.BossName, self.BossID, self.InstanceTier, self.MaxPhases))

    ChatOutput("<rgb=#f79000>Started encounter \"" .. self.BossName .. "\" <".. tostring(self.InstanceName) .."> on Tier " .. self.InstanceTier .." difficulty, good luck!")
end

function FightHandler:HandleFight(cleanedLine)
    --ChatOutput(cleanedLine)
    -- Return if the fight didn't start and not ongoing
    if not(self.InFight) then return end

    -- We are in a fight

    -- Check for phase ending
    if self.PhaseLines and self.PhaseLines[cleanedLine] then

        logger:Debug(string.format("Phasing Fight with Line [%s]", cleanedLine))

        -- [1] Boss ID [2] Phase #
        local phaseTemp = self.PhaseLines[cleanedLine]

        if self.BossID == phaseTemp[1] and self.CurrentPhase < phaseTemp[2] then
            self.CurrentPhase = phaseTemp[2]
            local PhaseDuration = Turbine.Engine.GetGameTime() - self.PhaseStartTime
            ChatOutput("<rgb=#f79000>Completed phase " .. self.CurrentPhase - 1 .. " in " .. TimeDeltaToString(PhaseDuration))
            local effectsWindow = EventWindows:GetEffectWindow()
            if effectsWindow then
                effectsWindow:Message(8, "<rgb=#0008CFF>Phase ".. self.CurrentPhase .."</rgb>",nil,false)
            end
            self.PhaseStartTime = Turbine.Engine.GetGameTime()
            if InstanceController then
                InstanceController:FightPhase({["Boss_Name"] = self.BossName, ["Boss_Tier"] = self.InstanceTier, ["Phase"] = self.CurrentPhase})
            end
            return
        end
    end

    self:HanldeEnd(cleanedLine)
end

function FightHandler:HanldeEnd(cleanedLine, defeat, bossDefeat)
    -- Check for fight ending
    local detectWipe = defeat ~= nil --and tablelength(self.EndLines) < 2

    if self.EndLines and self.EndLines[cleanedLine] or detectWipe or bossDefeat then

        -- [1] Boss ID [2] Boss Name [3] Success
        local EndTemp
        if self.EndLines then
            EndTemp = self.EndLines[cleanedLine]
        end

        if detectWipe or EndTemp and self.BossID == EndTemp[1] or bossDefeat then 

            if bossDefeat then
                if self.LinesOnly then return end
                if not(string.find(self.BossName, bossDefeat, 1, true) or self.BossName == bossDefeat) then
                    return
                end
            end

            local tempData = StatEventHandling:ReturnBossData(self.InstanceID, self.BossName, self.InstanceTier)
            local FightDuration = Turbine.Engine.GetGameTime() - self.StartTime
            
            -- We win
            if EndTemp and EndTemp[3] or bossDefeat then
                self.SuccessCount = self.SuccessCount + 1
                logger:Debug(string.format("Fight Success Count %s", self.SuccessCount))
                if self.SuccessCount >= self.BossCount then
                    if tempData["FirstCompletion"] < 0 then
                        if AchievementsPopup then
                            AchievementsPopup:AddItem(0x410DB85B, "Achievement Earned", "First Completion", string.format("Defeated %s", self.BossName), self.InstanceTier)
                        end
                        ChatOutput("<rgb=#f79000>Congratulations on your first successful clear on Tier " .. self.InstanceTier .. " difficulty! You have wiped ".. tempData["Wipes"] .. " times before this completion!")
                    end
                    
                    if FightDuration < tempData["BestTime"] then
                        ChatOutput("<rgb=#f79000>Completed encounter " .. self.BossName .. " in " .. TimeDeltaToString(FightDuration) .. ", new best time! You have completed this encounter ".. tempData["Completions"] + 1 .. " times on Tier " .. self.InstanceTier .. " difficulty!")
                    else
                        ChatOutput("<rgb=#f79000>Completed encounter " .. self.BossName .. " in " .. TimeDeltaToString(FightDuration) .. ", your best time is: ".. TimeDeltaToString(tempData["BestTime"]) .."! You have completed this encounter ".. tempData["Completions"] + 1 .. " times on Tier " .. self.InstanceTier .. " difficulty!")
                    end
                    
                    if _G.ServerName == nil or _G.ServerName ~= "Bullroarer" and _G.ServerName ~= "Palantir" then
                        StatEventHandling:SaveBossData(self.InstanceID, self.BossName, self.InstanceTier, FightDuration, true, self.player)
                        if InstanceController then
                            local _, accData = StatEventHandling:GetData()
                            InstanceController:FightEnd({["Boss_Name"] = self.BossName, ["Completion"] = true, ["Boss_Completion"] = true, ["Boss_Completion_Time"] = TimeDeltaToString(FightDuration), ["Boss_Tier"] = self.InstanceTier, ["Boss_Wipes"] = accData["BossData"][self.InstanceID][self.BossName][self.InstanceTier]["Wipes"]})
                        end
                    else
                        logger:Information("Stat updating skipped on test servers")
                    end
                else
                    return
                end
            end

            -- We Lost
            if detectWipe or EndTemp and not(EndTemp[3]) and FightDuration > 5 then
                ChatOutput("<rgb=#f79000>Wiped after " .. TimeDeltaToString(FightDuration) .. ", you have wiped " .. tempData["Wipes"] + 1 .. " times on Tier " .. self.InstanceTier .. " difficulty.")
                if _G.ServerName == nil or _G.ServerName ~= "Bullroarer" and _G.ServerName ~= "Palantir" then
                    StatEventHandling:SaveBossData(self.InstanceID, self.BossName, self.InstanceTier, FightDuration, false, self.player)
                    if InstanceController then
                        local _, accData = StatEventHandling:GetData()
                        InstanceController:FightEnd({["Boss_Name"] = self.BossName, ["Boss_Completion"] = false, ["Boss_Completion_Time"] = TimeDeltaToString(FightDuration), ["Boss_Tier"] = self.InstanceTier, ["Boss_Wipes"] = accData["BossData"][self.InstanceID][self.BossName][self.InstanceTier]["Wipes"]})
                    end
                else
                    logger:Information("Stat updating skipped on test servers")
                end
            end
            
            if combatTimer then
                combatTimer:ChangeMode(false)
            end
            if EventWindows:GetTimerWindow() then EventWindows:GetTimerWindow():Clear() end
            self.InFight = false
        end
    end
end

function FightHandler:FightStatus()
    return self.InFight
end

function FightHandler:PareTextLine(message)
    local name, _, line = string.match(message, ">(.*)<\\Select> (.*), ''(.*)''")
    if not(name) and message then
        return "", message:gsub("\n", "")
    end
    return name, line
end