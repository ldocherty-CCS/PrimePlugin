function SetCorruptionTriggerFunction(sender, uiData, triggerFunction)
    CorruptionTrigger():SetTriggerFunction(sender, uiData["Corruption"], triggerFunction, "PlayerDispell")
end

CorruptionTrigger = final_class(Trigger)
function CorruptionTrigger:HandleTriggerData(primeUIObject, uiData, triggerFunction, args)
    local value = uiData[""]
    if value and tablelength(value) > 0 then
        self:TriggerFunction(value, self:GetArgsData(primeUIObject, args), args, triggerFunction)
    end
end

function CorruptionTrigger:TriggerFunction(data, eventArgs, args, triggerFunction)
    for k, v in pairs(data) do
        if not v.Trigger.Use_Target_Filter_List or HandleTargetListCheck(v.Trigger.Target_Filter_List, args.Target) and
        (v.Trigger.Use_Any_Corruption or v.Trigger.Use_Specific_Corruption and FindMatchInMultiString(value.Trigger.Corruption_Names, eventArgs.EffectName, ";")) then
            triggerFunction(v, eventArgs)
        end
    end
end

function CorruptionTrigger:GetArgsData(primeUIObject, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", "Corruption", args.EffectName),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = args.EffectName,
		Source = self.player:GetName(),
		-- Naming replacement args [external]
		EffectName = args.EffectName,
		Target = args.Target,
		Name = args.Target,
	}
    return eventArgs
end