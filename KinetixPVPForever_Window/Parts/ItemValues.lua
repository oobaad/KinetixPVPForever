local _, ns = ...
if not ns.NAME then return end

-- What a piece of gear takes, and what it gives more and less than another one, as the page Gear writes it: by a pen
-- (Pen.lua), in a line.

local ItemValues = {}
ns.ItemValues = ItemValues
local W, Look, Style, Art, Game, Character = ns.W, ns.Look, ns.Style, ns.Art, ns.Game, ns.Character

------------------------------------------------------------------ what it takes

-- What a piece takes, in the order it is written: the rank as long as he has not reached it, marks and honor. What its place
-- tells is left out, as the standing it asks for, and a quartermaster's gold. Of an epic one whose rare one and seal he has,
-- that he can buy it.
local ORDER = { rank = 1, marks = 2, item = 3, honor = 4 }
function ItemValues.Takes(its)
    local takes = {}
    for _, part in ipairs(ns.PvpGear.Whole(its)) do
        local known = part.what == "standing" or part.what == "quest" or part.what == "gold"
        if not known and not (part.enough and (part.what == "rank" or part.what == "item")) then takes[#takes + 1] = part end
    end
    if not takes[1] and its.blue then return ns.PvpGear.ALL end
    table.sort(takes, function(a, b) return (ORDER[a.what] or 9) < (ORDER[b.what] or 9) end)
    return takes
end

-- A part's picture, as a piece of the game's art or an item's icon, and its figure or word; or what the part itself says.
local function Shown(part)
    local figure = part.need and ns.Thousands(part.need)
    if part.say then return nil, nil, part.say end
    if part.what == "honor" then return Art.Side().crest, nil, figure end
    if part.what == "marks" then return nil, Art.Face(part.key).marks, figure end
    if part.what == "rank" then return nil, nil, W.RANK:format(part.need) end
    if part.what == "gold" then return nil, nil, Look.Gold(part.need * 10000) end
    if part.what == "item" then return nil, Character.ItemIcon(part.id) or Look.UNKNOWN, part.need > 1 and figure or nil end
    if part.what == "standing" then return nil, nil, Game.StandingName(part.need) or "" end
    if part.what == "level" then return nil, nil, W.AT_LEVEL:format(part.need) end
    return nil, nil, part.what == "quest" and W.QUEST or W.CHEST
end

-- All parts in one line, from x on, y its middle: what he has not enough of in red. How wide it is; without a place it is
-- only measured.
local FACE, CREST, CLOSE, APART = 16, 18, 4, 14     -- an icon, his side's crest, from there to the figure, between two parts
function ItemValues.Price(pen, takes, x, y, size)
    local at = 0
    for i, part in ipairs(takes) do
        local crest, icon, words = Shown(part)
        if i > 1 then at = at + APART end
        if crest or icon then
            local wide = crest and CREST or FACE
            if x and crest then pen:Piece(crest, x + at, y - CREST / 2, CREST, CREST) end
            if x and icon then pen:Icon(icon, x + at, y - FACE / 2, FACE, { gray = not words and not part.enough }) end
            at = at + wide + (words and CLOSE or 0)
        end
        if words then
            at = at + (x and pen:Text(words, "LEFT", x + at, y, size, not part.enough and Style.LOSS or nil)
                or pen:Long(words, size))
        end
    end
    return at
end

------------------------------------------------------------------ what it gives

-- The order of what an item gives: the damage of a weapon first, all else by how much of it there is; of armor a point is
-- worth less than of the rest.
local DAMAGE, ARMOR, MORE = "ITEM_MOD_DAMAGE_PER_SECOND_SHORT", "RESISTANCE0_NAME", "ITEM_MOD_EXTRA_ARMOR_SHORT"
local POINT = { [DAMAGE] = 1000, [ARMOR] = 0.1, [MORE] = 0.1 }

-- What one item, or several, give more or less than others: { key: the game's name for it, word, more (below nothing for
-- less) } each, the most first. Each list: items as { id, slot (where he wears it) }. nil where the game has yet to tell of
-- one of them.
function ItemValues.Compare(list, with)
    local sum = {}
    for sign, items in pairs({ [1] = list, [-1] = with }) do
        for _, its in ipairs(items) do
            local gives = Character.Gives(its.id, its.slot)
            if not gives then return nil end
            for key, many in pairs(gives) do
                many = ns.Number(many)
                local word = type(key) == "string" and (W.STATS[key] or _G[key])
                if many and type(word) == "string" then
                    sum[word] = sum[word] or { key = key, word = word, more = 0 }
                    sum[word].more = sum[word].more + sign * many
                end
            end
        end
    end
    local found = {}
    for _, its in pairs(sum) do
        local parts = its.key == DAMAGE and 10 or 1
        its.more = math.floor(its.more * parts + 0.5) / parts
        if its.more ~= 0 then found[#found + 1] = its end
    end
    local function Much(its) return math.abs(its.more) * (POINT[its.key] or 1) end
    table.sort(found, function(a, b)
        local one, other = Much(a), Much(b)
        if one ~= other then return one > other end
        return a.word < b.word
    end)
    return found
end

-- Such a list in words, what is more in green and what is less in red: "+21 Crit  +18 Sta  –258 Armor"; at most so many that
-- are more, and so many that are less; without those all of it, and each by its whole name. text: what stands there of one
-- as it is.
function ItemValues.Words(found, more, less)
    local words, left = {}, { more or 99, less or 99 }
    for side, sign in ipairs({ 1, -1 }) do
        for _, its in ipairs(found) do
            if its.more * sign > 0 and left[side] > 0 then
                left[side] = left[side] - 1
                local many = math.abs(its.more)
                local figure = its.key == DAMAGE and ("%.1f"):format(many) or ns.Thousands(many)
                words[#words + 1] = Look.Signed(its.text or ("%s%s %s"):format(sign > 0 and "+" or "–", figure,
                    more and W.STATS_SHORT[its.key] or its.word), sign > 0 and Style.WIN or Style.LOSS)
            end
        end
    end
    return table.concat(words, "  ")
end
