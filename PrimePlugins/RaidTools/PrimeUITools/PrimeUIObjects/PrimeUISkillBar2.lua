function PrimeUI:SetupSkillBar2(data, parent)
    -- Determine bar height
    local barHeight = 0
    self.skills = true

    -- Bar -> Bar name
    -- Bar data
    -- Skills
    -- Scale

    --args (parent, x, y, width, height, labelSize, sortMethod, hide)
    local x = 0
    local y = self.currentHeight
    if self.groupMode then
        x = data.X + self.metaData.Anchor_Advanced_X
        y = data.Y + self.metaData.Anchor_Advanced_Y
    end

    local skillbar = SkillBar(parent, x, y, data.Skill_Alignment, data.Use_Priority_As_Index, data.Scale, data.Event_List, data.Offset)
    self.lookup[data.NickName or ""] = skillbar

	local eventTable = {
		
	}
    -- Skill data
    -- Name
    -- ID
    -- X prio
    -- Y prio
    -- Special triggers?
    local count = 0
    local height = 1

    --[[
        Event list:
            highlight
            opacity
            visible
            cooldown

            			duration font
			duration alignment
			show quickslot
			decimal
			decimal threshold
			abbreviation > 60
    ]]

	for key, value in pairs(data.Slots) do
        if not(value.Skill_Check) or value.Skill_Check and SkillEventHandler:SkillExists(SkillEventHandler:CheckSkillCode(value.Data)) then
            local layoutTable = {
                ["scale"] = data.Scale or 1,
                ["visibitilityThreshold"] = value.visibitilityThreshold or 9999,
                ["borderSize"] = data.borderSize or 0,
                ["borderColour"] = self:ColourTupleToTurbineColour(data.BorderColour) or Turbine.UI.Color(0,0,0),
                ["locked"] = data.Lock_Quickslot,
                ["Hide_While_Timer_Active"] = value.Hide_While_Timer_Active,
                ["Hide_While_Timer_Inactive"] = value.Hide_While_Timer_Inactive,
                ["Opacity_While_Timer_Inactive"] = value.Opacity_While_Timer_Inactive or 1,
                ["Opacity_While_Timer_Active"] = value.Opacity_While_Timer_Active or 1,
                ["highlightOnReady"] = value.highlightOnReady or 0,
                ["HighlightColour"] = self:ColourTupleToTurbineColour(data.HighlightColour) or Turbine.UI.Color(0, 0, 0),
                ["higlightSize"] = data.higlightSize or 1,
                ["Keybind_Font"] = Turbine.UI.Lotro.Font[value.Keybind_Font] or Turbine.UI.Lotro.Font.FixedSys15,
                ["Show_Keybind"] = value.Show_Keybind,
                ["Keybind_Alignment"] = Turbine.UI.ContentAlignment[value.Keybind_Alignment],
                ["Keybind_Text"] = value.Keybind_Text or "",

                ["Duration_Font"] = Turbine.UI.Lotro.Font[value.Duration_Font],
                ["Duration_Alignment"] = Turbine.UI.ContentAlignment[value.Duration_Alignment],
                ["ShowDuration"] = value.Show_Duration,
                ["Decimal_Threshold"] = value.Decimal_Threshold,
                ["Use_Units"] = value.Use_Units,
                ["Hide_Quickslot"] = value.Hide_Quickslot,
                
                ["Timer_Format_Threshold"] = data.Timer_Format_Threshold,

                ["Force_To_Foreground"] = data.Force_To_Foreground,

                ["BorderSize"] = data.BorderSize,

                ["Base_Highlight"] = data.Base_Highlight,
            }

            local quickslot = SkillBarQuickslot(skillbar, {["Type"] = value.Type, ["Data"] =  value.Data, ["Item"] =  value.Item}, layoutTable, value.Events, self.player:GetBackpack(), value.Event_Keyword and string.len(value.Event_Keyword) > 0 and function() self:FireTrigger(value["Event_Keyword"]) end or nil)
            count = count + 1
            skillbar:AddQuickslot(key, quickslot, value.XPrio, value.YPrio)
            -- Add the callback for this skill slot if we have a value for the time otherwise time has to be set through an event
            if value.Data and value.Time and value.Time == true or type(value.Time) == "number" and value.Time > 0 then
                local skillName = SkillEventHandler:CheckSkillCode(value.Data)
                if skillName then
                    if not(self.skillCallbacks[skillName]) then self.skillCallbacks[skillName] = {} end
                    table.insert(self.skillCallbacks[skillName], AddCallback(SkillEventHandler, skillName, function(args) 
                        local time = args.Skill:GetResetTime() - Turbine.Engine.GetGameTime()
                        if IsNumber(value["Time"]) then
                            time = value["Time"]
                            if args.Use then
                                skillbar:SetTimer(key, time, args.Skill:GetCooldown())
                            elseif not args.Use and value.Change_Timer_On_Cooldown_Reduction then
                                time = time - (args.Skill:GetCooldown() - (args.Skill:GetResetTime() - Turbine.Engine.GetGameTime()))

                                skillbar:SetTimer(key, time, args.Skill:GetCooldown())
                            end
                        else
                            skillbar:SetTimer(key, time, args.Skill:GetCooldown())
                        end

                        
                    end))

                    local tempSkill = SkillEventHandler:GetSkill(skillName)
                    if tempSkill then
                        local time = tempSkill:GetResetTime() - Turbine.Engine.GetGameTime()
                        if time > 0 then
                            
                            if IsNumber(value["Time"]) then
                                time = value["Time"]
                            end

                            if value.Change_Timer_On_Cooldown_Reduction then
                                time = time - (tempSkill:GetCooldown() - (tempSkill:GetResetTime() - Turbine.Engine.GetGameTime()))
                            end
                            skillbar:SetTimer(key, time, tempSkill:GetCooldown())
                        end
                    end
                end
            end

            -- Update max bar height
            barHeight = math.max(barHeight, value["YPrio"] or 1)

        end
	end

    skillbar:PerformLayout()

    if tablelength(data["Event_List"]) > 0 then
        table.insert(self.eventTriggerCallbacks, AddCallback(self, "EventTrigger", 
        function(event)
            skillbar:FireEvent(event)
        end))
    end

    data["Width"] = skillbar:GetWidth()
    
    if self.groupMode then

        skillbar.savePosition = function()
            MoveBoxFactory.Create(skillbar, {["Width"] =  math.max(100, (35 + (data["Offset"] or 1)) * count + 50), ["Height"] =  math.max(100, barHeight * 34 * data["Scale"] + 50), ["Name"] = data["NickName"] or "Skill bar"}, 
            function(newX, newY)
                data.X = newX - self.metaData.Anchor_Advanced_X
                data.Y = newY - self.metaData.Anchor_Advanced_Y
                skillbar:SetPosition(newX, newY)
            end)
        end
    else
        if self.width > skillbar:GetWidth() then
            skillbar:SetLeft((self.width - skillbar:GetWidth()) / 2)
        end
    end

    if data.Change_Opacity_On_Combat_Change then
        table.insert(self.combatCallbacks, AddCallback(self.player, "InCombatChanged", function()
            skillbar:SetQuickslotOpacity(self.player:IsInCombat() and (data.Opacity_In_Combat or 1) or (data.Opacity_Out_Of_Combat or 1))
        end))
        skillbar:SetQuickslotOpacity(self.player:IsInCombat() and (data.Opacity_In_Combat or 1) or (data.Opacity_Out_Of_Combat or 1))
    end

    -- Update height
    self.currentHeight = self.currentHeight + barHeight * 34 * data["Scale"] + barHeight * (data["BorderSize"] or 0)
    self.heightSize = self.heightSize + barHeight * 34 * data["Scale"] + barHeight * (data["BorderSize"] or 0)

    return skillbar, nil
end