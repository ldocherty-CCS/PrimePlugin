function Encounter:GroupCommand()
    if self.group then

        -- Set own value
        local newCommand = string.format("pgp%s|%s|%s|%s", self.CurrentTotalDamage, self.TotalHealingApplied, self.TotalHealing, self.groupStartTime)

        if newCommand ~= self.currentCommandName then
            if self.currentCommand then
                Turbine.Shell.RemoveCommand(self.currentCommand)
            end

            local command = Turbine.ShellCommand()
            Turbine.Shell.AddCommand(newCommand, command)
            self.currentCommandName = newCommand
            self.currentCommand = command

            local target_info = {}
            for name, damage in pairs(self.TargetDamage) do
                if not target_info[name] then
                    target_info[name] = {
                        ["Damage"] = damage
                    }                    
                end
            end

            for name, value in pairs(self.HealingReceivedTotalTarget) do
                if target_info[name] then
                    target_info[name]["HealingReceived"] = value
                else
                    target_info[name] = {
                       [ "HealingReceived"] = value
                    }
                end
            end

            for name, value in pairs(self.HealingReceivedTotalTargetApplied) do
                if target_info[name] then
                    target_info[name]["HealingApplied"] = value
                else
                    target_info[name] = {
                        ["HealingApplied"] = value
                    }
                end
            end

            for _, v in pairs(self.commands) do
                Turbine.Shell.RemoveCommand(v)
            end

            for k, v in pairs(target_info) do
                local newTargetCommand = string.format("pgs%s|%s|%s|%s|%s", self.player:GetName(), k, v.Damage or "0", v.HealingApplied or "0", v.HealingReceived or "0")
                --Turbine.Shell.WriteLine(newTargetCommand)
                local targetCommand = Turbine.ShellCommand()
                Turbine.Shell.AddCommand(newTargetCommand, targetCommand)
                table.insert(self.commands, targetCommand)
            end
        end        

        -- Find group values
        local result = {}  
        local targetInfo = {}      
        local resultFound = false
        local total_damage = 0
        local total_healing = 0
        local total_healing_received = 0
        local groupID = 0
        for k, v in pairs(Turbine.Shell.GetCommands()) do
            if string.find(v, "pgg") then
                local name, class, damage, healing, healing_received = string.match(v, "pgg(.*)|(.*)|(.*)|(.*)|(.*)")

                local damage_number = tonumber(damage) or 0
                local healing_number = tonumber(healing) or 0
                local healing_received_number = tonumber(healing_received) or 0
                table.insert(result, {["Name"] = name, ["Class"] = class, ["Damage"] = damage_number, ["Healing"] = healing_number, ["Healing_Received"] = healing_received_number})

                total_damage = total_damage + damage_number
                total_healing = total_healing + healing_number
                total_healing_received = total_healing_received + healing_received_number

                resultFound = true
            elseif string.find(v, "pgt") then
                local sourceName, target, damage, healing_applied, healing_received = string.match(v, "pgt(.*)|(.*)|(.*)|(.*)|(.*)")

                if not targetInfo[sourceName] then
                    targetInfo[sourceName] = {}
                end

                if not targetInfo[sourceName][target] then
                    targetInfo[sourceName][target] = {
                        ["Damage"] = damage,
                        ["Healing_Applied"] = healing_applied,
                        ["Healing_Received"] = healing_received
                    }
                else
                    targetInfo[sourceName][target].Damage = damage
                    targetInfo[sourceName][target].Healing_Applied = healing_applied
                    targetInfo[sourceName][target].Healing_Received = healing_received
                end
            elseif string.find(v, "pgi") then
                local id, sessionID = string.match(v, "pgi(.*)|(.*)")

                groupID = tonumber(tostring(id)) or 0
                self.sessionID = tonumber(tostring(sessionID)) or 0
            end
        end

        if resultFound and groupID == self.groupStartTime and CombatHandlerObject:CheckID(self.sessionID, self.groupStartTime) then
            self.groupData = result
            self.groupTotalDamage = total_damage
            self.groupTotalHealing = total_healing
            self.groupTotalHealingReceived = total_healing_received
            self.groupTargetInfo = targetInfo
        end
    end
end

function Encounter:StopCommand()
    if self.group then
        if self.currentCommand then
            Turbine.Shell.RemoveCommand(self.currentCommand)
            
            for _, v in pairs(self.commands) do
                Turbine.Shell.RemoveCommand(v)
            end

            self.currentCommand = nil
        end
    end
end

function Encounter:StartCommand()
    if self.group then
        if self.currentCommand then
            Turbine.Shell.RemoveCommand(self.currentCommand)
        end

        local newCommand = string.format("pgp%s|%s", 0, self.groupStartTime)

        if newCommand ~= self.currentCommandName then
            local command = Turbine.ShellCommand()
            Turbine.Shell.AddCommand(newCommand, command)
            self.currentCommandName = newCommand
            self.currentCommand = command
        end    
    end
end