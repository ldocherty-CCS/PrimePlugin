function GetTimerIconGroupItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    local iconOptions = {}

    table.insert(iconOptions, {
        ["Type"] = "Label Number Textbox",
        ["Text"] = "Label Timer",
        ["Variable"] = "Time",
        ["Value"] = value.Time
    })

    table.insert(iconOptions, {
        ["Type"] = "Icon Input",
        ["Text"] = "Icon",
        ["Variable"] = "Icon",
        ["Value"] = value.Icon
    })

    table.insert(iconOptions, {
        ["Type"] = "Label String Textbox",
        ["Text"] = "Variable Name (Treat all icons with this variable name as one)",
        ["Variable"] = "Variable_Name",
        ["Value"] = value.Variable_Name
    })

    table.insert(iconOptions, {
        ["Type"] = "Label String Textbox",
        ["Text"] = "Text shown on the label",
        ["Variable"] = "Text",
        ["Value"] = value.Text
    })

    table.insert(iconOptions, {
        ["Type"] = "Enable Checkbox",
        ["Text"] = "Invisible while the label is active (there is a timer running)",
        ["Variable"] = "Invisible_While_Active",
        ["Value"] = value.Invisible_While_Active
    })

    table.insert(iconOptions, {
        ["Type"] = "Enable Checkbox",
        ["Text"] = "Invisible while the label is inactive (there is no timer running)",
        ["Variable"] = "Invisible_While_Not_Active",
        ["Value"] = value.Invisible_While_Not_Active
    })

    table.insert(iconOptions, {
        ["Type"] = "Label Number Textbox",
        ["Text"] = "Sort Order",
        ["Variable"] = "Sort_Order",
        ["Value"] = value.Sort_Order
    })

    elementTable["timerIconGroupControl"] = OptionsControl(parentControl, width, 0, iconOptions, "Party Highlight Options", overrideVisible)
    listbox:AddItem(elementTable["timerIconGroupControl"])
    elementTable["timerIconGroupControl"].ValueChanged = function() changeFunction() end
end