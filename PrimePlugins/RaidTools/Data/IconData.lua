IconHandler = class(Turbine.UI.Window)
function IconHandler:Constructor()
    Turbine.UI.Window.Constructor(self)
    self:SetVisible(true)
    self:SetSize(100, 100)
    self:SetPosition(100, 100)

    local backgroundTestControl = Turbine.UI.Label()
    backgroundTestControl:SetParent(self)
    backgroundTestControl:SetVisible(true)
    --backgroundTestControl:SetBackColor(Turbine.UI.Color.Black)
    backgroundTestControl:SetSize(0, 0)
    --backgroundTestControl:SetBackground(0x41000000)

    self.iconList = {}

    for key, value in pairs(Turbine.UI.Graphic) do
        ChatOutput(key)
        ChatOutput(value)
    end
--1092519140
--1091019140
--1092591098
    --for i = 1090519040, 1090591098 do
    for i = 1090519040, 1091091098 do
        local result, _ = pcall(function() backgroundTestControl:SetBackground(i) end)
        if result then
            backgroundTestControl:SetStretchMode(2)
            if backgroundTestControl:GetWidth() == 32 and backgroundTestControl:GetHeight() == 32 then
            --ChatOutput(i)
                self.iconList[i] = true
            end
            backgroundTestControl:SetStretchMode(nil)
            --break
        end
    end

    ChatOutput("Checking done")

    self.iconViewer = IconViewerWindow(self.iconList)
end