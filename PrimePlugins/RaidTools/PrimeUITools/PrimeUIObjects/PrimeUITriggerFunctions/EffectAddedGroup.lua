function SetEffectAddedGroupTriggerFunction(sender, uiData, triggerFunction)
    EffectGroupTrigger():SetTriggerFunction(sender, uiData["EffectAdded_Group"], triggerFunction, "EffectAdded")
end

EffectGroupTrigger = class(EffectObjectTrigger)
function EffectGroupTrigger:HandleTriggerData(primeUIObject, uiData, triggerFunction, args)
    local effectArgs = args.effect
    local value = uiData[effectArgs.Name]

    if value then
        self:TriggerFunction(value, self:GetArgsData(primeUIObject, args), args, triggerFunction)
    end
end

function EffectGroupTrigger:TriggerFunction(data, eventArgs, args, triggerFunction)
	local eventArgsTime = eventArgs.Trigger_Time
    for k, v in pairs(data) do
        if (v.Trigger.Has_To_Match_Icon and v.Trigger.Match_Icon == tostring(args.effect.Icon) or not v.Trigger.Has_To_Match_Icon) and
		not v.Trigger.Use_Target_Filter_List or HandleTargetListCheck(v.Trigger.Target_Filter_List, args.name) and
		(not v.Trigger.Has_To_Be_Removable or v.Trigger.Has_To_Be_Removable and eventArgs.IsDispellable) and
		(not v.Trigger.Cannot_Be_Removable or v.Trigger.Cannot_Be_Removable and not eventArgs.IsDispellable) and
		(not v.Trigger.Has_To_Be_Dispellable or v.Trigger.Has_To_Be_Dispellable and eventArgs.IsDispellable) and
		(not v.Trigger.Cannot_Be_Dispellable or v.Trigger.Cannot_Be_Dispellable and not eventArgs.IsDispellable)

		then
			if v.Trigger.Use_Tier_As_Time then
				eventArgs.Trigger_Time = tonumber(eventArgs.Tier) or 0
				v.Trigger.Special_Trigger = true
			else
 				eventArgs.Trigger_Time = eventArgsTime
			end
            triggerFunction(v, eventArgs)
        end
    end
end

function EffectGroupTrigger:HandlePatternTriggerData(primeUIObject, uiData, triggerFunction, args)
    local name = args.GetName and args:GetName() or args.effect and args.effect.Name or ""
	for k, v in pairs(uiData) do
		if name == k or string.match(name, k) then

			local eventArgs = self:GetArgsData(primeUIObject, args)

			self:ApplyPatternMatchData(k, name, eventArgs)

			self:TriggerFunction(v, eventArgs, args, triggerFunction)
		end
	end
end

function EffectGroupTrigger:AddTriggerCallback(primeUIObject, callbackType, uiData, callback)
	if not primeUIObject.effectAddedGroupCallbacks then primeUIObject.effectAddedGroupCallbacks = {} end

	table.insert(primeUIObject.effectAddedGroupCallbacks, AddCallback(GroupEffectsHandler, callbackType, callback))
end

function EffectGroupTrigger:GetArgsData(primeUIObject, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", "EffectGroupTrigger", args.name),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = args.name,
		Source = args.name,
		-- Naming replacement args [external]
		EffectName = args.effect.Name,
		Target = args.name,
		Name = args.name,

		-- Icon
		IconValue = args.effect.Icon,
		Icon = args.effect.Icon,
		ID = args.effect.ID or -1,

		-- Time
		Trigger_Time = args.effect.Duration - (Turbine.Engine.GetGameTime() - args.effect.StartTime),
		Trigger_Max_Time = args.effect.Duration,
		Trigger_Time_Elapsed = Turbine.Engine.GetGameTime() - args.effect.StartTime,

		Tier = tostring(string.match(tostring(args.effect.Name:gsub("<rgb=#......>.*</rgb>", "")), "(%d+)")),
	}
	return eventArgs
end