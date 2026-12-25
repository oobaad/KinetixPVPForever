local _, ns = ...
if not ns.NAME then return end

-- A question over the page, before one click changes much: what is to be done, all that it is done to, and two plates to
-- answer it. Or a text to copy, and one plate to close it. Nothing under it can be clicked meanwhile; Escape is the same as
-- no, and so is another page from the menu.

local Dialog = {}
ns.Dialog = Dialog
local W, Look, Controls = ns.W, ns.Look, ns.Controls

local WIDE, PAD, ROW, GAP = 440, 22, 24, 20             -- the plate, the room at its edges, a line, between the columns
local CLOSE = 12                                        -- and between those of lines without a picture
local HEAD, NOTE, FOOT = 56, 24, 56                     -- how high the question, the line under the list, the answers are
local LINE = 18                                         -- and one more line over that
local ICON, MOST = 18, 13                               -- a picture's size; so many lines to a column, more get lower
local FEW, NARROW = 6, 270                              -- so many without pictures stand in one column, so wide
local ANSWER = 112                                      -- an answer's width
local TEXT = 292                                        -- how high the part is that a text to copy stands in
local DARK, SOFT = 0.72, 90                             -- how dark the page gets, and over how much of the rest that begins
local ABOVE = 30                                        -- so far above the window it stands
local LOW, HIGH = { 0.086, 0.071, 0.114 }, { 0.141, 0.122, 0.169 }   -- its ground, at the bottom and at the top

local room, plate, yes, no, copied, Then
local lines = {}

local function Make(window)
    room = CreateFrame("Frame", nil, window)
    room:SetFrameLevel(window:GetFrameLevel() + ABOVE)
    Look.Place(room, 0, Look.MENU, Look.WIDE, Look.HIGH - Look.MENU)
    room:EnableMouse(true)
    room:EnableMouseWheel(true)
    ns.Script(room, "OnMouseWheel", function() end)
    local from, to, high = Look.PART + SOFT / 4, Look.WIDE - Look.METAL, Look.HIGH - Look.MENU - Look.METAL
    Look.Place(Look.Flat(room, "BACKGROUND", 0, Look.NIGHT, DARK), from, 0, to - from, high)
    Look.Place(Look.Shade(room, "BACKGROUND", 0, "HORIZONTAL", Look.NIGHT, 0, Look.NIGHT, DARK), from - SOFT, 0, SOFT, high)
    plate = CreateFrame("Frame", nil, room)
    plate.back = Look.Shade(plate, "BACKGROUND", 0, "VERTICAL", LOW, 1, HIGH, 1)
    plate.rim = Look.Rim(plate, "BORDER", Look.BRONZE)
    plate.head, plate.note = Look.Write(plate, Look.LARGE, Look.GOLD), Look.Write(plate, Look.SMALL, Look.COLD)
    plate.takes = Look.Write(plate, Look.SMALL, Look.COLD)
    yes = Look.Chip(plate, function()
        room:Hide()
        Then()
    end)
    no = Look.Chip(plate, function() Dialog.Close() end)
    copied = Controls.Copied(plate, Look.SMALL, function() Dialog.Close() end)
end

-- The plate, so high, in the middle of the page, its head and the lines over its answers: takes, where there is that, and
-- note.
local function Stand(whole, head, note, takes)
    Look.Place(plate, (Look.LEFT + Look.RIGHT - WIDE) / 2, (Look.HIGH - Look.MENU - whole) / 2, WIDE, whole)
    Look.Place(plate.back, 0, 0, WIDE, whole)
    plate.rim.Put(WIDE, whole, 0.95)
    Look.Say(plate.head, head, "CENTER", WIDE / 2, 29, WIDE - 2 * PAD, Look.PLAIN)
    local y = whole - FOOT - NOTE / 2 + 4
    Look.Say(plate.note, note, "CENTER", WIDE / 2, y, WIDE - 2 * PAD, 10)
    Look.Say(plate.takes, takes or "", "CENTER", WIDE / 2, y - LINE, WIDE - 2 * PAD, 10)
    plate.takes:SetShown(takes ~= nil)
end
local function Clear(from)
    for i = from, #lines do
        for _, part in pairs(lines[i]) do part:Hide() end
    end
end

local function Line(i)
    local line = { rim = Look.Flat(plate, "BORDER", 1, Look.BLACK, 0.8), icon = Look.Picture(plate, nil, "ARTWORK"),
        name = Look.Write(plate, Look.PLAIN, Look.CREAM), key = Look.Write(plate, Look.SMALL, Look.GOLD) }
    lines[i] = line
    return line
end

-- its: { question, list: { name, icon (nil for none), key: the key it is on, or without a picture where it stands (nil for
-- neither) } each, takes (nil for none) and note: the lines under them, answer: the word for yes }; Do(): what that does.
function Dialog.Open(window, its, Do)
    if not room then Make(window) end
    Then = Do
    local list = its.list
    local single = #list <= FEW and list[1] ~= nil and not list[1].icon
    local rows = single and #list or math.ceil(#list / 2)
    local high = rows > MOST and ROW * MOST / rows or ROW
    local whole = HEAD + rows * high + (its.takes and LINE or 0) + NOTE + FOOT
    Stand(whole, its.question, its.note, its.takes)
    copied:Hide()
    local gap = list[1] and not list[1].icon and CLOSE or GAP
    local wide = single and NARROW or (WIDE - 2 * PAD - gap) / 2
    for i, one in ipairs(list) do
        local line = lines[i] or Line(i)
        local left = single and (WIDE - wide) / 2 or PAD + (i > rows and wide + gap or 0)
        local middle, size = HEAD + ((i - 1) % rows + 0.5) * high, math.min(ICON, high - 2)
        line.rim:SetShown(one.icon ~= nil)
        line.icon:Hide()
        if one.icon then
            Look.Place(line.rim, left - 1, middle - size / 2 - 1, size + 2, size + 2)
            Look.Icon(line.icon, one.icon)
            Look.Place(line.icon, left, middle - size / 2, size, size)
        end
        Look.Tone(line.key, one.icon and Look.GOLD or Look.COLD)
        Controls.Pair(line.name, one.name, line.key, one.key, one.icon and left + size + 9 or left, left + wide, middle, 6,
            9)
    end
    Clear(#list + 1)
    local foot = whole - FOOT / 2 + 2
    yes.Put(its.answer, "RIGHT", WIDE / 2 - 5, foot, { lit = true, least = ANSWER })
    no.Put(W.CANCEL, "LEFT", WIDE / 2 + 5, foot, { least = ANSWER })
    room:Show()
end

-- A text to copy: its head, itself, the line under it, and how high the part is that it stands in, where it is a short one.
function Dialog.Copy(window, head, words, note, high)
    if not room then Make(window) end
    high = high or TEXT
    local whole = HEAD + high + 8 + NOTE + FOOT
    Stand(whole, head, note)
    Clear(1)
    yes:Hide()
    no.Put(W.CLOSE, "LEFT", (WIDE - ANSWER) / 2, whole - FOOT / 2 + 2, { least = ANSWER })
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
function Dialog.Parts()
    return { room = room, plate = plate, lines = lines, yes = yes, no = no, copied = copied }
end
