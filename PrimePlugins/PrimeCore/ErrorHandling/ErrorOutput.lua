local logger = PrimePlugins.PrimeCore.ErrorHandling.CreateOrGetLogger("Prime Exception Handler", PrimePlugins.PrimeCore.ErrorHandling.LoggerType.Core)

-- Logs the provided value as an error using the module logger.
-- @param s The value to log; it will be converted to a string via `tostring`.
function ThrowException(s)
	logger:Error(tostring(s))
end