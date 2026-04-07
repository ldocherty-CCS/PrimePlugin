PrimeUIPreloadOptionPage = class(Turbine.UI.Control)
function PrimeUIPreloadOptionPage:Constructor(parent)
    local width = parent:GetWidth()
    local height = parent:GetHeight()
    local font = Settings.LOFont
    local colour = Turbine.UI.Color(1, 0, 0)
    Turbine.UI.Control.Constructor(self)
    self:SetParent(parent)
    self:SetSize(width,height)
    self:SetPosition(0, 0)
    self:SetWantsKeyEvents(true)
    self:SetVisible(false)
    --self:SetBackColor(colour)

    self.preloadListBox = Turbine.UI.ListBox()
    self.preloadListBox:SetParent(self)
    self.preloadListBox:SetPosition(0, 0)
    self.preloadListBox:SetSize(self:GetWidth() - 10, self:GetHeight())

    self.preloadListBoxScrollbar = Turbine.UI.Lotro.ScrollBar()
    self.preloadListBoxScrollbar:SetParent(self)
    self.preloadListBoxScrollbar:SetPosition(self:GetWidth() - 10, 0)
    self.preloadListBoxScrollbar:SetOrientation(Turbine.UI.Orientation.Vertical)
    self.preloadListBoxScrollbar:SetSize(10, self:GetHeight())
    self.preloadListBox:SetVerticalScrollBar(self.preloadListBoxScrollbar)

    import "PrimePlugins.RaidTools.PrimeUITools.PrimeUIOptions.PrimeUIPreLoads"


    local args = GetPreloads()

    for _, v in spairs(args, function(t, a, b) return t[a].Title < t[b].Title end) do
        self.preloadListBox:AddItem(PreloadItem(self.preloadListBox:GetWidth(), 100, v))
    end
    
end

function AddPrimeUI(data, override)
    local additionConfirmation = function()
        if PrimeUIHandlerObject:AddUI(data) then
            ChatOutput("Imported PrimeUI: " .. tostring(data["Name"]))
        else
            local confirmationWindow = UI.ConfirmationWindow("A PrimeUI with this name already exists, do you want to override it?", 
                function() 
                    UI.ConfirmationWindow("Do you want to keep the current positioning of the elements?", 
                    -- keep positions
                    function() 
                        if data then
                            local UIData = PrimeUIHandlerObject:GetUI(data["Name"])
                            local positionTable = {}
                            local MainX, MainY = UIData.X, UIData.Y
                            for key, value in pairs(UIData.PrimeUI) do
                                positionTable[value.Order] = {["X"] = value.X, ["Y"] = value.Y}
                            end
                            data.X, data.Y = UIData.X, UIData.Y
                            for key, value in pairs(data.PrimeUI) do
                                if positionTable[value.Order] then
                                    data.PrimeUI[key].X, data.PrimeUI[key].Y = positionTable[value.Order].X, positionTable[value.Order].Y
                                end
                            end

                            data.Latest_Dimension_X = Turbine.UI.Display.GetWidth()
                            data.Latest_Dimension_Y = Turbine.UI.Display.GetHeight()

                            PrimeUIHandlerObject:Delete(data["Name"])
                            AddPrimeUI(data, true)
                            ChatOutput("Overwrote the PrimeUI succesfully and retained the positioning!")
                            return true
                        end
                    end, 
                    -- override positions
                    function() 
                        if data then
                            PrimeUIHandlerObject:Delete(data["Name"])
                            AddPrimeUI(data, true)
                            ChatOutput("Overwrote the PrimeUI succesfully and discarded your positioning!")
                            return true
                        end
                    end)
            end, function() 
                ThrowException("Failed to add PrimeUI: Name already exists") 
                return false
            end)
        end
    end

    return additionConfirmation()
end

PreloadItem = class(Turbine.UI.Control)
function PreloadItem:Constructor(width, height, args)
    Turbine.UI.Control.Constructor(self)
    self:SetSize(width,height)
    self:SetBackColor(Turbine.UI.Color.White)

    self.inside = Turbine.UI.Control()
    self.inside:SetParent(self)
    self.inside:SetPosition(2, 2)
    self.inside:SetSize(self:GetWidth() - 2 * self.inside:GetLeft(), self:GetHeight() - 2 * self.inside:GetTop())
    self.inside:SetBackColor(Turbine.UI.Color(0.4, 0.4, 0.4))

    self.icon = Turbine.UI.Control()
    self.icon:SetParent(self.inside)
    self.icon:SetSize(32, 32)
    self.icon:SetPosition(10, 10)
    self.icon:SetBackground(args.Icon or 1091660964)

    self.title = Turbine.UI.Label()
    self.title:SetParent(self.inside)
    self.title:SetSize(300, 32)
    self.title:SetPosition(self.icon:GetLeft() + self.icon:GetWidth() + 10, self.icon:GetTop())
    self.title:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleLeft)
    self.title:SetFont(Turbine.UI.Lotro.Font.TrajanProBold22)
    self.title:SetFontStyle(Turbine.UI.FontStyle.Outline)
    self.title:SetForeColor(Turbine.UI.Color.White)
    self.title:SetOutlineColor(Turbine.UI.Color.Black)
    self.title:SetText(args.Title or "No Title")

    self.description = Turbine.UI.Label()
    self.description:SetParent(self.inside)
    self.description:SetPosition(self.icon:GetLeft(), self.icon:GetTop() + self.icon:GetHeight() + 5)
    self.description:SetSize(self.inside:GetWidth() - self:GetLeft(), 40)
    self.description:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleLeft)
    self.description:SetFont(Turbine.UI.Lotro.Font.Verdana16)
    self.description:SetFontStyle(Turbine.UI.FontStyle.Outline)
    self.description:SetForeColor(Turbine.UI.Color.White)
    self.description:SetOutlineColor(Turbine.UI.Color.Black)
    self.description:SetText(args.Description or "No Description")

    self.importButton = Turbine.UI.Lotro.Button()
    self.importButton:SetParent(self.inside)
    self.importButton:SetSize(100, 20)
    self.importButton:SetPosition(self:GetWidth() - 120, 10)
    self.importButton:SetText("Import")
    self.importButton.Click = function()
        if args.Code then
            local _, compressed, _ = string.match(args.Code, "<(.*)>%((.*)%)<(.*)>$")
            AddPrimeUI(Compression:StringToTable(compressed), false)
        end
    end
end