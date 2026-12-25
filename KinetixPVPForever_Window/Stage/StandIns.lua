local _, ns = ...
if not ns.NAME then return end

-- Who stands on the stage for one the game gives no look of: a character of the game's own, of the same race, sex and
-- class. The game shows another player only while he is near. Else the player's own model is dressed in what that one wears
-- (Figure.lua): but that goes for his own sex alone, and of one whose gear nobody has told there is nothing to put on.

local StandIns = {}
ns.StandIns = StandIns
local MALE, FEMALE = 2, 3
-- By the race's number and the sex, for each class: the number under which the game has that character's looks.
local EXTRAS = {
    [1] = { [MALE] = { WARRIOR = 13450, PALADIN = 11406, HUNTER = 4478, ROGUE = 5146, PRIEST = 10508, MAGE = 2563,
            WARLOCK = 4461 },
        [FEMALE] = { WARRIOR = 4673, PALADIN = 147171, HUNTER = 3287, ROGUE = 5783, PRIEST = 3943, MAGE = 2993,
            WARLOCK = 2496 } },
    [2] = { [MALE] = { WARRIOR = 12949, HUNTER = 14413, ROGUE = 3749, SHAMAN = 3746, MAGE = 10589, WARLOCK = 2675 },
        [FEMALE] = { WARRIOR = 12670, HUNTER = 14414, ROGUE = 9763, SHAMAN = 13410, MAGE = 13331, WARLOCK = 6402 } },
    [3] = { [MALE] = { WARRIOR = 13312, PALADIN = 2677, HUNTER = 1629, ROGUE = 3084, PRIEST = 15260, SHAMAN = 147966 },
        [FEMALE] = { WARRIOR = 13313, PALADIN = 10559, HUNTER = 1793, ROGUE = 2893, PRIEST = 1670, SHAMAN = 147971 } },
    [4] = { [MALE] = { WARRIOR = 13472, HUNTER = 5083, ROGUE = 5768, PRIEST = 4172, DRUID = 13409 },
        [FEMALE] = { WARRIOR = 13687, HUNTER = 1543, ROGUE = 13292, PRIEST = 2213, DRUID = 13403 } },
    [5] = { [MALE] = { WARRIOR = 2620, PALADIN = 142188, ROGUE = 2625, PRIEST = 2618, MAGE = 2644, WARLOCK = 2637 },
        [FEMALE] = { WARRIOR = 13474, PALADIN = 3860, ROGUE = 4379, PRIEST = 10550, MAGE = 2657, WARLOCK = 4149 } },
    [6] = { [MALE] = { WARRIOR = 2096, HUNTER = 2087, SHAMAN = 3816, DRUID = 2106 },
        [FEMALE] = { WARRIOR = 2113, HUNTER = 2112, SHAMAN = 13574, DRUID = 2121 } },
    [7] = { [MALE] = { WARRIOR = 12078, ROGUE = 2872, PRIEST = 5016, MAGE = 3568, WARLOCK = 14532 },
        [FEMALE] = { WARRIOR = 12079, ROGUE = 2884, PRIEST = 10147, MAGE = 3106, WARLOCK = 11281 } },
    [8] = { [MALE] = { WARRIOR = 4242, HUNTER = 4359, ROGUE = 4360, PRIEST = 4537, SHAMAN = 4033, MAGE = 10171,
            WARLOCK = 4096 },
        [FEMALE] = { WARRIOR = 11235, HUNTER = 14762, ROGUE = 2883, PRIEST = 1897, SHAMAN = 11240, MAGE = 10249,
            WARLOCK = 11160 } },
    [95] = { [MALE] = { WARRIOR = 139939, HUNTER = 137754, ROGUE = 137639, MAGE = 146963, DRUID = 137418 },
        [FEMALE] = { WARRIOR = 146361, HUNTER = 137755, ROGUE = 137638, MAGE = 146973, DRUID = 140076 } },
    [96] = { [MALE] = { WARRIOR = 146862, HUNTER = 137998, ROGUE = 139627, SHAMAN = 140049, DRUID = 146974 },
        [FEMALE] = { WARRIOR = 147833, HUNTER = 138037, ROGUE = 138036, SHAMAN = 146961, DRUID = 140254 } },
}

local lost = {}                                     -- those the game did not give, by their numbers

-- The number of the one for a race, a sex and a class; of a class that race has none of, or none is known of, a warrior;
-- nil where the race is not known, or the game does not give that one.
function StandIns.Of(race, sex, class)
    local some = race and EXTRAS[race]
    if not some then return nil end
    if sex ~= MALE and sex ~= FEMALE then sex = select(2, ns.Game.Body()) == FEMALE and FEMALE or MALE end
    local display = some[sex][class or ""] or some[sex].WARRIOR
    return not lost[display] and display or nil
end
-- The game does not have it: from now on the emblem of the class stands there.
function StandIns.Refused(display)
    lost[display] = true
    ns.Soon(ns.Again)
end

StandIns.LIST = EXTRAS
