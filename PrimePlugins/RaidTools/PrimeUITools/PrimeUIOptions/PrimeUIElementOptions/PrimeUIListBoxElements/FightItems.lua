function GetFightItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    local fightItems = {}

    table.insert(fightItems, {
        ["Type"] = "Dropdown",
        ["Text"] = value.Boss_Name or "Boss Fight",
        ["Variable"] = "Boss_Name",
        ["Value"] = value.Boss_Name,
        ["Items"] = InstanceController and InstanceController:GetFightNames2() or {}
    })

    table.insert(fightItems, {
        ["Type"] = "Label Number Textbox",
        ["Text"] = "Boss Fight Tier",
        ["Variable"] = "Tier_Info",
        ["Value"] = value.Tier_Info,
    })

        
    table.insert(fightItems, {
        ["Type"] = "Enable Checkbox",
        ["Text"] = "On All Tiers (Overwrites Boss Fight Tier)",
        ["Variable"] = "On_All_Tiers",
        ["Value"] = value.On_All_Tiers,
    })

    if triggerType == "FightPhase" then
        table.insert(fightItems, {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Fight Phase",
            ["Variable"] = "Phase",
            ["Value"] = value.Phase,
        })
    end

    elementTable["fightitemskeyslabel"] = OptionsControl(parentControl, width, 0, fightItems, "", true)
    listbox:AddItem(elementTable["fightitemskeyslabel"])
    elementTable["fightitemskeyslabel"].ValueChanged = function() changeFunction() end
end