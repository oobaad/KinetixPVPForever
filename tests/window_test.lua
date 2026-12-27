-- KinetixPVPForever's window: how it opens, closes, is dragged and how large it is; the way between its pages; what its PVP
-- pages say in the odd cases the logs of tour_test.lua and evenings_test.lua do not hold; the card after a game; Escape, and
-- what a fight forbids; the game that tells less than it should; the button on the minimap, and the files beside the code.
-- The character's figure and the page Mount are stage_test.lua's; what each page says word for word is tour_test.lua's.
-- usage (from the project's folder): lua tests/window_test.lua KinetixPVPForever [stop]
local addonDir = arg[1] or "KinetixPVPForever"
local World = dofile("tests/madeup_game.lua")
local Scenes = dofile("tests/scenes.lua")
local Read = dofile("tests/read_cards.lua")
local Boxes = dofile("tests/boxes.lua")
local Every = dofile("tests/every.lua")
local Seen, Card, Filled = Read.Seen, Read.Card, Read.Filled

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

local function New(opt) return World(addonDir, opt).load() end
local function Frame(w) return w.env.KinetixPVPForeverFrame end
local function Char(w) return w.env.KinetixPVPForeverChar end
-- One of the logs of scenes.lua, its window open on a page of the PVP tab.
local function Open(scene, page, opt)
    local w = Scenes[scene](addonDir, opt)
    w.ns.Page(page, "pvp")
    return w
end
local function Go(w, word) check(Seen(w).Click(word), "a click on " .. word) end
local function Click(w, piece, what) check(piece and w.click(piece), "a click on " .. what) end
-- Nothing wrong in how what is in view stands; what was cut short, if anything, in a line.
local function Stands(w, what, frame)
    local at = Seen(w, frame)
    for _, wrong in ipairs(at.wrong) do check(false, what .. ": " .. wrong) end
    count = count + 1
    return table.concat(at.cut, ", ")
end
-- What is told of a piece, " | " between the lines and a colon between a word and its figure; each in its color: the first
-- line white, words gold, figures white, what a click does gray. "" for nothing.
local GOLD, WHITE = "1 0.82 0", "1 1 1"
local function Tip(w, piece)
    w.enterFrame(piece)
    local words = {}
    for i, line in ipairs(w.tooltip.shown and w.tooltip.lines or {}) do
        words[i] = line.right and line.text .. ": " .. line.right or line.text
        local color = table.concat(line.color, " ") .. (line.right and ", " .. table.concat(line.rightColor, " ") or "")
        local wanted = line.text:find("^Click") and table.concat(w.ns.Look.GRAY, " ") or line.right and GOLD .. ", " .. WHITE
            or i == 1 and WHITE or GOLD
        if color ~= wanted then same(color, wanted, "the color of " .. words[i]) end
    end
    w.leaveFrame(piece)
    check(not w.tooltip.shown, "the tooltip goes with the pointer")
    return table.concat(words, " | ")
end
-- The list, one line of it: the first that has these words.
local function Line(w, words)
    for line in Seen.Whole(w):gmatch("[^\n]+") do if line:find(words, 1, true) then return line end end
    return "no line"
end
local function Pane(w) return w.ns.Column.Parts().pane end
local function Wheel(w, turn) Pane(w).scroll.scripts.OnMouseWheel(Pane(w).scroll, turn) end
-- The rows of the list that are lit: "Warsong | Lost | 14"; "none".
local function Lit(w)
    local found = {}
    Seen.Each(w, function(row) if row.frame.its.lit then found[#found + 1] = row.words end end)
    return found[1] and table.concat(found, "; ") or "none"
end
-- The card of the game with that number, as it begins; the made-up game.
local function CardOf(w, number)
    local char = Char(w)
    char.left = { key = char.log[number].key, entry = number, over = true, got = {} }
    w.ns.Switches.Set({ "card:bg", "card:run" }, false)
    w.ns.ResultCard.Switch()
    return w
end

------------------------------------------------------------------ built, opened, closed, moved

do
    local w = New()
    w.ready()
    check(Frame(w) == nil and not w.env.C_AddOns.IsAddOnLoaded("KinetixPVPForever_Window"), "nothing of the window until he opens it")
    w.env.SlashCmdList.KINETIXPVPFOREVER("")
    local f = Frame(w)
    same(f.width .. "x" .. f.height, "1040x600", "its size")
    local function At() return ("%s %s %.5g %.5g"):format(f.points[1][1], f.points[1][3], f.points[1][4], f.points[1][5]) end
    same(At(), "CENTER CENTER 0 -17", "in the middle of the screen, with the tabs that stand on it")
    check(f.shown, "/kpp opens it")
    same(("%s %s %s"):format(w.env.SLASH_KINETIXPVPFOREVER1, w.env.SLASH_KINETIXPVPFOREVER2, w.env.SLASH_KINETIXPVPFOREVER3),
        "/kpp /kpvp /opl", "the command, and those it had before")
    same(f.raised, 1, "above another window in the same place")
    same(w.sounds[#w.sounds], 839, "with the character window's sound")
    w.env.SlashCmdList.KINETIXPVPFOREVER("")
    check(not f.shown, "and closes it")
    same(w.sounds[#w.sounds], 840, "with its other sound")
    w.env.KinetixPVPForever_Toggle()
    check(f.shown, "the key's call opens it")
    local cross = w.ns.Menu.Parts().cross
    w.enterFrame(cross)
    same(Read.Tone(cross.art), "ffffff", "the cross lights up")
    w.leaveFrame(cross)
    same(Read.Tone(cross.art), "cfc2ab", "and goes back")
    check(w.click(cross) and not f.shown, "the cross closes it")
    same(Char(w).place, nil, "no place to be kept, as it was not dragged")
    check(w.env.BINDING_NAME_KINETIXPVPFOREVER_TOGGLE == "Open or close", "the key's name in the game's Keybindings")
    check(f.strata == "MEDIUM" and f.mouse and f.clamped and f.toplevel, "a window like the game's own")
    same(w.ns.look, nil, "no other addon's art asked for")

    -- Dragged by its empty parts, by a row, a fact or the rank's bar; where it is let go it stays.
    w.ns.Toggle()
    w.drag(f, 100, -50)
    same(At() .. " " .. tostring(f.userPlaced), "CENTER CENTER 100 -67 false", "dragged, the game keeping no place of its own for it")
    local over = Seen(w).On("First Sergeant")
    w.drag(over, -30.4, 20.2)
    same(At(), "CENTER CENTER 70 -47", "by a part that has a tooltip")
    same(table.concat(Char(w).place, " "), "70 -47", "kept with the character")
    w.drag(f, 5000, 5000)
    same(At(), "CENTER CENTER 171 51", "never out of the screen, nor are its tabs")
    f.scripts.OnDragStart(f)
    w.dragged = { -180, -94 }
    local was = table.concat(Char(w).place, " ")
    w.ns.Toggle()
    check(not f.moving and table.concat(Char(w).place, " ") ~= was, "closed while it is dragged: let go there")
    was = At()
    over.scripts.OnDragStop(over)
    same(At(), was, "and the mouse let go after that moves nothing")
    w.drag(f, 40, 10)
    was = At()
    local next = w.again().ready()
    next.ns.Toggle()
    f = Frame(next)
    same(At(), was, "the same at the next login")
    same(#w.blocked + #next.blocked, 0, "nothing the game forbids")
end
-- By any piece of it at all that takes the mouse, but for what is there to be dragged itself: a macro, onto a bar, the
-- piece of a bar that scrolls, and the character, who turns; and for the cross and a field to write in.
for _, scene in ipairs({ "week", "odds" }) do
    local w, pages = Scenes[scene](addonDir), 0
    w.ns.Toggle()
    w.dragged = { 0, 0 }
    Every(w, function(name)
        w.watch(0.2)
        local at, taken, own = Seen(w), 0, { [w.ns.Menu.Parts().cross] = true, [Pane(w).knob] = true }
        own[select(2, w.ns.Figure.Scene())] = true
        for _, f in ipairs(w.frames) do
            if (f.mouse or f.kind == "Button") and f:IsVisible() and f.kind ~= "EditBox" and not own[f] and f ~= w.env.UIParent
                and at.Inside(f) then
                taken = taken + 1
                check(f.drags and f.drags[1] == "LeftButton", "what takes the mouse can be dragged, on " .. name)
                if f.scripts.OnDragStart then f.scripts.OnDragStart(f) end
                same(Frame(w).moving == true, not (f.its and f.its.Drag), "and moves the window, but for a macro, on " .. name)
                if f.scripts.OnDragStop then f.scripts.OnDragStop(f) end
                check(not Frame(w).moving, "until it is let go")
            end
        end
        w.held, pages = nil, pages + 1
        check(taken > 3, "some of those on " .. name .. ": " .. taken)
    end)
    check(pages > 80, "every page: " .. pages)
end

-- In each of its three sizes: as many times as large, with its place kept in the screen's units, and never out of the
-- screen; nothing lies wrong in it, and dragged it goes as far as the mouse does.
do
    local w = Open("week", "settings")
    local f = Frame(w)
    local function Middle()
        local x, y = f:GetCenter()
        return ("%.0f %.0f"):format(x * f:GetScale() - 1399 / 2, y * f:GetScale() - 787 / 2)
    end
    w.drag(f, 60, 0)
    same(Middle(), "60 -17", "dragged")
    for _, its in ipairs({ { "90%", 0.9, "223 -115" }, { "100%", 1, "170 -84" }, { "115%", 1.15, "91 -38" } }) do
        check(Boxes.Open(w, "size").Click(its[1]), "a click on " .. its[1])
        same(f:GetScale(), its[2], "its size, " .. its[1])
        same(Middle(), "60 -17", "where it stood, at " .. its[1])
        for _, page in ipairs({ "summary", "history", "ranks", "gear" }) do
            w.ns.Page(page)
            w.watch(0.5)
            same(Stands(w, page .. " at " .. its[1]), "", "nothing cut on " .. page)
        end
        w.drag(f, 10, 5)
        same(Middle(), "70 -12", "dragged on as far as the mouse goes, at " .. its[1])
        w.drag(f, 5000, -5000)
        same(Middle(), its[3], "and no further than the screen, at " .. its[1])
        w.drag(f, 60 - Char(w).place[1], -17 - Char(w).place[2])
    end
    local next = w.again().ready()
    next.ns.Toggle()
    same(("%g %.0f %.0f"):format(Frame(next):GetScale(), next.ns.char.place[1], next.ns.char.place[2]), "1.15 60 -17",
        "size and place the same at the next login")
end

------------------------------------------------------------------ the way between the pages

-- Which words the menu has, where each leads and back is tour_test.lua's.
do
    local w = Open("day", "summary")
    local function Tone(word) return Read.Tone(Seen(w).Find(word).r) end
    same(Tone("Summary") .. " " .. Tone("Ranks"), "ffd27d cfc2ab", "the word of the one in view is gold")
    local ranks = Seen(w).On("Ranks")
    w.enterFrame(ranks)
    same(Tone("Ranks"), "ffe6b0", "another one brighter under the pointer")
    w.leaveFrame(ranks)
    same(Tone("Ranks"), "cfc2ab", "and back")
    local many = #w.sounds
    Go(w, "History")
    same(Read.Where(w) .. " " .. w.sounds[#w.sounds] .. " " .. #w.sounds - many, "pvp history "
        .. w.env.SOUNDKIT.IG_CHARACTER_INFO_TAB .. " 1", "the History, with the sound of a page turned")
    -- An older version's page, which is no more; and whatever page it was left on, it opens on Summary.
    Go(w, "Ranks")
    Char(w).tab = "week"
    local next = w.again().ready()
    next.ns.Toggle()
    same(Read.Where(next), "pvp summary", "it opens on Summary again, whatever page it was left on")
    Seen(next).Click("Career")
    next.ns.Toggle()
    next.ns.Toggle()
    same(Read.Where(next), "pvp summary", "closed and opened again: on Summary")
    -- Hidden with the whole interface (Alt-Z) it is not closed: it comes back as it was, without a sound; and while nothing
    -- is to be seen its key does nothing.
    next.ns.Page("ranks")
    local heard, window = #next.sounds, Frame(next)
    next.env.UIParent:Hide()
    check(not window:IsVisible(), "hidden with the rest")
    next.ns.Toggle()
    next.pass(1)
    next.env.UIParent:Show()
    check(window:IsVisible(), "and back")
    same(Read.Where(next), "pvp ranks", "on the same page")
    same(#next.sounds, heard, "without a sound")
    next.ns.Toggle()
    next.ns.Toggle()
    same(Read.Where(next), "pvp summary", "closed after that: on Summary once more")
end

------------------------------------------------------------------ who he is

-- What stands at the foot of the Summary's left, in a line: the sign's number, his rank, the bar, the line under it.
local function Him(w)
    local words, at = {}, Seen(w)
    for line in at.Left():gmatch("[^\n]+") do words[#words + 1] = line end
    return table.concat(words, " | ")
end
do
    local w = Open("day", "summary")
    same(Him(w), "Stone Guard | 8,177 honor | 1,135 / 1,650 | 6 | 515 to Blood Guard, 6 wins", "his rank and how far the next one is")
    local all = Seen(w).On("Stone Guard")
    same(Tip(w, all), "6 Stone Guard | Rank Points: 7,885 | Weekly maximum: Lieutenant General | Warsong Gulch, Arathi Basin, Darkspear "
        .. "Islands: 6 wins, 100 each | Honor: 8,177 of 25,000 | Kills: 2,190", "more of it under the pointer")
    for _, words in ipairs({ "1,135 / 1,650", "515 to Blood Guard, 6 wins", "6" }) do
        same(Seen(w).On(words) == all, true, "all of it is one: " .. words)
    end
    Go(w, "1,135 / 1,650")
    same(Read.Where(w), "pvp ranks", "a click on it opens the Ranks")
    Go(w, "Summary")

    -- Rank Points that come while it is open move it at once.
    w.points(515)
    w.pass(5)
    w.ns.NewRankPage.Close()
    same(Him(w), "Blood Guard | 8,177 honor | 0 / 1,800 | 7 | 1,800 to Legionnaire, 18 wins", "a rank reached: its sign, and from nothing")
    w.points(450)
    w.pass(5)
    same(Him(w), "Blood Guard | 8,177 honor | 450 / 1,800 | 7 | 1,350 to Legionnaire, 14 wins", "and on from there")
    -- The game tells of a rank and of the points into it one after the other: for a moment they may be too many, or none.
    for _, its in ipairs({ { 99999, "Blood Guard | 8,177 honor | 1,800 / 1,800 | 7 | 0 to Legionnaire" },
        { -50, "Blood Guard | 8,177 honor | 0 / 1,800 | 7 | 1,800 to Legionnaire, 18 wins" } }) do
        w.game.stale = its[1]
        w.ns.Redraw()
        same(Him(w), its[2], "told " .. its[1] .. " points into it")
    end
    w.game.stale = nil
    w.ns.Redraw()

    -- At the highest where the game tells a threshold all the same (topNeed), as it may: nothing to come, no wins.
    w = New({ game = { total = 24750, limit = 14, topNeed = 2500 } }).ready()
    w.ns.Toggle()
    same(Him(w), "High Warlord | 1,200 honor | 14 | Highest rank", "the highest, a threshold told")
    same(Tip(w, Seen(w).On("High Warlord")), "14 High Warlord | Rank Points: 24,750 | Honor: 1,200 of 25,000 | Kills: 812",
        "and no wins under the pointer")

    -- Below the first rank, in the first one, at the highest and past it; and where the game tells no limit.
    for _, its in ipairs({ { 100, "Odoba | 1,200 honor | 100 / 750 | 650 to Scout, 7 wins" }, { 0,
        "Odoba | 1,200 honor | 0 / 750 | 750 to Scout, 8 wins" },
        { 800, "Scout | 1,200 honor | 50 / 900 | 1 | 850 to Grunt", 1 }, { 24750, "High Warlord | 1,200 honor | 14 | Highest rank" },
        { 30000, "High Warlord | 1,200 honor | 14 | Highest rank" } }) do
        w = New({ game = { total = its[1], limit = its[3] or 14 } }).ready()
        w.ns.Toggle()
        same(Him(w), its[2], "at " .. its[1] .. " Rank Points")
        w.game.limit = 0
        w.ns.Redraw()
        check(not Seen(w).Tip(its[1] < 750 and "Odoba" or its[1] == 800 and "Scout" or "High Warlord"):find("maximum", 1, true),
            "no limit told, none of it at " .. its[1])
    end
    for _, side in ipairs({ "Horde", "Alliance" }) do
        w = Scenes.day(addonDir, { game = { faction = side } })
        w.env.C_MajorFactions = nil
        w.ns.Toggle()
        same(Him(w), "Odoba | 8,177 honor", "no rank told, " .. side)
        same(Stands(w, "no rank told"), "", "nothing cut")
    end
    w = Scenes.day(addonDir)
    for rank = 5, 18 do w.env["PVP_RANK_" .. rank .. "_0"] = nil end
    w.ns.Toggle()
    same(Him(w), "Rank 6 | 8,177 honor | 1,135 / 1,650 | 6 | 515 to Rank 7, 6 wins", "no titles told: the ranks' numbers")
    same(Seen(w).Tip("Rank 6"), "6 Rank 6 / Rank Points = 7,885 / Weekly maximum = Rank 11 / Warsong Gulch, Arathi Basin, Darkspear "
        .. "Islands = 6 wins, 100 each / Honor = 8,177 of 25,000 / Kills = 2,190", "under the pointer")
    w.ns.Page("ranks")
    same(Line(w, "Rank 7"), "7 | Rank 7 / 515 to go, 6 wins | 1,135 / 1,650", "on the Ranks")
    CardOf(w, 1).watch(5)
    same(Card(w):match("[^|]+|[^|]+$"), " 1,035 / 1,650 | 7 wins to Rank 7", "and on the card")

    -- The honor on hand beside it, out of the most that can be held; spent it is less at once, and none is nothing.
    w = Open("day", "summary")
    local function Honor() return Him(w):match("[^|]*honor[^|]*") or "none" end
    same(Honor() .. "/ " .. Seen(w).Tip("8,177 honor"), " 8,177 honor / 6 Stone Guard / Rank Points = 7,885 / Weekly maximum = Lieutenant "
        .. "General / Warsong Gulch, Arathi Basin, Darkspear Islands = 6 wins, 100 each / Honor = 8,177 of 25,000 / Kills = 2,190", "his honor")
    w.honor(25000 - 8177)
    w.pass(1)
    same(Honor() .. "/ " .. Seen(w).Tip("25,000 honor"), " 25,000 honor / 6 Stone Guard / Rank Points = 7,885 / Weekly maximum = "
        .. "Lieutenant General / Warsong Gulch, Arathi Basin, Darkspear Islands = 6 wins, 100 each / Honor = 25,000 of 25,000 / You can't "
        .. "earn more until you spend some. / Kills = 2,190", "the most there can be")
    check(Seen(w).Find("25,000 honor").r.text:find("|cffff806a25,000 honor|r", 1, true), "and red, as the game has it")
    w.ns.Page("gear")
    same(Read.Tone(Seen(w).Find("25,000").r), "ff806a", "on Gear, where it is spent, as red")
    w.ns.Page("summary")
    w.honor(8177 - 25000)
    w.pass(1)
    w.honor(-177)
    w.pass(1)
    same(Honor(), " 8,000 honor ", "spent")
    w.honor(-8000)
    w.pass(1)
    same(Honor(), "none", "none left")
    w.env.C_CurrencyInfo.GetCurrencyInfo = function() return { quantity = 500 } end
    w.ns.Redraw()
    same(Honor() .. "/ " .. Seen(w).Tip("500 honor"), " 500 honor / 6 Stone Guard / Rank Points = 7,885 / Weekly maximum = Lieutenant "
        .. "General / Warsong Gulch, Arathi Basin, Darkspear Islands = 6 wins, 100 each / Honor = 500 / Kills = 2,190",
        "the most there is not told")
    w.env.C_CurrencyInfo = nil
    w.ns.Redraw()
    same(Honor(), "none", "not told")
end
-- Every rank of both sides, at its beginning and just before its end: its words have room, here and on the card, and say the
-- same; the longest title with the longest name the game allows.
for _, side in ipairs({ "Horde", "Alliance" }) do
    local s = New({ game = { total = 0, limit = 14, faction = side } }).ready()
    s.travel(489)
    s.pass(60)
    s.matchOver(side == "Horde" and 0 or 1, 600)
    s.honor(100, 49)
    s.points(100)
    s.travel(1446)
    s.pass(5)
    s.watch(5)
    s.ns.Toggle()
    for _, total in ipairs({ 0, 1, 749, 750, 1649, 1650, 2699, 2700, 3899, 3900, 5249, 5250, 6749, 6750, 8399, 8400, 10199, 10200,
        12149, 12150, 14249, 14250, 16599, 16600, 19099, 19100, 21749, 21750, 24749, 24750 }) do
        s.game.total, Char(s).total = total, total
        s.ns.Redraw()
        s.ns.ResultCard.Switch()
        s.ns.ResultCard.Switch()
        s.watch(4)
        same(Stands(s, side .. " at " .. total), "", "room at " .. total)
        same(Stands(s, side .. "'s card at " .. total, s.ns.ResultCard.Frame()), "", "room on the card at " .. total)
        -- "515 to Blood Guard, 6 wins" under him, and "6 wins to Blood Guard" on the card.
        local card = s.ns.ResultCard.Frame().words
        local next, wins = Him(s):match("[%d,]+ to (.-), ([^|]*wins?)$")
        same(card.text .. " " .. card.fontSize, (next and wins .. " to " .. next or "Highest rank") .. " 12",
            "the card says the same, in its own size")
        check(next or total == 24750, "how far the next one is, at " .. total)
    end
    s.game.name, s.game.total = "Wwwwwwwwwwww", side == "Horde" and 16600 or 3900
    s.ns.Redraw()
    same(Stands(s, side .. ": a long name"), "", "nothing cut")
end

------------------------------------------------------------------ the Summary

-- What the game counts of a battleground, all he ever played, stands over what the log knows; where that is behind the log,
-- or not told, it is the log's. Since when the log's figures are is told under the pointer.
do
    local w = Open("day", "summary")
    same(Line(w, "Warsong") .. " / " .. Seen(w).Tip("Warsong"), "Warsong | 1–4 | 635 / Warsong Gulch / Rank Points = 200",
        "by the log alone")
    w.game.stats[52], w.game.stats[105] = "74", "38"
    w.ns.Redraw()
    same(Line(w, "Warsong") .. " / " .. Seen(w).Tip("Warsong"), "Warsong | 38–36 | 635 / Warsong Gulch / Rank Points = 200 / "
        .. "Since December 18 = 1–4", "all there ever were")
    w.game.stats[52], w.game.stats[105] = "4", "1"
    w.ns.Redraw()
    same(Line(w, "Warsong") .. " / " .. Seen(w).Tip("Warsong"), "Warsong | 1–4 | 635 / Warsong Gulch / Rank Points = 200",
        "a count that is behind the log's")
end

-- A battleground's reputation, its marks and a game come while the page is in view.
do
    local FORCES = { [889] = { 5950, 5, 3000, 9000 }, [510] = { 100, 4, 0, 3000 }, [729] = { -500, 3, -3000, 0 },
        [2798] = { 42700, 8, 42000, 42999 } }
    local w = Open("week", "summary", { game = { reputation = FORCES, items = { [20558] = 3, [20559] = 20, [274895] = 6 }, bank = { [20559] = 4 } } })
    same(Stands(w, "the Summary"), "", "nothing cut")
    local function Told() return Line(w, "Arathi") .. " / " .. Seen(w).Tip("Arathi") end
    same(Told(), "Arathi | 0–1 | 212 / Arathi Basin / Rank Points = 25 / Marks = 24 / Neutral = 100 / 3,000", "its marks with those in the bank")
    same(Seen(w).Tip("Darkspear"), "Darkspear Islands / Rank Points = 120 / Marks = 6 / Reputation = Exalted", "exalted")
    w.marks(20559, 3)
    w.game.reputation[510] = { 3000, 5, 3000, 9000 }
    w.fire("UPDATE_FACTION")
    w.pass(0.1)
    same(Told(), "Arathi | 0–1 | 212 / Arathi Basin / Rank Points = 25 / Marks = 27 / Friendly = 0 / 6,000", "marks and a reputation that came")
    w.travel(529)
    w.pass(60)
    w.theEnd(0, 900, 150)
    w.pass(5)
    same(Told(), "Arathi / Call to Arms | 1–1 | 1,112 / Arathi Basin / Rank Points = 175 / Marks = 27 / Friendly = 0 / 6,000 / Call to "
        .. "Arms: 150 Rank Points a win this week, 35 a loss.", "and a game: a win of 150 Rank Points tells of the Call to Arms")
end

-- The rows for whatever was played, nothing over anything and nothing cut: one battleground after the other, with figures as
-- large as there are none; and how large they are written.
do
    local names = { { "bg:489", "Warsong Gulch" }, { "bg:529", "Arathi Basin" }, { "bg:30", "Alterac Valley" }, { "bg:2997", "Darkspear Islands" } }
    for many = 0, 4 do
        local w = New({ game = { total = 0, reputation = { [889] = { 20000, 6, 9000, 21000 } }, items = { [20558] = 1234 } } }).ready()
        for i = 1, many do
            Char(w).names[names[i][1]] = names[i][2]
            for _ = 1, i == 1 and 1234 or 1 do
                table.insert(Char(w).log, { key = names[i][1], at = w.server - 900, till = w.server - 300, day = w.ns.Game.DayOf(w.server),
                    games = 1, result = "won", won = 1, honor = i == 1 and 1234 or 123456, points = 23456, kills = 10, seconds = 600 })
            end
        end
        w.ns.Toggle()
        local rows = { many == 0 and "Battlegrounds" or "Battlegrounds | honor" }
        for i, name in ipairs({ "Warsong", "Arathi", "Alterac", "Darkspear" }) do
            rows[i + 1] = name .. " | " .. (i > many and "Not played" or i == 1 and "1,234\u{2013}0 1,522,756" or "1\u{2013}0 | 123,456")
        end
        same(Seen(w).Right():gsub("\n", " / "), table.concat(rows, " / ") .. " / World PVP | None yet / Quests | 0 of 10", "played: " .. many)
        same(Stands(w, "played: " .. many), "", "nothing cut")
    end
    for _, scene in ipairs({ "empty", "week", "odds", "veteran" }) do
        local w = Open(scene, "summary", { game = { tongue = "deDE" } })
        same(Stands(w, "in another language, " .. scene), "", "nothing cut")
    end
end

-- Weeks handed in while the log was not there: the game says they are done; what they gave is not known.
do
    local gap = Open("day", "summary")
    Char(gap).done[96913], gap.game.finished[96913] = nil, true
    gap.ns.Redraw()
    same(Line(gap, "Quests") .. " / " .. Seen(gap).Tip("Quests"), "Quests | 7 of 10 | 3,085 / Quests / Weekly = 7 of 10 / One-time = 0 of "
        .. "13 / Rank Points = 4,000 / Before December 18 = 3,085 honor, 4,000 Rank Points", "nothing of the row's figures is from before the log")
    gap = Open("empty", "summary")
    for _, id in ipairs({ 96912, 96913, 96914 }) do gap.game.finished[id] = true end
    gap.ns.Redraw()
    same(Line(gap, "Quests") .. " / " .. Seen(gap).Tip("Quests"), "Quests | 3 of 10 / Quests / Weekly = 3 of 10 / One-time = 0 of 13",
        "weeks alone")
    table.insert(Char(gap).log, { key = "quest:8369", at = gap.server, day = 20804, times = 1, honor = 1 })
    gap.ns.Redraw()
    same(Line(gap, "Quests") .. " / " .. Seen(gap).Tip("Quests"), "Quests | 3 of 10 | 1 / Quests / Weekly = 3 of 10 / One-time = 0 of 13",
        "and as little as there can be")
end

-- Battlegrounds the game brings later, which the addon knows nothing of: a row for each after those it knows.
do
    local function Gates(w, list)
        for i, its in ipairs(list) do
            local key = "bg:300" .. i
            Char(w).names[key] = its[1]
            table.insert(Char(w).log, { key = key, at = w.server, till = w.server, day = 20804, games = 1, won = 1, result = "won",
                honor = its[2], points = 40, kills = 9 })
        end
        w.ns.Redraw()
        return Seen.Whole(w):gsub("\n", " / ")
    end
    local w = Open("odds", "summary")
    same(Gates(w, { { "The Northern Gates", 300 }, { "The Southern Gates", 100 } }), "Battlegrounds | honor / Warsong | 1 game | 50 / "
        .. "Arathi | 0–1 | 243 / Alterac | 1–0 | 11 / Darkspear | 1 game | 140 / The Northern Gates | 1–0 | 300 / The Southern Gates | 1–0 | "
        .. "100 / World PVP | 4 kills | 214 / Quests | 7 of 10 | 3,385", "two of them")
    same(Stands(w, "two of them"), "", "nothing cut")
    same(Seen(w).Tip("The Northern Gates"), "The Northern Gates / Rank Points = 40", "a battleground new to the log")
    w = Open("empty", "summary")
    same(Gates(w, { { "The Northern Gates", 300 }, { "The Southern Gates", 100 }, { "The Eastern Gates", 200 } }), "Battlegrounds | honor "
        .. "/ Warsong | Not played / Arathi | Not played / Alterac | Not played / Darkspear | Not played / The Eastern Gates | 1–0 | 200 / "
        .. "The Northern Gates | 1–0 | 300 / The Southern Gates | 1–0 | 100 / World PVP | None yet / Quests | 0 of 10", "three of them")
    -- Its name longer than there is room for.
    Char(w).names["bg:3002"] = "The Second Battle for the Northern Gates of the Darkspear Islands"
    w.ns.Redraw()
    same(Stands(w, "a long name"), "", "how much of its name is cut")
    local LONGEST = "The Second Battle for the Northern Gates of the Darkspear Islands"
    check(Seen.To(w, LONGEST).Tip(LONGEST):find("^" .. LONGEST) ~= nil, "whole under the pointer")
end

-- What stands in the place of the games where none was won or lost: one that was only left early; a draw, and one whose end
-- nobody told, and those left early then count for nothing; and on the battleground's own page the same.
do
    local w = New({ game = { total = 0 } }).ready()
    Char(w).names["bg:489"] = "Warsong Gulch"
    local function Add(result)
        table.insert(Char(w).log, { key = "bg:489", at = w.server, till = w.server, day = 20804, games = 1, result = result, honor = 4, kills = 2 })
        w.ns.Page("summary")
        local words = Line(w, "Warsong") .. " / " .. Seen(w).Tip("Warsong")
        Go(w, "Warsong")
        words = words .. " / " .. Seen(w).Left():gsub("\n", " | ")
        Go(w, "‹ Summary")
        return words
    end
    same(Add("left"), "Warsong | 1 left early | 4 / Warsong Gulch / Left early = 1 / ‹ Summary | Warsong Gulch | 1 left early "
        .. "| Your game › | I'm up for it", "left early once")
    same(Add("draw"), "Warsong | 1 game | 8 / Warsong Gulch / Left early = 1 / ‹ Summary | Warsong Gulch | 2 kills | Your 2 "
        .. "games › | I'm up for it", "a draw")
    same(Add(nil), "Warsong | 2 games | 12 / Warsong Gulch / Left early = 1 / ‹ Summary | Warsong Gulch | 2 kills | Your 3 "
        .. "games › | I'm up for it", "and one nobody knows the end of")
    same(Add("lost"), "Warsong | 0–1 | 16 / Warsong Gulch / Left early = 1 / ‹ Summary | Warsong Gulch | 0–1 | 0% won | 2 "
        .. "kills | Your 4 games › | I'm up for it", "its games once one was played to its end")
end

------------------------------------------------------------------ the History

-- The wheel, the bar's piece and its ends; where it was scrolled to stays as something comes and as he comes back from
-- another page, and opening begins at the top.
do
    local w = Open("week", "history")
    local pane = Pane(w)
    check(pane.line.shown and pane.knob.shown, "more than fits: a bar")
    same(pane.offset, 0, "from the top")
    local top = pane.knob.points[1][5]
    Wheel(w, -1)
    check(pane.offset > 60 and pane.offset < 160, "some rows down: " .. pane.offset)
    check(pane.knob.points[1][5] < top, "the bar with it")
    Wheel(w, 1)
    Wheel(w, 1)
    same(pane.offset .. " " .. pane.knob.points[1][5], "0 " .. top, "never above its top")
    for _ = 1, 60 do Wheel(w, -1) end
    local most = pane.height - pane.scroll:GetHeight()
    same(pane.offset, most, "nor below its end")
    same(Seen(w).Right():match("([^\n]+)$"), "Invaders of Alterac Valley | 75", "the last one whole in view")
    -- Its piece dragged: from one end to the other, and as far as the pointer goes.
    local knob = pane.knob
    w.mouse = { 900, 400 }
    knob.scripts.OnMouseDown(knob)
    local way = pane.line.height - knob.height
    w.mouse = { 900, 400 + way / 2 }
    knob.scripts.OnUpdate(knob)
    check(math.abs(pane.offset - most / 2) < 0.01, "half way up")
    w.mouse = { 900, 3000 }
    knob.scripts.OnUpdate(knob)
    same(pane.offset, 0, "to the top and no further")
    knob.mouseOver = true
    knob.scripts.OnMouseUp(knob)
    check(knob.scripts.OnUpdate == nil, "let go")
    local bright = Read.Tone(knob.art)
    knob.mouseOver = nil
    w.enterFrame(knob)
    same(Read.Tone(knob.art), bright, "bright under the pointer")
    w.leaveFrame(knob)
    check(Read.Tone(knob.art) ~= bright, "and back")
    knob.scripts.OnMouseDown(knob)
    w.ns.Toggle()
    knob.scripts.OnHide(knob)
    check(knob.scripts.OnUpdate == nil, "let go as the window closes")
    w.ns.Page("history")
    -- What comes while one reads further down leaves that where it is.
    Wheel(w, -1)
    Wheel(w, -1)
    local before = pane.offset
    w.kill()
    w.honor(9, 6)
    w.pass(5)
    same(pane.offset, before, "not moved by what comes")
    same(Seen.Whole(w):gsub("\n", " / "):sub(1, 60), "Friday, December 18 | 1–4 / Tanaris | 1–0 | 9 / Warsong ", "which is at its top")
    -- Nor by a look at another page that leads back.
    same(pane.offset, before, "nor by a look at all of it")
    w.ns.Go("field", { place = "bg:489" })
    Go(w, "‹ History")
    same(pane.offset, before, "nor by a look at another page")
    w.ns.Toggle()
    w.ns.Page("history")
    same(pane.offset, 0, "opened again it begins at the top")
    -- A short one has no bar.
    w = Open("empty", "history")
    pane = Pane(w)
    check(not (pane.line.shown or pane.knob.shown), "all in view, no bar")
    Wheel(w, -1)
    same(pane.offset, 0, "nothing to scroll")
end

-- A row under the pointer keeps telling of itself while the list moves, until it is out of view; its piece may be another
-- row's by then, which tells of that one.
do
    local w = Open("week", "history")
    local row = Seen.To(w, "Hillsbrad Foothills").Row("Hillsbrad Foothills")
    Wheel(w, 1)
    w.point(row)
    local seen, others = 0, 0
    for _ = 1, 12 do
        same(w.tooltip.shown and w.tooltip.lines[1].text, "Hillsbrad Foothills", "in view, it tells of itself")
        seen = seen + 1
        Wheel(w, -1)
        if not row:IsVisible() or row.its.Tip()[1] ~= "Hillsbrad Foothills" then break end
    end
    check(seen > 1 and seen < 12, "for some turns of the wheel: " .. seen)
    check(not w.tooltip.shown, "out of view, nothing is told")
    for _ = 1, 12 do
        Wheel(w, 1)
        if row:IsVisible() then
            w.point(nil)
            w.point(row)
            same(w.tooltip.lines[1].text, row.its.Tip()[1], "of the row that is there now")
            others = others + 1
        end
    end
    check(others > 1, "again with every row it is given")
    w.ns.Toggle()
    check(not w.tooltip.shown, "closed, nothing is told any more")
end

-- ns.OpenGame: the window on a game, lit and in view, and at its left what it was; one that is not there: the newest.
do
    local function Shown(w) return Lit(w) .. " / " .. Seen(w).Left():match("^[^\n]+\n[^\n]+"):gsub("\n", " | ") end
    local other = Open("week", "summary")
    other.ns.OpenGame(1)
    same(Shown(other), "Warsong | Lost | 170 / Warsong Gulch | 1:30 PM, 14 minutes | Defeat", "from the Summary")
    local w = Scenes.week(addonDir)
    local log = Char(w).log
    w.ns.OpenGame(#log)
    same(Read.Where(w), "pvp history", "the History")
    local NEWEST = Shown(w)
    same(NEWEST, "Warsong | Lost | 14 / Warsong Gulch | 12:37 PM, 7 minutes | Defeat", "the last game")
    w.ns.OpenGame(1)
    same(Shown(w), "Warsong | Lost | 170 / Warsong Gulch | 1:30 PM, 14 minutes | Defeat", "the first one, scrolled to")
    check(Pane(w).offset > 500, "further down")
    check(Seen(w).Right():find("Warsong | Lost | 170", 1, true) ~= nil, "and in view")
    w.ns.OpenGame(9999)
    same(Shown(w), NEWEST, "one that is not there: the newest")
    w.ns.OpenGame(3)
    w.ns.Toggle()
    w.ns.Page("history")
    same(Shown(w) .. " " .. Pane(w).offset, NEWEST .. " 0", "closed and opened again: the newest lit, at the top")
end

-- A click on a row picks it, that row alone, and the list stays where it is; what was before the log is not to be picked. With
-- Shift a game goes into the chat box instead.
do
    local w = Open("week", "history")
    local many = #w.sounds
    for _, its in ipairs({ { "Arathi", "Arathi | Lost | 212" }, { "Hillsbrad Foothills", "Hillsbrad Foothills | 14–0 | 118" }, { "Week 7",
        "Week 7 | 300" }, { "Darkspear", "Darkspear | Draw | 245" } }) do
        local at = Seen.To(w, its[1])
        local was = Pane(w).offset
        at.Click(its[1])
        same(Lit(w):gsub(";.*", "; more"), its[2], "lit alone")
        same(Pane(w).offset, was, "the list not moved, " .. its[1])
    end
    same(#w.sounds, many + 4, "with a sound each")
    local before = Seen(w).Left()
    for _, words in ipairs({ "Games", "Field of Honor", "For Great Honor" }) do
        local row = Seen.To(w, words).Row(words)
        w.click(row)
        same(Seen(w).Left(), before, "not picked: " .. words)
        check(not (row.its.lit or Seen(w).Tip(words):find("Click", 1, true)), "nor lit, and no word of a click")
    end
    w.ns.OpenGame(1)
    before = Seen(w).Left()
    Pane(w).Set(Pane(w).height, 0)
    w.shift = true
    Seen(w).Click("Warsong")
    w.shift = nil
    same(w.chat[#w.chat], "opened: Warsong Gulch: lost, 7 kills, 5 deaths, 14 honor", "its result in the chat box")
    same(Seen(w).Left(), before, "and it is not picked")
end

-- All there is to a game under the pointer: its place among the players at its damage and its healing, how long it took.
do
    local w = Open("odds", "history")
    local entry = Char(w).log[1]
    entry.healing, entry.damage, entry.seconds = 25123, 91234, 3720
    w.ns.OpenGame(1)
    local function Told() return Seen(w).Tip("Defeat") end
    same(Told(), "Arathi Basin / Length = 1 h 2 min / Damage = 91,234 (3rd of 30) / Healing = 25,123 (21st of 30) / Bases Assaulted = 4 / "
        .. "Bases Defended = 2 / Honor from kills = 112 / Shift-click: write it in the chat", "with its figures, and a long game")
    for at, words in pairs({ [2] = "2nd", [4] = "4th", [10] = "10th", [11] = "11th", [12] = "12th", [13] = "13th", [20] = "20th",
        [22] = "22nd", [23] = "23rd", [30] = "30th", [101] = "101st", [111] = "111th" }) do
        entry.place.damage = at
        same(Told():match("%((%w+) of 30%) / Healing"), words, "place " .. at)
    end
    entry.damage = 0
    check(not Told():find("Damage", 1, true), "no place for no damage")
    entry.place = nil
    same(Told():match("Healing[^/]+"), "Healing = 25,123 ", "without a place among the players")
    entry.limit, entry.points = true, nil
    check(Told():find("Weekly maximum reached: no Rank Points", 1, true) ~= nil, "why it gave no Rank Points")
    for _, its in ipairs({ { 20, "1 min" }, { 89, "1 min" }, { 91, "2 min" }, { 3569, "59 min" }, { 3570, "1 h 0 min" }, { 3600, "1 h 0 min" },
        { 7140, "1 h 59 min" }, { 7260, "2 h 1 min" } }) do
        entry.seconds = its[1]
        same(Told():match("Length = ([^/]+) "), its[2], its[1] .. " seconds")
    end
    -- One left before anything came of it but a little honor: no figure for what it was not played to the end for.
    entry.result, entry.kills, entry.blows, entry.deaths, entry.damage, entry.points = "left", 0, nil, nil, nil, nil
    w.ns.Redraw()
    same(Seen(w).Left():gsub("\n", " | "), "Arathi Basin | 10:00 AM, after 18 minutes | Left early | 212 honor | 1 mark",
        "no kills, and no 0 for them")
    -- Several of one quest in a row are one line with each of them told; the days' and the games' names as long as none are.
    w = Open("turnins", "history")
    same(Seen.To(w, "Conflict at Darkspear Islands").Tip("Conflict at Darkspear Islands"), "Conflict at Darkspear Islands / Turned in "
        .. "11:32 AM = 50 honor / Turned in 11:31 AM = 100 honor", "each time one was handed in")
    same(Seen.To(w, "For Great Honor").Tip("For Great Honor"), "For Great Honor / Turned in 11:30 AM = 500 honor", "one handed in once")
    w = Open("long", "history")
    for number = 1, 12 do
        w.ns.OpenGame(#Char(w).log + 1 - number)
        w.watch(0.2)
        for _, words in ipairs(Seen(w).cut) do check(#words > 45, "cut short: " .. words) end
        Stands(w, "a long game, " .. number)
    end
    -- The games of before the log, where the game's statistics tell of them.
    w = Open("week", "history", { game = { played = "140", won = "80" } })
    same(Line(w, "Games") .. " / " .. Seen.To(w, "Games").Tip("Games"), "Games | 71–42 / Games / Games from before this log began. The "
        .. "game keeps no honor for them. / Kills = 1,802 / Rank Points = 1,205", "won and lost before it")
    w = Open("empty", "history", { game = { played = "4", won = "2" } })
    same(Seen.Whole(w):gsub("\n", " / "), "Before December 18 / Games | 2–2", "as many of the one as of the other")
end

------------------------------------------------------------------ the Ranks

-- The page where the game tells nothing of the ranks but their names.
local BARE = "1 | Scout / 2 | Grunt / 3 | Sergeant / 4 | Senior Sergeant / Still to come / 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14"
-- The numbers of the four with a row, and of all others; what is picked in brackets; and its words at the left.
local function Rows(w)
    local rows, others, picked = {}, {}, w.ns.Menu.At().here.pick
    for _, row in ipairs(Seen(w).Rows()) do
        if row.words:find("^%d+ | %a") or row.words:find("^%d+ | %d+ %+") then
            rows[#rows + 1] = (row.frame.its.lit and "[" or "") .. row.words:match("^%d+") .. (row.frame.its.lit and "]" or "")
        elseif row.words:find("^%d+ | %d+") then
            others[1] = row.words:gsub(" |", "")
        end
    end
    return table.concat(rows, " ") .. " / " .. (others[1] or "none") .. (picked and " / picked " .. picked or "")
end
do
    local w = Open("week", "ranks")
    same(Rows(w), "[7] 8 9 10 / 1 2 3 4 5 6 11 12 13 14", "the next one and three after it; all the others; the next one lit")
    same(Seen(w).Left():gsub("\n", " | "), "Blood Guard | unlocks Battle Standard", "and what it unlocks at the left")
    same(Stands(w, "the Ranks"), "", "nothing cut")
    -- What is told of each: of one he has, of the one he has now, of the next, of one further on, of one that is not open yet.
    for _, its in ipairs({
        { "1", "1 Scout / Unlocks = Faction Tabard / Rank Points it takes = 750 / Season total = 750 / Reached" },
        { "6", "6 Stone Guard / Unlocks = Elite Faction Tabard / Rank Points it takes = 1,500 / Season total = 6,750 / "
            .. "Reached = Thursday, December 17" },
        { "Blood Guard", "7 Blood Guard / Unlocks = Battle Standard / Rank Points it takes = 1,650 / Season total = 8,400 / "
            .. "To go = 515 / Wins = 6" },
        { "Legionnaire", "8 Legionnaire / Unlocks = Elite Wrist and Waist / Rank Points it takes = 1,800 / Season total = 10,200 / "
            .. "To go = 2,315 / Wins = 24" },
        { "12", "12 General / Unlocks = Elite Legs and Shoulders / Rank Points it takes = 2,500 / Season total = 19,100 / "
            .. "To go = 11,215 / Wins = 113 / Opens = Tuesday, December 22" },
        { "14", "14 High Warlord / Unlocks = 15 weapons / Rank Points it takes = 3,000 / Season total = 24,750 / "
            .. "To go = 16,865 / Wins = 169 / Opens = Tuesday, January 5" } }) do
        same(Seen(w).Tip(its[1], its[1] == "Blood Guard" and 1 or nil), its[2], "under the pointer, " .. its[1])
    end
    -- A click picks one, on its row or on its sign among the others; a click on a piece leads to it on the page Gear.
    local many = #w.sounds
    local function Picked(what)
        same(Stands(w, what), "", "nothing cut, " .. what)
        return Rows(w) .. " / " .. Seen(w).Left():gsub("\n", " | ")
    end
    Go(w, "Legionnaire")
    same(Picked("a row"), "7 [8] 9 10 / 1 2 3 4 5 6 11 12 13 14 / picked 8 / Legionnaire | unlocks Elite Wrist and Waist", "a row")
    Go(w, "14")
    same(Picked("the last"), "7 8 9 10 / 1 2 3 4 5 6 11 12 13 14 / picked 14 / High Warlord | unlocks 15 weapons", "the last")
    Go(w, "6")
    same(Picked("his own"), "7 8 9 10 / 1 2 3 4 5 6 11 12 13 14 / picked 6 / Stone Guard | unlocks Elite Faction Tabard", "his own")
    Go(w, "2")
    same(Picked("an earlier one"), "7 8 9 10 / 1 2 3 4 5 6 11 12 13 14 / picked 2 / Grunt | unlocks Insignia Trinket", "an earlier one")
    same(#w.sounds, many + 4, "with a sound each")
    Click(w, Seen(w).Icons()[1], "a piece")
    same(Read.Where(w), "pvp gear", "leads to it")
    w.ns.Toggle()
    w.ns.Page("ranks")
    same(Rows(w), "[7] 8 9 10 / 1 2 3 4 5 6 11 12 13 14", "opened again: the next one")

    -- A rank reached: the light goes on to the next one.
    w.points(515)
    w.pass(5)
    w.ns.NewRankPage.Close()
    same(Rows(w) .. " / " .. Line(w, "Legionnaire"), "[8] 9 10 11 / 1 2 3 4 5 6 7 12 13 14 / 8 | Legionnaire / 1,800 to go, 18 wins | 0 / "
        .. "1,800", "a rank reached moves it")
    -- However far he is, there are four rows and ten signs; the last four from the eleventh on.
    for total, want in pairs({ [0] = "[1] 2 3 4 / 5 6 7 8 9 10 11 12 13 14", [750] = "[2] 3 4 5 / 1 6 7 8 9 10 11 12 13 14",
        [16600] = "11 [12] 13 14 / 1 2 3 4 5 6 7 8 9 10", [21750] = "11 12 13 [14] / 1 2 3 4 5 6 7 8 9 10",
        [24750] = "11 12 13 [14] / 1 2 3 4 5 6 7 8 9 10" }) do
        for _, side in ipairs({ "Horde", "Alliance" }) do
            w = Open("day", "ranks", { game = { total = total, limit = 14, faction = side } })
            same(Rows(w), want, "at " .. total .. " Rank Points, " .. side)
            same(Stands(w, "the Ranks at " .. total), "", "nothing cut at " .. total)
        end
    end
    w = Open("day", "ranks", { game = { total = 24750, limit = 14 } })
    same(Seen.Whole(w):gsub("\n", " / "), "11 | Lieutenant General / Reached / 12 | General / Reached / 13 | Warlord / Reached / 14 | "
        .. "High Warlord / Reached December 18 | +13 / Reached | Your Rank Points › / 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10", "nothing to come")
    w = Open("day", "ranks", { game = { total = 749, limit = 3 } })
    same(Line(w, "Scout") .. " / " .. Seen(w).Tip("Scout", 1), "1 | Scout / 1 to go, 1 win | 749 / 750 / 1 Scout / Unlocks = Faction "
        .. "Tabard / Rank Points it takes = 750 / Season total = 750 / To go = 1 / Wins = 1", "a single win")

    -- When a rank opens: by how far this week lets one come; the next one's day under him in place of the wins, as he can not
    -- have it before.
    for limit, want in pairs({ [3] = "4 +1, 6 +2, 7 +3, 8 +4, 9 +5, 10 +6, 12 +7, 13 +8, 14 +9", [6] = "7 +1, 8 +2, 9 +3, 10 +4, 12 +5, 13 +6, 14 +7",
        [9] = "10 +1, 12 +2, 13 +3, 14 +4", [11] = "12 +1, 13 +2, 14 +3", [12] = "13 +1, 14 +2", [13] = "14 +1", [14] = "", [10] = "", [0] = "" }) do
        w = Open("week", "ranks", { game = { total = 750, limit = limit } })
        local days, last, week = {}, nil, w.ns.Game.DayOf(w.ns.Game.Week())
        for rank = 1, 14 do
            local day = w.ns.Game.Opens(rank)
            check(rank > limit or day == nil, "one that is open has no day")
            if day and day ~= last then days[#days + 1] = ("%d +%d"):format(rank, (day - week) / 7) end
            last = day
        end
        same(table.concat(days, ", "), want, "with " .. limit .. " as the highest this week")
        local past = Seen(w).Tip("14"):match("[^/]+$")
        same(past:find("Opens = ") ~= nil, want ~= "", "told of it: " .. past)
        same(past == " Past this week's maximum", limit == 10, "or that it is not to be had yet: " .. past)
        same(Stands(w, "the ranks open up to " .. limit), "", "nothing cut")
    end
    w = Open("week", "ranks", { game = { total = 16700, limit = 11 } })
    same(Line(w, "12 | General"), "12 | General opens Dec 22 / 2,400 to go, 24 wins", "the day it opens in its row")
    w.ns.Page("summary")
    same(Him(w) .. " / " .. Seen(w).Tip("Lieutenant General"), "Lieutenant General | 8,177 honor | 100 / 2,500 | 11 | 2,400 to General, "
        .. "opens December 22 / 11 Lieutenant General / Rank Points = 16,700 / Weekly maximum = Lieutenant General / Honor = 8,177 of 25,000 "
        .. "/ Kills = 2,190", "not in so many wins: none give Rank Points till it opens")
    w = Open("week", "summary", { game = { total = 14300, limit = 10 } })
    same(Him(w) .. " / " .. Seen(w).Tip("Champion"), "Champion | 8,177 honor | 50 / 2,350 | 10 | 2,300 to Lieutenant General / 10 "
        .. "Champion / Rank Points = 14,300 / Weekly maximum = Champion / Honor = 8,177 of 25,000 / Kills = 2,190",
        "where the day it opens is not known, nothing in its place")

    -- The wins: 150 Rank Points each in the week's Call to Arms battleground, 100 in the others, none in Alterac Valley. Where
    -- they are the fewest in one battleground alone, that one is named with them. The game in Forever tells no Call to Arms: by
    -- its own table, in the realm's time.
    -- (wins: what the line at the left says; ways: where they are how many; all: how many at the end.)
    local function Told(wins, ways, all)
        return ("2,400 to General, %s / 11 Lieutenant General / Rank Points = 16,700 / Weekly maximum = General / %s / Honor = 8,177 "
            .. "of 25,000 / Kills = 2,190 / To go = 2,400 / Wins = %s"):format(wins, ways, all)
    end
    local NONE = Told("24 wins", "Warsong Gulch, Arathi Basin, Darkspear Islands = 24 wins, 100 each", "24")
    local ARATHI = Told("16 Arathi wins", "Arathi Basin, Call to Arms = 16 wins, 150 each / Warsong Gulch, Darkspear Islands = 24 wins, "
        .. "100 each", "16 in Arathi")
    for _, its in ipairs({ { nil, NONE }, { 3, ARATHI }, { 1157, Told("16 Darkspear wins", "Darkspear Islands, Call to Arms = 16 wins, "
        .. "150 each / Warsong Gulch, Arathi Basin = 24 wins, 100 each", "16 in Darkspear") },
        { 1, NONE }, { nil, ARATHI, -8 } }) do
        w = Open("week", "summary", { game = { total = 16700, limit = 12, call = its[1], realm = its[3] } })
        local words = Him(w):match("[^|]+$") .. " / " .. Seen(w).Tip("Lieutenant General")
        w.ns.Page("ranks")
        same(words:gsub("^ ", "") .. " / " .. Seen(w).Tip("General"):match("To go.*$"), its[2], "a Call to Arms for " .. tostring(its[1] or its[3]))
    end
    w.ns.Page("summary")
    same(Line(w, "Arathi") .. " / " .. Seen(w).Tip("Arathi"), "Arathi / Call to Arms | 0–1 | 212 / Arathi Basin / Rank Points = 25 / "
        .. "Call to Arms: 150 Rank Points a win this week, 35 a loss.", "on the battleground's row")
    -- When the season ends is told of every rank to come, where the game tells it; nowhere else.
    w.ns.Page("ranks")
    check(not Seen(w).Tip("Warlord"):find("Season ends", 1, true), "not told")
    w.env.C_SeasonInfo = { GetTimeUntilCurrentPVPSeasonEnd = function() return 35 * 86400 end }
    same(Seen(w).Tip("Warlord"):match("/ (Season ends.*)$"), "Season ends = Friday, January 22", "in five weeks")
    check(not Seen(w).Tip("3"):find("Season ends", 1, true), "not of one he has")
    w.env.C_SeasonInfo.GetTimeUntilCurrentPVPSeasonEnd = function() return 0 end
    check(not Seen(w).Tip("Warlord"):find("Season ends", 1, true), "nor where it tells of none")
    w.game.total, w.game.call = 19099, 2
    w.ns.Page("summary")
    same(Him(w):match("[^|]+$") .. " / " .. Seen(w).Tip("Lieutenant General"), " 1 to General, 1 win / 11 Lieutenant General / Rank "
        .. "Points = 19,099 / Weekly maximum = General / Warsong Gulch, Call to Arms = 1 win, 150 each / Arathi Basin, Darkspear Islands = 1 "
        .. "win, 100 each / Honor = 8,177 of 25,000 / Kills = 2,190", "a single win, wherever it is")
    -- The game tells less.
    w = Scenes.day(addonDir)
    w.env.C_MajorFactions = nil
    w.ns.Page("ranks")
    same(Seen(w).Left() .. " / " .. Seen.Whole(w):gsub("\n", " / "), "Scout / " .. BARE, "the ranks by their names alone")
    same(Seen(w).Tip("6"), "6 Stone Guard", "and nothing more of them")
    same(Stands(w, "ranks nothing is told of"), "", "nothing cut")
end

------------------------------------------------------------------ the card after a game

-- A game of Warsong Gulch: so many minutes in it, its honor, who won; then so many seconds until its Rank Points come.
local function Game(w, winner, honor, points, stay)
    w.travel(489)
    w.pass(600)
    w.kill()
    w.honor(10, 6)
    w.pass(5)
    w.matchOver(winner, 600)
    w.honor(honor, 49)
    w.pass(stay or 5)
    if points then w.points(points) end
end

do
    -- Its Rank Points come just before the player goes.
    local w = New({ game = { total = 1000, limit = 11 } }).ready()
    Game(w, 0, 600, 100)
    w.pass(1)
    check(w.ns.ResultCard.Frame() == nil, "no card in the battleground")
    w.travel(1446)
    w.pass(4)
    same(Card(w), "Victory / Warsong Gulch | Kills 1 | Honor 610 | Rank Points 100 | 250 / 900 | 7 wins to Grunt",
        "there, its bar where it stood before the game")
    local card = w.ns.ResultCard.Frame()
    same(card.parent == w.env.UIParent and table.concat({ card.points[1][1], card.points[1][4], card.points[1][5], card.width,
        card.height }, " "), "TOP 0 -14 440 150", "at the top of the screen")
    same(card.strata, "HIGH", "above the game's windows")
    same(Filled(w, 900, true), "0-250, none", "the bar as it was")
    same(card.alpha, 0, "not to be seen in its first moment")
    w.watch(0.15)
    check(math.abs(card.alpha - 0.5) < 0.001, "it comes into view")
    w.watch(0.6)
    same(card.alpha .. " " .. Filled(w, 900, true), "1 0-250, none", "a moment as it was")
    -- The bar moves up by the hundred points.
    w.watch(0.45)
    same(Card(w):match("[^|]+|[^|]+$"), " 284 / 900 | 7 wins to Grunt", "on its way")
    same(Filled(w, 900, true), "0-284, 250-284", "what the game gave of it brighter")
    w.watch(1.4)
    same(Card(w):match("[^|]+|[^|]+$"), " 350 / 900 | 6 wins to Grunt", "where it stands now")
    same(Filled(w, 900, true), "0-350, 250-350", "all of what it gave")
    w.watch(7.35)
    same(card.alpha, 1, "there for ten seconds")
    w.watch(0.5)
    check(math.abs(card.alpha - 0.5) < 0.06, "then it fades: " .. card.alpha)
    w.watch(0.55)
    check(not card.shown, "and is gone")
    w.watch(20)
    check(not card.shown, "for good")
    w.travel(1452)
    w.watch(1)
    check(not card.shown, "another loading screen does not bring it back")
    same(#w.blocked, 0, "nothing the game forbids")

    -- They come after the player has gone. The pointer on the card keeps it there; a click opens the game.
    Game(w, 1, 0, nil, 1)
    w.travel(1446)
    w.pass(2)
    same(Card(w), "", "none before they are there")
    w.points(25)
    w.pass(4)
    same(Card(w), "Defeat / Warsong Gulch | Kills 1 | Honor 10 | Rank Points 25 | 350 / 900 | 6 wins to Grunt", "a game lost")
    same(Read.Tone(card.title), "ff7361", "in red letters")
    check(card.painting[1].gray and card.painting[1].gray > 0.5, "over a paler painting")
    w.watch(9.5)
    card.mouseOver = true
    same(Tip(w, card), "Warsong Gulch | Click: show it", "what a click on it does")
    w.watch(60)
    same(card.alpha .. " " .. tostring(card.shown), "1 true", "it waits while the pointer is on it")
    card.mouseOver = nil
    w.watch(1.9)
    same(card.alpha, 1, "two more seconds")
    w.watch(1.3)
    check(not card.shown, "then it goes")
    Game(w, 1, 3, 25)
    w.travel(1446)
    w.pass(4)
    Click(w, card, "the card")
    check(not card.shown and Frame(w).shown, "a click on it opens the window in its place")
    local log = Char(w).log
    same(Read.Where(w) .. " / " .. Lit(w) .. " / " .. w.ns.Menu.At().here.pick, "pvp history / Warsong | Lost | 13 / 3",
        "its game lit in the History")
    w.ns.Page("ranks")
    Game(w, 0, 600, 100)
    w.travel(1446)
    w.pass(4)
    Click(w, card, "the next one's card")
    check(Frame(w).shown, "with the window open already")
    same(Lit(w), "Warsong | Won | 610", "that game alone")
    w.ns.Toggle()

    -- What comes while it is there shows in it, what is another entry's does not.
    Game(w, 0, 600, 100)
    w.travel(1446)
    w.pass(4)
    w.watch(3)
    same(Card(w):match("Honor (%S+)"), "610", "its honor")
    w.honor(40, 49)
    w.pass(4)
    same(Card(w):match("Honor (%S+)"), "650", "more of it")
    local before = Card(w)
    w.kill()
    w.honor(14, 6)
    w.pass(5)
    same(Card(w), before, "nothing of a kill in the world")
    same(log[#log].honor, 14, "which has an entry of its own")
    w.watch(10)
end

-- Behind the loading screen its time stands still: the player sees all of it.
do
    local w = New({ game = { total = 5350, limit = 11, loading = 3 } }).ready()
    Game(w, 0, 600, 100)
    w.pass(4)
    w.travel(1446)
    local card = w.ns.ResultCard.Frame()
    check(card.shown, "its reward there already: it waits behind the loading screen")
    w.watch(2.9)
    same(card.alpha .. " " .. Card(w), "0 Victory / Warsong Gulch | Kills 1 | Honor 610 | Rank Points 100 | 100 / 1,500 | 14 wins to Stone Guard",
        "not a moment of it gone")
    w.watch(0.5)
    same(card.alpha .. " " .. Filled(w, 1500, true), "1 0-100, none", "in view once the screen is gone")
    w.watch(3)
    same(Filled(w, 1500, true), "0-200, 100-200", "its bar moves where one sees it")
    w.watch(6)
    same(card.alpha, 1, "there for its ten seconds")
    w.watch(2)
    check(not card.shown, "and gone")
end

-- A game that gives a rank, in the order the real game tells it: no card, but the screen for the rank in its place. The
-- card asked for later has the bar go from the one rank into the next, and end where the window's is.
do
    local w = New({ game = { total = 8360, limit = 11 } }).ready()
    w.travel(489)
    w.pass(600)
    w.theEnd(0, 600, 100)
    w.pass(5)
    w.travel(1446)
    w.pass(8)
    same(Card(w), "", "no card")
    same(Read.Rise(w):match("^Rank 7 | (.-) |"), "Blood Guard", "the screen for the rank")
    w.ns.NewRankPage.Close()
    w.watch(20)
    same(Card(w), "", "nor one once that was closed")
    w.ns.Switches.Set({ "card:bg", "card:run" }, false)
    w.ns.ResultCard.Switch()
    w.watch(1.2)
    same(Card(w):match("[^|]+|[^|]+$") .. ", " .. Filled(w, 1650, true), " 1,644 / 1,650 | 1 win to Blood Guard, 0-1644, 1610-1644", "on its way")
    w.watch(0.2)
    same(Card(w):match("[^|]+|[^|]+$") .. ", " .. Filled(w, 1800, true), " 13 / 1,800 | 18 wins to Legionnaire, 0-13, 0-13", "from nothing")
    w.watch(3.6)
    same(Card(w) .. ", " .. Filled(w, 1800, true),
        "Victory / Warsong Gulch | Kills 0 | Honor 600 | Rank Points 100 | 60 / 1,800 | 18 wins to Legionnaire, 0-60, 0-60", "a rank gained")
    w.ns.Toggle()
    same(Him(w), "Blood Guard | 1,800 honor | 60 / 1,800 | 7 | 1,740 to Legionnaire, 18 wins",
        "the same in the window, the wins with no game in the log yet")
end

-- A game that brings him to the week's maximum: no wins on the card, as none give Rank Points till the next rank opens.
do
    local w = New({ game = { total = 8360, limit = 7 } }).ready()
    w.travel(489)
    w.pass(600)
    w.theEnd(0, 600, 100)
    w.pass(5)
    w.travel(1446)
    w.pass(8)
    w.ns.NewRankPage.Close()
    w.ns.Switches.Set({ "card:bg", "card:run" }, false)
    w.ns.ResultCard.Switch()
    w.watch(5)
    same(Card(w), "Victory / Warsong Gulch | Kills 0 | Honor 600 | Rank Points 100 | 60 / 1,800 | 1,740 to Legionnaire", "the week's maximum reached")
end

-- No card: for a game left early, in the next battleground, at a login or a reload, or where it is turned off.
do
    local w = New({ game = { total = 5350, limit = 11 } }).ready()
    local function None(what)
        w.watch(12)
        check(Card(w) == "", what .. ": " .. Card(w))
    end
    w.travel(489)
    w.pass(60)
    w.kill()
    w.honor(10, 6)
    w.pass(5)
    w.travel(1446)
    None("a game left before its end")
    Game(w, 0, 600, 100)
    w.travel(529)
    None("from one battleground into the next")
    w.travel(1446)
    None("and out of that one, left early")
    Game(w, 0, 600, nil, 1)
    w.travel(1446)
    w.pass(1)
    w.travel(529)
    w.points(100)
    None("in the next one before its points were there")
    w.travel(1446)
    Game(w, 0, 600, 100)
    w.pass(5)
    local later = w.again(nil, 20).ready(nil, true)
    later.watch(12)
    same(Card(later), "", "none at a reload")
    later.travel(1446)
    later.watch(0.2)
    same(Card(later):match("^[^|]+| [^|]+"), "Victory / Warsong Gulch | Kills 1 ", "but once the player has left after one")
    local next = later.again(nil, 300).ready()
    next.watch(12)
    same(Card(next), "", "none of it at the next login")

    -- No Rank Points and nothing that says why: it is not waited for forever.
    w = New({ game = { total = 5350, limit = 11 } }).ready()
    Game(w, 0, 600)
    w.travel(1446)
    w.pass(9.5)
    same(Card(w), "", "they may still come")
    w.pass(1)
    same(Card(w), "Victory / Warsong Gulch | Kills 1 | Honor 610 | 100 / 1,500 | 14 wins to Stone Guard", "without them")
    w.watch(5)
    same(Filled(w, 1500, true), "0-100, none", "the bar stays")
    w.points(100)
    w.pass(4)
    same(Card(w) .. ", " .. Filled(w, 1500, true),
        "Victory / Warsong Gulch | Kills 1 | Honor 610 | Rank Points 100 | 200 / 1,500 | 13 wins to Stone Guard, 0-200, 100-200",
        "they came after all: they are on it too")
    w.watch(10)

    -- The first game of a season: from nothing.
    w = New({ game = { total = 0, limit = 11 } }).ready()
    Game(w, 0, 600, 100)
    w.travel(1446)
    w.pass(4)
    same(Card(w), "Victory / Warsong Gulch | Kills 1 | Honor 610 | Rank Points 100 | 0 / 750 | 8 wins to Scout", "a season's first")
    w.watch(12)

    -- Off, and on again.
    local card = w.ns.ResultCard.Frame()
    local slash = w.env.SlashCmdList.KINETIXPVPFOREVER
    slash("card")
    same(w.said[#w.said], "KinetixPVPForever: The result card is off. /kpp card turns it on again.", "said in the chat")
    check(not card.shown and not w.ns.IsOpen(), "gone at once, and the window stays closed")
    Game(w, 0, 600, 100)
    w.travel(1446)
    None("turned off")
    local off = w.env.KinetixPVPForeverDB.off
    same(tostring(off["card:bg"]) .. " " .. tostring(off["card:run"]), "true true", "kept for all characters, both cards")
    slash("card")
    w.watch(12)
    Game(w, 0, 600, nil, 1)
    w.travel(1446)
    w.pass(1)
    slash("card")
    w.points(100)
    w.pass(4)
    same(Card(w), "", "turned off while it was still to come")
    None("nor later")
    slash(" Card ")
    same(w.said[#w.said], "KinetixPVPForever: The result card is on.", "on again")
    same(Card(w):match("^[^|]+| [^|]+| [^|]+| [^|]+"), "Victory / Warsong Gulch, 3 wins in a row* | Kills 1 | Honor 610 | Rank Points 100 ",
        "with the last game's card, to see it")
    same(w.env.KinetixPVPForeverDB.card, nil, "nothing kept of it")
    w.watch(12)
    check(not card.shown, "gone like any other")
    w.travel(489)
    w.pass(60)
    w.travel(1446)
    slash("card")
    slash("card")
    same(Card(w), "", "none where the last game was left early")
    slash("cards")
    check(Frame(w).shown, "any other word opens the window")
    slash("cards")
    check(not Frame(w).shown, "or closes it")
    -- The one for the settings, in the tab last in view; open or not, they come into view.
    for _, its in ipairs({ { "settings", "pvp" }, { "Options ", "pvp" }, { "settings", "pve" } }) do
        w.ns.Page("gear", its[2])
        if its[1] ~= "settings" then w.ns.Close() end
        slash(its[1])
        same(Read.Where(w), its[2] .. " settings", "/kpp " .. its[1] .. ", " .. its[2])
        slash(its[1])
        same(Read.Where(w), its[2] .. " settings", "and once more it stays")
    end
end

-- Why a game gave none: said at once, without waiting for what will not come.
do
    local function After(game, field, honor, want, what)
        local w = New({ game = game }).ready()
        w.travel(field)
        w.pass(600)
        w.matchOver(0, 1200)
        if honor > 0 then w.honor(honor, 49) end
        w.pass(4)
        w.travel(1446)
        w.pass(1)
        same(Card(w), want, what)
        same(Stands(w, what, w.ns.ResultCard.Frame()), "", "nothing cut")
        return w
    end
    After({ total = 5350, limit = 11 }, 30, 300, "Victory / Alterac Valley | Kills 0 | Honor 300 | Alterac Valley gives no Rank Points",
        "a battleground that gives none")
    After({ total = 8400, limit = 7 }, 489, 300, "Victory / Warsong Gulch | Kills 0 | Honor 300 | Weekly maximum reached: no Rank Points",
        "the week's limit")
    After({ total = 5350, limit = 11, honor = 25000 }, 30, 300,
        "Victory / Alterac Valley | Kills 0 | Honor At cap | Alterac Valley gives no Rank Points",
        "neither of the two")
    local w = New({ game = { total = 5350, limit = 11, honor = 25000 } }).ready()
    Game(w, 0, 600, 100)
    w.travel(1446)
    w.pass(5)
    same(Card(w), "Victory / Warsong Gulch | Kills 1 | Honor At cap | Rank Points 100 | 100 / 1,500 | 14 wins to Stone Guard",
        "Rank Points, and no room for honor")
    same(Stands(w, "no honor", w.ns.ResultCard.Frame()), "", "nothing cut")
end

-- What a card looks like: a draw, the other side's, another battleground's, without a rank, at the highest, with the game's
-- pictures refused; nothing lies wrong in any of them.
do
    local function Look(scene, number, want, what, change, opt)
        local w = Scenes[scene](addonDir, opt)
        if change then change(w) end
        CardOf(w, number).watch(5)
        same(Card(w), want, what)
        return w, w.ns.ResultCard.Frame(), Stands(w, what, w.ns.ResultCard.Frame())
    end
    local w, card = Look("day", 1, "Victory / Warsong Gulch | Kills 18 | Honor 565 | Rank Points 100 | 1,035 / 1,650 | 7 wins to Blood Guard",
        "a game won, others after it")
    same(Filled(w, 1650, true), "0-1035, 935-1035", "the bar as it stood after that one")
    same(Read.Tone(card.title), "73e073", "in green")
    local whole = card.painting[1]
    same(whole.file .. " " .. ("%.3f %.3f"):format(whole.coords[3], whole.coords[4]), "131883 0.414 0.814", "its painting, below the map's shield")
    same(("%g %g %g %g"):format(whole.points[1][4], whole.points[1][5], whole.width, whole.height), "0 0 440 150", "over all of it")
    card = select(2, Look("week", 20,
        "Draw / Darkspear Islands | Kills 20 | Honor 245 | Rank Points 60 | 35 / 1,650 | 17 wins to Blood Guard", "a draw"))
    whole = card.painting[1]
    same(("%.3f %.3f"):format(whole.coords[3], whole.coords[4]), "0.277 0.723", "the middle of a painting of Forever's own")
    for _, its in ipairs({ { "bg:529", "131820 0.360 0.760" }, { "bg:30", "131861 0.246 0.646" } }) do
        w = Scenes.week(addonDir)
        for number, entry in ipairs(Char(w).log) do
            if entry.key == its[1] then
                whole = CardOf(w, number).ns.ResultCard.Frame().painting[1]
                break
            end
        end
        same(("%s %.3f %.3f"):format(whole.file, whole.coords[3], whole.coords[4]), its[2], "its own part of " .. its[1])
    end
    Look("day", 2, "Defeat / Warsong Gulch | Kills 8 | Honor 15 | Rank Points 25 | 1,060 / 1,650 | 6 wins to Knight-Lieutenant",
        "the Alliance's loss", nil, { game = { faction = "Alliance" } })
    local long = { Look("long", 4,
        "Victory / The Battle for the Darkspear Islands and Beyond | Kills 44 | Deaths 103 | Honor 4,444 | Rank Points 125 | 0 / 750 | "
            .. "8 wins to Scout",
        "a season begun since: nothing below nothing") }
    same(long[3], "", "the longest name whole")
    Look("odds", 3, "Finished / Warsong Gulch | Kills 5 | Honor 50 | 1,010 / 1,650 | 7 wins to Blood Guard", "an end nobody knows")
    Look("day", 1, "Victory / Warsong Gulch | Kills 18 | Honor 565 | Rank Points 100", "no rank told: no bar",
        function(one) one.env.C_MajorFactions = nil end)
    Look("day", 1, "Victory / Warsong Gulch | Kills 18 | Honor 565 | Rank Points 100", "nor ever", function(one)
        one.env.C_MajorFactions, Char(one).total = nil, nil
    end)
    Look("day", 5, "Defeat / Warsong Gulch | Kills 7 | Deaths 5 | 1,135 / 1,650 | 6 wins to Blood Guard", "a game that gave nothing",
        function(one) Char(one).log[5].honor, Char(one).log[5].points = nil, nil end)
    for _, total in ipairs({ 24775, 30000 }) do
        w = Look("day", 5, "Defeat / Warsong Gulch | Kills 7 | Deaths 5 | Honor 14 | Rank Points 25 | Highest rank", "the highest rank", function(one)
            one.game.total, Char(one).total = total, total
            for i, entry in ipairs(Char(one).log) do if i > 5 then entry.points = nil end end
        end)
        same(Filled(w, 1000, true):match("^[^,]+"), "0-1000", "its bar full at " .. total)
    end
    w, card = Look("day", 1, "Victory / Warsong Gulch | Kills 18 | Honor 565 | Rank Points 100 | 1,035 / 1,650 | 7 wins to Blood Guard",
        "no painting", nil, { refuse = { [131883] = true } })
    check(not card.painting[1].shown and Char(w).refused[131883], "on dark ground, and noted")
    -- Its final score beside how it ended, his side's first; one death, and none at all.
    for _, its in ipairs({ { { 3, 0 }, 1, "Victory 3–0 / Warsong Gulch | Kills 18 | Deaths 1" },
        { { 1600, 1590 }, 0, "Victory 1,600–1,590 / Warsong Gulch | Kills 18 | Deaths 0" } }) do
        w, card = Look("day", 1, its[3] .. " | Honor 565 | Rank Points 100 | 1,035 / 1,650 | 7 wins to Blood Guard", "its score", function(one)
            Char(one).log[1].score, Char(one).log[1].deaths = its[1], its[2]
        end)
        same(Stands(w, "with its score", card), "", "nothing cut")
        local at = Seen(w, card)
        check(at.Rect(card.score)[3] + 20 < at.Rect(card.name)[1], "well before the battleground's name")
    end
    -- One in which nothing was done.
    Look("day", 1, "Victory / Warsong Gulch | Kills 0 | Deaths 2 | Honor 565 | Rank Points 100 | 1,035 / 1,650 | 7 wins to Blood Guard",
        "no kill", function(one) Char(one).log[1].kills, Char(one).log[1].deaths = nil, 2 end)
    Look("day", 1, "Victory / Warsong Gulch | Kills 0 | Honor 565 | Rank Points 100 | 1,035 / 1,650 | 7 wins to Blood Guard",
        "nothing known of what he did", function(one) Char(one).log[1].kills = nil end)
    -- More than in any game before: in gold, and for the killing blows, the damage and the healing a line of their own.
    local best = { Look("week", #Char(Scenes.week(addonDir)).log,
        "Defeat / Warsong Gulch | Best kills 1,234* | Deaths 5 | Honor 14 | Rank Points 25 | "
        .. "Best damage 30,000* | Best healing 1,234,567* | 1,135 / 1,650 | 6 wins to Blood Guard", "his best game", function(one)
        local log = Char(one).log
        for i, entry in ipairs(log) do if entry.games then entry.blows, entry.damage, entry.healing = 9, 1000 * i, 99 end end
        log[#log].kills, log[#log].blows, log[#log].healing = 1234, 8, 1234567
    end) }
    same(best[2].height .. best[3], "190", "as much higher, and nothing cut")
end

------------------------------------------------------------------ Escape, and what a fight forbids

-- Every page one after the other, the pointer on everything that has words for it, and the list scrolled.
local function Touch(w, what)
    Every(w, function(name)
        for i = 1, #w.frames do
            local f = w.frames[i]
            if f:IsVisible() and f.scripts.OnEnter and f ~= w.env.KinetixPVPForeverMinimapButton then
                w.enterFrame(f)
                w.leaveFrame(f)
            end
        end
        for _ = 1, 3 do Wheel(w, -1) end
        same(Stands(w, name .. what), "", "nothing cut, " .. name .. what)
    end)
end

do
    local w = Scenes.week(addonDir)
    w.ns.Toggle()
    w.ns.Toggle()
    local f = Frame(w)
    -- Whether the game hears of the key too.
    local function Type(key)
        if not (f.shown and f.keyboard) then return true end
        f.scripts.OnKeyDown(f, key)
        return f.passing
    end
    w.ns.Toggle()
    check(Type("W"), "every other key goes on to the game")
    check(f.shown, "and leaves the window open")
    for _, page in ipairs({ "summary", "history", "ranks", "career", "challenges", "people", "groups", "gear", "macros", "settings",
        "look", "mount", "world", "quests", "once", "climb", "dungeons", "attune" }) do
        if not f.shown then w.ns.Toggle() end
        w.ns.Page(page)
        check(not Type("ESCAPE"), "Escape ends here, on " .. page)
        check(not f.shown, "and closes the window")
        w.pass(0.1)
        check(f.passing and Type("ESCAPE"), "after it every key is the game's again, a second press too")
    end
    w.ns.Toggle()
    w.fight()
    check(f.shown, "a fight leaves it open")
    check(Type("ESCAPE") and not f.shown, "in a fight Escape closes it and also reaches the game")
    w.ns.Toggle()
    check(f.shown, "opened in a fight")
    Touch(w, " in a fight")
    w.drag(f, 20, 20)
    w.watch(1)
    w.fire("UNIT_MODEL_CHANGED", "player")
    w.watch(1)
    w.ns.OpenGame(3)
    w.ns.Toggle()
    w.peace()
    same(#w.blocked, 0, "nothing the game forbids in a fight")
    -- Into the world in the middle of a fight: the window, whose files are not loaded in one, opens right after it. Loaded by
    -- the game's own list of addons before that, it is built at the first call for it, and the keyboard left alone.
    for _, loaded in ipairs({ false, true }) do
        local late = New({ inFight = true }).ready()
        if loaded then late.env.C_AddOns.LoadAddOn("KinetixPVPForever_Window") end
        check(Frame(late) == nil, "not built in a fight")
        late.ns.Toggle()
        if loaded then
            check(Frame(late).shown and not Frame(late).keyboard, "built when called for, without the keyboard")
        else
            check(Frame(late) == nil, "not loaded in a fight")
        end
        same(#late.blocked, 0, "nothing forbidden asked")
        late.peace()
        check(Frame(late).shown and Frame(late).keyboard and Frame(late).passing, "the keyboard once the fight is over")
        late.fire("PLAYER_ENTERING_WORLD", false, false)
        check(Frame(late).shown, "another arrival leaves it as it is")
    end
end

-- A game that tells nothing: the window opens all the same, on every page, and so does the button's tooltip.
do
    local w = New({ bare = true }).ready()
    w.ns.Toggle()
    same(Seen(w).Left() .. " / " .. Seen(w).Right():gsub("\n", " / "), " / Battlegrounds / Warsong Gulch | Not played / Arathi Basin | "
        .. "Not played / Alterac Valley | Not played / Darkspear Islands | Not played / World PVP | None yet / Quests | 0 of 10",
        "no name, no rank, no kills")
    check(not w.ns.MountButton.Parts().button:IsVisible(), "no mount without a journal of them")
    w.ns.Page("ranks")
    same(Seen.Whole(w):gsub("\n", " / "), BARE, "the ranks by their names alone")
    same(Tip(w, w.env.KinetixPVPForeverMinimapButton), "KinetixPVPForever | Drag to move", "the button's")
    Touch(w, " without a game")
    w.ns.Toggle()
end

-- None of the game's newer art: writing and paintings still.
do
    local w = Open("week", "summary", { art = "none" })
    same(Line(w, "Warsong"), "Warsong | 4–8 | 1,930", "the rows' words")
    Touch(w, " without newer art")
    -- The window's edge, where the game has the picture it is cut out of; without it there is none.
    for _, art in ipairs({ "new", "small", "none", false }) do
        w = Open("day", "summary", { art = art or nil })
        local edge, many = w.env.C_Texture.GetAtlasInfo(w.ns.Art.EDGE), 0
        for _, t in ipairs(w.textures) do
            if edge and t.shown and t.file == edge.file then many = many + 1 end
            check(t.file ~= 2406979 and t.file ~= 2406987 and t.file ~= 2406984, "none of the older edge")
        end
        same(many, art == "none" and 0 or 19, "its edge, the game's art " .. tostring(art))
    end
end

-- What comes many times at once is drawn once, a moment later; nothing while the window is closed.
do
    local w, drawn = Open("week", "summary"), 0
    local Draw = w.ns.Menu.Draw
    w.ns.Menu.Draw = function() drawn = drawn + 1 return Draw() end
    local function All()
        for _, event in ipairs({ "CURRENCY_DISPLAY_UPDATE", "UPDATE_FACTION", "UPDATE_MACROS", "SPELLS_CHANGED", "PLAYER_EQUIPMENT_CHANGED",
            "BAG_UPDATE_DELAYED", "GET_ITEM_INFO_RECEIVED", "ITEM_DATA_LOAD_RESULT", "ACTIONBAR_SLOT_CHANGED", "UPDATE_BINDINGS",
            "CVAR_UPDATE", "ACTIVE_TALENT_GROUP_CHANGED", "QUEST_LOG_UPDATE", "QUEST_DATA_LOAD_RESULT" }) do
            for _ = 1, 3 do w.fire(event, 1) end
        end
    end
    All()
    local before = drawn
    w.pass(0.1)
    same(before .. " " .. drawn, "0 1", "once for all of them")
    All()
    w.pass(0.1)
    same(drawn, 2, "and again for the next")
    w.ns.Toggle()
    All()
    w.pass(0.1)
    same(drawn, 2, "not while it is closed")
end

-- An hour with a page in view: it is not drawn more and more often, and no more and more waits to be done.
for _, page in ipairs({ "summary", "history", "ranks", "career", "groups", "gear", "settings" }) do
    local w, drawn = Open("week", page), 0
    local Draw = w.ns.Menu.Draw
    w.ns.Menu.Draw = function() drawn = drawn + 1 return Draw() end
    for _ = 1, 60 do if drawn < 300 then w.pass(60) end end
    check(drawn <= 200 and #w.timers <= 3, ("an hour on %s: drawn %d times, %d waiting"):format(page, drawn, #w.timers))
end

-- Before the saved table is there nothing is opened, and nothing fails.
do
    local w = World(addonDir, { game = { total = 5350 } })
    local fire = w.fire
    w.fire = function(event, ...) if event ~= "ADDON_LOADED" then fire(event, ...) end end
    w.load()
    w.enter()
    w.pass(20)
    w.ns.Toggle()
    w.honor(5, 6)
    w.kill()
    w.handIn(8367)
    w.matchOver(0)
    w.fire("CHAT_MSG_COMBAT_HONOR_GAIN", "x 5")
    w.fire("UPDATE_FACTION")
    w.fire("POST_MATCH_CURRENCY_REWARD_UPDATE", { currencyType = 1792, quantityChanged = 5 })
    w.fire("UPDATE_BATTLEFIELD_SCORE")
    w.fire("BAG_UPDATE_DELAYED")
    w.game.goods = { { 272480, { "currency", 1792, 9000 } } }
    w.trade(true)
    w.fire("UNIT_MODEL_CHANGED", "player")
    w.fire("PLAYER_LOGOUT")
    w.watch(2)
    w.pass(20)
    check(not w.ns.IsOpen(), "no window yet")
    w.env.SlashCmdList.KINETIXPVPFOREVER("card")
    same(Card(w), "", "and no card")
    same(Tip(w, w.env.KinetixPVPForeverMinimapButton), "KinetixPVPForever | Drag to move", "nothing at the button")
end

-- A picture the game shows no addon is noted with the log, and the window stands all the same.
do
    local w = Open("odds", "history", { refuse = { [131861] = true } })
    Seen.Whole(w)
    check(Char(w).refused[131861], "noted")
    same(Stands(w, "a picture refused"), "", "nothing cut")
end

------------------------------------------------------------------ the button on the minimap

do
    local w = New({ game = { total = 5350, limit = 11 } }).ready()
    local b = w.env.KinetixPVPForeverMinimapButton
    check(b ~= nil and b.parent == w.env.Minimap and b.shown, "a button on the minimap")
    local function At() return ("%.1f %.1f"):format(b.points[1][4], b.points[1][5]) end
    same(b.points[1][1] .. " " .. b.points[1][3], "CENTER CENTER", "placed from the minimap's middle")
    same(At(), ("%.1f %.1f"):format(75 * math.cos(math.rad(190)), 75 * math.sin(math.rad(190))), "at its left, a little down")
    same(b.icon.file, 1455894, "with the game's picture for honor")
    w.click(b)
    check(Frame(w).shown, "a click opens the window")
    w.click(b)
    check(not Frame(w).shown, "another closes it")
    same(b.drags[1], "LeftButton", "it can be dragged")
    same(Tip(w, b), "KinetixPVPForever | Drag to move", "its name, and what it does")
    w = New().ready()
    b = w.env.KinetixPVPForeverMinimapButton
    w.enterFrame(b)
    b.scripts.OnDragStart(b)
    check(not w.tooltip.shown, "its tooltip goes as the drag begins")
    for _, spot in ipairs({ { 1700, 900, "75.0 0.0", 0 }, { 1500, 1300, "0.0 75.0", 90 }, { 1300, 900, "-75.0 0.0", 180 },
        { 1500, 800, "0.0 -75.0", 270 } }) do
        w.mouse = { spot[1], spot[2] }
        b.scripts.OnUpdate(b)
        same((At():gsub("%-0%.0", "0.0")), spot[3], "it follows the pointer around the edge")
        same(w.env.KinetixPVPForeverDB.angle, spot[4], "and its place is kept")
    end
    w.enterFrame(b)
    check(not w.tooltip.shown, "no tooltip while it is dragged")
    b.scripts.OnDragStop(b)
    check(b.scripts.OnUpdate == nil, "let go, it stays")
    local second = w.again().ready()
    same(("%.1f"):format(second.env.KinetixPVPForeverMinimapButton.points[1][5]), "-75.0", "also after the next login")
    -- A square minimap: along its sides.
    w.env.GetMinimapShape = function() return "SQUARE" end
    w.env.KinetixPVPForeverDB.angle = 45
    w.env.Minimap.scripts.OnSizeChanged(w.env.Minimap)
    same(At(), "75.0 75.0", "in a square one's corner")
    w.env.KinetixPVPForeverDB.angle = 180
    w.env.Minimap:SetSize(200, 160)
    w.env.Minimap.scripts.OnSizeChanged(w.env.Minimap)
    same((At():gsub("%-0%.0", "0.0")), "-105.0 0.0", "on the side of one made larger")
    w.leaveFrame(b)
    -- No picture told: the banner.
    local bare = New({ bare = true }).ready()
    same(bare.env.KinetixPVPForeverMinimapButton.icon.file, "Interface\\Icons\\INV_BannerPVP_01", "the banner where no picture is told")
end

------------------------------------------------------------------ the files beside the code

do
    local toc, listed = {}, {}
    for line in io.lines(addonDir .. "/KinetixPVPForever.toc") do
        line = line:gsub("\r", "")
        local key, value = line:match("^## ([%w%-]+): (.*)$")
        if key then toc[key] = value elseif line ~= "" and line:sub(1, 1) ~= "#" then listed[#listed + 1] = line end
    end
    same(toc.Title, "KinetixPVPForever", "the addon's name in the game's list")
    same(toc.SavedVariablesPerCharacter, "KinetixPVPForeverChar", "each character's own record")
    same(toc.SavedVariables, "KinetixPVPForeverDB", "and what all of them have in common")
    same(toc.Interface, "16001, 16002", "the clients it is for")
    same(toc.Version, New().ns.VERSION, "one version everywhere")
    same(toc.OptionalDeps, nil, "leaning on no other addon")
    local there = {}
    for _, name in ipairs(listed) do
        name = name:gsub("\\", "/")
        local file = io.open(addonDir .. "/" .. name)
        check(file ~= nil, "listed and there: " .. name)
        check(not there[name], "listed once: " .. name)
        if file then file:close() end
        there[name] = true
    end
    -- The words of dungeons and raids come on top of the others, and take the place of none of them.
    do
        local ns, was, twice = {}, {}, {}
        local function Words(name) assert(loadfile(addonDir .. "/" .. name))("x", ns) end
        local function Each(list, path, Take)
            for key, word in pairs(list) do
                local at = path .. tostring(key)
                if type(word) == "table" then Each(word, at .. ".", Take) else Take(at, word) end
            end
        end
        Words("Words/Words.lua")
        local whole = {}
        for key, word in pairs(ns.W) do whole[key] = word end
        Each(ns.W, "", function(path, word) was[path] = word end)
        Words("Words/WordsPve.lua")
        for key, word in pairs(whole) do if ns.W[key] ~= word then twice[#twice + 1] = key end end
        local now = {}
        Each(ns.W, "", function(path, word) now[path] = word end)
        for path, word in pairs(was) do if now[path] ~= word then twice[#twice + 1] = path end end
        table.sort(twice)
        same(table.concat(twice, ", "), "", "no word given twice")
    end
    local file = assert(io.open(addonDir .. "/Bindings.xml"))
    local xml = file:read("a")
    file:close()
    same(xml:match('<Binding name="([%w_]+)"'), "KINETIXPVPFOREVER_TOGGLE", "the key's entry")
    same(xml:match('category="([^"]+)"'), "KinetixPVPForever", "under the addon's name")
    local w = New().ready()
    local call = assert(load(xml:match("<Binding [^>]+>(.-)</Binding>"), "binding", "t", w.env))
    call()
    check(Frame(w).shown, "and its code opens the window")
    check(w.env["BINDING_NAME_" .. xml:match('<Binding name="([%w_]+)"')] ~= nil, "named for the game's window")
    check(not there["Bindings.xml"], "the game finds it without being told")
    -- Its own pictures: white ones with a strength for each dot, as large as the game takes them.
    for _, name in ipairs({ "Glow", "Cross", "Diamond" }) do
        local picture = assert(io.open(addonDir .. "/" .. name .. ".tga", "rb"))
        local bytes = picture:read("a")
        picture:close()
        local wide, high = bytes:byte(13) + 256 * bytes:byte(14), bytes:byte(15) + 256 * bytes:byte(16)
        check(bytes:byte(3) == 2 and bytes:byte(17) == 32 and #bytes >= 18 + wide * high * 4, name .. ": a plain picture")
        check(wide == high and (wide & (wide - 1)) == 0 and wide >= 16 and wide <= 512, name .. ": of a size the game takes, " .. wide)
    end
end

if failed > 0 then
    print(("pvp window: %d of %d FAILED"):format(failed, count))
    os.exit(1)
end
print(("pvp window: ok (%d checks)"):format(count))
