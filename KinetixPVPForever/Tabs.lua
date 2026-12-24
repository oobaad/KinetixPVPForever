local _, ns = ...

-- The menu along the window's top, over the character and the pages. First, at its left end, the window's two halves: one
-- for PVP, one for dungeons and raids; each has pages of its own, and the one he used last is there again the next time.
-- Then a word for each page of that half, the one in view in gold over a line of light. Beside that of the groups is how
-- many there are to get together with, and at the plate of the other half how many there are in that one. A page, or one of
-- the halves, that he has turned off (Switches.lua) is only out of the menu: what leads there still does, and as long as it
-- is in view it stands there too. With one half alone there are no plates. At the menu's right end stands the cross that
-- closes the window, and before that a plate where a later version of the addon is out
-- (Release.lua). Each time the window opens it shows the Summary (Window.lua).

local Tabs = {}
ns.Tabs = Tabs
local W, Look, Art = ns.W, ns.Look, ns.Art

local PAGES = { pvp = { "summary", "history", "ranks", "career", "challenges", "people", "groups", "gear", "macros",
    "settings" }, pve = { "summary", "history", "attune", "career", "challenges", "people", "groups", "gear", "macros",
    "settings" } }
local SIDES = { "pvp", "pve" }
local MIDDLE = 30                                   -- the words' middle
local HALF, APART, LINE = 52, 4, 14                 -- how wide the plate of a half is, between the two, and from the second
                                                    -- to the thin line after it, and from that to the first word
local FIRST, LAST = Look.SIDE + 2 * HALF + APART + 2 * LINE, 976    -- where the first one begins and the last one ends
local CROSS = 1006                                  -- the middle of the cross
local COUNTED = { pad = 22 }                        -- the room for how many groups there are, a part of their word
local BEFORE = 28                                   -- from the last word to the plate
local MOST = 40                                     -- the words are no further apart than that
local STAYS = { summary = true, settings = true }   -- the pages that always stand there
local room, cross, newer, line
local words, sides = {}, {}

-- Whether the half for dungeons and raids is in view.
function ns.Pve() return ns.char ~= nil and ns.char.side == "pve" end
function Tabs.Side() return ns.Pve() and "pve" or "pvp" end

-- Whether both halves stand there: one of them is out of sight only as long as the other one is in view.
local function Both()
    return ns.Wants("page:pvp") and ns.Wants("page:pve") or not ns.Wants("page:" .. Tabs.Side())
end

-- The page picked last since the window opened; the first one, where that is none of these.
function Tabs.Picked()
    local picked = ns.char and ns.char.tab
    for _, key in ipairs(PAGES[Tabs.Side()]) do
        if key == picked then return key end
    end
    return PAGES[Tabs.Side()][1]
end

function Tabs.Open(key)
    ns.char.tab = key
    ns.Rise.Off()
    ns.Field.Pick(nil)
    ns.Stable.Pick(false)
end

-- What is in view already is left as it is, but for what stands over a page: a battleground's own over the Summary, the
-- mounts over any, and the view of one place on the page Gear. The word History always leads to all of it.
local function Log() return ns.Pve() and ns.Journal or ns.Days end
local function Pick(key)
    if key == Tabs.Picked() and not ns.Field.Picked() and not ns.Stable.Picked() then
        if key == "gear" and ns.Gear.Back() or key == "history" and Log().All() then ns.Redraw() end
        return
    end
    Look.Sound("IG_CHARACTER_INFO_TAB")
    Log().All()
    Tabs.Open(key)
    ns.Redraw()
end

-- The other half, on the page of the same name where it has that one.
function Tabs.Turned(side)
    if side == Tabs.Side() then return end
    Log().All()
    ns.char.side = side == "pve" and side or nil
    Tabs.Open(Tabs.Picked())
end
-- As the window opens, or a half is turned off: one that is is not the one in view.
function Tabs.Settle()
    local side = Tabs.Side()
    if ns.char and not ns.Wants("page:" .. side) then Tabs.Turned(side == "pve" and "pvp" or "pve") end
end
local function Turn(side)
    if side == Tabs.Side() then
        if ns.Field.Picked() or ns.Stable.Picked() then Tabs.Open(Tabs.Picked()) ns.Redraw() end
        return
    end
    Look.Sound("IG_CHARACTER_INFO_TAB")
    Tabs.Turned(side)
    ns.Redraw()
end

-- How many groups there are in a half, where he wants the numbers.
local function Groups(pve) return ns.Wants("badge") and ns.Queue.Count(pve) or 0 end

function Tabs.Make(window)
    room = Look.Room(window, 2)
    for i, side in ipairs(SIDES) do
        sides[i] = Look.Chip(room, function() Turn(side) end, function()
            local many = side ~= Tabs.Side() and Groups(side == "pve") or 0
            return { W.SIDES[side], W.SIDE_TIPS[side], many > 0 and { W.PAGES.groups, tostring(many) } or nil }
        end)
        sides[i].side, sides[i].many = side, Look.Badge(room)
    end
    line = Look.Flat(room, "ARTWORK", 0, Look.WHITE, 0.16)
    Look.Place(line, FIRST - LINE, MIDDLE - 11, 1, 22)
    for i = 1, #PAGES.pvp do
        local word
        word = Look.Choice(room, Look.PLAIN, function() Pick(word.key) end, function()
            return { (ns.Pve() and W.PVE_TIPS or W.PAGE_TIPS)[word.key] }
        end)
        words[i] = word
        if PAGES.pvp[i] == "groups" then word.many = Look.Badge(word) end
    end

    newer = Look.Chip(room, function() ns.Release.Get() end, function() return ns.Release.Tell() end)
    ns.Release.Make(window)

    cross = CreateFrame("Button", nil, room)
    Look.Place(cross, CROSS - 13, MIDDLE - 13, 26, 26)
    cross.art = Look.Picture(cross, Art.CROSS, "ARTWORK")
    Look.Around(cross.art, 13, 13, 6.5)
    Look.Tint(cross.art, Look.PALE)
    ns.Script(cross, "OnEnter", function() Look.Tint(cross.art, Look.WHITE) end)
    ns.Script(cross, "OnLeave", function() Look.Tint(cross.art, Look.PALE) end)
    -- Not through the game's panel code, which a fight forbids to an addon's window.
    ns.Script(cross, "OnClick", function() window:Hide() end)
end

-- Not over the screen for a new rank (Rise.lua).
function Tabs.Turn(on) room:SetShown(on) end

-- One after the other, as far apart as the room between the first and the last lets them be.
function Tabs.Draw()
    local picked, both, out = Tabs.Picked(), Both(), ns.Release.News()
    local first, last, long, some = both and FIRST or Look.SIDE, LAST, 0, {}
    local x = first
    for i, word in ipairs(words) do
        word.key = PAGES[Tabs.Side()][i]
        if STAYS[word.key] or word.key == picked or ns.Wants("page:" .. word.key) then
            some[#some + 1] = word
        else
            word:Hide()
        end
    end
    line:SetShown(both)
    for i, half in ipairs(sides) do
        local at, on = Look.SIDE + (i - 1) * (HALF + APART), half.side == Tabs.Side()
        half.Put(W.SIDES[half.side], "LEFT", at, MIDDLE, { least = HALF, pad = 9, lit = on,
            tone = not on and Look.COLD or nil })
        half:SetShown(both)
        half.many.Put((on or not both) and 0 or Groups(half.side == "pve"), at + HALF - 3, MIDDLE - 10)
    end
    if out then
        newer.Put(W.IS_OUT:format(out), "RIGHT", LAST, MIDDLE, { lit = true })
        last = LAST - newer.wide - BEFORE
    else
        newer:Hide()
    end
    for _, word in ipairs(some) do long = long + word.Put(W.PAGES[word.key], 0, MIDDLE, false) end
    local apart = math.min(MOST, (last - first - long) / (#some - 1))
    for _, word in ipairs(some) do
        local many = word.many and Groups(ns.Pve()) or 0
        local wide = word.Put(W.PAGES[word.key], x, MIDDLE, word.key == picked, many > 0 and COUNTED or nil)
        if word.many then word.many.Put(many, wide + 19, Look.PLAIN - 1) end
        x = x + wide + apart
    end
end

-- Its pieces, for the tests.
function Tabs.Parts() return { words = words, sides = sides, cross = cross, newer = newer } end
