ClassTimerLabel = class(Turbine.UI.Window)
function ClassTimerLabel:Constructor(parent, x, y, base, normal, baseIcon, visible, reverse, duration, normalOpacity, usageOpacity, hide, shade, text, scale, name, selfDelete, textAlignment, StackTextAlignment, highlight, timerFont, stackFont, fontTimeColour, fontStackColour, borderSize, borderColour, highlightColour, highlightSize, stackXOffset, stackYOffset, durationXOffset, durationYOffset, wiggleLowerBound, wiggleUpperBound, alwaysWiggle, labelTable)
    Turbine.UI.Window.Constructor(self)

    self.parent = parent
    self.base = base
    self.normal = normal
    self.reverse = reverse
    self.normalOpacity = normalOpacity
    self.usageOpacity = usageOpacity
    self.hide = hide
    self.shade = shade
    self.text = text
    self.delete = selfDelete
    self.name = name
    self.textAlignment = textAlignment
    self.StackTextAlignment = StackTextAlignment
    self.timerFont = timerFont
    self.stackFont = stackFont
    self.fontTimeColour = fontTimeColour
    self.fontStackColour = fontStackColour
    self.borderSize = borderSize or 1
    self.borderColour = borderColour or Turbine.UI.Color(0,0,0)

    self.stackXOffset = stackXOffset or 0
    self.stackYOffset = stackYOffset or 0
    self.durationXOffset = durationXOffset or 0
    self.durationYOffset = durationYOffset or 0

    self.wiggleLowerBound = wiggleLowerBound or 0
    self.wiggleUpperBound = wiggleUpperBound or 0
    self.wiggleValue = 0

    self.alwaysWiggle = alwaysWiggle

    self.deltaMoveX = 0
    self.deltaMoveY = 0

    if labelTable then
        self.labelText = labelTable.AlteredText or labelTable.Text
        self.labelTextAlignment = labelTable.TextAlignment
        self.labelFont = labelTable.Font
        self.useLabel = true
    end

    if not(self.timerFont) then self.timerFont = Turbine.UI.Lotro.Font.FixedSys15 end
    if not(self.stackFont) then self.stackFont = Turbine.UI.Lotro.Font.FixedSys15 end
    if not(self.fontTimeColour) then self.fontTimeColour = Turbine.UI.Color(1,1,1) end
    if not(self.fontStackColour) then self.fontStackColour = Turbine.UI.Color(1,1,1) end

    if not(self.textAlignment) then
        self.textAlignment = Turbine.UI.ContentAlignment.MiddleCenter
    end

    if not(self.StackTextAlignment) then
        self.StackTextAlignment = Turbine.UI.ContentAlignment.TopRight
    end

    self.scale = scale
    if not(self.scale) then
        self.scale = 1
    end

    self:SetParent(parent)
    self:SetPosition(x, y)
    self:SetSize(self.normal * self.scale + 2 * self.borderSize, self.normal * self.scale + 2 * self.borderSize)
    self:SetVisible(visible)
    self:SetOpacity(normalOpacity)
    self:SetMouseVisible(false)
    self:SetBackColor(self.borderColour)

    self.currentNumber = -1
    self.currentPercentage = 0



    self.baseImageID = 0x41007E35

    self.IconLabel = Turbine.UI.Window()
    self.IconLabel:SetParent(self)
    self.IconLabel:SetSize(self.normal, self.normal)
    self.IconLabel:SetPosition(self.borderSize, self.borderSize)
    self.IconLabel:SetStretchMode(1)
    self.IconLabel:SetBackground(BackgroundHandler:GetBackground(tonumber(baseIcon) or baseIcon))
    self.IconLabel:SetSize((self.normal) * self.scale, (self.normal) * self.scale)
    self.IconLabel:SetMouseVisible(false)

    -- Add timer overlay
    self.highlight = highlight
    if self.highlight then
        self.highlightFrame = HighlightFrame3(self, self.borderSize, self.borderSize, self.normal * self.scale, self.normal * self.scale, highlightColour, highlightSize)
        --self.highlightFrame:Toggle(true)
    end

    if name then
        self.stackWindow = Turbine.UI.Window()
        self.stackWindow:SetParent(self)
        self.stackWindow:SetVisible(true)
        self.stackWindow:SetMouseVisible(false)
        self.stackWindow:SetPosition((self.stackXOffset or 0), (self.stackYOffset or 0))
        self.stackWindow:SetSize(self.normal * self.scale + 2 * self.borderSize, self.normal * self.scale + 2 * self.borderSize)

        self.stackLabel = Turbine.UI.Label()
        self.stackLabel:SetParent(self.stackWindow)
        self.stackLabel:SetSize(self.normal * self.scale + 2 * self.borderSize, self.normal * self.scale + 2 * self.borderSize)
        self.stackLabel:SetTextAlignment(self.StackTextAlignment)
        --self.stackLabel:SetFont(Turbine.UI.Lotro.Font.TrajanProBold16)
        self.stackLabel:SetFont(self.stackFont)
        self.stackLabel:SetOutlineColor(Turbine.UI.Color(0,0,0))
        self.stackLabel:SetFontStyle(Turbine.UI.FontStyle.Outline)
        self.stackLabel:SetForeColor(self.fontStackColour)
        self.stackLabel:SetMouseVisible(false)
        self.stackLabel:SetStretchMode(1)
        local uncolouredName = name
        if string.find(uncolouredName, "<rgb") then
            uncolouredName = string.gsub(uncolouredName, "<rgb=#......>(.*)</rgb>(.*)", "%1%2")
        end
        self.stackLabel:SetText(string.match(uncolouredName, "%d+"))
    end

    if self.shade then
        self.elapsedOverlay = Turbine.UI.Control()
        self.elapsedOverlay:SetStretchMode( 1 )
        self.elapsedOverlay:SetMouseVisible( false )
        --self.elapsedOverlay:SetZOrder( 99 )
        self.elapsedOverlay:SetBackColor( Turbine.UI.Color( 1, 0, 0, 0 ) )
        self.elapsedOverlay:SetBackColorBlendMode( Turbine.UI.BlendMode.Overlay )
        self.elapsedOverlay:SetParent( self )
        self.elapsedOverlay:SetPosition(-1, -1)
        self.elapsedOverlay:SetSize(self.normal * self.scale  + 2 * self.borderSize, self.normal * self.scale + 2 * self.borderSize)
        self.elapsedOverlay:SetMouseVisible(false)
    end
    
    if self.text then

        self.textWindow = Turbine.UI.Window()
        self.textWindow:SetParent(self)
        self.textWindow:SetVisible(true)
        self.textWindow:SetMouseVisible(false)
        self.textWindow:SetPosition((self.durationXOffset or 0), (self.durationYOffset or 0))
        self.textWindow:SetSize(self.normal * self.scale + 2 * self.borderSize, self.normal * self.scale + 2 * self.borderSize)

        self.textLabel = Turbine.UI.Label()
        self.textLabel:SetParent(self.textWindow)
        self.textLabel:SetSize(self.normal * self.scale  + 2 * self.borderSize, self.normal * self.scale + 2 * self.borderSize)
        self.textLabel:SetTextAlignment(self.textAlignment)
        --self.textLabel:SetFont(Turbine.UI.Lotro.Font.TrajanProBold16)
        self.textLabel:SetFont(self.timerFont)
        self.textLabel:SetOutlineColor(Turbine.UI.Color(0,0,0))
        self.textLabel:SetForeColor(self.fontTimeColour)
        self.textLabel:SetFontStyle(Turbine.UI.FontStyle.Outline)
        self.textLabel:SetMouseVisible(false)
    end

    if self.useLabel then
        self.extraTextLabel = Turbine.UI.Label()
        self.extraTextLabel:SetParent(self)
        self.extraTextLabel:SetSize(self.normal * self.scale, self.normal * self.scale)
        self.extraTextLabel:SetTextAlignment(Turbine.UI.ContentAlignment[self.labelTextAlignment])
        self.extraTextLabel:SetFont(Turbine.UI.Lotro.Font[self.labelFont])
        self.extraTextLabel:SetOutlineColor(Turbine.UI.Color(0,0,0))
        self.extraTextLabel:SetForeColor(self.fontTimeColour)
        self.extraTextLabel:SetFontStyle(Turbine.UI.FontStyle.Outline)
        self.extraTextLabel:SetMouseVisible(false)
        self.extraTextLabel:SetText(self.labelText)

        self.VisibleChanged = function()
            self.extraTextLabel:SetStretchMode(nil)
            self.extraTextLabel:SetVisible(self:IsVisible())
            if self:IsVisible() then
                self.extraTextLabel:SetStretchMode(1)
            end
        end
    end

    self.startTime = Turbine.Engine.GetGameTime()
    self.duration = 0
end

function ClassTimerLabel:SetTimer(timer, maxTimer)
    if not(timer) then return end
    if timer > 99999 then self.textLabel:SetVisible(false) else self.textLabel:SetVisible(true) end
    if maxTimer then
        self.overlaydDuration = maxTimer
        self.startTime = Turbine.Engine.GetGameTime() - (maxTimer - timer)
    else
        self.overlaydDuration = timer
        self.startTime = Turbine.Engine.GetGameTime()
    end
    self.duration = timer
    self:SetOpacity(self.usageOpacity)
end

function ClassTimerLabel:ExecuteUpdate(delta)

    self.duration = self.duration - delta
    if self.duration < 0 then 
        self:SetOpacity(self.normalOpacity)
        if self.hide then self:SetVisible(false) end 

        if self.text then
            self.textLabel:SetText("")
        end

        if self.delete and self.name then self.parent:RemoveLabel(self.name) end
        return true
    end

    if self.shade then

        local percentComplete = math.ceil(60 * (Turbine.Engine.GetGameTime() - self.startTime) / self.overlaydDuration)
        if self.reverse then
            percentComplete = 60 - percentComplete
        end

        if self.currentPercentage ~= percentComplete then 

            self.currentPercentage = percentComplete

            local imageId = self.baseImageID + self.currentPercentage            

            self.elapsedOverlay:SetStretchMode(3)
            self.elapsedOverlay:SetSize(32, 32)
            self.elapsedOverlay:SetBackground(BackgroundHandler:GetBackground(imageId))
            self.elapsedOverlay:SetStretchMode(1)
            self.elapsedOverlay:SetSize(self.normal + 2 * self.scale, self.normal + 2 * self.scale)
        end
    end

    if self.move then
        local newX = delta * self.deltaMoveX
        local newY = delta * self.deltaMoveY

        self.originalX = self.originalX + newX
        self.originalY = self.originalY + newY

        self:SetPosition(self.originalX, self.originalY)

        if Turbine.Engine.GetGameTime() - self.startMove > 0.5 then
            self.move = false
        end
    end

    if self.alwaysWiggle or (self.duration >= self.wiggleLowerBound and self.duration <= self.wiggleUpperBound) then
        --local rotation = math.sin(self.wiggleValue * 8)*22.5
        local rotation = math.sin(Turbine.Engine.GetGameTime() * 8)*22.5
        self:SetRotation({x=0,y=0,z=rotation})
        self.IconLabel:SetRotation({x=0,y=0,z=rotation})
        self.wiggleValue = self.wiggleValue + delta
    else
        self.IconLabel:SetRotation({x=0,y=0,z=0})
    end
    


    local newNumber = math.round(self.duration)
    if newNumber == self.currentNumber then return end

    self.currentNumber = newNumber

    if self.text then
        self.textLabel:SetStretchMode(nil)
        self.textLabel:SetStretchMode(1)
        self.textLabel:SetText(self.currentNumber)
    end
end

    --[[
    local lol = math.abs(math.sin(Turbine.Engine.GetGameTime())) + 1
    self:SetSize(self.normal * self.scale * lol + 2 * self.borderSize, self.normal * self.scale * lol + 2 * self.borderSize)
    self.IconLabel:SetSize(self.normal * self.scale * lol, self.normal * self.scale * lol)
    self.textWindow:SetSize(self.normal * self.scale * lol, self.normal * self.scale * lol)
    self.stackWindow:SetSize(self.normal * self.scale * lol, self.normal * self.scale * lol)
    self.textLabel:SetSize(self.normal * self.scale * lol, self.normal * self.scale * lol)
    self.stackLabel:SetSize(self.normal * self.scale * lol, self.normal * self.scale * lol) 
    --]]

    
function ClassTimerLabel:MoveLabelFancy(newX, newY)
    if self.move then
        self:SetPosition(self.targetX, self.targetY)
    end

    self.targetX = newX
    self.targetY = newY

    self.startMove = Turbine.Engine.GetGameTime()

    --ChatOutput(newX .. " - " .. self:GetLeft())

    self.originalX = self:GetLeft()
    self.originalY = self:GetTop()

    --if self.targetX == self.originalX and self.targetY == self.originalY then return end

    local targetX = self.targetX - self.originalX
    local targetY = self.targetY - self.originalY

    self.deltaMoveX = targetX / 0.5
    self.deltaMoveY =  targetY / 0.5

    self.move = true
end

function ClassTimerLabel:ToggleVisible(value)
    self:SetVisible(value)
    self.IconLabel:SetVisible(value)
    if self.highlight then
        self.highlightFrame:Toggle(value)
    end
end

function ClassTimerLabel:Unload()
    self.IconLabel:SetStretchMode(nil)
    self.IconLabel:SetSize(0,0)
    self.IconLabel:SetParent(nil)
    
    if self.textLabel then 
        self.textLabel:SetStretchMode(nil)
        self.textLabel:SetSize(0,0)
        self.textLabel:SetParent(nil) 
    end

    if self.extraTextLabel then 
        self.extraTextLabel:SetStretchMode(nil)
        self.extraTextLabel:SetSize(0,0)
        self.extraTextLabel:SetParent(nil) 
    end

    if self.stackLabel then 
        self.stackLabel:SetStretchMode(nil)
        self.stackLabel:SetSize(0,0)
        self.stackLabel:SetParent(nil) 
    end

    if self.stackLabel then self.stackLabel:SetParent(nil) end

    if self.elapsedOverlay then 
        self.elapsedOverlay:SetStretchMode(nil)
        self.elapsedOverlay:SetSize(0,0)
        self.elapsedOverlay:SetParent(nil) 
    end

    if self.highlightFrame then self.highlightFrame:Unload() end
    self:SetParent(nil)
end

function ClassTimerLabel:AddBackground(icon)
    self.IconLabel:SetStretchMode(nil)
    self.IconLabel:SetSize(self.base, self.base)
    self.IconLabel:SetStretchMode(1)
    self.IconLabel:SetBackground(BackgroundHandler:GetBackground(tonumber(icon) or icon))
    self.IconLabel:SetSize((self.normal - 2 * self.borderSize) * self.scale, (self.normal - 2 * self.borderSize) * self.scale)
end

function ClassTimerLabel:GetRemainingTime()
    return self.duration
end