import "PrimePlugins.Parse"
    
_G.group = true

SkillEventHandler = PlayerSkillEvents()
CombatHandlerObject = CombatDataHandler()
CombatWindowHandler = CombatWindowHandler()
DataWindow = UI.DataWindow()
DataWindowButton = UI.OptionsButton(DataWindow)
GraphShowWindow = GraphDataWindow()

ChatOutput("<rgb=#FF9900>"..plugin:GetName() .. " Version " .. plugin:GetVersion() .." loaded.</rgb>") 

plugin.Unload = function() 
    CombatWindowHandler:Unload()
    DataWindowButton:Unload()
    SaveData()
end