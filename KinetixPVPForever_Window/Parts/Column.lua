local _, ns = ...
if not ns.NAME then return end

-- The list at the window's right: one for all pages. What is in it a page tells by its Right(here): its rows, one after
-- another, and what stands above them:
--   choices    the words to choose from there: { its key, its word } each; picked: the key of the one in use; Pick(key),
--              Tip(key); stays: under each of them is the same list, which stays where it is
--   head       over the figures at the end of the rows what they are: { words, Click, Tip, lit }
--   search     a field to search in; Tip() of it. What is looked for is here.sought
--   Draw(pen)  what else there is above the rows
--   top        where they begin, where that is not right under what stands above them
-- A row is { high = how high it is, gap = how far under the one before, Draw(pen, wide) }, and as a piece to click has
-- Click(), Tip(), Menu(row) and Drag(); lit: it is the one picked; bare: it has no ground; heads: it is the name of what
-- comes right under it. Rows.lua makes those that most pages need. What is longer than the window scrolls, and stays where
-- it was for as long as he is on the page.

local Column = {}
ns.Column = Column
local Look, Style, Pen = ns.Look, ns.Style, ns.Pen

local OVER = 12                                     -- so far above the window: over the picture and the character
local FIRST, UNDER, TOP, FOOT = 75.7, 13.3, 70, 586 -- the middle of the words above it, how far under that their line is;
                                                    -- where the rows begin, and where the last may end
local APART, CHOSEN = 28, 104                       -- from one word to the next; the first row under them
local WHEEL, SLACK = 110, 4                         -- so far a turn of the wheel goes; so much too long it does not scroll
local FRAMES = 24                                   -- so many rows are in view at most
local LETTERS = 40                                  -- so many can be looked for

local room, pen, pane, field
local frames, list, high = {}, ns.EMPTY, 0          -- the pieces of the rows, by their number; the rows; the room for them
local page                                          -- where he is (Menu.lua)

local function Frame()
    local row = CreateFrame("Button", nil, pane.content)
    row.pen = Pen.New(row)
    row.ground, row.light = Look.Flat(row, "BACKGROUND", 0, Look.WHITE), Look.Flat(row, "OVERLAY", -4, Style.LIGHT)
    row.ground:SetAllPoints(row)
    row.light:SetAllPoints(row)
    function row.Light(on) Pen.Lit(row.light, on and not (row.its.bare and not row.its.Click), row.its) end
    return Pen.Live(row)
end

-- One of them given what is in it.
local function Fill(row, its)
    row.its = its
    Look.Place(row, 0, its.y, Style.WIDE, its.high)
    row.ground:SetShown(not its.bare)
    Look.Tint(row.ground, its.lit and Style.PICKED or Style.GROUND, its.lit and 0.17 or 0.05)
    row.pen:Start()
    its.Draw(row.pen, Style.WIDE)
    row.pen:Done()
end
-- Those in view, from so far down on. While they only move, none of them is drawn anew.
local function Rows(offset)
    page.offset = offset
    for i = 1, FRAMES do
        if frames[i] then frames[i].seen = false end
    end
    for i, its in ipairs(list) do
        if its.y + its.high > offset and its.y < offset + high then
            local number = (i - 1) % FRAMES + 1
            local row = frames[number] or Frame()
            frames[number], row.seen = row, true
            if row.its ~= its then Fill(row, its) end
            row:Show()
            row.Light(row:IsMouseOver())
        end
    end
    for i = 1, FRAMES do
        if frames[i] and not frames[i].seen then frames[i]:Hide() end
    end
end

function Column.Make(window)
    room = Look.Room(window, OVER)
    pen = Pen.New(room)
    pane = ns.ScrollPane.New(room, Style.FROM, Style.WIDE, WHEEL, Rows)
    field = ns.Fields.Search(room, LETTERS, function() return field.its and field.its.Tip() end, function()
        if not page or page.sought == field.Sought() then return end
        page.sought, page.offset = field.Sought(), 0
        ns.Redraw()
    end)
end

-- What there is on the page he is on (here): as told at the top; nil: nothing.
function Column.Draw(right, here)
    if page ~= here then field:ClearFocus() end
    page = here
    room:SetShown(right ~= nil)
    if not right then return end
    pen:Start()
    local x = Style.FROM
    for _, its in ipairs(right.choices or ns.EMPTY) do
        local key = its[1]
        x = x + APART + pen:Word(its[2], "LEFT", x, FIRST, Style.LINE, { lit = key == right.picked, line = UNDER,
            tone = Style.MENU, Click = function()
                Look.Sound("IG_CHARACTER_INFO_TAB")
                if not right.stays then here.offset = 0 end
                right.Pick(key)
                ns.Redraw()
            end, Tip = right.Tip and function() return right.Tip(key) end })
    end
    local head = right.head
    if head then
        pen:Word(head[1], "RIGHT", Style.TO - Style.INSET, FIRST + 0.9, Style.SMALL,
            { lit = head.lit, tone = Style.DIM, Click = head[2], Tip = head[3] })
    end
    if right.Draw then right.Draw(pen) end
    pen:Done()
    field.its = right.search
    field:SetShown(right.search ~= nil)
    if right.search then
        if field.Sought() ~= here.sought then field:SetText(here.sought or "") end
        field.Stand(Style.TO, FIRST - 0.7)
    end

    local y, top = 0, right.top or (right.choices or head or right.search or right.Draw) and CHOSEN or TOP
    for i, its in ipairs(right) do
        y = y + (i > 1 and not right[i - 1].heads and its.gap or 0)
        its.y = y
        y = y + its.high
    end
    list, high = right, FOOT - top
    if y > high and y <= high + SLACK then high = y end
    pane.Put(top, high)
    for _, row in pairs(frames) do row.its = ns.EMPTY end
    -- What was picked elsewhere comes into view.
    local offset = here.offset or 0
    if here.find then
        for _, its in ipairs(right) do
            if its.lit then offset = math.max(0, its.y + its.high / 2 - high / 2) end
        end
        here.find = nil
    end
    pane.Set(y, offset)
end

-- Its pieces, for the tests, with all that is in it (list).
function Column.Parts() return { room = room, pen = pen, pane = pane, field = field, list = list } end
