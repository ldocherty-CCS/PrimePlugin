function PrimeUI:EventKeyword(data, parent)
    local valuebar = EventKeyword(parent, data)
    valuebar:SetTriggers(parent, data)
    self.lookup[data.NickName or ""] = valuebar  
        
    return valuebar, nil
end