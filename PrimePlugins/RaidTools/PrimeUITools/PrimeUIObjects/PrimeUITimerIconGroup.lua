function PrimeUI:TimerIconGroupWindow(data, parent)
    local valuebar = TimerIconGroupWindow(data, parent)
    self.lookup[data.NickName or ""] = valuebar
    local x = self:ContentAlignement(data["Alignment"], (data["Width"]))
    local y = self.currentHeight
    if self.groupMode then
        x = data["X"] + self.metaData.Anchor_Advanced_X
        y = data["Y"] + self.metaData.Anchor_Advanced_Y
    end

    valuebar:SetPosition(x, y)

    valuebar.nameFunction = function(text, name, args)
        return ReplaceTokens(string.gsub(text or "", "<name>", NameHandlerObject:GetName(name, true, "PrimeUITimerIconGroup", "") or ""), args or {})
    end

    valuebar.TriggerFunction = function(triggerArgs, eventArgs)
        local layoutTable = {
            Scale = 1,
            BorderSize = data.BorderSize or 0,
            Normal_Opacity  = data.Opacity,
            Always_Visible = false,
            Icon = triggerArgs.Trigger.Icon,
            Time = triggerArgs.Trigger.Time == true and eventArgs.Trigger_Time or triggerArgs.Trigger.Time or 0,
        
            Timer_Font = data.Timer_Font,
            Text_Font = data.Text_Font,
            Timer_Font_Colour = data.Timer_Font_Colour,
            Text_Font_Colour = data.Text_Font_Colour,
        
            Border_Colour = data.BorderColour,
            Shadow_timer = data.Shadow_timer,
            Increasing_Shadow = data.Increasing_Shadow,
        
            Timer_Alignment = data.Timer_Alignment,
            Text_Alignment = data.Text_Alignment,

            Scale = data.Scale,
    
            Invisible_While_Timer_Active = triggerArgs.Trigger.Invisible_While_Active,
            Invisible_While_Timer_Inactive = triggerArgs.Trigger.Invisible_While_Not_Active,
    
            Show_Duration = data.Show_Duration,
            Text = valuebar.nameFunction(triggerArgs.Trigger.Text, self.player:GetName(), self.args[event] or {}),
    
            Variable_Name = triggerArgs.Trigger.Trigger_Key,

            Timer_Sorting = data.Timer_Sorting,

            Sort_Order = triggerArgs.Trigger.Sort_Order or 0,
    
            Alignment = data["Alignment"],
            UIWidth = self.width,
            X = data.X,
            Y = data.Y,
            Width = data.Icon_Width,
            Height = data.Icon_Height,
            Advanced = self.groupMode,
            Skip_Handle_Positioning = true,
            Reset_Scaling = true,
        }

        if data.Static then
            valuebar:StartStaticIcon(triggerArgs.Trigger.Trigger_Key, layoutTable)
        else
            valuebar:StartIcon(triggerArgs.Trigger.Trigger_Key, layoutTable, false)
        end
    end

    local triggers = ConstructTriggerTable(data)

    PrimeUITriggerFunctions.SetTriggers(self, triggers, valuebar.TriggerFunction)
    --PrintTable(triggers)

    if data.Static then
        if tablelength(triggers) > 0 then
            for _, triggerTypeTable in pairs(triggers) do
                for _, triggerTable in pairs(triggerTypeTable) do
                    for k, value in pairs(triggerTable) do
                        local layoutTable = {
                            Scale = 1,
                            BorderSize = data.BorderSize or 0,
                            Normal_Opacity  = data.Opacity,
                            Always_Visible = false,
                            Icon = value.Trigger.Icon,
                            Time = value.Trigger.Time == true and self.args[event] and self.args[event]["Duration"] or value.Trigger.Time or 0,
                        
                            Timer_Font = data.Timer_Font,
                            Text_Font = data.Text_Font,
                            Timer_Font_Colour = data.Timer_Font_Colour,
                            Text_Font_Colour = data.Text_Font_Colour,
                        
                            Border_Colour = data.BorderColour,
                            Shadow_timer = data.Shadow_timer,
                            Increasing_Shadow = data.Increasing_Shadow,
                        
                            Timer_Alignment = data.Timer_Alignment,
                            Text_Alignment = data.Text_Alignment,
                    
                            Invisible_While_Timer_Active = value.Trigger.Invisible_While_Active,
                            Invisible_While_Timer_Inactive = value.Trigger.Invisible_While_Not_Active,
                    
                            Show_Duration = data.Show_Duration,
                            Text = valuebar.nameFunction(value.Trigger.Text, self.player:GetName(), self.args[event] or {}),
                    
                            Variable_Name = value.Trigger.Variable_Name,
        
                            Timer_Sorting = data.Timer_Sorting,
        
                            Scale = data.Scale,
        
                            Sort_Order = value.Trigger.Sort_Order or 0,
                    
                            Alignment = data["Alignment"],
                            UIWidth = self.width,
                            X = data.X,
                            Y = data.Y,
                            Width = data.Width,
                            Height = data.Height,
                            Advanced = self.groupMode,
                            Skip_Handle_Positioning = true,
                            Reset_Scaling = true,
                        }
                        valuebar:StartIcon(value.Trigger.Trigger_Key, layoutTable, true)
                    end
                    
                end
            end
        end
    end
    
    if Tablelength(data.Timer_Icon_Triggers) > 0 then
        if data.Static then
            for key, value in pairs(data.Timer_Icon_Triggers) do
                local layoutTable = {
                    Scale = 1,
                    BorderSize = data.BorderSize or 0,
                    Normal_Opacity  = data.Opacity,
                    Always_Visible = false,
                    Icon = value.Icon,
                    Time = value.Time == true and self.args[event] and self.args[event]["Duration"] or value.Time or 0,
                
                    Timer_Font = data.Timer_Font,
                    Text_Font = data.Text_Font,
                    Timer_Font_Colour = data.Timer_Font_Colour,
                    Text_Font_Colour = data.Text_Font_Colour,
                
                    Border_Colour = data.BorderColour,
                    Shadow_timer = data.Shadow_timer,
                    Increasing_Shadow = data.Increasing_Shadow,
                
                    Timer_Alignment = data.Timer_Alignment,
                    Text_Alignment = data.Text_Alignment,
            
                    Invisible_While_Timer_Active = value.Invisible_While_Active,
                    Invisible_While_Timer_Inactive = value.Invisible_While_Not_Active,
            
                    Show_Duration = data.Show_Duration,
                    Text = valuebar.nameFunction(value.Text, self.player:GetName(), self.args[event] or {}),
            
                    Variable_Name = value.Variable_Name,

                    Timer_Sorting = data.Timer_Sorting,

                    Scale = data.Scale,

                    Sort_Order = value.Sort_Order or 0,
            
                    Alignment = data["Alignment"],
                    UIWidth = self.width,
                    X = data.X,
                    Y = data.Y,
                    Width = data.Width,
                    Height = data.Height,
                    Advanced = self.groupMode,
                    Skip_Handle_Positioning = true,
                    Reset_Scaling = true,
                }
                valuebar:StartIcon(key, layoutTable, true)
            end
        end

        table.insert(self.eventTriggerCallbacks, AddCallback(self, "EventTrigger", 
        function(event)
            local value = data["Timer_Icon_Triggers"][event]
            if value and (value.Trigger_Type == nil or value.Trigger_Type == "No Trigger") then
                ChatOutput(value.Trigger_Type)
                local layoutTable = {
                    Scale = 1,
                    BorderSize = data.BorderSize or 0,
                    Normal_Opacity  = data.Opacity,
                    Always_Visible = false,
                    Icon = value.Icon,
                    Time = value.Time == true and self.args[event] and self.args[event]["Duration"] or value.Time or 0,
                
                    Timer_Font = data.Timer_Font,
                    Text_Font = data.Text_Font,
                    Timer_Font_Colour = data.Timer_Font_Colour,
                    Text_Font_Colour = data.Text_Font_Colour,
                
                    Border_Colour = data.BorderColour,
                    Shadow_timer = data.Shadow_timer,
                    Increasing_Shadow = data.Increasing_Shadow,
                
                    Timer_Alignment = data.Timer_Alignment,
                    Text_Alignment = data.Text_Alignment,
            
                    Invisible_While_Timer_Active = value.Invisible_While_Active,
                    Invisible_While_Timer_Inactive = value.Invisible_While_Not_Active,
            
                    Show_Duration = data.Show_Duration,
                    Text = valuebar.nameFunction(value.Text, self.player:GetName(), self.args[event] or {}),
            
                    Variable_Name = value.Variable_Name,

                    Timer_Sorting = data.Timer_Sorting,

                    Sort_Order = value.Sort_Order or 0,

                    Scale = data.Scale,
            
                    Alignment = data["Alignment"],
                    UIWidth = self.width,
                    X = data.X,
                    Y = data.Y,
                    Width = data.Icon_Width,
                    Height = data.Icon_Height,
                    Advanced = self.groupMode,
                    Skip_Handle_Positioning = true,
                    Reset_Scaling = true,
                }
                if data.Static then
                    valuebar:StartStaticIcon(event, layoutTable)
                else
                    valuebar:StartIcon(event, layoutTable, false)
                end
                
            end
        end))
    end

    self.lookup[data.NickName or ""] = valuebar

    self.currentHeight = self.currentHeight + data["Height"] + 2 * data["BorderSize"]
    self.heightSize = self.heightSize + data["Height"] + 2 * data["BorderSize"]

    return valuebar, nil
end