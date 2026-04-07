-- Dispatches to the display handler corresponding to the combatWindow's current mode.
-- Returns immediately without action if the encounter duration is zero or negative.
-- @param combatWindow Table representing the display window; its `mode` field selects which handler to invoke.
-- @param currentEncounterData Table containing encounter timing and metrics used by the handlers.
function HanldeDisplay(combatWindow, currentEncounterData)
    if (currentEncounterData.CombatEndTime or currentEncounterData.oldGameTime) - currentEncounterData.CombatStartTime <= 0 then
        return nil
    end
    if combatWindow.mode == "Damage" then
        HandleDamageDisplay(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Group Damage" then
        HandleGroupDamageDisplay(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Group Target Damage" then
        HandleGroupTargetDamageDisplay(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Group Healing Applied" then
        HandleGroupHealingAppliedDisplay(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Group Healing Received" then
        HandleGroupHealingReceivedDisplay(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Targets" then
        HandleTargetDisplay(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Corruptions" then
        HandleCorruptionsDisplay(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Killing Blows" then
        HandleKillingBlowDisplay(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Kills" then
        HandleKillsDisplay(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Taken Damage" then
        HandleTakenDisplay(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Taken Damage Targets" then
        HandleTakenTargetDisplay(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Buffs Uptime" then
        HandleBuffsUptimeDisplay(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Debuffs Uptime" then
        HandleDebuffsUptimeDisplay(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Buffs Received" then
        HandleBuffsReceivedDisplay(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Buffs Applied" then
        HandleBuffsAppliedDisplay(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "CC Breakers" then
        HandleCCBreakerDisplay(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "CC Breaks" then
        HandleCCBreakDisplay(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Healing Received" then
        HandleHealingReceivedDisplay(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Healing Received Source" then
        HandleHealingReceivedSourceDisplay(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Healing Received (Power)" then
        HandlePowerReceivedDisplay(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Healing Applied" then
        HandleHealingAppliedDisplay(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Healing Applied Target" then
        HandleHealingAppliedTargetDisplay(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Healing Received (Temporary)" then
        HandleTemporaryMoraleDisplay(combatWindow, currentEncounterData)
    end
end

function HandleHeadersOnly(combatWindow, currentEncounterData)
    if (currentEncounterData.CombatEndTime or currentEncounterData.oldGameTime) - currentEncounterData.CombatStartTime <= 0 then
        return nil
    end
    if combatWindow.mode == "Damage" then
        HandleDamageHeader(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Targets" then
        HandleTargetHeader(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Corruptions" then
        HandleCorruptionsHeader(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Taken Damage" then
        HandleTakenHeader(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Taken Damage Targets" then
        HandleTakenTargetHeader(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Healing Received" then
        HandleHealingReceivedHeader(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Healing Received Source" then
        HandleHealingReceivedSourceHeader(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Healing Received (Power)" then
        HandlePowerReceivedHeader(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Healing Applied" then
        HandleHealingAppliedHeader(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Healing Applied Target" then
        HandleHealingAppliedTargetHeader(combatWindow, currentEncounterData)
    elseif combatWindow.mode == "Healing Received (Temporary)" then
        HandleTemporaryMoraleHeader(combatWindow, currentEncounterData)
    end
end

function DataLoopFunction(data, func)
    local highestValue = -1
    for key, value in spairs(data, function(t, a, b) return t[a] > t[b] end) do
        if highestValue == -1 then
            highestValue = value
        end
        func(key, value, highestValue)
    end
end