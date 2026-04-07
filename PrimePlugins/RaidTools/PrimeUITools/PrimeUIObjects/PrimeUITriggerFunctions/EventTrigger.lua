function SetEventTriggerTriggerFunction(sender, uiData, triggerFunction)
    EventTriggerTrigger():SetTriggerFunction(sender, uiData["EventTrigger"], triggerFunction, "EventTrigger")
end

EventTriggerTrigger = final_class(Trigger)
function EventTriggerTrigger:HandleTriggerData(primeUIObject, uiData, triggerFunction, args)
    local value = uiData[args]
    if value then
        self:TriggerFunction(value, self:GetArgsData(primeUIObject, args), args, triggerFunction)
    end
end


function EventTriggerTrigger:TriggerFunction(data, eventArgs, args, triggerFunction)
    for k, v in pairs(data) do
        if (not v.Trigger.Use_Target_Filter_List or HandleTargetListCheck(v.Trigger.Target_Filter_List, eventArgs.Target)) and
		   (not v.Trigger.Use_Source_Filter_List or HandleTargetListCheck(v.Trigger.Source_Filter_List, eventArgs.Source)) then
            triggerFunction(v, eventArgs)
        end
    end
end

function EventTriggerTrigger:GetArgsData(primeUIObject, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", "EventTrigger", ""),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = primeUIObject.player:GetName(),
		Source = primeUIObject.player:GetName(),

		-- Naming replacement args [external]
		Target = primeUIObject.player:GetName(),
		Name = primeUIObject.player:GetName(),
	}

	if primeUIObject.args[args] and type(primeUIObject.args[args]) == "table" then
		for k, v in pairs(primeUIObject.args[args]) do
			eventArgs[k] = v
		end
	end

    return eventArgs
end