function ChatHandler:DeathChatHandling(message)

    if string.find(message, "freed") then
        local culprit, target, ccType = string.match(message, "(.*) ha[sv]e? freed (.*) from a (.*)!")
        self.ChatEvent(self, self.CCBreak, {["Culprit"] = string.gsub(culprit, "You", self.player:GetName()), ["Target"] = string.gsub(target,"^[Tt]he ",""), ["Type"] = ccType})
    elseif string.find(message, "released") then
        local culprit, target = string.match(message, " (.*) ha[sv]e? released (.*) from being immobilized!")
        if culprit and target then
            self.ChatEvent(self, self.CCBreak, {["Culprit"] = string.gsub(culprit, "You", self.player:GetName()), ["Target"] = string.gsub(target,"^[Tt]he ",""), ["Type"] = "root"})
        end
    end

    -- Player death
    if string.find(message, "You succumb to your wounds.") then 
        local player_args = {["Name"] = self.player:GetName()}
        _G.EventHandler:GetEvent(PrimePlugins.PrimeCore.Events.EventType.Character_Retreat)(player_args)
        self.ChatEvent(self, self.Retreat, player_args)
    elseif string.find(message, "Your fellow,") then
        local retreatName = string.match(message, "Your fellow, (.*) has been defeated!")
        if retreatName then
            local party_args =  {["Name"] = retreatName}
            self.ChatEvent(self, self.Retreat, party_args)
            _G.EventHandler:GetEvent(PrimePlugins.PrimeCore.Events.EventType.Party_Death)(party_args)
        end
    end

    InstanceController:ParsePlus(message)

    -- KB handling
    --Cethamdir defeated Azagath's Sea-shadow.
    if string.find(message, "Your mighty blow defeated") then
        local kbName = string.gsub(string.match(message, "Your mighty blow defeated (.*)%."),"^[Tt]he ","")
        self.ChatEvent(self, self.Defeated, {["Source"] = self.player:GetName(), ["Name"] = kbName})
        StatEventHandling:AddKB(kbName)
    elseif string.find(message, "defeated") then
        local source, name = string.match(message, "(.*) defeated (.*)%.")
        if name then name = string.gsub(name, "^[Tt]he ","") end
        self.ChatEvent(self, self.Defeated, {["Source"] = source, ["Name"] =  name or string.match(message,"(.*) has been defeated.")})
    elseif string.find(message, "Your mighty blow topples") then
        local kbName = string.gsub(string.match(message, "Your mighty blow topples (.*)%."),"^[Tt]he ","")
        self.ChatEvent(self, self.Defeated, {["Source"] = self.player:GetName(), ["Name"] = kbName, ["Killing_Blow"] = true})
        StatEventHandling:AddKB(string.match(message, kbName), true)
    end

    -- Getting killed handling
    if string.find(message, " incapacitated you.") then
        local source = string.match(message, "(.+) incapacitated you.")
        StatEventHandling:AddDeath(source, false)
        local player_death_args = {["Death_Source"] = source, ["Name"] =  self.player:GetName()}
        self.ChatEvent(self, self.Defeated, player_death_args)
        _G.EventHandler:GetEvent(PrimePlugins.PrimeCore.Events.EventType.Character_Death)(player_death_args)
    end

    -- Misadventure death handling
    if string.find(message, "You have been incapacitated by misadventure.") then
        StatEventHandling:AddDeath(nil, true)
        local player_death_args = {["Death_Source"] = "Misadeventure", ["Name"] =  self.player:GetName()}
        self.ChatEvent(self, self.Defeated, player_death_args)
        _G.EventHandler:GetEvent(PrimePlugins.PrimeCore.Events.EventType.Character_Death)(player_death_args)
        _G.EventHandler:GetEvent(PrimePlugins.PrimeCore.Events.EventType.Character_Misadventure)(player_death_args)
    end
end