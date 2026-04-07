local itemBarColourHeal = Turbine.UI.Color.DarkGreen
local itemHoverColourHeal = Turbine.UI.Color.SeaGreen
 
local itemBarColourPower = Turbine.UI.Color.DarkBlue
local itemHoverColourPower = Turbine.UI.Color.Blue
 
local itemBarColourTemporary = Turbine.UI.Color.Purple
local itemHoverColourTemporary = Turbine.UI.Color.MediumPurple

function HandleHealingReceivedHeader(combatWindow, currentEncounterData)
    local HPS = FormatBigNumber(currentEncounterData.TotalHealing / ((currentEncounterData.CombatEndTime or currentEncounterData.oldGameTime) - currentEncounterData.CombatStartTime))
    combatWindow:AddListBoxItem(_G.classIcons[_G.player:GetClass()] or 0x410081D4, "Total Healing Received", string.format("%s | %s", HPS, FormatBigNumber(currentEncounterData.TotalHealing)), "", 1.01, itemBarColourHeal, itemHoverColourHeal, nil, nil)
end

local function HandleHealingReceivedBody(combatWindow, currentEncounterData)
    DataLoopFunction(currentEncounterData.HealingReceived, 
    function(name, value, highestValue) 
        combatWindow:AddListBoxItem(_G.icons[name] or 0x41019E79, name, FormatBigNumber(value), string.format("(%d)", currentEncounterData.HealingRecievedSkillHits[name]), value / highestValue, itemBarColourHeal, itemHoverColourHeal)
    end)
end

function HandleHealingReceivedDisplay(combatWindow, currentEncounterData)
    HandleHealingReceivedHeader(combatWindow, currentEncounterData)
    HandleHealingReceivedBody(combatWindow, currentEncounterData)
end

function HandleHealingReceivedSourceHeader(combatWindow, currentEncounterData)
    local HPS = FormatBigNumber(currentEncounterData.TotalHealing / ((currentEncounterData.CombatEndTime or currentEncounterData.oldGameTime) - currentEncounterData.CombatStartTime))
        combatWindow:AddListBoxItem(_G.classIcons[_G.player:GetClass()] or 0x410081D4, "Total Healing Received", string.format("%s | %s", HPS, FormatBigNumber(currentEncounterData.TotalHealing)), "", 1.01, itemBarColourHeal, itemHoverColourHeal)
end

local function HandleHealingReceivedSourceBody(combatWindow, currentEncounterData)
    DataLoopFunction(currentEncounterData.HealingReceivedTotalTarget, 
    function(name, value, highestValue) 
        combatWindow:AddListBoxItem(_G.icons[name] or 0x41019E79, name, FormatBigNumber(value), string.format("(%d)", currentEncounterData.HealingRecievedTargetHits[name]), value / highestValue, itemBarColourHeal, itemHoverColourHeal)
    end)
end

function HandleHealingReceivedSourceDisplay(combatWindow, currentEncounterData)
    HandleHealingReceivedSourceHeader(combatWindow, currentEncounterData)
    HandleHealingReceivedSourceBody(combatWindow, currentEncounterData)
end

function HandleHealingAppliedHeader(combatWindow, currentEncounterData)
    local HPS = FormatBigNumber(currentEncounterData.TotalHealingApplied / ((currentEncounterData.CombatEndTime or currentEncounterData.oldGameTime) - currentEncounterData.CombatStartTime))
    combatWindow:AddListBoxItem(_G.classIcons[_G.player:GetClass()] or 0x410081D4, "Total Healing Applied", string.format("%s | %s", HPS, FormatBigNumber(currentEncounterData.TotalHealingApplied)), "", 1.01, itemBarColourHeal, itemHoverColourHeal, nil, nil)
end

local function HandleHealingAppliedBody(combatWindow, currentEncounterData)
    DataLoopFunction(currentEncounterData.HealingReceivedApplied, 
    function(name, value, highestValue) 
        combatWindow:AddListBoxItem(_G.icons[name] or 0x41019E79, name, FormatBigNumber(value), string.format("(%d)", currentEncounterData.HealingRecievedSkillHitsApplied[name]), value / highestValue, itemBarColourHeal, itemHoverColourHeal)
    end)
end

function HandleHealingAppliedDisplay(combatWindow, currentEncounterData)
    HandleHealingAppliedHeader(combatWindow, currentEncounterData)
    HandleHealingAppliedBody(combatWindow, currentEncounterData)
end

function HandleHealingAppliedTargetHeader(combatWindow, currentEncounterData)
local HPS = FormatBigNumber(currentEncounterData.TotalHealingApplied / ((currentEncounterData.CombatEndTime or currentEncounterData.oldGameTime) - currentEncounterData.CombatStartTime))
combatWindow:AddListBoxItem(_G.classIcons[_G.player:GetClass()] or 0x410081D4, "Total Healing Applied", string.format("%s | %s", HPS, FormatBigNumber(currentEncounterData.TotalHealingApplied)), "", 1.01, itemBarColourHeal, itemHoverColourHeal)
end

local function HandleHealingAppliedTargetBody(combatWindow, currentEncounterData)
    DataLoopFunction(currentEncounterData.HealingReceivedTotalTargetApplied, 
    function(name, value, highestValue) 
        combatWindow:AddListBoxItem(_G.icons[name] or 0x41019E79, name, FormatBigNumber(value), string.format("(%d)", currentEncounterData.HealingRecievedTargetHitsApplied[name]), value / highestValue, itemBarColourHeal, itemHoverColourHeal)
    end)
end

function HandleHealingAppliedTargetDisplay(combatWindow, currentEncounterData)
    HandleHealingAppliedTargetHeader(combatWindow, currentEncounterData)
    HandleHealingAppliedTargetBody(combatWindow, currentEncounterData)
end

function HandlePowerReceivedHeader(combatWindow, currentEncounterData)
    local HPS = FormatBigNumber(currentEncounterData.PowerTotalHealing / ((currentEncounterData.CombatEndTime or currentEncounterData.oldGameTime) - currentEncounterData.CombatStartTime))
        combatWindow:AddListBoxItem(_G.classIcons[_G.player:GetClass()] or 0x410081D4, "Total Power Received", string.format("%s | %s", HPS, FormatBigNumber(currentEncounterData.PowerTotalHealing)), "", 1.01, itemBarColourPower, itemHoverColourPower)
end

local function HandlePowerReceivedBody(combatWindow, currentEncounterData)
    DataLoopFunction(currentEncounterData.PowerHealingReceived, 
    function(name, value, highestValue) 
        combatWindow:AddListBoxItem(_G.icons[name] or 0x41019E79, name, FormatBigNumber(value), string.format("(%d)", currentEncounterData.PowerHealingRecievedSkillHits[name]), value / highestValue, itemBarColourPower, itemHoverColourPower)
    end)
end

function HandlePowerReceivedDisplay(combatWindow, currentEncounterData)
    HandlePowerReceivedHeader(combatWindow, currentEncounterData)
    HandlePowerReceivedBody(combatWindow, currentEncounterData)
end

function HandleTemporaryMoraleHeader(combatWindow, currentEncounterData)
    combatWindow:AddListBoxItem(_G.classIcons[_G.player:GetClass()] or 0x410081D4, "Temporary Healing Received", string.format("%s", FormatBigNumber(currentEncounterData.TemporaryMorale)), "", 1.01, itemBarColourTemporary, itemHoverColourTemporary)
end

local function HandleTemporaryMoraleBody(combatWindow, currentEncounterData)

end

function HandleTemporaryMoraleDisplay(combatWindow, currentEncounterData)
    HandleTemporaryMoraleHeader(combatWindow, currentEncounterData)
    HandleTemporaryMoraleBody(combatWindow, currentEncounterData)
end