LoggerType = enum()
LoggerType.PrimePlugin = 0
LoggerType.Conditions = 1
LoggerType.PrimeUI = 2
LoggerType.Parse = 3
LoggerType.Bags = 4
LoggerType.GroupParse = 5
LoggerType.Core = 6
LoggerType.Instances = 7
LoggerType.Target = 8
LoggerType.Character = 9
LoggerType.GroupVitals = 10

-- Retrieves (or creates) a named logger and configures its level, debug color, and output format.
-- @param name The logger's name.
-- @param loggerType A LoggerType enum value used to look up this logger's level in _G.PluginLogLevels.
-- @return The configured Turbine logger; its level is taken from _G.PluginLogLevels[LoggerType.ToString(loggerType)] or falls back to Turbine.LogLevel.Error.
function CreateOrGetLogger(name, loggerType)
    local logger = Turbine.LogManager.GetLogger(name)

    logger:SetLevel(_G.PluginLogLevels[LoggerType.ToString(loggerType)] or Turbine.LogLevel.Error)

    logger.logLevelColor[Turbine.LogLevel.Debug] = "c86df9";

    logger:SetFormat("<rgb=#FFFFFF>[%date]</rgb> <rgb=#%color>[%level]</rgb> <rgb=#FFFFFF>[%logger]</rgb>: <rgb=#%color>%message</rgb>")

    return logger
end

function ApplyLogLevel(loglevel)
    for name, logger in pairs(Turbine.LogManager.GetInstance().loggers) do
       logger:SetLevel(loglevel) 
    end
end

local function PrintTable(T)
    if T == nil or type(T) ~= "table" then return end

    for key, value in pairs(T) do
        if type(key) == "table" then 
            PrintTable(key) 
        else
            ChatOutput("Key: " .. tostring(key))
        end

        if type(value) == "table" then 
            PrintTable(value) 
        else
            ChatOutput("Value: " .. tostring(value))
        end
    end
end

-- Sets the module's base log level when given a valid Turbine log level; otherwise prints the provided value.
-- @param loglevel The desired base log level (expected to be a numeric Turbine.LogLevel between Turbine.LogLevel.Debug and Turbine.LogLevel.Error). If not a valid number in that range, the value is displayed via PrintTable.
function ConfigureBaseLogLevel(loglevel)
    if type(loglevel) == "number" and loglevel >= Turbine.LogLevel.Debug and loglevel <= Turbine.LogLevel.Error then
        baseLogLevel = loglevel
    else
        PrintTable(loglevel)
    end
end

assert(_G.LoadTable ~= nil)

local logLevels = {}
for k, v in pairs(LoggerType) do
    if type(v) == "number" then
        logLevels[k] = Turbine.LogLevel.Error
    end
end

local playerLogLevels = LoadTable(Turbine.DataScope.Account, "PrimeLogLevels")

if playerLogLevels == nil then
    playerLogLevels = logLevels
else
    for k, v in pairs(logLevels) do
        if not playerLogLevels[k] then
            playerLogLevels[k] = v
        end
    end
end
_G.PluginLogLevels = playerLogLevels

_G.PluginName = plugin:GetName()

local IOLogger = PrimePlugins.PrimeCore.ErrorHandling.CreateOrGetLogger("IOHandler", PrimePlugins.PrimeCore.ErrorHandling.LoggerType.Core)
-- Retrieve the shared IO logger used for plugin I/O and error handling.
-- @return The IO logger instance.
function GetIOLoggerInstance()
    return IOLogger
end