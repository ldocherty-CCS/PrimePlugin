function GetEventKeywordItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    local triggerItemList = {}

    table.insert(triggerItemList, {
        ["Type"] = "Label String Textbox",
        ["Text"] = "Events to Fire",
        ["Variable"] = "Event",
        ["Value"] = value.Event
    })

    table.insert(triggerItemList, {
        ["Type"] = "Enable Checkbox",
        ["Text"] = "Cancel All Delayed Events",
        ["Variable"] = "Cancel_Delayed_Events",
        ["Value"] = value.Cancel_Delayed_Events
    })

    table.insert(triggerItemList, {
        ["Type"] = "Enable Checkbox",
        ["Text"] = "Disable This Trigger After This Trigger Fires",
        ["Variable"] = "Disable_Trigger",
        ["Value"] = value.Disable_Trigger
    })

    table.insert(triggerItemList, {
        ["Type"] = "Label Number Textbox",
        ["Text"] = "Disable This Trigger Time",
        ["Variable"] = "Disable_Trigger_Time",
        ["Value"] = value.Disable_Trigger_Time
    })

    table.insert(triggerItemList, {
        ["Type"] = "Enable Checkbox",
        ["Text"] = "Disable ALL Triggers After This Trigger Fires",
        ["Variable"] = "Disable_All_Trigger",
        ["Value"] = value.Disable_All_Trigger
    })

    table.insert(triggerItemList, {
        ["Type"] = "Label Number Textbox",
        ["Text"] = "Disable All Trigger Time",
        ["Variable"] = "Disable_All_Trigger_Time",
        ["Value"] = value.Disable_All_Trigger_Time
    })

    elementTable["eventKeywordEventsLabel"] = OptionsControl(parentControl, width, 0, triggerItemList, "Actions", true)
    listbox:AddItem(elementTable["eventKeywordEventsLabel"])
    elementTable["eventKeywordEventsLabel"].ValueChanged = function() changeFunction() end
end