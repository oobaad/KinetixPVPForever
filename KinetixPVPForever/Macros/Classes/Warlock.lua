local _, ns = ...
local List = ns.MacroList
if not List.IsFor("WARLOCK") then return end

-- The macros of a warlock. What stands in them, and what a line of them may say, is told in MacroList.lua.

local FOCUS, POINT, FRIEND, EITHER, SELF, GROUND, STOP = List.FOCUS, List.POINT, List.FRIEND, List.EITHER, List.SELF,
    List.GROUND, List.STOP
local HELPED, HEEL, MANA, RUNE = List.HELPED, List.HEEL, List.MANA, List.RUNE
local At, Long, Rank, Pve = List.At, List.Long, List.Rank, List.Pve

List.WARLOCK = {
    { "stop", "Fear", 5782, At(5782, POINT) },
    { "stop", "Fear focus", 5782, At(5782, FOCUS) },
    { "stop", "Death Coil", 6789, At(6789, POINT, STOP) },
    { "stop", "Coil focus", 6789, At(6789, FOCUS, STOP), half = "pvp" },
    -- Not on the page: with nothing but its ability in it. It stood there once with /stopcasting, and is mended.
    { "stop", "Howl of Terror", 5484, At(5484), plain = true },
    { "stop", "Spell Lock", 19244, At(19244, FOCUS), knows = 691, from = 36, basic = true },
    { "stop", "Seduce", 6358, At(6358, FOCUS, HEEL), knows = 712, from = 26, basic = true },
    { "stop", "Banish", 710, At(710, POINT) },
    { "stop", "Banish focus", 710, At(710, FOCUS) },
    { "stop", "Tongues", 1714, At(1714, POINT) },
    { "stop", "Tongues focus", 1714, At(1714, FOCUS), half = "pvp" },
    { "stop", "Exhaustion", 18223, At(18223, POINT, "{?18288}/cast {18288}"), talent = true, extra = true },
    { "stop", "Rain of Fire 1", 5740, Rank(5740, GROUND), extra = true, half = "pvp" },
    { "hit", "Corruption", 172, At(172, POINT) },
    { "hit", "Bane of Agony", 980, At(980, POINT) },
    { "hit", "Amplify Agony", 18288, At(980, POINT, "/cast {18288}"), talent = true, extra = true },
    { "hit", "Siphon Life", 18265, At(18265, POINT), talent = true },
    { "hit", "Havoc focus", 1225228, At(1225228, FOCUS), talent = true },
    { "hit", "Shadowburn", 17877, At(17877, POINT), talent = true },
    { "hit", "Drain Life", 689, Long(689) },
    { "hit", "Drain Mana", 5138, Long(5138) },
    { "hit", "Rain of Fire", 5740, At(5740, GROUND) },
    { "hit", "Pet attack", 688, "/petattack [@mouseover,harm,nodead][]", still = true, basic = true },
    { "hit", "Pet back", 688, HEEL, still = true, basic = true },
    { "team", "Devour Magic", 19505, At(19505, EITHER), knows = 691 },
    { "team", "Soulstone", 693, "#showtooltip\n/use " .. FRIEND .. " {best:16896,16895,16893,16892,5232}", item = "best",
        basic = true },
    { "live", "Devour self", 19505, At(19505, SELF), knows = 691, extra = true },
    { "live", "Sacrifice", 7812, At(7812, nil, STOP), knows = 697, from = 16 },
    { "live", "Quick Voidwalker", 18708, At(697, nil, "/cast {18708}"), talent = true, extra = true },
    { "live", "Quick Felhunter", 18708, At(691, nil, "/cast {18708}"), talent = true, extra = true },
    { "live", "Shadow Ward", 6229, At(6229, nil, STOP), extra = true },
    -- For dungeons and raids.
    Pve({ "stop", nil, 1098, At(1098, POINT) }),
    Pve({ "hit", nil, 1120, Long(1120) }),
    Pve({ "hit", nil, 1949, Long(1949) }),
    Pve({ "team", nil, 755, Long(755) }),
    Pve({ "team", "Summon + say", 698, At(698, nil, nil, "{group} Summoning %t, please click the portal"), extra = true,
        basic = true }),
    Pve({ "team", "Soulstone + say", 693, "#showtooltip\n/use " .. HELPED .. " {best:16896,16895,16893,16892,5232}\n"
        .. "{group} Soulstone on %t", item = "best", extra = true }),
    MANA,
    RUNE,
}
