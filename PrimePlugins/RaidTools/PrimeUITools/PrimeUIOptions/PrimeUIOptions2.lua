function CreateTriggerListBoxOptions(width, triggerType, listboxItems, UIType, func, optionPage)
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

   local optionsHeight = 10
   local listboxHeight = 700

    valuebar.optionsControl = Turbine.UI.Control()
	valuebar.optionsControl:SetParent(valuebar)
    valuebar.optionsControl:SetPosition(0, 0)
    valuebar.optionsControl:SetBackColor(Turbine.UI.Color.DarkSlateGray)

    valuebar.options = {}

    if UIType == "TimerIcon2" then
        optionsHeight = PrimeUIElementOptions.GenerateTimerIcon2Options(valuebar, optionsHeight, width)
    elseif UIType == "ValueBar2" then
        optionsHeight = PrimeUIElementOptions.GenerateValuebar2Options(valuebar, optionsHeight, width)
    elseif UIType == "ResourceBar2" then
        optionsHeight = PrimeUIElementOptions.GenerateResourebarOptions(valuebar, optionsHeight, width)
    end
    

    valuebar.addTriggerEntryButton = Turbine.UI.Lotro.Button()
    valuebar.addTriggerEntryButton:SetParent(valuebar)
    valuebar.addTriggerEntryButton:SetSize(100, 20)
    valuebar.addTriggerEntryButton:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
    valuebar.addTriggerEntryButton:SetPosition(width - 120, optionsHeight)
    valuebar.addTriggerEntryButton:SetText("Add")

    optionsHeight = optionsHeight + 20

    valuebar.Format = function(sender, optionComponentHeight)
        valuebar.addTriggerEntryButton:SetPosition(width - 120, optionComponentHeight)
        optionComponentHeight = optionComponentHeight + 20
        valuebar.optionsControl:SetSize(width, optionComponentHeight)
        valuebar.listbox:SetPosition(0, valuebar.optionsControl:GetHeight())
    end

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
        if UIType == "TimerIcon2" then
            valuebar.listbox:AddItem(PrimeUIElementOptions.CreateTriggerListBoxOptionsListboxItemTimerIcon2(key, value, width - 10, triggerType, UIType, func, valuebar.listbox))
        elseif UIType == "ValueBar2" then
            valuebar.listbox:AddItem(PrimeUIElementOptions.CreateTriggerListBoxOptionsListboxItemValuebar2(key, value, width - 10, triggerType, UIType, func, valuebar.listbox))
        elseif UIType == "ResourceBar2" then
            valuebar.listbox:AddItem(PrimeUIElementOptions.CreateTriggerListBoxOptionsListboxItemResourcebar(key, value, width - 10, triggerType, UIType, func, valuebar.listbox))
        end
    end

    valuebar:SetSize(width, valuebar.listbox:GetHeight() + valuebar.optionsControl:GetHeight())

    valuebar.addTriggerEntryButton.Click = function()
        if UIType == "TimerIcon2" then
            PrimeUIElementOptions.AddButtonFunctionTimerIcon2(valuebar, width, triggerType, UIType, func)
        elseif UIType == "ValueBar2" then
            PrimeUIElementOptions.AddButtonFunctionValuebar2(valuebar, width, triggerType, UIType, func)
        elseif UIType == "ResourceBar2" then
            PrimeUIElementOptions.AddButtonFunctionResourcebar(valuebar, width, triggerType, UIType, func)
        end
    end

    optionsTreeNode:Add(valuebar)



    return headerNode
end

OptionsControl = class(Turbine.UI.Control)
function OptionsControl:Constructor(parent, width, y, args, title, titleStartState)
    Turbine.UI.Control.Constructor(self)

    self.width = width
    self.height = 0
    self.borderSize = 2

    self.backupHeight = 0

    self.showing = true

    self:SetParent(parent)
    self:SetMouseVisible(false)
    self:SetPosition(10, y)
    self:SetSize(self.width, self.height)
    self:SetBackColorBlendMode(Turbine.UI.BlendMode.Overlay)
    self:SetBackColor(Turbine.UI.Color.Black)

    self.currentBackground = Turbine.UI.Control()
    self.currentBackground:SetParent(self)
    self.currentBackground:SetMouseVisible(false)

    self.currentBackground:SetBackColorBlendMode(Turbine.UI.BlendMode.Overlay)
    self.currentBackground:SetBackColor( Turbine.UI.Color(0.01,0.31,0.31))

    self.UI = {}

    local optionsHeight = 5

    if title ~= nil and title ~= "" then
        self.labelWindow = Turbine.UI.Window()
        self.labelWindow:SetParent(self)
        self.labelWindow:SetPosition(5, -7)
        self.labelWindow:SetSize(width, 20)
        self.labelWindow:SetVisible(true)
        self.labelWindow:SetMouseVisible(false)

        self.label = Turbine.UI.Label()
        self.label:SetParent(self)
        self.label:SetPosition(0, 0)
        self.label:SetPosition(5, 0)
        self.label:SetSize(width, 20)
        self.label:SetFont(Turbine.UI.Lotro.Font.TrajanProBold16)
        self.label:SetOutlineColor(Turbine.UI.Color.Black)
        self.label:SetFontStyle(Turbine.UI.FontStyle.Outline)
        self.label:SetForeColor(Turbine.UI.Color.White)
        self.label:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleLeft)
        self.label:SetText(string.format("< %s", tostring(title)))
        self.label:SetMouseVisible(true)

        self.showing = false

        self.label.MouseClick = function()
            if self.showing then
                self.height = 12
                self.showing = false
                self.label:SetText(string.format("< %s", tostring(title)))
            else
                self.height = self.backupHeight or 0
                self.showing = true
                self.label:SetText(title)
                self.label:SetText(string.format("> %s", tostring(title)))
            end
            self:Format()
            if parent.Format then
                parent:Format()
            end
        end
        self.label.MouseEnter = function()
            self.label:SetForeColor(Turbine.UI.Color(219/255, 169/255, 6/255))
            --self.label:SetForeColor(Turbine.UI.Color.Crimson)
        end

        self.label.MouseLeave = function()
            self.label:SetForeColor(Turbine.UI.Color.White)
        end

        optionsHeight = optionsHeight + 9
    end

    for key, value in ipairs(args) do
        if value.Type == "Enable Checkbox" then
            self.UI[value.Variable] = Turbine.UI.Lotro.CheckBox()
            self.UI[value.Variable]:SetParent(self.currentBackground)
            self.UI[value.Variable]:SetSize(width - 5, 20)
            self.UI[value.Variable]:SetPosition(5, optionsHeight)
            self.UI[value.Variable]:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold18)
            self.UI[value.Variable]:SetFontStyle(Turbine.UI.FontStyle.Outline)
            self.UI[value.Variable]:SetOutlineColor(Turbine.UI.Color.Black)
            self.UI[value.Variable]:SetForeColor(value.Value and Turbine.UI.Color(100/255, 255/255, 90/255) or Turbine.UI.Color(255/255, 150/255, 50/255))
            self.UI[value.Variable]:SetText(value.Text)
            self.UI[value.Variable]:SetChecked(value.Value)
            self.UI[value.Variable].CheckedChanged = function()

                self.UI[value.Variable]:SetForeColor(self.UI[value.Variable]:IsChecked() and Turbine.UI.Color(100/255, 255/255, 90/255) or Turbine.UI.Color(255/255, 150/255, 50/255))
                self:ValueChanged()
            end
            self.UI[value.Variable].GetValue = function()
                return self.UI[value.Variable]:IsChecked()
            end

            optionsHeight = optionsHeight + 25
        elseif value.Type == "Effect Label String Textbox" then
            self.UI[value.Variable] = OptionsElements.EffectLabelTextboxControl(self.currentBackground, width - 20, optionsHeight, value, value.Type == "Label Number Textbox")
            self.UI[value.Variable].ValueChanged = function()
                self:ValueChanged()
            end
            optionsHeight = optionsHeight + 55
        elseif value.Type == "Skill Label String Textbox" then
            self.UI[value.Variable] = OptionsElements.SkillLabelTextboxControl(self.currentBackground, width - 20, optionsHeight, value, value.Type == "Label Number Textbox")
            self.UI[value.Variable].ValueChanged = function()
                self:ValueChanged()
            end
            optionsHeight = optionsHeight + 55
        elseif value.Type == "Label Number Textbox" or value.Type == "Label String Textbox" then
            self.UI[value.Variable] = OptionsElements.LabelTextboxControl(self.currentBackground, width - 20, optionsHeight, value, value.Type == "Label Number Textbox")
            self.UI[value.Variable].ValueChanged = function()
                self:ValueChanged()
            end
            optionsHeight = optionsHeight + 35
        elseif value.Type == "Dropdown" then
            self.UI[value.Variable] = DropdownControl(self.currentBackground, width - 20, optionsHeight, value)
            self.UI[value.Variable].ValueChanged = function()
                self:ValueChanged()
            end
            optionsHeight = optionsHeight + 25
        elseif value.Type == "Checked Dropdown" then
            self.UI[value.Variable] = CheckedDropdownControl(self.currentBackground, width - 20, optionsHeight, value)
            self.UI[value.Variable].ValueChanged = function()
                self:ValueChanged()
            end
            optionsHeight = optionsHeight + 25
        elseif value.Type == "Icon Input" then
            self.UI[value.Variable] = OptionsElements.IconInputControl(self.currentBackground, width - 20, optionsHeight, value)
            self.UI[value.Variable].ValueChanged = function()
                self:ValueChanged()
            end
            optionsHeight = optionsHeight + 52
        elseif value.Type == "Label" then
            self.UI[value.Variable] = OptionsElements.LabelControl(self.currentBackground, width - 20, optionsHeight, value)
            optionsHeight = optionsHeight + 25
        end
    end

    self.height = optionsHeight
    self.backupHeight = optionsHeight

    if title ~= nil and title ~= "" and not titleStartState then
        self.height = 12
        self.showing = false
        self.label:SetText(string.format("< %s", tostring(title)))
    else
        self.showing = true
    end
    self:Format()
end

function OptionsControl:Format()
    self:SetHeight(self.height + 2 * self.borderSize)
    self.currentBackground:SetPosition(self.borderSize, self.borderSize)
    self.currentBackground:SetSize(self:GetWidth() - 2 * self.borderSize, self.height)

    if self.labelWindow then self.labelWindow:SetSize(self:GetWidth(), 20) end
    if self.label then self.label:SetSize(self:GetWidth(), 20) end

    for key, value in pairs(self.UI) do
        value:SetWidth(self:GetWidth())
        if value.Format then 
            value:Format() 
        end
    end
end

function OptionsControl:ValueChanged()

end

function OptionsControl:GetValues()
    local valueTable = {}
    for key, value in pairs(self.UI) do
        valueTable[key] = value:GetValue()
    end
    return valueTable
end

