function GetEventItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    local triggerItemList = {}

    table.insert(triggerItemList, {
        ["Type"] = "Label",
        ["Text"] = "Event Type",
        ["Variable"] = "Event_Type_Label",
    })

    table.insert(triggerItemList, {
        ["Type"] = "Dropdown",
        ["Text"] = value.Event_Trigger_Type or "Undefined",
        ["Variable"] = "Event_Trigger_Type",
        ["Value"] = value.Event_Trigger_Type,
        ["Items"] = _G.enum_values(PrimePlugins.PrimeCore.Events.EventType) or {}
    })

    elementTable["eventitemskeyslabel"] = OptionsControl(parentControl, width, 0, triggerItemList, "", true)
    listbox:AddItem(elementTable["eventitemskeyslabel"])
    elementTable["eventitemskeyslabel"].ValueChanged = function() changeFunction() end
end