local logger = PrimePlugins.PrimeCore.ErrorHandling.CreateOrGetLogger("CombatDataHandler", PrimePlugins.PrimeCore.ErrorHandling.LoggerType.Parse)

CombatDataHandler = class(Turbine.UI.Control)
-- Initializes the CombatDataHandler instance: establishes internal state, event dispatching, timers, callbacks, and the update loop.
-- 
-- Sets up:
-- - `CombatEvent` dispatcher that invokes either a single function or a list of functions with the provided args.
-- - Combat and encounter state, timing values, ID tracking, and storage for encounter history.
-- - An `InCombatChanged` callback on the local player to drive combat state transitions.
-- - A `ChatHandler` instance bound to this handler.
-- - `Update` function that throttles UI refreshes, updates headers, and performs after-combat cleanup when appropriate.
-- 
-- Finally invokes `CombatChangeHandling` to initialize the handler's combat-aware state.
function CombatDataHandler:Constructor()
    Turbine.UI.Control.Constructor(self)

    -- Deliver combat data somewhere
    self.CombatEvent = function(sender, event, args)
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



    self.combatState = false
    self.combatStartTime = 0

    self.encounterGraceTime = 2

    -- Saves data if there is a curren encounter going on
    self.currentEncounterData = nil
    self.encounterTable = {}

    self.oldGameTime = Turbine.Engine.GetGameTime()
    self.updateDelta = 1

    self.player = Turbine.Gameplay.LocalPlayer.GetInstance()
    self.isInCombat = self.player:IsInCombat()

    self.combatDelay = 3
    self.combatLeaveTime = 0
    self.combatEnterTime = 0

    self.afterCombatTimerDelay = 10

    self.currentID = 0
    self.currentViewingID = 0

    self.combatCallBack = AddCallback(self.player, "InCombatChanged", function(sender, args)
        self:CombatChangeHandling()
    end)

    self.chatHandler = ChatHandler(self)

    self.lastUpdate = 0

    self.sessionIDTracking = {}

    self.Update = function()
        local time = Turbine.Engine.GetGameTime()

        -- Space out updates to avoid spamming UI updates
        if self.lastUpdate + 1 < time then

            -- Only push UI updates if we actually viewing it
            if self.currentID == self.currentViewingID then
                self:UpdateCombatWindow()
            end
            self.lastUpdate = time
        end

        -- Constantly update the header to give a more responsive impression
        if self.currentID == self.currentViewingID then
            self:UpdateCombatWindowHeader()
        end

        -- We are not in combat anymore but we want to allow after combat gathering
        -- If we get below our grace period we need to terminate the session fully
        if self.afterCombat and self.OOCTimer < time then
            logger:Debug("Trying to stop graceful period for Encounter")
            self:CleanupEncounter()
        end
    end

    self:CombatChangeHandling()
end

-- Handle the switch of combat
function CombatDataHandler:CombatChangeHandling()
    -- We got into combat
    self.combatState = self.player:IsInCombat()
    if self.combatState then
        -- We only want to start a new session if our current session is either non existing or not an tracked encounter
        if self.currentEncounterData == nil or not(self.currentEncounterData:IsActiveEncounter()) or self:HasStoredEncounter() then
            self:Start()
        else
            logger:Debug("Skipping EncounterData start")
        end
    else
        -- We try to gracefully end our current sessions
        self:EndCombatEncounterStopping()
    end
end

function CombatDataHandler:ArchiveCurrentEncounter()
    -- Make sure we actually have an encounter to archive
    if self.currentEncounterData == nil then
        ThrowException("Trying to archive a nil enouncter!")
        return
    end

    -- Add history of our current encounter
    CombatWindowHandler:AddHistory(self.currentEncounterData, self.currentID)
    self:UpdateHistory()
end

function CombatDataHandler:Start()
    -- We have an ecounter that is still being handled we need to figure out what to do
    if self.currentEncounterData then
        -- The encounter has not been stopped yet
        -- This means a previous check was mishandeled so we want to throw an exception
        if self.currentEncounterData:IsAcceptingCombatData() then
            ThrowException("Combat encounter still running while a new one is attempted to be started")

            -- After sending an exception we want to rectify the situation
            self.currentEncounterData:Stop()
        end

        -- If we are in a situation that after combat grace period has not expired we need to stop it
        -- This is a valid situation so we only need to make sure the session is stopped
        self:CleanupEncounter()

        -- After archiving we clear the current encounter variable
        self.currentEncounterData = nil
    end

    -- Now we want to start a new encounter
    -- If anything went wrong in the previous in removing the current encounter we want throw an exception
    if self.currentEncounterData then
        ThrowException("Trying to start an sessions while another session was still active!")
        self.currentEncounterData:Terminate()
        self.currentEncounterData = nil
    end

    -- Clear up the windows
    CombatWindowHandler:Clear()

    -- Create a new encounter object for this sessions
    self.currentEncounterData = Encounter.Encounter()

    self.combatStartTime = Turbine.Engine.GetGameTime()

    -- Grab new ID for tracking the encounter within the handler
    local newID = self.currentID + 1

    -- Add it to our data storage
    self.encounterTable[newID] = self.currentEncounterData
    logger:Debug("Created new encounter ID: " .. tostring(newID))

    -- We handle a possible encounter here
    self:AttachEncounter()

    -- Update our current and currenviewingID to the new session ID
    self.currentViewingID = newID
    self.currentID = newID

    self:SetWantsUpdates(true)
    self.afterCombat = false
end

-- We have dropped combat so we want to handle possible events
function CombatDataHandler:EndCombatEncounterStopping()
    -- Trying to stop what does not exist is not possible
    -- Throw an exception to notify that we have had an illegal situation
    if self.currentEncounterData == nil then
        logger:Warning("Trying to stop encounter when it does not exist")
        return nil
    end

    -- If we tracked encounter for this session we want to do nothing on combat drop
    if self.currentEncounterData:IsEncounter() then
        return nil
    else
        -- We have an actual situation we want to handle
        self:TerminateEncounter()
    end
end

-- Here we handle the stopping of an encounter without checking if it needs to be stopped
function CombatDataHandler:TerminateEncounter()
    -- If there is no encounter it is already terminated, success
    if self.currentEncounterData == nil then
        logger:Warning("Trying to terminate encounter when it does not exist")
        return nil
    end
    logger:Debug("Terminating Encounter ID: " .. tostring(self.currentID))


    -- We signal the ecounter to stop tracking combat data
    self.currentEncounterData:Stop()

    -- We setup our timer to have a grace period we allow combat data to be parsed from the group
    self.OOCTimer = Turbine.Engine.GetGameTime() + self.afterCombatTimerDelay
    self.afterCombat = true
end

-- After we allowed for a grace period (or not)
-- Cleanup everything
function CombatDataHandler:CleanupEncounter()
    if self.currentEncounterData == nil then
        logger:Warning("Trying to cleanup encounter when it does not exist")
        return nil
    end
    logger:Debug("Cleanup Encounter ID: " .. tostring(self.currentID))

    -- Stops the data gathering
    self.currentEncounterData:StopAfterCombatDataGathering()

    -- Make sure our last update is pushed through
    self:ArchiveCurrentEncounter()
    self:UpdateCombatWindow()

    -- Update our status to reflect that we are doing nothing anymore
    self:SetWantsUpdates(false)
    self.afterCombat = false
    self.currentEncounterData = nil
end

-- An encounter has started
function CombatDataHandler:SetEncounter(encounterName, instance, tier)
    logger:Debug(string.format("Trying to set encounter [%s] {EncounterName: %s, InstanceName: %s, Tier: %s}", tostring(self.currentID), encounterName, instance, tier ))
    -- Clear whatever we have stored so we can safely start a new sessions
    self:ClearEncounterStorage()

    -- If we are already in combat we want to stop it
    -- Unless we are only briefly in combat we assume some overlap time
    if self.combatState then
        if Turbine.Engine.GetGameTime() - self.combatStartTime > self.encounterGraceTime then
            -- We are now in a new combat while the old combat was long
            -- We want to stop this combat so we can properly catch this
            self:TerminateEncounter()

            -- Now we want to launch a new instance to capture the new encounter
            self:Start()
        end
    end

    -- Now we want to attach to attach this encounter to either the next one or the current one
    if self.combatState then
        -- We are currently in combat and in the correct sessions
        self.currentEncounterData:SetEncounter(encounterName, instance, tier)
    else
        -- Store it for next session
        self:StoreEncounter(encounterName, instance, tier)
    end
end

-- Attach a stored encounter to the current session
-- If either doesn't exist we do nothing
function CombatDataHandler:AttachEncounter()
    if  self.currentEncounterData == nil or
        self.encounterName == nil or
        self.encounterTier == nil or
        self.encounterInstanceName == nil then
        return nil
    end

    logger:Debug(string.format("Attaching new encounter to encounterData [%s] {EncounterName: %s, InstanceName: %s, Tier: %s}", self.currentID, self.encounterName, self.encounterInstanceName, self.encounterTier))

    -- We pass the encounter data to the encounterdata container
    self.currentEncounterData:SetEncounter(self.encounterName, self.encounterInstanceName, self.encounterTier)

    -- After we set it we clear our handler storage to avoid false positives
    self:ClearEncounterStorage()
end

-- Store encounter data so we can use it when we start a session
function CombatDataHandler:StoreEncounter(encounterName, instance, tier)
    logger:Debug("Clearing Encounter Info Storage")
    self.encounterName = encounterName
    self.encounterTier = tier
    self.encounterInstanceName = instance
end

-- Clear the encounter storage
function CombatDataHandler:ClearEncounterStorage()
    logger:Debug("Clearing Encounter Info Storage")
    self.encounterName = nil
    self.encounterTier = nil
    self.encounterInstanceName = nil
end

function CombatDataHandler:HasStoredEncounter()
    return self.encounterName ~= nil
end

function CombatDataHandler:Reset()
    self:ClearEncounterStorage()
    self:TerminateEncounter()
    self:CombatChangeHandling()
end

function CombatDataHandler:CheckID(sessionID, groupStartTime)
    if self.sessionIDTracking[sessionID] == groupStartTime then
        return true
    end

    if self.sessionIDTracking[sessionID] == nil then
        self.sessionIDTracking[sessionID] = groupStartTime
        return true
    end

    Turbine.Shell.WriteLine("Wrong session")
    return false
end

-- Handle the end of an encounter
function CombatDataHandler:StopEncounter(won)
    logger:Debug("Stopping Encounter with state: " .. tostring(won))
    -- Check if the curren session is an encounter
    if self.currentEncounterData:IsEncounter() then
        -- The current session is an encounter so we want to stop it
        -- We only want a graceful stop to allow after combat operations to still happen
        self:TerminateEncounter()

        -- If it was a successful encounter we also want to output it
        if won then
            self.currentEncounterData:Output()
        end

        -- We also want to signal this information to be available for group functions
        self.currentEncounterData:OutputEncounterSessionData(won)
    end
end

function CombatDataHandler:UpdateHistory()
    if self.currentEncounterData then
        CombatWindowHandler:UpdateHistory(self.currentEncounterData)
    end
end

function CombatDataHandler:HandleDamage(damage, damageType, hitType, skillName, target, source)
    if self.currentEncounterData then
        self.currentEncounterData:UpdateDamage(damage, damageType, hitType, skillName, target, source)
    end
end

function CombatDataHandler:HandleDamageTaken(damage, damageType, hitType, skillName, target, source)
    if self.currentEncounterData then
        self.currentEncounterData:UpdateTakenDamage(damage, damageType, hitType, skillName, target, source)
    end
end

function CombatDataHandler:HandleCorruption(name, target)
    if self.currentEncounterData then
        self.currentEncounterData:HandleCorruption(name, target)
    end
end

function CombatDataHandler:HandleKB(Source, Target)
    if self.currentEncounterData then
        self.currentEncounterData:UpdateKB(Source, Target)
    end
end

function CombatDataHandler:UpdateSayHistory(Source, Message)
    if self.currentEncounterData then
        self.currentEncounterData:UpdateSayHistory(Source, Message)
    end
end

function CombatDataHandler:AddTemporaryMorale(Amount)
    if self.currentEncounterData then
        self.currentEncounterData:AddTemporaryMorale(Amount)
    end
end

function CombatDataHandler:HandleBuffSource(Source, SkillName, Target)
    if self.currentEncounterData then
        self.currentEncounterData:HandleBuffsSource(Source, SkillName, Target)
    end
end

function CombatDataHandler:HandleBuffTarget(Source, SkillName, Target)
    if self.currentEncounterData then
        self.currentEncounterData:HandleBuffsTarget(Source, SkillName, Target)
    end
end


function CombatDataHandler:HandleHealingReceived(HitType, SkillName, Healing, Type, Source)
    if self.currentEncounterData then
        self.currentEncounterData:HandleHealingReceived(HitType, SkillName, Healing, Type, Source)
    end
end

function CombatDataHandler:HandleClassResource(Resource)
    if self.currentEncounterData then
        self.currentEncounterData:HandleClassResource(Resource)
    end
end

function CombatDataHandler:HandleHealingApplied(HitType, SkillName, Healing, Type, Source)
    if self.currentEncounterData then
        self.currentEncounterData:HandleHealingApplied(HitType, SkillName, Healing, Type, Source)
    end
end

function CombatDataHandler:HandleCCBreak(Culprit, Target, CCType)
    if self.currentEncounterData then
        self.currentEncounterData:HandleCCBreak(Culprit, Target, CCType)
    end
end

function CombatDataHandler:HandleSkillUse(SkillName)
    if self.currentEncounterData then
        self.currentEncounterData:HandleSkillUse(SkillName)
    end
end

function CombatDataHandler:GetEncounterData()
    if self.encounterTable[self.currentViewingID] then 
        return self.encounterTable[self.currentViewingID]
    end
end

function CombatDataHandler:UpdateCombatWindow()
    --CombatWindow
    if self.encounterTable[self.currentViewingID] then
        CombatWindowHandler:UpdateWindows(self.encounterTable[self.currentViewingID])
    end
end

function CombatDataHandler:UpdateCombatWindowHeader()
    --CombatWindow
    if self.encounterTable[self.currentViewingID] then
        CombatWindowHandler:UpdateWindowHeaderss(self.encounterTable[self.currentViewingID])
    end
end


function CombatDataHandler:SetViewingID(id)
    self.currentViewingID = id
    self:UpdateCombatWindow()
end