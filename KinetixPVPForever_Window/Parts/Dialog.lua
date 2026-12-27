local _, ns = ...
if not ns.NAME then return end

-- A question over the page, before one click changes much: what is to be done, all that it is done to, and two buttons to
-- answer it. Or a text to copy, and one button to close it. Nothing under it can be clicked meanwhile; Escape is the same
-- as no, and so is another page from the menu.

local Dialog = {}
ns.Dialog = Dialog
local W, Look, Style, Pen = ns.W, ns.Look, ns.Style, ns.Pen

local ABOVE, DARK, RIM = 30, 0.7, 4                 -- so far above the window; how dark all else gets under it, but for the
                                                    -- window's edge, which is so wide
local WIDE, PAD, COLUMN = 480, 26, 24               -- its width, the room at its edges, and between two columns; and how
local WIDER = 700                                   -- wide it gets at most, where a list in it needs that
local ASKED, HEAD = 35, 62                          -- the middle of the question; where the list begins
local ROW, MOST, ICON = 26, 12, 20                  -- a line of that; so many to a column, more get lower; its picture
local FEW, NARROW = 6, 290                          -- so many stand in one column, so wide, in the middle
local GAP, LEAST = 14, 0.7                          -- between a name and its key; all get so much smaller at most
local LINE, FOOT = 21, 66                           -- a line under the list; the room for the buttons
local BUTTON, HIGH, APART = 136, 32, 10
local TEXT = 292                                    -- how high the part is that a text to copy stands in
local LOW, TOP = Style.Color("120d09"), Style.Color("211a13")   -- its ground, at the foot and at the top

local window, room, plate, edge, pen, copied, yes, no, Then

function Dialog.Make(its) window = its end
local function Make()
    room = CreateFrame("Frame", nil, window)
    room:SetFrameLevel(window:GetFrameLevel() + ABOVE)
    Look.Place(room, 0, Style.TOP, Look.WIDE, Look.HIGH - Style.TOP)
    room:EnableMouse(true)
    room:EnableMouseWheel(true)
    ns.Script(room, "OnMouseWheel", function() end)
    Look.Place(Look.Flat(room, "BACKGROUND", 0, Style.NIGHT, DARK), RIM, 0, Look.WIDE - 2 * RIM, Look.HIGH - Style.TOP - RIM)
    plate = CreateFrame("Frame", nil, room)
    plate.back = Look.Shade(plate, "BACKGROUND", 0, "VERTICAL", LOW, 1, TOP, 1)
    plate.back:SetAllPoints(plate)
    edge, pen = ns.Edge.New(plate, 2, true), Pen.New(plate)
    copied = ns.Fields.Copied(plate, Style.SMALL, function() Dialog.Close() end)
end

-- The plate, so wide and high, in the middle, with what stands at its top and the lines over its buttons.
local function Stand(wide, whole, head, lines)
    Look.Place(plate, (Look.WIDE - wide) / 2, (Look.HIGH - Style.TOP - whole) / 2, wide, whole)
    edge.Put(0, 0, wide, whole)
    pen:Text(head, "CENTER", wide / 2, ASKED, Style.NAME, Style.GOLD, { wide = wide - 2 * PAD })
    for i, line in ipairs(lines) do
        pen:Text(line, "CENTER", wide / 2, whole - FOOT - (#lines - i + 0.5) * LINE, Style.SMALL, Style.DIM,
            { wide = wide - 2 * PAD, least = 11 })
    end
end

-- How wide a column of a list gets: as its longest line needs it, with the key beside the name, from so wide to so wide. And
-- by how much all of them are smaller where that is not enough; one that needs still less has no room for its key.
local function Fit(list, least, most)
    local longest, share, needs = least, 1, {}
    for i, one in ipairs(list) do
        local before, gap = one.icon and ICON + 9 or 0, one.key and GAP or 0
        local long = pen:Long(one.name, Style.LINE) + (one.key and pen:Long(one.key, Style.SMALL) or 0)
        longest, needs[i] = math.max(longest, math.ceil(before + long + gap)), { before + gap, long }
    end
    local wide = math.min(longest, most)
    for _, its in ipairs(needs) do
        local own = (wide - its[1]) / its[2]
        if own >= LEAST then share = math.min(share, own) end
    end
    return wide, share
end

-- its: { question, list: { name, icon (nil for none), key: the key it is on, or without a picture where it stands (nil for
-- neither) } each, takes (nil for none) and note: the lines under them, answer: the word for yes }; Do(): what that does.
function Dialog.Open(its, Do)
    if not room then Make() end
    Then = Do
    local list, lines = its.list, { its.takes or its.note, its.takes and its.note or nil }
    local single = #list <= FEW
    local rows = single and #list or math.ceil(#list / 2)
    local high = rows > MOST and ROW * MOST / rows or ROW
    local whole = HEAD + rows * high + (rows > 0 and 10 or 0) + #lines * LINE + FOOT
    pen:Start()
    local edges = 2 * PAD + (single and 0 or COLUMN)
    local wide, all = Fit(list, single and NARROW or (WIDE - edges) / 2, (WIDER - edges) / (single and 1 or 2))
    local across = math.max(WIDE, single and wide + edges or 2 * wide + edges)
    Stand(across, whole, its.question, lines)
    copied:Hide()
    for i, one in ipairs(list) do
        local x = single and (across - wide) / 2 or PAD + (i > rows and wide + COLUMN or 0)
        local middle, size, from = HEAD + ((i - 1) % rows + 0.5) * high, math.min(ICON, high - 3), 0
        if one.icon then
            pen:Icon(one.icon, x, middle - size / 2, size)
            from = size + 9
        end
        local key = one.key
        if key and (pen:Long(one.name, Style.LINE) + pen:Long(key, Style.SMALL)) * all > wide - from - GAP + 1 then
            key = nil
        end
        local long = key and pen:Text(key, "RIGHT", x + wide, middle, Style.SMALL * all,
            one.icon and Style.GOLD or Style.DIM) + GAP - 1 or 0
        pen:Text(one.name, "LEFT", x + from, middle, Style.LINE * all, nil, { wide = wide - from - long, least = 11 })
    end
    local x, y = across / 2, whole - (FOOT + HIGH) / 2 + 2
    yes = pen:Button(its.answer, x - APART / 2 - BUTTON, y, BUTTON, HIGH, { lit = true, Click = function()
        room:Hide()
        Then()
    end })
    no = pen:Button(W.CANCEL, x + APART / 2, y, BUTTON, HIGH, { Click = Dialog.Close })
    pen:Done()
    room:Show()
end

-- A text to copy: its head, itself, the line under it, and how high the part is that it stands in, where it is a short one.
function Dialog.Copy(head, words, note, high)
    if not room then Make() end
    high = high or TEXT
    local whole = HEAD + high + 10 + LINE + FOOT
    pen:Start()
    Stand(WIDE, whole, head, { note })
    yes, no = nil, pen:Button(W.CLOSE, (WIDE - BUTTON) / 2, whole - (FOOT + HIGH) / 2 + 2, BUTTON, HIGH,
        { Click = Dialog.Close })
    pen:Done()
    room:Show()
    copied.Put(words, PAD, HEAD, WIDE - 2 * PAD, high)
end

-- Not answered: the same as no. Whether one was asked.
function Dialog.Close()
    local asked = room ~= nil and room:IsShown()
    if asked then
        room:Hide()
        copied.field:ClearFocus()
    end
    return asked
end

-- Its pieces, for the tests.
function Dialog.Parts() return { room = room, plate = plate, pen = pen, yes = yes, no = no, copied = copied } end
