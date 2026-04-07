function GetKeyTriggerItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    local triggerItemList = {}

    if string.find(triggerType, "Effect") then
        table.insert(triggerItemList, {
            ["Type"] = "Effect Label String Textbox",
            ["Text"] = "Trigger Key",
            ["Variable"] = "Trigger_Key",
            ["Value"] = value.Trigger_Key or value.Trigger_Code -- Trigger_Code to catch old valuebar2
        })
    elseif string.find(triggerType, "Skill") then
        table.insert(triggerItemList, {
            ["Type"] = "Skill Label String Textbox",
            ["Text"] = "Trigger Key",
            ["Variable"] = "Trigger_Key",
            ["Value"] = value.Trigger_Key
        })
    else
        table.insert(triggerItemList, {
            ["Type"] = "Label String Textbox",
            ["Text"] = "Trigger Key",
            ["Variable"] = "Trigger_Key",
            ["Value"] = value.Trigger_Key
        })
    end

    elementTable["triggerKeyLabel"] = OptionsControl(parentControl, width, 0, triggerItemList, "Trigger Key", true)
    listbox:AddItem(elementTable["triggerKeyLabel"])
    elementTable["triggerKeyLabel"].ValueChanged = function() changeFunction() end
end