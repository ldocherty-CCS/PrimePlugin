function SetSayChatTriggerFunction(sender, uiData, triggerFunction)
    SayChatTrigger():SetTriggerFunction(sender, uiData["SayChat"], triggerFunction, "SayInfo")
end

SayChatTrigger = final_class(ChatPatternTrigger)
function SayChatTrigger:GetArgsData(primeUIObject, args)
    local eventArgs = {
		Trigger_Key = string.format("%s%s", "SayChat", args.Message),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = args.Source,
		Source = args.Source or args.Source,
		-- Naming replacement args [external]
		Source = args.Source,
		Name = args.Source,
	}
	return eventArgs
end