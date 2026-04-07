assert(_G.LoadTable ~= nil)

_G.ClassColoursTableForm = LoadTable(Turbine.DataScope.Account, "PrimeClassColours") or 
{
    [Turbine.Gameplay.Class.Beorning] = {[1] = 1, [2] = 255/255, [3] = 102/255, [4] = 0}, --Turbine.UI.Color(255/255, 102/255, 0/255), --Yellow
    [Turbine.Gameplay.Class.Brawler] = {[1] = 1, [2] = 0, [3] = 255/255, [4] = 152/255}, --Turbine.UI.Color(0, 255/255, 152/255), 
    [Turbine.Gameplay.Class.Burglar] = {[1] = 1, [2] = 255/255, [3] = 244/255, [4] = 104/255}, --Turbine.UI.Color(255/255, 244/255, 104/255), --Yellow
    [Turbine.Gameplay.Class.Captain] = {[1] = 1, [2] = 244/255, [3] = 140/255, [4] = 186/255}, --Turbine.UI.Color(244/255, 140/255, 186/255), --Pink
    [Turbine.Gameplay.Class.Champion] = {[1] = 1, [2] = 198/255, [3] = 155/255, [4] = 109/255}, --Turbine.UI.Color(198/255, 155/255, 109/255), --Brownrgb(204, 153, 102)
    [Turbine.Gameplay.Class.Guardian] = {[1] = 1, [2] = 100/255, [3] = 0, [4] = 0}, --Red
    [Turbine.Gameplay.Class.Hunter] = {[1] = 1, [2] = 170/255, [3] = 211/255, [4] = 114/255}, --Turbine.UI.Color(170/255, 211/255, 114/255), --{Turbine.UI.Color(51/255, 102/255, 0)
    [Turbine.Gameplay.Class.LoreMaster] = {[1] = 1, [2] = 135/255, [3] = 136/255, [4] = 238/255}, --Turbine.UI.Color(135/255, 136/255, 238/255), --Purple
    [(Turbine.Gameplay.Class.Mariner or Turbine.Gameplay.Class.Corsair or Turbine.Gameplay.Class.Chicken)] = {[1] = 1, [2] = 0, [3] = 63/255, [4] = 63/255}, --Brownrgb(204, 153, 102)
    [Turbine.Gameplay.Class.Minstrel] = {[1] = 1, [2] = 0, [3] = 60/255, [4] = 200/255}, --Turbine.UI.Color(0, 60/255, 200/255), --Light green
    [Turbine.Gameplay.Class.RuneKeeper] = {[1] = 1, [2] = 63/255, [3] = 199/255, [4] = 235/255}, --Turbine.UI.Color(63/255, 199/255, 235/255), --Red--Turbine.UI.Color(0, 191/255, 1), --{Turbine.UI.Color(0, 115/255, 153/255),
    [Turbine.Gameplay.Class.Warden] = {[1] = 1, [2] = 163/255, [3] = 48/255, [4] = 201/255}, --Turbine.UI.Color(163/255, 48/255, 201/255), --DH?

    [Turbine.Gameplay.Class.BlackArrow] = {[1] = 1, [2] = 102/255, [3] = 0, [4] = 0}, -- Turbine.UI.Color(102/255, 0, 0),
    [Turbine.Gameplay.Class.Defiler] = {[1] = 1, [2] = 102/255, [3] = 0, [4] = 0}, --Turbine.UI.Color(102/255, 0, 0),
    [Turbine.Gameplay.Class.Reaver] = {[1] = 1, [2] = 102/255, [3] = 0, [4] = 0},
    [Turbine.Gameplay.Class.Stalker] = {[1] = 1, [2] = 102/255, [3] = 0, [4] = 0},
    [Turbine.Gameplay.Class.WarLeader] = {[1] = 1, [2] = 102/255, [3] = 0, [4] = 0},
    [Turbine.Gameplay.Class.Weaver] = {[1] = 1, [2] = 102/255, [3] = 0, [4] = 0}, --Turbine.UI.Color(102/255, 0, 0),

    [Turbine.Gameplay.Class.Ranger] = {[1] = 1, [2] = 102/255, [3] = 0, [4] = 0},
    [Turbine.Gameplay.Class.Troll] = {[1] = 1, [2] = 102/255, [3] = 0, [4] = 0},

    [Turbine.Gameplay.Class.Chicken] = {[1] = 1, [2] = 102/255, [3] = 0, [4] = 0}, --Turbine.UI.Color(102/255, 0, 0),
}

_G.ClassColoursTurbine = {}

for k, v in pairs(_G.ClassColoursTableForm) do
    _G.ClassColoursTurbine[k] = Turbine.UI.Color(v[1], v[2], v[3], v[4])
end