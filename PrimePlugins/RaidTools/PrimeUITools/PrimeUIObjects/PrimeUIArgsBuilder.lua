function PrimeUI:BuildArgs(trigger, triggerCode, args)
	if not self.triggerBuilderFunctions then self:BuildArgsBuilderList() end
	if self.triggerBuilderFunctions[trigger] then
		return self.triggerBuilderFunctions[trigger](self, trigger, triggerCode, args)
	else
		return {}
	end
end

function PrimeUI:BuildArgsBuilderList()
	self.triggerBuilderFunctions = nil
	self.triggerBuilderFunctions = {
		["EventTrigger"] = self.BuildEventTriggerArgs,
		["CountEvent"] = self.BuildCountEventTriggerArgs,

		-- Effect self
		["EffectAdded"] = self.BuildEffectAddedArgs,
		["EffectRemoved"] = self.BuildEffectRemovedArgs,

		-- Effect Group
		["EffectAdded_Group"] = self.BuildEffectAddedGroupArgs,

		-- Effect Target
		["EffectAdded_Target"] = self.BuildEffectAddedTargetArgs,

		-- Effect Pet
		["EffectAdded_Pet"] = self.BuildEffectAddedPetArgs,

		-- Skill
		["Skills"] = self.BuildSkillArgs,
		["SkillReady"] = nil,

		-- Environment Chat
		["PartyChat"] = self.BuildPartyChatArgs,
		["SayChat"] = self.BuildSayChatArgs,
		["StandardChat"] = self.BuildStandardChatArgs,

		-- Combat Chat 
		["PlayerHits"] = self.BuildPlayerHitsArgs,
		["PlayerHeal"] = self.BuildPlayerHealArgs,
		["PlayerBenefit"] = self.BuildPlayerBenefitArgs,
		["EnemyHits"] = self.BuildEnemyHitsArgs,
		["CCBreak"] = self.BuildCCBreakArgs,
		["Corruption"] = self.BuildCorruptionArgs,

		-- Enivorment events
		["DefeatEvent"] = self.BuildDefeatEventArgs,

		-- Instance Fights
		["FightStart"] = self.BuildFightStartArgs,
		["FightPhase"] = self.BuildFightPhaseArgs,
		["FightEnd"] = self.BuildFightEndArgs,

		-- Actions
		["Actions"] = self.BuildActionsArgs,

		-- Quests
		["Quest Accepted"] = self.BuildQuestAcceptedsArgs,
		["Quest or Deed Completed"] = self.BuildQuestorDeedCompletedArgs,

		["New Deed"] = self.BuildNewDeeddArgs,

		-- DNF
		["DNF Applied"] = self.BuildDNFAppliedArgs,
		["DNF Removed"] = self.BuildDNFRemovedArgs,
	}
end

function PrimeUI:BuildEventTriggerArgs(trigger, triggerCode, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = self.player:GetName(),
		Source = self.player:GetName(),

		-- Naming replacement args [external]
		Target = self.player:GetName(),
		Name = self.player:GetName(),
	}

	if self.args[triggerCode] and type(self.args[triggerCode]) == "table" then
		for k, v in pairs(self.args[triggerCode]) do
			eventArgs[k] = v
		end
	end

	return eventArgs
end

function PrimeUI:BuildCountEventTriggerArgs(trigger, triggerCode, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = self.player:GetName(),
		Source = self.player:GetName(),

		-- Naming replacement args [external]
		Target = self.player:GetName(),
		Name = self.player:GetName(),
	}

	if self.countArgs and self.countArgs[triggerCode] and type(self.countArgs[triggerCode]) == "table" then
		for k, v in pairs(self.countArgs[triggerCode]) do
			eventArgs[k] = v
		end
	end

	return eventArgs
end

function PrimeUI:BuildEffectAddedArgs(trigger, triggerCode, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),

		-- Naming replacement args [internal]
		Trigger_Specific_Name = self.player:GetName(),
		Source = self.player:GetName(),
		-- Naming replacement args [external]
		Target = self.player:GetName(),
		Name = self.player:GetName(),

		Duration = args:GetDuration(),
		Category = args:GetCategory(),
		Icon = args:GetIcon(),
		IsCurable = args:IsCurable(),
		IsDebuff = args:IsDebuff(),
		IsDispellable = args.IsDispellable and args:IsDispellable(),
		StartTime = args:GetStartTime(),
		Description = args:GetDescription(),
		Effectname = args:GetName(),

		-- Icon
		IconValue = args:GetIcon(),

		-- Time
		Trigger_Time = args:GetDuration() - (Turbine.Engine.GetGameTime() - args:GetStartTime()),
		Trigger_Max_Time = args:GetDuration(),
	}

	return eventArgs
end

function PrimeUI:BuildEffectRemovedArgs(trigger, triggerCode, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = self.player:GetName(),
		Source = self.player:GetName(),
		-- Naming replacement args [external]
		Target = self.player:GetName(),
		Name = self.player:GetName(),

		Duration = args:GetDuration(),
		Category = args:GetCategory(),
		Icon = args:GetIcon(),
		IsCurable = args:IsCurable(),
		IsDebuff = args:IsDebuff(),
		IsDispellable = args.IsDispellable and args:IsDispellable(),
		StartTime = args:GetStartTime(),
		Description = args:GetDescription(),
		Effectname = args:GetName(),

		-- Icon
		IconValue = args:GetIcon(),

		-- Time
		Trigger_Time = args:GetDuration() - (Turbine.Engine.GetGameTime() - args:GetStartTime()),
		Trigger_Max_Time = args:GetDuration(),
	}

	return eventArgs
end

function PrimeUI:BuildEffectAddedGroupArgs(trigger, triggerCode, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = args.name,
		Source = args.name,
		-- Naming replacement args [external]
		EffectName = args.effect.Name,
		Target = args.name,
		Name = args.name,

		-- Icon
		IconValue = args.effect.Icon,

		-- Time
		Trigger_Time = args.effect.Duration - (Turbine.Engine.GetGameTime() - args.effect.StartTime),
		Trigger_Max_Time = args.effect.Duration,
	}

	return eventArgs
end

function PrimeUI:BuildEffectAddedTargetArgs(trigger, triggerCode, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = args.Target,
		Source = args.Target,
		-- Naming replacement args [external]
		EffectName = args.Name,
		Target = args.Target,
		Name = args.Target,

		-- Icon
		IconValue = args.Icon,
		Icon = args.Icon,

		-- Time
		Trigger_Time = args.Duration - (Turbine.Engine.GetGameTime() - args.StartTime),
		Trigger_Max_Time = args.Duration,
	}

	for k, v in pairs(args) do
		eventArgs[k] = v
	end

	return eventArgs
end

function PrimeUI:BuildEffectAddedPetArgs(trigger, triggerCode, args)

	local petName = ""

	local pet = self.player:GetPet()

	if pet then
		petName = pet:GetName()
	end
	
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),

		-- Naming replacement args [internal]
		Trigger_Specific_Name = self.player:GetName(),
		Source = self.player:GetName(),
		-- Naming replacement args [external]
		Target = petName,
		Name = petName,

		Duration = args:GetDuration(),
		Category = args:GetCategory(),
		Icon = args:GetIcon(),
		IsCurable = args:IsCurable(),
		IsDebuff = args:IsDebuff(),
		IsDispellable = args.IsDispellable and args:IsDispellable(),
		StartTime = args:GetStartTime(),
		Description = args:GetDescription(),
		Effectname = args:GetName(),

		-- Icon
		IconValue = args:GetIcon(),

		-- Time
		Trigger_Time = args:GetDuration() - (Turbine.Engine.GetGameTime() - args:GetStartTime()),
		Trigger_Max_Time = args:GetDuration(),
	}

	return eventArgs
end

function PrimeUI:BuildSkillArgs(trigger, triggerCode, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),

		--Icon
		IconValue = args:GetSkillInfo():GetIconImageID(),

		-- Naming replacement args [internal]
		Trigger_Specific_Name = triggerCode,
		Source = self.player:GetName(),

		-- Naming replacement args [external]
		SkillName = triggerCode,
		Target = self.player:GetName(),
		Name = self.player:GetName(),

		["Cooldown"] = args:GetCooldown(),
		["BaseCooldown"] = args:GetBaseCooldown(),
		["ResetTime"] = args:GetResetTime(),
		["Description"] = args:GetSkillInfo():GetDescription(),
		["SkillName"] = args:GetSkillInfo():GetName(),
		["Type"] = args:GetSkillInfo():GetType(),
		["Icon"] = args:GetSkillInfo():GetIconImageID(),

		Trigger_Time = args:GetResetTime() - Turbine.Engine.GetGameTime(),
		Trigger_Max_Time = args:GetCooldown(),
	}
	return eventArgs
end

function PrimeUI:BuildStandardChatArgs(trigger, triggerCode, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = self.player:GetName(),
		Source = self.player:GetName(),
		-- Naming replacement args [external]
		Source = self.player:GetName(),
		Name = self.player:GetName(),
	}
	return eventArgs
end

function PrimeUI:BuildPartyChatArgs(trigger, triggerCode, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = args.Source,
		Source = args.Source or args.Source,
		-- Naming replacement args [external]
		Source = args.Source,
		Name = args.Source,
	}
	return eventArgs
end

function PrimeUI:BuildSayChatArgs(trigger, triggerCode, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = args.Source,
		Source = args.Source or args.Source,
		-- Naming replacement args [external]
		Source = args.Source,
		Name = args.Source,
	}
	return eventArgs
end

function PrimeUI:BuildEnemyHitsArgs(trigger, triggerCode, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = args.Target,
		Source = args.Source or args.Target,
		-- Naming replacement args [external]
		SkillName = args.SkillName,
		Source = args.Source,
		Target = args.Target,
		Name = args.Target,
	}
	return eventArgs
end

function PrimeUI:BuildPlayerHitsArgs(trigger, triggerCode, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = args.Target,
		Source = args.Source or args.Target,
		-- Naming replacement args [external]
		SkillName = args.SkillName,
		Source = args.Source,
		Target = args.Target,
		Name = args.Target,
	}
	return eventArgs
end

function PrimeUI:BuildPlayerHealArgs(trigger, triggerCode, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = args.Target,
		Source = args.Source or args.Target,
		-- Naming replacement args [external]
		SkillName = args.SkillName,
		Source = args.Source,
		Target = args.Target,
		Name = args.Target,
	}
	return eventArgs
end

function PrimeUI:BuildPlayerBenefitArgs(trigger, triggerCode, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = args.Target,
		Source = args.Source or args.Target,
		-- Naming replacement args [external]
		SkillName = args.SkillName,
		Source = args.Source,
		Target = args.Target,
		Name = args.Target,
	}
	return eventArgs
end

function PrimeUI:BuildCCBreakArgs(trigger, triggerCode, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = args.Target,
		Source = args.Culprit,
		-- Naming replacement args [external]
		source = args.Culprit,
		name = args.Target,
		culprit = args.Culprit,
		type = args.Type,
		target = args.Target,
	}
	return eventArgs
end

function PrimeUI:BuildCorruptionArgs(trigger, triggerCode, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = args.EffectName,
		Source = self.player:GetName(),
		-- Naming replacement args [external]
		EffectName = args.EffectName,
		Target = args.Target,
		Name = args.Target,
	}
	return eventArgs
end

function PrimeUI:BuildDefeatEventArgs(trigger, triggerCode, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),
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

function PrimeUI:BuildFightStartArgs(trigger, triggerCode, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = args.Boss_Name,
		Source = args.Source or args.Boss_Name,
		-- Naming replacement args [external]
		Source = args.Boss_Name,
		Tier = args.Boss_Tier,
		Name = args.Boss_Name,
	}
	return eventArgs
end

function PrimeUI:BuildFightPhaseArgs(trigger, triggerCode, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = args.Boss_Name,
		Source = args.Source or args.Boss_Name,
		-- Naming replacement args [external]
		Source = args.Boss_Name,
		Tier = args.Boss_Tier,
		Name = args.Boss_Name,
		Phase = args.Phase,
	}
	return eventArgs
end

function PrimeUI:BuildFightEndArgs(trigger, triggerCode, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = args.Boss_Name,
		Source = args.Source or args.Boss_Name,
		-- Naming replacement args [external]
		Source = args.Boss_Name,
		Tier = args.Boss_Tier,
		Name = args.Boss_Name,
	}
	return eventArgs
end

function PrimeUI:BuildActionsArgs(trigger, triggerCode, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = self.player:GetName(),
		Source = self.player:GetName(),

		-- Naming replacement args [external]

	}
	return eventArgs
end

function PrimeUI:BuildQuestAcceptedsArgs(trigger, triggerCode, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = self.player:GetName(),
		Source = self.player:GetName(),
		
		-- Naming replacement args [external]

	}
	return eventArgs
end

function PrimeUI:BuildQuestorDeedCompletedArgs(trigger, triggerCode, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = self.player:GetName(),
		Source = self.player:GetName(),
		
		-- Naming replacement args [external]

	}
	return eventArgs
end

function PrimeUI:BuildNewDeeddArgs(trigger, triggerCode, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = self.player:GetName(),
		Source = self.player:GetName(),
		
		-- Naming replacement args [external]

	}
	return eventArgs
end

function PrimeUI:BuildDNFAppliedArgs(trigger, triggerCode, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = self.player:GetName(),
		Source = self.player:GetName(),
		
		-- Naming replacement args [external]
		Target = args.Name,
		Trigger_Time = args.Time,


	}
	return eventArgs
end

function PrimeUI:BuildDNFRemovedArgs(trigger, triggerCode, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", trigger, triggerCode),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = self.player:GetName(),
		Source = self.player:GetName(),
		
		-- Naming replacement args [external]
		Target = args.Name,
	}
	return eventArgs
end