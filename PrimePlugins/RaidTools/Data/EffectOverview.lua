EffectOverview = class(Turbine.UI.Window)
function EffectOverview:Constructor()
    Turbine.UI.Window.Constructor(self)
    self.width = 800
    self.height = 600

    self:SetSize(self.width, self.height)
    self:SetPosition(300, 215)
    self:SetVisible(true)
    self:SetBackColor(Turbine.UI.Color(0.2, 0.2, 0.2))

    self.HistoricalEffectsWindowHeaderLabel = Turbine.UI.Label()
    self.HistoricalEffectsWindowHeaderLabel:SetParent(self)
    self.HistoricalEffectsWindowHeaderLabel:SetSize(200 - 2, 20 - 1)
    self.HistoricalEffectsWindowHeaderLabel:SetPosition(1, 1)
    --self.HistoricalEffectsWindowHeaderLabel:SetMouseVisible(false)
    --self.HistoricalEffectsWindowHeaderLabel:SetTextAlignment(Turbine.UI.ContentAlignment.LeftCenter)
    self.HistoricalEffectsWindowHeaderLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
    self.HistoricalEffectsWindowHeaderLabel:SetMultiline(true)
    self.HistoricalEffectsWindowHeaderLabel:SetText("HistoricalEffects selection")

    
    self.Moving = false

    self.HistoricalEffectsWindowHeaderLabel.MouseDown = function(sender,args)
        self.MoveX = args.X
        self.MoveY = args.Y
        self.Moving = true
    end

    self.HistoricalEffectsWindowHeaderLabel.MouseUp = function()
        self.Moving = false
    end

    self.HistoricalEffectsWindowHeaderLabel.MouseMove = function(sender,args)
        if self.Moving then
            local newLeft = self:GetLeft() - (self.MoveX - args.X)
            local newTop = self:GetTop() - (self.MoveY - args.Y)
            self:SetPosition(newLeft,newTop)
        end
    end

    -- Close Button
    self.HistoricalEffectsCloseBackground = Turbine.UI.Control()
    self.HistoricalEffectsCloseBackground:SetParent(self)
    self.HistoricalEffectsCloseBackground:SetPosition(self.width - 20, 0)
    self.HistoricalEffectsCloseBackground:SetSize(20, 20)
    self.HistoricalEffectsCloseBackground:SetMouseVisible(true)
    self.HistoricalEffectsCloseBackground:SetBackColor(Turbine.UI.Color(153/255, 0, 0))


    self.HistoricalEffectsCloseBackground.MouseClick = function()
        self:SetVisible(false)
    end

    self.HistoricalEffectsListBox = Turbine.UI.ListBox()
    self.HistoricalEffectsListBox:SetSize(self.width - 8, self.height - self.HistoricalEffectsWindowHeaderLabel:GetHeight() - 2)
    self.HistoricalEffectsListBox:SetPosition(1, 21)
    self.HistoricalEffectsListBox:SetParent(self)
    self.HistoricalEffectsListBox:SetMouseVisible(false)
    self.HistoricalEffectsListBox:SetBackColor(Turbine.UI.Color(0.250, 0.250, 0.250))
    --self.HistoricalEffectsListBox:SetOrientation( Turbine.UI.Orientation.Horizontal )
    --self.HistoricalEffectsListBox:SetMaxColumns(1)

    self.HistoricalEffectsListBoxScrollbar = Turbine.UI.Lotro.ScrollBar()
    self.HistoricalEffectsListBoxScrollbar:SetOrientation(Turbine.UI.Orientation.Vertical)
    self.HistoricalEffectsListBoxScrollbar:SetParent(self)
    self.HistoricalEffectsListBoxScrollbar:SetPosition(self.width - 8, 21)
    self.HistoricalEffectsListBoxScrollbar:SetSize(8, self.HistoricalEffectsListBox:GetHeight())
    self.HistoricalEffectsListBox:SetVerticalScrollBar(self.HistoricalEffectsListBoxScrollbar)

    --self.rootNodes = self.HistoricalEffectsListBox:GetNodes()

    self.filtering = false

    self.filterFunction = function(object)
        if self.filtering then 
            return not(string.find(object.name, string.lower(self.filterKey)))
        else
            return false
        end
    end

    self.sortFunction = function(object1, object2)
        if object1.name >= object2.name then 
            return 1
        else
            return -1
        end
    end

    self.sortMethod = function(a, b) 
        if a:IsVisible() == b:IsVisible() or a:IsVisible() == false and b:IsVisible() == false then
            return string.lower(a.name) < string.lower(b.name)
        else
            if a:IsVisible() then return true else return false end
        end
    end

    --self.HistoricalEffectsListBox:SetFilter(self.filterFunction)
    --self.HistoricalEffectsListBox:SetSortMethod(self.sortFunction)

    self.searchBox = Turbine.UI.Lotro.TextBox()
    self.searchBox:SetParent(self)
    self.searchBox:SetSize(self.width - self.HistoricalEffectsWindowHeaderLabel:GetWidth() - self.HistoricalEffectsCloseBackground:GetWidth(), 19)
    self.searchBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
    self.searchBox:SetPosition(self.HistoricalEffectsWindowHeaderLabel:GetWidth(), 1)
    self.searchBox:SetMultiline(false)

    self.filterTimer = 0

    self.updateCallback = function(delta)
        self.filterTimer = self.filterTimer - delta
        if self.filterTimer < 0 then
            if self.callback then 
                RemoveCallback(Updater, "ExecuteUpdate", self.callback) 
                self.callback = nil
            end 
            self.filterKey = self.searchBox:GetText()
            self.allVisible = string.len(self.filterKey) == 0
            for i = 1, self.HistoricalEffectsListBox:GetItemCount(), 1 do
                local object = self.HistoricalEffectsListBox:GetItem(i)
                if self.allVisible then
                    object:SetVisible(true)
                    object:SetSize(self.HistoricalEffectsListBox:GetWidth(), 34)
                else
                    local result = string.find(string.lower(object.name), string.lower(self.filterKey))
                    object:SetVisible(result)
                    object:SetSize(result and self.HistoricalEffectsListBox:GetWidth() or 0, result and 34 or 0)
                end
            end
            --self.searchBox.TextChanged = self.textChangedFunction
        end
    end

    self.VisibleChanged = function()


        if self:IsVisible() then
            self:SetZOrder(100)
            self:SetPosition(Turbine.UI.Display.GetWidth() / 2 - self:GetWidth() / 2, Turbine.UI.Display.GetHeight() / 2 - self:GetHeight() / 2)
        elseif not self:IsVisible() then
            self.icontext = nil
        end
    end

    self.textChangedFunction = function()
        self.filterTimer = 3
        if not(self.callback) then
            self.callback = AddCallback(Updater, "ExecuteUpdate", self.updateCallback)
        end
    end

    self.searchBox.TextChanged = self.textChangedFunction

    self.searchBox.KeyDown = function(sender, args)
        if args.Action == 162 and self.searchBox:HasFocus() then
           self.filterTimer = 0 
           --self.searchBox.TextChanged = nil
        end
    end

    
    self.items = {}

    import "PrimePlugins.RaidTools.Data.EffectData"
    --[[
	for key, value in pairs(GetEffectData()) do
        if key == "tieredEffect" or key == "vitalOverTimeEffect" or key == "reactiveVitalEffect" or key == "procEffect" or key == "propertyModEffect" or key == "applyOverTimeEffect" or (tonumber(key) or 0) > 0 then
            self:AddData(value)
            self.HistoricalEffectsListBox:Sort(self.sortMethod)
        end
	end
--]]
    self:AddData(GetEffectData())
    self.HistoricalEffectsListBox:Sort(self.sortMethod)

    if DataGrabberTool then
        local callbackFunction = function(data)
            --PrintTable(data)
            if data then
                for key, value in spairs(data, function(t,a,b) return a < b end) do
                    if self.items[key] then
                        local printingString = self.items[key]
                        if value[2] and string.len(value[2]) > 0 then
                            string.format("[s] %s\n", tostring(value[2]) or "")
                        end
            
                        self.items[key] = printingString
                    else
                        
                        self.HistoricalEffectsListBox:AddItem(self.HistoricalEffectsListBox:AddItem(self:CreateItem(key, value[4], tostring(value[3]), tostring(value[2]), nil)))


                    end
                end
                --self.infoLabel:SetVisible(false)
                self.HistoricalEffectsListBox:Sort(self.sortMethod)
            end
        end
        DataGrabberTool:GetEffects(callbackFunction)
    end
end

function EffectOverview:Register(icontext)
    self.icontext = icontext
end

function EffectOverview:AddData(data)
    local d = 0
	for key, value in spairs(data, function(t,a,b) return a < b end) do
        --if tonumber(value.Duration) <= 0 then return end
        if value.Type == "tieredEffect" or value.Type == "vitalOverTimeEffect" or value.Type == "reactiveVitalEffect" or value.Type == "procEffect" or value.Type == "propertyModEffect" or value.Type == "applyOverTimeEffect" then

            if value.Name and string.len(value.Name) > 0 then 

                if self.items[value.Name] then
                    local printingString = self.items[value.Name]
                    if value.Description and string.len(value.Description) > 0 then
                        string.format("%s\n", value.Description or "")
                    end

                    if value["AppliedDescription"] and string.len(value["AppliedDescription"]) > 0 then
                        string.format("%s\n", value["AppliedDescription"] or "")
                    end

                    if value["Applied Description"] and string.len(value["Applied Description"]) > 0 then
                        string.format("%s\n", value["Applied Description"] or "")
                    end

                    self.items[value.Name] = printingString
                else

                    self.HistoricalEffectsListBox:AddItem(self:CreateItem(value.Name or "", value.IconID or value.Icon, value.Duration or 0, value.Description or "", value["AppliedDescription"] or value["Applied Description"] or nil))
                end
            end
        end
	end
end

function EffectOverview:CreateItem(name, icon, duration, description, applied_description)
    local node = Turbine.UI.Control()
    node:SetSize(self.HistoricalEffectsListBox:GetWidth(), 34)
    node:SetBackColor(Turbine.UI.Color.Black)

    --node:SetBackColor(Turbine.UI.Color.Black)
    node.name = string.lower(name or "")

    local HistoricalEffects = Turbine.UI.Control()
    HistoricalEffects:SetParent(node)
    HistoricalEffects:SetSize(self.HistoricalEffectsListBox:GetWidth(), node:GetHeight() - 2)
    HistoricalEffects:SetPosition(0, 2)
    HistoricalEffects:SetBlendMode(Turbine.UI.BlendMode.AlphaBlend)
    HistoricalEffects:SetBackColor(Turbine.UI.Color(0.01,0.41,0.41))
    --HistoricalEffects:SetBackground(value[4])

    HistoricalEffects:SetMouseVisible(true)

    HistoricalEffects.MouseEnter = function()
        HistoricalEffects:SetBackColor(Turbine.UI.Color(0.01,0.21,0.21))
    end

    HistoricalEffects.MouseLeave = function()
        HistoricalEffects:SetBackColor(Turbine.UI.Color(0.01,0.41,0.41))
    end

    local HistoricalEffectsIcon = Turbine.UI.Control()
    HistoricalEffectsIcon:SetSize(32, 32)
    HistoricalEffectsIcon:SetPosition(0, 0)
    HistoricalEffectsIcon:SetParent(HistoricalEffects)
    HistoricalEffectsIcon:SetBlendMode(Turbine.UI.BlendMode.AlphaBlend)
    HistoricalEffectsIcon:SetBackground(BackgroundHandler:GetBackground(icon))
    HistoricalEffectsIcon:SetMouseVisible(false)

    local HistoricalEffectsName = Turbine.UI.Label()
    HistoricalEffectsName:SetSize(self.HistoricalEffectsListBox:GetWidth() - 32, 16)
    HistoricalEffectsName:SetParent(HistoricalEffects)
    HistoricalEffectsName:SetPosition(32, 0)
    HistoricalEffectsName:SetBlendMode(Turbine.UI.BlendMode.AlphaBlend)
    HistoricalEffectsName:SetTextAlignment(Turbine.UI.ContentAlignment.BottomLeft)
    HistoricalEffectsName:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
    HistoricalEffectsName:SetText(string.format("%s [%ss]", name, duration))
    HistoricalEffectsName:SetMouseVisible(false)
    HistoricalEffectsName:SetMultiline(false)

    local HistoricalEffectsDescription = Turbine.UI.Label()
    HistoricalEffectsDescription:SetSize(self.HistoricalEffectsListBox:GetWidth() - 32, 16)
    HistoricalEffectsDescription:SetParent(HistoricalEffects)
    HistoricalEffectsDescription:SetPosition(32, 16)
    HistoricalEffectsDescription:SetBlendMode(Turbine.UI.BlendMode.AlphaBlend)
    HistoricalEffectsDescription:SetTextAlignment(Turbine.UI.ContentAlignment.TopLeft)
    HistoricalEffectsDescription:SetFont(Turbine.UI.Lotro.Font.Verdana14)
    HistoricalEffectsDescription:SetText(string.format("%s%s", description or "", applied_description or ""))
    HistoricalEffectsDescription:SetMouseVisible(false)
    HistoricalEffectsDescription:SetMultiline(false)

    HistoricalEffects.MouseClick = function()
        if self.icontext then
            self.icontext:SetText(name)
            if self.icontext.TextChanged then self.icontext:TextChanged() end
        end

        ChatOutput(string.format("Selected Effect %s\n%s\n%s", name or "", description or "", applied_description or "", icon or ""))
        self:SetVisible(false)
    end

    local printingString = string.format("Selected Effect %s\n", name or "")
    if description and string.len(description) > 0 then
        string.format("%s\n", description or "")
    end

    if applied_description and string.len(applied_description) > 0 then
        string.format("%s\n", applied_description or "")
    end

    self.items[name] = printingString

    return node
end