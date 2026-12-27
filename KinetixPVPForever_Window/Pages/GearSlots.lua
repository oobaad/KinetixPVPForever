local _, ns = ...
if not ns.NAME then return end

-- The places one wears things in, at both sides of him on the stage as in the game's own character window: the player's on
-- the page Gear, another's on the page of the guild (GuildPage.lua).

local GearSlots = {}
ns.GearSlots = GearSlots
local Character, Style = ns.Character, ns.Style

-- The game's number for each place and its word for it, and the window's own; the left column, then the right one.
local LEFT = { { 1, "HEADSLOT", "head" }, { 2, "NECKSLOT", "neck" }, { 3, "SHOULDERSLOT", "shoulders" },
    { 15, "BACKSLOT", "cloak" }, { 5, "CHESTSLOT", "chest" }, { 9, "WRISTSLOT", "wrist" }, { 16, "MAINHANDSLOT", "main" },
    { 17, "SECONDARYHANDSLOT", "off" }, { 18, "RANGEDSLOT", "ranged" } }
local RIGHT = { { 10, "HANDSSLOT", "hands" }, { 6, "WAISTSLOT", "waist" }, { 7, "LEGSSLOT", "legs" },
    { 8, "FEETSLOT", "feet" }, { 11, "FINGER0SLOT", "ring" }, { 12, "FINGER1SLOT", "ring" },
    { 13, "TRINKET0SLOT", "trinket" }, { 14, "TRINKET1SLOT", "trinket" } }
-- Where the two stand, the first square's top and the last one's foot, from one to the next at the most, how large one is at
-- the most, and the least room between two. In the minimal view, with nobody between them: where they stand then, how far
-- beside a square the name of what is in it begins, and the room for that.
local COLUMNS, AT = { LEFT, RIGHT }, { 40, 432 }
local TOP, FOOT, STEP, SIZE, APART = 68, 460, 50, 42, 5
local NAMED, BESIDE, ROOM = { 40, 282 }, 10, 180
local OUT, MARK = 3, 13                             -- the frame of the one picked is so far outside it; the sign of what is
                                                    -- better, at its lower right

-- What a place is called in the window ("head"), by the game's number for it; and the first place for such a thing.
function GearSlots.Kind(slot)
    for _, column in ipairs(COLUMNS) do
        for _, its in ipairs(column) do
            if its[1] == slot then return its[3] end
        end
    end
end
function GearSlots.Slot(kind)
    if kind == "relic" then kind = "ranged" end
    for _, column in ipairs(COLUMNS) do
        for _, its in ipairs(column) do
            if its[3] == kind then return its[1] end
        end
    end
end

-- Where a piece goes: of two places for its kind the one that has it, else one that is empty, else the first. And the page
-- Gear, with that piece on him.
function GearSlots.Where(id)
    local kind = Character.Place(id)
    local first = kind and GearSlots.Slot(kind)
    if kind == "ring" or kind == "trinket" then
        for _, its in ipairs({ id, false }) do
            for slot = first, first + 1 do
                if (Character.Worn(slot) or false) == its then return slot end
            end
        end
    end
    return first
end
function GearSlots.Open(id) ns.Go("gear", { id = id }) end

-- All of them, by the pen of whoever draws the window's left (Stage.lua). Its(slot): what is in one: { id, none where it is
-- empty; lit: it is the one picked; up: there is something better for it }; nil for one that is not shown. The fuller column
-- tells how large they all are, and how far apart. Tip(its), Click(its): its with slot, and place, the window's word.
function GearSlots.Draw(pen, Its, Tip, Click)
    local bare, sides, most = ns.Minimal(), {}, 1
    for side, column in ipairs(COLUMNS) do
        local shown = {}
        for _, place in ipairs(column) do
            local its = Its(place[1])
            if its then
                its.slot, its.word, its.place = place[1], place[2], place[3]
                shown[#shown + 1] = its
            end
        end
        sides[side], most = shown, math.max(most, #shown)
    end
    local step = math.min(STEP, (FOOT - SIZE - TOP) / math.max(1, most - 1))
    local size = math.min(SIZE, math.floor(step - APART))
    for side, shown in ipairs(sides) do
        for i, its in ipairs(shown) do
            local x, y = (bare and NAMED or AT)[side] + (SIZE - size) / 2, TOP + (i - 1) * step
            local tone = its.id and Style.Item(its.id)
            if its.lit then pen:Box(x - OUT, y - OUT, size + 2 * OUT, size + 2 * OUT, nil, nil, Style.GOLD) end
            pen:Icon(its.id and Character.ItemIcon(its.id) or not its.id and Character.Empty(its.word) or nil, x, y, size,
                { tone = tone })
            if its.up then pen:Better(x + size - MARK + 4, y + size - MARK + 2, MARK) end
            if bare then
                -- By its short name; without the title it begins with where that is too long.
                local words = its.id and Character.Short(its.id) or ns.W.PLACES[its.place] or ""
                if its.id and pen:Long(words, Style.SMALL) > ROOM then words = Character.Bare(its.id) end
                pen:Text(words, "LEFT", x + size + BESIDE, y + size / 2, Style.SMALL, tone or Style.LOW, { wide = ROOM })
            end
            pen:Spot(x, y, size, size, { Tip = function() return Tip(its) end, Click = Click and function() Click(its) end })
        end
    end
end
