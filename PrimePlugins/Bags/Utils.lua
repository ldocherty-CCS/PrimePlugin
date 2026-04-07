-- Bags Utils - delegates to PrimeCore shared utilities
-- AddCallback, RemoveCallback: from PrimeCore.CallbackTools (global)
-- spairs: from PrimeCore.SortFunctions (global)
-- Round, FormatBigNumber, GetRandomColour, tablelength, PrintTable: from PrimeCore.WisFunc.FormatUtils (global)
-- SaveTable, LoadTable: from PrimeCore.IO (global)

ChatOutput = CreateChatOutput("Prime Bags")

-- Bags uses lowercase k/m/b/t format
FormatBigNumber = FormatBigNumberLower

function ThrowException(s)
    Turbine.Shell.WriteLine(string.format("%s%s", "<rgb=#FF0000><Prime Bags Exception></rgb> ", tostring(s)))
end
