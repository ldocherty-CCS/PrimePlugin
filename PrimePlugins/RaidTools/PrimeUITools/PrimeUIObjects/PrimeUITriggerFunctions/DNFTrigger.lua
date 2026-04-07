DNFTrigger = final_class(Trigger)
function DNFTrigger:HandleTriggerData(primeUIObject, uiData, triggerFunction, args)
    local value = uiData[""]
    if value then
        self:TriggerFunction(value, self:GetArgsData(primeUIObject, args), args, triggerFunction)
    end
end

function DNFTrigger:TriggerFunction(data, eventArgs, args, triggerFunction)
    for k, v in pairs(data) do
        if not v.Trigger.Use_Target_Filter_List or HandleTargetListCheck(v.Trigger.Target_Filter_List, args.Target) then
            triggerFunction(v, eventArgs)
        end
    end
end

function DNFTrigger:GetArgsData(primeUIObject, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", "DNF", args.Name),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = self.player:GetName(),
		Source = self.player:GetName(),
		
		-- Naming replacement args [external]
		Target = args.Name,
		Trigger_Time = args.Time,
	}
	return eventArgs
end