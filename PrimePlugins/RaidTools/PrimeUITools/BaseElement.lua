PrimeUIBaseElement = abstract_class(Turbine.UI.Window)
function PrimeUIBaseElement:Constructor(parent, data)
    Turbine.UI.Window.Constructor(self)
    self.ElementName = "PrimeUIBaseElement"

    self.Active = true
    self.AllowSpecialTriggers = false
    self.AllowSkillRetriggers = false
    self.offsetX = 0
    self.offsetY = 0

    if parent then
        self.debugMode = parent.debugMode
        if tablelength(data["Start_Keyword"]) > 0 then
            self.Active = false
            table.insert(parent.eventTriggerCallbacks, AddCallback(parent, "EventTrigger", 
            function(event)
                if data["Start_Keyword"][event] then
                    self.Active = true
                end
            end))
        end

        if tablelength(data["End_Keyword"]) > 0 then
            table.insert(parent.eventTriggerCallbacks, AddCallback(parent, "EventTrigger", 
            function(event)
                if data["End_Keyword"][event] then
                    self.Active = false
                end
            end))
        end

        if data.Clear_On_Retarget then
            if parent.targetInfoCallbacks then
                table.insert(parent.targetInfoCallbacks, TargetHandlerObject:AddTargetInfoCallback(function(args)
                    self:Clear()
                end))
            end
        end

        if data.Clear_On_Fight_End then
            PrimeUIObjects.AddCallbackToObject(parent, "FightEventEnd", function() self:Clear() end, nil)
        end

        self.savePosition = function()
            data.X, data.Y = self:GetPosition()
        end
    end
end

function PrimeUIBaseElement:Clear()
end

function PrimeUIBaseElement:SetTriggers(parent, data)
    local triggerTable = PrimeUIObjects.ConstructTriggerTable(data)

    if not self.AllowSpecialTriggers and triggerTable["Effects"] and tablelength(triggerTable["Effects"]) > 0  then
        ThrowException("Your element uses Effects triggers that are not supported and have been deactivated.\n" .. tostring(self))
        triggerTable["Effects"] = {}
    end

    PrimeUIObjects.PrimeUITriggerFunctions.SetTriggers(parent, triggerTable, function(value, args) self:TriggerFunction(value, args) end)
end


function PrimeUIBaseElement:ReplaceTokens(str, tokens, count)
    local result = str:gsub("<(.-)>", function(token)
        token = token:gsub("^%l", string.upper)
        local num = tonumber(token:match("^%d+$"))
        if num then
            return tostring(num + count)
        elseif string.find(token, "Rgb") or string.find(token, "rgb") then
            return string.format("<%s>", token)
        else
            return NameHandlerObject:GetName(tokens[token] or "", true,  "PrimeUIBaseElement", "") or ""
        end
    end)
    return result
end

function PrimeUIBaseElement:NameFunction(text, name, args)
    return ReplaceTokens(string.gsub(text, "<name>", NameHandlerObject:GetName(name, true, "PrimeUIBaseElement", "")), args or {})
end

function PrimeUIBaseElement:Initialise()
    ThrowException("Missing Initialise function")
end

function PrimeUIBaseElement:Unload()
    self:SetVisible(false)
    
    local controlList = self:GetControls()
    for i = 1, controlList:GetCount() do
        controlList:RemoveAt(1)
    end

    self:SetParent(nil)
end

function PrimeUIBaseElement:ColourTupleToTurbineColour(tuple)
    if tuple then
        if type(tuple[1]) == "table" then
            local colourTable = {}
            for key, value in pairs(tuple) do
                if value then
                    colourTable[key] = Turbine.UI.Color(value[1], value[2], value[3], value[4])
                else
                    colourTable[key] = nil
                end
            end

            return colourTable
        else
            return Turbine.UI.Color(tuple[1], tuple[2], tuple[3], tuple[4])
        end
    else
        return Turbine.UI.Color(0,0,0,0)
    end
end

function PrimeUIBaseElement:TriggerFunction(value, args)
    if self.debugMode then
        DirectChatOutput("<rgb=#00FF00>" .. tostring(self.ElementName) .. " TriggerFunction</rgb>")
        ChatOutput("Trigger Values")
        PrintTableOneLine(value)
        ChatOutput("Event Values")
        PrintTableOneLine(args)
    end

    --if args and args.SkillUseTrigger and not args.Use and not self.AllowSkillRetriggers then
    --    return nil
    --end

    self:InternalTriggerFunction(value, args)
end

function PrimeUIBaseElement:InternalTriggerFunction(value, args)
    ThrowException("Missing Internal Trigger function")
end

function PrimeUIBaseElement:Move()
    self.savePosition()
end



PrimeUIBaseUIElement = abstract_class(PrimeUIBaseElement)
function PrimeUIBaseUIElement:Constructor(parent, data)
    PrimeUIBaseElement.Constructor(self, parent, data)
end

function PrimeUIBaseUIElement:SetupSplitMode(data, offsetX, offsetY)
    self:SetupMoveBox(data, offsetX, offsetY)
end

function PrimeUIBaseUIElement:SetupMoveBox(data, offsetX, offsetY)
    self.offsetX = offsetX or 0
    self.offsetY = offsetY or 0
    self.savePosition = function(sender, oX, oY)
        MoveBoxFactory.Create(self, {["Width"] = self:GetWidth(), ["Height"] = self:GetHeight(), ["Name"] = data.NickName or self.ElementName or "UI Element"}, function(newX, newY)
            data.X = newX - self.offsetX
            data.Y = newY - self.offsetY
            self:SetPosition(newX, newY)
        end)
        self:ConfigurePostion(data, oX, oY)
    end
    self:ConfigurePostion(data, offsetX, offsetY)
end

function PrimeUIBaseUIElement:ConfigurePostion(data, offsetX, offsetY)
    self.offsetX = offsetX or 0
    self.offsetY = offsetY or 0

    self:SetPosition(data.X + offsetX, data.Y + offsetY)
end