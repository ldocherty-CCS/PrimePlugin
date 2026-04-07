
function Encounter:EffectAdded(effect)
    -- Combine name and icon to avoid name conflicts
    local name = string.format("%s@@%s", effect:GetName(), effect:GetIcon())

    -- Create tables on first encounter
    if not(self.EffectStartTimes[name]) then
        self.EffectStartTimes[name] = {}
        self.EffectCounts[name] = 0
        self.EffectApplicationTimes[name] = {}
    end

    -- Add stack
    self.EffectCounts[name] = self.EffectCounts[name] + 1

    if self.EffectCounts[name] == 1 then
        table.insert(self.EffectApplicationTimes[name], Turbine.Engine.GetGameTime() - self.CombatStartTime)
    end

    -- Create uptime table
    if not(self.EffectStartTimes[name][self.EffectCounts[name]]) then
        self.EffectStartTimes[name][self.EffectCounts[name]] = 0
    end

    -- Set the start time of an effect for a specific stack
    self.EffectStartTimes[name][self.EffectCounts[name]] = Turbine.Engine.GetGameTime()

    if effect:IsDebuff() then
        self.DebuffTable[name] = true
    end
end

function Encounter:EffectRemoved(effect)
    local name = string.format("%s@@%s", effect:GetName(), effect:GetIcon())

    -- Add uptime to total (Application time till removal time)
    local newName = string.format("%s@@%s", name, self.EffectCounts[name])

    -- Debuff tracking
    if self.DebuffTable[name] then
        if not(self.DebuffEffectData[newName])  then
            self.DebuffEffectData[newName] = 0
        end
        self.DebuffEffectData[newName] = self.DebuffEffectData[newName] + (Turbine.Engine.GetGameTime() - self.EffectStartTimes[name][self.EffectCounts[name]])
    else
        if not(self.EffectData[newName])  then
            self.EffectData[newName] = 0
        end
        self.EffectData[newName] = self.EffectData[newName] + (Turbine.Engine.GetGameTime() - self.EffectStartTimes[name][self.EffectCounts[name]])
    end

    -- Reduce stack after completing bookkeeping
    self.EffectCounts[name] = self.EffectCounts[name] - 1

    if self.EffectCounts[name] == 0 then
        if not self.EffectRemovalTimes[name] then
            self.EffectRemovalTimes[name] = {}
        end

        table.insert(self.EffectRemovalTimes[name], self.currentGameTime - self.CombatStartTime)
    end
end
