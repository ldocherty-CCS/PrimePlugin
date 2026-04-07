function SetEffectAddedTriggerFunction(sender, uiData, triggerFunction)
    EffectObjectTrigger():SetTriggerFunction(sender, uiData["EffectAdded"], triggerFunction, "EffectAdded")
end