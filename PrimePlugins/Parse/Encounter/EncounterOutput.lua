function Encounter:Output()
    local outputTable = {}
    table.insert(outputTable, "<parsedata>")
    --if true then return end
    -- [[
    local mapfunction = function(t)
        local result = {}
        for key, value in spairs(t, function(t, a, b) return a < b end) do
            result[key] = value[2] or 0
        end
        return result
    end

    local mappedFunction = function(t, label)
        table.insert(outputTable, string.format("<data label = '%s'>", label))
        for key, value in pairs(t) do
            table.insert(outputTable, string.format("<value label = '%s'>%s</value>", key, tonumber(value[2]) or 0))
        end
        table.insert(outputTable, "</data>")
    end

    table.insert(outputTable, "<mapped>")
    mappedFunction(self.MoraleMapped, "Morale")
    if tablelength(self.WrathMapped) > 0 then
        mappedFunction(self.WrathMapped, "Wrath")
    else
        mappedFunction(self.PowerMapped, "Power")
    end    
    table.insert(outputTable, "</mapped>")
    --]]

    table.insert(outputTable, "<databaseVersion>1</databaseVersion>")
    table.insert(outputTable, string.format("<time>%s</time>", self.CombatEndTime - self.CombatStartTime))
    
    table.insert(outputTable, "<metadata>")
    if self.encounterName then table.insert(outputTable, string.format("<encounterName>%s</encounterName>", self.encounterName:gsub("&", "&amp;") )) end
    if self.encounterTier then table.insert(outputTable, string.format("<encounterTier>%s</encounterTier>", self.encounterTier )) end
    table.insert(outputTable, string.format("<class>%s</class>", self.player:GetClass()))
    table.insert(outputTable, string.format("<name>%s</name>", self.player:GetName()))
    table.insert(outputTable, string.format("<level>%s</level>", self.player:GetLevel()))
    table.insert(outputTable, string.format("<race>%s</race>", self.player:GetRace()))
    for key, value in pairs(self.date) do
        table.insert(outputTable, string.format("<%s>%s</%s>", tostring(key), tostring(value), tostring(key)))
    end
    if self.sessionID and tonumber(self.sessionID) and self.sessionID > 0 then
        table.insert(outputTable, string.format("<sessionID>%s</sessionID>", self.sessionID))
    end
    table.insert(outputTable, "</metadata>")
    
    -- Effect applied bars
    table.insert(outputTable, "<effects>")
    local startTime = self.CombatStartTime
    local combatTime = self.CombatEndTime - self.CombatStartTime
    for key, value in pairs(self.EffectApplicationTimes) do
        --<effect label="test_effect_1">12,30,55,60</effect>
        local effectName, _ = string.match(key, "(.*)@@(.*)")
        effectName = effectName:gsub("'", "")
        local effectString = {}
        table.insert(outputTable, string.format([[<e label='%s'>]], effectName))
        for k, v in pairs(value) do
            table.insert(effectString, v)
            if self.EffectRemovalTimes[key] and self.EffectRemovalTimes[key][k] then
                table.insert(effectString, self.EffectRemovalTimes[key][k] or combatTime)
            else
                table.insert(effectString, combatTime)
            end
        end
        table.insert(outputTable, string.format("%s</e>", table.concat(effectString, ",")))
    
    end
    table.insert(outputTable, "</effects>")

    local tableFunction = function(T, keyword)
        for k, v in pairs(T) do
            if v > 0 then
                table.insert(outputTable, string.format("<%s label = '%s'>%s</%s>", keyword, k:gsub("'", ""), v, keyword))
            end
        end
    end

    -- Skill use
    table.insert(outputTable, "<skillusage>")
    for key, value in pairs(self.SkillsMapped) do
        table.insert(outputTable, string.format([[<data label='%s'>%s</data>]], key:gsub("'", ""), table.concat(value, ",")))
    end
    table.insert(outputTable, "</skillusage>")

    -- Damage breakdown
    -- Kills
    table.insert(outputTable, "<killbreakdown>")
    for time, killTable in pairs(self.KillBreakdown) do
        for i, killValues in pairs(killTable) do
            table.insert(outputTable, string.format("<kill><time>%s</time><killer>%s</killer><killed>%s</killed></kill>", time, killValues.Killer:gsub("'", ""), killValues.Killed:gsub("'", "")))
        end
    end
    table.insert(outputTable, "</killbreakdown>")

    -- Breakdowns
    table.insert(outputTable, "<chatData>")
    for _, value in pairs(self.SayOutput) do
        table.insert(outputTable, "<chatItems>")
        for k, v in pairs(value) do
            table.insert(outputTable, string.format("<item label = '%s'>%s</item>", k, v))
        end            
        table.insert(outputTable, "</chatItems>")
    end
    table.insert(outputTable, "</chatData>")

    table.insert(outputTable, "<breakdownData>")
    for key, value in pairs(self.DamageOutput) do
        table.insert(outputTable, "<damageItems>")
        for k, v in pairs(value) do
            table.insert(outputTable, string.format("<item label = '%s'>%s</item>", k, v))
        end
        table.insert(outputTable, "</damageItems>")
    end
    table.insert(outputTable, "</breakdownData>")

    table.insert(outputTable, "<breakdownTakenData>")
    for key, value in pairs(self.DamageTakenOutput) do
        table.insert(outputTable, "<damageItems>")
        for k, v in pairs(value) do
            table.insert(outputTable, string.format("<item label = '%s'>%s</item>", k, v))
        end
        table.insert(outputTable, "</damageItems>")
    end
    table.insert(outputTable, "</breakdownTakenData>")

    table.insert(outputTable, "<breakdownHealingApplied>")
    for key, value in pairs(self.HealingAppliedOutput) do
        table.insert(outputTable, "<healingItems>")
        for k, v in pairs(value) do
            table.insert(outputTable, string.format("<item label = '%s'>%s</item>", k, v))
        end
        table.insert(outputTable, "</healingItems>")
    end
    table.insert(outputTable, "</breakdownHealingApplied>")

    table.insert(outputTable, "<breakdownHealingReceived>")
    for key, value in pairs(self.HealingReceivedOutput) do
        table.insert(outputTable, "<healingItems>")
        for k, v in pairs(value) do
            table.insert(outputTable, string.format("<item label = '%s'>%s</item>", k, v))
        end
        table.insert(outputTable, "</healingItems>")
    end
    table.insert(outputTable, "</breakdownHealingReceived>")

    -- Resource data
    table.insert(outputTable, "<breakdownResource>")
    for k, v in pairs(self.ResourceOutput) do
        table.insert(outputTable, string.format("<item label = '%s'>%s</item>", k, v))
    end
    table.insert(outputTable, "</breakdownResource>")
    table.insert(outputTable, "</parsedata>")

    SaveTable(Turbine.DataScope.Account, string.format("parse%s",  math.floor(self.CombatStartTime)), {["Output"] = table.concat(outputTable)})
end