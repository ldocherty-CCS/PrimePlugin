GeneratedOptions = class(Turbine.UI.Control)
function GeneratedOptions:Constructor(parent, width, height, data, changeFunction)
    Turbine.UI.Window.Constructor(self)

    self.height = height
    self.width = width

    self:SetParent(parent)
    self:SetVisible(false)
    self:SetSize(self.width, self.height)
    self:SetMouseVisible(true)
    --self:SetBackColor(Turbine.UI.Color.Red)

    self.TreeView = Turbine.UI.TreeView()
    self.TreeView:SetParent(self)
    self.TreeView:SetSize(self.width - 10, self.height)
    self.TreeView:SetVisible(true)
    self.TreeView:SetIndentationWidth(0)

    self.TreeViewScrollbar = Turbine.UI.Lotro.ScrollBar()
    self.TreeViewScrollbar:SetParent(self)
    self.TreeViewScrollbar:SetSize(10, self.height)
    self.TreeViewScrollbar:SetPosition(self.width - 10, 0)
    self.TreeViewScrollbar:SetOrientation(Turbine.UI.Orientation.Vertical)
    self.TreeViewScrollbar:SetVisible(true)

    self.TreeView:SetVerticalScrollBar(self.TreeViewScrollbar)

    self.Nodes = self.TreeView:GetNodes()

    for header, optionsTable in spairs(data) do
        local categoryNode = self:OptionLabel(width, header)
        local categoryNodeChildren = categoryNode:GetChildNodes()
        for key, value in spairs(optionsTable, function(t, a, b) return a < b end) do
            if string.find(key, "Font") then
                categoryNodeChildren:Add(PrimeUITools.PrimeUIOptions.InputOptions.FontInput(width, value, Settings[key], nil, function(newFont)
                    Settings[key] = newFont
                    changeFunction(header)
                end))
            elseif IsNumber(value) then
                categoryNodeChildren:Add(PrimeUITools.PrimeUIOptions.InputOptions.NumericalInput(width, value, Settings[key], function(text) 
                    local number = tonumber(text)
                    if number then
                        Settings[key] = number
                        changeFunction(header)
                    end
                end))
            elseif string.find(key, "Orientation") then
                categoryNodeChildren:Add(PrimeUITools.PrimeUIOptions.InputOptions.AlignmentInput(width, value, Settings[key], self.listboxOrientations, (function(alignment)
                    Settings[key] = alignment
                    changeFunction(header)
                end)))
            elseif string.find(key, "Alignment") then
                categoryNodeChildren:Add(PrimeUITools.PrimeUIOptions.InputOptions.AlignmentInput(width, value, Settings[key], self.textAlignments, (function(alignment)
                    Settings[key] = alignment
                    changeFunction(header)
                end)))
            elseif type(value) == "boolean" or string.find(key, "Enabled") or key == "CTInCombat" then
                categoryNodeChildren:Add(PrimeUITools.PrimeUIOptions.InputOptions.BoolInput(width, value, Settings[key], (function(bool) 
                    Settings[key] = bool
                    changeFunction(header)
                end)))
            elseif type(value) == "string" then
                categoryNodeChildren:Add(PrimeUITools.PrimeUIOptions.InputOptions.StringInput(width, value, Settings[key], key == "Text", (function(text) 
                    if text then
                        Settings[key] = text
                        changeFunction(header)
                    end
                end)))
            else
                --self.Nodes:Add(self:OptionLabel(self.profileListbox:GetWidth(), key))
                ChatOutput(key)
            end
        end

        self.Nodes:Add(categoryNode)
    end

    self.TreeView:ExpandAll()
end

function GeneratedOptions:OptionLabel(width, text)
    local valuebar = Turbine.UI.TreeNode()
    valuebar:SetSize(width, 24)

    valuebar.border = Turbine.UI.Control()
    valuebar.border:SetParent(valuebar)
    valuebar.border:SetSize(width, 24)
    valuebar.border:SetMouseVisible(false)
    valuebar.border:SetBackColor(Turbine.UI.Color(0, 0, 0))

    valuebar.label = Turbine.UI.Label()
    valuebar.label:SetParent(valuebar)
    valuebar.label:SetSize(width - 4, 24 - 4)
    valuebar.label:SetPosition(2, 2)
    valuebar.label:SetMouseVisible(false)
    valuebar.label:SetBackColorBlendMode(Turbine.UI.BlendMode.AlphaBlend)
    valuebar.label:SetBackColor(Turbine.UI.Color(0.8, 0.125, 0.125, 0.125))
    valuebar.label:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
    valuebar.label:SetFont(Turbine.UI.Lotro.Font.TrajanProBold25)
    valuebar.label:SetFontStyle(Turbine.UI.FontStyle.Outline)
    valuebar.label:SetOutlineColor(Turbine.UI.Color(0, 0, 0))
    valuebar.label:SetText(text)

    return valuebar
end