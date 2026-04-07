-- BaseOptionsWindow - Shared base class for all Prime Plugin options windows
-- Provides: window chrome, drag, close/reload buttons, sidebar navigation, content panel

BaseOptionsWindow = class(Turbine.UI.Window)
function BaseOptionsWindow:Constructor(title, pages)
    local T = PrimeTheme
    local width = T.Layout.OptionsWidth
    local height = T.Layout.OptionsHeight

    Turbine.UI.Window.Constructor(self)
    self:SetSize(width, height)
    self:SetPosition(375, 200)
    self:SetWantsKeyEvents(true)
    self:SetText(title or "Options")
    self:SetVisible(true)
    self:SetBackColor(T.Colors.Background)

    self.reloadStatus = false

    self.VisibleChanged = function()
        if self.reloadStatus then ReloadPlugin() end
    end

    -- Drag support
    self.Moving = false
    self.MouseDown = function(sender, args)
        self.MoveX = args.X
        self.MoveY = args.Y
        self.Moving = true
    end
    self.MouseUp = function()
        self.Moving = false
    end
    self.MouseMove = function(sender, args)
        if self.Moving then
            self:SetPosition(
                self:GetLeft() - (self.MoveX - args.X),
                self:GetTop() - (self.MoveY - args.Y)
            )
        end
    end

    local XIcon = "PrimePlugins/RaidTools/Images/X.tga"
    local MoveIcon = "PrimePlugins/RaidTools/Images/Move.tga"

    -- Background panel
    local bgPanel = Turbine.UI.Control()
    bgPanel:SetParent(self)
    bgPanel:SetPosition(10, 10)
    bgPanel:SetSize(width - 20, height - 20)
    bgPanel:SetMouseVisible(false)
    bgPanel:SetBackColor(T.Colors.BackgroundMedium)

    -- Title bar
    local titleBorder = Turbine.UI.Control()
    titleBorder:SetParent(self)
    titleBorder:SetPosition(width / 2 - 60, 15)
    titleBorder:SetSize(120, 30)
    titleBorder:SetMouseVisible(false)
    titleBorder:SetBackColor(T.Colors.Border)

    local titleLabel = Turbine.UI.Label()
    titleLabel:SetParent(self)
    titleLabel:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
    titleLabel:SetFont(T.Fonts.Title)
    titleLabel:SetFontStyle(Turbine.UI.FontStyle.Outline)
    titleLabel:SetOutlineColor(T.Colors.Border)
    titleLabel:SetForeColor(T.Colors.Text)
    titleLabel:SetText(title or "Options")
    titleLabel:SetPosition(width / 2 - 60 + 1, 15 + 1)
    titleLabel:SetSize(120 - 2, 30 - 2)
    titleLabel:SetMouseVisible(false)
    titleLabel:SetBackColor(T.Colors.Background)

    -- Reload button (top-left)
    local reloadBg = Turbine.UI.Control()
    reloadBg:SetParent(self)
    reloadBg:SetPosition(10, 10)
    reloadBg:SetSize(35, 35)
    reloadBg:SetMouseVisible(false)
    reloadBg:SetBackColor(T.Colors.Background)

    local reloadIcon = Turbine.UI.Label()
    reloadIcon:SetParent(reloadBg)
    reloadIcon:SetSize(25, 25)
    reloadIcon:SetBackColor(Turbine.UI.Color(0, 102/255, 0))
    reloadIcon:SetMouseVisible(false)

    local reloadBtn = Turbine.UI.Label()
    reloadBtn:SetParent(reloadBg)
    reloadBtn:SetSize(25, 25)
    reloadBtn:SetBackground(MoveIcon)
    reloadBtn:SetBackColorBlendMode(Turbine.UI.BlendMode.AlphaBlend)
    reloadBtn:SetBlendMode(Turbine.UI.BlendMode.Overlay)
    reloadBtn:SetMouseVisible(true)
    reloadBtn.MouseClick = function() ReloadPlugin() end

    -- Close button (top-right)
    local closeBg = Turbine.UI.Control()
    closeBg:SetParent(self)
    closeBg:SetPosition(width - 45, 10)
    closeBg:SetSize(35, 35)
    closeBg:SetMouseVisible(false)
    closeBg:SetBackColor(T.Colors.Background)

    local closeIcon = Turbine.UI.Label()
    closeIcon:SetParent(closeBg)
    closeIcon:SetPosition(10, 0)
    closeIcon:SetSize(25, 25)
    closeIcon:SetBackColor(T.Colors.Error)
    closeIcon:SetMouseVisible(false)

    local closeBtn = Turbine.UI.Label()
    closeBtn:SetParent(closeBg)
    closeBtn:SetPosition(10, 0)
    closeBtn:SetSize(25, 25)
    closeBtn:SetBackground(XIcon)
    closeBtn:SetBackColorBlendMode(Turbine.UI.BlendMode.AlphaBlend)
    closeBtn:SetBlendMode(Turbine.UI.BlendMode.Overlay)
    closeBtn:SetMouseVisible(true)
    closeBtn.MouseClick = function() self:SetVisible(false) end

    -- Content area
    self.ContentPanel = Turbine.UI.Control()
    self.ContentPanel:SetParent(self)
    self.ContentPanel:SetPosition(300, 50)
    self.ContentPanel:SetSize(width - 350, height - 90)
    self.ContentPanel:SetBackColor(T.Colors.Background)

    -- Sidebar navigation
    self.Pages = {}
    self.Buttons = {}

    if pages then
        local sortedNames = {}
        for key, _ in pairs(pages) do table.insert(sortedNames, key) end
        table.sort(sortedNames)

        for index, name in ipairs(sortedNames) do
            local page = pages[name]
            page:SetParent(self.ContentPanel)
            page:SetPosition(0, 0)
            page:SetSize(width - 350, height - 90)
            page:SetVisible(false)
            self.Pages[name] = page

            -- Button border
            local btnBorder = Turbine.UI.Control()
            btnBorder:SetParent(self)
            btnBorder:SetPosition(50, 50 + (index - 1) * T.Layout.ButtonHeight)
            btnBorder:SetSize(250, T.Layout.ButtonHeight)
            btnBorder:SetMouseVisible(true)
            btnBorder:SetBackColor(T.Colors.Background)

            local btn = Turbine.UI.Label()
            btn:SetParent(self)
            btn:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
            btn:SetFont(T.Fonts.Title)
            btn:SetFontStyle(Turbine.UI.FontStyle.Outline)
            btn:SetOutlineColor(T.Colors.Border)
            btn:SetForeColor(T.Colors.Text)
            btn:SetText(name)
            btn:SetPosition(51, 50 + (index - 1) * T.Layout.ButtonHeight + 1)
            btn:SetSize(248, T.Layout.ButtonHeight - 2)
            btn:SetMouseVisible(true)
            btn:SetBackColor(T.Colors.BackgroundLight)

            btn.MouseEnter = function()
                btn:SetBackColor(T.Colors.BackgroundHover)
            end
            btn.MouseLeave = function()
                if self.ActivePage ~= name then
                    btn:SetBackColor(T.Colors.BackgroundLight)
                end
            end
            btn.MouseClick = function()
                self:ShowPage(name)
            end

            self.Buttons[name] = btn
        end
    end
end

function BaseOptionsWindow:ShowPage(name)
    local T = PrimeTheme
    for pageName, page in pairs(self.Pages) do
        page:SetVisible(pageName == name)
    end
    for btnName, btn in pairs(self.Buttons) do
        if btnName == name then
            btn:SetBackColor(T.Colors.Background)
        else
            btn:SetBackColor(T.Colors.BackgroundLight)
        end
    end
    self.ActivePage = name
end

function BaseOptionsWindow:ChangesMade()
    self.reloadStatus = true
end
