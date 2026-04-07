function HandleTargetListCheck(targetList, targetName)
	return FindMatchInMultiString(targetList, targetName, ",")
end

function FindMatchInMultiString(longString, key, separator)
	if not longString or not key or not separator then return false end

	for filterName in string.gmatch(longString, string.format("[^%s]+", separator)) do
		if string.match(key, filterName) or key == filterName then
			return true
		end
	end

	return false
end

function AddTriggerCallback(sender, callbackType, uiData, callback)
	if not sender.callbacks[callbackType] then sender.callbacks[callbackType] = {} end

	if callbackType == "EffectAdded" then
		
		local player = Turbine.Gameplay.LocalPlayer.GetInstance()
		for i = 1, player:GetEffects():GetCount() do
			callback(player:GetEffects():Get(i))
		end
	end

	if callbackType == "DNFApplication" then
		for name, time in pairs(rezTracker:GetDNFInfo()) do
			local args = {
				["Name"] = name,
				["Time"] = time - Turbine.Engine.GetGameTime(),
			}
			callback(args)
		end
	end

	table.insert(sender.callbacks[callbackType], AddCallback(GetCallbackObject(sender, callbackType), callbackType, callback))
end

function GetCallbackObject(sender, callbackType)
	if callbackType == "Action" then
		return ActionHandlerObject
	elseif callbackType == "CCBreak" or callbackType == "PlayerDispell" or callbackType == "Defeated" or 
	callbackType == "EnemyCombat" or callbackType == "PartyInfo" or callbackType == "PlayerBenefit" or
	callbackType == "PlayerHeal" or callbackType == "PlayerCombat" or callbackType == "SayInfo" or callbackType == "Standard" or
	callbackType == "QuestAccepted" or callbackType == "QuestOrDeedCompleted" or callbackType == "NewDeed" then
		return ChatEventHandler
	elseif callbackType == "CounterTrigger" or callbackType  == "EventTrigger" then
		return sender
	elseif callbackType == "EffectAdded" or callbackType == "EffectRemoved" then
		return PlayerEffectsHandler
	elseif  callbackType == "EffectAddedPet" then
		return PlayerHandlerObject
	elseif callbackType == "FightEventEnd" or callbackType == "FightEventPhase" or callbackType == "FightEventStart" then
		return InstanceController
	elseif callbackType == "DNFApplication" then
		return rezTracker
	elseif callbackType == "KB" then
		return PvPHandlerObject
	end
end

function GetEmptyTriggerTable()
    return {
		-- Events
		["EventTrigger"] = {},
		["CountEvent"] = {},
		["Event"] = {},

		-- Effect self
		["Effects"] = {},
		["EffectAdded"] = {},
		["EffectRemoved"] = {},

		-- Effect Group
		["EffectAdded_Group"] = {},

		-- Effect Target
		["EffectAdded_Target"] = {},

		["Target_Info"] = {},

		-- Pet
		["EffectAdded_Pet"] = {},

		-- Skill
		["Skills"] = {},
		["SkillReady"] = {},

		-- Environment Chat
		["PartyChat"] = {},
		["SayChat"] = {},
		["StandardChat"] = {},

		-- Combat Chat 
		["PlayerHits"] = {},
		["PlayerHeal"] = {},
		["PlayerBenefit"] = {},
		["EnemyHits"] = {},
		["CCBreak"] = {},

		-- Enivorment events
		["DefeatEvent"] = {},

		-- Instance Fights
		["FightStart"] = {},
		["FightPhase"] = {},
		["FightEnd"] = {},
	}

end

function PatternMatchFunction(pattern, message)
    local matches = {}
    if pattern and message then
        local index = 1
        for capture in string.gmatch(message, pattern) do
            matches[string.format("Match$%s", index)] = capture
			matches[string.format("$%s", index)] = capture
            index = index + 1
        end
    end

    return matches
end