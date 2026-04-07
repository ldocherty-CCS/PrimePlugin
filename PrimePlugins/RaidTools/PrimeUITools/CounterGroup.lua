CounterGroup = class(GroupUI)
function CounterGroup:Constructor(parent, uiData)
    GroupUI.Constructor(self, parent, uiData)
    
    group_data = {}

    for key, value in pairs(uiData) do
        group_data[key] = value
    end

    -- bar settings
	self.layoutTable.Bar_Colour = uiData.Bar_Colour
	self.layoutTable.Bar_Background_Colour = uiData.Bar_Background_Colour
	self.layoutTable.Bar_Height_Percentage = uiData.Bar_Height_Percentage or 100
	self.layoutTable.Bar_Border_Size = uiData.Bar_Border_Size
	self.layoutTable.Bar_Border_Colour = uiData.Bar_Border_Colour
	self.layoutTable.Timer_Left_To_Right = uiData.Counter_Left_To_Right

	-- Icon	
	self.layoutTable.Show_Icon_Left = uiData.Show_Icon_Left
	self.layoutTable.Show_Icon_Right = uiData.Show_Icon_Right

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

function CounterGroup:Initialise()
end

function CounterGroup:CreateLayoutTable(timerData, layoutTable)
	-- overall settings
	layoutTable.Width = timerData.Width or 200
	layoutTable.Height = timerData.Height or 20
	layoutTable.Overall_Opacity = timerData.Overall_Opacity or 1
	layoutTable.Override_Opacity = timerData.Override_Opacity

	layoutTable.Background_Colour = timerData.Background_Colour
	layoutTable.Always_Visible = timerData.Always_Visible
	layoutTable.Inactive_Opacity = timerData.Inactive_Opacity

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
	layoutTable.Show_Duration = timerData.Show_Count
	layoutTable.Duration_Font = timerData.Count_Font or Turbine.UI.Lotro.Font.FixedSys15
	layoutTable.Duration_Font_Colour = timerData.Count_Font_Colour or Turbine.UI.Color.White
	layoutTable.Duration_Font_Outline = timerData.Count_Font_Outline or Turbine.UI.FontStyle.Outline
	layoutTable.Duration_Font_Outline_Colour = timerData.Count_Font_Outline_Colour or Turbine.UI.Color.Black
	layoutTable.Duration_Opacity = timerData.Count_Opacity
	layoutTable.Duration_Alignment = timerData.Count_Alignment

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
	layoutTable.Timer_Icon = timerData.Counter_Icon

	layoutTable["Always_Visible"] = timerData.Always_Visible
	layoutTable["Sort_Order_Override"] = timerData.Sort_Order_Override
	layoutTable["Max_Timer_Instances"] = timerData.Max_Counter_Instances
	layoutTable["Apply_Max_Timer_Instances_To_Override"] = timerData.Apply_Max_Counter_Instances_To_Override

    layoutTable.Counter_Event_Name = timerData.Counter_Event_Name
end

function CounterGroup:CreateTimerObject(timerData, layoutTable)
    local counter = CounterGroupItem(nil, timerData.Use_Counter_Style and layoutTable or self.layoutTable, timerData)
    AddCallback(counter, "CountChanged", 
	function(args) 
        self.parent:FireCountTrigger(args.Event_Name, args)
	end)
    counter.count_mode = true
    return counter
end

function CounterGroup:AddObjectToUI(object)
    self.TimerListBox:AddItem(object)
end

function CounterGroup:RemoveObjectFromUI(object)
    self.TimerListBox:RemoveItem(object)
end

function CounterGroup:Clear()
	for i = 1, self.TimerListBox:GetItemCount() do
        self.TimerListBox:GetItem(i):SetVisible(false)
    end
    self.TimerListBox:ClearItems()
	GroupUI.Clear(self)
end

function CounterGroup:Unload()
    self:Clear()
	GroupUI.Unload(self)
end

CounterGroupItem = class(UI.Timer2)
function CounterGroupItem:Constructor(parent, layoutTable, timerData)
    UI.Timer2.Constructor(self, parent, layoutTable)

    self.minVis = -100000
    self.maxVis = 1000000

    self.event_name = timerData.Counter_Event_Name
    self.start_count = timerData.Start_Count
    self.start_max_count = timerData.Start_Max_Count
    self.start_text = timerData.Start_Text
    self.start_icon = timerData.Start_Icon
    self:SetIcon(self.start_icon, self.left_icon, self.right_icon)
end

function CounterGroupItem:Trigger(args)
    local updateBar = false
    if args.Change_Text then
		self.text = self:TextReplacementFunction(args.Text, args)
		self.text_label:SetText(self.text)
	end

    if args.Set_Max then
        self.max_duration = args.Set_Max_Number
        updateBar = true
    end

    if args.Change_Count or args.Set_Count then -- Change count
        if args.Change_Count then
            self.current_duration = self.current_duration + args.Change_Count_Number
            updateBar = true
        end

        if args.Set_Count then
            self.current_duration = args.Set_Count_Number
            updateBar = true
        end

        local countEventArgs = {}
        
        for k, v in pairs(args) do
            countEventArgs[k] = v
        end

        for k, v in pairs({
            ["Count"] = self.current_duration, 
            ["Decrement"] = tonumber(args.Change_Count_Number) or 0 < 0, 
            ["Text"] = self.text_label:GetText(),
            ["Visible"] = self:IsVisible(),
            ["Event_Name"] = self.event_name,
        }) do
            countEventArgs[k] = v
        end
        self.UpdateEvent(self, self.CountChanged, countEventArgs)
    end

    if args.Change_Icon then
		self:SetIcon(args.Use_Icon_From_Effect and args.IconValue or args.Icon or self.icon_backup, args.Left_Icon, args.Right_Icon)
	end


	if args.Change_Colour then
		local newColor = Turbine.UI.Color()
		newColor.A = math.clamp(args.Alpha or 0, 0, 1)
		newColor.R = math.clamp(args.Red or 0, 0, 255) / 255
		newColor.G = math.clamp(args.Green or 0, 0, 255) / 255
		newColor.B =  math.clamp(args.Blue or 0, 0, 255) / 255
		self.bar:SetBackColor(newColor)
	end

    if updateBar then
        self:UpdateBar()
    end
end

function CounterGroupItem:StringifyDuration(duration, round)
    return duration
end

function CounterGroupItem:Reset(args, baseText, baseIcon)
    UI.Timer2.Reset(self, args, baseText, baseIcon)
	self.text_label:SetText(self.start_text)
    self.current_duration = self.start_count
    self.max_duration = self.start_max_count
    self:SetIcon(self.start_icon, self.left_icon, self.right_icon)
    self:UpdateBar()
end

function CounterGroupItem:Unload()
    UI.Timer2.Unload(self)
end