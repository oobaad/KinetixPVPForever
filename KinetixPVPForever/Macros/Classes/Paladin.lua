local _, ns = ...
local List = ns.MacroList
if not List.IsFor("PALADIN") then return end

-- The macros of a paladin. What stands in them, and what a line of them may say, is told in MacroList.lua.

local FOCUS, POINT, FRIEND, OTHER, EITHER, SELF, STOP = List.FOCUS, List.POINT, List.FRIEND, List.OTHER, List.EITHER,
    List.SELF, List.STOP
local ATTACK, SWAP, MANA, RUNE = List.ATTACK, List.SWAP, List.MANA, List.RUNE
local At, Rank, Plain, Pve, Tank, Raise = List.At, List.Rank, List.Plain, List.Pve, List.Tank, List.Raise

List.PALADIN = {
    -- For dungeons and raids: what comes first there.
    Tank(635),
    { "stop", "Hammer", 853, At(853, nil, STOP) },
    { "stop", "Hammer focus", 853, At(853, FOCUS, STOP) },
    { "stop", "Hammer + Judge", 853, At(853, nil, "{attack}\n/stopcasting", "/cast {20271}"), extra = true },
    { "stop", "Repentance", 20066, At(20066, POINT, STOP), talent = true },
    { "stop", "Repentance focus", 20066, At(20066, FOCUS, STOP), talent = true },
    { "stop", "Consecration 1", 26573, Rank(26573), extra = true, half = "pvp" },
    Plain(20271),
    { "hit", "Judge focus", 20271, At(20271, FOCUS), half = "pvp" },
    { "hit", "Judge + Strike", 679, At(679, nil, "{attack}\n/cast {20271}"), extra = true },
    Plain(679),
    Plain(407632, "Righteous Hammer"),
    Plain(1310994),
    { "hit", "Holy Shock", 1311606, At(1311606, EITHER), talent = true },
    { "team", "Freedom", 1044, At(1044, FRIEND) },
    { "team", "Protection", 1022, At(1022, FRIEND) },
    { "team", "Sacrifice", 6940, At(6940, OTHER) },
    { "team", "Cleanse", 4987, At(4987, FRIEND) },
    { "team", "Flash of Light", 19750, At(19750, FRIEND) },
    { "team", "Holy Light", 635, At(635, FRIEND) },
    { "team", "Divine Favor", 20216, At(635, FRIEND, "/cast {20216}"), talent = true, extra = true },
    { "team", "Light's Vigil", 1310911, At(1310911, FRIEND), talent = true },
    { "team", "Lay on Hands", 633, At(633, FRIEND, STOP) },
    { "live", "Freedom self", 1044, At(1044, SELF), extra = true },
    { "live", "Cleanse self", 4987, At(4987, SELF), extra = true },
    { "live", "Shock self", 20216, At(1311606, SELF, "/stopcasting\n/cast {20216}"), talent = true,
        knows = { 20216, 1311606 }, extra = true },
    { "live", "Divine Shield", 642, At(642, nil, STOP) },
    { "live", "Drop bubble", 642, "/cancelaura {642}\n/cancelaura {498}\n/cancelaura {1022}", still = true,
        basic = true },
    { "live", "Bulwark", 1311015, At(1311015, nil, STOP), talent = true },
    SWAP,
    -- For dungeons and raids.
    Pve({ "stop", nil, 2878, At(2878, POINT) }),
    Pve({ "hit", nil, 879, At(879, POINT, ATTACK) }),
    Pve({ "hit", nil, 24275, At(24275, POINT) }),
    Pve({ "team", "Might", 19740, At(19740, FRIEND) }),
    Pve({ "team", "Wisdom", 19742, At(19742, FRIEND) }),
    Pve({ "team", "Kings", 20217, At(20217, FRIEND) }),
    Pve({ "team", "Intervention", 19752, At(19752, OTHER) }),
    Raise(7328),
    MANA,
    RUNE,
}
