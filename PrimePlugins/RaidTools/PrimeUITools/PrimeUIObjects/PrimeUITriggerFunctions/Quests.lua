function SetQuestAcceptedTriggerFunction(sender, uiData, triggerFunction)
    QuestTrigger():SetTriggerFunction(sender, uiData["Quest Accepted"], triggerFunction, "QuestAccepted")
end

function SetQuestCompletedTriggerFunction(sender, uiData, triggerFunction)
    QuestTrigger():SetTriggerFunction(sender, uiData["Quest or Deed Completed"], triggerFunction, "QuestOrDeedCompleted")
end

function SetNewDeedTriggerFunction(sender, uiData, triggerFunction)
    QuestTrigger():SetTriggerFunction(sender, uiData["New Deed"], triggerFunction, "NewDeed")
end

--TODO progress

QuestTrigger = final_class(Trigger)
function QuestTrigger:HandleTriggerData(primeUIObject, uiData, triggerFunction, args)
    local value = uiData[args.Name]
    if value and tablelength(value) > 0 then
        self:TriggerFunction(value, self:GetArgsData(primeUIObject, args), args, triggerFunction)
    end
end

function QuestTrigger:GetArgsData(primeUIObject, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", "Quest", args.Name),
		-- Naming replacement args [internal]
		Trigger_Specific_Name = primeUIObject.player:GetName(),
		Source = primeUIObject.player:GetName(),
		
		-- Naming replacement args [external]

	}
	return eventArgs
end