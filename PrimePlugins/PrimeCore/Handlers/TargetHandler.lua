local logger = PrimePlugins.PrimeCore.ErrorHandling.CreateOrGetLogger("TargetHandler", PrimePlugins.PrimeCore.ErrorHandling.LoggerType.Target)

TargetEventHandling = class(Turbine.UI.Control)
-- Initializes the TargetEventHandling control and configures target/effect monitoring.
-- @param disable If true, automatic target tracking is disabled; if false, target events are monitored.
-- @param disableEffects If true, effect-related tracking and callbacks are disabled.
function TargetEventHandling:Constructor(disable, disableEffects)
    Turbine.UI.Control.Constructor(self)

    self.targetEnabled = disable
    self.targetEffectsDisabled = disableEffects

    self.player = Turbine.Gameplay.LocalPlayer.GetInstance()

    self.targetName = ""

    self.targetCallbackCount = 0
    self.targetInfoCallbackCount = 0
    self.targetHealthCallbackCount = 0
    self.targetTemporaryHealthCallbackCount = 0
    self.targetPowerCallbackCount = 0
    self.targetEffectCallbackCount = 0
    self.targetEffectForwardingCallbackCount = 0

    self.target = nil

    self.effectIDs = {}
    self.effectForwardingIDs = {}
    self.callbacks = {}
    self.targetCallbacks = {}
    self.targetEffectCallbacks = {}

    self.targetTime = Turbine.Engine.GetGameTime()

    self.maxDataSearchTime = 3

    self.TargetUpdate = function(sender, event, args)
        if type(event)=="function" then
            event(args)
        else
            if type(event)=="table" then
                for i=1,#event do
                    if type(event[i])=="function" then
                        event[i](args)
                    end
                end
            end
        end
    end

    if not disable then
        self:TargetEvents()
    end

    logger:Information(string.format("Loaded TargetHandler with settings {Targets Disabled: %s, Effects Disabled: %s}", tostring(not disable), tostring(not disableEffects)))
end

-- Retrieves the currently tracked target's name.
-- @return The tracked target's name as a string; empty string if no target is tracked.
function TargetEventHandling:GetTargetName()
    return self.targetName
end

-- Discover and initialize the current target, emit initial target/effect/info events, and wire or clear internal callbacks accordingly.
-- 
-- When the player's target is the player, emits a full player TargetInfo payload and clears internal target state.
-- When there is a non-player target, stores target metadata, enables per-frame updates, emits immediate TargetInfo and Effect/EfectForwarding payloads if requested, records effect IDs, and registers internal callbacks for health, temporary health, power, effects, and effect forwarding according to the configured callback counters.
-- When there is no target, emits a nil TargetInfo payload and clears internal state.
-- 
-- This method updates the handler's internal target-related fields (including the active target, target name/time, active effect ID maps, and registered internal callback hooks) and controls whether the handler requests frame updates.
function TargetEventHandling:TargetEvents()
    self:Clear()

    self.target = self.player:GetTarget()

    if self.target == self.player then

        logger:Information("New target is the player")

        self.TargetUpdate(self, self.TargetInfo, 
        {
            ["Morale"] = math.round(self.player:GetMorale()), ["MaxMorale"] = math.round(self.player:GetMaxMorale()), ["BaseMaxMorale"] = math.round(self.player:GetBaseMaxMorale()),
            ["TemporaryMorale"] = math.round(self.player:GetTemporaryMorale()), ["TemporaryMaxMorale"] = math.round(self.player:GetMaxTemporaryMorale()),
            ["Power"] = math.round(self.player:GetPower()), ["MaxPower"] = math.round(self.player:GetMaxPower()), ["BaseMaxPower"] = math.round(self.player:GetBaseMaxPower()),
            ["TemporaryPower"] = math.round(self.player:GetTemporaryPower()), ["TemporaryMaxPower"] = math.round(self.player:GetMaxTemporaryPower()),
            ["Name"] = self.player:GetName(), ["Level"] = self.player:GetLevel(),
        })
        self:Clear()
        return nil
    end

    if self.target then 

        self.targetTime = Turbine.Engine.GetGameTime()

        self:SetWantsUpdates(true)

        self.targetName = self.target:GetName()

        logger:Information(string.format("Found new target: %s", self.targetName))

        if self.targetHealthCallbackCount > 0 then
            self:AddHealthCallbackInternal()
        end

        if self.targetTemporaryHealthCallbackCount > 0 then
            self:AddTemporaryHealthCallbackInternal()
        end

        if self.targetPowerCallbackCount > 0 then
            self:AddPowerCallbackInternal()
        end

        if self.target.GetEffects and not self.targetEffectsDisabled then
            if self.targetInfoCallbackCount > 0 then
                self.TargetUpdate(self, self.TargetInfo, {  ["Name"] = self.target:GetName(), ["Level"] = self.target:GetLevel(),
                                                            ["Morale"] = self.target:GetMorale(), ["MaxMorale"] = self.target:GetMaxMorale(), 
                                                            ["TemporaryMorale"] = self.target:GetTemporaryMorale(), ["TemporaryMaxMorale"] = self.target:GetMaxTemporaryMorale(), 
                                                            ["Power"] = self.target:GetPower(), ["MaxPower"] = self.target:GetMaxPower()})
            end

            if self.targetEffectCallbackCount > 0 then
                self.targetEffects = self.target:GetEffects()
                for i = 1, self.targetEffects:GetCount() do
                    local effect = self.targetEffects:Get(i)
                    self.effectIDs[effect:GetID()] = true
                    self.TargetUpdate(self, self.EffectInfo, {
                        Target = self.target:GetName(),
                        Name = effect:GetName(),
                        StartTime = effect:GetStartTime(),
                        Category = effect:GetCategory(), 
                        ID = effect:GetID(),
                        Description = effect:GetDescription(), 
                        Duration = effect:GetDuration(), 
                        Icon = effect:GetIcon(), 
                        IsCurable = effect:IsCurable(), 
                        IsDebuff = effect:IsDebuff(),
                        TargetTime = self.targetTime,
                    })
                end
                self:AddEffectCallbackInternal()
            end

            if self.targetEffectForwardingCallbackCount > 0 then
                if self.targetEffects == nil then
                    self.targetEffects = self.target:GetEffects()
                end

                for i = 1, self.targetEffects:GetCount() do
                    local effect = self.targetEffects:Get(i)
                    self.effectForwardingIDs[effect:GetID()] = true
                    self.TargetUpdate(self, self.EffectForwarding, effect)
                end
                self:AddEffectForwardingCallbackInternal()
            end
        else
            if self.targetInfoCallbackCount > 0 then
                self.TargetUpdate(self, self.TargetInfo, {["Name"] = self.target:GetName()})
            end
        end
    else
        if self.targetInfoCallbackCount > 0 then
            self.TargetUpdate(self, self.TargetInfo, nil)
        end
        logger:Information(string.format("No new target"))
    end
end

-- Processes accumulated target data during update cycles and dispatches any pending target info, effect, morale, temporary morale, and power events.
-- 
-- When a valid target with morale is present, pushes current effects (marking their IDs), ensures internal effect/health callbacks are registered as needed, emits TargetInfo and specific Morale/TemporaryMorale/Power updates if their callback counters are enabled, and then disables further periodic updates.
-- If no valid data appears before the configured max data search window elapses, stops periodic updates and logs a timeout.
function TargetEventHandling:Update()
    if self.target and self.target.GetMorale and self.target:GetMorale() > 0 then
        if self.targetHealthCallbackCount > 0 then
            self:AddHealthCallbackInternal()
        end

        if self.targetEffectCallbackCount > 0 then
            self.targetEffects = self.target:GetEffects()
            for i = 1, self.targetEffects:GetCount() do
                local effect = self.targetEffects:Get(i)
                self.effectIDs[effect:GetID()] = true
                self.TargetUpdate(self, self.EffectInfo, {
                    Target = self.target:GetName(),
                    Name = effect:GetName(),
                    StartTime = effect:GetStartTime(),
                    Category = effect:GetCategory(), 
                    ID = effect:GetID(),
                    Description = effect:GetDescription(), 
                    Duration = effect:GetDuration(), 
                    Icon = effect:GetIcon(), 
                    IsCurable = effect:IsCurable(), 
                    IsDebuff = effect:IsDebuff(),
                    TargetTime = self.targetTime,})
            end
            self:AddEffectCallbackInternal()
        end

        if self.targetInfoCallbackCount > 0 then
            self.TargetUpdate(self, self.TargetInfo, {  ["Name"] = self.target:GetName(), ["Level"] = self.target:GetLevel(),
                                                        ["Morale"] = self.target:GetMorale(), ["MaxMorale"] = self.target:GetMaxMorale(), 
                                                        ["TemporaryMorale"] = self.target:GetTemporaryMorale(), ["TemporaryMaxMorale"] = self.target:GetMaxTemporaryMorale(), 
                                                        ["Power"] = self.target:GetPower(), ["MaxPower"] = self.target:GetMaxPower()})
            if self.targetHealthCallbackCount > 0 then
                self.TargetUpdate(self, self.MoraleInfo, { ["Morale"] = self.target:GetMorale(), ["MaxMorale"] = self.target:GetMaxMorale() })
            end

            if self.targetTemporaryHealthCallbackCount > 0 then
                self.TargetUpdate(self, self.TemporaryMoraleInfo, self.target:GetTemporaryMorale())
            end

            if self.targetPowerCallbackCount > 0 then
                self.TargetUpdate(self, self.PowerInfo, self.target:GetPower())
            end
        end
        logger:Debug("Found Additional Target Info, stopping update cycles")
        self:SetWantsUpdates(false)
    elseif Turbine.Engine.GetGameTime() > self.maxDataSearchTime + self.targetTime then
        self:SetWantsUpdates(false)
        logger:Debug("Stopping Additional Target Info search due to timeout")
    end
end

-- Clears all tracked target state and internal target-related callbacks.
-- This removes any internal health, temporary health, power, effect, and effect-forwarding handlers,
-- stops per-frame updates, clears the stored target and its effects, and resets internal effect ID tables.
function TargetEventHandling:Clear()
    logger:Debug("Clearing Target Information")

    self:RemoveHealthCallbackInternal()
    self:RemoveTemporaryHealthCallbackInternal()
    self:RemovePowerCallbackInternal()
    self:RemoveEffectCallbackInternal()
    self:RemoveEffectForwardingCallbackInternal()

    self.targetEffects = nil
    self.target = nil
    self.effectIDs = nil
    self.effectForwardingIDs = nil

    self:SetWantsUpdates(false)

    ----collectgarbage()

    self.effectIDs = {}
    self.effectForwardingIDs = {}
end

-----------------------------------------------------------------------------------------
-- Health callbacks
-- Registers a callback to receive target morale (health) updates.
-- @param func Function to be called when the target's morale changes; it receives the MoraleInfo payload.
-- @return The callback handle returned by AddCallback which can be used to remove the callback.

function TargetEventHandling:AddHealthCallback(func)

    logger:Debug(string.format("Adding AddHealthCallback for func %s", tostring(func)))

    self:HandleTargetCallbackInternal(true)

    self.targetCallbackCount = self.targetCallbackCount + 1
    self.targetHealthCallbackCount = self.targetHealthCallbackCount + 1

    self:AddHealthCallbackInternal()

    local callback = AddCallback(self, "MoraleInfo", func)

    logger:Debug(string.format("Created AddHealthCallback %s for func %s, targetCallbackCount %s & targetHealthCallbackCount %s", tostring(callback), tostring(func), self.targetCallbackCount, self.targetHealthCallbackCount))

    return callback
end


-- Removes a previously registered health (morale) callback and updates internal callback state.
-- Decrements the overall target callback counter and the health-specific counter, removes the internal morale-change listener when the health count reaches zero, disables target-change handling when no target callbacks remain, and unregisters the provided callback from the "MoraleInfo" dispatcher.
-- @param callback The callback handle previously returned by AddHealthCallback to remove.
function TargetEventHandling:RemoveHealthCallback(callback) 
    if callback then

        logger:Debug(string.format("RemoveHealthCallback for callback %s", tostring(callback)))

        self.targetCallbackCount = self.targetCallbackCount - 1
        self.targetHealthCallbackCount = self.targetHealthCallbackCount - 1

        if self.targetHealthCallbackCount == 0 then
            self:RemoveHealthCallbackInternal()
        end

        if self.targetCallbackCount == 0 then
            self:HandleTargetCallbackInternal(false)
        end

        RemoveCallback(self, "MoraleInfo", callback)

        logger:Debug(string.format("RemoveHealthCallback for callback %s, targetCallbackCount %s & targetHealthCallbackCount %s", tostring(callback), self.targetCallbackCount, self.targetHealthCallbackCount))
    end
end

-- Registers an internal `MoraleChanged` callback on the current target to forward morale updates.
-- When a target exists, there is no existing internal `MoraleChanged` callback, and target handling is enabled for this handler, this creates a callback that invokes `TargetUpdate` with `MoraleInfo` containing the target's current `Morale` and `MaxMorale` whenever morale changes.
function TargetEventHandling:AddHealthCallbackInternal()
    if self.target and not(self.targetCallbacks["MoraleChanged"]) and not self.targetEnabled  then
        logger:Debug("Setting Internal AddHealthCallbackInternal")
        self.targetCallbacks["MoraleChanged"] = AddCallback(self.target, "MoraleChanged", function(sender, args)
                self.TargetUpdate(self, self.MoraleInfo, { ["Morale"] = self.target:GetMorale(), ["MaxMorale"] = self.target:GetMaxMorale() })
            end)
    end
end

-- Removes the internally registered `MoraleChanged` callback for the current target, if present.
-- Clears the internal reference; no action is taken if no such internal callback is registered.
function TargetEventHandling:RemoveHealthCallbackInternal()
    if self.targetCallbacks["MoraleChanged"] then
        logger:Debug("Removing Internal RemoveHealthCallbackInternal")
        RemoveCallback(self.target, "MoraleChanged", self.targetCallbacks["MoraleChanged"])
        self.targetCallbacks["MoraleChanged"] = nil
    end
end

-----------------------------------------------------------------------------------------
-- Temp callbacks
-- Registers a callback to receive temporary morale (temporary health) updates for the current target.
-- @param func Function to call when the target's temporary morale changes. Receives a single argument with the temporary morale information (or nil if unavailable).
-- @return A callback handle that can be used to remove the registration via RemoveTemporaryHealthCallback.

function TargetEventHandling:AddTemporaryHealthCallback(func)
    logger:Debug(string.format("Adding AddTemporaryHealthCallback for func %s", tostring(func)))

    self:HandleTargetCallbackInternal(true)

    self.targetCallbackCount = self.targetCallbackCount + 1
    self.targetTemporaryHealthCallbackCount = self.targetTemporaryHealthCallbackCount + 1

    self:AddTemporaryHealthCallbackInternal()

    local callback = AddCallback(self, "TemporaryMoraleInfo", func)

    logger:Debug(string.format("Created AddTemporaryHealthCallback %s for func %s, targetCallbackCount %s & targetTemporaryHealthCallbackCount %s", tostring(callback), tostring(func), self.targetCallbackCount, self.targetTemporaryHealthCallbackCount))

    return callback
end


-- Unregisters a temporary health (temporary morale) callback and updates internal target callback state.
-- If removing the callback causes the temporary health counter to reach zero the internal temporary-morale listener is removed.
-- If the total target callback counter reaches zero the internal target-change listener is removed.
-- @param callback The callback handle previously returned from AddTemporaryHealthCallback; if `nil`, no action is taken.
function TargetEventHandling:RemoveTemporaryHealthCallback(callback) 
    if callback then

        logger:Debug(string.format("RemoveTemporaryHealthCallback for callback %s", tostring(callback)))

        self.targetCallbackCount = self.targetCallbackCount - 1
        self.targetTemporaryHealthCallbackCount = self.targetTemporaryHealthCallbackCount - 1

        if self.targetTemporaryHealthCallbackCount == 0 then
            self:RemoveTemporaryHealthCallbackInternal()
        end

        if self.targetCallbackCount == 0 then
            self:HandleTargetCallbackInternal(false)
        end

        RemoveCallback(self, "TemporaryMoraleInfo", callback)

        logger:Debug(string.format("RemoveTemporaryHealthCallback for callback %s, targetCallbackCount %s & targetTemporaryHealthCallbackCount %s", tostring(callback), self.targetCallbackCount, self.targetTemporaryHealthCallbackCount))
    end
end

-- Registers an internal listener on the current target to forward temporary morale changes.
-- This sets self.targetCallbacks["TemporaryMoraleChanged"] to a callback that calls `TargetUpdate`
-- with `TemporaryMoraleInfo` when the target's temporary morale changes.
-- The listener is only created if there is a current target, no existing internal TemporaryMoraleChanged
-- callback, and target handling is not globally enabled.
function TargetEventHandling:AddTemporaryHealthCallbackInternal()
    if self.target and not(self.targetCallbacks["TemporaryMoraleChanged"]) and not self.targetEnabled  then
        logger:Debug("Setting Internal AddTemporaryHealthCallbackInternal")
        self.targetCallbacks["TemporaryMoraleChanged"] = AddCallback(self.target, "TemporaryMoraleChanged", function(sender, args)
                self.TargetUpdate(self, self.TemporaryMoraleInfo, self.target:GetTemporaryMorale())
        end)
    end
end

-- Removes the internal "TemporaryMoraleChanged" callback from the current target, if one is registered.
-- Clears the stored internal callback reference after removal.
function TargetEventHandling:RemoveTemporaryHealthCallbackInternal()
    if self.targetCallbacks["TemporaryMoraleChanged"] then
        logger:Debug("Removing Internal RemoveTemporaryHealthCallbackInternal")
        RemoveCallback(self.target, "TemporaryMoraleChanged", self.targetCallbacks["TemporaryMoraleChanged"])
        self.targetCallbacks["TemporaryMoraleChanged"] = nil
    end
end

-----------------------------------------------------------------------------------------
-- Power callbacks
-- Registers a callback to receive updates when the current target's power changes.
-- @param func Function invoked with power update information (`PowerInfo`) when the target's power changes.
-- @return The callback handle that can be used to remove the registered callback.

function TargetEventHandling:AddPowerCallback(func)
    
    logger:Debug(string.format("Adding AddPowerCallback for func %s", tostring(func)))

    self:HandleTargetCallbackInternal(true)

    self.targetCallbackCount = self.targetCallbackCount + 1
    self.targetPowerCallbackCount = self.targetPowerCallbackCount + 1

    self:AddPowerCallbackInternal()

    local callback = AddCallback(self, "PowerInfo", func)

    logger:Debug(string.format("Created AddPowerCallback %s for func %s, targetCallbackCount %s & targetPowerCallbackCount %s", tostring(callback), tostring(func), self.targetCallbackCount, self.targetPowerCallbackCount))

    return callback
end


-- Removes a previously registered power-change callback for the current target.
-- @param callback The callback handle previously returned by AddPowerCallback.
function TargetEventHandling:RemovePowerCallback(callback) 
    if callback then

        logger:Debug(string.format("RemovePowerCallback for callback %s", tostring(callback)))

        self.targetCallbackCount = self.targetCallbackCount - 1
        self.targetPowerCallbackCount = self.targetPowerCallbackCount - 1

        if self.targetPowerCallbackCount == 0 then
            self:RemovePowerCallbackInternal()
        end

        if self.targetCallbackCount == 0 then
            self:HandleTargetCallbackInternal(false)
        end

        RemoveCallback(self, "PowerInfo", callback)

        logger:Debug(string.format("RemovePowerCallback for callback %s, targetCallbackCount %s & targetPowerCallbackCount %s", tostring(callback), self.targetCallbackCount, self.targetPowerCallbackCount))
    end
end

-- Ensures an internal `PowerChanged` listener is registered on the current target to forward power updates via `TargetUpdate`.
-- Registers the listener only if a target exists, there is no existing internal `PowerChanged` callback, and target handling is not disabled.
function TargetEventHandling:AddPowerCallbackInternal()
    if self.target and not(self.targetCallbacks["PowerChanged"]) and not self.targetEnabled  then
        logger:Debug("Setting Internal AddPowerCallbackInternal")
        self.targetCallbacks["PowerChanged"] = AddCallback(self.target, "PowerChanged", function(sender, args)
                self.TargetUpdate(self, self.PowerInfo, self.target:GetPower())
            end)
    end
end

-- Removes the internal PowerChanged callback from the current target.
-- If an internal PowerChanged callback is registered, unregister it from self.target and clear its stored reference.
function TargetEventHandling:RemovePowerCallbackInternal()
    if self.targetCallbacks["PowerChanged"] then
        logger:Debug("Removing Internal RemovePowerCallbackInternal")
        RemoveCallback(self.target, "PowerChanged", self.targetCallbacks["PowerChanged"])
        self.targetCallbacks["PowerChanged"] = nil
    end
end


-----------------------------------------------------------------------------------------
-- Target info callbacks
-- Registers a callback to receive updates about the current target's basic information.
-- @param func Function called when target information is available; receives a table containing fields such as `Name`, `Level`, `Morale`, `Power`, and other target attributes, or `nil` when there is no target.
-- @return A callback handle usable with RemoveTargetInfoCallback to unregister the callback.

function TargetEventHandling:AddTargetInfoCallback(func)

    logger:Debug(string.format("Adding AddTargetInfoCallback for func %s", tostring(func)))

    self:HandleTargetCallbackInternal(true)

    self.targetCallbackCount = self.targetCallbackCount + 1
    self.targetInfoCallbackCount = self.targetInfoCallbackCount + 1

    local callback = AddCallback(self, "TargetInfo", func)

    logger:Debug(string.format("Created AddTargetInfoCallback %s for func %s, targetCallbackCount %s & targetInfoCallbackCount %s", tostring(callback), tostring(func), self.targetCallbackCount, self.targetInfoCallbackCount))

    return callback
end

-- Removes a previously registered TargetInfo callback and updates internal target-callback state.
-- Decrements the target and target-info callback counters, removes the callback handle from this instance,
-- and disables the internal target-change handling when the overall target callback count reaches zero.
-- @param callback The callback handle returned by AddTargetInfoCallback; if nil, no action is taken.
function TargetEventHandling:RemoveTargetInfoCallback(callback)
    if callback then

        logger:Debug(string.format("RemoveTargetInfoCallback for callback %s", tostring(callback)))

        self.targetCallbackCount = self.targetCallbackCount - 1
        self.targetInfoCallbackCount = self.targetInfoCallbackCount - 1

        if self.targetCallbackCount == 0 then
            self:HandleTargetCallbackInternal(false)
        end

        RemoveCallback(self, "TargetInfo", callback)

        logger:Debug(string.format("RemoveTargetInfoCallback for callback %s, targetCallbackCount %s & targetInfoCallbackCount %s", tostring(callback), self.targetCallbackCount, self.targetInfoCallbackCount))
    end
end

-- Enable or disable the internal TargetChanged callback on the local player.
-- When enabled, the internal callback triggers TargetEvents() whenever the player's target changes.
-- Does nothing if targets are globally disabled.
-- @param value boolean — `true` to register the internal TargetChanged callback, `false` to remove it.
function TargetEventHandling:HandleTargetCallbackInternal(value)
    if not self.targetEnabled  then
        if value and not(self.callbacks["TargetChanged"]) then
            logger:Debug("Setting Internal HandleTargetCallbackInternal")
            self.callbacks["TargetChanged"] = AddCallback(self.player, "TargetChanged", function(sender, args) self:TargetEvents() end)
        elseif not(value) and self.callbacks["TargetChanged"] then
            logger:Debug("Removing Internal HandleTargetCallbackInternal")
            RemoveCallback(self.player, "TargetChanged", self.callbacks["TargetChanged"])
            self.callbacks["TargetChanged"] = nil
        end
    end
end

-----------------------------------------------------------------------------------------
-- Effect callbacks
-- Registers a callback to receive effect information for the current target.
-- The callback will be invoked with effect details whenever effect events are emitted.
-- @param func Function to call when effect information is available; receives the effect data as its argument.
-- @return The callback handle that can be used to remove the subscription.


function TargetEventHandling:AddEffectCallback(func)
    
    logger:Debug(string.format("Adding AddEffectCallback for func %s", tostring(func)))

    self:HandleTargetCallbackInternal(true)

    self.targetCallbackCount = self.targetCallbackCount + 1
    self.targetEffectCallbackCount = self.targetEffectCallbackCount + 1

    self:AddEffectCallbackInternal()

    local callback = AddCallback(self, "EffectInfo", func)

    logger:Debug(string.format("Created AddEffectCallback %s for func %s, targetCallbackCount %s & targetEffectCallbackCount %s", tostring(callback), tostring(func), self.targetCallbackCount, self.targetEffectCallbackCount))

    return callback
end


-- Removes a previously registered effect callback for the current target.
-- If `callback` is the last registered effect callback, the internal effect listener is removed;
-- if it is the last target-related callback overall, target change handling is disabled.
-- @param callback The callback handle returned by AddEffectCallback; if `nil`, no action is taken.
function TargetEventHandling:RemoveEffectCallback(callback) 
    if callback then

        logger:Debug(string.format("RemoveEffectCallback for callback %s", tostring(callback)))

        self.targetCallbackCount = self.targetCallbackCount - 1
        self.targetEffectCallbackCount = self.targetEffectCallbackCount - 1

        if self.targetEffectCallbackCount == 0 then
            self:RemoveEffectCallbackInternal()
        end

        if self.targetCallbackCount == 0 then
            self:HandleTargetCallbackInternal(false)
        end

        RemoveCallback(self, "EffectInfo", callback)

        logger:Debug(string.format("RemoveEffectCallback for callback %s, targetCallbackCount %s & targetEffectCallbackCount %s", tostring(callback), self.targetCallbackCount, self.targetEffectCallbackCount))
    end
end

-- Registers an internal EffectAdded handler on the current target's effects to forward newly added effect details and record their IDs.
-- The handler is installed only when a target and its effects collection exist, there is no existing internal "EffectAddedBase" callback, target handling is enabled, and effect handling is not disabled.
function TargetEventHandling:AddEffectCallbackInternal()
    if self.target and self.targetEffects and not(self.targetEffectCallbacks["EffectAddedBase"]) and not self.targetEnabled and not self.targetEffectsDisabled  then
        logger:Debug("Setting Internal AddEffectCallbackInternal")
        self.targetEffectCallbacks["EffectAddedBase"] = AddCallback(self.targetEffects, "EffectAdded", function(sender, args)
            if self.targetEffects then
                local effect = self.targetEffects:Get(args.Index)
                if not self.effectIDs[effect:GetID()] then
                    self.TargetUpdate(self, self.EffectInfo, 
                    {
                        Target = self.target:GetName(),
                        Name = effect:GetName(),
                        StartTime = effect:GetStartTime(),
                        Category = effect:GetCategory(), 
                        ID = effect:GetID(),
                        Description = effect:GetDescription(),
                        Duration = effect:GetDuration(), 
                        Icon = effect:GetIcon(), 
                        IsCurable = effect:IsCurable(), 
                        IsDebuff = effect:IsDebuff(),
                        IsDispellable = effect.IsDispellable and effect:IsDispellable() or false,
                        TargetTime = self.targetTime,
                    })
                    self.effectIDs[effect:GetID()] = true
                end
            end
        end)
    end
end

-- Removes the internal "EffectAdded" callback registered on the current target's effects, if present.
-- Clears the stored reference for that internal callback after removal.
function TargetEventHandling:RemoveEffectCallbackInternal()
    if self.targetEffectCallbacks["EffectAddedBase"] then
        logger:Debug("Removing Internal RemoveEffectCallbackInternal")
        RemoveCallback(self.targetEffects, "EffectAdded", self.targetEffectCallbacks["EffectAddedBase"])
        self.targetEffectCallbacks["EffectAddedBase"] = nil
    end
end

-----------------------------------------------------------------------------------------
-- Effect Forwarding callbacks
-- Registers a callback to receive forwarded effect events from the current target.
-- @param func Function to be called when a forwarded effect event occurs; receives effect data as provided by the handler.
-- @return The callback handle that can be passed to the corresponding remove function to unregister this callback.


function TargetEventHandling:AddEffectForwardingCallback(func)
    
    logger:Debug(string.format("Adding AddEffectForwardingCallback for func %s", tostring(func)))

    self:HandleTargetCallbackInternal(true)

    self.targetCallbackCount = self.targetCallbackCount + 1
    self.targetEffectForwardingCallbackCount = self.targetEffectForwardingCallbackCount + 1

    self:AddEffectForwardingCallbackInternal()

    local callback = AddCallback(self, "EffectForwarding", func)

    logger:Debug(string.format("Created AddEffectForwardingCallback %s for func %s, targetCallbackCount %s & targetEffectForwardingCallbackCount %s", tostring(callback), tostring(func), self.targetCallbackCount, self.targetEffectForwardingCallbackCount))

    return callback
end


-- Removes a previously registered effect-forwarding callback and updates internal callback tracking.
-- Decrements the overall target callback count and the effect-forwarding-specific count, removes internal forwarding listeners when their count reaches zero, and unregisters the provided callback handle.
-- @param callback The callback handle returned by AddEffectForwardingCallback; if nil the function does nothing.
function TargetEventHandling:RemoveEffectForwardingCallback(callback) 
    if callback then

        logger:Debug(string.format("RemoveEffectForwardingCallback for callback %s", tostring(callback)))

        self.targetCallbackCount = self.targetCallbackCount - 1
        self.targetEffectForwardingCallbackCount = self.targetEffectForwardingCallbackCount - 1

        if self.targetEffectForwardingCallbackCount == 0 then
            self:RemoveEffectForwardingCallbackInternal()
        end

        if self.targetCallbackCount == 0 then
            self:HandleTargetCallbackInternal(false)
        end

        RemoveCallback(self, "EffectForwarding", callback)

        logger:Debug(string.format("RemoveEffectForwardingCallback for callback %s, targetCallbackCount %s & targetEffectForwardingCallbackCount %s", tostring(callback), self.targetCallbackCount, self.targetEffectForwardingCallbackCount))
    end
end

-- Registers an internal handler to forward newly added target effects and record their IDs.
-- The handler is created only when a valid target and targetEffects exist, effect forwarding is enabled,
-- no existing internal forwarding handler is present, and targets/effects are not disabled. It forwards each
-- new effect once and tracks its ID to avoid duplicates.
function TargetEventHandling:AddEffectForwardingCallbackInternal()
    if self.target and self.targetEffects and not(self.targetEffectCallbacks["EffectAddedForwarding"]) and not self.targetEnabled and not self.targetEffectsDisabled  then
        logger:Debug("Setting Internal AddEffectForwardingCallbackInternal")
        self.targetEffectCallbacks["EffectAddedForwarding"] = AddCallback(self.targetEffects, "EffectAdded", function(sender, args)
            if self.targetEffects then
                local effect = self.targetEffects:Get(args.Index)
                if not self.effectForwardingIDs[effect:GetID()] then
                    self.TargetUpdate(self, self.EffectForwarding, effect)
                    self.effectForwardingIDs[effect:GetID()] = true
                end
            end
        end)
    end
end

-- Removes the internal effect-forwarding "EffectAdded" listener if registered and clears its stored reference.
function TargetEventHandling:RemoveEffectForwardingCallbackInternal()
    if self.targetEffectCallbacks["EffectAddedForwarding"] then
        logger:Debug("Removing Internal RemoveEffectForwardingCallbackInternal")
        RemoveCallback(self.targetEffects, "EffectAdded", self.targetEffectCallbacks["EffectAddedForwarding"])
        self.targetEffectCallbacks["EffectAddedForwarding"] = nil
    end
end


function TargetEventHandling:Unload()
    self:RemoveHealthCallback()
    self:RemoveEffectCallbackInternal()
    self:RemoveEffectForwardingCallbackInternal()
    self:RemoveTemporaryHealthCallbackInternal()
    self:RemoveHealthCallbackInternal()
    self:RemovePowerCallbackInternal()
    self:HandleTargetCallbackInternal(false)
    self:Clear()
    self:SetParent(nil)
end

function TargetEventHandling:GetActives()
    return self.targetCallbackCount, self.targetInfoCallbackCount, self.targetHealthCallbackCount, self.targetTemporaryHealthCallbackCount, self.targetPowerCallbackCount, self.targetEffectCallbackCount, self.targetEffectForwardingCallbackCount
end

function TargetEventHandling:IsTargetActive()
    return self.targetCallbackCount > 0 and not self.targetEnabled
end

function TargetEventHandling:IsTargetEffectActive()
    return self.targetEffectCallbackCount > 0 and not self.targetEffectsDisabled
end