function ConvertEntry(entry)
    if type(entry) == "number" then 
        return ("<num>" .. tostring(entry)) 
    end
    if type(entry) == "table" then return ConvertTable(entry) end
    return entry
end

local seperator = (tonumber("1,0") == 1) and "," or "."

-- Recover a previously converted entry back to its original numeric or unchanged value.
-- If `entry` is a string starting with "<num>", parse an optional leading "-" and integer and optional single-digit fractional parts using the module's configured decimal `seperator`, and return the resulting number; if parsing fails, return 0.
-- If `entry` is a table, delegate to RecoverTable to recover keys and values. All other inputs are returned unchanged.
-- @param entry The value to recover; may be a string, table, or other primitive.
-- @return The recovered number when `entry` encodes a number, the recovered table when `entry` is a table, or `entry` unchanged otherwise.
function RecoverEntry(entry)
    if type(entry) == "string" then 
        if string.find(entry, "^<num>") then
            --return tonumber(string.sub(entry, string.find(entry, ">") + 1, string.len(entry)))
            local neg, number1, number2 = string.match(entry, "<num>([-]?)(%d+)[,.]?(%d?)")
            if number1 then
                if number2 ~= "" then
                    return tonumber(string.format("%s%s%s%s", neg, number1, seperator, number2))
                else
                    return tonumber(string.format("%s%s", neg, number1))
                end
            else
                return 0
            end
        else
            return entry
        end
    elseif type(entry) == "table" then
        return RecoverTable(entry)
    end
    return entry
end

function ConvertTable(T)
    if T == nil then return nil end
    local Copy = {}
    for key, value in pairs(T) do 
        Copy[ConvertEntry(key)] = ConvertEntry(value)
    end
    return Copy
end

function RecoverTable(T)
    if T == nil then return nil end
    local Copy = {}
    for key, value in pairs(T) do 
        Copy[RecoverEntry(key)] = RecoverEntry(value)
    end
    return Copy
end

_G.SaveTable = function(Scope, FileName, Table)
    Turbine.PluginData.Save(Scope, FileName, ConvertTable(Table), nil)
end

_G.LoadTable = function(Scope, FileName)
    local result, data = pcall(Turbine.PluginData.Load, Scope, FileName, nil)
    if result then
        return RecoverTable(data)
    else
        Turbine.Shell.WriteLine(tostring("Failed to load file: " .. tostring(FileName)))
        Turbine.Shell.WriteLine(tostring(string.format("Attempting to create new instance of %s", tostring(FileName))))
    end
end

-- Duplicate functions to ensure the non callback ones pass ni. to the callback 
_G.SaveTableCallback = function(Scope, FileName, Table, Callback)
    Turbine.PluginData.Save(Scope, FileName, ConvertTable(Table), Callback)
end

_G.LoadTableCallback = function(Scope, FileName, Callback)
    local updatedCallback = function(data)
        Callback(RecoverTable(data))
    end
    local result, data = pcall(Turbine.PluginData.Load, Scope, FileName, updatedCallback)
    if result then
        return data
    else
        ChatOutput("Failed to load file: " .. tostring(FileName))
        ChatOutput(string.format("Attempting to create new instance of %s", tostring(FileName)))
    end
end


----------------------------------------------
-- Pickle.lua
-- A table serialization utility for lua
-- Steve Dekorte, http://www.dekorte.com, Apr 2000
-- Freeware
----------------------------------------------

_G.pickle = function(t)
    return Pickle:clone():pickle_(t)
end

Pickle = {
clone = function (t) local nt={}; for i, v in pairs(t) do nt[i]=v end return nt end 
}

function Pickle:pickle_(root)
    if type(root) ~= "table" then 
        error("can only pickle tables, not ".. type(root).."s")
    end
    self._tableToRef = {}
    self._refToTable = {}
    local savecount = 0
    self:ref_(root)
    local s = ""

    while table.getn(self._refToTable) > savecount do
        savecount = savecount + 1
        local t = self._refToTable[savecount]
        s = s.."{\n"
        for i, v in pairs(t) do
            s = string.format("%s[%s]=%s,\n", s, self:value_(i), self:value_(v))
        end
        s = s.."},\n"
    end

    return string.format("{%s}", s)
    end

    function Pickle:value_(v)
    local vtype = type(v)
    if     vtype == "string" then return string.format("%q", v)
    elseif vtype == "number" then return v
    elseif vtype == "boolean" then return tostring(v)
    elseif vtype == "table" then return "{"..self:ref_(v).."}"
    else --error("pickle a "..type(v).." is not supported")
    end  
    end

    function Pickle:ref_(t)
    local ref = self._tableToRef[t]
    if not ref then 
        if t == self then error("can't pickle the pickle class") end
        table.insert(self._refToTable, t)
        ref = table.getn(self._refToTable)
        self._tableToRef[t] = ref
    end
    return ref
end

----------------------------------------------
-- unpickle
----------------------------------------------

_G.unpickle = function(s)
    if type(s) ~= "string" then
      error("can't unpickle a "..type(s)..", only strings")
    end
    local gentables = loadstring("return "..s)
    local tables = gentables()
    
    for tnum = 1, #tables do
      local t = tables[tnum]
      local tcopy = {}; for i, v in pairs(t) do tcopy[i] = v end
      for i, v in pairs(tcopy) do
        local ni, nv
        if type(i) == "table" then ni = tables[i[1]] else ni = i end
        if type(v) == "table" then nv = tables[v[1]] else nv = v end
        t[i] = nil
        t[ni] = nv
      end
    end
    return tables[1]
  end