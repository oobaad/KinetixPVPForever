local _, ns = ...
if not ns.NAME then return end

-- What leads through the window. On its top stand two tabs, PVP and PVE; the one in front is one piece with the window, and
-- all that is under it is about that one alone: its menu along the window's top, a word for each of its pages (Pages.lua),
-- the one in view in gold over a line of light, and what each of them shows. The tab he used last is in front again the next
-- time; the other one leads to its page of the same name, where it has that. Beside the word of the groups is how many there
-- are to get together with, and on the tab behind how many there are in that one. At the right end stands the cross that
-- closes the window, and before it, where a later version of the addon is out, a word of that (NewVersion.lua).
-- A page, or one of the tabs, that he has turned off (Switches.lua) is only out of sight: what leads there still does, and
-- as long as it is in view it stands there too. With one of them alone there are no tabs.
--
-- Where he is: his way since he last clicked a word of the menu or a tab, or opened the window: { key: the page's, side:
-- its tab, here: what is picked on it } for each page, the last of them in view. A page opened from another goes on top of
-- it, and is left again for the one before, as that was.

local Menu = {}
ns.Menu = Menu
local W, Look, Style, Art, Pen, Pages = ns.W, ns.Look, ns.Style, ns.Art, ns.Pen, ns.Pages

local LOW, OVER = 6, 10                             -- so far above the window: its ground and the tab behind; and all else.
                                                    -- Its own edge is between the two, and the character (Window.lua)
local MOST = 20                                     -- so many pages of the way are kept
local MIDDLE, UNDER = 27.7, 13.3                    -- the middle of the words, and how far under that the line of light is
local FIRST, LAST, APART = 34, 976, 38              -- where the first one begins, where the last one ends, and from one to
                                                    -- the next at the most
local COUNT = { size = 18, x = 11, y = -8.7, room = 8 } -- how many at a word: how large, where from its end, and its room
local BEFORE = 28                                   -- from the last word to that of a later version
local CROSS = 1006                                  -- the middle of the cross
-- The tabs: where each begins, how wide they are, and how high above the window the one in front is and the one behind; so
-- far their upper corners are cut off under the round ones of their edge; so far the edge of the one in front goes down into
-- the window, its ground, and where the window's own edge ends beside it; and the light on the edge of the one behind.
local TABS, WIDE, FRONT, BEHIND, CUT = { pvp = 22, pve = 120 }, 92, 34, 29, 7
local FOOT, DEEP, BESIDE, DULL = 6.5, 10, 1, 0.62
Menu.ABOVE = FRONT + ns.Edge.OUT
local COLOR = Style.Color
local ROOM, ROOMS = COLOR("0b0805"), COLOR("140e09")            -- the menu's ground, from the top down
local LIT, FADED = { COLOR("2a1d11"), COLOR("0c0906") }, { COLOR("15100b"), COLOR("070504") }
local FAR = COLOR("a59883")                         -- the word on the tab behind

local low, room, pen, around, front, behind, cross
local way = {}

------------------------------------------------------------------ where he is

function Menu.Side() return ns.Pve() and "pve" or "pvp" end
local function Other() return ns.Pve() and "pvp" or "pve" end
local function Turn(side) ns.char.side = side == "pve" and side or nil end

-- The page in view: { key, side, here }.
function Menu.At() return way[#way] end
-- To a page of a tab, or of the one in front where that has it: from the menu (Start), or from the page he is on (Go).
function Menu.Start(key, side, here)
    way = {}
    Menu.Go(key, side, here)
end
function Menu.Go(key, side, here)
    side = side or Pages.Get(key) and Menu.Side() or Other()
    Turn(side)
    here = here or {}
    here.find = here.pick ~= nil or nil             -- what is picked there comes into view (Column.lua)
    -- A page opened from itself, as by a click on a card, takes its own place.
    local at = way[#way]
    local same = at and at.key == key and at.side == side and at.here.place == here.place
    way[same and #way or #way + 1] = { key = key, side = side, here = here }
    if #way > MOST then table.remove(way, 1) end
end
-- Where the way back leads: the page before, else the one this one belongs to; nil where it has a word of its own and there
-- is none before.
function Menu.Before()
    local at, before = way[#way], way[#way - 1]
    if before then return before end
    local under = Pages.Get(at.key).under
    return under and { key = under, side = at.side, here = {} } or nil
end
function Menu.Back()
    local before = Menu.Before()
    if not before then return end
    table.remove(way)
    if not way[1] then way[1] = before end
    Turn(before.side)
end
-- What a page is called.
function Menu.Name(at)
    local its = Pages.Get(at.key, at.side)
    return its.page.Name and its.page.Name(at.here) or W.PAGES[at.key]
end

-- The other tab, on its page of the same name, with what that keeps of what is picked (Pages.lua).
function Menu.Turned(side)
    if side == Menu.Side() then return end
    local at = Menu.At()
    local its = at and Pages.Get(at.key, side)
    local here = {}
    for _, name in ipairs(its and its.keeps or ns.EMPTY) do here[name] = at.here[name] end
    Menu.Start(its and at.key or "summary", side, here)
end
-- A tab he has turned off is not the one in front.
function ns.Settle()
    if not ns.Wants("page:" .. Menu.Side()) then Menu.Turned(Other()) end
end
-- Whether both stand there: one of them is out of sight only as long as the other one is in front.
function Menu.Both()
    return ns.Wants("page:pvp") and ns.Wants("page:pve") or not ns.Wants("page:" .. Menu.Side())
end

------------------------------------------------------------------ its pieces

-- How many there are at a page's word, where he wants the numbers; and at all the words of a tab, with a line for each.
local function Many(its, pve) return its.many and ns.Wants("badge") and its.many(pve) or 0 end
local function Whole(side)
    local whole, lines = 0, {}
    for _, its in ipairs(Pages.Menu(side)) do
        local many = Many(its, side == "pve")
        whole = whole + many
        if many > 0 then lines[#lines + 1] = { W.PAGES[its.key], tostring(many) } end
    end
    return whole, lines
end

local function Tab(parent, colors, high, size)
    local tab = CreateFrame("Button", nil, parent)
    tab.cap = Look.Flat(parent, "BORDER", 0, colors[1], 1)
    tab.back = Look.Shade(parent, "BORDER", 0, "VERTICAL", colors[2], 1, colors[1], 1)
    tab.edge, tab.text = ns.Edge.New(parent, 1), Look.Write(tab, size, Style.GOLD)
    tab.light = Look.Flat(tab, "OVERLAY", 0, Style.LIGHT)
    tab.light:SetAllPoints(tab)
    tab.light:SetAlpha(0.08)
    function tab.Light(on) tab.light:SetShown(on and tab.side ~= Menu.Side()) end
    -- deep: so far into the window its ground goes, foot: and its edge.
    function tab.Put(side, deep, foot, tone)
        local x = TABS[side]
        tab.side = side
        Look.Place(tab.cap, x + CUT, -high, WIDE - 2 * CUT, CUT)
        Look.Place(tab.back, x, CUT - high, WIDE, high - CUT + deep)
        tab.edge.Put(x, -high, WIDE, high + foot, tone)
        Look.Say(tab.text, W.SIDES[side], "CENTER", WIDE / 2, high / 2 + 0.4, WIDE - 12)
        Look.Place(tab, x, -high, WIDE, high)
        tab.Light(tab:IsMouseOver())
    end
    function tab.Shown(on)
        for _, piece in ipairs({ tab, tab.cap, tab.back }) do piece:SetShown(on) end
        for _, piece in pairs(tab.edge) do if type(piece) == "table" then piece:SetShown(on) end end
    end
    Look.Tip(tab, function()
        local told = { W.SIDES[tab.side], W.SIDE_TIPS[tab.side] }
        for _, one in ipairs(tab.side ~= Menu.Side() and select(2, Whole(tab.side)) or ns.EMPTY) do told[#told + 1] = one end
        return told
    end)
    ns.Script(tab, "OnClick", function()
        if tab.side == Menu.Side() then return end
        Look.Sound("IG_CHARACTER_INFO_TAB")
        Menu.Turned(tab.side)
        ns.Redraw()
    end)
    return tab
end

function Menu.Make(window)
    low, room = Look.Room(window, LOW), Look.Room(window, OVER)
    local ground = Look.Shade(low, "BACKGROUND", 0, "VERTICAL", ROOMS, 1, ROOM, 1)
    Look.Place(ground, 0, 0, Look.WIDE, Style.TOP)
    local half = Look.WIDE / 2
    Look.Place(Look.Shade(low, "BACKGROUND", 1, "HORIZONTAL", Style.EDGE, 0.1, Style.EDGE, 1), 0, Style.TOP, half, 1)
    Look.Place(Look.Shade(low, "BACKGROUND", 1, "HORIZONTAL", Style.EDGE, 1, Style.EDGE, 0.1), half, Style.TOP, half, 1)
    behind, front = Tab(low, FADED, BEHIND, 19), Tab(room, LIT, FRONT, 20)
    Look.Tone(behind.text, FAR)
    pen = Pen.New(room)

    cross = CreateFrame("Button", nil, room)
    Look.Place(cross, CROSS - 13, MIDDLE - 13, 26, 26)
    cross.art = Look.Picture(cross, Art.CROSS, "ARTWORK")
    Look.Around(cross.art, 13, 13, 6.5)
    Look.Tint(cross.art, Style.MENU)
    ns.Script(cross, "OnEnter", function() Look.Tint(cross.art, Look.WHITE) end)
    ns.Script(cross, "OnLeave", function() Look.Tint(cross.art, Style.MENU) end)
    -- Not through the game's panel code, which a fight forbids to an addon's window.
    ns.Script(cross, "OnClick", function() window:Hide() end)
end
-- The window's own edge, whose upper line is open under the tab in front (Window.lua).
function Menu.Around(edge) around = edge end

-- The word to be lit: that of the page in view, or of the one it belongs to.
local function Lit()
    local its = Pages.Get(Menu.At().key)
    return its.menu and its.key or its.under
end

function Menu.Draw()
    local side, lit, both, alone = Menu.Side(), Lit(), Menu.Both(), Pages.Get(Menu.At().key).alone
    low:SetShown(not alone)
    room:SetShown(not alone)
    front.Shown(both)
    behind.Shown(both)
    around.Gap()
    pen:Start()
    if both and not alone then
        front.Put(side, DEEP, FOOT)
        behind.Put(Other(), 0, 0, DULL)
        around.Gap(TABS[side] - BESIDE, TABS[side] + WIDE + BESIDE)
        local many = Whole(Other())
        if many > 0 then pen:Badge(many, TABS[Other()] + WIDE - 9, 3 - BEHIND, 19) end
    end

    local last, out = LAST, ns.NewVersion.News()
    if out then
        last = last - BEFORE - pen:Word(W.IS_OUT:format(out), "RIGHT", LAST, MIDDLE, Style.SMALL,
            { tone = Style.GOLD, Click = function() ns.OpenUpdate() end, Tip = ns.NewVersion.Tell })
    end
    local some, long = {}, 0
    for _, its in ipairs(Pages.Menu(side)) do
        if its.stays or its.key == lit or ns.Wants("page:" .. its.key) then
            local many = Many(its, side == "pve")
            some[#some + 1] = { its = its, many = many, room = many > 0 and COUNT.room or 0 }
            long = long + pen:Long(W.PAGES[its.key], Style.LINE) + some[#some].room
        end
    end
    local x, apart = FIRST, math.min(APART, (last - FIRST - long) / math.max(1, #some - 1))
    for _, one in ipairs(some) do
        local key = one.its.key
        local wide = pen:Word(W.PAGES[key], "LEFT", x, MIDDLE, Style.LINE, { lit = key == lit, line = UNDER,
            tone = Style.MENU, Tip = function() return { (side == "pve" and W.PVE_TIPS or W.PAGE_TIPS)[key] } end,
            Click = function()
                Look.Sound("IG_CHARACTER_INFO_TAB")
                Menu.Start(key)
                ns.Redraw()
            end })
        if one.many > 0 then pen:Badge(one.many, x + wide + COUNT.x, MIDDLE + COUNT.y, COUNT.size) end
        x = x + wide + one.room + apart
    end
    pen:Done()
end

-- The window closes: his way is over.
function Menu.Close() way = {} end

-- For the tests: its pieces.
function Menu.Parts() return { room = room, pen = pen, front = front, behind = behind, cross = cross } end
