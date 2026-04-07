local itemBarColour = Turbine.UI.Color.DarkRed
local itemHoverColour = Turbine.UI.Color.IndianRed

local function HandleKillingBlowHeader(combatWindow, currentEncounterData)

end

local function HandleKillingBlowBody(combatWindow, currentEncounterData)
    local highestValue = -1

    for targetName, targetTable in spairs(currentEncounterData.KillingBlows, function(t, a, b) return currentEncounterData.TotalKillingBlows[a] > currentEncounterData.TotalKillingBlows[b] end) do
        
        local value = currentEncounterData.TotalKillingBlows[targetName]
        if highestValue == -1 then
            highestValue = value
        end

        combatWindow:AddListBoxItem(_G.icons[targetName] or 0x41116214, targetName, value, "", value / highestValue, itemBarColour, itemHoverColour)
    end
end

function HandleKillingBlowDisplay(combatWindow, currentEncounterData)
    HandleKillingBlowHeader(combatWindow, currentEncounterData)
    HandleKillingBlowBody(combatWindow, currentEncounterData)
end

local function HandleKillsHeader(combatWindow, currentEncounterData)

end

local function HandleKillsBody(combatWindow, currentEncounterData)
    local highestValue = -1
    for targetName, value in spairs(currentEncounterData.Kills, function(t, a, b) return t[a] > t[b] end) do
        if highestValue == -1 then
            highestValue = value
        end

        combatWindow:AddListBoxItem(_G.icons[targetName] or 0x41116214, targetName, value, "", value / highestValue, itemBarColour, itemHoverColour)
    end
end

function HandleKillsDisplay(combatWindow, currentEncounterData)
    HandleKillsHeader(combatWindow, currentEncounterData)
    HandleKillsBody(combatWindow, currentEncounterData)
end

