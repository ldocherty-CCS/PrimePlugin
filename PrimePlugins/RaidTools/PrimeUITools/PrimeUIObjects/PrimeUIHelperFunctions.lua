function ConstructTriggerTable(data)
    local triggers = PrimeUITriggerFunctions.GetEmptyTriggerTable()
    local triggerIndex = 0
    if data.Triggers or data.Timer_Icon_Triggers then
        for _, trigger in pairs(data.Triggers or data.Timer_Icon_Triggers) do
            if triggers[trigger.Trigger_Type] then
                local triggerKey = trigger.Trigger_Type == "Event" and trigger.Event_Trigger_Type or trigger.Trigger_Key or trigger.Trigger_Code
                if not triggers[trigger.Trigger_Type][triggerKey] then triggers[trigger.Trigger_Type][triggerKey] = {} end
                table.insert(triggers[trigger.Trigger_Type][triggerKey], {["Trigger"] = trigger, ["Trigger_ID"] = triggerIndex})
                triggerIndex = triggerIndex + 1
            end
        end
    else
        for key, value in pairs(data) do
            if triggers[key] then
                for trigger_key, trigger_data in pairs(value) do
                    if not triggers[key][trigger_key] then triggers[key][trigger_key] = {} end
                    table.insert(triggers[key][trigger_key], {["Trigger"] = trigger_data, ["Trigger_ID"] = triggerIndex})
                    triggerIndex = triggerIndex + 1
                end
            end
        end
    end
    return triggers
end

function AddCallbackToObject(object, callbackType, callbackFunction, addition)
    if not object.callbacks[callbackType] then object.callbacks[callbackType] = {} end
    local callbackObject = PrimeUITools.PrimeUIObjects.PrimeUITriggerFunctions.Trigger.GetCallbackObject(nil, object, callbackType)
    if callbackObject ~= nil then
        local callback = AddCallback(callbackObject, callbackType, callbackFunction)
        table.insert(object.callbacks[callbackType], callback)
    end
end