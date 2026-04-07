function SetTargetInfoTriggerFunction(sender, uiData, triggerFunction)
    TargetInfoTrigger():SetTriggerFunction(sender, uiData["Target_Info"], triggerFunction, "")
end

TargetInfoTrigger = class(Trigger)
function TargetInfoTrigger:HandleTriggerData(primeUIObject, uiData, triggerFunction, args)
    local value = uiData[""]
    if value then
        self:TriggerFunction(value, self:GetArgsData(primeUIObject, args), args, triggerFunction)
    end
end

function TargetInfoTrigger:TriggerFunction(data, eventArgs, args, triggerFunction)

    for k, v in pairs(data) do
        if (not v.Trigger.Use_Target_Filter_List or HandleTargetListCheck(v.Trigger.Target_Filter_List, eventArgs.Name or "????")) and
           (not v.Trigger.Target_Selected or v.Trigger.Target_Selected and args ~= nil) and
           (not v.Trigger.No_Target_Selected or v.Trigger.No_Target_Selected and args == nil)      then
            triggerFunction(v, eventArgs)
        end
    end
end

function TargetInfoTrigger:SetTriggerFunction(primeUIObject, uiData, triggerFunction, callbackType)
    table.insert(primeUIObject.targetInfoCallbacks, TargetHandlerObject:AddTargetInfoCallback(function(args)
        self:HandleTriggerData(primeUIObject, uiData, triggerFunction, args)
    end))
end

function TargetInfoTrigger:GetArgsData(primeUIObject, args)
	local eventArgs = {
		Trigger_Key = string.format("%s%s", "Target_Info", args and args.Target and tostring(args.Target) or "????"),
		-- Naming replacement args [internal]
	}

    if args ~= nil and type(args) == "table" then
        for k, v in pairs(args) do
            eventArgs[k] = v
        end
    end

	return eventArgs
end