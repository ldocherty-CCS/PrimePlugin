function CreateChatOutput(pluginName)
    return function(line)
        Turbine.Shell.WriteLine(string.format("<rgb=#FF9900><%s></rgb> %s", pluginName, tostring(line)))
    end
end
