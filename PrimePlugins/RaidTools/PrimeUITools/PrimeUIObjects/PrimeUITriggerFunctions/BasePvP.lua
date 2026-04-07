PvPBase = abstract_class(Trigger)
function PvPBase:HandleTriggerData(primeUIObject, uiData, triggerFunction, args)
    local value = uiData[""]
    if value and tablelength(value) > 0 then
        for k, v in pairs(value) do
            self:TriggerFunction(v, self:GetArgsData(primeUIObject, args), args, triggerFunction)
        end
    end
end

function PvPBase:TriggerFunction(data, eventArgs, args, triggerFunction)
    for k, v in pairs(data) do
        if (not v.Trigger.Use_Target_Filter_List or HandleTargetListCheck(v.Trigger.Target_Filter_List, eventArgs.Name)) and
		   (not v.Trigger.Use_Source_Filter_List or HandleTargetListCheck(v.Trigger.Source_Filter_List, eventArgs.Source)) then
            triggerFunction(v, eventArgs)
        end
    end
end