local _, ns = ...
local List = ns.MacroList
if not List.IsFor("SHAMAN") then return end

-- The macros of a shaman. What stands in them, and what a line of them may say, is told in MacroList.lua.

local FOCUS, POINT, FRIEND, STOP, ATTACK, SWAP, BOP = List.FOCUS, List.POINT, List.FRIEND, List.STOP, List.ATTACK, List.SWAP,
    List.BOP
local STOMP, RACE, MANA, RUNE = List.STOMP, List.RACE, List.MANA, List.RUNE
local At, Plain, Pve, Tank, Raise = List.At, List.Plain, List.Pve, List.Tank, List.Raise

List.SHAMAN = {
    -- For dungeons and raids: what comes first there.
    Tank(331),
    { "reach", "Ghost Wolf", 2645, At(2645, "[noform]") },
    { "stop", "Earth Shock", 8042, At(8042, POINT, "{attack}\n/stopcasting") },
    { "stop", "Shock focus", 8042, At(8042, FOCUS, STOP) },
    { "stop", "Shock rank 1", 8042, "#showtooltip {8042}\n/stopcasting\n/cast {8042}({rank:8042:1})", extra = true },
    { "stop", "Frost Shock", 8056, At(8056, POINT, ATTACK) },
    { "stop", "Frost focus", 8056, At(8056, FOCUS), half = "pvp" },
    { "stop", "Purge", 370, At(370, POINT) },
    { "stop", "Purge focus", 370, At(370, FOCUS), half = "pvp" },
    { "stop", "Grounding", 8177, At(8177, nil, STOP) },
    { "stop", "Earthbind", 2484, At(2484, nil, STOP), extra = true },
    STOMP,
    Plain(17364),
    Plain(8050),
    { "hit", "Mastery + Chain", 16166, At(421, nil, RACE .. "{use}\n/cast {16166}"), talent = true, extra = true },
    { "hit", "Instant Chain", 16188, At(421, nil, "/stopcasting\n/cast {16188}"), talent = true, extra = true },
    { "hit", "Burst", 425336, At(425336, nil, "{attack}\n" .. RACE .. "{use}"), talent = true, extra = true },
    { "team", "Instant Heal", 16188, At(331, FRIEND, "/stopcasting\n/cast {16188}"), talent = true, extra = true },
    { "team", "Quick Heal", 8004, At(8004, FRIEND) },
    { "team", "Chain Heal", 1064, At(1064, FRIEND) },
    { "team", "Riptide", 408521, At(408521, FRIEND), talent = true },
    { "team", "Cure Poison", 526, At(526, FRIEND) },
    { "team", "Cure Disease", 2870, At(2870, FRIEND) },
    { "live", "Tremor", 8143, At(8143, nil, STOP) },
    { "live", "Poison Totem", 8166, At(8166, nil, STOP), extra = true },
    SWAP,
    BOP,
    -- For dungeons and raids.
    Pve({ "team", nil, 331, At(331, FRIEND) }),
    Raise(2008),
    MANA,
    RUNE,
}
