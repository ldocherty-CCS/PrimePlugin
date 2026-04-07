Trigger = abstract_class()
function Trigger:Constructor()

end

function Trigger:SetTriggerFunction(primeUIObject, uiData, triggerFunction, callbackType)
    self:AddTriggerCallback(primeUIObject, callbackType, uiData, function(args)
        self:HandleTriggerData(primeUIObject, uiData, triggerFunction, args)
    end)
end

function Trigger:HandleTriggerData(primeUIObject, uiData, triggerFunction, args)
    ThrowException("HandleTriggerData not implemented")
end

function Trigger:GetArgsData(primeUIObject, args)
    ThrowException("GetArgsData data not implemented")
end

function Trigger:TriggerFunction(data, eventArgs, args, triggerFunction)
    for k, v in pairs(data) do
        triggerFunction(v, eventArgs)
    end
end

function Trigger:AddTriggerCallback(primeUIObject, callbackType, uiData, callback)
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

    local callbackObject = self:GetCallbackObject(primeUIObject, callbackType)
	if callbackObject ~= nil then
		if callbackType == "Event" then
			for k, v in pairs(uiData) do
				local function eventFunction(args)
					if args == nil then
						args = {}
					end

					args.Event_EventType = k
					callback(args)
				end
				_G.EventHandler:GetEvent(PrimePlugins.PrimeCore.Events.EventType[k]):Add(eventFunction)
				if not primeUIObject.eventCallbacks[k] then primeUIObject.eventCallbacks[k] = {} end
				table.insert(primeUIObject.eventCallbacks[k], eventFunction)
			end
		else
			if not primeUIObject.callbacks[callbackType] then primeUIObject.callbacks[callbackType] = {} end
			table.insert(primeUIObject.callbacks[callbackType], AddCallback(callbackObject, callbackType, callback))
		end
	else
		ThrowException("Failed to get callbackobject for [" .. tostring(primeUIObject) .. " - " .. tostring(callbackType) .. " - " .. tostring(callback) .. "]")
	end
end

function Trigger:GetCallbackObject(sender, callbackType)
	if callbackType == "Action" then
		return ActionHandlerObject
	elseif callbackType == "CCBreak" or callbackType == "PlayerDispell" or callbackType == "Defeated" or 
	callbackType == "EnemyCombat" or callbackType == "PartyInfo" or callbackType == "PlayerBenefit" or
	callbackType == "PlayerHeal" or callbackType == "PlayerCombat" or callbackType == "SayInfo" or callbackType == "Standard" or
	callbackType == "QuestAccepted" or callbackType == "QuestOrDeedCompleted" or callbackType == "NewDeed" or callbackType == "StandardInfo" then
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
	elseif callbackType == "Event" then
		return _G.EventHandler
	end
end

function Trigger:PatternMatchFunction(pattern, message)
    local matches = {}
    if pattern and message then
        local index = 1
        for c1, c2, c3, c4, c5 in string.gmatch(message, pattern) do
			index = self:AddToMatches(matches, c1, index)
			index = self:AddToMatches(matches, c2, index)
			index = self:AddToMatches(matches, c3, index)
			index = self:AddToMatches(matches, c4, index)
			index = self:AddToMatches(matches, c5, index)
        end
    end

    return matches
end

function Trigger:AddToMatches(table, value, index)
	if value then
		table[string.format("Match$%s", index)] = value
		table[string.format("$%s", index)] = value
		return index + 1
	end
	return index
end

function Trigger:ApplyPatternMatchData(pattern, match, eventArgs)
    local matches = self:PatternMatchFunction(pattern, match)
    for matchNumber, matchValue in pairs(matches) do
        eventArgs[matchNumber] = matchValue
    end
end