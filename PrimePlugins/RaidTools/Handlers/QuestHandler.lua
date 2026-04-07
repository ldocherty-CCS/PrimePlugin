local logger = PrimePlugins.PrimeCore.ErrorHandling.CreateOrGetLogger("QuestHandler", PrimePlugins.PrimeCore.ErrorHandling.LoggerType.Character)

QuestHandler = class()
-- Initializes the QuestHandler instance: loads persisted accepted and completed quest tables, defines the event dispatcher, registers internal quest callbacks, and logs the current counts of accepted and completed quests.
function QuestHandler:Constructor()
    self.questsAccepted = LoadTable(Turbine.DataScope.Character, "PrimeQuestsAccepted") or {}
    self.questsCompleted = LoadTable(Turbine.DataScope.Character, "PrimeQuestsCompleted") or {}

    self.Event = function(sender, event, args)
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

    self:SetCallbacks()

    logger:Information(string.format("Questing handler loaded with %s quests accepted and %s unique quests completed", tablelength(self.questsAccepted), tablelength(self.questsCompleted)))
end

-- Retrieves the table of all currently accepted quests.
-- @return A table mapping quest names to their accepted entry (truthy value indicates acceptance).
function QuestHandler:GetAllAcceptedQuests()
    return self.questsAccepted
end

function QuestHandler:GetAllCompletedQuests()
    return self.questsCompleted
end

function QuestHandler:IsAcceptedQuest(name)
    return self.questsAccepted[name] ~= nil
end

function QuestHandler:IsCompletedQuest(name)
    return self.questsCompleted[name] and self.questsCompleted[name].Completed 
end

function QuestHandler:RemoveQuest(name)
    self.questsAccepted[name] = nil
end

-- Installs event handlers that track quest acceptance, failure, and completion and emit corresponding QuestHandler events.
-- 
-- When not already registered, this creates callbacks for the following chat events:
-- - QuestAccepted: marks the quest as accepted and fires the QuestAccepted event with a `Completed_Before` boolean.
-- - QuestFailed: removes the quest from accepted list and fires the QuestFailed event with a `Completed_Before` boolean.
-- - QuestOrDeedCompleted: increments the quest's completed counter, removes it from accepted list, and fires the QuestCompleted event with a `Completed_Before` boolean.
-- 
-- Each callback updates the handler's internal `questsAccepted` and `questsCompleted` tables and triggers the public event dispatch (`self.Event`) with payloads containing `Name` and `Completed_Before`.
function QuestHandler:SetCallbacks()
    if not self.questAcceptedCallback then
        self.questAcceptedCallback = AddCallback(ChatEventHandler, "QuestAccepted", function(args)
            local completedBefore = self.questsCompleted[args.Name] and self.questsCompleted[args.Name].Completed > 0
            local completedBeforeCount = completedBefore and self.questsCompleted[args.Name].Completed or 0
            logger:Debug(string.format("Quest Accepted %s, Completed Before: %s, Count: %s", args.Name, tostring(completedBefore), completedBeforeCount))
            self.questsAccepted[args.Name] = true
            self.Event(self, self.QuestAccepted, {["Name"] = args.Name, ["Completed_Before"] = completedBefore})
        end)
    end

    if not self.questFailedCallback then
        self.questFailedCallback = AddCallback(ChatEventHandler, "QuestFailed", function(args)
            logger:Debug(string.format("Quest Failed %s", args.Name))
            self.questsAccepted[args.Name] = nil
            self.Event(self, self.QuestFailed, {["Name"] = args.Name, ["Completed_Before"] = self.questsCompleted[args.Name] and self.questsCompleted[args.Name].Completed > 0})
        end)
    end

    if not self.questCompletedCallback then
        self.questCompletedCallback = AddCallback(ChatEventHandler, "QuestOrDeedCompleted", function(args)
            if not self.questsCompleted[args.Name] then self.questsCompleted[args.Name] = {["Completed"] = 0} end
            self.questsCompleted[args.Name].Completed = self.questsCompleted[args.Name].Completed + 1

            local completedBefore = self.questsCompleted[args.Name].Completed > 1
            local completedBeforeCount = completedBefore and self.questsCompleted[args.Name].Completed or 0
            logger:Debug(string.format("Quest or Deed Completed %s, Completed Before: %s, Count: %s", args.Name, tostring(completedBefore), completedBeforeCount))

            self:RemoveQuest(args.Name)
            self.Event(self, self.QuestCompleted, {["Name"] = args.Name, ["Completed_Before"] = completedBefore})
        end)
    end
end

function QuestHandler:RemoveCallbacks()
    if self.questAcceptedCallback then
        RemoveCallback(ChatEventHandler, "QuestAccepted", self.questAcceptedCallback)
        self.questAcceptedCallback = nil
    end

    if self.questFailedCallback then
        RemoveCallback(ChatEventHandler, "QuestFailed", self.questFailedCallback)
        self.questFailedCallback = nil
    end

    if self.questCompletedCallback then
        RemoveCallback(ChatEventHandler, "QuestOrDeedCompleted", self.questCompletedCallback)
        self.questCompletedCallback = nil
    end
end

function QuestHandler:Unload()
    SaveTable(Turbine.DataScope.Character, "PrimeQuestsAccepted", self.questsAccepted)
    SaveTable(Turbine.DataScope.Character, "PrimeQuestsCompleted", self.questsCompleted)
end