local _, ns = ...
if not ns.NAME then return end

-- The register of the window's pages. Each page is a file of its own, which says at its end what it is:
--
--     ns.Pages.Add(MyPage, { key = "mine", menu = 45 })
--
-- With that it has its word in the menu (Menu.lua) and is drawn anew as often as something changes (Window.lua). What it is:
--   key    its name in the code: ns.Page("mine") opens it. By that are its words (WordsPages.lua: PAGES, PAGE_TIPS; for the
--          PVE tab WordsPagesPve.lua: PVE_TIPS) and its switch (Switches.lua: "page:mine")
--   side   "pvp" or "pve": it is in that tab alone, and one page of each may have the same key. Without it, it is in both,
--          and shows only what belongs to the one in front (ns.Pve)
--   menu   its place in the menu, where the words stand from the lowest number to the highest
--   under  of a page that has no word there: the key of the one that has. That word is lit while it is in view, and there
--          is a way back at its top
--   stays  it is always in the menu, and has no switch
--   keeps  what of here goes along to the page of the same name in the other tab, by its names: { "pick" }
--   many   many(pve): how many there are of what it is for, a number at its word
--   alone  it has the whole window: no tabs, no menu, nothing at the left or the right but its own
-- What it has. here is a table of its own for each time he comes to it, in which it keeps what is picked on it:
--   Left(here)    what is at the window's left: a picture, a name, figures, and who stands there (Stage.lua)
--   Right(here)   the list at its right (Column.lua)
-- and where it needs them:
--   Name(here)    what the way back calls it, where that is not its word in the menu
--   Make(window)  pieces of its own, once, as it first comes into view; Draw(here): what is on them; Show(on): whether it is
--                 the one in view, each time the window is drawn

local Pages = {}
ns.Pages = Pages
local all, menus = {}, { pvp = {}, pve = {} }       -- what they are, in their order; and those with a word, by the tab

function Pages.Add(page, its)
    its.page = page
    all[#all + 1] = its
    for side, menu in pairs(menus) do
        if its.menu and (its.side or side) == side then
            menu[#menu + 1] = its
            table.sort(menu, function(a, b) return a.menu < b.menu end)
        end
    end
end
-- All there are, for the tests; those in the menu of a tab, in their order.
function Pages.List() return all end
function Pages.Menu(side) return menus[side] end

-- The one of a key, in a tab or in the one in front; nil where that has none.
function Pages.Get(key, side)
    side = side or (ns.Pve() and "pve" or "pvp")
    for _, its in ipairs(all) do
        if its.key == key and (its.side or side) == side then return its end
    end
end

-- One of them in view, and no other; none, as the window is closed. Pieces of its own are made as it is needed for the
-- first time: what he never opens costs nothing.
function Pages.Show(window, wanted)
    if wanted and not wanted.made then
        wanted.made = true
        if wanted.page.Make then wanted.page.Make(window) end
    end
    for _, its in ipairs(all) do
        if its.made and its.page.Show then its.page.Show(its == wanted) end
    end
end
