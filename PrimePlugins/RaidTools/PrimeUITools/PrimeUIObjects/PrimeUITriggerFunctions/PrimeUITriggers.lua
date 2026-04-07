function SetTriggers(sender, uiData, triggerFunction)
    if tablelength(uiData["EventTrigger"]) > 0 then
        SetEventTriggerTriggerFunction(sender, uiData, triggerFunction)
    end

    if tablelength(uiData["Event"]) > 0 then
        SetEventTriggerFunction(sender, uiData, triggerFunction)
    end

    if tablelength(uiData["CountEvent"]) > 0 then
        SetCountEventTriggerFunction(sender, uiData, triggerFunction)
    end

    -- Effect sender
    if tablelength(uiData["EffectAdded"]) > 0 then
        SetEffectAddedTriggerFunction(sender, uiData, triggerFunction)
    end

    if tablelength(uiData["EffectRemoved"]) > 0 then
        SetEffectRemovedTriggerFunction(sender, uiData, triggerFunction)
    end

    if tablelength(uiData["Effects"]) > 0 then
        SetEffectsTriggerFunction(sender, uiData, triggerFunction)
    end

    -- Effect Group
    if tablelength(uiData["EffectAdded_Group"]) > 0 then
        SetEffectAddedGroupTriggerFunction(sender, uiData, triggerFunction)
    end

    -- Effect Target
    if tablelength(uiData["EffectAdded_Target"]) > 0 then
        SetEffectAddedTargetTriggerFunction(sender, uiData, triggerFunction)
    end

    -- Effect Pet
    if tablelength(uiData["EffectAdded_Pet"]) > 0 then
        SetEffectAddedPetTriggerFunction(sender, uiData, triggerFunction)
    end

    -- Skills
    if tablelength(uiData["Skills"]) > 0 then
        SetSkillTriggerFunction(sender, uiData, triggerFunction)
    end

    -- Environment Chat
    if tablelength(uiData["StandardChat"]) > 0 then
        SetStandardChatTriggerFunction(sender, uiData, triggerFunction)
    end

    if tablelength(uiData["PartyChat"]) > 0 then
        SetPartyChatTriggerFunction(sender, uiData, triggerFunction)
    end

    if tablelength(uiData["SayChat"]) > 0 then
        SetSayChatTriggerFunction(sender, uiData, triggerFunction)
    end

    -- Combat Chat
    if tablelength(uiData["EnemyHits"]) > 0 then
        SetEnemyHitsTriggerFunction(sender, uiData, triggerFunction)
    end

    if tablelength(uiData["PlayerHits"]) > 0 then
        SetPlayerHitsTriggerFunction(sender, uiData, triggerFunction)
    end

    if tablelength(uiData["PlayerHeal"]) > 0 then
        SetPlayerHealTriggerFunction(sender, uiData, triggerFunction)
    end

    if tablelength(uiData["PlayerBenefit"]) > 0 then
        SetPlayerBenefitTriggerFunction(sender, uiData, triggerFunction)
    end

    if tablelength(uiData["CCBreak"]) > 0 then
        SetCCBreakTriggerFunction(sender, uiData, triggerFunction)
    end

    if tablelength(uiData["Corruption"]) > 0 then
        SetCorruptionTriggerFunction(sender, uiData, triggerFunction)
    end

    -- Enivorment events
    if tablelength(uiData["DefeatEvent"]) > 0 then
        SetDefeatEventTriggerFunction(sender, uiData, triggerFunction)
    end

    -- Instance Fights
    if tablelength(uiData["FightStart"]) > 0 then
        SetFightStartTriggerFunction(sender, uiData, triggerFunction)
    end

    if tablelength(uiData["FightPhase"]) > 0 then
        SetFightPhaseTriggerFunction(sender, uiData, triggerFunction)
    end

    if tablelength(uiData["FightEnd"]) > 0 then
        SetFightEndTriggerFunction(sender, uiData, triggerFunction)
    end

    -- Actions
    if tablelength(uiData["Actions"]) > 0 then
        SetActionsTriggerFunction(sender, uiData, triggerFunction)
    end

    -- Quests
    if tablelength(uiData["Quest Accepted"]) > 0 then
        SetQuestAcceptedTriggerFunction(sender, uiData, triggerFunction)
    end

    if tablelength(uiData["Quest or Deed Completed"]) > 0 then
        SetQuestCompletedTriggerFunction(sender, uiData, triggerFunction)
    end

    if tablelength(uiData["New Deed"]) > 0 then
        SetNewDeedTriggerFunction(sender, uiData, triggerFunction)
    end

    -- DNF
    if tablelength(uiData["DNFApplied"]) > 0 then
        SetDNFAppliedTriggerFunction(sender, uiData, triggerFunction)
    end

    if tablelength(uiData["DNFRemoved"]) > 0 then
        SetDNFRemovedTriggerFunction(sender, uiData, triggerFunction)
    end

    if tablelength(uiData["Target_Info"]) > 0 then
        SetTargetInfoTriggerFunction(sender, uiData, triggerFunction)
    end

    -- PvP
    if tablelength(uiData["PvP KB"]) > 0 then
        SetPvPKBTriggerFunction(sender, uiData, triggerFunction)
    end

    if tablelength(uiData["PvP Death"]) > 0 then
        SetPvPDeathTriggerFunction(sender, uiData, triggerFunction)
    end
end