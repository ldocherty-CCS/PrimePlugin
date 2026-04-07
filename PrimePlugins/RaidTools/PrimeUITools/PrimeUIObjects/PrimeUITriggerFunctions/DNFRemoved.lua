function SetDNFAppliedTriggerFunction(sender, uiData, triggerFunction)
    DNFTrigger():SetTriggerFunction(sender, uiData["DNFRemoved"], triggerFunction, "DNFRemoval")
end