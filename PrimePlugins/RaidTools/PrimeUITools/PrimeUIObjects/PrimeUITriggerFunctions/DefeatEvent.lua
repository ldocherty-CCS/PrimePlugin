function SetDefeatEventTriggerFunction(sender, uiData, triggerFunction)
    DefeatEventTrigger():SetTriggerFunction(sender, uiData["DefeatEvent"], triggerFunction, "Defeated")
end

DefeatEventTrigger = final_class(SourceTargetFilterTrigger)
function DefeatEventTrigger:HandleTriggerData(primeUIObject, uiData, triggerFunction, args)
    local value = uiData[args.Name]
    if value then
        self:TriggerFunction(value, self:GetArgsData(primeUIObject, args), args, triggerFunction)
    end
end

function DefeatEventTrigger:GetArgsData(primeUIObject, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", "DefeatEvent", args.Name),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = args.Name,
		Source = args.Source or args.Source,
		-- Naming replacement args [external]
		SkillName = args.SkillName,
		Source = args.Source,
		Target = args.Name,
		Name = args.Name,
	}
	return eventArgs
end