TimerIcon2 = class(PrimeUIBaseUIElement)
function TimerIcon2:Constructor(parent, x, y, data, callbackFunction)
    PrimeUIBaseUIElement.Constructor(self, parent, data)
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

    --self.layoutTable.Inactive_Opacity = data.Inactive_Opacity
	--self.layoutTable.Overall_Opacity = data.Overall_Opacity or 1
	--self.layoutTable.Override_Opacity = data.Override_Opacity
	--self.layoutTable.Duration_Opacity = data.Duration_Opacity or data.Count_Opacity
	--self.layoutTable.Text_Opacity = data.Text_Opacity or 1
	--self.layoutTable.Icon_Opacity = data.Icon_Opacity
	--self.layoutTable.Border_Opacity = data.Border_Opacity or 1
    self.ElementName = "TimerIcon2"
    
    self.iconSize = 32
    self.scale = data.Scale or 1
    self.borderSize = data.BorderSize or data.Border_Size or 0
    self.offOpacity = data.Override_Opacity and data.Opacity or  data.Inactive_Opacity or data.Opacity or 1
    self.iconOpacity = data.Override_Opacity and data.Opacity or  data.Icon_Opacity or 1
    self.durationOpacity = data.Override_Opacity and data.Opacity or  data.Duration_Opacity or 1
    self.textOpacity = data.Override_Opacity and data.Opacity or  data.Text_Opacity or 1
    self.opacity = data.Override_Opacity and data.Opacity or  data.Opacity or 1

    self.always_Visible = data.Always_Visible
    self.iconID = data.Icon
    self.Width = data.Label_Width or data.Width or self.iconSize
    self.Height = data.Label_Height or data.Height or self.iconSize

    self.textOffsetX = data.Text_Offset_X or 0
    self.textOffsetY = data.Text_Offset_Y or 0

    self.timerFont = Turbine.UI.Lotro.Font[data.Timer_Font] or Turbine.UI.Lotro.Font.FixedSys15
    self.textFont = Turbine.UI.Lotro.Font[data.Text_Font] or Turbine.UI.Lotro.Font.FixedSys15
    self.fontTimeColour = self:ColourTupleToTurbineColour(data.Timer_Font_Colour) or Turbine.UI.Color(1,1,1)
    self.fonttextColour = self:ColourTupleToTurbineColour(data.Text_Font_Colour) or Turbine.UI.Color(1,1,1)

    self.borderColour = self:ColourTupleToTurbineColour(data.BorderColour or data.Border_Colour) or Turbine.UI.Color.Black
    self.backgroundColour = self:ColourTupleToTurbineColour(data.Background_Colour) or Turbine.UI.Color(0,1,1,1)
    self.shade = data.Shadow_timer
    self.reverse = data.Increasing_Shadow

    self.stackAlignment = Turbine.UI.ContentAlignment[data.Stack_Alignment] or Turbine.UI.ContentAlignment.TopCenter
    self.stackFont = Turbine.UI.Lotro.Font[data.Stack_Font] or Turbine.UI.Lotro.Font.FixedSys15

    self.Alignment = data.Alignment
    self.UIWidth = parent and parent.width or data.Width or 32
    self.X = data.X
    self.Y = data.Y
    self.Advanced = parent and parent.groupMode or false

    self.skipHandlePositioning = data.Skip_Handle_Positioning or false
    --self.resetScaling = data.Reset_Scaling or false

    self.Invisible_While_Timer_Active = data.Invisible_While_Timer_Active
    self.Invisible_While_Timer_Inactive = data.Invisible_While_Timer_Inactive

    self.durationAlignment = Turbine.UI.ContentAlignment[data.Timer_Alignment]
    self.textAlignment = Turbine.UI.ContentAlignment[data.Text_Alignment]
    self.duration = 0
    self.maxDuration = 0
    self.scaleStep = 1
    self.scaleChange = false
    self.callbackFunction = callbackFunction

    self.text = data.Text

    self.showDuration = data.Show_Duration

    self.playerName = Turbine.Gameplay.LocalPlayer.GetInstance():GetName()

    self.x = x
    self.y = y

    if parent then
        self:SetParent(parent)
    end
    self:SetSize(self.Width + 2 * self.borderSize, self.Height + 2 * self.borderSize)
    self:SetVisible(not(self.Invisible_While_Timer_Inactive))
    --self:SetVisible(true)
    self:SetOpacity(self.offOpacity)
    self:SetMouseVisible(false)
    self:SetBackColor(self.borderColour)
    self:SetOpacity(self.opacity)
    --self:SetBackColor(Turbine.UI.Color.Black)

    self.backgroundColorControl = Turbine.UI.Control()
    self.backgroundColorControl:SetParent(self)
    self.backgroundColorControl:SetVisible(true)
    self.backgroundColorControl:SetPosition(self.borderSize, self.borderSize)
    self.backgroundColorControl:SetSize(self.Width, self.Height)
    self.backgroundColorControl:SetBackColor(self.backgroundColour)

    self.nameFunction = function(text, name, args)
        return ReplaceTokens(string.gsub(text, "<name>", NameHandlerObject:GetName(name, true, "TimerIcon", "")), args or {})
    end

    self.IconLabel = Turbine.UI.Window()
    self.IconLabel:SetParent(self)
    self.IconLabel:SetVisible(true)
    self.IconLabel:SetPosition(self.borderSize, self.borderSize)
    self.IconLabel:SetOpacity(self.iconOpacity)
    self.IconLabel:SetSize(self.Width, self.Height)
    self.IconLabel:SetBackground(tonumber(self.iconID) or self.iconID)
    

    self.IconLabel:SetMouseVisible(false)

    self.currentNumber = -1
    self.currentPercentage = 0

    self.baseImageID = 0x41007E35

    -- Add timer overlay
    --self.highlight = highlight
    --if self.highlight then
    --    self.highlightFrame = HighlightFrame3(self, self.borderSize, self.borderSize, self.normal * self.scale, self.normal * self.scale, highlightColour, highlightSize)
    --    --self.highlightFrame:Toggle(true)
    --end

    if self.shade then
        self.elapsedOverlay = Turbine.UI.Window()
        self.elapsedOverlay:SetStretchMode( 1 )
        self.elapsedOverlay:SetMouseVisible( false )
        --self.elapsedOverlay:SetZOrder( 99 )
        self.elapsedOverlay:SetBackColor( Turbine.UI.Color( 1, 0, 0, 0 ) )
        self.elapsedOverlay:SetBackColorBlendMode( Turbine.UI.BlendMode.Overlay )
        self.elapsedOverlay:SetParent( self )
        self.elapsedOverlay:SetPosition(-1, -1)
        self.elapsedOverlay:SetSize(self.Width * self.scale  + 2 * self.borderSize, self.Height * self.scale + 2 * self.borderSize)
        self.elapsedOverlay:SetMouseVisible(false)
    end

    self.durationLabel = Turbine.UI.Label()
    self.durationLabel:SetParent(self)
    self.durationLabel:SetSize(self.Width * self.scale + 2 * self.borderSize, self.Height * self.scale + 2 * self.borderSize)
    self.durationLabel:SetTextAlignment(self.durationAlignment)
    self.durationLabel:SetFont(self.timerFont)
    self.durationLabel:SetOutlineColor(Turbine.UI.Color(0,0,0))
    self.durationLabel:SetFontStyle(Turbine.UI.FontStyle.Outline)
    self.durationLabel:SetForeColor(self.fontTimeColour)
    self.durationLabel:SetMouseVisible(false)
    self.durationLabel:SetVisible(self.showDuration)
    self.durationLabel:SetMultiline(false)
    self.durationLabel:SetOpacity(self.durationOpacity)

    self.stackLabel = Turbine.UI.Label()
    self.stackLabel:SetParent(self)
    self.stackLabel:SetSize(self.Width * self.scale + 2 * self.borderSize, self.Height * self.scale + 2 * self.borderSize)
    self.stackLabel:SetTextAlignment(self.stackAlignment)
    self.stackLabel:SetFont(self.stackFont)
    self.stackLabel:SetOutlineColor(Turbine.UI.Color(0,0,0))
    self.stackLabel:SetFontStyle(Turbine.UI.FontStyle.Outline)
    self.stackLabel:SetForeColor(self.fonttextColour)
    self.stackLabel:SetMouseVisible(false)
    self.stackLabel:SetOpacity(self.textOpacity)

    self.textWindow = Turbine.UI.Window()
    self.textWindow:SetParent(self)
    self.textWindow:SetSize(self.Width * self.scale + 2 * self.borderSize, self.Height * self.scale + 2 * self.borderSize)
    self.textWindow:SetPosition(self.textOffsetX, self.textOffsetY)
    self.textWindow:SetVisible(true)
    self.textWindow:SetMouseVisible(false)


    self.textLabel = Turbine.UI.Label()
    self.textLabel:SetParent(self.textWindow)
    self.textLabel:SetSize(self.Width * self.scale + 2 * self.borderSize, self.Height * self.scale + 2 * self.borderSize)
    self.textLabel:SetTextAlignment(self.textAlignment)
    self.textLabel:SetFont(self.textFont)
    self.textLabel:SetOutlineColor(Turbine.UI.Color(0,0,0))
    self.textLabel:SetFontStyle(Turbine.UI.FontStyle.Outline)
    self.textLabel:SetForeColor(self.fonttextColour)
    self.textLabel:SetMouseVisible(false)
    self.textLabel:SetText(self.nameFunction(self.text or "", self.playerName, {}))
    self.textLabel:SetOpacity(self.textOpacity)

    self.startTime = Turbine.Engine.GetGameTime()
    self.duration = 0

    self:HandlePosition()

    self.ExecuteUpdate = function(delta)
        local needsSizing = false
        self.duration = self.duration - delta

        if self.shade then
            if self.duration > 0 then
                local percentComplete = math.ceil(60 * (self.duration / self.maxDuration))
                if self.reverse then
                    percentComplete = 60 - percentComplete
                end
        
                if self.currentPercentage ~= percentComplete then 
        
                    self.currentPercentage = percentComplete
        
                    local imageId = self.baseImageID + self.currentPercentage            
        
                    self.elapsedOverlay:SetBackground(BackgroundHandler:GetBackground(imageId))

                    needsSizing = true
                end
            else
                self.elapsedOverlay:SetVisible(false)
            end
        end

        if self.duration < 0 then 
            self:StopTimer(false)
            
            self.UpdateEvent(self, self.TimerEnded, {["State"] = "stopped"})
        end

        if self.scaleChange then
            self.scale = self.scale + self.scaleStep * delta

            if self.scaleDecreasing then
                if self.scale <= self.scaleGoal then
                    self.scaleChange = false
                end
            else
                if self.scale >= self.scaleGoal then
                    self.scaleChange = false
                end
            end

            self:HandlePosition()
            needsSizing = true
        end

        if self.opacityChange then
            local opacity = self:GetOpacity() + self.opacityStep * delta

            if self.opacityDecreasing then
                if opacity <= self.opacityGoal then
                    self.opacityChange = false
                end
            else
                if opacity>= self.opacityGoal then
                    self.opacityChange = false
                end
            end

            self:SetOpacity(opacity)
        end
    
        if needsSizing then
            self:ApplySizing()
        end

        if self.rotate and self.duration > 0  then
            self:SetVisible(true)
            
            local newRotation = self:GetRotation().z + self.rotationPerSecond * delta
            self:SetRotation({x=0,y=0,z=newRotation} )
            self.IconLabel:SetRotation({x=0,y=0,z=newRotation} )
            if self.shade then
                self.elapsedOverlay:SetRotation({x=0,y=0,z=newRotation})
            end
        end
        
        if self.wiggle and self.duration > 0 then
            self:SetVisible(true)
            local rotation = math.sin(Turbine.Engine.GetGameTime() * 8)*22.5
            self:SetRotation({x=0,y=0,z=rotation})
            self.IconLabel:SetRotation({x=0,y=0,z=rotation} )

            if self.shade then
                self.elapsedOverlay:SetRotation({x=0,y=0,z=rotation})
            end
        end

        local newNumber = math.round(self.duration)
        if newNumber == self.currentNumber then return end
    
        self.currentNumber = newNumber
    
        if self.durationLabel then
            self.durationLabel:SetStretchMode(nil)
            self.durationLabel:SetStretchMode(1)
            if self.updateCallback then
                if self.currentNumber < 9999999 then
                    self.durationLabel:SetText(self.currentNumber)
                else
                    self.durationLabel:SetText("")
                end
            end
        end

        if self.duration < 0 then 
            self:SetVisible(not(self.Invisible_While_Timer_Inactive))
        end
    end
end

function TimerIcon2:StopTimer(removed)
    if self.wiggle or self.rotate then
        self:SetVisible(true)
        self:SetRotation({x=0,y=0,z=0})
        self.IconLabel:SetRotation({x=0,y=0,z=0} )
    end    
    self:SetVisible(not(self.Invisible_While_Timer_Inactive))
    if self.durationLabel then
        self.durationLabel:SetStretchMode(nil)
        self.durationLabel:SetStretchMode(1)
        self.durationLabel:SetText("")
    end

    if self.elapsedOverlay then
        self.elapsedOverlay:SetVisible(false)
    end

    if self.updateCallback then
        RemoveCallback(Updater, "ExecuteUpdate", self.updateCallback)
        self.updateCallback = nil
    end
    if self.callbackFunction and not removed then
        self.callbackFunction()
    end
    self:SetOpacity(self.offOpacity)
    self.IconLabel:SetOpacity(self.offOpacity)
end


function TimerIcon2:Initialise()
    self:HandlePosition()
    self:ApplySizing()
end

function TimerIcon2:ApplySizing()
    self:SetSize((self.Width) * self.scale + 2 * self.borderSize, (self.Height) * self.scale + 2 * self.borderSize)

    self.durationLabel:SetStretchMode(nil)
    self.durationLabel:SetStretchMode(1)
    self.durationLabel:SetSize(self.Width * self.scale + 2 * self.borderSize, self.Height * self.scale + 2 * self.borderSize)

    self.stackLabel:SetStretchMode(nil)
    self.stackLabel:SetStretchMode(1)
    self.stackLabel:SetSize(self.Width * self.scale + 2 * self.borderSize, self.Height * self.scale + 2 * self.borderSize)
    
    self.IconLabel:SetStretchMode(nil)
    self.IconLabel:SetSize(self.Width, self.Height)
    self.IconLabel:SetStretchMode(1)
    self.IconLabel:SetSize((self.Width) * self.scale, (self.Height) * self.scale)

    self.textLabel:SetStretchMode(nil)
    self.textLabel:SetSize(self.Width * self.scale + 2 * self.borderSize, self.Height * self.scale + 2 * self.borderSize)
    self.textLabel:SetStretchMode(1)

    if self.elapsedOverlay then
        self.elapsedOverlay:SetVisible(true)
        self.elapsedOverlay:SetStretchMode(nil)
        self.elapsedOverlay:SetSize(32, 32)
        self.elapsedOverlay:SetStretchMode(1)
        self.elapsedOverlay:SetSize((self.Width * self.scale + 2 * self.borderSize) , (self.Height * self.scale + 2 * self.borderSize))
    end
end

-- Move this up
function TimerIcon2:HandlePosition()
    if self.skipHandlePositioning then return end
    local rightOffset = 0
    if self.Advanced then
        self.x = self.X
        self.y = self.Y
    else
        self.x = self:HandleAlignment(self.Width + 2 * self.borderSize)
    end
    local x = self.x - (((self.Width + 2 * self.borderSize) * self.scale) - (self.Height + 2 * self.borderSize)) / 2 + (self.offsetX or 0)
    local y = self.y + (self.offsetY or 0) -- (((self.Width + 2 * self.borderSize) * self.scale) - (self.Height + 2 * self.borderSize)) / 2
    self:SetPosition(x, y)
end

function TimerIcon2:HandleAlignment(width)
    if self.Alignment == "Middle" then
        return (self.UIWidth - width) / 2
    elseif self.Alignment == "Right" then
        return self.UIWidth - width
    else
        return 0 
    end
end

function TimerIcon2:ToggleVisible(value)
    self:SetVisible(value)
    self.IconLabel:SetVisible(value)
    if self.highlight then
        self.highlightFrame:Toggle(value)
    end
end

function TimerIcon2:Trigger(triggerInfo, args)
    --if true then return end

    --self:SetSize((self.Width + 2 * self.borderSize) * self.scale, (self.Height + 2 * self.borderSize) * self.scale)
    if triggerInfo.Remove_Timer then
        self:StopTimer(true)
    end

    if triggerInfo.Timer then
        --self:SetOpacity(1)
        --self.IconLabel:SetOpacity(1)
        if triggerInfo and triggerInfo.Tier and triggerInfo.Tier ~= "nil" or args and args.Tier and args.Tier ~= "nil" then
            self.stackLabel:SetStretchMode(nil)
            self.stackLabel:SetStretchMode(1)
            self.stackLabel:SetText(triggerInfo and triggerInfo.Tier or args and args.Tier or "")
        end

        if triggerInfo.Add then
            local duration = triggerInfo.Timer_Duration or 0
            self.duration = self.duration + duration 
            self.maxDuration = self.maxDuration + duration 
        elseif triggerInfo.Special_Trigger then
            if args.Trigger_Time_Elapsed and args.Timer_Duration then
			    args.Timer_Duration = args.Timer_Duration - args.Trigger_Time_Elapsed
		    end
            self.duration = args and args.Trigger_Time or args and args.Duration or triggerInfo.Timer_Duration or 0
            self.maxDuration = args and args.Trigger_Max_Time or args and args.Trigger_Time or args and args.Duration or args and args.Trigger_Time or triggerInfo.Timer_Duration or 0
        else
            self.duration = triggerInfo.Timer_Duration or 0
            self.maxDuration = triggerInfo.Timer_Duration or 0
        end

        self:SetVisible(not(self.Invisible_While_Timer_Active))
        if not self.updateCallback then
            self.updateCallback = AddCallback(Updater, "ExecuteUpdate", self.ExecuteUpdate)
        end

        if args.SpecialEffectsTrigger and args.RemoveTrigger then
            self:StopTimer(true)
        end
    end

    if triggerInfo.Change_Scale then
        self.scale = triggerInfo.Change_Scale_Number

        self:ApplySizing()
    end

    if triggerInfo.Change_Scale_Duration then
        self.scaleStep = (triggerInfo.Change_Scale_Number_End - triggerInfo.Change_Scale_Number_Start) / self.duration

        self.scale = triggerInfo.Change_Scale_Number_Start 
        self.scaleChange = true

        self.scaleGoal = triggerInfo.Change_Scale_Number_End 

        self.scaleDecreasing = triggerInfo.Change_Scale_Number_Start > triggerInfo.Change_Scale_Number_End

        self:ApplySizing()
        self:HandlePosition()
    end

    if triggerInfo.Set_Opacity then
        self:SetOpacity(tonumber(triggerInfo.Set_Opacity_Number) or 1)
    end

    if triggerInfo.Change_Opacity then
        self:SetOpacity(tonumber(triggerInfo.Start_Opacity) or 1)

        self.opacityStep = (triggerInfo.End_Opacity - triggerInfo.Start_Opacity) / self.duration
        self.opacityChange = true
        self.opacityDecreasing = triggerInfo.Start_Opacity > triggerInfo.End_Opacity

        self.opacityGoal = triggerInfo.End_Opacity
    end

    if triggerInfo.Change_Text then
        self.textLabel:SetText(self.nameFunction(tostring(triggerInfo.New_Text or triggerInfo.Text) or "", self.playerName, triggerInfo or  args))
    end

    if triggerInfo.Rotate then
        self.rotationPerSecond = triggerInfo.Rotation_Per_Second
        self.rotate = true
    end

    if triggerInfo.Wiggle then
        self.wiggle = triggerInfo.Start_Wiggle

        if triggerInfo.End_Wiggle then
            self.wiggle = false
            self:SetVisible(true)
            self:SetRotation({x=0,y=0,z=0})
        end
    end

    if triggerInfo.Change_Icon or triggerInfo.Icon then
        if triggerInfo.Use_Icon_From_Effect then
            self.iconID = triggerInfo.IconValue
        else
            self.iconID = triggerInfo.Icon
        end

        if tonumber(self.iconID) ~= nil then
            self.IconLabel:SetBackground(tonumber(self.iconID) or self.iconID)
        end
    end

	if triggerInfo.Pause_Timer then
		self:PauseTimer()
	end

	if triggerInfo.Restart_Timer then
		self:RestartTimer()
	end

	if triggerInfo.Substract then
        self.duration = self.duration - triggerInfo.Timer_Duration 
        self.maxDuration = self.maxDuration - triggerInfo.Timer_Duration 
	end

    if triggerInfo.Use_Highlight then
        if not self.highlightFrame then
            self.highlightFrame = ClassSpecificTools.HighlightFrame3(self, self.borderSize, self.borderSize, self.Width * self.scale + 2 * self.borderSize, self.Height * self.scale + 2 * self.borderSize, highlightColour, highlightSize)
        end

        self.highlightFrame:ToggleHighlight(triggerInfo.Highlight_Value)
    end

    --[[
	if triggerInfo.Use_Highlight then
		self.highlightNumber = args.Highlight_Value
		self.highlightWhenOff = args.Highlight_Active_While_Off
	else
		self.highlightNumber = -1
		self.highlightWhenOff = false
	end
    --]]
end

function TimerIcon2:Clear()
    self:StopTimer(true)
end

function TimerIcon2:PauseTimer()
    if self.updateCallback then
        RemoveCallback(Updater, "ExecuteUpdate", self.updateCallback)
        self.updateCallback = nil
    end
end

function TimerIcon2:RestartTimer()
    if not self.updateCallback then
        self.updateCallback = AddCallback(Updater, "ExecuteUpdate", self.ExecuteUpdate)
    end
end

function TimerIcon2:GetDuration()
    return self.duration
end

function TimerIcon2:GetRemainingTime()
    return self:GetDuration()
end

function TimerIcon2:GetMaxDuration()
    return self.maxDuration
end

function TimerIcon2:GetText()
    return tostring(self.textLabel:GetText())
end

function TimerIcon2:SetIcon()

end

function TimerIcon2:Unload()
    if self.updateCallback then
        RemoveCallback(Updater, "ExecuteUpdate", self.updateCallback)
        self.updateCallback = nil
    end
    if self.elapsedOverlay then
        self.elapsedOverlay:SetStretchMode(nil)
        self.elapsedOverlay:SetSize(0,0)
        self.elapsedOverlay:SetParent(nil)
    end

    if self.highlightFrame then
        self.highlightFrame:Unload()
    end

    self.IconLabel:SetStretchMode(nil)
    self.IconLabel:SetSize(0,0)
    self.IconLabel:SetParent(nil)

    self.durationLabel:SetStretchMode(nil)
    self.durationLabel:SetSize(0,0)
    self.durationLabel:SetParent(nil)

    self.stackLabel:SetStretchMode(nil)
    self.stackLabel:SetSize(0,0)
    self.stackLabel:SetParent(nil)

    self.textLabel:SetStretchMode(nil)
    self.textLabel:SetSize(0,0)
    self.textLabel:SetParent(nil)

    self:SetVisible(false)
    self:SetStretchMode(nil)
    self:SetParent(nil)
    local controlList = self:GetControls()
    for i = 1, controlList:GetCount() do
        controlList:RemoveAt(1)
    end
end
