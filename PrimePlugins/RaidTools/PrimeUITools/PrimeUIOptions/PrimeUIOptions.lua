function CreateTriggerListBox(width, triggerType, listboxItems, UIType, func, optionPage)
    local headerNode = Turbine.UI.TreeNode()
    headerNode:SetMouseVisible(false)
    headerNode:SetSize(width, 20)

    -- The header label with the trigger name
    headerNode.label = Turbine.UI.Label()
    headerNode.label:SetParent(headerNode)
    headerNode.label:SetSize(width, 20)
    headerNode.label:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
    headerNode.label:SetPosition(0, 0)
    headerNode.label:SetText(string.format("%s (%s)", triggerType, tostring(tablelength(listboxItems))))
    headerNode.label:SetBackColor(Turbine.UI.Color.Black)

    local optionsTreeNode = headerNode:GetChildNodes()

    local valuebar = Turbine.UI.TreeNode()
    valuebar:SetPosition(0, 0)
    valuebar:SetMouseVisible(false)
   --valuebar:SetBackColor(GetRandomColour())

   local optionsHeight = 0
   local listboxHeight = 350

    valuebar.optionsControl = Turbine.UI.Control()
	valuebar.optionsControl:SetParent(valuebar)
    valuebar.optionsControl:SetPosition(0, 0)
    valuebar.optionsControl:SetBackColor(Turbine.UI.Color.DarkSlateGray)

    valuebar.nameTextBox = Turbine.UI.Lotro.TextBox()
    valuebar.nameTextBox:SetParent(valuebar.optionsControl)
    valuebar.nameTextBox:SetSize(width - 50, 20)
    valuebar.nameTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
    valuebar.nameTextBox:SetPosition(0, optionsHeight)

    -- Set the correct name for the name text box
    if string.find(triggerType, "Effect") then
        valuebar.nameTextBox:SetText("Effect Name")
    elseif string.find(triggerType, "Skills") then
        valuebar.nameTextBox:SetText("Skill Name")
    elseif string.find(triggerType, "Target_HealthThreshold") then
        valuebar.nameTextBox:SetText("Target Name")
    elseif string.find(triggerType, "Hits") then
        valuebar.nameTextBox:SetText("Hit Name")
    elseif string.find(triggerType, "Chat") then
        valuebar.nameTextBox:SetText("Phrase")
    elseif string.find(triggerType, "HealthThreshold")  or string.find(triggerType, "Morale_Threshold") or string.find(triggerType, "Power_Threshold") or triggerType == "Level" or string.find(triggerType, "Fight")  or string.find(triggerType, "DNF") or triggerType == "Corruption" or string.find(triggerType, "Resource") then
        valuebar.nameTextBox:SetVisible(false)
    elseif string.find(triggerType, "Player") then
        valuebar.nameTextBox:SetText("Skill Name")
    elseif string.find(triggerType, "CCBreak")  then
        valuebar.nameTextBox:SetText("Target Name (or empty for all names)")
    elseif string.find(triggerType, "Action")  then
        valuebar.nameTextBox:SetText("Action code (use the the overview)")
    else
        valuebar.nameTextBox:SetText("Name")
    end

    -- Create the time input box
    if (UIType == "Conditions" and triggerType == "EventTrigger") or (UIType == "Conditions2" and triggerType == "Event_Trigger") or (UIType ~= "Event Keyword" and UIType ~= "Counter" and UIType ~= "Icon" and UIType ~= "Note Event" and UIType ~= "Sound" and UIType ~= "Text" and UIType ~= "MoraleBar" and  UIType ~= "Note Activation" and not(string.find(triggerType, "Highlight_On_Effect")) and triggerType ~= "Effect_BlackList" and triggerType ~= "Effect_WhiteList" and UIType ~= "User Variables" and not string.find(triggerType, "Morale_Threshold") and not string.find(triggerType, "Power_Threshold") and triggerType ~= "Level" and UIType ~= "Conditions" and UIType ~= "Conditions2" and triggerType ~= "Generic_White_List" and UIType ~= "GroupVitals" and UIType ~= "Party_Event") then
        valuebar.timeBar = Turbine.UI.Lotro.TextBox()
        valuebar.timeBar:SetParent(valuebar.optionsControl)
        valuebar.timeBar:SetSize(50, 20)
        valuebar.timeBar:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.timeBar:SetPosition(width - 50, optionsHeight)
        valuebar.timeBar:SetText("Time")
    end

    if triggerType == "Generic_White_List" or UIType == "GroupVitals" then
        optionsHeight = optionsHeight + 25
        valuebar.appliactionNumberBar = Turbine.UI.Lotro.TextBox()
        valuebar.appliactionNumberBar:SetParent(valuebar.optionsControl)
        valuebar.appliactionNumberBar:SetSize(200, 20)
        valuebar.appliactionNumberBar:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.appliactionNumberBar:SetPosition(0, optionsHeight)
        valuebar.appliactionNumberBar:SetText("Max. Applications")

        optionsHeight = optionsHeight + 25
        valuebar.groupVitalsQueueNameLabel = Turbine.UI.Label()
        valuebar.groupVitalsQueueNameLabel:SetParent(valuebar.optionsControl)
        valuebar.groupVitalsQueueNameLabel:SetSize(400, 20)
        valuebar.groupVitalsQueueNameLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.groupVitalsQueueNameLabel:SetPosition(0, optionsHeight)
        valuebar.groupVitalsQueueNameLabel:SetText("Effect channel (Use count across multiple effects)")

        valuebar.groupVitalsQueueName = Turbine.UI.Lotro.TextBox()
        valuebar.groupVitalsQueueName:SetParent(valuebar.optionsControl)
        valuebar.groupVitalsQueueName:SetSize(200, 20)
        valuebar.groupVitalsQueueName:SetPosition(400, optionsHeight)
        valuebar.groupVitalsQueueName:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.groupVitalsQueueName:SetText("")
    end

    if UIType == "Conditions" and triggerType == "EventTrigger" or UIType == "Conditions2" and (triggerType == "Event_Trigger" or triggerType == "Event_Variable") then
        optionsHeight = optionsHeight + 25
        valuebar.conditionEventBox = Turbine.UI.Lotro.TextBox()
        valuebar.conditionEventBox:SetParent(valuebar.optionsControl)
        valuebar.conditionEventBox:SetSize(300, 20)
        valuebar.conditionEventBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.conditionEventBox:SetPosition(0, optionsHeight)
        valuebar.conditionEventBox:SetText("Condition Name")

        if triggerType == "Event_Variable" then
            optionsHeight = optionsHeight + 20
            valuebar.conditionEventValueCheckBox = Turbine.UI.Lotro.CheckBox()
            valuebar.conditionEventValueCheckBox:SetParent(valuebar.optionsControl)
            valuebar.conditionEventValueCheckBox:SetSize(200, 20)
            valuebar.conditionEventValueCheckBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            valuebar.conditionEventValueCheckBox:SetPosition(0, optionsHeight)
            valuebar.conditionEventValueCheckBox:SetText("Variable Value (0)")

            valuebar.conditionEventValueCheckBox.CheckedChanged = function()
                if valuebar.conditionEventValueCheckBox:IsChecked() then
                    valuebar.conditionEventValueCheckBox:SetText("Variable Value (1)")
                else
                    valuebar.conditionEventValueCheckBox:SetText("Variable Value (0)")
                end
            end
        end
    end

    -- Handle fight as name input
    if string.find(triggerType, "Fight") and InstanceController then
        valuebar.fightButton = Turbine.UI.Lotro.Button()
        valuebar.fightButton:SetParent(valuebar.optionsControl)
        valuebar.fightButton:SetSize(300, 20)
        valuebar.fightButton:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.fightButton:SetPosition(0, optionsHeight)
        valuebar.fightButton:SetText("Fight Name")
    
    
        valuebar.fightMenu = Turbine.UI.ContextMenu()
        valuebar.fightMenuItems = valuebar.fightMenu:GetItems()
        for key, _ in spairs(InstanceController:GetFightNames(), function(t, a, b) return a < b end) do
            local menuItem = Turbine.UI.MenuItem( key )
            valuebar.fightMenuItems:Add(menuItem)
            menuItem.Click = function()
                valuebar.fightButton:SetText(key)
            end
        end

        local allMenuItem = Turbine.UI.MenuItem( "All" )
        valuebar.fightMenuItems:Add(allMenuItem)
        allMenuItem.Click = function()
            valuebar.fightButton:SetText("All" )
        end
    
        valuebar.fightButton.Click = function()
            valuebar.fightMenu:ShowMenu()
        end
    end

    optionsHeight = optionsHeight + 25

    if UIType == "Event Keyword" then
        valuebar.eventTimeBar = Turbine.UI.Lotro.CheckBox()
        valuebar.eventTimeBar:SetParent(valuebar.optionsControl)
        valuebar.eventTimeBar:SetSize(200, 20)
        valuebar.eventTimeBar:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.eventTimeBar:SetPosition(0, optionsHeight)
        valuebar.eventTimeBar:SetText("Fire event with delay")

        valuebar.eventTimeTextBox = Turbine.UI.Lotro.TextBox()
        valuebar.eventTimeTextBox:SetParent(valuebar.optionsControl)
        valuebar.eventTimeTextBox:SetSize(100, 20)
        valuebar.eventTimeTextBox:SetPosition(200, optionsHeight)
        valuebar.eventTimeTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.eventTimeTextBox:SetText("0")

        optionsHeight = optionsHeight + 25
    end

    if (UIType == "Conditions" or UIType == "Conditions2") and not(triggerType == "Location" or triggerType == "Resource" or triggerType == "HealthThreshold" or string.find(triggerType, "Morale_Threshold") or string.find(triggerType, "Power_Threshold") or triggerType == "Level" or triggerType == "FightPhase" or triggerType == "Morale_Threshold" or triggerType == "Power_Threshold" or triggerType == "Fight") then
        valuebar.notAppliedCheckbox = Turbine.UI.Lotro.CheckBox()
        valuebar.notAppliedCheckbox:SetParent(valuebar.optionsControl)
        valuebar.notAppliedCheckbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        if triggerType == "Effects" then
            valuebar.notAppliedCheckbox:SetText("When not applied")
        elseif triggerType == "Skill_Ready" then
            valuebar.notAppliedCheckbox:SetText("When not ready")
        elseif triggerType == "Lock" then
            valuebar.notAppliedCheckbox:SetText("When not available")
        elseif triggerType == "Quest" then
            valuebar.notAppliedCheckbox:SetText("When not accepted")
        else
            valuebar.notAppliedCheckbox:SetText("When not valid")
        end
        valuebar.notAppliedCheckbox:SetPosition(width - 150, optionsHeight + 20)
        valuebar.notAppliedCheckbox:SetSize(250, 20)
    end

    if (UIType == "Conditions" or UIType == "Conditions2") and triggerType == "Effects" then

        valuebar.applicationTextBar = Turbine.UI.Label()
        valuebar.applicationTextBar:SetParent(valuebar.optionsControl)
        valuebar.applicationTextBar:SetSize(100, 20)
        valuebar.applicationTextBar:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.applicationTextBar:SetPosition(width - 150, optionsHeight)
        valuebar.applicationTextBar:SetText("Instances")

        valuebar.applicationTextBarInfoButton = InfoButton(valuebar.optionsControl, width, width - 70, optionsHeight + 2, "The minimal amount of applications of this effect needed to set this trigger to true.", optionPage.infoWindow)

        valuebar.applicationBar = Turbine.UI.Lotro.TextBox()
        valuebar.applicationBar:SetParent(valuebar.optionsControl)
        valuebar.applicationBar:SetSize(50, 20)
        valuebar.applicationBar:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.applicationBar:SetPosition(width - 50, optionsHeight)
        valuebar.applicationBar:SetText("1")
    end

    -- Browse button input box
    if string.find(triggerType, "Effect") then
        valuebar.effectBrowseButton = Turbine.UI.Lotro.Button()
        valuebar.effectBrowseButton:SetParent(valuebar.optionsControl)
        valuebar.effectBrowseButton:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.effectBrowseButton:SetPosition(0, optionsHeight)
        valuebar.effectBrowseButton:SetText("Browse Encountered Effects")
        valuebar.effectBrowseButton:SetSize(500, 20)

        valuebar.effectBrowseButton.Click = function()
            local effectWindow = optionPage:GetEffectWindow()
            effectWindow:SetVisible(true) 
            effectWindow:Register(valuebar.nameTextBox)
        end
    elseif string.find(triggerType, "Skill") then
        valuebar.skillBrowseButton = Turbine.UI.Lotro.Button()
        valuebar.skillBrowseButton:SetParent(valuebar.optionsControl)
        valuebar.skillBrowseButton:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.skillBrowseButton:SetPosition(0, optionsHeight)
        valuebar.skillBrowseButton:SetText("Browse Detected Skills")
        valuebar.skillBrowseButton:SetSize(500, 20)

        valuebar.skillBrowseButton.Click = function()
            local skillWindow = optionPage:GetSkillWindow()
            skillWindow:SetVisible(true) 
            skillWindow:Register(valuebar.nameTextBox)
        end
    elseif string.find(triggerType, "Threshold") or triggerType == "Level" or triggerType == "Resource" then
        valuebar.thresholdBrowseButton = Turbine.UI.Lotro.Button()
        valuebar.thresholdBrowseButton:SetParent(valuebar.optionsControl)
        valuebar.thresholdBrowseButton:SetSize(100, 20)
        valuebar.thresholdBrowseButton:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.thresholdBrowseButton:SetPosition(0, optionsHeight)
        valuebar.thresholdBrowseButton:SetText("<=")

        valuebar.thresholdBrowseMenu = Turbine.UI.ContextMenu()
        valuebar.thresholdBrowseMenuItems = valuebar.thresholdBrowseMenu :GetItems()

        local leqItem = Turbine.UI.MenuItem("<=")
        valuebar.thresholdBrowseMenuItems:Add(leqItem)
        leqItem.Click = function()
            valuebar.thresholdBrowseButton:SetText("<=")
        end

        local moqItem = Turbine.UI.MenuItem(">=")
        valuebar.thresholdBrowseMenuItems:Add(moqItem)
        moqItem.Click = function()
            valuebar.thresholdBrowseButton:SetText(">=")
        end
    
        valuebar.thresholdBrowseButton.Click = function()
            valuebar.thresholdBrowseMenu:ShowMenu()
        end

        valuebar.thresholdNumberTextBox = Turbine.UI.Lotro.TextBox()
        valuebar.thresholdNumberTextBox:SetParent(valuebar.optionsControl)
        valuebar.thresholdNumberTextBox:SetSize(200, 20)
        valuebar.thresholdNumberTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.thresholdNumberTextBox:SetPosition(120, optionsHeight)
        if triggerType == "Resource" or triggerType == "Class_Resource_Threshold" then
            valuebar.thresholdNumberTextBox:SetText("Resource value")
        elseif triggerType == "Level" then
            valuebar.thresholdNumberTextBox:SetText("Level")
        else
            valuebar.thresholdNumberTextBox:SetText("Percentage")
        end

        valuebar.thresholdOperatorInforButton = InfoButton(valuebar.optionsControl, width, 100, optionsHeight + 2, "This is the operator which is used to judge if a certain threshold has been reached or passed. The options are less or equal \"<=\" or more or equal \">=\".", optionPage.infoWindow)
    elseif string.find(triggerType, "Action") then
        valuebar.actionBrowseButton = Turbine.UI.Lotro.Button()
        valuebar.actionBrowseButton:SetParent(valuebar.optionsControl)
        valuebar.actionBrowseButton:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.actionBrowseButton:SetPosition(0, optionsHeight)
        valuebar.actionBrowseButton:SetText("Browse Actions")
        valuebar.actionBrowseButton:SetSize(500, 20)

        valuebar.actionMenu = UI.DropDownMenuControl(self, 340, "Actions Menu")
        for key, value in spairs(Turbine.UI.Lotro.Action, function(t, a, b) return a < b end) do
            valuebar.actionMenu:AddItem(key, 
            function()
                valuebar.nameTextBox:SetText(value)
                valuebar.actionMenu:SetVisible(false)
            end)
        end

        valuebar.actionBrowseButton.Click = function()
            valuebar.actionMenu:ToggleVisible() 
        end 

        optionsHeight = optionsHeight + 25
    end

    if UIType ~= "Counter" and UIType ~= "Conditions" and UIType ~= "Conditions2" and UIType ~= "Event Keyword" and UIType ~= "Icon" and UIType ~= "Text" and UIType ~= "Note Event" and UIType ~= "Sound" and ((string.find(triggerType, "Effect") and not(string.find(triggerType, "Highlight_On_Effect"))) or string.find(triggerType, "Skill")) and UIType ~= "MoraleBar" and triggerType ~= "Effect_BlackList" and triggerType ~= "Effect_WhiteList" and  UIType ~= "Note Activation" or string.find(triggerType, "DNF") or triggerType == "EventTrigger" and (UIType == "TimerGroup" or UIType == "Timer" or UIType == "Alert" or UIType == "AlertGroup") or UIType == "TimerIconGroup" then
        -- Get time for effect or skill
        valuebar.timerCheckBox = Turbine.UI.Lotro.CheckBox()
        valuebar.timerCheckBox:SetParent(valuebar.optionsControl)
        valuebar.timerCheckBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        if string.find(triggerType, "Skill") then
            valuebar.timerCheckBox:SetText("Use skill cooldown as time")
            valuebar.timerCheckBox:SetPosition(width - 250, optionsHeight)
            valuebar.timerCheckBox:SetSize(250, 20)
        elseif string.find(triggerType, "EventTrigger") or string.find(triggerType, "Timer_Icon_Triggers") then
            valuebar.timerCheckBox:SetText("Use event args as time")
            valuebar.timerCheckBox:SetPosition(width - 250, optionsHeight)
            valuebar.timerCheckBox:SetSize(250, 20)
            optionsHeight = optionsHeight + 25
        else
            valuebar.timerCheckBox:SetText("Use duration as time")
            valuebar.timerCheckBox:SetPosition(width - 200, optionsHeight)
            valuebar.timerCheckBox:SetSize(200, 20)
        end        
    end

    if string.find(triggerType, "Highlight_On_Effect") and UIType == "SkillLabel" then
        -- Get time for effect or skill
        valuebar.skillLabelHighlightBox = Turbine.UI.Lotro.CheckBox()
        valuebar.skillLabelHighlightBox:SetParent(valuebar.optionsControl)
        valuebar.skillLabelHighlightBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.skillLabelHighlightBox:SetText("Invert")
        valuebar.skillLabelHighlightBox:SetPosition(width - 200, optionsHeight)
        valuebar.skillLabelHighlightBox:SetSize(200, 20)
    end

    if string.find(triggerType, "Effect") or string.find(triggerType, "Skill") or string.find(triggerType, "Threshold") or string.find(triggerType, "DNF") then 
        optionsHeight = optionsHeight + 25
    end

    -- Add text box option
    if UIType == "Circle Timer" or UIType == "TimerGroup" or UIType == "Alert" or UIType == "AlertGroup" then
        valuebar.shownTextInputBox = Turbine.UI.Lotro.TextBox()
        valuebar.shownTextInputBox:SetParent(valuebar.optionsControl)
        valuebar.shownTextInputBox:SetSize(width - 16, 20)
        valuebar.shownTextInputBox:SetPosition(0, optionsHeight)
        valuebar.shownTextInputBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        if string.find(UIType, "Timer") then
            valuebar.shownTextInputBox:SetText("Text shown on Timer")
        else
            valuebar.shownTextInputBox:SetText("Text")
        end

        valuebar.showTextInfoButton = InfoButton(valuebar.optionsControl, width, width - 16, optionsHeight + 2, "Using \"<name>\" as your timer text will in applicable cases replace this part of the text with the name of the target of this trigger type. \nFor the CCBreak trigger you can instead use \"<Target>\", \"<Type>\" and/or \"<Culprit>\" to get the cc break target, the cc type that was broken and the source of the cc break respectively.", optionPage.infoWindow)
    end

    if UIType == "Note Event" then
        valuebar.noteEventTriggerIntputBox = Turbine.UI.Lotro.TextBox()
        valuebar.noteEventTriggerIntputBox:SetParent(valuebar.optionsControl)
        valuebar.noteEventTriggerIntputBox:SetSize(width - 16, 20)
        valuebar.noteEventTriggerIntputBox:SetPosition(0, optionsHeight)
        valuebar.noteEventTriggerIntputBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.noteEventTriggerIntputBox:SetText("Note Event Trigger")
    end

    if UIType == "Note Activation" then
        valuebar.noteActivationNameBox = Turbine.UI.Lotro.TextBox()
        valuebar.noteActivationNameBox:SetParent(valuebar.optionsControl)
        valuebar.noteActivationNameBox:SetSize(width - 16, 20)
        valuebar.noteActivationNameBox:SetPosition(0, optionsHeight)
        valuebar.noteActivationNameBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.noteActivationNameBox:SetText("Note Name")
    end

    if (UIType == "Icon" or UIType == "Text") and triggerType == "Effects" then
        valuebar.iconModeBox = Turbine.UI.Lotro.CheckBox()
        valuebar.iconModeBox:SetParent(valuebar.optionsControl)
        valuebar.iconModeBox:SetSize(100, 20)
        valuebar.iconModeBox:SetPosition(200, optionsHeight)
        valuebar.iconModeBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.iconModeBox:SetText("Toggle")
        valuebar.iconModeBox:SetChecked(true)

        valuebar.iconModeShowInfo = InfoButton(valuebar.optionsControl, width, 300, optionsHeight + 2, "This toggle sets if the icon should be shown if the effect is applied (toggled) or not applied (not toggled). This option interacts with the conjunction option in the settings too.", optionPage.infoWindow)
    end

    if UIType == "Sound" then
        valuebar.soundButton = Turbine.UI.Lotro.Button()
        valuebar.soundButton:SetParent(valuebar.optionsControl)
        valuebar.soundButton:SetSize(100, 20)
        valuebar.soundButton:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.soundButton:SetPosition(0, optionsHeight)
        valuebar.soundButton:SetText("SoundEffect")

        valuebar.soundMenu = UI.DropDownMenuControl(nil, 200, "Sound Menu")
        for key, value in spairs(Sounds:GetSoundList(), function(t, a, b) return a < b end) do
            valuebar.soundMenu:AddItem(key, 
            function()
                valuebar.soundButton:SetText(key)
                valuebar.soundMenu:ToggleVisible()
            end)
        end
    
        valuebar.soundButton.Click = function()
            valuebar.soundMenu:ToggleVisible()
        end
    end

    optionsHeight = optionsHeight + 25

    -- If applicable add an icon to the trigger
    if UIType == "TimerGroup" or UIType == "Timer" or UIType == "BuffBar" or UIType == "BuffBar_Target" or UIType == "AlertGroup" or (UIType == "Alert" and (string.find(triggerType, "Effect") or string.find(triggerType, "Skill"))) or UIType == "GroupVitals" then
        valuebar.EffectTimerIconBox = Turbine.UI.Control()
        valuebar.EffectTimerIconBox:SetParent(valuebar.optionsControl)
        valuebar.EffectTimerIconBox:SetPosition(0, optionsHeight)
        valuebar.EffectTimerIconBox:SetSize(32,32)
        valuebar.EffectTimerIconBox:SetBlendMode(Turbine.UI.BlendMode.AlphaBlend)
        valuebar.EffectTimerIconBox:SetBackground(BackgroundHandler:GetBackground(0x41007F41))
        valuebar.EffectTimerIconBox:SetVisible(true)

        valuebar.TimerIconTextBox = Turbine.UI.Lotro.TextBox()
        valuebar.TimerIconTextBox:SetParent(valuebar.optionsControl)
        valuebar.TimerIconTextBox:SetSize(110, 30)
        valuebar.TimerIconTextBox:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
        valuebar.TimerIconTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.TimerIconTextBox:SetMouseVisible(false)
        valuebar.TimerIconTextBox:SetPosition(40, optionsHeight)
        valuebar.TimerIconTextBox:SetMultiline(false)
        valuebar.TimerIconTextBox:SetText(0x41007F41)

        valuebar.EffectTimerIconBox.MouseClick = function()
            local iconWindow = optionPage:GetIconWindow()
            iconWindow:SetVisible(true) 
            iconWindow:Register(valuebar.EffectTimerIconBox, valuebar.TimerIconTextBox)
        end

        valuebar.EffectTimerIconBox.MouseDoubleClick = function()
            valuebar.EffectTimerIconBox:SetBackground(BackgroundHandler:GetBackground(0x41007F41))
            valuebar.TimerIconTextBox:SetText(0x41007F41)
        end

        valuebar.iconInputShowInfo = InfoButton(valuebar.optionsControl, width, 150, optionsHeight + 7, "If applicable pick an icon to show on the UI element when this trigger is activated. You can either pick one through the menu by clicking on the box on the left or fill in your own ID in the textbox. You can also input a path to a specific image. For example: \"PrimePlugins/RaidTools/Images/RolePlay.tga\" to get the PrimePlugin roleplay icon in the image folder.", optionPage.infoWindow)
        

        if (string.find(triggerType, "Effect") or string.find(triggerType, "Skill")) and UIType ~= "Counter" or triggerType == "EventTrigger" and (UIType == "TimerGroup") then
            valuebar.takeIconFromTriggerBox = Turbine.UI.Lotro.CheckBox()
            valuebar.takeIconFromTriggerBox:SetParent(valuebar.optionsControl)
            valuebar.takeIconFromTriggerBox:SetSize(200, 20)
            valuebar.takeIconFromTriggerBox:SetPosition(200, optionsHeight + 20)
            valuebar.takeIconFromTriggerBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            if triggerType == "Skills" then
                valuebar.takeIconFromTriggerBox:SetText("Take icon from skill")
            elseif triggerType == "EvenTrigger" then
                valuebar.takeIconFromTriggerBox:SetText("Take icon from event")
            else
                valuebar.takeIconFromTriggerBox:SetText("Take icon from effect")
            end
        end

        if string.find(triggerType, "Effect") or triggerType == "EventTrigger" and (UIType == "TimerGroup") or UIType == "GroupVitals" then
            valuebar.iconMatchBox = Turbine.UI.Lotro.CheckBox()
            valuebar.iconMatchBox:SetParent(valuebar.optionsControl)
            valuebar.iconMatchBox:SetSize(100, 20)
            valuebar.iconMatchBox:SetPosition(200, optionsHeight)
            valuebar.iconMatchBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            valuebar.iconMatchBox:SetText("Match icon")

            valuebar.iconInputShowInfo = InfoButton(valuebar.optionsControl, width, 300, optionsHeight + 2, "The icon picked in the icon box will be matched against the icon supplied on the trigger, only if these are a match will the trigger active. This option is not compatible with the \"Take icon from effect\" option.", optionPage.infoWindow)
            
        end

        if UIType == "AlertGroup" then
            valuebar.showIconBox = Turbine.UI.Lotro.CheckBox()
            valuebar.showIconBox:SetParent(valuebar.optionsControl)
            valuebar.showIconBox:SetSize(100, 20)
            valuebar.showIconBox:SetPosition(380, optionsHeight)
            valuebar.showIconBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            valuebar.showIconBox:SetText("Show Icon")

            valuebar.showIconShowInfo = InfoButton(valuebar.optionsControl, width, 480, optionsHeight + 2, "Enable this to show the selected icon on the alert.", optionPage.infoWindow)
        end
        --ffbarTextLabel
    end

    if UIType == "Counter" then
        valuebar.counterNameLabel = Turbine.UI.Label()
        valuebar.counterNameLabel:SetParent(valuebar.optionsControl)
        valuebar.counterNameLabel:SetSize(100, 20)
        valuebar.counterNameLabel:SetPosition(0, optionsHeight)
        valuebar.counterNameLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.counterNameLabel:SetText("Counter Text:")
    
        valuebar.counterNameBox = Turbine.UI.Lotro.TextBox()
        valuebar.counterNameBox:SetParent(valuebar.optionsControl)
        valuebar.counterNameBox:SetSize(250, 20)
        valuebar.counterNameBox:SetPosition(100, optionsHeight)
        valuebar.counterNameBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)

        valuebar.CounterNameInfo = InfoButton(valuebar.optionsControl, width, 350, optionsHeight + 2, "The text on the counter, this is also the ID of the counter. So multiple triggers with the same text will work on the same counter!", optionPage.infoWindow)

        optionsHeight = optionsHeight + 25

        valuebar.startCountLabel = Turbine.UI.Label()
        valuebar.startCountLabel:SetParent(valuebar.optionsControl)
        valuebar.startCountLabel:SetSize(100, 20)
        valuebar.startCountLabel:SetPosition(0, optionsHeight)
        valuebar.startCountLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.startCountLabel:SetText("Start Count:")
    
        valuebar.startCountBox = Turbine.UI.Lotro.TextBox()
        valuebar.startCountBox:SetParent(valuebar.optionsControl)
        valuebar.startCountBox:SetSize(50, 20)
        valuebar.startCountBox:SetPosition(100, optionsHeight)
        valuebar.startCountBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.startCountBox:SetText("0")

        valuebar.startCountInfo = InfoButton(valuebar.optionsControl, width, 150, optionsHeight + 2, "The amount the counter starts at.", optionPage.infoWindow)
    
        optionsHeight = optionsHeight + 25

        valuebar.minVisLabel = Turbine.UI.Label()
        valuebar.minVisLabel:SetParent(valuebar.optionsControl)
        valuebar.minVisLabel:SetSize(130, 20)
        valuebar.minVisLabel:SetPosition(0, optionsHeight)
        valuebar.minVisLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.minVisLabel:SetText("Minimal visiblity:")
    
        valuebar.minVisBox = Turbine.UI.Lotro.TextBox()
        valuebar.minVisBox:SetParent(valuebar.optionsControl)
        valuebar.minVisBox:SetSize(50, 20)
        valuebar.minVisBox:SetPosition(130, optionsHeight)
        valuebar.minVisBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.minVisBox:SetText("0")
    
        valuebar.maxVisLabel = Turbine.UI.Label()
        valuebar.maxVisLabel:SetParent(valuebar.optionsControl)
        valuebar.maxVisLabel:SetSize(135, 20)
        valuebar.maxVisLabel:SetPosition(180, optionsHeight)
        valuebar.maxVisLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.maxVisLabel:SetText("Maximal visibility:")
    
        valuebar.maxVisBox = Turbine.UI.Lotro.TextBox()
        valuebar.maxVisBox:SetParent(valuebar.optionsControl)
        valuebar.maxVisBox:SetSize(50, 20)
        valuebar.maxVisBox:SetPosition(310, optionsHeight)
        valuebar.maxVisBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.maxVisBox:SetText("9999")
    
        valuebar.visiblityInfoBox = InfoButton(valuebar.optionsControl, width, 360, optionsHeight + 2, "The counter item is only visible if the count is inbetween (or equal) to these numbers.", optionPage.infoWindow)
    
        optionsHeight = optionsHeight + 25

        valuebar.decrementBox = Turbine.UI.Lotro.CheckBox()
        valuebar.decrementBox:SetParent(valuebar.optionsControl)
        valuebar.decrementBox:SetSize(100, 20)
        valuebar.decrementBox:SetPosition(0, optionsHeight)
        valuebar.decrementBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.decrementBox:SetText("Decrement")

        valuebar.incrementInfo = InfoButton(valuebar.optionsControl, width, 100, optionsHeight + 2, "If this is checked this trigger will decrement the counter instead of increment it.", optionPage.infoWindow)
    
        optionsHeight = optionsHeight + 25

        valuebar.numberTextLabel = Turbine.UI.Label()
        valuebar.numberTextLabel:SetParent(valuebar.optionsControl)
        valuebar.numberTextLabel:SetSize(150, 20)
        valuebar.numberTextLabel:SetPosition(0, optionsHeight)
        valuebar.numberTextLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.numberTextLabel:SetText("Inc/dec amount:")
    
        valuebar.numberTextBox = Turbine.UI.Lotro.TextBox()
        valuebar.numberTextBox:SetParent(valuebar.optionsControl)
        valuebar.numberTextBox:SetSize(50, 20)
        valuebar.numberTextBox:SetPosition(150, optionsHeight)
        valuebar.numberTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.numberTextBox:SetText("1")

        valuebar.numberInfoLabel = InfoButton(valuebar.optionsControl, width, 200, optionsHeight + 2, "The amount the counter is incremented or decremented by when this trigger fires.", optionPage.infoWindow)
    
        optionsHeight = optionsHeight + 25
        if triggerType ~= "Effects" then
            valuebar.conditionNameLabel = Turbine.UI.Label()
            valuebar.conditionNameLabel:SetParent(valuebar.optionsControl)
            valuebar.conditionNameLabel:SetSize(150, 20)
            valuebar.conditionNameLabel:SetPosition(0, optionsHeight)
            valuebar.conditionNameLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            valuebar.conditionNameLabel:SetText("Condition Name:")
        
            valuebar.conditionNameTextBox = Turbine.UI.Lotro.TextBox()
            valuebar.conditionNameTextBox:SetParent(valuebar.optionsControl)
            valuebar.conditionNameTextBox:SetSize(200, 20)
            valuebar.conditionNameTextBox:SetPosition(150, optionsHeight)
            valuebar.conditionNameTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            valuebar.conditionNameTextBox:SetText("")

            optionsHeight = optionsHeight + 25
            
            valuebar.counterTimeLabel = Turbine.UI.Label()
            valuebar.counterTimeLabel:SetParent(valuebar.optionsControl)
            valuebar.counterTimeLabel:SetSize(150, 20)
            valuebar.counterTimeLabel:SetPosition(0, optionsHeight)
            valuebar.counterTimeLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            valuebar.counterTimeLabel:SetText("Time:")
        
            valuebar.counterTimeTextBox = Turbine.UI.Lotro.TextBox()
            valuebar.counterTimeTextBox:SetParent(valuebar.optionsControl)
            valuebar.counterTimeTextBox:SetSize(100, 20)
            valuebar.counterTimeTextBox:SetPosition(100, optionsHeight)
            valuebar.counterTimeTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            valuebar.counterTimeTextBox:SetText("")

            if string.find(triggerType, "Effect") then
                valuebar.counterTimeCheckbox = Turbine.UI.Lotro.CheckBox()
                valuebar.counterTimeCheckbox:SetParent(valuebar.optionsControl)
                valuebar.counterTimeCheckbox:SetSize(200, 20)
                valuebar.counterTimeCheckbox:SetPosition(250, optionsHeight)
                valuebar.counterTimeCheckbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
                if triggerType == "Skills" then
                    valuebar.counterTimeCheckbox:SetText("Take time from skill")
                else
                    valuebar.counterTimeCheckbox:SetText("Take time from effect")
                end
            end

            optionsHeight = optionsHeight + 25
        end
    end

    if triggerType == "Corruption" then
        valuebar.targetTextLabel = Turbine.UI.Label()
        valuebar.targetTextLabel:SetParent(valuebar.optionsControl)
        valuebar.targetTextLabel:SetSize(250, 20)
        valuebar.targetTextLabel:SetPosition(0, optionsHeight)
        valuebar.targetTextLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.targetTextLabel:SetText("Target name (empty for all):")
    
        valuebar.targetTextBox = Turbine.UI.Lotro.TextBox()
        valuebar.targetTextBox:SetParent(valuebar.optionsControl)
        valuebar.targetTextBox:SetSize(200, 20)
        valuebar.targetTextBox:SetPosition(250, optionsHeight)
        valuebar.targetTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.targetTextBox:SetText("")

        valuebar.targetCounterInfo = InfoButton(valuebar.optionsControl, width, 500, optionsHeight + 2, "This trigger will only fire if the target affected by this trigger matches.", optionPage.infoWindow)
    
        optionsHeight = optionsHeight + 25

        valuebar.effectTextLabel = Turbine.UI.Label()
        valuebar.effectTextLabel:SetParent(valuebar.optionsControl)
        valuebar.effectTextLabel:SetSize(250, 20)
        valuebar.effectTextLabel:SetPosition(0, optionsHeight)
        valuebar.effectTextLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.effectTextLabel:SetText("Effect name (empty for all):")
    
        valuebar.effectTextBox = Turbine.UI.Lotro.TextBox()
        valuebar.effectTextBox:SetParent(valuebar.optionsControl)
        valuebar.effectTextBox:SetSize(200, 20)
        valuebar.effectTextBox:SetPosition(250, optionsHeight)
        valuebar.effectTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.effectTextBox:SetText("")

        valuebar.effectTextInfo = InfoButton(valuebar.optionsControl, width, 500, optionsHeight + 2, "If a name is specified only when the effect name matches the removed corrupted this trigger will fire.", optionPage.infoWindow)
    

        optionsHeight = optionsHeight + 25
    end

    if UIType == "Event Keyword" then
        valuebar.eventKeywordLabel = Turbine.UI.Label()
        valuebar.eventKeywordLabel:SetParent(valuebar.optionsControl)
        valuebar.eventKeywordLabel:SetSize(100, 20)
        valuebar.eventKeywordLabel:SetPosition(0, optionsHeight)
        valuebar.eventKeywordLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.eventKeywordLabel:SetText("Event:")
    
        valuebar.eventKeywordBox = Turbine.UI.Lotro.TextBox()
        valuebar.eventKeywordBox:SetParent(valuebar.optionsControl)
        valuebar.eventKeywordBox:SetSize(250, 20)
        valuebar.eventKeywordBox:SetPosition(100, optionsHeight)
        valuebar.eventKeywordBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)

        valuebar.EventKeywordInfo = InfoButton(valuebar.optionsControl, width, 350, optionsHeight + 2, "When this trigger fires the event specified here will be activated. You can fire multiple events with the same trigger by seperating them with a \",\".", optionPage.infoWindow)

        optionsHeight = optionsHeight + 25

    end

    if  (UIType == "Party_Event" or  UIType == "Event Keyword") and string.find(triggerType, "Chat") then
        valuebar.patternMatchCheckbox = Turbine.UI.Lotro.CheckBox()
        valuebar.patternMatchCheckbox:SetParent(valuebar.optionsControl)
        valuebar.patternMatchCheckbox:SetSize(200, 20)
        valuebar.patternMatchCheckbox:SetPosition(0, optionsHeight)
        valuebar.patternMatchCheckbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.patternMatchCheckbox:SetText("Use pattern matching")

        if UIType == "Party_Event" then
            valuebar.partyUseMatchAsTarget = Turbine.UI.Lotro.CheckBox()
            valuebar.partyUseMatchAsTarget:SetParent(valuebar.optionsControl)
            valuebar.partyUseMatchAsTarget:SetSize(200, 20)
            valuebar.partyUseMatchAsTarget:SetPosition(200, optionsHeight)
            valuebar.partyUseMatchAsTarget:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            valuebar.partyUseMatchAsTarget:SetText("Use match as target")
        end
        
        optionsHeight = optionsHeight + 40
    end

    if UIType == "Party_Event" then
        
        -- Highlingt on [time]
        -- Highlight off
        -- Special symbol on [name] [time]
        -- Speical symbol off



        -- Highlight on
        valuebar.partyHighlightOnCheckbox = Turbine.UI.Lotro.CheckBox()
        valuebar.partyHighlightOnCheckbox:SetParent(valuebar.optionsControl)
        valuebar.partyHighlightOnCheckbox:SetSize(200, 20)
        valuebar.partyHighlightOnCheckbox:SetPosition(0, optionsHeight)
        valuebar.partyHighlightOnCheckbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.partyHighlightOnCheckbox:SetText("Turn Highligh On")
        
        valuebar.partyHighlightOnTextbox = Turbine.UI.Lotro.TextBox()
        valuebar.partyHighlightOnTextbox:SetParent(valuebar.optionsControl)
        valuebar.partyHighlightOnTextbox:SetSize(100, 20)
        valuebar.partyHighlightOnTextbox:SetPosition(200, optionsHeight)
        valuebar.partyHighlightOnTextbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.partyHighlightOnTextbox:SetText("Time")

        optionsHeight = optionsHeight + 25

        valuebar.partyHighlightOnCheckboxFromSource = Turbine.UI.Lotro.CheckBox()
        valuebar.partyHighlightOnCheckboxFromSource:SetParent(valuebar.optionsControl)
        valuebar.partyHighlightOnCheckboxFromSource:SetSize(200, 20)
        valuebar.partyHighlightOnCheckboxFromSource:SetPosition(0, optionsHeight)
        valuebar.partyHighlightOnCheckboxFromSource:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.partyHighlightOnCheckboxFromSource:SetText("Take Highlight Time from Trigger if possible")

        optionsHeight = optionsHeight + 25

        -- Highlight off
        valuebar.partyHighlightOffCheckbox = Turbine.UI.Lotro.CheckBox()
        valuebar.partyHighlightOffCheckbox:SetParent(valuebar.optionsControl)
        valuebar.partyHighlightOffCheckbox:SetSize(200, 20)
        valuebar.partyHighlightOffCheckbox:SetPosition(0, optionsHeight)
        valuebar.partyHighlightOffCheckbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.partyHighlightOffCheckbox:SetText("Turn Highligh Off")

        optionsHeight = optionsHeight + 40

        valuebar.iconChangeCheckbox = Turbine.UI.Lotro.CheckBox()
        valuebar.iconChangeCheckbox:SetParent(valuebar.optionsControl)
        valuebar.iconChangeCheckbox:SetSize(200, 20)
        valuebar.iconChangeCheckbox:SetPosition(0, optionsHeight)
        valuebar.iconChangeCheckbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.iconChangeCheckbox:SetText("Change Icon")


        valuebar.iconButton = Turbine.UI.Lotro.Button()
        valuebar.iconButton:SetParent(valuebar.optionsControl)
        valuebar.iconButton:SetSize(200, 20)
        valuebar.iconButton:SetPosition(200, optionsHeight)
        valuebar.iconButton:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.iconButton:SetText("Checkmark")

        valuebar.iconButton.Click = function()
            if valuebar.IconMenu then
                valuebar.IconMenu:ShowMenu()
            else
                valuebar.IconMenu = Turbine.UI.ContextMenu()
                valuebar.IconMenuItems = valuebar.IconMenu:GetItems()

                valuebar.IconNames = { "Checkmark", "Undecided", "Ready", "Not_Ready"}
                for _, iconName in pairs(valuebar.IconNames) do
                    local menuItem = Turbine.UI.MenuItem(iconName)
                    menuItem.Click = function()
                        valuebar.iconButton:SetText(iconName)
                    end 
                    valuebar.IconMenuItems:Add(menuItem)
                end
                valuebar.IconMenu:ShowMenu()
            end
        end

        optionsHeight = optionsHeight + 25

        valuebar.iconTurnOnCheckbox = Turbine.UI.Lotro.CheckBox()
        valuebar.iconTurnOnCheckbox:SetParent(valuebar.optionsControl)
        valuebar.iconTurnOnCheckbox:SetSize(200, 20)
        valuebar.iconTurnOnCheckbox:SetPosition(0, optionsHeight)
        valuebar.iconTurnOnCheckbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.iconTurnOnCheckbox:SetText("Set Icon Invisible")

        optionsHeight = optionsHeight + 40

        valuebar.partyBoxTimerCheckbox = Turbine.UI.Lotro.CheckBox()
        valuebar.partyBoxTimerCheckbox:SetParent(valuebar.optionsControl)
        valuebar.partyBoxTimerCheckbox:SetSize(200, 20)
        valuebar.partyBoxTimerCheckbox:SetPosition(0, optionsHeight)
        valuebar.partyBoxTimerCheckbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.partyBoxTimerCheckbox:SetText("Start Box Timer")

        valuebar.partyBoxTimerTextbox = Turbine.UI.Lotro.TextBox()
        valuebar.partyBoxTimerTextbox:SetParent(valuebar.optionsControl)
        valuebar.partyBoxTimerTextbox:SetSize(100, 20)
        valuebar.partyBoxTimerTextbox:SetPosition(200, optionsHeight)
        valuebar.partyBoxTimerTextbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.partyBoxTimerTextbox:SetText("Time")

        valuebar.partyBoxTimerButton = Turbine.UI.Lotro.Button()
        valuebar.partyBoxTimerButton:SetParent(valuebar.optionsControl)
        valuebar.partyBoxTimerButton:SetSize(200, 20)
        valuebar.partyBoxTimerButton:SetPosition(400, optionsHeight)
        valuebar.partyBoxTimerButton:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.partyBoxTimerButton:SetText("Top Right")

        valuebar.partyBoxTimerButton.Click = function()
            if valuebar.boxTimerMenu then
                valuebar.boxTimerMenu:ShowMenu()
            else
                valuebar.boxTimerMenu = Turbine.UI.ContextMenu()
                valuebar.boxTimerMenuItems = valuebar.boxTimerMenu:GetItems()

                valuebar.partyBoxNames = { "Top Right", "Top Left", "Bottom Left", "Bottom Right"}
                for _, boxName in pairs(valuebar.partyBoxNames) do
                    local menuItem = Turbine.UI.MenuItem(boxName)
                    menuItem.Click = function()
                        valuebar.partyBoxTimerButton:SetText(boxName)
                    end 
                    valuebar.boxTimerMenuItems:Add(menuItem)
                end
                valuebar.boxTimerMenu:ShowMenu()
            end
        end

        optionsHeight = optionsHeight + 40

        valuebar.affectAllPartyMembersCheckbox = Turbine.UI.Lotro.CheckBox()
        valuebar.affectAllPartyMembersCheckbox:SetParent(valuebar.optionsControl)
        valuebar.affectAllPartyMembersCheckbox:SetSize(200, 20)
        valuebar.affectAllPartyMembersCheckbox:SetPosition(0, optionsHeight)
        valuebar.affectAllPartyMembersCheckbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.affectAllPartyMembersCheckbox:SetText("Affect all party members")

        valuebar.partyLeaderCheckbox = Turbine.UI.Lotro.CheckBox()
        valuebar.partyLeaderCheckbox:SetParent(valuebar.optionsControl)
        valuebar.partyLeaderCheckbox:SetSize(200, 20)
        valuebar.partyLeaderCheckbox:SetPosition(200, optionsHeight)
        valuebar.partyLeaderCheckbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.partyLeaderCheckbox:SetText("Only if party leader")

        optionsHeight = optionsHeight + 25

    end

    if UIType == "TimerGroup" or (UIType == "Timer" and triggerType == "EffectAdded_Target") or UIType == "BuffBar" or UIType == "BuffBar_Target" then
        valuebar.uniqueCheckBox = Turbine.UI.Lotro.CheckBox()
        valuebar.uniqueCheckBox:SetParent(valuebar.optionsControl)
        valuebar.uniqueCheckBox:SetSize(100, 20)
        valuebar.uniqueCheckBox:SetPosition(width - 100, optionsHeight)
        valuebar.uniqueCheckBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.uniqueCheckBox:SetText("Unique")

        valuebar.uniqueInfoShow = InfoButton(valuebar.optionsControl, width, width - 16 - 100, optionsHeight + 2, "Set this trigger as unique so it can not create multiple instances of the same trigger while the another trigger of the same type is still active.", optionPage.infoWindow)

        if UIType == "TimerGroup" then
            valuebar.overrideInfoCheckBox = Turbine.UI.Lotro.CheckBox()
            valuebar.overrideInfoCheckBox:SetParent(valuebar.optionsControl)
            valuebar.overrideInfoCheckBox:SetSize(100, 20)
            valuebar.overrideInfoCheckBox:SetPosition(width - 100, optionsHeight + 20)
            valuebar.overrideInfoCheckBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            valuebar.overrideInfoCheckBox:SetText("Override")
    
            valuebar.overrideInfo = InfoButton(valuebar.optionsControl, width, width - 16 - 100, optionsHeight + 2 + 20, "This will override a timer in the list if a duplicate already exist instead of creating a new one. This requires the unique option to be enabled.", optionPage.infoWindow)
        end
    end

    if UIType == "BuffBar" or UIType == "BuffBar_Target" then
        valuebar.highlightCheckBox = Turbine.UI.Lotro.CheckBox()
        valuebar.highlightCheckBox:SetParent(valuebar.optionsControl)
        valuebar.highlightCheckBox:SetSize(100, 20)
        valuebar.highlightCheckBox:SetPosition(width - 100, optionsHeight + 20)
        valuebar.highlightCheckBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.highlightCheckBox:SetText("Highlight")
    end

    optionsHeight = optionsHeight + 40

    if UIType == "BuffBar" then

        valuebar.buffbarTextLabelLabel = Turbine.UI.Label()
        valuebar.buffbarTextLabelLabel:SetParent(valuebar.optionsControl)
        valuebar.buffbarTextLabelLabel:SetSize(60, 20)
        valuebar.buffbarTextLabelLabel:SetPosition(0, optionsHeight)
        valuebar.buffbarTextLabelLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.buffbarTextLabelLabel:SetText("Text:")
    
        valuebar.buffbarTextLabelBox = Turbine.UI.Lotro.TextBox()
        valuebar.buffbarTextLabelBox:SetParent(valuebar.optionsControl)
        valuebar.buffbarTextLabelBox:SetSize(350, 20)
        valuebar.buffbarTextLabelBox:SetPosition(100, optionsHeight)
        valuebar.buffbarTextLabelBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)

        optionsHeight = optionsHeight + 25

        valuebar.buffbarTextLabelAlignmentLabel = Turbine.UI.Label()
        valuebar.buffbarTextLabelAlignmentLabel:SetParent(valuebar.optionsControl)
        valuebar.buffbarTextLabelAlignmentLabel:SetSize(200, 20)
        valuebar.buffbarTextLabelAlignmentLabel:SetPosition(0, optionsHeight)
        valuebar.buffbarTextLabelAlignmentLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.buffbarTextLabelAlignmentLabel:SetText("Text Alignment")
    
        valuebar.buffbarTextLabelAlignmentMenu = Turbine.UI.Lotro.Button()
        valuebar.buffbarTextLabelAlignmentMenu:SetParent(valuebar.optionsControl)
        valuebar.buffbarTextLabelAlignmentMenu:SetSize(200, 20)
        valuebar.buffbarTextLabelAlignmentMenu:SetPosition(150, optionsHeight)
        valuebar.buffbarTextLabelAlignmentMenu:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.buffbarTextLabelAlignmentMenu:SetText("MiddleCenter")
    
        valuebar.categoryShowInfo = InfoButton(valuebar.optionsControl, width, 350, optionsHeight + 2, "The place on the label where the duration text is placed.", optionPage.infoWindow)
    
        valuebar.menu = Turbine.UI.ContextMenu()
        valuebar.menuItems = valuebar.menu:GetItems()
    
        local sortedKeys = {}
        for key, _ in pairs(Turbine.UI.ContentAlignment) do table.insert( sortedKeys, key ) end
        table.sort( sortedKeys )
    
        for key, name in pairs(sortedKeys) do
            local menuItem = Turbine.UI.MenuItem( name )
    
            menuItem.Click = function()
                valuebar.buffbarTextLabelAlignmentMenu:SetText(name)
            end
            
            valuebar.menuItems:Add(menuItem)
        end
    
        valuebar.buffbarTextLabelAlignmentMenu.Click = function()
            valuebar.menu:ShowMenu()
        end
    
        optionsHeight = optionsHeight + 25
    
        valuebar.buffbarTextLabelFontLabel = Turbine.UI.Label()
        valuebar.buffbarTextLabelFontLabel:SetParent(valuebar.optionsControl)
        valuebar.buffbarTextLabelFontLabel:SetSize(200, 20)
        valuebar.buffbarTextLabelFontLabel:SetPosition(0, optionsHeight)
        valuebar.buffbarTextLabelFontLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.buffbarTextLabelFontLabel:SetText("Text Font:")
    
        valuebar.buffbarTextLabelFontMenu = Turbine.UI.Lotro.Button()
        valuebar.buffbarTextLabelFontMenu:SetParent(valuebar.optionsControl)
        valuebar.buffbarTextLabelFontMenu:SetSize(200, 20)
        valuebar.buffbarTextLabelFontMenu:SetPosition(150, optionsHeight)
        valuebar.buffbarTextLabelFontMenu:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.buffbarTextLabelFontMenu:SetText("Verdana14")
    
        valuebar.fontmenu = Turbine.UI.ContextMenu()
        valuebar.fontmenuItems = valuebar.fontmenu:GetItems()
    
        local fontsortedKeys = {}
        for key, _ in pairs(Turbine.UI.Lotro.Font) do table.insert( fontsortedKeys, key ) end
        table.sort( fontsortedKeys )
    
        for key, name in pairs(fontsortedKeys) do
            local menuItem = Turbine.UI.MenuItem( name )
    
            menuItem.Click = function()
                valuebar.buffbarTextLabelFontMenu:SetText(name)
            end
            
            valuebar.fontmenuItems:Add(menuItem)
        end
    
        valuebar.buffbarTextLabelFontMenu.Click = function()
            valuebar.fontmenu:ShowMenu()
        end

        optionsHeight = optionsHeight + 25
    end


    if UIType == "TimerGroup" then
        valuebar.increasingCheckbox = Turbine.UI.Lotro.CheckBox()
        valuebar.increasingCheckbox:SetParent(valuebar.optionsControl)
        valuebar.increasingCheckbox:SetSize(100, 20)
        valuebar.increasingCheckbox:SetPosition(width - 100, optionsHeight + 20)
        valuebar.increasingCheckbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.increasingCheckbox:SetText("Increase")

        
    optionsHeight = optionsHeight + 20
    end


    if triggerType == "FightPhase" then
        valuebar.FightPhaseBox = Turbine.UI.Lotro.TextBox()
        valuebar.FightPhaseBox:SetParent(valuebar.optionsControl)
        valuebar.FightPhaseBox:SetSize(110, 20)
        valuebar.FightPhaseBox:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
        valuebar.FightPhaseBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.FightPhaseBox:SetMouseVisible(false)
        valuebar.FightPhaseBox:SetPosition(0, optionsHeight)
        valuebar.FightPhaseBox:SetMultiline(false)
        valuebar.FightPhaseBox:SetText("Phase")

        valuebar.uniqueInfoShow = InfoButton(valuebar.optionsControl, width, 110, optionsHeight + 2, "The phase number specifies at what phase in the fight this trigger activates. A fight will start in phase 1 and might have additional phases as marked by the blue text popup.", optionPage.infoWindow)
    end

    if string.find(triggerType, "Fight") then
        valuebar.fightTierBox = Turbine.UI.Lotro.TextBox()
        valuebar.fightTierBox:SetParent(valuebar.optionsControl)
        valuebar.fightTierBox:SetSize(100, 20)
        valuebar.fightTierBox:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
        valuebar.fightTierBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.fightTierBox:SetMouseVisible(false)
        valuebar.fightTierBox:SetPosition(200, optionsHeight)
        valuebar.fightTierBox:SetMultiline(false)
        valuebar.fightTierBox:SetText("Tier")

        valuebar.fightTierOverrideBox = Turbine.UI.Lotro.CheckBox()
        valuebar.fightTierOverrideBox:SetParent(valuebar.optionsControl)
        valuebar.fightTierOverrideBox:SetSize(100, 20)
        valuebar.fightTierOverrideBox:SetPosition(320, optionsHeight)
        valuebar.fightTierOverrideBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.fightTierOverrideBox:SetChecked(true)
        valuebar.fightTierOverrideBox:SetText("All tiers")

        valuebar.uniqueInfoShow = InfoButton(valuebar.optionsControl, width, 300, optionsHeight + 2, "Here you can specify the trigger to only activate on a specific tier. This can be overwritten with the checkbox which will make sure the trigger will work on any tier. Helpful for certain triggers that have dynamic timings based on tier.", optionPage.infoWindow)

        optionsHeight = optionsHeight + 20
    end

    if UIType == "Event Keyword" and triggerType == "PartyChat" then
        valuebar.onlyPartyLeaderCheckbox = Turbine.UI.Lotro.CheckBox()
        valuebar.onlyPartyLeaderCheckbox:SetParent(valuebar.optionsControl)
        valuebar.onlyPartyLeaderCheckbox:SetSize(300, 20)
        valuebar.onlyPartyLeaderCheckbox:SetPosition(0, optionsHeight)
        valuebar.onlyPartyLeaderCheckbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.onlyPartyLeaderCheckbox:SetChecked(false)
        valuebar.onlyPartyLeaderCheckbox:SetText("Only from party leader")

        
        optionsHeight = optionsHeight + 25
    end

    if UIType == "BuffBar" then
        
        valuebar.lowerWiggleLabel = Turbine.UI.Label()
        valuebar.lowerWiggleLabel:SetParent(valuebar.optionsControl)
        valuebar.lowerWiggleLabel:SetSize(200, 20)
        valuebar.lowerWiggleLabel:SetPosition(0, optionsHeight)
        valuebar.lowerWiggleLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.lowerWiggleLabel:SetText("Wiggle Stop Time:")
    
        valuebar.lowerWiggleBox = Turbine.UI.Lotro.TextBox()
        valuebar.lowerWiggleBox:SetParent(valuebar.optionsControl)
        valuebar.lowerWiggleBox:SetSize(100, 20)
        valuebar.lowerWiggleBox:SetPosition(200, optionsHeight)
        valuebar.lowerWiggleBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)

        valuebar.lowerWiggleInfo = InfoButton(valuebar.optionsControl, width, 300, optionsHeight + 2, "A duration value above this value and below the upper bound the wiggle will active.", optionPage.infoWindow)

        optionsHeight = optionsHeight + 25
        
        valuebar.upperWiggleLabel = Turbine.UI.Label()
        valuebar.upperWiggleLabel:SetParent(valuebar.optionsControl)
        valuebar.upperWiggleLabel:SetSize(200, 20)
        valuebar.upperWiggleLabel:SetPosition(0, optionsHeight)
        valuebar.upperWiggleLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.upperWiggleLabel:SetText("Wiggle Start Time:")
    
        valuebar.upperWiggleBox = Turbine.UI.Lotro.TextBox()
        valuebar.upperWiggleBox:SetParent(valuebar.optionsControl)
        valuebar.upperWiggleBox:SetSize(100, 20)
        valuebar.upperWiggleBox:SetPosition(200, optionsHeight)
        valuebar.upperWiggleBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)

        valuebar.upperWiggleInfo = InfoButton(valuebar.optionsControl, width, 300, optionsHeight + 2, "A duration below this value will activate the wiggle until it reaches the wiggle lower bound", optionPage.infoWindow)

        optionsHeight = optionsHeight + 25

        valuebar.alwaysWiggleBox = Turbine.UI.Lotro.CheckBox()
        valuebar.alwaysWiggleBox:SetParent(valuebar.optionsControl)
        valuebar.alwaysWiggleBox:SetSize(200, 20)
        valuebar.alwaysWiggleBox:SetPosition(320, optionsHeight)
        valuebar.alwaysWiggleBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.alwaysWiggleBox:SetText("Always wiggle")

        valuebar.alwaysWiggleInfo = InfoButton(valuebar.optionsControl, width, 300, optionsHeight + 2, "Always wiggle.", optionPage.infoWindow)

        optionsHeight = optionsHeight + 25
    end

    if UIType == "Timer" then
        valuebar.timerChangeTextCheckbox = Turbine.UI.Lotro.CheckBox()
        valuebar.timerChangeTextCheckbox:SetParent(valuebar.optionsControl)
        valuebar.timerChangeTextCheckbox:SetSize(200, 20)
        valuebar.timerChangeTextCheckbox:SetPosition(0, optionsHeight)
        valuebar.timerChangeTextCheckbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.timerChangeTextCheckbox:SetText("Change text")

        valuebar.timerChangeTextbox = Turbine.UI.Lotro.TextBox()
        valuebar.timerChangeTextbox:SetParent(valuebar.optionsControl)
        valuebar.timerChangeTextbox:SetSize(400, 20)
        valuebar.timerChangeTextbox:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
        valuebar.timerChangeTextbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.timerChangeTextbox:SetMouseVisible(false)
        valuebar.timerChangeTextbox:SetPosition(200, optionsHeight)
        valuebar.timerChangeTextbox:SetMultiline(false)

        optionsHeight = optionsHeight + 45

        valuebar.timerChangeIconheckbox = Turbine.UI.Lotro.CheckBox()
        valuebar.timerChangeIconheckbox:SetParent(valuebar.optionsControl)
        valuebar.timerChangeIconheckbox:SetSize(200, 20)
        valuebar.timerChangeIconheckbox:SetPosition(0, optionsHeight)
        valuebar.timerChangeIconheckbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.timerChangeIconheckbox:SetText("Change icon")

        optionsHeight = optionsHeight + 25

        valuebar.timerTimerIconBox = Turbine.UI.Control()
        valuebar.timerTimerIconBox:SetParent(valuebar.optionsControl)
        valuebar.timerTimerIconBox:SetPosition(0, optionsHeight)
        valuebar.timerTimerIconBox:SetSize(32,32)
        valuebar.timerTimerIconBox:SetBlendMode(Turbine.UI.BlendMode.AlphaBlend)
        valuebar.timerTimerIconBox:SetBackground(BackgroundHandler:GetBackground(0x41007F41))
        valuebar.timerTimerIconBox:SetVisible(true)

        valuebar.timerTimerIconTextBox = Turbine.UI.Lotro.TextBox()
        valuebar.timerTimerIconTextBox:SetParent(valuebar.optionsControl)
        valuebar.timerTimerIconTextBox:SetSize(110, 30)
        valuebar.timerTimerIconTextBox:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
        valuebar.timerTimerIconTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.timerTimerIconTextBox:SetMouseVisible(false)
        valuebar.timerTimerIconTextBox:SetPosition(40, optionsHeight)
        valuebar.timerTimerIconTextBox:SetMultiline(false)
        valuebar.timerTimerIconTextBox:SetText(0x41007F41)

        valuebar.timerTimerIconBox.MouseClick = function()
            local iconWindow = optionPage:GetIconWindow()
            iconWindow:SetVisible(true) 
            iconWindow:Register(valuebar.timerTimerIconBox, valuebar.timerTimerIconTextBox)
        end

        valuebar.timerTimerIconBox.MouseDoubleClick = function()
            valuebar.timerTimerIconBox:SetBackground(BackgroundHandler:GetBackground(0x41007F41))
            valuebar.timerTimerIconTextBox:SetText(0x41007F41)
        end

        optionsHeight = optionsHeight + 45
    end

    if triggerType == "PlayerHits" or triggerType == "EnemyHits" then
        valuebar.triggerOnResist = Turbine.UI.Lotro.CheckBox()
        valuebar.triggerOnResist:SetParent(valuebar.optionsControl)
        valuebar.triggerOnResist:SetSize(300, 20)
        valuebar.triggerOnResist:SetPosition(0, optionsHeight)
        valuebar.triggerOnResist:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.triggerOnResist:SetText("Also trigger on resist/miss")

        valuebar.onlyTriggerOnResist = Turbine.UI.Lotro.CheckBox()
        valuebar.onlyTriggerOnResist:SetParent(valuebar.optionsControl)
        valuebar.onlyTriggerOnResist:SetSize(230, 20)
        valuebar.onlyTriggerOnResist:SetPosition(300, optionsHeight)
        valuebar.onlyTriggerOnResist:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.onlyTriggerOnResist:SetText("Only trigger on resist/miss")

        optionsHeight = optionsHeight + 25
    end

    if string.find(triggerType, "CCBreak") then
        valuebar.ccTypeTextBox = Turbine.UI.Lotro.TextBox()
        valuebar.ccTypeTextBox:SetParent(valuebar.optionsControl)
        valuebar.ccTypeTextBox:SetSize(100, 20)
        valuebar.ccTypeTextBox:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
        valuebar.ccTypeTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.ccTypeTextBox:SetMouseVisible(false)
        valuebar.ccTypeTextBox:SetPosition(0, optionsHeight)
        valuebar.ccTypeTextBox:SetMultiline(false)
        valuebar.ccTypeTextBox:SetText("CC type")

        valuebar.ccTypeOverrideBox = Turbine.UI.Lotro.CheckBox()
        valuebar.ccTypeOverrideBox:SetParent(valuebar.optionsControl)
        valuebar.ccTypeOverrideBox:SetSize(120, 20)
        valuebar.ccTypeOverrideBox:SetPosition(100, optionsHeight)
        valuebar.ccTypeOverrideBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.ccTypeOverrideBox:SetText("All CC types")

        valuebar.cctypeInfoShow = InfoButton(valuebar.optionsControl, width, 220, optionsHeight + 2, "The trigger will only fire if the type of crowd control that is broken matches this type. If all types is selected it will fire for any type that is detected. The CC type are all spelled without a capital, for example \"daze\".", optionPage.infoWindow)

        optionsHeight = optionsHeight + 20
    end

    if UIType == "TimerGroup" or UIType == "Timer" or UIType == "Countdown" or UIType == "Alert" or UIType == "AlertGroup" or UIType == "Circle Timer" then
        valuebar.eventTriggerTextbox = Turbine.UI.Lotro.TextBox()
        valuebar.eventTriggerTextbox:SetParent(valuebar.optionsControl)
        valuebar.eventTriggerTextbox:SetSize(200, 20)
        valuebar.eventTriggerTextbox:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
        valuebar.eventTriggerTextbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.eventTriggerTextbox:SetMouseVisible(false)
        valuebar.eventTriggerTextbox:SetPosition(0, optionsHeight)
        valuebar.eventTriggerTextbox:SetMultiline(false)
        valuebar.eventTriggerTextbox:SetText("Event Keyword")

        valuebar.eventTriggerInfoShow = InfoButton(valuebar.optionsControl, width, 220, optionsHeight + 2, "This event will fire when the current trigger expires. For example, when a timer runs out this event will fire. This event will be applied to the current primeUI and all UI elements that have a TriggerEvent with this keyword will fire. This allows you to fire events at the end of other events, or create loops.", optionPage.infoWindow)

        optionsHeight = optionsHeight + 20
    end

    if UIType == "User Variables" then
        valuebar.typeButton = Turbine.UI.Lotro.Button()
        valuebar.typeButton:SetParent(valuebar.optionsControl)
        valuebar.typeButton:SetSize(100, 20)
        valuebar.typeButton:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.typeButton:SetPosition(0, optionsHeight)
        valuebar.typeButton:SetText("Type")

        valuebar.typeMenu = UI.DropDownMenuControl(nil, 200, "Types")

        valuebar.typeMenu:AddItem("boolean", 
        function()
            valuebar.typeButton:SetText("boolean")
            valuebar.typeMenu:ToggleVisible()
        end)

        valuebar.typeMenu:AddItem("number", 
        function()
            valuebar.typeButton:SetText("number")
            valuebar.typeMenu:ToggleVisible()
        end)

        valuebar.typeMenu:AddItem("string", 
        function()
            valuebar.typeButton:SetText("string")
            valuebar.typeMenu:ToggleVisible()
        end)
    
        valuebar.typeButton.Click = function()
            valuebar.typeMenu:ToggleVisible()
        end

        optionsHeight = optionsHeight + 20
    end

    if UIType == "TimerIconGroup" then

        valuebar.timerIconGroupTextLabel = Turbine.UI.Label()
        valuebar.timerIconGroupTextLabel:SetParent(valuebar.optionsControl)
        valuebar.timerIconGroupTextLabel:SetSize(100, 20)
        valuebar.timerIconGroupTextLabel:SetPosition(0, optionsHeight)
        valuebar.timerIconGroupTextLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.timerIconGroupTextLabel:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
        valuebar.timerIconGroupTextLabel:SetText("Text")

        valuebar.timerIconGroupTextTextBox = Turbine.UI.Lotro.TextBox()
        valuebar.timerIconGroupTextTextBox:SetParent(valuebar.optionsControl)
        valuebar.timerIconGroupTextTextBox:SetSize(60, 20)
        valuebar.timerIconGroupTextTextBox:SetPosition(100, optionsHeight)
        valuebar.timerIconGroupTextTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.timerIconGroupTextTextBox:SetText("")

        optionsHeight = optionsHeight + 20

        valuebar.timerIconGroupInvisibleActive = Turbine.UI.Lotro.CheckBox()
        valuebar.timerIconGroupInvisibleActive:SetParent(valuebar.optionsControl)
        valuebar.timerIconGroupInvisibleActive:SetSize(300, 20)
        valuebar.timerIconGroupInvisibleActive:SetPosition(0, optionsHeight)
        valuebar.timerIconGroupInvisibleActive:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.timerIconGroupInvisibleActive:SetText("Invisible while active")

        optionsHeight = optionsHeight + 20

        valuebar.timerIconGroupInvisibleNotActive = Turbine.UI.Lotro.CheckBox()
        valuebar.timerIconGroupInvisibleNotActive:SetParent(valuebar.optionsControl)
        valuebar.timerIconGroupInvisibleNotActive:SetSize(300, 20)
        valuebar.timerIconGroupInvisibleNotActive:SetPosition(0, optionsHeight)
        valuebar.timerIconGroupInvisibleNotActive:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.timerIconGroupInvisibleNotActive:SetText("Invisible while not active")

        optionsHeight = optionsHeight + 20

        valuebar.timerIconGroupIconBox = Turbine.UI.Control()
        valuebar.timerIconGroupIconBox:SetParent(valuebar.optionsControl)
        valuebar.timerIconGroupIconBox:SetPosition(0, optionsHeight)
        valuebar.timerIconGroupIconBox:SetSize(32,32)
        valuebar.timerIconGroupIconBox:SetBlendMode(Turbine.UI.BlendMode.AlphaBlend)
        valuebar.timerIconGroupIconBox:SetBackground(BackgroundHandler:GetBackground(0x41007F41))
        valuebar.timerIconGroupIconBox:SetVisible(true)

        valuebar.timerIconGroupTextBox = Turbine.UI.Lotro.TextBox()
        valuebar.timerIconGroupTextBox:SetParent(valuebar.optionsControl)
        valuebar.timerIconGroupTextBox:SetSize(110, 30)
        valuebar.timerIconGroupTextBox:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
        valuebar.timerIconGroupTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.timerIconGroupTextBox:SetMouseVisible(false)
        valuebar.timerIconGroupTextBox:SetPosition(40, optionsHeight)
        valuebar.timerIconGroupTextBox:SetMultiline(false)
        valuebar.timerIconGroupTextBox:SetText(0x41007F41)

        valuebar.timerIconGroupIconBox.MouseClick = function()
            local iconWindow = optionPage:GetIconWindow()
            iconWindow:SetVisible(true) 
            iconWindow:Register(valuebar.timerIconGroupIconBox, valuebar.timerIconGroupTextBox)
        end

        optionsHeight = optionsHeight + 40

        valuebar.timerIconGroupVariableNameLabel = Turbine.UI.Label()
        valuebar.timerIconGroupVariableNameLabel:SetParent(valuebar.optionsControl)
        valuebar.timerIconGroupVariableNameLabel:SetSize(150, 20)
        valuebar.timerIconGroupVariableNameLabel:SetPosition(0, optionsHeight)
        valuebar.timerIconGroupVariableNameLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.timerIconGroupVariableNameLabel:SetTextAlignment(Turbine.UI.ContentAlignment.LeftCenter)
        valuebar.timerIconGroupVariableNameLabel:SetText("Variable Name")

        valuebar.timerIconGroupVariableNameTextBox = Turbine.UI.Lotro.TextBox()
        valuebar.timerIconGroupVariableNameTextBox:SetParent(valuebar.optionsControl)
        valuebar.timerIconGroupVariableNameTextBox:SetSize(200, 20)
        valuebar.timerIconGroupVariableNameTextBox:SetPosition(150, optionsHeight)
        valuebar.timerIconGroupVariableNameTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.timerIconGroupVariableNameTextBox:SetText("")

        valuebar.timerIconGroupVariableNameInfoShow = InfoButton(valuebar.optionsControl, width, 350, optionsHeight + 2, "If there is a name entered here you can target the same icon for different triggers. For example if you have different stacks you want to track with the same icon you can set the same variable name for all those triggers so the old icon will be overwritten instead of more created.", optionPage.infoWindow)

        optionsHeight = optionsHeight + 20

        valuebar.timerIconGroupSortOrderLabel = Turbine.UI.Label()
        valuebar.timerIconGroupSortOrderLabel:SetParent(valuebar.optionsControl)
        valuebar.timerIconGroupSortOrderLabel:SetSize(150, 20)
        valuebar.timerIconGroupSortOrderLabel:SetPosition(0, optionsHeight)
        valuebar.timerIconGroupSortOrderLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.timerIconGroupSortOrderLabel:SetTextAlignment(Turbine.UI.ContentAlignment.LeftCenter)
        valuebar.timerIconGroupSortOrderLabel:SetText("Static Sort Order")

        valuebar.timerIconGroupSortOrderTextBox = Turbine.UI.Lotro.TextBox()
        valuebar.timerIconGroupSortOrderTextBox:SetParent(valuebar.optionsControl)
        valuebar.timerIconGroupSortOrderTextBox:SetSize(60, 20)
        valuebar.timerIconGroupSortOrderTextBox:SetPosition(150, optionsHeight)
        valuebar.timerIconGroupSortOrderTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.timerIconGroupSortOrderTextBox:SetText("0")

        valuebar.timerIconGroupSortOrderInfoShow = InfoButton(valuebar.optionsControl, width, 300, optionsHeight + 2, "A special sort order for static ordering in case a specific order is desired. To use this order add your priority number here and enable static mode and use static order under toggles.", optionPage.infoWindow)


        optionsHeight = optionsHeight + 20
    end

    if UIType == "Timer" or UIType == "TimerGroup" then

        valuebar.timerNewColourCheckBox = Turbine.UI.Lotro.CheckBox()
        valuebar.timerNewColourCheckBox:SetParent(valuebar.optionsControl)
        valuebar.timerNewColourCheckBox:SetSize(300, 20)
        valuebar.timerNewColourCheckBox:SetPosition(0, optionsHeight)
        valuebar.timerNewColourCheckBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.timerNewColourCheckBox:SetText("Use Different Colour [0-255]")

        optionsHeight = optionsHeight + 20

        valuebar.timerNewColourRedLabel = Turbine.UI.Label()
        valuebar.timerNewColourRedLabel:SetParent(valuebar.optionsControl)
        valuebar.timerNewColourRedLabel:SetSize(20, 20)
        valuebar.timerNewColourRedLabel:SetPosition(0, optionsHeight)
        valuebar.timerNewColourRedLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.timerNewColourRedLabel:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
        valuebar.timerNewColourRedLabel:SetText("R")

        valuebar.timerNewColourRedTextBox = Turbine.UI.Lotro.TextBox()
        valuebar.timerNewColourRedTextBox:SetParent(valuebar.optionsControl)
        valuebar.timerNewColourRedTextBox:SetSize(60, 20)
        valuebar.timerNewColourRedTextBox:SetPosition(20, optionsHeight)
        valuebar.timerNewColourRedTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.timerNewColourRedTextBox:SetText("0")

        valuebar.timerNewColourGreenLabel = Turbine.UI.Label()
        valuebar.timerNewColourGreenLabel:SetParent(valuebar.optionsControl)
        valuebar.timerNewColourGreenLabel:SetSize(20, 20)
        valuebar.timerNewColourGreenLabel:SetPosition(80, optionsHeight)
        valuebar.timerNewColourGreenLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.timerNewColourGreenLabel:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
        valuebar.timerNewColourGreenLabel:SetText("G")

        valuebar.timerNewColourGreenTextBox = Turbine.UI.Lotro.TextBox()
        valuebar.timerNewColourGreenTextBox:SetParent(valuebar.optionsControl)
        valuebar.timerNewColourGreenTextBox:SetSize(60, 20)
        valuebar.timerNewColourGreenTextBox:SetPosition(100, optionsHeight)
        valuebar.timerNewColourGreenTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.timerNewColourGreenTextBox:SetText("0")

        valuebar.timerNewColourBlueLabel = Turbine.UI.Label()
        valuebar.timerNewColourBlueLabel:SetParent(valuebar.optionsControl)
        valuebar.timerNewColourBlueLabel:SetSize(20, 20)
        valuebar.timerNewColourBlueLabel:SetPosition(160, optionsHeight)
        valuebar.timerNewColourBlueLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.timerNewColourBlueLabel:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
        valuebar.timerNewColourBlueLabel:SetText("B")

        valuebar.timerNewColourBlueTextBox = Turbine.UI.Lotro.TextBox()
        valuebar.timerNewColourBlueTextBox:SetParent(valuebar.optionsControl)
        valuebar.timerNewColourBlueTextBox:SetSize(60, 20)
        valuebar.timerNewColourBlueTextBox:SetPosition(180, optionsHeight)
        valuebar.timerNewColourBlueTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.timerNewColourBlueTextBox:SetText("0")
        
        optionsHeight = optionsHeight + 20

        valuebar.multilineCheckBox = Turbine.UI.Lotro.CheckBox()
        valuebar.multilineCheckBox:SetParent(valuebar.optionsControl)
        valuebar.multilineCheckBox:SetSize(300, 20)
        valuebar.multilineCheckBox:SetPosition(0, optionsHeight)
        valuebar.multilineCheckBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        valuebar.multilineCheckBox:SetText("Allow MultiLine Text")

        optionsHeight = optionsHeight + 20
    end


    valuebar.addTriggerEntryButton = Turbine.UI.Lotro.Button()
    valuebar.addTriggerEntryButton:SetParent(valuebar)
    valuebar.addTriggerEntryButton:SetSize(100, 20)
    valuebar.addTriggerEntryButton:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
    valuebar.addTriggerEntryButton:SetPosition(width - 120, optionsHeight)
    valuebar.addTriggerEntryButton:SetText("Add")

    optionsHeight = optionsHeight + 20

    -- Set options control to match all its children
    valuebar.optionsControl:SetSize(width, optionsHeight)

    -- Add listbox for items
    valuebar.listbox = Turbine.UI.ListBox()
    valuebar.listbox:SetParent(valuebar)
    valuebar.listbox:SetSize(width - 10, listboxHeight)
    valuebar.listbox:SetPosition(0, valuebar.optionsControl:GetHeight())
    valuebar.listbox:SetVisible(tablelength(listboxItems) > 0)

    valuebar.Scrollbar = Turbine.UI.Lotro.ScrollBar()
    valuebar.Scrollbar:SetOrientation(Turbine.UI.Orientation.Vertical)
    valuebar.Scrollbar:SetParent(valuebar)
    valuebar.Scrollbar:SetPosition(width - 10, valuebar.optionsControl:GetHeight())
    valuebar.Scrollbar:SetSize(10, listboxHeight)
    valuebar.Scrollbar:SetBackColor(Turbine.UI.Color.DarkSlateGray)
    valuebar.listbox:SetVerticalScrollBar(valuebar.Scrollbar)

    for key, value in spairs(listboxItems, function(t, a, b) return tostring(a) < tostring(b) end) do
        valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(key, value, width - 10, triggerType, UIType, func, valuebar.listbox))
    end

    valuebar:SetSize(width, valuebar.listbox:GetHeight() + valuebar.optionsControl:GetHeight())

    optionsTreeNode:Add(valuebar.optionsControl)

    valuebar.addTriggerEntryButton.Click = function()
        local triggerEntry
        
        if UIType == "Circle Timer" then
            local triggerToken = tostring(valuebar.nameTextBox:GetText())
            if string.find(triggerType, "HealthThreshold") then
                triggerToken = valuebar.thresholdNumberTextBox and tonumber(valuebar.thresholdNumberTextBox:GetText())
            end
            if string.find(triggerType, "Action") then
                triggerToken = tonumber(tostring(valuebar.nameTextBox:GetText()))
            end
            local timeValue = tonumber(valuebar.timeBar:GetText())
            if valuebar.timerCheckBox and valuebar.timerCheckBox:IsChecked() then timeValue = valuebar.timerCheckBox:IsChecked() end
            if not(triggerToken) or not(timeValue) or
            valuebar.thresholdNumberTextBox and not(tonumber(valuebar.thresholdNumberTextBox:GetText())) then
                ChatOutput("Not all fields are correctly filled!")
                return
            end

            triggerEntry = {
                ["Time"] = timeValue,
                ["Unique"] = valuebar.uniqueCheckBox and valuebar.uniqueCheckBox:IsChecked(),
                ["Message"] = valuebar.shownTextInputBox and valuebar.shownTextInputBox:GetText(),
                ["Number"] = valuebar.thresholdNumberTextBox and tonumber(valuebar.thresholdNumberTextBox:GetText()),
                ["Operator"] = valuebar.thresholdBrowseButton and valuebar.thresholdBrowseButton:GetText(),
                ["Event_Keyword"] = valuebar.eventTriggerTextbox and valuebar.eventTriggerTextbox:GetText() ~= "Event Keyword" and valuebar.eventTriggerTextbox:GetText(),
                ["Also_Trigger_On_Resist"] = valuebar.triggerOnResist and valuebar.triggerOnResist:IsChecked(),
                ["Only_Trigger_On_Resist"] = valuebar.onlyTriggerOnResist and valuebar.onlyTriggerOnResist:IsChecked(),
            }
            if func(triggerToken, triggerEntry) then
                return
            end

            valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(triggerToken, triggerEntry, width - 10, triggerType, UIType, func, valuebar.listbox))
            valuebar.listbox:SetVisible(true)

        elseif UIType == "Countdown" or UIType == "SkillLabel" or UIType == "TimerIcon" or UIType == "ValueBar" then
            local triggerToken = tostring(valuebar.nameTextBox:GetText())
            if string.find(triggerType, "HealthThreshold") then
                triggerToken = valuebar.thresholdNumberTextBox and tonumber(valuebar.thresholdNumberTextBox:GetText())
            end
            if string.find(triggerType, "Action") then
                triggerToken = tonumber(tostring(valuebar.nameTextBox:GetText()))
            end
            local timeValue = valuebar.timeBar and tonumber(valuebar.timeBar:GetText())
            if valuebar.timerCheckBox and valuebar.timerCheckBox:IsChecked() then timeValue = valuebar.timerCheckBox:IsChecked() end
            if not(triggerToken) or (not(timeValue) and triggerType ~= "Highlight_On_Effect") or
            valuebar.thresholdNumberTextBox and not(tonumber(valuebar.thresholdNumberTextBox:GetText())) then
                ChatOutput("Not all fields are correctly filled!")
                return
            end
            if valuebar.thresholdNumberTextBox then
                triggerEntry = {
                    ["Countdown"] = timeValue,
                    ["Number"] = valuebar.thresholdNumberTextBox and tonumber(valuebar.thresholdNumberTextBox:GetText()),
                    ["Operator"] = valuebar.thresholdBrowseButton and valuebar.thresholdBrowseButton:GetText(),
                    ["Event_Keyword"] = valuebar.eventTriggerTextbox and valuebar.eventTriggerTextbox:GetText() ~= "Event Keyword" and valuebar.eventTriggerTextbox:GetText(),
                    ["Highlight_Value"] = valuebar.skillLabelHighlightBox and valuebar.skillLabelHighlightBox:IsChecked(),
                    ["Also_Trigger_On_Resist"] = valuebar.triggerOnResist and valuebar.triggerOnResist:IsChecked(),
                    ["Only_Trigger_On_Resist"] = valuebar.onlyTriggerOnResist and valuebar.onlyTriggerOnResist:IsChecked(),
                }
                if func(triggerToken, triggerEntry) then
                    return
                end
                valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(triggerToken, triggerEntry, width - 10, triggerType, UIType, func, valuebar.listbox))
            else
                triggerEntry = {
                    ["Countdown"] = timeValue,
                    ["Event_Keyword"] = valuebar.eventTriggerTextbox and valuebar.eventTriggerTextbox:GetText() ~= "Event Keyword" and valuebar.eventTriggerTextbox:GetText(),
                    ["Highlight_Value"] = valuebar.skillLabelHighlightBox and valuebar.skillLabelHighlightBox:IsChecked(),
                    ["Also_Trigger_On_Resist"] = valuebar.triggerOnResist and valuebar.triggerOnResist:IsChecked(),
                    ["Only_Trigger_On_Resist"] = valuebar.onlyTriggerOnResist and valuebar.onlyTriggerOnResist:IsChecked(),
                }
                if func(triggerToken, triggerEntry) then
                    return
                end
                valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(triggerToken, triggerEntry, width - 10, triggerType, UIType, func, valuebar.listbox))
            end

            valuebar.listbox:SetVisible(true)

        elseif UIType == "Sound" then
            local triggerToken = tostring(valuebar.nameTextBox:GetText())
            if string.find(triggerType, "HealthThreshold") then
                triggerToken = valuebar.thresholdNumberTextBox and tonumber(valuebar.thresholdNumberTextBox:GetText())
            end
            if string.find(triggerType, "Action") then
                triggerToken = tonumber(tostring(valuebar.nameTextBox:GetText()))
            end
            local sound = tostring(valuebar.soundButton:GetText())
            if not(triggerToken) or not(sound) or
            valuebar.thresholdNumberTextBox and not(tonumber(valuebar.thresholdNumberTextBox:GetText())) then
                ChatOutput("Not all fields are correctly filled!")
                return
            end
            if valuebar.thresholdNumberTextBox then
                triggerEntry = {
                    ["Sound"] = sound,
                    ["Number"] = valuebar.thresholdNumberTextBox and tonumber(valuebar.thresholdNumberTextBox:GetText()),
                    ["Operator"] = valuebar.thresholdBrowseButton and valuebar.thresholdBrowseButton:GetText(),
                    ["Also_Trigger_On_Resist"] = valuebar.triggerOnResist and valuebar.triggerOnResist:IsChecked(),
                    ["Only_Trigger_On_Resist"] = valuebar.onlyTriggerOnResist and valuebar.onlyTriggerOnResist:IsChecked(),
                }
                if func(triggerToken, triggerEntry) then
                    return
                end
                valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(triggerToken, triggerEntry, width - 10, triggerType, UIType, func, valuebar.listbox))
            else
                if func(triggerToken, sound) then
                    return
                end
                valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(triggerToken, sound, width - 10, triggerType, UIType, func, valuebar.listbox))
            end

            valuebar.listbox:SetVisible(true)

        elseif UIType == "Icon" or UIType == "Text" then
            local triggerToken = tostring(valuebar.nameTextBox:GetText())
            if triggerType == "HealthThreshold" and valuebar.thresholdNumberTextBox then
                triggerToken = tonumber(valuebar.thresholdNumberTextBox:GetText())
            end
            if string.find(triggerType, "Action") then
                triggerToken = tonumber(tostring(valuebar.nameTextBox:GetText()))
            end
            local showIconValue
            if valuebar.iconModeBox then
                showIconValue = valuebar.iconModeBox:IsChecked()
            end
            if not(triggerToken) or
            valuebar.thresholdNumberTextBox and not(tonumber(valuebar.thresholdNumberTextBox:GetText())) then
                ChatOutput("Not all fields are correctly filled!")
                return
            end
            if valuebar.thresholdBrowseButton then
                triggerEntry = {
                    ["Operator"] = valuebar.thresholdBrowseButton and valuebar.thresholdBrowseButton:GetText(),
                }
                if func(triggerToken, triggerEntry) then
                    return
                end
                valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(triggerToken, triggerEntry, width - 10, triggerType, UIType, func, valuebar.listbox))
            elseif string.find(triggerType, "Invisibility_Event") or string.find(triggerType, "Visibilty_Event") then
                triggerEntry = {
                }
                if func(triggerToken, triggerEntry) then
                    return
                end
                valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(triggerToken, triggerEntry, width - 10, triggerType, UIType, func, valuebar.listbox))
            else
                if func(triggerToken, showIconValue) then
                    return
                end
                valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(triggerToken, showIconValue, width - 10, triggerType, UIType, func, valuebar.listbox))
            end

            
            valuebar.listbox:SetVisible(true)
        elseif UIType == "Note Event" or UIType == "Note Activation" then
            local triggerToken = tostring(valuebar.nameTextBox:GetText())
            if triggerType == "HealthThreshold" and valuebar.thresholdNumberTextBox then
                triggerToken = tonumber(valuebar.thresholdNumberTextBox:GetText())
            end
            if string.find(triggerType, "Action") then
                triggerToken = tonumber(tostring(valuebar.nameTextBox:GetText()))
            end
            local tierInfo
            if valuebar.fightTierBox then
                tierInfo = tonumber(valuebar.fightTierBox:GetText())
                if valuebar.fightTierOverrideBox and valuebar.fightTierOverrideBox:IsChecked() then
                    tierInfo = valuebar.fightTierOverrideBox:IsChecked()
                end
            end

            if not(triggerToken) or
            valuebar.thresholdNumberTextBox and not(tonumber(valuebar.thresholdNumberTextBox:GetText())) then
                ChatOutput("Not all fields are correctly filled!")
                return
            end
            if valuebar.thresholdBrowseButton then
                triggerEntry = {
                    ["Number"] = valuebar.thresholdNumberTextBox and tonumber(valuebar.thresholdNumberTextBox:GetText()),
                    ["Operator"] = valuebar.thresholdBrowseButton and valuebar.thresholdBrowseButton:GetText(),
                    ["Event"] = valuebar.noteEventTriggerIntputBox and tostring(valuebar.noteEventTriggerIntputBox:GetText()),
                    ["Note_Name"] = valuebar.noteActivationNameBox and tostring(valuebar.noteActivationNameBox:GetText())
                }
                if func(triggerToken, triggerEntry) then
                    return
                end
                valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(triggerToken, triggerEntry, width - 10, triggerType, UIType, func, valuebar.listbox))
            elseif string.find(triggerType, "Fight") then
                triggerEntry = {
                    ["Event"] = valuebar.noteEventTriggerIntputBox and tostring(valuebar.noteEventTriggerIntputBox:GetText()),
                    ["Note_Name"] = valuebar.noteActivationNameBox and tostring(valuebar.noteActivationNameBox:GetText()),
                    ["Phase"] = valuebar.FightPhaseBox and tonumber(valuebar.FightPhaseBox:GetText()),
                    ["Boss_Name"] = valuebar.fightButton and tostring(valuebar.fightButton:GetText()),
                    ["Tier_Info"] = tierInfo,
                }

                if func(Turbine.Engine.GetGameTime(), triggerEntry) then
                    return
                end
                valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(Turbine.Engine.GetGameTime(), triggerEntry, width - 10, triggerType, UIType, func, valuebar.listbox))
            elseif UIType == "Note Event" then
                if func(triggerToken, valuebar.noteEventTriggerIntputBox and tostring(valuebar.noteEventTriggerIntputBox:GetText())) then
                    return
                end
                valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(triggerToken, valuebar.noteEventTriggerIntputBox and tostring(valuebar.noteEventTriggerIntputBox:GetText()), width - 10, triggerType, UIType, func, valuebar.listbox))
            elseif UIType == "Note Activation" then
                if func(triggerToken, valuebar.noteActivationNameBox and tostring(valuebar.noteActivationNameBox:GetText())) then
                    return
                end
                valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(triggerToken, valuebar.noteActivationNameBox and tostring(valuebar.noteActivationNameBox:GetText()), width - 10, triggerType, UIType, func, valuebar.listbox))
            end

            valuebar.listbox:SetVisible(true)

        elseif UIType == "TimerGroup"  then
            local triggerToken = tostring(valuebar.nameTextBox:GetText())
            if string.find(triggerType, "Fight") and valuebar.fightButton or string.find(triggerType, "DNF") then
                triggerToken = Turbine.Engine.GetGameTime()--tostring(valuebar.fightButton:GetText())
            end
            if string.find(triggerType, "HealthThreshold") then
                triggerToken = valuebar.thresholdNumberTextBox and tonumber(valuebar.thresholdNumberTextBox:GetText())
            end
            if string.find(triggerType, "Action") then
                triggerToken = tonumber(tostring(valuebar.nameTextBox:GetText()))
            end
            local timeValue = tonumber(valuebar.timeBar:GetText())
            if valuebar.timerCheckBox and valuebar.timerCheckBox:IsChecked() then timeValue = valuebar.timerCheckBox:IsChecked() end
            local iconValue = valuebar.TimerIconTextBox:GetText()
            if valuebar.takeIconFromTriggerBox and valuebar.takeIconFromTriggerBox:IsChecked() == true then iconValue = valuebar.takeIconFromTriggerBox:IsChecked() end
            local iconMatch
            if valuebar.iconMatchBox then iconMatch = valuebar.iconMatchBox:IsChecked() end
            local tierInfo
            if valuebar.fightTierBox then
                tierInfo = tonumber(valuebar.fightTierBox:GetText())
                if valuebar.fightTierOverrideBox and valuebar.fightTierOverrideBox:IsChecked() then
                    tierInfo = valuebar.fightTierOverrideBox:IsChecked()
                end
            end
            local incraseValue = valuebar.increasingCheckbox and valuebar.increasingCheckbox:IsChecked()
            if incraseValue and not(timeValue) then
                timeValue = -1
            end
            local ccType
            if valuebar.ccTypeTextBox then
                ccType = tostring(valuebar.ccTypeTextBox:GetText())
                if valuebar.ccTypeOverrideBox and valuebar.ccTypeOverrideBox:IsChecked() then ccType = valuebar.ccTypeOverrideBox:IsChecked() end
            end
            if not(triggerToken) or (not(timeValue) and not(incraseValue)) or
            valuebar.thresholdNumberTextBox and not(tonumber(valuebar.thresholdNumberTextBox:GetText())) then
                ChatOutput("Not all fields are correctly filled!")
                return
            end
            triggerEntry = {
                ["Time"] = timeValue,
                ["Unique"] = valuebar.uniqueCheckBox:IsChecked(),
                ["Message"] = valuebar.shownTextInputBox:GetText(),
                ["Number"] = valuebar.thresholdNumberTextBox and tonumber(valuebar.thresholdNumberTextBox:GetText()),
                ["Operator"] = valuebar.thresholdBrowseButton and valuebar.thresholdBrowseButton:GetText(),
                ["Icon"] = iconValue,
                ["Match_icon"] = iconMatch,
                ["Phase"] = valuebar.FightPhaseBox and tonumber(valuebar.FightPhaseBox:GetText()),
                ["Boss_Name"] = valuebar.fightButton and tostring(valuebar.fightButton:GetText()),
                ["Tier_Info"] = tierInfo,
                ["Override"] = valuebar.overrideInfoCheckBox and valuebar.overrideInfoCheckBox:IsChecked(),
                ["Event_Keyword"] = valuebar.eventTriggerTextbox and valuebar.eventTriggerTextbox:GetText() ~= "Event Keyword" and valuebar.eventTriggerTextbox:GetText(),
                ["Increasing"] = incraseValue,
                ["CCType"] = ccType,
                ["Also_Trigger_On_Resist"] = valuebar.triggerOnResist and valuebar.triggerOnResist:IsChecked(),
                ["Only_Trigger_On_Resist"] = valuebar.onlyTriggerOnResist and valuebar.onlyTriggerOnResist:IsChecked(),

                ["Use_Custom_Colour"] = valuebar.timerNewColourCheckBox and valuebar.timerNewColourCheckBox:IsChecked(),
                ["Custom_R"] = valuebar.timerNewColourRedTextBox and tonumber(valuebar.timerNewColourRedTextBox:GetText()) or 0,
                ["Custom_G"] = valuebar.timerNewColourGreenTextBox and tonumber(valuebar.timerNewColourGreenTextBox:GetText()) or 0,
                ["Custom_B"] = valuebar.timerNewColourBlueTextBox and tonumber(valuebar.timerNewColourBlueTextBox:GetText()) or 0,
                ["MultiLine"] = valuebar.multilineCheckBox and valuebar.multilineCheckBox:IsChecked(),
            }
            if func(triggerToken, triggerEntry) then
                return
            end

            valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(triggerToken, triggerEntry, width - 10, triggerType, UIType, func, valuebar.listbox))
            valuebar.listbox:SetVisible(true)
        elseif UIType == "BuffBar" or UIType == "BuffBar_Target" or UIType == "Timer" then
            local triggerToken = tostring(valuebar.nameTextBox:GetText())
            if string.find(triggerType, "HealthThreshold") then
                triggerToken = valuebar.thresholdNumberTextBox and tonumber(valuebar.thresholdNumberTextBox:GetText())
            end
            if string.find(triggerType, "Action") then
                triggerToken = tonumber(tostring(valuebar.nameTextBox:GetText()))
            end
            local timeValue = tonumber(valuebar.timeBar:GetText())
            if valuebar.timerCheckBox and valuebar.timerCheckBox:IsChecked() then timeValue = valuebar.timerCheckBox:IsChecked() end
            local iconValue = valuebar.TimerIconTextBox:GetText()
            if valuebar.takeIconFromTriggerBox and valuebar.takeIconFromTriggerBox:IsChecked() == true then iconValue = valuebar.takeIconFromTriggerBox:IsChecked() end
            local iconMatch
            if valuebar.iconMatchBox then iconMatch = valuebar.iconMatchBox:IsChecked() end
            local highlight
            if valuebar.highlightCheckBox then highlight = valuebar.highlightCheckBox:IsChecked() end
            local buffbarTextUsed = valuebar.buffbarTextLabelBox and string.len(valuebar.buffbarTextLabelBox:GetText()) > 0
            local buffbarTextTable = {}

            buffbarTextTable.Text = valuebar.buffbarTextLabelBox and tostring(valuebar.buffbarTextLabelBox:GetText()) or ""
            buffbarTextTable.TextAlignment = valuebar.buffbarTextLabelAlignmentMenu and tostring(valuebar.buffbarTextLabelAlignmentMenu:GetText()) or "MiddleCenter"
            buffbarTextTable.Font = valuebar.buffbarTextLabelFontMenu and tostring(valuebar.buffbarTextLabelFontMenu:GetText()) or "Verdana14"


            if not(triggerToken) or not(timeValue) or
            valuebar.thresholdNumberTextBox and not(tonumber(valuebar.thresholdNumberTextBox:GetText())) then
                ChatOutput("Not all fields are correctly filled!")
                return
            end
            triggerEntry = {
                ["Time"] = timeValue,
                ["Unique"] = valuebar.uniqueCheckBox and valuebar.uniqueCheckBox:IsChecked(),
                ["Icon"] = iconValue,
                ["Fit_Icon"] = iconMatch,
                ["Highlight"] = highlight,
                ["Event_Keyword"] = valuebar.eventTriggerTextbox and valuebar.eventTriggerTextbox:GetText() ~= "Event Keyword" and valuebar.eventTriggerTextbox:GetText(),
                ["Wiggle_Lower"] = valuebar.lowerWiggleBox and tonumber(valuebar.lowerWiggleBox:GetText()) or 0,
                ["Wiggle_Upper"] = valuebar.upperWiggleBox and tonumber(valuebar.upperWiggleBox:GetText()) or 0,
                ["Always_Wiggle"] = valuebar.alwaysWiggleBox and valuebar.alwaysWiggleBox:IsChecked(),
                ["BuffbarTextUsed"] = buffbarTextUsed,
                ["BuffbarTextTable"] = buffbarTextTable,
                ["Also_Trigger_On_Resist"] = valuebar.triggerOnResist and valuebar.triggerOnResist:IsChecked(),
                ["Only_Trigger_On_Resist"] = valuebar.onlyTriggerOnResist and valuebar.onlyTriggerOnResist:IsChecked(),

                ["Change_Text"] = valuebar.timerChangeTextCheckbox and valuebar.timerChangeTextCheckbox:IsChecked(),
                ["Change_Text_Text"] = valuebar.timerChangeTextbox and tostring(valuebar.timerChangeTextbox:GetText()),

                ["Change_Icon"] = valuebar.timerChangeIconheckbox and valuebar.timerChangeIconheckbox:IsChecked(),
                ["Change_Icon_Icon"] = valuebar.timerTimerIconTextBox and tonumber(valuebar.timerTimerIconTextBox:GetText()),

                ["Use_Custom_Colour"] = valuebar.timerNewColourCheckBox and valuebar.timerNewColourCheckBox:IsChecked(),
                ["Custom_R"] = valuebar.timerNewColourRedTextBox and tonumber(valuebar.timerNewColourRedTextBox:GetText()) or 1,
                ["Custom_G"] = valuebar.timerNewColourGreenTextBox and tonumber(valuebar.timerNewColourGreenTextBox:GetText()) or 1,
                ["Custom_B"] = valuebar.timerNewColourBlueTextBox and tonumber(valuebar.timerNewColourBlueTextBox:GetText()) or 1,
            }
            if func(triggerToken, triggerEntry) then
                return
            end

            valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(triggerToken, triggerEntry, width - 10, triggerType, UIType, func, valuebar.listbox))
            valuebar.listbox:SetVisible(true)
        elseif UIType == "Alert" or UIType == "AlertGroup" then
            local triggerToken = tostring(valuebar.nameTextBox:GetText())
            if string.find(triggerType, "HealthThreshold") then
                triggerToken = valuebar.thresholdNumberTextBox and tonumber(valuebar.thresholdNumberTextBox:GetText())
            end
            if string.find(triggerType, "DNF") then
                triggerToken = Turbine.Engine.GetGameTime()
            end
            if triggerType == "HealthThreshold" then
               triggerToken = tostring(tonumber(valuebar.thresholdNumberTextBox:GetText())) .. tostring(valuebar.thresholdBrowseButton:GetText())
            end
            if string.find(triggerType, "Action") then
                triggerToken = tonumber(tostring(valuebar.nameTextBox:GetText()))
            end
            local timeValue = tonumber(valuebar.timeBar:GetText())
            if valuebar.timerCheckBox and valuebar.timerCheckBox:IsChecked() then timeValue = valuebar.timerCheckBox:IsChecked() end
            local iconValue = valuebar.TimerIconTextBox and valuebar.TimerIconTextBox:GetText()
            if valuebar.takeIconFromTriggerBox and valuebar.takeIconFromTriggerBox:IsChecked() == true then iconValue = valuebar.takeIconFromTriggerBox:IsChecked() end
            local iconMatch
            if valuebar.iconMatchBox then iconMatch = valuebar.iconMatchBox:IsChecked() end
            local showIcon 
            if valuebar.showIconBox then showIcon = valuebar.showIconBox:IsChecked() end
            local ccType
            if valuebar.ccTypeTextBox then
                ccType = tostring(valuebar.ccTypeTextBox:GetText())
                if valuebar.ccTypeOverrideBox and valuebar.ccTypeOverrideBox:IsChecked() then ccType = valuebar.ccTypeOverrideBox:IsChecked() end
            end
            if not(triggerToken) or not(timeValue) or
            valuebar.thresholdNumberTextBox and not(tonumber(valuebar.thresholdNumberTextBox:GetText())) then
                ChatOutput("Not all fields are correctly filled!")
                return
            end
            triggerEntry = {
                ["Countdown"] = timeValue,
                ["Text"] = valuebar.shownTextInputBox:GetText(),
                ["Number"] = valuebar.thresholdNumberTextBox and tonumber(valuebar.thresholdNumberTextBox:GetText()),
                ["Operator"] = valuebar.thresholdBrowseButton and valuebar.thresholdBrowseButton:GetText(),
                ["Icon"] = iconValue,
                ["Match_Icon"] = iconMatch,
                ["Show_Icon"] = showIcon,
                ["CCType"] = ccType,
                ["Event_Keyword"] = valuebar.eventTriggerTextbox and valuebar.eventTriggerTextbox:GetText() ~= "Event Keyword" and valuebar.eventTriggerTextbox:GetText(),
                ["Also_Trigger_On_Resist"] = valuebar.triggerOnResist and valuebar.triggerOnResist:IsChecked(),
                ["Only_Trigger_On_Resist"] = valuebar.onlyTriggerOnResist and valuebar.onlyTriggerOnResist:IsChecked(),
            }
            if func(triggerToken, triggerEntry) then
                return
            end

            valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(triggerToken, triggerEntry, width - 10, triggerType, UIType, func, valuebar.listbox))
            valuebar.listbox:SetVisible(true)
        elseif UIType == "MoraleBar" then
            local triggerToken = tostring(valuebar.nameTextBox:GetText())
            if string.find(triggerType, "HealthThreshold") or string.find(triggerType, "Fight") and valuebar.fightButton then
                triggerToken = valuebar.thresholdNumberTextBox and tonumber(valuebar.thresholdNumberTextBox:GetText())
            end
            if triggerToken then
                triggerEntry = {
                    ["Highlight_Colour"] = "Temp",
                }
                if func(triggerToken, triggerEntry) then
                    return
                end

                valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(triggerToken, triggerEntry, width - 10, triggerType, UIType, func, valuebar.listbox))
                valuebar.listbox:SetVisible(true)
            end
        elseif UIType == "Counter" then
            local triggerToken = tostring(valuebar.nameTextBox:GetText())
            if triggerType == "Corruption" then
                triggerToken = Turbine.Engine.GetGameTime()
            end
            if string.find(triggerType, "Action") then
                triggerToken = tonumber(tostring(valuebar.nameTextBox:GetText()))
            end
            if triggerToken then
                triggerEntry = {
                    ["MinVis"] = valuebar.minVisBox and tonumber(tostring(valuebar.minVisBox:GetText())) or 0,
                    ["MaxVis"] = valuebar.maxVisBox and tonumber(tostring(valuebar.maxVisBox:GetText())) or 99999,
                    ["Decrement"] = valuebar.decrementBox and valuebar.decrementBox:IsChecked(),
                    ["Number"] = valuebar.numberTextBox and tonumber(tostring(valuebar.numberTextBox:GetText())) or 0,
                    ["Target"] =  valuebar.targetTextBox and tostring(valuebar.targetTextBox:GetText()) or "",
                    ["EffectName"] = valuebar.effectTextBox and tostring(valuebar.effectTextBox:GetText()) or "",
                    ["StartCount"] = valuebar.startCountBox and tonumber(tostring(valuebar.startCountBox:GetText())) or 0,
                    ["Text"] = valuebar.counterNameBox and tostring(valuebar.counterNameBox:GetText()),
                    ["Condition_Name"] = valuebar.conditionNameTextBox and tostring(valuebar.conditionNameTextBox:GetText()),
                    ["Time"] = valuebar.counterTimeCheckbox and valuebar.counterTimeCheckbox:IsChecked() or valuebar.counterTimeTextBox and tonumber(tostring(valuebar.counterTimeTextBox:GetText())),
                    ["Also_Trigger_On_Resist"] = valuebar.triggerOnResist and valuebar.triggerOnResist:IsChecked(),
                    ["Only_Trigger_On_Resist"] = valuebar.onlyTriggerOnResist and valuebar.onlyTriggerOnResist:IsChecked(),
                }
                if func(triggerToken, triggerEntry) then
                    return
                end

                valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(triggerToken, triggerEntry, width - 10, triggerType, UIType, func, valuebar.listbox))
                valuebar.listbox:SetVisible(true)
            end
        elseif UIType == "TimerIconGroup" then
            local triggerToken = tostring(valuebar.nameTextBox:GetText())
            local timeValue = tonumber(valuebar.timeBar:GetText())
            if valuebar.timerCheckBox and valuebar.timerCheckBox:IsChecked() then timeValue = valuebar.timerCheckBox:IsChecked() end
            if triggerToken then
                triggerEntry = {
                    ["Time"] = timeValue or 0,
                    ["Icon"] = valuebar.timerIconGroupTextBox and tostring(valuebar.timerIconGroupTextBox:GetText()) or "",
                    ["Variable_Name"] = valuebar.timerIconGroupVariableNameTextBox and valuebar.timerIconGroupVariableNameTextBox:GetText() or "",
                    ["Text"] = valuebar.timerIconGroupTextTextBox and tostring(valuebar.timerIconGroupTextTextBox:GetText()) or "",
                    ["Invisible_While_Active"] = valuebar.timerIconGroupInvisibleActive and valuebar.timerIconGroupInvisibleActive:IsChecked(),
                    ["Invisible_While_Not_Active"] = valuebar.timerIconGroupInvisibleNotActive and valuebar.timerIconGroupInvisibleNotActive:IsChecked(),
                    ["Sort_Order"] = valuebar.timerIconGroupSortOrderTextBox and tonumber(tostring(valuebar.timerIconGroupSortOrderTextBox:GetText())) or 0
                }
                if func(triggerToken, triggerEntry) then
                    return
                end

                valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(triggerToken, triggerEntry, width - 10, triggerType, UIType, func, valuebar.listbox))
                valuebar.listbox:SetVisible(true)
            end
        elseif UIType == "Conditions" then
            local triggerToken = tostring(valuebar.nameTextBox:GetText())
            if triggerType == "Resource" or triggerType == "FightPhase" then
                triggerToken = Turbine.Engine.GetGameTime()
            end
            if string.find(triggerType, "Action") then
                triggerToken = tonumber(tostring(valuebar.nameTextBox:GetText()))
            end
            local tierInfo
            if valuebar.fightTierBox then
                tierInfo = tonumber(valuebar.fightTierBox:GetText())
                if valuebar.fightTierOverrideBox and valuebar.fightTierOverrideBox:IsChecked() then
                    tierInfo = valuebar.fightTierOverrideBox:IsChecked()
                end
            end
            if triggerToken then
                triggerEntry = {
                    ["Applications"] = valuebar.applicationBar and tonumber(tostring(valuebar.applicationBar:GetText())) or 1,
                    ["Not_Applied"] = valuebar.notAppliedCheckbox and valuebar.notAppliedCheckbox:IsChecked(),
                    ["Phase"] = valuebar.FightPhaseBox and tonumber(valuebar.FightPhaseBox:GetText()),
                    ["Boss_Name"] = valuebar.fightButton and tostring(valuebar.fightButton:GetText()),
                    ["Tier_Info"] = tierInfo,
                    ["Number"] = valuebar.thresholdNumberTextBox and tonumber(tostring(valuebar.thresholdNumberTextBox:GetText())) or 0,
                    ["Comparator"] = valuebar.thresholdBrowseButton and valuebar.thresholdBrowseButton:GetText(),
                    ["Time"] = valuebar.timeBar and tonumber(tostring(valuebar.timeBar:GetText())),
                    ["Condition_Name"] = valuebar.conditionEventBox and tostring(valuebar.conditionEventBox:GetText()),
                    ["Condition_Value"] = valuebar.conditionEventValueCheckBox and valuebar.conditionEventValueCheckBox:IsChecked() and 1 or 0,
                    ["Also_Trigger_On_Resist"] = valuebar.triggerOnResist and valuebar.triggerOnResist:IsChecked(),
                    ["Only_Trigger_On_Resist"] = valuebar.onlyTriggerOnResist and valuebar.onlyTriggerOnResist:IsChecked(),
                }
                if func(triggerToken, triggerEntry) then
                    return
                end

                valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(triggerToken, triggerEntry, width - 10, triggerType, UIType, func, valuebar.listbox))
                valuebar.listbox:SetVisible(true)
            end
        elseif UIType == "Conditions2" then
            local triggerToken = tostring(valuebar.nameTextBox:GetText())
            if triggerType == "Resource" or triggerType == "FightPhase" then
                triggerToken = Turbine.Engine.GetGameTime()
            end
            if string.find(triggerType, "Action") then
                triggerToken = tonumber(tostring(valuebar.nameTextBox:GetText()))
            end
            local tierInfo
            if valuebar.fightTierBox then
                tierInfo = tonumber(valuebar.fightTierBox:GetText())
                if valuebar.fightTierOverrideBox and valuebar.fightTierOverrideBox:IsChecked() then
                    tierInfo = valuebar.fightTierOverrideBox:IsChecked()
                end
            end
            if triggerToken then
                triggerEntry = {
                    ["Applications"] = valuebar.applicationBar and tonumber(tostring(valuebar.applicationBar:GetText())) or 1,
                    ["Not_Applied"] = valuebar.notAppliedCheckbox and valuebar.notAppliedCheckbox:IsChecked(),
                    ["Phase"] = valuebar.FightPhaseBox and tonumber(valuebar.FightPhaseBox:GetText()),
                    ["Boss_Name"] = valuebar.fightButton and tostring(valuebar.fightButton:GetText()),
                    ["Tier_Info"] = tierInfo,
                    ["Number"] = valuebar.thresholdNumberTextBox and tonumber(tostring(valuebar.thresholdNumberTextBox:GetText())) or 0,
                    ["Comparator"] = valuebar.thresholdBrowseButton and valuebar.thresholdBrowseButton:GetText(),
                    ["Time"] = valuebar.timeBar and tonumber(tostring(valuebar.timeBar:GetText())),
                    ["Condition_Name"] = valuebar.conditionEventBox and tostring(valuebar.conditionEventBox:GetText()),
                    ["Condition_Value"] = valuebar.conditionEventValueCheckBox and valuebar.conditionEventValueCheckBox:IsChecked() and 1 or 0,
                    ["Also_Trigger_On_Resist"] = valuebar.triggerOnResist and valuebar.triggerOnResist:IsChecked(),
                    ["Only_Trigger_On_Resist"] = valuebar.onlyTriggerOnResist and valuebar.onlyTriggerOnResist:IsChecked(),
                }
                if func(triggerToken, triggerEntry) then
                    return
                end

                valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(triggerToken, triggerEntry, width - 10, triggerType, UIType, func, valuebar.listbox))
                valuebar.listbox:SetVisible(true)
            end
        elseif UIType == "Figures" then
            local triggerToken = tostring(valuebar.nameTextBox:GetText())
            if triggerType == "Corruption" then
                triggerToken = Turbine.Engine.GetGameTime()
            end
            if string.find(triggerType, "Action") then
                triggerToken = tonumber(tostring(valuebar.nameTextBox:GetText()))
            end
            if triggerToken then
                triggerEntry = {
                    
                }
                if func(triggerToken, triggerEntry) then
                    return
                end

                valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(triggerToken, triggerEntry, width - 10, triggerType, UIType, func, valuebar.listbox))
                valuebar.listbox:SetVisible(true)
            end
        elseif UIType == "Party_Event" then
            local triggerToken = tostring(valuebar.nameTextBox:GetText())
            if triggerToken then
                triggerEntry = {
                    ["Pattern_Matching"] = valuebar.patternMatchCheckbox and valuebar.patternMatchCheckbox:IsChecked(),

                    ["Highlight_On"] = valuebar.partyHighlightOnCheckbox and valuebar.partyHighlightOnCheckbox:IsChecked(),
                    ["Highlight_On_Time"] = valuebar.partyHighlightOnTextbox and tonumber(valuebar.partyHighlightOnTextbox:GetText()) or 0,
                    ["Highlight_Time_From_Trigger"] = valuebar.partyHighlightOnCheckboxFromSource and partyHighlightOnCheckboxFromSource:IsChecked(),
                    ["Highlight_Off"] = valuebar.partyHighlightOffCheckbox and valuebar.partyHighlightOffCheckbox:IsChecked(),
                    ["Change_Icon_Status"] = valuebar.iconChangeCheckbox and valuebar.iconChangeCheckbox:IsChecked(),
                    ["Icon_Off"] = valuebar.iconTurnOnCheckbox and valuebar.iconTurnOnCheckbox:IsChecked(),
                    ["Icon_Type"] = valuebar.iconButton and valuebar.iconButton:GetText(),

                    ["Start_Box_Timer"] = valuebar.partyBoxTimerCheckbox and valuebar.partyBoxTimerCheckbox:IsChecked(),
                    ["Box_Timer_Time"] = valuebar.partyBoxTimerTextbox and tonumber(valuebar.partyBoxTimerTextbox:GetText()) or 0,
                    ["Box_Timer_Position"] = valuebar.partyBoxTimerButton and tostring(valuebar.partyBoxTimerButton:GetText()),

                    ["Party_Leader"] = valuebar.partyLeaderCheckbox and valuebar.partyLeaderCheckbox:IsChecked(),
                    ["All_Party_Members"] = valuebar.affectAllPartyMembersCheckbox and valuebar.affectAllPartyMembersCheckbox:IsChecked(),

                    ["Use_Match_As_Target"] = valuebar.partyUseMatchAsTarget and valuebar.partyUseMatchAsTarget:IsChecked(),
                }
                if func(triggerToken, triggerEntry) then
                    return
                end

                valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(triggerToken, triggerEntry, width - 10, triggerType, UIType, func, valuebar.listbox))
                valuebar.listbox:SetVisible(true)
            end
        elseif UIType == "Event Keyword" then
            local triggerToken = tostring(valuebar.nameTextBox:GetText())
            if string.find(triggerType, "HealthThreshold") and not(string.find(triggerType, "Target_HealthThreshold")) then
                triggerToken = valuebar.thresholdNumberTextBox and tonumber(valuebar.thresholdNumberTextBox:GetText()) or 0
            elseif string.find(triggerType, "Target_HealthThreshold") then
                triggerToken = Turbine.Engine.GetGameTime()
            elseif triggerType == "Corruption" or string.find(triggerType, "Fight") then
                triggerToken = Turbine.Engine.GetGameTime()
            end
            if string.find(triggerType, "Action") then
                triggerToken = tonumber(tostring(valuebar.nameTextBox:GetText()))
            end

            local tierInfo
            if valuebar.fightTierBox then
                tierInfo = tonumber(valuebar.fightTierBox:GetText())
                if valuebar.fightTierOverrideBox and valuebar.fightTierOverrideBox:IsChecked() then
                    tierInfo = valuebar.fightTierOverrideBox:IsChecked()
                end
            end

            if triggerToken then
                triggerEntry = {
                    ["Target_Name"] = tostring(valuebar.nameTextBox:GetText()),
                    ["Event"] = valuebar.eventKeywordBox and tostring(valuebar.eventKeywordBox:GetText()) or "",
                    ["Number"] = valuebar.thresholdNumberTextBox and tonumber(valuebar.thresholdNumberTextBox:GetText()),
                    ["Operator"] = valuebar.thresholdBrowseButton and valuebar.thresholdBrowseButton:GetText() or "<=",
                    ["Phase"] = valuebar.FightPhaseBox and tonumber(valuebar.FightPhaseBox:GetText()),
                    ["Boss_Name"] = valuebar.fightButton and tostring(valuebar.fightButton:GetText()),
                    ["Tier_Info"] = tierInfo,
                    ["Args"] = valuebar.argBox and valuebar.argBox:GetText() or "",
                    ["Also_Trigger_On_Resist"] = valuebar.triggerOnResist and valuebar.triggerOnResist:IsChecked(),
                    ["Only_Trigger_On_Resist"] = valuebar.onlyTriggerOnResist and valuebar.onlyTriggerOnResist:IsChecked(),
                    ["Pattern_Matching"] = valuebar.patternMatchCheckbox and valuebar.patternMatchCheckbox:IsChecked(),
                    ["Party_Leader_Only"] = valuebar.onlyPartyLeaderCheckbox and valuebar.onlyPartyLeaderCheckbox:IsChecked(),
                    ["Use_Delay"] = valuebar.eventTimeBar and valuebar.eventTimeBar:IsChecked(),
                    ["Delay_Timer"] = valuebar.eventTimeTextBox and tonumber(valuebar.eventTimeTextBox:GetText()) or 0,
                }
                if func(triggerToken, triggerEntry) then
                    return
                end

                valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(triggerToken, triggerEntry, width - 10, triggerType, UIType, func, valuebar.listbox))
                valuebar.listbox:SetVisible(true)
            end

        elseif UIType == "Effect Listbox" then

            local triggerToken = tostring(valuebar.nameTextBox:GetText())
            
            if triggerToken then
                triggerEntry = {
                }
                if func(triggerToken, triggerEntry) then
                    return
                end

                valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(triggerToken, triggerEntry, width - 10, triggerType, UIType, func, valuebar.listbox))
                valuebar.listbox:SetVisible(true)
            end
        elseif UIType == "User Variables" then

            local triggerToken = tostring(valuebar.nameTextBox:GetText())
            
            local valueType = valuebar.typeButton:GetText()

            if valueType == "Type" then return end

            if triggerToken then
                triggerEntry = {
                    ["Type"] = valueType,
                    ["Value"] = valueType == "boolean" and true or valueType == "number" and 0 or valueType == "string" and "" or "",
                }
                if func(triggerToken, triggerEntry) then
                    return
                end

                valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(triggerToken, triggerEntry, width - 10, triggerType, UIType, func, valuebar.listbox))
                valuebar.listbox:SetVisible(true)
            end

        elseif UIType == "GroupVitals" then
            local triggerToken = tostring(valuebar.nameTextBox:GetText())

            triggerEntry = {
                ["Applications"] = valuebar.appliactionNumberBar and tonumber(valuebar.appliactionNumberBar:GetText()) or 1,
                ["Effect_Channel"] = valuebar.groupVitalsQueueName and valuebar.groupVitalsQueueName:GetText() ~= "" and valuebar.groupVitalsQueueName:GetText() or nil,
                ["Icon"] = valuebar.TimerIconTextBox and valuebar.TimerIconTextBox:GetText(),
                ["Match_Icon"] = valuebar.iconMatchBox and valuebar.iconMatchBox:IsChecked(),
            }

            if func(triggerToken, triggerEntry) then
                return
            end

            valuebar.listbox:AddItem(GetListboxTiemPrimeUIEntry(triggerToken, triggerEntry, width - 10, triggerType, UIType, func, valuebar.listbox))
            valuebar.listbox:SetVisible(true)
        end
    end

    optionsTreeNode:Add(valuebar)

    headerNode.Unload = function()
        ClearListbox(valuebar.listbox)
        RecursiveDeletion(valuebar)
        ClearNodes(optionsTreeNode)
    end

    return headerNode
end

function InfoButton(parent, width, x, y, text, infoWindow)
    local SelectButton = Turbine.UI.Control()
	SelectButton:SetParent(parent)
	SelectButton:SetSize(16, 16)
    --SelectButton:SetBackColor(GetRandomColour())
    SelectButton:SetBlendMode(Turbine.UI.BlendMode.AlphaBlend)
    SelectButton:SetBackground(BackgroundHandler:GetBackground(0x41168DAC))
	SelectButton:SetPosition(x, y)
    SelectButton.Text = text
    SelectButton.MouseEnter = function()
        infoWindow:View(SelectButton.Text)
    end

    SelectButton.MouseLeave = function()
        infoWindow:SetVisible(false)
    end

    return SelectButton
end