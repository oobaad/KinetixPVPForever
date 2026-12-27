local _, ns = ...
if not ns.NAME then return end

-- The window's left: one picture, who stands in it, and what the page is about, written on it. A page tells it by its
-- Left(here), a table with what there is of these:
--   place, dim    whose painting it is, and how bright (Backdrop.lua); nobody stands in front of it
--   x, y, high, pose, ride, steed, wear, empty, who, none, party, mount    who stands there, and how (Figure.lua,
--                 Party.lua), and where the button for his mount is; none: nobody. Without them the player himself in his
--                 usual place
--   name          what it is about; tone: its color; Click, NameTip: where it leads to; sub: a few words after it, subtone:
--                 theirs
--   big           the one large figure under that; small: how large that in braces is; after: the words after it; Tip
--   facts         the figures at its foot, three to a line: { figure, word, Tip, Click } each; those with nothing to tell
--                 are left out. Or line: a line of words in their place
--   link, button  a word that leads on, and the one lit button: { words, Click, Tip, dim } each; room: how wide the first
--                 may be
--   Draw(pen, y)  what else there is, or all of it, where there is no name; y: how far up that all is in the minimal view
-- What is written ends at the same height on every page, however many lines it has. At its top stands the way back, where
-- the page is under another one (Menu.lua). In the minimal view nobody stands there, and it is all at the top.

local Stage = {}
ns.Stage = Stage
local Look, Style, Pen, Menu, Pages = ns.Look, ns.Style, ns.Pen, ns.Menu, ns.Pages

local OVER = 11                                     -- so far above the window; who stands there is under it (Window.lua)
local LEFT = Style.LEFT
local BACK = 75.7                                   -- the middle of the way back
local LINES, STEP, EACH = 533.4, 28, 3              -- the middle of the last line of figures, from one to the next, and
                                                    -- so many to a line
local AT, BETWEEN = { 0, 150, 322 }, 16             -- where each of them begins, and how far it is from the one before
local NAME, ALONE = -105.4, -41                     -- so far over the first line the name; where there is no large figure
local AFTER, SUB = 14, 3.8                          -- what is behind the name, and so much lower
local BIG, WORD, REST = -54.4, 16, 12.4             -- the large figure; the words behind it, and so much lower
local THIN = 8                                      -- a figure that begins with a 1 stands so much further left
local FALL = -237.4                                 -- where the picture begins to go dark
local LINK, BUTTON = 571.7, { 362, 552, 158, 32 }   -- the middle of the link; the button
local HIGHEST = 122                                 -- the middle of the name in the minimal view
local NOBODY = { none = true }
local room, pen

function Stage.Make(window)
    ns.Backdrop.Make(window)
    room = Look.Room(window, OVER)
    pen = Pen.New(room)
end

-- A figure and its word at a place, with what it tells and does. Where it ends.
function Stage.Fact(ink, its, x, y)
    local words = type(its[1]) == "number" and ns.Thousands(its[1]) or its[1]
    local wide = ink:Text(words .. " {" .. its[2] .. "}", "LEFT", x, y, Style.NAME, nil, { small = Style.LINE })
    if its.Tip or its.Click then ink:Spot(x - 6, y - 13, wide + 12, 26, its) end
    return x + wide
end
-- The one large figure, its middle there: its.big, small, after, Tip, as above.
function Stage.Big(ink, its, y)
    local words = type(its.big) == "number" and ns.Thousands(its.big) or its.big
    local x = LEFT - (words:gsub("|c%x%x%x%x%x%x%x%x", ""):find("^1") and THIN + 2 or 2)
    local long = ink:Text(words, "LEFT", x, y, Style.GREAT, nil, { small = its.small })
    if its.after then ink:Text(its.after, "LEFT", x + long + WORD, y + REST, Style.NAME, Style.DIM) end
    if its.Tip then ink:Spot(x - 4, y - 28, long + 8, 54, { Tip = its.Tip }) end
end
-- The one lit button, its: { words, Click, Tip, dim }; so far up in the minimal view.
function Stage.Button(ink, its, up)
    ink:Button(its[1], BUTTON[1], BUTTON[2] - (up or 0), BUTTON[3], BUTTON[4],
        { lit = true, Click = its[2], Tip = its[3], dim = its.dim })
end
local function Tells(its) return its and its[1] and its[1] ~= 0 and its[1] ~= "" end

local function Written(left)
    local facts = {}
    for _, its in ipairs(left.facts or ns.EMPTY) do facts[#facts + 1] = Tells(its) and its or nil end
    local lines = math.max((left.line or left.link or left.button) and 1 or 0, math.ceil(#facts / EACH))
    local first, over = LINES - (lines - 1) * STEP, left.big and NAME or ALONE
    local up = ns.Minimal() and first + over - HIGHEST or 0
    first = first - up
    left.falls = first + FALL

    local wide = left.Click and pen:Word(left.name, "LEFT", LEFT, first + over, Style.TITLE,
        { tone = left.tone, wide = Style.LAST - LEFT, Click = left.Click, Tip = left.NameTip })
        or pen:Text(left.name, "LEFT", LEFT, first + over, Style.TITLE, left.tone, { wide = Style.LAST - LEFT })
    if left.sub then
        pen:Text(left.sub, "LEFT", LEFT + wide + AFTER, first + over + SUB, Style.LINE, left.subtone or Style.DIM,
            { wide = Style.LAST - LEFT - wide - AFTER })
    end
    if left.big then Stage.Big(pen, left, first + BIG) end
    local free = LEFT                               -- where the one before it ends
    for i, its in ipairs(facts) do
        local at = (i - 1) % EACH + 1
        if at == 1 then free = LEFT end
        free = BETWEEN + Stage.Fact(pen, its, math.max(free, LEFT + AT[at] + (its.shift or 0)),
            first + math.floor((i - 1) / EACH) * STEP)
    end
    if left.line then pen:Text(left.line, "LEFT", LEFT, first, Style.NAME, nil, { wide = Style.LAST - LEFT }) end
    local link, button = left.link, left.button
    if link then
        pen:Word(link[1], "LEFT", LEFT, LINK - up, Style.LINE,
            { arrow = link[2] ~= nil, Click = link[2], Tip = link[3], wide = left.room })
    end
    if button then Stage.Button(pen, button, up) end
    return up
end

-- at: where he is (Menu.lua).
function Stage.Draw(left, at)
    local shown = left or NOBODY
    room:SetShown(left ~= nil)
    if left then
        pen:Start()
        left.none = left.none or left.place ~= nil
        local before = Pages.Get(at.key, at.side).under and Menu.Before()
        left.back = before ~= nil
        if before then
            pen:Word("‹ " .. Menu.Name(before), "LEFT", LEFT, BACK, Style.LINE, { tone = Style.GOLD, Click = ns.Back })
        end
        local up = left.name and Written(left) or 0
        if left.Draw then left.Draw(pen, up) end
        pen:Done()
    end
    if ns.Minimal() then shown = NOBODY end
    for key, usual in pairs(Style.STAND) do shown[key] = shown[key] or usual end
    ns.Backdrop.Set(left or NOBODY)
    ns.Figure.Show(shown)
    ns.Party.Show(shown.party)
    ns.MountButton.Put(shown.mount)
end

-- For the tests: its pieces.
function Stage.Parts() return { room = room, pen = pen } end
