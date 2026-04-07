function SetEnemyHitsTriggerFunction(sender, uiData, triggerFunction)
    EnemyHitsChatTrigger():SetTriggerFunction(sender, uiData["EnemyHits"], triggerFunction, "EnemyCombat")
end

EnemyHitsChatTrigger = final_class(ChatHitResistableTrigger)
function EnemyHitsChatTrigger:GetArgsData(primeUIObject, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", "EnemyHits", args.SkillName),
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