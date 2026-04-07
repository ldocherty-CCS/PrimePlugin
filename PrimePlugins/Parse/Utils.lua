-- Parse Utils - delegates to PrimeCore shared utilities
-- AddCallback, RemoveCallback: from PrimeCore.CallbackTools (global)
-- spairs: from PrimeCore.SortFunctions (global)
-- Round, FormatBigNumber, GetRandomColour, tablelength, PrintTable: from PrimeCore.WisFunc.FormatUtils (global)
-- SaveTable, LoadTable: from PrimeCore.IO (global)

_G.ThrowException = PrimePlugins.PrimeCore.ErrorHandling.ThrowException

ChatOutput = CreateChatOutput("Prime Parse")

-- Parse uses lowercase k/m/b/t format
FormatBigNumber = FormatBigNumberLower

function FormatTimeString(time)
    local minutes = math.floor(time / 60)
    local seconds = string.format("%02.f", math.floor(time % 60))
    local milliseconds = string.format("%02.f", math.floor(time * 100 % 100))
    return(minutes .. ":" .. seconds .. "." .. milliseconds)
end

function FormatTimeStringNoMilli(time)
    if time <= 0 then
        return "0:00"
    end
    local minutes = math.floor(time / 60)
    local seconds = string.format("%02.f", math.floor(time % 60))
    return(minutes .. ":" .. seconds)
end

function numberRound(num, numDecimalPlaces)
    if numDecimalPlaces and numDecimalPlaces > 0 then
        local mult = 10^numDecimalPlaces
        return math.floor(num * mult + 0.5) / mult
    end
    return math.floor(num + 0.5)
end
