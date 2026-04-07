function SetPvPKBTriggerFunction(sender, uiData, triggerFunction)
    PvPKB():SetTriggerFunction(sender, uiData["PvP KB"], triggerFunction, "KB")
end

PvPKB = final_class(PvPBase)
function PvPKB:GetArgsData(primeUIObject, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", "PvP KB", args.Name),
		-- Naming replacement args [internal]
		
		-- Naming replacement args [external]

	}
    for k, v in pairs(args) do
        eventArgs[k] = v
    end
	return eventArgs
end