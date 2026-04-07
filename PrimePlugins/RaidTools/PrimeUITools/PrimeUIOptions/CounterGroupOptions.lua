CounterGroupOptions = class(SpecialPrimeUIOptions)
function CounterGroupOptions:Constructor(width, data, triggerType, listboxItems, UIType, func, optionsPage, parentData)
    SpecialPrimeUIOptions.Constructor(self, width, data, triggerType, listboxItems, UIType, func, optionsPage, parentData)

    self.dataChangeFunction = function()
        if self.timerButtons[self.selectedItem] then
            self.timerButtons[self.selectedItem].textLabel:SetText(self.listboxItems[self.selectedItem]["Counter_Name"])
            self.timerButtons[self.selectedItem].iconControl:SetBackground(tonumber(self.listboxItems[self.selectedItem]["Counter_Icon"]))
        end
        func()
    end
end

function CounterGroupOptions:GetSettingsTable()
    return {
        ["Triggers"] = {},
        ["Overall Style"] = {
            ["Width"] = true,
            ["Height"] = true,
            ["Overall_Opacity"] = true,
            ["Background_Colour"] = true,
            ["Highlight_Size"] = true,
        },
        ["Message Style"] = {
            ["Font"] = true,
            ["Font_Colour"] = true,
            ["Font_Outline"] = true,
            ["Font_Outline_Colour"] = true,
            ["MutliLine"] = true,
            ["Text_Opacity"] = true,
            ["Text_Alignment"] = true,
        },
        ["Bar Style"] = {
            ["Bar_Colour"] = true,
            ["Bar_Background_Colour"] = true,
            ["Bar_Height_Percentage"] = true,
            ["Bar_Border_Size"] = true,
            ["Bar_Border_Colour"] = true,
            ["Timer_Left_To_Right"] = true,
        },
        ["Icon Style"] = {
            ["Icon"] = true,
            ["Icon_Opacity"] = true,
        },
        ["Count Style"] = {
            ["Show_Count"] = true,
            ["Count_Font"] = true,
            ["Count_Font_Colour"] = true,
            ["Count_Font_Outline"] = true,
            ["Count_Font_Outline_Colour"] = true,
            ["Count_Opacity"] = true,
            ["Count_Alignment"] = true,
        },
        ["Border Style"] = {
            ["Border_Size"] = true,
            ["Border_Colour"] = true,
            ["Border_Opacity"] = true,
        },
        ["Counter Info"] = {
            ["Counter_Name"] = true,
            ["Counter_Icon"] = true,
            ["Use_Counter_Style"] = true,
            ["Sort_Order_Override"] = true,
            ["Max_Counter_Instances"] = true,
            ["Apply_Max_Counter_Instances_To_Override"] = true,
            ["Start_Count"] = true,
            ["Start_Max_Count"] = true,
            ["Always_Visible"] = true,
            ["Counter_Event_Name"] = true,
            ["Start_Text"] = true,
            ["Start_Icon"] = true,
        },
    }
end

function CounterGroupOptions:CreateOptionTabs()

    self.selectionGridButtonWidth = math.floor(self.optionsContainer:GetWidth() / 4)
    self.selectionGridButtonHeight = 30

    self.settingsTabSelected = "Triggers"

    local triggerItem = PrimeUITools.PrimeUIOptions.OptionsListBoxButton(self.selectionGridButtonWidth, self.selectionGridButtonHeight, "Triggers", function()
        self.settingsTabSelected = "Triggers"
        self:GenerateOptions()
    end)
    triggerItem:SetSelected(true)
    self.selectionGrid.selectedItem = triggerItem
    self.selectionGrid:AddItem(triggerItem)

    self.selectionGrid:AddItem(PrimeUITools.PrimeUIOptions.OptionsListBoxButton(self.selectionGridButtonWidth, self.selectionGridButtonHeight, "Overall Style", function()
        self.settingsTabSelected = "Overall Style"
        self:GenerateOptions()
    end))

    self.selectionGrid:AddItem(PrimeUITools.PrimeUIOptions.OptionsListBoxButton(self.selectionGridButtonWidth, self.selectionGridButtonHeight, "Message Style", function()
        self.settingsTabSelected = "Message Style"
        self:GenerateOptions()
    end))

    self.selectionGrid:AddItem(PrimeUITools.PrimeUIOptions.OptionsListBoxButton(self.selectionGridButtonWidth, self.selectionGridButtonHeight, "Icon Style", function()
        self.settingsTabSelected = "Icon Style"
        self:GenerateOptions()
    end))

    self.selectionGrid:AddItem(PrimeUITools.PrimeUIOptions.OptionsListBoxButton(self.selectionGridButtonWidth, self.selectionGridButtonHeight, "Count Style", function()
        self.settingsTabSelected = "Count Style"
        self:GenerateOptions()
    end))

    self.selectionGrid:AddItem(PrimeUITools.PrimeUIOptions.OptionsListBoxButton(self.selectionGridButtonWidth, self.selectionGridButtonHeight, "Border Style", function()
        self.settingsTabSelected = "Border Style"
        self:GenerateOptions()
    end))

    self.selectionGrid:AddItem(PrimeUITools.PrimeUIOptions.OptionsListBoxButton(self.selectionGridButtonWidth, self.selectionGridButtonHeight, "Counter Info", function()
        self.settingsTabSelected = "Counter Info"
        self:GenerateOptions()
    end))
end

function CounterGroupOptions:GenerateOptions()
    if not self.selectedItem or not self.listboxItems or not self.listboxItems[self.selectedItem] then return end
    self.styleControlChildNodes:Clear()

    for key, value in pairs(self.baseData) do
        if self.listboxItems[self.selectedItem][key] == nil then
            self.listboxItems[self.selectedItem][key] = value
        end
    end

    if self.settingsTabSelected == "Triggers" then
        PrimeUIElementOptions.HandleListBoxCreation("CounterGroup", self.styleControlChildNodes, self.styleControl:GetWidth(), self.dataChangeFunction, self.timerTriggerOptions, self.listboxItems[self.selectedItem].Triggers)
    else
        for key, value in pairs(self.listboxItems[self.selectedItem]) do
            if self.settingsTable[self.settingsTabSelected][key] then
                if key == "Counter_Icon" or key == "Start_Icon"  then --clear
                    local element = PrimeUITools.PrimeUIOptions.InputOptions.IconInput(self.styleControl:GetWidth(), key, value, self.optionsPage, (function(newIcon)
                        self.listboxItems[self.selectedItem][key] = newIcon
                        self.dataChangeFunction()
                        --PrimeUIHandlerObject:Refresh(PrimeUIData["Name"], PrimeUIData["PrimeUI"])
                    end))
                    --self.styleControlChildNodes:Add(element)
                    --self:InfoButton(element, width, self.optionInfoText[key])
                    self.styleControlChildNodes:Add(element)
                    skip = true
                elseif string.find(key, "Colour") and type(value) == "table" then
                    local element = ColourInputOptions(self.styleControl:GetWidth(), key, value, (function(newColour, index)
                        --  [[
                        if index then
                            self.listboxItems[self.selectedItem][key][index] = newColour
                        else
                            self.listboxItems[self.selectedItem][key] = newColour
                        end
                        --self.listboxItems
                        --]]
                        self.dataChangeFunction()
                    end))
                    --self:InfoButton(element, self.optionsContainer:GetWidth(), self.optionInfoText["Colour"])
                    self.styleControlChildNodes:Add(element)
                elseif string.find(key, "Outline")  then
                    local element = PrimeUITools.PrimeUIOptions.InputOptions.FontOutlineInput(self.styleControl:GetWidth(), key, value, nil, (function(newFont)
                        self.listboxItems[self.selectedItem][key] = newFont
                        self.dataChangeFunction()
                    end))
                    --self.styleControlChildNodes:Add(element)
                    --self:InfoButton(element, width, self.optionInfoText["Font"])
                    self.styleControlChildNodes:Add(element)
                elseif string.find(key, "Font")  then
                        local element = PrimeUITools.PrimeUIOptions.InputOptions.FontInput(self.styleControl:GetWidth(), key, value, nil, (function(newFont)
                            self.listboxItems[self.selectedItem][key] = newFont
                            self.dataChangeFunction()
                        end))
                        --self.styleControlChildNodes:Add(element)
                        --self:InfoButton(element, width, self.optionInfoText["Font"])
                        self.styleControlChildNodes:Add(element)
                elseif string.find(key, "Alignment")  then
                    local element = PrimeUITools.PrimeUIOptions.InputOptions.AlignmentInput(self.styleControl:GetWidth(), key, value, self.optionsPage.textAlignments, (function(alignment)
                        self.listboxItems[self.selectedItem][key] = alignment
                    end))
                    --self.styleControlChildNodes:Add(element)
                    --self:InfoButton(element, width, self.optionInfoText["TextAlignment"])
                    self.styleControlChildNodes:Add(element)
                elseif IsNumber(value)  then
                    local element = PrimeUITools.PrimeUIOptions.InputOptions.NumericalInput(self.styleControl:GetWidth(), key, value, (function(text) 
                        local number = tonumber(text)
                        if number then
                            self.listboxItems[self.selectedItem][key] = number
                            self.dataChangeFunction()
                        end
                    end))
                    --self.styleControlChildNodes:Add(element)
                    --self:InfoButton(element, width, self.optionInfoText[key])
                    self.styleControlChildNodes:Add(element)
                elseif (value == true or value == false)   then
                    local element = PrimeUITools.PrimeUIOptions.InputOptions.BoolInput(self.styleControl:GetWidth(), key, value, (function(bool) 
                        self.listboxItems[self.selectedItem][key] = bool
                        self.dataChangeFunction()
                    end))
                    --self.styleControlChildNodes:Add(element)
                    --self:InfoButton(element, width, self.optionInfoText[key])
                    self.styleControlChildNodes:Add(element)
                elseif type(value) == "string"   then
                    local element = PrimeUITools.PrimeUIOptions.InputOptions.StringInput(self.styleControl:GetWidth(), key, value, key == "Text", (function(text) 
                        if text then
                            self.listboxItems[self.selectedItem][key] = text
                            self.dataChangeFunction()
                        end
                    end))
                    --self.styleControlChildNodes:Add(element)
                    self.styleControlChildNodes:Add(element)
                else
                    --ChatOutput("Skipped")
                    --ChatOutput(key)
                end
            end
        end
    end
    self.styleControl:Expand()
    
end

function CounterGroupOptions:GetItemOptions()
    return {
        Width = self.parentData.Timer_Width or 200,
        Height = self.parentData.Timer_Height or 20,
        Overall_Opacity = self.parentData.Overall_Opacity or 1,
        Override_Opacity = self.parentData.Override_Opacity,
        Increasing = self.parentData.Increasing,
        Background_Colour = self.parentData.Background_Colour,
        Opacity = self.parentData.Opacity or 1,
    
        -- message settings
        Font = self.parentData.Font or Turbine.UI.Lotro.Font.FixedSys15,
        Font_Colour = self.parentData.Font_Colour or Turbine.UI.Color.White,
        Font_Outline = self.parentData.Font_Outline or Turbine.UI.FontStyle.Outline,
        Font_Outline_Colour = self.parentData.Font_Outline_Colour or Turbine.UI.Color.Black,
        MutliLine = self.parentData.MutliLine or false,
        Text_Opacity = self.parentData.Text_Opacity or 1,
        Text_Alignment = self.parentData.Text_Alignment or Turbine.UI.ContentAlignment.MiddleLeft,
    
        -- duration settings
        Show_Count = self.parentData.Show_Count,
        Count_Font = self.parentData.Count_Font or Turbine.UI.Lotro.Font.FixedSys15,
        Count_Font_Colour = self.parentData.Count_Font_Colour or Turbine.UI.Color.White,
        Count_Font_Outline = self.parentData.Count_Font_Outline or Turbine.UI.FontStyle.Outline,
        Count_Font_Outline_Colour = self.parentData.Count_Font_Outline_Colour or Turbine.UI.Color.Black,
        Count_Opacity = self.parentData.Count_Opacity,
        Count_Alignment = self.parentData.Count_Alignment,
    
        -- icon settings
        Icon_Opacity = self.parentData.Icon_Opacity,
    
        -- border settings
        Border_Size = self.parentData.Border_Size or 0,
        Border_Colour = self.parentData.Border_Colour or Turbine.UI.Color.Black,
        Border_Opacity = self.parentData.Border_Opacity or 1,

        -- Timer meta data
        ["Counter_Name"] = "Counter Name",
        ["Counter_Icon"] = 1091752940,
        ["Use_Counter_Style"] = false,
        ["Always_Visible"] = false,
        ["Base_Text"] = "",
        ["Sort_Order_Override"] = 0,

        ["Triggers"] = {},

        ["Apply_Max_Counter_Instances_To_Override"] = false,

        ["Highlight_Size"] = 2,
        ["Max_Counter_Instances"] = 99999,

        ["Start_Count"] = 0,
        ["Start_Max_Count"] = 0,
        ["Start_Text"] = "",
        ["Start_Icon"] = 1091752940,

        ["Counter_Event_Name"] = "",
    }
end