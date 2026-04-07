function SetPvPDeathTriggerFunction(sender, uiData, triggerFunction)
    PvPDeath():SetTriggerFunction(sender, uiData["PvP Death"], triggerFunction, "PvPDeath")
end

PvPDeath = final_class(PvPBase)
function PvPDeath:GetArgsData(primeUIObject, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", "PvP Death", args.Name),
		-- Naming replacement args [internal]
		
		-- Naming replacement args [external]

	}
    for k, v in pairs(args) do
        eventArgs[k] = v
    end
	return eventArgs
end