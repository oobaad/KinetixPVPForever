local _, ns = ...
if not ns.NAME then return end

-- What the window's pages are put together from, besides what the cards need too (Look.lua): the grounds of rows, words and
-- switches to click, boxes to tick, fields to write in, and records.

local Controls = {}
ns.Controls = Controls
local Game, Art, Look = ns.Game, ns.Art, ns.Look

------------------------------------------------------------------ figures

-- A name at the left end of a line and a key at its right, so far apart: both get smaller where there is not room for them,
-- and where that is not enough, the key is left out, not the name cut short.
function Controls.Pair(name, words, key, its, left, right, y, apart, least)
    local wide, last = right - left, 0
    if its then
        local long = Look.Say(key, its, "RIGHT", right, y)
        local scale = (wide - apart - 1) / (Look.Say(name, words, "LEFT", left, y) + long)
        if math.min(name.size, key.size) * math.min(scale, 1) >= least then
            last = apart + Look.Say(key, its, "RIGHT", right, y, scale < 1 and long * scale or nil, least)
        end
    end
    key:SetShown(last > 0)
    local _, cut = Look.Say(name, words, "LEFT", left, y, wide - last, least)
    if not cut or last == 0 then return end
    key:Hide()
    Look.Say(name, words, "LEFT", left, y, wide, least)
end

-- A figure, where there is any: none for nothing; wide, least, and what is given back: as Look.Say has them.
function Controls.Count(text, figure, side, x, y, wide, least)
    if not figure then
        text:Hide()
        return 0
    end
    return Look.Say(text, ns.Thousands(figure), side, x, y, wide, least)
end

-- So many games won and lost, as a record is written: "7–11", the wins in green, the losses in red; nothing where there
-- were none. Put(won, lost, side, x, y, scale): x: their left end ("LEFT"), their right one, or their middle ("MIDDLE"); y:
-- the middle of the line; and how much larger they are. How wide they are.
function Controls.Record(parent, size)
    local its = {}
    for i, color in ipairs({ Look.GREEN, Look.COLD, Look.RED }) do its[i] = Look.Write(parent, size, color) end
    function its.Put(won, lost, side, x, y, scale)
        local parts, large, long = { ns.Thousands(won), "–", ns.Thousands(lost) }, size * (scale or 1), 0
        local some = won + lost > 0
        for i = 1, 3 do
            its[i].size = large
            its[i]:SetShown(some)
            if some then
                long = long + Look.Say(its[i], parts[i], "LEFT", 0, 0)
            end
        end
        if not some then return 0 end
        local apart = large * 0.06
        long = long + 2 * apart
        local at = x - (side == "RIGHT" and long or side == "MIDDLE" and long / 2 or 0)
        for i = 1, 3 do at = at + Look.Say(its[i], parts[i], "LEFT", at, y) + apart end
        return long
    end
    -- Words in its place, in the green of what was won; nil: nothing.
    function its.Say(words, side, x, y, scale)
        its.Hide()
        if not words then return 0 end
        its[1].size = size * (scale or 1)
        its[1]:Show()
        local long = Look.Say(its[1], words, "LEFT", 0, 0)
        Look.Say(its[1], words, "LEFT", x - (side == "RIGHT" and long or side == "MIDDLE" and long / 2 or 0), y)
        return long
    end
    function its.Hide()
        for i = 1, 3 do its[i]:Hide() end
    end
    return its
end

------------------------------------------------------------------ what is clicked

-- A word that is clicked. Put(words, x, y, side, tone): its left or its right end, its middle, its color. How wide it is.
-- Tip() gives its tooltip.
function Controls.Word(parent, size, Click, Tip)
    local word = CreateFrame("Button", nil, parent)
    word.text = Look.Write(word, size, Look.PALE)
    function word.Put(text, x, y, side, tone)
        word.tone = tone
        local long = Look.Say(word.text, text, "LEFT", 5, 10)
        local from = side == "RIGHT" and x - long or x
        Look.Place(word, from - 5, y - 10, long + 10, 20)
        word.Light(word:IsMouseOver())
        return long
    end
    function word.Light(over)
        local tone = over and Look.WHITE or word.tone
        word.text:SetTextColor(tone[1], tone[2], tone[3])
    end
    Look.Tip(word, Tip)
    word:RegisterForClicks("LeftButtonUp")
    ns.Script(word, "OnClick", function() Click(word) end)
    return word
end

-- A word that picks one of several on a page: the one in use is gold, over a line of light. Put(words, x, y, lit, its): its
-- left end, its middle, and of these what it has: most, the room for it, and least, what it takes in any case; pad, more
-- room at its right that belongs to it; tone, its color. How wide it is. Tip() gives its tooltip.
local REACH, LINE = 9, { 1, 0.80, 0.47 }
function Controls.Choice(parent, size, Click, Tip)
    local choice = CreateFrame("Button", nil, parent)
    choice.text = Look.Write(choice, size, Look.PALE)
    choice.line = { Look.Shade(choice, "ARTWORK", 0, "HORIZONTAL", LINE, 0, LINE, 1),
        Look.Shade(choice, "ARTWORK", 0, "HORIZONTAL", LINE, 1, LINE, 0) }
    function choice.Light(over)
        local tone = choice.tone or choice.lit and Look.BRIGHT or over and Look.WHITE or Look.PALE
        choice.text:SetTextColor(tone[1], tone[2], tone[3])
    end
    function choice.Put(words, x, y, lit, its)
        its = its or ns.EMPTY
        choice.lit, choice.tone = lit, its.tone
        local middle = size + 3
        local long = math.max(its.least or 0, (Look.Say(choice.text, words, "LEFT", REACH, middle, its.most, 9)))
        local half = long / 2 + REACH
        choice.long, choice.high = long, 2 * middle
        Look.Place(choice, x - REACH, y - middle, 2 * half + (its.pad or 0), 2 * middle)
        for i = 1, 2 do
            Look.Place(choice.line[i], (i - 1) * half, middle + size - 1, half, 2)
            choice.line[i]:SetShown(lit == true)
        end
        choice.Light(choice:IsMouseOver())
        choice:Show()
        return long
    end
    Look.Tip(choice, Tip or function() end)
    choice:RegisterForClicks("LeftButtonUp")
    ns.Script(choice, "OnClick", function() Click(choice) end)
    return choice
end

-- Several of them side by side. Put(list, picked, side, x, y, room): list: { its key, its word } each, picked: the key of
-- the one in use, nil for none; side and x: where they begin ("LEFT") or end ("RIGHT"); room: how wide they may be, closer
-- to each other for that. How wide they are. Click(key), Tip(key); apart: how far they are from each other, where that is
-- not the usual.
local BETWEEN = 22
function Controls.Switch(parent, size, Click, Tip, apart)
    local switch, USUAL = { choices = {} }, apart or BETWEEN
    function switch.Put(list, picked, side, x, y, room)
        local APART = USUAL
        local long, at = -APART, x
        for i, its in ipairs(list) do
            local choice = switch.choices[i]
            if not choice then
                choice = Controls.Choice(parent, size, function(one) Click(one.key) end,
                    function() return Tip and Tip(choice.key) end)
                switch.choices[i] = choice
            end
            choice.key = its[1]
            long = long + APART + choice.Put(its[2], x, y, its[1] == picked)
        end
        if room and long > room and list[2] then
            local closer = (long - room) / (#list - 1)
            APART, long = APART - closer, room
        end
        if side == "RIGHT" then at = x - long end
        for i, its in ipairs(list) do at = at + switch.choices[i].Put(its[2], at, y, its[1] == picked) + APART end
        for i = #list + 1, #switch.choices do switch.choices[i]:Hide() end
        return math.max(0, long)
    end
    function switch.Hide() switch.Put(ns.EMPTY, nil, "LEFT", 0, 0) end
    return switch
end
-- The small plate that stands for what is Legendary, as on the page Challenges: Put(x, y), its left and its middle.
-- MARK: how wide it is. GLOWS: its ground, from its foot up.
Controls.MARK, Controls.GLOWS = 16, { { 0.36, 0.16, 0.02 }, { 0.56, 0.27, 0.03 } }
local MARK_HIGH = 12
function Controls.Mark(parent)
    local mark = { edge = Look.Flat(parent, "ARTWORK", 0, Look.LEGENDARY, 0.85), back = Look.Flat(parent, "ARTWORK", 1,
        Look.WHITE) }
    function mark.Put(x, y)
        local dot = Game.Dot(parent)
        Look.Place(mark.edge, x, y - MARK_HIGH / 2, Controls.MARK, MARK_HIGH)
        Look.Place(mark.back, x + dot, y - MARK_HIGH / 2 + dot, Controls.MARK - 2 * dot, MARK_HIGH - 2 * dot)
        Look.Fade(mark.back, "VERTICAL", Controls.GLOWS[1], 1, Controls.GLOWS[2], 1)
    end
    return mark
end

-- A box to tick, with the thin edge that the plates and the fields have: an empty one is seen as well as a ticked one.
-- Put(x, middle, state): its left; "on": ticked; "some", of a group: a line in it; "off": empty.
local BOX = 16
Controls.BOX = BOX
function Controls.Box(parent)
    local box = { edge = Look.Flat(parent, "ARTWORK", 0, Look.BRONZE, 0.9),
        back = Look.Flat(parent, "ARTWORK", 1, Look.BLACK), check = Look.Picture(parent, Art.CHECK, "ARTWORK", 3),
        bar = Look.Flat(parent, "ARTWORK", 3, Look.GOLD) }
    function box.Put(x, middle, state)
        local dot, y = Game.Dot(parent), middle - BOX / 2
        box.state = state
        Look.Place(box.edge, x, y, BOX, BOX)
        Look.Place(box.back, x + dot, y + dot, BOX - 2 * dot, BOX - 2 * dot)
        box.edge:Show()
        box.back:Show()
        box.check:SetShown(state == "on")
        Look.Around(box.check, x + BOX / 2 + 1, middle - 0.5, 8.5)
        box.bar:SetShown(state == "some")
        Look.Place(box.bar, x + 4, middle - 1, BOX - 8, 2)
    end
    function box.Hide()
        box.state = nil
        for _, key in ipairs({ "edge", "back", "check", "bar" }) do box[key]:Hide() end
    end
    return box
end

------------------------------------------------------------------ rows

-- The ground of a row in a list, under all else on it: a faint one on every other row, a golden one on the row picked, and
-- light on the one under the pointer. row.Ground(wide, high, lit, faint, strength): of the golden one, less for a large row.
function Controls.Ground(row)
    local ground, light = Look.Flat(row, "BACKGROUND", 0, Look.WHITE), Look.Flat(row, "BACKGROUND", 1, Look.WHITE, 0.05)
    function row.Light(on) light:SetShown(on) end
    function row.Ground(wide, high, lit, faint, strength)
        row.lit = lit
        ground:SetShown(lit or faint == true)
        Look.Tint(ground, lit and Look.GOLD or Look.WHITE, lit and (strength or 0.18) or 0.035)
        for _, piece in ipairs({ ground, light }) do Look.Place(piece, 0, 0, wide, high) end
        row.Light(row:IsMouseOver())
    end
end

-- An icon with a thin edge around it, in a color. Put(file, x, y, size, tone, gray): its left, its top, how large the icon
-- itself is; its edge's color, bronze by itself.
function Controls.Thing(parent, layer, sub)
    local thing = { edge = Look.Flat(parent, layer or "ARTWORK", sub or 0, Look.BRONZE),
        dark = Look.Flat(parent, layer or "ARTWORK", (sub or 0) + 1, Look.BLACK),
        icon = Look.Picture(parent, nil, layer or "ARTWORK", (sub or 0) + 2) }
    function thing.Put(file, x, y, size, tone, gray)
        local rim = size >= 30 and 1.5 or 1
        Look.Icon(thing.icon, file or Look.UNKNOWN)
        Look.Tint(thing.edge, tone or Look.BRONZE)
        thing.icon:SetDesaturation(gray and 1 or 0)
        Look.Tint(thing.icon, gray and { 0.6, 0.6, 0.6 } or Look.WHITE)
        Look.Place(thing.edge, x - rim, y - rim, size + 2 * rim, size + 2 * rim)
        for _, piece in ipairs({ thing.dark, thing.icon }) do Look.Place(piece, x, y, size, size) end
        for _, piece in ipairs({ thing.edge, thing.dark }) do piece:Show() end
    end
    function thing.Hide()
        for _, piece in ipairs({ thing.edge, thing.dark, thing.icon }) do piece:Hide() end
    end
    return thing
end
------------------------------------------------------------------ what is written in

-- A field to write in, so many letters at most, for as long as it has the keyboard: until Escape, or a click elsewhere.
-- Put(x, y, wide): its left end, its middle, how wide it is; its first letter stands so far in (inset). Lost(): the
-- keyboard goes elsewhere; Enter(): that key. Its hint, what is written in it while it is empty, is for the page to place.
local writing, lost                      -- the field that has the keyboard, and when one lost it last
function Controls.Field(parent, letters, inset, Lost, Enter)
    local field = CreateFrame("EditBox", nil, parent)
    field:SetAutoFocus(false)
    field:SetMaxLetters(letters)
    field.hint = Look.Write(field, Look.PLAIN, Look.GRAY)
    field.hint:Hide()
    field.inset = inset
    field:SetFont(field.hint.file, Look.PLAIN, "")
    field:SetTextColor(Look.CREAM[1], Look.CREAM[2], Look.CREAM[3])
    field:SetTextInsets(inset, 9, 0, 0)
    field.back, field.rim = Look.Flat(field, "BACKGROUND", 0, Look.BLACK, 0.5), Look.Rim(field, "BORDER", Look.BRONZE)
    -- Put(x, y, wide, high): its left end, its middle; as high as a plate where that is not told.
    function field.Put(x, y, wide, high)
        field.wide, field.high = wide, high or Look.PLATE
        Look.Place(field, x, y - field.high / 2, wide, field.high)
        Look.Place(field.back, 0, 0, wide, field.high)
        field.Light()
    end
    -- field.tone: another color for its edge and its words than its own, as where what is written can not be had.
    function field.Light()
        local tone = field.tone or Look.CREAM
        field:SetTextColor(tone[1], tone[2], tone[3])
        if field.wide then field.rim.Put(field.wide, field.high, field:HasFocus() and 1 or 0.6, field.tone) end
    end
    ns.Script(field, "OnEditFocusGained", function()
        writing = field
        field.Light()
    end)
    ns.Script(field, "OnEditFocusLost", function()
        writing, lost = nil, GetTime()
        field.Light()
        if Lost then Lost() end
    end)
    ns.Script(field, "OnEscapePressed", function() field:ClearFocus() end)
    ns.Script(field, "OnEnterPressed", Enter or function() field:ClearFocus() end)
    ns.On({ "GLOBAL_MOUSE_DOWN" }, function()
        if field:HasFocus() and not field:IsMouseOver() then field:ClearFocus() end
    end)
    return field
end

-- A field to search in, so many letters at most, as wide on every page that has one. Stand(right, y): its right end and its
-- middle. Sought(): what is looked for, nil for nothing. Tip() gives its tooltip; Changed(): something else is in it now.
-- The cross at its end, there while something is in it, empties it.
local SEARCH, HINT = 160, 12
function Controls.Search(parent, letters, Tip, Changed)
    local field = Controls.Field(parent, letters, HINT)
    local cross = CreateFrame("Button", nil, field)
    field.cross, cross.art = cross, Look.Picture(cross, Art.CROSS, "ARTWORK")
    function field.Sought()
        local words = field:GetText()
        return words:find("%S") and words or nil
    end
    local function Light() Look.Tint(cross.art, cross:IsMouseOver() and Look.WHITE or Look.PALE) end
    function field.Stand(right, y)
        field.Put(right - SEARCH, y, SEARCH)
        Look.Say(field.hint, ns.W.SEARCH_HERE, "LEFT", HINT, Look.PLATE / 2, SEARCH - 2 * HINT, Look.SMALL)
        field.hint:SetShown(field:GetText() == "")
        cross:SetShown(field:GetText() ~= "")
        Look.Place(cross, SEARCH - Look.PLATE, 0, Look.PLATE, Look.PLATE)
        Look.Around(cross.art, Look.PLATE / 2, Look.PLATE / 2, 4)
        Light()
    end
    Look.Tip(field, function() return not field:HasFocus() and Tip() or nil end)
    ns.Script(field, "OnTextChanged", Changed)
    ns.Script(cross, "OnEnter", Light)
    ns.Script(cross, "OnLeave", Light)
    ns.Script(cross, "OnClick", function() field:SetText("") end)
    return field
end

-- Whether something is being written, or was until this very moment: then the key pressed is not the window's.
function Controls.Writing() return writing ~= nil or lost == GetTime() end

-- A text to be copied, in a part of the parent that scrolls: all of it is marked as it comes into view and at each click, so
-- that the keys for copying take it; what is typed changes nothing. Put(words, x, y, wide, high). Done(): Escape.
function Controls.Copied(parent, size, Done)
    local pane = CreateFrame("ScrollFrame", nil, parent)
    local field = Controls.Field(pane, 0, 6)
    pane.field, pane.words = field, ""
    field:SetMultiLine(true)
    field:SetFont(field.hint.file, size, "")
    field:SetTextInsets(8, 8, 6, 6)
    field.back:Hide()
    for _, line in ipairs(field.rim) do line:Hide() end
    field.Light = function() end
    pane.back, pane.rim = Look.Flat(pane, "BACKGROUND", 0, Look.BLACK, 0.5), Look.Rim(pane, "BORDER", Look.BRONZE)
    pane:SetScrollChild(field)
    local function Mark() field:HighlightText() end
    ns.Script(field, "OnTextChanged", function(_, user)
        if not user then return end
        field:SetText(pane.words)
        Mark()
    end)
    ns.Script(field, "OnMouseUp", Mark)
    ns.Script(field, "OnEscapePressed", function()
        field:ClearFocus()
        Done()
    end)
    pane:EnableMouseWheel(true)
    ns.Script(pane, "OnMouseWheel", function(_, turn)
        local to = pane:GetVerticalScroll() - turn * 3 * size
        pane:SetVerticalScroll(math.max(0, math.min(to, pane:GetVerticalScrollRange())))
    end)
    function pane.Put(words, x, y, wide, high)
        pane.words = words
        Look.Place(pane, x, y, wide, high)
        Look.Place(pane.back, 0, 0, wide, high)
        pane.rim.Put(wide, high, 0.6)
        field:SetWidth(wide)
        field:SetText(words)
        pane:SetVerticalScroll(0)
        pane:Show()
        field:SetFocus()
        Mark()
    end
    return pane
end
