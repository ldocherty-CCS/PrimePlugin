local logger = PrimePlugins.PrimeCore.ErrorHandling.CreateOrGetLogger("Callbacks", PrimePlugins.PrimeCore.ErrorHandling.LoggerType.Core)

-- Registers a callback on the given object's event field, supporting single or multiple callbacks.
-- If the event field is nil it is set to the callback; if it already holds a callback it is converted to a list and the new callback is appended; if it is already a list the callback is appended.
-- @param object Table whose event field will receive the callback.
-- @param event Key (typically a string) identifying the event field on the object.
-- @param callback Function to register.
-- @return The same `callback` that was registered.
-- @throws If `object` is nil, throws an exception with message "Callback Object is null for <event><callback>" and then throws the current call stack.
function AddCallback(object, event, callback)
    logger:Debug(string.format("Adding Callback function %s for Event %s to Object %s", tostring(callback), tostring(event), tostring(object)))
    if object == nil then 
        PrimePlugins.PrimeCore.ErrorHandling.ThrowException("Callback Object is null for " .. tostring(event) .. tostring(callback))
        PrimePlugins.PrimeCore.ErrorHandling.ThrowException(Turbine.Engine.GetCallStack())
    end

    if (object[event] == nil) then
        object[event] = callback
    else
        if (type(object[event]) == "table") then
            table.insert(object[event], callback)
        else
            object[event] = {object[event], callback}
        end
    end
    return callback
end

-- Removes a previously registered callback for the specified event on the given object.
-- If the event's current value equals `callback` it clears the event; if the event value is a table it removes the matching entry from that table.
-- @param object The target object containing the event field; must not be nil.
-- @param event The event name/key whose callback is being removed.
-- @param callback The callback function or value to remove.
-- @throws Raises an exception when `object` is nil and also throws the current call stack.
function RemoveCallback(object, event, callback)
    logger:Debug(string.format("Removing Callback %s for Event %s from Object %s", tostring(callback), tostring(event), tostring(object)))
    if object == nil then 
        PrimePlugins.PrimeCore.ErrorHandling.ThrowException("Callback Object is null for " .. tostring(event) .. tostring(callback))
        PrimePlugins.PrimeCore.ErrorHandling.ThrowException(Turbine.Engine.GetCallStack())

        return nil
    end

    if (object[event] == callback) then
        object[event] = nil
    else
        if (type(object[event]) == "table") then
            for i = 1, #object[event] do
                if (object[event][i] == callback) then
                    table.remove(object[event], i)
                    break
                end
            end
        end
    end
end