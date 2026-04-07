GroupUI = abstract_class(PrimeUIBaseUIElement)
function GroupUI:Constructor(parent, data)
    PrimeUIBaseUIElement.Constructor(self, parent, data)

    self.itemID = 0
    self.timerID = 0

    self.parent = parent

    self.width = data.Width or 100
    self.height = data.Height or 100
    self.x = 0--data.X
    self.y = 0--data.Y
    self.timerDirection = data.Timer_Stack_Direction
    self.sortOrder = data.Timer_Sorting

    Turbine.UI.Window.Constructor(self)
    self:SetParent(parent)
    self:SetSize(self.width, self.height)
    self:SetPosition(self.x, self.y)
    self:SetMouseVisible(false)
    self:SetVisible(true)
    --self:SetBackColor(Turbine.UI.Color.Red)

    self.timers = {}
	self.staticTimers = {}
    self.staticSortOrder = {}
	self.specialTriggers = {}

    self.layoutTable = {}
	-- overall settings
	self.layoutTable.Width = data.Timer_Width or 200
	self.layoutTable.Height = data.Timer_Height or 20
	self.layoutTable.Overall_Opacity = data.Overall_Opacity or 1
	self.layoutTable.Override_Opacity = data.Override_Opacity
	self.layoutTable.Increasing = data.Increasing
	self.layoutTable.Use_Warning = data.Use_Warning
	self.layoutTable.Warning_Colour = data.Warning_Colour or Turbine.UI.Color.Crimson
	self.layoutTable.Warning_Threshold = data.Warning_Threshold
	self.layoutTable.Background_Colour = data.Background_Colour
	self.layoutTable.Inactive_Opacity = data.Inactive_Opacity
	self.layoutTable.Highlight_Size = data.Highlight_Size


	-- message settings
	self.layoutTable.Text = data.Text
	self.layoutTable.Original_Text = data.Original_Text
	self.layoutTable.Font = data.Font or Turbine.UI.Lotro.Font.FixedSys15
	self.layoutTable.Font_Colour = data.Font_Colour or Turbine.UI.Color.White
	self.layoutTable.Font_Outline = data.Font_Outline or Turbine.UI.FontStyle.Outline
	self.layoutTable.Font_Outline_Colour = data.Font_Outline_Colour or Turbine.UI.Color.Black
	self.layoutTable.MutliLine = data.MutliLine or false
	self.layoutTable.Text_Opacity = data.Text_Opacity or 1
	self.layoutTable.Text_Alignment = data.Text_Alignment or Turbine.UI.ContentAlignment.MiddleLeft

	-- duration settings
	self.layoutTable.Show_Duration = data.Show_Duration or data.Show_Count
	self.layoutTable.Duration_Font = data.Duration_Font or data.Count_Font or Turbine.UI.Lotro.Font.FixedSys15
	self.layoutTable.Duration_Font_Colour = data.Duration_Font_Colour or data.Count_Font_Colour or Turbine.UI.Color.White
	self.layoutTable.Duration_Font_Outline = data.Duration_Font_Outline or data.Count_Font_Outline or Turbine.UI.FontStyle.Outline
	self.layoutTable.Duration_Font_Outline_Colour = data.Duration_Font_Outline_Colour or data.Count_Font_Outline_Colour or Turbine.UI.Color.Black
	self.layoutTable.Duration_Opacity = data.Duration_Opacity or data.Count_Opacity
	self.layoutTable.Duration_Alignment = data.Duration_Alignment or data.Count_Alignment

	-- icon settings
	self.layoutTable.Icon = data.Icon
	self.layoutTable.Icon_Opacity = data.Icon_Opacity

	-- border settings
	self.layoutTable.Border_Size = data.Border_Size or 0
	self.layoutTable.BorderSize = data.Border_Size or 0
	self.layoutTable.Border_Colour = data.Border_Colour or Turbine.UI.Color.Black
	self.layoutTable.Border_Opacity = data.Border_Opacity or 1

    self.sortOrder = data.Timer_Sorting

    if data.Timer_Sort_Override then
        self.sortMethod = function(a, b) 
            if a.Sort_Order_Override == b.Sort_Order_Override then
                return a.itemID > b.itemID
            else
                return a.Sort_Order_Override < b.Sort_Order_Override
            end
            
        end
    elseif self.sortOrder == "Alphabetical" then
        self.sortMethod = function(a, b) 
            if a:GetText() == b:GetText() then
                return a.itemID < b.itemID
            else
                return a:GetText() < b:GetText()
            end
            
        end
    elseif self.sortOrder == "Alphabetical Reverse" then
        self.sortMethod = function(a, b) 
            if a:GetText() == b:GetText() then
                return a.itemID < b.itemID
            else
                return a:GetText() > b:GetText()
            end
        end
    elseif self.sortOrder == "Low to High (Remaining duration)" then
        self.sortMethod = function(a, b) 
            if a:GetRemainingTime() == b:GetRemainingTime() then
                return a.itemID < b.itemID
            else
                return a:GetRemainingTime() < b:GetRemainingTime()
            end
        end
    elseif self.sortOrder == "High to Low (Max duration)" then
        self.sortMethod = function(a, b) 
            if a:GetMaxDuration() == b:GetMaxDuration() then
                return a.itemID < b.itemID
            else
                return a:GetMaxDuration() > b:GetMaxDuration()
            end
        end
    elseif self.sortOrder == "Low to High (Max duration)" then
        self.sortMethod = function(a, b) 
            if a:GetMaxDuration() == b:GetMaxDuration() then
                return a.itemID < b.itemID
            else
                return a:GetMaxDuration() < b:GetMaxDuration()
            end
        end
    else -- High to Low (Remaining duration)
        self.sortMethod = function(a, b) 
            if a:GetRemainingTime() == b:GetRemainingTime() then
                return a.itemID < b.itemID
            else
                return a:GetRemainingTime() > b:GetRemainingTime()
            end
        end
    end
end

-- Returning true means the we can create a timer according to the unique constraints
function GroupUI:UniqueCheck(code, args)
	if self.timers[code] then
		if args.Unique then
			return not (tablelength(self.timers[code]) > 0)
		else

			local newTimerText =  args.Unique_By_Text and self:TextReplacementFunction(args.Text, args) or ""
			for key, value in pairs(self.timers[code]) do
			
				if args.Unique_By_Text and newTimerText == value.Timer:GetText() then
					return false
				end
	
				if args.Unique_By_Trigger and args.Trigger_Type == value.Trigger_Type then
					return false
				end

				if args.Unique_By_Source and args.Source == value.Source then
					return false
				end

				if args.Unique_By_Target and args.Target == value.Target then
					return false
				end
			end
			return true
		end
	else
		return true
	end
end

function GroupUI:OverrideCheck(code, args)
	if self.timers[code] then
		if self.timers[code] then
			if args.Override then
				local id_list = {}
				for key, value in pairs(self.timers[code]) do
					id_list[key] = true
				end
				return id_list
			else
	
				local newTimerText =  args.Override_By_Text and self:TextReplacementFunction(args.Text, args) or ""
				local id_list = {}
				for key, value in pairs(self.timers[code]) do
				
					if args.Override_By_Text and newTimerText == value.Timer:GetText() then
						id_list[key] = true
					end
		
					if args.Override_By_Trigger and args.Trigger_Type == value.Trigger_Type then
						id_list[key] = true
					end
	
					if args.Override_By_Source and args.Source == value.Source then
						id_list[key] = true
					end

					if args.Override_By_Target and args.Target == value.Target then
						id_list[key] = true
					end
				end
				return id_list
			end
		else
			return {}
		end
	end

	return {}
end

function GroupUI:TextReplacementFunction(text, args)
	return ReplaceTokens(string.gsub(text or "", "<name>", NameHandlerObject:GetName(args.Name or "", true, "TimerGroup2", "") or ""), args or {})
end

function GroupUI:ResetTimer(code, id, args)
	if self.timers[code] and self.timers[code][id] then
		local timer = self.timers[code][id].Timer

		timer:Reset(args, args.Base_Text, args.Timer_Icon)
	end
end

function GroupUI:RemoveTimer(code, id)
	if self.timers[code] and self.timers[code][id] then
		local timer = self.timers[code][id].Timer

        self:RemoveObjectFromUI(timer)

		timer:Unload()

		self.timers[code][id] = nil

		self:HandleSort()
	end
end

function GroupUI:Create_Static_Timer(code, timerData)
	if not self.timers[code] then self.timers[code] = {} end
	timerData.Always_Visible = true
	self:CreateTimer(code, {}, timerData)
	self.staticTimers[code] = true
	self:HandleSort()
end

function GroupUI:CreateTimerObject(timerData, layoutTable)
	
end

function GroupUI:InternalTriggerFunction(triggerInfo, eventArgs)
    if not triggerInfo or tablelength(triggerInfo) == 0 then return end
    if not eventArgs or tablelength(eventArgs) == 0 then return end

	local combinedArgs = {}
    for key, value in pairs(eventArgs) do
        combinedArgs[key] = value
    end

	for key, value in pairs(triggerInfo.Trigger) do
        combinedArgs[key] = value
    end

    if combinedArgs.Special_Trigger and combinedArgs.Trigger_Time then
        combinedArgs.Timer_Duration = combinedArgs.Trigger_Time
	else
		if combinedArgs.Trigger_Time_Elapsed and combinedArgs.Timer_Duration then
			combinedArgs.Timer_Duration = combinedArgs.Timer_Duration - combinedArgs.Trigger_Time_Elapsed
		end
		combinedArgs.Trigger_Max_Time = combinedArgs.Timer_Duration
    end

    self:Trigger(triggerInfo.Timer_Code, combinedArgs, triggerInfo.Timer)
end

function GroupUI:Trigger(code, args, timerData)
	if not self.timers[code] then self.timers[code] = {} end

	local sameCodeTimers = self.timers[code]
	local hasSameCodeTimers = tablelength(sameCodeTimers) > 0

	args.Static = timerData.Always_Visible

	-- Timer - start een timer
	if args.Timer or args.Counter then

		local no_uniques_encountered = self:UniqueCheck(code, args)
		if no_uniques_encountered then

			-- Als er een timer al bestaat die overschreven moet worden
			local override_timer_id = self:OverrideCheck(code, args)

			if not timerData.Always_Visible and tablelength(override_timer_id) > 0 then
				if timerData.Apply_Max_Timer_Instances_To_Override then

					if tablelength(override_timer_id) + 1 > (timerData.Max_Timer_Instances or 99999) then
						local timersToBeDeleted = tablelength(override_timer_id) - (timerData.Max_Timer_Instances or 99999) - 1
						for key, value in spairs(override_timer_id, function(t, a, b) return self.timers[a].Timer.itemID < self.timers[b].Timer.itemID end) do
							self:RemoveTimer(key, self.timers[key].Timer.itemID)

							if timersToBeDeleted <= 0 then 
								break
							end
						end
					end
				else
					for key, value in pairs(override_timer_id) do
						self:RemoveTimer(code, key)
					end
				end
			end

			if self.staticTimers[code] or (args.Add or args.Substract) and hasSameCodeTimers then
				for key, value in pairs(sameCodeTimers) do
					value.Timer:Trigger(args, timerData)
				end
			else
				if not timerData.Always_Visible and not timerData.Apply_Max_Timer_Instances_To_Override then
					if tablelength(self.timers[code]) + 1 > (timerData.Max_Timer_Instances or 99999) then
						local timersToBeDeleted = tablelength(self.timers[code]) - (timerData.Max_Timer_Instances or 99999) - 1
						for key, value in spairs(self.timers[code], function(t, a, b) return t[a].Timer.itemID < t[b].Timer.itemID end) do
							self:RemoveTimer(code, value.Timer.itemID)

							if timersToBeDeleted <= 0 then 
								break
							end
						end
					end
				end

				if not args.SpecialEffectsTrigger or args.SpecialEffectsTrigger and args.AddedTrigger then
					local timer = self:CreateTimer(code, args, timerData)
					timer:Trigger(args, timerData)
				elseif args.SpecialEffectsTrigger and args.RemoveTrigger then
					if args.TriggerID and self.specialTriggers[code] and self.specialTriggers[code][args.TriggerID] then
						self:RemoveTimer(code, self.specialTriggers[code][args.TriggerID])
					end
				end
			end

			--self:Trigger_Internal(code, args)
		end
	elseif args.Remove_Timer then
		for key, value in pairs(self.timers[code]) do
			self:RemoveTimer(code, key)
		end
	else
		self:Trigger_Internal(code, args, timerData)
	end

	self:HandleSort()
end

function GroupUI:SetTriggers(parent, data)
    local triggers = PrimeUIObjects.PrimeUITriggerFunctions.GetEmptyTriggerTable()

    local timerCode = 0
	for key, value in pairs(data.Timers or data.Labels or data.Counters) do
		for _, trigger in pairs(value.Triggers) do
			if triggers[trigger.Trigger_Type] then
				if not triggers[trigger.Trigger_Type][trigger.Trigger_Key] then triggers[trigger.Trigger_Type][trigger.Trigger_Key] = {} end
				table.insert(triggers[trigger.Trigger_Type][trigger.Trigger_Key], {["Timer_Code"] = timerCode, ["Trigger"] = trigger, ["Timer"] = value})
			end
		end

        if value.Always_Visible then
            self:Create_Static_Timer(timerCode, value)
        end
        
        timerCode = timerCode + 1
	end

    PrimeUIObjects.PrimeUITriggerFunctions.SetTriggers(parent, triggers, function(value, args) self:TriggerFunction(value, args) end)
end

function GroupUI:AddObjectToUI(object)

end

function GroupUI:RemoveObjectFromUI(object)

end

function GroupUI:CreateTimer(code, args, timerData)
	local layoutTable = {}

	if timerData.Use_Timer_Style or timerData.Use_Label_Style then
		self:CreateLayoutTable(timerData, layoutTable)
	end

	local timer = self:CreateTimerObject(timerData, layoutTable)

	self:AddObjectToUI(timer)

	local timerID = self.timerID

	timer.itemID = timerID
	timer.Sort_Order_Override = timerData.Sort_Order_Override
	AddCallback(timer, "TimerEnded", 
	function() 
		if not timerData.Always_Visible then
			self:RemoveTimer(code, timerID)  
		else
			self:ResetTimer(code, timerID, timerData)
		end

		if args.Event_List then
			self:FireTrigger(args)
		end
	end)
    
	self.timers[code][self.timerID] = {["Timer"] = timer, ["Trigger_Type"] = args.trigger_type or "", ["Source"] = args.Source or "", ["Target"] = args.Target or ""}

	if timerData.Always_Visible or layoutTable.Always_Visible then 
		timer.static_timer = true
		self:ResetTimer(code, self.timerID, timerData) 
	end

	if args.TriggerID then
		if not self.specialTriggers[code] then
			self.specialTriggers[code] = {}
		end
		self.specialTriggers[code][args.TriggerID] = timerID
	end

	self.timerID = self.timerID + 1

	return timer
end

function GroupUI:Trigger_Internal(code, args, timerData)
	if self.timers[code] then
		for key, value in pairs(self.timers[code]) do
			if args.unique_by_text and args.text == value.Timer:GetText() or 
			args.unique_by_trigger and args.trigger_type == value.Trigger_Type or 
			not args.unique_by_text and not args.unique_by_trigger then
				value.Timer:Trigger(args, timerData)
			end
		end
	end
end

function GroupUI:FireTrigger(args)
	for event in string.gmatch(args.Event_List, "([^,]+)") do
		self.parent:FireTrigger(event, args or {})
	end
end

function GroupUI:HandleSort()

end

function GroupUI:Clear()
	for key, value in pairs(self.timers) do
		for k, v in pairs(value) do
			v.Timer:Unload()
		end
	end
	self.timers = {}
end

function GroupUI:Unload()
	self.staticTimers = {}

	for key, value in pairs(self.timers) do
		for k, v in pairs(value) do
			v.Timer:Unload()
		end
	end

    PrimeUIBaseElement.Unload(self)
end