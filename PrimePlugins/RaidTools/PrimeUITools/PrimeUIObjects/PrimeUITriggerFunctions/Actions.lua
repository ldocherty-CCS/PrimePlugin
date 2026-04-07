function SetActionsTriggerFunction(sender, uiData, triggerFunction)
    ActionsTrigger():SetTriggerFunction(sender, uiData["Action"], triggerFunction, "Action")
end

ActionsTrigger = final_class(SourceTargetFilterTrigger)
function ActionsTrigger:HandleTriggerData(primeUIObject, uiData, triggerFunction, args)
    local value = uiData[args.Action]
    if value then
        self:TriggerFunction(value, self:GetArgsData(primeUIObject, args), args, triggerFunction)
    end
end

function ActionsTrigger:GetArgsData(primeUIObject, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", "Actions", args.Action),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = self.player:GetName(),
		Source = self.player:GetName(),

		-- Naming replacement args [external]

	}
	return eventArgs
end