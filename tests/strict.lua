-- Runs a test with string.format as strict as the game's Lua 5.1 has it, for the addon's own calls: %s wants a string or a
-- number, never nil, a truth value or a table; and tells of functions the older language has not.
local plain = string.format
local seen = {}
local function Told(words)
    if not seen[words] then print("5.1: " .. words) end
    seen[words] = true
end
string.format = function(pattern, ...)
    local info = debug.getinfo(2, "Sl")
    if info and info.source:find("KinetixPVPForever", 1, true) and not info.source:find("_test", 1, true) then
        local n, args = 0, { ... }
        for flag in pattern:gsub("%%%%", ""):gmatch("%%[%-%+ #0]*%d*%.?%d*(%a)") do
            n = n + 1
            local kind = type(args[n])
            if flag == "s" and kind ~= "string" and kind ~= "number" or flag ~= "s" and tonumber(args[n]) == nil then
                Told(plain("%s:%d: %s given %s for %%%s", info.source, info.currentline, pattern, kind, flag))
            end
        end
    end
    return plain(pattern, ...)
end
local newer = { [table] = { "unpack", "move", "pack" }, [math] = { "tointeger", "type", "ult" }, [string] = { "pack", "unpack", "packsize" } }
for lib, names in pairs(newer) do
    for _, name in ipairs(names) do
        local was = lib[name]
        lib[name] = function(...)
            local info = debug.getinfo(2, "Sl")
            if info and info.source:find("@KinetixPVPForever", 1, true) then Told(plain("%s:%d: %s", info.source, info.currentline, name)) end
            return was(...)
        end
    end
end
local test = table.remove(arg, 1)
dofile(test)
