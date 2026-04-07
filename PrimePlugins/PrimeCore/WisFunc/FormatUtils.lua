function Round(num, numDecimalPlaces)
    if num then
        local mult = 10^(numDecimalPlaces or 0)
        local number = math.floor(num * mult + 0.5) / mult
        if (number % 1) == 0 and numDecimalPlaces ~= 0 then
            return tostring(number .. ".0")
        else
            return number
        end
    end
end

function FormatBigNumber(number)
    if number == nil then return 0 end
    if number < 1000 then
        return string.format("%d", number)
    elseif number < 1000000 then
        return string.format("%.1fK", number / 1000)
    elseif number < 1000000000 then
        return string.format("%.1fM", number / 1000000)
    elseif number < 1000000000000 then
        return string.format("%.1fB", number / 1000000000)
    else
        return string.format("%.1fT", number / 1000000000000)
    end
end

function FormatBigNumberLower(number)
    if number == nil then return 0 end
    if number < 1000 then
        return string.format("%d", number)
    elseif number < 1000000 then
        return string.format("%.1fk", number / 1000)
    elseif number < 1000000000 then
        return string.format("%.1fm", number / 1000000)
    elseif number < 1000000000000 then
        return string.format("%.1fb", number / 1000000000)
    else
        return string.format("%.1ft", number / 1000000000000)
    end
end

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

function tablelength(T)
    local count = 0
    if T ~= nil and type(T) == "table" then
        for _ in pairs(T) do count = count + 1 end
    end
    return count
end

function Tablelength(T)
    return tablelength(T)
end

function GetRandomColour()
    return(Turbine.UI.Color(math.random(), math.random(), math.random()))
end

function PrintTable(T)
    if T == nil or type(T) ~= "table" then return end
    for key, value in pairs(T) do
        if type(key) == "table" then
            PrintTable(key)
        else
            Turbine.Shell.WriteLine("Key: " .. tostring(key))
        end
        if type(value) == "table" then
            PrintTable(value)
        else
            Turbine.Shell.WriteLine("Value: " .. tostring(value))
        end
    end
end
