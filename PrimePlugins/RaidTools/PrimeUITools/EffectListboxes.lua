PrimeUIEffectListBox = class(PrimeUIBaseUIElement)
function PrimeUIEffectListBox:Constructor(parent, data)
    PrimeUIBaseUIElement.Constructor(self, parent, data)

    self.width = data.Width
    self.height = data.Height  
    self.orientation = Turbine.UI.Orientation[data.Orientation]  
    self.itemSize = data.Effect_Size * data.Scale
    self.allBuffs = data.All_Buffs
    self.allDebuffs = data.All_Debuffs
    self.trackTarget = data.Track_Target
    self.ignorePermanent = data.Ignore_Permanent_Target_Effects
    self.handleEffectExpiration = data.Handle_Effect_Expiration

    self.effectItemTable = {
        Effect_Size = data.Effect_Size or 32,
        Scale = data.Scale or 1,
        Spacing = data.Spacing or 1,
        BorderSize = data.BorderSize or 1,
        BorderColour = self:ColourTupleToTurbineColour(data.BorderColour) or Turbine.UI.Color.Black,
        Show_Duration = data.Show_Duration,
        Effect_Duration_Font = Turbine.UI.Lotro.Font[data.Effect_Duration_Font] or Turbine.UI.Lotro.Font.Verdana12,
        Effect_Duration_TextAlignment = Turbine.UI.ContentAlignment[data.Effect_Duration_TextAlignment] or Turbine.UI.ContentAlignment.BottomRight,
        Visibility_Threshold = data.Visibility_Threshold or 5, 
        Show_Stack = data.Show_Stack or data.Show_Stack == nil, 
        Effect_Stack_Font = Turbine.UI.Lotro.Font[data.Effect_Stack_Font] or Turbine.UI.Lotro.Font.Verdana12,
        Effect_Stack_TextAlignment = Turbine.UI.ContentAlignment[data.Effect_Stack_TextAlignment] or Turbine.UI.ContentAlignment.BottomLeft,
        Simple = data.Simple,
    }

    self:SetParent(parent)
    self:SetSize(self.width, self.height)
    self:SetMouseVisible(false)
    self:SetVisible(true)

    self.ListBox = Turbine.UI.ListBox()
    self.ListBox:SetParent(self)
    self.ListBox:SetSize(self.width, self.height)
    self.ListBox:SetOrientation(self.orientation)
    self.ListBox:SetReverseFill(data.Reverse_Fill)
    self.ListBox:SetFlippedLayout(data.Flipped_Layout)
    self.ListBox:SetMouseVisible(false)

    
    self.Effect_BlackList = data.Effect_BlackList
    self.BlackListPresent = data.Effect_BlackList and tablelength(self.Effect_BlackList) > 0
    self.Use_White_List = data.Use_White_List
    self.White_List = data.Effect_WhiteList or {}

    if self.orientation == Turbine.UI.Orientation.Horizontal then
        self.ListBox:SetMaxColumns(math.floor(self.width / self.itemSize))
    else
        self.ListBox:SetMaxRows(math.floor(self.height / self.itemSize))
    end

    self.sortFunction = function(a, b)
        if a:GetValue() > 99999 and b:GetValue() > 99999 or a:GetValue() == b:GetValue() then
            return a:GetName() < b:GetName()
        else
            return a:GetValue() > b:GetValue()
        end  
    end

    self.SkillID = {}
    self.loaded = true

    self.removeList = {}

    self.Update = function(sender, args)
        for _, v in pairs(self.removeList) do
            self:Remove(v)
        end

        self.removeList = {}

        self:SetWantsUpdates(false)
    end
end

function PrimeUIEffectListBox:Initialise()
end

function PrimeUIEffectListBox:SetTriggers(parent, data)
    if self.trackTarget then
        if not parent.targetInfoCallbacks then parent.targetInfoCallbacks = {} end
        table.insert(parent.targetInfoCallbacks, TargetHandlerObject:AddTargetInfoCallback(function(value) 
            if value then
            else
                self:ClearListBox()
            end
        end))

        if not parent.targetEffectForwardingCallbacks then parent.targetEffectForwardingCallbacks = {} end
        table.insert(parent.targetEffectForwardingCallbacks, TargetHandlerObject:AddEffectForwardingCallback(function(args) 
            if self.loaded then 
                local duration = args:GetDuration()
                if duration < 9999999 or not self.ignorePermanent then
                    self:EffectAddedFunction(args) 
                end
            end
        end))
    else
        PrimeUIObjects.AddCallbackToObject(parent, "EffectAdded", function(args)
            if self.loaded then self:EffectAddedFunction(args) end
        end, nil)

        PrimeUIObjects.AddCallbackToObject(parent, "EffectRemoved", function(args)
            if self.loaded then self:EffectRemoveFunction(args) end
        end, nil)
    end
end

function PrimeUIEffectListBox:InternalTriggerFunction(triggerInfo, eventArgs)

end

function PrimeUIEffectListBox:EffectAddedFunction(effect)
    local debuff = effect:IsDebuff()
    if not(debuff) and self.allBuffs or debuff and self.allDebuffs then
        if self.BlackListPresent and self.Effect_BlackList[effect:GetName()] then 
            return 
        end

        if self.Use_White_List and not self.White_List[effect:GetName()] then
            return
        end

        local ID = effect:GetID()

        local effectItem = PrimeUITools.PrimeUIEffectBox(effect, self.effectItemTable)

        if self.handleEffectExpiration or self.trackTarget then
            AddCallback(effectItem, "TimerEnded", 
            function() 
                self:ScheduleRemove(effectItem)
            end)
        end

        self:Add(effectItem)

        self.SkillID[ID] = effectItem
    end
end

function PrimeUIEffectListBox:EffectRemoveFunction(effect)
    local ID = effect:GetID()
    if self.SkillID[ID] then
        self:Remove(self.SkillID[ID])
        self.SkillID[ID] = nil
    end
end

function PrimeUIEffectListBox:Add(item)
    self.ListBox:AddItem(item)
    self.ListBox:Sort(self.sortFunction)
end

function PrimeUIEffectListBox:ScheduleRemove(item)
    table.insert(self.removeList, item)
    self:SetWantsUpdates(true)
end

function PrimeUIEffectListBox:Remove(item)
    item:SetVisible(false)
    local result, data = pcall(self.ListBox.RemoveItem, self.ListBox, item)
    if result then
        item:Unload()
        self.ListBox:Sort(self.sortFunction)
    else
        ThrowException(result)
    end
end

function PrimeUIEffectListBox:ClearListBox()
    for i = 1, self.ListBox:GetItemCount() do
        self.ListBox:GetItem(i):SetVisible(false)
        self.ListBox:GetItem(i):Unload()
    end
    self.ListBox:ClearItems()
end

function PrimeUIEffectListBox:Unload()
    self.loaded = false
    self:ClearListBox()
end