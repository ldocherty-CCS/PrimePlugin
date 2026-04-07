TravelWindow = class(Turbine.UI.Lotro.Window)
function TravelWindow:Constructor()
    Turbine.UI.Lotro.Window.Constructor(self)
    self:SetSize(Settings.TravelWidth, Settings.TravelHeight)
    self:SetPosition(Settings.TravelX, Settings.TravelY)
    self:SetVisible(true)
    self:SetResizable(true)
    self:SetWantsKeyEvents(true)
    self:SetText("Travel Window")

    self.KeyDown = function(sender, args)
		if args.Action == Turbine.UI.Lotro.Action.Escape then
			self:SetVisible(false) 
		end
    end

    self.SizeChanged = function()
        self:Format()
    end

    import "PrimePlugins.RaidTools.Data.TravelSkillCodes"
    self.travelSkills = GetTravelSkills()

    self.searchBox = Turbine.UI.Lotro.TextBox()
    self.searchBox:SetParent(self)
    self.searchBox:SetSize(200, 19)
    self.searchBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
    self.searchBox:SetPosition(20, 40)
    self.searchBox:SetMultiline(false)

    self.TreeView = Turbine.UI.TreeView()
    self.TreeView:SetSize(self:GetWidth() - 50, self:GetHeight() - 40)
    self.TreeView:SetPosition(20, self.searchBox:GetHeight() + self.searchBox:GetTop())
    self.TreeView:SetParent(self)
    self.TreeView:SetMouseVisible(false)
    --self.TreeView :SetBackColor(Turbine.UI.Color(0.250, 0.250, 0.250))
    self.TreeView:SetIndentationWidth(10)
    --self.HistoricalEffectsListBox:SetOrientation( Turbine.UI.Orientation.Horizontal )
    --self.HistoricalEffectsListBox:SetMaxColumns(1)

    self.ScrollBar = Turbine.UI.Lotro.ScrollBar()
    self.ScrollBar:SetOrientation(Turbine.UI.Orientation.Vertical)
    self.ScrollBar:SetParent(self)
    self.ScrollBar:SetPosition(self.TreeView :GetWidth() + self.TreeView :GetLeft(), self.TreeView :GetTop())
    self.ScrollBar:SetSize(10, self.TreeView :GetHeight())
    self.TreeView :SetVerticalScrollBar(self.ScrollBar)

        self.filtering = false

    self.filterFunction = function(object)
        if self.filtering then 
            local childNodes = object:GetChildNodes()
            if childNodes:GetCount() > 0 then
                local foundNode = true
                for i = 1, childNodes:GetCount() do
                    local TreeNode = childNodes:Get(i)
                    if TreeNode and TreeNode.ListBox and TreeNode.listBox then
                        for j = 1, TreeNode.listBox:GetItemCount() do
                            local icon = TreeNode.listBox:GetItem(j)
                            if string.find(string.lower(icon.name), string.lower(self.filterKey)) then
                                foundNode = false
                                icon:SetVisible(true)
                                icon:SetSize(35, 35)
                            else
                                icon:SetVisible(false)
                                icon:SetSize(0, 0)
                            end
                        end
                    else
                        if string.find(string.lower(TreeNode.name), string.lower(self.filterKey)) then
                            foundNode = false
                        end
                    end
                end
                return foundNode
            else
                if object.ListBox then
                    return false
                else
                    return not(string.find(string.lower(object.name), string.lower(self.filterKey)))
                end
                
            end
        else
            if object.ListBox then
                for j = 1, object.listBox:GetItemCount() do
                    local icon = object.listBox:GetItem(j)
                    icon:SetVisible(true)
                    icon:SetSize(35, 35)
                end
            end
            return false
        end
    end

    self.sortFunction = function(object1, object2)
        if string.lower(object1.name) >= string.lower(object2.name) then 
            return 1
        else
            return -1
        end
    end

    self.TreeView :SetFilter(self.filterFunction)
    --self.TreeView :SetSortMethod(self.sortFunction)



    self.filterTimer = 0

    self.updateCallback = function(delta)
        self.filterTimer = self.filterTimer - delta
        if self.filterTimer < 0 then
            if self.callback then 
                RemoveCallback(Updater, "ExecuteUpdate", self.callback) 
                self.callback = nil
            end 
            self.filterKey = self.searchBox:GetText()
            if string.len(self.filterKey) > 0 then
                self.filtering = true
                self.TreeView :Refresh()
            else
                self.filtering = false
                self.TreeView :Refresh()
            end
            self.searchBox.TextChanged = self.textChangedFunction
        end
    end

    self.VisibleChanged = function()
        if not self:IsVisible() then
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
           self.searchBox.TextChanged = nil
        end
    end

    self.rootNodes = self.TreeView :GetNodes()

    self.iconCheckBox = Turbine.UI.Lotro.CheckBox()
    self.iconCheckBox:SetParent(self)
    --self.iconCheckBox:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
    self.iconCheckBox:SetText("Icons")
    self.iconCheckBox.CheckedChanged = function()
        Settings.TravelIcons = self.iconCheckBox:IsChecked()
        self:CreateItems()
    end

    self.iconCheckBox:SetChecked(Settings.TravelIcons)

    self:CreateItems()
    
    self:Format()
end

function TravelWindow:CreateItems()
    self.rootNodes:Clear()
    if self.iconCheckBox:IsChecked() then
        self:CreateIcons()
    else
        self:CreateLabels()
    end
end

function TravelWindow:CreateIcons()
    if Turbine.Gameplay.LocalPlayer.GetInstance():GetAlignment() < 2 then
        local mileStoneNode = self:GetHeaderLabel("Milestones")
        local mileStoneNodes = mileStoneNode:GetChildNodes()

        local icons = {}
        for k, v in spairs(self.travelSkills, function(t, a, b) return (tonumber(string.match(a, "(%d+)")) or 0) < (tonumber(string.match(b, "(%d+)")) or 0) end) do
            if string.find(k, "Milestone") then
                table.insert(icons, self:GetSkillLabel(k, v.Skill_Code, true))
            end
        end

        self.rootNodes:Add(mileStoneNode)

        local itemCount = tablelength(icons)

        local TreeNode = Turbine.UI.TreeNode()
        TreeNode:SetWidth(self:GetWidth() - 50)
        TreeNode:SetHeight(math.ceil((itemCount * 35) / TreeNode:GetWidth()) * 35)
        TreeNode.ListBox = true

        TreeNode.listBox = Turbine.UI.ListBox()
        TreeNode.listBox:SetParent(TreeNode)
        TreeNode.listBox:SetSize(TreeNode:GetWidth(), TreeNode:GetHeight())
        TreeNode.listBox:SetOrientation(Turbine.UI.Orientation.Horizontal)
        TreeNode.listBox:SetMaxColumns(math.floor(TreeNode:GetWidth()/35))

        for _, v in pairs(icons) do
            TreeNode.listBox:AddItem(v)
        end

        mileStoneNode.count = itemCount
        mileStoneNode:HandleText("Milestones")

        if itemCount > 0 then
            mileStoneNodes:Add(TreeNode)
            self.rootNodes:Add(mileStoneNode)
        end
    end


    self:PopulateRegionNodesIcons(1)
    self:PopulateRegionNodesIcons(2)
    self:PopulateRegionNodesIcons(3)
    self:PopulateRegionNodesIcons(4)
    self:PopulateRegionNodesIcons(5)
end

function TravelWindow:CreateLabels()
    if Turbine.Gameplay.LocalPlayer.GetInstance():GetAlignment() < 2 then
        local mileStoneNode = self:GetHeaderLabel("Milestones")
        local mileStoneNodes = mileStoneNode:GetChildNodes()
        for k, v in spairs(self.travelSkills, function(t, a, b) return (tonumber(string.match(a, "(%d+)")) or 0) < (tonumber(string.match(b, "(%d+)")) or 0) end) do
            if string.find(k, "Milestone") then
                mileStoneNodes:Add(self:GetSkillLabel(k, v.Skill_Code, false))
            end
        end
        mileStoneNode.count = 16
        mileStoneNode:HandleText("Milestones")
        self.rootNodes:Add(mileStoneNode)
    end

    self:PopulateRegionNodes(1)
    self:PopulateRegionNodes(2)
    self:PopulateRegionNodes(3)
    self:PopulateRegionNodes(4)
    self:PopulateRegionNodes(5)
end

function TravelWindow:PopulateRegionNodes(region)
    local regionNode = self:GetHeaderLabel("Region " .. tostring(region))
    local regionNodes = regionNode:GetChildNodes()
    local count = 0
    for k, v in spairs(self.travelSkills, function(t, a, b) return self:GetDestinationName(a) < self:GetDestinationName(b) end) do
        if (k == "Return Home" and Turbine.Gameplay.LocalPlayer.GetInstance():GetClass() == Turbine.Gameplay.Class.Beorning or k ~= "Return Home") and v.Region == region and SkillEventHandler:SkillExists(k) then
            regionNodes:Add(self:GetSkillLabel(k, v.Skill_Code, false))
            count = count + 1
        end
    end

    regionNode.count = count
    regionNode:HandleText("Region " .. tostring(region))

    if count > 0 then
        self.rootNodes:Add(regionNode)
    end
end 

function TravelWindow:PopulateRegionNodesIcons(region)
    local regionNode = self:GetHeaderLabel("Region " .. tostring(region))
    local regionNodes = regionNode:GetChildNodes()

    local icons = {}
    for k, v in spairs(self.travelSkills, function(t, a, b) return self:GetDestinationName(a) < self:GetDestinationName(b) end) do
        if (k == "Return Home" and Turbine.Gameplay.LocalPlayer.GetInstance():GetClass() == Turbine.Gameplay.Class.Beorning or k ~= "Return Home") and v.Region == region and SkillEventHandler:SkillExists(k) then
            table.insert(icons, self:GetSkillLabel(k, v.Skill_Code, true))
        end
    end

    local itemCount = tablelength(icons)

    local TreeNode = Turbine.UI.TreeNode()
    TreeNode:SetWidth(self:GetWidth() - 50)
    TreeNode:SetHeight(math.ceil((itemCount * 35) / TreeNode:GetWidth()) * 35)
    TreeNode.ListBox = true

    TreeNode.listBox = Turbine.UI.ListBox()
    TreeNode.listBox:SetParent(TreeNode)
    TreeNode.listBox:SetSize(TreeNode:GetWidth(), TreeNode:GetHeight())
    TreeNode.listBox:SetOrientation(Turbine.UI.Orientation.Horizontal)
    TreeNode.listBox:SetMaxColumns(math.floor(TreeNode:GetWidth()/35))

    for _, v in pairs(icons) do
        TreeNode.listBox:AddItem(v)
    end

    regionNode.count = itemCount
    regionNode:HandleText("Region " .. tostring(region))

    if itemCount > 0 then
        regionNodes:Add(TreeNode)
        self.rootNodes:Add(regionNode)
    end
end

function TravelWindow:GetDestinationName(name)
    if string.find(name, "Return to") then
        return string.match(name, "Return to (.*)"):gsub("the ", "")
    elseif string.find(name, "Muster [iat][nto]") then
        return string.match(name, "Muster [iat][nto] (.*)"):gsub("the ", "")
    elseif string.find(name, "Guide to") then
        return string.match(name, "Guide to (.*)"):gsub("the ", "")
    elseif string.find(name, "Journey to") then
        return string.match(name, "Journey to (.*)"):gsub("the ", "")
    elseif string.find(name, "Map to") then
        return string.match(name, "Map to (.*)") or name
    else
        return name
    end
end

function TravelWindow:GetHeaderLabel(text)
    local TreeNode = Turbine.UI.TreeNode()
    TreeNode:SetSize(self:GetWidth() - 50, 24)
    --TreeNode:SetBackColor(Turbine.UI.Color.Black)
    TreeNode.Selected = false
    TreeNode.name = text

    TreeNode.Inner = Turbine.UI.Label()
    TreeNode.Inner:SetParent(TreeNode)
    TreeNode.Inner:SetPosition(2, 2)
    TreeNode.Inner:SetSize(self:GetWidth() - 50, 20)
    --TreeNode.Inner:SetBackColor(Turbine.UI.Color.DarkSlateGray)
    TreeNode.Inner:SetMouseVisible(false)
    TreeNode.Inner:SetText("< " .. tostring(text))

        TreeNode.count = 0

    TreeNode.MouseClick = function()
        TreeNode.HandleText(TreeNode, text)
    end



    TreeNode.HandleText = function(sender, text)
        if TreeNode:IsExpanded() then
            TreeNode.Inner:SetText("> " .. tostring(text) .. " (" .. tostring(TreeNode.count) .. ")")
        else
            TreeNode.Inner:SetText("< " .. tostring(text) .. " (" .. tostring(TreeNode.count) .. ")")
        end
    end

    return TreeNode
end

function TravelWindow:GetSkillLabel(text, code, small)
    local TreeNode = Turbine.UI.TreeNode()
    TreeNode:SetSize(small and 35 or self:GetWidth() - 50, 35)
    --TreeNode:SetBackColor(Turbine.UI.Color.Black)
    TreeNode.Selected = false
    TreeNode.name = text

    TreeNode.QuickSlot = Turbine.UI.Lotro.Quickslot()
    TreeNode.QuickSlot:SetParent(TreeNode)
    TreeNode.QuickSlot:SetShortcut(Turbine.UI.Lotro.Shortcut(Turbine.UI.Lotro.ShortcutType.Skill, code))

    TreeNode.Inner = Turbine.UI.Label()
    TreeNode.Inner:SetParent(TreeNode)
    TreeNode.Inner:SetPosition(42, 2)
    TreeNode.Inner:SetSize(self:GetWidth() - 50 - 40, 35)
    --TreeNode.Inner:SetBackColor(Turbine.UI.Color.DarkSlateGray)
    TreeNode.Inner:SetMouseVisible(false)
    TreeNode.Inner:SetText(text)
    TreeNode.Inner:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleLeft)

    return TreeNode
end

function TravelWindow:Format()
    self.iconCheckBox:SetSize(80, 20)
    self.TreeView:SetSize(self:GetWidth() - 40, self:GetHeight() - self.searchBox:GetHeight() - self.searchBox:GetTop() - 40)
    self.ScrollBar:SetHeight(self.TreeView :GetHeight())
    self.ScrollBar:SetLeft(self.TreeView:GetWidth() + self.TreeView:GetLeft())
    self.searchBox:SetSize(self:GetWidth() - self.iconCheckBox:GetWidth() - 40, 19)
    self.iconCheckBox:SetPosition(self.searchBox:GetWidth() + self.searchBox:GetLeft() + 5, self.searchBox:GetTop())

    for i = 1, self.rootNodes:GetCount() do
        local HeaderNode = self.rootNodes:Get(i):GetChildNodes()
        for j = 1, HeaderNode:GetCount() do
            local TreeNode = HeaderNode:Get(j)
            if TreeNode and TreeNode.ListBox and TreeNode.listBox then
                TreeNode:SetWidth(self:GetWidth() - 50)
                TreeNode:SetHeight(math.ceil((TreeNode.listBox:GetItemCount() * 35) / TreeNode:GetWidth()) * 35)
                TreeNode.listBox:SetSize(TreeNode:GetWidth(), TreeNode:GetHeight())
                TreeNode.listBox:SetMaxColumns(math.floor(TreeNode:GetWidth()/35))
            end
        end
    end
end