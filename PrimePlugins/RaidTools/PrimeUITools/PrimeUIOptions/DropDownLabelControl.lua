DropdownControl = class(Turbine.UI.Control)
function DropdownControl:Constructor(parent, width, y, args)
    Turbine.UI.Control.Constructor(self)
    self:SetParent(parent)
    self:SetMouseVisible(false)
    self:SetPosition(0, y)
    self:SetBackColorBlendMode(Turbine.UI.BlendMode.Overlay)
    self:SetVisible(true)

    self.width = width

    self.lastTime = Turbine.Engine.GetGameTime()

    self.dropdownBackground = Turbine.UI.Control()
    self.dropdownBackground:SetParent(self)
    self.dropdownBackground:SetPosition(0, 0)
    self.dropdownBackground:SetBackColor(Turbine.UI.Color.Black)

	self.dropdownSelectedBackgroundInner = Turbine.UI.Control()
	self.dropdownSelectedBackgroundInner:SetParent(self.dropdownBackground)
	self.dropdownSelectedBackgroundInner:SetPosition(2, 2)
	self.dropdownSelectedBackgroundInner:SetBackColor(Turbine.UI.Color.Gray)
	self.dropdownSelectedBackgroundInner:SetMouseVisible(true)


	self.dropdownSelectedItemLabel = Turbine.UI.Label()
	self.dropdownSelectedItemLabel:SetParent(self.dropdownSelectedBackgroundInner)
	--self.dropdownSelectedItemLabel:SetForeColor(Turbine.UI.Color(230/255, 200/255, 130/255))
    self.dropdownSelectedItemLabel:SetForeColor(Turbine.UI.Color.White)
	self.dropdownSelectedItemLabel:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
	self.dropdownSelectedItemLabel:SetFont(Turbine.UI.Lotro.Font.TrajanPro14)
	self.dropdownSelectedItemLabel:SetMultiline(false)
	self.dropdownSelectedItemLabel:SetMouseVisible(false)
	self.dropdownSelectedItemLabel:SetText(args.Text)

    self.dropdownArrow = Turbine.UI.Control()
	self.dropdownArrow:SetParent(self.dropdownSelectedBackgroundInner)
	self.dropdownArrow:SetSize(14, 14)

	self.dropdownArrow:SetBackground(0x41007e1b)
	self.dropdownArrow:SetBlendMode(Turbine.UI.BlendMode.AlphaBlend)
	self.dropdownArrow:SetMouseVisible(false)

    self.dropdownSelectedBackgroundInner.MouseEnter = function()
        self.dropdownArrow:SetBackground(0x41007e18)
        self.dropdownSelectedItemLabel:SetForeColor(Turbine.UI.Color(240/255, 220/255, 150/255))
    end

    self.dropdownSelectedBackgroundInner.MouseLeave = function()
        self.dropdownArrow:SetBackground(0x41007e1b)
        self.dropdownSelectedItemLabel:SetForeColor(Turbine.UI.Color.White)
    end

    self.dropdownListBoxWindow = Turbine.UI.Window()
    self.dropdownListBoxWindow:SetSize(self.width, 200)
    self.dropdownListBoxWindow:SetBackColor(Turbine.UI.Color.Black)
    self.dropdownListBoxWindow:SetVisible(false)

    self.dropdownSelectedBackgroundInner.MouseClick = function()
        
        --self.dropdownListBoxWindow:SetPosition(self:PointToClient(0, self.dropdownBackground:GetHeight()))
        if not self.dropdownListBoxWindow:IsVisible() then
            if self.lastTime < Turbine.Engine.GetGameTime() then
                self.dropdownListBoxWindow:SetVisible(not self.dropdownListBoxWindow:IsVisible())
                local one, two = self:PointToScreen(0, self.dropdownBackground:GetHeight())
                self.dropdownListBoxWindow:SetPosition(one, two)
                self.dropdownListBoxWindow:SetZOrder(99)
                self.dropdownListBoxWindow:Activate()

            end
        else
            self.dropdownListBoxWindow:SetVisible(not self.dropdownListBoxWindow:IsVisible())

        end
    end
    self.dropdownListBoxWindow.Deactivated = function()
        self.dropdownListBoxWindow:SetVisible(false)
        self.lastTime = Turbine.Engine.GetGameTime() + 0.2
    end


    self.dropdownListBox = Turbine.UI.ListBox()
    self.dropdownListBox:SetParent(self.dropdownListBoxWindow)
    self.dropdownListBox:SetSize(self.dropdownListBoxWindow:GetWidth() - 4 - 10, self.dropdownListBoxWindow:GetHeight() - 4)
    self.dropdownListBox:SetPosition(2, 2)
    self.dropdownListBox:SetBackColor(Turbine.UI.Color.Gray)
    self.dropdownListBox:SetVisible(true)

    self.dropdownScrollbarBackground = Turbine.UI.Control()
    self.dropdownScrollbarBackground:SetParent(self.dropdownListBoxWindow)
    self.dropdownScrollbarBackground:SetBackColor(Turbine.UI.Color.Gray)
    self.dropdownScrollbarBackground:SetVisible(true)

    self.dropdownScrollbar = Turbine.UI.Lotro.ScrollBar()
    self.dropdownScrollbar:SetParent(self.dropdownListBoxWindow)
    self.dropdownScrollbar:SetSize(10, self.dropdownListBoxWindow:GetHeight() - 4)

    self.dropdownScrollbar:SetOrientation(Turbine.UI.Orientation.Vertical)
    self.dropdownScrollbar:SetBackColor(Turbine.UI.Color.Gray)
    self.dropdownScrollbar:SetVisible(true)
    self.dropdownListBox:SetVerticalScrollBar(self.dropdownScrollbar)

    local sortedKeys = {}
    for key, value in pairs(args.Items) do table.insert(sortedKeys, key) end
    table.sort(sortedKeys)
    
    self:CreateMenu(args, sortedKeys)

    self:SetWidth(self.width)
    self:Format()
end

function DropdownControl:CreateMenu(args, sortedKeys)
    for key, name in pairs(sortedKeys) do
        self.dropdownListBox:AddItem(self:CreateMenuItem(name, args.Items[name]))
    end
end

function DropdownControl:CreateMenuItem(name, value)
    local itemLabel = Turbine.UI.Label()
    itemLabel:SetText(name)
    itemLabel:SetSize(self.width - 4, 20)
    itemLabel:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)

    itemLabel.MouseEnter = function()
        --itemLabel:SetForeColor(Turbine.UI.Color.Black)
        itemLabel:SetForeColor(Turbine.UI.Color(230/255, 200/255, 130/255))
    end

    itemLabel.MouseLeave = function()
        itemLabel:SetForeColor(Turbine.UI.Color.White)
    end

    itemLabel.MouseClick = function()
        self.class = name
        self.dropdownSelectedItemLabel:SetText(name)
        self.dropdownListBoxWindow:SetVisible(false)
        self:ValueChanged()
    end

    return itemLabel
end

function DropdownControl:ValueChanged()

end

function DropdownControl:Format()
    --self.dropdownSelectedItemLabel:SetSize(self.width * .3, 20)
    self.dropdownBackground:SetSize(self:GetWidth(), 20)
    self.dropdownSelectedBackgroundInner:SetSize(self.dropdownBackground:GetWidth() - 4 , self.dropdownBackground:GetHeight() - 4)
    self.dropdownSelectedItemLabel:SetSize(self.dropdownSelectedBackgroundInner:GetWidth() - 15, self.dropdownSelectedBackgroundInner:GetHeight())
    self.dropdownArrow:SetPosition(self.dropdownSelectedBackgroundInner:GetWidth() - 15, 0)
    self.dropdownListBoxWindow:SetSize(self:GetWidth(), math.min(20 * self.dropdownListBox:GetItemCount(), 200))
    self.dropdownListBox:SetSize(self.dropdownListBoxWindow:GetWidth() - 4 - 10, self.dropdownListBoxWindow:GetHeight() - 4)
    self.dropdownScrollbarBackground:SetSize(10, self.dropdownListBoxWindow:GetHeight() - 4)
    self.dropdownScrollbarBackground:SetPosition(self.dropdownListBoxWindow:GetWidth() - 2 - 10, 2)
    self.dropdownScrollbar:SetSize(10, self.dropdownListBoxWindow:GetHeight() - 4)
    self.dropdownScrollbar:SetPosition(self.dropdownListBoxWindow:GetWidth() - 2 - 10, 2)

    for i = 1, self.dropdownListBox:GetItemCount() do
        self.dropdownListBox:GetItem(i):SetWidth(self:GetWidth())
    end
end

function DropdownControl:GetValue()
    return tostring(self.dropdownSelectedItemLabel:GetText())
end

function DropdownControl:SetValue(value)
    self.dropdownSelectedItemLabel:SetText(tostring(value))
end

function DropdownControl:Unload()
    self.dropdownListBoxWindow:SetParent(nil)
    self:SetParent(nil)
end