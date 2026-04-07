Timer2 = class(Turbine.UI.Window)
function Timer2:Constructor(parent, layoutTable)
    Turbine.UI.Window.Constructor(self)
    if parent then
        self:SetParent(parent)
    end

	self.UpdateEvent = function(sender, event, args)
        if type(event)=="function" then
            event(args)
        else
            if type(event)=="table" then
                for i=1,#event do
                    if type(event[i])=="function" then
                        event[i](args)
                    end
                end
            end
        end
    end

	-- timer variables
	self.current_duration = 0
	self.max_duration = 0
	self.running = false
	self.update_callback = nil
	self.highlight_active = false
	self.highlightNumber = -1
	self.highlightWhenOff = false
	self.highlightSize = layoutTable.Highlight_Size or 2
	self.count_mode = false

	self.label_offset = 1

	-- overall settings
	self.width = layoutTable.Width or 200
	self.height = layoutTable.Height or 20
	self.overal_opacity = layoutTable.Overall_Opacity or 1
	self.override_opacity = layoutTable.Override_Opacity
	self.increasing = layoutTable.Increasing
	self.use_warning = layoutTable.Use_Warning
	self.warning_colour = ColourTupleToTurbineColour(layoutTable.Warning_Colour) or Turbine.UI.Color.Crimson
	self.warning_threshold = layoutTable.Warning_Threshold
	self.inactive_opacity = layoutTable.Inactive_Opacity or 1
	self.static_timer = layoutTable.Always_Visible
	self.sparkEnabled = layoutTable.Spark

	-- bar settings
	self.bar_colour = layoutTable.Bar_Colour
	self.bar_background_colour = ColourTupleToTurbineColour(layoutTable.Bar_Background_Colour)
	self.bar_height_percentage = math.clamp(layoutTable.Bar_Height_Percentage or 100, 0, 100) / 100
	self.bar_border_size = layoutTable.Bar_Border_Size
	self.bar_border_colour = layoutTable.Bar_Border_Colour
	self.bar_left_to_right = layoutTable.Timer_Left_To_Right
	
	-- message settings
	self.text = self:TextReplacementFunction(layoutTable.Text, {})
	self.originalText = layoutTable.Original_Text
	self.font = layoutTable.Font or Turbine.UI.Lotro.Font.FixedSys15
	self.font_colour = layoutTable.Font_Colour or Turbine.UI.Color.White
	self.font_outline = layoutTable.Font_Outline or Turbine.UI.FontStyle.Outline
	self.font_outline_colour = layoutTable.Font_Outline_Colour or Turbine.UI.Color.Black
	self.text_multiline = layoutTable.MutliLine or false
	self.text_opacity = self.override_opacity and self.overal_opacity or layoutTable.Text_Opacity or 1
	self.text_alignment = layoutTable.Text_Alignment or Turbine.UI.ContentAlignment.MiddleLeft

	-- duration settings
	self.show_duration = layoutTable.Show_Duration or layoutTable.Show_Count
	self.duration_font = layoutTable.Duration_Font or layoutTable.Count_Font or Turbine.UI.Lotro.Font.FixedSys15
	self.duration_font_colour = layoutTable.Duration_Font_Colour or layoutTable.Count_Font_Colour or Turbine.UI.Color.White
	self.duration_font_outline = layoutTable.Duration_Font_Outline or layoutTable.Count_Font_Outline or Turbine.UI.FontStyle.Outline
	self.duration_font_outline_colour = layoutTable.Duration_Font_Outline_Colour or layoutTable.Count_Font_Outline_Colour or Turbine.UI.Color.Black
	self.duration_opacity = self.override_opacity and self.overal_opacity or layoutTable.Duration_Opacity or layoutTable.Count_Opacity
	self.duration_alignment = layoutTable.Duration_Alignment

	-- icon settings
	self.left_icon = layoutTable.Show_Icon_Left
	self.right_icon = layoutTable.Show_Icon_Right
	self.icon = layoutTable.Icon
	self.icon_opacity = self.override_opacity and self.overal_opacity or layoutTable.Icon_Opacity
	self.icon_backup = layoutTable.Timer_Icon

	-- border settings
	self.border_size = layoutTable.Border_Size or 0
	self.border_colour = layoutTable.Border_Colour or Turbine.UI.Color.Black
	self.border_opacity = self.override_opacity and self.overal_opacity or layoutTable.Border_Opacity or 1

	-- UI code
    self:SetVisible(true)
    self:SetMouseVisible(false)
    self:SetWantsUpdates(false)    

	-- "Border"
    self.border_window = Turbine.UI.Control()
    self.border_window:SetParent(self)
    self.border_window:SetVisible(true)
    self.border_window:SetMouseVisible(false)
    self.border_window:SetBackColor(ColourTupleToTurbineColour(self.border_colour))
	self.border_window:SetOpacity(self.border_opacity)

	-- Inner timer
	self.inner_window = Turbine.UI.Control()
	self.inner_window:SetParent(self.border_window)
    self.inner_window:SetVisible(true)
    self.inner_window:SetMouseVisible(false)

	-- Bar 
	self.bar_border_window = Turbine.UI.Control()
	self.bar_border_window:SetParent(self.inner_window)
	self.bar_border_window:SetVisible(true)
	self.bar_border_window:SetMouseVisible(false)
	self.bar_border_window:SetBackColor(ColourTupleToTurbineColour(self.bar_border_colour))

	self.bar_background = Turbine.UI.Control()
	self.bar_background:SetParent(self.bar_border_window)
	self.bar_background:SetVisible(true)
	self.bar_background:SetMouseVisible(false)
	self.bar_background:SetBackColor(self.bar_background_colour)

	self.bar = Turbine.UI.Control()
	self.bar:SetParent(self.bar_background)
	self.bar:SetVisible(true)
	self.bar:SetMouseVisible(false)
	self.bar:SetBackColor(ColourTupleToTurbineColour(self.bar_colour))


	-- Left Icon
	if self.left_icon then
		self.left_icon_control = Turbine.UI.Window()
		self.left_icon_control:SetParent(self.inner_window)
		self.left_icon_control:SetBackground(tonumber(self.icon) or self.icon)
		self.left_icon_control:SetMouseVisible(false)
		self.left_icon_control:SetVisible(true)
	end

	-- Right Icon
	if self.right_icon then
		self.right_icon_control = Turbine.UI.Window()
		self.right_icon_control:SetParent(self.inner_window)
		self.right_icon_control:SetBackground(tonumber(self.icon) or self.icon)
		self.right_icon_control:SetMouseVisible(false)
		self.right_icon_control:SetVisible(true)
	end

	-- Timer Text
	self.text_window = Turbine.UI.Window()
	self.text_window:SetParent(self.inner_window)
    self.text_window:SetVisible(true)
    self.text_window:SetMouseVisible(false)

	self.text_label = Turbine.UI.Label()
	self.text_label:SetParent(self.text_window)
    self.text_label:SetVisible(true)
    self.text_label:SetMouseVisible(false)
    self.text_label:SetTextAlignment(Turbine.UI.ContentAlignment[self.text_alignment])
    self.text_label:SetForeColor(ColourTupleToTurbineColour(self.font_colour))
    self.text_label:SetFont(Turbine.UI.Lotro.Font[self.font])
    self.text_label:SetOutlineColor(ColourTupleToTurbineColour(self.font_outline_colour))
    self.text_label:SetFontStyle(Turbine.UI.FontStyle[self.font_outline])
    self.text_label:SetMultiline(self.text_multiline)
    self.text_label:SetMarkupEnabled(true)
    self.text_label:SetText(self.text)

	-- Duration
	self.duration_window = Turbine.UI.Window()
	self.duration_window:SetParent(self.inner_window)
    self.duration_window:SetVisible(true)
    self.duration_window:SetMouseVisible(false)

	self.duration_label = Turbine.UI.Label()
	self.duration_label:SetParent(self.duration_window)
    self.duration_label:SetVisible(self.show_duration)
    self.duration_label:SetMouseVisible(false)
    self.duration_label:SetTextAlignment(Turbine.UI.ContentAlignment[self.duration_alignment])
    self.duration_label:SetForeColor(ColourTupleToTurbineColour(self.duration_font_colour))
    self.duration_label:SetFont(Turbine.UI.Lotro.Font[self.duration_font])
    self.duration_label:SetOutlineColor(ColourTupleToTurbineColour(self.duration_font_outline_colour))
    self.duration_label:SetFontStyle(Turbine.UI.FontStyle[self.duration_font_outline])
    self.duration_label:SetMultiline(false)
    self.duration_label:SetMarkupEnabled(true)

	if self.sparkEnabled then
        self.spark = Turbine.UI.Window()
        self.spark:SetParent(self.bar_background)
        self.spark:SetVisible(true)
        self.spark:SetPosition(0, 0)
        self.spark:SetOpacity(0.4)
        self.spark:SetSize(32, 32)
        self.spark:SetBackColorBlendMode(Turbine.UI.BlendMode.Multiply)
        self.spark:SetBackground(BackgroundHandler:GetBackground("PrimePlugins/RaidTools/Images/barSpark.tga"))
        self.spark:SetStretchMode(1)
        self.spark:SetSize(self.height, self.height)
        self.spark:SetMouseVisible(false)
        self.spark:SetPosition(0, 0)
    end

	self:Format()

	self.UpdateFunction = function(delta)
		self.current_duration = self.current_duration - delta
		self:UpdateBar()

		if not self.highlight_active and self.highlightNumber and self.highlightNumber > 0 and self.highlightNumber >= self.current_duration then
			self:SetHighlight(true)
		end
	
		if self.current_duration <= 0 then
			if self.highlight_active and not self.highlightWhenOff then
				self:SetHighlight(false)
			end
			self:StopTimer()
			self.UpdateEvent(self, self.TimerEnded, {["State"] = "stopped"})
		end
	end
end

function Timer2:SetHighlight(value)
	if not self.highlightFrame and value then
		self.highlightFrame = ClassSpecificTools.HighlightFrame3(self, -self.highlightSize, -self.highlightSize, self:GetWidth() + 2 * self.highlightSize, self:GetHeight() + 2 * self.highlightSize, Turbine.UI.Color.White, self.highlightSize)
	end

	if self.highlightFrame then
		self.highlightFrame:Toggle(value, nil)
		self.highlight_active = value
	end
end

function Timer2:UpdateBar()
	if self.current_duration > 0 or self.count_mode then
		local progress = math.clamp(self.current_duration / self.max_duration, 0, 1)
		if self.increasing then
			progress = 1 - progress
		end

		if self.show_duration then
			if self.increasing then
				self.duration_label:SetText(self:StringifyDuration(self.max_duration - self.current_duration))
			else
				self.duration_label:SetText(self:StringifyDuration(self.current_duration))
			end

			self.duration_label:SetVisible(self.current_duration < 999999999)
		end
		
		-- Update the bar postion and size
		self.bar:SetPosition(self.bar_left_to_right and self.bar_background:GetWidth() - progress * self.bar_background:GetWidth() or 0 , 0)
		self.bar:SetSize(progress * self.bar_background:GetWidth(), self.bar_background:GetHeight())

		-- Update the warning colour
		if self.use_warning and self.current_duration < self.warning_threshold then
			local timerLeft = (self.warning_threshold - self.current_duration) / self.warning_threshold
			self.bar_background:SetBackColor(Turbine.UI.Color(
				self.bar_background_colour.A,
				math.abs(self.warning_colour.R - self.bar_background_colour.R) * timerLeft, 
				math.abs(self.warning_colour.G - self.bar_background_colour.G) * timerLeft, 
				math.abs(self.warning_colour.B - self.bar_background_colour.B) * timerLeft))
		end

		if self.sparkEnabled then
			self.spark:SetPosition(self.bar_left_to_right and 0 or (self.bar:GetWidth() + self.bar:GetLeft() - 16) or 0, self.bar_background:GetHeight() / 2 - 16)
			self.spark:SetOpacity(math.abs(math.sin(self.current_duration) * 0.55) + 0.3)
		end
	end
end

function Timer2:GetRemainingTime() 
	if self.increasing then
		return self.max_duration - self.current_duration 
	else
		return self.current_duration 
	end
end

function Timer2:GetMaxDuration() return self.max_duration end

function Timer2:StartTimer()
	if not self.update_callback then
		self.update_callback = AddCallback(Updater, "ExecuteUpdate", self.UpdateFunction)
		self.UpdateEvent(self, self.TimerStarted, {["State"] = "started"})
	end
end

function Timer2:StopTimer()
	if self.update_callback then
		RemoveCallback(Updater, "ExecuteUpdate", self.update_callback)
		self.update_callback = nil
	end
end

function Timer2:Trigger(args)
	if args.Timer then
		if args.Add and self.current_duration > 0 then
			self:SetTimer(args.Timer_Duration + self.current_duration, args.Timer_Duration +  self.current_duration)
		elseif args.Substract and self.current_duration > 0 then
			self:SetTimer(self.current_duration - args.Timer_Duration, self.current_duration - args.Timer_Duration)
		elseif self.current_duration <= 0 or args.Static then
			self:SetTimer(args.Timer_Duration or 0, args.Trigger_Max_Time or args.Timer_Duration or 0)
			self:StartTimer()
		end
	elseif args.Add then
		self:SetTimer(args.Timer_Duration + self.current_duration, args.Timer_Duration + self.current_duration)
	end

	if args.Pause_Timer then
		self:StopTimer()
	end

	if args.Restart_Timer then
		self:StartTimer()
	end

	if args.Left_Icon or args.Right_Icon then
		self:SetIcon(args.Use_Icon_From_Effect and args.IconValue or args.Icon or self.icon_backup,  args.Left_Icon, args.Right_Icon)
	end

	if args.Substract then
		self:SetTimer(self.current_duration - args.Timer_Duration, self.current_duration - args.Timer_Duration)
	end

	if args.Change_Text then
		self.text = self:TextReplacementFunction(args.Text, args)
		self.text_label:SetText(self.text)
	end

	if args.Change_Colour then
		local newColor = Turbine.UI.Color()
		newColor.A = math.clamp(args.Alpha or 0, 0, 1)
		newColor.R = math.clamp(args.Red or 0, 0, 255) / 255
		newColor.G = math.clamp(args.Green or 0, 0, 255) / 255
		newColor.B =  math.clamp(args.Blue or 0, 0, 255) / 255
		self.bar:SetBackColor(newColor)
	end

	if args.Use_Highlight then
		self.highlightNumber = args.Highlight_Value
		self.highlightWhenOff = args.Highlight_Active_While_Off
	else
		self.highlightNumber = -1
		self.highlightWhenOff = false
	end

	-- TODO Icon

	self:UpdateBar()
end

function Timer2:Reset(args, baseText, baseIcon)
	self:SetIcon(baseIcon,  self.left_icon, self.right_icon)
	self.duration_label:SetText("")
	self.text_label:SetText(baseText)

	self:SetOpacity(self.inactive_opacity)
	self.border_window:SetOpacity(self.inactive_opacity)
	self.inner_window:SetOpacity(self.inactive_opacity)
	if self.left_icon then
		self.left_icon_control:SetOpacity(self.inactive_opacity)
	end

	if self.right_icon then
		self.right_icon_control:SetOpacity(self.inactive_opacity)
	end
	self.bar_border_window:SetOpacity(self.inactive_opacity)
	self.bar_background:SetOpacity(self.inactive_opacity)
	self.text_window:SetOpacity(self.inactive_opacity)
	self.duration_window:SetOpacity(self.inactive_opacity)
end

function Timer2:SetTimer(duration, maxDuration)
	self.current_duration = duration
	self.max_duration = maxDuration

	if self.static_timer then
		self:SetOpacity(self.overal_opacity)
		self.border_window:SetOpacity(self.overal_opacity)
		self.inner_window:SetOpacity(self.overal_opacity)
		if self.left_icon then
			self.left_icon_control:SetOpacity(self.icon_opacity)
		end
	
		if self.right_icon then
			self.right_icon_control:SetOpacity(self.icon_opacity)
		end
		self.bar_border_window:SetOpacity(self.text_opacity)
		self.bar_background:SetOpacity(self.text_opacity)
		self.text_window:SetOpacity(self.text_opacity)
		self.duration_window:SetOpacity(self.duration_opacity)
	end

	if not self.highlight_active and self.highlightNumber > 0 and self.highlightNumber >= self.current_duration then
		self:SetHighlight(true)
	else
		self:SetHighlight(false)
	end
end

function Timer2:SetText(text)
	return self.text_label:SetText(self:TextReplacementFunction(text, {}))
end

function Timer2:GetText()
	return  self.text
end

function Timer2:Unload()
	self:StopTimer()
	self:SetVisible(false)
	self.border_window:SetVisible(false)
	self.bar_background:SetVisible(false)
	self.inner_window:SetVisible(false)
	self.bar_border_window:SetVisible(false)
	self.bar:SetVisible(false)
	if self.left_icon_control then self.left_icon_control:SetVisible(false) end
	if self.right_icon_control then self.right_icon_control:SetVisible(false) end
	self.text_window:SetVisible(false)
	self.text_label:SetVisible(false)
	self.duration_window:SetVisible(false)
	self.duration_label:SetVisible(false)
	if self.sparkEnabled then
		self.spark:SetStretchMode(nil)
		self.spark:SetVisible(false)
	end

	if self.highlightFrame then self.highlightFrame:SetParent(nil) end
    local controlList = self:GetControls()
    for i = 1, controlList:GetCount() do
		if controlList:Get(i).SetVisible then controlList:Get(i):SetVisible(false) end
        controlList:RemoveAt(1)
    end

	self:SetParent(nil)

end

function Timer2:SetIcon(icon, left, right)
	if left and self.left_icon_control  then
		self.left_icon_control:SetStretchMode(nil)
		self.left_icon_control:SetBackground(tonumber(icon) or icon)
		self.left_icon_control:SetStretchMode(2)
		self.left_icon_control:SetStretchMode(1)
		self.left_icon_control:SetSize(self.inner_window:GetHeight(), self.inner_window:GetHeight())
	end

	if right and self.right_icon_control then
		self.right_icon_control:SetStretchMode(nil)
		self.right_icon_control:SetBackground(tonumber(icon) or icon)
		self.right_icon_control:SetStretchMode(2)
		self.right_icon_control:SetStretchMode(1)
		self.right_icon_control:SetSize(self.inner_window:GetHeight(), self.inner_window:GetHeight())
	end
end

function Timer2:Format()
	-- Main UI
	self:SetSize(self.width, self.height)
	self:SetOpacity(self.overal_opacity)

	-- Border
    self.border_window:SetPosition(0, 0)
    self.border_window:SetSize(self:GetWidth(), self:GetHeight())

	-- Inner Timer
	self.inner_window:SetPosition(self.border_size, self.border_size)
    self.inner_window:SetSize(self.border_window:GetWidth() - 2 * self.border_size, self.border_window:GetHeight() - 2 * self.border_size)

	-- Bar
	self.bar_border_window:SetPosition(self.left_icon and self.inner_window:GetHeight() or 0, self.inner_window:GetHeight() - self.bar_height_percentage * self.inner_window:GetHeight())
	self.bar_border_window:SetSize(self.inner_window:GetWidth() - (self.left_icon and self.inner_window:GetHeight() or 0) - (self.right_icon and self.inner_window:GetHeight() or 0), self.bar_height_percentage * self.inner_window:GetHeight())

	self.bar_background:SetPosition(self.bar_border_size, self.bar_border_size)
	self.bar_background:SetSize(self.bar_border_window:GetWidth() - 2 * self.bar_border_size, self.bar_border_window:GetHeight() - 2 * self.bar_border_size)

	self.bar:SetPosition(0, 0)
	self.bar:SetSize(0, self.bar_background:GetHeight())

	-- Left Icon
	if self.left_icon then
		self.left_icon_control:SetOpacity(self.icon_opacity)
		self.left_icon_control:SetStretchMode(2)
		self.left_icon_control:SetStretchMode(1)
		self.left_icon_control:SetSize(self.inner_window:GetHeight(), self.inner_window:GetHeight())
	end

	-- Right Icon
	if self.right_icon then
		self.right_icon_control:SetOpacity(self.icon_opacity)
		self.right_icon_control:SetStretchMode(2)
		self.right_icon_control:SetStretchMode(1)
		self.right_icon_control:SetPosition(self.inner_window:GetWidth() - self.inner_window:GetHeight(), 0)
		self.right_icon_control:SetSize(self.inner_window:GetHeight(), self.inner_window:GetHeight())
	end

	-- Timer Text
	self.text_window:SetPosition(self.left_icon and self.inner_window:GetHeight() or 0, 0)
    self.text_window:SetSize(self.inner_window:GetWidth() - (self.left_icon and self.inner_window:GetHeight() or 0) - (self.right_icon and self.inner_window:GetHeight() or 0), self.inner_window:GetHeight())
    self.text_window:SetOpacity(self.text_opacity)

	self.text_label:SetPosition(self.label_offset, 0)
    self.text_label:SetSize(self.text_window:GetWidth() - self.label_offset, self.text_window:GetHeight())

	-- Duration Text
	self.duration_window:SetPosition((self.left_icon and self.inner_window:GetHeight() or 0) + 3, 0)
    self.duration_window:SetSize(self.inner_window:GetWidth() - (self.left_icon and self.inner_window:GetHeight() or 0) - (self.right_icon and self.inner_window:GetHeight() or 0) - 6, self.inner_window:GetHeight())
    self.duration_window:SetOpacity(self.duration_opacity)

	self.duration_label:SetPosition(0, 0)
    self.duration_label:SetSize(self.duration_window:GetWidth() - self.label_offset, self.duration_window:GetHeight())
end

function Timer2:TextReplacementFunction(text, args)
	return ReplaceTokens(text or "", args, 0)
end

function Timer2:StringifyDuration(duration, round)
    if not duration then return "" end
    if round then
        if duration <= 60 then
            return string.format("%." .. round .. "f", duration)
        elseif duration <= 3600 then
            return string.format("%i:%02." .. round .. "f", duration / 60, duration % 60, duration % 60)
        else
            return string.format("%i:%02d:%02." .. round .. "f", duration / 3600, (duration % 3600) / 60, duration % 60)
        end
    else
        if duration <= 60 then
            return string.format("%i", duration)
        elseif duration <= 3600 then
            return string.format("%i:%02d", duration / 60, duration % 60)
        else
            return string.format("%i:%02d:%02d", duration / 3600, (duration % 3600) / 60, duration % 60)
        end
    end
end