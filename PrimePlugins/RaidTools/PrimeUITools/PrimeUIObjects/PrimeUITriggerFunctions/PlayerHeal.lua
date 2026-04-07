function SetPlayerHealTriggerFunction(sender, uiData, triggerFunction)
    PlayerHealChatTrigger():SetTriggerFunction(sender, uiData["PlayerHeal"], triggerFunction, "PlayerHeal")
end

PlayerHealChatTrigger = final_class(ChatHitTrigger)
function PlayerHealChatTrigger:GetArgsData(primeUIObject, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", "PlayerHeal", args.SkillName),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = args.Target,
		Source = args.Source or args.Target,
		-- Naming replacement args [external]
		SkillName = args.SkillName,
		Source = args.Source,
		Target = args.Target,
		Name = args.Target,
	}
	return eventArgs
end