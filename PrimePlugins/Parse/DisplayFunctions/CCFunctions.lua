local itemBarColourBuff = Turbine.UI.Color.Teal
local itemHoverColourBuff = Turbine.UI.Color(0.26,0.67,0.67)

local function HandleCCBreakerHeader(combatWindow, currentEncounterData)
    
end

local function HandleCCBreakerBody(combatWindow, currentEncounterData)
    DataLoopFunction(currentEncounterData.CCCauseTable, 
    function(name, value, highestValue) 
        combatWindow:AddListBoxItem(_G.icons[name] or 0x41116214, name, FormatBigNumber(value), "", value / highestValue, itemBarColourBuff, itemHoverColourBuff)
    end)
end

function HandleCCBreakerDisplay(combatWindow, currentEncounterData)
    HandleCCBreakerHeader(combatWindow, currentEncounterData)
    HandleCCBreakerBody(combatWindow, currentEncounterData)
end

local function HandleCCBreakHeader(combatWindow, currentEncounterData)

end

local function HandleCCBreakBody(combatWindow, currentEncounterData)
    DataLoopFunction(currentEncounterData.CCTargetTable, 
    function(name, value, highestValue) 
        combatWindow:AddListBoxItem(_G.icons[name] or 0x41116214, name, FormatBigNumber(value), "", value / highestValue, itemBarColourBuff, itemHoverColourBuff)
    end)
end

function HandleCCBreakDisplay(combatWindow, currentEncounterData)
    HandleCCBreakHeader(combatWindow, currentEncounterData)
    HandleCCBreakBody(combatWindow, currentEncounterData)
end