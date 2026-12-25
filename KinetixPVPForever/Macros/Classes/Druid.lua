local _, ns = ...
local List = ns.MacroList
if not List.IsFor("DRUID") then return end

-- The macros of a druid. What stands in them, and what a line of them may say, is told in MacroList.lua.

local FOCUS, POINT, FRIEND, DEAD, GROUND, BOP, STOMP = List.FOCUS, List.POINT, List.FRIEND, List.DEAD, List.GROUND, List.BOP,
    List.STOMP
local MANA, RUNE = List.MANA, List.RUNE
local At, Rank, Plain, Pve, Tell, Tank, Raise = List.At, List.Rank, List.Plain, List.Pve, List.Tell, List.Tank, List.Raise

-- One that is on the short list against players alone.
local function Seldom(its)
    its.basic = "pvp"
    return its
end

List.DRUID = {
    -- For dungeons and raids: what comes first there.
    Pve({ "hold", nil, 6795, At(6795, POINT, "/cast [noform:{n:5487}] {bear}") }),
    Pve({ "hold", "Growl focus", 6795, At(6795, FOCUS, "/cast [noform:{n:5487}] {bear}") }),
    Pve({ "hold", nil, 5209, At(5209, nil, "/cast [noform:{n:5487}] {bear}") }),
    Pve(Plain(8998, nil, "hold")),
    Tank(5185, "/cancelform"),
    { "reach", "Feral Charge", 1238122, At(1238122, nil, "/cast [noform:{n:5487}/{n:768}] {bear}"), talent = true },
    { "reach", "Charge focus", 1238122, At(1238122, FOCUS, "/cast [noform:{n:5487}/{n:768}] {bear}"), talent = true,
        half = "pvp" },
    { "reach", "Dash", 1850, At(1850, nil, "/cast [noform:{n:768}] {768}") },
    { "reach", "Travel", 783, "#showtooltip [swimming] {1066}; [indoors] {768}; {783}\n"
        .. "/cast [swimming] {1066}; [indoors] {768}; {783}", extra = true, basic = "pvp" },
    { "stop", "Bash", 5211, At(5211, nil, "/cast [noform:{n:5487}] {bear}") },
    { "stop", "Bash focus", 5211, At(5211, FOCUS, "/cast [noform:{n:5487}] {bear}"), half = "pvp" },
    { "stop", "Roots", 339, At(339, POINT) },
    { "stop", "Roots focus", 339, At(339, FOCUS) },
    { "stop", "Hibernate", 2637, At(2637, POINT) },
    { "stop", "Hibernate focus", 2637, At(2637, FOCUS) },
    { "stop", "Faerie Fire", 770, At(770, POINT) },
    { "stop", "Moonfire 1", 8921, Rank(8921, POINT), extra = true, half = "pvp" },
    STOMP,
    Plain(5221),
    Seldom(Plain(1082)),
    Plain(1822),
    Plain(22568),
    Plain(1079),
    Plain(6807),
    Plain(779),
    Plain(414644),
    Plain(1238069),
    { "hit", "Opener", 9005, "#showtooltip [stealth] {9005}; {5221}\n/cast [stealth] {9005}; {5221}\n"
        .. "{attack}", extra = true },
    Seldom({ "hit", "Hurricane", 16914, At(16914, GROUND) }),
    { "hit", "Shifting Power", 1322605, At(1322605, nil, "/cast [noform:{n:768}] {768}"), talent = true },
    { "team", "Instant Heal", 17116, At(5185, FRIEND, "/stopcasting\n/cancelform\n/cast {17116}"), talent = true,
        extra = true },
    { "team", "Rejuvenation", 774, At(774, FRIEND, "/cancelform") },
    { "team", "Regrowth", 8936, At(8936, FRIEND, "/cancelform") },
    { "team", "Swiftmend", 18562, At(18562, FRIEND, "/cancelform"), talent = true },
    { "team", "Innervate", 29166, At(29166, FRIEND, "/cancelform") },
    { "team", "Abolish Poison", 2893, At(2893, FRIEND, "/cancelform") },
    { "team", "Remove Curse", 2782, At(2782, FRIEND, "/cancelform") },
    { "team", "Rebirth", 20484, At(20484, DEAD, "/cancelform") },
    { "live", "Break snares", 768, "{forms}", still = true, basic = "pvp" },
    { "live", "Leave form", 783, "/cancelform", still = true, basic = "pvp" },
    { "live", "Stay a bear", 5487, "#showtooltip {bear}\n/cast [noform:{n:5487}] {bear}", extra = true },
    { "live", "Prowl", 5215, "#showtooltip {5215}\n/cast [noform:{n:768}] {768}; [nostealth] {5215}" },
    { "live", "Frenzied Regen", 22842, At(22842, nil, "/cast [noform:{n:5487}] {bear}") },
    BOP,
    -- For dungeons and raids.
    Pve({ "team", nil, 5185, At(5185, FRIEND, "/cancelform") }),
    Pve({ "team", nil, 408120, At(408120, FRIEND, "/cancelform"), talent = true }),
    Pve({ "team", nil, 740, At(740, "[nochanneling:{740}]", "/cancelform"), basic = false }),
    Pve({ "team", nil, 1126, At(1126, FRIEND, "/cancelform"), basic = false }),
    Pve({ "team", nil, 467, At(467, FRIEND, "/cancelform"), basic = false }),
    Tell(29166, "Innervate + say", "Innervate on %t"),
    Pve({ "team", "Rebirth + say", 20484, At(20484, "[help,dead]", "/cancelform", "{group} Rebirth on %t"),
        extra = true }),
    Raise(437138, nil, "/cancelform"),
    MANA,
    RUNE,
}
