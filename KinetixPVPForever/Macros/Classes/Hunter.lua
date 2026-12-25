local _, ns = ...
local List = ns.MacroList
if not List.IsFor("HUNTER") then return end

-- The macros of a hunter. What stands in them, and what a line of them may say, is told in MacroList.lua.

local FOCUS, POINT, GROUND, REST, BOP, RACE, HEEL = List.FOCUS, List.POINT, List.GROUND, List.REST, List.BOP, List.RACE,
    List.HEEL
local MANA = List.MANA
local At, Long, Rank, Plain, Pve = List.At, List.Long, List.Rank, List.Plain, List.Pve

-- A shot after which the bow goes on: it is there only where the player has /startattack on.
local function Shot(id) return { "hit", nil, id, At(id, nil, nil, "{auto}"), plain = true } end

List.HUNTER = {
    -- For dungeons and raids: what comes first there.
    Pve({ "hold", nil, 20736, At(20736, POINT) }),
    Pve({ "hold", "Growl on/off", 2649, "/petautocasttoggle {2649}", still = true, knows = 883, basic = true }),
    { "stop", "Concussive Shot", 5116, At(5116, POINT) },
    { "stop", "Concussive focus", 5116, At(5116, FOCUS), half = "pvp" },
    Plain(2974, nil, "stop"),
    { "stop", "Scatter Shot", 19503, At(19503, POINT, REST .. "\n" .. HEEL), talent = true },
    { "stop", "Scatter focus", 19503, At(19503, FOCUS, REST .. "\n" .. HEEL), talent = true },
    { "stop", "Freezing Trap", 1499, At(1499, nil, REST .. "\n" .. HEEL) },
    { "stop", "Scatter + Trap", 19503, "#showtooltip\n/stopattack\n" .. HEEL
        .. "\n/castsequence reset=8 {19503}, {1499}", talent = true, extra = true },
    { "stop", "Viper Sting", 3034, At(3034, POINT) },
    { "stop", "Viper focus", 3034, At(3034, FOCUS), half = "pvp" },
    { "stop", "Scare Beast", 1513, At(1513, POINT) },
    { "stop", "Scare focus", 1513, At(1513, FOCUS), half = "pvp" },
    { "stop", "Intimidation", 19577, At(19577, nil, "/petattack " .. POINT), talent = true },
    { "stop", "Flare", 1543, At(1543, GROUND), half = "pvp" },
    { "hit", "Auto Shot", 75, "#showtooltip {75}\n/targetenemyplayer [noexists][help]\n/cast !{75}", half = "pvp" },
    Shot(19434),
    Shot(2643),
    Shot(3044),
    Shot(1978),
    { "hit", "Arcane Shot 1", 3044, Rank(3044, POINT), extra = true, half = "pvp" },
    Plain(2973),
    Plain(1495),
    Plain(19306),
    Plain(1317257),
    { "hit", "Melee", 2973, "#showtooltip {1495}\n{attack}\n/cast {2973}\n{?19306}/cast {19306}\n/cast {1495}",
        knows = { 2973, 1495 }, extra = true },
    { "hit", "Burst", 3045, At(3045, nil, RACE .. "{use}\n{?19574}/cast {19574}"), extra = true },
    { "hit", "Bestial Wrath", 19574, At(19574, nil, "/petattack"), talent = true },
    { "hit", "Hunter's Mark", 1130, At(1130, POINT) },
    { "hit", "Volley", 1510, Long(1510, GROUND) },
    { "hit", "Pet attack", 2649, "/petattack " .. POINT, still = true, knows = 883, basic = true },
    { "hit", "Pet dash", 23100, "#showtooltip {23100}\n/petattack " .. POINT .. "\n/cast {23100}\n/cast {23146}",
        knows = 883, from = 30, extra = true },
    { "hit", "Pet back", 2649, HEEL, still = true, knows = 883, basic = true },
    { "live", "Pet guard", 2649, "/petstay\n/petdefensive", still = true, knows = 883 },
    { "live", "Mend Pet", 136, "#showtooltip [@pet,dead] {982}; [nopet] {883}; {136}\n"
        .. "/cast [@pet,dead] {982}; [nopet] {883}; {136}", extra = true, basic = true },
    { "live", "Feign Death", 5384, "#showtooltip {5384}\n" .. HEEL
        .. "\n/stopattack\n/stopcasting\n/cast [combat] {5384}" },
    { "live", "Deter + Monkey", 19263, At(19263, nil, nil, "/cast !{13163}"), talent = true, extra = true },
    { "live", "Cheetah/Hawk", 5118, "#showtooltip [combat] {13165}; {5118}\n/cast [combat] !{13165}; !{5118}",
        extra = true },
    { "other", "Eagle Eye", 6197, Long(6197, GROUND) },
    { "other", "Call/Dismiss", 883, "#showtooltip [pet] {2641}; {883}\n/cast [pet] {2641}; {883}", extra = true },
    BOP,
    -- For dungeons and raids.
    Pve({ "hit", "Auto Shot on", 75, "#showtooltip {75}\n/cast !{75}" }),
    Pve({ "hit", "Tranq Shot", 19801, At(19801, POINT) }),
    MANA,
}
