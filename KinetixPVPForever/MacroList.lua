local _, ns = ...

-- The macros of the page Macros, by the class's word in the game: what each is for (W.GROUPS), its name, of sixteen letters
-- at most, the ability whose picture it has, and its text. What stands in braces is filled in there: an ability by its
-- number, an item (item:number), the first he has with him of several, else the best for his level (best:number,number), and
-- the words of MacroMake.lua, {group} among them, which speaks to his party or raid:
-- the player's own weapons, the game's word for shields, the bandage he has. {attack} is the line /startattack, where the
-- player has that on, {auto} a hunter's, which has the bow go on. {n:number} is the number the game has a druid's form
-- under, {forms} the line that takes the one he is in anew, {rank:number:1} its word for a rank. A line that begins with
-- {?number} is there only for who has learned that ability, with {!number} only for who has not. A text may have another one
-- after it, for who has not got what the first one wants. In the place of the ability's number may stand several, of
-- which it is the first he has learned, or shoot: the one for the bow, gun, crossbow or throwing weapon he wears. One
-- with no name has its ability's.
--   talent   it is there only for who has learned its ability: a talent's, or one of a single race's
--   knows    what tells whether he can have it, where that is another ability, as a pet's, or are several; 0: all can
--   item     it has an item's picture, by its number or by one of those words; best: that of the one of several in its text
--   from     the level from which on that can be used
--   still    it keeps its picture, as the game has none to show for what it does: the ability's, or this one by its number
--   plain    it is nothing but its ability with /startattack (Plain, Shot)
--   extra    it does something else than its ability, or not all of it: it takes no ability's place on the bars (Swap.lua),
--            nor does one for the focus; every other one does just that ability, only better
--   basic    it is on the page's short list, which has all that do just an ability, though it takes no ability's place; pvp
--            or pve: only on that of this half; false: on neither, though it does just an ability
--   half     it is in one half of the window alone (Tabs.lua): "pvp", against players, or "pve", for dungeons and raids
--   pve      what it is for there, where that is something else
-- None of them asks for Shift, Ctrl or Alt: the key it is on may have one of them in it, and Forever uses Shift and Alt for
-- casting on the focus and on himself. And one that changes the stance or the form first does its ability at the next press,
-- as Forever does not do both at one. Nor does any stop a cast of his own (/stopcasting) but to interrupt somebody, to get
-- away or to stay alive, and those that say they are for that (extra): an ability with a cast of its own never has it, as it
-- would begin anew each time the key is pressed.

-- Whom it is for: the one kept in focus, else the target; the one under the pointer, else the target; a friend under the
-- pointer, else the one targeted, else himself; a friend, never himself; friend or enemy, else himself; on the ground.
local FOCUS, POINT = "[@focus,harm,nodead][]", "[@mouseover,harm,nodead][]"
local FRIEND, OTHER = "[@mouseover,help,nodead][help,nodead][@player]", "[@mouseover,help,nodead][help,nodead]"
local EITHER = "[@mouseover,exists,nodead][exists,nodead][@player]"
local DEAD, SELF, GROUND = "[@mouseover,help,dead][help,dead]", "[@player]", "[@cursor]"
local STOP, ATTACK, REST = "/stopcasting", "{attack}", "/stopattack"
-- In dungeons and raids: the tank, whom a healer keeps in focus; else the one his target is hitting; else the friend
-- targeted.
local TANK = "[@focus,help,nodead][@targettarget,help,nodead][help,nodead]"
local HELPED = "[help,nodead]"

-- An ability with a word of whom it is for; before: what is done first, after: what is done then.
local function At(id, whom, before, after)
    return ("#showtooltip {%d}\n%s/cast %s{%d}%s"):format(id, before and before .. "\n" or "", whom and whom .. " " or "",
        id, after and "\n" .. after or "")
end

-- One that is cast for a while: pressed again it is not begun anew.
local function Long(id, whom)
    local only = (whom or "[]"):gsub("%[", "[nochanneling:{" .. id .. "},"):gsub(",%]", "]")
    return At(id, only)
end

-- An ability by one of its lower ranks, which costs less and is cast faster.
local function Rank(id, whom) return At(id, whom) .. "({rank:" .. id .. ":1})" end

-- One that is nothing but its ability with /startattack, and a shot after which the bow goes on: they are there only where
-- the player has that on. Its name is the ability's own, or a shorter one, as a macro's has room for sixteen letters.
local function Plain(id, name, group) return { group or "hit", name, id, At(id, nil, ATTACK), plain = true } end
local function Shot(id) return { "hit", nil, id, At(id, nil, nil, "{auto}"), plain = true } end

-- A warrior's ability in the stance it needs, taken first where he stands in another.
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

-- The picture of what it takes next; or of the shield alone, where the names are too long for that.
local TAKE = "\n/stopcasting\n/equipslot [noworn:{shields}] 16 {onehand}; 16 {twohand}\n"
    .. "/equipslot [noworn:{shields}] 17 {shield}"
local SWAP = { "other", "Shield swap", 0, "#showtooltip [noworn:{shields}] {shield}; {twohand}" .. TAKE,
    "#showtooltip {shield}" .. TAKE, item = "shield", basic = true }
local BOP = { "other", "Cancel BoP", 1022, "/cancelaura {1022}\n/startattack", still = true, knows = 0 }
-- Who changes his form has to leave it for this one; the others have it among those of every class.
local STOMP = { "stop", nil, 20549, At(20549, nil, "/cancelform"), talent = true }
-- What belongs to his race and is for an attack; none of it has a pause of its own. Eureka! has a number for each class, and
-- one name. Of these there is one for each race: with the trinket that is not the one that frees him.
local RACE = "{?20572}/cast {20572}\n{?20554}/cast {20554}\n{?1259799}/cast {1259799}\n{?1259812}/cast {1259812}\n"
local function Race(id)
    return { "hit", "Racial + trinket", id, At(id, nil, "{attack}\n{use}"), talent = true, extra = true }
end
-- And what gets him out of something or keeps him alive: at once, whatever he is casting.
local function Free(id, name)
    return { "live", name, id, At(id, nil, STOP), talent = true, extra = true, basic = true }
end
-- A pet called back, so that it does not wake whom he has put out. It is not told to stay passive: that would last.
local HEEL = "/petfollow"
-- What heals, the best first.
local POTIONS = "{best:17348,13446,17349,3928,18839,1710,929,858,118}"

-- One that is on the short list against players alone.
local function Seldom(its)
    its.basic = "pvp"
    return its
end
-- What only dungeons and raids have a use for. What is said to the group names the one targeted: so these are cast on nobody
-- else.
local function Pve(its)
    its.half = "pve"
    return its
end
local function Tell(id, name, words)
    return Pve({ "team", name, id, At(id, HELPED, nil, "{group} " .. words), extra = true })
end
local function Tank(id, before)
    return Pve({ "team", "Heal the tank", id, At(id, TANK, before), extra = true, basic = "pve" })
end
-- One that brings back who has died: the one under the pointer, else the one targeted.
local function Raise(id, name, before) return Pve({ "team", name, id, At(id, DEAD, before) }) end
-- A potion and a rune for who casts with mana.
local MANA = Pve({ "items", "Mana potion", 0, "#showtooltip\n/use {best:13444,13443,6149,3827,3385,2455}", item = "best",
    basic = true })
local RUNE = Pve({ "items", "Mana rune", 0, "#showtooltip\n/use {best:20520,12662}", item = "best", from = 45 })

ns.MacroList = {
    WARRIOR = {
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
    },
    ROGUE = {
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
    },
    MAGE = {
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
    },
    WARLOCK = {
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
    },
    HUNTER = {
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
    },
    PRIEST = {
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
    },
    DRUID = {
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
    },
    PALADIN = {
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
    },
    SHAMAN = {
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
    },
    -- What every class has, after its own.
    ALL = {
        { "live", "Insignia", 0, "#showtooltip\n/use {insignia}", item = "insignia", basic = true, half = "pvp" },
        { "live", "Bandage self", 0, "#showtooltip\n/use [@player] {bandage}", item = "bandage", basic = true },
        -- What belongs to a race: for an attack, then what frees him of something, and what keeps him alive.
        Plain(20549, nil, "stop"),
        Race(20572),
        Race(20554),
        Race(1259799),
        Race(1259812),
        Free(7744, "Will of Forsaken"),
        Free(20594),
        Free(1259718),
        Free(20589),
        Free(1299026),
        Free(1259416),
        { "live", nil, 20580, At(20580, nil, REST), talent = true, extra = true, basic = true },
        { "live", "Rapid Regen", 1260270, Long(1260270), talent = true, extra = true, basic = true },
        { "aim", nil, 20600, At(20600, nil, nil, "/targetenemyplayer"), talent = true, extra = true, half = "pvp" },
        { "other", nil, 20577, Long(20577), talent = true, extra = true },
        { "items", "Healthstone", 0, "#showtooltip\n{stones}", item = 9421, basic = true },
        { "items", "Healing potion", 0, "#showtooltip\n/use " .. POTIONS, item = "best", basic = true },
        { "items", "Stone + potion", 0, "#showtooltip\n{stones}\n/use " .. POTIONS, item = "best" },
        { "items", "Free Action", 0, "#showtooltip\n/use {item:5634}", item = 5634, from = 20 },
        { "items", "Living Action", 0, "#showtooltip\n/use {item:20008}", item = 20008, from = 47, half = "pvp" },
        { "items", "Invulnerability", 0, "#showtooltip\n/use {item:3387}", item = 3387, from = 45 },
        { "items", "Restorative", 0, "#showtooltip\n/use {item:9030}", item = 9030, from = 42 },
        { "items", "Swiftness", 0, "#showtooltip\n/use {item:2459}", item = 2459, from = 5, half = "pvp" },
        { "items", "Grenade", 0, "#showtooltip\n/use [@cursor] {best:15993,4390}", item = "best" },
        { "items", "Sapper Charge", 0, "#showtooltip\n/use {item:10646}", item = 10646 },
        { "items", "Net-o-Matic", 0, "#showtooltip\n/use {item:10720}", item = 10720, half = "pvp" },
        { "items", "Top trinket", 0, "#showtooltip 13\n/use 13", item = "trinket1" },
        { "items", "Bottom trinket", 0, "#showtooltip 14\n/use 14", item = "trinket2" },
        { "aim", "Nearest player", 0, "/targetenemyplayer", still = 132212, basic = true, half = "pvp" },
        { "aim", "Set focus", 0, "/focus [@mouseover,harm,nodead][]", still = 132177 },
        { "aim", "Clear focus", 0, "/clearfocus", still = 132331 },
        { "aim", "Assist", 0, "/assist [@mouseover,help,nodead][]", still = 132161 },
        Pve({ "aim", "Focus the tank", 0, "/focus " .. OTHER, still = 132341, basic = true }),
        { "aim", "Assist focus", 0, "/assist focus", still = 132172, basic = "pve" },
        { "aim", "Skull mark", 0, "/tm [@mouseover,exists,nodead][] !8", still = 133730, pve = "lead" },
        { "other", "Mount", 0, "#showtooltip {mount}\n{?783}/cancelform\n{?2645}/cancelform\n/cast [nomounted] {mount}\n"
            .. "/dismount [mounted]", item = "mount", basic = true },
        { "other", "Drop the flag", 23335, "/cancelaura {23335}\n/cancelaura {23333}", still = true, knows = 0,
            half = "pvp" },
        -- For dungeons and raids.
        Pve({ "team", "Bandage friend", 0, "#showtooltip\n/use " .. OTHER .. " {bandage}", item = "bandage" }),
        Pve({ "aim", "Nearest enemy", 0, "/targetenemy [noexists][help][dead]\n{attack}", still = 132212 }),
        Pve({ "lead", "Cross mark", 0, "/tm [@mouseover,exists,nodead][] !7", still = 136190 }),
        Pve({ "lead", "Moon mark", 0, "/tm [@mouseover,exists,nodead][] !5", still = 135900 }),
        Pve({ "lead", "Clear mark", 0, "/tm [@mouseover,exists,nodead][] 0", still = 135768 }),
        Pve({ "lead", "Ready check", 0, "/readycheck", still = 134227 }),
        Pve({ "lead", "Pull timer", 0, "/countdown 10", still = 134376 }),
        Pve({ "lead", "Stop pull timer", 0, "/countdown 0", still = 134377 }),
    },
}
