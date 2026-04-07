function SetFightEndTriggerFunction(sender, uiData, triggerFunction)
    FightTrigger():SetTriggerFunction(sender, uiData["FightEnd"], triggerFunction, "FightEventEnd")
end