local function GetCombatTime(currentEncounterData)
    return (currentEncounterData.CombatEndTime or currentEncounterData.oldGameTime) 
           - currentEncounterData.CombatStartTime 
           - (currentEncounterData.notActive and 0 or 4)
end

-- Damage
local itemBarColour = Turbine.UI.Color.DarkRed
local itemHoverColour = Turbine.UI.Color.IndianRed

function HandleGroupDamageHeader(combatWindow, currentEncounterData)
    local time = GetCombatTime(currentEncounterData)
    local DPS = time <= 0 and "0" or FormatBigNumber(currentEncounterData.groupTotalDamage / time)
    combatWindow:AddListBoxItem(0x410081D4, "Total Damage", string.format("%s | %s", DPS, FormatBigNumber(currentEncounterData.groupTotalDamage)), "", 1.01, itemBarColour, itemHoverColour, nil, nil)
end

local function HandleGroupDamageBody(combatWindow, currentEncounterData)
    local time = GetCombatTime(currentEncounterData)
    local highestValue = -1
    for _, value in spairs(currentEncounterData.groupData, function(t, a, b) return t[a].Damage > t[b].Damage end) do
        if highestValue == -1 then
            highestValue = value.Damage
        end
        local DPS = time <= 0 and "0" or FormatBigNumber((tonumber(value.Damage) or 0) / time)
        combatWindow:AddListBoxItem(_G.classIcons[Turbine.Gameplay.Class[value.Class]] or 0x410081D4, value.Name, FormatBigNumber(tonumber(value.Damage)), DPS, value.Damage / highestValue, _G.ClassColoursTurbine[Turbine.Gameplay.Class[value.Class]] or itemBarColour, itemHoverColour)
    end
end

-- Renders the group damage section (header and body) into the given combat window.
-- @param combatWindow UI container (list box) where header and body items will be added.
-- @param currentEncounterData Table containing encounter totals and per-member damage data used to populate the display.
function HandleGroupDamageDisplay(combatWindow, currentEncounterData)
    HandleGroupDamageHeader(combatWindow, currentEncounterData)
    HandleGroupDamageBody(combatWindow, currentEncounterData)
end

-- Adds a header row to the combat window displaying total group damage and its DPS.
-- Computes elapsed combat time from `currentEncounterData` (uses `CombatEndTime` or `oldGameTime`, subtracts `CombatStartTime`, and adjusts by `notActive`), formats DPS and total damage, and adds a styled list item to `combatWindow`.
-- @param combatWindow The UI list box or window to receive the header row.
-- @param currentEncounterData Table containing encounter metrics (expects `CombatStartTime`, `CombatEndTime` or `oldGameTime`, optional `notActive`, and `groupTotalDamage`).
function HandleGroupTargetDamageHeader(combatWindow, currentEncounterData)
    HandleGroupDamageHeader(combatWindow, currentEncounterData)
end

-- Builds and adds list-box rows showing per-target total damage and DPS for the current encounter.
-- Computes elapsed encounter time and, for each target that has recorded damage (> 0), adds a row with the target name, total damage, DPS (damage / time or "0" if time <= 0), and a normalized bar width relative to the highest target damage.
-- Targets without a numeric damage value or with damage <= 0 are skipped.
-- @param combatWindow UI list container to receive the rows.
-- @param currentEncounterData Table containing encounter metrics; must include timing fields (CombatStartTime, CombatEndTime or oldGameTime, optional notActive) and groupTargetInfo mapping sources to their target damage entries.
local function HandleGroupTargetDamageBody(combatWindow, currentEncounterData)
    local time = GetCombatTime(currentEncounterData)

    local targetDamage = {}
    for sourceName, targetInfo in pairs(currentEncounterData.groupTargetInfo) do
        for targetName, targetValues in pairs(targetInfo) do
            if targetValues.Damage then
                local damageValue = tonumber(targetValues.Damage) or 0
                if damageValue > 0 then
                    if not targetDamage[targetName] then
                        targetDamage[targetName] = 0
                    end
                    targetDamage[targetName] = targetDamage[targetName] + damageValue
                end
            end
        end
    end

    local highestValue = -1
    for key, value in spairs(targetDamage, function(t, a, b) return t[a] > t[b] end) do
        if highestValue == -1 then
            highestValue = value
        end
        local DPS = time <= 0 and "0" or FormatBigNumber((value) / time)
        combatWindow:AddListBoxItem(0x410081D4, key, FormatBigNumber(value), DPS, value / highestValue, itemBarColour, itemHoverColour)
    end
end

-- Renders the group target damage section (header and body) into the provided combat window.
-- @param combatWindow The UI container (list box) to populate with header and per-target damage entries.
-- @param currentEncounterData Table containing encounter aggregates and group target information used to compute per-target damage and DPS.
function HandleGroupTargetDamageDisplay(combatWindow, currentEncounterData)
    HandleGroupTargetDamageHeader(combatWindow, currentEncounterData)
    HandleGroupTargetDamageBody(combatWindow, currentEncounterData)
end

-- Healing applied
local itemBarColourHeal = Turbine.UI.Color.DarkGreen
local itemHoverColourHeal = Turbine.UI.Color.SeaGreen

function HandleGroupHealingAppliedHeader(combatWindow, currentEncounterData)
    local time = GetCombatTime(currentEncounterData)
    local DPS = time <= 0 and "0" or  FormatBigNumber(currentEncounterData.groupTotalHealing / time)
    combatWindow:AddListBoxItem(0x41019E79, "Total Healing", string.format("%s | %s", DPS, FormatBigNumber(currentEncounterData.groupTotalHealing)), "", 1.01, itemBarColourHeal, itemHoverColourHeal, nil, nil)
end

local function HandleGroupHealingAppliedBody(combatWindow, currentEncounterData)
    local time = GetCombatTime(currentEncounterData)
    local highestValue = -1
    for _, value in spairs(currentEncounterData.groupData, function(t, a, b) return t[a].Healing > t[b].Healing end) do
        if highestValue == -1 then
            highestValue = value.Healing
        end
        local DPS = time <= 0 and "0" or FormatBigNumber((tonumber(value.Healing) or 0) / time)
        combatWindow:AddListBoxItem(_G.classIcons[Turbine.Gameplay.Class[value.Class]] or 0x41019E79, value.Name, FormatBigNumber(tonumber(value.Healing)), DPS, value.Healing / highestValue, _G.ClassColoursTurbine[Turbine.Gameplay.Class[value.Class]] or itemBarColourHeal, itemHoverColourHeal)
    end
end

-- Renders the "Group Healing Applied" section into the combat window.
-- @param combatWindow UI container that will receive the section.
-- @param currentEncounterData Table of encounter statistics used to populate the header and body.
function HandleGroupHealingAppliedDisplay(combatWindow, currentEncounterData)
    HandleGroupHealingAppliedHeader(combatWindow, currentEncounterData)
    HandleGroupHealingAppliedBody(combatWindow, currentEncounterData)
end

-- Adds a header list item to `combatWindow` displaying the encounter's total healing received and healing-per-second.
-- DPS is calculated as `groupTotalHealingReceived` divided by the encounter's active time; if the computed time is less than or equal to zero, DPS is shown as `"0"`.
-- @param combatWindow UI list container that provides AddListBoxItem(labelColor, labelText, valueText, ..., barScale, barColor, hoverColor, ...) to render the header row.
-- @param currentEncounterData Table containing encounter timing and totals. Required fields: `CombatEndTime` or `oldGameTime`, `CombatStartTime`, `notActive` (boolean), and `groupTotalHealingReceived`.
function HandleGroupHealingReceivedHeader(combatWindow, currentEncounterData)
    local time = GetCombatTime(currentEncounterData)
    local DPS = time <= 0 and "0" or FormatBigNumber(currentEncounterData.groupTotalHealingReceived / time)
    combatWindow:AddListBoxItem(0x41019E79, "Total Healing", string.format("%s | %s", DPS, FormatBigNumber(currentEncounterData.groupTotalHealingReceived)), "", 1.01, itemBarColourHeal, itemHoverColourHeal, nil, nil)
end

local function HandleGroupHealingReceivedBody(combatWindow, currentEncounterData)
    local time = GetCombatTime(currentEncounterData)
    local highestValue = -1
    for _, value in spairs(currentEncounterData.groupData, function(t, a, b) return t[a].Healing_Received > t[b].Healing_Received end) do
        if highestValue == -1 then
            highestValue = value.Healing_Received
        end
        local DPS = time <= 0 and "0" or FormatBigNumber((tonumber(value.Healing_Received) or 0) / time)
        combatWindow:AddListBoxItem(_G.classIcons[Turbine.Gameplay.Class[value.Class]] or 0x41019E79, value.Name, FormatBigNumber(tonumber(value.Healing_Received)), DPS, value.Healing_Received / highestValue, _G.ClassColoursTurbine[Turbine.Gameplay.Class[value.Class]] or itemBarColourHeal, itemHoverColourHeal)
    end
end

function HandleGroupHealingReceivedDisplay(combatWindow, currentEncounterData)
    HandleGroupHealingReceivedHeader(combatWindow, currentEncounterData)
    HandleGroupHealingReceivedBody(combatWindow, currentEncounterData)
end