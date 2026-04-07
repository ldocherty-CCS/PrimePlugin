function CreateReloader(loadName, unloadName)
    local ReloaderClass = class(Turbine.UI.Control)
    function ReloaderClass:Constructor()
        Turbine.UI.Control.Constructor(self)
        self:SetWantsUpdates(true)
        self.reloaded = false
        self.Update = function()
            if self.reloaded then
                self:SetWantsUpdates(false)
            elseif not(self.reloaded) then
                Turbine.PluginManager.UnloadScriptState(unloadName)
                self.reloaded = true
                self:SetParent(nil)
            end
        end
    end
    return ReloaderClass
end

function CreateReloadFunction(reloaderPluginName)
    return function()
        Turbine.PluginManager.LoadPlugin(reloaderPluginName)
    end
end
