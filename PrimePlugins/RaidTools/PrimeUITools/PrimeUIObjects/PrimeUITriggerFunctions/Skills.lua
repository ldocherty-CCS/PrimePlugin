function SetSkillTriggerFunction(sender, uiData, triggerFunction)
    SkillsTrigger():SetTriggerFunction(sender, uiData["Skills"], triggerFunction, "Skills")
end

SkillsTrigger = class(Trigger)
function SkillsTrigger:HandleTriggerData(primeUIObject, uiData, triggerFunction, args)

end

function SkillsTrigger:SetTriggerFunction(primeUIObject, uiData, triggerFunction, callbackType)
    for key, value in pairs(uiData) do
        if SkillEventHandler:SkillExists(key) then
            -- Add the callback for this skill slot
            if not(primeUIObject.skillCallbacks[key]) then primeUIObject.skillCallbacks[key] = {} end
            table.insert(primeUIObject.skillCallbacks[key], AddCallback(SkillEventHandler, key, function(args)  
                local eventArgs = self:GetArgsData(primeUIObject, args)
                -- TODO check if we need early out
                for k, v in pairs(value) do
                    triggerFunction(v, eventArgs)
                end
            end))
        end
    end
end

function SkillsTrigger:GetArgsData(primeUIObject, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", "Skills", args.Skill:GetSkillInfo():GetName()),
		--Icon
		IconValue = args.Skill:GetSkillInfo():GetIconImageID(),

		-- Naming replacement args [internal]
		Trigger_Specific_Name = triggerCode,
		Source = primeUIObject.player:GetName(),

		-- Naming replacement args [external]
		SkillName = triggerCode,
		Target = primeUIObject.player:GetName(),
		Name = primeUIObject.player:GetName(),

		["Cooldown"] = args.Skill:GetCooldown(),
		["BaseCooldown"] = args.Skill:GetBaseCooldown(),
		["ResetTime"] = args.Skill:GetResetTime(),
		["Description"] = args.Skill:GetSkillInfo():GetDescription(),
		["SkillName"] = args.Skill:GetSkillInfo():GetName(),
		["Type"] = args.Skill:GetSkillInfo():GetType(),
		["Icon"] = args.Skill:GetSkillInfo():GetIconImageID(),

		["Use"] = args.Use,
		["SkillUseTrigger"] = true,

		Trigger_Time = args.Skill:GetResetTime() - Turbine.Engine.GetGameTime(),
		Trigger_Max_Time = args.Skill:GetCooldown(),
	}
	return eventArgs
end