CategoryOptions = class(Turbine.UI.Control)
function CategoryOptions:Constructor(parent)
    local width = 750
    local height = 480
    local font = Settings.LOFont
    local colour = Turbine.UI.Color(1, 0, 0)
    Turbine.UI.Control.Constructor(self)
    self:SetSize(width,height)
    self:SetParent(parent)
    self:SetPosition(0,0)
    self:SetWantsKeyEvents(true)
    self:SetVisible(false)
    --self:SetBackColor(colour)

    self.categoryTreeviewWidth = 240

    self.selectedCategory = nil

    self.sortFunction = function(object1, object2)
        if string.lower(object1.name) >= string.lower(object2.name) then 
            return 1
        else
            return -1
        end
    end

    -- MAIN
    self.categoryLabel = Turbine.UI.Label()
    self.categoryLabel:SetParent(self)
    self.categoryLabel:SetPosition(0, 30)
    self.categoryLabel:SetSize(self.categoryTreeviewWidth, 20)
    self.categoryLabel:SetText("Current Categories:")

    self.categoryTreeview = Turbine.UI.TreeView()
    self.categoryTreeview:SetParent(self)
    --self.categoryTreeview:SetBackColor(Turbine.UI.Color.Blue)
    self.categoryTreeview:SetPosition(0, 50)
    self.categoryTreeview:SetSize(self.categoryTreeviewWidth, height - self.categoryTreeview:GetTop())

    self.categoryTreeviewScrollbar = Turbine.UI.Lotro.ScrollBar()
    self.categoryTreeviewScrollbar:SetOrientation(Turbine.UI.Orientation.Vertical)
	self.categoryTreeviewScrollbar:SetParent(self)
    self.categoryTreeviewScrollbar:SetSize(10, self.categoryTreeview:GetHeight())
    self.categoryTreeviewScrollbar:SetPosition(self.categoryTreeview:GetLeft() + self.categoryTreeview:GetWidth() , self.categoryTreeview:GetTop())

    self.categoryTreeview:SetVerticalScrollBar(self.categoryTreeviewScrollbar)
    
    self.categoryTreeNodes = self.categoryTreeview:GetNodes()

    self.categoryTreeview:SetSortMethod(self.sortFunction)

    -- SUB
    self.subCategoryLabel = Turbine.UI.Label()
    self.subCategoryLabel:SetParent(self)
    self.subCategoryLabel:SetPosition(self.categoryLabel:GetLeft() + self.categoryLabel:GetWidth() + 10, 30)
    self.subCategoryLabel:SetSize(self.categoryTreeviewWidth, 20)
    self.subCategoryLabel:SetText("Sub Categories:")

    self.subCategoryTreeview = Turbine.UI.TreeView()
    self.subCategoryTreeview:SetParent(self)
    --self.subCategoryTreeview:SetBackColor(Turbine.UI.Color.Blue)
    self.subCategoryTreeview:SetPosition(self.categoryTreeviewScrollbar:GetLeft() + self.categoryTreeviewScrollbar:GetWidth(), 50)
    self.subCategoryTreeview:SetSize(self.categoryTreeviewWidth, height - self.subCategoryTreeview:GetTop())

    self.subCategoryTreeviewScrollbar = Turbine.UI.Lotro.ScrollBar()
    self.subCategoryTreeviewScrollbar:SetOrientation(Turbine.UI.Orientation.Vertical)
	self.subCategoryTreeviewScrollbar:SetParent(self)
    self.subCategoryTreeviewScrollbar:SetSize(10, self.subCategoryTreeview:GetHeight())
    self.subCategoryTreeviewScrollbar:SetPosition(self.subCategoryTreeview:GetLeft() + self.subCategoryTreeview:GetWidth() , self.subCategoryTreeview:GetTop())

    self.subCategoryTreeview:SetVerticalScrollBar(self.subCategoryTreeviewScrollbar)
    
    self.subCategoryTreeNodes = self.subCategoryTreeview:GetNodes()
    
    self.subCategoryTreeview:SetSortMethod(self.sortFunction)

    -- MISSING
    self.missingCategoryLabel = Turbine.UI.Label()
    self.missingCategoryLabel:SetParent(self)
    self.missingCategoryLabel:SetPosition(self.subCategoryLabel:GetLeft() + self.subCategoryLabel:GetWidth() + 10, 30)
    self.missingCategoryLabel:SetSize(self.categoryTreeviewWidth, 20)
    self.missingCategoryLabel:SetText("Missing Categories:")

    self.missingCategoryTreeview = Turbine.UI.TreeView()
    self.missingCategoryTreeview:SetParent(self)
    --self.missingCategoryTreeview:SetBackColor(Turbine.UI.Color.Blue)
    self.missingCategoryTreeview:SetPosition(self.subCategoryTreeviewScrollbar:GetLeft() + self.subCategoryTreeviewScrollbar:GetWidth(), 50)
    self.missingCategoryTreeview:SetSize(self.categoryTreeviewWidth, height - self.missingCategoryTreeview:GetTop())

    self.missingCategoryTreeviewScrollbar = Turbine.UI.Lotro.ScrollBar()
    self.missingCategoryTreeviewScrollbar:SetOrientation(Turbine.UI.Orientation.Vertical)
	self.missingCategoryTreeviewScrollbar:SetParent(self)
    self.missingCategoryTreeviewScrollbar:SetSize(10, self.missingCategoryTreeview:GetHeight())
    self.missingCategoryTreeviewScrollbar:SetPosition(self.missingCategoryTreeview:GetLeft() + self.missingCategoryTreeview:GetWidth() , self.missingCategoryTreeview:GetTop())

    self.missingCategoryTreeview:SetVerticalScrollBar(self.missingCategoryTreeviewScrollbar)
    
    self.missingCategoryTreeNodes = self.missingCategoryTreeview:GetNodes()
    
    self.missingCategoryTreeview:SetSortMethod(self.sortFunction)



    -- SETUP
    self:GenBase()
    self:GetMissingITems()

    self.selectedCategorylabel = Turbine.UI.Label()
    self.selectedCategorylabel:SetParent(self)
    self.selectedCategorylabel:SetPosition(0, 0)-- self.categoryTreeview:GetTop() + self.categoryTreeview:GetHeight())
    self.selectedCategorylabel:SetSize(self.categoryTreeviewWidth, 20)
    self.selectedCategorylabel:SetText("Selected Category: NONE")

    self.removeCurrentCategory = Turbine.UI.Lotro.Button()
    self.removeCurrentCategory:SetParent(self)
    self.removeCurrentCategory:SetPosition(self.categoryTreeviewWidth, 0)-- self.categoryTreeview:GetTop() + self.categoryTreeview:GetHeight())
    self.removeCurrentCategory:SetSize(self.categoryTreeviewWidth - 40, 20)
    self.removeCurrentCategory:SetText("Remove Selected Category")
    self.removeCurrentCategory.Click = function()
        if self.selectedCategory ~= nil and _G.BaseCategories[self.selectedCategory] then
            _G.BaseCategories[self.selectedCategory] = nil
            self.selectedCategory = nil
            self.subCategoryTreeNodes:Clear()
            self.categoryTreeNodes:Clear()
            self:GenBase()
            self.selectedCategorylabel:SetText("Selected Category: NONE")
            self:GetMissingITems()
        end
    end

    self.addTextbox = Turbine.UI.Lotro.TextBox()
    self.addTextbox:SetParent(self)
    self.addTextbox:SetSize(self.categoryTreeviewWidth - 40, 20)
    self.addTextbox:SetPosition(width - 40 - self.addTextbox:GetWidth(), 0)
    self.addTextbox:SetText("")

    self.addCategory = Turbine.UI.Lotro.Button()
    self.addCategory:SetParent(self)
    self.addCategory:SetPosition(width - 40, 0)
    self.addCategory:SetSize(40, 20)
    self.addCategory:SetText("Add")
    self.addCategory.Click = function()
        if not _G.BaseCategories[tostring(self.addTextbox:GetText())] then
            _G.BaseCategories[tostring(self.addTextbox:GetText())] = {}
            self.categoryTreeNodes:Clear()
            self:SetNewCategorySelected(self.addTextbox:GetText())
            self:GenBase()
        end
    end
end

function CategoryOptions:GenBase()
    local baseCategories = _G.BaseCategories
    for k, v in pairs(baseCategories) do
        local TreeNode = self:CreateItem(k)

        TreeNode.MouseClick = function()
            self:SetNewCategorySelected(TreeNode.name)
            TreeNode.Selected = true
            TreeNode.Inner:SetBackColor(Turbine.UI.Color.SlateBlue)
        end

        if self.selectedCategory == k then
            TreeNode.MouseClick()
        end

        self.categoryTreeNodes:Add(TreeNode)
    end
end

function CategoryOptions:GetMissingITems()
    local missingItems = GetCategories()

    for _, categoryTable in pairs(_G.BaseCategories) do
        for _, category in pairs(categoryTable) do
            missingItems[category] = nil
        end
    end

    self.missingCategoryTreeNodes:Clear()
    for k, v in pairs(missingItems) do
        local TreeNode = self:CreateItem(string.format("[%s] %s", k, v))

        TreeNode.MouseClick = function()
            if self.selectedCategory ~= nil and _G.BaseCategories[self.selectedCategory] then
                table.insert(_G.BaseCategories[self.selectedCategory], k)
                self:SetNewCategorySelected(self.selectedCategory)
                self:GetMissingITems()
            end
        end

        self.missingCategoryTreeNodes:Add(TreeNode)
    end
end

function CategoryOptions:SetNewCategorySelected(name)
    for i = 1, self.categoryTreeNodes:GetCount(), 1 do
        self.categoryTreeNodes:Get(i).Selected = false
        self.categoryTreeNodes:Get(i).Inner:SetBackColor(Turbine.UI.Color.DarkSlateGray)
    end
    self.selectedCategory = name

    self.selectedCategorylabel:SetText(string.format("Selected Category: %s", name))

    self.subCategoryTreeNodes:Clear()

    local categories = GetCategories()
    local base = _G.BaseCategories
    if base[name] then
        for k, v in pairs(base[name]) do
            local TreeNode = self:CreateItem(string.format("[%s] %s", v, categories[v]))

            TreeNode.MouseClick = function()
                for kk, vv in pairs(_G.BaseCategories[name]) do
                    if vv == v then
                        _G.BaseCategories[name][kk] = nil
                    end
                end

                self:SetNewCategorySelected(name)
                self:GetMissingITems()
            end
            self.subCategoryTreeNodes:Add(TreeNode)
        end
    end
end

function CategoryOptions:CreateItem(text)
    local TreeNode = Turbine.UI.TreeNode()
    TreeNode:SetSize(self.categoryTreeviewWidth, 24)
    TreeNode:SetBackColor(Turbine.UI.Color.Black)
    TreeNode.Selected = false
    TreeNode.name = text

    TreeNode.Inner = Turbine.UI.Label()
    TreeNode.Inner:SetParent(TreeNode)
    TreeNode.Inner:SetPosition(2, 2)
    TreeNode.Inner:SetSize(self.categoryTreeviewWidth - 4, 24 - 4)
    TreeNode.Inner:SetBackColor(Turbine.UI.Color.DarkSlateGray)
    TreeNode.Inner:SetMouseVisible(false)
    TreeNode.Inner:SetText(text)

    TreeNode.MouseEnter = function()
        if not TreeNode.Selected then
            TreeNode.Inner:SetBackColor(Turbine.UI.Color.SlateGray)
        end
    end

    TreeNode.MouseLeave = function()
        if not TreeNode.Selected then
            TreeNode.Inner:SetBackColor(Turbine.UI.Color.DarkSlateGray)
        end
    end

    return TreeNode
end