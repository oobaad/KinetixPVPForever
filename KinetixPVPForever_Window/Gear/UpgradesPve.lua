local _, ns = ...
if not ns.NAME then return end

-- The way up in the half for dungeons and raids: which pieces there are for him, of all that Upgrades.lua and
-- DungeonDrops.lua know a place for, and what a point of what they give is worth there. That goes by what he plays: who
-- keeps a boss on him lives by stamina, armor and defense, who does damage by what makes him hit harder, who heals by
-- healing and mana; and by no more health than comes with it. What he plays he picks on the page Gear; until he has, his
-- gear tells it.

local UpgradesPve = {}
ns.UpgradesPve = UpgradesPve
local Game, Character, Roles, ReputationGear, Dungeons, Upgrades = ns.Game, ns.Character, ns.Roles, ns.ReputationGear,
    ns.Dungeons, ns.Upgrades

------------------------------------------------------------------ what a piece is worth

-- What a point is worth, as in Upgrades.lua by the middle of the game's word for it. Of who does damage one of attack
-- power or spell power is 1, of who keeps the boss on him one of stamina 2, of who heals one of healing 0.6.
local ARMOR = "RESISTANCE0_NAME"
local function With(points, more)
    local all = {}
    for word, many in pairs(points) do all[word] = many end
    for word, many in pairs(more) do all[word] = many end
    return all
end
local TANK = { STAMINA = 2, STRENGTH = 0.9, AGILITY = 1.1, DEFENSE_SKILL_RATING = 2.4, DODGE_RATING = 1.3,
    PARRY_RATING = 1.1, BLOCK_RATING = 0.5, BLOCK_VALUE = 0.6, HIT_RATING = 1, EXPERTISE_RATING = 1.1, CRIT_RATING = 0.5,
    HASTE_RATING = 0.3,
    ATTACK_POWER = 0.35, HEALTH_REGENERATION = 0.3, HEALTH_REGEN = 0.3, EXTRA_ARMOR = 0.08, [ARMOR] = 0.08 }
local HOLY = With(TANK, { STRENGTH = 0.7, SPELL_POWER = 0.4, SPELL_DAMAGE_DONE = 0.4, INTELLECT = 0.3 })
local BEAR = With(TANK, { STAMINA = 2.4, STRENGTH = 1, AGILITY = 1.7, DEFENSE_SKILL_RATING = 1.9, DODGE_RATING = 1.4,
    PARRY_RATING = 0, BLOCK_RATING = 0, BLOCK_VALUE = 0, ATTACK_POWER = 0.4, FERAL_ATTACK_POWER = 0.4, CRIT_RATING = 0.7,
    EXTRA_ARMOR = 0.3, [ARMOR] = 0.3 })
local STRONG = { STRENGTH = 2, AGILITY = 1.3, STAMINA = 0.3, ATTACK_POWER = 1, CRIT_RATING = 2, HIT_RATING = 2.3,
    HASTE_RATING = 1.8, EXPERTISE_RATING = 2, EXTRA_ARMOR = 0.005, [ARMOR] = 0.005 }
local RIGHTEOUS = With(STRONG, { SPELL_POWER = 0.35, SPELL_DAMAGE_DONE = 0.35, INTELLECT = 0.2 })
local STORMS = With(STRONG, { SPELL_POWER = 0.35, SPELL_DAMAGE_DONE = 0.35, INTELLECT = 0.3, MANA_REGENERATION = 0.5 })
local QUICK = With(STRONG, { STRENGTH = 1, AGILITY = 2.1 })
local CLAWS = With(STRONG, { AGILITY = 2, HIT_RATING = 2, HASTE_RATING = 1, EXPERTISE_RATING = 1.8, FERAL_ATTACK_POWER = 1 })
local AIMS = With(STRONG, { STRENGTH = 0.2, AGILITY = 2.2, RANGED_ATTACK_POWER = 1, INTELLECT = 0.3, HASTE_RATING = 1.2,
    EXPERTISE_RATING = 0.1, MANA_REGENERATION = 0.8 })
local CASTS = { SPELL_POWER = 1, SPELL_DAMAGE_DONE = 1, INTELLECT = 0.35, SPIRIT = 0.15, STAMINA = 0.15, CRIT_RATING = 0.65,
    HIT_RATING = 1.2, HASTE_RATING = 0.85, SPELL_PENETRATION = 0.2, MANA_REGENERATION = 1.2, EXTRA_ARMOR = 0.005,
    [ARMOR] = 0.005 }
local HEALS = { SPELL_HEALING_DONE = 0.6, SPELL_POWER = 0.6, SPELL_DAMAGE_DONE = 0.03, INTELLECT = 0.6, SPIRIT = 0.5,
    STAMINA = 0.2, CRIT_RATING = 0.4, HASTE_RATING = 0.4, MANA_REGENERATION = 2.2, EXTRA_ARMOR = 0.005, [ARMOR] = 0.005 }

-- A point of a weapon's damage a second, by the hand it is for: as in Upgrades.lua, but of who keeps the boss on him less.
local BLADES, SHOTS, STAVES = { twohand = 14, onehand = 10, offhand = 5 }, { ranged = 14 }, { twohand = 1, onehand = 1 }
local GUARDS = { twohand = 5, onehand = 5 }

-- The trinkets whose figures do not tell all they do, by what one plays. INSIGNIA: what frees one from a stun is worth next
-- to nothing in here.
local INSIGNIA = 1
local TRINKETS = {
    tanks = { [11810] = 55, [13966] = 55, [18370] = 60, [18406] = 55, [278208] = 60, [19287] = 40, [22321] = 20,
        [20130] = 30, [280060] = 30, [10455] = 20, [18537] = 15, [15867] = 12, [15873] = 12, [17774] = 15, [19024] = 45,
        [20071] = 25, [20072] = 25, [272437] = 30, [272440] = 45 },
    fights = { [11815] = 52, [13965] = 50, [278939] = 48, [280065] = 42, [20130] = 45, [19289] = 40, [272437] = 38,
        [18537] = 36, [22321] = 30, [13209] = 30, [13213] = 26, [280060] = 25, [14022] = 25, [14023] = 25, [13515] = 20,
        [13382] = 20, [280074] = 14, [19287] = 15, [19024] = 15, [10455] = 8, [13171] = 8 },
    casts = { [272438] = 42, [278304] = 40, [22268] = 36, [278990] = 30, [11832] = 28, [13968] = 26, [17064] = 25,
        [19288] = 25, [19812] = 22, [18467] = 22, [18471] = 22, [276744] = 20, [12930] = 18, [18354] = 12, [13382] = 12,
        [19290] = 12, [13515] = 10, [13171] = 6 },
    heals = { [19288] = 55, [17064] = 42, [272439] = 36, [11819] = 34, [11832] = 34, [18371] = 30, [22268] = 22,
        [20503] = 18, [18472] = 14, [18469] = 12, [18470] = 12, [18471] = 11, [272438] = 14, [12930] = 10 },
}

-- And the relics, by who gains by them: whose is not named has nothing of it.
local RELICS = { [22400] = { Healer = 1 }, [272436] = { Healer = 2 }, [279248] = { Healer = 3 },
    [22401] = { Tank = 1, Damage = 1 }, [23201] = { Tank = 2, Damage = 2 }, [272434] = { Tank = 3, Damage = 3 },
    [272435] = { Tank = 4, Damage = 4 }, [279247] = { Tank = 5 },
    [22398] = { Healer = 1 }, [272429] = { Healer = 2 }, [279250] = { Healer = 3 }, [272430] = { Balance = 1 },
    [22397] = { Cat = 1 }, [272428] = { Tank = 1 }, [23198] = { Tank = 2 }, [279251] = { Tank = 3 }, [272427] = {},
    [22345] = { Healer = 1 }, [23200] = { Healer = 2 }, [272431] = { Healer = 3 }, [279249] = { Healer = 4 },
    [272433] = { Enhancement = 1, Elemental = 2 }, [22395] = { Enhancement = 2, Elemental = 1 },
    [272432] = { Elemental = 3 } }

------------------------------------------------------------------ what one can play

-- Of each class what it can play in there, in the order the page has it: what its figures are worth, its weapons', which of
-- the trinkets; the kinds of armor beside its best that suit it, down to the one given; guards: he keeps the boss on him;
-- fights: by weapons; mana: his guarding lives by it too. The first is his whose gear tells nothing.
local function Schools(more) return With(CASTS, more) end
local SPECS = {
    WARRIOR = { { "Damage", STRONG, BLADES, "fights", fights = true, light = 2 },
        { "Tank", TANK, GUARDS, "tanks", fights = true, guards = true } },
    PALADIN = { { "Damage", RIGHTEOUS, BLADES, "fights", fights = true, light = 2 },
        { "Tank", HOLY, GUARDS, "tanks", fights = true, guards = true, mana = true },
        { "Healer", With(HEALS, { SPIRIT = 0.1, CRIT_RATING = 0.6 }), STAVES, "heals", light = 1 } },
    HUNTER = { { "Damage", AIMS, SHOTS, "fights", fights = true, light = 2 } },
    ROGUE = { { "Damage", QUICK, BLADES, "fights", fights = true } },
    PRIEST = { { "Healer", HEALS, STAVES, "heals" },
        { "Shadow", Schools({ SPIRIT = 0.25, SHADOW_DAMAGE_DONE = 1 }), STAVES, "casts" } },
    SHAMAN = { { "Healer", With(HEALS, { SPIRIT = 0.2 }), STAVES, "heals", light = 1 },
        { "Enhancement", STORMS, BLADES, "fights", fights = true, light = 2 },
        { "Elemental", Schools({ NATURE_DAMAGE_DONE = 0.8, FIRE_DAMAGE_DONE = 0.3, FROST_DAMAGE_DONE = 0.2 }), STAVES,
            "casts", light = 1 } },
    MAGE = { { "Damage", Schools({ FIRE_DAMAGE_DONE = 0.6, FROST_DAMAGE_DONE = 0.6, ARCANE_DAMAGE_DONE = 0.5 }), STAVES,
        "casts" } },
    WARLOCK = { { "Damage", Schools({ SHADOW_DAMAGE_DONE = 0.9, FIRE_DAMAGE_DONE = 0.4 }), STAVES, "casts" } },
    DRUID = { { "Healer", HEALS, STAVES, "heals", light = 1 }, { "Tank", BEAR, {}, "tanks", fights = true, guards = true },
        { "Cat", CLAWS, {}, "fights", fights = true },
        { "Balance", Schools({ ARCANE_DAMAGE_DONE = 0.5, NATURE_DAMAGE_DONE = 0.5 }), STAVES, "casts", light = 1 } },
}

-- One of them as Upgrades.lua takes it: what is worth what, by his class and what he plays.
local families = {}
local function Family(class, spec)
    local kept = families[class .. spec.key]
    if kept then return kept end
    local relics = {}
    for id, by in pairs(RELICS) do relics[id] = by[spec.key] or 0 end
    kept = { points = spec[2], hands = spec[3], trinkets = TRINKETS[spec[4]], relics = relics, fights = spec.fights,
        guards = spec.guards, mana = spec.mana, light = spec.light, key = spec.key, pve = true, class = class,
        always = setmetatable({}, { __index = function(_, id) return Upgrades.Frees(id) and INSIGNIA or nil end }) }
    families[class .. spec.key] = kept
    return kept
end

local ORDER = { "Tank", "Healer", "Damage", "Shadow", "Enhancement", "Elemental", "Cat", "Balance" }
for _, list in pairs(SPECS) do
    for _, spec in ipairs(list) do spec.key = spec[1] end
end

-- What one of his class can play, by the words this file has for it, in the page's order; one alone is none to pick.
function UpgradesPve.Roles(class)
    local list = {}
    for _, key in ipairs(ORDER) do
        for _, spec in ipairs(SPECS[class] or ns.EMPTY) do
            if spec.key == key then list[#list + 1] = key end
        end
    end
    return list
end

-- What his gear tells of what he plays: how many of the pieces he wears have something that is there for one of them more
-- than for the others, and how much that says. Spell power is there for who heals and who casts; healing for the one, and
-- the damage of spells alone for the other.
local TELLS = { DEFENSE_SKILL_RATING = "guards", DODGE_RATING = "guards", PARRY_RATING = "guards", BLOCK_RATING = "guards",
    BLOCK_VALUE = "guards", SPELL_HEALING_DONE = "heals", MANA_REGENERATION = "heals", SPELL_DAMAGE_DONE = "casts",
    SHADOW_DAMAGE_DONE = "casts", NATURE_DAMAGE_DONE = "casts", FIRE_DAMAGE_DONE = "casts", FROST_DAMAGE_DONE = "casts",
    ARCANE_DAMAGE_DONE = "casts", SPELL_POWER = "spells", INTELLECT = "spells", STRENGTH = "fights", AGILITY = "fights",
    ATTACK_POWER = "fights" }
local WEIGHT = { guards = 2, heals = 1, casts = 1, spells = 0.6, fights = 1 }
local read, worn_
local function Told(class)
    local worn, counts = {}, {}
    for slot = 1, 18 do worn[slot] = Character.Worn(slot) or 0 end
    local words = class .. table.concat(worn, " ")
    if words == worn_ then return read end
    for slot = 1, 18 do
        local has = {}
        for word in pairs(worn[slot] > 0 and Character.Gives(worn[slot], slot) or ns.EMPTY) do
            local what = TELLS[type(word) == "string" and word:match("^ITEM_MOD_(.+)_SHORT$") or ""]
            if what then has[what] = true end
        end
        for what in pairs(has) do counts[what] = (counts[what] or 0) + WEIGHT[what] end
    end
    for _, what in ipairs({ "heals", "casts" }) do counts[what] = (counts[what] or 0) + (counts.spells or 0) end
    worn_, read = words, nil
    local most = 0
    for _, spec in ipairs(SPECS[class]) do
        local what = spec.guards and "guards" or spec[4]
        if (counts[what] or 0) > most then read, most = spec.key, counts[what] end
    end
    return read
end

-- What he plays in there: what he picked; else what he says on the page Groups, where that is one thing alone; else what
-- his gear tells.
local LETTER = { Tank = "T", Healer = "H" }
function UpgradesPve.Role()
    local class = Character.Class()
    local list = SPECS[class]
    if not list then return nil end
    for _, spec in ipairs(list) do
        if spec.key == ns.char.role then return spec.key end
    end
    local plays, said = Roles.Mine()
    if said and #plays == 1 then
        local only
        for _, spec in ipairs(list) do
            if (LETTER[spec.key] or "D") == plays then only = only == nil and spec.key or false end
        end
        if only then return only end
    end
    return Told(class) or list[1].key
end
function UpgradesPve.Family()
    local class, role = Character.Class(), UpgradesPve.Role()
    for _, spec in ipairs(role and SPECS[class] or ns.EMPTY) do
        if spec.key == role then return Family(class, spec) end
    end
end

------------------------------------------------------------------ which there are for him

-- Whether a piece is for one like him, by what the game tells of every piece at once: whose class can wear or hold it, and
-- suits what he plays. at: the level it is for: before he learns the heaviest kind of armor the next one is his best.
local ARMORS = { WARRIOR = 4, PALADIN = 4, HUNTER = 3, SHAMAN = 3, ROGUE = 2, DRUID = 2, PRIEST = 1, MAGE = 1, WARLOCK = 1 }
local LEARNT, RELIC = 40, { PALADIN = 7, DRUID = 8, SHAMAN = 9 }
local BODY = { head = true, shoulders = true, chest = true, wrist = true, hands = true, waist = true, legs = true,
    feet = true }
local only                                          -- [a piece's number] = the classes that alone can have it
local function Fits(id, family, at)
    if not only then
        only = {}
        for _, line in ipairs(ns.DungeonDrops.ONLY) do
            for number in line[2]:gmatch("%d+") do only[tonumber(number)] = line[1] end
        end
    end
    local class, kind, sort = family.class, Character.Place(id), Character.Sort(id)
    if not kind or only[id] and not only[id]:find(class, 1, true) then return false end
    if BODY[kind] then
        local best = ARMORS[class]
        if at < LEARNT and best > 2 then best = best - 1 end
        return sort ~= nil and sort <= best and sort >= math.min(best, family.light or best)
    end
    if kind == "relic" then return sort == RELIC[class] and (family.relics[id] or 0) > 0 end
    if kind == "off" then
        if Character.IsShield(id) then return ReputationGear.Holds(class, id) and (family.guards or not family.fights) end
        if Character.Into(id) == "INVTYPE_HOLDABLE" then return not family.fights end
        return family.fights and not family.guards and Character.HasBoth(class) and ReputationGear.Holds(class, id)
    end
    if family.guards and class ~= "DRUID" and Character.IsBoth(id) then return false end
    return ReputationGear.Holds(class, id)
end

-- The levels a place is for, by the word of it: those of its dungeon, or of all its parts; of what is none, those given
-- here. What is not there is for all: how good a piece is tells it then.
local LEVELS = { blackmaw = { 55, 60 }, shaper = { 55, 60 }, alcaz = { 48, 60 }, watchers = { 60, 60 }, booty = { 60, 60 } }
local spans
local function Span(place)
    if not spans then
        spans = {}
        for key, its in pairs(LEVELS) do spans[key] = its end
        for _, its in ipairs(Dungeons.LIST) do
            for _, key in ipairs({ its.from or false, Upgrades.WHOLE[its.from] or false }) do
                if key then
                    local span = spans[key] or { its.low, its.high }
                    spans[key] = { math.min(span[1], its.low), math.max(span[2], its.high) }
                end
            end
        end
    end
    return spans[place]
end
-- Whether a place is one to set out for at his level: not over it, nor far outgrown.
local AHEAD, BEHIND, HIGHEST = 1, 5, 55
local function Reach(place, level)
    local span = Span(place)
    return not span or level < 1 or span[1] <= level + AHEAD and span[2] >= math.min(level - BEHIND, HIGHEST)
end

local function Mine(from) return not from.side or from.side == (Game.Alliance() and 2 or 1) end
local function Collect(list, from, family, at)
    for number in from[3]:gmatch("%d+") do
        local id = tonumber(number)
        if Fits(id, family, at) then list[#list + 1] = { id = id, from = from } end
    end
end

-- All there are for him at his level, wherever they are from: { id, from (its line in one of the lists) } each. They are
-- looked for once for what he is and plays; which of them he can still get is Upgrades.lua's to tell.
local all, for_
function UpgradesPve.All(family)
    local level = Character.Level()
    local words = table.concat({ family.class, family.key, level, Game.Alliance() and 2 or 1,
        Character.HasBoth(family.class) and 2 or 1 }, " ")
    if for_ ~= words then
        all, for_ = {}, words
        for _, from in ipairs(Upgrades.Lines()) do
            if Mine(from) and Reach(from[1], level) then Collect(all, from, family, level > 0 and level or HIGHEST) end
        end
    end
    return all
end

-- What a dungeon or raid has for him, and with it what is had anywhere in all its parts: { from, pieces } each; of one that
-- is not for his level what it has for those it is for.
function UpgradesPve.Of(place, family)
    local list, span, level = {}, Span(place.from), Character.Level()
    local at = level > 0 and Reach(place.from, level) and level or span and span[2] or HIGHEST
    for _, from in ipairs(Upgrades.Lines()) do
        if Mine(from) and Upgrades.Within(place, from) then
            local pieces = {}
            Collect(pieces, from, family, at)
            if pieces[1] then list[#list + 1] = { from = from, pieces = pieces } end
        end
    end
    return list
end

-- For the tests.
function UpgradesPve.Parts() return { SPECS = SPECS, Fits = Fits, Reach = Reach, Family = Family, TRINKETS = TRINKETS } end
