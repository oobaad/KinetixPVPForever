local _, ns = ...

-- The macros of the page Macros: how they are written, and those that every class has. A class's own stand in a file of
-- their own (Classes), which leaves off at once for everybody else.
-- Of each there is, in this order: what it is for (W.GROUPS), its name, of sixteen letters at most, the ability whose
-- picture it has, and its text. What stands in braces is filled in there (MacroMaker.lua):
--   {1766}               an ability, by its number
--   {item:9030}          an item, by its number; {best:3928,1710}: the first of them he has with him, else the best for his
--                        level
--   {onehand}, {twohand}, {shield}, {shields}   his own weapons, and the game's word for shields
--   {bandage}, {use}, {insignia}, {mount}, {stones}   what he has of these
--   {group}              the command that speaks to his party or raid
--   {attack}, {auto}     the line /startattack, where the player has that on, and a hunter's, which has the bow go on
--   {n:5487}, {forms}    the number the game has a druid's form under, and the line that takes the one he is in anew
--   {rank:635:1}         the game's word for a rank
--   {?1766}, {!1766}     at the beginning of a line: it is there only for who has learned that ability, or has not
-- A text may have another one after it, for who has not got what the first one wants. In the place of the ability's number
-- may stand several, of which it is the first he has learned, or shoot: the one for the bow, gun, crossbow or throwing
-- weapon he wears. One with no name has its ability's. And then by name, where it is so:
--   talent   it is there only for who has learned its ability: a talent's, or one of a single race's
--   knows    what tells whether he can have it, where that is another ability, as a pet's, or are several; 0: all can
--   item     it has an item's picture, by its number or by one of those words; best: that of the one of several in its text
--   from     the level from which on that can be used
--   still    it keeps its picture, as the game has none to show for what it does: the ability's, or this one by its number
--   plain    it is nothing but its ability with /startattack (Plain, Shot)
--   extra    it does something else than its ability, or not all of it: it takes no ability's place on the bars
--            (MacroKeys.lua), nor does one for the focus; every other one does just that ability, only better
--   basic    it is on the page's short list, which has all that do just an ability, though it takes no ability's place; pvp
--            or pve: only on that of this half; false: on neither, though it does just an ability
--   half     it is under one of the window's tabs alone (Menu.lua): "pvp", against players, or "pve", for dungeons and raids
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

-- One that is nothing but its ability with /startattack: it is there only where the player has that on. Its name is the
-- ability's own, or a shorter one, as a macro's has room for sixteen letters.
local function Plain(id, name, group) return { group or "hit", name, id, At(id, nil, ATTACK), plain = true } end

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

------------------------------------------------------------------ those there are

-- By the class's word in the game, as far as they are for him; ALL: what every class has, after its own.
local List = {}
ns.MacroList = List
-- Whether a class is his. Where the game would not say yet, all of them are read.
local class = ns.Character.Class()
function List.IsFor(word) return class == word or class == nil end
-- What the classes' files write theirs with.
List.FOCUS, List.POINT, List.FRIEND, List.OTHER, List.EITHER, List.DEAD = FOCUS, POINT, FRIEND, OTHER, EITHER, DEAD
List.SELF, List.GROUND, List.STOP, List.ATTACK, List.REST, List.HELPED = SELF, GROUND, STOP, ATTACK, REST, HELPED
List.At, List.Long, List.Rank, List.Plain, List.SWAP, List.BOP = At, Long, Rank, Plain, SWAP, BOP
List.STOMP, List.RACE, List.HEEL, List.Pve, List.Tell, List.Tank = STOMP, RACE, HEEL, Pve, Tell, Tank
List.Raise, List.MANA, List.RUNE = Raise, MANA, RUNE

List.ALL = {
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
}
