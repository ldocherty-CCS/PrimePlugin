ChatHandler = class()
function ChatHandler:Constructor()
    assert(Settings ~= nil, "Settings are not loaded")

    self.SEnabled = Settings.SEnabled
    self.AlertsEnabled = Settings.AEnabled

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

    if Turbine.Language.German == Turbine.Engine.GetLanguage() then
        self.language = "de"
    else
        self.language = "en"
    end
    

    self.chat_keywords = {
        ["en"] = {
            ["yousay"] = "You say, ",
            ["raid"] = "Raid",
            ["fellowship"] = "Fellowship",
        },
        ["de"] = {
            ["yousay"] = "Du sagst, ",
            ["raid"] = "Schlachtzug",
            ["fellowship"] = "Gefährten",
        }
    }

    self.player = Turbine.Gameplay.LocalPlayer.GetInstance()
    self.playerName = self.player:GetName()
    self.party = self.player:GetParty()
    if self.party then
        self.leader = self.party:GetLeader():GetName()
    else
        self.leader = ""
    end
    
    self.ChatEvent = function(sender, event, args)
        if type(event)=="function" then
            event(args)
        else
            if type(event)=="table" then
                for i=1,#event do
                    if type(event[i])=="function" then
                        event[i](args)
                    end
                end
            end
        end
    end


    --if true then return end
    -- Set parse function
    self.callback = AddCallback( Turbine.Chat, "Received", function(sender, args)
        if args.ChatType == Turbine.ChatType.EnemyCombat then
            self:EnemyCombatHandling(args.Message)
        elseif args.ChatType ==  Turbine.ChatType.PlayerCombat then
            self:PlayerCombatChatHandling(args.Message)
        elseif args.ChatType == Turbine.ChatType.Standard then
            self:StandardChatHandling(args.Message)
        elseif args.ChatType == Turbine.ChatType.Advancement then
            self:AdvancementChatHandling(args.Message)
        elseif args.ChatType == Turbine.ChatType.Quest then
            self:QuestChatHandling(args.Message)
        elseif args.ChatType == Turbine.ChatType.Death then
            self:DeathChatHandling(args.Message)
        elseif args.ChatType == Turbine.ChatType.Raid then
            self:RaidChatHandling(args.Message)
        elseif args.ChatType == Turbine.ChatType.Fellowship then
            self:FellowshipChatHandling(args.Message)
        elseif args.ChatType == Turbine.ChatType.Say then
            self:SayChatHandling(args.Message)
        end
    end)
end

function ChatHandler:GetLine(code)
    if not self.chat_keywords[self.language] then return "" end
    if self.chat_keywords[self.language][code] then return self.chat_keywords[self.language][code] end
    if self.chat_keywords["en"][code] then return self.chat_keywords["en"][code] end
    return ""
end

function ChatHandler:RemoveCallbacks()
    RemoveCallback(Turbine.Chat, "Received", self.callback)
end

function ChatHandler:ParseName(message)
    local name = string.match(message, ">(.*)<\\Select>")
    return name or ""
end