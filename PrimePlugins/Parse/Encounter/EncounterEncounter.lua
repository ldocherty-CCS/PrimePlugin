function Encounter:IsEncounter()
    return  self.isEncounter
end

function Encounter:IsActiveEncounter()
    return self:IsEncounter() and not self.encounterDone
end

function Encounter:SetEncounter(name, instance, tier)
    self.isEncounter = true
    self.encounterName = name
    self.instanceName = instance
    self.encounterTier = tier
end

function Encounter:OutputEncounterSessionData(won)
    self.encounterDone = true
    if _G.group and self.encounterName and self.encounterTier then
            Turbine.PluginData.Save(Turbine.DataScope.Account, "PrimeGroupParseBossEncounter", {
                ["Tier"] = self.encounterTier or "-1",
                ["Boss"] = self.encounterName or "None",
                ["Instance"] = self.instanceName or "None",
                ["Duration"] = tostring(Turbine.Engine.GetGameTime() - self.CombatStartTime),
                ["Result"] = won and "2" or "1",
                ["Level"] = tostring(self.player:GetLevel())
            })
    end
end