local _, ns = ...
if not ns.NAME then return end

-- The rows most lists are made of: each of these gives one for a list (Column.lua), from what is to be in it. Every row can
-- have, besides what is named here:
--   Click, Tip, Menu, Drag   as a piece to click; lit: it is the one picked
--   high, gap                how high it is, and how far under the one before, where that is not as below
-- Words can have small, dim ones in braces (Pen.lua).

local Rows = {}
ns.Rows = Rows
local W, Style, Art = ns.W, ns.Style, ns.Art

local WIDE, INSET = Style.WIDE, Style.INSET
local GAP = 5
local OVER, BELOW = 9.6, 12.5                       -- of two lines: the name so far over the middle, and the other under it

local function Row(its, high, Draw)
    its.high, its.gap, its.Draw = its.high or high, its.gap or GAP, Draw
    return its
end

-- The name of a part of the list. its: { words, columns: what stands over the figures under it, { x, word } each: where the
-- word ends; big: a figure in the middle, at: where that is; right: another at its end, size; link: words there that lead
-- on, { words, Click, Tip }, plain: that do something where they stand }.
local TITLE, HEAD = 9.7, 10.05
function Rows.Heading(its)
    its.bare, its.heads, its.gap = true, true, its.gap or 18
    return Row(its, 28, function(pen)
        pen:Text(its.words, "LEFT", 0, TITLE, Style.LINE, its.tone or Style.GOLD)
        if its.big then pen:Text(its.big, "CENTER", its.at, TITLE, Style.LINE) end
        for _, column in ipairs(its.columns or ns.EMPTY) do
            pen:Text(column[2], "RIGHT", column[1], HEAD, Style.SMALL, Style.DIM)
        end
        if its.right then pen:Text(its.right, "RIGHT", WIDE - INSET, TITLE, its.size or Style.LINE) end
        local link = its.link
        if link then
            pen:Word(link[1], "RIGHT", WIDE - INSET, TITLE, Style.LINE,
                { arrow = not link.plain, Click = link[2], Tip = link[3] })
        end
    end)
end

-- A place, or what belongs to one, with its painting. its: { place: its key; name; sub: a line under it, subtone; big: a
-- figure in the middle, at: where that is, size; right: another at the end, sign: a picture before that; tick: a check mark
-- there, it is done; up: how many are up for it; wide: of the painting; none where there is no place }.
local FADES = 0.42                                  -- from so much of the painting on it goes over into the row
local BIG, UP = 300, 14
local SIGNED, CLOSE, DONE = 17, 4, 20               -- the picture before the last figure, how far before it; the check mark
function Rows.Place(its)
    return Row(its, 62, function(pen)
        local high, wide = its.high, ns.Minimal() and 0 or its.wide or 96
        local middle, from = high / 2, wide + INSET + (wide == 0 and (its.up or 0) > 0 and 2 * UP or 0)
        if its.place then
            pen:Place(its.place, 0, 0, wide, high)
            pen:Fade(wide * FADES, 0, wide * (1 - FADES) + 1, high, "HORIZONTAL", its.lit and Style.LIT or Style.ROW, 0, 1)
        end
        local right = its.right and pen:Text(its.right, "RIGHT", WIDE - INSET, middle, Style.LINE) or 0
        if its.sign then
            right = right + CLOSE + SIGNED
            pen:Piece(its.sign, WIDE - INSET - right, middle - SIGNED / 2, SIGNED, SIGNED)
        end
        if its.tick then
            pen:Tick(WIDE - INSET - DONE / 2, middle, DONE)
            right = DONE
        end
        right = right > 0 and right + 12 or 0
        local at, size = its.at or BIG, its.size or Style.FIGURE
        local big = its.big and pen:Text(its.big, "CENTER", at, middle, size) or 0
        local room = math.min(WIDE - INSET - right, its.big and at - big / 2 - 10 or WIDE) - from
        pen:Text(its.name, "LEFT", from, its.sub and middle - OVER or middle, high < 46 and Style.LINE or Style.NAME,
            its.tone, { wide = room })
        if its.sub then
            pen:Text(its.sub, "LEFT", from, middle + BELOW, Style.SMALL, its.subtone or Style.DIM, { wide = room })
        end
        if (its.up or 0) > 0 then pen:Badge(its.up, wide > 0 and UP or INSET + 9, wide > 0 and UP or middle, 19) end
    end)
end

-- As many of some names as there is room for in a line, in letters a little smaller than those of one alone, and how many
-- more there are.
local CROWD = 6                                     -- no more than so many are tried
local function Some(pen, names, wide)
    for many = math.min(#names, CROWD), 1, -1 do
        local some = table.concat(names, ", ", 1, many)
        if many < #names then some = W.NAMES_MORE:format(some, #names - many) end
        if many == 1 or pen:Long((some:gsub("[{}]", "")), Style.LINE) <= wide then return some end
    end
end

-- Somebody. its: { name, or the names of several; class: his color; rank, or roles: the letters of what he plays, two of
-- them at most, "" where that is not known; one without a rank, or of whom that is not known, has the ring of his class
-- instead; needs: the letters of the roles his group needs, whose signs stand behind the name; line: a line under it, or
-- some wordings for it, the longest first: the first there is room for; big: a figure in the middle; right: another at the
-- end; button: { words, Click, Tip, dim } }.
local SIGN, NUMBER, FROM = 28, 66, 80               -- his rank's sign, where its number ends, and where his name begins
local ROLE, NEXT, ALONE = 24, 27, 13                -- a role's sign, from one to the next, and so far in where it is alone
local LACK, FURTHER, AFTER = 17, 19, 5              -- the same behind the name of a group that needs them
local BUTTON = { WIDE - 116, 104, 28 }
local function Sign(pen, its, middle, size)
    if its.roles then
        for i = 1, math.min(2, #its.roles) do
            local sign = ns.Roles.ART[its.roles:sub(i, i)]
            local x = 12 + (#its.roles > 1 and (i - 1) * NEXT or ALONE)
            if sign then pen:Piece(sign, x, middle - ROLE / 2, ROLE, ROLE) end
        end
    elseif (its.rank or 0) > 0 then
        pen:Piece(Art.Emblem(its.rank), 10, middle - size / 2, size, size)
        pen:Text(its.rank, "RIGHT", NUMBER, middle, Style.LINE, Style.DIM)
    end
    local none = its.roles == "" or not its.roles and (its.rank or 0) < 1
    if none and its.class then
        pen:Piece(Art.ClassSign(its.class), 12 + ALONE - 2, middle - size / 2, size, size)
    end
end
function Rows.Person(its)
    return Row(its, 46, function(pen)
        local middle = its.high / 2
        Sign(pen, its, middle, SIGN)
        local button, till = its.button, WIDE - INSET
        if button then
            till = BUTTON[1] - 10
            pen:Button(button[1], BUTTON[1], middle - BUTTON[3] / 2, BUTTON[2], BUTTON[3],
                { Click = button[2], Tip = button[3], dim = button.dim })
        end
        if its.right then till = till - pen:Text(its.right, "RIGHT", till, middle, Style.LINE) - 12 end
        if its.big then till = math.min(till, BIG - pen:Text(its.big, "CENTER", BIG, middle, Style.NAME) / 2 - 10) end
        local first, needs = its.line and middle - OVER or middle, its.needs or ""
        local signs = needs == "" and 0 or #needs * FURTHER + AFTER
        if signs > 0 then
            signs = signs + AFTER + pen:Text(W.NEEDS_LOW, "RIGHT", till - signs, first + 1, Style.SMALL, Style.DIM)
        end
        local room = till - FROM - signs
        pen:Text(type(its.name) == "table" and Some(pen, its.name, room) or its.name, "LEFT", FROM, first,
            Style.NAME, type(its.name) == "table" and Style.CREAM or Style.Class(its.class), { wide = room, least = 13 })
        for i = 1, #needs do
            pen:Piece(ns.Roles.ART[needs:sub(i, i)], till - (#needs - i + 1) * FURTHER + 2, first - LACK / 2, LACK, LACK)
        end
        if its.line then
            pen:First(its.line, "LEFT", FROM, middle + BELOW, Style.SMALL, its.linetone or Style.DIM, till - FROM)
        end
    end)
end

-- Somebody in a list of many: the same signs and name, in the middle whether he is there now, on: a green spot, or words,
-- state, statetone; and a figure at the end. Of one who is not there now it is all paler.
local STANDS, SPOT, LITTLE = 310, 9, 25
function Rows.Member(its)
    its.gap = its.gap or 4
    return Row(its, 33, function(pen)
        local middle, color, long = its.high / 2, Style.Class(its.class), 0
        Sign(pen, its, middle, LITTLE)
        if its.figure then
            pen:Text(its.figure, "RIGHT", WIDE - INSET, middle, Style.NAME, not its.on and Style.DIM or nil)
        end
        if its.state and its.state ~= "" then
            long = pen:Text(its.state, "CENTER", STANDS, middle, Style.SMALL, its.statetone or Style.DIM)
        elseif its.on then
            pen:Dot(STANDS, middle, SPOT, Style.GREEN)
            long = SPOT
        end
        pen:Text(its.name, "LEFT", FROM, middle, Style.NAME, its.on and color or Style.Faint(color),
            { wide = STANDS - long / 2 - 10 - FROM, least = 13 })
    end)
end

-- Words at the left, and a figure at the right. its: { words, tone; figure; big: another in the middle, or on: a green spot
-- there; tick: what is done; dim: it is not there yet; inset }.
function Rows.Plain(its)
    return Row(its, 41, function(pen)
        local middle, from, right = its.high / 2, its.inset or INSET, 0
        if its.figure ~= nil and its.figure ~= "" then
            right = pen:Text(its.figure, "RIGHT", WIDE - INSET, middle, Style.NAME, its.dim and Style.LOW) + 12
        end
        if its.tick then
            pen:Tick(WIDE - INSET - 9.5, middle, 17)
            right = 31
        end
        local till = WIDE - INSET - right
        if its.big then till = math.min(till, BIG - pen:Text(its.big, "CENTER", BIG, middle, Style.NAME) / 2 - 10) end
        if its.on then
            pen:Dot(STANDS, middle, SPOT, Style.GREEN)
            till = STANDS - SPOT / 2 - 8
        end
        pen:Text(its.words, "LEFT", from, middle, Style.LINE, its.dim and Style.LOW or its.tone, { wide = till - from })
    end)
end

-- Pictures of places to pick from, side by side, some to a line. its: { { key: whose painting it is; words; lit: it is
-- picked; shut: it can not be, and is gray; up: how many are up for it; Click, Tip } each, line: how many to a line, high }.
local BESIDE, SHADE, FOOT = 8, 0.6, 14              -- between two; so much of one is darker towards its foot; from there up
local FRAME, REST = Style.Color("4a3a28"), 0.62     -- the edge of one not picked, and how bright that is
local MARK, HALF = 19, 13                           -- the check mark of one picked; the number's middle, from its corner
function Rows.Tiles(its)
    its.bare = true
    return Row(its, its.high, function(pen)
        local wide, high = (WIDE - (its.line - 1) * BESIDE) / its.line, its.high
        for i, one in ipairs(its) do
            local x = (i - 1) * (wide + BESIDE)
            if ns.Minimal() then
                pen:Flat(x, 0, wide, high, one.lit and Style.PICKED or Style.GROUND, one.lit and 0.17 or 0.05, -1)
            else
                pen:Place(one.key, x, 0, wide, high)
                pen:Fade(x, high * (1 - SHADE), wide, high * SHADE, "VERTICAL", Style.NIGHT, 0.92, 0)
                if not one.lit then pen:Flat(x, 0, wide, high, Style.NIGHT, one.shut and 0.75 or 1 - REST, -1) end
            end
            pen:Box(x, 0, wide, high, nil, nil, one.lit and Style.GOLD or FRAME)
            if one.lit then pen:Box(x + 1, 1, wide - 2, high - 2, nil, nil, Style.GOLD) end
            pen:Text(one.words, "CENTER", x + wide / 2, ns.Minimal() and high / 2 or high - FOOT, Style.SMALL,
                one.shut and Style.LOW or nil, { wide = wide - 6 })
            if one.lit then pen:Tick(x + wide - HALF - 2, HALF + 1.5, MARK) end
            if (one.up or 0) > 0 then pen:Badge(one.up, x + HALF, HALF, MARK) end
            pen:Spot(x, 0, wide, high, { Click = not one.shut and one.Click or nil, Tip = one.Tip })
        end
    end)
end

-- Boxes to tick, side by side: { state: "on" or "off"; sign: a piece of the game's art before the words; words; Click,
-- Tip } each.
local BOX, SIGNS, WORDS, WIDTH = 20, 28, 58, 130    -- a box; where its sign and its words begin; from one to the next
function Rows.Boxes(its)
    its.bare = true
    return Row(its, ROLE, function(pen)
        for i, one in ipairs(its) do
            local x, middle = 4 + (i - 1) * WIDTH, its.high / 2
            pen:Check(x, middle - BOX / 2, one.state)
            pen:Piece(one.sign, x + SIGNS, middle - ROLE / 2, ROLE, ROLE)
            local long = pen:Text(one.words, "LEFT", x + WORDS, middle, Style.LINE, nil, { wide = WIDTH - WORDS - 6 })
            pen:Spot(x - 4, 0, WORDS + long + 8, its.high, { Click = one.Click, Tip = one.Tip })
        end
    end)
end

-- What stands in an empty list: that there is nobody, and under it how others come there, a line each. In a battleground,
-- where the game lets nothing of theirs through, it is that instead.
local UNDER, LOWER = 26, 20
function Rows.Nobody(words, how)
    local deaf = ns.Queue.Inside()
    how = deaf and W.DEAF_HOW or how
    return Row({ bare = true }, 41 + UNDER + LOWER * (#how - 1), function(pen)
        pen:Text(deaf and W.DEAF or words, "LEFT", INSET, 20, Style.LINE, nil, { wide = WIDE - 2 * INSET })
        for i, line in ipairs(how) do
            pen:Text(line, "LEFT", INSET, 20 + UNDER + (i - 1) * LOWER, Style.SMALL, Style.DIM, { wide = WIDE - 2 * INSET })
        end
    end)
end

-- Words that lead on, side by side: { words, Click, Tip } each.
local APART = 28
function Rows.Links(its)
    its.bare = true
    return Row(its, 26, function(pen)
        local x = 0
        for _, link in ipairs(its) do
            x = x + pen:Word(link[1], "LEFT", x, its.high / 2, Style.LINE, { arrow = true, Click = link[2], Tip = link[3] })
                + APART
        end
    end)
end
