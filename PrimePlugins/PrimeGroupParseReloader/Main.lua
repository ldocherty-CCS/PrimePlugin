import "Turbine.Gameplay"

local groupData = Turbine.PluginData.Load(Turbine.DataScope.Account, "PrimeGroupParseGroupData", nil)

local commands = {}
local result = {}
local foundResult = false

if groupData and groupData.ID and groupData.ValueData then
    local idCommand = Turbine.ShellCommand()
    Turbine.Shell.AddCommand(string.format("pgi%s|%s", groupData.ID, groupData.Session_ID or 0), idCommand)
    table.insert(commands, idCommand)

    for _, v in pairs(groupData.ValueData) do
        local newCommand = string.format("pgg%s|%s|%s|%s|%s", v.Name, v.Class, v.Damage or "0", v.Healing or "0", v.HealingReceived or "0")
        local command = Turbine.ShellCommand()
        Turbine.Shell.AddCommand(newCommand, command)
        table.insert(commands, command)

        if v.Target_Info then
            for _, target_value in pairs(v.Target_Info) do
                local newTargetCommand = string.format("pgt%s|%s|%s|%s|%s", v.Name, target_value.Name, target_value.Damage or "0", target_value.HealingApplied or "0", target_value.HealingReceived or "0")
                --Turbine.Shell.WriteLine(newTargetCommand)
                local targetCommand = Turbine.ShellCommand()
                Turbine.Shell.AddCommand(newTargetCommand, targetCommand)
                table.insert(commands, targetCommand)
            end
        end
    end
end

for k, v in pairs(Turbine.Shell.GetCommands()) do
    if string.find(v, "pgp") then
        foundResult = true

        local damage, healing, healing_received, id = string.match(v, "pgp(.*)|(.*)|(.*)|(.*)")
        if damage and healing and healing_received and id then
            result["Damage"] = tostring(damage)
            result["Healing"] = tostring(healing)
            result["Healing Received"] = tostring(healing_received)
            result["ID"] = tostring(id)
        end
    elseif string.find(v, "pgs") then
        --Turbine.Shell.WriteLine(v)
        result[tostring(k)] = v
    end
end


plugin.Unload = function()
    if foundResult then
        Turbine.PluginData.Save(Turbine.DataScope.Account, "PrimeGroupParseValue", result)
    end

    for _, v in pairs(commands) do
        Turbine.Shell.RemoveCommand(v)
    end
end