import "PrimePlugins.Cast"

--UpdateSettings()

Turbine.UI.Lotro.LotroUI.SetEnabled( Turbine.UI.Lotro.LotroUIElement.Vitals, false )

W = WindowManager()
M = OptionsButton()

--Options = nil --OptionOptions()

ChatOutput("<rgb=#FF9900>"..plugin:GetName() .. " Version " .. plugin:GetVersion() .." loaded.</rgb>") 

plugin.Unload = function()
    Turbine.UI.Lotro.LotroUI.SetEnabled( Turbine.UI.Lotro.LotroUIElement.Vitals, true )
    W.S:SaveScores()
    W:RemoveCallbacks()
    --SaveData()
end