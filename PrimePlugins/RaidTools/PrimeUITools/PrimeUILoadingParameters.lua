local logger = PrimePlugins.PrimeCore.ErrorHandling.CreateOrGetLogger("PrimeUIPermissions", PrimePlugins.PrimeCore.ErrorHandling.LoggerType.PrimeUI)

local ClassLut = {
    [Turbine.Gameplay.Class.Burglar] = "Burglar",
    [Turbine.Gameplay.Class.Captain] = "Captain",
    [Turbine.Gameplay.Class.Champion] = "Champion",
    [(Turbine.Gameplay.Class.Mariner or Turbine.Gameplay.Class.Corsair or Turbine.Gameplay.Class.Chicken)] = "Mariner",
    [Turbine.Gameplay.Class.Guardian] = "Guardian",
    [Turbine.Gameplay.Class.Hunter] = "Hunter",
    [Turbine.Gameplay.Class.LoreMaster] = "LoreMaster",
    [Turbine.Gameplay.Class.Minstrel] = "Minstrel",
    [Turbine.Gameplay.Class.RuneKeeper] = "RuneKeeper",
    [Turbine.Gameplay.Class.Warden] = "Warden",
    [Turbine.Gameplay.Class.Beorning] = "Beorning",
    [Turbine.Gameplay.Class.Brawler] = "Brawler",
    [Turbine.Gameplay.Class.BlackArrow] = "BlackArrow",
    [Turbine.Gameplay.Class.Defiler] = "Defiler",
    [Turbine.Gameplay.Class.Reaver] = "Reaver",
    [Turbine.Gameplay.Class.Stalker] = "Stalker",
    [Turbine.Gameplay.Class.WarLeader] = "WarLeader",
    [Turbine.Gameplay.Class.Weaver] = "Weaver",
}

-- Creates a deep copy of a value, producing an independent duplicate of tables and preserving metatables.
-- @param orig The value to copy; may be a table or any primitive (number, string, boolean, etc.).
-- @return A deep-copied value: primitives are returned as-is, tables are recursively duplicated with their metatables preserved.
local function deepcopy(orig)
    local orig_type = type(orig)
    local copy
    if orig_type == 'table' then
        copy = {}
        for orig_key, orig_value in next, orig, nil do
            copy[deepcopy(orig_key)] = deepcopy(orig_value)
        end
        setmetatable(copy, deepcopy(getmetatable(orig)))
    else -- number, string, boolean, etc
        copy = orig
    end
    return copy
end

PrimeUIPermissions = class()
-- Constructs a PrimeUIPermissions instance and initializes runtime references.
-- Initializes `self.DungeonNameTable` from InstanceController and stores the local player object in `self.player`.
function PrimeUIPermissions:Constructor()
    self.DungeonNameTable = InstanceController:GetDungeonNameTable()
    self.player = Turbine.Gameplay.LocalPlayer.GetInstance()
end

function PrimeUIPermissions:CheckAllPermissions(Permissions)
    if Permissions.Loading_Override then return true end
    if Permissions.NeverLoad then return false end
    return  self:CheckPvP(Permissions) and 
            self:CheckClass(Permissions) and 
            self:CheckRole(Permissions) and 
            self:CheckLine(Permissions) and 
            self:CheckInstance(Permissions) and 
            self:CheckCharacter(Permissions) and 
            self:CheckTiers(Permissions)
end

-- Determines whether the permissions allow loading given the current PvP (Ettenmoors) state.
-- @param Permissions Table containing permission flags; may include `OnlyPvP`.
-- @return `true` if the PvP requirement is satisfied (either `OnlyPvP` is false or `OnlyPvP` is true and `Settings.EttenmoorsState` is enabled), `false` otherwise.
function PrimeUIPermissions:CheckPvP(Permissions)
    return  Permissions.OnlyPvP and Settings.EttenmoorsState or 
            not(Permissions.OnlyPvP)
end

-- Determines whether the current player's class is permitted by the given Permissions table.
-- @param Permissions Table containing a `ClassLoad` subtable which may have an `"All"` key or class-name keys.
-- @return `true` if `ClassLoad["All"]` is true or the current player's class key in `ClassLoad` is truthy, `false` otherwise.
function PrimeUIPermissions:CheckClass(Permissions)
    return  Permissions.ClassLoad["All"] == true or 
            Permissions.ClassLoad[ClassLut[self.player:GetClass()]]
end

-- Determines whether the current player's role is permitted by the provided permission set.
-- @param Permissions Table containing permission fields; expects `Permissions.RoleLoad` to be a table mapping role names (or "All") to truthy values to allow the role.
-- @return `true` if `Permissions.RoleLoad["All"]` is truthy or the current role's text maps to a truthy entry in `Permissions.RoleLoad`, `false` otherwise.
-- @throws If the global `Roles` is nil or not a `RoleHandler`, an assertion error is raised.
function PrimeUIPermissions:CheckRole(Permissions)
    if Roles == nil or Roles:GetType():GetName() ~= "RoleHandler" then
        return true
    end
    return  Permissions.RoleLoad["All"] or 
            Permissions.RoleLoad[Roles:GetRoleText()]
end

-- Determines whether the current player's role line is permitted by the provided Permissions.
-- @param Permissions Table containing permission flags. Expected to include `LineLoad`, where `LineLoad["All"] = true` allows all lines or individual line names map to truthy values to allow those specific lines.
-- @return `true` if the current player's line is allowed, `false` otherwise.
function PrimeUIPermissions:CheckLine(Permissions)
    if Roles == nil or Roles:GetType():GetName() ~= "RoleHandler" then
        return true
    end
    return  Permissions.LineLoad["All"] or 
            Permissions.LineLoad[Roles:GetLineText()]
end

-- Determines whether the provided permissions allow loading for the current instance.
-- Decision is based on Permissions.InstanceLoad, Permissions.AnyInstance, the instance name
-- from self.DungeonNameTable[Settings.InstanceVersion], and Settings.InstanceState.
-- @param Permissions Table expected to contain `InstanceLoad` (table mapping instance names or "All" to truthy values) and `AnyInstance` (boolean).
-- @return `true` if the permissions permit loading in the current instance, `false` otherwise.
function PrimeUIPermissions:CheckInstance(Permissions)
    return  Permissions.InstanceLoad["All"] and not(Permissions.AnyInstance) or 
            Settings.InstanceState and Permissions.AnyInstance or 
            Permissions.InstanceLoad[self.DungeonNameTable[Settings.InstanceVersion]] and not(Permissions.AnyInstance)
end

-- Determines whether the current local player passes the character-specific permission checks.
-- @param Permissions Table containing character permission settings. Recognized keys:
--   `CharLoad` (boolean) — when truthy, character-specific checks are enforced;
--   `CharacterLoad` (table) — map of character names to truthy values that grant permission.
-- @return `true` if character checks are disabled or the player's name is present and allowed in `CharacterLoad`, `false` otherwise.
function PrimeUIPermissions:CheckCharacter(Permissions)
    return  not(Permissions.CharLoad) or 
            Permissions.CharacterLoad and Permissions.CharacterLoad[self.player:GetName()]
end

-- Determines whether the current instance tier is allowed by the given permission configuration.
-- Considers `Permissions.AllTiers`, `Permissions.InstanceTier`, `Settings.InstanceVersion`, and `Settings.InstanceTier`.
-- @param Permissions Table containing tier-related permission fields. Expected keys:
--   - `AllTiers` (boolean or nil): global allow/deny for all tiers.
--   - `InstanceTier` (table): map of numeric tier -> truthy to allow specific tiers.
-- @return `true` if the current settings/tier are permitted by `Permissions`, `false` otherwise.
function PrimeUIPermissions:CheckTiers(Permissions)
    -- No tier restrictions defined
    if Permissions.AllTiers == nil or Permissions.AllTiers then
        return true
    end
    
    -- AllTiers is false, check specific tiers
    local tierCount = TrueTablelength(Permissions.InstanceTier)
    
    -- No specific tiers configured and not in an instance
    if tierCount == 0 and tonumber(Settings.InstanceVersion) == 0 then
        return true
    end
    
    -- No specific tiers configured
    if tierCount == 0 then
        return true
    end
    
    -- Check if current tier is in allowed tiers
    return Permissions.InstanceTier[tonumber(Settings.InstanceTier)] == true
end