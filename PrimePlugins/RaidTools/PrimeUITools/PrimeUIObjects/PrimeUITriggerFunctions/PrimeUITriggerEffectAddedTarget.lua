function SetEffectAddedTargetTriggerFunction(sender, uiData, triggerFunction)
    EffectTargetTrigger():SetTriggerFunction(sender, uiData["EffectAdded_Target"], triggerFunction, "EffectAdded_Target")
end

EffectTargetTrigger = class(EffectObjectTrigger)
function EffectTargetTrigger:HandleTriggerData(primeUIObject, uiData, triggerFunction, args)
    local value = uiData[args.Name]

    if value then
        self:TriggerFunction(value, self:GetArgsData(primeUIObject, args), args, triggerFunction)
    end
end

function EffectTargetTrigger:TriggerFunction(data, eventArgs, args, triggerFunction)
	local eventArgsTime = eventArgs.Trigger_Time
    for k, v in pairs(data) do
        if not v.Trigger.Ignore_PreApplied_Effects or v.Trigger.Ignore_PreApplied_Effects and args.StartTime >= args.TargetTime then
            if (v.Trigger.Has_To_Match_Icon and v.Trigger.Match_Icon == tostring(args.Icon) or not v.Trigger.Has_To_Match_Icon) and
            not v.Trigger.Use_Target_Filter_List or HandleTargetListCheck(v.Trigger.Target_Filter_List, args.Target) and
			(not v.Trigger.Has_To_Be_Removable or v.Trigger.Has_To_Be_Removable and eventArgs.IsCurable) and
			(not v.Trigger.Cannot_Be_Removable or v.Trigger.Cannot_Be_Removable and not eventArgs.IsCurable)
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
end

function EffectTargetTrigger:HandlePatternTriggerData(primeUIObject, uiData, triggerFunction, args)
    local name = args.Name
	for k, v in pairs(uiData) do
		if name == k or string.match(name, k) then

			local eventArgs = self:GetArgsData(primeUIObject, args)

			self:ApplyPatternMatchData(k, name, eventArgs)

			self:TriggerFunction(v, eventArgs, args, triggerFunction)
		end
	end 
end

function EffectTargetTrigger:AddTriggerCallback(primeUIObject, callbackType, uiData, callback)
	if not primeUIObject.effectTargetAddedCallbacks then primeUIObject.effectTargetAddedCallbacks = {} end

	table.insert(primeUIObject.effectTargetAddedCallbacks, TargetHandlerObject:AddEffectCallback(callback))
end

function EffectTargetTrigger:GetArgsData(primeUIObject, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", "EffectTargetTrigger", args.Name),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = args.name,
		Source = args.name,
		-- Naming replacement args [external]
		EffectName = args.Name,
		Target = args.Target,
		Name = args.Target,

		-- Icon
		IconValue = args.Icon,
		Icon = args.Icon,
		ID = args.ID or -1,

		-- Time
		Trigger_Time = args.Duration - (Turbine.Engine.GetGameTime() - args.StartTime),
		Trigger_Max_Time = args.Duration,
		Trigger_Time_Elapsed = Turbine.Engine.GetGameTime() - args.StartTime,

		Tier = tostring(string.match(tostring(args.Name:gsub("<rgb=#......>.*</rgb>", "")), "(%d+)")),
	}

	if args then
		for k, v in pairs(args) do
			eventArgs[k] = v
		end
	end
	return eventArgs
end