local logger = PrimePlugins.PrimeCore.ErrorHandling.CreateOrGetLogger("PrimeUIObject Movement", PrimePlugins.PrimeCore.ErrorHandling.LoggerType.PrimeUI)

-- Toggles the UI object's movement state and initiates the corresponding group or single-element move workflow.
-- Flips `self.moveMode`; when `self.groupMode` is true it applies the advanced (group) move workflow, otherwise it applies the single-element move workflow.
function PrimeUI:Move()
    self.moveMode = not self.moveMode

    logger:Debug(string.format("Toggling movement for %s: Movement State: %s", self.name, tostring(self.moveMode)))

    if self.groupMode then
        self:ToggleAdvancedMove()
    else
        self:ToggleMove()
    end
end

function PrimeUI:ToggleMove()
    MoveBoxFactory.Create(self, {["Width"] = (self.width or 100), ["Height"] = (self.currentHeight or 100), ["Name"] = self.name}, nil)
    if self.moveMode then
        ChatOutput("Click on \"Move\" to leave move mode.")
    else
        ChatOutput("Left move mode")
    end

    self.metaData.X, self.metaData.Y = self:GetPosition()
end

function PrimeUI:ToggleAdvancedMove()

    if not self.unloadingProcess then
        PrimePlugins.RaidTools.MoveBoxFactory.Create(self, {
            ["Width"] = width, 
            ["Height"] = height, 
            ["X"] = self.metaData.Anchor_Advanced_X,
            ["Y"] = self.metaData.Anchor_Advanced_Y,
            ["Name"] = string.format("Anchor: %s", self.name)}, 
        function(newX, newY)
            local oldX = self.metaData.Anchor_Advanced_X
            local oldY = self.metaData.Anchor_Advanced_Y
            self.metaData.Anchor_Advanced_X = newX
            self.metaData.Anchor_Advanced_Y = newY
            for toolIndex, data in spairs(self.data, function(t, a, b) return t[a]["Order"] < t[b]["Order"] end) do
                if self.UI[toolIndex] then
                    if self.UI[toolIndex].ConfigurePostion then
                        self.UI[toolIndex]:ConfigurePostion(data, self.metaData.Anchor_Advanced_X, self.metaData.Anchor_Advanced_Y)
                    elseif self.UI[toolIndex].savePosition then
                        self.UI[toolIndex]:SetPosition(data.X + self.metaData.Anchor_Advanced_X, data.Y + self.metaData.Anchor_Advanced_Y)
                    end
                end

                if self.tools[toolIndex] then
                    if self.tools[toolIndex].ConfigurePostion then
                        self.tools[toolIndex]:ConfigurePostion(data, self.metaData.Anchor_Advanced_X, self.metaData.Anchor_Advanced_Y)
                    elseif self.tools[toolIndex].savePosition then
                        self.tools[toolIndex]:SetPosition(data.X + self.metaData.Anchor_Advanced_X, data.Y + self.metaData.Anchor_Advanced_Y)
                    end
                end
            end
        end)
    end

    for key, value in pairs(self.UI) do
        if value.savePosition then
            value.savePosition(value, self.metaData.Anchor_Advanced_X, self.metaData.Anchor_Advanced_Y)
        end
    end

    for key, value in pairs(self.tools) do
        if value.savePosition then
            value.savePosition(value, self.metaData.Anchor_Advanced_X, self.metaData.Anchor_Advanced_Y)
        end
    end

    if self.moveMode then
        ChatOutput("Click on \"Move\" to leave move mode.")
    else
        ChatOutput("Left move mode")
    end
end

function PrimeUI:GetAdvancedPosition()
    if self.groupMode and self.advancedMoveBox then
        return self:GetPosition()
    end
end