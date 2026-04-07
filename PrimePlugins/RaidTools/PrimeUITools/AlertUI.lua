AlertPrimeUI = class(PrimeUIBaseUIElement)
function AlertPrimeUI:Constructor(parent, data)
    PrimeUIBaseUIElement.Constructor(self, parent, data)

    self.PrimeUIObject = parent
    self.height = data.Height
    self.imageScale = data.Icon_Scale or 1
    self.borderSize = data.BorderSize
    self.scale = data.Scale

    self:SetParent(parent)
    --self:SetPosition(x, y)
    self:SetSize((data.Width  * self.scale + 2 * self.borderSize), (self.height  * self.scale + 2 * self.borderSize))
    self:SetMouseVisible(false)
    self:SetBackColor(self:ColourTupleToTurbineColour(data.BorderColour))
    self:SetVisible(false)

    self.outlineColour = self:ColourTupleToTurbineColour(data.Outline_Colour)  

    self.decimalThreshold = data.Decimal_Threshold

    self.innerbar = Turbine.UI.Label()
    self.innerbar:SetParent(self)
    self.innerbar:SetPosition(self.borderSize + self.height, self.borderSize)
    self.innerbar:SetMouseVisible(false)
    --self.innerbar:SetBlendMode(Turbine.UI.BlendMode.AlphaBlend)
    self.innerbar:SetBackColor(self:ColourTupleToTurbineColour(data.BackgroundColour))
    self.innerbar:SetForeColor(self:ColourTupleToTurbineColour(data.Font_Colour))
    self.innerbar:SetOutlineColor(self.outlineColour)
    self.innerbar:SetFontStyle(Turbine.UI.FontStyle.Outline)
    self.innerbar:SetMarkupEnabled(true)
    self.innerbar:SetFont(Turbine.UI.Lotro.Font[data.Font])
    self.innerbar:SetTextAlignment(Turbine.UI.ContentAlignment[data.TextAlignment])
    self.innerbar:SetText(data.Text)
    self.innerbar:SetSize(data.Width * self.scale - self.height, self.height * self.scale)

    self.durationLabel = Turbine.UI.Label()
    self.durationLabel:SetParent(self)
    self.durationLabel:SetPosition(self.borderSize, self.borderSize)
    self.durationLabel:SetSize(self.height, self.height)
    self.durationLabel:SetMouseVisible(false)
    self.durationLabel:SetMultiline(false)
    --self.durationLabel:SetBlendMode(Turbine.UI.BlendMode.AlphaBlend)
    self.durationLabel:SetFontStyle(Turbine.UI.FontStyle.Outline)
    self.durationLabel:SetOutlineColor(self.outlineColour)
    self.durationLabel:SetForeColor(self:ColourTupleToTurbineColour(data.Font_Colour))
    self.durationLabel:SetFont(Turbine.UI.Lotro.Font[data.Duration_Font])
    self.durationLabel:SetTextAlignment(Turbine.UI.ContentAlignment[data.DurationTextAlignment])
    self.durationLabel:SetVisible(data.Show_Duration)

    self.duration = 0


    self.ExecuteUpdate = function(delta)
        self.duration = self.duration - delta

        if self.duration < 1 then
            self:SetOpacity(self.duration + 0.3)
        end

        self.durationLabel:SetStretchMode(nil)
        self.durationLabel:SetStretchMode(1)
        if self.duration > self.decimalThreshold then
            self.durationLabel:SetText(string.format("%i", self.duration))
        else
            self.durationLabel:SetText(string.format("%.1f", self.duration))
        end

        if self.duration <= 0 then
            self:SetVisible(false)
            if self.callback then RemoveCallback(Updater, "ExecuteUpdate", self.callback) end
            self.callback = nil
            if self.callbackFunction then
                self.callbackFunction()
            end
        end
    end

end

function AlertPrimeUI:SetAlert(time, text, icon, callbackFunction)
    self:SetVisible(true)
    self.innerbar:SetText(text)
    self:SetOpacity(1)
    self.duration = time
    self.callbackFunction = callbackFunction
    if icon then
        self.durationLabel:SetBackground(BackgroundHandler:GetBackground(tonumber(icon) or icon))
        self.durationLabel:SetStretchMode(2)
        self.durationLabel:SetStretchMode(1)
        self.durationLabel:SetSize(self.height *  self.imageScale, self.height *  self.imageScale)
    else
        self.durationLabel:SetStretchMode(nil)
        self.durationLabel:SetSize(self.height, self.height)
        self.durationLabel:SetBackground("")
    end
    if self.duration < self.decimalThreshold then
        self.durationLabel:SetText(string.format("%i", self.duration))
    else
        self.durationLabel:SetText(string.format("%.1f", self.duration))
    end

    if not(self.callback) then self.callback = AddCallback(Updater, "ExecuteUpdate", self.ExecuteUpdate) end
end

function AlertPrimeUI:Unload()
    self.durationLabel:SetParent(nil)
    self.innerbar:SetParent(nil)
    self:SetVisible(false)
    local controlList = self:GetControls()
    for i = 1, controlList:GetCount() do
        controlList:RemoveAt(1)
    end
    self:SetParent(nil)
end

function AlertPrimeUI:Initialise()
    
end

function AlertPrimeUI:InternalTriggerFunction(value, args)
    local duration = 0
    local icon = nil
    if value.Trigger.Timer == nil then
        if value.Trigger.Countdown == true then
            duration = args.Trigger_Time or 0
        else
            duration = value.Trigger.Countdown or 0
        end


        if value.Trigger.Icon == true then
            icon = args.Icon or args.IconValue or nil
        else
            icon = value.Trigger.Icon or nil
        end
    elseif value.Trigger.Timer == true then
        if value.Trigger.Special_Trigger then
            duration = args.Trigger_Time or 0
        else
            duration = value.Trigger.Timer_Duration or 0
        end

        if value.Trigger.Show_Icon == true then
            if value.Trigger.Use_Icon_From_Effect then
                icon = args.Icon or args.IconValue or nil
            else
                icon = value.Trigger.Icon or nil
            end
        end
    end

    self:SetAlert(duration or 0, self:ReplaceTokens(value.Trigger.Text or "", args, 0), icon or nil, value.Trigger["Event_Keyword"] and function() self.PrimeUIObject:FireTrigger(value["Event_Keyword"]) end or nil)
end

-----------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------

AlertGroupPrimeUI = class(Turbine.UI.Window)
function AlertGroupPrimeUI:Constructor(parent, x, y, width, height, borderSize, scale, borderColour, backgroundColour, alertBackgroundColour, alertBorderColour, fontColour, font, alignment, durationFont, showDuration, durationAlignment, decimalThreshold, outlineColour, alertHeight, alertBorderSize, reverseFill)
    Turbine.UI.Window.Constructor(self)
    self.width = width
    self.alertHeight = alertHeight

    self:SetParent(parent)
    self:SetPosition(x, y)
    self:SetSize((self.width + 2 * borderSize) * scale, (height + 2 * borderSize) * scale)
    self:SetMouseVisible(false)
    self:SetBackColor(borderColour)
    self:SetVisible(true)

    self.outlineColour = outlineColour
    self.decimalThreshold = decimalThreshold

    self.backgroundColour = backgroundColour
    self.fontColour = fontColour
    self.font = font 
    self.alignment = alignment
    self.durationFont = durationFont 
    self.showDuration = showDuration
    self.durationAlignment = durationAlignment
    self.decimalThreshold = decimalThreshold
    self.outlineColour = outlineColour
    self.alertBackgroundColour = alertBackgroundColour
    self.alertBorderColour = alertBorderColour
    self.alertBorderSize = alertBorderSize

    self.alertContainer = Turbine.UI.ListBox()
    self.alertContainer:SetParent(self)
    self.alertContainer:SetSize(self.width * scale, height * scale)
    self.alertContainer:SetPosition(borderSize, borderSize)
    --container:SetBackColor(GoldColor)
    self.alertContainer:SetReverseFill(reverseFill)
    self.alertContainer:SetMouseVisible(false)
    self.alertContainer:SetVisible(true)

    self.alerts = {}
    self.deleteList = {}
    self.deleteBool = false

    self.ExecuteUpdate = function(delta)
        for i = 1, self.alertContainer:GetItemCount() do
            local alert = self.alertContainer:GetItem(i)

            if alert:UpdateAlert(delta) then
                self.deleteList[alert] = true
                self.deleteBool = true
            end
        end

        if self.deleteBool then
            for key, _ in pairs(self.deleteList) do
                self.alertContainer:RemoveItem(key)
                self.deleteList[key] = nil
            end
            self.deleteList = {}
            self.deleteBool = false

            if self.alertContainer:GetItemCount() == 0 then
                if self.updateCallback then RemoveCallback(Updater, "ExecuteUpdate", self.updateCallback) end
                self.updateCallback = nil
            end
        end


    end
end

function AlertGroupPrimeUI:AddAlert(icon, duration, text, showIcon, ID, callbackFunction)
    if not(self.startMode and self.startValue or not(self.startMode)) then return end
    self.alertContainer:AddItem(AlertGroupAlert(self.width, self.alertHeight, ID, self.alertBackgroundColour, self.alertBorderColour, self.outlineColour, self.font, self.fontColour, self.durationFont, icon, text, duration, self.decimalThreshold, self.durationAlignment, self.alignment, self.alertBorderSize, showIcon, callbackFunction))
    self.alertContainer:Sort(function(object1, object2)
        return object1:GetDuration() < object2:GetDuration()
    end)
    if not(self.updateCallback) then self.updateCallback = AddCallback(Updater, "ExecuteUpdate", self.ExecuteUpdate) end
end

function AlertGroupPrimeUI:HasID(ID)
    for i = 1, self.alertContainer:GetItemCount() do
        if self.alertContainer:GetItem(i).ID == ID then
            return true
        end
    end

    return false
end

function AlertGroupPrimeUI:OverrideID(ID)
    for i = 1, self.alertContainer:GetItemCount() do
        if self.alertContainer:GetItem(i).ID == ID then
            local alert = self.alertContainer:GetItem(i)

            self.deleteList[alert] = true
            self.deleteBool = true
        end
    end
end


function AlertGroupPrimeUI:Unload()
    self:SetVisible(false)
    local controlList = self:GetControls()
    for i = 1, controlList:GetCount() do
        controlList:RemoveAt(1)
    end
end

function AlertGroupPrimeUI:SetupStartmode(value)
    self.startMode = value
end

function AlertGroupPrimeUI:ToggleStartValue(value)
    self.startValue = value
end

function AlertGroupPrimeUI:Clear()
    for i = 1, self.alertContainer:GetItemCount() do
        self.alertContainer:GetItem(i):SetVisible(false)
    end
    self.alertContainer:ClearItems()
    self.alerts = {}
    self.deleteList = {}
    if self.updateCallback then RemoveCallback(Updater, "ExecuteUpdate", self.updateCallback) end
    self.updateCallback = nil
end

AlertGroupAlert = class(Turbine.UI.Window)
function AlertGroupAlert:Constructor(width, height, ID, backgroundColour, borderColour, outlineColour, font, fontColour, durationFont, icon, text, duration, decimalThreshold, durationAlignment, textAlignment, borderSize, showIcon, callbackFunction)
    Turbine.UI.Window.Constructor(self)
    self:SetSize(width, height)
    self:SetMouseVisible(false)
    self:SetBackColor(borderColour)
    self:SetVisible(true)

    self.ID = ID
    self.duration = duration
    self.decimalThreshold = decimalThreshold
    self.callbackFunction = callbackFunction

    self.iconLabel = Turbine.UI.Label()
    self.iconLabel:SetParent(self)
    self.iconLabel:SetPosition(borderSize, borderSize)
    self.iconLabel:SetMouseVisible(false)
    --self.innerbar:SetBlendMode(Turbine.UI.BlendMode.AlphaBlend)

    if icon and showIcon then
        self.iconLabel:SetBackground(BackgroundHandler:GetBackground(tonumber(icon) or icon))
        self.iconLabel:SetStretchMode(2)
        self.iconLabel:SetStretchMode(1)
    end

    self.iconLabel:SetSize(height - 2 * borderSize, height - 2 * borderSize)
    self.iconLabel:SetForeColor(fontColour)
    self.iconLabel:SetTextAlignment(durationAlignment)
    self.iconLabel:SetFont(durationFont)
    self.iconLabel:SetOutlineColor(outlineColour)
    self.iconLabel:SetFontStyle(Turbine.UI.FontStyle.Outline)
    self.iconLabel:SetText(self.duration)
    self.iconLabel:SetMouseVisible(false)

    self.textLabel = Turbine.UI.Label()
    self.textLabel:SetParent(self)
    self.textLabel:SetPosition(height + borderSize, borderSize)
    self.textLabel:SetSize(width - height - 2 * borderSize, height - 2 * borderSize)
    self.textLabel:SetMouseVisible(false)
    --self.durationLabel:SetBlendMode(Turbine.UI.BlendMode.AlphaBlend)
    self.textLabel:SetTextAlignment(textAlignment)
    self.textLabel:SetForeColor(fontColour)
    self.textLabel:SetBackColor(backgroundColour)
    self.textLabel:SetFont(font)
    self.textLabel:SetOutlineColor(outlineColour)
    self.textLabel:SetFontStyle(Turbine.UI.FontStyle.Outline)
    self.textLabel:SetMarkupEnabled(true)
    self.textLabel:SetText(text)
    self.textLabel:SetStretchMode(1)
    self.textLabel:SetMouseVisible(false)
end

function AlertGroupAlert:GetDuration()
    return self.duration
end

function AlertGroupAlert:UpdateAlert(delta)
    self.duration = self.duration - delta
    if self.duration <= 0 then 
        self:SetVisible(false)
        if self.callbackFunction then
            self.callbackFunction()
            self.callbackFunction = nil
        end
        return true
    end

    self.iconLabel:SetStretchMode(nil)
    
    if self.duration < self.decimalThreshold then
        self.iconLabel:SetText(string.format("%.1f", self.duration))
    else
        self.iconLabel:SetText(string.format("%d", self.duration))
    end

    self.iconLabel:SetStretchMode(1)

    if self.duration < 1 then
        self:SetOpacity(self.duration + 0.3)
    end

end