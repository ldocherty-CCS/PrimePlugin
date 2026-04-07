EffectObjectTrigger = class(Trigger)
function EffectObjectTrigger:SetTriggerFunction(primeUIObject, uiData, triggerFunction, callbackType)
	local normalTrigger = {}
	local patternTrigger = {}

	for k, v in pairs(uiData) do
		for k2, v2 in pairs(v) do
			if v2.Trigger.Pattern_Matching then
				if patternTrigger[k] == nil then
					patternTrigger[k] = {}
				end
				table.insert(patternTrigger[k], v2)
			else
				if normalTrigger[k] == nil then
					normalTrigger[k] = {}
				end
				table.insert(normalTrigger[k], v2)
			end
		end
	end

	if tablelength(normalTrigger) > 0 then
		self:AddTriggerCallback(primeUIObject, callbackType, uiData, function(args)
			self:HandleTriggerData(primeUIObject, normalTrigger, triggerFunction, args)
		end)
	end

	if tablelength(patternTrigger) > 0 then
		self:AddTriggerCallback(primeUIObject, callbackType, uiData, function(args)
			self:HandlePatternTriggerData(primeUIObject, patternTrigger, triggerFunction, args)
		end)
	end
end

function EffectObjectTrigger:HandleTriggerData(primeUIObject, uiData, triggerFunction, args)
    local name = args:GetName()
    local value = uiData[name]
    if value then
        self:TriggerFunction(value, self:GetArgsData(primeUIObject, args), args, triggerFunction)
    end
end

function EffectObjectTrigger:HandlePatternTriggerData(primeUIObject, uiData, triggerFunction, args)
    local name = args:GetName()
	for k, v in pairs(uiData) do
		if name == k or string.match(name, k) then

			local eventArgs = self:GetArgsData(primeUIObject, args)

			self:ApplyPatternMatchData(k, name, eventArgs)

			self:TriggerFunction(v, eventArgs, args, triggerFunction)
		end
	end
end

function EffectObjectTrigger:TriggerFunction(data, eventArgs, args, triggerFunction)
	local eventArgsTime = eventArgs.Trigger_Time
    for k, v in pairs(data) do
        if 	(v.Trigger.Has_To_Match_Icon and v.Trigger.Match_Icon == tostring(eventArgs.Icon) or not v.Trigger.Has_To_Match_Icon) and
			(not v.Trigger.Has_To_Be_Removable or v.Trigger.Has_To_Be_Removable and eventArgs.IsCurable and (v.Trigger.Resist_Categories_On_Curable_Filter and _G.EffectCategories[eventArgs.Category] and v.Trigger.Resist_Categories_On_Curable_Filter[_G.EffectCategories[eventArgs.Category]] or not v.Trigger.Resist_Categories_On_Curable_Filter)) and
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

function EffectObjectTrigger:GetArgsData(primeUIObject, args)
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
		IsDispellable = args.IsDispellable and args:IsDispellable() or false,
		StartTime = args:GetStartTime(),
		Description = args:GetDescription(),
		Effectname = args:GetName(),
		ID = args:GetID() or -1,

		-- Icon
		IconValue = args:GetIcon(),

		-- Time
		Trigger_Time = args:GetDuration() - (Turbine.Engine.GetGameTime() - args:GetStartTime()),
		Trigger_Max_Time = args:GetDuration(),
		Trigger_Time_Elapsed = Turbine.Engine.GetGameTime() - args:GetStartTime(),

		Tier = tostring(string.match(tostring(args:GetName():gsub("<rgb=#......>.*</rgb>", "")), "(%d+)")),
	}
	
	return eventArgs
end