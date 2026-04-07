local logger = PrimePlugins.PrimeCore.ErrorHandling.CreateOrGetLogger("PrimeUIHandler", PrimePlugins.PrimeCore.ErrorHandling.LoggerType.PrimeUI)

PrimeUIHandler = class(Turbine.UI.Control)
-- Initialize instance state and utilities for PrimeUIHandler.
-- 
-- Sets up:
--  - PermissionChecker: permission evaluation helper for UI loading.
--  - FireEvent: helper to dispatch a single function or a list of listener functions.
--  - PRIMEUI_VERSION: current UI data version constant.
--  - tools: table to store active PrimeUI objects.
--  - player: reference to the local player instance.
--  - ClassLut: lookup table mapping Turbine class constants to class name strings.
--  - DungeonNameTable: cached dungeon name mappings from InstanceController.
--  - refreshDelay: default delay used for deferred refresh operations.
function PrimeUIHandler:Constructor()
    Turbine.UI.Control.Constructor(self)

    self.PermissionChecker = PrimeUIPermissions()

    self.FireEvent = function(sender, event, args)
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

    self.PRIMEUI_VERSION = 4

    self.tools = {}

    self.player = Turbine.Gameplay.LocalPlayer.GetInstance()

    self.ClassLut = {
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

    self.DungeonNameTable = InstanceController:GetDungeonNameTable()

    self.refreshDelay = 0
end

function PrimeUIHandler:Initialize()
    self.UIData = LoadTable(Turbine.DataScope.Account, "PrimeUI") or {}
    self.CodeData = LoadTable(Turbine.DataScope.Account, "PrimeUIData") or {}

    if AccountData.PrimeUI_Last_Back_Up_Time == nil or AccountData.PrimeUI_Last_Back_Up_Time + 604800 < Turbine.Engine.GetLocalTime() then
        AccountData.PrimeUI_Last_Back_Up_Time = Turbine.Engine.GetLocalTime()
        SaveTable(Turbine.DataScope.Account, string.format("PrimeUI%s", Turbine.Engine.GetLocalTime()), self.UIData)
    end
    

    local nameList = {}

    for key, value in pairs(self.UIData) do
        if nameList[value.Name] then
            ThrowException(string.format("Duplicate UI Found: %s. Cleaning up lower ID version %s", tostring(value.Name), tostring(key)))
            self.UIData[nameList[value.Name]] = nil
        else    
            nameList[value.Name] = key
        end
    end

    local newData = {}
    for key, value in pairs(self.UIData) do
        table.insert(newData, value)
    end

    self.UIData = newData

    self:Setup()
end

-- Initialize UI definitions from stored UIData, create permitted PrimeUI instances, and emit a status update.
-- Ensures each UI entry is normalized to the current data version, instantiates those that pass permission checks, and fires the StatusChanged event with the list of active PrimeUIs.
function PrimeUIHandler:Setup()
    for key, value in pairs(self.UIData) do
        if not(value.Version) or value.Version ~= self.PRIMEUI_VERSION or true then
            self:UpdateData(value)
        end
        if self:Permission(value) then
            self:CreatePrimeUI(value)
        end
    end

    self.FireEvent(self, self.StatusChanged, self:GetActivePrimeUIs())
end

-- Determine whether a PrimeUI definition satisfies all load permissions.
-- @param data The PrimeUI data table to evaluate (configuration and load rules).
-- @return `true` if the UI should be loaded, `false` otherwise.
function PrimeUIHandler:Permission(data)   
    return self.PermissionChecker:CheckAllPermissions(data)
end

-- Determine whether a UI element should be loaded based on permissions and the player's combat state.
-- @param data Table containing the UI element's metadata and load flags.
--   - data.OOCLoad: If truthy, the element is allowed to load regardless of combat; if falsy or nil, the element is allowed only while the player is in combat.
--   - data.ICLoad: If truthy, the element is allowed to load regardless of combat; if falsy or nil, the element is allowed only while the player is out of combat.
-- @return `true` if the element passes permission checks and its in/out-of-combat conditions, `false` otherwise.
function PrimeUIHandler:ElementPermission(data)   
    return self:Permission(data) and
    (data.OOCLoad or not(data.OOCLoad) and self.player:IsInCombat()) and
    (data.ICLoad or not(data.ICLoad) and not(self.player:IsInCombat()))
end

function PrimeUIHandler:CreatePrimeUI(data)
    -- Adjust dimensions
    if data.Latest_Dimension_X and tonumber(data.Latest_Dimension_X) and data.Latest_Dimension_X ~= Turbine.UI.Display.GetWidth() then
        for _, elementTable in pairs(data.PrimeUI) do
            for k, v in pairs(elementTable) do                
                if k == "X" or string.find(k, "Width") ~= nil and elementTable["Type"] ~= "TimerIcon" and elementTable["Type"] ~= "TimerIcon2" and elementTable["Type"] ~= "Icon" and not string.find(k, "Label") then
                    if type(v) == "number" then
                        local newValue = self:ScaleValueX(v, data.Latest_Dimension_X)
                        if newValue and tonumber(newValue) then
                            elementTable[k] = newValue
                        end
                    end
                end
            end
        end

        data.X = self:ScaleValueX(data.X, data.Latest_Dimension_X)
        data.Anchor_Advanced_X = self:ScaleValueX(data.Anchor_Advanced_X, data.Latest_Dimension_X)
    end

    data.Latest_Dimension_X = Turbine.UI.Display.GetWidth()

    if data.Latest_Dimension_Y and tonumber(data.Latest_Dimension_Y) and data.Latest_Dimension_Y ~= Turbine.UI.Display.GetHeight() then
        for _, elementTable in pairs(data.PrimeUI) do
            for k, v in pairs(elementTable) do
                if k == "Y" or string.find(k, "Height") ~= nil and k ~= "Bar_Height_Percentage" and elementTable["Type"] ~= "TimerIcon" and elementTable["Type"] ~= "TimerIcon2" and elementTable["Type"] ~= "Icon" and not string.find(k, "Label") then
                    if type(v) == "number" then
                        local newValue = self:ScaleValueY(v, data.Latest_Dimension_Y)
                        if newValue and tonumber(newValue) then
                            elementTable[k] = newValue
                        end
                    end
                end
            end
        end

        data.Y = self:ScaleValueY(data.Y, data.Latest_Dimension_Y) 
        data.Anchor_Advanced_Y = self:ScaleValueY(data.Anchor_Advanced_Y, data.Latest_Dimension_Y) 
    end

    data.Latest_Dimension_Y = Turbine.UI.Display.GetHeight()

    -- Try load it
    local success, result = pcall(PrimeUIObjects.PrimeUI, data, self.CodeData[data.Name] or {})
    if success then
        self.tools[data.Name] = result
        --self.tools[data.Name]:ReloadWithDelay()
    else
        ThrowException(string.format("Failed to properly load PrimeUI \"%s\".\n%s", data.Name, result))
    end
end

function PrimeUIHandler:ScaleValueX(value, oldValue)
    if value and oldValue then
        return math.round(value / oldValue * Turbine.UI.Display.GetWidth())
    else
        return 0
    end
end

-- Scale a vertical coordinate from a previous display height to the current display height.
-- @param value The original Y coordinate to scale.
-- @param oldValue The display height that `value` is relative to.
-- @return The scaled Y coordinate rounded to the nearest integer, or 0 if `value` or `oldValue` is nil.
function PrimeUIHandler:ScaleValueY(value, oldValue)
    if value and oldValue then
        return math.round(value / oldValue * Turbine.UI.Display.GetHeight())
    else
        return 0
    end
end

-- Re-evaluates load permissions for all tracked PrimeUI entries and updates loaded UIs accordingly.
-- For each UI definition, loads the UI if it now has permission, unloads and deletes it if it no longer has permission,
-- and when a UI is already loaded will trigger a delayed reload if `recheckType` indicates a Role or Line permission change and the UI exposes `skills`.
-- Fires the `StatusChanged` event with the current set of active PrimeUIs after processing.
-- @param recheckType The type of permission change being rechecked; affects whether already-loaded UIs with `skills` are scheduled for reload (Role or Line).
function PrimeUIHandler:RecheckPermissions(recheckType)
    logger:Debug(string.format("Recheck Permissions"))
    for key, value in pairs(self.UIData) do
        local shouldLoad = self:Permission(value)
        if shouldLoad then
            -- Load if not loaded
            if not(self.tools[value.Name]) then
                self:CreatePrimeUI(value)
            else
                if (recheckType == PrimeUIPermissionType.Role or recheckType == PrimeUIPermissionType.Line) and self.tools[value.Name].skills then
                    self.tools[value.Name]:ReloadWithDelay()
                end
            end
        else
            -- Unload if loaded
            if self.tools[value.Name] then
                self.tools[value.Name]:UnloadObject()
                self.tools[value.Name]:DeleteObject()
                self.tools[value.Name] = nil
            end
        end
    end
    self.FireEvent(self, self.StatusChanged, self:GetActivePrimeUIs())
end

function PrimeUIHandler:LoadUI()
    for key, value in pairs(self.tools) do       
        value:Setup()
    end
end

function PrimeUIHandler:AddUI(data)
    logger:Debug(string.format("Adding PrimeUIObject %s", data.Name))
    for key, value in pairs(self.UIData) do
        if value.Name == data.Name then
            ThrowException("Failed to add PrimeUI: A UI with this name already exists.")
            return false
        end
    end

    if data.Version and data.Version > self.PRIMEUI_VERSION then
        ThrowException("Plugin version too low for this PrimeUI")
        return false
    end

    table.insert(self.UIData, data)

    if not(data.Version) or data.Version ~= self.PRIMEUI_VERSION then
        self:UpdateData(data)
    end

    self:CreatePrimeUI(data)
    self.FireEvent(self, self.StatusChanged, self:GetActivePrimeUIs())
    return true
end

function PrimeUIHandler:UnloadUI()
    for key, value in pairs(self.tools) do
        self.CodeData[key] = value:UnloadObject(true)
    end
end

function PrimeUIHandler:GetData()
    return self.UIData
end

function PrimeUIHandler:RefreshWithDelay(name, newData)
    if not self.updateCallback then
        self.refreshDelay = 1.5
        self.updateCallback = AddCallback(Updater, "ExecuteUpdate", function(delta)
            self.refreshDelay = self.refreshDelay - delta

            if self.refreshDelay <= 0 then
                if self.tools[name] then
                    self.tools[name]:UnloadObject()
                    self.tools[name]:Setup(newData)
                end

                if self.updateCallback then
                    RemoveCallback(Updater, "ExecuteUpdate", self.updateCallback)
                    self.updateCallback = nil
                end
            end
        end)
    end
end

function PrimeUIHandler:Refresh(name, newData)
    if self.tools[name] then
        self.tools[name]:UnloadObject()
        self.tools[name]:Setup(newData)
    end
end

function PrimeUIHandler:RefreshAndReorder(name, newData)
    if self.tools[name] then
        self.tools[name]:UnloadObject()
        self.tools[name]:Setup(newData)
    end
end

-- Initiates a move action for the named PrimeUI if it is currently loaded.
-- @param name The PrimeUI's name; no action is taken if no loaded UI matches this name.
function PrimeUIHandler:Move(name)
    if self.tools[name] then
        self.tools[name]:Move()
    end
end

-- Update the stored metadata for an existing PrimeUI entry and apply permission-driven reload or unload.
-- If a matching UI is loaded and permissions allow, the UI is refreshed with the updated PrimeUI data; if permissions disallow, the loaded UI is unloaded. After updating, permissions for all UIs are rechecked.
-- @param newData Table containing the updated PrimeUI definition. Must include `Name` to identify which entry to replace.
function PrimeUIHandler:ChangeUIMetaData(newData)
    logger:Debug(string.format("Changing MetaData PrimeUIObject %s", newData.Name))
    for key, value in pairs(self.UIData) do
        if newData.Name == value.Name then
            self.UIData[key] = newData
            if self:Permission(newData) then
                if self.tools[newData.Name] then
                    self:Refresh(newData.Name, self.UIData[key]["PrimeUI"])
                end
            elseif self.tools[newData.Name] then
                self.tools[newData.Name]:UnloadObject()
            end
            self.UIData[key] = newData
            break
        end
    end

    self:RecheckPermissions()
end

function PrimeUIHandler:Delete(name)
    logger:Debug(string.format("Deleting PrimeUIObject %s", name))
    for key, value in pairs(self.UIData) do
        if value.Name == name then
            if self.tools[name] then
                self.tools[name]:UnloadObject()
                self.tools[name]:DeleteObject()
                self.tools[name] = nil
            end
            self.UIData[key] = nil
        end
    end
    self.FireEvent(self, self.StatusChanged, self:GetActivePrimeUIs())
end

function PrimeUIHandler:GetUI(name)
    for key, value in pairs(self.UIData) do
        if value.Name == name then
            return self.UIData[key]
        end
    end
end

function PrimeUIHandler:GetActivePrimeUIs()
    local result = {}
    for key, value in pairs(self.tools) do
        result[key] = true
    end
    return result
end

function PrimeUIHandler:MoveAll()
    for key, value in pairs(self.UIData) do
        if self.tools[value.Name] then
            self.tools[value.Name]:Move()
        end
    end
end

function PrimeUIHandler:Save()
    SaveTable(Turbine.DataScope.Account, "PrimeUI", self.UIData)
    SaveTable(Turbine.DataScope.Account, "PrimeUIData", self.CodeData)
end

function PrimeUIHandler:ReloadWithDelay()
    
end

function PrimeUIHandler:HideWindow(hide)
    for key, value in pairs(self.tools) do
        value:Hide(hide)
    end
end

function PrimeUIHandler:GetPrimeUICount()
    return tablelength(self.tools)
end


function PrimeUIHandler:GetTotalPrimeUICount()
    return tablelength(self.UIData)
end

function PrimeUIHandler:UpdateData(data)

    -- Data 1 changes
    if type(data.ClassLoad) ~= "table" then
        data.ClassLoad = {
            [data.ClassLoad] = true,
        }
    end

    if type(data.LineLoad) ~= "table" then
        data.LineLoad = {
            [data.LineLoad] = true,
        }
    end

    if type(data.RoleLoad) ~= "table" then
        data.RoleLoad = {
            [data.RoleLoad] = true,
        }
    end

    --3
    if type(data.InstanceLoad) ~= "table" then
        data.InstanceLoad = {
            [data.InstanceLoad] = true,
        }
    end

    if data.InstanceTier == nil then data.InstanceTier = {} end 
    
    if type(data.InstanceTier) ~= "table" then
        data.InstanceTier = {
            [data.InstanceTier] = true,
        }
    end

    data.Version = self.PRIMEUI_VERSION
end

function PrimeUIHandler:GetBaseData(Name, AdvancedMode)
    return {
        ["Version"] = self.PRIMEUI_VERSION,
        ["InstanceLoad"] = {["All"] = true},
        ["AnyInstance"] = false,
        ["RoleLoad"] = {["All"] = true,},
        ["ClassLoad"] = {["All"] = true,},
        ["CharLoad"] = false,
        ["ZoneLoad"] = false,
        ["GroupLoad"] = false,
        ["CharacterLoad"] = {},
        ["LineLoad"] = {["All"] = true,},
        ["ICLoad"] = true,
        ["OOCLoad"] = true,
        ["NeverLoad"] = false,
        ["OnlyPvP"] = false,
        ["OnlyAllDelvings"] = false,
        ["Delving"] = "All",
        ["Delving_Tier"] = 1,
        ["All_Delving_Tiers"] = true,
        ["Loading_Override"] = false,
        ["Debug Mode"] = false,
        ["Menu_Icon"] = 1091752940,
        ["Latest_Dimension_X"] = Turbine.UI.Display.GetWidth(),
        ["Latest_Dimension_Y"] = Turbine.UI.Display.GetHeight(),
        ["X"] = 100,
        ["Y"] = 100,
        ["Anchor_Advanced_X"] = 0,
        ["Anchor_Advanced_Y"] = 0,
        ["Name"] = Name,
        ["Author"] = Turbine.Gameplay.LocalPlayer.GetInstance():GetName(),
        ["Edits"] = {},
        ["PrimeUI"] = {},
        ["AdvancedMode"] = AdvancedMode
    }
end

function PrimeUIHandler:DoesNameExist(name)
    for key, value in pairs(self.UIData) do
        if value.Name == name then
            return true
        end
    end
    return false
end