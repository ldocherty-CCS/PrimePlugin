math.round = function(number) 
    return math.floor(number + 0.5) 
end

math.clamp = function(value, lower, upper)
    return math.max(lower, math.min(upper, value))
end