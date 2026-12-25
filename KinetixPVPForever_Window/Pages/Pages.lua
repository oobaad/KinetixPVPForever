local _, ns = ...
if not ns.NAME then return end

-- The register of the window's pages. Each page is a file of its own, which says at its end what it is:
--
--     ns.Pages.Add(MyPage, { key = "mine", menu = 45 })
--
-- With that it has its word in the menu (Tabs.lua), is made as it first comes into view, is drawn anew as often as
-- something changes, and is told when the window opens and closes (Window.lua). What it is:
--   key    its name in the code: ns.Page("mine") opens it. By that are its words (WordsPages.lua: PAGES, PAGE_TIPS; for the
--          half of dungeons and raids WordsPagesPve.lua: PVE_TIPS) and its switch (Switches.lua: "page:mine")
--   side   "pvp" or "pve": it is in that half of the window alone, and one page of each may have the same key; without it,
--          it is in both
--   menu   its place in the menu, where the words stand from the lowest number to the highest; without it, it has no word
--   stays  it is always in the menu, and has no switch
--   many   many(pve): how many there are of what it is for, a number at its word
--   over   it stands over the page picked in the menu for as long as its Picked() gives something; of two such ones the one
--          with the higher number is seen
--   alone  no menu above it
-- What it has:
--   Make(window)  its pieces, once; Stage.Page(window) is its room (Stage.lua)
--   Draw()        what is on it, by what the addon knows now
--   Stage()       who stands at the window's left while it is in view (Stage.lua)
--   Show(on)      whether it is the one in view, each time the window is drawn
-- and where it needs them:
--   Reset()       the window opens
--   Off()         the window closes, and what was picked on it is forgotten; one that stands over others goes
--   All()         a word of the menu was clicked: what it was narrowed down to is gone; whether there was something

local Pages = {}
ns.Pages = Pages
local SIDES = { "pvp", "pve" }
local all, by, menus = {}, {}, { pvp = {}, pve = {} }   -- what they are: in their order, by the page, and the menus' own
local window                                        -- the one they are made for; nil until it is there

function Pages.Add(page, its)
    its.page = page
    all[#all + 1], by[page] = its, its
    for _, side in ipairs(SIDES) do
        if its.menu and (its.side or side) == side then
            table.insert(menus[side], its)
            table.sort(menus[side], function(a, b) return a.menu < b.menu end)
        end
    end
end
-- All there are, for the tests; those in the menu of a half, in their order.
function Pages.List() return all end
function Pages.Menu(side) return menus[side] end

-- The one of a key, in the half in view.
function Pages.Get(key)
    local side = ns.Pve() and "pve" or "pvp"
    for _, its in ipairs(all) do
        if its.key == key and (its.side or side) == side then return its end
    end
end

-- The one that stands over the others now, if one does; and they are all gone.
function Pages.Over()
    local found
    for _, its in ipairs(all) do
        if its.over and its.page.Picked() and not (found and found.over > its.over) then found = its end
    end
    return found
end
function Pages.Uncover()
    for _, its in ipairs(all) do if its.over then its.page.Off() end end
end

-- The window is there; and the pieces of a page, which are made as it is needed for the first time: what he never opens
-- costs nothing.
function Pages.For(frame) window = frame end
function Pages.Made(page)
    local its = by[page]
    if not (its and window) or its.made then return end
    its.made = true
    page.Make(window)
end

-- One of them in view, and no other.
function Pages.Show(wanted)
    Pages.Made(wanted.page)
    for _, its in ipairs(all) do
        if its.made then its.page.Show(its == wanted) end
    end
end

-- Reset, Off or All of each that has it, or of those of one half alone. Whether one of them said yes.
function Pages.Call(what, side)
    local any = false
    for _, its in ipairs(all) do
        local Its = its.made and (not side or its.side == side) and its.page[what]
        if Its and Its() then any = true end
    end
    return any
end
