ValueBar = class(PrimeUIBaseUIElement)
function ValueBar:Constructor(parent, data)
    PrimeUIBaseUIElement.Constructor(self, parent, data)
    self.ElementName = "Valuebar2"
    self.AllowSpecialTriggers = true

    -- Config sizes
	self.borderSize = data.BorderSize or 0
    self.width = data.Width or 1
    self.height = data.Height or 1
    self.parts = data.Parts or 1
    self.partOffset = data.Part_Offset or 5
	self.barWidth = self.width - (self.parts - 1) * self.partOffset
	self.barHeight = self.height
    self.fullWidth = self.barWidth / self.parts - 2 * self.borderSize
    self.fullHeight = self.barHeight - 2 * self.borderSize
    self.tickWidth = data.TickWidth or 0

    self.durationAsText = data.Duration_As_Text
    -- Config Colours
    self.tickColour = self:ColourTupleToTurbineColour(data.Tick_Colour) or Turbine.UI.Color.Black
    self.barBackgroundColour = self:ColourTupleToTurbineColour(data.Bar_Background_Colour) or Turbine.UI.Color.Black
    self.barColour = self:ColourTupleToTurbineColour(data.Bar_Colour) or Turbine.UI.Color.Black
    self.borderColour = self:ColourTupleToTurbineColour(data.Border_Colour) or Turbine.UI.Color.Black

    --Config misc
    self.vertical = data.Vertical
    self.ticks = data.Ticks or {}

    -- Process info
    self.visibitilityThreshold = data.Visibitility_Threshold or 999999
    self.stopAutoUpdate = data.Do_Not_Update
    self.barDirection = data.Bar_Direction or 1

	-- Text info
	self.timerFont = Turbine.UI.Lotro.Font[data.Timer_Font] or Turbine.UI.Lotro.Font.FixedSys15
    self.textFont = Turbine.UI.Lotro.Font[data.Text_Font] or Turbine.UI.Lotro.Font.FixedSys15
    self.fontTimeColour = self:ColourTupleToTurbineColour(data.Timer_Font_Colour) or Turbine.UI.Color(1,1,1)
    self.fonttextColour = self:ColourTupleToTurbineColour(data.Text_Font_Colour) or Turbine.UI.Color(1,1,1)
    
    self.showTextWhenInactive = data.Hide_Text_When_Inactive
    self.showBaseText = data.Show_Base_Text_When_Inactive

	self.durationAlignment = Turbine.UI.ContentAlignment[data.Timer_TextAlignment]
    self.textAlignment = Turbine.UI.ContentAlignment[data.Text_TextAlignment]

	self.text = data.Text

    self.showText = data.Show_Text
    self.showDuration = data.Show_Duration

	self.textXOfsset = data.Text_X_Offset
	self.textYOfsset = data.Text_Y_Offset
	self.durationXOfsset = data.Duration_X_Offset
	self.durationYOfsset = data.Duration_Y_Offset

    self.invistWhileActive = data.Invisible_While_Timer_Active
    self.invisWhileInactive = data.Invisible_While_Timer_Inactive

    self.barAlignment = data.Bar_Direction == "Left" and 3 or 
    data.Bar_Direction == "Middle" and 2 or
    data.Bar_Direction == "Right" and 1

    self.MaxValue = data.Max_Value or 1

    self:SetParent(parent)
    self:SetSize(self.width, self.height)
    self:SetMouseVisible(false)
	--self:SetBackColor(self.borderColour)
    if data.Set_Invisible_On_Load then
        self:SetVisible(false)
    else
        self:SetVisible(not(self.invisWhileInactive))
    end
    

    self.widthChange = -999
    self.delta = 0
    self.NumberMethod = 1
    self.PercentageShown = false
    self.OnlyShowCurrent = true
    self.CurrentImmediate = 0
    self.CurrentValue = 0--Turbine.Animation.LerpValue()
    --self.MaxValue = 0--Turbine.Animation.LerpValue()
    self.baseMax = 0--Turbine.Animation.LerpValue()

    self.effectsID = -1


    
    -- The background bar that contains all other bars

    self.barPartTable = {}
    for i=1, self.parts do
        self.barPartTable[i] = Turbine.UI.Control()
        self.barPartTable[i]:SetParent(self)
        self.barPartTable[i]:SetMouseVisible(false)
        self.barPartTable[i]:SetPosition(math.floor(self.barWidth / self.parts * (i - 1) + self.partOffset * (i - 1)), 0)
        self.barPartTable[i]:SetSize(math.floor(self.barWidth / self.parts), self.barHeight)
        self.barPartTable[i]:SetBackColor(self.borderColour)

        self.barPartTable[i].BackgroundBar = Turbine.UI.Control()
        self.barPartTable[i].BackgroundBar:SetParent(self.barPartTable[i])
        self.barPartTable[i].BackgroundBar:SetMouseVisible(false)
        self.barPartTable[i].BackgroundBar:SetSize(0, 0)
        self.barPartTable[i].BackgroundBar:SetPosition(self.borderSize, self.borderSize)
        self.barPartTable[i].BackgroundBar:SetSize(math.floor(self.fullWidth), self.fullHeight)
        self.barPartTable[i].BackgroundBar:SetBackColor(self.barBackgroundColour)

        self.barPartTable[i].MainBar = Turbine.UI.Control()
        self.barPartTable[i].MainBar:SetParent(self.barPartTable[i])
        self.barPartTable[i].MainBar:SetMouseVisible(false)
        self.barPartTable[i].MainBar:SetSize(0, 0)
        self.barPartTable[i].MainBar:SetPosition(self.borderSize, self.borderSize)
        --self.barPartTable[i].MainBar:SetSize(self.fullWidth, self.fullHeight)
        self.barPartTable[i].MainBar:SetBackColor(self.barColour)
    end

    -- Text
    self.TextWindow = Turbine.UI.Window()
    self.TextWindow:SetParent(self)
    self.TextWindow:SetSize(self.TextWindow:GetParent():GetWidth(), self.TextWindow:GetParent():GetHeight() * 2)
    self.TextWindow:SetPosition(self.textXOfsset, self.textYOfsset - self.TextWindow:GetParent():GetHeight() / 2)
    self.TextWindow:SetVisible(true)
    self.TextWindow:SetMouseVisible(false)

    self.TextLabel = Turbine.UI.Label()
    self.TextLabel:SetParent(self.TextWindow)
    self.TextLabel:SetSize(self.TextWindow:GetWidth(), self.TextWindow:GetHeight())
    self.TextLabel:SetMouseVisible(false)
    self.TextLabel:SetTextAlignment(self.textAlignment)
    self.TextLabel:SetFont(self.textFont)
    self.TextLabel:SetForeColor(self.fonttextColour)
    self.TextLabel:SetFontStyle(Turbine.UI.FontStyle.Outline)
    self.TextLabel:SetOutlineColor(Turbine.UI.Color.Black)
    if self.showText then
        self.TextLabel:SetText(self.text)
    end

    -- Duration
    self.DurationWindow = Turbine.UI.Window()
    self.DurationWindow:SetParent(self)
    self.DurationWindow:SetSize(self.DurationWindow:GetParent():GetWidth(), self.DurationWindow:GetParent():GetHeight())
    self.DurationWindow:SetPosition(self.durationXOfsset, self.durationYOfsset)
    self.DurationWindow:SetVisible(true)
    self.DurationWindow:SetMouseVisible(false)

    self.DurationLabel = Turbine.UI.Label()
    self.DurationLabel:SetParent(self.DurationWindow)
    self.DurationLabel:SetSize(self.DurationLabel:GetParent():GetWidth(), self.DurationLabel:GetParent():GetHeight())
    self.DurationLabel:SetMouseVisible(false)
    self.DurationLabel:SetTextAlignment(self.durationAlignment)
    self.DurationLabel:SetFont(self.timerFont)
    self.DurationLabel:SetForeColor(self.fontTimeColour)
    self.DurationLabel:SetFontStyle(Turbine.UI.FontStyle.Outline)
    self.DurationLabel:SetOutlineColor(Turbine.UI.Color.Black)
    self.DurationLabel:SetMouseVisible(false)

    self.ExecuteUpdate = function(delta)
        self.CurrentValue = self.CurrentValue - delta

        self:SetVisible(not self.invistWhileActive and self.CurrentValue < self.visibitilityThreshold)
    
        if self.CurrentValue < 0 then
			if self.updateCallback then if self.updateCallback then RemoveCallback(Updater, "ExecuteUpdate", self.updateCallback) end end
			self.updateCallback = nil

            if self.showTextWhenInactive then
                self.TextLabel:SetVisible(false)
            end

            if self.showBaseText then
                self.TextLabel:SetText(self.text or "")
            end

            if self.invisWhileInactive then
                self:SetVisible(false)
            else
                self:SetVisible(true)
            end
        end

        if self.durationAsText then
            self.TextLabel:SetText(self.CurrentValue > 0 and math.round(self.CurrentValue) or "")
        end

		self:AdjustBars()
    end
end

function ValueBar:NameReplacementFunction(text, name, args)
    return ReplaceTokens(string.gsub(text or "", "<name>", NameHandlerObject:GetName(name, true, "PrimeUITimerGroup", "") or ""), args or {})
end

function ValueBar:SetValues(current, max)
	self.MaxValue = max
	self.CurrentValue = current

    self.TextLabel:SetVisible(true)
    if current > 0 then
        if self.invistWhileActive then
            self:SetVisible(false)
        else
            self:SetVisible(true)
        end
    end

    if not(self.updateCallback) and not(self.stopAutoUpdate) then self.updateCallback = AddCallback(Updater, "ExecuteUpdate", self.ExecuteUpdate) end
    if self.stopAutoUpdate then
        self:AdjustBars()
    end
end


function ValueBar:Initialise()
    
end

function ValueBar:InternalTriggerFunction(triggerArgs, eventArgs)
    if triggerArgs and triggerArgs.Trigger then
        if triggerArgs.Trigger.Timer then
            local timer = triggerArgs.Trigger.Timer_Duration or 0
            if triggerArgs.Trigger.Special_Trigger and eventArgs.Trigger_Time then
                timer = eventArgs.Trigger_Time
            end

            if eventArgs.SpecialEffectsTrigger and eventArgs.RemoveTrigger and eventArgs.ID == self.effectsID then
                self:Clear()
            else
                if eventArgs.SpecialEffectsTrigger then
                    self.effectsID = eventArgs.ID or -1
                end
                self:SetValues(timer, (triggerArgs.Trigger.Set_New_Max_Time and (triggerArgs.Trigger.Max_From_Timer and timer or triggerArgs.Trigger.New_Max_Time)  or self.MaxValue) or timer)
            end
            
        end

        if triggerArgs.Trigger.Set_Invisible then
            self:SetVisible(false)
        end

        if triggerArgs.Trigger.Set_Visible then
            self:SetVisible(true)
        end

        if triggerArgs.Trigger.Change_Text then
            self.TextLabel:SetText(self:NameReplacementFunction(tostring(triggerArgs.Trigger.Text or triggerArgs.Trigger.New_Text), eventArgs.Source or "", eventArgs))
        end
    end
end

function ValueBar:Clear()
    self:SetValues(0, 0)
end


function ValueBar:AdjustBars()

    if self.showDuration then
        self.DurationLabel:SetText(StringifyDuration(self.CurrentValue))
        if self.CurrentValue <= 0 then
            self.DurationLabel:SetVisible(false)
        else
            self.DurationLabel:SetVisible(true)
        end
    end

   local currentWidth = self.CurrentValue / self.MaxValue

    if self.vertical then
        currentWidth = currentWidth * self.barHeight
    else         
        currentWidth = currentWidth * self.barWidth
    end

    local partPerBar = self.MaxValue / self.parts
    local bars = self.CurrentValue/partPerBar
    local fullBars = math.floor(bars)
    local partialBar = bars - fullBars

	-- From left to right
    -- [[
    if self.barAlignment == 1 then
        for i=1,self.parts do
            if (self.parts - i)>fullBars then
                self.barPartTable[i].MainBar:SetSize(0, self.fullHeight)
                self.barPartTable[i].MainBar:SetLeft(self.borderSize)
            elseif (self.parts-i)==fullBars then
                local partialSize = self.fullWidth * partialBar
                self.barPartTable[i].MainBar:SetSize(partialSize, self.fullHeight)
                self.barPartTable[i].MainBar:SetLeft(self.borderSize + math.ceil(self.fullWidth - partialSize))
            else
                self.barPartTable[i].MainBar:SetSize(self.fullWidth, self.fullHeight)
                self.barPartTable[i].MainBar:SetLeft(self.borderSize)
            end
        end

        --[[
        local newWidth = math.ceil(currentWidth)

		if self.vertical then
			self.MainBar:SetSize(self.barWidth, newWidth)
			self.MainBar:SetTop(math.ceil( (self.barHeight - currentWidth) / 2))
		else
			self.MainBar:SetSize(newWidth, self.barHeight)
			self.MainBar:SetLeft(math.ceil( (self.width - currentWidth) / 2))
		end
        --]]
	-- Middle
    elseif self.barAlignment == 2 and self.parts == 1 then
        self.barPartTable[1].MainBar:SetSize(self.fullWidth * partialBar, self.fullHeight)
        self.barPartTable[1].MainBar:SetLeft(self.borderSize + self.fullWidth * (1 - partialBar) / 2)


        --[[
        if self.vertical then
            self.MainBar:SetSize(self.barWidth, math.ceil(currentWidth))
            self.MainBar:SetTop(self.barHeight - math.ceil(currentWidth))
        else
            self.MainBar:SetSize(math.ceil(currentWidth), self.barHeight)
            self.MainBar:SetLeft(self.barWidth - math.ceil(currentWidth))
        end
        --]]
	-- From right to left
    else
                -- [[
        for i=1,self.parts do
            if i<=fullBars then
                self.barPartTable[i].MainBar:SetSize(self.fullWidth, self.fullHeight)
            elseif i-1==fullBars then
                self.barPartTable[i].MainBar:SetSize(self.fullWidth * partialBar, self.fullHeight)
            else
                self.barPartTable[i].MainBar:SetSize(0, self.fullHeight)
            end
        end
    end
    --]]
end

function ValueBar:Unload()

    if self.updateCallback then if self.updateCallback then RemoveCallback(Updater, "ExecuteUpdate", self.updateCallback) end end
    self.updateCallback = nil
    self.TextWindow:SetVisible(false)
    self.TextWindow:SetParent(nil)
    self:SetParent(nil)
end