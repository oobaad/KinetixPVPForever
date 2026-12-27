local _, ns = ...
if not ns.NAME then return end

-- A pen draws on a frame: words, pictures, bars, buttons and what else a page is made of, each with one call:
--
--     pen:Text("6 {of} 9", "CENTER", 300, 35, Style.FIGURE)
--
-- What is drawn anew is drawn from the start: pen:Start(), then all there is to see, then pen:Done(). The pieces stay and
-- are used again, in the order they are asked for, so a pen only ever makes as many as were in view at once. Places are in
-- the window's units, so far to the right and so far down from the top left of the frame; y is the middle of a line, and
-- the top of all that has a height. Words are "LEFT", "CENTER" or "RIGHT" of their x. What can be clicked has Click(), what
-- tells something under the pointer has Tip(), which gives the lines of a tooltip (Look.Tell).

local Pen = {}
Pen.__index = Pen
ns.Pen = Pen
local Look, Style, Art, Game = ns.Look, ns.Style, ns.Art, ns.Game

local MAKE = {}                                     -- what makes a piece of each kind: MAKE.kind(frame, level)

function Pen.New(frame) return setmetatable({ frame = frame, pools = {} }, Pen) end
function Pen:Start()
    for _, pool in pairs(self.pools) do pool.used = 0 end
end
function Pen:Done()
    for _, pool in pairs(self.pools) do
        for i = pool.used + 1, #pool do pool[i]:Hide() end
    end
end
-- The next piece of a kind; level: one that lies over those of its kind with a lower one.
local function Take(pen, kind, level)
    local key = level and kind .. level or kind
    local pool = pen.pools[key]
    if not pool then
        pool = { used = 0 }
        pen.pools[key] = pool
    end
    pool.used = pool.used + 1
    local piece = pool[pool.used]
    if not piece then
        piece = MAKE[kind](pen.frame, level or 0)
        pool[pool.used] = piece
    end
    return piece
end
-- Several pictures that are one piece.
local function Hide(piece) for _, its in ipairs(piece) do its:Hide() end end

------------------------------------------------------------------ grounds

function MAKE.flat(frame, level) return Look.Flat(frame, "BORDER", level, Look.WHITE) end
function MAKE.fade(frame, level) return Look.Picture(frame, "Interface\\Buttons\\WHITE8X8", "BACKGROUND", 4 + level) end

-- A plain color.
function Pen:Flat(x, y, wide, high, color, alpha, level)
    local flat = Take(self, "flat", level)
    Look.Tint(flat, color, alpha)
    Look.Place(flat, x, y, wide, high)
    flat:Show()
end
-- A color that comes or goes: way "HORIZONTAL" from left to right, "VERTICAL" from the bottom up; from one strength to
-- another; other: into another color.
function Pen:Fade(x, y, wide, high, way, color, from, to, other, level)
    local fade = Take(self, "fade", level)
    Look.Fade(fade, way, color, from, other or color, to)
    Look.Place(fade, x, y, wide, high)
    fade:Show()
end
-- A line of light under what is picked, that goes out to both its ends.
function Pen:Line(x, y, wide)
    self:Fade(x, y, wide / 2, 2, "HORIZONTAL", Style.GOLD, 0, 1, nil, 2)
    self:Fade(x + wide / 2, y, wide / 2, 2, "HORIZONTAL", Style.GOLD, 1, 0, nil, 2)
end
-- The thinnest line there is around a box, over a ground where that has a color.
function MAKE.box(frame)
    local box = { Look.Flat(frame, "BORDER", 0, Look.WHITE) }
    box.rim = Look.Rim(frame, "BORDER", Style.EDGE)
    for i = 1, 4 do box[i + 1] = box.rim[i] end
    box.Hide = Hide
    return box
end
function Pen:Box(x, y, wide, high, color, alpha, edge)
    local box, dot = Take(self, "box"), Game.Dot(self.frame)
    Look.Tint(box[1], color or Look.BLACK, color and (alpha or 1) or 0)
    for i, its in ipairs({ { x, y, wide, high }, { x, y, wide, dot }, { x, y + high - dot, wide, dot },
        { x, y + dot, dot, high - 2 * dot }, { x + wide - dot, y + dot, dot, high - 2 * dot } }) do
        Look.Place(box[i], its[1], its[2], its[3], its[4])
        if i > 1 then Look.Tint(box[i], edge or Style.EDGE) end
        box[i]:Show()
    end
end

------------------------------------------------------------------ writing

-- What stands in braces is what matters less, and smaller: "6 {of} 9", "25 {kills}". So large it is, by the size of the
-- rest; and so far under the middle of a line its letters stand, as a share of their size: all of a line stand on one line.
local LESS = { [Style.GREAT] = 34, [Style.TITLE] = Style.LINE }
local FOOT, SPACE = 0.3575, 0.26
function MAKE.text(frame) return Look.Write(frame, Style.SMALL, Style.CREAM) end

-- One piece of a line; how wide it is, and whether it was cut.
local function Say(text, words, side, x, y, size, color, wide, least)
    text.size = size
    text:SetShadowOffset(1, size < 24 and -1 or -2)
    Look.Tone(text, color)
    return Look.Say(text, words, side, x, y, wide, least)
end

-- Words, or a number, at a place. How wide they are, and whether they were cut short. its: wide: the room for them: they get
-- smaller where it is too little, down to least, and are cut after that; small: how large the words in braces are, where
-- that is not as told above; dim: their color.
function Pen:Text(words, side, x, y, size, color, its)
    its, color = its or ns.EMPTY, color or Style.CREAM
    if type(words) == "number" then words = ns.Thousands(words) end
    local least = its.wide and (its.least or math.max(12, size - 3)) or nil
    if not words:find("{", 1, true) then
        return Say(Take(self, "text"), words, side, x, y, size, color, its.wide, least)
    end
    local parts, long, gap, small = {}, 0, 0, its.small or LESS[size] or Style.SMALL
    local function Add(some, dim)
        local before, inner, after = some:match("^(%s*)(.-)(%s*)$")
        if before ~= "" or inner == "" and after ~= "" then gap = SPACE * size end
        if inner == "" then return end
        local part = { text = Take(self, "text"), words = inner, dim = dim, gap = #parts > 0 and gap or 0 }
        part.long = Say(part.text, inner, "LEFT", 0, 0, dim and small or size, color)
        parts[#parts + 1], long, gap = part, long + part.gap + part.long, after ~= "" and SPACE * size or 0
    end
    for some, dim in (words .. "{}"):gmatch("([^{}]*){([^{}]*)}") do
        Add(some, false)
        Add(dim, true)
    end
    -- All of it smaller where there is no room for it; and then the last of it cut.
    local scale = its.wide and long > its.wide and math.max(least / size, its.wide / long) or 1
    local whole = 0
    for _, part in ipairs(parts) do
        part.size = (part.dim and small or size) * scale
        part.gap = part.gap * scale
        if scale < 1 then part.long = Say(part.text, part.words, "LEFT", 0, 0, part.size, color) end
        whole = whole + part.gap + part.long
    end
    local cut = its.wide ~= nil and whole > its.wide + 0.5
    if cut then whole = its.wide end
    local at = x - (side == "RIGHT" and whole or side == "CENTER" and whole / 2 or 0)
    local last = at + whole
    for _, part in ipairs(parts) do
        at = at + part.gap
        Say(part.text, part.words, "LEFT", at, y + FOOT * (size * scale - part.size), part.size,
            part.dim and (its.dim or Style.DIM) or color, cut and math.max(1, last - at) or nil)
        at = at + part.long
    end
    return whole, cut
end
-- The first of some wordings for one thing that there is so much room for; the last, where there is none for any of them.
function Pen:First(list, side, x, y, size, color, wide)
    if type(list) ~= "table" then return self:Text(list, side, x, y, size, color, { wide = wide }) end
    local text = Take(self, "text")
    for i, words in ipairs(list) do
        local long, cut = Say(text, words, side, x, y, size, color, wide, math.min(size, 12))
        if not cut or i == #list then return long, cut end
    end
end

-- Words cut into the lines they take, no wider than told, at a size.
function Pen:Split(words, wide, size)
    local text, held, all = Take(self, "text"), nil, {}
    text.size = size
    for word in words:gmatch("%S+") do
        local longer = held and held .. " " .. word or word
        if held and Look.Say(text, longer, "LEFT", 0, 0) > wide then
            all[#all + 1], held = held, word
        else
            held = longer
        end
    end
    all[#all + 1] = held
    text:Hide()
    return all
end
-- Those written, most at most: y is the middle of the first, step from one to the next. The middle of the last one, and how
-- many there are.
function Pen:Lines(words, x, y, wide, step, size, color, most)
    local all = self:Split(words, wide, size)
    if most and #all > most then all[most] = table.concat(all, " ", most) end
    local many = math.min(#all, most or #all)
    for i = 1, many do self:Text(all[i], "LEFT", x, y + (i - 1) * step, size, color, { wide = wide, least = size }) end
    return y + (many - 1) * step, many
end
-- How wide words would be, at a size.
function Pen:Long(words, size)
    local text = Take(self, "text")
    text.size = size
    local long = Look.Say(text, words, "LEFT", 0, 0)
    text:Hide()
    return long
end

-- A key, on the picture of what it is for: its end and its top there, in the letters the game's own bars have for it; as
-- wide as the picture at most: a longer one gets smaller, and one that is too long even then is left out.
local KEY, TINY = 10, 8
function MAKE.key(frame) return Look.Write(frame, KEY, Style.CREAM, "NumberFontNormal", "OUTLINE") end
function Pen:Key(words, x, y, wide)
    local key = Take(self, "key")
    local _, cut = Look.Say(key, words, "RIGHT", x, y + KEY / 2 + 1, wide, TINY)
    if cut then key:Hide() end
end

------------------------------------------------------------------ pictures

function MAKE.picture(frame, level) return Look.Picture(frame, nil, "ARTWORK", level) end
function MAKE.painting(frame)
    local painting = Look.Painting(frame, "BACKGROUND", 2)
    local quest = { Look.Picture(frame, "Interface\\Buttons\\WHITE8X8", "BACKGROUND", 2), Look.Piece(frame, Art.QUEST,
        "BACKGROUND", 3) }
    painting.quest = quest
    local Gone = painting.Hide
    function painting.Hide()
        Gone()
        Hide(quest)
    end
    return painting
end

-- A picture by its file; its: the part of it (left, right, top, foot), tone, gray.
function Pen:Picture(file, x, y, wide, high, its, level)
    local picture = Take(self, "picture", level)
    its = its or ns.EMPTY
    Look.Show(picture, file)
    picture:SetTexCoord(its[1] or 0, its[2] or 1, its[3] or 0, its[4] or 1)
    picture:SetDesaturation(its.gray and 1 or 0)
    Look.Tint(picture, its.tone or Look.WHITE, its.alpha)
    Look.Place(picture, x, y, wide, high)
end
-- A piece of the game's newer art, by its name there.
function Pen:Piece(name, x, y, wide, high, its, level)
    local picture = Take(self, "picture", level)
    its = its or ns.EMPTY
    Look.Cut(picture, name)
    picture:SetDesaturation(its.gray and 1 or 0)
    Look.Tint(picture, its.tone or Look.WHITE, its.alpha)
    Look.Place(picture, x, y, wide, high)
end

-- The painting of a place, by its key: "bg:529", "world", "run:808"; the quests have the game's own mark for one, on a warm
-- ground, and what belongs to no place ("other") his side's crest. Its right side goes into the ground of its row: tone,
-- that ground's color.
local WARM = { Style.Color("4a2a0b"), Style.Color("8a5318") }
local REST = 0.42                                   -- from there on
function Pen:Place(key, x, y, wide, high, tone)
    if ns.Minimal() then return end
    local painting = Take(self, "painting")
    if key == "quest" or key == "other" then
        painting.Hide()
        local size = math.min(48, high * 0.72)
        local ground, mark = painting.quest[1], painting.quest[2]
        Look.Fade(ground, "VERTICAL", WARM[1], 1, WARM[2], 1)
        Look.Place(ground, x, y, wide, high)
        Look.Cut(mark, key == "quest" and Art.QUEST or Art.Side().crest)
        Look.Place(mark, x + (wide - size) / 2, y + (high - size) / 2, size, size)
        ground:Show()
    else
        painting.Hide()
        painting.Put(key, "cut", x, y, wide, high)
    end
    if tone then self:Fade(x + wide * REST, y, wide * (1 - REST) + 1, high, "HORIZONTAL", tone, 0, 1) end
end

-- An icon with an edge; its: tone, the edge's color; gray: what he has not, or can not use. The edge is as thin on every
-- screen, as near as its dots allow.
local THIN = 1.1
function MAKE.icon(frame)
    local icon = { Look.Flat(frame, "ARTWORK", 0, Look.WHITE), Look.Picture(frame, nil, "ARTWORK", 1) }
    icon.Hide = Hide
    return icon
end
function Pen:Icon(file, x, y, size, its)
    its = its or ns.EMPTY
    local icon, dot = Take(self, "icon"), Game.Dot(self.frame)
    local rim = math.max(1, math.floor(THIN / dot + 0.5)) * dot
    Look.Tint(icon[1], its.tone or Style.EDGE)
    Look.Place(icon[1], x, y, size, size)
    icon[1]:Show()
    Look.Icon(icon[2], file or Look.UNKNOWN)
    icon[2]:SetDesaturation(its.gray and 0.9 or 0)
    Look.Tint(icon[2], its.gray and { 0.6, 0.6, 0.6 } or Look.WHITE)
    Look.Place(icon[2], x + rim, y + rim, size - 2 * rim, size - 2 * rim)
end

-- An item by its number: its icon, the edge in the color of what it is worth.
function Pen:Item(id, x, y, size, its)
    self:Icon(ns.Character.ItemIcon(id), x, y, size, { tone = its and its.tone or Style.Item(id), gray = its and its.gray })
end

-- A number in a disc of gold, around a place, so large.
function MAKE.badge(frame)
    local badge = { Look.Flat(frame, "OVERLAY", -2, Style.NIGHT), Look.Flat(frame, "OVERLAY", -1, Style.GOLD),
        Look.Write(frame, 12, Style.NIGHT) }
    for i = 1, 2 do Look.Round(badge[i]) end
    badge[3]:SetShadowColor(0, 0, 0, 0)
    badge.Hide = Hide
    return badge
end
function Pen:Badge(many, x, y, size)
    local badge = Take(self, "badge")
    size = size or 19
    Look.Around(badge[1], x, y, size / 2)
    Look.Around(badge[2], x, y, size / 2 - 1)
    badge[1]:Show()
    badge[2]:Show()
    badge[3].size = size > 20 and 14 or 12
    Look.Say(badge[3], tostring(many), "CENTER", x, y, size - 5, 9)
end

-- A round spot of one color, its middle there.
function MAKE.dot(frame)
    local dot = Look.Flat(frame, "ARTWORK", 2, Look.WHITE)
    Look.Round(dot)
    return dot
end
function Pen:Dot(x, y, size, color)
    local dot = Take(self, "dot")
    Look.Tint(dot, color)
    Look.Around(dot, x, y, size / 2)
    dot:Show()
end
-- What is done: the check mark of the game's own options, so wide, its middle there. In its picture it stands high and to
-- the right.
function MAKE.tick(frame) return Look.Piece(frame, Art.CHECK, "OVERLAY", -1) end
function Pen:Tick(x, y, size)
    local tick, whole = Take(self, "tick"), (size or 18) * 1.5
    Look.Around(tick, x - 0.09 * whole, y + 0.08 * whole, whole / 2)
    tick:Show()
end
-- A creature as it looks, by the game's number for that (display): a live figure in a scene of its own, as large as there
-- is room for it there, turned a little; its icon where the game has no such scenes.
local TURN, GROUND, CEILING, BROAD = math.rad(38), 0.1, 0.95, 0.98      -- the ground it stands on, how high and how wide
local live = true                                                       -- it may be, as shares of its place
local function Stand(scene)
    local low, top = ns.Scene.Measure(scene.actor)
    if not low then low, top = { -1.5, -0.6, 0 }, { 1.5, 0.6, 2.4 } end
    scene.actor:SetYaw(TURN)
    scene.Fit(ns.Scene.Corners(low, top, 1, 0, 0, TURN), { ground = { 0, 0 }, foot = GROUND * scene.high,
        top = CEILING * scene.high, wide = BROAD * scene.wide, centre = scene.wide / 2 })
    scene:SetAlpha(1)
end
-- The game has a model only some time after it was asked for.
local function Loaded(scene)
    if not scene.actor:IsLoaded() then return end
    ns.Script(scene, "OnUpdate", nil)
    Stand(scene)
end
function MAKE.creature(frame)
    local scene = ns.Scene.New(frame)
    scene.actor = scene.Actor()
    scene:SetFrameLevel(frame:GetFrameLevel() + 1)
    return scene
end
function Pen:Creature(display, icon, x, y, wide, high)
    local scene
    if live then live, scene = pcall(Take, self, "creature") end
    if not live then return self:Icon(icon, x + wide / 2 - high / 4, y + high / 4, high / 2) end
    scene:Show()
    if scene.display == display and scene.wide == wide and scene.high == high then return scene.Put(x, y, wide, high) end
    scene.display, scene.wide, scene.high = display, wide, high
    scene.Put(x, y, wide, high)
    scene:SetAlpha(0)
    scene.actor:SetModelByCreatureDisplayID(display, true)
    scene.actor:SetAnimation(0)
    ns.Script(scene, "OnUpdate", Loaded)
end
-- That there is something better: a green arrow up, so high. Its picture is larger than it, for the shadow around it.
local ARROW = { left = 4, top = 2.7, high = 14, wide = 20, whole = 22 }
function MAKE.better(frame) return Look.Piece(frame, Art.BETTER, "OVERLAY", -1) end
function Pen:Better(x, y, size)
    local arrow = Take(self, "better")
    size = size / ARROW.high
    Look.Place(arrow, x - ARROW.left * size, y - ARROW.top * size, ARROW.wide * size, ARROW.whole * size)
    arrow:Show()
end
-- A box to tick, 20 high: "on", "off", or "some" of a group.
function Pen:Check(x, y, state)
    self:Box(x, y, 20, 20, Look.BLACK, 0.55)
    if state == "on" then self:Tick(x + 10, y + 10, 14.5) end
    if state == "some" then self:Flat(x + 5, y + 9, 10, 2, Style.GOLD, 1, 3) end
end
-- A step, reached or not yet, its middle there.
function Pen:Step(x, y, reached, size)
    size = (size or 13) / 2
    self:Picture(Art.WEEK, x - size, y - size, 2 * size, 2 * size,
        { tone = reached and Style.STEP or Style.UNREACHED })
end
Style.STEP, Style.UNREACHED = Style.Color("ffb347"), Style.Color("4d4338")

-- A bar that is filled to a share, in two colors from left to right (Style.RANK, Style.STANDING), with words on it.
local HOLLOW = Style.Color("0a0705")
function Pen:Bar(x, y, wide, high, share, colors, words)
    local dot = Game.Dot(self.frame)
    self:Box(x, y, wide, high, HOLLOW)
    share = math.max(0, math.min(1, share))
    if share > 0 then
        local bar = Take(self, "bar")
        Look.Fade(bar, "HORIZONTAL", colors[1], 1, colors[2], 1)
        Look.Place(bar, x + dot, y + dot, (wide - 2 * dot) * share, high - 2 * dot)
        bar:Show()
    end
    if words then self:Text(words, "CENTER", x + wide / 2, y + high / 2, Style.SMALL) end
end
function MAKE.bar(frame) return Look.Picture(frame, "Interface\\Buttons\\WHITE8X8", "BORDER", 3) end

------------------------------------------------------------------ what the mouse can take

-- Any of them: piece.its is what it was drawn with. A right click is for Menu(piece), where it has one; Drag(): it can be
-- dragged somewhere else, and does not move the window.
function Pen.Live(piece)
    piece.its = ns.EMPTY
    Look.Tip(piece, function() return piece.its.Tip and piece.its.Tip() end)
    piece:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    ns.Script(piece, "OnClick", function(_, button)
        local its = piece.its
        local Do = button == "RightButton" and its.Menu or button ~= "RightButton" and its.Click
        if Do then Do(piece) end
    end)
    local Move = piece:GetScript("OnDragStart")
    ns.Script(piece, "OnDragStart", function(...)
        if piece.its.Drag then piece.its.Drag() else Move(...) end
    end)
    return piece
end
local Live = Pen.Live
-- The light on one under the pointer: less where it only tells something.
function Pen.Lit(light, on, its)
    light:SetShown(on and (its.Click or its.Drag or its.Tip) ~= nil)
    light:SetAlpha((its.Click or its.Drag) and 0.10 or 0.05)
end

-- A place on what is drawn that can be clicked, or tells something: light lies on it under the pointer.
function MAKE.spot(frame)
    local spot = CreateFrame("Button", nil, frame)
    spot:SetFrameLevel(frame:GetFrameLevel() + 1)
    spot.light = Look.Flat(spot, "BACKGROUND", 0, Style.LIGHT)
    spot.light:SetAllPoints(spot)
    function spot.Light(on) Pen.Lit(spot.light, on, spot.its) end
    return Live(spot)
end
function Pen:Spot(x, y, wide, high, its)
    local spot = Take(self, "spot")
    spot.its = its
    Look.Place(spot, x, y, wide, high)
    spot.Light(spot:IsMouseOver())
    spot:Show()
    return spot
end

-- A word to click. its: Click, Tip; lit: it is the one picked, over a line of light, line: how far under its middle that is;
-- arrow: it leads to another page; tone. How wide it is.
local ROOM = 6                                      -- so far around the word it can be clicked
function MAKE.word(frame)
    local word = CreateFrame("Button", nil, frame)
    word:SetFrameLevel(frame:GetFrameLevel() + 1)
    word.text = Look.Write(word, Style.LINE, Style.CREAM)
    function word.Light(on)
        Look.Tone(word.text, on and not word.its.lit and word.its.Click and Style.BRIGHT or word.tone)
    end
    return Live(word)
end
function Pen:Word(words, side, x, y, size, its)
    local word = Take(self, "word")
    word.its, word.tone = its, its.lit and Style.GOLD or its.tone or Style.CREAM
    word.text.size = size
    if its.arrow then words = words .. " ›" end
    local high = size + 12
    local long = Look.Say(word.text, words, "LEFT", ROOM, high / 2, its.wide, 13)
    x = x - (side == "RIGHT" and long or side == "CENTER" and long / 2 or 0)
    Look.Place(word, x - ROOM, y - high / 2, long + 2 * ROOM, high)
    word.Light(word:IsMouseOver())
    word:Show()
    if its.lit and its.line then self:Line(x - 10, y + its.line, long + 20) end
    return long
end

-- A button. its: Click, Tip; lit: the one thing to do here; dim: it can not be done now; tone: the color of its words.
local DARK, WARMER = { Style.Color("1b150f"), Style.Color("2f261c") }, { Style.Color("3d2b13"), Style.Color("6e5129") }
local PLAIN = Style.Color("64503a")
function MAKE.button(frame)
    local button = CreateFrame("Button", nil, frame)
    button:SetFrameLevel(frame:GetFrameLevel() + 2)
    button.back = Look.Picture(button, "Interface\\Buttons\\WHITE8X8", "BACKGROUND")
    button.back:SetAllPoints(button)
    button.rim, button.text = Look.Rim(button, "BORDER", PLAIN), Look.Write(button, Style.SMALL, Style.CREAM)
    function button.Light(on)
        local its = button.its
        local ground, more = its.lit and WARMER or DARK, on and not its.dim and 1.35 or 1
        local function More(color) return { color[1] * more, color[2] * more, color[3] * more } end
        Look.Fade(button.back, "VERTICAL", More(ground[1]), 1, More(ground[2]), 1)
        button.rim.Put(button.wide, button.high, 1, on and not its.dim and Style.BRONZE or its.lit and Style.BRONZE or PLAIN)
        Look.Tone(button.text, its.tone or its.lit and Style.BRIGHT or Style.CREAM)
    end
    return Live(button)
end
function Pen:Button(words, x, y, wide, high, its)
    local button = Take(self, "button")
    button.its, button.wide, button.high = its, wide, high
    button.text.size = high > 28 and Style.LINE or Style.SMALL
    Look.Place(button, x, y, wide, high)
    Look.Say(button.text, words, "CENTER", wide / 2, high / 2, wide - 10, 11)
    button:SetAlpha(its.dim and 0.45 or 1)
    button.Light(button:IsMouseOver())
    button:Show()
    return button
end
