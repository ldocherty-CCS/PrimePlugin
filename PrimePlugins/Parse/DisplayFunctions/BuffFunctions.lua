local itemBarColour = Turbine.UI.Color.DarkRed
local itemHoverColour = Turbine.UI.Color.IndianRed

local itemBarColourBuff = Turbine.UI.Color.Teal
local itemHoverColourBuff = Turbine.UI.Color(0.26,0.67,0.67)

local function HandleBuffsUptimeHeader(combatWindow, currentEncounterData)
    
end

local function HandleBuffsUptimeBody(combatWindow, currentEncounterData)
    local combatTime = (currentEncounterData.CombatEndTime or currentEncounterData.oldGameTime) - currentEncounterData.CombatStartTime
    DataLoopFunction(currentEncounterData.EffectData, 
    function(combinedName, uptime, highestValue) 
        local name, icon, stack = string.match(combinedName, "(.*)@@(.*)@@(.*)")
        stack = tonumber(stack)
        if uptime > 0 then
            combatWindow:AddListBoxItem(tonumber(icon), name, string.format("%.1f%%", uptime/combatTime*100), stack > 1 and string.format("(%d)", stack) or "", uptime / highestValue, itemBarColourBuff, itemHoverColourBuff, combinedName)
        end
    end)
end

function HandleBuffsUptimeDisplay(combatWindow, currentEncounterData)
    HandleBuffsUptimeHeader(combatWindow, currentEncounterData)
    HandleBuffsUptimeBody(combatWindow, currentEncounterData)
end


local function HandleDebuffsUptimeHeader(combatWindow, currentEncounterData)
    
    
end

local function HandleDebuffsUptimeBody(combatWindow, currentEncounterData)
    local combatTime = (currentEncounterData.CombatEndTime or currentEncounterData.oldGameTime) - currentEncounterData.CombatStartTime
    DataLoopFunction(currentEncounterData.DebuffEffectData, 
    function(combinedName, uptime, highestValue) 
        local name, icon, stack = string.match(combinedName, "(.*)@@(.*)@@(.*)")
        stack = tonumber(stack)
        if uptime > 0 then
            combatWindow:AddListBoxItem(tonumber(icon), name, string.format("%.1f%%", uptime/combatTime*100), stack > 1 and string.format("(%d)", stack) or "", uptime / highestValue, itemBarColour, itemHoverColour, combinedName)
        end
    end)
end

function HandleDebuffsUptimeDisplay(combatWindow, currentEncounterData)
    HandleDebuffsUptimeHeader(combatWindow, currentEncounterData)
    HandleDebuffsUptimeBody(combatWindow, currentEncounterData)
end

local function HandleBuffsReceivedHeader(combatWindow, currentEncounterData)
    
end

local function HandleBuffsReceivedBody(combatWindow, currentEncounterData)
    DataLoopFunction(currentEncounterData.Buffs, 
    function(name, value, highestValue) 
        combatWindow:AddListBoxItem(_G.icons[name] or 0x4115B5B3, name, FormatBigNumber(value), "", value / highestValue, itemBarColourBuff, itemHoverColourBuff)
    end)
end

function HandleBuffsReceivedDisplay(combatWindow, currentEncounterData)
    HandleBuffsReceivedHeader(combatWindow, currentEncounterData)
    HandleBuffsReceivedBody(combatWindow, currentEncounterData)
end

local function HandleBuffsAppliedHeader(combatWindow, currentEncounterData)

end

local function HandleBuffsAppliedBody(combatWindow, currentEncounterData)
    DataLoopFunction(currentEncounterData.BuffsApplied, 
    function(name, value, highestValue) 
        combatWindow:AddListBoxItem(_G.icons[name] or 0x4115B5B3, name, FormatBigNumber(value), "", value / highestValue, itemBarColourBuff, itemHoverColourBuff)
    end)
end

function HandleBuffsAppliedDisplay(combatWindow, currentEncounterData)
    HandleBuffsAppliedHeader(combatWindow, currentEncounterData)
    HandleBuffsAppliedBody(combatWindow, currentEncounterData)
end