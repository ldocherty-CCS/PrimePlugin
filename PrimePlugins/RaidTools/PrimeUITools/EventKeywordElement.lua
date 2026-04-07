EventKeyword = class(PrimeUIBaseUIElement)
function EventKeyword:Constructor(parent, data)
    PrimeUIBaseUIElement.Constructor(self, parent, data)

    self.Active = true

    self.PrimeUIObject = parent

    self.DelayItems = {}
    self.TriggerDisabledTime = {}

    self.AllTriggerDisabledTime = Turbine.Engine.GetGameTime()

    self.UpdateFunction = function(delta)
        for key, value in pairs(self.DelayItems) do
            self.DelayItems[key].timer = self.DelayItems[key].timer - delta
            if self.DelayItems[key].timer <= 0 then
                if not self.Active then return end
                for keyword in string.gmatch(self.DelayItems[key]["value"]["Event"], "([^,]+)") do
                    parent:FireTrigger(keyword, self.DelayItems[key]["args"] or {})
                end
                self.DelayItems[key] = nil
    
                if Tablelength(self.DelayItems) == 0 then
                    if self.updateCallback then
                        RemoveCallback(Updater, "ExecuteUpdate", self.updateCallback)
                        self.updateCallback = nil
                    end
                end
            end
        end
    end
end

function EventKeyword:Initialise()
    
end

function EventKeyword:CancelDelayedEvents()
    if self.updateCallback then
        RemoveCallback(Updater, "ExecuteUpdate", self.updateCallback)
        self.updateCallback = nil
    end
    self.DelayItems = {}
end

function EventKeyword:InternalEventKeywordTriggerFunction(value, args, triggerIndex)
    if not self.Active then return end
    if self.AllTriggerDisabledTime > Turbine.Engine.GetGameTime() then return end
    if triggerIndex > -1 and self.TriggerDisabledTime[triggerIndex] and self.TriggerDisabledTime[triggerIndex] > Turbine.Engine.GetGameTime() then return end
    if triggerIndex > -1 and value.Disable_Trigger then self.TriggerDisabledTime[triggerIndex] = Turbine.Engine.GetGameTime() + (value.Disable_Trigger_Time or 0) end
    if value.Disable_All_Trigger then self.AllTriggerDisabledTime = Turbine.Engine.GetGameTime() + (value.Disable_All_Trigger_Time or 0) end

    if value.Cancel_Delayed_Events then
        self:CancelDelayedEvents()
    end
    
    if value.Use_Delay then
        for _, delay in pairs(string.split(tostring(value.Delay_Timer), ';')) do
            local delayNumber =  tonumber(delay)
            if delayNumber then
                table.insert(self.DelayItems, {["value"] = value, ["args"] = args, ["timer"] = delayNumber})

                if not self.updateCallback then
                    self.updateCallback = AddCallback(Updater, "ExecuteUpdate", self.UpdateFunction)
                end
            end
        end
    else
        for keyword in string.gmatch(value["Event"], "([^,]+)") do
            self.PrimeUIObject:FireTrigger(keyword, args or {})
        end
    end
end

function EventKeyword:InternalTriggerFunction(value, args, triggerIndex)
    self:InternalEventKeywordTriggerFunction(value.Trigger, args, value.Trigger_ID)
end

function EventKeyword:Unload()
    self:CancelDelayedEvents()

    PrimeUIBaseElement.Unload(self)
end
