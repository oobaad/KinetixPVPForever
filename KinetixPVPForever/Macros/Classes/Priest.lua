local _, ns = ...
local List = ns.MacroList
if not List.IsFor("PRIEST") then return end

-- The macros of a priest. What stands in them, and what a line of them may say, is told in MacroList.lua.

local FOCUS, POINT, FRIEND, EITHER, SELF, STOP, MANA = List.FOCUS, List.POINT, List.FRIEND, List.EITHER, List.SELF,
    List.STOP, List.MANA
local RUNE = List.RUNE
local At, Long, Pve, Tell, Tank, Raise = List.At, List.Long, List.Pve, List.Tell, List.Tank, List.Raise

List.PRIEST = {
    -- For dungeons and raids: what comes first there.
    Pve({ "hold", nil, 586, At(586, nil, STOP) }),
    Tank(2060),
    { "stop", "Silence", 15487, At(15487, POINT, STOP), talent = true },
    { "stop", "Silence focus", 15487, At(15487, FOCUS, STOP), talent = true },
    { "stop", "Psychic Scream", 8122, At(8122, nil, STOP) },
    { "stop", "Mana Burn", 8129, At(8129, POINT) },
    { "stop", "Mana Burn focus", 8129, At(8129, FOCUS), half = "pvp" },
    { "stop", "MC focus", 605, At(605, FOCUS) },
    { "hit", "Shadow W: Death", 1309595, At(1309595, POINT) },
    { "hit", "Shadow W: Pain", 589, At(589, POINT) },
    { "hit", "Mind Flay", 15407, Long(15407), talent = true },
    { "hit", "Free Plague", 14751, At(2944, nil, "/stopcasting\n/cast {14751}"), talent = true,
        knows = { 14751, 2944 }, extra = true },
    { "team", "Dispel", 527, At(527, EITHER) },
    { "team", "Shield", 17, At(17, FRIEND) },
    { "team", "Flash Heal", 2061, At(2061, FRIEND) },
    { "team", "Renew", 139, At(139, FRIEND) },
    { "team", "Greater Heal", 2060, At(2060, FRIEND) },
    { "team", "Free Heal", 14751, At(2060, FRIEND, "/cast {14751}"), talent = true, knows = { 14751, 2060 },
        extra = true },
    { "team", "Penance", 402174, Long(402174, EITHER), talent = true },
    { "team", "Mending", 401859, At(401859, FRIEND), talent = true },
    { "team", "Power Infusion", 10060, At(10060, FRIEND), talent = true },
    { "team", "Fear Ward", 6346, At(6346, FRIEND, STOP) },
    { "team", "Abolish Disease", 552, At(552, FRIEND) },
    { "live", "Shield self", 17, At(17, SELF, STOP), extra = true },
    { "live", "Dispel self", 527, At(527, SELF), extra = true },
    { "live", "Death vs Sheep", 1309595, "#showtooltip {1309595}\n/cancelaura {17}\n/stopcasting\n"
        .. "/cast {1309595}({rank:1309595:1})", extra = true, half = "pvp" },
    { "live", "Desperate Prayer", 13908, At(13908, nil, STOP) },
    { "live", "Shadow to heal", 2061, At(2061, FRIEND, "/cancelform"), knows = 15473, talent = true, extra = true },
    { "live", "Shadowform", 15473, At(15473, "[noform]"), talent = true },
    -- For dungeons and raids.
    Pve({ "stop", "Shackle", 9484, At(9484, POINT) }),
    Pve({ "stop", "Shackle focus", 9484, At(9484, FOCUS) }),
    Pve({ "team", nil, 1277462, At(1277462, FRIEND), talent = true }),
    Tell(10060, "Infusion + say", "Power Infusion on %t"),
    Pve({ "team", "Fortitude", 1243, At(1243, FRIEND), basic = false }),
    Raise(2006),
    MANA,
    RUNE,
}
