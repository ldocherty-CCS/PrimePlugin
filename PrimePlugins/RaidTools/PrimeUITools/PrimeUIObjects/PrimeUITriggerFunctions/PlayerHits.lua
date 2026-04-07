function SetPlayerHitsTriggerFunction(sender, uiData, triggerFunction)
    PlayerHitsChatTrigger():SetTriggerFunction(sender, uiData["PlayerHits"], triggerFunction, "PlayerCombat")
end

PlayerHitsChatTrigger = final_class(ChatHitResistableTrigger)
function PlayerHitsChatTrigger:GetArgsData(primeUIObject, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", "PlayerHits", args.SkillName),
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