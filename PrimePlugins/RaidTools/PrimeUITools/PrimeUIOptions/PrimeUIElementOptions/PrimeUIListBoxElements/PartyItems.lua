function GetPartyHighlightItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    local iconOptions = {
        [1] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Turn Highlight On",
            ["Variable"] = "Highlight_On",
            ["Value"] = value.Highlight_On
        },
        [2] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Use Timer for Highlight",
            ["Variable"] = "Highlight_On_Timer",
            ["Value"] = value.Highlight_On_Timer
        },
        [3] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Highlight Timer",
            ["Variable"] = "Highlight_Timer",
            ["Value"] = value.Highlight_Timer
        },
        [4] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Take Time From Trigger (Takes Priority)",
            ["Variable"] = "Highlight_Time_From_Trigger",
            ["Value"] = value.Highlight_Time_From_Trigger
        },
        [5] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Highlight Off",
            ["Variable"] = "Highlight_Off",
            ["Value"] = value.Highlight_Off
        },
    }

    elementTable["partyItemHighlightControl"] = OptionsControl(parentControl, width, 0, iconOptions, "Party Highlight Options", overrideVisible)
    listbox:AddItem(elementTable["partyItemHighlightControl"])
    elementTable["partyItemHighlightControl"].ValueChanged = function() changeFunction() end
end

function GetPartyIconItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    local iconOptions = {
        [1] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Change Icon",
            ["Variable"] = "Change_Icon_Status",
            ["Value"] = value.Change_Icon_Status
        },
        [2] = {
            ["Type"] = "Dropdown",
            ["Text"] = value.Icon_Type and tostring(value.Icon_Type) or "Checkmark",
            ["Variable"] = "Icon_Type",
            ["Items"] = {
                ["Checkmark"] = "Checkmark",
                ["Undecided"] = "Undecided",
                ["Ready"] = "Ready",
                ["Not_Ready"] = "Not_Ready",
            }
        },
        [3] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Remove Icon",
            ["Variable"] = "Icon_Off",
            ["Value"] = value.Icon_Off
        },
    }

    elementTable["partyItemIconControl"] = OptionsControl(parentControl, width, 0, iconOptions, "Party Icon Options", overrideVisible)
    listbox:AddItem(elementTable["partyItemIconControl"])
    elementTable["partyItemIconControl"].ValueChanged = function() changeFunction() end
end

function GetPartyBoxTimerItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    local iconOptions = {
        [1] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Start Box Timer",
            ["Variable"] = "Start_Box_Timer",
            ["Value"] = value.Start_Box_Timer
        },
        [2] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Box Timer",
            ["Variable"] = "Box_Timer_Time",
            ["Value"] = value.Box_Timer_Time
        },
        [3] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Take Time From Trigger (Takes Priority)",
            ["Variable"] = "Box_Timer_Time_From_Trigger",
            ["Value"] = value.Box_Timer_Time_From_Trigger
        },
        [4] = {
            ["Type"] = "Dropdown",
            ["Text"] = value.Box_Timer_Position and tostring(value.Box_Timer_Position) or "Top Right",
            ["Variable"] = "Box_Timer_Position",
            ["Items"] = {
                ["Top Right"] = "Top Right",
                ["Top Left"] = "Top Left",
                ["Bottom Right"] = "Bottom Right",
                ["Bottom Left"] = "Bottom Left",
            }
        },
    }

    elementTable["partyItemBoxTimerControl"] = OptionsControl(parentControl, width, 0, iconOptions, "Party Box Timer Options", overrideVisible)
    listbox:AddItem(elementTable["partyItemBoxTimerControl"])
    elementTable["partyItemBoxTimerControl"].ValueChanged = function() changeFunction() end
end