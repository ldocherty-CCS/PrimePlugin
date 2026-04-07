Turbine.Gameplay.Class.Beorning = 214
Turbine.Gameplay.Class.Brawler = 215
Turbine.Gameplay.Class.Mariner = 216
Turbine.Gameplay.Class.Sorceress = 217

Turbine.Gameplay.EffectCategory.Tactical = 256
Turbine.Gameplay.EffectCategory.EttenmoorsBuff = 32768

_G.EffectCategories = {}
for k, v in pairs(Turbine.Gameplay.EffectCategory) do
    _G.EffectCategories[v] = k
end

-- Font
Turbine.UI.Lotro.Font.TimesRoman20 = 0x4200000e
Turbine.UI.Lotro.Font.TimesRoman22 = 0x4200000f
Turbine.UI.Lotro.Font.TimesRoman24 = 0x42000010

-- Action
Turbine.UI.Lotro.Action.EnterKey = 162
Turbine.UI.Lotro.Action.ToggleHUD = 268435635