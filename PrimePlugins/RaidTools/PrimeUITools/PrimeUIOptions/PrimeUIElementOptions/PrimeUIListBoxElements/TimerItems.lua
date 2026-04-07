function CreateTimerItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)

    local itemTable = {
        [1] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Start Timer",
            ["Variable"] = "Timer",
            ["Value"] = value.Timer
        },
        [2] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Timer Duration",
            ["Variable"] = "Timer_Duration",
            ["Value"] = value.Timer_Duration
        },
        [3] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Take The Time From The Trigger If Possible",
            ["Variable"] = "Special_Trigger",
            ["Value"] = value.Special_Trigger
        },
    }

    if uiType == "ValueBar2" then
        table.insert(itemTable, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Set New Max",
            ["Variable"] = "Set_New_Max_Time",
            ["Value"] = value.Set_New_Max_Time
        })

        table.insert(itemTable, {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "New Max Time",
            ["Variable"] = "New_Max_Time",
            ["Value"] = value.New_Max_Time
        })

        table.insert(itemTable, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Get Max time from duration",
            ["Variable"] = "Max_From_Timer",
            ["Value"] = value.Max_From_Timer
        })
    end

    table.insert(itemTable, {
        ["Type"] = "Enable Checkbox",
        ["Text"] = "Use tier as time",
        ["Variable"] = "Use_Tier_As_Time",
        ["Value"] = value.Use_Tier_As_Time
    })

    if uiType == "Circle Timer" then
        table.insert(itemTable, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Clockwise (Full to empty)",
            ["Variable"] = "Clockwise_Timer",
            ["Value"] = value.Clockwise_Timer
        })
    end

    elementTable["startTimerControl"] = OptionsControl(parentControl, width, 0, itemTable, "Start", overrideVisible or value.Timer == true)
    listbox:AddItem(elementTable["startTimerControl"])
    elementTable["startTimerControl"].ValueChanged = function() changeFunction() end
end

function CreateTimerTextItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    elementTable["timerTextControl"] = OptionsControl(parentControl, width, 0, {
        [1] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Set/Change Text",
            ["Variable"] = "Change_Text",
            ["Value"] = value.Change_Text
        },
        [2] = {
            ["Type"] = "Label String Textbox",
            ["Text"] = "Timer Text",
            ["Variable"] = "Text",
            ["Value"] = value.Text or value.New_Text -- New_Text to catch old valuebar2
        },
    }, "Text", overrideVisible or value.Change_Text == true)
    listbox:AddItem(elementTable["timerTextControl"])
    elementTable["timerTextControl"].ValueChanged = function() changeFunction() end
end

function GetTimerColourItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    elementTable["timerChangeColourControl"] = OptionsControl(parentControl, width, 0, {
        [1] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Change Colour",
            ["Variable"] = "Change_Colour",
            ["Value"] = value.Change_Colour
        },
        [2] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Opacity [0-1]",
            ["Variable"] = "Alpha",
            ["Value"] = value.Alpha
        },
        [3] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Red [0-255]",
            ["Variable"] = "Red",
            ["Value"] = value.Red
        },
        [4] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Green [0-255]",
            ["Variable"] = "Green",
            ["Value"] = value.Green
        },
        [5] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Blue [0-255]",
            ["Variable"] = "Blue",
            ["Value"] = value.Blue
        },
    }, "Change Bar Colour", value.Change_Colour == true)
    listbox:AddItem(elementTable["timerChangeColourControl"])
    elementTable["timerChangeColourControl"].ValueChanged = function() changeFunction() end
end