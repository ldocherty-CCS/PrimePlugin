MobOverview = class(Turbine.UI.Lotro.Window)
function MobOverview:Constructor()
    Turbine.UI.Lotro.Window.Constructor(self)
    self:SetSize(800, 800)
    self:SetPosition(math.floor(Turbine.UI.Display.GetWidth() / 2 - (self:GetWidth() /2)), math.floor(Turbine.UI.Display.GetHeight() / 2 - (self:GetHeight() /2)))
    self:SetVisible(true)
    self:SetText("Mob Data")

    import "PrimePlugins.RaidTools.Data.MobData"
    local mobData =  PrimePlugins.RaidTools.Data.GetMobData()

    self.TreeView = Turbine.UI.TreeView()
    self.TreeView:SetParent(self)
    self.TreeView:SetSize(700 - 10, 700)
    self.TreeView:SetPosition(50, 50)
    self.TreeView:SetVisible(true)
    self.TreeView:SetIndentationWidth(20)

    self.TreeViewScrollbar = Turbine.UI.Lotro.ScrollBar()
    self.TreeViewScrollbar:SetParent(self)
    self.TreeViewScrollbar:SetSize(10, 700)
    self.TreeViewScrollbar:SetPosition(750, 50)
    self.TreeViewScrollbar:SetOrientation(Turbine.UI.Orientation.Vertical)
    self.TreeViewScrollbar:SetVisible(true)

    self.TreeView:SetVerticalScrollBar(self.TreeViewScrollbar)

    self.Nodes = self.TreeView:GetNodes()

    self.treeFunction = function(nodes, table)
        for k, v in spairs(table, function(t, a, b) return tostring(a) < tostring(b) end) do
            if k ~= "Unassigned" then
                if type(v) == "table" then
                    local node = MobNode(k, true)

                    self.treeFunction(node:GetChildNodes(), v)

                    nodes:Add(node)
                else
                    nodes:Add(MobNode(v, false))
                end
            end

        end
    end

    local keys = {}

    for k, v in pairs(mobData) do
        keys[k] = k
    end

    local dropdown = PrimePlugins.RaidTools.PrimeUITools.PrimeUIOptions.DropdownControl(self, 300, 20, {
        ["Type"] = "Dropdown",
        ["Text"] = "Select Category",
        ["Items"] = keys})

    dropdown:SetPosition(250, 30)
    dropdown.ValueChanged = function()
        local val = dropdown:GetValue()
        if mobData[val] then
            self.Nodes:Clear()
            self.treeFunction(self.Nodes, mobData[val])
        end
    end

    --dropdown:SetVisible(true)

    --[[

    for k, v in pairs(mobData) do
        if type(v) == "table" then
            local node = MobNode(k)
            local childNodes = node:GetChildNodes()
            --self.treeFunction(node:GetChildNodes(), v)
            for kk, vv in pairs(v) do
                local nodenode = MobNode(kk)
                childNodes:Add(nodenode)
            end
            self.Nodes:Add(node)
        else
            local node = MobNode(v)
            self.Nodes:Add(node)
        end
    end
    --]]

    --self.treeFunction(self.Nodes, mobData)

    self.Closed = function()
        self:SetParent(nil)
    end

end

MobNode = class(Turbine.UI.TreeNode)
function MobNode:Constructor(text, final)
    Turbine.UI.TreeNode.Constructor(self)
    self:SetSize(500, 20)

    self.label = Turbine.UI.Label()
    self.label:SetParent(self)
    self.label:SetSize(self:GetWidth() - 20, self:GetHeight())
    if final then
        self.label:SetFont(Turbine.UI.Lotro.Font.FixedSys15)
    end
    self.label:SetLeft(20)
    self.label:SetText(text)
    self.label:SetMouseVisible(false)


    if final then
        self.tickLabel = Turbine.UI.Label()
        self.tickLabel:SetVisible(true)
        self.tickLabel:SetParent(self)
        self.tickLabel:SetSize(16, 16)
        self.tickLabel:SetPosition(0, 0)
        self.tickLabel:SetWantsKeyEvents(false)
        self.tickLabel:SetMouseVisible(false)
        self.tickLabel:SetBackground("PrimePlugins/RaidTools/Images/Plus.jpg")

        self.MouseClick = function()
            if self:IsExpanded() then
                self.tickLabel:SetBackground("PrimePlugins/RaidTools/Images/Min.jpg")
            else
                self.tickLabel:SetBackground("PrimePlugins/RaidTools/Images/Plus.jpg")
            end
        end
    end


end