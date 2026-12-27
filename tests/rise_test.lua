-- The screen for a new rank (NewRankPage.lua): when it comes and when it does not, what is on it for each rank, how it goes,
-- and that neither a fight, a loading screen, a reload nor another day takes it from him. What the guild is told of the rank
-- is news_test.lua's, and that another one's news waits behind the screen.
-- usage (from the project's folder): lua tests/rise_test.lua KinetixPVPForever [stop]
local addonDir = arg[1] or "KinetixPVPForever"
local World = dofile("tests/madeup_game.lua")
local Scenes = dofile("tests/scenes.lua")
local Places = dofile("tests/places.lua")
local Read = dofile("tests/read_cards.lua")
local Turn = dofile("tests/boxes.lua").Turn

local count, failed = 0, 0
local function check(ok, what)
    count = count + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. what)
        if arg[2] == "stop" then os.exit(1) end
    end
end
local function same(got, want, what)
    check(got == want, ("%s: got [%s], wanted [%s]"):format(what, tostring(got), tostring(want)))
end

-- The Rank Points each rank needs in all, as the made-up game has them, and the game's sound for a new one.
local RANKS = { 750, 1650, 2700, 3900, 5250, 6750, 8400, 10200, 12150, 14250, 16600, 19100, 21750, 24750 }
local SOUND = 77003
-- The game's numbers for his roar, and for standing at ease.
local ROAR, EASE = 74, 0

local function New(opt)
    local w = World(addonDir, opt).load()
    w.env.SOUNDKIT.UI_PVP_HONOR_PRESTIGE_RANK_UP = SOUND
    return w
end
-- A warrior at Lieutenant General, the next rank a hundred Rank Points away.
local function Near(game, opt)
    opt = opt or {}
    opt.game = { total = RANKS[12] - 40, limit = 13, class = "WARRIOR" }
    for key, value in pairs(game or {}) do opt.game[key] = value end
    return New(opt).ready()
end
local function Char(w) return w.env.KinetixPVPForeverChar end
local function Frame(w) return w.env.KinetixPVPForeverFrame end
-- "Rank 12 General" where it is in view, "none" where not.
local function Shown(w)
    local words = Read.Rise(w)
    local rank = words:match("^Rank (%d+)")
    if not rank then return words end
    local name = w.ns.Game.RankName(tonumber(rank))
    return ("Rank %s %s"):format(rank, (words .. " | "):find(" | " .. name .. " | ", 1, true) and name or "without its name")
end
local function Close(w) w.click(w.ns.NewRankPage.Parts().click) end
local function Heard(w)
    local many = 0
    for _, id in ipairs(w.sounds) do if id == SOUND then many = many + 1 end end
    return many
end
-- What he did since it was last asked: his moves by their numbers.
local function Did(w)
    local _, _, he = w.ns.Figure.Scene()
    local words = table.concat(he.does, " ")
    for i = #he.does, 1, -1 do he.does[i] = nil end
    return words
end
-- Whether a key goes on to the game.
local function Type(w, key)
    local f = Frame(w)
    if not (f and f.shown and f.keyboard) then return true end
    f.scripts.OnKeyDown(f, key)
    return f.passing
end
-- A game of Warsong Gulch won that brings the rank, up to its end; and out of it.
local function Win(w, points)
    w.travel(489)
    w.pass(600)
    w.theEnd(0, 600, points or 100)
    w.pass(6)
end
local function Out(w) w.travel(1446) end
local function Fine(w, what)
    same(#w.blocked .. " " .. #w.errors, "0 0", "nothing forbidden, nothing red: " .. what)
    for _, its in ipairs(w.errors) do print("  " .. tostring(its):sub(1, 300)) end
end

------------------------------------------------------------------ after the game that brought it

do
    local w = Near()
    same(Shown(w) .. " " .. tostring(Char(w).rise), "none nil", "nothing for the rank he has as the addon first looks")
    Win(w)
    same(Shown(w) .. " " .. tostring(w.ns.IsOpen()), "none false", "nothing beside the game's own results")
    same(Char(w).rise, 12, "it is kept for later")
    Out(w)
    w.watch(0.9)
    same(Shown(w), "none", "nor in the first moment after the loading screen")
    w.watch(0.3)
    same(Shown(w), "Rank 12 General", "then it is there")
    check(w.ns.IsOpen(), "in the window, which opened for it")
    same(Char(w).rise, nil, "not to come any more")
    same(Heard(w), 1, "with the game's sound for it, once")
    same(Did(w):match("%d+$"), tostring(ROAR), "he roars")
    same(Read.Card(w), "", "no card of the game")
    same(Read.Seen(w).Tabs() .. Read.Seen(w).Menu(), "", "and no menu: it has the window to itself")
    local at = Places(w)
    same(table.concat(at.wrong, ", ") .. table.concat(at.cut, ", "), "", "each piece in its place")
    -- It stays until he has seen it.
    w.watch(60)
    same(Shown(w), "Rank 12 General", "a minute later it is still there")
    same(Heard(w) .. " " .. Did(w), "1 " .. EASE, "he stands at ease again, and no second sound")
    Close(w)
    same(Shown(w) .. " " .. tostring(w.ns.IsOpen()), "none false", "a click: it is gone, and the window with it")
    w.watch(30)
    same(Shown(w) .. " " .. Read.Card(w), "none ", "neither it nor a card after that")
    -- Another game, no new rank.
    Win(w)
    Out(w)
    w.watch(3)
    same(Shown(w), "none", "nothing after a game without a new rank")
    check(Read.Card(w) ~= "", "but its card")
    -- The window as he opens it: on its page, with the menu.
    w.ns.Toggle()
    same(Shown(w) .. " " .. Read.Lit(w), "none Summary", "the window opened later is on the Summary")
    Fine(w, "after a game")
end

-- What comes into view does so bit by bit, and is all there after a moment.
do
    local w = Near()
    Win(w)
    Out(w)
    w.watch(1.05)
    local rooms = w.ns.NewRankPage.Parts().rooms
    local function Seen()
        local words = {}
        for i, room in ipairs(rooms) do words[i] = ("%.1f"):format(room.alpha) end
        return table.concat(words, " ")
    end
    local first = Seen()
    check(first ~= "1.0 1.0 1.0" and rooms[3].alpha == 0, "at first not all of it: " .. first)
    w.watch(1.5)
    same(Seen(), "1.0 1.0 1.0", "a moment later all of it")
    Fine(w, "coming into view")
end

------------------------------------------------------------------ where the window is open already

do
    local w = Near()
    w.handIn(1)
    w.ns.Page("gear")
    same(Read.Lit(w), "Gear", "on the page Gear")
    w.points(100)
    w.pass(4)
    w.watch(1.2)
    same(Shown(w), "Rank 12 General", "a rank gained out in the world, the window open: it is there")
    same(Did(w):match("%d+$"), tostring(ROAR), "he roars")
    Close(w)
    same(Shown(w) .. " " .. tostring(w.ns.IsOpen()) .. " " .. Read.Lit(w), "none true Gear", "a click: the page he was on")
    Fine(w, "over a page")
end

-- Escape: the same, and the key is not the game's; a second one closes the window.
do
    local w = Near()
    w.ns.Page("history")
    w.points(100)
    w.watch(6)
    same(Shown(w), "Rank 12 General", "in view")
    check(not Type(w, "ESCAPE"), "Escape ends here")
    same(Shown(w) .. " " .. tostring(w.ns.IsOpen()) .. " " .. Read.Lit(w), "none true History", "it is gone, the window stays on its page")
    w.watch(0.1)
    check(not Type(w, "ESCAPE") and not w.ns.IsOpen(), "the next one closes the window")
    -- And where the window came for it alone.
    w = Near()
    w.points(100)
    w.watch(6)
    same(Shown(w), "Rank 12 General", "in view by itself")
    check(not Type(w, "ESCAPE") and not w.ns.IsOpen(), "Escape: both are gone")
    -- The window closed otherwise, by its key: it is gone with it, and opened again it does not come back.
    w = Near()
    w.points(100)
    w.watch(6)
    w.ns.Toggle()
    same(Shown(w) .. " " .. tostring(w.ns.IsOpen()), "none false", "the window closed by its key")
    w.ns.Toggle()
    same(Shown(w) .. " " .. Read.Lit(w), "none Summary", "opened again: the Summary")
    -- A page called for, as by the alert's button: that page.
    w = Near()
    w.points(100)
    w.watch(6)
    w.ns.Page("groups")
    same(Shown(w) .. " " .. Read.Lit(w), "none Groups", "another page called for: that one is there")
    Fine(w, "Escape and the window's key")
end

------------------------------------------------------------------ not in the way

-- A fight as it is due: after it. A fight while it is in view: it goes; hardly seen, it comes again.
do
    local w = Near()
    Win(w)
    w.fight()
    Out(w)
    w.watch(5)
    same(Shown(w) .. " " .. tostring(w.ns.IsOpen()), "none false", "not in a fight")
    w.peace()
    w.watch(1.2)
    same(Shown(w), "Rank 12 General", "but after it")
    w.watch(1)
    w.fight()
    same(Shown(w) .. " " .. tostring(w.ns.IsOpen()), "none false", "a fight begins: out of the way at once")
    w.watch(5)
    same(Shown(w), "none", "all the while")
    w.peace()
    w.watch(1.2)
    same(Shown(w), "Rank 12 General", "hardly seen, it comes again")
    w.watch(6)
    w.fight()
    w.watch(1)
    w.peace()
    w.watch(5)
    same(Shown(w) .. " " .. tostring(Char(w).rise), "none nil", "long enough in view, it does not")
    Fine(w, "in a fight")
end

-- With the window open on a page the fight leaves that page to him.
do
    local w = Near()
    w.ns.Page("macros")
    w.points(100)
    w.watch(5)
    same(Shown(w), "Rank 12 General", "in view over a page")
    w.fight()
    same(Shown(w) .. " " .. tostring(w.ns.IsOpen()) .. " " .. Read.Lit(w), "none true Macros", "a fight: the page he was on")
    w.peace()
    same(#w.blocked, 0, "nothing the game forbids in a fight")
end

-- A loading screen of three seconds: after it, not behind it. The next battleground entered at once: after that one.
do
    local w = Near({ loading = 3 })
    Win(w)
    Out(w)
    w.watch(2.9)
    same(Shown(w), "none", "not behind the loading screen")
    w.watch(1.3)
    same(Shown(w), "Rank 12 General", "but after it")
    w = Near()
    Win(w)
    w.travel(529)
    w.watch(10)
    same(Shown(w) .. " " .. tostring(Char(w).rise), "none 12", "from one battleground into the next: not in there")
    w.theEnd(1, 90, 25)
    w.watch(5)
    same(Shown(w), "none", "nor beside its results")
    Out(w)
    w.watch(1.2)
    same(Shown(w), "Rank 12 General", "but after it")
    same(Read.Card(w), "", "in place of the card of that game")
    -- Into a battleground with the screen in view.
    w.watch(5)
    w.travel(489)
    same(Shown(w) .. " " .. tostring(w.ns.IsOpen()), "none false", "a loading screen: it goes")
    Fine(w, "behind a loading screen")
end

-- With the whole interface hidden there is no window to open.
do
    local w = Near()
    w.env.UIParent:Hide()
    w.points(100)
    w.watch(8)
    same(Shown(w) .. " " .. tostring(Char(w).rise), "none 12", "the interface hidden: it waits")
    w.env.UIParent:Show()
    w.travel(1446)
    w.watch(1.2)
    same(Shown(w), "Rank 12 General", "and comes with the next loading screen")
end

-- Hidden while the screen is in view, and then a fight or a loading screen: the window that came for it alone is closed, not
-- back with the interface; where it had been open before, it is still. Either way it opens as always after that.
for _, open in ipairs({ false, true }) do
    for _, what in ipairs({ "a fight", "a loading screen" }) do
        local how = (" (%s, %s)"):format(what, open and "open before" or "closed before")
        local w = Near()
        if open then w.ns.Page("ranks") end
        w.points(100)
        w.watch(8)
        same(Shown(w), "Rank 12 General", "in view" .. how)
        w.env.UIParent:Hide()
        if what == "a fight" then w.fight() else w.travel(1446) end
        w.env.UIParent:Show()
        same(Shown(w) .. " " .. Read.Where(w), open and "none pvp ranks" or "none closed", "the interface is back" .. how)
        if what == "a fight" then w.peace() end
        w.watch(3)
        same(Shown(w), "none", "seen long enough: it does not come again" .. how)
        if open then w.ns.Toggle() end
        w.ns.Toggle()
        same(tostring(w.ns.IsOpen()) .. " " .. w.ns.InView(), "true summary", "opened again: the Summary" .. how)
        Fine(w, "hidden meanwhile" .. how)
    end
end

------------------------------------------------------------------ out in the world: a quest's Rank Points

do
    local w = Near({ quests = { [96918] = { name = "Field of Honor: Week 7", honor = 300, points = 750 } }, here = { [96918] = true } })
    -- The card of a game that is still in view goes.
    w.travel(489)
    w.pass(600)
    w.theEnd(1, 90, 25)
    w.pass(6)
    Out(w)
    w.watch(2)
    check(Read.Card(w) ~= "", "the card of a game lost")
    w.handIn(96918)
    w.honor(300, 0)
    w.points(750)
    w.watch(5.5)
    same(Shown(w), "Rank 12 General", "a quest's Rank Points bring the rank: the screen as well")
    same(Read.Card(w), "", "and the card goes")
    Close(w)
    w.watch(20)
    same(Shown(w) .. " " .. Heard(w), "none 1", "once")
    Fine(w, "a quest")
end

-- Two ranks shortly after each other: the higher one, once.
do
    local w = Near()
    Win(w)
    w.points(RANKS[13] - RANKS[12] + 17)
    w.pass(5)
    same(Char(w).rise, 13, "of two ranks the higher one waits")
    Out(w)
    w.watch(1.2)
    same(Shown(w), "Rank 13 Warlord", "and comes")
    Close(w)
    w.watch(10)
    same(Shown(w) .. " " .. Heard(w), "none 1", "by itself")
    -- A new one with the screen of the last still in view.
    w = Near()
    w.points(100)
    w.watch(6)
    same(Shown(w), "Rank 12 General", "the one in view")
    w.points(RANKS[13] - RANKS[12] + 17)
    w.watch(6)
    same(Shown(w), "Rank 13 Warlord", "the next in its place")
    Close(w)
    same(tostring(w.ns.IsOpen()), "false", "a click: the window came for them alone, and goes")
    Fine(w, "two ranks")
end

------------------------------------------------------------------ where it is not wanted

do
    local w = Near()
    Turn(w, "card", false)
    Win(w)
    same(tostring(Char(w).rise), "nil", "no cards after a game wanted: no screen kept")
    Out(w)
    w.watch(5)
    same(Shown(w) .. " " .. Heard(w), "none 0", "nor any to come")
    -- Turned off only while it waits.
    w = Near()
    Win(w)
    Turn(w, "card", false)
    Out(w)
    w.watch(5)
    same(Shown(w) .. " " .. tostring(Char(w).rise), "none nil", "turned off while it waited: it does not come, then or later")
    -- Without the addon's sounds.
    w = Near()
    Turn(w, "sound", false)
    Win(w)
    Out(w)
    w.watch(2)
    same(Shown(w) .. " " .. Heard(w), "Rank 12 General 0", "without a sound where he wants none")
    -- A client without that sound.
    w = Near()
    w.env.SOUNDKIT.UI_PVP_HONOR_PRESTIGE_RANK_UP = nil
    w.points(100)
    w.watch(6)
    same(Shown(w), "Rank 12 General", "a game without that sound has the screen all the same")
    Fine(w, "not wanted")
end

------------------------------------------------------------------ kept until it was seen

-- The interface loaded anew beside the results, the game quit there, the rank seen first the next day: it comes once the
-- figures have settled, and once.
for _, its in ipairs({ { 2, true, "loaded anew" }, { 90, false, "another login" }, { 40000, false, "the next day" } }) do
    local w = Near()
    Win(w)
    local n = w.again({ over = false }, its[1])
    n.env.SOUNDKIT.UI_PVP_HONOR_PRESTIGE_RANK_UP = SOUND
    same(Char(n).rise, 12, its[3] .. ": kept with the character")
    n.game.field, n.game.map = nil, 1446
    n.fire("LOADING_SCREEN_ENABLED")
    n.enter(nil, its[2])
    n.fire("LOADING_SCREEN_DISABLED")
    n.watch(12)
    same(Shown(n), "Rank 12 General", its[3] .. ": it comes")
    same(Heard(n), 1, its[3] .. ": with its sound")
    n.watch(5)
    Close(n)
    local m = n.again(nil, 90).ready()
    m.watch(12)
    same(Shown(m) .. " " .. tostring(Char(m).rise), "none nil", its[3] .. ": and only once")
    Fine(n, its[3])
end

-- A season ended while he was away: the rank is not his any more.
do
    local w = Near()
    Win(w)
    local n = w.again({ over = false, total = 0, season = 2, limit = 1 }, 40000)
    n.game.field, n.game.map = nil, 1446
    n.enter()
    n.watch(20)
    same(Shown(n), "none", "the season over: a rank he has no longer has no screen")
    n.travel(489)
    n.pass(600)
    n.theEnd(0, 300, 100)
    n.pass(6)
    Out(n)
    n.watch(3)
    same(Shown(n) .. " " .. tostring(Char(n).rise), "none nil", "nor later")
    check(Read.Card(n) ~= "", "and the first game of the new one has its card")
    Fine(n, "another season")
end

------------------------------------------------------------------ what is on it

-- Each rank for each class of both sides: its number, its title and what it unlocks, each piece in its place, nothing cut
-- short, and nothing on it that does not belong to it.
local CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }
local pieces = 0
for _, side in ipairs({ "Horde", "Alliance" }) do
    for _, class in ipairs(CLASSES) do
        if not (side == "Horde" and class == "PALADIN" or side == "Alliance" and class == "SHAMAN") then
            local w = New({ game = { total = RANKS[14], limit = 14, class = class, faction = side,
                race = side == "Horde" and "Orc" or "Human", raceID = side == "Horde" and 2 or 1 } }).ready()
            w.ns.Toggle()
            for rank = 1, 14 do
                Char(w).rise = rank
                w.ns.NewRank.Come()
                w.watch(2.6)
                local what = ("%s, %s, rank %d"):format(side, class, rank)
                same(Shown(w):match("^Rank %d+"), "Rank " .. rank, what)
                check(not Read.Rise(w):find("wrong"), what .. ": its emblem")
                check(select(2, Read.Rise(w):gsub(" | ", "")) >= 1, what .. ": what it unlocks: " .. Read.Rise(w))
                local at = Places(w)
                same(table.concat(at.wrong, ", ") .. table.concat(at.cut, ", "), "", what .. ": each in its place")
                -- A click on a piece is one like any other: it closes.
                if rank % 5 == 0 then
                    local seen = Read.Seen(w)
                    local piece = seen.Icons()[1]
                    if piece then
                        check(seen.Point(piece) ~= "", what .. ": a piece tells what it is")
                        w.point(nil)
                        w.click(piece)
                        same(Shown(w), "none", what .. ": a click on a piece closes it too")
                        pieces = pieces + 1
                    end
                end
            end
            Fine(w, side .. ", " .. class)
        end
    end
end

check(pieces >= 16, "pieces clicked: " .. pieces)

-- With his whole log, the window's other pages are as they were after it.
do
    local w = Scenes.week(addonDir, { game = { total = RANKS[12] - 40, limit = 13 } })
    w.ns.Page("ranks")
    local before = Read.Seen(w).Left()
    w.points(100)
    w.watch(6)
    same(Shown(w), "Rank 12 General", "with a week's log")
    Close(w)
    same(Read.Where(w) .. " " .. Read.Lit(w), "pvp ranks Ranks", "the page Ranks again")
    same(before .. "\n" .. Read.Seen(w).Left(), "General\nunlocks Elite Legs and Shoulders\nWarlord\nunlocks Elite Chest and Helmet",
        "with the next rank on it")
    Fine(w, "a week's log")
end

print(failed == 0 and ("pvp rise: ok (%d checks)"):format(count) or ("pvp rise: %d of %d FAILED"):format(failed, count))
os.exit(failed == 0 and 0 or 1)
