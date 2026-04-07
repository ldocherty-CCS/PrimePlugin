function SetDNFAppliedTriggerFunction(sender, uiData, triggerFunction)
    DNFTrigger():SetTriggerFunction(sender, uiData["DNFApplied"], triggerFunction, "DNFApplication")
end