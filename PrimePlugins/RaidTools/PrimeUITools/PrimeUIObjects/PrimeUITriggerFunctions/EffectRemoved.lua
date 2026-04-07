function SetEffectRemovedTriggerFunction(sender, uiData, triggerFunction)
    EffectObjectTrigger():SetTriggerFunction(sender, uiData["EffectRemoved"], triggerFunction, "EffectRemoved")
end