function GetIconItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    local iconOptions = {
        [1] = {
            ["Type"] = "Icon Input",
            ["Text"] = "Icon",
            ["Variable"] = "Icon",
            ["Value"] = value.Icon
        },
    }

    if uiType == "AlertGroup" or uiType == "Alert" then
        table.insert(iconOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Show_Icon",
            ["Variable"] = "Show_Icon",
            ["Value"] = overrideVisible or value.Show_Icon
        })
    end

    if uiType == "CounterGroup" then
        table.insert(iconOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Change Icon",
            ["Variable"] = "Change_Icon",
            ["Value"] = value.Change_Icon
        })
    end

    if uiType == "TimerGroup2" or uiType == "CounterGroup" then
        table.insert(iconOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Left Icon (Also Requires Group or Timer Left Icon Enabled)",
            ["Variable"] = "Left_Icon",
            ["Value"] = overrideVisible or value.Left_Icon
        })

        table.insert(iconOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Right Icon (Also Requires Group or Timer Right Icon Enabled)",
            ["Variable"] = "Right_Icon",
            ["Value"] = value.Right_Icon
        })
    end

    if triggerType == "EventTrigger" or triggerType == "EffectAdded" or triggerType == "EffectAdded_Target" or triggerType == "EffectAdded_Pet" or triggerType == "EffectRemoved" or triggerType == "EffectAdded_Group" or triggerType == "Effects" then
        table.insert(iconOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Use the Effect Icon As The Timer Icon (This takes priority)",
            ["Variable"] = "Use_Icon_From_Effect",
            ["Value"] = value.Use_Icon_From_Effect
        })
    end

    elementTable["timerIconControl"] = OptionsControl(parentControl, width, 0, iconOptions, "Icon Options", overrideVisible or value.Left_Icon or value.Right_Icon)
    listbox:AddItem(elementTable["timerIconControl"])
    elementTable["timerIconControl"].ValueChanged = function() changeFunction() end
end