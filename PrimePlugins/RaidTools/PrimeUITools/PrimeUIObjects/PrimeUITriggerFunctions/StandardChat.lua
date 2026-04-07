function SetStandardChatTriggerFunction(sender, uiData, triggerFunction)
    StandardChatTrigger():SetTriggerFunction(sender, uiData["StandardChat"], triggerFunction, "StandardInfo")
end


StandardChatTrigger = final_class(ChatPatternTrigger)
function StandardChatTrigger:GetArgsData(primeUIObject, args)
    local eventArgs = {
		Trigger_Key = string.format("%s%s", "Standard", args.Message),
		-- Naming replacement args [internal]
	}
	return eventArgs
end