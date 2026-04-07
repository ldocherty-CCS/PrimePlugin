ChatHitTrigger = abstract_class(Trigger)
function ChatHitTrigger:HandleTriggerData(primeUIObject, uiData, triggerFunction, args)
    local value = uiData[args.SkillName]
    if value then
        self:TriggerFunction(value, self:GetArgsData(primeUIObject, args), args, triggerFunction)
    end
end

function ChatHitTrigger:TriggerFunction(data, eventArgs, args, triggerFunction)
    for k, v in pairs(data) do
        if 
        (v.Trigger.Only_Trigger_On_Critical and args.Critical or not v.Trigger.Only_Trigger_On_Critical) and
        (v.Trigger.Only_Trigger_On_Devastating and args.Devastating or not v.Trigger.Only_Trigger_On_Devastating) and
        (not v.Trigger.Use_Target_Filter_List or HandleTargetListCheck(v.Trigger.Target_Filter_List, eventArgs.Target)) and
		   (not v.Trigger.Use_Source_Filter_List or HandleTargetListCheck(v.Trigger.Source_Filter_List, eventArgs.Source)) then
            triggerFunction(v, eventArgs)
        end
    end
end

ChatHitResistableTrigger = abstract_class(ChatHitTrigger)
function ChatHitResistableTrigger:TriggerFunction(data, eventArgs, args, triggerFunction)
    for k, v in pairs(data) do
        if 
            (not (args.Failed and not v.Trigger.Also_Trigger_On_Resist)) and
            (not (not args.Failed and v.Trigger.Only_Trigger_On_Resist)) and
            (v.Trigger.Only_Trigger_On_Critical and args.Critical or not v.Trigger.Only_Trigger_On_Critical) and
            (v.Trigger.Only_Trigger_On_Devastating and args.Devastating or not v.Trigger.Only_Trigger_On_Devastating) and
            (not v.Trigger.Use_Target_Filter_List or HandleTargetListCheck(v.Trigger.Target_Filter_List, eventArgs.Target or args.Target)) and
		   (not v.Trigger.Use_Source_Filter_List or HandleTargetListCheck(v.Trigger.Source_Filter_List, eventArgs.Source or args.Source)) then
            triggerFunction(v, eventArgs, triggerFunction)
        end
    end
end
