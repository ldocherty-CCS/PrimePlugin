-- Load init.lua
_G.Plugin_Version = plugin:GetVersion()
import "PrimePlugins.RaidTools"

-- Don't touch this if you do not know why this is here
if not(Turbine.Language.EnglishGB == Turbine.Engine.GetLanguage() or Turbine.Language.English == Turbine.Engine.GetLanguage()) then 
    ChatOutput("Set your client to english, the plugin will not work correctly in any other language!")
end

-- Create reloader
Reload = Reloader()

-- Load windows
import "PrimePlugins.RaidTools.Startup"
import "PrimePlugins.RaidTools.WindowManager"

-- Set the unload events
plugin.Unload = function() 
    UnloadTools()

    if not(Settings.NoUnload) then PluginsManager:UnloadAllPlugins() end

    -- Save data
    SaveData()
    LootHandler:SaveLootData()
    StatEventHandling:Unload()
    Profiles:SaveSettings()
end

-- We have succesfully (re)loaded the plugin
ChatOutput(string.format("<rgb=#FF9900>%s Version %s %sloaded.</rgb>", plugin:GetName(), plugin:GetVersion(), Settings.ReloadData and "re" or ""))
--BeginningOfPrimeTime = 1578535200 -- 9/1/2020 Thursday 3 am