CheckedDropdownControl = class(DropdownControl)
function CheckedDropdownControl:Constructor(parent, width, y, args)
    DropdownControl.Constructor(self, parent, width, y, args)
end

function CheckedDropdownControl:CreateMenuItem(name, value)
    local itemLabel = Turbine.UI.Lotro.CheckBox()
    itemLabel:SetText(name)
    itemLabel:SetSize(self.width - 4, 20)
    itemLabel:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
    itemLabel:SetChecked(value)

    itemLabel.MouseEnter = function()
        --itemLabel:SetForeColor(Turbine.UI.Color.Black)
        itemLabel:SetForeColor(Turbine.UI.Color(230/255, 200/255, 130/255))
    end

    itemLabel.MouseLeave = function()
        itemLabel:SetForeColor(Turbine.UI.Color.White)
    end

    itemLabel.CheckedChanged = function()
        self:ValueChanged()
    end

    return itemLabel
end

function CheckedDropdownControl:CreateMenu(args, sortedKeys)
    for key, name in pairs(sortedKeys) do
        self.dropdownListBox:AddItem(self:CreateMenuItem(name, args.Value and args.Value[name] ~= nil and args.Value[name] or args.Items[name]))
    end
end

function CheckedDropdownControl:GetValue()
    local items = {}
    for i = 1, self.dropdownListBox:GetItemCount() do
        local control = self.dropdownListBox:GetItem(i)
        if control and control.IsChecked then
            items[control:GetText()] = control:IsChecked()
        end
    end
    return items
end