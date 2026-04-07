function GetScaleChangingItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    local triggerItemList = {}

    table.insert(triggerItemList, {
        ["Type"] = "Enable Checkbox",
        ["Text"] = "Change the Scale",
        ["Variable"] = "Change_Scale",
        ["Value"] = value.Change_Scale
    })

    table.insert(triggerItemList, {
        ["Type"] = "Label Number Textbox",
        ["Text"] = "New Scale",
        ["Variable"] = "Change_Scale_Number",
        ["Value"] = value.Change_Scale_Number
    })

    elementTable["scalechangingeventslabel"] = OptionsControl(parentControl, width, 0, triggerItemList, "Scale Change", uiType ~= "BuffBar2")
    listbox:AddItem(elementTable["scalechangingeventslabel"])
    elementTable["scalechangingeventslabel"].ValueChanged = function() changeFunction() end
end

function GetScaleChangingOverTimeItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    local triggerItemList = {}

    table.insert(triggerItemList, {
        ["Type"] = "Enable Checkbox",
        ["Text"] = "Change the Scale over time",
        ["Variable"] = "Change_Scale_Duration",
        ["Value"] = value.Change_Scale_Duration
    })

    table.insert(triggerItemList, {
        ["Type"] = "Label Number Textbox",
        ["Text"] = "Start Scale",
        ["Variable"] = "Change_Scale_Number_Start",
        ["Value"] = value.Change_Scale_Number_Start
    })

    table.insert(triggerItemList, {
        ["Type"] = "Label Number Textbox",
        ["Text"] = "End Scale",
        ["Variable"] = "Change_Scale_Number_End",
        ["Value"] = value.Change_Scale_Number_End
    })

    elementTable["scalechangingovertimeeventslabel"] = OptionsControl(parentControl, width, 0, triggerItemList, "Scale Change Over Time", uiType ~= "BuffBar2")
    listbox:AddItem(elementTable["scalechangingovertimeeventslabel"])
    elementTable["scalechangingovertimeeventslabel"].ValueChanged = function() changeFunction() end
end

function GetOpacityChangingItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    local triggerItemList = {}

    table.insert(triggerItemList, {
        ["Type"] = "Enable Checkbox",
        ["Text"] = "Change the Opacity",
        ["Variable"] = "Set_Opacity",
        ["Value"] = value.Set_Opacity
    })

    table.insert(triggerItemList, {
        ["Type"] = "Label Number Textbox",
        ["Text"] = "New Opacity",
        ["Variable"] = "Set_Opacity_Number",
        ["Value"] = value.Set_Opacity_Number
    })

    elementTable["changeOpacityeventlabel"] = OptionsControl(parentControl, width, 0, triggerItemList, "Change Opacity", uiType ~= "BuffBar2")
    listbox:AddItem(elementTable["changeOpacityeventlabel"])
    elementTable["changeOpacityeventlabel"].ValueChanged = function() changeFunction() end
end

function GetOpacityChangingOverTimeItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    local triggerItemList = {}

    table.insert(triggerItemList, {
        ["Type"] = "Enable Checkbox",
        ["Text"] = "Change the Opacity over time",
        ["Variable"] = "Change_Opacity",
        ["Value"] = value.Change_Opacity
    })

    table.insert(triggerItemList, {
        ["Type"] = "Label Number Textbox",
        ["Text"] = "Start Opacity",
        ["Variable"] = "Start_Opacity",
        ["Value"] = value.Start_Opacity
    })

    table.insert(triggerItemList, {
        ["Type"] = "Label Number Textbox",
        ["Text"] = "End Opacity",
        ["Variable"] = "End_Opacity",
        ["Value"] = value.End_Opacity
    })

    elementTable["changeOpacityovertimeeventlabel"] = OptionsControl(parentControl, width, 0, triggerItemList, "Scale Opacity Over Time", uiType ~= "BuffBar2")
    listbox:AddItem(elementTable["changeOpacityovertimeeventlabel"])
    elementTable["changeOpacityovertimeeventlabel"].ValueChanged = function() changeFunction() end
end

function GetRotationItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    local triggerItemList = {}

    table.insert(triggerItemList, {
        ["Type"] = "Enable Checkbox",
        ["Text"] = "Rotate",
        ["Variable"] = "Rotate",
        ["Value"] = value.Rotate
    })

    table.insert(triggerItemList, {
        ["Type"] = "Label Number Textbox",
        ["Text"] = "Rotation Degrees per second",
        ["Variable"] = "Rotation_Per_Second",
        ["Value"] = value.Rotation_Per_Second
    })

    elementTable["rotationeventlabel"] = OptionsControl(parentControl, width, 0, triggerItemList, "Rotate", uiType ~= "BuffBar2")
    listbox:AddItem(elementTable["rotationeventlabel"])
    elementTable["rotationeventlabel"].ValueChanged = function() changeFunction() end
end

function GetWiggleItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    local triggerItemList = {}

    table.insert(triggerItemList, {
        ["Type"] = "Enable Checkbox",
        ["Text"] = "Change Wiggle State",
        ["Variable"] = "Wiggle",
        ["Value"] = value.Wiggle
    })

    table.insert(triggerItemList, {
        ["Type"] = "Enable Checkbox",
        ["Text"] = "Start Wiggle",
        ["Variable"] = "Start_Wiggle",
        ["Value"] = value.Start_Wiggle
    })

    table.insert(triggerItemList, {
        ["Type"] = "Enable Checkbox",
        ["Text"] = "End Wiggle",
        ["Variable"] = "End_Wiggle",
        ["Value"] = value.End_Wiggle
    })

    elementTable["wiggleeventlabel"] = OptionsControl(parentControl, width, 0, triggerItemList, "Wiggle", uiType ~= "BuffBar2")
    listbox:AddItem(elementTable["wiggleeventlabel"])
    elementTable["wiggleeventlabel"].ValueChanged = function() changeFunction() end
end

function GetIconChangeItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    local triggerItemList = {}

    table.insert(triggerItemList, {
        ["Type"] = "Enable Checkbox",
        ["Text"] = "Change Icon",
        ["Variable"] = "Change_Icon",
        ["Value"] = value.Change_Icon
    })
    
    table.insert(triggerItemList, {
        ["Type"] = "Icon Input",
        ["Text"] = "Icon",
        ["Variable"] = "Icon",
        ["Value"] = value.Icon
    })

    elementTable["iconChangelabel"] = OptionsControl(parentControl, width, 0, triggerItemList, "Icon", uiType ~= "BuffBar2")
    listbox:AddItem(elementTable["iconChangelabel"])
    elementTable["iconChangelabel"].ValueChanged = function() changeFunction() end
end