TimerGroupWindow2 = class(GroupUI)
function TimerGroupWindow2:Constructor(objectParent, uiData)
	GroupUI.Constructor(self, objectParent, uiData)
    group_data = {}

    for key, value in pairs(uiData) do
        group_data[key] = value
    end

	self.layoutTable.Spark = uiData.Spark
	self.ElementName = "TimerGroup2"
	-- bar settings
	self.layoutTable.Bar_Colour = uiData.Bar_Colour
	self.layoutTable.Bar_Background_Colour = uiData.Bar_Background_Colour
	self.layoutTable.Bar_Height_Percentage = uiData.Bar_Height_Percentage or 100
	self.layoutTable.Bar_Border_Size = uiData.Bar_Border_Size
	self.layoutTable.Bar_Border_Colour = uiData.Bar_Border_Colour
	self.layoutTable.Timer_Left_To_Right = uiData.Timer_Left_To_Right

	-- Icon	
	self.layoutTable.Show_Icon_Left = uiData.Show_Icon_Left
	self.layoutTable.Show_Icon_Right = uiData.Show_Icon_Right

    self.staticMode = group_data.Static

	self.TimerListBox = Turbine.UI.ListBox()
    self.TimerListBox:SetParent(self)
    self.TimerListBox:SetSize(self.width, self.height)
    self.TimerListBox:SetMouseVisible(false)
    self.TimerListBox:SetVisible(true)
    self.TimerListBox:SetOrientation(Turbine.UI.Orientation[uiData.Orientation])
    self.TimerListBox:SetFlippedLayout(uiData.Flipped_Layout)
    self.TimerListBox:SetReverseFill(uiData.Reverse_Fill)
    self.TimerListBox:SetMaxColumns(uiData.Max_Columns or 99)
    self.TimerListBox:SetMaxRows(uiData.Max_Rows or 99)
end

function TimerGroupWindow2:AddObjectToUI(object)
    self.TimerListBox:AddItem(object)
end

function TimerGroupWindow2:CreateLayoutTable(timerData, layoutTable)
	-- overall settings
	layoutTable.Width = timerData.Width or 200
	layoutTable.Height = timerData.Height or 20
	layoutTable.Overall_Opacity = timerData.Overall_Opacity or 1
	layoutTable.Override_Opacity = timerData.Override_Opacity
	layoutTable.Increasing = timerData.Increasing
	layoutTable.Use_Warning = timerData.Use_Warning
	layoutTable.Warning_Colour = timerData.Warning_Colour or Turbine.UI.Color.Crimson
	layoutTable.Warning_Threshold = timerData.Warning_Threshold
	layoutTable.Background_Colour = timerData.Background_Colour
	layoutTable.Always_Visible = timerData.Always_Visible
	layoutTable.Inactive_Opacity = timerData.Inactive_Opacity
	layoutTable.Spark = timerData.Spark

	-- bar settings
	layoutTable.Bar_Colour = timerData.Bar_Colour
	layoutTable.Bar_Background_Colour = timerData.Bar_Background_Colour
	layoutTable.Bar_Height_Percentage = timerData.Bar_Height_Percentage or 100
	layoutTable.Bar_Border_Size = timerData.Bar_Border_Size
	layoutTable.Bar_Border_Colour = timerData.Bar_Border_Colour
	layoutTable.Timer_Left_To_Right = timerData.Timer_Left_To_Right

	-- message settings
	layoutTable.Text = timerData.Text
	layoutTable.Original_Text = timerData.Original_Text
	layoutTable.Font = timerData.Font or Turbine.UI.Lotro.Font.FixedSys15
	layoutTable.Font_Colour = timerData.Font_Colour or Turbine.UI.Color.White
	layoutTable.Font_Outline = timerData.Font_Outline or Turbine.UI.FontStyle.Outline
	layoutTable.Font_Outline_Colour = timerData.Font_Outline_Colour or Turbine.UI.Color.Black
	layoutTable.MutliLine = timerData.MutliLine or false
	layoutTable.Text_Opacity = timerData.Text_Opacity or 1
	layoutTable.Text_Alignment = timerData.Text_Alignment or Turbine.UI.ContentAlignment.MiddleLeft

	-- duration settings
	layoutTable.Show_Duration = timerData.Show_Duration
	layoutTable.Duration_Font = timerData.Duration_Font or Turbine.UI.Lotro.Font.FixedSys15
	layoutTable.Duration_Font_Colour = timerData.Duration_Font_Colour or Turbine.UI.Color.White
	layoutTable.Duration_Font_Outline = timerData.Duration_Font_Outline or Turbine.UI.FontStyle.Outline
	layoutTable.Duration_Font_Outline_Colour = timerData.Duration_Font_Outline_Colour or Turbine.UI.Color.Black
	layoutTable.Duration_Opacity = timerData.Duration_Opacity
	layoutTable.Duration_Alignment = timerData.Duration_Alignment

	-- icon settings
	layoutTable.Show_Icon_Left = timerData.Show_Icon_Left
	layoutTable.Show_Icon_Right = timerData.Show_Icon_Right
	layoutTable.Icon = timerData.Icon
	layoutTable.Icon_Opacity = timerData.Icon_Opacity

	-- border settings
	layoutTable.Border_Size = timerData.Border_Size or 0
	layoutTable.Border_Colour = timerData.Border_Colour or Turbine.UI.Color.Black
	layoutTable.Border_Opacity = timerData.Border_Opacity or 1

	layoutTable.Base_Text = timerData.Base_Text
	layoutTable.Timer_Icon = timerData.Timer_Icon

	layoutTable["Always_Visible"] = timerData.Always_Visible
	layoutTable["Sort_Order_Override"] = timerData.Sort_Order_Override
	layoutTable["Max_Timer_Instances"] = timerData.Max_Timer_Instances
	layoutTable["Apply_Max_Timer_Instances_To_Override"] = timerData.Apply_Max_Timer_Instances_To_Override
end

function TimerGroupWindow2:Initialise()
end

function TimerGroupWindow2:CreateTimerObject(timerData, layoutTable)
	return UI.Timer2(nil, timerData.Use_Timer_Style and layoutTable or self.layoutTable)
end

function TimerGroupWindow2:AddObjectToUI(object)
    self.TimerListBox:AddItem(object)
end

function TimerGroupWindow2:RemoveObjectFromUI(object)
	self.TimerListBox:RemoveItem(object)
end

function TimerGroupWindow2:HandleSort()
    self.TimerListBox:Sort(self.sortMethod)
end

function TimerGroupWindow2:Clear()
	for i = 1, self.TimerListBox:GetItemCount() do
        self.TimerListBox:GetItem(i):SetVisible(false)
    end
    self.TimerListBox:ClearItems()
	GroupUI.Clear(self)
end

function TimerGroupWindow2:Unload()
	self:Clear()
	GroupUI.Unload(self)
end