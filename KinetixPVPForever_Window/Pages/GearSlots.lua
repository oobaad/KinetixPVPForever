local _, ns = ...
if not ns.NAME then return end

-- The places one wears things in, at both sides of him on the stage as in the game's own character window: the player's on
-- the page Gear, another's on the page of the guild (GuildPage.lua).

local GearSlots = {}
ns.GearSlots = GearSlots
local Character, Look = ns.Character, ns.Look

-- The game's number for each place and its word for it, and the window's own; the left column, then the right one.
local LEFT = { { 1, "HEADSLOT", "head" }, { 2, "NECKSLOT", "neck" }, { 3, "SHOULDERSLOT", "shoulders" },
    { 15, "BACKSLOT", "cloak" }, { 5, "CHESTSLOT", "chest" }, { 9, "WRISTSLOT", "wrist" }, { 16, "MAINHANDSLOT", "main" },
    { 17, "SECONDARYHANDSLOT", "off" }, { 18, "RANGEDSLOT", "ranged" } }
local RIGHT = { { 10, "HANDSSLOT", "hands" }, { 6, "WAISTSLOT", "waist" }, { 7, "LEGSSLOT", "legs" },
    { 8, "FEETSLOT", "feet" }, { 11, "FINGER0SLOT", "ring" }, { 12, "FINGER1SLOT", "ring" },
    { 13, "TRINKET0SLOT", "trinket" }, { 14, "TRINKET1SLOT", "trinket" } }
-- Where the columns stand, the first square's top and the last one's foot, from one to the next at the most, how large one
-- is at the most, and the least room between two. The place under the right column is the mount's button's
-- (MountsPage.lua). In the minimal view, with nobody between them: where the columns stand then, and how far beside a
-- square the name of what is in it begins and ends.
local COLUMNS, TOP, FOOT, STEP, SIZE, APART = { { 26, LEFT }, { 418, RIGHT } }, 72, 400, 42, 34, 5
local NAMED, BESIDE, UNTIL = { 32, 254 }, 10, 214

-- What a place is called in the window ("head"), by the game's number for it; and the first place for such a thing.
function GearSlots.Kind(slot)
    for _, column in ipairs(COLUMNS) do
        for _, its in ipairs(column[2]) do
            if its[1] == slot then return its[3] end
        end
    end
end
function GearSlots.Slot(kind)
    if kind == "relic" then kind = "ranged" end
    for _, column in ipairs(COLUMNS) do
        for _, its in ipairs(column[2]) do
            if its[3] == kind then return its[1] end
        end
    end
end

-- Put(Its): what is in each place: Its(slot) gives { id, and what else its square shows (ItemPicture.New) }, without an
-- id for one that is empty, nil for one that is not shown. The fuller column tells how large they all are, and how far
-- apart. Tip(square) gives a square's tooltip, Click(square) hears of a click; each has its slot, and the window's word
-- for that place.
function GearSlots.Make(parent, Tip, Click)
    local doll = { squares = {} }
    for _, column in ipairs(COLUMNS) do
        for _, its in ipairs(column[2]) do
            local square = ns.ItemPicture.New(parent, Tip, Click)
            square.slot, square.word, square.place = its[1], its[2], its[3]
            square.name = Look.Write(parent, Look.SMALL, Look.CREAM)
            doll.squares[its[1]] = square
        end
    end
    function doll.Put(Its)
        local bare, sides, most = ns.Minimal(), {}, 1
        for side, column in ipairs(COLUMNS) do
            local shown = {}
            for _, place in ipairs(column[2]) do
                local square, its = doll.squares[place[1]], Its(place[1])
                square.its = its
                square:SetShown(its ~= nil)
                square.name:SetShown(bare and its ~= nil)
                if its then shown[#shown + 1] = square end
            end
            sides[side], most = shown, math.max(most, #shown)
        end
        local step = math.min(STEP, (FOOT - SIZE - TOP) / math.max(1, most - 1))
        local size = math.min(SIZE, math.floor(step - APART))
        for side, shown in ipairs(sides) do
            for i, square in ipairs(shown) do
                local its, x, y = square.its, bare and NAMED[side] or COLUMNS[side][1], TOP + (i - 1) * step
                its.tone, its.dim = its.tone or its.id and ns.ItemPicture.Tone(its.id), its.id == nil
                square.Put(its.id and Character.ItemIcon(its.id) or not its.id and Character.Empty(square.word) or nil,
                    x + (SIZE - size) / 2, y, size, its)
                if bare then
                    Look.Tone(square.name, its.id and ns.ItemPicture.Tone(its.id) or Look.GRAY)
                    -- By its short name; without the title it begins with where that is too long.
                    local function Say(words)
                        local _, cut = Look.Say(square.name, words, "LEFT", x + SIZE + BESIDE, y + SIZE / 2,
                            UNTIL - SIZE - BESIDE, 11)
                        return cut
                    end
                    if not its.id then
                        Say(ns.W.PLACES[square.place] or "")
                    elseif Say(Character.Short(its.id)) then
                        Say(Character.Bare(its.id))
                    end
                end
            end
        end
    end
    return doll
end
