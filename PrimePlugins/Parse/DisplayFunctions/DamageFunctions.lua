local itemBarColour = Turbine.UI.Color.DarkRed
local itemHoverColour = Turbine.UI.Color.IndianRed

function HandleDamageHeader(combatWindow, currentEncounterData)
    local DPS = FormatBigNumber(currentEncounterData.CurrentTotalDamage / ((currentEncounterData.CombatEndTime or currentEncounterData.oldGameTime) - currentEncounterData.CombatStartTime))
    combatWindow:AddListBoxItem(_G.classIcons[_G.player:GetClass()] or 0x410081D4, "Total Damage", string.format("%s | %s", DPS, FormatBigNumber(currentEncounterData.CurrentTotalDamage)), "", 1.01, itemBarColour, itemHoverColour, nil, nil)
end

local function HandleDamageBody(combatWindow, currentEncounterData)
    DataLoopFunction(currentEncounterData.SkillDamage, 
    function(name, value, highestValue) 
        combatWindow:AddListBoxItem(_G.icons[name] or 0x410081D4, name, FormatBigNumber(value), string.format("(%s)", currentEncounterData.SkillTotalHits[name]), value / highestValue, itemBarColour, itemHoverColour)
    end)
end

function HandleDamageDisplay(combatWindow, currentEncounterData)
    HandleDamageHeader(combatWindow, currentEncounterData)
    HandleDamageBody(combatWindow, currentEncounterData)
end

function HandleTargetHeader(combatWindow, currentEncounterData)
    local DPS = FormatBigNumber(currentEncounterData.CurrentTotalDamage / ((currentEncounterData.CombatEndTime or currentEncounterData.oldGameTime) - currentEncounterData.CombatStartTime))
    combatWindow:AddListBoxItem(_G.classIcons[_G.player:GetClass()] or 0x410081D4, "Total Damage", string.format("%s | %s", DPS, FormatBigNumber(currentEncounterData.CurrentTotalDamage)), "", 1.01, itemBarColour, itemHoverColour, nil, nil)
end

local function HandleTargetBody(combatWindow, currentEncounterData)
    DataLoopFunction(currentEncounterData.TargetDamage, 
    function(name, value, highestValue) 
        combatWindow:AddListBoxItem(_G.icons[name] or 0x410081D4, name, FormatBigNumber(value), "", value / highestValue, itemBarColour, itemHoverColour)
    end)
end

function HandleTargetDisplay(combatWindow, currentEncounterData)
    HandleTargetHeader(combatWindow, currentEncounterData)
    HandleTargetBody(combatWindow, currentEncounterData)
end