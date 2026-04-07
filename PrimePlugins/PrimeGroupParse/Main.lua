import "Turbine.Gameplay"
import "Turbine.UI"
import "PrimePlugins.PrimeCore"

PluginReloader = class(Turbine.UI.Control)
function PluginReloader:Constructor()
    Turbine.UI.Control.Constructor(self)
    self:SetWantsUpdates(true)
    self.time = Turbine.Engine.GetGameTime() + 2
    self.Update = function()
        if Turbine.Engine.GetGameTime() > self.time then
            Turbine.PluginManager.UnloadScriptState("~PrimeGroupParseReloader")
            Turbine.PluginManager.LoadPlugin("~PrimeGroupParseReloader") 
            self.time = Turbine.Engine.GetGameTime() + 2
        end
    end
end

Turbine.PluginManager.LoadPlugin("~PrimeGroupParseMetaData") 

_G.Reloader = PluginReloader()