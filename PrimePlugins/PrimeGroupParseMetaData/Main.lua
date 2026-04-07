import "Turbine.Gameplay"
import "Turbine.UI"
import "Turbine"
import "PrimePlugins.PrimeCore"

Reloader = class(Turbine.UI.Control)
function Reloader:Constructor()
    Turbine.UI.Control.Constructor(self)
    self:SetWantsUpdates(true)
    self.reloaded = false
    self.Update = function()
        if self.reloaded then
            self:SetWantsUpdates(false)    
        elseif not(self.reloaded) then 
            Turbine.PluginManager.UnloadScriptState("~PrimeGroupParseMetaDataReloader")
            self.reloaded = true
            self:SetParent(nil)
        end
    end
end

function ReloadPlugin()
    Turbine.PluginManager.LoadPlugin("~PrimeGroupParseMetaDataReloader") 
end

Handler = class()
function Handler:Constructor()
    -- Debounce reload to collapse rapid party changes into a single reload
    self.debouncedReload = Debouncer(0.5, function() ReloadPlugin() end)

    self.group_keywords = { "Fellowship", "Raid", "dismiss", "raid", "fellowship" }
    self.specific_phrases = {
        " has joined your Fellowship.",
        " has joined your Raid.",
        "You have joined a Fellowship.",
        "You have joined a Raid.",
        " has left your Fellowship.",
        " has left your Raid.",
        "You leave your Fellowship.",
        "You leave your Raid.",
        "You dismiss ",
        " from the Raid.",
        " has been dismissed from your Fellowship.",
        " has been dismissed from your Raid.",
        "You have been dismissed from your Raid.",
        "You have been dismissed from your Fellowship.",
        "Your Fellowship has been disbanded.",
        "Your Raid has been disbanded.",
        "You have joined the chat room for your raid, raid chat is now available.",
        "You have joined the chat room for your Fellowship, Fellowship chat is now available.",
        "the leader of the raid",
        "the leader of the fellowship"
    }

    self.callback = PrimePlugins.PrimeCore.CallbackTools.AddCallback(Turbine.Chat, "Received", function(sender, args)
        if  args.ChatType == Turbine.ChatType.Standard then
            if self:StandardKeywords(args.Message, self.group_keywords) then
                if self:StandardKeywords(args.Message, self.specific_phrases) then
                    self.debouncedReload:Trigger()
                end
            end
        end
    end)

    self.player = Turbine.Gameplay.LocalPlayer.GetInstance()
    self.party = self.player:GetParty()

    self.partyChangedCallback = PrimePlugins.PrimeCore.CallbackTools.AddCallback(self.player, "PartyChanged", function()
        self.debouncedReload:Trigger()
    end)

    self.raidChangedCallback = PrimePlugins.PrimeCore.CallbackTools.AddCallback(self.player, "RaidChanged", function()
        self.debouncedReload:Trigger()
    end)

    if self.party ~= nil then
        self.groupData = {}
        for i = 1, self.party:GetMemberCount() do
            table.insert(self.groupData, self.party:GetMember(i))
        end

        self.memberAddedCallback = PrimePlugins.PrimeCore.CallbackTools.AddCallback(self.party, "MemberAdded", function()
            self.debouncedReload:Trigger()
        end)

        self.memberRemovedCallback = PrimePlugins.PrimeCore.CallbackTools.AddCallback(self.party, "MemberRemoved", function()
            self.debouncedReload:Trigger()
        end)

        self.leaderChangedCallback = PrimePlugins.PrimeCore.CallbackTools.AddCallback(self.party, "LeaderChanged", function()
            self.debouncedReload:Trigger()
        end)

        self.partyLinkDeadCallback = {}
        for i = 1, self.party:GetMemberCount(), 1 do
            self.partyLinkDeadCallback[i] = PrimePlugins.PrimeCore.CallbackTools.AddCallback(self.party:GetMember(i), "IsLinkDeadChanged", function()
                self.debouncedReload:Trigger()
            end)
        end
    end


    local groupString = string.format("%s|%s", Turbine.Gameplay.LocalPlayer.GetInstance():GetName(), _G.ClassObjectToNameLUT[Turbine.Gameplay.LocalPlayer.GetInstance():GetClass()])

    if self.party then
        for i = 1, self.party:GetMemberCount(), 1 do
            local player = self.party:GetMember(i)
            if  player:GetName() ~= self.player:GetName() then
                groupString = string.format("%s;%s|%s", groupString, player:GetName(), _G.ClassObjectToNameLUT[player:GetClass()])
            end
        end
    end

    SaveTable(Turbine.DataScope.Account, "PrimeGroupParseMetaData", {
        ["Name"] = Turbine.Gameplay.LocalPlayer.GetInstance():GetName(),
        ["Class"] = _G.ClassObjectToNameLUT[Turbine.Gameplay.LocalPlayer.GetInstance():GetClass()],
        ["Leader"] = self.party and self.party:GetLeader():GetName() or "~NoParty",
        ["Group"] = groupString
    })
end

function Handler:Unload()
    if self.callback then
        PrimePlugins.PrimeCore.CallbackTools.RemoveCallback(Turbine.Chat, "Received", self.callback)
        self.callback = nil
    end
    if self.partyChangedCallback then 
        PrimePlugins.PrimeCore.CallbackTools.RemoveCallback(self.player, "PartyChanged", self.partyChangedCallback)
        self.partyChangedCallback = nil
    end

    if self.raidChangedCallback then 
        PrimePlugins.PrimeCore.CallbackTools.RemoveCallback(self.player, "RaidChanged", self.raidChangedCallback)
        self.raidChangedCallback = nil
    end

    if self.memberAddedCallback then 
        PrimePlugins.PrimeCore.CallbackTools.RemoveCallback(self.party, "MemberAdded", self.memberAddedCallback)
        self.memberAddedCallback = nil
    end

    if self.memberRemovedCallback then 
        PrimePlugins.PrimeCore.CallbackTools.RemoveCallback(self.party, "MemberRemoved", self.memberRemovedCallback)
        self.memberRemovedCallback = nil
    end

    if self.leaderChangedCallback then 
        PrimePlugins.PrimeCore.CallbackTools.RemoveCallback(self.party, "LeaderChanged", self.leaderChangedCallback)
        self.leaderChangedCallback = nil
    end

    if self.partyLinkDeadCallback then 
        for k, v in pairs(self.partyLinkDeadCallback) do
            if self.party:GetMember(k) then
                PrimePlugins.PrimeCore.CallbackTools.RemoveCallback(self.party:GetMember(k), "IsLinkDeadChanged", self.partyLinkDeadCallback[k])
            end
            self.partyLinkDeadCallback[k] = nil
        end

    end

end

function Handler:StandardKeywords(message, keywords)
    for _, keyword in ipairs(keywords) do
        if string.find(message, keyword) then
            return true
        end
    end
    return false
end

_G.reload = Reloader()
_G.handler = Handler()

plugin.Unload = function()
    _G.handler:Unload()

end

