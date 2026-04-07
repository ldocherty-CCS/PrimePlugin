MoveBox = class(Turbine.UI.Window)
function MoveBox:Constructor(parent, args, callback)
    Turbine.UI.Window.Constructor(self)

    local width = args.Width or 200
    local height = args.Height or 200
    local x = args.X or parent:GetLeft()
    local y = args.Y or parent:GetTop()

    local name = args.Name or ""

    self:SetPosition(0, 0)
    self:SetSize(Turbine.UI.Display.GetWidth(), Turbine.UI.Display.GetHeight())
    self:SetVisible(false)
    self:SetMouseVisible(false)
    --self:SetBackColor(GetRandomColour())

    self.MoveBox = Turbine.UI.Window()
    self.MoveBox:SetParent(self)
    self.MoveBox:SetSize(width, height)
    --self.MoveBox:SetBackColor(GetRandomColour())
    self.MoveBox:SetBackColor(Turbine.UI.Color(0,0,0))
    self.MoveBox:SetVisible(false)
    self.MoveBox:SetMouseVisible(true)
    self.MoveBox:SetPosition(x, y)
    --self.MoveBox:SetOpacity(0.5)

    self.OpacityBox = Turbine.UI.Control()
    self.OpacityBox:SetParent(self.MoveBox)
    self.OpacityBox:SetSize(width - 4, height - 4)
    self.OpacityBox:SetPosition(2, 2)
    --self.OpacityBox:SetBackColor(GetRandomColour())
    self.OpacityBox:SetBackColor(Turbine.UI.Color(0.2, 0,0,0))
    self.OpacityBox:SetVisible(true)
    self.OpacityBox:SetMouseVisible(false)
    self.OpacityBox:SetOpacity(0.5)

    self.anchorBox = Turbine.UI.Control()
    self.anchorBox:SetParent(self.MoveBox)
    self.anchorBox:SetSize(math.min(width, 200), math.min(height,30))
    self.anchorBox:SetPosition(width / 2 - math.min(width, 200) / 2, height / 2 - math.min(height, 30) / 2)
    self.anchorBox:SetBackColor(Turbine.UI.Color(1,1,1))
    self.anchorBox:SetMouseVisible(false)

    self.messageBox1 = Turbine.UI.Label()
    self.messageBox1:SetParent(self.anchorBox)
    self.messageBox1:SetSize(math.min(width, 200) - 2, math.min(height,30) - 2)
    self.messageBox1:SetPosition(1, 1)
    self.messageBox1:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
    self.messageBox1:SetBackColor(Turbine.UI.Color(0,0,0))
    self.messageBox1:SetFont(Turbine.UI.Lotro.Font.VerdanaBold16)
    self.messageBox1:SetFontStyle(Turbine.UI.FontStyle.Outline)
    self.messageBox1:SetMouseVisible(false)
    self.messageBox1:SetText(name)

    self.hideButton = Turbine.UI.Control()
    self.hideButton:SetParent(self.MoveBox)
    self.hideButton:SetSize(20, 20)
    self.hideButton:SetPosition(self.MoveBox:GetWidth() - self.hideButton:GetWidth() - 2, 2)
    self.hideButton:SetBackground(0x41008F6A)

    self.hideButton.MouseClick = function() 
        self:SetMoveMode(false) 
    end

    self.ParentVisibleMemory = parent:IsVisible()

    self.Moving = false

    self.MoveBox.MouseDown = function(sender,args)
        self.MoveX = args.X
        self.MoveY = args.Y
        self.Moving = true
    end

    self.MoveBox.MouseUp = function()
        self.Moving = false
    end

    self.MoveBox.MouseMove = function(sender,args)
        if self.Moving then
            local newLeft = self.MoveBox:GetLeft() - (self.MoveX - args.X)
            local newTop = self.MoveBox:GetTop() - (self.MoveY - args.Y)

            if Settings.MoveSnap then
                newLeft = math.round(newLeft / 10) *10
                newTop = math.round(newTop / 10) *10
            end

            self.MoveBox:SetPosition(newLeft,newTop)
            if callback then
                callback(newLeft,newTop)
            else
                parent:SetPosition(newLeft,newTop)
            end
        end
    end

    self.parentCallback = AddCallback(parent, "PositionChanged", function()
        if not self.Moving then
            self.MoveBox:SetPosition(parent:GetLeft(), parent:GetTop())
        end
    end)

    self.ToggleMove = function()
        if not(self:IsVisible()) then
            self.ParentVisibleMemory = parent:IsVisible()
        end

        self:SetVisible(not self:IsVisible())
        self.MoveBox:SetVisible(not self.MoveBox:IsVisible())

        if not _G.MainGrid then
            _G.MainGrid = UI.MoveGrid()
        end
        if self:IsVisible() then
            _G.MainGrid:SubScribe()
        else
            _G.MainGrid:UnSubScribe()
        end

        if not(self:IsVisible()) then
            parent:SetVisible(self.ParentVisibleMemory)
            if self.parentCallback then
                RemoveCallback(parent, "PositionChanged", self.parentCallback)
                self.parentCallback = nil
            end
            self:SetParent(nil)
        end
    end

    self.MouseEnter = function()
        self.OpacityBox:SetBackColor(Turbine.UI.Color(0.2, 0.375,0.375,0.375))
        self.messageBox1:SetBackColor(Turbine.UI.Color(0.25,0.25,0.25))
    end

    self.MouseLeave = function()
        self.OpacityBox:SetBackColor(Turbine.UI.Color(0.2, 0,0,0))
        self.messageBox1:SetBackColor(Turbine.UI.Color(0,0,0))
    end

    self:ToggleMove()
end

function MoveBox:SetMoveMode(mode)
    if mode and not(self:IsVisible()) then
        self.ToggleMove()
    elseif mode == false and self:IsVisible() then
        self.ToggleMove()
    end
end

function MoveBox:Unload()
    self:SetVisible(false)
    self:SetParent(nil)
end

local moveBoxes = {}
MoveBoxFactory = static_class()
function MoveBoxFactory.Create(parent, args, callback)
    local name = args.Name or ""

    local key = string.format("%s%s", tostring(name), tostring(parent))

    if moveBoxes[key] then
        moveBoxes[key]:ToggleMove()
        moveBoxes[key] = nil

    else
        moveBoxes[key] = MoveBox(parent, args, callback or function(newX, newY) parent:SetPosition(newX, newY) end)
    end
end

function MoveBoxFactory.CloseAll()
    for key, _ in pairs(moveBoxes) do
        moveBoxes[key]:ToggleMove()
        moveBoxes[key] = nil
    end
end