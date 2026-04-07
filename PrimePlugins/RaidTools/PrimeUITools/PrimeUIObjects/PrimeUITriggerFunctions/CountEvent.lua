function SetCountEventTriggerFunction(sender, uiData, triggerFunction)
    CountEventTrigger():SetTriggerFunction(sender, uiData["CountEvent"], triggerFunction, "CounterTrigger")
end

CountEventTrigger = final_class(Trigger)
function CountEventTrigger:HandleTriggerData(primeUIObject, uiData, triggerFunction, args)
    local value = uiData[args]
    if value then
        self:TriggerFunction(value, self:GetArgsData(primeUIObject, args), args, triggerFunction)
    end
end

function CountEventTrigger:TriggerFunction(data, eventArgs, args, triggerFunction)
    for k, v in pairs(data) do
        if eventArgs.Count >= v.Trigger.Minimum_Trigger_Count and 
            eventArgs.Count <= v.Trigger.Maximum_Trigger_Count and
            (v.Trigger.Increment_Only and not eventArgs.Decrement or not v.Trigger.Increment_Only) and
            (v.Trigger.Decrement_Only and eventArgs.Decrement or not v.Trigger.Decrement_Only) and
            (v.Trigger.Counter_Visible_Only and eventArgs.Counter_Visible_Only or not v.Trigger.Counter_Visible_Only) then
                triggerFunction(v, eventArgs)
        end
    end
end

function CountEventTrigger:GetArgsData(primeUIObject, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", "CountEvent", ""),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = primeUIObject.player:GetName(),
		Source = primeUIObject.player:GetName(),

		-- Naming replacement args [external]
		Target = primeUIObject.player:GetName(),
		Name = primeUIObject.player:GetName(),
	}

	if primeUIObject.countArgs and primeUIObject.countArgs[args] and type(primeUIObject.countArgs[args]) == "table" then
		for k, v in pairs(primeUIObject.countArgs[args]) do
			eventArgs[k] = v
		end
	end

    return eventArgs
end