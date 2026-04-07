SourceTargetFilterTrigger = abstract_class(Trigger)
function SourceTargetFilterTrigger:TriggerFunction(data, eventArgs, args, triggerFunction)
    for k, v in pairs(data) do
        if not v.Trigger.Use_Target_Filter_List or HandleTargetListCheck(v.Trigger.Target_Filter_List, args.Target) and
        not v.Trigger.Use_Source_Filter_List or HandleTargetListCheck(v.Trigger.Source_Filter_List, args.Source) then
            triggerFunction(v, eventArgs)
        end
    end
end