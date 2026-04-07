function SetCCBreakTriggerFunction(sender, uiData, triggerFunction)
    CCBreakTrigger():SetTriggerFunction(sender, uiData["CCBreak"], triggerFunction, "CCBreak")
end

CCBreakTrigger = final_class(Trigger)
function CCBreakTrigger:HandleTriggerData(primeUIObject, uiData, triggerFunction, args)
    local value = uiData[""]
    if value then
        self:TriggerFunction(value, self:GetArgsData(primeUIObject, args), args, triggerFunction)
    end
end

function CCBreakTrigger:TriggerFunction(data, eventArgs, args, triggerFunction)
    for k, v in pairs(data) do
        if  v.Trigger.CC_Root and "root" == args.Type or
            v.Trigger.CC_Daze and "daze" == args.Type or
            v.Trigger.CC_Fear and "fear" == args.Type then
            if not v.Trigger.Use_Target_Filter_List or HandleTargetListCheck(v.Trigger.Target_Filter_List, args.Target) then
                triggerFunction(v, eventArgs)
            end
        end
    end
end

function CCBreakTrigger:GetArgsData(primeUIObject, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", "CCBreak", args.Type),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = args.Target,
		Source = args.Culprit,
		-- Naming replacement args [external]
		source = args.Culprit,
		name = args.Target,
		culprit = args.Culprit,
		type = args.Type,
		target = args.Target,
	}
    return eventArgs
end