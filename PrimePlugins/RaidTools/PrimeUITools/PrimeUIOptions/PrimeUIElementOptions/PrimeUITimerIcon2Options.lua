function GenerateTimerIcon2Options(valuebar, optionsHeight, width)
    valuebar.TriggerBox = OptionsControl(valuebar.optionsControl, width - 20, optionsHeight, {
        [1] = {
            ["Type"] = "Label String Textbox",
            ["Text"] = "Trigger Name",
            ["Variable"] = "Trigger_Code",
        },
    }, nil, nil)

    optionsHeight = optionsHeight + valuebar.TriggerBox:GetHeight() + 5

    valuebar.DurationBox = OptionsControl(valuebar.optionsControl, width - 20, optionsHeight, {
        [1] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Start Timer",
            ["Variable"] = "Timer",
        },
        [2] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Timer Duration",
            ["Variable"] = "Timer_Duration",
        },
        [3] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "From Trigger",
            ["Variable"] = "Special_Trigger",
        },
    }, "Timer Trigger", false)

    optionsHeight = optionsHeight + valuebar.DurationBox:GetHeight() + 5

    valuebar.ScaleBox = OptionsControl(valuebar.optionsControl, width - 20, optionsHeight, {
        [1] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Change Scale",
            ["Variable"] = "Change_Scale",
        },
        [2] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Scale",
            ["Variable"] = "Change_Scale_Number",
        }
    }, "Set Scale", false)

    optionsHeight = optionsHeight + valuebar.ScaleBox:GetHeight() + 5

    valuebar.ChangingScaleBox = OptionsControl(valuebar.optionsControl, width - 20, optionsHeight, {
        [1] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Change Scale Over Duration",
            ["Variable"] = "Change_Scale_Duration",
        },
        [2] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Scale Start",
            ["Variable"] = "Change_Scale_Number_Start",
        },
        [3] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Scale End",
            ["Variable"] = "Change_Scale_Number_End",
        }
    }, "Scale Over Duration", false)

    optionsHeight = optionsHeight + valuebar.ChangingScaleBox:GetHeight() + 5

    valuebar.SetOpacityOptions = OptionsControl(valuebar.optionsControl, width - 20, optionsHeight, {
        [1] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Set Opacity",
            ["Variable"] = "Set_Opacity",
        },
        [2] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Opacity",
            ["Variable"] = "Set_Opacity_Number",
        }
    }, "Set Opacity", false)

    optionsHeight = optionsHeight + valuebar.SetOpacityOptions:GetHeight() + 5

    valuebar.ChangeOpacityOptions = OptionsControl(valuebar.optionsControl, width - 20, optionsHeight, {
        [1] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Change Opacity Over Duration",
            ["Variable"] = "Change_Opacity",
        },
        [2] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Start Opacity",
            ["Variable"] = "Start_Opacity",
        },
        [3] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "End Opacity",
            ["Variable"] = "End_Opacity",
        }
    }, "Change Opacity Over Time", false)

    optionsHeight = optionsHeight + valuebar.ChangeOpacityOptions:GetHeight() + 5

    valuebar.ChangeText = OptionsControl(valuebar.optionsControl, width - 20, optionsHeight, {
        [1] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Change Text",
            ["Variable"] = "Change_Text",
        },
        [2] = {
            ["Type"] = "Label String Textbox",
            ["Text"] = "Text",
            ["Variable"] = "New_Text",
        }
    }, "Change Text", false)

    optionsHeight = optionsHeight + valuebar.ChangeText:GetHeight() + 5
    
    valuebar.ChangeRotation = OptionsControl(valuebar.optionsControl, width - 20, optionsHeight, {
        [1] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Rotate",
            ["Variable"] = "Rotate",
        },
        [2] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Rotation Per Second",
            ["Variable"] = "Rotation_Per_Second",
        }
    }, "Rotation Degrees Per Second", false)

    optionsHeight = optionsHeight + valuebar.ChangeRotation:GetHeight() + 5

    valuebar.ChangeWiggle = OptionsControl(valuebar.optionsControl, width - 20, optionsHeight, {
        [1] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Change Wiggle State",
            ["Variable"] = "Wiggle",
        },
        [2] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Start Wiggle",
            ["Variable"] = "Start_Wiggle",
        },
        [3] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "End Wiggle",
            ["Variable"] = "End_Wiggle",
        }
    }, "Change Wiggle State", false)

    optionsHeight = optionsHeight + valuebar.ChangeWiggle:GetHeight() + 5

    valuebar.optionsControl.Format = function()
        local formatOptionsHeight = 10
        valuebar.TriggerBox:SetPosition(10, formatOptionsHeight)
        formatOptionsHeight = formatOptionsHeight + valuebar.TriggerBox:GetHeight() + 5
        valuebar.DurationBox:SetPosition(10, formatOptionsHeight)
        formatOptionsHeight = formatOptionsHeight + valuebar.DurationBox:GetHeight() + 5
        valuebar.ScaleBox:SetPosition(10, formatOptionsHeight)
        formatOptionsHeight = formatOptionsHeight + valuebar.ScaleBox:GetHeight() + 5
        valuebar.ChangingScaleBox:SetPosition(10, formatOptionsHeight)
        formatOptionsHeight = formatOptionsHeight + valuebar.ChangingScaleBox:GetHeight() + 5
        valuebar.SetOpacityOptions:SetPosition(10, formatOptionsHeight)
        formatOptionsHeight = formatOptionsHeight + valuebar.SetOpacityOptions:GetHeight() + 5
        valuebar.ChangeOpacityOptions:SetPosition(10, formatOptionsHeight)
        formatOptionsHeight = formatOptionsHeight + valuebar.ChangeOpacityOptions:GetHeight() + 5
        valuebar.ChangeText:SetPosition(10, formatOptionsHeight)
        formatOptionsHeight = formatOptionsHeight + valuebar.ChangeText:GetHeight() + 5
        valuebar.ChangeRotation:SetPosition(10, formatOptionsHeight)
        formatOptionsHeight = formatOptionsHeight + valuebar.ChangeRotation:GetHeight() + 5
        valuebar.ChangeWiggle:SetPosition(10, formatOptionsHeight)
        formatOptionsHeight = formatOptionsHeight + valuebar.ChangeWiggle:GetHeight() + 5
        valuebar:Format(formatOptionsHeight)
    end

    return optionsHeight
end

function AddButtonFunctionTimerIcon2(valuebar, width, triggerType, UIType, func)
    local trigger_result = valuebar.TriggerBox:GetValues()
    local timer_result = valuebar.DurationBox:GetValues()
    local scale_change_result = valuebar.ScaleBox:GetValues()
    local changing_scale_change_result = valuebar.ChangingScaleBox:GetValues()
    local set_opacity_result = valuebar.SetOpacityOptions:GetValues()
    local change_opacity_result = valuebar.ChangeOpacityOptions:GetValues()
    local change_text_result = valuebar.ChangeText:GetValues()
    local change_wiggle_result = valuebar.ChangeWiggle:GetValues()


    local triggerEntry = {
        ["Trigger_Code"] = trigger_result.Trigger_Code,

        ["Timer"] = timer_result.Timer,
        ["Timer_Duration"] = timer_result.Timer_Duration,
        ["Special_Trigger"] = timer_result.Special_Trigger,

        ["Change_Scale"] = scale_change_result.Change_Scale,
        ["Change_Scale_Number"] = scale_change_result.Change_Scale_Number,

        ["Change_Scale_Duration"] = changing_scale_change_result.Change_Scale_Duration,
        ["Change_Scale_Number_Start"] = changing_scale_change_result.Change_Scale_Number_Start,
        ["Change_Scale_Number_End"] = changing_scale_change_result.Change_Scale_Number_End,

        ["Set_Opacity"] = set_opacity_result.Set_Opacity,
        ["Set_Opacity_Number"] = set_opacity_result.Set_Opacity_Number,

        ["Change_Opacity"] = change_opacity_result.Change_Opacity,
        ["Start_Opacity"] = change_opacity_result.Start_Opacity,
        ["End_Opacity"] = change_opacity_result.End_Opacity,

        ["Change_Text"] = change_text_result.Change_Text,
        ["New_Text"] = change_text_result.New_Text,

        ["Wiggle"] = change_wiggle_result.Wiggle,
        ["Start_Wiggle"] = change_wiggle_result.Start_Wiggle,
        ["End_Wiggle"] = change_wiggle_result.End_Wiggle,
    }

    if func(trigger_result.Trigger_Code, triggerEntry) then
        return
    end

    valuebar.listbox:AddItem(CreateTriggerListBoxOptionsListboxItemTimerIcon2(trigger_result.Trigger_Code, triggerEntry, width - 10, triggerType, UIType, func, valuebar.listbox))
    valuebar.listbox:SetVisible(true)
end

function CreateTriggerListBoxOptionsListboxItemTimerIcon2(key, value, width, triggerType, UIType, func, listbox)
    local listBoxItem = Turbine.UI.Control()
    listBoxItem:SetMouseVisible(false)
    listBoxItem:SetSize(width, 20)
    listBoxItem:SetBackColor(Turbine.UI.Color.Black)

    local innerWidth = width - 2

    local optionsHeight = 0

    listBoxItem.InnerBox = Turbine.UI.Control()
    listBoxItem.InnerBox:SetParent(listBoxItem)
    listBoxItem.InnerBox:SetPosition(1, 1)
    listBoxItem.InnerBox:SetSize(innerWidth, 18)
    listBoxItem.InnerBox:SetBackColor(Turbine.UI.Color.DarkSlateBlue)
    
    listBoxItem.label = Turbine.UI.Label()
    listBoxItem.label:SetParent(listBoxItem.InnerBox)
	listBoxItem.label:SetSize(innerWidth, 25)
	listBoxItem.label:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold22)
	listBoxItem.label:SetPosition(0, optionsHeight)
    listBoxItem.label:SetText(tostring(key))
    listBoxItem.label:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleLeft)
    listBoxItem.label:SetFontStyle(Turbine.UI.FontStyle.Outline)
    listBoxItem.label:SetOutlineColor(Turbine.UI.Color.Black)
    listBoxItem.label:SetBackColor(Turbine.UI.Color(0.2,0.15,0.53))
    listBoxItem.label:SetMouseVisible(true)

    
    listBoxItem.RemovalButton = Turbine.UI.Lotro.Button()
    listBoxItem.RemovalButton:SetParent(listBoxItem.InnerBox)
    listBoxItem.RemovalButton:SetSize(100, 20)
    listBoxItem.RemovalButton:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
    listBoxItem.RemovalButton:SetMouseVisible(false)
    listBoxItem.RemovalButton:SetPosition(width - 110, optionsHeight + 2)
    listBoxItem.RemovalButton:SetText("Remove")

    listBoxItem.listboxItemVisible = false

    listBoxItem.label.MouseClick = function()
        if listBoxItem.listboxItemVisible then
            listBoxItem:SetSize(listBoxItem:GetWidth(), 24)
            listBoxItem.label:SetText(string.format("< %s", tostring(key)))
        else
            listBoxItem:SetSize(listBoxItem:GetWidth(), listBoxItem.ItemSize)
            listBoxItem.label:SetText(string.format("> %s", tostring(key)))
        end
        listBoxItem.listboxItemVisible = not listBoxItem.listboxItemVisible
    end

    listBoxItem.label.MouseEnter = function()
        listBoxItem.label:SetBackColor(Turbine.UI.Color.DarkSlateBlue)
    end

    listBoxItem.label.MouseLeave = function()
        listBoxItem.label:SetBackColor(Turbine.UI.Color(0.2,0.15,0.53))
    end

    optionsHeight = optionsHeight + listBoxItem.RemovalButton:GetHeight() + 5

    listBoxItem.RemovalButton.Click = function()
        func(key, nil)
        listbox:RemoveItem(listBoxItem)
    end

    listBoxItem.options = {}

    listBoxItem.DurationBox = OptionsControl(listBoxItem.InnerBox, width - 20, optionsHeight, {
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
            ["Text"] = "From Trigger",
            ["Variable"] = "Special_Trigger",
            ["Value"] = value.Special_Trigger
        },
    }, "Timer Trigger", value.Timer == true)

    listBoxItem.DurationBox.ValueChanged = function()
        listBoxItem.ChangeFunction()
    end

    optionsHeight = optionsHeight + listBoxItem.DurationBox:GetHeight() + 5

    listBoxItem.ScaleBox = OptionsControl(listBoxItem.InnerBox, width - 20, optionsHeight, {
        [1] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Change Scale",
            ["Variable"] = "Change_Scale",
            ["Value"] = value.Change_Scale
        },
        [2] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Scale",
            ["Variable"] = "Change_Scale_Number",
            ["Value"] = value.Change_Scale_Number
        }
    }, "Set Scale", value.Change_Scale == true)

    listBoxItem.ScaleBox.ValueChanged = function()
        listBoxItem.ChangeFunction()
    end

    optionsHeight = optionsHeight + listBoxItem.ScaleBox:GetHeight() + 5

    listBoxItem.ChangingScaleBox = OptionsControl(listBoxItem.InnerBox, width - 20, optionsHeight, {
        [1] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Change Scale Over Duration",
            ["Variable"] = "Change_Scale_Duration",
            ["Value"] = value.Change_Scale_Duration
        },
        [2] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Scale Start",
            ["Variable"] = "Change_Scale_Number_Start",
            ["Value"] = value.Change_Scale_Number_Start
        },
        [3] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Scale End",
            ["Variable"] = "Change_Scale_Number_End",
            ["Value"] = value.Change_Scale_Number_End
        }
    }, "Scale Over Duration", value.Change_Scale_Duration == true)

    listBoxItem.ChangingScaleBox.ValueChanged = function()
        listBoxItem.ChangeFunction()
    end

    optionsHeight = optionsHeight + listBoxItem.ChangingScaleBox:GetHeight() + 5

    listBoxItem.SetOpacityOptions = OptionsControl(listBoxItem.InnerBox, width - 20, optionsHeight, {
        [1] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Set Opacity",
            ["Variable"] = "Set_Opacity",
            ["Value"] = value.Set_Opacity
        },
        [2] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Opacity",
            ["Variable"] = "Set_Opacity_Number",
            ["Value"] = value.Set_Opacity_Number
        }
    }, "Set Opacity", value.Set_Opacity == true)

    listBoxItem.SetOpacityOptions.ValueChanged = function()
        listBoxItem.ChangeFunction()
    end

    optionsHeight = optionsHeight + listBoxItem.SetOpacityOptions:GetHeight() + 5

    listBoxItem.ChangeOpacityOptions = OptionsControl(listBoxItem.InnerBox, width - 20, optionsHeight, {
        [1] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Change Opacity Over Duration",
            ["Variable"] = "Change_Opacity",
            ["Value"] = value.Change_Opacity
        },
        [2] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Start Opacity",
            ["Variable"] = "Start_Opacity",
            ["Value"] = value.Start_Opacity
        },
        [3] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "End Opacity",
            ["Variable"] = "End_Opacity",
            ["Value"] = value.End_Opacity
        }
    }, "Change Opacity Over Time", value.Change_Opacity == true)

    listBoxItem.ChangeOpacityOptions.ValueChanged = function()
        listBoxItem.ChangeFunction()
    end

    optionsHeight = optionsHeight + listBoxItem.ChangeOpacityOptions:GetHeight() + 5

    listBoxItem.ChangeText = OptionsControl(listBoxItem.InnerBox, width - 20, optionsHeight, {
        [1] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Change Text",
            ["Variable"] = "Change_Text",
            ["Value"] = value.Change_Text
        },
        [2] = {
            ["Type"] = "Label String Textbox",
            ["Text"] = "Text",
            ["Variable"] = "New_Text",
            ["Value"] = value.New_Text
        }
    }, "Change Text", value.Change_Text == true)

    listBoxItem.ChangeText.ValueChanged = function()
        listBoxItem.ChangeFunction()
    end

    optionsHeight = optionsHeight + listBoxItem.ChangeText:GetHeight() + 5

    listBoxItem.ChangeRotation = OptionsControl(listBoxItem.InnerBox, width - 20, optionsHeight, {
        [1] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Rotate",
            ["Variable"] = "Rotate",
            ["Value"] = value.Rotate
        },
        [2] = {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Rotation Per Second",
            ["Variable"] = "Rotation_Per_Second",
            ["Value"] = value.Rotation_Per_Second
        }
    }, "Rotation Degrees Per Second", value.Rotate == true)

    listBoxItem.ChangeRotation.ValueChanged = function()
        listBoxItem.ChangeFunction()
    end

    optionsHeight = optionsHeight + listBoxItem.ChangeRotation:GetHeight() + 5
    
    listBoxItem.ChangeWiggle = OptionsControl(listBoxItem.InnerBox, width - 20, optionsHeight, {
        [1] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Change Wiggle State",
            ["Variable"] = "Wiggle",
            ["Value"] = value.Wiggle
        },
        [2] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Start Wiggle",
            ["Variable"] = "Start_Wiggle",
            ["Value"] = value.Start_Wiggle
        },
        [3] = {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "End Wiggle",
            ["Variable"] = "End_Wiggle",
            ["Value"] = value.End_Wiggle
        }
    }, "Change Wiggle State", value.Wiggle == true)

    listBoxItem.ChangeWiggle.ValueChanged = function()
        listBoxItem.ChangeFunction()
    end

    optionsHeight = optionsHeight + listBoxItem.ChangeWiggle:GetHeight() + 5

    listBoxItem.InnerBox:SetSize(innerWidth, optionsHeight)
    listBoxItem:SetSize(width, optionsHeight + 2)
    listBoxItem.ItemSize = optionsHeight + 2
    listBoxItem:SetSize(listBoxItem:GetWidth(), 24)
    listBoxItem.label:SetText(string.format("< %s", tostring(key)))

    listBoxItem.InnerBox.Format = function()
        local formatOptionsHeight = 0
        formatOptionsHeight = formatOptionsHeight + listBoxItem.RemovalButton:GetHeight() + 5
        listBoxItem.DurationBox:SetPosition(10, formatOptionsHeight)
        formatOptionsHeight = formatOptionsHeight + listBoxItem.DurationBox:GetHeight() + 5
        listBoxItem.ScaleBox:SetPosition(10, formatOptionsHeight)
        formatOptionsHeight = formatOptionsHeight + listBoxItem.ScaleBox:GetHeight() + 5
        listBoxItem.ChangingScaleBox:SetPosition(10, formatOptionsHeight)
        formatOptionsHeight = formatOptionsHeight + listBoxItem.ChangingScaleBox:GetHeight() + 5
        listBoxItem.SetOpacityOptions:SetPosition(10, formatOptionsHeight)
        formatOptionsHeight = formatOptionsHeight + listBoxItem.SetOpacityOptions:GetHeight() + 5
        listBoxItem.ChangeOpacityOptions:SetPosition(10, formatOptionsHeight)
        formatOptionsHeight = formatOptionsHeight + listBoxItem.ChangeOpacityOptions:GetHeight() + 5
        listBoxItem.ChangeText:SetPosition(10, formatOptionsHeight)
        formatOptionsHeight = formatOptionsHeight + listBoxItem.ChangeText:GetHeight() + 5
        listBoxItem.ChangeRotation:SetPosition(10, formatOptionsHeight)
        formatOptionsHeight = formatOptionsHeight + listBoxItem.ChangeRotation:GetHeight() + 5
        listBoxItem.ChangeWiggle:SetPosition(10, formatOptionsHeight)
        formatOptionsHeight = formatOptionsHeight + listBoxItem.ChangeWiggle:GetHeight() + 5
        listBoxItem.InnerBox:SetSize(innerWidth, formatOptionsHeight)
        listBoxItem:SetSize(width, formatOptionsHeight + 2)
        listBoxItem.ItemSize = formatOptionsHeight + 2
        --listBoxItem:Format(formatOptionsHeight)
    end

    listBoxItem.ChangeFunction = function()
        func(key, nil)

        local timer_result = listBoxItem.DurationBox:GetValues()
        local scale_change_result = listBoxItem.ScaleBox:GetValues()
        local changing_scale_change_result = listBoxItem.ChangingScaleBox:GetValues()
        local set_opacity_result = listBoxItem.SetOpacityOptions:GetValues()
        local change_opacity_result = listBoxItem.ChangeOpacityOptions:GetValues()
        local change_text_result = listBoxItem.ChangeText:GetValues()
        local change_rotate_result = listBoxItem.ChangeRotation:GetValues()
        local change_wiggle_result = listBoxItem.ChangeWiggle:GetValues()

        local triggerEntry = {
            ["Trigger_Code"] = key,

            ["Timer"] = timer_result.Timer,
            ["Timer_Duration"] = timer_result.Timer_Duration,
            ["Special_Trigger"] = timer_result.Special_Trigger,

            ["Change_Scale"] = scale_change_result.Change_Scale,
            ["Change_Scale_Number"] = scale_change_result.Change_Scale_Number,

            ["Change_Scale_Duration"] = changing_scale_change_result.Change_Scale_Duration,
            ["Change_Scale_Number_Start"] = changing_scale_change_result.Change_Scale_Number_Start,
            ["Change_Scale_Number_End"] = changing_scale_change_result.Change_Scale_Number_End,

            ["Set_Opacity"] = set_opacity_result.Set_Opacity,
            ["Set_Opacity_Number"] = set_opacity_result.Set_Opacity_Number,

            ["Change_Opacity"] = change_opacity_result.Change_Opacity,
            ["Start_Opacity"] = change_opacity_result.Start_Opacity,
            ["End_Opacity"] = change_opacity_result.End_Opacity,

            ["Change_Text"] = change_text_result.Change_Text,
            ["New_Text"] = change_text_result.New_Text,

            ["Rotate"] = change_rotate_result.Rotate,
            ["Rotation_Per_Second"] = change_rotate_result.Rotation_Per_Second,

            ["Wiggle"] = change_wiggle_result.Wiggle,
            ["Start_Wiggle"] = change_wiggle_result.Start_Wiggle,
            ["End_Wiggle"] = change_wiggle_result.End_Wiggle,
        }
        func(key, triggerEntry) 
    end

    return listBoxItem
end