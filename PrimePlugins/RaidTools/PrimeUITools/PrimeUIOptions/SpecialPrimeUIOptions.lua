SpecialPrimeUIOptions = abstract_class(Turbine.UI.TreeNode)
function SpecialPrimeUIOptions:Constructor(width, data, triggerType, listboxItems, UIType, func, optionsPage, parentData)
    Turbine.UI.TreeNode.Constructor(self)
    self:SetMouseVisible(false)
    self:SetBackColor(Turbine.UI.Color.Black)
    self:SetSize(width, 650)
    self:Expand()

    self.parentData = parentData
    self.listboxItems = listboxItems
    self.optionsPage = optionsPage

    self.timerButtons = {}

    -- The header label with the trigger name
    self.label = Turbine.UI.Label()
    self.label:SetParent(self)

    self.label:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold19)
    self.label:SetPosition(0, 0)
    self.label:SetText(string.format("%s (%s)", triggerType, tostring(tablelength(self.listboxItems))))
    self.label:SetBackColor(Turbine.UI.Color.Black)

    self.addTimerButton = UI.Button()
    self.addTimerButton:SetParent(self)

    self.addTimerButton:SetText("Add Timer")


    self.timerListBox = Turbine.UI.ListBox()
    self.timerListBox:SetParent(self)
    self.timerListBox:SetBackColor(Turbine.UI.Color(5/255, 15/255, 38/255))
    --self.timerListBox:SetBackColor(Turbine.UI.Color(0.06, 0.06, 0.06))
    
    self.timerScrollBar = Turbine.UI.Lotro.ScrollBar()
    self.timerScrollBar:SetParent(self)
    self.timerScrollBar:SetBackColor(Turbine.UI.Color.Black)
    self.timerScrollBar:SetOrientation(Turbine.UI.Orientation.Vertical)

    self.timerListBox:SetVerticalScrollBar(self.timerScrollBar)

    self.baseData = self:GetItemOptions()

    self.addTimerButton.Click = function()
        local newTimer = self:GetItemOptions()

        table.insert(self.listboxItems, newTimer)

        local tableKey = 0
        for key, value in pairs(self.listboxItems) do
            if value == newTimer then
                tableKey = key
                break
            end
        end

        local timerListboxItem = CreateTimerItem(self.timerListBox:GetWidth(), newTimer, 
        function()
            for j = 1, self.timerListBox:GetItemCount() do
                self.timerListBox:GetItem(j).setSelected(self, false)
            end
            self.selectedItem = tableKey
            self:GenerateOptions()
        end, function(buttonItem)
            self.listboxItems[tableKey] = nil
            self.timerListBox:RemoveItem(buttonItem)
            self.styleControlChildNodes:Clear()
            self.timerButtons[tableKey] = nil
        end)

        self.timerButtons[tableKey] = timerListboxItem
        self.timerListBox:AddItem(timerListboxItem)

    end

    self.optionsContainer = Turbine.UI.TreeView()
    self.optionsContainer:SetParent(self)
    self.optionsContainer:SetBackColor(Turbine.UI.Color(5/255, 15/255, 38/255))
    --self.optionsContainer:SetBackColor(Turbine.UI.Color(0.125, 0.125, 0.125))
    self.optionsContainer:ExpandAll()

    self.optionsContainerScrollBar = Turbine.UI.Lotro.ScrollBar()
    self.optionsContainerScrollBar:SetParent(self)
    self.optionsContainerScrollBar:SetBackColor(Turbine.UI.Color.Black)
    self.optionsContainerScrollBar:SetOrientation(Turbine.UI.Orientation.Vertical)
    self.optionsContainer:SetVerticalScrollBar(self.optionsContainerScrollBar)

    
    self.nodes = self.optionsContainer:GetNodes()

    self.selectionGrid = PrimeUITools.PrimeUIOptions.OptionsHeader(self.optionsContainer:GetWidth(), 4)

    self.nodes:Add(self.selectionGrid)

    self.settingsTable = self:GetSettingsTable()

    self.timerTriggerOptions = _G.EventKeywordTriggerCategories or {} 

    self:CreateOptionTabs()


    self.styleControl = Turbine.UI.TreeNode()
    --self.styleControl:SetParent(self.optionsContainer)

    self.styleControl:SetBackColor(Turbine.UI.Color.Yellow)
    self.styleControl:SetExpanded(true)

    self.styleControlLabel = Turbine.UI.Label()
    self.styleControlLabel:SetParent(self.styleControl)
    self.styleControlLabel:SetBackColor(Turbine.UI.Color.Black)
    self.nodes:Add(self.styleControl)

    self.styleControlChildNodes = self.styleControl:GetChildNodes()

    self.triggerElements = {}  

    self.dataChangeFunction = function()
        if self.timerButtons[self.selectedItem] then
            self.timerButtons[self.selectedItem].textLabel:SetText(self.listboxItems[self.selectedItem]["Timer_Name"] or self.listboxItems[self.selectedItem]["Label_Name"] or self.listboxItems[self.selectedItem]["Counter_Name"])
            self.timerButtons[self.selectedItem].iconControl:SetBackground(tonumber(self.listboxItems[self.selectedItem]["Timer_Icon"]) or tonumber(self.listboxItems[self.selectedItem]["Label_Icon"]) or tonumber(self.listboxItems[self.selectedItem]["Counter_Icon"]))
        end
        func()
    end

    self.removalFunction = function(triggerBox, value)
        for k, v in pairs(self.listboxItems[self.selectedItem].Triggers) do
            if v == value then
                self.listboxItems[self.selectedItem].Triggers[k] = nil
            end
        end
        self.styleControlChildNodes:Remove(triggerBox)
        self.dataChangeFunction()
    end

    self:GenerateOptions()
    
    for key, value in pairs(self.listboxItems) do
        local timerListboxItem = CreateTimerItem(self.timerListBox:GetWidth(), value, function()
            for j = 1, self.timerListBox:GetItemCount() do
                self.timerListBox:GetItem(j):setSelected(false)
            end
            self.selectedItem = key
            self:GenerateOptions()
        end, function(buttonItem)
            self.listboxItems[key] = nil
            self.timerListBox:RemoveItem(buttonItem)
            self.styleControlChildNodes:Clear()
            self.timerButtons[key] = nil
        end)
        self.timerListBox:AddItem(timerListboxItem)
        self.timerButtons[key] = timerListboxItem
    end

    self.Format = function()
        self.label:SetSize(self:GetWidth(), 20)
        self.addTimerButton:SetSize(210, 20)
        self.addTimerButton:SetPosition(0, self.label:GetHeight())

        self.timerListBox:SetSize(200, self:GetHeight() - self.label:GetHeight() - self.addTimerButton:GetHeight())
        self.timerListBox:SetPosition(0, self.label:GetHeight() +  self.addTimerButton:GetHeight())

        for i = 1, self.timerListBox:GetItemCount() do
            if self.timerListBox:GetItem(i).Format then
                self.timerListBox:GetItem(i):Format(self.timerListBox:GetWidth()) 
            end
        end 

        self.timerScrollBar:SetSize(10, self.timerListBox:GetHeight())
        self.timerScrollBar:SetPosition(self.timerListBox:GetWidth(), self.timerListBox:GetTop())

        self.optionsContainer:SetSize(self:GetWidth() - self.addTimerButton:GetWidth() - 10, self:GetHeight() - self.label:GetHeight())
        self.optionsContainer:SetPosition(self.addTimerButton:GetWidth(), self.label:GetHeight())

        self.optionsContainerScrollBar:SetPosition(self.addTimerButton:GetWidth() + self.optionsContainer:GetWidth() , self.label:GetHeight())
        self.optionsContainerScrollBar:SetSize(10, self:GetHeight() - self.label:GetHeight())

        for i = 1, self.nodes:GetCount() do
            self.nodes:Get(i):SetWidth(self.optionsContainer:GetWidth())
            if self.nodes:Get(i).Format then
                self.nodes:Get(i):Format(self.optionsContainer:GetWidth())
            end
        end
        
        self.selectionGrid:Resize(self.optionsContainer:GetWidth())

        self.styleControl:SetSize(self.optionsContainer:GetWidth(), 0)
        self.styleControl:SetPosition(0, self.selectionGrid:GetHeight())

        self.styleControlLabel:SetSize(self.styleControlLabel:GetWidth(), self.styleControlLabel:GetHeight())

        for i = 1, self.styleControlChildNodes:GetCount() do
            self.styleControlChildNodes:Get(i):SetWidth(self.styleControl:GetWidth())
            if self.styleControlChildNodes:Get(i).Format then
                self.styleControlChildNodes:Get(i):Format()
            end
        end
    end

    if self.timerListBox:GetItemCount() > 0 then
        self.selectedItem = 1
        self.timerListBox:GetItem(1):MouseClick()
        self:GenerateOptions()
    end

    self:Format()
end

function SpecialPrimeUIOptions:GetSettingsTable()
    return {}
end

function SpecialPrimeUIOptions:GenerateOptions()
end

function SpecialPrimeUIOptions:GetItemOptions()
    return {}
end

function SpecialPrimeUIOptions:CreateOptionTabs()

    self.selectionGridButtonWidth = math.floor(self.optionsContainer:GetWidth())
    self.selectionGridButtonHeight = 30

    self.settingsTabSelected = "Triggers"

    local triggerItem = PrimeUITools.PrimeUIOptions.OptionsListBoxButton(self.selectionGridButtonWidth, self.selectionGridButtonHeight, "Triggers", function()
        self.settingsTabSelected = "Triggers"
        self:GenerateOptions()
    end)
    triggerItem:SetSelected(true)
    self.selectionGrid.selectedItem = triggerItem
    self.selectionGrid:AddItem(triggerItem)
end


TextBoxLabelCombo = class(Turbine.UI.Control)
function TextBoxLabelCombo:Constructor(width, text, textBoxText)
    Turbine.UI.Control.Constructor(self)
    self:SetSize(width, 24)
    self:SetMouseVisible(false)
    self:SetBackColor(Turbine.UI.Color.Black)

    self.innerBlock = Turbine.UI.Control()
    self.innerBlock:SetParent(self)
    self.innerBlock:SetSize(self:GetWidth() - 4, self:GetHeight() - 4)
    self.innerBlock:SetPosition(2, 2)

    self.label = Turbine.UI.Label()
    self.label:SetParent(self.innerBlock)
    self.label:SetSize(self.innerBlock:GetWidth() / 2, self.innerBlock:GetHeight())
    self.label:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleLeft)
    self.label:SetFont(Turbine.UI.Lotro.Font.TrajanProBold16)
    self.label:SetFontStyle(Turbine.UI.FontStyle.Outline)
    self.label:SetForeColor(Turbine.UI.Color.White)
    self.label:SetOutlineColor(Turbine.UI.Color.Black)
    self.label:SetText(text)
    self.label:SetMouseVisible(false)

    self.textBox = Turbine.UI.Lotro.TextBox()
    self.textBox:SetParent(self.innerBlock)
    self.textBox:SetPosition(self.label:GetWidth(), 0)
    self.textBox:SetSize(self.innerBlock:GetWidth() - self.label:GetWidth(), self.innerBlock:GetHeight())
    self.textBox:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleLeft)
    self.textBox:SetFont(Turbine.UI.Lotro.Font.TrajanProBold16)
    self.textBox:SetFontStyle(Turbine.UI.FontStyle.Outline)
    self.textBox:SetForeColor(Turbine.UI.Color.White)
    self.textBox:SetOutlineColor(Turbine.UI.Color.Black)
    self.textBox:SetText(textBoxText)
    self.textBox:SetMouseVisible(false)
end

function TextBoxLabelCombo:GetResult()
    return tostring(self.textBox:GetText())
end

CheckBox = class(Turbine.UI.Lotro.CheckBox)
function CheckBox:Constructor(text, startValue)
    Turbine.UI.Lotro.CheckBox.Constructor(self)

    self:SetSize(width, 20)
    self:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold18)
    self:SetFontStyle(Turbine.UI.FontStyle.Outline)
    self:SetOutlineColor(Turbine.UI.Color.Black)
    self:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleLeft)
    self:SetText(text)
    self:SetChecked(startValue)
    self:SetForeColor(startValue and Turbine.UI.Color(100/255, 255/255, 90/255) or Turbine.UI.Color(255/255, 150/255, 50/255))
    
    self.CheckedChanged = function()
        self.label:SetForeColor(self.label:IsChecked() and Turbine.UI.Color(100/255, 255/255, 90/255) or Turbine.UI.Color(255/255, 150/255, 50/255))
        self.CheckedChange()
    end

    self.CheckedChange = function()

    end
end

function CreateTimerItem(width, timerData, selectFunction, removeFunction)
    local control = Turbine.UI.Control()
    control:SetBackColor(Turbine.UI.Color.White)

    control.innerControl = Turbine.UI.Control()
    control.innerControl:SetParent(control)
    control.innerControl:SetBackColor(Turbine.UI.Color(0.125, 0.125, 0.125))
    control.innerControl:SetMouseVisible(false)

    control.iconControl = Turbine.UI.Control()
    control.iconControl:SetParent(control.innerControl)
    control.iconControl:SetSize(32, 32)
    control.iconControl:SetBackground(tonumber(timerData.Timer_Icon) or tonumber(timerData.Label_Icon) or tonumber(timerData.Counter_Icon))
    control.iconControl:SetBlendMode(Turbine.UI.BlendMode.AlphaBlend)

    control.textLabel = Turbine.UI.Label()
    control.textLabel:SetParent(control.innerControl)

    control.textLabel:SetTextAlignment(Turbine.UI.ContentAlignment.TopLeft)
    control.textLabel:SetFont(Turbine.UI.Lotro.Font.BookAntiqua18)
    control.textLabel:SetFontStyle(Turbine.UI.FontStyle.Outline)
    control.textLabel:SetForeColor(Turbine.UI.Color.White)
    control.textLabel:SetOutlineColor(Turbine.UI.Color.Black)
    control.textLabel:SetText(timerData.Timer_Name or timerData.Label_Name or timerData.Counter_Name)
    control.textLabel:SetMouseVisible(false)

    control.removeButton = UI.Button()
    control.removeButton:SetParent(control.innerControl)

    control.removeButton:SetFont(Turbine.UI.Lotro.Font.Verdana12)
    control.removeButton:SetText("Remove")
    control.removeButton:OverrideBackColour(Turbine.UI.Color(0.4, 0, 0))
    control.removeButton:OverrideHoverBackColour(Turbine.UI.Color(0.6, 0, 0))

    control.removeButton.Click = function()
        removeFunction(control)
    end

    control.selected = false

    control.MouseEnter = function()
        if control.selected then return end
        control.innerControl:SetBackColor(Turbine.UI.Color(0.06, 0.06, 0.06))
    end

    control.MouseLeave = function()
        if control.selected then return end
        control.innerControl:SetBackColor(Turbine.UI.Color(0.125, 0.125, 0.125))
    end


    control.setSelected = function(sender, value)
        control.selected = value

        if control.selected then
            control.innerControl:SetBackColor(Turbine.UI.Color.DarkSlateBlue)
        else
            control.innerControl:SetBackColor(Turbine.UI.Color(0.125, 0.125, 0.125))
        end
    end

    
    control.MouseClick = function()
        selectFunction()

        control:setSelected(true)
    end

    control.Format = function(sender, width)
        control:SetSize(width, 40)

        control.innerControl:SetSize(control:GetWidth() - 2, control:GetHeight() - 2)
        control.innerControl:SetPosition(1, 1)

        control.textLabel:SetPosition(32, 0)
        control.textLabel:SetSize(control.innerControl:GetWidth() - 32, control.innerControl:GetHeight())

        control.removeButton:SetSize(50, 15)
        control.removeButton:SetPosition(control.innerControl:GetWidth() - control.removeButton:GetWidth(), control:GetHeight() - control.removeButton:GetHeight())
    end

    control:Format(width)

    return control
end