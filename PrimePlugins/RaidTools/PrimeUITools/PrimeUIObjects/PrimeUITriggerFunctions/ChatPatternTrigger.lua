ChatPatternTrigger = abstract_class(Trigger)
function ChatPatternTrigger:HandleTriggerData(primeUIObject, uiData, triggerFunction, args)
    if args and args.Message then
        for pattern, triggerInfo in pairs(uiData) do
            local value = string.match(args.Message, pattern)
            if value then
                local eventArgs = self:GetArgsData(primeUIObject, args)

                self:ApplyPatternMatchData(pattern, args.Message, eventArgs)

                self:TriggerFunction(triggerInfo, eventArgs, args, triggerFunction)
            else
                if args.Message == pattern then
                    self:TriggerFunction(triggerInfo, self:GetArgsData(primeUIObject, args), args, triggerFunction)
                end
            end

        end
    end
end

function ChatPatternTrigger:TriggerFunction(data, eventArgs, args, triggerFunction)
    for k, v in pairs(data) do
        if (not v.Trigger.Use_Target_Filter_List or HandleTargetListCheck(v.Trigger.Target_Filter_List, eventArgs.Target)) and
		   (not v.Trigger.Use_Source_Filter_List or HandleTargetListCheck(v.Trigger.Source_Filter_List, eventArgs.Source)) then
            triggerFunction(v, eventArgs)
        end
    end
end


