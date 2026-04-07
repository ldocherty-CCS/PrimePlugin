AlignmentInput = class(DropdownInput)
function AlignmentInput:Constructor(width, text, currentValue, options, changeFunction)
    self:Initialise(width, 22, text)

    self.changeFunction = changeFunction
    
    local sortedKeys = {}
    for key, _ in spairs(options, function(t, a, b) return a < b end) do 
        sortedKeys[key]  = key
    end
    

    self:CreateDropdown(sortedKeys, currentValue)

    self:Format()
end