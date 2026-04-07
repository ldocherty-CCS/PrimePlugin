function MigrateSettings(getDefaultsFn, pluginVersion)
    local tempSettings = Settings
    getDefaultsFn()
    for key, value in pairs(tempSettings) do
        if Settings[key] ~= nil then
            Settings[key] = value
        end
    end
    Settings.Version = pluginVersion
end
