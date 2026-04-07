function _G.string.trimWithChar(value, char)
  if value and char then
    return string.gsub(value,  string.format("^%s*(.-)%s*$", char, char), "%1")
  else
    return ""
  end
end

function _G.string.split(inputstr, sep)
  if sep == nil then
    sep = "%s"
  end
  local t = {}
  for str in string.gmatch(inputstr, "([^"..sep.."]+)") do
    table.insert(t, str)
  end
  return t
end

function _G.StringifyTable(o)
    if type(o) == 'table' then
        local s = '{ '
        for k,v in pairs(o) do
            if type(k) ~= 'number' then k = '"'..k..'"' end
            s = s .. '['..k..'] = ' ..  _G.StringifyTable(v) .. ','
        end
        return s .. '} '
    else
        return tostring(o)
    end
end

function _G.string.escape_pattern(s)
    return s:gsub("([%-%.%+%[%]%(%)%$%^%%%?%*])", "%%%1")
end