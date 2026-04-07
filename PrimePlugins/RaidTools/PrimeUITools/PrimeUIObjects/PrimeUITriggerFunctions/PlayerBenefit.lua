function SetPlayerBenefitTriggerFunction(sender, uiData, triggerFunction)
    PlayerBenefitsChatTrigger():SetTriggerFunction(sender, uiData["PlayerBenefit"], triggerFunction, "PlayerBenefit")
end

PlayerBenefitsChatTrigger = final_class(ChatHitTrigger)
function PlayerBenefitsChatTrigger:GetArgsData(primeUIObject, args)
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