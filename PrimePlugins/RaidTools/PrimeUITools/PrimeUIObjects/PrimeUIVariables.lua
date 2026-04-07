function PrimeUI:Variables(data, parent)
    for key, value in pairs(data.Variables) do
        self.userVars[key] = value.Value
    end
    
    return nil, nil
end