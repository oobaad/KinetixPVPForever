local _, ns = ...
local List = ns.MacroList
if not List.IsFor("MAGE") then return end

-- The macros of a mage. What stands in them, and what a line of them may say, is told in MacroList.lua.

local FOCUS, POINT, FRIEND, GROUND, STOP, RACE, MANA = List.FOCUS, List.POINT, List.FRIEND, List.GROUND, List.STOP,
    List.RACE, List.MANA
local RUNE = List.RUNE
local At, Long, Rank, Pve = List.At, List.Long, List.Rank, List.Pve

List.MAGE = {
    { "stop", "Counterspell", 2139, At(2139, nil, "/cancelaura {11958}\n/stopcasting") },
    { "stop", "Counter focus", 2139, At(2139, FOCUS, "/cancelaura {11958}\n/stopcasting") },
    { "stop", "Sheep", 118, At(118, POINT) },
    { "stop", "Sheep focus", 118, At(118, FOCUS) },
    { "stop", "Sheep by rank", 118, "#showtooltip {118}\n/castsequence reset=15/target {118}({rank:118:1}), "
        .. "{118}({rank:12824:2}), {118}({rank:12825:3}), {118}({rank:12826:4})", from = 60, extra = true,
            half = "pvp" },
    { "stop", "Instant Sheep", 12043, At(118, POINT, "/stopcasting\n/cast {12043}"), talent = true, extra = true },
    { "stop", "Frost Nova", 122, At(122, nil, STOP) },
    { "stop", "Cone of Cold", 120, At(120, nil, STOP), extra = true },
    { "stop", "Frostbolt 1", 116, Rank(116, POINT), extra = true, half = "pvp" },
    { "stop", "Blizzard 1", 10, Rank(10, GROUND), extra = true },
    { "hit", "Burst", 12042, At(11366, nil, "/stopcasting\n" .. RACE .. "{use}\n/cast {12042}\n/cast {12043}"),
        talent = true, knows = { 12042, 12043, 11366 }, extra = true },
    { "hit", "Instant Pyro", 11366, At(11366, nil, "/stopcasting\n/cast {12043}"), talent = true,
        knows = { 12043, 11366 }, extra = true },
    { "hit", "Fire Blast", 2136, At(2136, POINT) },
    { "hit", "Ice Lance", 1312002, At(1312002, POINT), talent = true },
    { "hit", "Arcane Missiles", 5143, Long(5143) },
    { "hit", "Blizzard", 10, At(10, GROUND) },
    { "hit", "Flamestrike", 2120, At(2120, GROUND) },
    { "team", "Decurse", 475, At(475, FRIEND) },
    { "live", "Blink", 1953, At(1953, nil, STOP) },
    { "live", "Ice Block", 11958, At(11958, nil, STOP), talent = true },
    { "live", "Leave Ice Block", 11958, "/cancelaura {11958}", talent = true, still = true, basic = true },
    { "live", "Second Block", 12472, At(11958, nil, "/stopcasting\n/cast {12472}"), talent = true,
        knows = { 12472, 11958 }, extra = true },
    { "live", "Ice Barrier", 11426, At(11426, nil, STOP), talent = true, extra = true },
    { "live", "Drop Mana Shield", 1463, "/cancelaura {1463}", still = true },
    { "live", "Mana gem", 0, "#showtooltip\n/use {item:8008}\n/use {item:8007}\n/use {item:5513}\n/use {item:5514}",
        item = 8008, knows = 759, basic = true },
    -- For dungeons and raids.
    Pve({ "stop", "Sheep + moon", 118, "#showtooltip {118}\n/tm " .. POINT .. " !5\n/cast " .. POINT .. " {118}",
        extra = true }),
    Pve({ "hit", "Combustion", 11129, At(11129, nil, RACE .. "{use}"), talent = true, extra = true }),
    Pve({ "hit", "Arcane Power", 12042, At(12042, nil, RACE .. "{use}"), talent = true, extra = true }),
    Pve({ "team", nil, 1459, At(1459, FRIEND), basic = false }),
    Pve({ "other", nil, 12051, Long(12051), basic = true }),
    MANA,
    RUNE,
}
