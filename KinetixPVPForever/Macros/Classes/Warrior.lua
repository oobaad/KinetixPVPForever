local _, ns = ...
local List = ns.MacroList
if not List.IsFor("WARRIOR") then return end

-- The macros of a warrior. What stands in them, and what a line of them may say, is told in MacroList.lua.

local FOCUS, POINT, ATTACK, REST, SWAP, BOP, RACE = List.FOCUS, List.POINT, List.ATTACK, List.REST, List.SWAP, List.BOP,
    List.RACE
local At, Plain, Pve = List.At, List.Plain, List.Pve

-- An ability in the stance it needs, taken first where he stands in another.
local STANCES = { 2457, 71, 2458 }
local function In(stance, id, attack, whom)
    return ("#showtooltip {%d}\n%s/cast [nostance:%d] {%d}\n/cast %s{%d}"):format(id, attack and attack .. "\n" or "",
        stance, STANCES[stance], whom and whom .. " " or "", id)
end
-- And one that wants a shield, which is put on first; stance: the line that takes the stance for it, if it needs one.
local ON = "/equipslot [noworn:{shields}] 16 {onehand}\n/equipslot [noworn:{shields}] 17 {shield}\n"
local function On(id, stance, before)
    return ("#showtooltip {%d}\n%s%s%s/cast {%d}"):format(id, before or "", ON, stance or "", id)
end
local GUARD = "/cast [nostance:2] {71}\n"

-- His interrupt: with a shield on the one for that, else the other, for which he goes to Berserker.
local function Kick(whom)
    local its = whom and "[@" .. whom .. ",harm,nodead"
    return (whom and "#showtooltip {6552}\n" or "#showtooltip [worn:{shields}] {72}; {6552}\n/stopcasting\n")
        .. "/cast [worn:{shields},stance:3] {71}; [noworn:{shields},nostance:3] {2458}\n"
        .. "/cast " .. (its and its .. ",worn:{shields}]" or "") .. "[worn:{shields}] {72}; "
        .. (its and its .. "][] " or "") .. "{6552}"
end

-- The stance for Charge: Battle, or Defensive too for who has the talent Vanguard. only: a word for when.
local function Run(only)
    return ("{?1310317}/cast [%sstance:3] {71}\n{!1310317}/cast [%snostance:1] {2457}\n"):format(only or "", only or "")
end

List.WARRIOR = {
    -- For dungeons and raids: what comes first there.
    Pve({ "hold", "Taunt", 355, In(2, 355, nil, POINT) }),
    Pve({ "hold", "Taunt focus", 355, In(2, 355, nil, FOCUS) }),
    Pve({ "hold", "Sunder mouseover", 7386, At(7386, POINT, ATTACK), extra = true }),
    Pve({ "hold", "Charge + Defense", 100, "#showtooltip [combat] {71}; {100}\n{attack}\n" .. Run("nocombat,")
        .. "/cast [nocombat] {100}; [nostance:2] {71}", knows = { 100, 71 }, extra = true }),
    { "reach", "Charge", 100, "#showtooltip {100}\n{attack}\n" .. Run() .. "/cast {100}" },
    { "reach", "Intercept", 20252, In(3, 20252, ATTACK) },
    { "reach", "Charge focus", 100, "#showtooltip {100}\n" .. Run() .. "/cast " .. FOCUS .. " {100}", half = "pvp" },
    { "reach", "Intercept focus", 20252, In(3, 20252, nil, FOCUS), half = "pvp" },
    { "reach", "Charge/Intercept", 100, "#showtooltip [combat] {20252}; {100}\n{attack}\n" .. Run("nocombat,")
        .. "/cast [combat,nostance:3] {2458}\n/cast [combat] {20252}; {100}", knows = { 100, 20252 }, extra = true },
    { "reach", "Charge + slow", 100, "#showtooltip [combat] {1715}; {100}\n{attack}\n" .. Run("nocombat,")
        .. "/cast [combat,stance:2] {2457}\n/cast [combat] {1715}; {100}", knows = { 100, 1715 }, extra = true,
            half = "pvp" },
    { "reach", "Intercept + slow", 20252, In(3, 20252, ATTACK) .. "\n/cast {1715}", extra = true, half = "pvp" },
    { "stop", "Kick", 6552, Kick(), In(3, 6552) },
    { "stop", "Kick focus", 6552, Kick("focus"), In(3, 6552, nil, FOCUS) },
    { "stop", "Kick mouseover", 6552, Kick("mouseover"), In(3, 6552, nil, POINT), extra = true },
    { "stop", "Shield Bash", 72, On(72, "/cast [stance:3] {71}\n"),
        "#showtooltip {72}\n/cast [stance:3] {71}\n/cast {72}" },
    { "stop", "Hamstring", 1715, At(1715, nil, "{attack}\n/cast [stance:2] {2457}") },
    { "stop", "Slow mouseover", 1715, At(1715, POINT, "{attack}\n/cast [stance:2] {2457}"), extra = true },
    { "stop", "Disarm", 676, In(2, 676) },
    { "stop", "Disarm focus", 676, In(2, 676, nil, FOCUS), half = "pvp" },
    { "stop", "Intimidate", 5246, At(5246, nil, REST) },
    { "stop", "Intimidate focus", 5246, At(5246, FOCUS, REST), half = "pvp" },
    { "stop", "Concussion Blow", 12809, At(12809, POINT), talent = true },
    { "stop", "Thunder Clap", 6343, At(6343, nil, "{attack}\n/cast [stance:3] {2457}"), pve = "hold" },
    { "stop", nil, "shoot", "#showtooltip {shoot}\n/cast " .. POINT .. " {shoot}", pve = "hold" },
    Plain(12294),
    { "hit", "MS mouseover", 12294, At(12294, POINT, ATTACK), talent = true, extra = true, half = "pvp" },
    Plain(23881),
    { "hit", "Shield Slam", 23922, On(23922, nil, "{attack}\n"), At(23922, nil, ATTACK), talent = true },
    { "hit", "Overpower", 7384, In(1, 7384, ATTACK) },
    { "hit", "Execute", 5308,
        At(5308, nil, "{attack}\n{?2458}/cast [stance:2] {2458}\n{!2458}/cast [stance:2] {2457}") },
    { "hit", "Whirlwind", 1680, In(3, 1680, ATTACK) },
    { "hit", "Spearing Strike", 1310222, In(1, 1310222, ATTACK), talent = true },
    { "hit", "Sweeping Strikes", 12292, In(1, 12292, ATTACK), talent = true },
    { "hit", "Sweep+Whirlwind", 1680, "#showtooltip {1680}\n{attack}\n/cast [stance:1] {12292}\n"
        .. "/cast [nostance:3] {2458}\n/cast {1680}", talent = true, knows = { 12292, 1680 }, extra = true },
    Plain(1464),
    Plain(78),
    Plain(845),
    Plain(7386),
    Plain(402927),
    Plain(1329555),
    { "hit", "Rend", 772, At(772, nil, "{attack}\n/cast [stance:3] {2457}") },
    { "hit", "Rend mouseover", 772, At(772, POINT, "{attack}\n/cast [stance:3] {2457}"), extra = true },
    { "hit", "Mocking Blow", 694, In(1, 694, ATTACK), pve = "hold" },
    { "hit", "Revenge", 6572, In(2, 6572, ATTACK) },
    { "hit", "Burst", { 12328, 2687 }, "{?12328}#showtooltip {12328}\n{!12328}#showtooltip {2687}\n/cast {2687}\n"
        .. RACE .. "{use}\n{?12328}/cast {12328}", extra = true },
    { "hit", "Recklessness", 1719, In(3, 1719) },
    { "hit", "Rage + Shout", 6673, At(6673, nil, "/cast {2687}"), knows = { 6673, 2687 }, extra = true },
    { "hit", "Cancel Heroic", 78, "/stopcasting", still = true },
    { "live", "Berserker Rage", 18499, In(3, 18499) },
    { "live", "Shield Wall", 871, On(871, GUARD), In(2, 871) },
    { "live", "Last Stand+Wall", 871, On(871, GUARD, "/cast {12975}\n"), talent = true, knows = { 12975, 871 },
        extra = true },
    { "live", "Last Stand+Stone", 12975, At(12975, nil, nil, "{stones}"), talent = true, extra = true },
    { "live", "Shield Block", 2565, On(2565, GUARD), In(2, 2565) },
    { "live", "Retaliation", 20230, In(1, 20230) },
    { "items", "Rage potion", 0, "#showtooltip {best:13442,5633,5631}\n{?2687}/cast {2687}\n"
        .. "/use {best:13442,5633,5631}", item = "best", from = 4 },
    { "other", "Battle Stance", 2457, "#showtooltip {2457}\n/cast {2457}\n/equip [worn:{shields}] {twohand}",
        extra = true },
    { "other", "Defensive Stance", 71, "#showtooltip {71}\n" .. ON .. "/cast {71}", extra = true },
    { "other", "Berserker Stance", 2458, "#showtooltip {2458}\n/cast {2458}\n/equip [worn:{shields}] {twohand}",
        extra = true },
    SWAP,
    BOP,
}
