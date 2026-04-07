function SetEffectAddedPetTriggerFunction(sender, uiData, triggerFunction)
    EffectObjectTrigger():SetTriggerFunction(sender, uiData["EffectAdded_Pet"], triggerFunction, "EffectAddedPet")
end