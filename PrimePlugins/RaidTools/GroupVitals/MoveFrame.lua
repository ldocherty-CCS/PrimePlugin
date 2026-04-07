MoveWindow = class( Turbine.UI.Window)
function MoveWindow:Constructor(source)
    Turbine.UI.Window.Constructor(self)
    self:SetSize(source:GetWidth(), source:GetHeight())
    --self:SetPosition()
    self:SetVisible(true)
    self:SetMouseVisible(true)
    self:SetBackColor(Turbine.UI.Color(0.5, 0, 0, 0))

    self.labelName = Turbine.UI.Label()
    self.labelName:SetParent(self)
    self.labelName:SetSize(self:GetWidth(), self:GetHeight())
    self.labelName:SetText(tostring(source.player:GetName()) .. "\nLeft Click to Accept\nRight Click to Cancel")
    self.labelName:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
    self.labelName:SetFont(Turbine.UI.Lotro.Font.BookAntiquaBold18)
    self.labelName:SetMouseVisible(false)

    local mousePositionX, mousePositionY = self:GetMousePosition()

    self:SetPosition(mousePositionX - self:GetWidth() / 2, mousePositionY - self:GetHeight() / 2)

    self.MouseMove = function(sender,args)
        local newX, newY = self:PointToScreen(args.X, args.Y)
        self:SetPosition(newX - self:GetWidth() / 2, newY - self:GetHeight() / 2)
    end

    self.MouseClick = function(sender, args)
        if args.Button == 1 then
            local newX, newY = self:PointToScreen(args.X, args.Y)
            if GroupVitalsHandlerObject then
                GroupVitalsHandlerObject:InsertFrame(source.player:GetName(), newX, newY)
            end
        end
        _G.moveWindow = nil
        self:SetParent(nil)
    end
end