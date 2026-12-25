local _, ns = ...
local List = ns.MacroList
if not List.IsFor("ROGUE") then return end

-- The macros of a rogue. What stands in them, and what a line of them may say, is told in MacroList.lua.

local FOCUS, POINT, GROUND, ATTACK, REST, BOP, RACE = List.FOCUS, List.POINT, List.GROUND, List.ATTACK, List.REST, List.BOP,
    List.RACE
local At, Plain, Pve = List.At, List.Plain, List.Pve

List.ROGUE = {
    Plain(1766, nil, "stop"),
    { "stop", "Kick focus", 1766, At(1766, FOCUS) },
    { "stop", "Kick mouseover", 1766, At(1766, POINT, ATTACK), extra = true },
    { "stop", "Cheap/Kidney", 1833, "#showtooltip [stealth] {1833}; {408}\n/cast [stealth] {1833}; {408}",
        knows = { 1833, 408 }, extra = true },
    { "stop", "Cheap focus", 1833, At(1833, FOCUS), half = "pvp" },
    { "stop", "Kidney focus", 408, At(408, FOCUS), half = "pvp" },
    { "stop", "Gouge", 1776, At(1776, nil, REST) },
    { "stop", "Gouge focus", 1776, At(1776, FOCUS), half = "pvp" },
    { "stop", "Blind", 2094, At(2094, POINT) },
    { "stop", "Blind focus", 2094, At(2094, FOCUS) },
    { "stop", "Sap", 2070, At(2070, POINT) },
    { "stop", "Sap focus", 2070, At(2070, FOCUS) },
    { "stop", "Sap nearest", 2070, At(2070, nil, "/stopattack\n/targetenemyplayer [noharm][dead]"), extra = true,
        half = "pvp" },
    { "stop", "Distract", 1725, At(1725, GROUND) },
    { "stop", "Ranged focus", "shoot", "#showtooltip {shoot}\n/cast " .. FOCUS .. " {shoot}", half = "pvp" },
    Plain(1752),
    Plain(53),
    Plain(16511),
    Plain(399956),
    Plain(2098),
    Plain(1943),
    Plain(14278),
    Plain(14251),
    Plain(1329283),
    Plain(1316709),
    { "hit", "Riposte+Strike", 14251, At(14251, nil, ATTACK, "/cast {1752}"), talent = true, extra = true },
    { "hit", "Opener", 1833, "#showtooltip [stealth] {1833}; {1752}\n/cast [stealth] {1833}; {1752}\n"
        .. "{attack}", extra = true },
    { "hit", "Ambush/Backstab", 8676, "#showtooltip [stealth] {8676}; {53}\n/cast [stealth] {8676}; {53}\n"
        .. "{attack}", extra = true },
    { "hit", "Premed + Cheap", 14183, At(1833, nil, "/cast {14183}"), talent = true, extra = true },
    { "hit", "Premed + Ambush", 14183, At(8676, nil, "/cast {14183}"), talent = true, extra = true },
    { "hit", "Vanish + Cheap", 1856, "#showtooltip {1856}\n/stopattack\n/cast {1856}\n{?14183}/cast {14183}\n"
        .. "/cast {1833}", knows = { 1856, 1833 }, extra = true, half = "pvp" },
    { "hit", "Cold Blood", 14177, At(2098, nil, "{attack}\n/cast {14177}"), talent = true, extra = true },
    { "hit", "Cold + Ambush", 14177, At(8676, nil, "/cast {14177}"), talent = true, extra = true },
    { "hit", "Burst", { 13750, 13877 }, "{?13750}#showtooltip {13750}\n{!13750}#showtooltip {13877}\n{attack}\n" .. RACE
        .. "{use}\n{?13877}/cast {13877}\n{?13750}/cast {13750}", talent = true, extra = true },
    { "live", "Stealth", 1784, At(1784, "[nostealth,nocombat]", "/dismount\n/stopattack") },
    { "live", "Stealth/Sap", 1784, "#showtooltip [stealth] {2070}; {1784}\n/cast [stealth] {2070}; [nocombat] {1784}",
        knows = { 1784, 2070 }, extra = true },
    { "live", "Stealth/Vanish", 1784, "#showtooltip [combat] {1856}; {1784}\n/stopattack\n"
        .. "/cast [combat] {1856}; [nostealth] {1784}", knows = { 1784, 1856 }, extra = true },
    { "live", "Vanish", 1856, At(1856, nil, REST) },
    { "live", "Vanish + Sprint", 1856, At(1856, nil, REST, "/cast {2983}"), extra = true },
    { "live", "Trinket + Vanish", 1856, At(1856, nil, REST .. "\n/use {insignia}"), extra = true, half = "pvp" },
    { "live", "Evasion + Sprint", 5277, At(5277, nil, nil, "/cast {2983}"), knows = { 5277, 2983 }, extra = true },
    { "items", "Thistle Tea", 0, "#showtooltip\n/use {item:7676}", item = 7676, basic = true },
    { "items", "Crippling Poison", 0, "#showtooltip {best:3776,3775}\n/use {best:3776,3775}\n/use [button:2] 17; 16",
        item = "best", from = 20, basic = true },
    { "items", "Wound Poison", 0, "#showtooltip {best:10922,10921,10920,10918}\n/use {best:10922,10921,10920,10918}\n"
        .. "/use [button:2] 17; 16", item = "best", from = 32, basic = true, half = "pvp" },
    { "items", "Mind-numbing", 0, "#showtooltip {best:9186,6951,5237}\n/use {best:9186,6951,5237}\n"
        .. "/use [button:2] 17; 16", item = "best", from = 24, basic = true },
    BOP,
    -- For dungeons and raids.
    Pve(Plain(1966, nil, "hold")),
    Pve({ "items", "Instant Poison", 0, "#showtooltip {best:8928,8927,8926,6950,6949,6947}\n"
        .. "/use {best:8928,8927,8926,6950,6949,6947}\n/use [button:2] 17; 16", item = "best", from = 20,
            basic = true }),
    Pve({ "items", "Deadly Poison", 0, "#showtooltip {best:20844,8985,8984,2893,2892}\n"
        .. "/use {best:20844,8985,8984,2893,2892}\n/use [button:2] 17; 16", item = "best", from = 30, basic = true }),
}
