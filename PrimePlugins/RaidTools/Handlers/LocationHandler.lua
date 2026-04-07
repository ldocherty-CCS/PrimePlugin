local logger = PrimePlugins.PrimeCore.ErrorHandling.CreateOrGetLogger("LocationHandler", PrimePlugins.PrimeCore.ErrorHandling.LoggerType.Character)

LocationHandler = class(Turbine.UI.Control)
-- Initializes the LocationHandler instance.
-- 
-- Sets up the `LocationUpdate` dispatcher, loads persisted locations from account storage (initializing an empty table if none exist), and registers a chat callback that detects "Entered the <location> - Regional channel." and "Left the <location> - Regional channel." messages.
-- When an enter message is detected, `Settings.Location` is set to the location, a new entry is created in the handler's locations table if this is the first discovery, and `LocationUpdate` is invoked with `{Location=<location>, Entered=true, Left=false}`. When a leave message is detected, `Settings.Location` is cleared and `LocationUpdate` is invoked with `{Location="", Entered=false, Left=true}`.
-- The constructor logs discovery and load information.
function LocationHandler:Constructor()
    Turbine.UI.Control.Constructor(self)

    assert(Settings ~= nil, "Settings are not loaded")

    self.LocationUpdate = function(sender, event, args)
        if type(event)=="function" then
            event(args)
        else
            if type(event)=="table" then
                for i = 1, #event do
                    if type(event[i])=="function" then
                        event[i](args)
                    end
                end
            end
        end
    end

    self.locations = LoadTable(Turbine.DataScope.Account, "PrimeLocations")

    if self.locations == nil then
        self.locations = {}
    end

    self.chatCallback = AddCallback(ChatEventHandler, "Standard", function(line)
        local location = string.match(line, "Entered the (.*) %- Regional channel.")
        if location then
            logger:Debug(string.format("Entered location %s", location))
            Settings.Location = location
            if not(self.locations [location]) then 
                logger:Information(string.format("Discovered new location %s", location))
                self.locations[location] = {} 
            end
            self.LocationUpdate(self, self.Location, {["Location"] = location, ["Entered"] = true, ["Left"] = false})
        end

        local leftLocation = string.match(line, "Left the (.*) %- Regional channel.")
        if leftLocation then
            logger:Debug(string.format("Left location %s", leftLocation))
            Settings.Location = ""
            self.LocationUpdate(self, self.Location, {["Location"] = "", ["Entered"] = false, ["Left"] = true})
        end
    end)

    logger:Information(string.format("Location handler loaded with %s locations discovered", tablelength(self.locations)))
end

-- Retrieves the table of discovered locations tracked by this handler.
-- @return A table mapping location names (strings) to their stored data tables; an empty table if no locations have been discovered.
function LocationHandler:GetLocations()
    return self.locations
end

function LocationHandler:GetCurrentLocation()
    return Settings.Location
end

function LocationHandler:Unload()
    SaveTable(Turbine.DataScope.Account, "PrimeLocations", self.locations)
end