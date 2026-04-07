function GetHighlightItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    local highlightTable = {}

    if uiType == "BuffBar2" then
        table.insert(highlightTable, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Change Highlight",
            ["Variable"] = "Use_Highlight",
            ["Value"] = value.Use_Highlight
        })

        table.insert(highlightTable, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Turn Highlight On/Off",
            ["Variable"] = "Highlight_Value",
            ["Value"] = value.Highlight_Value
        })
    else
        table.insert(highlightTable, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Use Highlight",
            ["Variable"] = "Use_Highlight",
            ["Value"] = value.Use_Highlight
        })

            table.insert(highlightTable, {
        ["Type"] = "Enable Checkbox",
        ["Text"] = "Also Highlight When Not Active",
        ["Variable"] = "Highlight_Active_While_Off",
        ["Value"] = value.Highlight_Active_While_Off
    })

    table.insert(highlightTable, {
        ["Type"] = "Label Number Textbox",
        ["Text"] = "Highlight below value",
        ["Variable"] = "Highlight_Value",
        ["Value"] = value.Highlight_Value
    })

    table.insert(highlightTable, {
        ["Type"] = "Enable Checkbox",
        ["Text"] = "Also Highlight When Not Active",
        ["Variable"] = "Highlight_Active_While_Off",
        ["Value"] = value.Highlight_Active_While_Off
    })
    end



    
    
    elementTable["highlightChangeControl"] = OptionsControl(parentControl, width, 0, highlightTable, "Set Highlight", value.Use_Highlight == true)
    listbox:AddItem(elementTable["highlightChangeControl"])
    elementTable["highlightChangeControl"].ValueChanged = function() changeFunction() end
end