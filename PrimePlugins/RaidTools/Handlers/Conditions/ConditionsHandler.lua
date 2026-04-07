local logger = PrimePlugins.PrimeCore.ErrorHandling.CreateOrGetLogger("ConditionsHandler", PrimePlugins.PrimeCore.ErrorHandling.LoggerType.Conditions)

ConditionHandler = class()
-- Initialize internal state, callback handlers, and data structures used to track and evaluate condition tables.
-- 
-- Sets up:
-- - the ActionEvent dispatcher used to invoke event functions or lists of functions,
-- - references to the local player and its class,
-- - mappings and comparator functions used by condition checks,
-- - all internal tables and counters for tracking callbacks and registered condition data (combat, mount, pet, effects, location, morale, power, events, fight, status, resource, level, lock, quest, attributes, etc.),
-- - the periodic update callback that expires timed SkillItems/EventItems and re-evaluates affected conditions,
-- - the check callback that computes each condition's aggregated value against its Threshold and invokes the condition's EventFunction when the value changes.
-- 
-- This constructor does not take parameters and does not return a value.
function ConditionHandler:Constructor()
    self.ActionEvent = function(sender, event, args)
        if type(event)=="function" then
            event(args)
        else
            if type(event)=="table" then
                for i=1,#event do
                    if type(event[i])=="function" then
                        event[i](args)
                    end
                end
            end
        end
    end

    self.player = Turbine.Gameplay.LocalPlayer.GetInstance()
    self.playerClass = self.player:GetClass()

    self.raceObjectsToName = {
        [Turbine.Gameplay.Race.Beorning] = "Beorning",
        [Turbine.Gameplay.Race.Dwarf] = "Dwarf",
        [Turbine.Gameplay.Race.Elf] = "Elf",
        [Turbine.Gameplay.Race.HighElf] = "HighElf",
        [Turbine.Gameplay.Race.Hobbit] = "Hobbit",
        [Turbine.Gameplay.Race.Man] = "Man",
        [Turbine.Gameplay.Race.StoutAxe] = "StoutAxe",
    } 

    self.compareFunctions = {
        ["<"] = function(percentage, value) return percentage < value end,
        ["<="] = function(percentage, value) return percentage <= value end,
        [">="] = function(percentage, value) return percentage >= value end,
        [">"] = function(percentage, value) return percentage > value end,
    }

    self.conditionTables = {}

    self.combatCallbackCount = 0
    self.combatCallbackIn = {}
    self.combatCallbackOut = {}

    self.mountedCallbackCount = 0
    self.mountedData = {}
    self.mountedCallback = {}
    self.nonMountedCallback = {}

    self.petCallbackCount = 0
    self.petCallback = {}
    self.nonPetCallback = {}

    self.effectCallbackCount = 0
    self.effectTables = {}

    self.locationCallbackCount = 0
    self.locationTables = {}

    self.moraleCallbackCount = 0
    self.moraleThresholdTables = {}

    self.targetMoraleCallbackCount = 0
    self.moraleTargetThresholdTables = {}

    self.powerCallbackCount = 0
    self.powerThresholdTables = {}

    self.eventCallbackCount = 0
    self.eventItemTable = {}
    self.eventArgs = {}
    self.eventArgsConditionName = {}

    self.eventVariableCallbackCount = 0
    self.eventVariableTable = {}

    self.fightCallbackCount = 0
    self.fightData = {}

    self.fightPhaseCallbackCount = 0
    self.fightPhaseData = {}

    self.statusCallbackCount = 0
    self.statusData = {}

    self.resourceCallbackCount = 0
    self.resourceData = {}

    self.attributeCallbackCount = 0
    self.attrCallbacks = {}
    
    self.levelCallbackCount = 0
    self.levelThresholdTables = {}

    self.lockCallbackCount = 0
    self.lockTable = {}

    self.questCallbackCount = 0
    self.questTable = {}

    self.updateCount = 0
    self.updateCallback = function(delta)
        for conditionName, conditionList in pairs(self.conditionTables) do
            for key, value in pairs(conditionList.SkillItems) do
                if value < Turbine.Engine.GetGameTime() then
                    value = nil
                    if self.conditionTables[conditionName].SkillValue[key] then
                        self.conditionTables[conditionName].StatusTable[key] = 0
                    else
                        self.conditionTables[conditionName].StatusTable[key] = 1
                    end
                    self.updateCount = self.updateCount - 1
                    self:CheckConditions(conditionName)
                end
            end

            for key, value in pairs(conditionList.EventItems) do
                if value < Turbine.Engine.GetGameTime() then
                    value = nil
                    if self.conditionTables[conditionName].SkillValue[key] then
                        self.conditionTables[conditionName].StatusTable[key] = 1
                    else
                        self.conditionTables[conditionName].StatusTable[key] = 0
                    end

                    self.updateCount = self.updateCount - 1
                    self:CheckConditions(conditionName)
                end
            end
        end

        if self.updateCount == 0 then
            RemoveCallback(Updater, "ExecuteUpdate", self.updateCallback)
        end
    end

    self.checkCallback = function()
        logger:Debug(string.format("Checking Conditions values"))
        for key, _ in pairs(self.conditionsToBeChecked) do
            logger:Debug(string.format("Checking %s", key))
            local tableValue = 0
            if self.conditionTables[key] then
                for conditionKey, value in pairs(self.conditionTables[key].StatusTable) do
                    if value > 0 then
                        if self.conditionTables[key].ApplicationTable[conditionKey] then
                            if value >= self.conditionTables[key].ApplicationTable[conditionKey] then
                                tableValue = tableValue + 1
                            end
                        else
                            tableValue = tableValue + 1
                        end
        
                    end
                end
            end

            if self.conditionTables[key] then
                local value = tableValue >= self.conditionTables[key].Threshold
                --ChatOutput(value)
                --ChatOutput(tableValue)
                --ChatOutput(self.conditionTables[key].Threshold)
                --PrintTable(self.conditionTables[key].StatusTable)
                if value ~= self.conditionTables[key].ConditionValue then
                    logger:Debug(string.format("ConditionValue for %s flipped", key))
                    self.conditionTables[key].ConditionValue = value
                    --ChatOutput(key)
                    -- TRIGGER    
                    if self.conditionTables[key].EventFunction then
                        self.conditionTables[key].EventFunction(value)   
                    end
                end
            end
        
            self.conditionsToBeChecked[key] = nil
        end
        self.checking = false
        RemoveCallback(Updater, "ExecuteUpdate", self.checkCallback) 
    end

    self.conditionsToBeChecked = {}
end

function ConditionHandler:FireTrigger(event, args, conditionName)
    logger:Debug(string.format("Fire Conditions Trigger {Event: %s & ConditionName %s}", event, conditionName))
    self.eventArgs[event] = args
    self.eventArgsConditionName[event] = conditionName
    self.ActionEvent(self, self.EventTrigger, event)
end

function ConditionHandler:AddCondition(conditionTable, func)  
    if self.conditionTables[conditionTable.Name] then
        ThrowException("Failed to add condition table. A table by this name already exists!")
    else
        self.conditionTables[conditionTable.Name] = {}
        self.conditionTables[conditionTable.Name].StatusTable = {}
        self.conditionTables[conditionTable.Name].ApplicationTable = {}
        self.conditionTables[conditionTable.Name].Threshold = conditionTable.Threshold
        self.conditionTables[conditionTable.Name].ConditionInfo = conditionTable
        self.conditionTables[conditionTable.Name].SkillValue = {}
        self.conditionTables[conditionTable.Name].SkillItems = {}
        self.conditionTables[conditionTable.Name].SkillCallbacks = {}
        self.conditionTables[conditionTable.Name].EventItems = {}
        self.conditionTables[conditionTable.Name].ConditionValue = nil
        self.conditionTables[conditionTable.Name].EventFunction = func

        for key, value in pairs(conditionTable.Conditions) do
            if key == "Out_Of_Combat" or key == "In_Combat" then
                self:AddCombatCallback(conditionTable.Name, key, value)
            elseif key == "Effects" then
                self:AddEffectCallbacks(conditionTable.Name, key, value)
            elseif key == "Skill_Ready" then
                self:AddSkillReadyCallback(conditionTable.Name, key, value)
            elseif key == "Mounted" or key == "Non_Mounted" then
                self:AddMountCallback(conditionTable.Name, key, value)
            elseif key == "Pet Summoned" or key == "No Pet Summoned" then
                self:AddPetCallback(conditionTable.Name, key, value)
            elseif key == "Location" then
                self:AddLocationCallback(conditionTable.Name, key, value)
            elseif key == "Morale" then
                self:AddMoraleCallback(conditionTable.Name, key, value)
            elseif key == "Target_Morale" then
                self:AddTargetMoraleCallback(conditionTable.Name, key, value)
            elseif key == "Power" then
                self:AddPowerCallback(conditionTable.Name, key, value)
            elseif key == "EventTrigger" then
                self:AddEventCallback(conditionTable.Name, key, value)
            elseif key == "EventVariable" then
                self:AddEventVariableCallback(conditionTable.Name, key, value)
            elseif key == "Fight" then
                self:AddFightCallback(conditionTable.Name, key, value)
            elseif key == "FightPhase" then
                self:AddFightPhaseCallback(conditionTable.Name, key, value)
            elseif key == "Status" then
                self:AddStatusCallback(conditionTable.Name, key, value)
            elseif key == "Resource" then
                self:AddResourceCallback(conditionTable.Name, key, value)
            elseif key == "Level" then
                self:AddLevelCallback(conditionTable.Name, key, value)
            elseif key == "Lock" then
                self:AddLootCallback(conditionTable.Name, key, value)
            elseif key == "Quest" then
                self:AddQuestCallback(conditionTable.Name, key, value)
            -- Non call back conditions
            elseif key == "Class" then
                self:HandleClassConditions(conditionTable.Name, key, value)
            elseif key == "Role" then
                self:HandleRoleConditions(conditionTable.Name, key, value)
            elseif key == "Line" then
                self:HandleLineConditions(conditionTable.Name, key, value)
            elseif key == "Race" then
                self:HandleRaceConditions(conditionTable.Name, key, value)
            end
        end

        self:CheckConditions(conditionTable.Name)
    end
end

function ConditionHandler:RemoveCondition(conditionName)
    if not self.conditionTables[conditionName] then
        ThrowException("Failed to remove condition table. A table by this name does not exists!")
    else
        for key, value in pairs(self.conditionTables[conditionName].ConditionInfo.Conditions) do
            if key == "Out_Of_Combat" or key == "In_Combat" then
                self:RemoveCombatCallback(conditionName, key, value)
            elseif key == "Effects" then
                self:RemoveEffectCallbacks(conditionName)
            elseif key == "Skill_Ready" then
                self:RemoveSkillCallback(conditionName)
            elseif key == "Mounted" or key == "Non_Mounted" then
                self:RemoveMountCallback(conditionName, key, value)
            elseif key == "Location" then
                self:RemoveLocationCallback(conditionName, key, value)
            elseif key == "Fight" then
                self:RemoveFightCallback(conditionName, key, value)
            elseif key == "FightPhase" then
                self:RemoveFightPhaseCallback(conditionName, key, value)
            elseif key == "Morale" then
                self:RemoveMoraleCallback(conditionName, key, value)
            elseif key == "Target_Morale" then
                self:RemoveTargetMoraleCallback(conditionName, key, value)
            elseif key == "Power" and self.player:GetClass() ~= Turbine.Gameplay.Class.Beorning then
                self:RemovePowerCallback(conditionName, key, value)
            elseif key == "EventTrigger" then
                self:RemoveEventCallback(conditionName, key, value)
            elseif key == "EventVariable" then
                self:RemoveEventVariableCallback(conditionName, key, value)
            elseif key == "Status" then
                self:RemoveStatusCallback(conditionName, key, value)
            elseif key == "Resource" then
                self:RemoveResourceCallback(conditionName, key, value)
            elseif key == "Level" then
                self:RemoveLevelCallback(conditionName, key, value)
            elseif key == "Quest" then
                self:RemoveQuestCallback(conditionName, key, value)
            end
        end

        self.conditionTables[conditionName].StatusTable = nil
        self.conditionTables[conditionName].ApplicationTable = nil
        self.conditionTables[conditionName].Threshold = nil
        self.conditionTables[conditionName].ConditionInfo = nil
        self.conditionTables[conditionName].SkillValue = nil
        self.conditionTables[conditionName].SkillItems = nil
        self.conditionTables[conditionName].SkillCallbacks = nil
        self.conditionTables[conditionName].EventItems = nil
        self.conditionTables[conditionName] = nil
    end
end

--[[

{
        ["Name"] = "Test",
        ["Threshold"] = 1,
        ["Conditions"] = {
            ["In_Combat"] = true,
            ["Effects"] = {
                ["Swordplay: En Garde"] = {
                    ["Applications"] = 2,
                    ["Not_Applied"] = false,
                }
            },
            ["Skill_Ready"] = {
                ["Step Back"] = {
                    ["Not_Applied"] = true,
                }
            },
            ["Mounted"] = {
                {["Name"] = "Mounted"},
            },
            ["Class"] = {
                ["Class_Match"] = {["LoreMaster"] = false, ["Mariner"] = false },
            },
            ["Role"] = {
                ["Support"] = false,
            },
            ["Line"] = {
                ["Yellow"] = false,
            },
            ["Location"] = {
                ["Shire"] = true,
            },
            ["Power"] = {
                {
                    ["Threshold"] = "99",
                    ["Comparator"] = "<",
                },
            },
            ["EventTrigger"] = {
                ["TestEvent"] = {
                    ["Not_Applied"] = true,
                    ["Timer"] = 10,
                },
                ["TestEvent2"] = {
                    ["Not_Applied"] = false,
                    ["Timer"] = true,
                },
            },
            ["Fight"] = {
                ["Rakothas"] = {
                    ["Tier_Info"] = true,
                    ["Boss_Name"] = "Rakothas",
                }
            },
            ["Status"] = {
                ["Wound"] = true,
                ["Fear"] = true,
            },
            ["EventVariable"] = {
                ["VariableTest"] = {
                    ["Variable_Value"] = false,
                    ["Variable"] = "Test1",
                },
                ["VariableTest2"] = {
                    ["Variable_Value"] = true,
                    ["Variable"] = "Test1",
                },
            },
            ["Resource"] = {
                {
                    ["Comparator"] = ">",
                    ["Threshold"] = 25,
                }
            }
        }

    }

        --ConditionHandler:FireTrigger("TestEvent2", {["Timer"] = 10})
    ConditionHandler:FireTrigger("VariableTest", {})
    ConditionHandler:FireTrigger("VariableTest2", {})
    ConditionHandler:FireTrigger("VariableTest", {})
    --ConditionHandler:FireTrigger("VariableTest2", {})
]]