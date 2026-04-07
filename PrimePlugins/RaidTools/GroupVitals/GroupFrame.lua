local logger = PrimePlugins.PrimeCore.ErrorHandling.CreateOrGetLogger("GroupFrame", PrimePlugins.PrimeCore.ErrorHandling.LoggerType.GroupVitals)

GroupFrameHandler = class( Turbine.UI.Window)
-- Initializes a GroupFrameHandler instance, creates its UI containers, and registers runtime callbacks.
-- 
-- Sets up internal state (player, party, test mode, frame/settings tables), creates the party ListBox container,
-- registers a target-selection callback and a DNF removal callback, determines the current party leader,
-- and loads frame layout from the active profile.
-- @param dataHandler The data handler providing configuration and profile information used to build and reload frames.
function GroupFrameHandler:Constructor(dataHandler)
    Turbine.UI.Window.Constructor(self)
    self:SetMouseVisible(false)

    self.player = Turbine.Gameplay.LocalPlayer.GetInstance()
    self.handler = dataHandler

    self.Party = self.player:GetParty()

    self.testMode = false
    --if true then return end
    self.VitalWindows = {}
    self.callbacks = {}

    self.partyCount = 12

    self:SetVisible(true)
    self:SetOpacity(1)
    --self:SetBackColor(Turbine.UI.Color(0,0,0))

    self.frameSettings = self.handler:GetActiveProfile()

    self.playerFrameTable = {}

    self.partyFrame = Turbine.UI.ListBox()
    self.partyFrame:SetParent(self)
    self.partyFrame:SetAllowDrop(true)
    self.partyFrame:SetMouseVisible(false)

    self.targetCallback = TargetHandlerObject:AddTargetInfoCallback(function(args)
        for _, v in pairs(self.playerFrameTable) do
            v:SetSelected(false)
        end

        if args and args.Name then
            if self.playerFrameTable[args.Name] then
                self.playerFrameTable[args.Name]:SetSelected(true)
            end
        end
    end)

    --if self.Party == nil and not self.testMode then return end 
    --self:BuildFrames()
    --self.Setup = Settings.FrameVersion

    self.partyLeader = self.player:GetName()

    if not self.testMode and self.Party then
        self.partyLeader= self.Party:GetLeader():GetName()
    end

    --self:SetStretchMode(1)
    --self:SetSize(width * 1.5, height * 1.5)

    self.DNFCallback = AddCallback(rezTracker, "DNFRemoval", function(args)
        if self.playerFrameTable[args.Name] then
            self.playerFrameTable[args.Name]:DNFState()
        end
    end)

    self:ReloadFrames(self.frameSettings)
end

function GroupFrameHandler:InsertFrame(name, newX, newY)
    if self.playerFrameTable[name] then
        local X, Y = self:PointToClient(newX, newY)
        local index = 1
        if X < 0 and Y < 0 then
            index = 1
        elseif X > self:GetWidth() and Y > self:GetHeight() then
            index = self.partyFrame:GetItemCount()
        else
            local item = self.partyFrame:GetItemAt(X, Y)
            if item ~= nil then
                index = self.partyFrame:IndexOfItem(item)                      
            end
        end

        self.partyFrame:RemoveItem(self.playerFrameTable[name])
        self.partyFrame:InsertItem(index, self.playerFrameTable[name])
    end
end

-- Dispatches an event to one or more player frames based on the provided flags and arguments.
-- 
-- Processes `value` to determine routing:
-- - If `value.Party_Leader` is true, only events from the current party leader are processed.
-- - If `value.All_Party_Members` is true or the handler is in test mode, the event is delivered to every member frame.
-- - If `value.Use_Match_As_Target` is true, for each entry in `args` whose key contains "Match" and whose value corresponds to an existing frame, the event is fired on the source's frame.
-- - Otherwise the event is delivered only to the frame corresponding to `source`, if present.
-- @param source The originating member's identifier (player name).
-- @param value Table of routing and action flags (e.g., Party_Leader, All_Party_Members, Use_Match_As_Target).
-- @param args Table of additional parameters used for routing and timing; keys containing "Match" are considered match targets.
-- @return None.
function GroupFrameHandler:FireEvent(source, value, args)
    --["Highlight_On"] = valuebar.partyHighlightOnCheckbox and valuebar.partyHighlightOnCheckbox:IsChecked(),
    --["Highlight_On_Time"] = valuebar.partyHighlightOnTextbox and tonumber(valuebar.partyHighlightOnTextbox:GetText()) or 0,
    --["Highlight_Off"] = valuebar.partyHighlightOffCheckbox and valuebar.partyHighlightOffCheckbox:IsChecked()

    --ChatOutput(source)

    logger:Debug(string.format("FireEvent Source: %s, Value: %s, Args: %s", tostring(source), tostring(value), _G.StringifyTable and _G.StringifyTable(args) or ""))

    if value.Party_Leader and self.partyLeader ~= source then
        return
    end

    if value.All_Party_Members or self.testMode then
    --if value.All_Party_Members then
        for i = 1, self.partyFrame:GetItemCount() do
            self:FireEventInternal(self.partyFrame:GetItem(i), value, args)
        end
    elseif value.Use_Match_As_Target then
        for argsKey, name in pairs(args) do
            if string.find(argsKey, "Match") and self.playerFrameTable[name] then
                self:FireEventInternal(self.playerFrameTable[source], value, args)
            end 
        end
    else
        if self.playerFrameTable[source] then
            self:FireEventInternal(self.playerFrameTable[source], value, args)
        end
    end

end

-- Applies a UI event to a single member frame, updating highlight, icon, and box-timer state according to the provided flags.
-- @param frame The player frame object to update.
-- @param value A table of event flags and parameters that control which updates occur:
--   - Highlight_On: if true, enables the frame highlight.
--   - Highlight_On_Timer, Highlight_Time_From_Trigger, Highlight_Timer: timing precedence for enabling highlight.
--   - Highlight_Off: if true, disables the frame highlight.
--   - Change_Icon_Status: if true, updates the frame icon.
--   - Icon_Off: if true, turns the icon off; otherwise Icon_Type selects the icon state.
--   - Start_Box_Timer: if true, starts a box timer on the frame.
--   - Box_Timer_Position: position argument for the box timer.
--   - Box_Timer_Time_From_Trigger, Box_Timer_Time: timing precedence for the box timer.
-- @param args Optional event arguments; when present, `args.Trigger_Time` is used where `*_From_Trigger` flags indicate.
function GroupFrameHandler:FireEventInternal(frame, value, args)

    logger:Debug(string.format("FireEventInternal Frame: %s, Value: %s, Args: %s", tostring(frame), tostring(value), _G.StringifyTable and _G.StringifyTable(args) or ""))

    if value.Highlight_On then
        frame.highlight:Toggle(true, value.Highlight_On_Timer and value.Highlight_Time_From_Trigger and args.Trigger_Time or value.Highlight_On_Timer and value.Highlight_Timer or nil)
    end

    if value.Highlight_Off then
        frame.highlight:ToggleHighlight(false)
    end

    if value.Change_Icon_Status then
        if value.Icon_Off then 
            frame:TurnIconOff()
        else
            frame:SetIconStatus(value.Icon_Type)
        end
    end

    if value.Start_Box_Timer then
        frame:StartBoxTimer(value.Box_Timer_Position, value.Box_Timer_Time_From_Trigger and  args.Trigger_Time or value.Box_Timer_Time)
    end
end

function GroupFrameHandler:SetTestMode(value)
    self.testMode = value
    self:ReloadFrames(self.frameSettings)
end

function GroupFrameHandler:BuildFrames()
    if not Settings.GroupVitalsEnabled then return end
    Turbine.UI.Lotro.LotroUI.SetEnabled(Turbine.UI.Lotro.LotroUIElement.Party, not self.frameSettings.Group_Frame.Disable_Base_Frame)



    if self.testMode then
        self.partyCount = self.frameSettings.Testing.Box_Count or 6
    elseif self.Party then
        self.partyCount = self.Party:GetMemberCount()
    else
        self.partyCount = 1
    end

    local leaderName = self.Party and self.Party:GetLeader():GetName() or self.player:GetName()

    if self.testMode or self.Party then
        for i = 1, self.testMode and self.partyCount or self.Party:GetMemberCount(), 1 do
            if self.testMode then
                local playerFrame = PlayerWindow(self.player, self.frameSettings, self.testMode, true)
                if not self.playerFrameTable[self.player:GetName()] then
                    self.playerFrameTable[self.player:GetName()] = playerFrame
                end
                self.partyFrame:AddItem(playerFrame)
            else
                if self.Party then
                    local player = self.Party:GetMember(i)
                    if 
                    self.player:GetName() == player:GetName() and not self.frameSettings.Group_Frame.Disable_Own_Player_Frame or 
                    self.player:GetName() ~= player:GetName() then
                        local playerFrame = PlayerWindow(player, self.frameSettings, self.testMode, leaderName == player:GetName())
                        self.playerFrameTable[player:GetName()] = playerFrame
                        self.partyFrame:AddItem(playerFrame)
                    end
                end
            end
        end
    elseif self.frameSettings.Group_Frame.Show_Player_Frame_Without_Party and not self.frameSettings.Group_Frame.Disable_Own_Player_Frame then
        local playerFrame = PlayerWindow(self.player, self.frameSettings, self.testMode, true)
        self.playerFrameTable[self.player:GetName()] = playerFrame
        self.partyFrame:AddItem(playerFrame)
    end
end

function GroupFrameHandler:ToggleMove()

    local X, Y = self:GetPosition()
    GroupVitalsHandlerObject:ChangeValue(GroupVitalsHandlerObject:GetActiveProfileName(), "Group_Frame", "X", X)
    GroupVitalsHandlerObject:ChangeValue(GroupVitalsHandlerObject:GetActiveProfileName(), "Group_Frame", "Y", Y)

    MoveBoxFactory.Create(self, {["Width"] = self:GetWidth(), ["Height"] = self:GetHeight(), ["Name"] = "Group Frame"}, nil)
end

-- Unloads all member frames and resets internal frame state.
-- Clears each child frame's resources, removes all items from the partyFrame container,
-- resets the playerFrameTable to an empty table, and re-enables the game's Party UI.
function GroupFrameHandler:UnloadFrames()
    for i = 1, self.partyFrame:GetItemCount() do
        self.partyFrame:GetItem(i).effectHandler:Unload()
    end
    self.playerFrameTable = nil
    self.partyFrame:ClearItems()
    --collectgarbage()
    self.playerFrameTable = {}
    Turbine.UI.Lotro.LotroUI.SetEnabled(Turbine.UI.Lotro.LotroUIElement.Party, true)
end

-- Reloads and rebuilds all group member frames using the provided frame settings.
-- Updates internal frameSettings if `settings` is given, unloads existing frames, recalculates layout and container size based on current party/test mode and group/frame dimensions, applies position/size and layout options to the handler and its partyFrame, and then constructs the frames.
-- @param settings (optional) Table of frame settings to apply; if omitted the handler's current frameSettings are used.
function GroupFrameHandler:ReloadFrames(settings)
    logger:Debug("Reloading Frames")
    if settings then self.frameSettings = settings end
    self:UnloadFrames()
    
    if self.testMode then
        self.partyCount = self.frameSettings.Testing.Box_Count or 6
    elseif self.Party then
        self.partyCount = self.Party:GetMemberCount()
    else
        self.partyCount = 1
    end

    local width =  0
    local height = 0
    if self.frameSettings.Group_Frame.Orientation == "Vertical" then
        width = (self.frameSettings.Health.HealthWidth + 2 * self.frameSettings.Group_Frame.BorderSize + self.frameSettings.Group_Frame.BoxOffset) * math.ceil(self.partyCount/self.frameSettings.Group_Frame.Frames_Per_Column) 
        height = (self.frameSettings.Health.HealthHeight + self.frameSettings.Power.PowerHeight + 2 * self.frameSettings.Group_Frame.BorderSize + self.frameSettings.Group_Frame.BoxOffset) * (math.max(1, math.min(self.frameSettings.Group_Frame.Frames_Per_Column, self.partyCount)))
    else
        width = (self.frameSettings.Health.HealthWidth + 2 * self.frameSettings.Group_Frame.BorderSize + self.frameSettings.Group_Frame.BoxOffset)  * (math.max(1, self.frameSettings.Group_Frame.Frames_Per_Column))
        height = (self.frameSettings.Health.HealthHeight + self.frameSettings.Power.PowerHeight + 2 * self.frameSettings.Group_Frame.BorderSize + self.frameSettings.Group_Frame.BoxOffset) * math.ceil(self.partyCount / self.frameSettings.Group_Frame.Frames_Per_Column)
    end

    self:SetPosition(self.frameSettings.Group_Frame.X, self.frameSettings.Group_Frame.Y)
    self:SetSize(width, height)

    self.partyFrame:SetSize(width, height)
    self.partyFrame:SetMaxItemsPerLine(self.frameSettings.Group_Frame.Frames_Per_Column)
    self.partyFrame:SetOrientation(Turbine.UI.Orientation[self.frameSettings.Group_Frame.Orientation])
    self.partyFrame:SetReverseFill(self.frameSettings.Group_Frame.Reversefill)
    self.partyFrame:SetFlippedLayout(self.frameSettings.Group_Frame.FlippedLayout)

    self:BuildFrames()
end