local _, ns = ...

-- The pieces the cards and the window are drawn with: pictures and the game's newer art, light and shade, the battlegrounds'
-- paintings, writing, tooltips, plates to click; the colors, the sizes of writing and the places every page keeps to. What
-- the window's pages alone need is in its own folder (Controls.lua). Each piece is made once and given what it shows as
-- often as the window is drawn. Places are in the window's units: so far to the right and so far down from the top left of
-- what the piece stands in.

local Look = {}
ns.Look = Look
local Game, Art = ns.Game, ns.Art

-- Whether he wants the window with nothing in it but what it tells (Switches.lua): nobody on the stage, no paintings, and
-- what is written there right under the menu.
function ns.Minimal() return ns.db ~= nil and ns.db.minimal == true end

local function Color(hex)
    local color = {}
    for part in hex:gmatch("%x%x") do color[#color + 1] = tonumber(part, 16) / 255 end
    return color
end
-- The window's size; how wide its left part is, the stage (Stage.lua), and where what is written on that begins and ends;
-- where the pages at its right begin and end; how far in what the edge holds begins, and where the menu along its top ends
-- (Tabs.lua); and how far in the edge's metal ends, for a shade that lies over it.
Look.WIDE, Look.HIGH, Look.PART, Look.SIDE, Look.END = 1040, 600, 489, 32, 468
Look.LEFT, Look.RIGHT, Look.RIM, Look.MENU, Look.METAL = 512, 1016, 3, 50, 6.5
-- The same on every page: the middle of its first line, which has what there is to choose from there, or the heads of its
-- columns; where the list under that begins; and where all of it ends.
Look.FIRST, Look.TOP, Look.FOOT = 84, 98, 580
-- The five sizes all writing has: a label, what is read, a name, a title or a figure, and the one that comes first.
Look.SMALL, Look.PLAIN, Look.LARGE, Look.BIG, Look.GREAT = 12, 15, 18, 28, 40
Look.NIGHT = Color("0d0a14")                             -- the window's ground
Look.GOLD, Look.BRIGHT, Look.CREAM = Color("ffd27d"), Color("ffdf9a"), Color("f6ecd9")
Look.PALE, Look.COLD, Look.GRAY = Color("cfc6d8"), Color("b0a8bd"), Color("8f879b")
Look.BRONZE = Color("8a6a43")                            -- the edge of a plate, a slot and the rank's bar
Look.WHITE, Look.BLACK = { 1, 1, 1 }, { 0, 0, 0 }
Look.WARM = { 1, 0.745, 0.353 }                          -- the ground of what is on, or in use
Look.UNKNOWN = 134400                                    -- the picture of what the game has none for
Look.RARE, Look.EPIC = Color("4a9dff"), Color("c07bff")  -- the game's colors for these, a little lighter on this ground
Look.LEGENDARY, Look.EMBER = Color("ff8000"), Color("cc6b0f")    -- the game's own for that; and of one not reached yet
Look.GREEN, Look.RED = { 0.45, 0.88, 0.45 }, { 1, 0.45, 0.38 }   -- a game won and one lost; more and less
local BLANK, DISC = "Interface\\Buttons\\WHITE8X8", "Interface\\CharacterFrame\\TempPortraitAlphaMask"

function Look.Place(piece, x, y, wide, high)
    piece:ClearAllPoints()
    piece:SetPoint("TOPLEFT", piece:GetParent(), "TOPLEFT", x, -y)
    if wide then piece:SetSize(wide, high) end
end

-- A frame of a page's own inside another, above what that is made of; level: how far above.
function Look.Room(parent, level)
    local room = CreateFrame("Frame", nil, parent)
    room:SetAllPoints(parent)
    room:SetFrameLevel(parent:GetFrameLevel() + (level or 1))
    return room
end

-- The color of a standing, by its level.
local GOOD, KNOWN, HATED = { 0.522, 0.820, 0.451 }, { 0.910, 0.776, 0.420 }, { 0.871, 0.404, 0.302 }
function Look.Standing(level) return level > 4 and GOOD or level == 4 and KNOWN or HATED end

------------------------------------------------------------------ pictures

-- A picture given its file. Whether the game has it; one it has not is remembered with the log, to be found there, and not
-- shown.
function Look.Show(picture, file)
    local there = picture:SetTexture(file) ~= false
    if not there and ns.char then
        ns.char.refused = ns.char.refused or {}
        ns.char.refused[file] = true
    end
    picture:SetShown(there)
    return there
end

function Look.Picture(parent, file, layer, sub)
    local picture = parent:CreateTexture(nil, layer or "ARTWORK", nil, sub or 0)
    if file then Look.Show(picture, file) end
    return picture
end

function Look.Tint(piece, color, alpha) piece:SetVertexColor(color[1], color[2], color[3], alpha or 1) end

-- A plain color.
function Look.Flat(parent, layer, sub, color, alpha)
    local picture = Look.Picture(parent, BLANK, layer, sub)
    Look.Tint(picture, color, alpha)
    return picture
end

-- From one color and strength to another: way "HORIZONTAL" from left to right, "VERTICAL" from the bottom up.
function Look.Fade(picture, way, color, from, other, to)
    picture:SetGradient(way, CreateColor(color[1], color[2], color[3], from), CreateColor(other[1], other[2], other[3], to))
end
function Look.Shade(parent, layer, sub, way, color, from, other, to)
    local shade = Look.Picture(parent, BLANK, layer, sub)
    Look.Fade(shade, way, color, from, other, to)
    return shade
end

-- A round light, or a soft shadow: so far around a place, at its middle so strong.
function Look.Glow(parent, layer, sub, color, strength)
    local glow = Look.Picture(parent, Art.GLOW, layer, sub)
    Look.Tint(glow, color, strength)
    return glow
end
function Look.Around(piece, x, y, wide, high)
    high = high or wide
    Look.Place(piece, x - wide, y - high, 2 * wide, 2 * high)
end

-- A picture cut to the circle it holds.
function Look.Round(picture)
    local mask = picture:GetParent():CreateMaskTexture()
    mask:SetTexture(DISC, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(picture)
    picture:AddMaskTexture(mask)
end

-- An icon's file without its own thin edge.
function Look.Icon(picture, file)
    Look.Show(picture, file)
    picture:SetTexCoord(0.08, 0.92, 0.08, 0.92)
end

-- The thinnest line the screen can draw, all round a piece. Put(wide, high, strength, tone): how large that is; tone:
-- another color than its own.
function Look.Rim(parent, layer, color)
    local rim = {}
    for i = 1, 4 do rim[i] = Look.Flat(parent, layer, 1, color) end
    function rim.Put(wide, high, strength, tone)
        local dot = Game.Dot(parent)
        Look.Place(rim[1], 0, 0, wide, dot)
        Look.Place(rim[2], 0, high - dot, wide, dot)
        Look.Place(rim[3], 0, dot, dot, high - 2 * dot)
        Look.Place(rim[4], wide - dot, dot, dot, high - 2 * dot)
        for i = 1, 4 do Look.Tint(rim[i], tone or color, strength) end
    end
    return rim
end

-- Where a piece of the game's newer art is. The window's edge is looked at twice (Art.KNOWN).
local function Find(name)
    local told, known = Game.Piece(name), Art.KNOWN[name]
    if known and not (told and told.shape and math.abs(told.shape / known.shape - 1) < 0.02) then return known end
    return told
end

-- A picture given a piece of the game's newer art by its name, or the part of that from a to b across and from c to d down,
-- as shares of it: mirrored where b is before a, or d above c.
function Look.Cut(picture, name, a, b, c, d)
    local piece = Find(name)
    if not piece then return picture:Hide() end
    Look.Show(picture, piece.file)
    local left, top, wide, high = piece[1], piece[3], piece[2] - piece[1], piece[4] - piece[3]
    picture:SetTexCoord(left + wide * (a or 0), left + wide * (b or 1), top + high * (c or 0), top + high * (d or 1))
end
function Look.Piece(parent, name, layer, sub, a, b, c, d)
    local picture = Look.Picture(parent, nil, layer, sub)
    Look.Cut(picture, name, a, b, c, d)
    return picture
end

------------------------------------------------------------------ the battlegrounds' paintings

-- A battleground's painting in a place: the picture, and itself over it as light. fading: it is gone at its right end, from
-- that share of its width on. Put(key, part, x, y, wide, high, dim): of which battleground, which part of its painting
-- (line, row, wide), where, and how bright; under 0.8 it loses most of its colors too. None in the minimal view.
function Look.Painting(parent, layer, sub, fading)
    local painting = { whole = {}, ends = {} }
    for i = 1, 2 do
        painting.whole[i] = Look.Picture(parent, nil, layer, sub + i - 1)
        painting.ends[i] = fading and Look.Picture(parent, nil, layer, sub + i - 1) or nil
    end
    painting.whole[2]:SetBlendMode("ADD")
    if fading then painting.ends[2]:SetBlendMode("ADD") end

    function painting.Put(key, part, x, y, wide, high, dim)
        if ns.Minimal() then return painting.Hide() end
        local face = Art.Face(key)
        local middle, top, foot = face[part][1], face[part][2], face[part][3]
        local across, at, flip = math.min(1, (foot - top) * wide / high / face.shape), face[part].at or 0.5, face[part].flip
        local from = math.min(math.max(0, middle - across * (flip and 1 - at or at)), 1 - across)
        local function U(share) return from + across * (flip and 1 - share or share) end
        local pale = dim < 0.8 and 0.85 or 0
        local gray = 0.3 * face.color[1] + 0.59 * face.color[2] + 0.11 * face.color[3]
        local color = {}
        for i = 1, 3 do color[i] = dim * (face.color[i] + (gray - face.color[i]) * pale) end
        local solid = fading or 1
        for i = 1, 2 do
            local picture, its, strength = painting.whole[i], painting.ends[i], i == 1 and 1 or face.light
            Look.Show(picture, face.file)
            picture:SetTexCoord(U(0), U(solid), top, foot)
            picture:SetDesaturation(face.plain and 1 or pale)
            Look.Tint(picture, color, strength)
            Look.Place(picture, x, y, wide * solid, high)
            if its then
                Look.Show(its, face.file)
                its:SetTexCoord(U(solid), U(1), top, foot)
                its:SetDesaturation(face.plain and 1 or pale)
                Look.Fade(its, "HORIZONTAL", color, strength, color, 0)
                Look.Place(its, x + wide * solid, y, wide * (1 - solid), high)
            end
        end
    end
    function painting.Hide()
        for i = 1, 2 do
            painting.whole[i]:Hide()
            if fading then painting.ends[i]:Hide() end
        end
    end
    return painting
end

------------------------------------------------------------------ writing

-- Writing in the game's own font, or in another one of its.
function Look.Write(parent, size, color, font)
    local text = parent:CreateFontString(nil, "OVERLAY", font or "GameFontNormal")
    text.file, text.size = text:GetFont(), size
    text:SetShadowOffset(1, size < 24 and -1 or -2)
    text:SetShadowColor(0, 0, 0, 0.9)
    text:SetTextColor(color[1], color[2], color[3])
    text:SetWordWrap(false)
    return text
end
function Look.Tone(text, color) text:SetTextColor(color[1], color[2], color[3]) end
-- Words in a color within a line, by the game's own signs for one; and "14–3" so, what was won green, what was lost red.
function Look.Signed(words, color)
    local hue = {}
    for i = 1, 3 do hue[i] = ("%02x"):format(math.floor(color[i] * 255 + 0.5)) end
    return "|cff" .. table.concat(hue) .. words .. "|r"
end
function Look.Scored(won, lost)
    return Look.Signed(ns.Thousands(won), Look.GREEN) .. "–" .. Look.Signed(ns.Thousands(lost), Look.RED)
end
-- So much gold, out of copper, as the game writes it: each number with its coin, as high as the letters beside it, and none
-- for what there is none of; or with a letter, where the game writes those. Of the three the two largest: silver with gold,
-- up to a hundred of that, and copper with silver.
local COPPERS, WHOLE, COIN = { 10000, 100, 1 }, 100, "|T%s:0:0:2:0|t"
function Look.Gold(copper)
    local least = copper >= WHOLE * COPPERS[1] and COPPERS[1] or copper >= COPPERS[1] and COPPERS[2] or COPPERS[3]
    local left, letters, words = math.floor(copper / least + 0.5) * least, Game.Letters(), {}
    for i, worth in ipairs(COPPERS) do
        local many = math.floor(left / worth)
        left = left - many * worth
        if many > 0 or i == #COPPERS and #words == 0 then
            words[#words + 1] = ns.Thousands(many) .. (letters and ns.W.METALS[i] or COIN:format(Art.COINS[i]))
        end
    end
    return table.concat(words, " ")
end

function Look.Long(text) return text:GetUnboundedStringWidth() end

-- The largest size, in halves and down to least, at which something is no wider than wide: Long(size) writes it so and tells
-- how wide it is then; long: how wide it is at that size. Each letter stands on whole pixels, so that a line does not get
-- narrower by as much as its size: it is measured again until it fits. How wide it is, and its size.
function Look.Fit(size, long, wide, least, Long)
    if long <= wide or size <= least then return long, size end
    size = math.max(least, math.floor(size * wide / long * 2) / 2)
    long = Long(size)
    while long > wide and size > least do
        size = math.max(least, size - 0.5)
        long = Long(size)
    end
    return long, size
end

-- Its words, at a place: x where they begin ("LEFT"), have their middle ("CENTER") or end ("RIGHT"), y the middle of the
-- line. Where they are wider than wide they are written smaller, down to least, and after that cut short. How wide they are,
-- and whether they were cut.
function Look.Say(text, words, side, x, y, wide, least)
    local size = text.size
    text:SetWidth(0)
    text:SetFont(text.file, size, "")
    text:SetText(words)
    local long, cut = Look.Long(text), false
    if wide and long > wide then
        if least then
            long, size = Look.Fit(size, long, wide, least, function(now)
                text:SetFont(text.file, now, "")
                return Look.Long(text)
            end)
        end
        cut = long > wide
        if cut then text:SetWidth(wide) end
    end
    text:SetJustifyH(side)
    text:ClearAllPoints()
    text:SetPoint(side, text:GetParent(), "TOPLEFT", x, -y)
    text:Show()
    return cut and wide or long, cut, size
end

-- Words over as many lines as they take: Put(words, x, y, wide, step): x their left, y the middle of the first line, step
-- from one to the next. Where the last one stands. No word is left alone in the last one. Hide().
local ALONE = 0.2                                   -- so short a last line, of the whole width, gets more words
function Look.Lines(parent, size, color)
    local lines = {}
    local function Line(i)
        lines[i] = lines[i] or Look.Write(parent, size, color)
        lines[i]:SetWidth(0)
        lines[i]:SetFont(lines[i].file, size, "")
        return lines[i]
    end
    function lines.Put(words, x, y, wide, step, again)
        local all, held, text = {}, nil, Line(1)
        for word in words:gmatch("%S+") do
            local longer = held and held .. " " .. word or word
            text:SetText(longer)
            if held and Look.Long(text) > wide then
                all[#all + 1], held = held, word
            else
                held = longer
            end
        end
        all[#all + 1] = held
        text:SetText(held or "")
        if #all > 1 and not again and Look.Long(text) < ALONE * wide then
            return lines.Put(words, x, y, wide * (1 - ALONE / #all), step, true)
        end
        for i, its in ipairs(all) do Look.Say(Line(i), its, "LEFT", x, y + (i - 1) * step) end
        for i = #all + 1, #lines do lines[i]:Hide() end
        return y + (#all - 1) * step
    end
    function lines.Hide() lines.Put("", 0, 0, 1, 0) end
    return lines
end

------------------------------------------------------------------ the mouse

local under                              -- the piece with a tooltip the pointer is on

-- A tooltip for a piece of the window: lines of words, or pairs of a word and its figure, the first one white; or an item's
-- own, where the lines have its number (item), or that of the place he wears it in (worn). Those after the first are broken
-- where they get long, if it says so (long).
-- Tip(): the lines as they stand now, nil for none. piece.Light(on), where it has one, hears of the pointer coming, going.
function Look.Tip(piece, Tip)
    local function Quiet()
        if GameTooltip:IsOwned(piece) then GameTooltip:Hide() end
    end
    function piece.Tell()
        local lines = Tip()
        if not lines then return Quiet() end
        GameTooltip:SetOwner(piece, "ANCHOR_RIGHT")
        Look.Tell(lines)
    end
    piece:EnableMouse(true)
    ns.Grip(piece)
    ns.Script(piece, "OnEnter", function()
        under = piece
        if piece.Light then piece.Light(true) end
        piece.Tell()
    end)
    ns.Script(piece, "OnLeave", function()
        if under == piece then under = nil end
        if piece.Light then piece.Light(false) end
        Quiet()
    end)
end

-- The game's tooltip, whose it is being settled, given its lines and shown. A line is words; two side by side; words that
-- may take more lines, { words, long = true }; or { words, tone = a color }.
function Look.Tell(lines)
    if lines.item then GameTooltip:SetItemByID(lines.item) end
    if lines.worn then GameTooltip:SetInventoryItem("player", lines.worn) end
    if lines.link then GameTooltip:SetHyperlink(lines.link) end
    local own = lines.item or lines.worn or lines.link
    for i, line in ipairs(lines) do
        if type(line) == "table" and line.tone and line[2] then
            GameTooltip:AddDoubleLine(line[1], line[2], 1, 0.82, 0, line.tone[1], line.tone[2], line.tone[3])
        elseif type(line) == "table" and line.tone then
            GameTooltip:AddLine(line[1], line.tone[1], line.tone[2], line.tone[3], lines.long)
        elseif type(line) == "table" and line.long then
            GameTooltip:AddLine(line[1], 1, 0.82, 0, true)
        elseif type(line) == "table" then
            GameTooltip:AddDoubleLine(line[1], line[2], 1, 0.82, 0, 1, 1, 1)
        elseif i == 1 and not own then
            GameTooltip:AddLine(line, 1, 1, 1)
        else
            GameTooltip:AddLine(line, 1, 0.82, 0, lines.long)
        end
    end
    GameTooltip:Show()
end

-- The piece under the pointer may tell of something else now, as after a click or a scroll, and its tooltip with it; or be
-- gone, whether or not the game says so. Another's tooltip is left alone.
function Look.Retell()
    if not under then return end
    if not under:IsVisible() then
        under:GetScript("OnLeave")(under)
    elseif GameTooltip:IsOwned(under) or not GameTooltip:IsShown() then
        under.Tell()
    end
end

-- A place that tells of what is drawn there, under the pointer. Put(x, y, wide, high): where. It is made before what is
-- to be clicked there, or stands under that.
function Look.Over(parent, Tip, Click)
    local over = CreateFrame(Click and "Button" or "Frame", nil, parent)
    Look.Tip(over, Tip)
    if Click then
        over:RegisterForClicks("LeftButtonUp")
        ns.Script(over, "OnClick", Click)
    end
    function over.Put(x, y, wide, high)
        Look.Place(over, x, y, wide, high)
        over:Show()
    end
    return over
end

-- One of the game's own sounds, of a kind that has its switch (Switches.lua): "alert", "ask" or "rank"; else a click's.
function Look.Sound(name, kind)
    if not ns.Wants("sound:" .. (kind or "click")) then return end
    if PlaySound and SOUNDKIT and SOUNDKIT[name] then PlaySound(SOUNDKIT[name]) end
end

------------------------------------------------------------------ what is clicked

-- A number in a small disc of gold on a piece. Put(many, x, y): where its middle is; none for nothing.
local DISC_HIGH = 16
function Look.Badge(parent)
    local badge = Look.Room(parent, 2)
    badge.dark, badge.disc = Look.Flat(badge, "BACKGROUND", 0, Look.NIGHT), Look.Flat(badge, "BACKGROUND", 1, Look.GOLD)
    badge.many = Look.Write(badge, 12, Look.NIGHT)
    badge.many:SetShadowColor(0, 0, 0, 0)
    Look.Round(badge.dark)
    Look.Round(badge.disc)
    function badge.Put(many, x, y)
        badge:SetShown(many > 0)
        if many == 0 then return end
        Look.Around(badge.dark, x, y, DISC_HIGH / 2 + 1.5)
        Look.Around(badge.disc, x, y, DISC_HIGH / 2)
        Look.Say(badge.many, tostring(many), "CENTER", x, y, DISC_HIGH - 5, 9)
    end
    badge:Hide()
    return badge
end

-- What can not be done now is seen, but dim, and does not hear the mouse.
function Look.Dim(piece, dim)
    piece:SetAlpha(dim and 0.38 or 1)
    piece:EnableMouse(not dim)
end

-- A small plate with a word on it, to be clicked; Tip() gives its tooltip, where it has one. Put(words, side, x, y, its):
-- its left or its right end, its middle, and of these what it has: lit, as the one that comes first; least and most, how
-- wide it is, or wide, where it is that wide whatever it says, its words written smaller for it; high, for a lower one; pad,
-- the room at either side of its words; tone, their color. Low(words, right, y, lit): in a row of one line, where each is as
-- wide as the next one's.
local PLATE, PAD, LEAST = 26, 14, 11
local LOW, NARROW, LESS = 22, 76, 8
local DARK, WARM = { Color("16121d"), Color("241f2b") }, { Color("2a2016"), Color("4a3a24") }
Look.PLATE, Look.NARROW = PLATE, NARROW
function Look.Chip(parent, Click, Tip)
    local chip = CreateFrame("Button", nil, parent)
    chip.wide, chip.high = PLATE, PLATE
    chip.back = Look.Flat(chip, "BACKGROUND", 0, Look.WHITE)
    chip.light = Look.Flat(chip, "BACKGROUND", 1, Look.WHITE, 0.07)
    chip.rim, chip.text = Look.Rim(chip, "BORDER", Look.BRONZE), Look.Write(chip, Look.PLAIN, Look.CREAM)
    function chip.Light(over)
        local ground = chip.lit and WARM or DARK
        Look.Tone(chip.text, chip.tone or over and Look.WHITE or chip.lit and Look.BRIGHT or Look.CREAM)
        Look.Fade(chip.back, "VERTICAL", ground[1], 1, ground[2], 1)
        chip.light:SetShown(over)
        chip.rim.Put(chip.wide, chip.high, (chip.lit or over) and 0.95 or 0.6)
    end
    function chip.Put(words, side, x, y, its)
        its = its or ns.EMPTY
        chip.lit, chip.tone, chip.high = its.lit, its.tone, its.high or PLATE
        local high, pad, least = chip.high, 2 * (its.pad or PAD), its.wide and LEAST
        local room = its.wide or its.most
        room = room and room - pad
        chip.wide = math.max(its.wide or its.least or 0, Look.Say(chip.text, words, "LEFT", 0, high / 2, room, least) + pad)
        Look.Place(chip, side == "RIGHT" and x - chip.wide or x, y - high / 2, chip.wide, high)
        Look.Place(chip.back, 0, 0, chip.wide, high)
        Look.Place(chip.light, 0, 0, chip.wide, high)
        Look.Say(chip.text, words, "CENTER", chip.wide / 2, high / 2, room, least)
        chip.Light(chip:IsMouseOver())
        chip:Show()
    end
    function chip.Low(words, right, y, lit)
        chip.Put(words, "RIGHT", right, y, { wide = NARROW, high = LOW, pad = LESS, lit = lit })
    end
    Look.Tip(chip, Tip or function() end)
    chip:RegisterForClicks("LeftButtonUp")
    ns.Script(chip, "OnClick", Click)
    return chip
end
