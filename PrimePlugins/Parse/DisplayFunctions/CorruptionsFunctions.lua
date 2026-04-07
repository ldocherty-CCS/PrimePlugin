local itemBarColour = Turbine.UI.Color.DarkRed
local itemHoverColour = Turbine.UI.Color.IndianRed

function HandleCorruptionsHeader(combatWindow, currentEncounterData)
    combatWindow:AddListBoxItem(_G.classIcons[_G.player:GetClass()] or 0x410081D4, "Total Corruptions", FormatBigNumber(currentEncounterData.CorruptionTotal), "", 1.01, itemBarColour, itemHoverColour)
end

local function HandleCorruptionsBody(combatWindow, currentEncounterData)
    local highestValue = -1
    for targetName, targetTable in spairs(currentEncounterData.TargetCorruptionBreakdown, function(t, a, b) return currentEncounterData.CorruptionsTargetTotal[a] > currentEncounterData.CorruptionsTargetTotal[b] end) do
        
        local value = currentEncounterData.CorruptionsTargetTotal[targetName]
        if highestValue == -1 then
            highestValue = value
        end

        combatWindow:AddListBoxItem(_G.icons[targetName] or 0x410081D4, targetName, value, "", value / highestValue, itemBarColour, itemHoverColour)
    end
end

function HandleCorruptionsDisplay(combatWindow, currentEncounterData)
    HandleCorruptionsHeader(combatWindow, currentEncounterData)
    HandleCorruptionsBody(combatWindow, currentEncounterData)
end