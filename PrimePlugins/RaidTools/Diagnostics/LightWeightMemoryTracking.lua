LightWeightDiag = class(Turbine.UI.Window)
function LightWeightDiag:Constructor()
    Turbine.UI.Window.Constructor(self)
    self:SetVisible(false)
    self:SetWantsUpdates(true)

    self.Update = function()
        Turbine.Shell.WriteLine(string.format("%.2f MB", collectgarbage("count")/1024))
    end
end