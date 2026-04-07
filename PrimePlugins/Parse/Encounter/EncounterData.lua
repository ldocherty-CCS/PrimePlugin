local logger = PrimePlugins.PrimeCore.ErrorHandling.CreateOrGetLogger("EncounterData", PrimePlugins.PrimeCore.ErrorHandling.LoggerType.Parse)

Encounter = class(Turbine.UI.Control)
-- Initialize a new Encounter instance, preparing all state and data structures needed to collect and aggregate combat metrics.
-- Sets initial timestamps, captures local player and group information, configures tracking flags (including optional wrath tracking for Beorning), and allocates tables for skills, targets, damage/healing breakdowns, effects, buffs, corruption, and output buffers.
-- Begins active data collection by enabling updates and calling Start.
function Encounter:Constructor()
    Turbine.UI.Control.Constructor(self)

    logger:Debug("Creating new EncounterData container")

    self.MoralePower = {
        ["Morale"] = 1,
        ["Power"] = 2,
        ["Wrath"] = 3, --?
    }

    self.DamageSkillFilterList = {
        ["Self Smite"] = true,
        ["Overwhelming Blight Power"] = true,
    }

    self.CombatStartTime = Turbine.Engine.GetGameTime()
    self.oldGameTime = Turbine.Engine.GetGameTime() - 1
    self.currentGameTime = Turbine.Engine.GetGameTime()
    self.date = Turbine.Engine.GetDate()
    self.player = Turbine.Gameplay.LocalPlayer.GetInstance()
    self.playerName = self.player:GetName()
    self.group = _G.group
    self.groupCommands = {}
    self.groupData = {}
    self.groupTotalDamage = 0
    self.groupTotalHealing = 0
    self.groupTotalHealingReceived = 0
    self.groupTargetInfo = {}
    self.commands = {}
    self.groupStartTime = math.round(self.CombatStartTime)

    self.baseEncounterActive = true

    self.acceptingAfterCombatData = false
    self.encounterDone = false
     self.isEncounter = false

    self.trackWrath = self.player:GetClass() == Turbine.Gameplay.Class.Beorning

    if self.trackWrath then
        self.classAttribute = self.player:GetClassAttributes()
    end

    self:SetWantsUpdates(true)

    self.date = {}

    self.UpdateDelay = 1
    self.decimalPlaces = 1
    self.combatTime = 0
    self.currentCombatTime = 0
    --self.StartTimesLUT[self.CombatStartTime] = Turbine.Engine.GetGameTime()

    -- Per seconds
    self.DPSMapped = {}
    self.TPSMapped = {}

    -- Skill Data
    self.SkillsMapped = {}
    self.ItemsMapped = {}
    self.SkillIcons = {}
    self.SkillDamage = {}
    self.SkillHits = {}
    self.SkillDamageTypes = {}
    self.SkillMaxDamage = {}
    self.SkillTotalHits = {}

    -- Target Skill Data
    self.TargetSkillsMapped = {}
    self.TargetItemsMapped = {}
    self.TargetSkillIcons = {}
    self.TargetSkillDamage = {}
    self.TargetSkillHits = {}
    self.TargetSkillDamageTypes = {}
    self.TargetSkillMaxDamage = {}
    self.TargetSkillTotalHits = {}

    -- Target Data
    self.TargetDamage = {}
    self.TargetHits = {}
    self.TargetDamageTypes = {}

    -- Misc tracking
    self.TargetBreakdown = {}
    self.PowerMapped = {}
    self.MoraleMapped = {}
    self.DamageMapped = {}
    self.DamageTakenMapped = {}
    self.HealingReceivedMapped = {}
    self.HealingAppliedMapped = {}
    self.WrathMapped = {}

    self.DamageBreakdownMapped = {}
    self.DamageTakenBreakdownMapped = {}
    self.HealingReceivedBreakdownMapped = {}
    self.HealingAppliedBreakdownMapped = {}

    self.DamageBreakdownMappedTarget = {}
    self.DamageTakenBreakdownMappedTarget = {}
    self.HealingReceivedBreakdownMappedTarget = {}
    self.HealingAppliedBreakdownMappedTarget = {}

    -- Corruptions
    self.CorruptionTotal = 0
    self.CorruptionBreakdown = {}
    self.CorruptionsTargetTotal = {}
    self.CorruptionTargetBreakdown = {}
    self.TargetCorruptionBreakdown = {}

    -- KBs
    self.KillingBlows = {}
    self.TotalKillingBlows = {}
    self.Kills = {}
    self.KillBreakdown = {}

    -- Damage taken
    self.TotalTakenHits = 0
    self.MaxDamageTaken = 0
    self.DamageTaken = 0
    self.PreviousDamageTaken = 0
    self.DamageTakenSkillMaxDamage = {}
    self.DamageTakenSkillTotalHits = {}
    self.DamageTakenSkills = {}
    self.DamageTakenTargets = {}
    self.DamageTakenTargetsSkillDamage = {}
    self.DamageTakenTargetsTotalHits = {}
    self.DamageTakenTargetsMaxDamage = {}

    self.DamageTakenType = {
        -- True damage - reflect 
        [""] = 0,

        -- Physical damages
        ["Common"] = 0,
        ["Ancient Dwarf-make"] = 0,
        ["Beleriand"] = 0,
        ["Fell-wrought"] = 0,
        ["Orc-craft"] = 0,
        ["Westernesse"] = 0,
        

        -- Tactical types
        ["Acid"] = 0,
        ["Fire"] = 0,
        ["Frost"] = 0,
        ["Light"] = 0,
        ["Lightning"] = 0,
        ["Shadow"] = 0,
        ["Morgul-forged"] = 0,
    }
    self.DamageTakenSkillsType = {}
    self.DamageTakenTargetSkillsType = {}
    self.DamageTakenTargetType = {}

    self.DamageTakenHitType = {
        [""] = 0,
        ["critical "] = 0,
        ["devastating "] = 0,
        ["partially blocked "] = 0,
        ["partially parried "] = 0,
        ["partially evaded "] = 0,
        ["blocked"] = 0,
        ["parried"] = 0,
        ["evaded"] = 0,
        ["resisted"] = 0,
        ["immune"] = 0,
        ["missed"] = 0,
    }
    self.DamageTakenSkillsHitType = {}
    self.DamageTakenTargetSkillsHitType = {}
    self.DamageTakenTargetHitType = {}

    -- Buffs
    self.Buffs = {}
    self.BuffsSource = {}
    self.BuffsTarget = {}
    self.BuffsApplied = {}

    -- Healing
    self.TemporaryMorale = 0
    self.TotalHealing = 0
    self.HealingHits = 0
    self.HealingReceived = {}
    self.HealingReceivedHitType = {
        [""] = 0,
        ["critical "] = 0,
    }
    self.HealingReceivedSkillHitType = {}
    self.HealingRecievedSkillHits = {}

    self.HealingReceivedTotalTarget = {}
    self.HealingRecievedTargetHits = {}
    self.HealingRecievedTargetSkillHits = {}
    self.HealingReceivedSkillsTarget = {}
    self.HealingReceivedHitTypeTarget = {}
    self.HealingReceivedSkillsHitTypeTarget = {}


    self.PowerTotalHealing = 0
    self.PowerHealingHits = 0
    self.PowerHealingReceived = {}
    self.PowerHealingReceivedHitType = {
        [""] = 0,
        ["critical "] = 0,
    }
    self.PowerHealingReceivedSkillHitType = {}
    self.PowerHealingRecievedSkillHits = {}

    self.PowerHealingReceivedTotalTarget = {}
    self.PowerHealingRecievedTargetHits = {}
    self.PowerHealingRecievedTargetSkillHits = {}
    self.PowerHealingReceivedSkillsTarget = {}
    self.PowerHealingReceivedHitTypeTarget = {}
    self.PowerHealingReceivedSkillsHitTypeTarget = {}

    -- Healing applied
    self.TotalHealingApplied = 0
    self.HealingHitsApplied = 0
    self.HealingReceivedApplied = {}
    self.HealingReceivedHitTypeApplied = {
        [""] = 0,
        ["critical "] = 0,
    }
    self.HealingReceivedSkillHitTypeApplied = {}
    self.HealingRecievedSkillHitsApplied = {}

    self.HealingReceivedTotalTargetApplied = {}
    self.HealingRecievedTargetHitsApplied = {}
    self.HealingRecievedTargetSkillHitsApplied = {}
    self.HealingReceivedSkillsTargetApplied = {}
    self.HealingReceivedHitTypeTargetApplied = {}
    self.HealingReceivedSkillsHitTypeTargetApplied = {}

    
    self.PowerTotalHealingApplied = 0
    self.PowerHealingHitsApplied = 0
    self.PowerHealingReceivedApplied = {}
    self.PowerHealingReceivedHitTypeApplied = {
        [""] = 0,
        ["critical "] = 0,
    }
    self.PowerHealingReceivedSkillHitTypeApplied = {}
    self.PowerHealingRecievedSkillHitsApplied = {}

    self.PowerHealingReceivedTotalTargetApplied = {}
    self.PowerHealingRecievedTargetHitsApplied = {}
    self.PowerHealingRecievedTargetSkillHitsApplied = {}
    self.PowerHealingReceivedSkillsTargetApplied = {}
    self.PowerHealingReceivedHitTypeTargetApplied = {}
    self.PowerHealingReceivedSkillsHitTypeTargetApplied = {}


    -- Damage types totals
    self.DamagetTypeData = {
        -- True damage - reflect 
        [""] = 0,

        -- Physical damages
        ["Common"] = 0,
        ["Ancient Dwarf-make"] = 0,
        ["Beleriand"] = 0,
        ["Fell-wrought"] = 0,
        ["Orc-craft"] = 0,
        ["Westernesse"] = 0,

        -- Tactical types
        ["Acid"] = 0,
        ["Fire"] = 0,
        ["Frost"] = 0,
        ["Light"] = 0,
        ["Lightning"] = 0,
        ["Shadow"] = 0,
        ["Morgul-forged"] = 0,
    }

    self.HitTypeData = {
        [""] = 0,
        ["critical "] = 0,
        ["devastating "] = 0,
        ["partially blocked "] = 0,
        ["partially parried "] = 0,
        ["partially evaded "] = 0,
        ["blocked"] = 0,
        ["parried"] = 0,
        ["evaded"] = 0,
        ["resisted"] = 0,
        ["immune"] = 0,
        ["missed"] = 0,

    }

    -- Totals
    self.CurrentTotalDamage = 0
    self.PreviousTotalDamage = 0
    self.PreviousHealingReceived = 0
    self.PreviousHealingApplied = 0
    self.Actions = 0
    self.ItemActions = 0
    self.MaxDamage = 0
    self.TotalHits = 0

    -- Contain all times when stack number of effects are added
    self.EffectStartTimes = {}

    -- Track stacks of effects
    self.EffectCounts = {}

    -- Encounterdata table
    self.EffectData = {}

    -- The same but for debuffs
    self.DebuffEffectData = {}
    self.DebuffTable = {}

    -- CCBreak
    self.CCCauseTable = {}
    self.CCCauseTargetTable = {}
    self.CCTargetTable = {}
    self.CCTargetCauseTable = {}

    -- Effect applied tracking
    self.EffectApplicationTimes = {}
    self.EffectRemovalTimes = {}

    -- Data Output
    self.DamageOutput = {}
    self.DamageTakenOutput = {}
    self.HealingAppliedOutput = {}
    self.HealingReceivedOutput = {}
    self.SayOutput = {}
    self.ResourceOutput = {}

    self.notActive = true

    self:Start()
end

function Encounter:Start()
    logger:Debug("Starting EncounterData container")
    self:SetWantsUpdates(true)

    self.notActive = false

    self.playerEffects = self.player:GetEffects()
    for i = 1, self.playerEffects:GetCount() do
        self:EffectAdded(self.playerEffects:Get(i))
    end

    self.effectAddedCallback = AddCallback(self.playerEffects, "EffectAdded", function(sender, args)
        self:EffectAdded(self.playerEffects:Get(args.Index))
    end)

    self.effectRemovedCallback = AddCallback(self.playerEffects, "EffectRemoved", function(sender, args)
        if args.Effect then
            self:EffectRemoved(args.Effect)
        end
    end)

    if SkillEventHandler then
        self.ResourceOutput[0] = SkillEventHandler:GetResource()
    end

    self.date = Turbine.Engine.GetDate()

    self:StartCommand()
end

function Encounter:Update()
    if self.baseEncounterActive then
        self.currentGameTime = Turbine.Engine.GetGameTime()
        if self.currentGameTime == self.oldGameTime then
            return(true)
        end
        local delta = self.currentGameTime - self.oldGameTime
        if delta < self.UpdateDelay then return end

        self.oldGameTime = numberRound(self.currentGameTime, self.decimalPlaces)

        if self.player:IsInCombat() then
            --self.CurrentItem = self.CurrentItem + 1

            self.currentCombatTime = numberRound(self.currentGameTime - self.CombatStartTime)

            self.combatTime = string.format("%ds", self.currentCombatTime)
            self.PowerMapped[self.currentCombatTime] = {self.combatTime, self.player:GetPower()}
            self.MoraleMapped[self.currentCombatTime] = {self.combatTime, self.player:GetMorale()}

            if self.trackWrath then
                self.WrathMapped[self.currentCombatTime] = {self.combatTime, self.classAttribute:GetWrath()}
            end

            self.PreviousTotalDamage = self.CurrentTotalDamage
            self.PreviousDamageTaken = self.DamageTaken
            self.PreviousHealingReceived = self.TotalHealing
            self.PreviousHealingApplied = self.TotalHealingApplied

        end
    end

    self:GroupCommand()
end

function Encounter:Stop()
    logger:Debug("Stopping EncounterData container")
    self.notActive = true
    self.acceptingAfterCombatData = true
    self.baseEncounterActive = false

    self.CombatEndTime = Turbine.Engine.GetGameTime()

    local endTime = Turbine.Engine.GetGameTime()

    RemoveCallback(self.playerEffects, "EffectAdded", self.effectAddedCallback)
    RemoveCallback(self.playerEffects, "EffectRemoved", self.effectRemovedCallback)

    for effectName, effectCount in pairs(self.EffectCounts) do
        if effectCount > 0 then
            for i = 1, effectCount do
                local longName = string.format("%s@@%s", effectName, i)
                if self.EffectStartTimes[effectName] and self.EffectStartTimes[effectName][self.EffectCounts[effectName]] then
                    if self.DebuffTable[effectName] then
                        if not(self.DebuffEffectData[longName]) then
                            self.DebuffEffectData[longName] = 0
                        end
                        self.DebuffEffectData[longName] = self.DebuffEffectData[longName] + (endTime - self.EffectStartTimes[effectName][self.EffectCounts[effectName]])
                    else
                        if not(self.EffectData[longName]) then
                            self.EffectData[longName] = 0
                        end
                        self.EffectData[longName] = self.EffectData[longName] + (endTime - self.EffectStartTimes[effectName][self.EffectCounts[effectName]])
                    end
                end

                if not self.EffectRemovalTimes[longName] then
                    self.EffectRemovalTimes[longName] = {}
                end
        
                table.insert(self.EffectRemovalTimes[longName], self.currentGameTime - self.CombatStartTime)
            end
        end
    end
    if SkillEventHandler then
        self.ResourceOutput[endTime - self.CombatStartTime] = SkillEventHandler:GetResource()
    end

    self:GroupCommand()
end

-- Make sure also the las
function Encounter:StopAfterCombatDataGathering()
    logger:Debug("Stopping EncounterData container data gathering")
    self.acceptingAfterCombatData = false
    self:SetWantsUpdates(false)
    self:StopCommand()
end

-- In one go stop the encounter fully
function Encounter:Terminate()
    self:Stop()
    self:StopAfterCombatDataGathering()
end

function Encounter:IsAcceptingCombatData()
    return not(self.notActive)
end

function Encounter:IsAcceptingAfterCombatEndData()
    return self.acceptingAfterCombatData
end

function Encounter:Unload()
    self:SetParent(nil)
    local controlList = self:GetControls()
    for i = 1, controlList:GetCount() do
        controlList:RemoveAt(1)
    end
    for key, _ in pairs(self) do
        self[key] = nil
    end
    --collectgarbage()
end
