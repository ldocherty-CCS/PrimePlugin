-- Debounce utility for LOTRO Turbine plugins
-- Collapses rapid-fire calls into a single delayed execution
-- Usage:
--   local debouncedReload = Debouncer(0.5, function() ReloadPlugin() end)
--   debouncedReload:Trigger()  -- call this as many times as needed; fn fires once after 0.5s of quiet

Debouncer = class(Turbine.UI.Control)
function Debouncer:Constructor(delaySec, fn)
    Turbine.UI.Control.Constructor(self)
    self.fn = fn
    self.delay = delaySec
    self.elapsed = 0
end

function Debouncer:Trigger()
    self.elapsed = 0
    self:SetWantsUpdates(true)
end

function Debouncer:Update(args)
    self.elapsed = self.elapsed + args.ElapsedTime
    if self.elapsed >= self.delay then
        self:SetWantsUpdates(false)
        self.elapsed = 0
        self.fn()
    end
end
