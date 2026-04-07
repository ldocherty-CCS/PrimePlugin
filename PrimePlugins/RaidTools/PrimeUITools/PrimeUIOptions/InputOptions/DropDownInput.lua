DropdownInput = class(BaseInputNode)
function DropdownInput:Constructor(width, text, table, currentValue, options, changeFunction)
    self:Initialise(width, 22, text)
    self:CreateDropdown(table, currentValue)

    self.changeFunction = changeFunction

    self.SizeChanged = function ()
        self.width = self:GetWidth()
        self:Format()
    end

    self:Format()
end

function DropdownInput:CreateDropdown(table, currentValue)
    self.dropdownControl = DropdownControl(self, self.width - 160 - 20, 0, 
    {
        ["Type"] = "Dropdown",
        ["Text"] = currentValue,
        ["Items"] = table})

    self.dropdownControl:SetPosition(150, 0)
    self.dropdownControl.ValueChanged = function()
        local val = self.dropdownControl:GetValue()
        if self.changeFunction and type(self.changeFunction) == "function" then
            self.changeFunction(val)
        end
    end
end

function DropdownInput:SetCurrentValue(text)
    if self.dropdownControl then
        self.dropdownControl:SetValue(text)
    end
end

function DropdownInput:Format()
    if self.dropdownControl then self.dropdownControl.width = self:GetWidth() - 160 - 20 end
    if self.dropdownControl then self.dropdownControl:Format() end
    self:InnerFormat()
end

function DropdownInput:Unload()
    self:InnerUnload()
end