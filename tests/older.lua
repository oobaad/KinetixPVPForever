-- Earlier versions of the addon, tried beside this one: the folder of one by its number, nil where it is not there. They are
-- no part of what stands here. Whoever has them puts each where it is looked for; what needs one that is not there is left
-- out, and said so once.
-- usage: local Older, There = dofile("tests/older.lua")
--        local dir = Older("1.2.0")
--        for _, version in ipairs(There({ "1.1.0", "1.2.0" })) do ... Older(version) ... end
-- OLDER (in the environment): where to look for them, "%s" where the number stands, several places with ";" between them.
local PLACES = os.getenv("OLDER") or "tests/older/%s/KinetixPVPForever"
local told = {}
local function Older(version)
    for place in PLACES:gmatch("[^;]+") do
        local dir = place:gsub("%%s", version)
        local toc = io.open(dir .. "/" .. dir:match("[^/]+$") .. ".toc")
        if toc then
            toc:close()
            return dir
        end
    end
    if not told[version] then print("left out: what needs version " .. version .. " beside this one") end
    told[version] = true
    return nil
end
local function There(versions)
    local list = {}
    for _, version in ipairs(versions) do
        if Older(version) then list[#list + 1] = version end
    end
    return list
end
return Older, There
