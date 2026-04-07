-- Skill Ready Handling
function ConditionHandler:AddSkillReadyCallback(conditionName, conditionType, conditionInfo)
    for key, value in pairs(conditionInfo) do
        if SkillEventHandler:SkillExists(key) then
            if SkillEventHandler:GetSkill(key) then
                local tableName = string.format("Skill_Ready%s", SkillEventHandler:GetSkill(key):GetSkillInfo():GetName())
                self.conditionTables[conditionName].SkillValue[tableName] = value.Not_Applied
                if SkillEventHandler:GetSkill(key):GetResetTime() == -1 then
                    if value.Not_Applied then
                        self.conditionTables[conditionName].StatusTable[tableName] = 0
                    else
                        self.conditionTables[conditionName].StatusTable[tableName] = 1
                    end
                else
                    if value.Not_Applied then
                        self.conditionTables[conditionName].StatusTable[tableName] = 1
                    else
                        self.conditionTables[conditionName].StatusTable[tableName] = 0
                    end

                    self.conditionTables[conditionName].SkillItems[tableName] = SkillEventHandler:GetSkill(key):GetResetTime()
                    if self.updateCount == 0 then
                        AddCallback(Updater, "ExecuteUpdate", self.updateCallback)
                    end
                    self.updateCount = self.updateCount + 1
                end
            end

            self.conditionTables[conditionName].SkillCallbacks[key] = AddCallback(SkillEventHandler, key, function(args) 
                local tableName = string.format("Skill_Ready%s", args.Skill:GetSkillInfo():GetName())

                local resetTime = args.Skill:GetResetTime()

                -- Skill is ready
                if resetTime == -1  then
                    -- We want to see it when it is on cooldown
                    if value.Not_Applied then
                        -- Set status to 0
                        self.conditionTables[conditionName].StatusTable[tableName] = 0

                        -- If it was previously on cd we need to adjust
                        if self.conditionTables[conditionName].SkillItems[tableName] then
                            self.conditionTables[conditionName].SkillItems[tableName] = nil
                            self.updateCount = self.updateCount - 1
                            if self.updateCount == 0 then
                                RemoveCallback(Updater, "ExecuteUpdate", self.updateCallback) 
                            end
                        end
                    else
                        -- Not on cd and we want to see it now
                        self.conditionTables[conditionName].StatusTable[tableName] = 1
                    end
                else
                    -- Skill is on cooldown
                    if value.Not_Applied then
                        -- We want to see it
                        self.conditionTables[conditionName].StatusTable[tableName] = 1
                    else
                        -- We do not want to see it
                        self.conditionTables[conditionName].StatusTable[tableName] = 0
                    end
                    
                    -- Set update procedure to track when we need to adjust
                    self.conditionTables[conditionName].SkillItems[tableName] = resetTime
                    if self.updateCount == 0 then
                        AddCallback(Updater, "ExecuteUpdate", self.updateCallback)
                    end
                    self.updateCount = self.updateCount + 1

                end
                self:CheckConditions(conditionName)
            end)
        end
    end
end

function ConditionHandler:RemoveSkillCallback(conditionName)
    for key, value in pairs(self.conditionTables[conditionName].SkillCallbacks) do
        RemoveCallback(SkillEventHandler, key, value)
    end

    for _, _ in pairs(self.conditionTables[conditionName].SkillItems) do
        self.updateCount = self.updateCount - 1
    end

    if self.updateCount == 0 then
        RemoveCallback(Updater, "ExecuteUpdate", self.updateCallback)
    end
end