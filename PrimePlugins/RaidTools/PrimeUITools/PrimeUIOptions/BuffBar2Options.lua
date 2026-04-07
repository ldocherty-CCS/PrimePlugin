BuffBar2Options = class(SpecialPrimeUIOptions)
function BuffBar2Options:Constructor(width, data, triggerType, listboxItems, UIType, func, optionsPage, parentData)
    SpecialPrimeUIOptions.Constructor(self, width, data, triggerType, listboxItems, UIType, func, optionsPage, parentData)

    self.dataChangeFunction = function()
        if self.timerButtons[self.selectedItem] then
            self.timerButtons[self.selectedItem].textLabel:SetText(self.listboxItems[self.selectedItem]["Label_Name"])
            self.timerButtons[self.selectedItem].iconControl:SetBackground(tonumber(self.listboxItems[self.selectedItem]["Label_Icon"]))
        end
        func()
    end
end

function BuffBar2Options:GetSettingsTable()
    return {
        ["Triggers"] = {},
        ["Overall Style"] = {
            ["Width"] = true,
            ["Height"] = true,
            ["Override_Opacity"] = true,
            ["Increasing"] = true,
            ["Background_Colour"] = true,
            ["Highlight_Size"] = true,
            ["Background_Colour"] = true,
            ["Opacity"] = true,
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
        ["Icon Style"] = {
            ["Icon"] = true,
            ["Icon_Opacity"] = true,
        },
        ["Duration Style"] = {
            ["Show_Duration"] = true,
            ["Duration_Font"] = true,
            ["Duration_Font_Colour"] = true,
            ["Duration_Font_Outline"] = true,
            ["Duration_Font_Outline_Colour"] = true,
            ["Duration_Opacity"] = true,
            ["Duration_Alignment"] = true,
        },
        ["Border Style"] = {
            ["Border_Size"] = true,
            ["Border_Colour"] = true,
        },
        ["Label Info"] = {
            ["Label_Name"] = true,
            ["Label_Icon"] = true,
            ["Use_Label_Style"] = true,
            ["Sort_Order_Override"] = true,
            ["Max_Label_Instances"] = true,
            ["Apply_Max_Label_Instances_To_Override"] = true,
            ["Text_Offset_X"] = true,
            ["Text_Offset_Y"] = true,
        },
    }
end

function BuffBar2Options:CreateOptionTabs()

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

    self.selectionGrid:AddItem(PrimeUITools.PrimeUIOptions.OptionsListBoxButton(self.selectionGridButtonWidth, self.selectionGridButtonHeight, "Duration Style", function()
        self.settingsTabSelected = "Duration Style"
        self:GenerateOptions()
    end))

    self.selectionGrid:AddItem(PrimeUITools.PrimeUIOptions.OptionsListBoxButton(self.selectionGridButtonWidth, self.selectionGridButtonHeight, "Border Style", function()
        self.settingsTabSelected = "Border Style"
        self:GenerateOptions()
    end))

    self.selectionGrid:AddItem(PrimeUITools.PrimeUIOptions.OptionsListBoxButton(self.selectionGridButtonWidth, self.selectionGridButtonHeight, "Label Info", function()
        self.settingsTabSelected = "Label Info"
        self:GenerateOptions()
    end))
end

function BuffBar2Options:GenerateOptions()
    if not self.selectedItem or not self.listboxItems or not self.listboxItems[self.selectedItem] then return end
    self.styleControlChildNodes:Clear()

    for key, value in pairs(self.baseData) do
        if self.listboxItems[self.selectedItem][key] == nil then
            self.listboxItems[self.selectedItem][key] = value
        end
    end

    if self.settingsTabSelected == "Triggers" then
        PrimeUIElementOptions.HandleListBoxCreation("BuffBar2", self.styleControlChildNodes, self.styleControl:GetWidth(), self.dataChangeFunction, self.timerTriggerOptions, self.listboxItems[self.selectedItem].Triggers)
    else
        for key, value in pairs(self.listboxItems[self.selectedItem]) do
            if self.settingsTable[self.settingsTabSelected][key] then
                if key == "Label_Icon"  then --clear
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

function BuffBar2Options:GetItemOptions()
    return {
        Width = self.parentData.Timer_Width or 200,
        Height = self.parentData.Timer_Height or 20,
        Background_Colour = self.parentData.Background_Colour,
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
        Show_Duration = self.parentData.Show_Duration,
        Duration_Font = self.parentData.Duration_Font or Turbine.UI.Lotro.Font.FixedSys15,
        Duration_Font_Colour = self.parentData.Duration_Font_Colour or Turbine.UI.Color.White,
        Duration_Font_Outline = self.parentData.Duration_Font_Outline or Turbine.UI.FontStyle.Outline,
        Duration_Font_Outline_Colour = self.parentData.Duration_Font_Outline_Colour or Turbine.UI.Color.Black,
        Duration_Opacity = self.parentData.Duration_Opacity,
        Duration_Alignment = self.parentData.Duration_Alignment,
    
        -- icon settings
        Icon_Opacity = self.parentData.Icon_Opacity,
    
        -- border settings
        Border_Size = self.parentData.Border_Size or 0,
        Border_Colour = self.parentData.Border_Colour or Turbine.UI.Color.Black,

        -- Timer meta data
        ["Label_Name"] = "Label Name",
        ["Label_Icon"] = 1091752940,
        ["Use_Label_Style"] = false,
        ["Always_Visible"] = false,
        ["Base_Text"] = "",
        ["Sort_Order_Override"] = 0,

        ["Triggers"] = {},

        ["Apply_Max_Label_Instances_To_Override"] = false,

        ["Highlight_Size"] = 2,
        ["Max_Label_Instances"] = 99999,

        ["Text_Offset_X"] = 0,
        ["Text_Offset_Y"] = 0,
    }
end