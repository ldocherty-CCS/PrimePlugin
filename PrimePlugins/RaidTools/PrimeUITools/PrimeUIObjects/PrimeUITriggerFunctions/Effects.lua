function SetEffectsTriggerFunction(sender, uiData, triggerFunction)
    EffectsAddedSpecialTrigger():SetTriggerFunction(sender, uiData["Effects"], triggerFunction, "EffectAdded")
	EffectsRemovedSpecialTrigger():SetTriggerFunction(sender, uiData["Effects"], triggerFunction, "EffectRemoved")
end

EffectsAddedSpecialTrigger = class(EffectObjectTrigger)
function EffectsAddedSpecialTrigger:GetArgsData(primeUIObject, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", "EffectObjectTrigger", args:GetName()),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = primeUIObject.player:GetName(),
		Source = primeUIObject.player:GetName(),
		-- Naming replacement args [external]
		Target = primeUIObject.player:GetName(),
		Name = primeUIObject.player:GetName(),

		Duration = args:GetDuration(),
		Category = args:GetCategory(),
		Icon = args:GetIcon(),
		IsCurable = args:IsCurable(),
		IsDebuff = args:IsDebuff(),
		IsDispellable = args.IsDispellable and args:IsDispellable(),
		StartTime = args:GetStartTime(),
		Description = args:GetDescription(),
		Effectname = args:GetName(),
		ID = args:GetID() or -1,

		-- Icon
		IconValue = args:GetIcon(),

		-- Time
		Trigger_Time = args:GetDuration() - (Turbine.Engine.GetGameTime() - args:GetStartTime()),
		Trigger_Max_Time = args:GetDuration(),

		Tier = tostring(string.match(tostring(args:GetName()), "(%d+)")),

		SpecialEffectsTrigger = true,
		AddedTrigger = true,
		TriggerID = args:GetID(),
	}

	return eventArgs
end

EffectsRemovedSpecialTrigger = class(EffectObjectTrigger)
function EffectsRemovedSpecialTrigger:GetArgsData(primeUIObject, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", "EffectObjectTrigger", args:GetName()),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = primeUIObject.player:GetName(),
		Source = primeUIObject.player:GetName(),
		-- Naming replacement args [external]
		Target = primeUIObject.player:GetName(),
		Name = primeUIObject.player:GetName(),

		Duration = args:GetDuration(),
		Category = args:GetCategory(),
		Icon = args:GetIcon(),
		IsCurable = args:IsCurable(),
		IsDebuff = args:IsDebuff(),
		IsDispellable = args.IsDispellable and args:IsDispellable(),
		StartTime = args:GetStartTime(),
		Description = args:GetDescription(),
		Effectname = args:GetName(),
		ID = args:GetID() or -1,

		-- Icon
		IconValue = args:GetIcon(),

		-- Time
		Trigger_Time = args:GetDuration() - (Turbine.Engine.GetGameTime() - args:GetStartTime()),
		Trigger_Max_Time = args:GetDuration(),

		Tier = tostring(string.match(tostring(args:GetName()), "(%d+)")),

		SpecialEffectsTrigger = true,
		RemoveTrigger = true,
		TriggerID = args:GetID(),
	}

	return eventArgs
end