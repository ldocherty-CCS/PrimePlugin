function GetCounterItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    elementTable["CounterChangeControl"] = OptionsControl(parentControl, width, 0, {
        [1] = {
            ["Type"] = "Label String Textbox",
            ["Text"] = "Counter Text",
            ["Variable"] = "Counter_Text",
            ["Value"] = value.Counter_Text
        },
        [2] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Start Count",
            ["Variable"] = "StartCount",
            ["Value"] = value.StartCount  or 0
        },
        [3] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Minimal Visibility",
            ["Variable"] = "MinVis",
            ["Value"] = value.MinVis  or 0
        },
        [4] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Maximum Visibility",
            ["Variable"] = "MaxVis",
            ["Value"] = value.MaxVis  or 99
        },
        [5] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Number Change Per Trigger",
            ["Variable"] = "Number",
            ["Value"] = value.Number or 1
        },
        [6] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Decrement",
            ["Variable"] = "Decrement",
            ["Value"] = value.Decrement
        },
        [7] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Use Time For Trigger (The Time This Trigger Is Counted Before Removing) (Condition name required!)",
            ["Variable"] = "Use_Time_From_Trigger",
            ["Value"] = value.Use_Time_From_Trigger
        },
        [8] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Time This Is Counted",
            ["Variable"] = "Time",
            ["Value"] = value.Time 
        },
        [9] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Use Time From Trigger (If Possible)",
            ["Variable"] = "Time_From_Trigger",
            ["Value"] = value.Time_From_Trigger
        },
        [10] = {
            ["Type"] = "Label String Textbox",
            ["Text"] = "Condition Name",
            ["Variable"] = "Condition_Name",
            ["Value"] = value.Condition_Name 
        }, 
    }, "Counter Setup", true)
    listbox:AddItem(elementTable["CounterChangeControl"])
    elementTable["CounterChangeControl"].ValueChanged = function() changeFunction() end
end

function GetCounterGroupItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    local itemTable = {}

    table.insert(itemTable, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Create Counter",
            ["Variable"] = "Counter",
            ["Value"] = value.Counter
        })

    table.insert(itemTable, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Change Count",
            ["Variable"] = "Change_Count",
            ["Value"] = value.Change_Count
        })

    table.insert(itemTable, {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Change Value",
            ["Variable"] = "Change_Count_Number",
            ["Value"] = value.Change_Count_Number
        })

    table.insert(itemTable, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Set Count",
            ["Variable"] = "Set_Count",
            ["Value"] = value.Set_Count
        })

    table.insert(itemTable, {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Set Count Value",
            ["Variable"] = "Set_Count_Number",
            ["Value"] = value.Set_Count_Number
        })

    table.insert(itemTable, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Set Max Count (visual only)",
            ["Variable"] = "Set_Max",
            ["Value"] = value.Set_Max
        })

    table.insert(itemTable, {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Set Max Value",
            ["Variable"] = "Set_Max_Number",
            ["Value"] = value.Set_Max_Number
        })
    elementTable["CounterChangeControl"] = OptionsControl(parentControl, width, 0, itemTable, "Counter Setup", true)
    listbox:AddItem(elementTable["CounterChangeControl"])
    elementTable["CounterChangeControl"].ValueChanged = function() changeFunction() end
end