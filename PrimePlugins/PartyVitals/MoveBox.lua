MoveBox = class(Turbine.UI.Control)
function MoveBox:Constructor(parent, width, height, name)
  Turbine.UI.Control.Constructor(self)
  self.MoveBox = Turbine.UI.Window()
  self.MoveBox:SetParent(parent)
  self.MoveBox:SetSize(width, height)
  self.MoveBox:SetBackColor(PrimePlugins.RaidTools.GetRandomColour())
  self.MoveBox:SetVisible(false)
  self.MoveBox:SetOpacity(0.5)

  self.messageBox1 = Turbine.UI.Label()
  self.messageBox1:SetParent(self.MoveBox)
  self.messageBox1:SetSize(width, height)
  self.messageBox1:SetPosition(0,0)
  self.messageBox1:SetTextAlignment(Turbine.UI.ContentAlignment.BottomCenter)
  self.messageBox1:SetFont(Settings.AFont)
  self.messageBox1:SetFontStyle(Turbine.UI.FontStyle.Outline)
  self.messageBox1:SetMouseVisible(false)
  self.messageBox1:SetText(name)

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
        local newLeft = self:GetLeft() - (self.MoveX - args.X)
        local newTop = self:GetTop() - (self.MoveY - args.Y)
        self:SetPosition(newLeft,newTop)
        parent:SetPosition(newLeft,newTop)
      end
  end
  
  self.ToggleMove = function()
    if not(self.MoveBox:IsVisible()) then
      self.ParentVisibleMemory = parent:IsVisible()
    end
    self.MoveBox:SetVisible(not self.MoveBox:IsVisible())
    if not(self.MoveBox:IsVisible()) then
      parent:SetVisible(self.ParentVisibleMemory)
    end
  end
end