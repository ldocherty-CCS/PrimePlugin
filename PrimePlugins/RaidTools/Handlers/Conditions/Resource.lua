-- Resource handling
function ConditionHandler:AddResourceCallback(conditionName, conditionType, conditionInfo)

    for key, value in pairs(conditionInfo) do
        local tableName = string.format("Resource|%s", value.Comparator, value.Threshold)
        
        if not self.resourceData[conditionName] then
            self.resourceData[conditionName] = {}
        end
    
        self.resourceData[conditionName][tableName] = 
        {
            ["Comparator"] = value.Comparator or "<",
            ["Threshold"] = value.Threshold or 0,
        }
    end

    if self.attributeCallbackCount == 0 then
        self.ClassAttr = self.player:GetClassAttributes()

        self.attributeFunction = function(number)
            for key, value in pairs(self.resourceData) do
                for key2, value2 in pairs(value) do
                    self.conditionTables[key].StatusTable[key2] = self.compareFunctions[value2.Comparator](number, value2.Threshold) and 1 or 0
                    self:CheckConditions(key)
                end
            end
        end

        if self.playerClass == Turbine.Gameplay.Class.Beorning then
            self.attributeFunction(self.ClassAttr:GetWrath())
            if not(self.attrCallbacks["WrathChanged"] ) then self.attrCallbacks["WrathChanged"] = {} end
            table.insert(self.attrCallbacks["WrathChanged"], AddCallback(self.ClassAttr, "WrathChanged", function(sender, args) 
                self.attributeFunction(self.ClassAttr:GetWrath()) 
            end))
        elseif self.playerClass == Turbine.Gameplay.Class.Champion then
            self.attributeFunction(self.ClassAttr:GetFervor())
            if not(self.attrCallbacks["FervorChanged"] ) then self.attrCallbacks["FervorChanged"] = {} end
            table.insert(self.attrCallbacks["FervorChanged"], AddCallback(self.ClassAttr, "FervorChanged", function(sender, args) 
                self.attributeFunction( self.ClassAttr:GetFervor()) 
            end))
        elseif self.playerClass == Turbine.Gameplay.Class.Hunter then
            self.attributeFunction(self.ClassAttr:GetFocus())
            if not(self.attrCallbacks["FocusChanged"] ) then self.attrCallbacks["FocusChanged"] = {} end
            table.insert(self.attrCallbacks["FocusChanged"], AddCallback(self.ClassAttr, "FocusChanged", function(sender, args) 
                self.attributeFunction( self.ClassAttr:GetFocus()) 
            end))
        elseif self.playerClass == (Turbine.Gameplay.Class.Mariner or Turbine.Gameplay.Class.Corsair or Turbine.Gameplay.Class.Chicken) then
            self.attributeFunction(self.ClassAttr:GetBalance())
            if not(self.attrCallbacks["BalanceChanged"] ) then self.attrCallbacks["BalanceChanged"] = {} end
            table.insert(self.attrCallbacks["BalanceChanged"], AddCallback(self.ClassAttr, "BalanceChanged", function(sender, args) 
                self.attributeFunction( self.ClassAttr:GetBalance()) 
            end))
        elseif self.playerClass == Turbine.Gameplay.Class.RuneKeeper then
            if not(self.attrCallbacks["AttunementChanged"] ) then self.attrCallbacks["AttunementChanged"] = {} end
            self.attributeFunction(self.ClassAttr:GetAttunement())
            table.insert(self.attrCallbacks["AttunementChanged"], AddCallback(self.ClassAttr, "AttunementChanged", function(sender, args) 
                self.attributeFunction( self.ClassAttr:GetAttunement()) 
            end))
        end
    end

    self.attributeCallbackCount = self.attributeCallbackCount + 1
end

function ConditionHandler:RemoveResourceCallback(conditionName, conditionType, conditionInfo)
    for key, value in pairs(self.resourceData) do
        for key2, value2 in pairs(value) do
            if key2 == conditionName then
                self.resourceData[key][key2] = nil
            end
        end
    end

    self.attributeCallbackCount = self.attributeCallbackCount - 1

    if self.attributeCallbackCount == 0 then
        for name, callbackTable in pairs(self.attrCallbacks) do
            for key, callback in pairs(callbackTable) do
                RemoveCallback(self.ClassAttr, name, callback)
                self.attrCallbacks[name][key] = nil
            end
            self.attrCallbacks[name] = nil 
        end
    end
end