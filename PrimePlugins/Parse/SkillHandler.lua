PlayerSkillEvents = class()
function PlayerSkillEvents:Constructor()
    self.player = Turbine.Gameplay.LocalPlayer.GetInstance()
    self.trainedSkills = self.player:GetTrainedSkills()

    self.PlayerSkills = {}
    self.skillCallbacks = {}

    self.petFilter = PrimePlugins.PrimeCore.FilterLists.GetPetList()
    self.mountFilter = PrimePlugins.PrimeCore.FilterLists.GetMountList()
    self.baublesFilter = PrimePlugins.PrimeCore.FilterLists.GetBaubles()
    self.traverFilter = PrimePlugins.PrimeCore.FilterLists.GetTravelSkills()


    for i = 1, self.trainedSkills:GetCount(), 1 do
        local item = self.trainedSkills:GetItem(i)
        local name = string.format("%s@@%s", item:GetSkillInfo():GetName(), item:GetSkillInfo():GetIconImageID())

        local bareName = item:GetSkillInfo():GetName()
        if not self.petFilter[bareName] and not self.mountFilter[bareName] and not self.baublesFilter[bareName] and not self.traverFilter[bareName] then

            self.PlayerSkills[name] = item
            self.skillCallbacks[name] =  AddCallback(self.PlayerSkills[name], "ResetTimeChanged", function(sender, args) 
                if CombatHandlerObject then
                    local time = self.PlayerSkills[name]:GetResetTime() - Turbine.Engine.GetGameTime()
                    if time + 0.1 > self.PlayerSkills[name]:GetCooldown() then
                        CombatHandlerObject:HandleSkillUse(name)
                    end
                end
            end)
            
        end
    end

    self.attrCallbacks = {}
    self.ClassAttr = self.player:GetClassAttributes()
    self.playerClass = self.player:GetClass()

    if self.playerClass == Turbine.Gameplay.Class.Beorning then
        if not(self.attrCallbacks["WrathChanged"] ) then self.attrCallbacks["WrathChanged"] = {} end
        table.insert(self.attrCallbacks["WrathChanged"], AddCallback(self.ClassAttr, "WrathChanged", function(sender, args) 
            CombatHandlerObject:HandleClassResource(self.ClassAttr:GetWrath()) 
        end))
    elseif self.playerClass == Turbine.Gameplay.Class.Champion then
        if not(self.attrCallbacks["FervorChanged"] ) then self.attrCallbacks["FervorChanged"] = {} end
        table.insert(self.attrCallbacks["FervorChanged"], AddCallback(self.ClassAttr, "FervorChanged", function(sender, args) 
            CombatHandlerObject:HandleClassResource(self.ClassAttr:GetFervor()) 
        end))
    elseif self.playerClass == Turbine.Gameplay.Class.Hunter then
        if not(self.attrCallbacks["FocusChanged"] ) then self.attrCallbacks["FocusChanged"] = {} end
        table.insert(self.attrCallbacks["FocusChanged"], AddCallback(self.ClassAttr, "FocusChanged", function(sender, args) 
            CombatHandlerObject:HandleClassResource(self.ClassAttr:GetFocus()) 
        end))
    elseif self.playerClass == (Turbine.Gameplay.Class.Mariner or Turbine.Gameplay.Class.Corsair or Turbine.Gameplay.Class.Chicken) then
        if not(self.attrCallbacks["BalanceChanged"] ) then self.attrCallbacks["BalanceChanged"] = {} end
        table.insert(self.attrCallbacks["BalanceChanged"], AddCallback(self.ClassAttr, "BalanceChanged", function(sender, args) 
            CombatHandlerObject:HandleClassResource(self.ClassAttr:GetBalance()) 
        end))
    elseif self.playerClass == Turbine.Gameplay.Class.RuneKeeper then
        if not(self.attrCallbacks["AttunementChanged"] ) then self.attrCallbacks["AttunementChanged"] = {} end
        table.insert(self.attrCallbacks["AttunementChanged"], AddCallback(self.ClassAttr, "AttunementChanged", function(sender, args) 
            CombatHandlerObject:HandleClassResource(self.ClassAttr:GetAttunement()) 
        end))
    end
end

function PlayerSkillEvents:GetResource()
    if self.ClassAttr then
        if self.player:GetClass() == Turbine.Gameplay.Class.Hunter then
            return self.ClassAttr:GetFocus()
        end
    end
    return 0
end

function PlayerSkillEvents:RemoveCallbacks()
    for name, callback in pairs(self.skillCallbacks) do
        RemoveCallback(self.playerSkills[name], "ResetTimeChanged", callback)
        self.skillCallbacks[name] = nil
    end

    for name, callbackTable in pairs(self.attrCallbacks) do
        for key, callback in pairs(callbackTable) do
            RemoveCallback(self.ClassAttr, name, callback)
            self.attrCallbacks[name][key] = nil
        end
        self.attrCallbacks[name] = nil 
    end
end