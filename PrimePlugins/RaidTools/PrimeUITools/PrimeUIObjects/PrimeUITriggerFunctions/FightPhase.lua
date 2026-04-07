function SetFightPhaseTriggerFunction(sender, uiData, triggerFunction)
    FightPhaseTrigger():SetTriggerFunction(sender, uiData["FightPhase"], triggerFunction, "FightEventPhase")
end

FightPhaseTrigger = final_class(FightTrigger)
function FightPhaseTrigger:TriggerFunction(data, eventArgs, args, triggerFunction)
    for k, v in pairs(data) do
        if v.Trigger.Boss_Name == args.Boss_Name and (v.Trigger.On_All_Tiers or v.Trigger.Tier_Info == true or tostring(v.Trigger.Tier_Info) == args.Boss_Tier) and v.Trigger.Phase == args.Phase then
            triggerFunction(v, eventArgs)
        end
    end
end

function FightPhaseTrigger:GetArgsData(primeUIObject, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", "FightTrigger", args.Boss_Name),
		-- Naming replacement args [internal]
        Trigger_Specific_Name = args.Boss_Name,
        Source = args.Source or args.Boss_Name,
        -- Naming replacement args [external]
        Source = args.Boss_Name,
        Tier = args.Boss_Tier,
        Name = args.Boss_Name,
        Phase = args.Phase,
    }
    return eventArgs
end