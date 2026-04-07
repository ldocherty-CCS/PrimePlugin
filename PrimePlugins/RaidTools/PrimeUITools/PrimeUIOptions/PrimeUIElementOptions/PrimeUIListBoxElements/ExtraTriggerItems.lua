function GetExtraTriggerItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    local extraTriggerOptions = {}
    if triggerType == "EffectAdded" or triggerType == "EffectAdded_Target" or triggerType == "EffectRemoved" or triggerType == "EffectAdded_Group" or triggerType == "EffectAdded_Pet" or triggerType == "Effects"  then
        table.insert(extraTriggerOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Effect has to be curable",
            ["Variable"] = "Has_To_Be_Removable",
            ["Value"] = value.Has_To_Be_Removable
        })
        table.insert(extraTriggerOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Effects cannot be curable",
            ["Variable"] = "Cannot_Be_Removable",
            ["Value"] = value.Cannot_Be_Removable
        })
        table.insert(extraTriggerOptions, {
            ["Type"] = "Checked Dropdown",
            ["Text"] = "Resist Categories",
            ["Variable"] = "Resist_Categories_On_Curable_Filter",
            ["Value"] = value.Resist_Categories_On_Curable_Filter,
            ["Items"] = {
                ["Corruption"] = true,
                ["Physical"] = true,
                ["Elemental"] = false,
                ["Poison"] = true,
                ["Fear"] = true,
                ["Song"] = true,
                ["Tactical"] = true,
                ["Dispellable"] = true,
                ["Wound"] = true,
                ["Disease"] = true,
                ["EttenmoorsBuff"] = false,
                ["Cry"] = true,
            }
        })

        table.insert(extraTriggerOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Effect Has To Match Icon",
            ["Variable"] = "Has_To_Match_Icon",
            ["Value"] = value.Has_To_Match_Icon
        })
        table.insert(extraTriggerOptions, {
            ["Type"] = "Icon Input",
            ["Text"] = "Matching Icon",
            ["Variable"] = "Match_Icon",
            ["Value"] = value.Match_Icon
        })
    end

    if triggerType == "Target_Info" then
        table.insert(extraTriggerOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Only when a target is selected",
            ["Variable"] = "Target_Selected",
            ["Value"] = value.Target_Selected
        })

        table.insert(extraTriggerOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Only when NO target selected",
            ["Variable"] = "No_Target_Selected",
            ["Value"] = value.No_Target_Selected
        })
    end

    if  triggerType == "EnemyHits" or 
        triggerType == "PlayerHits" then

        table.insert(extraTriggerOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Also trigger on resist or miss",
            ["Variable"] = "Also_Trigger_On_Resist",
            ["Value"] = value.Also_Trigger_On_Resist
        })
        table.insert(extraTriggerOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Only trigger on resist or miss",
            ["Variable"] = "Only_Trigger_On_Resist",
            ["Value"] = value.Only_Trigger_On_Resist
        })
    end

    if triggerType == "EnemyHits" or 
        triggerType == "PlayerHits" or
        triggerType == "PlayerHeal" or 
        triggerType == "PlayerBenefit"
        then
        table.insert(extraTriggerOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Only trigger on critical",
            ["Variable"] = "Only_Trigger_On_Critical",
            ["Value"] = value.Only_Trigger_On_Critical
        })
        table.insert(extraTriggerOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Only trigger on devastating",
            ["Variable"] = "Only_Trigger_On_Devastating",
            ["Value"] = value.Only_Trigger_On_Devastating
        })
    end

    if  triggerType == "EffectAdded_Target" or 
        triggerType == "EffectAdded_Group" or 
        triggerType == "EventTrigger" or 
        triggerType == "EnemyHits" or 
        triggerType == "FightEnd" or 
        triggerType == "PlayerHeal" or 
        triggerType == "PlayerBenefit" or 
        triggerType == "PlayerHits" or 
        triggerType == "EnemyHits" or
        triggerType == "CCBreak" or
        triggerType == "DNFApplied" or
        triggerType == "DNFRemoved" or
        triggerType == "DefeatEvent" or
        triggerType == "Target_Info" or
        triggerType == "PvP KB" or
        triggerType == "PvP Death"  then

        table.insert(extraTriggerOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Use Target Filter List (Separate names with a \",\")",
            ["Variable"] = "Use_Target_Filter_List",
            ["Value"] = value.Use_Target_Filter_List
        })
        table.insert(extraTriggerOptions, {
            ["Type"] = "Label String Textbox",
            ["Text"] = "Target Filter List",
            ["Variable"] = "Target_Filter_List",
            ["Value"] = value.Target_Filter_List
        })

        if uiType == "Event Keyword" then
            table.insert(extraTriggerOptions, {
                ["Type"] = "Enable Checkbox",
                ["Text"] = "Use Parent Element Target Filter List",
                ["Variable"] = "Use_Parent_Element_Source_Filter_List",
                ["Value"] = value.Use_Parent_Element_Source_Filter_List
            })
        end
    end

    if triggerType == "DefeatEvent" or
        triggerType == "SayChat" or
        triggerType == "PartyChat" or
        triggerType == "PlayerHeal" or
        triggerType == "PlayerBenefit" or
        triggerType == "EnemyHits" or 
        triggerType == "EventTrigger" or 
        triggerType == "PlayerHits" or
        triggerType == "PvP KB" or
        triggerType == "PvP Death" then
        table.insert(extraTriggerOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Use Source Filter List (Separate names with a \",\")",
            ["Variable"] = "Use_Source_Filter_List",
            ["Value"] = value.Use_Source_Filter_List
        })
        table.insert(extraTriggerOptions, {
            ["Type"] = "Label String Textbox",
            ["Text"] = "Source Filter List",
            ["Variable"] = "Source_Filter_List",
            ["Value"] = value.Source_Filter_List
        })
    end

    if triggerType == "PartyChat" or triggerType == "SayChat" or triggerType == "EffectAdded" or triggerType == "EffectAdded_Target" or triggerType == "EffectRemoved" or triggerType == "EffectAdded_Group"  or triggerType == "EffectAdded_Pet" or triggerType == "Effects" then
        table.insert(extraTriggerOptions, {
                ["Type"] = "Enable Checkbox",
                ["Text"] = "Use Pattern Matching for the trigger key",
                ["Variable"] = "Pattern_Matching",
                ["Value"] = value.Pattern_Matching
        })
    end

    if uiType == "TimerGroup2" and triggerType == "EffectAdded_Target" then
        table.insert(extraTriggerOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Ignore Effects applied before targeting",
            ["Variable"] = "Ignore_PreApplied_Effects",
            ["Value"] = value.Ignore_PreApplied_Effects
        })
    end

    if uiType == "Event Keyword" then
        table.insert(extraTriggerOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Delay Firing of the event (Multiple times separated by \";\")",
            ["Variable"] = "Use_Delay",
            ["Value"] = value.Use_Delay
        })
        table.insert(extraTriggerOptions, {
            ["Type"] = "Label String Textbox",
            ["Text"] = "Delay Timer",
            ["Variable"] = "Delay_Timer",
            ["Value"] = value.Delay_Timer
        })
    end

    if triggerType == "CCBreak" then
        table.insert(extraTriggerOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "On Root Break",
            ["Variable"] = "CC_Root",
            ["Value"] = value.CC_Root
        })

        table.insert(extraTriggerOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "On Daze Break",
            ["Variable"] = "CC_Daze",
            ["Value"] = value.CC_Daze
        })

        table.insert(extraTriggerOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "On Fear Break",
            ["Variable"] = "CC_Fear",
            ["Value"] = value.CC_Fear
        })
    end

    if uiType == "Party_Event" then
        table.insert(extraTriggerOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Affect all party members",
            ["Variable"] = "All_Party_Members",
            ["Value"] = value.All_Party_Members
        })

        table.insert(extraTriggerOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Only if party leader",
            ["Variable"] = "Party_Leader",
            ["Value"] = value.Party_Leader
        })

        table.insert(extraTriggerOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Use Match as Target",
            ["Variable"] = "Use_Match_As_Target",
            ["Value"] = value.Use_Match_As_Target
        })
    end

    if triggerType == "CountEvent" then
        table.insert(extraTriggerOptions, {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Minimum Count (Inclusive)",
            ["Variable"] = "Minimum_Trigger_Count",
            ["Value"] = value.Minimum_Trigger_Count or 0
        })

        table.insert(extraTriggerOptions, {
            ["Type"] = "Label Number Textbox",
            ["Text"] = "Maximum Count (Inclusive)",
            ["Variable"] = "Maximum_Trigger_Count",
            ["Value"] = value.Maximum_Trigger_Count or 0
        })

        table.insert(extraTriggerOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Increment Only",
            ["Variable"] = "Increment_Only",
            ["Value"] = value.Increment_Only
        })

        table.insert(extraTriggerOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Decrement Only",
            ["Variable"] = "Decrement_Only",
            ["Value"] = value.Decrement_Only
        })

        table.insert(extraTriggerOptions, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Counter Has To Be Visible",
            ["Variable"] = "Counter_Visible_Only",
            ["Value"] = value.Counter_Visible_Only
        })
    end

    if tablelength(extraTriggerOptions) > 0 then
        elementTable["extraTriggerOptionsControl"] = OptionsControl(parentControl, width, 0, extraTriggerOptions, "Additional Trigger Options", true)
        listbox:AddItem(elementTable["extraTriggerOptionsControl"])
        elementTable["extraTriggerOptionsControl"].ValueChanged = function() changeFunction() end
    end
end

function GetBehaviourItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    local behaviourItemsTable = {}
    if uiType == "TimerGroup2" or uiType == "BuffBar2" then
        table.insert(behaviourItemsTable, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Add (If this timer already exists add to the duration)",
            ["Variable"] = "Add",
            ["Value"] = value.Add
        })
        table.insert(behaviourItemsTable, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Substract (If this timer already exists substract to the duration)",
            ["Variable"] = "Substract",
            ["Value"] = value.Substract
        })
        table.insert(behaviourItemsTable, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Pause Timer",
            ["Variable"] = "Pause_Timer",
            ["Value"] = value.Pause_Timer
        })
        table.insert(behaviourItemsTable, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Restart Timer (A timer will only be restarted if it is paused and present)",
            ["Variable"] = "Restart_Timer",
            ["Value"] = value.Restart_Timer
        })
    end

    if uiType == "TimerGroup2" or uiType == "TimerIcon2" or uiType == "BuffBar2" or uiType == "CounterGroup" then
        table.insert(behaviourItemsTable, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Remove Timer",
            ["Variable"] = "Remove_Timer",
            ["Value"] = value.Remove_Timer
        })
    end

    if uiType == "TimerGroup2" or uiType == "BuffBar2" or uiType == "AlertGroup" or uiType == "CounterGroup" then
        table.insert(behaviourItemsTable, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Override (If this timer already exists replace it)",
            ["Variable"] = "Override",
            ["Value"] = value.Override
        })
    end

    if uiType == "TimerGroup2" or uiType == "BuffBar2" or uiType == "CounterGroup" then
        table.insert(behaviourItemsTable, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Override same text (If this timer with the same text already exists replace it)",
            ["Variable"] = "Override_By_Text",
            ["Value"] = value.Override_By_Text
        })
        table.insert(behaviourItemsTable, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Override same trigger (If this timer from the the same trigger already exists replace it)",
            ["Variable"] = "Override_By_Trigger",
            ["Value"] = value.Override_By_Trigger
        })
        table.insert(behaviourItemsTable, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Override same source (If this timer from the the same source entity already exists replace it)",
            ["Variable"] = "Override_By_Source",
            ["Value"] = value.Override_By_Source
        })
        table.insert(behaviourItemsTable, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Override same target (If this timer from the the same target entity already exists replace it)",
            ["Variable"] = "Override_By_Target",
            ["Value"] = value.Override_By_Target
        })
    end

    if uiType == "TimerGroup2" or uiType == "BuffBar2" or uiType == "AlertGroup" or uiType == "CounterGroup" then
        table.insert(behaviourItemsTable, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Unique (Only 1 instance of this timer allowed)",
            ["Variable"] = "Unique",
            ["Value"] = value.Unique
        })
    end

    if uiType == "TimerGroup2" or uiType == "BuffBar2" or uiType == "CounterGroup" then
        table.insert(behaviourItemsTable, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Unique by Text (Only 1 instance of this timer allowed with the same text)",
            ["Variable"] = "Unique_By_Text",
            ["Value"] = value.Unique_By_Text
        })
        table.insert(behaviourItemsTable, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Unique by Trigger (Only 1 instance of this timer allowed from this trigger type)",
            ["Variable"] = "Unique_By_Trigger",
            ["Value"] = value.Unique_By_Trigger
        })
        table.insert(behaviourItemsTable, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Unique by Source (Only 1 instance of this timer allowed from this source enitty)",
            ["Variable"] = "Unique_By_Source",
            ["Value"] = value.Unique_By_Source
        })
        table.insert(behaviourItemsTable, {
            ["Type"] = "Enable Checkbox",
            ["Text"] = "Unique by Target (Only 1 instance of this timer allowed from this target enitty)",
            ["Variable"] = "Unique_By_Target",
            ["Value"] = value.Unique_By_Target
        })
    end

    elementTable["timerStateControl"] = OptionsControl(parentControl, width, 0, behaviourItemsTable, "Behaviour", value.Increase or value.Unique or value.Unique_By_Text or value.Unique_By_Trigger or value.Override or value.Override_By_Text or value.Override_By_Trigger or value.Add or value.Substract or value.Pause_Timer or value.Restart_Timer or value.Remove_Timer)
    listbox:AddItem(elementTable["timerStateControl"])
    elementTable["timerStateControl"].ValueChanged = function() changeFunction() end
end

function GetEventAfterTriggerItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    elementTable["eventTriggerControl"] = OptionsControl(parentControl, width, 0, {
        [1] = {
            ["Type"] = "Label String Textbox",
            ["Text"] = "Events",
            ["Variable"] = "Event_List",
            ["Value"] = value.Event_List
        },
    }, "Events Fired When Timer Expires", value.Event_List and string.len(value.Event_List) > 0)
    listbox:AddItem(elementTable["eventTriggerControl"])
    elementTable["eventTriggerControl"].ValueChanged = function() changeFunction() end
end