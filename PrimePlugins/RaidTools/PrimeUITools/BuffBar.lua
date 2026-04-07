BuffBar = class(GroupUI)
function BuffBar:Constructor(parent, data)
    GroupUI.Constructor(self, parent, data)

    self.data = data

    self.orientation = data.Orientation

    self.layoutTable.Scale = data.Scale or 1
    self.layoutTable.Opacity = data.Opacity
    self.layoutTable.Always_Visible = data.Always_Visible
    self.layoutTable.Icon = data.Icon or 1090522263
    self.layoutTable.Width = data.Width or 32
    self.layoutTable.Height = data.Height or 32
    self.layoutTable.Label_Width = data.Label_Width or 32
    self.layoutTable.Label_Height = data.Label_Height or 32
    self.layoutTable.Opacity = data.Opacity or 1
    
    self.layoutTable.Timer_Font = data.Duration_Font
    self.layoutTable.Text_Font = data.Font
    self.layoutTable.Timer_Font_Colour = data.Duration_Font_Colour
    self.layoutTable.Text_Font_Colour = data.Font_Colour
    
    self.layoutTable.BorderColour = data.Border_Colour or data.BorderColour
    self.layoutTable.Shadow_timer = data.Shadow_timer
    self.layoutTable.Increasing_Shadow = data.Increasing_Shadow
    
    self.layoutTable.Alignment = data.Alignment
    self.layoutTable.UIWidth = data.Width or 32
    self.layoutTable.X = 0
    self.layoutTable.Y = 0
    self.layoutTable.Advanced = false
    
    self.layoutTable.Skip_Handle_Positioning = false
    
    self.layoutTable.Invisible_While_Timer_Active = false
    self.layoutTable.Invisible_While_Timer_Inactive = false
    
    self.layoutTable.Timer_Alignment = data.Duration_Alignment
    self.layoutTable.Text_Alignment = data.Text_Alignment
    
    self.layoutTable.Text = ""
    
    self.layoutTable.Show_Duration = data.Show_Duration

    self.labelOffset = data.Label_Offset or 3

    self.labelAlignment = data.Label_Alignment or "Middle"

    self.layoutTable.Text_Offset_X = data.Text_Offset_X or 0
    self.layoutTable.Text_Offset_Y = data.Text_Offset_Y or 0
end

function BuffBar:CreateLayoutTable(timerData, layoutTable)
    layoutTable.Scale = timerData.Scale or 1
    layoutTable.BorderSize = timerData.BorderSize or 0
    layoutTable.Opacity = timerData.Opacity
    layoutTable.Always_Visible = timerData.Always_Visible
    layoutTable.Icon = timerData.Icon or 1090522263
    layoutTable.Width = timerData.Width or 32
    layoutTable.Height = timerData.Height or 32
    layoutTable.Opacity = timerData.Opacity or 1

    layoutTable.Timer_Font = timerData.Duration_Font
    layoutTable.Text_Font = timerData.Text_Font
    layoutTable.Timer_Font_Colour = timerData.Duration_Font_Colour
    layoutTable.Text_Font_Colour = timerData.Text_Font_Colour
    
    layoutTable.BorderColour = timerData.BorderColour
    layoutTable.Shadow_timer = timerData.Shadow_timer
    layoutTable.Increasing_Shadow = timerData.Increasing_Shadow
    
    layoutTable.Alignment = timerData.Alignment
    layoutTable.UIWidth = timerData.Width
    layoutTable.X = 0
    layoutTable.Y = 0
    layoutTable.Advanced = false
    
    layoutTable.Skip_Handle_Positioning = false
    
    layoutTable.Invisible_While_Timer_Active = false
    layoutTable.Invisible_While_Timer_Inactive = false
    
    layoutTable.Timer_Alignment = timerData.Duration_Alignment
    layoutTable.Text_Alignment = timerData.Text_Alignment
    
    layoutTable.Text = "Test"
    
    layoutTable.Show_Duration = timerData.Show_Duration

    
    layoutTable.Text_Offset_X = timerData.Text_Offset_X or 0
    layoutTable.Text_Offset_Y = timerData.Text_Offset_Y or 0
    
end

function BuffBar:CreateTimerObject(timerData, layoutTable)
    -- hack in the label offset
    self.layoutTable.Text_Offset_X = timerData.Text_Offset_X or 0
    self.layoutTable.Text_Offset_Y = timerData.Text_Offset_Y or 0
    local timerIcon = TimerIcon2(nil, 0, 0, timerData.Use_Label_Style and layoutTable or self.layoutTable, function() end)
    timerIcon:Initialise()
	return timerIcon
end

function BuffBar:Initialise()
end

function BuffBar:AddObjectToUI(object)
    object:SetParent(self)
end

function BuffBar:RemoveObjectFromUI(object)
	object:SetParent(nil)
end

function BuffBar:HandleSort()
    local labels = {}
    for _, v in pairs(self.timers) do
        for _, label in pairs(v) do
            table.insert(labels, label)
        end
    end

    if self.orientation == "Horizontal" then
        local labelWidth = 0
        local height = 0
        for _, v in pairs(labels) do
            labelWidth = labelWidth + v.Timer:GetWidth()
            height = math.max(height, v.Timer:GetHeight())
        end
        local itemCount = tablelength(labels)
        local offsetWidth = self.labelOffset * (itemCount - 1)
        local halfWidth = 0
    
        if self.labelAlignment == "Middle" then
            halfWidth = self:GetWidth() / 2 - labelWidth / 2 - offsetWidth / 2
        elseif self.labelAlignment == "Right" then
            halfWidth = self:GetWidth() - labelWidth - offsetWidth
        end
        
        local currentLabelWidth = 0
        local halfHeight = self:GetHeight() / 2 - height / 2
    
        for _, label in spairs(labels, function(t, a, b) return self.sortMethod(t[a].Timer, t[b].Timer) end) do
            label.Timer:SetPosition(halfWidth + currentLabelWidth, halfHeight)
            currentLabelWidth = currentLabelWidth + label.Timer:GetWidth() + self.labelOffset
        end
    else
        local labelHeight = 0
        local width = 0
        for _, v in pairs(labels) do
            labelHeight = labelHeight + v.Timer:GetHeight()
            width = math.max(width, v.Timer:GetWidth())
        end
        local itemCount = tablelength(labels)
        local offsetWidth = self.labelOffset * (itemCount - 1)
        local halfHeight = 0
    
        if self.labelAlignment == "Middle" then
            halfHeight = self:GetHeight() / 2 - labelHeight / 2 - offsetWidth / 2
        elseif self.labelAlignment == "Right" then
            halfHeight = self:GetHeight() - labelHeight - offsetWidth
        end
        
        local currentLabelHeight = 0
        local halfWidth = self:GetWidth() / 2 - width / 2
    
        for _, label in spairs(labels, function(t, a, b) return self.sortMethod(t[a].Timer, t[b].Timer) end) do
            label.Timer:SetPosition(halfWidth, halfHeight + currentLabelHeight)
            currentLabelHeight = currentLabelHeight + label.Timer:GetHeight() + self.labelOffset
        end
    end

end

function BuffBar:Unload()
	GroupUI.Unload(self)
end