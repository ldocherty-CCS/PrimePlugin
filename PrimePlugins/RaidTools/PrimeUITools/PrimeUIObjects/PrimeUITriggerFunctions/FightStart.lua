function SetFightStartTriggerFunction(sender, uiData, triggerFunction)
    FightTrigger():SetTriggerFunction(sender, uiData["FightStart"], triggerFunction, "FightEventStart")
end