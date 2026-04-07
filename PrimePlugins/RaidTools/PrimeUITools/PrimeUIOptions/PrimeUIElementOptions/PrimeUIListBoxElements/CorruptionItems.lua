function GetCorruptionItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    elementTable["CorruptionChangeControl"] = OptionsControl(parentControl, width, 0, {
        [1] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Allow Any Corruption",
            ["Variable"] = "Use_Any_Corruption",
            ["Value"] = value.Use_Any_Corruption
        },
        [2] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Only allow Specific Corruptions (Multiple possible separate with a \";\") | Accepts String Matching",
            ["Variable"] = "Use_Specific_Corruption",
            ["Value"] = value.Use_Specific_Corruption
        },
        [3] = {
            ["Type"] = "Label String Textbox",
            ["Text"] = "Corruption Names",
            ["Variable"] = "Corruption_Names",
            ["Value"] = value.Corruption_Names
        },
    }, "CorruptionControlItems", true)
    listbox:AddItem(elementTable["CorruptionChangeControl"])
    elementTable["CorruptionChangeControl"].ValueChanged = function() changeFunction() end
end