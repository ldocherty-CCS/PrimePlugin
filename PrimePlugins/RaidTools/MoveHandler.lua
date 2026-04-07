function MoveWindow(mode)
    _G.countdownWindow:ToggleMove()

    for key, value in pairs(BuffWindowObjects) do
        value:ToggleMove()
    end
    if InstanceController:GetKillTracker() ~= nil then InstanceController:GetKillTracker():ToggleMove() end ---
    if Target ~= nil then Target:ToggleMove() end ---
    --if Settings.REnabled then ratTracker:ToggleMove() end
    if EventWindows:GetAlertWindow() then EventWindows:GetAlertWindow():ToggleMove() end ---
    if EventWindows:GetEffectWindow() then EventWindows:GetEffectWindow():ToggleMove() end ---
    if EventWindows:GetTimerWindow() then EventWindows:GetTimerWindow():ToggleMove() end -- 
    if combatTimer then combatTimer:ToggleMove() end --
    if skillTimers then skillTimers:ToggleMove() end --
    if activeTimers then activeTimers:ToggleMove() end --
    --if tablelength(SkillAlerts.PlayerEffects[Player:GetClass()]) > 0 then skillWindow:ToggleMove() end --
    if(mode) then
        if Settings.LEnabled then 
            if(not logWindow:IsVisible())then
                logWindow:SetVisible(not logWindow:IsVisible())
            end
        end
    else
        if Settings.LEnabled then
            if(logWindow:IsVisible())then
                logWindow:SetVisible(false)
            end
        end
    end
end

function MoveTimers()
    if combatTimer then combatTimer:ToggleMove() end --
    if skillTimers then skillTimers:ToggleMove() end --
    if activeTimers then activeTimers:ToggleMove() end --
    if EventWindows:GetTimerWindow() then EventWindows:GetTimerWindow():ToggleMove() end -- 
    for key, value in pairs(BuffWindowObjects) do
        value:ToggleMove()
    end
end

function MoveWindows(mode)
    if EventWindows:GetAlertWindow() then EventWindows:GetAlertWindow():ToggleMove() end
    if EventWindows:GetEffectWindow() then EventWindows:GetEffectWindow():ToggleMove() end
    if Target ~= nil then Target:ToggleMove() end
    if InstanceController:GetKillTracker() ~= nil then InstanceController:GetKillTracker():ToggleMove() end
    _G.countdownWindow:ToggleMove()
    if(mode) then
        if Settings.LEnabled then 
            if(not logWindow:IsVisible())then
                logWindow:SetVisible(not logWindow:IsVisible())
            end
        end
    else
        if Settings.LEnabled then
            if(logWindow:IsVisible())then
                logWindow:SetVisible(false)
            end
        end
    end
    for key, value in pairs(BuffWindowObjects) do
        value:ToggleMove()
    end
    if IWB then IWB:ToggleMove() end
end

function MoveActionBars()
    if ActiveSkillBars then
        for _, value in pairs(ActiveSkillBars) do
            value:ToggleMove()
        end
    end
    if Settings.SkillbarPopups then SkillPopups:ToggleMove() end
end