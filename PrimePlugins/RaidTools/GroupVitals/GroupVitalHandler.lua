local logger = PrimePlugins.PrimeCore.ErrorHandling.CreateOrGetLogger("GroupVitalsHandler", PrimePlugins.PrimeCore.ErrorHandling.LoggerType.GroupVitals)

GroupVitalsHandler = class()
-- Initializes the GroupVitalsHandler instance and prepares its runtime state.
-- 
-- Loads or creates the account-scoped vital profiles store, ensures the local player has an active profile (defaulting to "Base_Profile" when available), merges defaults into the active profile, creates the internal GroupFrameHandler, and logs the loaded profile name.
function GroupVitalsHandler:Constructor()

    self.player = Turbine.Gameplay.LocalPlayer.GetInstance()
    self.vitalProfiles = LoadTable(Turbine.DataScope.Account, "PrimeGroupVitals") or
    {
        ["Profiles"] = {
            ["Base_Profile"] = self:GetBaseProfile()
        },
        ["Active_Profile"] = {}
    }

    if not self.vitalProfiles["Active_Profile"][self.player:GetName()] and self.vitalProfiles["Profiles"]["Base_Profile"] then
        self.vitalProfiles["Active_Profile"][self.player:GetName()] = "Base_Profile"
    end 

    self:UpdateProfile(self.vitalProfiles["Profiles"][self.vitalProfiles["Active_Profile"][self.player:GetName()]])

    self.frameHandler = GroupFrameHandler(self)

    logger:Information(string.format("Loaded GroupVitalsHandler with profile %s", tostring(self:GetActiveProfileName())))
end

-- Requests insertion of a frame at the specified coordinates via the internal frame handler.
-- @param name The identifier of the frame to insert.
-- @param newX The X coordinate or horizontal offset for the frame.
-- @param newY The Y coordinate or vertical offset for the frame.
function GroupVitalsHandler:InsertFrame(name, newX, newY)
    if self.frameHandler then
        self.frameHandler:InsertFrame(name, newX, newY)
    end
end

function GroupVitalsHandler:UpdateProfile(profile)
    if profile then
        for k, v in pairs(self:GetBaseProfile()) do
            if profile[k] == nil then
                profile[k] = {}
            end
            for kk, vv in pairs(v) do
                if profile[k][kk] == nil then
                    profile[k][kk] = vv
                end
            end
        end
    end
end

function GroupVitalsHandler:Unload()
    if self.targetCallback then
        TargetHandlerObject:RemoveTargetInfoCallback(self.targetCallback)
        self.targetCallback = nil
    end
    SaveTable(Turbine.DataScope.Account, "PrimeGroupVitals", self.vitalProfiles)
end

function GroupVitalsHandler:ToggleMove()
    self.frameHandler:ToggleMove()
end

function GroupVitalsHandler:Rename(oldName, newName)
    if self.vitalProfiles["Profiles"][newName] then
        ThrowException("New Name already exists")
        return false
    else
        self.vitalProfiles["Profiles"][newName] = self.vitalProfiles["Profiles"][oldName]
        self.vitalProfiles["Profiles"][oldName] = nil

        for k, v in pairs(self.vitalProfiles["Active_Profile"]) do
            if v == oldName then
                self.vitalProfiles["Active_Profile"][k] = newName
            end
        end

        if oldName == "Base_Profile" then
            self.vitalProfiles["Profiles"]["Base_Profile"] = self:GetBaseProfile()
            ChatOutput("Renamed base profile, readding a new base profile")
        end

        return true
    end
end

function GroupVitalsHandler:FireEvent(source, value, args)
    self.frameHandler:FireEvent(source, value, args)
end

function GroupVitalsHandler:GetActiveProfileName()
    return tostring(self.vitalProfiles["Active_Profile"][self.player:GetName()])
end

function GroupVitalsHandler:GetActiveProfile()
    return self.vitalProfiles["Profiles"][self:GetActiveProfileName()] or {}
end

function GroupVitalsHandler:SetTestMode(value)
    self.frameHandler:SetTestMode(value)
end

function GroupVitalsHandler:AddNewProfile(name)

    if self.vitalProfiles["Profiles"][name] then return false end

    self.vitalProfiles["Profiles"][name] = self:GetBaseProfile()
    self:SetActiveProfile(name)
    return true
end

function GroupVitalsHandler:GetProfileList()
    return self.vitalProfiles["Profiles"]
end

function GroupVitalsHandler:SetActiveProfile(name)
    if self.vitalProfiles["Profiles"][name] then
        self.vitalProfiles["Active_Profile"][self.player:GetName()] = name

        
        local profile = self.vitalProfiles["Profiles"][name]

        self:UpdateProfile(profile)

        self.frameHandler:ReloadFrames(profile)
        -- DO
    end
end

function GroupVitalsHandler:RemoveProfile(name)
    if name == "Base_Profile" then
        ChatOutput("Cannot remove the base profile")
    elseif self.vitalProfiles["Profiles"][name] then
        self.RemovalConfirmationWindow = UI.ConfirmationWindow("A profile with this name already exists, do you want to override it?", 
            function()
                self.vitalProfiles["Profiles"][name] = nil
                for k, v in pairs(self.vitalProfiles["Active_Profile"]) do
                    if v == name then
                        self.vitalProfiles["Active_Profile"][k] = "Base_Profile"
                    end
                end
                ChatOutput(string.format("Removed Profile %s", name))
            end,
            function()
                ChatOutput(string.format("Did not remove Profile %s", name))
            end)
    end
end

function GroupVitalsHandler:ImportProfile(name, profile)
    if self.vitalProfiles["Profiles"][name] then
        self.ConfirmationWindow = UI.ConfirmationWindow("A profile with this name already exists, do you want to override it?", 
            function() 
                self.vitalProfiles["Profiles"][name] = profile
                self:SetActiveProfile(name)
                self.ConfirmationWindow:SetVisible(false)
                self.ConfirmationWindow:SetParent(nil)
                ChatOutput("Profile overwritten")
            end,
            function()
                ChatOutput("Profile not overwritten")
                self.ConfirmationWindow:SetVisible(false)
                self.ConfirmationWindow:SetParent(nil)
            end)
        return false
    else
        self.vitalProfiles["Profiles"][name] = profile
        self:SetActiveProfile(name)
        return true
    end
end

-- Retrieve the profile with the specified name.
-- @param name The profile name to look up.
-- @return The profile table if it exists, otherwise an empty table.
function GroupVitalsHandler:GetProfile(name)
    return self.vitalProfiles["Profiles"][name] or {}
end

-- Updates a single configuration value in the specified profile and triggers a frame reload.
-- If the named profile, group, or field does not exist, no change is made.
-- @param name The profile name to modify.
-- @param group The subgroup within the profile (for example, a frame or element name).
-- @param field The field key within the group to set.
-- @param value The new value to assign to the field.
function GroupVitalsHandler:ChangeValue(name, group, field, value)
    logger:Information(string.format("Profile refresh requested for %s by %s:%s to %s", tostring(name), tostring(group), tostring(field), tostring(value)))
    if self.vitalProfiles["Profiles"][name] and self.vitalProfiles["Profiles"][name][group] and self.vitalProfiles["Profiles"][name][group][field] ~= nil then
        self.vitalProfiles["Profiles"][name][group][field] = value
        self:UpdateFrames()
    end
end

-- Update a nested table entry inside a named profile group and reload frames if the target exists.
-- If the specified profile, group, and field exist, sets profile[group][field][tableField] to `value` and calls UpdateFrames; otherwise no change is made.
-- @param name The profile name to modify.
-- @param group The group/key within the profile containing the field.
-- @param field The field within the group that is a table to be updated.
-- @param tableField The key inside the nested table to set.
-- @param value The value to assign to the nested table key.
function GroupVitalsHandler:ChangeListValue(name, group, field, tableField, value)
    logger:Information(string.format("Profile refresh requested for %s by %s:%s:%s to %s", tostring(name), tostring(group), tostring(field), tostring(tableField), tostring(value)))
    if self.vitalProfiles["Profiles"][name] and self.vitalProfiles["Profiles"][name][group] and self.vitalProfiles["Profiles"][name][group][field] ~= nil then
        self.vitalProfiles["Profiles"][name][group][field][tableField] = value
        self:UpdateFrames()
    end
end

function GroupVitalsHandler:UpdateFrames()
    self.frameHandler:ReloadFrames(self:GetActiveProfile())
end

function GroupVitalsHandler:GetBaseProfile()
    return {
        ["Group_Frame"] = {
            ["Frames_Per_Column"] = 6,
            ["Orientation"] = "Vertical",
            ["Reversefill"] = false,
            ["FlippedLayout"] = false,
            ["BorderSize"] = 2,
            ["BoxOffset"] = 0,
            ["Disable_Base_Frame"] = true,
            ["X"] = 400,
            ["Y"] = 100,
            ["Disable_Own_Player_Frame"] = false,
            ["Show_Player_Frame_Without_Party"] = false,
        },

        ["Player_Frame"] = {
            ["Highlight_Size"] = 2,
            ["Highlight_Colour"] =  {[1] = 1, [2] = 1, [3] = 1, [4] = 1},
            ["Selection_Box_Size"] = 3,
            ["Selection_Box_Colour"] =  {[1] = 1, [2] = 1, [3] = 1, [4] = 1},
            ["Defeated_Font"] = "TrajanProBold22",
            ["Defeated_Text_Alignment"] = "MiddleCenter",
            ["DNF_Font"] = "BookAntiquaBold18",
            ["DNF_Text_Alignment"] = "BottomCenter",
            ["Use_Defeat_Colour_Override"] = true,
            ["Defeat_Colour_Override"] = {[1] = 1, [2] = 0, [3] = 0, [4] = 0},

        },

        ["Colours"] = {
            ["BorderColour"] = {[1] = 1, [2] = 0, [3] = 0, [4] = 0},
            ["UseClassColours"] = true,
        },

        ["Icon"] = {
            ["IconX"] = 3,
            ["IconY"] = 3,
            ["ShowIcon"] = true,
            ["Leader_X"] = 184,
            ["Leader_Y"] = 4,
        },

        ["Name"] = {
            ["NamePositionX"] = 25,
            ["NamePositionY"] = 5,
            ["NameSizeX"] = 200,
            ["NameSizeY"] = 20,
            ["NameColour"] = {[1] = 1, [2] = 1, [3] = 1, [4] = 1},
            ["NameFont"] = "TrajanProBold16",
            ["NameLength"] = 6,
            ["NameStringOutline"] = true,
            ["NameStringOutlineColour"] = {[1] = 1, [2] = 0, [3] = 0, [4] = 0},
        },

        ["Health"] = {
            ["HealthStringPositionX"] = 5,
            ["HealthStringPositionY"] = 30,
            ["HealthStringSizeX"] = 200,
            ["HealthStringSizeY"] = 20,
            ["HealthStringColour"] = {[1] = 1, [2] = 1, [3] = 1, [4] = 1},
            ["HealthStringFont"] = "BookAntiquaBold18",
            ["HealthStringShowCurrent"] = true,
            ["HealthStringShowTotal"] = true,
            ["HealthStringPercentage"] = true,
            ["HealthStringAlignment"] = "MiddleCenter",
            ["HealthWidth"] = 200,
            ["HealthHeight"] = 70,
            ["HealthBackgroundColour"] = {[1] = 1, [2] = 0.6, [3] = 0, [4] = 0},
            ["HealthColour"] = {[1] = 1, [2] = 0, [3] = 0.3, [4] = 0},
            ["TemporaryHealthColour"] = {[1] = 1, [2] = 0.4, [3] = 0, [4] = 0.4},
            ["HealthCurrentString"] = "%s",
            ["HealthPercentageString"] = " (%s%%)",
            ["HealthTotalString"] = "/%s",
            ["HealthTemporary"] = true,
            ["HealthTemporaryString"] = " [%s]",
            ["HealthStringOutlineColour"] = {[1] = 1, [2] = 0, [3] = 0, [4] = 0},
            ["HealthStringOutline"] = true,
            ["Show_Health_Text"] = true,
            ["Use_Gradient"] = true,
            ["Gradient_Colour"] = {[1] = 1, [2] = 0.7, [3] = 0.1, [4] = 0.1},
            ["Health_Override_Colour_Threshold_Percentage"] = 101,
            ["Health_Override_Colour"] = {[1] = 1, [2] = 0, [3] = 0.5, [4] = 0},
        },

        ["Power"] = {
            ["PowerStringPositionX"] = 0,
            ["PowerStringPositionY"] = 70,
            ["PowerStringSizeX"] = 200,
            ["PowerStringSizeY"] = 20,
            ["PowerStringColour"] = {[1] = 1, [2] = 1, [3] = 1, [4] = 1},
            ["PowerStringFont"] = "BookAntiquaBold18",
            ["PowerStringShowCurrent"] = false,
            ["PowerStringShowTotal"] = false,
            ["PowerStringPercentage"] = true,
            ["PowerStringAlignment"] = "MiddleCenter",
            ["PowerHeight"] = 15,
            ["PowerBackgroundColour"] = {[1] = 0.5, [2] = 0, [3] = 0, [4] = 1},
            ["PowerColour"] = {[1] = 1, [2] = 0, [3] = 0, [4] = 0.4},
            ["PowerCurrentString"] = "%s",
            ["PowerPercentageString"] = "%s%%",
            ["PowerTotalString"] = "/%s",
            ["PowerTemporary"] = true,
            ["PowerTemporaryString"] = " [%s]",
            ["PowerStringOutlineColour"] = {[1] = 1, [2] = 0, [3] = 0, [4] = 0},
            ["PowerStringOutline"] = true,
            ["Show_Power_Text"] = true,
        },

        ["EffectBox"] = {
            ["X"] = 1,
            ["Y"] = 50,
            ["Width"] = 200,
            ["Height"] = 22,
            ["Orientation"] = "Horizontal",
            ["Reversefill"] = false,
            ["FlippedLayout"] = false,
            ["ItemSize"] = 22,
            ["Simple"] = false,
            ["Effect_Scale"] = 1,
            ["Spacing"] = 1,
            ["BorderSize"] = 0,
            ["BorderColour"] = {[1] = 0, [2] = 0, [3] = 0, [4] = 0},
            ["Show_Duration"] = true,
            ["Effect_Duration_Font"] = "Verdana12",
            ["Effect_Duration_TextAlignment"] = "BottomRight",
            ["Visibility_Threshold"] = 10,
            ["Show_Stack"] = true,
            ["Effect_Stack_Font"] = "Verdana12",
            ["Effect_Stack_TextAlignment"] = "TopLeft",
        },

        ["Effect_Conditions"] = {
            ["Generic_White_List"] = {
                --["Water-lore"] = { ["Applications"] = 2, ["Match_Icon"] = true, ["Icon"] = 1091768135 },
                ["Hunker Down"] = { ["Applications"] = 1 },
                ["Stout-shield"] = { ["Applications"] = 1 },
                ["Shield of the Dúnedain"] = { ["Applications"] = 1 },
            },
        },

        ["Effect_Conditions_Class"] = {
            ["BlackArrow_White_List"] = {},
            ["Beorning_White_List"] = {
                ["Thickened Hide"] = { ["Applications"] = 1 },
                ["Hurricane"] = { ["Applications"] = 1 },
                ["Thorned Armour Damage Reflection"] = { ["Applications"] = 1 },
                ["Counter"] = { ["Applications"] = 1 },
            },
            ["Brawler_White_List"] = {
                ["Weather Blows"] = { ["Applications"] = 1 },
            },
            ["Burglar_White_List"] = {},
            ["Captain_White_List"] = {
                ["Last Stand"] = { ["Applications"] = 1 },
                ["At the Fore"] = { ["Applications"] = 1, ["Match_Icon"] = true, ["Icon"] = 1092812518 },
            },
            ["Champion_White_List"] = {
                ["Adamant"] = { ["Applications"] = 1 },
            },
            ["Chicken_White_List"] = {},
            ["Defiler_White_List"] = {},
            ["Guardian_White_List"] = {
                ["Warrior's Heart"] = { ["Applications"] = 1, ["Match_Icon"] = true, ["Icon"] = 1090541182 },
                ["Guardian's Pledge"] = { ["Applications"] = 1 },
                ["Juggernaut"] = { ["Applications"] = 1 },
            },
            ["Hunter_White_List"] = {},
            ["LoreMaster_White_List"] = {},
            ["Minstrel_White_List"] = {},
            ["Ranger_White_List"] = {},
            ["Reaver_White_List"] = {},
            ["RuneKeeper_White_List"] = {},
            ["Stalker_White_List"] = {},
            ["Troll_White_List"] = {},
            ["Warden_White_List"] = {
                ["Determined"] = { ["Applications"] = 1 },
            },
            ["WarLeader_White_List"] = {},
            ["Weaver_White_List"] = {},
        },

        ["Box_Timers"] = {
            ["Top_Left_Box_Colour"] = {[1] = 1, [2] = 8/255, [3] = 144/255, [4] = 1},
            ["Top_Right_Box_Colour"] = {[1] = 1, [2] = 1, [3] = 1, [4] = 1},
            ["Bottom_Right_Box_Colour"] = {[1] = 1, [2] = 1, [3] = 1, [4] = 0},
            ["Bottom_Left_Box_Colour"] = {[1] = 1, [2] = 1, [3] = 0, [4] = 187/255},
        },

        ["Testing"] = {
            ["Box_Count"] = 6,
        }
    }
end