-- parentcontrol
-- width of listbox container
-- triggertype of dropdown
-- listbox control object
-- overridevisible always extend options tabs
-- value initial value table
-- execute on change
function GenerateOptionsPage(uiType, parentControl, width, triggerType, listbox, overrideVisible, value, changeFunction)
    local elementTable = {}
    listbox:ClearItems()

    if triggerType == "Event" then
        PrimeUIListBoxElements.GetEventItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    end

    if  triggerType ~= "CCBreak" and 
        triggerType ~= "Corruption" and 
        triggerType ~= "DNFApplied" and 
        triggerType ~= "DNFRemoved" and 
        triggerType ~= "FightStart" and
        triggerType ~= "FightPhase" and
        triggerType ~= "FightEnd" and
        triggerType ~= "Target_Info" and
        triggerType ~= "PvP KB" and
        triggerType ~= "PvP Death"  then
        PrimeUIListBoxElements.GetKeyTriggerItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    end

    if triggerType == "FightStart" or triggerType == "FightPhase" or triggerType == "FightEnd" then
        PrimeUIListBoxElements.GetFightItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    end

    if triggerType == "Corruption" then
        PrimeUIListBoxElements.GetCorruptionItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    end

    PrimeUIListBoxElements.GetExtraTriggerItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)

    if uiType == "Counter" then
        PrimeUIListBoxElements.GetCounterItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    end

    if uiType == "CounterGroup" or uiType == "AlertGroup" or uiType == "Alert" or uiType == "TimerGroup2" or uiType == "Circle Timer" or uiType == "TimerIcon2" or uiType == "ValueBar2" or uiType == "BuffBar2" then
        if uiType == "CounterGroup" then
            PrimeUIListBoxElements.GetCounterGroupItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
        else
            PrimeUIListBoxElements.CreateTimerItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
        end

        PrimeUIListBoxElements.CreateTimerTextItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)

        if uiType ~= "TimerIcon2" and uiType ~= "ValueBar2" and uiType ~= "Circle Timer" then
            PrimeUIListBoxElements.GetIconItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
        end
    end

    if uiType == "ValueBar2" then
        PrimeUIListBoxElements.GetValuebarItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    end

    if uiType == "TimerIcon2" or uiType == "BuffBar2" then
        PrimeUIListBoxElements.GetScaleChangingItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
        PrimeUIListBoxElements.GetScaleChangingOverTimeItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
        PrimeUIListBoxElements.GetOpacityChangingItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
        PrimeUIListBoxElements.GetOpacityChangingOverTimeItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
        PrimeUIListBoxElements.GetRotationItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
        PrimeUIListBoxElements.GetWiggleItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
        if uiType == "TimerIcon2" then -- stop double buffbar behaviour items
            PrimeUIListBoxElements.GetBehaviourItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
            PrimeUIListBoxElements.GetIconChangeItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
        end
        
    end

    if uiType == "TimerGroup2" or uiType == "BuffBar2" or uiType == "CounterGroup" then
        if uiType == "TimerGroup2" then
            PrimeUIListBoxElements.GetTimerColourItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
        end

        PrimeUIListBoxElements.GetHighlightItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)

        -- ?
        PrimeUIListBoxElements.GetBehaviourItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)

        PrimeUIListBoxElements.GetEventAfterTriggerItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    end

    if uiType == "AlertGroup" then 
        PrimeUIListBoxElements.GetBehaviourItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    end

    if uiType == "Event Keyword" then
        PrimeUIListBoxElements.GetEventKeywordItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    end

    if uiType == "Party_Event" then
        PrimeUIListBoxElements.GetPartyHighlightItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
        PrimeUIListBoxElements.GetPartyIconItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
        PrimeUIListBoxElements.GetPartyBoxTimerItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    end

    if uiType == "TimerIconGroup" then
        PrimeUIListBoxElements.GetTimerIconGroupItems(parentControl, listbox, width, elementTable, overrideVisible, triggerType, uiType, value, changeFunction)
    end

    parentControl.Format()

    return elementTable
end

function GenerateOptionsForm(uiType, nodeCollection, width, dataChangeFunction, triggerOptions, value, existingItems)
    local triggerBox = Turbine.UI.TreeNode()
    triggerBox.value = value
    triggerBox:SetSize(width, 25)
    triggerBox:SetBackColor(Turbine.UI.Color(5/255, 15/255, 38/255))

    triggerBox.triggerHeaderLabel = Turbine.UI.Label()
    triggerBox.triggerHeaderLabel:SetParent(triggerBox)
    triggerBox.triggerHeaderLabel:SetSize(triggerBox:GetWidth(), 25)
    triggerBox.triggerHeaderLabel:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleLeft)
    triggerBox.triggerHeaderLabel:SetFont(Turbine.UI.Lotro.Font.TrajanProBold16)
    triggerBox.triggerHeaderLabel:SetFontStyle(Turbine.UI.FontStyle.Outline)
    triggerBox.triggerHeaderLabel:SetForeColor(Turbine.UI.Color.White)
    triggerBox.triggerHeaderLabel:SetOutlineColor(Turbine.UI.Color.Black)
    triggerBox.triggerHeaderLabel:SetMouseVisible(true)   
    triggerBox.triggerHeaderLabel:SetPosition(0, 0)
    triggerBox.triggerHeaderLabel:SetBackColor(Turbine.UI.Color(0.2,0.15,0.53))

    triggerBox.triggerHeaderLabel.MouseEnter = function()
        triggerBox.triggerHeaderLabel:SetBackColor(Turbine.UI.Color.DarkSlateBlue)
    end

    triggerBox.triggerHeaderLabel.MouseLeave = function()
        triggerBox.triggerHeaderLabel:SetBackColor(Turbine.UI.Color(0.2,0.15,0.53))
    end

    triggerBox.expanded = true

    triggerBox.handleExpand = function(expand)
        triggerBox.expanded = expand
        triggerBox.Format()
        triggerBox:SetHeight(triggerBox.expanded and 25 or triggerBox.listBox:GetHeight() + triggerBox.listBox:GetTop())


        triggerBox.setLabelText()
    end

    
    triggerBox.triggerHeaderLabel.MouseClick = function()
        triggerBox.handleExpand(not triggerBox.expanded)
    end


    triggerBox.triggerElements = {}
    triggerBox.triggerSelectionBox = DropdownControl(triggerBox, 200, 0, 
    {
        ["Type"] = "Dropdown",
        ["Text"] = triggerBox.value.Trigger_Type or "No Trigger",
        ["Variable"] = "",
        ["Items"] = triggerOptions})


    triggerBox.triggerSelectionBoxLabel = Turbine.UI.Label()
    triggerBox.triggerSelectionBoxLabel:SetParent(triggerBox)
    triggerBox.triggerSelectionBoxLabel:SetSize(100, 20)
    triggerBox.triggerSelectionBoxLabel:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleLeft)
    triggerBox.triggerSelectionBoxLabel:SetFont(Turbine.UI.Lotro.Font.TrajanProBold16)
    triggerBox.triggerSelectionBoxLabel:SetFontStyle(Turbine.UI.FontStyle.Outline)
    triggerBox.triggerSelectionBoxLabel:SetForeColor(Turbine.UI.Color.White)
    triggerBox.triggerSelectionBoxLabel:SetOutlineColor(Turbine.UI.Color.Black)
    triggerBox.triggerSelectionBoxLabel:SetText("Trigger Type:")
    triggerBox.triggerSelectionBoxLabel:SetMouseVisible(false)   
    triggerBox.triggerSelectionBoxLabel:SetPosition(0, 30)

    triggerBox.triggerSelectionBox:SetPosition(triggerBox.triggerSelectionBoxLabel:GetWidth(), 30)

    triggerBox.removeButton = UI.Button()
    triggerBox.removeButton:SetParent(triggerBox)
    triggerBox.removeButton:SetPosition(triggerBox.triggerSelectionBox:GetWidth() + triggerBox.triggerSelectionBox:GetLeft() + 10, triggerBox.triggerSelectionBox:GetTop())
    triggerBox.removeButton:SetSize(80, 20)
    triggerBox.removeButton:SetText("Remove")

    triggerBox.removeButton.MouseClick = function()
        for k, v in pairs(existingItems) do
            if v == value then
                existingItems[k] = nil
            end
        end
        nodeCollection:Remove(triggerBox)
        dataChangeFunction()
    end

    triggerBox.listBox = Turbine.UI.ListBox()
    triggerBox.listBox:SetParent(triggerBox)
    triggerBox.listBox:SetPosition(0, triggerBox.triggerSelectionBox:GetTop() + triggerBox.triggerSelectionBox:GetHeight())

    triggerBox.getTriggerResultsFromUI = function()
        local triggerResults = ExtractResultTable(triggerBox.triggerElements) or {}

        triggerResults.Trigger_Type = triggerBox.triggerSelectionBox:GetValue() or "No Trigger"

        return triggerResults
    end

    triggerBox.changeFunction = function()
        local newValues = triggerBox.getTriggerResultsFromUI()
        for k, v in pairs(newValues) do
            value[k] = v
        end

        if  value.Trigger_Type == "CCBreak" or 
            value.Trigger_Type == "FightStart" or 
            value.Trigger_Type == "FightPhase" or 
            value.Trigger_Type == "FightEnd" or
            value.Trigger_Type == "Target_Info" then
            value.Trigger_Key = ""
        end

        triggerBox.setLabelText()
        dataChangeFunction()
        --func()
    end

    triggerBox.setLabelText = function()
        triggerBox.triggerHeaderLabel:SetText(string.format("%s %s: %s", triggerBox.expanded and ">" or "<", triggerBox.value.Trigger_Type or "No Trigger", triggerBox.value.Trigger_Key or ""))
    end

    triggerBox.formatControl = function()
        triggerBox.triggerElements = GenerateOptionsPage(uiType, triggerBox, width, triggerBox.triggerSelectionBox:GetValue(), triggerBox.listBox, true, CombineTriggerBoxResults(triggerBox.value, ExtractResultTable(triggerBox.triggerElements)), triggerBox.changeFunction)

        triggerBox.value.Trigger_Type = triggerBox.triggerSelectionBox:GetValue()

        local listBoxHeight = 0
        for j = 1, triggerBox.listBox:GetItemCount() do
            listBoxHeight = listBoxHeight + triggerBox.listBox:GetItem(j):GetHeight()
        end

        triggerBox.listBox:SetSize(triggerBox:GetWidth(), listBoxHeight)
        triggerBox:SetHeight(25 + triggerBox.listBox:GetHeight() + 30)
    end

    triggerBox.triggerSelectionBox.ValueChanged = function()
        triggerBox.formatControl()
        triggerBox.Format()
        triggerBox.setLabelText()
        dataChangeFunction()
    end

    triggerBox.Format = function()
        triggerBox.triggerHeaderLabel:SetSize(triggerBox:GetWidth(), 25)
        triggerBox.removeButton:SetPosition(triggerBox.triggerSelectionBox:GetWidth() + triggerBox.triggerSelectionBox:GetLeft() + 10, triggerBox.triggerSelectionBox:GetTop())

        local height = 0
        for i = 1, triggerBox.listBox:GetItemCount() do
            triggerBox.listBox:GetItem(i):SetWidth(triggerBox:GetWidth() - 10)
            if triggerBox.listBox:GetItem(i).Format then
                triggerBox.listBox:GetItem(i):Format()
            end

            height = height + triggerBox.listBox:GetItem(i):GetHeight()
        end

        triggerBox.listBox:SetSize(triggerBox:GetWidth() - 10, height)
        if triggerBox.expanded then
            triggerBox:SetHeight(25)
        else
            triggerBox:SetHeight(height + triggerBox.listBox:GetTop())
        end
    end

    
    triggerBox.formatControl()
    triggerBox.setLabelText()
    --

    triggerBox.handleExpand(triggerBox.expanded)

    return triggerBox
end

function ExtractResultTable(elementTable)
    local triggerEntry = {}

    if elementTable then
        for key, value in pairs(elementTable) do
            for k, v in pairs(value:GetValues()) do
                triggerEntry[k] = v
            end
        end
    end

    return triggerEntry
end

function CombineTriggerBoxResults(t1, t2)
    for key, value in pairs(t2) do
        t1[key] = value
    end

    return t1
end  

function CreateOptionsListbox(uiType, nodeCollection, width, dataChangeFunction, triggerOptions, existingItems)
    local triggerBox = Turbine.UI.TreeNode()
    triggerBox:SetSize(width, 0)
    triggerBox:SetBackColor(Turbine.UI.Color.Green)


    triggerBox.addTimerButton = UI.Button()
    triggerBox.addTimerButton:SetParent(triggerBox)
    triggerBox.addTimerButton:SetPosition(0, 0)
    triggerBox.addTimerButton:SetText("Add New Trigger")
    triggerBox.addTimerButton:SetSize(triggerBox:GetWidth(), 20)

    triggerBox.addTimerButton.Click = function()
        local newValue = {}
        table.insert(existingItems, newValue)
        local node = PrimeUIElementOptions.GenerateOptionsForm(uiType, nodeCollection, triggerBox:GetWidth(), dataChangeFunction, triggerOptions, newValue, existingItems)
        node.expanded = false
        node:Format()
        nodeCollection:Add(node)
        node:Expand()
        --headerNode.styleControl:Expand()

        dataChangeFunction()
    end

    triggerBox:SetSize(width, triggerBox.addTimerButton:GetTop() + triggerBox.addTimerButton:GetHeight())

    triggerBox.Format = function(newWidth)
        --triggerBox:SetSize(newWidth, triggerBox.addTimerButton:GetTop() + triggerBox.addTimerButton:GetHeight())
        triggerBox.addTimerButton:SetWidth(triggerBox:GetWidth())
        triggerBox.addTimerButton:Format()
    end

    return triggerBox
end

function HandleListBoxCreation(uiType, nodeCollection, width, dataChangeFunction, triggerOptions, existingItems)
    nodeCollection:Add(CreateOptionsListbox(uiType, nodeCollection, width,  dataChangeFunction, triggerOptions, existingItems))

    for key, value in pairs(existingItems) do
        nodeCollection:Add(GenerateOptionsForm(uiType, nodeCollection, width, dataChangeFunction, triggerOptions, value, existingItems))
    end
end