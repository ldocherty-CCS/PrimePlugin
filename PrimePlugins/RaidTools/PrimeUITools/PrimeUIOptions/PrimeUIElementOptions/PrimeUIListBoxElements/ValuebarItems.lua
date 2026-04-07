function GetValuebarItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    local valuebarItemList = {}

    table.insert(valuebarItemList, {
        ["Type"] = "Enable Checkbox",
        ["Text"] = "Set Valuebar Visible",
        ["Variable"] = "Set_Visible",
        ["Value"] = value.Set_Visible
    })

    table.insert(valuebarItemList, {
        ["Type"] = "Enable Checkbox",
        ["Text"] = "Set Valuebar Invisible",
        ["Variable"] = "Set_Invisible",
        ["Value"] = value.Set_Invisible
    })

    elementTable["valuebareventlabel"] = OptionsControl(parentControl, width, 0, valuebarItemList, "Valuebar Options", true)
    listbox:AddItem(elementTable["valuebareventlabel"])
    elementTable["valuebareventlabel"].ValueChanged = function() changeFunction() end
end