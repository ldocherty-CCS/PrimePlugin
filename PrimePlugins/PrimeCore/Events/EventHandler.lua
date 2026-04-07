local logger = PrimePlugins.PrimeCore.ErrorHandling.CreateOrGetLogger("EventHandler", PrimePlugins.PrimeCore.ErrorHandling.LoggerType.Core)

EventType, x, y = enum()
EventType.Undefined = 0
EventType.Character_Death = 1
EventType.Character_Misadventure = 2
EventType.Character_Retreat = 3
EventType.Character_Pet_Summon = 4
EventType.Character_Pet_Desummon = 5
EventType.Character_In_Combat = 6
EventType.Character_Out_Of_Combat = 7

EventType.Instance_Entered = 50
EventType.Instance_Left = 51

EventType.Party_Death = 100

local function _checkEventEnum(eventType)
    if type(eventType) == "number" then
        return true
    end
end

EventHandler, EventHandlerMetatable, EventHandlerInfo, EventHandlerInstanceMetatable = class()

function EventHandler:Constructor()
    self.Events = {}

    local undefinedEvent = Turbine.Event()

    undefinedEvent:Add(function()
        logger:Error(Turbine.Engine.GetCallStack())
        logger:Error("You are calling an undefined event!")
    end)

    self.Events[EventType.Undefined] = undefinedEvent
end

function EventHandler:GetEvent(eventType)
    if not _checkEventEnum(eventType) then
        return self.Events[EventType.Undefined]
    end

    if self.Events[eventType] == nil then
        self.Events[eventType] = Turbine.Event()
    end

    return self.Events[eventType]
end

function EventHandler:DeleteEvent()
    if not _checkEventEnum(eventType) then
        return
    end

    self.Events[eventType] = nil
end

_G.EventHandler = EventHandler()

local ignoreSet = {}
ignoreSet["ParseString"] = 0
ignoreSet["ToString"] = 0
ignoreSet["GetType"] = 0
ignoreSet["GetUniqueID"] = 0
ignoreSet["IsA"] = 0

_G.enum_values = function(enumClass)
    local result = {}
    for k, v in pairs(enumClass) do
        if not ignoreSet[k] then
            result[k] = v
        end

    end

    return result
end

_G.enum_from_string = function (enumClass, name)
    local k, v

    for k, v in pairs(enumClass) do
        if k == name then
            return v
        end
    end

    error("Unknown enumeration name.")
end