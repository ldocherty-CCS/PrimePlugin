function SetPartyChatTriggerFunction(sender, uiData, triggerFunction)
    PartyChatTrigger():SetTriggerFunction(sender, uiData["PartyChat"], triggerFunction, "PartyInfo")
end

PartyChatTrigger = final_class(ChatPatternTrigger)
function PartyChatTrigger:GetArgsData(primeUIObject, args)
    local eventArgs = {
		Trigger_Key = string.format("%s%s", "PartyChat", args.Message),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = args.Source,
		Source = args.Source or args.Source,
		-- Naming replacement args [external]
		Source = args.Source,
		Name = args.Source,
	}
	return eventArgs
end