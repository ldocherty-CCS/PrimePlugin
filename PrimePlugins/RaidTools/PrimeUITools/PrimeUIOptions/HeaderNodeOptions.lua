HeaderNode = class(Turbine.UI.TreeNode)
function HeaderNode:Constructor(width, text, alignment, font, backgroundColour)
    Turbine.UI.TreeNode.Constructor(self)
    self.width = width

    self:SetSize(self.width, 27)
    self:SetPosition(0, 0)
    self:SetMouseVisible(true)
    self:SetBackColor(Turbine.UI.Color.Black)

    self.innerBlock = Turbine.UI.Control()
    self.innerBlock:SetParent(self)
    self.innerBlock:SetSize(self.width, 25)
    self.innerBlock:SetPosition(1, 1)
    self.innerBlock:SetBackColor(backgroundColour or Turbine.UI.Color(0.01,0.31,0.31))
    self.innerBlock:SetMouseVisible(false)

    self.label = Turbine.UI.Label()
    self.label:SetParent(self.innerBlock)
    self.label:SetSize(width, 25)
    self.label:SetFont(font or Turbine.UI.Lotro.Font.BookAntiquaBold22)
    self.label:SetFontStyle(Turbine.UI.FontStyle.Outline)
    self.label:SetOutlineColor(Turbine.UI.Color.Black)
    self.label:SetTextAlignment(alignment or Turbine.UI.ContentAlignment.MiddleLeft)
    self.label:SetText(text)
    self.label:SetMouseVisible(false)

    self.SizeChanged = function ()
        self.width = self:GetWidth()
        self:Format()
    end
end

function HeaderNode:Format()
    self.innerBlock:SetSize(self:GetWidth(), 25)
    self.label:SetSize(self:GetWidth(), 25)
end

function HeaderNode:Unload()
    if self.label then self.label:SetParent(nil) end
    if self.innerBlock then self.innerBlock:SetParent(nil) end
    for key, _ in pairs(self) do
        self[key] = nil
    end
end

function SingleColourOptions(parent, width, text, currentValue, func, index)
    local y = 0
    if index then
        y = (index - 1) * 130
    end
    local valuebar = Turbine.UI.TreeNode()
    valuebar:SetParent(parent)
    if width < 430 then
        valuebar:SetSize(width, 200)
    else
        valuebar:SetSize(width, 130)
    end
    valuebar:SetPosition(0, y)
    valuebar:SetMouseVisible(false)
    valuebar:SetBackColor(Turbine.UI.Color(0.01,0.31,0.31))

    valuebar.fontColour = Turbine.UI.Color.Black

    valuebar.labelBorder = Turbine.UI.Control()
    valuebar.labelBorder:SetParent(valuebar)
    valuebar.labelBorder:SetSize(250, 24)
    valuebar.labelBorder:SetMouseVisible(false)
    valuebar.labelBorder:SetPosition(5, 5)
    valuebar.labelBorder:SetBackColorBlendMode(Turbine.UI.BlendMode.Overlay)
    valuebar.labelBorder:SetBackColor(Turbine.UI.Color.Black)

    valuebar.label = Turbine.UI.Label()
	valuebar.label:SetParent(valuebar.labelBorder)
	valuebar.label:SetSize(250 - 4, 20)
	valuebar.label:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
	valuebar.label:SetPosition(2, 2)
    valuebar.label:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleLeft)
    valuebar.label:SetForeColor(valuebar.fontColour)
    valuebar.label:SetBackColor(Turbine.UI.Color.DarkGray)
    valuebar.label:SetText(string.format("  %s", text))

    valuebar.currentBorder = Turbine.UI.Control()
    valuebar.currentBorder:SetParent(valuebar)
    valuebar.currentBorder:SetSize(110 + 4, 36 + 4)
    valuebar.currentBorder:SetMouseVisible(false)
    valuebar.currentBorder:SetPosition(365, 30)
    if width < 430 then
        valuebar.currentBorder:SetPosition(0, 140)
    else
        valuebar.currentBorder:SetPosition(365, 30)
    end
    valuebar.currentBorder:SetBackColorBlendMode(Turbine.UI.BlendMode.Overlay)
    valuebar.currentBorder:SetBackColor(Turbine.UI.Color.Black)

    valuebar.currentBackground = Turbine.UI.Control()
    valuebar.currentBackground:SetParent(valuebar.currentBorder)
    valuebar.currentBackground:SetSize(110, 36)
    valuebar.currentBackground:SetMouseVisible(false)
    valuebar.currentBackground:SetPosition(2, 2)
    valuebar.currentBackground:SetBackColorBlendMode(Turbine.UI.BlendMode.Overlay)
    valuebar.currentBackground:SetBackColor(Turbine.UI.Color.DarkGray)

    valuebar.currentLabel = Turbine.UI.Label()
	valuebar.currentLabel:SetParent(valuebar.currentBackground)
	valuebar.currentLabel:SetSize(60, 20)
	valuebar.currentLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
	valuebar.currentLabel:SetPosition(0, 10)
    valuebar.currentLabel:SetForeColor(valuebar.fontColour)
    valuebar.currentLabel:SetText("Current:")

    valuebar.CurrentBackground = Turbine.UI.Control()
    valuebar.CurrentBackground:SetParent(valuebar.currentBackground)
    valuebar.CurrentBackground:SetSize(32, 32)
    valuebar.CurrentBackground:SetMouseVisible(false)
    valuebar.CurrentBackground:SetPosition(70, 2)
    valuebar.CurrentBackground:SetBackColorBlendMode(Turbine.UI.BlendMode.Overlay)
    valuebar.CurrentBackground:SetBackColor(Turbine.UI.Color.Black)

    valuebar.Current = Turbine.UI.Control()
    valuebar.Current:SetParent(valuebar.CurrentBackground)
    valuebar.Current:SetSize(28, 28)
    valuebar.Current:SetMouseVisible(false)
    valuebar.Current:SetPosition(2, 2)
    valuebar.Current:SetBackColorBlendMode(Turbine.UI.BlendMode.Overlay)
    valuebar.Current:SetBackColor(Turbine.UI.Color(currentValue[1], currentValue[2], currentValue[3], currentValue[4]))

    valuebar.newBorder = Turbine.UI.Control()
    valuebar.newBorder:SetParent(valuebar)
    valuebar.newBorder:SetSize(110 + 4, 36 + 4)
    valuebar.newBorder:SetMouseVisible(false)
    if width < 430 then
        valuebar.newBorder:SetPosition(200, 140)
    else
        valuebar.newBorder:SetPosition(365, 84)
    end
    valuebar.newBorder:SetBackColorBlendMode(Turbine.UI.BlendMode.Overlay)
    valuebar.newBorder:SetBackColor(Turbine.UI.Color.Black)

    valuebar.newBackground = Turbine.UI.Control()
    valuebar.newBackground:SetParent(valuebar.newBorder)
    valuebar.newBackground:SetSize(110, 36)
    valuebar.newBackground:SetMouseVisible(false)
    valuebar.newBackground:SetPosition(2, 2)
    valuebar.newBackground:SetBackColorBlendMode(Turbine.UI.BlendMode.Overlay)
    valuebar.newBackground:SetBackColor(Turbine.UI.Color.DarkGray)

    valuebar.newLabel = Turbine.UI.Label()
	valuebar.newLabel:SetParent(valuebar.newBackground)
	valuebar.newLabel:SetSize(60, 20)
	valuebar.newLabel:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
    valuebar.newLabel:SetForeColor(valuebar.fontColour)
	valuebar.newLabel:SetPosition(0, 10)
    valuebar.newLabel:SetText("New:")

    valuebar.ExampleBackground = Turbine.UI.Control()
    valuebar.ExampleBackground:SetParent(valuebar.newBackground)
    valuebar.ExampleBackground:SetSize(32, 32)
    valuebar.ExampleBackground:SetMouseVisible(false)
    valuebar.ExampleBackground:SetPosition(70, 2)
    valuebar.ExampleBackground:SetBackColorBlendMode(Turbine.UI.BlendMode.Overlay)
    valuebar.ExampleBackground:SetBackColor(Turbine.UI.Color.Black)

    valuebar.Example = Turbine.UI.Control()
    valuebar.Example:SetParent(valuebar.ExampleBackground)
    valuebar.Example:SetSize(28, 28)
    valuebar.Example:SetMouseVisible(false)
    valuebar.Example:SetPosition(2, 2)
    valuebar.Example:SetBackColorBlendMode(Turbine.UI.BlendMode.Overlay)
    valuebar.Example:SetBackColor(Turbine.UI.Color(currentValue[1], currentValue[2], currentValue[3], currentValue[4]))

    valuebar.ScrollbarBackgroundBorder = Turbine.UI.Control()
    valuebar.ScrollbarBackgroundBorder:SetParent(valuebar)
    valuebar.ScrollbarBackgroundBorder:SetSize(350 + 4, 90 + 4)
    valuebar.ScrollbarBackgroundBorder:SetMouseVisible(false)
    valuebar.ScrollbarBackgroundBorder:SetPosition(5, 30)
    valuebar.ScrollbarBackgroundBorder:SetBackColorBlendMode(Turbine.UI.BlendMode.Overlay)
    valuebar.ScrollbarBackgroundBorder:SetBackColor(Turbine.UI.Color.Black)

    valuebar.ScrollbarBackground = Turbine.UI.Control()
    valuebar.ScrollbarBackground:SetParent(valuebar.ScrollbarBackgroundBorder)
    valuebar.ScrollbarBackground:SetSize(350, 90)
    valuebar.ScrollbarBackground:SetMouseVisible(false)
    valuebar.ScrollbarBackground:SetPosition(2, 2)
    valuebar.ScrollbarBackground:SetBackColorBlendMode(Turbine.UI.BlendMode.Overlay)
    valuebar.ScrollbarBackground:SetBackColor(Turbine.UI.Color.DarkGray)

    -- 1
    valuebar.scrollbar1 = Turbine.UI.Lotro.ScrollBar()
	valuebar.scrollbar1:SetParent(valuebar.ScrollbarBackground)
    valuebar.scrollbar1:SetValue(currentValue[1] * 100)
	valuebar.scrollbar1:SetSize(250, 10)
    valuebar.scrollbar1:SetOrientation(Turbine.UI.Orientation.Horizontal)
	valuebar.scrollbar1:SetPosition(10, 10)
    valuebar.scrollbar1:SetBackColorBlendMode(Turbine.UI.BlendMode.Overlay)
    valuebar.scrollbar1:SetBackColor(Turbine.UI.Color(currentValue[1], 0, 0, 0))

    valuebar.scrollbar1label = Turbine.UI.Label()
	valuebar.scrollbar1label:SetParent(valuebar.ScrollbarBackground)
	valuebar.scrollbar1label:SetSize(150, 20)
	valuebar.scrollbar1label:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
	valuebar.scrollbar1label:SetPosition(260, 5)
    valuebar.scrollbar1label:SetForeColor(valuebar.fontColour)
    valuebar.scrollbar1label:SetText("Alpha: " .. tostring(currentValue[1]))

    -- 2
    valuebar.scrollbar2 = Turbine.UI.Lotro.ScrollBar()
	valuebar.scrollbar2:SetParent(valuebar.ScrollbarBackground)
	valuebar.scrollbar2:SetSize(250, 10)
    valuebar.scrollbar2:SetOrientation(Turbine.UI.Orientation.Horizontal)
	valuebar.scrollbar2:SetPosition(10, 30)
    valuebar.scrollbar2:SetValue(currentValue[2] * 100)
    valuebar.scrollbar2:SetBackColorBlendMode(Turbine.UI.BlendMode.Overlay)
    valuebar.scrollbar2:SetBackColor(Turbine.UI.Color(1, currentValue[2], 0, 0))

    valuebar.scrollbar2label = Turbine.UI.Label()
	valuebar.scrollbar2label:SetParent(valuebar.ScrollbarBackground)
	valuebar.scrollbar2label:SetSize(150, 20)
	valuebar.scrollbar2label:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
	valuebar.scrollbar2label:SetPosition(260, 25)
    valuebar.scrollbar2label:SetForeColor(valuebar.fontColour)
    valuebar.scrollbar2label:SetText("Red: " .. tostring(currentValue[2]))
    
    -- 3
    valuebar.scrollbar3 = Turbine.UI.Lotro.ScrollBar()
	valuebar.scrollbar3:SetParent(valuebar.ScrollbarBackground)
	valuebar.scrollbar3:SetSize(250, 10)
    valuebar.scrollbar3:SetOrientation(Turbine.UI.Orientation.Horizontal)
	valuebar.scrollbar3:SetPosition(10, 50)
    valuebar.scrollbar3:SetValue(currentValue[3] * 100)
    valuebar.scrollbar3:SetBackColorBlendMode(Turbine.UI.BlendMode.Overlay)
    valuebar.scrollbar3:SetBackColor(Turbine.UI.Color(1, 0, currentValue[3], 0))

    valuebar.scrollbar3label = Turbine.UI.Label()
	valuebar.scrollbar3label:SetParent(valuebar.ScrollbarBackground)
	valuebar.scrollbar3label:SetSize(150, 20)
	valuebar.scrollbar3label:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
	valuebar.scrollbar3label:SetPosition(260, 45)
    valuebar.scrollbar3label:SetForeColor(valuebar.fontColour)
    valuebar.scrollbar3label:SetText("Green: " .. tostring(currentValue[3]))

    -- 4
    valuebar.scrollbar4 = Turbine.UI.Lotro.ScrollBar()
    valuebar.scrollbar4:SetParent(valuebar.ScrollbarBackground)
    valuebar.scrollbar4:SetSize(250, 10)
    valuebar.scrollbar4:SetOrientation(Turbine.UI.Orientation.Horizontal)
    valuebar.scrollbar4:SetPosition(10, 70)
    valuebar.scrollbar4:SetValue(currentValue[4] * 100)
    valuebar.scrollbar4:SetBackColorBlendMode(Turbine.UI.BlendMode.Overlay)
    valuebar.scrollbar4:SetBackColor(Turbine.UI.Color(1, 0, 0, currentValue[4]))

    valuebar.scrollbar4label = Turbine.UI.Label()
    valuebar.scrollbar4label:SetParent(valuebar.ScrollbarBackground)
    valuebar.scrollbar4label:SetSize(150, 20)
    valuebar.scrollbar4label:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
    valuebar.scrollbar4label:SetPosition(260, 65)
    valuebar.scrollbar4label:SetForeColor(valuebar.fontColour)
    valuebar.scrollbar4label:SetText("Blue: " .. tostring(currentValue[4]))

    valuebar.scrollbar1.ValueChanged = function()
        valuebar.scrollbar1label:SetText("Alpha:  " .. valuebar.scrollbar1:GetValue() / 100)
        valuebar.Example:SetBackColor(Turbine.UI.Color(valuebar.scrollbar1:GetValue() / 100, valuebar.scrollbar2:GetValue() / 100, valuebar.scrollbar3:GetValue() / 100, valuebar.scrollbar4:GetValue() / 100))
        valuebar.scrollbar1:SetBackColor(Turbine.UI.Color(valuebar.scrollbar1:GetValue() / 100, 0, 0, 0))
    end

    valuebar.scrollbar2.ValueChanged = function()
        valuebar.scrollbar2label:SetText("Red:  " .. valuebar.scrollbar2:GetValue() / 100)
        valuebar.Example:SetBackColor(Turbine.UI.Color(valuebar.scrollbar1:GetValue() / 100, valuebar.scrollbar2:GetValue() / 100, valuebar.scrollbar3:GetValue() / 100, valuebar.scrollbar4:GetValue() / 100))
        valuebar.scrollbar2:SetBackColor(Turbine.UI.Color(1, valuebar.scrollbar2:GetValue() / 100, 0, 0))
    end

    valuebar.scrollbar3.ValueChanged = function()
        valuebar.scrollbar3label:SetText("Green:  " .. valuebar.scrollbar3:GetValue() / 100)
        valuebar.Example:SetBackColor(Turbine.UI.Color(valuebar.scrollbar1:GetValue() / 100, valuebar.scrollbar2:GetValue() / 100, valuebar.scrollbar3:GetValue() / 100, valuebar.scrollbar4:GetValue() / 100))
        valuebar.scrollbar3:SetBackColor(Turbine.UI.Color(1, 0, valuebar.scrollbar3:GetValue() / 100, 0))
    end


    valuebar.scrollbar4.ValueChanged = function()
        valuebar.scrollbar4label:SetText("Blue:  " .. valuebar.scrollbar4:GetValue() / 100)
        valuebar.Example:SetBackColor(Turbine.UI.Color(valuebar.scrollbar1:GetValue() / 100, valuebar.scrollbar2:GetValue() / 100, valuebar.scrollbar3:GetValue() / 100, valuebar.scrollbar4:GetValue() / 100))
        valuebar.scrollbar4:SetBackColor(Turbine.UI.Color(1, 0, 0, valuebar.scrollbar4:GetValue() / 100))
    end

    --[[
    valuebar.buttonBorder = Turbine.UI.Control()
    valuebar.buttonBorder:SetParent(valuebar)
    valuebar.buttonBorder:SetSize(160 + 4, 20 + 4)
    valuebar.buttonBorder:SetMouseVisible(false)
    valuebar.buttonBorder:SetPosition(315, 5)
    valuebar.buttonBorder:SetBackColorBlendMode(Turbine.UI.BlendMode.Overlay)
    valuebar.buttonBorder:SetBackColor(Turbine.UI.Color.Black)

    valuebar.buttonBackground = Turbine.UI.Control()
    valuebar.buttonBackground:SetParent(valuebar.buttonBorder)
    valuebar.buttonBackground:SetSize(160, 20)
    valuebar.buttonBackground:SetMouseVisible(false)
    valuebar.buttonBackground:SetPosition(2, 2)
    valuebar.buttonBackground:SetBackColorBlendMode(Turbine.UI.BlendMode.Overlay)
    valuebar.buttonBackground:SetBackColor(Turbine.UI.Color.DarkGray)

    valuebar.Button = Turbine.UI.Lotro.Button()
    valuebar.Button:SetParent(valuebar.buttonBackground)
    valuebar.Button:SetSize(150, 100)
    valuebar.Button:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
    valuebar.Button:SetMouseVisible(false)
    valuebar.Button:SetPosition(5, 0)
    valuebar.Button:SetText("Change colour")

    valuebar.Button = UI.Button()
    valuebar.Button:SetParent(valuebar.buttonBackground)
    valuebar.Button:SetSize(160 + 4, 20 + 4)
    valuebar.Button:SetPosition(0, headerNode.label:GetHeight())
    valuebar.Button:SetText("Change colour")
    --]]

    valuebar.Button = UI.Button()
    valuebar.Button:SetParent(valuebar)
    valuebar.Button:SetPosition(260, 7)
    valuebar.Button:SetText("Change colour")
    valuebar.Button:SetSize(160 + 4, 16 + 4)

    valuebar.Button.Click = function()
        valuebar.Current:SetBackColor(Turbine.UI.Color(valuebar.scrollbar1:GetValue() / 100, valuebar.scrollbar2:GetValue() / 100, valuebar.scrollbar3:GetValue() / 100, valuebar.scrollbar4:GetValue() / 100))
        func({valuebar.scrollbar1:GetValue() / 100, valuebar.scrollbar2:GetValue() / 100, valuebar.scrollbar3:GetValue() / 100, valuebar.scrollbar4:GetValue() / 100}, index)
    end

    valuebar.Unload = function()
        RecursiveDeletion(valuebar)
    end

    valuebar.SizeChanged = function()
        
    end
end

function ColourInputOptions(width, text, currentValue, func)

    local valuebar = Turbine.UI.TreeNode()
    valuebar:SetSize(width, width < 430 and 200 or 130)
    valuebar:SetPosition(0, 0)
    valuebar:SetMouseVisible(false)
   --valuebar:SetBackColor(GetRandomColour())

    valuebar.Unload = function()
        local controlList = valuebar:GetControls()
        for i = 1, controlList:GetCount() do
            local item = controlList:Get(1)
            if item.Unload then
                item:Unload()
            end
            controlList:RemoveAt(1)
        end
    end

    valuebar.SizeChanged = function()
        local controlList = valuebar:GetControls()
        for i = 1, controlList:GetCount() do
            local item = controlList:Get(1)
            if item.SetWidth then
                item:SetWidth(valuebar:GetWidth())
            end
        end
    end

    if currentValue then
        if type(currentValue[1]) == "table" then
            for key, value in pairs(currentValue) do
                PrimeUITools.PrimeUIOptions.SingleColourOptions(valuebar, width, string.format("%s [%d]", text, key), value, func, key)
                valuebar:SetSize(width, 130 * key)
            end
            return valuebar
        else
            PrimeUITools.PrimeUIOptions.SingleColourOptions(valuebar, width, text, currentValue, func)
            return valuebar
        end
    end

    return valuebar
end