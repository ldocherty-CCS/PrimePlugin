function SetEventTriggerFunction(sender, uiData, triggerFunction)
    EventTrigger():SetTriggerFunction(sender, uiData["Event"], triggerFunction, "Event")
end

EventTrigger = final_class(Trigger)
function EventTrigger:HandleTriggerData(primeUIObject, uiData, triggerFunction, args)
    local value = uiData[args.Event_EventType]
    if value then
        self:TriggerFunction(value, self:GetArgsData(primeUIObject, args), args, triggerFunction)
    end
end

function EventTrigger:TriggerFunction(data, eventArgs, args, triggerFunction)
    for k, v in pairs(data) do
        triggerFunction(v, eventArgs)
    end
end

function EventTrigger:GetArgsData(primeUIObject, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", "Event", ""),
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