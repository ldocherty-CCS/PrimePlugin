function GetListboxTiemPrimeUIEntry(key, value, width, triggerType, UIType, func, listbox)
    local listBoxItem = Turbine.UI.Control()
    listBoxItem:SetMouseVisible(false)
    listBoxItem:SetSize(width, 20)
    listBoxItem:SetBackColor(Turbine.UI.Color.Black)

    local innerWidth = width - 2

    local itemHeight = 0

    listBoxItem.InnerBox = Turbine.UI.Control()
    listBoxItem.InnerBox:SetParent(listBoxItem)
    listBoxItem.InnerBox:SetPosition(1, 1)
    listBoxItem.InnerBox:SetSize(innerWidth, 18)
    listBoxItem.InnerBox:SetBackColor(Turbine.UI.Color.DarkSlateBlue)


    listBoxItem.label = Turbine.UI.Label()
	listBoxItem.label:SetParent(listBoxItem.InnerBox)
	listBoxItem.label:SetSize(innerWidth, 25)
	listBoxItem.label:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold22)
	listBoxItem.label:SetPosition(0, itemHeight)
    if string.find(triggerType, "Fight") then
        listBoxItem.label:SetText(tostring(value.Boss_Name))
    elseif string.find(triggerType, "Resource") then
        listBoxItem.label:SetVisible(false)
    elseif string.find(triggerType, "HealthThreshold") and UIType == "Conditions" or (string.find(triggerType, "Threshold") or triggerType == "Level") and UIType ~= "Text" then
        listBoxItem.label:SetText(tostring(value.Number))
    elseif not(string.find(triggerType, "DNF")) then
        listBoxItem.label:SetText(tostring(key))
    end
    listBoxItem.label:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleLeft)
    listBoxItem.label:SetFontStyle(Turbine.UI.FontStyle.Outline)
    listBoxItem.label:SetOutlineColor(Turbine.UI.Color.Black)
    listBoxItem.label:SetBackColor(Turbine.UI.Color(0.2,0.15,0.53))

    listBoxItem.RemovalButton = Turbine.UI.Lotro.Button()
    listBoxItem.RemovalButton:SetParent(listBoxItem.InnerBox)
    listBoxItem.RemovalButton:SetSize(100, 20)
    listBoxItem.RemovalButton:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
    listBoxItem.RemovalButton:SetMouseVisible(false)
    listBoxItem.RemovalButton:SetPosition(width - 110, itemHeight + 2)
    listBoxItem.RemovalButton:SetText("Remove")

    listBoxItem.RemovalButton.Click = function()
        func(key, nil)
        listbox:RemoveItem(listBoxItem)
    end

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

    listBoxItem.headerDivider = Turbine.UI.Control()
    listBoxItem.headerDivider:SetParent(listBoxItem.InnerBox)
    listBoxItem.headerDivider:SetPosition(0, 25)
    listBoxItem.headerDivider:SetSize(innerWidth, 1)
    listBoxItem.headerDivider:SetBackColor(Turbine.UI.Color.Black)

    itemHeight = itemHeight + 35

    -- Handle time in trigger
    if (UIType == "Icon" or UIType == "Text") and triggerType ~= "HealthThreshold" then
        listBoxItem.iconShowBox = Turbine.UI.Lotro.CheckBox()
        listBoxItem.iconShowBox:SetParent(listBoxItem.InnerBox)
        listBoxItem.iconShowBox:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
        listBoxItem.iconShowBox:SetChecked(value)
        listBoxItem.iconShowBox:SetPosition(0, itemHeight)
        listBoxItem.iconShowBox:SetSize(100, 20)
        listBoxItem.iconShowBox:SetText("Toggle")

        listBoxItem.iconShowBox.CheckedChanged = function()
            listBoxItem.ChangeFunction()
        end

        itemHeight = itemHeight + 25
    elseif UIType == "Note Event" or  UIType == "Note Activation" then
        listBoxItem.noteEventBar = Turbine.UI.Lotro.TextBox()
        listBoxItem.noteEventBar:SetParent(listBoxItem.InnerBox)
        listBoxItem.noteEventBar:SetSize(300, 20)
        listBoxItem.noteEventBar:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        listBoxItem.noteEventBar:SetPosition(0, itemHeight)
        if type(value) ==  "table" then
            if string.find(triggerType, "HealthThreshold") then
                listBoxItem.noteEventBar:SetText(value.Event)
            elseif value.Event then
                listBoxItem.noteEventBar:SetText(value.Event)
            elseif value.Note_Name then
                listBoxItem.noteEventBar:SetText(value.Note_Name)
            end
        else
            listBoxItem.noteEventBar:SetText(value)
        end

        listBoxItem.noteEventBar.TextChanged = function()
            listBoxItem.ChangeFunction()
        end

        itemHeight = itemHeight + 25
    elseif UIType == "Sound" then
        listBoxItem.soundButton = Turbine.UI.Lotro.Button()
        listBoxItem.soundButton:SetParent(listBoxItem.InnerBox)
        listBoxItem.soundButton:SetSize(100, 20)
        listBoxItem.soundButton:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
        listBoxItem.soundButton:SetPosition(0, itemHeight)
        if string.find(triggerType, "HealthThreshold") then
            listBoxItem.soundButton:SetText(value.Sound)
        else
            listBoxItem.soundButton:SetText(value)
        end

        listBoxItem.soundMenu = UI.DropDownMenuControl(nil, 200, "Sound Menu")
        for key, value in spairs(Sounds:GetSoundList(), function(t, a, b) return a < b end) do
            listBoxItem.soundMenu:AddItem(key, 
            function()
                listBoxItem.soundButton:SetText(key)
                listBoxItem.soundMenu:ToggleVisible()
            end)
        end
    
        listBoxItem.soundButton.Click = function()
            listBoxItem.soundMenu:ToggleVisible()
        end

        itemHeight = itemHeight + 25
    elseif UIType == "Countdown" or UIType == "SkillLabel" or UIType == "TimerIcon" or UIType == "listBoxItem" or type(value) == "table" and (value.Time or value.Countdown) then
        if (UIType == "Countdown" or UIType == "SkillLabel" or UIType == "TimerIcon" or UIType == "listBoxItem") and (type(value) == "number" or type(value) == "boolean") then
            listBoxItem.countdownTypeInfoLabel = Turbine.UI.Label()
            listBoxItem.countdownTypeInfoLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.countdownTypeInfoLabel:SetSize(50, 20)
            listBoxItem.countdownTypeInfoLabel:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
            listBoxItem.countdownTypeInfoLabel:SetPosition(0, itemHeight)
            listBoxItem.countdownTypeInfoLabel:SetText("Time:")

            listBoxItem.countdownTypeBar = Turbine.UI.Lotro.TextBox()
            listBoxItem.countdownTypeBar:SetParent(listBoxItem.InnerBox)
            listBoxItem.countdownTypeBar:SetSize(50, 20)
            listBoxItem.countdownTypeBar:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.countdownTypeBar:SetPosition(40, itemHeight)
            if type(value) == "number" then
                listBoxItem.countdownTypeBar:SetText(tonumber(value))
            else
                --listBoxItem.countdownTypeBar:SetText("Time from trigger")
            end

            listBoxItem.countdownTypeBar.TextChanged = function()
                listBoxItem.ChangeFunction()
            end
        elseif value.Time then
            listBoxItem.timeInfoLabel = Turbine.UI.Label()
            listBoxItem.timeInfoLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.timeInfoLabel:SetSize(50, 20)
            listBoxItem.timeInfoLabel:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
            listBoxItem.timeInfoLabel:SetPosition(0, itemHeight)
            listBoxItem.timeInfoLabel:SetText("Time:")

            listBoxItem.timeBar = Turbine.UI.Lotro.TextBox()
            listBoxItem.timeBar:SetParent(listBoxItem.InnerBox)
            listBoxItem.timeBar:SetSize(50, 20)
            listBoxItem.timeBar:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.timeBar:SetPosition(40, itemHeight)
            listBoxItem.timeBar:SetText(tonumber(value.Time))

            listBoxItem.timeBar.TextChanged = function()
                listBoxItem.ChangeFunction()
            end
        elseif value.Countdown then
            listBoxItem.countdownInfoLabel = Turbine.UI.Label()
            listBoxItem.countdownInfoLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.countdownInfoLabel:SetSize(50, 20)
            listBoxItem.countdownInfoLabel:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
            listBoxItem.countdownInfoLabel:SetPosition(0, itemHeight)
            listBoxItem.countdownInfoLabel:SetText("Time:")

            listBoxItem.countdownBar = Turbine.UI.Lotro.TextBox()
            listBoxItem.countdownBar:SetParent(listBoxItem.InnerBox)
            listBoxItem.countdownBar:SetSize(50, 20)
            listBoxItem.countdownBar:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.countdownBar:SetPosition(40, itemHeight)
            listBoxItem.countdownBar:SetText(tonumber(value.Countdown))

            listBoxItem.countdownBar.TextChanged = function()
                listBoxItem.ChangeFunction()
            end
        end

        if (string.find(triggerType, "Effect") and not(string.find(triggerType, "Highlight"))) or string.find(triggerType, "Skill") or string.find(triggerType, "DNF") or triggerType == "EventTrigger" and (UIType == "TimerGroup" or UIType == "Timer" or UIType == "Alert" or UIType == "AlertGroup") or UIType == "TimerIconGroup" then
            listBoxItem.timerCheckBox = Turbine.UI.Lotro.CheckBox()
            listBoxItem.timerCheckBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.timerCheckBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            if UIType == "SkillLabel" or UIType == "listBoxItem" then
                if type(value) == "table" then
                    listBoxItem.timerCheckBox:SetChecked(value.Countdown == true)
                else
                    listBoxItem.timerCheckBox:SetChecked(value == true)
                end
            elseif  UIType == "TimerIcon" then
                if type(value) == "table" and value.Countdown then
                    listBoxItem.timerCheckBox:SetChecked(value.Countdown == true)
                elseif type(value) == "bool" then
                    listBoxItem.timerCheckBox:SetChecked(value)
                end
            elseif UIType == "Countdown" then
                if type(value) == "table" and value.Countdown then
                    listBoxItem.timerCheckBox:SetChecked(value.Countdown == true)
                elseif type(value) == "bool" then
                    listBoxItem.timerCheckBox:SetChecked(value)
                end
            elseif UIType == "AlertGroup" or UIType == "Alert" then
                listBoxItem.timerCheckBox:SetChecked(value.Countdown == true)
            else
                listBoxItem.timerCheckBox:SetChecked(value.Time == true)
            end
            if string.find(triggerType, "Skill") then
                listBoxItem.timerCheckBox:SetText("Use skill cooldown as time")
                listBoxItem.timerCheckBox:SetPosition(100, itemHeight)
                listBoxItem.timerCheckBox:SetSize(250, 20)
            else
                listBoxItem.timerCheckBox:SetText("Use duration as time")
                listBoxItem.timerCheckBox:SetPosition(100, itemHeight)
                listBoxItem.timerCheckBox:SetSize(200, 20)
            end  

            listBoxItem.timerCheckBox.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end
        end

        itemHeight = itemHeight + 25
    end

    if UIType == "User Variables" then
        if value.Type == "boolean" then
            listBoxItem.variableBooleanBar = Turbine.UI.Lotro.CheckBox()
            listBoxItem.variableBooleanBar:SetParent(listBoxItem.InnerBox)
            listBoxItem.variableBooleanBar:SetSize(300, 20)
            listBoxItem.variableBooleanBar:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.variableBooleanBar:SetPosition(40, itemHeight)
            listBoxItem.variableBooleanBar:SetText("Value")
            listBoxItem.variableBooleanBar:SetChecked(value.Value)

            listBoxItem.variableBooleanBar.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end
        elseif value.Type == "number" then
            listBoxItem.variableNumberBar = Turbine.UI.Lotro.TextBox()
            listBoxItem.variableNumberBar:SetParent(listBoxItem.InnerBox)
            listBoxItem.variableNumberBar:SetSize(300, 20)
            listBoxItem.variableNumberBar:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.variableNumberBar:SetPosition(40, itemHeight)
            listBoxItem.variableNumberBar:SetText(tonumber(value.Value))

            listBoxItem.variableNumberBar.TextChanged = function()
                listBoxItem.ChangeFunction()
            end
        else
            listBoxItem.variableStringBar = Turbine.UI.Lotro.TextBox()
            listBoxItem.variableStringBar:SetParent(listBoxItem.InnerBox)
            listBoxItem.variableStringBar:SetSize(300, 20)
            listBoxItem.variableStringBar:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.variableStringBar:SetPosition(40, itemHeight)
            listBoxItem.variableStringBar:SetText(value.Value)

            listBoxItem.variableStringBar.TextChanged = function()
                listBoxItem.ChangeFunction()
            end
        end

        itemHeight = itemHeight + 25
    end

    if type(value) == "table" then
        
        if value.Operator then
            listBoxItem.operatorLabel = Turbine.UI.Label()
            listBoxItem.operatorLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.operatorLabel:SetSize(100, 20)
            listBoxItem.operatorLabel:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
            if UIType == "Icon" or UIType == "Text" then 
                itemHeight = itemHeight + 25
            end
            listBoxItem.operatorLabel:SetPosition(innerWidth - 150, itemHeight - 25) 
            listBoxItem.operatorLabel:SetText(tostring(value.Operator))


        end

        if value.Operator and value.Number and UIType ~= "Sound" then
            listBoxItem.healthThresholdTextBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.healthThresholdTextBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.healthThresholdTextBox:SetSize(50, 20)
            listBoxItem.healthThresholdTextBox:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
            listBoxItem.healthThresholdTextBox:SetPosition(innerWidth - 50, itemHeight - 25)
            listBoxItem.healthThresholdTextBox:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleLeft)
            listBoxItem.healthThresholdTextBox:SetText(tostring(value.Number))

            listBoxItem.healthThresholdTextBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end
        end

        -- Handle text in trigger
        if value.Message then
            listBoxItem.messageTextLabel = Turbine.UI.Label()
            listBoxItem.messageTextLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.messageTextLabel:SetSize(80, 20)
            listBoxItem.messageTextLabel:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
            listBoxItem.messageTextLabel:SetPosition(0, itemHeight)
            listBoxItem.messageTextLabel:SetText("Text shown: ")

            listBoxItem.messageTextBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.messageTextBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.messageTextBox:SetSize(innerWidth - 80, 20)
            listBoxItem.messageTextBox:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
            listBoxItem.messageTextBox:SetPosition(80, itemHeight)
            listBoxItem.messageTextBox:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleLeft)
            listBoxItem.messageTextBox:SetText(tostring(value.Message))

            listBoxItem.messageTextBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25
        end

        -- Handle threshold value for resource in conditions
        if value.Number and triggerType == "Resource" then
            listBoxItem.comparatorTextLabel = Turbine.UI.Label()
            listBoxItem.comparatorTextLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.comparatorTextLabel:SetSize(200, 20)
            listBoxItem.comparatorTextLabel:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
            listBoxItem.comparatorTextLabel:SetPosition(0, itemHeight)
            listBoxItem.comparatorTextLabel:SetText(string.format("Operator: %s", value.Comparator))

            itemHeight = itemHeight + 25

            listBoxItem.conditionThresholdLabel = Turbine.UI.Label()
            listBoxItem.conditionThresholdLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.conditionThresholdLabel:SetSize(80, 20)
            listBoxItem.conditionThresholdLabel:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
            listBoxItem.conditionThresholdLabel:SetPosition(0, itemHeight)
            listBoxItem.conditionThresholdLabel:SetText("Threshold Value: ")

            listBoxItem.conditionThresholdTextBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.conditionThresholdTextBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.conditionThresholdTextBox:SetSize(innerWidth - 80, 20)
            listBoxItem.conditionThresholdTextBox:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
            listBoxItem.conditionThresholdTextBox:SetPosition(80, itemHeight)
            listBoxItem.conditionThresholdTextBox:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleLeft)
            listBoxItem.conditionThresholdTextBox:SetText(tostring(value.Number))

            listBoxItem.conditionThresholdTextBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25
        end

        -- HealthThreshold operator
        if value.Comparator and (string.find(triggerType, "Threshold") or triggerType == "Level") and triggerType ~= "Target_Morale_Threshold" then
            listBoxItem.comparatorTextLabel = Turbine.UI.Label()
            listBoxItem.comparatorTextLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.comparatorTextLabel:SetSize(200, 20)
            listBoxItem.comparatorTextLabel:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
            listBoxItem.comparatorTextLabel:SetPosition(0, itemHeight)
            listBoxItem.comparatorTextLabel:SetText(string.format("Operator: %s", value.Comparator))

            itemHeight = itemHeight + 25
        end

        if value.Text then
            listBoxItem.textLabel = Turbine.UI.Label()
            listBoxItem.textLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.textLabel:SetSize(80, 20)
            listBoxItem.textLabel:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
            listBoxItem.textLabel:SetPosition(0, itemHeight)
            listBoxItem.textLabel:SetText("Text shown: ")

            listBoxItem.textBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.textBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.textBox:SetSize(innerWidth - 80, 20)
            listBoxItem.textBox:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
            listBoxItem.textBox:SetPosition(80, itemHeight)
            listBoxItem.textBox:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleLeft)
            listBoxItem.textBox:SetText(tostring(value.Text))

            listBoxItem.textBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25
        end


        if value.Condition_Name then
            listBoxItem.conditionLabel = Turbine.UI.Label()
            listBoxItem.conditionLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.conditionLabel:SetSize(80, 20)
            listBoxItem.conditionLabel:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
            listBoxItem.conditionLabel:SetPosition(0, itemHeight)
            listBoxItem.conditionLabel:SetText("Condition Name: ")

            listBoxItem.conditionTextBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.conditionTextBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.conditionTextBox:SetSize(innerWidth - 80, 20)
            listBoxItem.conditionTextBox:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
            listBoxItem.conditionTextBox:SetPosition(80, itemHeight)
            listBoxItem.conditionTextBox:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleLeft)
            listBoxItem.conditionTextBox:SetText(tostring(value.Condition_Name))

            listBoxItem.conditionTextBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25
        end

        if triggerType == "Event_Variable" then
            listBoxItem.conditionEventValueCheckBox = Turbine.UI.Lotro.CheckBox()
            listBoxItem.conditionEventValueCheckBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.conditionEventValueCheckBox:SetSize(200, 20)
            listBoxItem.conditionEventValueCheckBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.conditionEventValueCheckBox:SetPosition(0, itemHeight)
            listBoxItem.conditionEventValueCheckBox:SetChecked(value.Condition_Value == 1)
            if value.Condition_Value == 1 then
                listBoxItem.conditionEventValueCheckBox:SetText("Variable Value (1)")
            else
                listBoxItem.conditionEventValueCheckBox:SetText("Variable Value (0)")
            end

            listBoxItem.conditionEventValueCheckBox.CheckedChanged = function()
                if listBoxItem.conditionEventValueCheckBox:IsChecked() then
                    listBoxItem.conditionEventValueCheckBox:SetText("Variable Value (1)")
                else
                    listBoxItem.conditionEventValueCheckBox:SetText("Variable Value (0)")
                end
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25
        end

        -- Handle Unique value
        if value.Unique ~= nil then
            listBoxItem.uniqueCheckBox = Turbine.UI.Lotro.CheckBox()
            listBoxItem.uniqueCheckBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.uniqueCheckBox:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
            listBoxItem.uniqueCheckBox:SetChecked(value.Unique)
            listBoxItem.uniqueCheckBox:SetPosition(0, itemHeight)
            listBoxItem.uniqueCheckBox:SetSize(100, 20)
            listBoxItem.uniqueCheckBox:SetText("Unique")

            listBoxItem.uniqueCheckBox.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end

        end

        if value.Override ~= nil then
            listBoxItem.overrideCheckBox = Turbine.UI.Lotro.CheckBox()
            listBoxItem.overrideCheckBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.overrideCheckBox:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
            listBoxItem.overrideCheckBox:SetChecked(value.Override)
            listBoxItem.overrideCheckBox:SetPosition(200, itemHeight)
            listBoxItem.overrideCheckBox:SetSize(100, 20)
            listBoxItem.overrideCheckBox:SetText("Override")

            listBoxItem.overrideCheckBox.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25
        end

        if  UIType == "Event Keyword" then
            listBoxItem.eventTimeBar = Turbine.UI.Lotro.CheckBox()
            listBoxItem.eventTimeBar:SetParent(listBoxItem.InnerBox)
            listBoxItem.eventTimeBar:SetSize(200, 20)
            listBoxItem.eventTimeBar:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.eventTimeBar:SetPosition(0, itemHeight)
            listBoxItem.eventTimeBar:SetText("Fire event with delay")
            listBoxItem.eventTimeBar:SetChecked(value.Use_Delay)

            listBoxItem.eventTimeBar.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end
    
            listBoxItem.eventTimeTextBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.eventTimeTextBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.eventTimeTextBox:SetSize(100, 20)
            listBoxItem.eventTimeTextBox:SetPosition(200, itemHeight)
            listBoxItem.eventTimeTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.eventTimeTextBox:SetText(tostring(value.Delay_Timer or 0))

            listBoxItem.eventTimeTextBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end
    
            itemHeight = itemHeight + 25

            listBoxItem.argsCheckBox = Turbine.UI.Lotro.CheckBox()
            listBoxItem.argsCheckBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.argsCheckBox:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
            listBoxItem.argsCheckBox:SetChecked(value.Args)
            listBoxItem.argsCheckBox:SetPosition(0, itemHeight)
            listBoxItem.argsCheckBox:SetSize(300, 20)
            listBoxItem.argsCheckBox:SetText("Forward args from event")

            listBoxItem.argsCheckBox.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25
        end

        if triggerType == "Generic_White_List" or UIType == "GroupVitals" then
            listBoxItem.applicationNumberLabel = Turbine.UI.Label()
            listBoxItem.applicationNumberLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.applicationNumberLabel:SetSize(200, 20)
            listBoxItem.applicationNumberLabel:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
            listBoxItem.applicationNumberLabel:SetPosition(0, itemHeight)
            listBoxItem.applicationNumberLabel:SetText("Max. Applications: ")

            listBoxItem.appliactionNumberBar = Turbine.UI.Lotro.TextBox()
            listBoxItem.appliactionNumberBar:SetParent(listBoxItem.InnerBox)
            listBoxItem.appliactionNumberBar:SetSize(200, 20)
            listBoxItem.appliactionNumberBar:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.appliactionNumberBar:SetPosition(200, itemHeight)
            listBoxItem.appliactionNumberBar:SetText(tostring(value.Applications or 1))

            listBoxItem.appliactionNumberBar.TextChanged = function()
                listBoxItem.ChangeFunction()
            end
            
            itemHeight = itemHeight + 25


            listBoxItem.groupVitalsQueueNameLabel = Turbine.UI.Label()
            listBoxItem.groupVitalsQueueNameLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.groupVitalsQueueNameLabel:SetSize(400, 20)
            listBoxItem.groupVitalsQueueNameLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.groupVitalsQueueNameLabel:SetPosition(0, itemHeight)
            listBoxItem.groupVitalsQueueNameLabel:SetText("Effect channel (Use count across multiple effects)")

            listBoxItem.groupVitalsQueueName = Turbine.UI.Lotro.TextBox()
            listBoxItem.groupVitalsQueueName:SetParent(listBoxItem.InnerBox)
            listBoxItem.groupVitalsQueueName:SetSize(200, 20)
            listBoxItem.groupVitalsQueueName:SetPosition(400, itemHeight)
            listBoxItem.groupVitalsQueueName:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.groupVitalsQueueName:SetText(value.Effect_Channel or "")

            listBoxItem.groupVitalsQueueName.TextChanged = function()
                listBoxItem.ChangeFunction()
            end
            itemHeight = itemHeight + 25
        end



        if  UIType == "TimerGroup" then
            listBoxItem.increaseCheckbox = Turbine.UI.Lotro.CheckBox()
            listBoxItem.increaseCheckbox:SetParent(listBoxItem.InnerBox)
            listBoxItem.increaseCheckbox:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
            listBoxItem.increaseCheckbox:SetChecked(value.Increasing)
            listBoxItem.increaseCheckbox:SetPosition(300, itemHeight)
            listBoxItem.increaseCheckbox:SetSize(100, 20)
            listBoxItem.increaseCheckbox:SetText("Increase")

            listBoxItem.increaseCheckbox.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end
        end

        -- Handle Highlight value
        if value.Highlight ~= nil then
            listBoxItem.highlightCheckbox = Turbine.UI.Lotro.CheckBox()
            listBoxItem.highlightCheckbox:SetParent(listBoxItem.InnerBox)
            listBoxItem.highlightCheckbox:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
            listBoxItem.highlightCheckbox:SetChecked(value.Highlight)
            listBoxItem.highlightCheckbox:SetPosition(100, itemHeight)
            listBoxItem.highlightCheckbox:SetSize(100, 20)
            listBoxItem.highlightCheckbox:SetText("Highlight")

            listBoxItem.highlightCheckbox.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end
        end

        if value.Highlight_Value ~= nil then
            listBoxItem.skillLabelhighlightCheckbox = Turbine.UI.Lotro.CheckBox()
            listBoxItem.skillLabelhighlightCheckbox:SetParent(listBoxItem.InnerBox)
            listBoxItem.skillLabelhighlightCheckbox:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
            listBoxItem.skillLabelhighlightCheckbox:SetChecked(value.Highlight_Value)
            listBoxItem.skillLabelhighlightCheckbox:SetPosition(100, itemHeight)
            listBoxItem.skillLabelhighlightCheckbox:SetSize(100, 20)
            listBoxItem.skillLabelhighlightCheckbox:SetText("Invert")

            listBoxItem.skillLabelhighlightCheckbox.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end
        end

        if value.Unique ~= nil or value.Highlight ~= nil or value.Highlight_Value ~= nil then
            itemHeight = itemHeight + 25
        end

        if value.Icon then
            listBoxItem.iconLabel = Turbine.UI.Label()
            listBoxItem.iconLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.iconLabel:SetSize(innerWidth - 100, 20)
            listBoxItem.iconLabel:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
            listBoxItem.iconLabel:SetPosition(0, itemHeight)
            if value.Icon == true then
                if string.find(triggerType, "Effect") then
                    listBoxItem.iconLabel:SetText("Icon: Taken from Effect")
                elseif triggerType == "EventTrigger" then
                    listBoxItem.iconLabel:SetText("Icon: Taken from Event")
                else
                    listBoxItem.iconLabel:SetText("Icon: Taken from Skill")
                end
            else
                listBoxItem.iconLabel:SetText("Icon: " .. tostring(value.Icon))
            end

            if value.Match_icon ~= nil then
                listBoxItem.matchiconBox = Turbine.UI.Lotro.CheckBox()
                listBoxItem.matchiconBox:SetParent(listBoxItem.InnerBox)
                listBoxItem.matchiconBox:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
                listBoxItem.matchiconBox:SetChecked(value.Match_icon)
                listBoxItem.matchiconBox:SetPosition(innerWidth - 100, itemHeight)
                listBoxItem.matchiconBox:SetSize(100, 20)
                listBoxItem.matchiconBox:SetText("Match Icon")

                listBoxItem.matchiconBox.CheckedChanged = function()
                    listBoxItem.ChangeFunction()
                end
            end 

            if value.Match_Icon ~= nil then
                listBoxItem.matchIconBox = Turbine.UI.Lotro.CheckBox()
                listBoxItem.matchIconBox:SetParent(listBoxItem.InnerBox)
                listBoxItem.matchIconBox:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
                listBoxItem.matchIconBox:SetChecked(value.Match_Icon)
                listBoxItem.matchIconBox:SetPosition(innerWidth - 100, itemHeight)
                listBoxItem.matchIconBox:SetSize(100, 20)
                listBoxItem.matchIconBox:SetText("Match Icon")

                listBoxItem.matchIconBox.CheckedChanged = function()
                    listBoxItem.ChangeFunction()
                end
            end

            if value.Fit_Icon ~= nil then
                listBoxItem.fitIconBox = Turbine.UI.Lotro.CheckBox()
                listBoxItem.fitIconBox:SetParent(listBoxItem.InnerBox)
                listBoxItem.fitIconBox:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
                listBoxItem.fitIconBox:SetChecked(value.Fit_Icon)
                listBoxItem.fitIconBox:SetPosition(innerWidth - 100, itemHeight)
                listBoxItem.fitIconBox:SetSize(100, 20)
                listBoxItem.fitIconBox:SetText("Match Icon")

                listBoxItem.fitIconBox.CheckedChanged = function()
                    listBoxItem.ChangeFunction()
                end
            end

            if value.Show_Icon ~= nil then
                listBoxItem.showIconBox = Turbine.UI.Lotro.CheckBox()
                listBoxItem.showIconBox:SetParent(listBoxItem.InnerBox)
                listBoxItem.showIconBox:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
                listBoxItem.showIconBox:SetChecked(value.Show_Icon)
                listBoxItem.showIconBox:SetPosition(innerWidth - 200, itemHeight)
                listBoxItem.showIconBox:SetSize(100, 20)
                listBoxItem.showIconBox:SetText("Show Icon")

                listBoxItem.showIconBox.CheckedChanged = function()
                    listBoxItem.ChangeFunction()
                end
            end

            itemHeight = itemHeight + 25
        end

        if value.Tier_Info then
            listBoxItem.fightTierBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.fightTierBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.fightTierBox:SetSize(100, 20)
            listBoxItem.fightTierBox:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
            listBoxItem.fightTierBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.fightTierBox:SetMouseVisible(false)
            listBoxItem.fightTierBox:SetPosition(200, itemHeight)
            listBoxItem.fightTierBox:SetMultiline(false)
            if type(value.Tier_Info) == "number" then
                listBoxItem.fightTierBox:SetText(tostring(value.Tier_Info))
            end

            listBoxItem.fightTierBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end
    
            listBoxItem.fightTierOverrideBox = Turbine.UI.Lotro.CheckBox()
            listBoxItem.fightTierOverrideBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.fightTierOverrideBox:SetSize(100, 20)
            listBoxItem.fightTierOverrideBox:SetPosition(320, itemHeight)
            listBoxItem.fightTierOverrideBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.fightTierOverrideBox:SetChecked(value.Tier_Info == true)
            listBoxItem.fightTierOverrideBox:SetText("All tiers")

            listBoxItem.fightTierOverrideBox.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25
        end

        if UIType == "Party_Event" or  UIType == "Event Keyword" then
            if string.find(triggerType, "Chat") then
                listBoxItem.patternMatchCheckbox = Turbine.UI.Lotro.CheckBox()
                listBoxItem.patternMatchCheckbox:SetParent(listBoxItem.InnerBox)
                listBoxItem.patternMatchCheckbox:SetSize(200, 20)
                listBoxItem.patternMatchCheckbox:SetPosition(0, itemHeight)
                listBoxItem.patternMatchCheckbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
                listBoxItem.patternMatchCheckbox:SetText("Use pattern matching")
                listBoxItem.patternMatchCheckbox:SetChecked(value.Pattern_Matching)

                
                listBoxItem.patternMatchCheckbox.CheckedChanged = function()
                    listBoxItem.ChangeFunction()
                end

                if UIType == "Party_Event" then
                    listBoxItem.partyUseMatchAsTarget = Turbine.UI.Lotro.CheckBox()
                    listBoxItem.partyUseMatchAsTarget:SetParent(listBoxItem.InnerBox)
                    listBoxItem.partyUseMatchAsTarget:SetSize(200, 20)
                    listBoxItem.partyUseMatchAsTarget:SetPosition(200, itemHeight)
                    listBoxItem.partyUseMatchAsTarget:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
                    listBoxItem.partyUseMatchAsTarget:SetText("Use match as target")
                    listBoxItem.partyUseMatchAsTarget:SetChecked(value.Use_Match_As_Target)

                    listBoxItem.partyUseMatchAsTarget.CheckedChanged = function()
                        listBoxItem.ChangeFunction()
                    end
                end


                
                itemHeight = itemHeight + 25
            end
        end

        if UIType == "Timer" then
            listBoxItem.timerChangeTextCheckbox = Turbine.UI.Lotro.CheckBox()
            listBoxItem.timerChangeTextCheckbox:SetParent(listBoxItem.InnerBox)
            listBoxItem.timerChangeTextCheckbox:SetSize(200, 20)
            listBoxItem.timerChangeTextCheckbox:SetPosition(0, itemHeight)
            listBoxItem.timerChangeTextCheckbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.timerChangeTextCheckbox:SetText("Change text")
            listBoxItem.timerChangeTextCheckbox:SetChecked(value.Change_Text)

            listBoxItem.timerChangeTextCheckbox.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end
    
            listBoxItem.timerChangeTextbox = Turbine.UI.Lotro.TextBox()
            listBoxItem.timerChangeTextbox:SetParent(listBoxItem.InnerBox)
            listBoxItem.timerChangeTextbox:SetSize(400, 20)
            listBoxItem.timerChangeTextbox:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
            listBoxItem.timerChangeTextbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.timerChangeTextbox:SetMouseVisible(false)
            listBoxItem.timerChangeTextbox:SetPosition(200, itemHeight)
            listBoxItem.timerChangeTextbox:SetMultiline(false)
            listBoxItem.timerChangeTextbox:SetText(value.Change_Text_Text)

            listBoxItem.timerChangeTextbox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end
    
            itemHeight = itemHeight + 45
    
            listBoxItem.timerChangeIconheckbox = Turbine.UI.Lotro.CheckBox()
            listBoxItem.timerChangeIconheckbox:SetParent(listBoxItem.InnerBox)
            listBoxItem.timerChangeIconheckbox:SetSize(200, 20)
            listBoxItem.timerChangeIconheckbox:SetPosition(0, itemHeight)
            listBoxItem.timerChangeIconheckbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.timerChangeIconheckbox:SetText("Change icon")
            listBoxItem.timerChangeIconheckbox:SetChecked(value.Change_Icon)

            listBoxItem.timerChangeIconheckbox.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end
    
            itemHeight = itemHeight + 25
    
            listBoxItem.timerTimerIconBox = Turbine.UI.Control()
            listBoxItem.timerTimerIconBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.timerTimerIconBox:SetPosition(0, itemHeight)
            listBoxItem.timerTimerIconBox:SetSize(32,32)
            listBoxItem.timerTimerIconBox:SetBlendMode(Turbine.UI.BlendMode.AlphaBlend)
            listBoxItem.timerTimerIconBox:SetBackground(BackgroundHandler:GetBackground(value.Change_Icon_Icon or 0))
            listBoxItem.timerTimerIconBox:SetVisible(true)            
    
            listBoxItem.timerTimerIconTextBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.timerTimerIconTextBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.timerTimerIconTextBox:SetSize(110, 30)
            listBoxItem.timerTimerIconTextBox:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
            listBoxItem.timerTimerIconTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.timerTimerIconTextBox:SetMouseVisible(false)
            listBoxItem.timerTimerIconTextBox:SetPosition(40, itemHeight)
            listBoxItem.timerTimerIconTextBox:SetMultiline(false)
            listBoxItem.timerTimerIconTextBox:SetText(value.Change_Icon_Icon)
    
            listBoxItem.timerTimerIconBox.MouseClick = function()
                --local iconWindow = optionPage:GetIconWindow()
                --iconWindow:SetVisible(true) 
                --iconWindow:Register(listBoxItem.timerTimerIconBox, listBoxItem.timerTimerIconTextBox)
            end
    
            listBoxItem.timerTimerIconBox.MouseDoubleClick = function()
                listBoxItem.timerTimerIconBox:SetBackground(BackgroundHandler:GetBackground(0x41007F41))
                listBoxItem.timerTimerIconTextBox:SetText(0x41007F41)
            end

            listBoxItem.timerTimerIconTextBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end
    
            itemHeight = itemHeight + 45
        end

        if UIType == "Party_Event" then


            
            -- Highlight on
            listBoxItem.partyHighlightOnCheckbox = Turbine.UI.Lotro.CheckBox()
            listBoxItem.partyHighlightOnCheckbox:SetParent(listBoxItem.InnerBox)
            listBoxItem.partyHighlightOnCheckbox:SetSize(200, 20)
            listBoxItem.partyHighlightOnCheckbox:SetPosition(0, itemHeight)
            listBoxItem.partyHighlightOnCheckbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.partyHighlightOnCheckbox:SetText("Turn Highligh On")
            listBoxItem.partyHighlightOnCheckbox:SetChecked(value.Highlight_On)

            listBoxItem.partyHighlightOnCheckbox.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end
            
            listBoxItem.partyHighlightOnTextbox = Turbine.UI.Lotro.TextBox()
            listBoxItem.partyHighlightOnTextbox:SetParent(listBoxItem.InnerBox)
            listBoxItem.partyHighlightOnTextbox:SetSize(100, 20)
            listBoxItem.partyHighlightOnTextbox:SetPosition(200, itemHeight)
            listBoxItem.partyHighlightOnTextbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.partyHighlightOnTextbox:SetText(value.Highlight_On_Time)

            listBoxItem.partyHighlightOnTextbox.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25

            listBoxItem.partyHighlightOnCheckboxFromSource = Turbine.UI.Lotro.CheckBox()
            listBoxItem.partyHighlightOnCheckboxFromSource:SetParent(listBoxItem.InnerBox)
            listBoxItem.partyHighlightOnCheckboxFromSource:SetSize(200, 20)
            listBoxItem.partyHighlightOnCheckboxFromSource:SetPosition(0, itemHeight)
            listBoxItem.partyHighlightOnCheckboxFromSource:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.partyHighlightOnCheckboxFromSource:SetText("Take time from trigger if possible")
            listBoxItem.partyHighlightOnCheckboxFromSource:SetChecked(value.Highlight_Time_From_Trigger)

            listBoxItem.partyHighlightOnCheckboxFromSource.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25

            -- Highlight off
            listBoxItem.partyHighlightOffCheckbox = Turbine.UI.Lotro.CheckBox()
            listBoxItem.partyHighlightOffCheckbox:SetParent(listBoxItem.InnerBox)
            listBoxItem.partyHighlightOffCheckbox:SetSize(200, 20)
            listBoxItem.partyHighlightOffCheckbox:SetPosition(0, itemHeight)
            listBoxItem.partyHighlightOffCheckbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.partyHighlightOffCheckbox:SetText("Turn Highligh Off")
            listBoxItem.partyHighlightOffCheckbox:SetChecked(value.Highlight_Off)

            listBoxItem.partyHighlightOffCheckbox.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 40

            listBoxItem.iconChangeCheckbox = Turbine.UI.Lotro.CheckBox()
            listBoxItem.iconChangeCheckbox:SetParent(listBoxItem.InnerBox)
            listBoxItem.iconChangeCheckbox:SetSize(200, 20)
            listBoxItem.iconChangeCheckbox:SetPosition(0, itemHeight)
            listBoxItem.iconChangeCheckbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.iconChangeCheckbox:SetText("Change Icon")
            listBoxItem.iconChangeCheckbox:SetChecked(value.Change_Icon_Status)

            listBoxItem.iconChangeCheckbox.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end

            listBoxItem.iconButton = Turbine.UI.Lotro.Button()
            listBoxItem.iconButton:SetParent(listBoxItem.InnerBox)
            listBoxItem.iconButton:SetSize(200, 20)
            listBoxItem.iconButton:SetPosition(200, itemHeight)
            listBoxItem.iconButton:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.iconButton:SetText(value.Icon_Type)

            listBoxItem.iconButton.Click = function()
                if listBoxItem.IconMenu then
                    listBoxItem.IconMenu:ShowMenu()
                else
                    listBoxItem.IconMenu = Turbine.UI.ContextMenu()
                    listBoxItem.IconMenuItems = listBoxItem.IconMenu:GetItems()

                    listBoxItem.IconNames = { "Checkmark", "Undecided", "Ready", "Not_Ready"}
                    for _, iconName in pairs(listBoxItem.IconNames) do
                        local menuItem = Turbine.UI.MenuItem(iconName)
                        menuItem.Click = function()
                            listBoxItem.iconButton:SetText(iconName)
                            listBoxItem.ChangeFunction()
                        end 
                        listBoxItem.IconMenuItems:Add(menuItem)
                    end
                    listBoxItem.IconMenu:ShowMenu()
                end
            end

            listBoxItem.iconButton.TextChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25

            listBoxItem.iconTurnOnCheckbox = Turbine.UI.Lotro.CheckBox()
            listBoxItem.iconTurnOnCheckbox:SetParent(listBoxItem.InnerBox)
            listBoxItem.iconTurnOnCheckbox:SetSize(200, 20)
            listBoxItem.iconTurnOnCheckbox:SetPosition(0, itemHeight)
            listBoxItem.iconTurnOnCheckbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.iconTurnOnCheckbox:SetText("Set All Icons Invisible")
            listBoxItem.iconTurnOnCheckbox:SetChecked(value.Icon_Off)

            listBoxItem.iconTurnOnCheckbox.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 40
            
            listBoxItem.partyBoxTimerCheckbox = Turbine.UI.Lotro.CheckBox()
            listBoxItem.partyBoxTimerCheckbox:SetParent(listBoxItem.InnerBox)
            listBoxItem.partyBoxTimerCheckbox:SetSize(200, 20)
            listBoxItem.partyBoxTimerCheckbox:SetPosition(0, itemHeight)
            listBoxItem.partyBoxTimerCheckbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.partyBoxTimerCheckbox:SetText("Start Box Timer")
            listBoxItem.partyBoxTimerCheckbox:SetChecked(value.Start_Box_Timer)

            listBoxItem.partyBoxTimerCheckbox.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end
    
            listBoxItem.partyBoxTimerTextbox = Turbine.UI.Lotro.TextBox()
            listBoxItem.partyBoxTimerTextbox:SetParent(listBoxItem.InnerBox)
            listBoxItem.partyBoxTimerTextbox:SetSize(100, 20)
            listBoxItem.partyBoxTimerTextbox:SetPosition(200, itemHeight)
            listBoxItem.partyBoxTimerTextbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.partyBoxTimerTextbox:SetText(value.Box_Timer_Time or 0)

            listBoxItem.partyBoxTimerTextbox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end
    
            listBoxItem.partyBoxTimerButton = Turbine.UI.Lotro.Button()
            listBoxItem.partyBoxTimerButton:SetParent(listBoxItem.InnerBox)
            listBoxItem.partyBoxTimerButton:SetSize(200, 20)
            listBoxItem.partyBoxTimerButton:SetPosition(400, itemHeight)
            listBoxItem.partyBoxTimerButton:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.partyBoxTimerButton:SetText(value.Box_Timer_Position or "Top Right")

            listBoxItem.partyBoxTimerButton.TextChanged = function()
                listBoxItem.ChangeFunction()
            end
    
            listBoxItem.partyBoxTimerButton.Click = function()
                if listBoxItem.boxTimerMenu then
                    listBoxItem.boxTimerMenu:ShowMenu()
                else
                    listBoxItem.boxTimerMenu = Turbine.UI.ContextMenu()
                    listBoxItem.boxTimerMenuItems = listBoxItem.boxTimerMenu:GetItems()
    
                    listBoxItem.partyBoxNames = { "Top Right", "Top Left", "Bottom Left", "Bottom Right"}
                    for _, boxName in pairs(listBoxItem.partyBoxNames) do
                        local menuItem = Turbine.UI.MenuItem(boxName)
                        menuItem.Click = function()
                            listBoxItem.partyBoxTimerButton:SetText(boxName)
                        end 
                        listBoxItem.boxTimerMenuItems:Add(menuItem)
                    end
                    listBoxItem.boxTimerMenu:ShowMenu()
                end
            end
    
            itemHeight = itemHeight + 40

            listBoxItem.affectAllPartyMembersCheckbox = Turbine.UI.Lotro.CheckBox()
            listBoxItem.affectAllPartyMembersCheckbox:SetParent(listBoxItem.InnerBox)
            listBoxItem.affectAllPartyMembersCheckbox:SetSize(200, 20)
            listBoxItem.affectAllPartyMembersCheckbox:SetPosition(0, itemHeight)
            listBoxItem.affectAllPartyMembersCheckbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.affectAllPartyMembersCheckbox:SetText("Affect all party members")
            listBoxItem.affectAllPartyMembersCheckbox:SetChecked(value.All_Party_Members)

            listBoxItem.affectAllPartyMembersCheckbox.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end

            listBoxItem.partyLeaderCheckbox = Turbine.UI.Lotro.CheckBox()
            listBoxItem.partyLeaderCheckbox:SetParent(listBoxItem.InnerBox)
            listBoxItem.partyLeaderCheckbox:SetSize(200, 20)
            listBoxItem.partyLeaderCheckbox:SetPosition(200, itemHeight)
            listBoxItem.partyLeaderCheckbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.partyLeaderCheckbox:SetText("Only if party leader")

            listBoxItem.partyLeaderCheckbox.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25
        end

        if value.CCType then
            listBoxItem.ccTypeTextBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.ccTypeTextBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.ccTypeTextBox:SetSize(100, 20)
            listBoxItem.ccTypeTextBox:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
            listBoxItem.ccTypeTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.ccTypeTextBox:SetMouseVisible(false)
            listBoxItem.ccTypeTextBox:SetPosition(0, itemHeight)
            listBoxItem.ccTypeTextBox:SetMultiline(false)
            if type(value.CCType) == "string" then
                listBoxItem.ccTypeTextBox:SetText(tostring(value.CCType))
            end

            listBoxItem.ccTypeTextBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end
    
            listBoxItem.ccTypeOverrideBox = Turbine.UI.Lotro.CheckBox()
            listBoxItem.ccTypeOverrideBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.ccTypeOverrideBox:SetSize(120, 20)
            listBoxItem.ccTypeOverrideBox:SetPosition(100, itemHeight)
            listBoxItem.ccTypeOverrideBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.ccTypeOverrideBox:SetChecked(value.CCType == true)
            listBoxItem.ccTypeOverrideBox:SetText("All CC Types")

            listBoxItem.ccTypeOverrideBox.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25
        end

        if  UIType == "TimerGroup" or UIType == "Timer" or UIType == "Countdown" or UIType == "Alert" or UIType == "AlertGroup" or UIType == "Circle Timer" then
            listBoxItem.eventTriggerLabel = Turbine.UI.Label()
            listBoxItem.eventTriggerLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.eventTriggerLabel:SetSize(120, 20)
            listBoxItem.eventTriggerLabel:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
            listBoxItem.eventTriggerLabel:SetPosition(0, itemHeight)
            listBoxItem.eventTriggerLabel:SetText("Event Keyword: ")

            listBoxItem.eventTriggerTextBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.eventTriggerTextBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.eventTriggerTextBox:SetSize(200, 20)
            listBoxItem.eventTriggerTextBox:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
            listBoxItem.eventTriggerTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.eventTriggerTextBox:SetMouseVisible(false)
            listBoxItem.eventTriggerTextBox:SetPosition(120, itemHeight)
            listBoxItem.eventTriggerTextBox:SetMultiline(false)
            listBoxItem.eventTriggerTextBox:SetText(value.Event_Keyword or "")

            listBoxItem.eventTriggerTextBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25
        end

        if UIType == "TimerIconGroup" then

            listBoxItem.timerIconGroupTextLabel = Turbine.UI.Label()
            listBoxItem.timerIconGroupTextLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.timerIconGroupTextLabel:SetSize(100, 20)
            listBoxItem.timerIconGroupTextLabel:SetPosition(0, itemHeight)
            listBoxItem.timerIconGroupTextLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.timerIconGroupTextLabel:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
            listBoxItem.timerIconGroupTextLabel:SetText("Text")
    
            listBoxItem.timerIconGroupTextTextBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.timerIconGroupTextTextBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.timerIconGroupTextTextBox:SetSize(60, 20)
            listBoxItem.timerIconGroupTextTextBox:SetPosition(100, itemHeight)
            listBoxItem.timerIconGroupTextTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.timerIconGroupTextTextBox:SetText(value.Text or "")

            listBoxItem.timerIconGroupTextTextBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 20

            listBoxItem.timerIconGroupInvisibleActive = Turbine.UI.Lotro.CheckBox()
            listBoxItem.timerIconGroupInvisibleActive:SetParent(listBoxItem.InnerBox)
            listBoxItem.timerIconGroupInvisibleActive:SetSize(300, 20)
            listBoxItem.timerIconGroupInvisibleActive:SetPosition(0, itemHeight)
            listBoxItem.timerIconGroupInvisibleActive:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.timerIconGroupInvisibleActive:SetText("Invisible while active")
            listBoxItem.timerIconGroupInvisibleActive:SetChecked(value.Invisible_While_Active)

            listBoxItem.timerIconGroupInvisibleActive.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end
    
            itemHeight = itemHeight + 20
    
            listBoxItem.timerIconGroupInvisibleNotActive = Turbine.UI.Lotro.CheckBox()
            listBoxItem.timerIconGroupInvisibleNotActive:SetParent(listBoxItem.InnerBox)
            listBoxItem.timerIconGroupInvisibleNotActive:SetSize(300, 20)
            listBoxItem.timerIconGroupInvisibleNotActive:SetPosition(0, itemHeight)
            listBoxItem.timerIconGroupInvisibleNotActive:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.timerIconGroupInvisibleNotActive:SetText("Invisible while not active")
            listBoxItem.timerIconGroupInvisibleNotActive:SetChecked(value.Invisible_While_Not_Active)

            listBoxItem.timerIconGroupInvisibleNotActive.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end
    
            itemHeight = itemHeight + 20

            listBoxItem.timerIconGroupIconBox = Turbine.UI.Control()
            listBoxItem.timerIconGroupIconBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.timerIconGroupIconBox:SetPosition(0, itemHeight)
            listBoxItem.timerIconGroupIconBox:SetSize(32,32)
            --listBoxItem.timerIconGroupIconBox:SetBlendMode(Turbine.UI.BlendMode.AlphaBlend)
            listBoxItem.timerIconGroupIconBox:SetBackground(tonumber(value.Icon) or 0x41007F41)
            listBoxItem.timerIconGroupIconBox:SetVisible(true)
    
            listBoxItem.timerIconGroupTextBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.timerIconGroupTextBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.timerIconGroupTextBox:SetSize(110, 30)
            listBoxItem.timerIconGroupTextBox:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
            listBoxItem.timerIconGroupTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.timerIconGroupTextBox:SetMouseVisible(false)
            listBoxItem.timerIconGroupTextBox:SetPosition(40, itemHeight)
            listBoxItem.timerIconGroupTextBox:SetMultiline(false)
            listBoxItem.timerIconGroupTextBox:SetText(value.Icon or 0x41007F41)

            listBoxItem.timerIconGroupTextBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end

            
            itemHeight = itemHeight + 40

            listBoxItem.timerIconGroupVariableNameLabel = Turbine.UI.Label()
            listBoxItem.timerIconGroupVariableNameLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.timerIconGroupVariableNameLabel:SetSize(150, 20)
            listBoxItem.timerIconGroupVariableNameLabel:SetPosition(0, itemHeight)
            listBoxItem.timerIconGroupVariableNameLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.timerIconGroupVariableNameLabel:SetTextAlignment(Turbine.UI.ContentAlignment.LeftCenter)
            listBoxItem.timerIconGroupVariableNameLabel:SetText("Variable Name")
    
            listBoxItem.timerIconGroupVariableNameTextBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.timerIconGroupVariableNameTextBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.timerIconGroupVariableNameTextBox:SetSize(200, 20)
            listBoxItem.timerIconGroupVariableNameTextBox:SetPosition(150, itemHeight)
            listBoxItem.timerIconGroupVariableNameTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.timerIconGroupVariableNameTextBox:SetText(value.Variable_Name)

            listBoxItem.timerIconGroupVariableNameTextBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 20

            listBoxItem.timerIconGroupSortOrderLabel = Turbine.UI.Label()
            listBoxItem.timerIconGroupSortOrderLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.timerIconGroupSortOrderLabel:SetSize(150, 20)
            listBoxItem.timerIconGroupSortOrderLabel:SetPosition(0, itemHeight)
            listBoxItem.timerIconGroupSortOrderLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.timerIconGroupSortOrderLabel:SetTextAlignment(Turbine.UI.ContentAlignment.LeftCenter)
            listBoxItem.timerIconGroupSortOrderLabel:SetText("Static Sort Order")
    
            listBoxItem.timerIconGroupSortOrderTextBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.timerIconGroupSortOrderTextBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.timerIconGroupSortOrderTextBox:SetSize(60, 20)
            listBoxItem.timerIconGroupSortOrderTextBox:SetPosition(150, itemHeight)
            listBoxItem.timerIconGroupSortOrderTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.timerIconGroupSortOrderTextBox:SetText(value.Sort_Order or "0")
    
            listBoxItem.timerIconGroupSortOrderTextBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 20
        end

        if UIType == "BuffBar" then
            listBoxItem.buffbarTextLabelLabel = Turbine.UI.Label()
            listBoxItem.buffbarTextLabelLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.buffbarTextLabelLabel:SetSize(60, 20)
            listBoxItem.buffbarTextLabelLabel:SetPosition(0, itemHeight)
            listBoxItem.buffbarTextLabelLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.buffbarTextLabelLabel:SetText("Text:")
        
            listBoxItem.buffbarTextLabelBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.buffbarTextLabelBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.buffbarTextLabelBox:SetSize(350, 20)
            listBoxItem.buffbarTextLabelBox:SetPosition(100, itemHeight)
            listBoxItem.buffbarTextLabelBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.buffbarTextLabelBox:SetText(value.BuffbarTextUsed and value.BuffbarTextTable and value.BuffbarTextTable.Text or "")

            listBoxItem.buffbarTextLabelBox.TextChanged = function ()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25

            listBoxItem.buffbarTextLabelAlignmentLabel = Turbine.UI.Label()
            listBoxItem.buffbarTextLabelAlignmentLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.buffbarTextLabelAlignmentLabel:SetSize(200, 20)
            listBoxItem.buffbarTextLabelAlignmentLabel:SetPosition(0, itemHeight)
            listBoxItem.buffbarTextLabelAlignmentLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.buffbarTextLabelAlignmentLabel:SetText("Text Alignment")
        
            listBoxItem.buffbarTextLabelAlignmentMenu = Turbine.UI.Lotro.Button()
            listBoxItem.buffbarTextLabelAlignmentMenu:SetParent(listBoxItem.InnerBox)
            listBoxItem.buffbarTextLabelAlignmentMenu:SetSize(200, 20)
            listBoxItem.buffbarTextLabelAlignmentMenu:SetPosition(150, itemHeight)
            listBoxItem.buffbarTextLabelAlignmentMenu:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.buffbarTextLabelAlignmentMenu:SetText(value.BuffbarTextUsed and value.BuffbarTextTable and value.BuffbarTextTable.TextAlignment or "MiddleCenter")
        
            listBoxItem.menu = Turbine.UI.ContextMenu()
            listBoxItem.menuItems = listBoxItem.menu:GetItems()
        
            local sortedKeys = {}
            for key, _ in pairs(Turbine.UI.ContentAlignment) do table.insert( sortedKeys, key ) end
            table.sort( sortedKeys )
        
            for key, name in pairs(sortedKeys) do
                local menuItem = Turbine.UI.MenuItem( name )
        
                menuItem.Click = function()
                    listBoxItem.buffbarTextLabelAlignmentMenu:SetText(name)
                    listBoxItem.ChangeFunction()
                end
                
                listBoxItem.menuItems:Add(menuItem)
            end
        
            listBoxItem.buffbarTextLabelAlignmentMenu.Click = function()
                listBoxItem.menu:ShowMenu()
            end
        
            itemHeight = itemHeight + 25
        
            listBoxItem.buffbarTextLabelFontLabel = Turbine.UI.Label()
            listBoxItem.buffbarTextLabelFontLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.buffbarTextLabelFontLabel:SetSize(200, 20)
            listBoxItem.buffbarTextLabelFontLabel:SetPosition(0, itemHeight)
            listBoxItem.buffbarTextLabelFontLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.buffbarTextLabelFontLabel:SetText("Text Font:")
        
            listBoxItem.buffbarTextLabelFontMenu = Turbine.UI.Lotro.Button()
            listBoxItem.buffbarTextLabelFontMenu:SetParent(listBoxItem.InnerBox)
            listBoxItem.buffbarTextLabelFontMenu:SetSize(200, 20)
            listBoxItem.buffbarTextLabelFontMenu:SetPosition(150, itemHeight)
            listBoxItem.buffbarTextLabelFontMenu:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.buffbarTextLabelFontMenu:SetText(value.BuffbarTextTable and value.BuffbarTextTable.Font or "Verdana14")
        
            listBoxItem.fontmenu = Turbine.UI.ContextMenu()
            listBoxItem.fontmenuItems = listBoxItem.fontmenu:GetItems()
        
            local fontsortedKeys = {}
            for key, _ in pairs(Turbine.UI.Lotro.Font) do table.insert( fontsortedKeys, key ) end
            table.sort( fontsortedKeys )
        
            for key, name in pairs(fontsortedKeys) do
                local menuItem = Turbine.UI.MenuItem( name )
        
                menuItem.Click = function()
                    listBoxItem.buffbarTextLabelFontMenu:SetText(name)
                    listBoxItem.ChangeFunction()
                end
                
                listBoxItem.fontmenuItems:Add(menuItem)
            end
        
            listBoxItem.buffbarTextLabelFontMenu.Click = function()
                listBoxItem.fontmenu:ShowMenu()
            end

            itemHeight = itemHeight + 25
        end

        if triggerType == "PlayerHits" or triggerType == "EnemyHits" then
            listBoxItem.triggerOnResist = Turbine.UI.Lotro.CheckBox()
            listBoxItem.triggerOnResist:SetParent(listBoxItem.InnerBox)
            listBoxItem.triggerOnResist:SetSize(300, 20)
            listBoxItem.triggerOnResist:SetPosition(0, itemHeight)
            listBoxItem.triggerOnResist:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.triggerOnResist:SetText("Also trigger on resist/miss")
            listBoxItem.triggerOnResist:SetChecked(value.Also_Trigger_On_Resist)

            listBoxItem.triggerOnResist.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25
        end

        if triggerType == "PlayerHits" or triggerType == "EnemyHits" then
            listBoxItem.onlyTriggerOnResist = Turbine.UI.Lotro.CheckBox()
            listBoxItem.onlyTriggerOnResist:SetParent(listBoxItem.InnerBox)
            listBoxItem.onlyTriggerOnResist:SetSize(300, 20)
            listBoxItem.onlyTriggerOnResist:SetPosition(0, itemHeight)
            listBoxItem.onlyTriggerOnResist:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.onlyTriggerOnResist:SetText("Only trigger on resist/miss")
            listBoxItem.onlyTriggerOnResist:SetChecked(value.Only_Trigger_On_Resist)

            listBoxItem.onlyTriggerOnResist.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25
        end

        if triggerType == "Corruption" then
            listBoxItem.targetLabel = Turbine.UI.Label()
            listBoxItem.targetLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.targetLabel:SetSize(250, 20)
            listBoxItem.targetLabel:SetPosition(0, itemHeight)
            listBoxItem.targetLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.targetLabel:SetText("Target name (Empty for all)")
        
            listBoxItem.targetNameBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.targetNameBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.targetNameBox:SetSize(100, 20)
            listBoxItem.targetNameBox:SetPosition(250, itemHeight)
            listBoxItem.targetNameBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.targetNameBox:SetText(value.Target)

            listBoxItem.targetNameBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25

            listBoxItem.effectLabel = Turbine.UI.Label()
            listBoxItem.effectLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.effectLabel:SetSize(250, 20)
            listBoxItem.effectLabel:SetPosition(0, itemHeight)
            listBoxItem.effectLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.effectLabel:SetText("Effect name (Empty for all)")
        
            listBoxItem.effectBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.effectBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.effectBox:SetSize(100, 20)
            listBoxItem.effectBox:SetPosition(250, itemHeight)
            listBoxItem.effectBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.effectBox:SetText(value.EffectName)

            listBoxItem.effectBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25
        end

        if triggerType == "Event Keyword" then
            listBoxItem.eventKeywordLabel = Turbine.UI.Label()
            listBoxItem.eventKeywordLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.eventKeywordLabel:SetSize(80, 20)
            listBoxItem.eventKeywordLabel:SetPosition(0, itemHeight)
            listBoxItem.eventKeywordLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.eventKeywordLabel:SetText("Event:")
        
            listBoxItem.eventKeywordBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.eventKeywordBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.eventKeywordBox:SetSize(100, 20)
            listBoxItem.eventKeywordBox:SetPosition(80, itemHeight)
            listBoxItem.eventKeywordBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.eventKeywordBox:SetText(value.Event_Keyword)

            listBoxItem.eventKeywordBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25
        end

        if value.Event then
            listBoxItem.eventKeywordUILabel = Turbine.UI.Label()
            listBoxItem.eventKeywordUILabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.eventKeywordUILabel:SetSize(80, 20)
            listBoxItem.eventKeywordUILabel:SetPosition(0, itemHeight)
            listBoxItem.eventKeywordUILabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.eventKeywordUILabel:SetText("Event:")
        
            listBoxItem.eventKeywordUIBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.eventKeywordUIBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.eventKeywordUIBox:SetSize(100, 20)
            listBoxItem.eventKeywordUIBox:SetPosition(80, itemHeight)
            listBoxItem.eventKeywordUIBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.eventKeywordUIBox:SetText(value.Event)

            listBoxItem.eventKeywordUIBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25
        end

        if (triggerType == "Target_HealthThreshold" or triggerType == "EventTrigger" or triggerType == "EffectAdded_Target" or triggerType == "Effects" or triggerType == "Skill_Ready") and UIType == "Conditions" and not triggerType == "Event_Variable" or value.Not_Applied ~= nil and not triggerType == "Event_Variable" then       
            listBoxItem.notAppliedBox = Turbine.UI.Lotro.CheckBox()
            listBoxItem.notAppliedBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.notAppliedBox:SetSize(200, 20)
            listBoxItem.notAppliedBox:SetPosition(0, itemHeight)
            listBoxItem.notAppliedBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            if triggerType == "Lock" then
                listBoxItem.notAppliedBox:SetText("When not available")
            elseif triggerType == "Quest" then
                listBoxItem.notAppliedBox:SetText("When not accepted")
            else
                listBoxItem.notAppliedBox:SetText("Not applied")
            end
            
            listBoxItem.notAppliedBox:SetChecked(value.Not_Applied)

            listBoxItem.notAppliedBox.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25
        end

        if triggerType == "Target_Morale_Threshold" then
            listBoxItem.dropdownTarget_Morale_Threshold = DropdownControl(listBoxItem, 100, itemHeight, {
                ["Text"] = value.Comparator,
                ["Items"] = {
                    [">="] = ">=",
                    ["<="] = "<=",
                }
            })

            listBoxItem.dropdownTarget_Morale_Threshold.ValueChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25

            listBoxItem.percentageThresholdLabel = Turbine.UI.Label()
            listBoxItem.percentageThresholdLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.percentageThresholdLabel:SetSize(120, 20)
            listBoxItem.percentageThresholdLabel:SetPosition(0, itemHeight)
            listBoxItem.percentageThresholdLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.percentageThresholdLabel:SetText("Percentage:")
        
            listBoxItem.percentageThresholdTextbox = Turbine.UI.Lotro.TextBox()
            listBoxItem.percentageThresholdTextbox:SetParent(listBoxItem.InnerBox)
            listBoxItem.percentageThresholdTextbox:SetSize(100, 20)
            listBoxItem.percentageThresholdTextbox:SetPosition(120, itemHeight)
            listBoxItem.percentageThresholdTextbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.percentageThresholdTextbox:SetText(tostring(value.Number))

            listBoxItem.percentageThresholdTextbox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25

        elseif (value.Comparator or value.Operator) and triggerType == "Target_HealthThreshold" then
            listBoxItem.ComparatorLabel = Turbine.UI.Label()
            listBoxItem.ComparatorLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.ComparatorLabel:SetSize(80, 20)
            listBoxItem.ComparatorLabel:SetPosition(0, itemHeight)
            listBoxItem.ComparatorLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.ComparatorLabel:SetText(tostring(value.Comparator or value.Operator))

            itemHeight = itemHeight + 25
        end

        if value.Phase then
            listBoxItem.phaseLabel = Turbine.UI.Label()
            listBoxItem.phaseLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.phaseLabel:SetSize(80, 20)
            listBoxItem.phaseLabel:SetPosition(0, itemHeight)
            listBoxItem.phaseLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.phaseLabel:SetText("Phase:")
        
            listBoxItem.phaseBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.phaseBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.phaseBox:SetSize(100, 20)
            listBoxItem.phaseBox:SetPosition(80, itemHeight)
            listBoxItem.phaseBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.phaseBox:SetText(value.Phase)

            listBoxItem.phaseBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25
        end

        if UIType == "Event Keyword" and triggerType == "PartyChat" then
            listBoxItem.onlyPartyLeaderCheckbox = Turbine.UI.Lotro.CheckBox()
            listBoxItem.onlyPartyLeaderCheckbox:SetParent(listBoxItem.InnerBox)
            listBoxItem.onlyPartyLeaderCheckbox:SetSize(300, 20)
            listBoxItem.onlyPartyLeaderCheckbox:SetPosition(0, itemHeight)
            listBoxItem.onlyPartyLeaderCheckbox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.onlyPartyLeaderCheckbox:SetChecked(false)
            listBoxItem.onlyPartyLeaderCheckbox:SetText("Only from party leader")
            listBoxItem.onlyPartyLeaderCheckbox:SetChecked(value.Party_Leader_Only)
    
            listBoxItem.onlyPartyLeaderCheckbox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25
        end

        if UIType == "Counter" then
            listBoxItem.counterTextLabel = Turbine.UI.Label()
            listBoxItem.counterTextLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.counterTextLabel:SetSize(250, 20)
            listBoxItem.counterTextLabel:SetPosition(0, itemHeight)
            listBoxItem.counterTextLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.counterTextLabel:SetText("Counter Text")
        
            listBoxItem.counterTextBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.counterTextBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.counterTextBox:SetSize(100, 20)
            listBoxItem.counterTextBox:SetPosition(250, itemHeight)
            listBoxItem.counterTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.counterTextBox:SetText(value.Text)

            listBoxItem.counterTextBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25

            listBoxItem.startCountLabel = Turbine.UI.Label()
            listBoxItem.startCountLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.startCountLabel:SetSize(250, 20)
            listBoxItem.startCountLabel:SetPosition(0, itemHeight)
            listBoxItem.startCountLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.startCountLabel:SetText("Start Count")
        
            listBoxItem.startCountTextBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.startCountTextBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.startCountTextBox:SetSize(100, 20)
            listBoxItem.startCountTextBox:SetPosition(250, itemHeight)
            listBoxItem.startCountTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.startCountTextBox:SetText(value.StartCount)

            listBoxItem.startCountTextBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25

            listBoxItem.minVisLabel = Turbine.UI.Label()
            listBoxItem.minVisLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.minVisLabel:SetSize(130, 20)
            listBoxItem.minVisLabel:SetPosition(0, itemHeight)
            listBoxItem.minVisLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.minVisLabel:SetText("Minimal visiblity:")
        
            listBoxItem.minVisBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.minVisBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.minVisBox:SetSize(50, 20)
            listBoxItem.minVisBox:SetPosition(130, itemHeight)
            listBoxItem.minVisBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.minVisBox:SetText(value.MinVis)

            listBoxItem.minVisBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end
        
            listBoxItem.maxVisLabel = Turbine.UI.Label()
            listBoxItem.maxVisLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.maxVisLabel:SetSize(135, 20)
            listBoxItem.maxVisLabel:SetPosition(180, itemHeight)
            listBoxItem.maxVisLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.maxVisLabel:SetText("Maximal visibility:")
        
            listBoxItem.maxVisBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.maxVisBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.maxVisBox:SetSize(50, 20)
            listBoxItem.maxVisBox:SetPosition(310, itemHeight)
            listBoxItem.maxVisBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.maxVisBox:SetText(value.MaxVis)

            listBoxItem.maxVisBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end
        
            itemHeight = itemHeight + 25
    
            listBoxItem.decrementBox = Turbine.UI.Lotro.CheckBox()
            listBoxItem.decrementBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.decrementBox:SetSize(100, 20)
            listBoxItem.decrementBox:SetPosition(0, itemHeight)
            listBoxItem.decrementBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.decrementBox:SetText("Decrement")
            listBoxItem.decrementBox:SetChecked(value.Decrement)

            listBoxItem.decrementBox.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25
    
            listBoxItem.numberTextLabel = Turbine.UI.Label()
            listBoxItem.numberTextLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.numberTextLabel:SetSize(150, 20)
            listBoxItem.numberTextLabel:SetPosition(0, itemHeight)
            listBoxItem.numberTextLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.numberTextLabel:SetText("Inc/dec amount:")
        
            listBoxItem.numberTextBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.numberTextBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.numberTextBox:SetSize(50, 20)
            listBoxItem.numberTextBox:SetPosition(150, itemHeight)
            listBoxItem.numberTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.numberTextBox:SetText(value.Number)

            listBoxItem.numberTextBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25
    
            listBoxItem.effectTextLabel = Turbine.UI.Label()
            listBoxItem.effectTextLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.effectTextLabel:SetSize(150, 20)
            listBoxItem.effectTextLabel:SetPosition(0, itemHeight)
            listBoxItem.effectTextLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.effectTextLabel:SetText("EffectName:")
        
            listBoxItem.effectTextBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.effectTextBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.effectTextBox:SetSize(50, 20)
            listBoxItem.effectTextBox:SetPosition(150, itemHeight)
            listBoxItem.effectTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.effectTextBox:SetText(value.EffectName)

            listBoxItem.effectTextBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end
        end

        if UIType == "BuffBar" then
            listBoxItem.lowerWiggleLabel = Turbine.UI.Label()
            listBoxItem.lowerWiggleLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.lowerWiggleLabel:SetSize(200, 20)
            listBoxItem.lowerWiggleLabel:SetPosition(0, itemHeight)
            listBoxItem.lowerWiggleLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.lowerWiggleLabel:SetText("Wiggle Stop Time:")
        
            listBoxItem.lowerWiggleBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.lowerWiggleBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.lowerWiggleBox:SetSize(100, 20)
            listBoxItem.lowerWiggleBox:SetPosition(200, itemHeight)
            listBoxItem.lowerWiggleBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.lowerWiggleBox:SetText((value.Wiggle_Lower or 0))
    
            listBoxItem.lowerWiggleBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25
            
            listBoxItem.upperWiggleLabel = Turbine.UI.Label()
            listBoxItem.upperWiggleLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.upperWiggleLabel:SetSize(200, 20)
            listBoxItem.upperWiggleLabel:SetPosition(0, itemHeight)
            listBoxItem.upperWiggleLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.upperWiggleLabel:SetText("Wiggle Start Time:")
        
            listBoxItem.upperWiggleBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.upperWiggleBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.upperWiggleBox:SetSize(100, 20)
            listBoxItem.upperWiggleBox:SetPosition(200, itemHeight)
            listBoxItem.upperWiggleBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.upperWiggleBox:SetText((value.Wiggle_Upper or 0))

            listBoxItem.upperWiggleBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25

            listBoxItem.alwaysWiggleBox = Turbine.UI.Lotro.CheckBox()
            listBoxItem.alwaysWiggleBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.alwaysWiggleBox:SetSize(200, 20)
            listBoxItem.alwaysWiggleBox:SetPosition(320, itemHeight)
            listBoxItem.alwaysWiggleBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.alwaysWiggleBox:SetChecked(value.Always_Wiggle)
            listBoxItem.alwaysWiggleBox:SetText("Always wiggle")

            listBoxItem.alwaysWiggleBox.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end

            itemHeight = itemHeight + 25
        end

        if UIType == "Timer" or UIType == "TimerGroup" then

            listBoxItem.timerNewColourCheckBox = Turbine.UI.Lotro.CheckBox()
            listBoxItem.timerNewColourCheckBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.timerNewColourCheckBox:SetSize(300, 20)
            listBoxItem.timerNewColourCheckBox:SetPosition(0, itemHeight)
            listBoxItem.timerNewColourCheckBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.timerNewColourCheckBox:SetText("Use Different Colour [0-255]")
            listBoxItem.timerNewColourCheckBox:SetChecked(value.Use_Custom_Colour)

            listBoxItem.timerNewColourCheckBox.CheckedChanged = function()
                listBoxItem.ChangeFunction()
            end
    
            itemHeight = itemHeight + 20
    
            listBoxItem.timerNewColourRedLabel = Turbine.UI.Label()
            listBoxItem.timerNewColourRedLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.timerNewColourRedLabel:SetSize(20, 20)
            listBoxItem.timerNewColourRedLabel:SetPosition(0, itemHeight)
            listBoxItem.timerNewColourRedLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.timerNewColourRedLabel:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
            listBoxItem.timerNewColourRedLabel:SetText("R")
    
            listBoxItem.timerNewColourRedTextBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.timerNewColourRedTextBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.timerNewColourRedTextBox:SetSize(60, 20)
            listBoxItem.timerNewColourRedTextBox:SetPosition(20, itemHeight)
            listBoxItem.timerNewColourRedTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.timerNewColourRedTextBox:SetText(tonumber(value.Custom_R) or 0)

            listBoxItem.timerNewColourRedTextBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end
    
            listBoxItem.timerNewColourGreenLabel = Turbine.UI.Label()
            listBoxItem.timerNewColourGreenLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.timerNewColourGreenLabel:SetSize(20, 20)
            listBoxItem.timerNewColourGreenLabel:SetPosition(80, itemHeight)
            listBoxItem.timerNewColourGreenLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.timerNewColourGreenLabel:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
            listBoxItem.timerNewColourGreenLabel:SetText("G")
    
            listBoxItem.timerNewColourGreenTextBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.timerNewColourGreenTextBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.timerNewColourGreenTextBox:SetSize(60, 20)
            listBoxItem.timerNewColourGreenTextBox:SetPosition(100, itemHeight)
            listBoxItem.timerNewColourGreenTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.timerNewColourGreenTextBox:SetText(tonumber(value.Custom_G) or 0)

            listBoxItem.timerNewColourGreenTextBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end
    
            listBoxItem.timerNewColourBlueLabel = Turbine.UI.Label()
            listBoxItem.timerNewColourBlueLabel:SetParent(listBoxItem.InnerBox)
            listBoxItem.timerNewColourBlueLabel:SetSize(20, 20)
            listBoxItem.timerNewColourBlueLabel:SetPosition(160, itemHeight)
            listBoxItem.timerNewColourBlueLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.timerNewColourBlueLabel:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
            listBoxItem.timerNewColourBlueLabel:SetText("B")
    
            listBoxItem.timerNewColourBlueTextBox = Turbine.UI.Lotro.TextBox()
            listBoxItem.timerNewColourBlueTextBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.timerNewColourBlueTextBox:SetSize(60, 20)
            listBoxItem.timerNewColourBlueTextBox:SetPosition(180, itemHeight)
            listBoxItem.timerNewColourBlueTextBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.timerNewColourBlueTextBox:SetText(tonumber(value.Custom_B) or 0)

            listBoxItem.timerNewColourBlueTextBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end
            
            itemHeight = itemHeight + 20

            listBoxItem.multilineCheckBox = Turbine.UI.Lotro.CheckBox()
            listBoxItem.multilineCheckBox:SetParent(listBoxItem.InnerBox)
            listBoxItem.multilineCheckBox:SetSize(300, 20)
            listBoxItem.multilineCheckBox:SetPosition(0, itemHeight)
            listBoxItem.multilineCheckBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
            listBoxItem.multilineCheckBox:SetText("Allow MultiLine Text")
            listBoxItem.multilineCheckBox:SetChecked(value.MultiLine)

            listBoxItem.multilineCheckBox.TextChanged = function()
                listBoxItem.ChangeFunction()
            end
    
            itemHeight = itemHeight + 20
        end
    end



    listBoxItem.InnerBox:SetSize(innerWidth, itemHeight)
    listBoxItem:SetSize(width, itemHeight + 2)

    listBoxItem.ItemSize = itemHeight + 2
    listBoxItem:SetSize(listBoxItem:GetWidth(), 24)
    listBoxItem.label:SetText(string.format("< %s", tostring(key)))

    listBoxItem.ChangeFunction = function()
        func(key, nil)

        -- CHeck special case for countdown
        if listBoxItem.countdownTypeBar and not(string.find(triggerType, "Target_HealthThreshold")) then
            local time = tonumber(listBoxItem.countdownTypeBar:GetText()) or 0
            if listBoxItem.timerCheckBox and listBoxItem.timerCheckBox:IsChecked() then time = listBoxItem.timerCheckBox:IsChecked() end
            func(key, tonumber(time))
            return
        end

        -- Handle Icon case
        if listBoxItem.iconShowBox then
            func(key, listBoxItem.iconShowBox:IsChecked())
            return
        end

        -- Handle note activation case
        if UIType == "Note Activation" then
            func(key, tostring(listBoxItem.noteEventBar:GetText()))
            return
        end

        -- Hanlde special note case
        if UIType == "Note Event" and not(string.find(triggerType, "HealthThreshold")) then
            func(key, tostring(listBoxItem.noteEventBar:GetText()))
            return
        end

        -- Handle special sound case
        if UIType == "Sound" and not(string.find(triggerType, "HealthThreshold")) then
            func(key, tostring(listBoxItem.soundButton:GetText()))
            return
        end

        if UIType == "listBoxItem" and type(value) ~= "table" then
            local countdownValue = tonumber(listBoxItem.countdownBar:GetText()) or 0
            if listBoxItem.timerCheckBox and listBoxItem.timerCheckBox:IsChecked() then countdownValue = listBoxItem.timerCheckBox:IsChecked() end
            func(key, countdownValue)
            return
        end


        local rewrittenValue = {}
        for valueKey, valueValue in pairs(value) do
            rewrittenValue[valueKey] = valueValue
        end
        
        -- Check for timer value
        if listBoxItem.timeBar then 
            rewrittenValue.Time = tonumber(listBoxItem.timeBar:GetText()) or 0
            if listBoxItem.timerCheckBox and listBoxItem.timerCheckBox:IsChecked() then rewrittenValue.Time = listBoxItem.timerCheckBox:IsChecked() end
        end

        if listBoxItem.countdownBar then 
            rewrittenValue.Countdown = tonumber(listBoxItem.countdownBar:GetText()) or 0
            if listBoxItem.timerCheckBox and listBoxItem.timerCheckBox:IsChecked() then rewrittenValue.Countdown = listBoxItem.timerCheckBox:IsChecked() end
        end

        -- Check health threshold value
        if listBoxItem.healthThresholdTextBox then
            rewrittenValue.Number = tonumber(listBoxItem.healthThresholdTextBox:GetText())
        end

        if listBoxItem.variableBooleanBar then
            rewrittenValue.Value = listBoxItem.variableBooleanBar:IsChecked()
        end

        if listBoxItem.variableNumberBar then
            rewrittenValue.Value = tonumber(listBoxItem.variableNumberBar:GetText()) or 0
        end

        if listBoxItem.variableStringBar then
            rewrittenValue.Value = tostring(listBoxItem.variableStringBar:GetText()) or ""
        end

        -- Check text for UI element
        if listBoxItem.messageTextBox then
            rewrittenValue.Message = tostring(listBoxItem.messageTextBox:GetText())
        end

        if listBoxItem.textBox then
            rewrittenValue.Text = tostring(listBoxItem.textBox:GetText())
        end

        -- Check unique value
        if listBoxItem.uniqueCheckBox then
            rewrittenValue.Unique = listBoxItem.uniqueCheckBox:IsChecked()
        end

        -- Check override value
        if listBoxItem.overrideCheckBox then
            rewrittenValue.Override = listBoxItem.overrideCheckBox:IsChecked()
        end

        -- Incrase value
        if  listBoxItem.increaseCheckbox then
            rewrittenValue.Increasing = listBoxItem.increaseCheckbox:IsChecked()
        end

        -- Highlight
        if listBoxItem.highlightCheckbox then
            rewrittenValue.Highlight = listBoxItem.highlightCheckbox:IsChecked()
        end

        -- Match Icon
        if listBoxItem.matchiconBox then
            rewrittenValue.Match_icon = listBoxItem.matchiconBox:IsChecked()
        end

        if listBoxItem.matchIconBox then
            rewrittenValue.Match_Icon = listBoxItem.matchIconBox:IsChecked()
        end

        if listBoxItem.fitIconBox then
            rewrittenValue.Fit_Icon = listBoxItem.fitIconBox:IsChecked()
        end

        if listBoxItem.argsCheckBox then
            rewrittenValue.Args = listBoxItem.argsCheckBox:IsChecked()
        end

        --Not applied
        if listBoxItem.notAppliedBox then
            rewrittenValue.Not_Applied = listBoxItem.notAppliedBox:IsChecked()
        end

        -- Show Icon
        if listBoxItem.showIconBox then
            rewrittenValue.Show_Icon = listBoxItem.showIconBox:IsChecked()
        end

        -- Hanlde normal event
        if listBoxItem.noteEventBar then
            rewrittenValue.Event = tostring(listBoxItem.noteEventBar:GetText())
        end

        -- Handle threshold sound case
        if listBoxItem.soundButton then
            rewrittenValue.Sound =  tostring(listBoxItem.soundButton:GetText())
        end

        if listBoxItem.skillLabelhighlightCheckbox then
            rewrittenValue.Highlight_Value = listBoxItem.skillLabelhighlightCheckbox:IsChecked()
        end

        -- Resource threshold value
        if listBoxItem.conditionThresholdTextBox then
            rewrittenValue.Number = tonumber(tostring(listBoxItem.conditionThresholdTextBox:GetText())) or 0
        end

        -- Trigger keyword
        if listBoxItem.eventTriggerTextBox then
            if listBoxItem.eventTriggerTextBox:GetText() == "" then
                rewrittenValue.Event_Keyword = nil
            else
                rewrittenValue.Event_Keyword = tostring(listBoxItem.eventTriggerTextBox:GetText())
            end
        end

        if listBoxItem.counterTextBox then
            rewrittenValue.Text = tostring(listBoxItem.counterTextBox:GetText()) or ""
        end

        if listBoxItem.appliactionNumberBar then
            rewrittenValue.Applications = tonumber(listBoxItem.appliactionNumberBar:GetText()) or 0
        end

        if listBoxItem.groupVitalsQueueName then
            rewrittenValue.Effect_Channel = listBoxItem.groupVitalsQueueName and listBoxItem.groupVitalsQueueName:GetText() ~= "" and listBoxItem.groupVitalsQueueName:GetText() or nil
        end

        if listBoxItem.effectBox then
            rewrittenValue.EffectName = tostring(listBoxItem.effectBox:GetText()) or ""
        end

        if listBoxItem.startCountTextBox then
            rewrittenValue.StartCount = tonumber(tostring(listBoxItem.startCountTextBox:GetText())) or 0
        end

        if listBoxItem.targetNameBox then
            rewrittenValue.Target =  tonumber(tostring(listBoxItem.targetNameBox:GetText())) or ""
        end

        if listBoxItem.minVisBox then
            rewrittenValue.MinVis =  tonumber(tostring(listBoxItem.minVisBox:GetText())) or 0
        end

        if listBoxItem.maxVisBox then
            rewrittenValue.MaxVis =  tonumber(tostring(listBoxItem.maxVisBox:GetText())) or 0
        end

        if listBoxItem.decrementBox then
            rewrittenValue.Decrement =  listBoxItem.decrementBox:IsChecked()
        end

        if listBoxItem.numberTextBox then
            rewrittenValue.Number =  tonumber(tostring(listBoxItem.numberTextBox:GetText())) or 0
        end
        
        if listBoxItem.effectTextBox then
            rewrittenValue.EffectName = tostring(listBoxItem.effectTextBox:GetText()) or ""
        end

        if listBoxItem.eventKeywordBox then
            rewrittenValue.Event_Keyword = tostring(listBoxItem.eventKeywordBox:GetText()) or ""
        end

        if listBoxItem.eventKeywordUIBox then
            rewrittenValue.Event = tostring(listBoxItem.eventKeywordUIBox:GetText()) or ""
        end

        if listBoxItem.phaseBox then
            rewrittenValue.Phase = tonumber(tostring(listBoxItem.phaseBox:GetText()))
        end

        if listBoxItem.lowerWiggleBox then
            rewrittenValue.Wiggle_Lower = tonumber(tostring(listBoxItem.lowerWiggleBox:GetText()))
        end

        if listBoxItem.upperWiggleBox then
            rewrittenValue.Wiggle_Upper = tonumber(tostring(listBoxItem.upperWiggleBox:GetText()))
        end

        if listBoxItem.alwaysWiggleBox then
            rewrittenValue.Always_Wiggle = listBoxItem.alwaysWiggleBox:IsChecked()
        end
        
        if listBoxItem.triggerOnResist then
            rewrittenValue.Also_Trigger_On_Resist = listBoxItem.triggerOnResist:IsChecked()
        end
        
        if listBoxItem.onlyTriggerOnResist then
            rewrittenValue.Only_Trigger_On_Resist = listBoxItem.onlyTriggerOnResist:IsChecked()
        end

        if listBoxItem.fightTierBox then
            local tierInfo = tonumber(listBoxItem.fightTierBox:GetText()) or 1
            if listBoxItem.fightTierOverrideBox and listBoxItem.fightTierOverrideBox:IsChecked() then
                tierInfo = listBoxItem.fightTierOverrideBox:IsChecked()
            end

            rewrittenValue.Tier_Info = tierInfo
        end

        if listBoxItem.ccTypeTextBox then
            local ccTypeInfo = tostring(listBoxItem.ccTypeTextBox:GetText())
            if listBoxItem.ccTypeOverrideBox and listBoxItem.ccTypeOverrideBox:IsChecked() then
                ccTypeInfo = listBoxItem.ccTypeOverrideBox:IsChecked()
            end

            rewrittenValue.CCType = ccTypeInfo
        end

        if listBoxItem.buffbarTextLabelBox then
            local useBuffBarTextLabel = listBoxItem.buffbarTextLabelBox and string.len(listBoxItem.buffbarTextLabelBox:GetText()) > 0
            local buffbartextTable = {}


            buffbartextTable.Text = listBoxItem.buffbarTextLabelBox and tostring(listBoxItem.buffbarTextLabelBox:GetText()) or ""
            buffbartextTable.TextAlignment = listBoxItem.buffbarTextLabelAlignmentMenu and tostring(listBoxItem.buffbarTextLabelAlignmentMenu:GetText()) or "MiddleCenter"
            buffbartextTable.Font = listBoxItem.buffbarTextLabelFontMenu and tostring(listBoxItem.buffbarTextLabelFontMenu:GetText()) or "Verdana14"


            rewrittenValue.BuffbarTextUsed = useBuffBarTextLabel
            rewrittenValue.BuffbarTextTable = buffbartextTable
        end

        -- Party Event
        if listBoxItem.partyHighlightOnCheckbox then
            rewrittenValue.Highlight_On = listBoxItem.partyHighlightOnCheckbox and listBoxItem.partyHighlightOnCheckbox:IsChecked()
        end

        if listBoxItem.partyHighlightOnTextbox then
            rewrittenValue.Highlight_On_Time = listBoxItem.partyHighlightOnTextbox and tonumber(listBoxItem.partyHighlightOnTextbox:GetText()) or 0
        end

        if listBoxItem.partyHighlightOnCheckboxFromSource then
            rewrittenValue.Highlight_Time_From_Trigger = listBoxItem.listBoxItem.partyHighlightOnCheckboxFromSource:IsChecked()
        end

        if listBoxItem.partyHighlightOffCheckbox then
            rewrittenValue.Highlight_Off = listBoxItem.partyHighlightOffCheckbox and listBoxItem.partyHighlightOffCheckbox:IsChecked()
        end

        if listBoxItem.iconChangeCheckbox then
            rewrittenValue.Change_Icon_Status = listBoxItem.iconChangeCheckbox and listBoxItem.iconChangeCheckbox:IsChecked()
        end

        if listBoxItem.iconTurnOnCheckbox then
            rewrittenValue.Icon_Off = listBoxItem.iconTurnOnCheckbox and listBoxItem.iconTurnOnCheckbox:IsChecked()
        end

        if listBoxItem.iconButton then
            rewrittenValue.Icon_Type = listBoxItem.iconButton and listBoxItem.iconButton:GetText()
        end
        
        if listBoxItem.affectAllPartyMembersCheckbox then
            rewrittenValue.All_Party_Members = listBoxItem.affectAllPartyMembersCheckbox and listBoxItem.affectAllPartyMembersCheckbox:IsChecked()
        end

        if listBoxItem.partyLeaderCheckbox then
            rewrittenValue.Party_Leader = listBoxItem.partyLeaderCheckbox and listBoxItem.partyLeaderCheckbox:IsChecked()
        end

        if listBoxItem.patternMatchCheckbox then
            rewrittenValue.Pattern_Matching = listBoxItem.patternMatchCheckbox and listBoxItem.patternMatchCheckbox:IsChecked()
        end

        if listBoxItem.partyBoxTimerCheckbox then
            rewrittenValue.Start_Box_Timer = listBoxItem.partyBoxTimerCheckbox and listBoxItem.partyBoxTimerCheckbox:IsChecked()
        end

        if listBoxItem.partyBoxTimerTextbox then
            rewrittenValue.Box_Timer_Time = listBoxItem.partyBoxTimerTextbox and tonumber(listBoxItem.partyBoxTimerTextbox:GetText()) or 0
        end

        if listBoxItem.partyBoxTimerButton then
            rewrittenValue.Box_Timer_Position = listBoxItem.partyBoxTimerButton and listBoxItem.partyBoxTimerButton:GetText() or ""
        end

        if listBoxItem.partyUseMatchAsTarget then
            rewrittenValue.Use_Match_As_Target = listBoxItem.partyUseMatchAsTarget and listBoxItem.partyUseMatchAsTarget:IsChecked()
        end

        if listBoxItem.timerChangeTextCheckbox then
            rewrittenValue.Change_Text = listBoxItem.timerChangeTextCheckbox and listBoxItem.timerChangeTextCheckbox:IsChecked()
        end

        if listBoxItem.timerChangeTextbox then
            rewrittenValue.Change_Text_Text = listBoxItem.timerChangeTextbox and tostring(listBoxItem.timerChangeTextbox:GetText())
        end

        if listBoxItem.timerChangeIconheckbox then
            rewrittenValue.Change_Icon = listBoxItem.timerChangeIconheckbox and listBoxItem.timerChangeIconheckbox:IsChecked()
        end

        if listBoxItem.timerTimerIconTextBox then
            rewrittenValue.Change_Icon_Icon = listBoxItem.timerTimerIconTextBox and tonumber(listBoxItem.timerTimerIconTextBox:GetText()) or 0
        end

        if listBoxItem.onlyPartyLeaderCheckbox then
            rewrittenValue.Party_Leader_Only = listBoxItem.onlyPartyLeaderCheckbox and listBoxItem.onlyPartyLeaderCheckbox:IsChecked()
        end

        if listBoxItem.timerNewColourCheckBox then
            rewrittenValue.Use_Custom_Colour = listBoxItem.timerNewColourCheckBox and listBoxItem.timerNewColourCheckBox:IsChecked()
        end

        if listBoxItem.timerNewColourRedTextBox then
            rewrittenValue.Custom_R = listBoxItem.timerNewColourRedTextBox and  tonumber(listBoxItem.timerNewColourRedTextBox:GetText()) or 0
        end

        if listBoxItem.timerNewColourGreenTextBox then
            rewrittenValue.Custom_G = listBoxItem.timerNewColourGreenTextBox and  tonumber(listBoxItem.timerNewColourGreenTextBox:GetText()) or 0
        end

        if listBoxItem.timerNewColourBlueTextBox then
            rewrittenValue.Custom_B = listBoxItem.timerNewColourBlueTextBox and  tonumber(listBoxItem.timerNewColourBlueTextBox:GetText()) or 0
        end

        if listBoxItem.eventTimeBar then
            rewrittenValue.Use_Delay = listBoxItem.eventTimeBar and listBoxItem.eventTimeBar:IsChecked()
        end

        if listBoxItem.eventTimeTextBox then
            rewrittenValue.Delay_Timer = listBoxItem.eventTimeTextBox and  tonumber(listBoxItem.eventTimeTextBox:GetText()) or 0
        end

        if listBoxItem.timerIconGroupTextTextBox then
            rewrittenValue.Text = listBoxItem.timerIconGroupTextTextBox and tostring(listBoxItem.timerIconGroupTextTextBox:GetText()) or ""
        end

        if listBoxItem.timerIconGroupVariableNameTextBox then
            rewrittenValue.Variable_Name = listBoxItem.timerIconGroupVariableNameTextBox and listBoxItem.timerIconGroupVariableNameTextBox:GetText() or ""
        end

        if listBoxItem.timerIconGroupTextBox then
            rewrittenValue.Icon = listBoxItem.timerIconGroupTextBox and listBoxItem.timerIconGroupTextBox:GetText() or ""
        end

        if listBoxItem.timerIconGroupInvisibleActive then
            rewrittenValue.Invisible_While_Active = listBoxItem.timerIconGroupInvisibleActive and listBoxItem.timerIconGroupInvisibleActive:IsChecked()
        end

        if listBoxItem.timerIconGroupInvisibleNotActive then
            rewrittenValue.Invisible_While_Not_Active = listBoxItem.timerIconGroupInvisibleNotActive and listBoxItem.timerIconGroupInvisibleNotActive:IsChecked()
        end

        if listBoxItem.timerIconGroupSortOrderTextBox then
            rewrittenValue.Sort_Order = listBoxItem.timerIconGroupSortOrderTextBox and tonumber(tostring(listBoxItem.timerIconGroupSortOrderTextBox:GetText()))
        end

        if listBoxItem.multilineCheckBox then
            rewrittenValue.MultiLine = listBoxItem.multilineCheckBox and listBoxItem.multilineCheckBox:IsChecked() or false
        end

        if listBoxItem.conditionTextBox then
            rewrittenValue.Condition_Name = listBoxItem.conditionTextBox and listBoxItem.conditionTextBox:GetText() or ""
        end

        if listBoxItem.conditionEventValueCheckBox then
            rewrittenValue.Condition_Value = listBoxItem.conditionEventValueCheckBox and listBoxItem.conditionEventValueCheckBox:IsChecked() and 1 or 0
        end

        if listBoxItem.dropdownTarget_Morale_Threshold then
            rewrittenValue.Comparator = listBoxItem.dropdownTarget_Morale_Threshold:GetValue() or "<="
        end

        if listBoxItem.percentageThresholdTextbox then
            rewrittenValue.Number = tonumber(tostring(listBoxItem.percentageThresholdTextbox:GetText())) or 0
        end
        

        func(key, rewrittenValue)
    end

    return listBoxItem
end