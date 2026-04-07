local itemBarColourTaken = Turbine.UI.Color(0.15,0.15,0.15)
local itemHoverColourTaken = Turbine.UI.Color(0.28,0.28,0.28)

function HandleTakenHeader(combatWindow, currentEncounterData)
    local TPS = FormatBigNumber(currentEncounterData.DamageTaken / ((currentEncounterData.CombatEndTime or currentEncounterData.oldGameTime) - currentEncounterData.CombatStartTime))
    combatWindow:AddListBoxItem(_G.classIcons[_G.player:GetClass()] or 0x410081D4, "Total Taken", string.format("%s | %s", TPS, FormatBigNumber(currentEncounterData.DamageTaken)), "", 1.01, itemBarColourTaken, itemHoverColourTaken, nil, nil)
end

local function HandleTakenBody(combatWindow, currentEncounterData)
    DataLoopFunction(currentEncounterData.DamageTakenSkills, 
    function(name, value, highestValue) 
        combatWindow:AddListBoxItem(_G.icons[name] or 0x410081D4, name, FormatBigNumber(value), string.format("(%s)", currentEncounterData.DamageTakenSkillTotalHits[name]), value / highestValue, itemBarColourTaken, itemHoverColourTaken)
    end)
end

function HandleTakenDisplay(combatWindow, currentEncounterData)
    HandleTakenHeader(combatWindow, currentEncounterData)
    HandleTakenBody(combatWindow, currentEncounterData)
end

function HandleTakenTargetHeader(combatWindow, currentEncounterData)
    local TPS = FormatBigNumber(currentEncounterData.DamageTaken / ((currentEncounterData.CombatEndTime or currentEncounterData.oldGameTime) - currentEncounterData.CombatStartTime))
    combatWindow:AddListBoxItem(_G.classIcons[_G.player:GetClass()] or 0x410081D4, "Total Taken", string.format("%s | %s", TPS, FormatBigNumber(currentEncounterData.DamageTaken)), "", 1.01, itemBarColourTaken, itemHoverColourTaken, nil, nil)    
end

local function HandleTakenTargetBody(combatWindow, currentEncounterData)
    DataLoopFunction(currentEncounterData.DamageTakenTargets, 
    function(name, value, highestValue) 
        combatWindow:AddListBoxItem(_G.icons[name] or 0x410081D4, name, FormatBigNumber(value), "", value / highestValue, itemBarColourTaken, itemHoverColourTaken)
    end)
end

function HandleTakenTargetDisplay(combatWindow, currentEncounterData)
    HandleTakenTargetHeader(combatWindow, currentEncounterData)
    HandleTakenTargetBody(combatWindow, currentEncounterData)
end
