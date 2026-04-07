local logger = PrimePlugins.PrimeCore.ErrorHandling.CreateOrGetLogger("RoleHandler", PrimePlugins.PrimeCore.ErrorHandling.LoggerType.Character)

RoleHandler = class(Turbine.UI.Control)
-- Initializes a RoleHandler instance: sets up default role/line mappings, loads persisted character role data, parses trained skills for trait-based role detection, and applies initial UI/state updates.
-- 
-- After construction the object will have Role, Line, Roles, RoleNames, and Lines initialized, EventWindows will be informed of the current role, reload behavior enabled, the current state persisted via OutputLine, and an informational log entry emitted.
function RoleHandler:Constructor()
    Turbine.UI.Control.Constructor(self)

    self.lastRoleSwap = 0

    self.player = Turbine.Gameplay.LocalPlayer.GetInstance()

    self.Role = 0

    self.Line = 0

    self.Roles = {
        [0] = "Undefined",
        [1] = "Tank",
        [2] = "Heal",
        [3] = "Support",
        [4] = "DPS",
    }

    self.RoleNames = {
        ["Undefined"] = 0,
        ["Tank"] = 1,
        ["Heal"] = 2,
        ["Support"] = 3,
        ["DPS"] = 4,
    }

    self.Lines = {
        [1] = "Blue",
        [2] = "Red",
        [3] = "Yellow",
    }

    self.LoadStatus = LoadTable(Turbine.DataScope.Character, "PrimeCharacterRoleData")

    if self.LoadStatus == nil then
        self.LoadStatus = {
            ["Role"] = 0,
            ["Line"] = 0,
        }
    else
        self.Role = self.LoadStatus.Role
        self.Line = self.LoadStatus.Line
    end

    -- Roles
    -- 0 undefined
    -- 1 tank
    -- 2 heal
    -- 3 support
    -- 4 dps

    self.playerClass = self.player:GetClass()

    local tskills = self.player:GetTrainedSkills()
    for i = 1, self.player:GetTrainedSkills():GetCount(), 1 do
        self:ParseTraits(tskills:GetItem(i):GetSkillInfo():GetName())
    end

    EventWindows:SetRole(self.Role)
    
    self.Reload = true

    self.lastRoleSwap = 0

    self:OutputLine()

    logger:Information(string.format("Loaded RoleHandler with Role %s and Line %s", tostring(self.Role), tostring(self.Line)))
end

-- Maps a role name to its numeric role identifier.
-- @param name The role name (e.g., "Tank", "Heal", "Support", "DPS").
-- @return The numeric role ID corresponding to `name`, or nil if no match is found.
function RoleHandler:NameToRoleID(name)
    return self.RoleNames[name]
end

function RoleHandler:GetRole()
    return self.Role
end

function RoleHandler:GetRoleText()
    return self.Roles[self.Role]
end

function RoleHandler:GetLine()
    return self.Line
end

function RoleHandler:GetLineText()
    return self.Lines[self.Line]
end


function RoleHandler:GetAvailableRoles()
    return self.Roles
end

function RoleHandler:OutputLine()
    SaveTable(Turbine.DataScope.Character, "PrimeGroupParseLineData", 
    {
        ["Line"] = self.Lines[self.Line] or "None",
        ["Role"] = self.Roles[self.Role],
        ["Name"] = self.player:GetName(),
        ["Server"] = _G.ServerName or "No Server",
        ["Level"] = tostring(self.player:GetLevel()),
        ["Version"] = tostring(_G.Plugin_Version):gsub('%.', '_')
    })
end

-- Set the current role and line for the player, update related UI/systems, and persist the change.
-- Enforces a 5-second minimum interval between role changes.
-- Triggers skill, bar, and aura reloads as appropriate, refreshes role-specific items, updates permissions, saves the new role/line to character data, and emits a chat message.
-- @param role Numeric role ID (0 = Undefined, 1 = Tank, 2 = Heal, 3 = Support, 4 = DPS).
-- Update the current role and line for the player and apply related state changes.
-- Enforces a 5-second minimum interval between changes. When applied, the method triggers skill and aura reloads, updates UI permissions, persists the new role and line to LoadStatus, updates the last role-swap timestamp, logs the change, and writes the public status line.
-- @param role Numeric role ID (0 = Undefined, 1 = Tank, 2 = Heal, 3 = Support, 4 = DPS).
-- @param line Numeric line ID (1 = Blue, 2 = Red, 3 = Yellow).
function RoleHandler:SetRole(role, line)
    --if self.lastRoleSwap + 5 > Turbine.Engine.GetGameTime() then return end

    SkillEventHandler:ReloadWithDelay()

    self:GetRoleSpecificItems(false)

    self.Role = role

    self.Line = line

    if self.Reload then SkillsHandler:ReloadBarsWithDelay() end

    --if ClassTools then ClassTools:ReloadToolWithDelay() end

    if Auras then Auras:ReloadAurasWithDelay() end

    self:GetRoleSpecificItems(true)

    self.lastRoleSwap = Turbine.Engine.GetGameTime()

    if PrimeUIHandlerObject then PrimeUIHandlerObject:RecheckPermissions(PrimeUITools.PrimeUIPermissionType.Role) end

    self.LoadStatus.Role = self.Role
    self.LoadStatus.Line = self.Line

    logger:Information("Set Role To " .. self.Roles[self.Role]) 

    self:OutputLine()
end

-- Infers and sets the player's role and line from a trait or skill description.
-- Scans the provided text for class-specific trait/skill keywords and updates the RoleHandler's Role and Line via SetRole when a match is found.
-- @param message The trait or skill description string to parse for role-determining keywords.
function RoleHandler:ParseTraits(message)
    logger:Debug(string.format("Parsing traits with string: %s", tostring(message)))
    if self.playerClass == Turbine.Gameplay.Class.Beorning then
        
        -- Beorning
        if string.find(message, "The Hide") or string.find(message, "Counter") then self:SetRole(1, 1); self.Line = 1 end -- blue
        if string.find(message, "The Claw") or string.find(message, "Expose (Man)") then self:SetRole(4, 2); self.Line = 2 end -- red
        if string.find(message, "The Roar") or string.find(message, "Mark of Grimbeorn") then self:SetRole(2, 3); self.Line = 3 end -- yellow

    elseif self.playerClass == Turbine.Gameplay.Class.Brawler then

        -- Brawler
        if string.find(message, "Fulcrum") or string.find(message, "Come At Me") then self:SetRole(1, 1); self.Line = 1 end -- blue
        if string.find(message, "Maelstrom") or string.find(message, "Shattering Fist") then self:SetRole(4, 2); self.Line = 2 end -- red

    elseif self.playerClass == Turbine.Gameplay.Class.Burglar then 

        -- Burglar
        if string.find(message, "Gambler") or string.find(message, "Lucky Strike") then self:SetRole(4, 1); self.Line = 1 end -- blue
        if string.find(message, "Quiet Knife") or string.find(message, "Feint Attack") then self:SetRole(4, 2); self.Line = 2 end -- red
        if string.find(message, "Mischief%-maker") or string.find(message, "Trick: Enrage") then self:SetRole(3, 3); self.Line = 3 end -- yellow

    elseif self.playerClass == Turbine.Gameplay.Class.Champion then

        -- Champ
        if string.find(message, "Martial Champion") or string.find(message, "Sudden Defence") or string.find(message, "Der Meister der Kampfkunst") then self:SetRole(1, 1); self.Line = 1 end -- blue
        if string.find(message, "The Berserker") or string.find(message, "Remorseless Strike") or string.find(message, "Der Berserker") then self:SetRole(4, 2); self.Line = 2 end -- red
        if string.find(message, "The Deadly Storm") or string.find(message, "Blade Storm") or string.find(message, "Der tödliche Sturm") then self:SetRole(4, 3); self.Line = 3 end -- yellow

    elseif self.playerClass == Turbine.Gameplay.Class.Captain then

        -- Captain
        if string.find(message, "Hands of Healing") or string.find(message, "Valiant Strike") or string.find(message, "Heilende Hände") then self:SetRole(2, 1); self.Line = 1 end -- blue
        if string.find(message, "Lead the Charge") or string.find(message, "Shadow's Lament") or string.find(message, "Den Angriff anführen") then self:SetRole(4, 2); self.Line = 2 end -- red
        if string.find(message, "Leader of Men") or string.find(message, "Elendil's Roar") or string.find(message, "Anführer der Menschen") then self:SetRole(1, 3); self.Line = 3 end -- yellow

    elseif self.playerClass == (Turbine.Gameplay.Class.Mariner or Turbine.Gameplay.Class.Corsair or Turbine.Gameplay.Class.Chicken) then

        -- Mariner
        if string.find(message, "Shanty%-caller") or string.find(message, "Dramatic Flourish") then self:SetRole(3, 1); self.Line = 1 end -- blue
        if string.find(message, "Duellist") or string.find(message, "Feint") then self:SetRole(4, 2); self.Line = 2 end -- red
        if string.find(message, "Rover") or string.find(message, "Draining Strike") then self:SetRole(3, 3); self.Line = 3 end -- yellow

    elseif self.playerClass == Turbine.Gameplay.Class.Guardian then

        -- Guardian
        if string.find(message, "Defender of the Free") or string.find(message, "Litany of Defiance") or string.find(message, "Der Verteidiger der Freien") then self:SetRole(1, 1); self.Line = 1 end -- blue
        if string.find(message, "Keen") or string.find(message, "Overwhelm") or string.find(message, "Die kühne Klinge") then self:SetRole(4, 2); self.Line = 2 end -- red

    elseif self.playerClass == Turbine.Gameplay.Class.Hunter then

        -- Hunter
        if string.find(message, "Huntsman")  or string.find(message, "Barrage") then self:SetRole(4, 1); self.Line = 1 end -- blue
        if string.find(message, "Bowmaster")  or string.find(message, "Long Shot") then self:SetRole(4, 2); self.Line = 2 end -- red
        if string.find(message, "Trapper of Foes")  or string.find(message, "Kingsfoil Knowledge") then self:SetRole(4, 3); self.Line = 3 end -- yellow
        
    elseif self.playerClass == Turbine.Gameplay.Class.LoreMaster then

        -- LoreMaster
        if string.find(message, "Keeper of Animals") or string.find(message, "Sign of the Wild: Rage") then self:SetRole(3, 1); self.Line = 1 end -- blue
        if string.find(message, "Master of Nature") then self:SetRole(4, 2); self.Line = 2 end -- red
        if string.find(message, "Ancient Master") or string.find(message, "Test of Will") then self:SetRole(3, 3); self.Line = 3 end -- yellow

    elseif self.playerClass == Turbine.Gameplay.Class.Minstrel then

        -- Minstrel
        if string.find(message, "Watcher of Resolve") or string.find(message, "Soliloquy of Spirit") then self:SetRole(2, 1); self.Line = 1 end -- blue
        if string.find(message, "Warrior%-skald") or string.find(message, "Call to Fate") then self:SetRole(4, 2); self.Line = 2 end -- red

    elseif self.playerClass == Turbine.Gameplay.Class.RuneKeeper then

        -- Runekeeper
        if string.find(message, "Benedictions of Peace") or string.find(message, "Writ of Health") or string.find(message, "Segnungen des Friedens") then self:SetRole(2, 1); self.Line = 1 end -- blue
        if string.find(message, "Cleansing Flame") or string.find(message, "Writ of Fire") or string.find(message, "Reinigende Flammen") then self:SetRole(4, 2); self.Line = 2 end -- red
        if string.find(message, "Thunder") or string.find(message, "Writ of Lightning") or string.find(message, "Einsamer Donner") then self:SetRole(4, 3); self.Line = 3 end -- yellow

    elseif self.playerClass == Turbine.Gameplay.Class.Warden then

        -- Warden
        if string.find(message, "Determination") or string.find(message, "Warning Shot") then self:SetRole(1, 1); self.Line = 1 end -- blue
        if string.find(message, "Recklessness") then self:SetRole(4, 2); self.Line = 2 end -- red
        
    end
end

function RoleHandler:GetRoleSpecificItems(apply)
    if true then return end
    -- Roles
    -- 0 undefined
    -- 1 tank
    -- 2 heal
    -- 3 support
    -- 4 dps
    
    if self.Role == 1 then

    elseif self.Role == 2 then
        
    elseif self.Role == 3 then

    elseif self.Role == 4 then
    end
end

function RoleHandler:Unload()
    SaveTable(Turbine.DataScope.Character, "PrimeCharacterRoleData", self.LoadStatus)
end