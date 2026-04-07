UpdateHandler = class(Turbine.UI.Control)
function UpdateHandler:Constructor()
    Turbine.UI.Control.Constructor(self)
    self:SetWantsUpdates(true)

    assert(Settings ~= nil, "Settings are not loaded")

    self.currentGameTime = Turbine.Engine.GetGameTime()
    self.oldGameTime = Turbine.Engine.GetGameTime()

    self.UpdateDelay = Settings.UpdateDelay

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
    
    --self.window = UpdateHandlerWindow()
    if self.UpdateDelay > 0 then 
        self.Update = function()
            local currentGameTime = Turbine.Engine.GetGameTime()
            if currentGameTime == self.oldGameTime then
                return(true)
            end
            local delta = currentGameTime - self.oldGameTime
    
            if delta < self.UpdateDelay then return end

            self.UpdateEvent(self, self.ExecuteUpdate, delta)
    
            self.oldGameTime = currentGameTime
        end
    else
        self.Update = function()
            self.currentGameTime = Turbine.Engine.GetGameTime()

            self.UpdateEvent(self, self.ExecuteUpdate, self.currentGameTime - self.oldGameTime)
            
            self.oldGameTime = self.currentGameTime

            --self.window:UpdateWindow(self.ExecuteUpdate)
        end
    end
end
 
function UpdateHandler:GetUpdateCount()
    return tablelength(self.ExecuteUpdate)
end

UpdateHandlerWindow = class(Turbine.UI.Window)
function UpdateHandlerWindow:Constructor()
    Turbine.UI.Window.Constructor(self)

    self:SetSize(300, 400)
    self:SetPosition(100, 300)
    self:SetVisible(true)

    self.list = Turbine.UI.ListBox()
    self.list:SetParent(self)
    self.list:SetSize(self:GetWidth() - 10, self:GetHeight())
    self.list:SetBackColor(Turbine.UI.Color.Gray)

    self.scrollBar = Turbine.UI.Lotro.ScrollBar()
    self.scrollBar:SetOrientation(Turbine.UI.Orientation.Vertical)
    self.scrollBar:SetParent(self)
    self.scrollBar:SetPosition(self:GetWidth() - 10, 0)
    self.scrollBar:SetSize(10,  self:GetHeight())
    self.list:SetVerticalScrollBar(self.scrollBar)
end

function UpdateHandlerWindow:UpdateWindow(objectList)
    self.list:ClearItems()

    for k, v in pairs(objectList) do
        local label = Turbine.UI.Label()
        label:SetSize(self:GetWidth() - 10, 20)
        label:SetText(tostring(v))

        ChatOutput(Turbine.Engine.GetCallStack(v))

        self.list:AddItem(label)
    end
end