import "Turbine.UI"

Reloader = class(Turbine.UI.Control)
function Reloader:Constructor()
    Turbine.UI.Control.Constructor(self)
    self:SetWantsUpdates(true)
    self.reloaded = false
    self.Update = function()
        if self.reloaded then
            Turbine.PluginManager.LoadPlugin("~PrimeGroupParseMetaData") 
            self:SetWantsUpdates(false)    
        elseif not(self.reloaded) then 
            Turbine.PluginManager.UnloadScriptState("Prime Group Parse MetaData")
            self.reloaded = true
        end
    end
end

reload = Reloader()