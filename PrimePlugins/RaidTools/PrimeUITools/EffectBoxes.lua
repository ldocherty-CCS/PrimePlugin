PrimeUIEffectBox = class(Turbine.UI.Control)
function PrimeUIEffectBox:Constructor(effect, data)
    Turbine.UI.Control.Constructor(self)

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

    self.size = data.Effect_Size
    self.scale = data.Scale
    self.spacing = data.Spacing
    self.borderSize = data.BorderSize

    self:SetSize(self.size, self.size)

    self.text = data.Show_Duration

    self.name = effect:GetName()

    self.applicationTime = Turbine.Engine.GetGameTime()
    self.visibitilityThreshold = data.Visibility_Threshold or 999999

    self.duration = effect:GetDuration() - (Turbine.Engine.GetGameTime() - effect:GetStartTime())    

    self.borderControl = Turbine.UI.Control()
    self.borderControl:SetParent(self)
    self.borderControl:SetPosition(self.spacing, self.spacing)
    self.borderControl:SetSize(self.scale * (self.size - self.spacing), self.scale * (self.size - self.spacing))
    self.borderControl:SetMouseVisible(false)
    self.borderControl:SetVisible(true)
    self.borderControl:SetBackColorBlendMode(Turbine.UI.BlendMode.AlphaBlend)
    self.borderControl:SetBackColor(data.BorderColour)

    self.innerControl = Turbine.UI.Control()
    self.innerControl:SetParent(self.borderControl)
    self.innerControl:SetPosition(self.borderSize, self.borderSize)
    self.innerControl:SetSize(self.scale * (self.size - self.spacing - self.borderSize), self.scale * (self.size - self.spacing - self.borderSize))
    self.innerControl:SetMouseVisible(false)
    self.innerControl:SetVisible(true)

    if data.Simple then
        self.simpleIconLabel = Turbine.UI.Control()
        self.simpleIconLabel:SetParent(self.innerControl)
        self.simpleIconLabel:SetBackground(effect:GetIcon())
        self.simpleIconLabel:SetStretchMode(2)
        self.simpleIconLabel:SetStretchMode(1)
        self.simpleIconLabel:SetPosition(2, 2)
        self.simpleIconLabel:SetSize(self.innerControl:GetWidth() - 4, self.innerControl:GetHeight() - 4)
    else
        self.iconLabel = Turbine.UI.Lotro.EffectDisplay()
        self.iconLabel:SetEffect(effect)
        self.iconLabel:SetParent(self.innerControl)
        self.iconLabel:SetPosition(self.borderSize, self.borderSize)
        self.iconLabel:SetSize(self.innerControl:GetWidth(), self.innerControl:GetHeight())
        self.iconLabel:SetMouseVisible(false)
        self.iconLabel:SetVisible(true)
    end

    self.CountDownLabel = Turbine.UI.Label()
    self.CountDownLabel:SetParent(self.innerControl)
    self.CountDownLabel:SetSize(self.innerControl:GetWidth(), self.innerControl:GetHeight())
    self.CountDownLabel:SetMouseVisible(false)
    self.CountDownLabel:SetVisible(true)
    self.CountDownLabel:SetStretchMode(1)
    self.CountDownLabel:SetTextAlignment(data.Effect_Duration_TextAlignment)
    self.CountDownLabel:SetFont(data.Effect_Duration_Font)
    self.CountDownLabel:SetFontStyle(Turbine.UI.FontStyle.Outline)
    self.CountDownLabel:SetOutlineColor(Turbine.UI.Color(0, 0, 0))
    self.CountDownLabel:SetMultiline(false)
    self.CountDownLabel:SetZOrder(100)

    if data.Show_Stack then
        self.StackLabel = Turbine.UI.Label()
        self.StackLabel:SetParent(self.innerControl)
        self.StackLabel:SetSize(self.innerControl:GetWidth(), self.innerControl:GetHeight())
        self.StackLabel:SetMouseVisible(false)
        self.StackLabel:SetVisible(true)
        self.StackLabel:SetStretchMode(1)
        self.StackLabel:SetTextAlignment(data.Effect_Stack_TextAlignment)
        self.StackLabel:SetFont(data.Effect_Stack_Font)
        self.StackLabel:SetFontStyle(Turbine.UI.FontStyle.Outline)
        self.StackLabel:SetOutlineColor(Turbine.UI.Color(0, 0, 0))
        self.StackLabel:SetMultiline(false)
        self.StackLabel:SetZOrder(100)
        self.StackLabel:SetText(string.match(effect:GetName(), "%d+"))
    end

    self.lastDuration = math.ceil(self.duration)

    self:SetSize(self.size * self.scale, self.size * self.scale)

    self.ExecuteUpdate = function(delta)
        if self.duration > 999999 then return end
        self.duration = self.duration - delta
    
        if self.text then
    
            self.CountDownLabel:SetStretchMode(nil)
            self.CountDownLabel:SetStretchMode(1)
    
            if self.duration > 3600 then
                self.CountDownLabel:SetText(string.format("%dh", self.duration / 3600))
            elseif self.duration > 120 then
                self.CountDownLabel:SetText(string.format("%dm",self.duration / 60))
            elseif self.duration > 5 then
                self.CountDownLabel:SetText(string.format("%d", self.duration))
            elseif self.duration >= 0 then
                self.CountDownLabel:SetText(string.format("%.1f", self.duration))
            elseif self.duration < 0 then
                self.CountDownLabel:SetText("")
                self.UpdateEvent(self, self.TimerEnded, {["State"] = "stopped"})
                self:SetVisible(false)
                if self.updateCallback then RemoveCallback(Updater, "ExecuteUpdate", self.updateCallback) end
            end
    
            self.CountDownLabel:SetVisible(self.visibitilityThreshold > self.duration)
        end
    end
    
    if self.text then
        if not(self.updateCallback) then self.updateCallback = AddCallback(Updater, "ExecuteUpdate", self.ExecuteUpdate) end
    end
end

function PrimeUIEffectBox:ExecuteUpdate(delta)

end

function PrimeUIEffectBox:GetValue()
    return self.duration
end

function PrimeUIEffectBox:GetName()
    return self.name
end

function PrimeUIEffectBox:GetApplicationTime()
    return self.applicationTime
end

function PrimeUIEffectBox:Unload()
    if self.updateCallback then RemoveCallback(Updater, "ExecuteUpdate", self.updateCallback) end
    self.updateCallback = nil
    --self:SetVisible(false)

    self.CountDownLabel:SetStretchMode(nil)
    self.CountDownLabel:SetSize(0, 0)
    self.CountDownLabel:SetParent(nil)

    if self.stackLabel then
        self.stackLabel:SetStretchMode(nil)
        self.stackLabel:SetSize(0, 0)
        self.stackLabel:SetParent(nil)
    end

    if self.iconLabel then
        self.iconLabel:SetStretchMode(nil)
        self.iconLabel:SetSize(0, 0)
        self.iconLabel:SetEffect(nil)
        self.iconLabel:SetParent(nil)
    end

    if self.simpleIconLabel then
        self.simpleIconLabel:SetStretchMode(nil)
        self.simpleIconLabel:SetSize(0, 0)
        self.simpleIconLabel:SetParent(nil)
    end


    self.borderControl:SetParent(nil)
    self.CountDownLabel:SetParent(nil)

    local controlList = self:GetControls()
    for i = 1, controlList:GetCount() do
        controlList:RemoveAt(1)
    end
end