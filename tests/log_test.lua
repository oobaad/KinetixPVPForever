-- What KinetixPVPForever records, how it sorts a gain, and the figures its three pages show.
-- usage (from the project's folder): lua tests/log_test.lua KinetixPVPForever
local addonDir = arg[1] or "KinetixPVPForever"
local World = dofile("tests/madeup_game.lua")

local count, failed = 0, 0
local function check(ok, what)
    count = count + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. what)
        if arg[2] == "stop" then os.exit(1) end
    end
end
-- got is what was wanted; both are told where not.
local function same(got, want, what)
    check(got == want, ("%s: got [%s], wanted [%s]"):format(what, tostring(got), tostring(want)))
end
local function New(opt) return World(addonDir, opt).load() end
local function Char(w) return w.env.KinetixPVPForeverChar end

-- Finished quests that give honor or Rank Points, as the game has them (2026-12-18), and two others.
local QUESTS = {
    [96912] = { name = "Field of Honor: Week 1", honor = 300, points = 500 },
    [96913] = { name = "Field of Honor: Week 2", honor = 300, points = 500 },
    [96914] = { name = "Field of Honor: Week 3", honor = 300, points = 500 },
    [96915] = { name = "Field of Honor: Week 4", honor = 300, points = 750 },
    [96916] = { name = "Field of Honor: Week 5", honor = 300, points = 750 },
    [96917] = { name = "Field of Honor: Week 6", honor = 300, points = 750 },
    [96918] = { name = "Field of Honor: Week 7", honor = 300, points = 750 },
    [8367] = { name = "For Great Honor", honor = 500 }, [8369] = { name = "Invaders of Alterac Valley", honor = 75 },
    [8370] = { name = "Conquering Arathi Basin", honor = 20 }, [8429] = { name = "Battle of Warsong Gulch", honor = 50 },
    [8430] = { name = "Battle of Warsong Gulch", honor = 100 }, [8438] = { name = "Conquering Arathi Basin", honor = 50 },
    [8439] = { name = "Conquering Arathi Basin", honor = 100 },
    [98891] = { name = "Conflict at Darkspear Islands", honor = 50 },
    [98893] = { name = "Conflict at Darkspear Islands", honor = 100 },
    [7926] = { name = "The Darkmoon Faire", tickets = 5 }, [783] = { name = "A Threat Within" },
}
local function Odoba(change)
    local game = { quests = {}, finished = {}, here = {}, total = 5350 }
    for id, quest in pairs(QUESTS) do game.quests[id], game.finished[id] = quest, true end
    for key, value in pairs(change or {}) do game[key] = value end
    return game
end

-- The seconds until the next day of the log begins, at four in the morning by the made-up player's clock.
local function UntilFour(w)
    local now = w.ns.Game.Time()
    return (w.ns.Game.DayOf(now) + 1) * 86400 + 4 * 3600 + w.behind(now) - now
end

-- The history as its page has it, a line for each row, the newest first, its day by how long ago it was: "Today: Warsong
-- Gulch 40/0, 1 kills, won". Without what was before the log.
local function History(w)
    local lines, days = {}, {}
    for ago, word in ipairs({ "Today", "Yesterday" }) do
        local noon = (w.ns.Game.DayOf(w.ns.Game.Time()) + 1 - ago) * 86400 + 43200
        days[os.date("!%A, %B ", noon) .. tonumber(os.date("!%d", noon))] = word
    end
    for _, line in ipairs(w.history()) do
        local day, rest = line:match("^(.-): (.*)$")
        if not day:find("^Before ") then lines[#lines + 1] = (days[day] or day) .. ": " .. rest end
    end
    return table.concat(lines, "\n")
end

------------------------------------------------------------------ the first day

do
    local w = New({ game = Odoba() })
    check(Char(w) ~= nil and Char(w).log ~= nil, "the saved table is there once the addon is loaded")
    w.enter()
    w.pass(1.9)
    same(#w.game.asks, 0, "nothing asked in the first moments")
    w.pass(0.2)
    local list, found = w.list()
    same(found.honor, 3145, "the honor of the finished quests, before the game answered anything")
    same(found.points, 4500, "their Rank Points, the rank not settled yet")
    same(list[1].name, "Quest 8367", "a quest whose name is not told yet has its number")
    w.answer()
    w.pass(20)
    found = select(2, w.rows())
    same(found.honor, 3145, "the honor of the finished quests")
    same(found.before, 850, "the Rank Points no quest explains: of the games before this log")
    same(found.points, 5350, "the Rank Points add up to the season's")
    same(w.sources(), "quest 3145/4500, earlier 0/850", "the honor and the quests' Rank Points under Quests, the rest beside them")
    same(table.concat(w.history(), "\n"), "Before December 17: Games 0/850, 812 kills\n"
        .. "Before December 17: Field of Honor x7 2100/4500, 0 kills\nBefore December 17: For Great Honor 500/0, 0 kills\n"
        .. "Before December 17: Conquering Arathi Basin x3 170/0, 0 kills\n"
        .. "Before December 17: Battle of Warsong Gulch x2 150/0, 0 kills\n"
        .. "Before December 17: Conflict at Darkspear Islands x2 150/0, 0 kills\n"
        .. "Before December 17: Invaders of Alterac Valley 75/0, 0 kills",
        "what was before the log: the games first, then the quests, those of one name and of one series in one row")
    same(w.days(), "Before December 17 0W 0L 3145/5350 (7)", "in a group of its own")
    same(w.summary(), "Quests (7) 3145/4500", "the Summary has all the quests ever gave: the weeks, and what they gave before the log")
    local earlier, day = w.ns.PageTotals.Earlier()
    same(("%s %s/%s %s"):format(earlier.times, earlier.honor, earlier.points, day), "16 3145/4500 December 17",
        "what they gave before it stands by itself too")
    for _, tab in ipairs({ "today", "week" }) do
        local _, none = w.rows(tab)
        same(#none.sources .. " " .. #none.rows, "0 0", "no source and no row under " .. tab)
        same(none.honor + none.points, 0, "nothing under " .. tab)
        same(none.before, nil, "nothing from before the log under " .. tab)
    end
    same(Char(w).since, 1797559200, "the log's first moment is kept")
    same(Char(w).total, 5350, "the season's Rank Points are kept")
end

-- Fewer Rank Points than the quests gave (the week's limit may have cut them): nothing is before the log.
do
    local w = New({ game = Odoba({ total = 4000 }) }).ready()
    local _, found = w.rows()
    same(found.before, nil, "nothing from before the log where the quests explain more than there is")
end

-- The quests are gone through a few at a time, each the game has no data of asked for once, never more than 20 at once.
do
    local game = { quests = {}, finished = {}, here = {} }
    for id = 1, 100 do
        game.finished[id], game.quests[id] = true, { name = "Quest no. " .. id, none = id > 90 }
        if id <= 30 then game.here[id] = true end
    end
    game.quests[40].honor, game.quests[75].points, game.quests[75].hundredths = 60, 25, true
    game.quests[10].honor, game.quests[20].tickets = 10, 5
    local w = New({ game = game }).enter()
    w.pass(2.01)
    same(#w.game.asks, 10, "the first forty gone through: those without data asked for")
    w.pass(0.1)
    same(#w.game.asks, 20, "no more than twenty questions open")
    w.pass(3)
    same(#w.game.asks, 20, "none more until the game has answered")
    repeat
        local asked = w.answer()
        w.pass(0.5)
    until asked == 0 and #w.game.asks == 0
    local rows = w.rows()
    same(rows["quest:Quest no. 40"].honor, 60, "a quest's honor from the game's answer")
    same(rows["quest:Quest no. 75"].points, 25, "Rank Points handed out in hundredths")
    same(rows["quest:Quest no. 10"].honor, 10, "a quest whose data was at hand")
    same(rows["quest:Quest no. 20"], nil, "a quest that gives tickets is none of the log's")
    local all = 0
    for _ in pairs(Char(w).asked) do all = all + 1 end
    same(all, 70, "each of the seventy without data asked for")
    same(tostring(Char(w).asked[40]) .. " " .. tostring(Char(w).asked[95]), "true 1", "answered, or asked for once in vain")
    -- The next session: the game has lost the data again; none is asked for twice, and what is known stays.
    local later = w.again({ here = {} }).ready()
    local twice = 0
    for _, id in ipairs(later.game.asks) do if id > 30 and id <= 90 then twice = twice + 1 end end
    same(twice, 0, "none that was answered is asked for a second time")
    rows = later.rows()
    same(rows["quest:Quest no. 40"].honor, 60, "what was learned is kept")
    same(rows["quest:Quest no. 40"].name, "Quest no. 40", "and its name")
end

-- An answer that never comes is given up after a while, and the others are still asked for.
do
    local game = { quests = {}, finished = {}, here = {} }
    for id = 1, 45 do game.finished[id], game.quests[id] = true, { name = "Q" .. id, honor = id == 44 and 5 or nil } end
    local w = New({ game = game }).enter()
    w.pass(8)
    same(#w.game.asks, 20, "twenty asked for")
    w.game.asks = {}
    w.pass(6)
    same(#w.game.asks, 20, "the next twenty once the first were not answered")
    w.answer()
    w.pass(1)
    w.answer()
    same(w.rows()["quest:Q44"].honor, 5, "and the last of them is told")
    same(Char(w).asked[3], nil, "one not answered may be asked for again another day")
end

-- A quest of the known ones the game tells nothing of still counts; the game's own figures win where there are any.
do
    local w = New({ game = { finished = { [96912] = true, [8367] = true }, here = { [8367] = true },
        quests = { [8367] = { name = "For Great Honor", honor = 600 }, [96912] = { name = "x", none = true } } } }).enter()
    w.pass(3)
    w.answer()
    w.pass(20)
    local rows = w.rows()
    same(rows["quest:Quest 96912"].points, 500, "a known quest without the game's word")
    same(rows["quest:For Great Honor"].honor, 600, "the game's figure before the known one")
end

------------------------------------------------------------------ honor from kills, outdoors

do
    local w = New().ready()
    w.honor(12, 6)
    w.kill()
    same(w.line("today"), "world:Tanaris 0/0", "a kill counts at once, its honor a moment later")
    w.pass(5)
    local rows = w.rows("today")
    local row = rows["world:Tanaris"]
    same(row.name, "Tanaris", "the zone's name")
    same(row.group, "world", "under World PVP")
    same(row.honor .. " " .. row.killHonor .. " " .. row.kills, "12 12 1", "honor from a kill, by the game's number for it")
    -- Without a number the kill just then tells it, whichever comes first.
    w.kill()
    w.pass(1)
    w.honor(10)
    w.pass(60)
    w.honor(11)
    w.pass(1.5)
    w.kill()
    w.pass(60)
    row = w.rows("today")["world:Tanaris"]
    same(row.honor .. " " .. row.killHonor .. " " .. row.kills, "33 33 3", "a kill just before and one just after")
    -- With neither, outdoors: not known.
    w.honor(7)
    w.pass(5)
    same(w.rows("today")["other:Unknown"].honor, 7, "honor nothing explains")
    same(w.rows("today")["other:Unknown"].name, "Unknown", "its name")
    -- A cave's own map counts as the zone around it; another zone is another row.
    w.walk(9001)
    w.honor(5, 6)
    w.walk(1452)
    w.pass(5)
    same(w.rows("today")["world:Tanaris"].honor, 38, "in a cellar of the zone, though left before it was sorted")
    w.honor(9, 6)
    w.pass(5)
    same(w.rows("today")["world:Winterspring"].name, "Winterspring", "another zone, another row")
    local _, found = w.rows("today")
    same(found.honor, 12 + 10 + 11 + 7 + 5 + 9, "the day's honor")
    same(w.sources("today"), "world 47/0, other 7/0", "the sources' honor, the most first")
    same(w.line("all"), w.line("week"), "all and this week alike on the first day")
end

-- The kill is told by the chat alone; or by nothing but its honor; or many at once.
do
    local w = New().ready()
    w.game.kills = w.game.kills + 1
    w.fire("CHAT_MSG_COMBAT_HONOR_GAIN", "Somebody dies, honorable kill Rank: Knight (Estimated Honor Points: 14)")
    w.honor(14)
    w.pass(5)
    local row = w.rows("today")["world:Tanaris"]
    same(row.kills .. " " .. row.killHonor, "1 14", "a kill told in the chat")
    w.game.kills = w.game.kills + 1
    w.honor(9)
    w.pass(5)
    row = w.rows("today")["world:Tanaris"]
    same(row.kills .. " " .. row.killHonor, "2 23", "a kill seen only by its count, its honor with it")
    w.kill(3)
    w.pass(5)
    same(w.rows("today")["world:Tanaris"].kills, 5, "three kills at once")
    w.kill(101)
    w.pass(5)
    same(w.rows("today")["world:Tanaris"].kills, 5, "a leap of more than a hundred is a figure that came late")
    w.kill(100)
    same(w.rows("today")["world:Tanaris"].kills, 105, "a hundred still counts")
    w.fire("PLAYER_PVP_KILLS_CHANGED", "player")
    same(w.rows("today")["world:Tanaris"].kills, 105, "told again without a kill: none counted")
    local raw = table.concat(Char(w).raw, "\n")
    check(raw:find("chat line: 14", 1, true) ~= nil, "the chat line's figure is kept for checking")
    check(not raw:find("Somebody", 1, true), "and nothing of the player's name")
end

------------------------------------------------------------------ honor that is none, or not earned

do
    local w = New().ready()
    w.honor(-400, nil)
    w.honor(-400, 5, 400)        -- spent, told without its sign
    w.pass(5)
    same(w.line("today"), "", "honor spent is no gain")
    w.honor(400, 2)
    w.honor(50, 65)
    w.pass(5)
    same(w.line("today"), "", "nor honor given back, or moved from another character")
    w.honor(30, nil, false)
    w.pass(5)
    same(w.line("today"), "other:Unknown 30/0", "a change not told is what the honor on hand grew by")
    w.honor(5, 9)
    w.honor(6, 22)
    w.honor(7, 13)
    w.honor(8, 12)
    w.honor(9, 5)
    w.pass(5)
    same(w.line("today"), "other:Unknown 30/0, other:Loot 11/0, other:Vendors 9/0, other:Trade 8/0, other:Items used 7/0",
        "loot, items used, trade, vendors")
    local rows = w.rows("today")
    same(rows["other:Loot"].name .. ", " .. rows["other:Vendors"].name .. ", " .. rows["other:Trade"].name .. ", "
        .. rows["other:Items used"].name, "Loot, Vendors, Trade, Items used", "their names")
    w.honor(0, 6)
    w.fire("CURRENCY_DISPLAY_UPDATE")
    w.fire("CURRENCY_DISPLAY_UPDATE", 515, 40, 5, 6)
    w.pass(5)
    same(select(2, w.rows("today")).honor, 65, "nothing of another currency, nor of an event that tells nothing")
end

------------------------------------------------------------------ battlegrounds

-- A match won: kills, the match's honor and Rank Points before its end is told, at its end and after.
do
    local w = New().ready()
    w.travel(489)
    w.pass(30)
    w.kill()
    w.honor(10, 6)
    w.pass(30)
    w.honor(20, 7)               -- a flag carried home
    w.pass(60)
    w.points(50, 7)
    w.honor(40, 7)
    w.matchOver(0)
    w.points(50)
    w.pass(5)
    w.honor(15)                  -- at the end's own window, no number told
    w.pass(20)
    w.travel(1446)
    w.pass(1)
    w.points(25)
    w.honor(5)
    w.pass(5)
    local row = w.rows("today")["bg:Warsong Gulch"]
    same(w.line("today"), "bg:Warsong Gulch 90/125", "all of a match in its battleground's row")
    same(row.name, "Warsong Gulch", "the battleground's name")
    same(w.sources("today"), "bg:Warsong Gulch 90/125 (1, 1 won)", "a source by itself")
    same(("%d games, %d won, %d kills, %d from kills"):format(row.games, row.won, row.kills, row.killHonor),
        "1 games, 1 won, 1 kills, 10 from kills", "its details")
    -- More than a minute after it is left nothing is the match's any more.
    w.pass(61)
    w.honor(8)
    w.pass(5)
    same(w.rows("today")["other:Unknown"].honor, 8, "a minute later it is not the match's")
    -- A kill outdoors just after leaving is the zone's.
    w.travel(529)
    w.pass(10)
    w.travel(1446)
    w.pass(5)
    w.honor(4, 6)
    w.kill()
    w.pass(5)
    same(w.rows("today")["world:Tanaris"].honor, 4, "a kill outdoors just after a match")
    row = w.rows("today")["bg:Arathi Basin"]
    same(row.games .. " " .. row.won .. " " .. row.honor, "1 0 0", "a battleground left without anything was a game all the same")
end

-- Lost, drawn, told twice, two in a row (the same battleground again without leaving for the world).
do
    local w = New().ready()
    w.travel(30)
    w.pass(10)
    w.matchOver(1)
    w.matchOver(1)
    w.pass(5)
    w.travel(30)
    w.pass(10)
    w.matchOver(255)
    w.pass(5)
    w.travel(1446)
    w.pass(5)
    w.travel(30)
    w.pass(5)
    w.matchOver(0)
    w.pass(5)
    local row = w.rows("today")["bg:Alterac Valley"]
    same(row.games .. " " .. row.won, "3 1", "lost, drawn and won: three games, one won")
    w.travel(1446)
    w.matchOver(0)
    w.pass(5)
    same(w.rows("today")["bg:Alterac Valley"].games, 3, "a match told of outside a battleground counts nowhere")
    w.game.side = false
    w.travel(529)
    w.matchOver(nil)
    same(w.rows("today")["bg:Arathi Basin"].won, 0, "nothing told of the winner or the side: not won")
end

-- The interface loaded anew in the middle of a match, and after its end.
do
    local w = New().ready()
    w.travel(489)
    w.pass(60)
    w.honor(10, 6)               -- still held as the interface goes down
    local second = w.again()
    same(second.rows("today")["bg:Warsong Gulch"].honor, 10, "a gain still held is kept as the interface is loaded anew")
    second.enter(nil, true)
    second.pass(10)
    second.matchOver(0)
    second.points(60)
    second.pass(5)
    local third = second.again()
    third.enter(nil, true)
    third.pass(10)
    third.matchOver(0)
    third.pass(10)
    local row = third.rows("today")["bg:Warsong Gulch"]
    same(("%d/%d, %d games, %d won"):format(row.honor, row.points, row.games, row.won), "10/60, 1 games, 1 won",
        "one match through two reloads")
    third.travel(1446)
    third.pass(5)
    third.travel(489)
    third.pass(5)
    third.matchOver(1)
    same(third.rows("today")["bg:Warsong Gulch"].games, 2, "the next one is another")
end

-- The game left at the match's end: its Rank Points came in between, and are the match's at the next login.
do
    local w = New().ready()
    w.travel(489)
    w.pass(60)
    w.matchOver(0)
    w.pass(3.5)
    local second = w.again({ total = w.game.total + 100, field = false, map = 1446 }).ready()
    same(second.rows("today")["bg:Warsong Gulch"].points, 100, "Rank Points that came as the game was left after a match")
    same(select(2, second.rows("all")).before, 5350, "they are not before the log")
    -- Not so from a match left before its end, which gave nothing, nor for a leap no match gives.
    second.travel(489)
    second.pass(10)
    second.travel(1446)
    second.pass(100)
    local third = second.again({ total = second.game.total + 100, field = false, map = 1446 }).ready()
    same(third.rows("today")["bg:Warsong Gulch"].points, 100, "a match left before gave none")
    same(select(2, third.rows("all")).before, 5450, "what came unseen stands before the log")
    third.travel(489)
    third.matchOver(0)
    third.pass(5)
    local last = third.again({ total = third.game.total + 1501, field = false, map = 1446 }).ready()
    same(last.rows("today")["bg:Warsong Gulch"].points, 100, "a leap no match gives is not the match's")
    same(select(2, last.rows("all")).points, last.game.total, "and still the sum is the season's")
end

-- The connection lost in a match that ended before he was back: it is a game played to its end, with what it gave, by its
-- marks or its Rank Points; where neither came it is one left early, with the honor that came while it went on, and more than
-- one match gives is no word of it. Where the week's limit cut the Rank Points, they do not tell how it ended.
do
    local WSG, AV = 489, 30
    for _, case in ipairs({
        { "won", WSG, { total = 100, honor = 400, marks = 3 }, "won 1 400/100 3" },
        { "lost", WSG, { total = 35, honor = 90, marks = 1 }, "lost nil 90/35 1" },
        { "won, the marks by mail", WSG, { total = 115, honor = 400 }, "won 1 400/115 nil" },
        { "lost, the marks by mail", WSG, { total = 25, honor = 30 }, "lost nil 30/25 nil" },
        { "won, at the most honor and this week's limit", WSG, { marks = 3 }, "won 1 0/0 3" },
        { "Alterac Valley, won", AV, { honor = 900, marks = 3 }, "won 1 900/0 3" },
        { "Alterac Valley, honor alone", AV, { honor = 300 }, "left nil 300/0 nil" },
        { "a flag's honor, and no end", WSG, { honor = 45 }, "left nil 45/0 nil" },
        { "at the week's limit, honor alone", WSG, { honor = 45 }, "left nil 45/0 nil", limit = 4 },
        { "won, the last points to the week's limit", WSG, { total = 20, honor = 400, marks = 3 }, "won 1 400/20 3", limit = 4, total = 3880 },
        { "the last points to the week's limit, no marks", WSG, { total = 20, honor = 90 }, "nil nil 90/20 nil", limit = 4, total = 3880 },
        { "few points short of the week's limit", WSG, { total = 25, honor = 90 }, "lost nil 90/25 nil", limit = 4, total = 3700 },
        { "a win told by its marks, a loss's points", WSG, { total = 60, marks = 3 }, "won 1 0/60 3" },
        { "thrown out of it", WSG, {}, "left nil 0/0 nil" },
        { "too much for one match", WSG, { total = 700, honor = 900 }, "left nil 0/0 nil" },
        { "more marks than one gives", WSG, { total = 200, marks = 6 }, "left nil 0/0 nil" },
        { "gone for less than a minute", WSG, { total = 100, honor = 400, marks = 3 }, "won 1 400/100 3", 40 },
        { "gone for a night", WSG, { total = 100, honor = 400, marks = 3 }, "won 1 400/100 3", 40000 },
    }) do
        local w = New({ game = { limit = case.limit or 14, total = case.total } }).ready()
        w.travel(case[2])
        w.pass(300)
        w.kill(2)
        w.honor(25, 6)
        w.pass(30)
        local gave, off = case[3], w.ns.Game.Time()
        local item = w.ns.Game.MARKS["bg:" .. case[2]]
        local items = {}
        for key, many in pairs(w.game.items) do items[key] = many end
        items[item] = (items[item] or 0) + (gave.marks or 0)
        local before = w.game.total
        w = w.again({ total = before + (gave.total or 0), honor = w.game.honor + (gave.honor or 0), items = items, field = false,
            map = 1446 }, case[5] or 300).ready()
        local entry = Char(w).log[1]
        same(("%s %s %d/%d %s"):format(tostring(entry.result), tostring(entry.won), (entry.honor or 0) - 25, entry.points or 0,
            tostring(entry.marks)), case[4], "back after the match: " .. case[1])
        same(entry.games .. " " .. entry.kills .. " " .. entry.till - off, "1 2 0", "one game, ended as he went: " .. case[1])
        same(#Char(w).log, 1, "and nothing beside it: " .. case[1])
        same(Char(w).left.over == true, case[4]:sub(1, 4) ~= "left", "whether it is over: " .. case[1])
        same(w.ns.Totals.Recorded() + w.ns.Recorder.Before(Char(w).total, w.ns.Totals.Recorded()), w.game.total,
            "the sum is the season's: " .. case[1])
        -- What comes next is itself.
        w.pass(100)
        w.honor(7, 6)
        w.pass(8)
        same((Char(w).log[1].honor or 0) .. " " .. Char(w).log[2].key, 25 + tonumber(case[4]:match(" (%d+)/")) .. " zone:1446",
            "and what comes later is itself: " .. case[1])
        same(#w.blocked + #w.errors, 0, "nothing red: " .. case[1])
    end
    -- He comes back into the same match: it goes on, and ends as any other.
    local w = New().ready()
    w.travel(WSG)
    w.pass(100)
    w = w.again(nil, 120).ready()
    w.theEnd(0, 300, 100)
    w.pass(8)
    same(#Char(w).log .. " " .. Char(w).log[1].result .. " " .. Char(w).log[1].honor .. "/" .. Char(w).log[1].points, "1 won 300/100",
        "back in time: the same game")
end

------------------------------------------------------------------ the Gurubashi Arena, events, dungeons

do
    local w = New().ready()
    w.walk(1434, "Gurubashi Arena")
    w.honor(50, 13)
    w.points(75)
    w.pass(5)
    w.kill()
    w.honor(6, 6)
    w.pass(5)
    local row = w.rows("today")["world:Gurubashi Arena"]
    same(("%s %d/%d, %d kill, %d from kills"):format(row.name, row.honor, row.points, row.kills, row.killHonor),
        "Gurubashi Arena 56/75, 1 kill, 6 from kills", "the arena has a row of its own")
    same(row.group, "world", "under World PVP")
    w.walk(1434, "Booty Bay")
    w.honor(20, 16)              -- an event of the world's PvP
    w.points(30)
    w.pass(5)
    row = w.rows("today")["world:Stranglethorn Vale"]
    same(row.honor .. "/" .. row.points .. " " .. row.killHonor, "20/30 0", "an event's gains in the zone's row")
    -- In a dungeon.
    w.travel({ name = "Stratholme", kind = "party", id = 329 })
    w.pass(70)
    w.honor(3, 6)
    w.pass(5)
    same(w.rows("today")["world:Stratholme"].name, "Stratholme", "a dungeon's row has its name")
    same(w.rows("today")["world:Stratholme"].group, "world", "under World PVP")
    -- The arena by the name the client has for it.
    local de = New({ game = { arena = "Arena der Gurubashi" } }).ready()
    de.walk(1434, "Gurubashi Arena")
    de.honor(5, 6)
    de.walk(1434, "Arena der Gurubashi")
    de.honor(7, 6)
    de.pass(5)
    same(de.rows("today")["world:Arena der Gurubashi"].honor, 7, "the arena under the client's own name for it")
    same(de.rows("today")["world:Stranglethorn Vale"].honor, 5, "and no other place taken for it")
end

-- A place the game has no map of: its words; nothing at all: not known.
do
    local w = New().ready()
    w.walk(nil)
    w.game.zone = "Somewhere"
    w.honor(5, 6)
    w.pass(5)
    same(w.rows("today")["world:Somewhere"].name, "Somewhere", "a zone by its words")
    w.game.zone = ""
    w.honor(6, 6)
    w.pass(5)
    same(w.rows("today")["world:Unknown"].name, "Unknown", "a place without a word")
end

------------------------------------------------------------------ quests handed in

-- The gifts before the hand-in is told, and after it; both gifts in one row, handed in once.
do
    local game = Odoba({ finished = {}, here = { [96918] = true, [96917] = true, [96912] = true, [8367] = true, [8369] = true } })
    local w = New({ game = game }).ready()
    w.honor(300, 3)
    w.points(750)
    w.pass(1)
    w.handIn(96918)
    w.pass(8)
    local row = w.rows("today")["quest:Field of Honor: Week 7"]
    same(row and row.honor .. "/" .. row.points .. " " .. row.times, "300/750 1", "a quest whose gifts came first")
    same(#w.list("today"), 1, "and it is not from before the log")
    w.handIn(96917)
    w.pass(4)
    w.points(750)
    w.honor(300)
    w.pass(8)
    row = w.rows("today")["quest:Field of Honor: Week 6"]
    same(row and row.honor .. "/" .. row.points .. " " .. row.times, "300/750 1", "a quest whose gifts came after, no number told")
    local _, all = w.rows("all")
    same(all.honor .. "/" .. all.points, "600/" .. w.game.total, "each counted once over all")
    same(all.before, 5350, "what came before the log is as it was")
    -- The same on the next day's first look: handed in while the log watched, it is not taken for an old one.
    local later = w.again().ready()
    same(later.rows("all")["quest:Field of Honor: Week 7"].times, 1, "still once after the next login")
    same(select(2, later.rows("all")).honor, 600, "its honor too")
end

-- Two at once: each its own, their Rank Points told as one sum.
do
    local game = Odoba({ finished = {}, here = { [96918] = true, [96912] = true, [8367] = true, [8369] = true } })
    local w = New({ game = game }).ready()
    w.handIn(96918)
    w.handIn(96912)
    w.points(1250)
    w.honor(300, 3)
    w.honor(300, 3)
    w.pass(8)
    same(w.line("today"), "quest:Field of Honor: Week 7 300/750, quest:Field of Honor: Week 1 300/500", "two handed in at once")
    -- One with a kill beside it; the kill's honor is the zone's.
    w.pass(30)
    w.handIn(8367)
    w.kill()
    w.honor(14, 6)
    w.honor(500, 3)
    w.pass(8)
    same(w.rows("today")["world:Tanaris"].honor, 14, "a kill beside a hand-in")
    same(w.rows("today")["quest:For Great Honor"].honor, 500, "and the hand-in beside the kill")
    w.pass(30)
    w.handIn(8369)
    w.kill()
    w.honor(13)
    w.honor(75)
    w.pass(8)
    same(w.rows("today")["world:Tanaris"].honor, 27, "the same without the game's numbers")
    same(w.rows("today")["quest:Invaders of Alterac Valley"].honor, 75, "by what the quest gives")
end

-- Cut short: by the most honor that can be held, by the week's limit; and a quest that gives none of either.
do
    local game = Odoba({ finished = {}, honor = 24800, here = { [96918] = true, [8367] = true, [783] = true } })
    local w = New({ game = game }).ready()
    w.handIn(96918)
    w.honor(300)
    w.points(120)
    w.pass(8)
    same(w.line("today"), "quest:Field of Honor: Week 7 200/120", "what came of a quest, not what it promises")
    w.pass(30)
    w.handIn(783)
    w.pass(1)
    w.honor(0)
    w.points(10)
    w.pass(8)
    same(w.rows("today")["quest:A Threat Within"], nil, "a quest that gives neither has no row")
    same(w.rows("today")["world:Tanaris"].points, 10, "and takes nothing that came by it")
    -- The game's number says a quest, and none was seen.
    w.game.honor = 100
    w.pass(60)
    w.honor(0, 3)
    w.honor(25, 38)
    w.pass(8)
    same(w.rows("today")["quest:Unknown"].honor, 25, "a quest's honor without a hand-in")
    same(w.rows("today")["quest:Unknown"].group, "quest", "under Quests")
    -- More than the quest gives, by the game's number all of it the quest's.
    w.handIn(8367)
    w.honor(550, 40)
    w.pass(8)
    same(w.rows("today")["quest:For Great Honor"].honor, 550, "a bonus on top of a quest's honor")
end

-- Handed in too long ago: more than ten seconds, or three before it.
do
    local game = Odoba({ finished = {}, here = { [8369] = true, [8367] = true } })
    local w = New({ game = game }).ready()
    w.handIn(8369)
    w.pass(11)
    w.honor(75)
    w.pass(8)
    same(w.rows("today")["quest:Invaders of Alterac Valley"], nil, "eleven seconds after a hand-in it is not the quest's")
    w.honor(500)
    w.pass(3.5)
    w.handIn(8367)
    w.pass(8)
    same(w.rows("today")["quest:For Great Honor"], nil, "nor three and a half before")
end

-- Handed in again: a quest given anew, its first time before the log.
do
    local w = New({ game = Odoba({ here = { [8369] = true } }) }).ready()
    w.handIn(8369)
    w.honor(75)
    w.pass(8)
    w.nextDay()
    w.handIn(8369)
    w.honor(75)
    w.pass(8)
    local row = w.rows("all")["quest:Invaders of Alterac Valley"]
    same(("%d honor, %d times"):format(row.honor, row.times), "225 honor, 3 times", "a quest handed in again and again")
    same(w.days(), "Friday, December 18 0W 0L 75/0 (1); Thursday, December 17 0W 0L 75/0 (1); "
        .. "Before December 17 0W 0L 3145/5350 (17)", "the first time before the log")
end

------------------------------------------------------------------ the rank

-- Over a rank's end the points into the rank fall while the season's rise; the events of either kind are enough.
do
    local w = New({ game = { total = 2650 } }).ready()
    w.travel(489)
    w.points(100, 7, "currency")
    w.pass(9)
    same(w.rows("today")["bg:Warsong Gulch"].points, 100, "into the next rank, told by the currency alone")
    w.points(30, nil, "faction")
    w.pass(5)
    same(w.rows("today")["bg:Warsong Gulch"].points, 130, "told by the faction alone")
    w.fire("UPDATE_FACTION")
    w.pass(5)
    same(w.rows("today")["bg:Warsong Gulch"].points, 130, "a faction's event without any: nothing")
    w.game.total = w.game.total + 20
    w.matchOver(0)
    w.pass(7)
    same(w.rows("today")["bg:Warsong Gulch"].points, 150, "told by nothing but the match's end")
    w.points(1500)
    w.pass(9)
    same(w.rows("today")["bg:Warsong Gulch"].points, 1650, "fifteen hundred at once is still a gain")
    w.points(1501)
    w.pass(9)
    same(w.rows("today")["bg:Warsong Gulch"].points, 1650, "more is a figure that came late")
    local _, all = w.rows("all")
    same(all.points, w.game.total, "and the sum is still the season's")
end

-- The figures come late after a login: no gain, no new season; a gain in those seconds is kept.
do
    local w = New({ game = Odoba() }).ready()
    local total = w.game.total
    local second = w.again({ total = 0 })
    second.enter()
    second.pass(2)
    second.honor(0, nil, 1200)
    second.pass(6)
    second.game.total = total
    second.fire("UPDATE_FACTION")
    second.pass(10)
    same(second.line("today"), "", "figures that came late are no gains")
    same(select(2, second.rows("all")).before, 850, "what came before the log is as it was")
    local third = second.again()
    third.enter()
    third.honor(10, 6)
    third.honor(0, nil, 1210)
    third.pass(10)
    same(third.line("today"), "world:Tanaris 10/0", "honor earned in the first seconds counts, the sum on hand told then does not")
    local fourth = third.again({ total = false }).ready()
    same(select(2, fourth.rows("all")).points, total, "no rank told: the last one known")
    fourth.fire("UPDATE_FACTION")
    fourth.pass(5)
    same(Char(fourth).total, total, "and it is kept")
end

------------------------------------------------------------------ a rank gained, a new season

-- As the real game does it (seen 2026-12-19): the new rank is told at once, the points into it a moment later. Whatever that
-- moment is, and however the game tells of them, what came is what the game gave, in the game, the quest or the zone that
-- gave it; no season begins, and nothing is put before the log.
do
    local wrong, tried = {}, 0
    local function Right(w, want, before, total, what)
        local _, found = w.rows("all")
        local got = w.line("today") .. " before " .. tostring(found.before) .. " total " .. tostring(Char(w).total) .. " season "
            .. tostring(Char(w).season and Char(w).season.base)
        tried = tried + 1
        if got ~= want .. " before " .. before .. " total " .. total .. " season nil" then wrong[#wrong + 1] = what .. ": " .. got end
    end
    for _, late in ipairs({ 0, 0.3, 1, 2.5, 5, 12 }) do
        for _, retold in ipairs({ false, true }) do
            for _, how in ipairs({ "faction", "currency", "silent" }) do
                local what = ("%g s late, by %s%s"):format(late, how, retold and ", told again" or "")
                local function Game(change)
                    local game = Odoba({ total = 8335, limit = 11, late = late, retold = retold, finished = {},
                        here = { [96918] = true } })
                    for key, value in pairs(change or {}) do game[key] = value end
                    return New({ game = game }).ready()
                end
                -- By a match.
                local w = Game()
                w.travel(489)
                w.pass(60)
                w.matchOver(0, 660)
                w.honor(90, 49)
                w.honor(180, 49)
                w.points(100, nil, how)
                w.pass(90)
                Right(w, "bg:Warsong Gulch 270/100", 8335, 8435, "match, " .. what)
                -- By a match that is left at once; its points told of only outside.
                w = Game()
                w.travel(489)
                w.pass(60)
                w.matchOver(0, 660)
                w.honor(270, 49)
                w.travel(1446)
                w.pass(1)
                w.points(100, nil, how)
                w.pass(90)
                Right(w, "bg:Warsong Gulch 270/100", 8335, 8435, "match just left, " .. what)
                -- By a quest, the rank before or after its hand-in is told.
                for _, first in ipairs({ true, false }) do
                    w = Game({ total = 7900 })
                    if first then w.handIn(96918) end
                    w.honor(300, 3)
                    w.points(750, nil, how)
                    if not first then w.handIn(96918) end
                    w.pass(90)
                    Right(w, "quest:Field of Honor: Week 7 300/750", 7900, 8650, "quest, " .. what)
                end
                -- The interface loaded anew a moment after.
                w = Game()
                w.travel(489)
                w.pass(60)
                w.matchOver(0, 660)
                w.honor(270, 49)
                w.points(100, nil, how)
                w.pass(0.1)
                w = w.again(nil, 3)
                w.enter(nil, true)
                w.pass(90)
                Right(w, "bg:Warsong Gulch 270/100", 8335, 8435, "reload, " .. what)
                -- The game left a moment after, back in the city later.
                w = Game()
                w.travel(489)
                w.pass(60)
                w.matchOver(0, 660)
                w.honor(270, 49)
                w.points(100, nil, how)
                w.pass(0.1)
                w = w.again({ field = false, map = 1446 }, 100)
                w.ready()
                w.pass(90)
                Right(w, "bg:Warsong Gulch 270/100", 8335, 8435, "logout, " .. what)
            end
        end
    end
    same(#wrong .. " of " .. tried .. (wrong[1] and " " .. wrong[1] or ""), "0 of 216", "ranks gained")
end

-- A second gain while the first one's points are still the old rank's; two ranks in one evening; a rank by an event.
do
    local w = New({ game = { total = 8335, limit = 11, late = 2 } }).ready()
    w.travel(489)
    w.pass(60)
    w.theEnd(0, 270, 100)
    w.pass(1)
    w.points(25, nil, "faction")
    w.pass(30)
    same(w.line("today"), "bg:Warsong Gulch 270/125", "two gains within the moment")
    w.travel(1446)
    w.pass(90)
    w.walk(1434, "Gurubashi Arena")
    w.game.total = 10100
    w.fire("UPDATE_FACTION")
    w.pass(90)
    w = w.again(nil, 3)
    w.enter(nil, true)
    w.pass(30)
    local _, found = w.rows("all")
    same(found.before, 8335 + 1640, "what is no gain in one is from before the log")
    w.points(150, nil, "faction")
    w.pass(30)
    same(w.rows("today")["world:Gurubashi Arena"].points, 150, "the next rank by an event in the arena")
    same(Char(w).season.base, nil, "and no season begun")
    same(select(2, w.rows("all")).points, w.game.total, "the sum is the season's")
    -- The first rank there is, and the highest.
    for _, its in ipairs({ { 700, 100 }, { 24700, 100 }, { 0, 800 } }) do
        w = New({ game = { total = its[1], limit = 14 } }).ready()
        w.travel(529)
        w.pass(60)
        w.theEnd(1, 90, its[2])
        w.pass(30)
        same(w.line("today") .. " " .. Char(w).total, "bg:Arathi Basin 90/" .. its[2] .. " " .. its[1] + its[2], "from " .. its[1])
    end
end

-- Two ranks within seconds, each by a quest: the second one too is told with the points into the one before. And a quest that
-- gives just as many as a whole rank takes: believed at once, as that is what was due, also with one before it still held.
do
    local function Quests(...)
        local quests, here = {}, {}
        for id, points in ipairs({ ... }) do
            quests[id], here[id] = { name = "Quest " .. id, honor = 10 * id, points = points }, true
        end
        return quests, here
    end
    local function Gifts(w, apart)
        for id = 1, #w.game.quests do
            w.handIn(id)
            w.honor(10 * id, 3)
            w.points(w.game.quests[id].points, nil, "faction")
            w.pass(apart)
        end
    end
    for _, late in ipairs({ 0.3, 2.4 }) do
        local quests, here = Quests(700, 750)
        local w = New({ game = { total = 376, limit = 14, late = late, quests = quests, here = here } }).ready()
        Gifts(w, 1)
        w.pass(30)
        local rows, found = w.rows("all")
        same(rows["quest:Quest 1"].points .. " " .. rows["quest:Quest 2"].points .. " " .. tostring(found.before) .. " " .. found.points,
            "700 750 376 1826", ("two ranks, %g s late"):format(late))
    end
    local quests, here = Quests(750)
    local w = New({ game = { total = 100, limit = 14, quests = quests, here = here } }).ready()
    Gifts(w, 8)
    same(w.line("today"), "quest:Quest 1 10/750", "a whole rank by one quest, seconds after")
    w = New({ game = { total = 100, limit = 14, quests = quests, here = here } }).ready()
    Gifts(w, 1)
    w = w.again(nil, 3)
    w.ready(nil, true)
    same(w.line("today"), "quest:Quest 1 10/750", "also where the game is left just then")
    quests, here = Quests(100, 650)
    w = New({ game = { total = 100, limit = 14, late = 2, quests = quests, here = here } }).ready()
    Gifts(w, 1.5)
    w.pass(0.6)
    same(Char(w).total, 200, "not with another's before it, still held, that make it as many")
    w.pass(20)
    same(w.line("today") .. " " .. Char(w).total, "quest:Quest 2 20/650, quest:Quest 1 10/100 850", "each its own")
end

-- The points into the new rank may be as many as they were into the one before: believed after a while.
do
    local w = New({ game = { total = 2700 + 100, limit = 11 } }).ready()
    w.game.total = 3900 + 100
    w.fire("UPDATE_FACTION")
    w.pass(8)
    same(Char(w).total, 2800, "not yet")
    w.pass(20)
    same(Char(w).total .. " " .. w.line("today"), "4000 world:Tanaris 0/1200", "then it is")
end

-- A new season by its number: believed at once, its first points counted from nothing. What was recorded stays.
do
    local w = New({ game = Odoba() }).ready()
    w.travel(489)
    w.points(100, 7)
    w.pass(5)
    w.travel(1446)
    w.pass(90)
    w = w.again({ total = 0, season = 2 }, 4000)
    w.ready()
    local season = Char(w).season
    same(("%s %s %s %s, %s before it"):format(season.number, season.base, season.before, season.was, tostring(season.last.number)),
        "2 4600 850 5450, 1 before it", "a new season, the old one kept behind it")
    w.travel(529)
    w.pass(20)
    w.theEnd(0, 300, 100)
    w.pass(30)
    local _, all = w.rows("all")
    same(w.rows("all")["bg:Arathi Basin"].points .. " " .. all.before .. " " .. all.points, "100 850 5550", "its first points are gains")
    same(w.days(), "Thursday, December 17 1W 0L 300/200 (2); Before December 17 0W 0L 3145/5350 (17)",
        "the day has both seasons' games, what was before the log stays as it was")
    -- At its very start: the points of the first quest and the first match within the first minute.
    w = New({ game = Odoba({ finished = {}, here = { [96918] = true } }) }).ready()
    w = w.again({ total = 0, season = 2 }, 4000)
    w.enter()
    w.pass(12)
    w.handIn(96918)
    w.points(750)
    w.honor(300, 3)
    w.pass(90)
    same(w.line("today") .. " " .. Char(w).season.base .. " " .. Char(w).total, "quest:Field of Honor: Week 7 300/750 0 750",
        "a quest handed in within the new season's first seconds")
    -- With the log watching as it begins.
    w = New({ game = { total = 8335, limit = 11 } }).ready()
    w.game.total, w.game.season = 0, 2
    w.fire("UPDATE_FACTION")
    w.pass(10)
    same(Char(w).season.number .. " " .. Char(w).season.was .. " " .. Char(w).total, "2 8335 0", "with the log watching")
    w.pass(60)
    w.points(25, nil, "faction")
    w.pass(10)
    same(select(2, w.rows("all")).points .. " " .. w.line("today"), "8360 world:Tanaris 0/25", "and it goes on from there")
    -- Another number alone, the points as they were: no new season's yet, and none when the next points come.
    w = New({ game = { total = 800 } }).ready()
    w.game.season = 2
    w.points(25, nil, "faction")
    w.pass(10)
    same(Char(w).season.number .. " " .. tostring(Char(w).season.base) .. " " .. w.line("today"), "2 nil world:Tanaris 0/25",
        "the number alone")
end

-- No number told, or the same: a new season is believed after a minute of a lower rank. What comes in that minute is its own.
for _, number in ipairs({ 1, false }) do
    local w = New({ game = Odoba({ season = number }) }).ready()
    w.travel(489)
    w.points(100, 7)
    w.pass(5)
    local second = w.again({ total = 0, field = false, map = 1446 }).ready()
    same(Char(second).total, 5450, "not believed in the first moments")
    second.pass(60)
    same(Char(second).total, 0, "believed after a minute")
    local _, all = second.rows("all")
    same(all.before .. " " .. all.points, "850 5450", "what was there stays")
    second.travel(489)
    second.points(60, 7)
    second.pass(5)
    _, all = second.rows("all")
    same(all.before .. " " .. all.points, "850 5510", "and the new season's points come on top")
    same(second.rows("today")["bg:Warsong Gulch"].points, 160, "in their row")
    second.travel(1446)
    second.pass(100)
    local third = second.again({ total = 100, field = false, map = 1446 }).ready()
    _, all = third.rows("all")
    same(all.before .. " " .. all.points, "890 5550", "points of the new season that came unseen")
    -- Points within the minute.
    w = New({ game = Odoba({ season = number }) }).ready()
    second = w.again({ total = 0 }, 4000)
    second.enter()
    second.pass(30)
    second.travel(529)
    second.pass(5)
    second.theEnd(0, 90, 100)
    second.pass(90)
    _, all = second.rows("all")
    same(second.rows("all")["bg:Arathi Basin"].points .. " " .. all.before .. " " .. Char(second).season.base, "100 850 4500",
        "a match within its first minute")
end
do
    local w = New({ game = Odoba({ season = false }) }).ready()
    w = w.again({ total = 0 }, 4000)
    w.ready()
    w.pass(90)
    w.honor(5, 6)
    w.pass(5)
    same(w.days(), "Thursday, December 17 0W 0L 5/0 (1); Before December 17 0W 0L 3145/5350 (17)",
        "no number, nothing recorded in the one before")
    w = w.again({ total = 50 }, 4000)
    w.ready()
    w = w.again({ total = 10 }, 4000)
    w.ready()
    w.pass(90)
    same(Char(w).season.base, 4500, "fewer points of the same rank are no new season's")
end

-- Lower for a moment only, with the log watching.
do
    local w = New({ game = Odoba() }).ready()
    w.game.total = 100
    w.fire("UPDATE_FACTION")
    w.pass(30)
    w.game.total = 5350
    w.pass(60)
    same(Char(w).season.base, nil, "a figure lower for half a minute is no new season")
    w.game.total = 100
    w.fire("UPDATE_FACTION")
    w.pass(58)
    same(Char(w).season.base, nil, "nor for less than a minute, counted anew")
    same(w.line("today"), "", "and no gain")
end

------------------------------------------------------------------ gains nobody saw come

-- The interface loaded anew in a battleground, or the game left in it: what came while it was down is the match's.
do
    local w = New().ready()
    w.travel(489)
    w.pass(60)
    w.matchOver(0)
    w.pass(5)
    local second = w.again({ honor = w.game.honor + 200, total = w.game.total + 100 })
    second.enter(nil, true)
    second.pass(10)
    local row = second.rows("today")["bg:Warsong Gulch"]
    same(("%d/%d, %d game"):format(row.honor, row.points, row.games), "200/100, 1 game", "in the match, through a reload")
    local third = second.again({ honor = second.game.honor + 50, field = false, map = 1446 }).ready()
    same(third.rows("today")["bg:Warsong Gulch"].honor, 250, "honor too, the game left at the match's end")
    same(select(2, third.rows("all")).before, 5350, "nothing of it before the log")
    -- With nothing to account for it: honor is left out, Rank Points stand before the log.
    local last = third.again({ honor = third.game.honor + 70, total = third.game.total + 30 }).ready()
    same(last.rows("today")["bg:Warsong Gulch"].honor, 250, "honor that came unseen is no row's")
    same(select(2, last.rows("all")).honor, 250, "nor in the sum")
    same(select(2, last.rows("all")).before, 5380, "Rank Points that came unseen stand before the log")
    last.honor(5, 6)
    last.pass(5)
    same(last.rows("today")["world:Tanaris"].honor, 5, "and the next gain is itself alone")
end

-- The game gone in a moment, as in a crash: what was recorded since the log was last saved is lost (kept: what w.saved gave
-- then), and the game's own figures stand as they are.
local function Crashed(w, kept, gap, change)
    local game = {}
    for key, value in pairs(w.game) do game[key] = value end
    game.asks, game.stale, game.staleOf = {}, nil, nil
    for key, value in pairs(change or {}) do game[key] = value end
    local next = World(addonDir, { saved = kept[1], shared = kept[2], game = game, behind = w.behind })
    next.now, next.server = w.now + gap, w.server + gap
    return next.load()
end
-- One game of a battleground from its beginning to its end.
local function Whole(w, field, winner, honor, points, kills)
    w.travel(field)
    w.pass(600)
    if kills > 0 then
        w.kill(kills)
        w.honor(kills * 10, 6)
        w.pass(5)
    end
    w.theEnd(winner, honor, points)
    w.pass(20)
    w.travel(1446)
    w.pass(60)
end

-- A crash in a battleground after an evening of games, and back into it: the game he is in has what it gives itself, not all
-- since the log was last saved. Where it was saved in that same battleground too, long before, it is another game all the same.
for _, before in ipairs({ "in a town", "in the same battleground", "in the same one, its length told late", "in another one" }) do
    local start, late = New({ game = { limit = 12 } }).ready(), before:find("late", 1, true) ~= nil
    if before ~= "in a town" then
        start.travel(before == "in another one" and 30 or 529)
        start.pass(60)
    end
    local w = start.again({}, 30)
    w.enter(nil, true)
    w.pass(20)
    local kept = { start.saved() }
    if before ~= "in a town" then
        w.theEnd(1, 40, 25)
        w.pass(20)
        w.travel(1446)
        w.pass(60)
    end
    for _ = 1, 4 do Whole(w, 489, 0, 180, 100, 12) end
    w.travel(529)
    w.pass(120)
    local n = Crashed(w, kept, 180, { lasted = not late and 290 or 0 })
    n.enter()
    n.game.lasted = 290
    n.pass(20)
    local entry = n.ns.History.Get(Char(n).match.entry)
    same(entry.key .. " " .. tostring(entry.honor) .. " " .. tostring(entry.points) .. " " .. tostring(entry.kills),
        "bg:529 nil nil nil", "back in the battleground, saved " .. before .. ": nothing of the evening is this game's")
    n.pass(300)
    n.kill(5)
    n.honor(50, 6)
    n.pass(5)
    n.theEnd(1, 60, 35)
    n.pass(20)
    n.travel(1446)
    n.pass(40)
    same(("%s %s/%s %s"):format(entry.result, entry.honor, entry.points, entry.kills), "lost 110/35 5", "lost, with what it gave itself")
    local games = 0
    for _, its in ipairs(Char(n).log) do games = games + (its.games or 0) end
    same(games, before == "in a town" and 1 or 2, "and the one he was in as the log was saved is a game of its own")
    same(n.game.total, 5350 + 435 + (before == "in a town" and 0 or 25), "what the season has")
    local _, all = n.rows("all")
    same(all.points .. " " .. all.before, n.game.total .. " " .. n.game.total - 35, "the Rank Points of the lost games stand before the log")
    local unseen = 0
    for _, its in ipairs(Char(n).unseen) do unseen = unseen + its.points end
    same(unseen, n.game.total - 35 - 5350, "and it is kept that they came unseen")
end

-- A connection lost in the waiting room, and he is back once the gates are open: the game counts the match from there, and it
-- is the same one. { how long he was away, how long the game says the match has been going on }.
for _, its in ipairs({ { 60, 20 }, { 110, 1 }, { 90, 0 }, { 170, 50 } }) do
    local w = New({ game = { limit = 12 } }).ready()
    w.travel(489)
    w.pass(5)
    local n = w.again({ lasted = its[2] }, its[1])
    n.enter()
    n.pass(20)
    n.theEnd(0, 300, 100)
    n.pass(20)
    n.travel(1446)
    n.pass(20)
    same(("%d %s %d/%d"):format(#Char(n).log, tostring(Char(n).log[1].result), Char(n).log[1].honor or 0, Char(n).log[1].points or 0),
        "1 won 300/100", "away " .. its[1] .. " s from the waiting room on: one game, won")
end

-- A quest handed in, and a crash before the log was saved: at the next login the game says it is finished, and the log knows
-- nothing of it. All there were had been gone through before, so it was handed in since: into the history it goes, as of now,
-- and not to those from before the log. Its Rank Points came unseen: no rank has its day by them.
do
    local w = New({ game = Odoba({ finished = { [96912] = true }, here = { [96912] = true, [96915] = true }, limit = 12 }) }).ready()
    w.pass(10)
    local kept = { w.saved() }
    w.handIn(96915)
    w.points(750)
    w.honor(300, 3)
    w.pass(20)
    same(w.line("today"), "quest:Field of Honor: Week 4 300/750", "handed in")
    local n = Crashed(w, kept, 300, { here = {} })
    n.enter()
    n.pass(20)
    same(n.line("today"), "quest:Quest 96915 300/750", "found at the next login, its name not known yet")
    local drawn, changed = 0, n.ns.Changed
    n.ns.Changed = function(...)
        drawn = drawn + 1
        return changed(...)
    end
    n.answer()
    n.pass(5)
    n.ns.Changed = changed
    check(drawn > 0, "the page on screen is told of its name")
    same(n.line("today"), "quest:Field of Honor: Week 4 300/750", "and with its name")
    local earlier = n.ns.PageTotals.Earlier()
    same(("%d/%d %d"):format(earlier.honor, earlier.points, earlier.times), "300/500 1", "those from before the log as they were")
    same(n.summary(), "Quests (2) 600/1250", "on the Summary, beside the one from before")
    local _, all = n.rows("all")
    same(all.points .. " " .. all.before, "6100 4850", "each of the season's Rank Points once")
    n = n.again().ready()
    n.pass(20)
    same(#Char(n).log, 1, "found once, not at every login")
    Whole(n, 489, 0, 100, 250, 0)
    Whole(n, 489, 0, 100, 250, 0)
    Whole(n, 489, 0, 100, 250, 0)
    local days = {}
    for _, its in ipairs(n.ns.PageTotals.Ranks()) do
        if its.reached then days[#days + 1] = its.rank .. (its.day and " " .. n.ns.Dates.DayName(its.day) or "") end
    end
    same(table.concat(days, ", "), "1, 2, 3, 4, 5, 6 " .. n.ns.Dates.DayName(n.ns.Game.DayOf(n.ns.Game.Time())), "a rank reached after it")
end
-- More Rank Points at once than anything gives: no row has them, and it is kept that they came unseen.
do
    local w = New({ game = { limit = 12 } }).ready()
    w.points(3000)
    w.pass(20)
    same(w.line("today") .. " " .. Char(w).unseen[1].points .. " " .. #Char(w).unseen .. " " .. Char(w).total, " 3000 1 8350", "a leap")
end
-- What the game had no answer for in the first session is from before the log, whenever the answer comes; what it had none
-- for ever, says nothing of the others.
do
    local quests = { [5] = { name = "An Old Deed", honor = 40 }, [6] = { name = "Gone", none = true }, [7] = { name = "A New Deed", honor = 60 } }
    local w = New({ game = { finished = { [5] = true, [6] = true }, quests = quests } }).ready()
    w.pass(5)
    same(tostring(Char(w).walked), "nil", "no answer yet")
    w = w.again().ready()
    w.answer()
    w.pass(5)
    local function Words(world)
        local earlier = world.ns.PageTotals.Earlier()
        return ("%d of %d before, today: %s"):format(earlier.honor, earlier.times, world.line("today"))
    end
    same(Words(w) .. " " .. tostring(Char(w).walked), "40 of 1 before, today:  true", "answered in the second session: from before the log")
    quests[6].none, quests[6].honor = nil, 25
    w = w.again().ready()
    w.answer()
    w.pass(5)
    same(Words(w), "65 of 2 before, today: ", "one it had none for, and has now: from before it too")
    local kept = { w.saved() }
    w.handIn(7)
    local n = Crashed(w, kept, 60)
    n.enter()
    n.pass(10)
    n.answer()
    n.pass(5)
    same(Words(n), "65 of 2 before, today: quest:A New Deed 60/0", "a quest of no list, asked for after a crash: handed in since")
end

-- A lost connection in a match, the log saved as the game went: back in it, what came meanwhile is its. But no more than one
-- match gives, where the game tells nothing of when the one going on began.
do
    local w = New({ game = { limit = 12 } }).ready()
    w.travel(529)
    w.pass(200)
    local n = w.again({ honor = w.game.honor + 45, kills = w.game.kills + 4, lasted = 500 }, 300)
    n.enter()
    n.pass(20)
    local entry = Char(n).log[1]
    same(#Char(n).log .. " " .. entry.honor .. " " .. entry.kills, "1 45 4", "the same match, and what came while he was out of it")
    n.pass(60)
    local later = n.again({ honor = n.game.honor + 2000, total = n.game.total + 600, kills = n.game.kills + 90, lasted = 0 }, 7000)
    later.enter()
    later.pass(20)
    entry = Char(later).log[1]
    same(entry.honor .. " " .. tostring(entry.points) .. " " .. entry.kills, "45 nil 4", "two hours on, far more than a match gives: not its")
    same(Char(later).unseen[1].points, 600, "the Rank Points came unseen")
    -- Each of the three alone is enough to tell.
    for what, by in pairs({ honor = 1501, total = 251, kills = 101 }) do
        later = n.again({ [what] = n.game[what] + by, lasted = 0 }, 7000)
        later.enter()
        later.pass(20)
        entry = Char(later).log[1]
        same(entry.honor .. " " .. tostring(entry.points) .. " " .. entry.kills, "45 nil 4", "more than a match gives of " .. what)
        later = n.again({ [what] = n.game[what] + by - 1, lasted = 0 }, 7000)
        later.enter()
        later.pass(20)
        entry = Char(later).log[1]
        check(entry.honor .. " " .. tostring(entry.points) .. " " .. entry.kills ~= "45 nil 4", "as much as one may give of " .. what)
    end
end

-- The day a rank was reached on: not told where points that came unseen may have been the ones.
do
    local function Days(w)
        local words = {}
        for _, its in ipairs(w.ns.PageTotals.Ranks()) do
            if its.reached then words[#words + 1] = its.rank .. " " .. (its.day and w.ns.Dates.DayName(its.day) or "-") end
        end
        return table.concat(words, ", ")
    end
    local w = New({ game = { total = 1500, limit = 12 } }).ready()
    Whole(w, 489, 0, 100, 100, 0)
    local n = w.again({ total = 3800 }, 5 * 86400).ready()
    Whole(n, 489, 0, 100, 150, 0)
    same(n.game.total, 3950, "2,200 of them came unseen")
    same(Days(n), "1 -, 2 -, 3 -, 4 Tuesday, December 22", "two ranks reached unseen, and one in a game")
    w = New({ game = { total = 2350, limit = 12 } }).ready()
    Whole(w, 489, 0, 100, 100, 0)
    n = w.again({ total = 2650 }, 5 * 86400).ready()
    Whole(n, 489, 0, 100, 35, 0)
    local m = n.again({ total = 2750 }, 3 * 86400).ready()
    Whole(m, 489, 0, 100, 35, 0)
    same(Days(m), "1 -, 2 -, 3 -", "one reached unseen between two games")
end

-- How long he waited for a game, and how many had queued together: with each game, from the queue it came from.
do
    local w = New({ game = { limit = 12 } }).ready()
    local WG, ARATHI = "Warsong Gulch", "Arathi Basin"
    local function Of(world, number)
        local entry = Char(world).log[number or #Char(world).log]
        return tostring(entry.wait) .. " " .. tostring(entry.group)
    end
    -- In by himself, a hundred seconds in the queue, twenty more until he goes in: his turn is what counts.
    w.queue(WG)
    w.pass(100)
    w.queue(WG, "confirm")
    w.pass(20)
    w.queue(WG, "active")
    w.travel(489)
    w.pass(10)
    same(Of(w), "100 1", "a hundred seconds, alone")
    check(table.concat(Char(w).raw, "\n"):find("100 seconds in the queue, 1 together; in his own group now: 1", 1, true),
        "noted, with his group as it is, to check it by")
    same(tostring(Char(w).waits), "nil", "and nothing is kept of it any more")
    w.leaves(WG)
    w.travel(1446)
    w.pass(60)
    -- With two others, for two battlegrounds at once; the other one goes on.
    w.joins({ { name = "Grimtusk Madeup", class = "WARRIOR" }, { name = "Zulgar Madeup", class = "SHAMAN" } }, true)
    w.queue(WG, nil, nil, true)
    w.pass(50)
    w.queue(ARATHI, nil, nil, true)
    w.pass(30)
    w.queue(WG, "confirm")
    w.pass(5)
    w.queue(WG, "active")
    w.travel(489)
    w.pass(200)
    same(Of(w), "80 3", "eighty seconds, three together")
    w.leaves(WG)
    w.travel(1446)
    w.pass(10)
    w.queue(ARATHI, "confirm")
    w.pass(5)
    w.queue(ARATHI, "active")
    w.travel(529)
    w.pass(10)
    same(Of(w), "245 3", "the other one's wait went on through that game")
    w.leaves(ARATHI)
    w.travel(1446)
    w.pass(60)
    -- In a group, but by himself in the queue.
    w.queue(WG)
    w.pass(70)
    w.queue(WG, "active")
    w.travel(489)
    w.pass(10)
    same(Of(w), "70 1", "in a group, but queued alone; his turn never told")
    check(Char(w).raw[#Char(w).raw - 1]:find("70 seconds in the queue, 1 together; in his own group now: 3", 1, true)
        or table.concat(Char(w).raw, "\n"):find("70 seconds in the queue, 1 together; in his own group now: 3", 1, true), "noted too")
    w.leaves(WG)
    w.travel(1446)
    w.pass(60)
    -- The group gone while he waits: they queued together all the same.
    w.queue(WG, nil, nil, true)
    w.pass(40)
    w.game.group = nil
    w.fire("GROUP_ROSTER_UPDATE")
    w.queue(WG, "queued")
    w.pass(40)
    w.queue(WG, "confirm")
    w.pass(3)
    w.queue(WG, "active")
    w.travel(489)
    w.pass(10)
    same(Of(w), "80 3", "three queued, who then went their ways")
    w.leaves(WG)
    w.travel(1446)
    w.pass(60)
    -- Left and joined anew: it counts from then. A turn let pass, and in the queue again: from then too.
    w.queue(WG)
    w.pass(500)
    w.leaves(WG)
    w.pass(60)
    w.queue(WG)
    w.pass(30)
    w.queue(WG, "confirm")
    w.pass(80)
    w.leaves(WG)
    w.queue(WG)
    w.pass(25)
    w.queue(WG, "confirm")
    w.pass(2)
    w.queue(WG, "active")
    w.travel(489)
    w.pass(10)
    same(Of(w), "25 1", "since he joined it last")
    w.leaves(WG)
    w.travel(1446)
    w.pass(60)
    -- A reload in between, or the game left for a while: the wait goes on by the game's own count.
    w.queue(WG)
    w.pass(100)
    w = w.again({}, 40)
    w.enter(nil, true)
    w.pass(60)
    w.queue(WG, "confirm")
    w = w.again({}, 20)
    w.enter(nil, true)
    w.queue(WG, "active")
    w.travel(489)
    w.pass(10)
    same(Of(w), "200 1", "through two reloads, one of them as his turn had come")
    w.leaves(WG)
    w.travel(1446)
    w.pass(60)
    -- Where the game does not tell how long, by the addon's own clock from when it first saw him there.
    w.game.noWaits = true
    w.queue(WG)
    w.pass(33)
    w.queue(WG, "confirm")
    w.pass(9)
    w.queue(WG, "active")
    w.travel(489)
    w.pass(10)
    same(Of(w), "33 1", "by the addon's own clock")
    w.leaves(WG)
    w.travel(1446)
    w.pass(60)
    -- Into one without a queue seen: nothing known.
    w.travel(489)
    w.pass(10)
    same(Of(w), "nil nil", "nothing known of it")
    same(tostring(Char(w).waits), "nil", "nothing kept")
    w.travel(1446)
    w.pass(60)
    -- The log saved in the queue, then that game, another one, and a crash in it: that wait was not this one's.
    w.queue(WG)
    w.pass(60)
    w = w.again({}, 20)
    w.enter(nil, true)
    w.pass(5)
    local kept = { w.saved() }
    check(kept[1].waits["bg:489"] ~= nil, "saved while he waited")
    for _, long in ipairs({ 5, 90 }) do
        w.queue(WG, long > 5 and "queued" or nil)
        w.pass(long)
        w.queue(WG, "active")
        w.travel(489)
        w.pass(300)
        if long == 5 then
            w.leaves(WG)
            w.travel(1446)
            w.pass(600)
        end
    end
    local n = Crashed(w, kept, 120, { lasted = 300 })
    n.enter()
    n.pass(20)
    same(Of(n) .. " " .. tostring(Char(n).waits), "nil nil nil", "after a crash nobody knows how long he waited for it")
end
-- On the way in the game may tell of no queue at all for a while, before the loading screen or behind it: the wait is his all
-- the same, and none goes to a game it did not lead to. (In the real game every one was lost by it, 0.17.0 and 0.17.1.)
do
    local WG, ARATHI = "Warsong Gulch", "Arathi Basin"
    local function Way(what, want, steps, change)
        local w = New({ game = { limit = 12 } }).ready()
        for key, value in pairs(change or {}) do w.game[key] = value end
        -- He may go in, and does: from then on none is told.
        steps(w, function(name)
            w.queue(name, "confirm")
            w.pass(3)
            w.leaves(name)
        end)
        w.pass(10)
        local entry = Char(w).log[#Char(w).log]
        same(("%s %s %s"):format(entry.key, tostring(entry.wait), tostring(entry.group)), want, what)
        return w
    end
    Way("told of again only behind the loading screen", "bg:489 100 1", function(w, In)
        w.queue(WG)
        w.pass(100)
        In(WG)
        w.travel(489)
        w.pass(4)
        w.queue(WG, "active")
    end)
    local his = Way("told of again before it", "bg:489 100 1", function(w, In)
        w.queue(WG)
        w.pass(100)
        In(WG)
        w.pass(4)
        w.queue(WG, "active")
        w.travel(489)
    end)
    same(tostring(Char(his).waits), "nil", "and nothing is kept of it any more")
    -- What the game told is noted, each change once.
    local lines = {}
    for _, line in ipairs(Char(his).raw) do lines[#lines + 1] = line:match("^%d+ queue: (.+)") end
    same(table.concat(lines, "; "), "queued bg:489; confirm bg:489; none; active bg:489", "noted: how he got in")
    his.leaves(WG)
    his.travel(1446)
    his.queue("Random Battleground")
    his.queue(ARATHI, "confirm")
    same(Char(his).raw[#Char(his).raw]:match("^%d+ (.+)"), "queue: queued Random Battleground, confirm bg:529",
        "two at once, one of a name that is none of the battlegrounds'")
    Way("told of nothing ever again", "bg:489 100 1", function(w, In)
        w.queue(WG)
        w.pass(100)
        In(WG)
        w.travel(489)
    end)
    Way("a very slow loading screen", "bg:489 100 1", function(w, In)
        w.queue(WG)
        w.pass(100)
        In(WG)
        w.pass(295)
        w.travel(489)
    end)
    Way("his turn told once more on the way", "bg:489 100 1", function(w, In)
        w.queue(WG)
        w.pass(100)
        In(WG)
        w.pass(200)
        In(WG)
        w.pass(150)
        w.travel(489)
    end)
    Way("too late to be the same one", "bg:489 nil nil", function(w, In)
        w.queue(WG)
        w.pass(100)
        In(WG)
        w.pass(305)
        w.travel(489)
    end)
    Way("his turn never told: until none is told, not until he is in", "bg:489 70 1", function(w)
        w.queue(WG)
        w.pass(70)
        w.leaves(WG)
        w.pass(40)
        w.travel(489)
    end)
    Way("three together", "bg:489 90 3", function(w, In)
        w.joins({ { name = "Grimtusk Madeup", class = "WARRIOR" }, { name = "Zulgar Madeup", class = "SHAMAN" } }, true)
        w.queue(WG, nil, nil, true)
        w.pass(90)
        In(WG)
        w.travel(489)
    end)
    -- In through one of two, then through the other: each has its own.
    Way("the second of two queues", "bg:529 703 1", function(w, In)
        w.queue(WG)
        w.queue(ARATHI)
        w.pass(100)
        In(WG)
        w.travel(489)
        w.queue(WG, "active")
        w.pass(600)
        In(ARATHI)
        w.travel(529)
    end)
    -- Behind any other loading screen the same: the queue goes on.
    Way("a journey while he waits", "bg:489 170 1", function(w, In)
        w.queue(WG)
        w.pass(100)
        local its = w.game.queues[1]
        w.game.queues[1] = false
        w.travel(1454)
        w.pass(10)
        w.game.queues[1] = its
        w.fire("UPDATE_BATTLEFIELD_STATUS", 1)
        w.pass(60)
        In(WG)
        w.travel(489)
    end)
    -- Where the game does not tell how long: one he is in again within half a minute is the same one, a later one is not.
    for away, long in pairs({ [25] = 175, [35] = 50 }) do
        Way(away .. " seconds without one, by the addon's own clock", "bg:489 " .. long .. " 1", function(w, In)
            w.queue(WG)
            w.pass(100)
            w.leaves(WG)
            w.pass(away)
            w.queue(WG)
            w.pass(50)
            In(WG)
            w.travel(489)
        end, { noWaits = true })
    end
    -- What did not lead to it is not its wait.
    Way("out of one, ten minutes later in another", "bg:489 40 1", function(w, In)
        w.queue(WG)
        w.pass(200)
        w.leaves(WG)
        w.pass(600)
        w.queue(WG)
        w.pass(40)
        In(WG)
        w.travel(489)
    end)
    Way("his turn let pass, and in the queue again at once", "bg:489 25 1", function(w, In)
        w.queue(WG)
        w.pass(200)
        In(WG)
        w.pass(5)
        w.queue(WG)
        w.pass(25)
        In(WG)
        w.travel(489)
    end)
    Way("out of Warsong's queue, then in Arathi without one", "bg:529 nil nil", function(w)
        w.queue(WG)
        w.pass(200)
        w.leaves(WG)
        w.pass(20)
        w.travel(529)
    end)
    -- A session that begins inside: nobody knows which game the wait of the last one was for, whenever the game tells.
    his = New({ game = { limit = 12 } }).ready()
    his.queue(WG)
    his.pass(60)
    local kept = { his.saved() }
    his.queue(WG, "active")
    his.travel(489)
    his.pass(300)
    local n = Crashed(his, kept, 120, { lasted = 300 })
    n.game.queues[1] = false
    n.enter()
    n.pass(2)
    n.queue(WG, "active")
    n.pass(20)
    local entry = Char(n).log[#Char(n).log]
    same(tostring(entry.wait) .. " " .. tostring(Char(n).waits), "nil nil", "after a crash nobody knows, told of late")
end
-- Warsong Gulch in the snow is another map with the same queue.
do
    local w = New({ game = { limit = 12 } }).ready()
    w.queue("Warsong Gulch")
    w.pass(45)
    w.queue("Warsong Gulch", "active")
    w.travel(2996)
    w.pass(10)
    same(Char(w).log[1].key .. " " .. tostring(Char(w).log[1].wait), "bg:2996 45", "its wait with the game in the snow")
end

-- A quest handed in a second after a reload, its Rank Points told by nothing but the rank.
do
    local w = New({ game = Odoba({ finished = {}, here = { [96912] = true } }) }).ready()
    local second = w.again()
    second.enter(nil, true)
    second.pass(1)
    second.handIn(96912)
    second.points(500, nil, "faction")
    second.honor(300)
    second.pass(15)
    same(second.line("today"), "quest:Field of Honor: Week 1 300/500", "handed in before the figures settled")
    -- The same with the currency's event for it.
    second = w.again({ finished = {} })
    second.enter(nil, true)
    second.pass(2)
    second.points(500, 3, "currency")
    second.handIn(96912)
    second.honor(300, 3)
    second.pass(15)
    same(second.line("today"), "quest:Field of Honor: Week 1 300/500", "the same by the currency's event")
    -- And points of an event with the game's number for it, in the zone they came in.
    second = w.again({ finished = {} })
    second.enter(nil, true)
    second.pass(1)
    second.points(40, 8, "currency")
    second.walk(1452)
    second.pass(15)
    same(second.line("today"), "world:Tanaris 0/40", "an event's just after a reload, where it was")
    -- All there is, told as if it had just come, is no gain.
    second = w.again({ finished = {}, total = w.game.total + 60 })
    second.enter()
    second.fire("CURRENCY_DISPLAY_UPDATE", 3468, 60, 60, 8, nil)
    second.pass(15)
    same(second.line("today"), "", "the sum of it told at the login")
end

-- At the most honor that can be held the game may tell of more than came; or of one gain twice.
do
    local w = New({ game = { honor = 24990 } }).ready()
    w.honor(60, 6, 60)
    w.pass(5)
    same(w.rows("today")["world:Tanaris"].honor, 10, "only what there was room for")
    w.honor(60, 6, 60)
    w.pass(5)
    same(w.rows("today")["world:Tanaris"].honor, 10, "none once there is no room")
    w.honor(-1000)
    w.honor(20, 6)
    w.fire("CURRENCY_DISPLAY_UPDATE", 1792, w.game.honor, 20, 6)
    w.pass(5)
    same(w.rows("today")["world:Tanaris"].honor, 30, "a gain told twice counts once")
end

-- The honor on hand counts, however the game tells of it: by no event, by one without a word, before the figure
-- changes, or two gains at once.
do
    local w = New().ready()
    w.kill()
    w.honor(15, nil, nil, "silent")
    w.pass(7)
    local row = w.rows("today")["world:Tanaris"]
    same(row.honor .. " " .. row.killHonor, "15 15", "told by nothing but the kill")
    w.pass(30)
    w.honor(9, nil, nil, "bare")
    w.pass(7)
    same(w.rows("today")["other:Unknown"].honor, 9, "told by an event without a word")
    w.fire("CURRENCY_DISPLAY_UPDATE", 1792, w.game.honor + 25, 25, 6)
    w.game.honor = w.game.honor + 25
    w.pass(7)
    same(select(2, w.rows("today")).honor, 49, "told of before the honor on hand grew")
    w.game.honor = w.game.honor + 30
    w.fire("CURRENCY_DISPLAY_UPDATE", 1792, w.game.honor, 10, 6)
    w.fire("CURRENCY_DISPLAY_UPDATE", 1792, w.game.honor, 20, 16)
    w.pass(7)
    same(select(2, w.rows("today")).honor, 79, "two at once, the honor on hand already grown by both")
    row = w.rows("today")["world:Tanaris"]
    same(row.honor .. " " .. row.killHonor, "45 25", "each by its own number")
    w.honor(-100, nil, nil, "silent")
    w.pass(7)
    w.kill()
    w.pass(7)
    w.honor(5, 6)
    w.pass(7)
    same(select(2, w.rows("today")).honor, 84, "honor spent that no event told of")
    w.honor(1501, nil, nil, "silent")
    w.fire("UPDATE_FACTION")
    w.kill()
    w.pass(7)
    same(select(2, w.rows("today")).honor, 84, "a leap no event told of is a figure that came late")
end

-- From one battleground straight into the next: the first one's reward may come there.
do
    local w = New().ready()
    w.travel(489)
    w.pass(30)
    w.matchOver(0)
    w.pass(5)
    w.travel(529)
    w.pass(3)
    w.points(100, 7)
    w.honor(50, 7)
    w.kill()
    w.honor(8, 6)
    w.pass(5)
    same(w.line("today"), "bg:Warsong Gulch 50/100, bg:Arathi Basin 8/0", "a reward that came in the next battleground")
    w.pass(6)
    w.honor(30, 7)
    w.points(5, 7)
    w.pass(5)
    same(w.line("today"), "bg:Warsong Gulch 50/100, bg:Arathi Basin 38/5", "once it has come, what follows is the next one's")
    -- Not so where it came before, where the match was left before its end, or after more than a minute.
    w.matchOver(1)
    w.points(20, 7)
    w.honor(20, 7)
    w.pass(5)
    w.travel(30)
    w.pass(6)
    w.honor(3, 7)
    w.points(4, 7)
    w.pass(5)
    same(w.rows("today")["bg:Alterac Valley"].honor .. "/" .. w.rows("today")["bg:Alterac Valley"].points, "3/4",
        "the match before had its reward")
    w.travel(489)
    w.pass(3)
    w.honor(6, 7)
    w.pass(5)
    same(w.rows("today")["bg:Warsong Gulch"].honor, 56, "the match before was left early")
    w.matchOver(0)
    w.pass(5)
    w.travel(529)
    w.pass(61)
    w.honor(7, 7)
    w.pass(5)
    same(w.rows("today")["bg:Arathi Basin"].honor, 38 + 20 + 7, "more than a minute after the match before")
end

-- A match's end the game told nothing of; and the word about the match before this one.
do
    local w = New().ready()
    w.travel(489)
    w.game.over = true           -- still the last match's
    w.pass(5)
    same(w.rows("today")["bg:Warsong Gulch"].games, 0, "an end that was never a running match's counts nothing")
    w.game.over = false
    w.honor(5, 6)
    w.pass(5)
    same(w.rows("today")["bg:Warsong Gulch"].games, 0, "nor does one still running")
    w.game.over, w.game.winner = true, 0
    w.honor(50, 7)
    w.pass(5)
    local row = w.rows("today")["bg:Warsong Gulch"]
    same(row.games .. " " .. row.won, "1 1", "a game won, told by no event")
    w.matchOver(0)
    w.pass(5)
    same(w.rows("today")["bg:Warsong Gulch"].games, 1, "and not twice once it is")
    -- The addon there only since the middle of the match.
    local late = New({ game = { field = 30, map = false } })
    late.ready()
    late.matchOver(0)
    same(late.rows("today")["bg:Alterac Valley"].games, 1, "a match it was not there for the start of")
end

-- The first session of all: a rank or kills told as none at first, and then as they are.
do
    local w = New({ game = { total = 0, kills = 0 } }).ready()
    w.game.total, w.game.kills = 1200, 57
    w.fire("UPDATE_FACTION")
    w.fire("PLAYER_PVP_KILLS_CHANGED", "player")
    w.pass(9)
    same(w.line("today"), "", "Rank Points and kills that were there all along are no gains")
    same(select(2, w.rows("all")).before, 1200, "the points stand before the log")
    w.points(30)
    w.kill()
    w.pass(5)
    same(w.line("today") .. " " .. w.rows("today")["world:Tanaris"].kills, "world:Tanaris 0/30 1", "the next ones are")
    -- A character who really has none yet.
    local new = New({ game = { total = 0, kills = 0, honor = 0 } }).ready()
    new.kill(5)
    new.honor(40, 6)
    new.pass(5)
    same(new.rows("today")["world:Tanaris"].kills .. " " .. new.rows("today")["world:Tanaris"].honor, "5 40", "the first kills")
    new.travel(489)
    new.pass(10)
    new.points(90)
    new.pass(5)
    same(new.rows("today")["bg:Warsong Gulch"].points, 90, "the first Rank Points, in a battleground")
    new = New({ game = { total = 0 } }).ready()
    new.points(45, 8)
    new.pass(5)
    same(new.rows("today")["world:Tanaris"].points, 45, "or with the game's number for them")
end

-- A rank that stays wrong for more than a minute begins no new season for good.
do
    local w = New({ game = Odoba() }).ready()
    local second = w.again({ total = 0 }).ready()
    second.pass(90)
    check(Char(second).season.base ~= nil, "a new season was believed")
    second.game.total = 5350
    second.fire("UPDATE_FACTION")
    second.pass(5)
    same(Char(second).season.base, nil, "and is taken back as the old total returns")
    same(select(2, second.rows("all")).points, 5350, "the sum is the season's again")
    same(second.line("today"), "", "without a gain")
    -- Once something was recorded in it, it is one.
    second.game.total = 0
    second.fire("UPDATE_FACTION")
    second.pass(90)
    second.points(60)
    second.pass(5)
    second.points(6000)
    second.pass(9)
    check(Char(second).season.base ~= nil, "a season with gains of its own stays")
    -- The season after the next.
    second.game.total = 20
    second.fire("UPDATE_FACTION")
    second.pass(90)
    second.points(10)
    second.pass(5)
    same(second.rows("today")["world:Tanaris"].points, 70, "gains of both")
    same(select(2, second.rows("all")).points, 5350 + 6060 + 30, "all three seasons' points")
end

-- A quest the game has no data of is asked for once a session, three times in all.
do
    local w = New({ game = { finished = { [5] = true }, quests = { [5] = { name = "Gone", none = true } } } }).ready()
    local asked = {}
    for session = 1, 4 do
        asked[session] = #w.game.asks
        w.answer()
        w.pass(5)
        asked[session] = asked[session] + #w.game.asks
        w = w.again().ready()
    end
    same(table.concat(asked, " "), "1 1 1 0", "asked for in three sessions, then no more")
end

-- The arena's ring has a name of its own; the same words elsewhere are no arena.
do
    local w = New().ready()
    w.walk(1434, "Battle Ring")
    w.honor(5, 6)
    w.pass(5)
    same(w.line("today"), "world:Gurubashi Arena 5/0", "in the arena's ring")
    w.walk(1446, "Battle Ring")
    w.honor(6, 6)
    w.pass(5)
    same(w.rows("today")["world:Tanaris"].honor, 6, "the ring's name in another zone")
    -- A zone the game has no map of for a moment is the same row by its name.
    w.walk(nil)
    w.game.zone = "Tanaris"
    w.honor(7, 6)
    w.pass(5)
    same(w.rows("today")["world:Tanaris"].honor, 13, "one zone, one row")
end

-- What the game's own figures were, kept for checking at each login.
do
    local w = New().ready()
    check(table.concat(Char(w).raw, "\n"):find("settled: 1792: 1200 of 25000, earned 9000, this week 300; rank 5, 100 of 1500, "
        .. "limit 4, in all 5350; season 1; kills 812", 1, true) ~= nil, "the figures at the login")
end

------------------------------------------------------------------ the day and the week

do
    local w = New().ready()
    w.honor(10, 6)
    w.pass(5)
    w.nextDay()                  -- Friday morning
    same(w.line("today"), "", "a new day begins with nothing")
    same(w.rows("week")["world:Tanaris"].honor, 10, "the week goes on")
    w.honor(20, 6)
    w.pass(5)
    same(w.rows("today")["world:Tanaris"].honor, 20, "the new day's")
    same(w.rows("week")["world:Tanaris"].honor, 30, "the week's two days")
    local BEFORE = "Before December 17 0W 0L 0/5350 (1)"
    same(w.days(), "Friday, December 18 0W 0L 20/0 (1); Thursday, December 17 0W 0L 10/0 (1); " .. BEFORE, "day by day, the newest first")
    w.nextWeek()                 -- Tuesday's
    same(w.line("week"), "", "a new week begins with nothing")
    w.honor(40, 6)
    w.pass(5)
    same(w.rows("week")["world:Tanaris"].honor, 40, "the new week's")
    same(w.rows("all")["world:Tanaris"].honor, 70, "all of it")
    same(w.days(), "Tuesday, December 22 0W 0L 40/0 (1); Friday, December 18 0W 0L 20/0 (1); Thursday, December 17 0W 0L 10/0 (1); "
        .. BEFORE, "only days that had something")
    w.nextWeek()
    w.nextWeek()
    w.nextWeek()
    w.honor(5, 6)
    w.pass(5)
    same(w.days():match("^[^;]+"), "Tuesday, January 12 0W 0L 5/0 (1)", "in the new year")
end

-- A day of the log begins at four in the morning by the player's own clock, so a night's games stay together.
do
    local FOUR = 1797588000      -- December 18, 2026, 4:00 AM by that clock
    local w = New().ready()
    local Game = w.ns.Game
    same(Game.DayOf(FOUR - 1) .. " " .. Game.DayOf(FOUR), "20804 20805", "the day changes at four")
    same(Game.DayOf(FOUR - 5 * 3600) .. " " .. Game.DayOf(FOUR - 3600), "20804 20804", "not at midnight")
    w.pass(5 * 3600)             -- one in the morning
    w.honor(10, 6)
    w.pass(5)
    same(w.line("today"), "world:Tanaris 10/0", "at one in the morning")
    w.pass(FOUR - 60 - w.server)
    same(w.line("today"), "world:Tanaris 10/0", "a minute before four it is still today's")
    w.pass(120)
    same(w.line("today"), "", "a minute after four it is yesterday's")
    same(History(w), "Yesterday: Tanaris 10/0, 0 kills", "and stands so in the history")
    w.pass(5 * 3600 + 60)
    same(w.line("today"), "", "the game's own reset at nine changes nothing")
    -- The week goes by the game's reset: on its day there is one part of the day on either side.
    w.pass(1797951600 - 1800 - w.server)     -- Tuesday, December 22, 8:30 AM
    w.honor(7, 6)
    w.pass(5)
    same(w.line("week"), "world:Tanaris 17/0", "before the week's reset")
    w.pass(1800)
    same(w.line("week") .. " | " .. w.line("today"), " | world:Tanaris 7/0", "after it: a new week, the same day")
    w.honor(8, 6)
    w.pass(5)
    same(w.line("week") .. " | " .. w.line("today"), "world:Tanaris 8/0 | world:Tanaris 15/0", "each week has its own, the day both")
    same(#w.ns.PageTotals.History()[1].rows .. " " .. #Char(w).log, "1 3", "in one row of the day, from two entries")
    same(w.days(), "Tuesday, December 22 0W 0L 15/0 (1); Thursday, December 17 0W 0L 10/0 (1); Before December 17 0W 0L 0/5350 (1)",
        "one row of one day in the history")
    -- A moment before or after the reset, as the countdown is off by: never another week but by those seconds.
    for _, drift in ipairs({ -3, -1, 1, 3 }) do
        w.drift = drift
        same(w.line("week"), "world:Tanaris 8/0", "the same week, the countdown " .. drift .. " off")
    end
    w.drift = nil
end

-- The days are counted right over years, leap days and the change of the clock in spring and autumn.
do
    local w = New({ behind = function() return 0 end }).ready()
    local Game, wrong = w.ns.Game, 0
    for n = 0, 4000 do
        local day = 19700 + n
        if Game.DayOf(day * 86400 + 4 * 3600) ~= day or Game.DayOf(day * 86400 + 4 * 3600 - 1) ~= day - 1 then wrong = wrong + 1 end
    end
    same(wrong, 0, "each day's number, from 2023 to 2034")
    -- Central time: an hour on from March 14, 2027, 2:00 AM (8:00 UTC), until November 7, 2:00 AM (7:00 UTC).
    local SPRING, AUTUMN = 1805011200, 1825570800
    w = New({ behind = function(at) return at >= SPRING and at < AUTUMN and 18000 or 21600 end }).ready()
    Game = w.ns.Game
    local last, days, leaps, other = Game.DayOf(SPRING - 10 * 86400), 0, 0, 0
    for at = SPRING - 10 * 86400, AUTUMN + 10 * 86400, 1800 do
        local day = Game.DayOf(at)
        if day ~= last then
            days = days + 1
            if day ~= last + 1 then leaps = leaps + 1 end
            if w.env.date("%H%M", at) ~= "0400" then other = other + 1 end
        end
        last = day
    end
    same(days .. " " .. leaps .. " " .. other, "258 0 0", "every day once, each from four in the morning, summer and winter")
end

-- No countdown told: weeks by the clock alone.
do
    local w = New({ bare = true })
    same(w.ns.Game.Week(), 1797559200 - 1797559200 % 604800, "the week by the clock")
    same(w.ns.Thousands(1234567) .. " " .. w.ns.Thousands(-45) .. " " .. w.ns.Thousands(999), "1,234,567 -45 999",
        "large numbers without the game's help")
end

-- The titles of the ranks: the first and the highest, the other side's, one the game does not have.
do
    local w = New({ game = { faction = "Alliance" } }).ready()
    same(w.ns.Game.RankName(1) .. ", " .. w.ns.Game.RankName(14), "Private, Grand Marshal", "the Alliance's titles")
    w = New().ready()
    same(w.ns.Game.RankName(1) .. ", " .. w.ns.Game.RankName(14), "Scout, High Warlord", "the Horde's")
    w.env.PVP_RANK_5_0 = nil
    same(w.ns.Game.RankName(1), "Rank 1", "no title")
    w.env.PVP_RANK_5_0 = "Scout"
    w.env.GetText = function(key) return key end
    same(w.ns.Game.RankName(1), "Scout", "a title the game's own call does not find")
end

------------------------------------------------------------------ the Summary, what a game gives, the ranks

local Scenes = dofile("tests/scenes.lua")
-- An entry written into the log by hand, so many days before now.
local function Put(w, key, days, figures)
    local at = w.ns.Game.Time() - days * 86400
    figures.key, figures.at, figures.till, figures.day = key, at - 600, at, w.ns.Game.DayOf(at)
    table.insert(Char(w).log, figures)
end
local function Fight(honor, points, result)
    return { honor = honor, points = points, games = 1, result = result, won = result == "won" and 1 or nil }
end

-- Each battleground by itself, the Field of Honor with its weeks, the other quests, the world and the rest.
do
    local w = Scenes.week(addonDir)
    same(w.summary(), "Warsong Gulch 4W 8L 1930/495, Arathi Basin 0W 1L 212/25, Alterac Valley 4W 8L 2796/540, "
        .. "Darkspear Islands 1W 0L 490/120, World PVP 118/0, Quests (7) 4085/5500", "a week, of the quests with what was before")
    same(w.days(), "Friday, December 18 1W 4L 635/200 (5); Thursday, December 17 2W 2L 1881/1020 (7); "
        .. "Wednesday, December 16 3W 8L 2310/440 (11); Tuesday, December 15 3W 3L 1420/520 (7); Before December 14 0W 0L 3385/5705 (7)",
        "day by day")
    w = Scenes.odds(addonDir)
    same(w.summary(), "Warsong Gulch 0W 0L 50/0, Arathi Basin 0W 1L 243/25, Alterac Valley 1W 0L 11/0, Darkspear Islands 0W 0L 140/50, "
        .. "World PVP 214/75, Quests (7) 3385/4500, Other 418/0",
        "one left early, one nobody told the winner of, a draw, one still going on; a zone and the arena; things used and found")
    same(History(w), "Today: Alterac Valley 11/0, 1 kills, on\nToday: Darkspear Islands 140/50, 4 kills, draw\n"
        .. "Today: Items used 398/0, 0 kills\nToday: Loot 20/0, 0 kills\nToday: Gurubashi Arena 60/75, 0 kills\n"
        .. "Today: Tanaris 140/0, 3 kills\nToday: Alterac Valley 0/0, 41 kills, won\nToday: Hillsbrad Foothills 14/0, 1 kills\n"
        .. "Today: Warsong Gulch 50/0, 5 kills, over\nToday: Arathi Basin 31/0, 3 kills, left\n"
        .. "Today: Arathi Basin 212/25, 28 kills, lost", "the same in the history")
    same(w.days(), "Friday, December 18 1W 1L 1076/150 (11); Before December 18 0W 0L 3385/7735 (7)", "and its day")
    w = Scenes.turnins(addonDir)
    same(w.summary(), "Warsong Gulch 1W 1L 579/125, Quests (7) 5535/5000", "quests over and over")
    same(History(w), "Today: Field of Honor: Week 7 x2 600/500, 0 kills\nToday: Warsong Gulch 14/25, 7 kills, lost\n"
        .. "Today: Conflict at Darkspear Islands x2 150/0, 0 kills\nToday: For Great Honor 500/0, 0 kills\n"
        .. "Today: Conflict at Darkspear Islands x9 900/0, 0 kills\nToday: Warsong Gulch 565/100, 18 kills, won", "each run of them a row")
    w = Scenes.empty(addonDir)
    same(w.summary() .. "|" .. #w.ns.PageTotals.History(), "|0", "nothing at all")
end

-- The two pages agree with each other and with the tests' own tally, in every scene.
for _, name in ipairs({ "day", "week", "turnins", "empty", "long", "odds" }) do
    local w = Scenes[name](addonDir)
    local _, found = w.list()
    local fields, lines = w.ns.PageTotals.Summary()
    local page, book = { honor = 0, points = 0 }, { honor = 0, points = 0, games = 0 }
    for _, list in ipairs({ fields, lines }) do
        for _, its in ipairs(list) do page.honor, page.points = page.honor + its.honor, page.points + its.points end
    end
    for _, day in ipairs(w.ns.PageTotals.History()) do
        local sum = { honor = 0, points = 0, won = 0, lost = 0 }
        for _, row in ipairs(day.rows) do
            for field in pairs(sum) do sum[field] = sum[field] + row[field] end
            if row.kind == "earlier" then book.games = row.points end
        end
        same(sum.honor .. "/" .. sum.points .. " " .. sum.won .. ":" .. sum.lost,
            day.honor .. "/" .. day.points .. " " .. day.won .. ":" .. day.lost, name .. ": the rows of " .. day.name)
        book.honor, book.points = book.honor + day.honor, book.points + day.points
    end
    local logged, earlier = { honor = 0, points = 0 }, w.ns.PageTotals.Earlier()
    for _, entry in ipairs(Char(w).log) do
        logged.honor, logged.points = logged.honor + (entry.honor or 0), logged.points + (entry.points or 0)
    end
    same(page.honor .. "/" .. page.points, logged.honor + earlier.honor .. "/" .. logged.points + earlier.points,
        name .. ": the Summary has what the log has, and what the quests gave before it")
    same(page.honor .. " " .. book.honor, found.honor .. " " .. found.honor, name .. ": the honor")
    same(page.points + book.games .. " " .. book.points, found.points .. " " .. found.points,
        name .. ": the Rank Points; those of the games from before the log are in the history alone")
    if name ~= "empty" and name ~= "long" then same(book.points, w.game.total, name .. ": and they are the season's") end
end

-- A card each for the game's four battlegrounds, in the one order, whether he has played them, left them early or never been
-- there; a line for any other.
do
    local w = New({ game = { total = 0 } }).ready()
    local names = Char(w).names
    local function Cards()
        local words = {}
        for i, its in ipairs((w.ns.PageTotals.Summary())) do words[i] = its.short .. " " .. its.games end
        return table.concat(words, ", ")
    end
    local function Names()
        local words = {}
        for i, its in ipairs((w.ns.PageTotals.Summary())) do words[i] = its.key .. " " .. its.name end
        return table.concat(words, ", ")
    end
    for _, key in ipairs(w.ns.Game.FIELDS) do same(names[key], nil, "unknown to the log: " .. key) end
    same(Cards() .. "|" .. w.summary(), "Warsong 0, Arathi 0, Alterac 0, Darkspear 0|", "all four before the first game")
    same(Names(), "bg:489 Warsong Gulch, bg:529 Arathi Basin, bg:30 Alterac Valley, bg:2997 Darkspear Islands", "by their names")
    -- Their names are the game's: first the one it had inside, then that of its list, the English one where it tells none.
    local Info = w.env.C_PvP.GetBattlegroundInfo
    w.env.C_PvP.GetBattlegroundInfo = function(number)
        local its = Info(number)
        if its then its.name = ({ [2] = "Kriegshymnenschlucht", [3] = "Arathibecken", [1] = "" })[its.battlegroundID] end
        return its
    end
    names["bg:529"] = "Das Becken"
    same(Names(), "bg:489 Kriegshymnenschlucht, bg:529 Das Becken, bg:30 Alterac Valley, bg:2997 Darkspear Islands", "as the game tells them")
    w.env.C_PvP = nil
    same(Names(), "bg:489 Warsong Gulch, bg:529 Das Becken, bg:30 Alterac Valley, bg:2997 Darkspear Islands", "where it tells nothing")

    w = New({ game = { total = 0 } }).ready()
    names = Char(w).names
    for key, name in pairs({ ["bg:489"] = "Warsong Gulch", ["bg:529"] = "Arathi Basin", ["bg:30"] = "Alterac Valley",
        ["bg:2997"] = "Darkspear Islands", ["bg:2106"] = "Somewhere New", ["bg:2996"] = "Winter Gulch" }) do names[key] = name end
    Put(w, "bg:30", 2, { honor = 40, games = 1, result = "left" })
    same(Cards() .. "|" .. w.summary(), "Warsong 0, Arathi 0, Alterac 1, Darkspear 0|Alterac Valley 0W 0L 40/0", "only left early: a card too")
    Put(w, "bg:30", 2, Fight(700, nil, "won"))
    Put(w, "bg:529", 2, Fight(300, 150, "won"))
    Put(w, "bg:529", 2, Fight(300, 150, "won"))
    Put(w, "bg:489", 1, Fight(100, 100, "won"))
    Put(w, "bg:2996", 1, Fight(100, 100, "won"))
    Put(w, "bg:2997", 1, Fight(200, 100, "won"))
    Put(w, "bg:2997", 1, Fight(200, 100, "won"))
    same(Cards(), "Warsong 2, Arathi 2, Alterac 2, Darkspear 2", "in the order the game has them, both maps of Warsong Gulch one")
    Put(w, "bg:2106", 1, Fight(60, 25, "lost"))
    Put(w, "bg:2106", 1, Fight(60, 25, "lost"))
    same(Cards(), "Warsong 2, Arathi 2, Alterac 2, Darkspear 2", "a fifth one has none, however often it was played")
    same(w.summary():match("[^,]+$"), " Somewhere New 120/50", "but a line")
    -- Others the log does not know: a line each, by their names.
    w = New({ game = { total = 0 } }).ready()
    for key, name in pairs({ ["bg:489"] = "Warsong Gulch", ["bg:529"] = "Arathi Basin", ["bg:3001"] = "Zul'Aman Ring",
        ["bg:3002"] = "Blackrock Pit" }) do Char(w).names[key] = name end
    Put(w, "bg:489", 1, { honor = 40, games = 1, result = "left" })
    Put(w, "bg:529", 1, { honor = 50, games = 1, result = "left" })
    Put(w, "bg:3001", 1, Fight(60, 25, "lost"))
    Put(w, "bg:3002", 1, { honor = 5, games = 1, result = "left" })
    Put(w, "bg:3003", 1, Fight(7, nil, "won"))
    same(Cards() .. "|" .. w.summary(), "Warsong 1, Arathi 1, Alterac 0, Darkspear 0|Warsong Gulch 0W 0L 40/0, Arathi Basin 0W 0L 50/0, "
        .. "Blackrock Pit 5/0, Unknown 7/0, Zul'Aman Ring 60/25", "three it has no place for, one of them without a name: each has its line")
    table.remove(Char(w).log)
    same(w.summary():match("Blackrock.*$"), "Blackrock Pit 5/0, Zul'Aman Ring 60/25", "two of them each by its name")
    Put(w, "other:loot", 1, { honor = 3 })
    same(w.summary():match("Blackrock.*$"), "Blackrock Pit 5/0, Zul'Aman Ring 60/25, Other 3/0", "and behind them something else there was")
    for _, other in ipairs({ { honor = 1 }, { points = 1 } }) do
        w = New({ game = { total = 0 } }).ready()
        local honor, points = other.honor or 0, other.points or 0
        Put(w, "other:loot", 1, other)
        same(w.summary(), ("Other %d/%d"):format(honor, points), "however little that is")
        Char(w).names["bg:3001"], Char(w).names["bg:3002"] = "Zul'Aman Ring", "Blackrock Pit"
        Put(w, "bg:3001", 1, Fight(60, 25, "lost"))
        Put(w, "bg:3002", 1, Fight(5, nil, "lost"))
        same(w.summary(), ("Blackrock Pit 5/0, Zul'Aman Ring 60/25, Other %d/%d"):format(honor, points), "and it stands behind them")
    end
    -- In another tongue the whole name.
    w = New({ game = { total = 0 } }).ready()
    w.env.GetLocale = function() return "deDE" end
    for key, name in pairs({ ["bg:489"] = "Die Schlucht", ["bg:2996"] = "Die Schlucht", ["bg:529"] = "Das Becken" }) do
        Char(w).names[key] = name
        Put(w, key, 1, Fight(100, 100, "won"))
    end
    same(Cards(), "Die Schlucht 2, Das Becken 1, Alterac Valley 0, Darkspear Islands 0", "not shortened to its first word")
end

-- The weeks of the Field of Honor: those in the log, those from before it, and those the game says are done.
do
    local w = New({ game = { finished = { [96912] = true }, quests = { [96912] = QUESTS[96912] }, here = { [96912] = true } } }).ready()
    same(w.summary(), "Quests (1) 300/500", "one from before")
    Put(w, "quest:96913", 1, { honor = 300, points = 500, times = 1 })
    Put(w, "quest:96913", 1, { honor = 300, points = 500, times = 1 })
    same(w.summary(), "Quests (2) 900/1500", "one week is one, however often it was handed in")
    w.game.finished[96914] = true
    same(w.summary(), "Quests (3) 900/1500", "one finished that the log has nothing of")
    Put(w, "quest:96921", 1, { honor = 300, points = 750, times = 1 })
    Put(w, "quest:96922", 1, { honor = 50, times = 1 })
    Put(w, "quest:96911", 1, { honor = 5, times = 1 })
    same(w.summary(), "Quests (4) 1255/2250", "the tenth is the last, and the number before the first is none")
    w = New({ game = { finished = { [96912] = true, [96921] = true } } }).ready()
    same(w.summary(), "Quests (2) 300/500", "the first week and the tenth")
    w = New({ game = { finished = { [96911] = true, [96912] = true, [96922] = true } } }).ready()
    same(w.summary(), "Quests (1) 300/500", "and no quest beside them")
    w = New({ game = { finished = {} } }).ready()
    Put(w, "quest:8367", 1, { honor = 500, times = 1 })
    same(w.summary(), "Quests 500/0", "a quest alone, and none of the weeks")
    -- As much of the one as of the other; a quest's number the log does not know; a kill that gave nothing.
    Put(w, "zone:1446", 1, { honor = 75, points = 75, kills = 1 })
    Char(w).names["zone:1446"] = "Tanaris"
    Put(w, "quest:0", 1, { honor = 5 })
    Put(w, "quest:4711", 1, { honor = 5, times = 1 })
    Put(w, "zone:17", 1, { kills = 1 })
    same(w.summary(), "World PVP 75/75, Quests 510/0", "both of them")
    same(History(w), "Yesterday: Unknown 0/0, 1 kills\nYesterday: Quest 4711 5/0, 0 kills\nYesterday: Unknown 5/0, 0 kills\n"
        .. "Yesterday: Tanaris 75/75, 1 kills\nYesterday: Quest 8367 500/0, 0 kills", "by what is known of them")
end

-- What honor a game won gives on average, and one lost, of a battleground and of all: not those left, nor those that could
-- give none.
do
    local w = New().ready()
    local function Words(key)
        local words, found = {}, w.ns.PageTotals.Averages(key)
        for _, result in ipairs({ "won", "lost" }) do
            local its = found[result]
            if its then words[#words + 1] = ("%s %d %s"):format(result, its.games, its.honor and ("%g"):format(its.honor) or "?") end
        end
        return table.concat(words, ", ")
    end
    Char(w).names["bg:489"], Char(w).names["bg:529"], Char(w).names["bg:30"] = "Warsong Gulch", "Arathi Basin", "Alterac Valley"
    same(Words() .. "|" .. Words("bg:489"), "|", "nothing without a game")
    Put(w, "bg:489", 3, Fight(100, 100, "won"))
    Put(w, "bg:489", 3, Fight(50, 25, "lost"))
    Put(w, "bg:529", 2, Fight(300, 150, "won"))
    Put(w, "zone:1446", 2, { honor = 900, kills = 80 })
    same(Words("bg:489"), "won 1 100, lost 1 50", "of one")
    same(Words("bg:529") .. "|" .. Words(), "won 1 300|won 2 200, lost 1 50", "of another, and of all")
    Put(w, "bg:489", 1, { honor = 3, games = 1, result = "left" })
    Put(w, "bg:489", 1, Fight(7, 10, "draw"))
    same(Words("bg:489"), "won 1 100, lost 1 50", "one left early tells nothing, nor does a draw")
    Put(w, "bg:30", 1, Fight(700, nil, "won"))
    same(Words("bg:30") .. "|" .. Words(), "won 1 700|won 3 366.667, lost 1 50", "Alterac Valley, which gives no Rank Points")
    local held = Fight(1, nil, "lost")
    held.limit, held.full = true, true
    Put(w, "bg:529", 1, held)
    same(Words("bg:529") .. "|" .. Words(), "won 1 300, lost 1 ?|won 3 366.667, lost 2 50", "one with no room for honor")
    Put(w, "bg:529", 1, Fight(nil, nil, "lost"))
    same(Words("bg:529"), "won 1 300, lost 2 0", "one that gave none though it could")
    Put(w, "bg:2996", 1, Fight(200, 200, "won"))
    same(Words("bg:489"), "won 2 150, lost 1 50", "Warsong Gulch in the snow is one with the other")
    -- One whose honor filled up what there was room for gave more than came.
    local f = New({ game = { honor = 24000, limit = 12 } }).ready()
    for _ = 1, 5 do Whole(f, 489, 0, 300, 100, 0) end
    local won, honor = f.ns.PageTotals.Averages("bg:489").won, {}
    for i, entry in ipairs(Char(f).log) do honor[i] = entry.honor or 0 end
    same(table.concat(honor, " ") .. ": " .. won.games .. " won, " .. ("%g"):format(won.honor),
        "300 300 300 100 0: 5 won, 300", "up to the most there can be")
    -- The damage and the healing he did in a game: of those whose scoreboard told it, one left before its end not among them.
    local function Did(key)
        local its, games = w.ns.PageTotals.Each(key)
        local function One(what) return its[what] and ("%g in %d"):format(its[what], games[what]) or "none" end
        return One("damage") .. ", " .. One("healing")
    end
    same(Did("bg:489"), "none, none", "no scoreboard told of any")
    local log = Char(w).log
    log[1].damage, log[1].healing = 1000, 50
    log[2].damage = 500
    log[5].damage = 90000
    same(log[5].result .. " " .. Did("bg:489"), "left 750 in 2, 50 in 1", "each of those that tell it; the third was left")
    log[#log].damage, log[#log].healing = 0, 0
    same(Did("bg:489") .. "|" .. Did("bg:529"), "500 in 3, 25 in 2|none, none", "a game without any is one too")
    -- And the kills, which the scoreboard does not tell: a game without any is one with none.
    local kills = 0
    for _, entry in ipairs(log) do
        if entry.key == "bg:489" and entry.games and entry.result ~= "left" then kills = kills + 1 end
    end
    same(w.ns.PageTotals.Each("bg:489").kills .. " " .. select(2, w.ns.PageTotals.Each("bg:489")).kills, "0.0 " .. kills + 1, "no kills in any")
    log[1].kills = 10
    same(("%g"):format(w.ns.PageTotals.Each("bg:489").kills), ("%g"):format(10 / (kills + 1)), "ten in one of them")
end

-- The week's Call to Arms. The game in Forever never tells it (isHoliday): it comes from the game's own table of holidays,
-- by the realm's clock, Darkspear Islands, Arathi Basin and Warsong Gulch a week each from a Tuesday eight in the morning;
-- before that from the games of the week, where one gave what only the Call to Arms gives, 150 Rank Points won or 35 lost;
-- and first from the game, where it does tell.
do
    -- Thursday, December 17, 2026, six in the evening by a realm eight hours behind London.
    local w = New({ game = { realm = -8 } }).ready()
    local Game, Totals = w.ns.Game, w.ns.Totals
    local function Called()
        local keys = {}
        for key in pairs(Game.CallToArms()) do keys[#keys + 1] = key end
        table.sort(keys)
        return table.concat(keys, " ")
    end
    local function Kinds(points)
        local words = {}
        for _, its in ipairs(Totals.Wins(points)) do
            words[#words + 1] = table.concat(its.names, ", ") .. (its.called and " called " or " ") .. its.wins
        end
        return table.concat(words, "; ")
    end
    local function Played(key, at, till, points, result)
        local log = Char(w).log
        log[#log + 1] = { key = key, at = at, till = till, day = w.ns.Game.DayOf(at), honor = 300, points = points,
            games = 1, result = result, won = result == "won" and 1 or nil }
        return log[#log]
    end
    same(Called(), "bg:529", "Arathi Basin's week, by the table")
    local function Gives(key) return table.concat({ Game.PointsFor(key) }, "/") end
    same(Gives("bg:529") .. " " .. Gives("bg:489") .. " " .. Gives("bg:2997") .. " " .. Gives("bg:30"), "150/35 100/25 100/25 ",
        "what a game gives there this week, won and lost; nothing in Alterac Valley")
    same(Kinds(610), "Arathi Basin called 5; Warsong Gulch, Darkspear Islands 7", "610 Rank Points: 5 wins in Arathi Basin")
    local now = w.server
    for _, its in ipairs({
        { 1797955140, "bg:529", "Tuesday, December 22, a minute before eight: Arathi Basin still" },
        { 1797955200, "bg:489", "at eight: Warsong Gulch" },
        { 1798559940, "bg:489", "Tuesday, December 29, a minute before eight: Warsong Gulch still" },
        { 1798560000, "bg:2997", "at eight: Darkspear Islands" },
        { 1799164800, "bg:529", "Tuesday, January 5, 2027: Arathi Basin again" },
        { 1776787140, "", "April 21, 2026, a minute before the table's first week: none" },
        { 1776787200, "bg:2997", "at eight: Darkspear Islands, the first" },
    }) do
        w.server = its[1]
        same(Called(), its[2], its[3])
    end
    w.game.realm = 0
    w.server = 1797926340
    same(Called(), "bg:529", "by the realm's own clock: in London, a minute before eight")
    w.server = 1797926400
    same(Called(), "bg:489", "and at eight")
    w.game.realm, w.server = -8, now

    -- The games since the week's began tell otherwise: they go first.
    local day = 86400
    Played("bg:489", now - 3 * day - 1200, now - 3 * day, 150, "won")
    same(Called(), "bg:529", "a game won for 150 before the week's Call to Arms began tells nothing")
    Played("bg:489", now - day - 1200, now - day, 150, "won").limit = true
    Played("bg:30", now - day - 1200, now - day, 150, "won")
    Played("bg:489", now - day - 1200, now - day, 150, "left")
    Played("bg:489", now - day - 1200, now - day, 100, "won")
    Played("bg:489", now - day - 1200, now - day, 25, "lost")
    same(Called(), "bg:529", "nor one at the week's limit, nor in Alterac Valley, nor one left, nor 100 won or 25 lost")
    Played("bg:2997", now - day - 1200, now - day, 35, "lost")
    same(Called(), "bg:2997", "a game lost for 35: Darkspear Islands, whatever the table says")
    same(Kinds(610), "Darkspear Islands called 5; Warsong Gulch, Arathi Basin 7", "and the wins go by it")
    Played("bg:2996", now - 1200, now, 150, "won")
    same(Called(), "bg:2997 bg:489", "and one won for 150 in Warsong Gulch in the snow: both")
    w.game.call = 3
    same(Called(), "bg:529", "the game's own word goes first")
    w.game.call = nil
    w.server = now + 7 * day
    same(Called(), "bg:489", "a week on, the games of the week before tell nothing: Warsong Gulch, by the table")
    -- What a game gives comes at its end: one over after the change tells of the new week, one before it of the old.
    w.server = 1797957000
    Played("bg:529", 1797954300, 1797954900, 150, "won")
    same(Called(), "bg:489", "Tuesday, half past eight: a game over at a quarter to eight tells of the week before")
    Played("bg:2997", 1797954600, 1797955800, 35, "lost")
    same(Called(), "bg:2997", "one begun before eight and over after it tells of this one")
    w.server = now
end

-- The battlegrounds of the week's Call to Arms in a world, by their keys in order.
local function CalledIn(w)
    local keys = {}
    for key in pairs(w.ns.Game.CallToArms()) do keys[#keys + 1] = key end
    table.sort(keys)
    return table.concat(keys, " ")
end

-- The week's change to the second: a game over a second before it tells of the week before, one over at it of this one,
-- be it the log's only entry.
do
    local w = New({ game = { realm = -8 } }).ready()
    w.server = 1797559200 + 1800            -- Thursday, December 17, half past six in the evening by the realm's clock
    local change = 1797350400               -- Tuesday, December 15, eight in the morning there
    local log = Char(w).log
    for number = #log, 1, -1 do log[number] = nil end
    log[1] = { key = "bg:2997", at = change - 1200, till = change - 1, day = w.ns.Game.DayOf(change), honor = 300,
        points = 150, games = 1, result = "won", won = 1 }
    same(CalledIn(w), "bg:529", "a game over a second before the change tells nothing of this week: Arathi Basin")
    log[1].till = change
    same(CalledIn(w), "bg:2997", "one over at the change tells of it, though it is the log's only entry")
end

-- A calendar the game tells only in part is no clock.
do
    local w = New({ game = { realm = -8 } }).ready()
    local full = w.env.C_DateAndTime.GetCurrentCalendarTime()
    for _, gone in ipairs({ "year", "month", "monthDay", "hour", "minute" }) do
        local told = {}
        for key, value in pairs(full) do told[key] = value end
        told[gone] = nil
        w.env.C_DateAndTime.GetCurrentCalendarTime = function() return told end
        same(CalledIn(w), "", "no " .. gone .. " told: no table to go by")
    end
end

-- The days are counted right for every date the game may see, leap years and centuries too: a day by the player's own
-- clock (six hours behind London's in the made-up game) begins at four in the morning.
do
    local w = New()
    local wrong = {}
    for k = 0, 800 do
        local at = 36000 + k * 15778463 + (k * 7919) % 86400
        if w.ns.Game.DayOf(at) ~= (at - 36000) // 86400 then wrong[#wrong + 1] = os.date("!%Y-%m-%d %H:%M", at) end
    end
    same(table.concat(wrong, ", "), "", "the days of four hundred years from 1970")
end

-- Without the realm's clock there is no table to go by, and the week is the weekly reset's.
do
    local w = New().ready()
    local function Called()
        local keys = {}
        for key in pairs(w.ns.Game.CallToArms()) do keys[#keys + 1] = key end
        return table.concat(keys, " ")
    end
    same(Called(), "", "no clock, no game in the log: none")
    Put(w, "bg:489", 4, Fight(300, 150, "won"))
    same(Called(), "", "a game won for 150 before the weekly reset: none")
    Put(w, "bg:529", 1, Fight(300, 150, "won"))
    same(Called(), "bg:529", "one after it: Arathi Basin")
    local Totals = w.ns.Totals
    same(Totals.Fewest(610), "5 Arathi wins", "and 610 Rank Points take 5 wins there, by its name")
    same(Totals.Fewest(150), "1 Arathi win", "one of it")
    same(Totals.Fewest(100) .. ", " .. Totals.Fewest(1), "1 win, 1 win", "where any other will do as well: no name")
    same(Totals.Fewest(0), nil, "none to come: no word")
    w.env.GetLocale = function() return "deDE" end
    same(Totals.Fewest(610), "5 Arathi Basin wins", "in another tongue by its whole name")
    w.env.GetLocale = function() return "enUS" end
    -- Only where one of his level may play: Warsong Gulch from 10 on, Arathi Basin from 20, Darkspear Islands from 30.
    local function Kinds()
        local words = {}
        for _, its in ipairs(Totals.Wins(610)) do words[#words + 1] = table.concat(its.names, ", ") .. " " .. its.wins end
        return table.concat(words, "; ") .. "|" .. tostring(Totals.Fewest(610))
    end
    for level, words in pairs({ [9] = "|nil", [10] = "Warsong Gulch 7|7 wins", [19] = "Warsong Gulch 7|7 wins",
        [20] = "Arathi Basin 5; Warsong Gulch 7|5 Arathi wins", [29] = "Arathi Basin 5; Warsong Gulch 7|5 Arathi wins",
        [30] = "Arathi Basin 5; Warsong Gulch, Darkspear Islands 7|5 Arathi wins",
        [0] = "Arathi Basin 5; Warsong Gulch, Darkspear Islands 7|5 Arathi wins" }) do
        w.game.level = level
        same(Kinds(), words, "at level " .. level)
    end
end

-- The day a rank opens and the day the season ends, by the calendar of who plays: the log's own day begins at four in the
-- morning, but the week's reset comes at two in Sydney (its summer time), at one in Brisbane.
do
    for _, its in ipairs({ { "Chicago", 21600, "Tuesday, December 22" }, { "Sydney", -39600, "Wednesday, December 23" },
        { "Brisbane", -36000, "Wednesday, December 23" }, { "Honolulu", 36000, "Tuesday, December 22" } }) do
        local w = New({ game = { total = 5350, limit = 5 }, behind = function() return its[2] end }).ready()
        local Game, Dates = w.ns.Game, w.ns.Dates
        same(Dates.DayName(Game.Opens(6)), its[3], "rank 6 opens, by the clock of " .. its[1])
        same(Game.SeasonEnds(), nil, "no word of the season's end")
        w.game.seasonLeft = Game.Week() + 604800 - Game.Time()
        same(Dates.DayName(Game.SeasonEnds()), its[3], "a season that ends with the week, by the clock of " .. its[1])
        w.game.seasonLeft = 0
        same(Game.SeasonEnds(), nil, "none told")
    end
end

-- The ranks: those reached, the Rank Points still to come, the wins they take, which of them this week keeps out of reach,
-- what each unlocks.
do
    local w = New({ game = { total = 5350, limit = 7 } }).ready()
    local function Words(from, to)
        local words = {}
        for rank, its in ipairs(w.ns.PageTotals.Ranks()) do
            if rank >= from and rank <= to then
                words[#words + 1] = ("%d %s%s%s"):format(its.rank, its.reached and "reached" or its.left or "?",
                    its.wins and " in " .. its.wins or "", its.beyond and " beyond" or "")
            end
        end
        return table.concat(words, ", ")
    end
    same(Words(1, 14), "1 reached, 2 reached, 3 reached, 4 reached, 5 reached, 6 1400 in 14, 7 3050 in 31, 8 4850 in 49 beyond, "
        .. "9 6800 in 68 beyond, 10 8900 in 89 beyond, 11 11250 in 113 beyond, 12 13750 in 138 beyond, 13 16400 in 164 beyond, "
        .. "14 19400 in 194 beyond", "every rank: 100 Rank Points a win, with no game in the log")
    Char(w).names["bg:489"] = "Warsong Gulch"
    for i = 1, 5 do Put(w, "bg:489", 1, Fight(10, i == 1 and 100 or 25, i == 1 and "won" or "lost")) end
    same(Words(6, 7), "6 1400 in 14, 7 3050 in 31", "the games in the log change nothing")
    w.game.call = 2
    same(Words(6, 7), "6 1400 in 10, 7 3050 in 21", "a Call to Arms: 150 a win")
    w.game.call = 1
    same(Words(6, 7), "6 1400 in 14, 7 3050 in 31", "but not in Alterac Valley, which gives none")
    w.game.call = nil
    w.game.total = 6749
    same(Words(6, 7), "6 1 in 1, 7 1651 in 17", "never less than one win, and a part of one is one")
    w.game.total, w.game.limit = 24900, 14
    same(Words(13, 14), "13 reached, 14 reached", "the highest reached")
    w.game.total, w.game.limit = 8400, 6
    same(Words(7, 8), "7 reached, 8 1800 in 18 beyond", "a rank above the week's limit: the player's own is not out of reach")
    w.game.limit = 0
    same(Words(14, 14), "14 16350 in 164", "no limit told")
    local gifts, totals, now = {}, {}, {}
    for rank, its in ipairs(w.ns.PageTotals.Ranks()) do
        gifts[rank], totals[rank] = its.words, its.total
        if its.now then now[#now + 1] = rank .. " " .. its.name end
    end
    same(table.concat(gifts, ", "), "Faction Tabard, Insignia Trinket, Faction Cloak, Faction Necklace, Combat Potions, "
        .. "Elite Faction Tabard, Battle Standard, Elite Wrist and Waist, Elite Boots, Elite Gloves, Black War Mounts, "
        .. "Elite Legs and Shoulders, Elite Chest and Helmet, Weapon Arsenal", "what they unlock, what both sides have once")
    same(table.concat(totals, " "), "750 1650 2700 3900 5250 6750 8400 10200 12150 14250 16600 19100 21750 24750", "what they take in all")
    local takes = {}
    for rank, its in ipairs(w.ns.PageTotals.Ranks()) do takes[rank] = its.takes end
    same(table.concat(takes, " "), "750 900 1050 1200 1350 1500 1650 1800 1950 2100 2350 2500 2650 3000", "each from the one before")
    w.game.total, w.game.limit, w.game.call = 8400, 9, 2
    local function Where(rank) return tostring(w.ns.PageTotals.Ranks()[rank].where) end
    same(Where(7) .. " " .. Where(8) .. " " .. Where(9) .. " " .. Where(10), "nil Warsong Warsong nil",
        "where its wins are fewest, for one this week lets him have")
    w.game.call, w.game.limit = nil, 0
    same(table.concat(now, ", "), "7 Blood Guard", "the one the player has")
    -- The game tells less: of no rank of the player's, of no Rank Points a rank takes, of nothing it unlocks.
    w.game.total = nil
    same(Words(1, 2), "1 ?, 2 ?", "no rank of the player's")
    w.game.total = 900
    w.env.C_MajorFactions.GetTotalReputationForRenownLevel = nil
    w.env.C_MajorFactions.GetRenownRewardsForLevel = nil
    local first = w.ns.PageTotals.Ranks()[1]
    same(Words(1, 2) .. " " .. first.words .. " " .. tostring(first.icon), "1 reached, 2 ?  nil", "nothing of the ranks")
end

-- Where a season's Rank Points stand; and whether they are all this week lets one have.
do
    local w = New({ game = { limit = 7 } }).ready()
    local function At(total) return table.concat({ w.ns.Game.RankAt(total) }, " ") end
    same(At(0) .. ", " .. At(749) .. ", " .. At(750) .. ", " .. At(8335), "0 0 750, 0 749 750, 1 0 900, 6 1585 1650", "a rank and the way in it")
    same(At(24750) .. ", " .. At(30000), "14 0 0, 14 5250 0", "the highest")
    local AtLimit = w.ns.Game.AtLimit
    same(tostring(AtLimit(8399)) .. " " .. tostring(AtLimit(8400)) .. " " .. tostring(AtLimit(nil)), "false true false", "the week's limit")
    w.game.limit = 0
    same(AtLimit(30000), false, "no limit told")
    w.env.C_MajorFactions.GetTotalReputationForRenownLevel = function() return 0 end
    same(At(100), "", "not told")
end

------------------------------------------------------------------ the history

local WSG, AB, AV = 489, 529, 30

-- One game of Warsong Gulch from its beginning to its end, and what stands in the history of it.
do
    local w = New({ game = Odoba() }).ready()
    w.answer()
    w.pass(5)
    w.travel(WSG)
    same(History(w) .. "|" .. w.sources("today"), "|", "a battleground just entered, nothing come of it yet, is not in the list")
    local entry = Char(w).log[1]
    same(entry.at .. " " .. tostring(entry.till), w.ns.Game.Time() .. " nil", "with when it was entered")
    local STATS = { { 1, "Flag Returns", 1, 2 }, { 2, "Flag Captures", 2, 1 }, { 3, "Nothing", 0, 3 } }
    w.game.score = { blows = 3, deaths = 4, kills = 11, honor = 88, stats = STATS }
    w.pass(60)
    w.kill()
    w.honor(11, 6)
    w.pass(3)
    same(History(w), "Today: Warsong Gulch 11/0, 1 kills, on", "with the first that came it is")
    same(w.days():match("^[^;]+"), "Thursday, December 17 0W 0L 11/0 (1)", "no game won or lost yet")
    w.kill()
    w.honor(9, 6)
    w.pass(600)
    check(entry.blows == nil and entry.stats == nil and not w.asked, "the scoreboard is left alone while the match runs")
    w.matchOver(0, 671)
    same(entry.result .. " " .. entry.games .. " " .. entry.won .. " " .. entry.seconds, "won 1 1 671", "over: won, after 671 seconds")
    same(entry.till, w.ns.Game.Time(), "and when")
    same(entry.blows .. " " .. entry.deaths, "3 4", "its line of the scoreboard")
    same(#entry.stats .. " " .. entry.stats[1][1] .. "=" .. entry.stats[1][2] .. " " .. entry.stats[2][1] .. "=" .. entry.stats[2][2],
        "2 2=2 1=1", "what the battleground counts, in the game's order, where there is any")
    check(not w.asked, "nothing asked for that is there")
    w.honor(40, 7)
    w.points(120, 7)
    w.pass(5)
    same(History(w), "Today: Warsong Gulch 60/120, 2 kills, won", "its reward with it")
    w.travel(1446)
    w.pass(60)
    same(w.sources("today"), "bg:Warsong Gulch 60/120 (1, 1 won)", "the sources have the same")
    -- The same once more, right after it: an entry of its own, and the late reward is the first one's.
    w.travel(WSG)
    w.pass(6)
    w.matchOver(1, 400)
    w.travel(WSG)
    w.pass(10)
    w.honor(15, 7)
    w.points(30, 7)
    w.pass(6)
    same(History(w), "Today: Warsong Gulch 15/30, 0 kills, lost\n"
        .. "Today: Warsong Gulch 60/120, 2 kills, won", "two games, each with its own, the third only just begun")
    same(#Char(w).log, 3, "no more than those")
    local _, found = w.rows("today")
    same(found.honor .. " " .. found.points, "75 150", "and the day's sum")
end

-- The ways a match can end, and what the game may not tell of it.
do
    local function Ends(winner, seconds, change)
        local w = New({ game = Odoba(change) }).ready()
        w.travel(WSG)
        w.pass(100)
        if change and change.asked then w.game.lasted = change.asked end
        w.matchOver(winner, seconds)
        w.pass(5)
        local entry = Char(w).log[1]
        return tostring(entry.result) .. " " .. tostring(entry.won) .. " " .. tostring(entry.seconds), entry
    end
    same((Ends(0, 100)), "won 1 100", "won")
    same((Ends(1, 100)), "lost nil 100", "lost")
    same((Ends(255, 100)), "draw nil 100", "a draw")
    same((Ends(0, 100, { side = 1 })), "lost nil 100", "the other side's win")
    same((Ends(1, 100, { side = 1 })), "won 1 100", "the other side's loss")
    same((Ends("nobody", 100)), "nil nil 100", "no winner told")
    -- Told two ways, it ended as the game's own results screen says; by the event where that is not told.
    for shown, word in pairs({ [1] = "lost", nobody = "won" }) do
        local w = New({ game = Odoba() }).ready()
        w.travel(WSG)
        w.pass(100)
        w.game.over, w.game.winner = true, shown
        w.fire("PVP_MATCH_COMPLETE", 0, 100)
        same(Char(w).log[1].result, word, "the winner by the results screen: " .. shown)
    end
    same((Ends(0, 0, { asked = 840 })), "won 1 840", "its length asked for where the event has none")
    same((Ends(0, 0)), "won 1 nil", "no length told")
    local _, entry = Ends(0, 100)
    check(entry.blows == nil and entry.deaths == nil and entry.stats == nil, "no scoreboard, no words of it")
end

-- The scoreboard that comes late: asked for once, and read as long as the player stays.
do
    local w = New({ game = Odoba() }).ready()
    w.travel(AB)
    w.pass(60)
    w.matchOver(0, 900)
    same(w.asked, 1, "the scoreboard asked for, as nothing of it is there")
    w.pass(5)
    same(w.asked, 3, "and twice more, while he is still there")
    local entry = Char(w).log[1]
    w.scored({ blows = 1, deaths = 2, kills = 5, honor = 10, stats = { { 4, "Bases Assaulted", 3, 1 } } })
    same(entry.blows .. " " .. entry.deaths .. " " .. #entry.stats, "1 2 1", "it comes")
    local lines = #Char(w).raw
    w.scored({ blows = 1, deaths = 2, kills = 5, honor = 10, stats = { { 4, "Bases Assaulted", 3, 1 } } })
    same(#Char(w).raw, lines, "the same again is not noted again")
    w.scored({ blows = 2, deaths = 2, kills = 6, honor = 12, stats = { { 4, "Bases Assaulted", 0, 1 } } })
    same(entry.blows .. " " .. tostring(entry.stats), "2 nil", "the last figures are the ones that count")
    w.travel(1446)
    w.scored({ blows = 9, deaths = 9, kills = 9, honor = 9, stats = {} })
    same(entry.blows, 2, "none once the player is out")
    -- A name the game does not tell is not made up.
    w.travel(AB)
    w.pass(5)
    w.game.score = { blows = 1, deaths = 1, kills = 1, honor = 1, stats = { { 77, "", 4, 1 } } }
    w.matchOver(0, 60)
    same(Char(w).log[2].stats[1][1] .. " " .. tostring(Char(w).names["stat:77"]), "77 nil", "a figure without a name")
end

-- The player's place among all players of a match, by the scoreboard's lines.
do
    local OTHERS = { { 1, 500, 0 }, { 1, 300, 40 }, { 0, 200, 900 }, { 0, 100, 0 }, { 1, 50, 10 } }
    local function Place(w, number)
        local its = Char(w).log[number or 1].place
        return its and ("%s %s of %s"):format(its.damage, tostring(its.healing), its.of) or "none"
    end
    local function Played(damage, healing, change)
        local w = New({ game = Odoba() }).ready()
        w.travel(AB)
        w.pass(60)
        w.game.score = { blows = 1, deaths = 2, kills = 3, honor = 4, damage = damage, healing = healing, others = OTHERS }
        for key, value in pairs(change or {}) do w.game[key] = value end
        w.pass(5)
        same(Place(w), "none", "nothing of it while the match runs")
        w.matchOver(0, 600)
        w.pass(5)
        return w
    end
    same(Place(Played(400, 20)), "2 3 of 6", "second in damage, third in healing, of six")
    same(Place(Played(900, 0)), "1 nil of 6", "first, and no place in healing for who healed nothing")
    same(Place(Played(0, 1000)), "6 1 of 6", "last and first")
    same(Place(Played(300, 40)), "2 2 of 6", "beside one who did as much")
    -- The scoreboard shows one side alone, as it was last looked at: both are asked for, and it is as it was again.
    for _, slow in ipairs({ false, true }) do
        for side = 0, 1 do
            local w = Played(400, 20, { listed = side, slowList = slow })
            same(Place(w) .. ", " .. tostring(w.game.listed), "2 3 of 6, " .. side, "one side listed: " .. side)
            same(w.turned, 2, "turned once, and back")
            w.pass(60)
            same(w.turned, 2, "and left alone from then on")
        end
        local w = Played(400, 20, { listed = 0, slowList = slow, bothBy = -1 })
        same(Place(w) .. ", " .. tostring(w.game.listed), "2 3 of 6, 0", "both by the number the game's own first tab has")
    end
    -- Where that brings no more, no place, and why is noted; it is tried three times and no more, whatever the game tells.
    for _, slow in ipairs({ false, true }) do
        local w = New({ game = Odoba({ slowList = slow }) }).ready()
        w.travel(AB)
        w.pass(60)
        w.game.score = { blows = 1, deaths = 2, kills = 3, honor = 4, damage = 5, healing = 6, others = { OTHERS[3], OTHERS[4] } }
        w.matchOver(0, 600)
        w.pass(3)
        check(not table.concat(Char(w).raw, "\n"):find("no place"), "not noted while it is still tried")
        w.pass(120)
        same(Place(w), "none", "the other side is not there at all")
        same(w.turned, 9, "three times")
        local noted = 0
        for _, line in ipairs(Char(w).raw) do
            if line:find("no place found in bg:529: 3 lines, of side 0 alone", 1, true) then noted = noted + 1 end
        end
        same(noted, 1, "what there was is noted once")
        -- One who leaves before that is asked for nothing any more.
        w.travel(1446)
        w.pass(60)
        w.travel(AB)
        w.pass(60)
        w.turned = 0
        w.game.score = { blows = 1, deaths = 2, kills = 3, honor = 4, damage = 5, healing = 6, others = { OTHERS[3], OTHERS[4] } }
        w.matchOver(0, 600)
        w.pass(1)
        w.travel(1446)
        w.pass(60)
        same(w.turned, 3, "once at its end, and no more as he left")
    end
    local w = Played(400, 20)
    same(tostring(w.turned), "nil", "both sides listed: left alone")
    w = Played(400, 20, { listed = 0, noTurn = true })
    same(Place(w), "none", "one side listed, where the game has no such call")
    w.game.listed = nil
    w.scored(w.game.score)
    same(Place(w), "2 3 of 6", "all listed again")
    w.game.listed = 1
    w.scored(w.game.score)
    same(Place(w), "2 3 of 6", "it stays as one side alone is listed again")
    -- The others go one by one, and their lines with them: the place among all of them stays.
    w.game.listed = nil
    w.game.score.others = { OTHERS[2], OTHERS[4] }
    w.scored(w.game.score)
    same(Place(w), "2 3 of 6", "who leaves does not move the player up")
    -- More lines, or others with as many: the last reading counts.
    w.game.score.others = { OTHERS[1], OTHERS[2], OTHERS[3], OTHERS[4], OTHERS[5], { 1, 450, 30 } }
    w.scored(w.game.score)
    same(Place(w), "3 4 of 7", "one more line than before")
    w.game.score.damage = 480
    w.scored(w.game.score)
    same(Place(w), "2 4 of 7", "the last figures of as many")
    local noted = 0
    for _, line in ipairs(Char(w).raw) do if line:find("place bg:529", 1, true) then noted = noted + 1 end end
    same(noted, 3, "noted once each time it changed")
    -- A line kept back is none to go by.
    w = New({ game = Odoba() }).ready()
    w.travel(AB)
    w.pass(60)
    w.game.score = { blows = 1, deaths = 2, kills = 3, honor = 4, damage = 400, healing = 20,
        others = { OTHERS[1], { 1, w.secret(424242), 5 } } }
    w.matchOver(0, 600)
    w.pass(5)
    same(Place(w) .. " " .. Char(w).log[1].blows, "none 1", "a line kept back: no place, the player's own figures all the same")
end

-- The marks of honor that come with a match.
do
    local function Marks(w, number) return Char(w).log[number or 1].marks end
    local w = New({ game = Odoba({ items = { [20558] = 17 } }) }).ready()
    w.travel(WSG)
    w.pass(60)
    w.marks(6948, 1)
    w.matchOver(0, 600)
    w.pass(1)
    same(Marks(w), nil, "none before any came")
    w.marks(20558, 3)
    same(Marks(w), 3, "three came")
    w.marks(20558, 0)
    same(Marks(w), 3, "and no more")
    w.travel(1446)
    w.pass(30)
    w.marks(20558, 1)
    same(Marks(w), 3, "one more is none of its: it has all a game gives")
    -- The next game, entered with those: its own alone; they may come only outside, or be spent there.
    w.travel(WSG)
    w.pass(60)
    w.matchOver(1, 600)
    w.travel(1446)
    w.pass(5)
    w.marks(20558, 1)
    w.marks(20558, -10)
    same(tostring(Marks(w, 1)) .. " " .. tostring(Marks(w, 2)), "3 1", "the second game's, though some were spent")
    -- One left before the end, and one whose battleground has none.
    w.travel(WSG)
    w.pass(60)
    w.travel(1446)
    w.marks(20558, 2)
    w.pass(5)
    w.travel(2106)
    w.pass(60)
    w.matchOver(0, 600)
    w.marks(20558, 2)
    w.pass(5)
    same(tostring(Marks(w, 3)) .. " " .. tostring(Marks(w, 4)), "nil nil", "none for a game left early, nor where none are known")
    -- The interface loaded anew beside the results.
    w = New({ game = Odoba({ items = { [20559] = 2 } }) }).ready()
    w.travel(AB)
    w.pass(60)
    w.matchOver(0, 600)
    w = w.again({ items = { [20559] = 5 } }, 3)
    w.enter(nil, true)
    w.pass(10)
    same(Marks(w), 3, "those that came as the interface was loaded anew")
end

-- Why a game gave none: Alterac Valley, the week's limit, no room for more honor. Only where it is so.
do
    local function Why(change, where, play)
        local game = Odoba({ limit = 11 })
        for key, value in pairs(change or {}) do game[key] = value end
        local w = New({ game = game }).ready()
        w.travel(where or WSG)
        w.pass(60)
        if play then play(w) else w.matchOver(0, 600) end
        w.pass(10)
        local row = w.list("today")[1]
        local points, honor = w.ns.Totals.Why(row.entry, row.name)
        return tostring(points) .. "/" .. tostring(honor), w
    end
    local LIMIT, FULL = "Weekly maximum reached: no Rank Points", "You were at the honor cap"
    same((Why()), "nil/nil", "nobody knows")
    same((Why(nil, AV)), "Alterac Valley gives no Rank Points/nil", "Alterac Valley")
    same((Why({ total = 8400, limit = 7 })), LIMIT .. "/nil", "at the week's limit")
    same((Why({ total = 8399, limit = 7 })), "nil/nil", "just below it")
    same((Why({ total = 8400, limit = 0 })), "nil/nil", "no limit told")
    same((Why({ honor = 25000 })), "nil/" .. FULL, "no room for honor")
    same((Why({ honor = 25000, total = 8400, limit = 7 })), LIMIT .. "/" .. FULL, "neither")
    same((Why({ honor = 25000, total = 8400, limit = 7 }, AV)), "Alterac Valley gives no Rank Points/" .. FULL, "in Alterac Valley")
    same((Why({ honor = 25000, most = 0 })), "nil/nil", "no such limit of honor")
    -- What came after all, or the match that reached the limit: no such word.
    same((Why({ total = 8300, limit = 7 }, WSG, function(w) w.theEnd(0, 90, 100) end)), "nil/nil", "the match that reached the limit")
    same((Why({ total = 8400, limit = 7 }, WSG, function(w) w.theEnd(0, 90, 25) end)), "nil/nil", "points beyond it all the same")
    same((Why({ total = 8400, limit = 7 }, WSG, function(w) w.travel(1446) end)), "nil/nil", "a game left early")
    local _, w = Why({ total = 8400, limit = 7 })
    w.game.limit = 11
    local row = w.list("today")[1]
    same((w.ns.Totals.Why(row.entry, row.name)), LIMIT, "it stays true of that game when the limit has gone on")
end

-- Left before the end: marked so, with when; also where the player logged out in it and came back
-- elsewhere.
do
    local w = New({ game = Odoba() }).ready()
    w.travel(WSG)
    w.pass(30)
    w.kill()
    w.honor(12, 6)
    w.pass(90)
    local left = w.ns.Game.Time()
    w.travel(1446)
    w.pass(600)
    same(History(w), "Today: Warsong Gulch 12/0, 1 kills, left", "left early")
    local entry = Char(w).log[1]
    same(entry.games .. " " .. tostring(entry.won) .. " " .. entry.till - left, "1 nil 0", "a game not won, left then")
    same(w.days():match("^[^;]+"), "Thursday, December 17 0W 0L 12/0 (1)", "neither won nor lost")
    w.travel(AB)
    w.pass(60)
    local off = w.ns.Game.Time()
    w = w.again({ field = false, map = 1446 }, 3600)
    w.ready()
    same(Char(w).log[2].till, off, "logged out in it: left as the game was")
    same(History(w), "Today: Warsong Gulch 12/0, 1 kills, left", "one left with nothing come of it is not listed")
    same(w.sources("today"), "bg:Warsong Gulch 12/0 (1, 0 won), bg:Arathi Basin 0/0 (1, 0 won)", "though the log has both")
    -- A game left early gives nothing more: what comes just after it was left is the place's.
    w.travel(WSG)
    w.pass(60)
    w.travel(1446)
    w.points(50, nil, "faction")
    w.pass(8)
    same(w.rows("today")["bg:Warsong Gulch"].points, 50, "but what nothing else accounts for")
end

-- The interface loaded anew in a match: the same game still. The game left and entered again in it: the same too.
do
    local w = New({ game = Odoba() }).ready()
    w.travel(WSG)
    w.pass(30)
    w.kill()
    w.honor(12, 6)
    w.pass(10)
    w = w.again()
    w.ready(nil, true)
    w.kill()
    w.honor(8, 6)
    w.pass(5)
    w = w.again(nil, 90)
    w.ready()
    same(History(w), "Today: Warsong Gulch 20/0, 2 kills, on", "one game over two sessions more")
    w.matchOver(0, 700)
    w.honor(50, 7)
    w.pass(5)
    w = w.again()
    w.ready(nil, true)
    same(History(w), "Today: Warsong Gulch 70/0, 2 kills, won", "over, the interface loaded anew beside the results")
    same(#Char(w).log, 1, "no second one for it")
end

-- Four in the morning in the middle of a match: it counts for the day it ended on, everywhere.
do
    local w = New({ game = Odoba({ here = { [8369] = true } }) }).ready()
    w.handIn(8369)
    w.honor(75)
    w.pass(5)
    w.pass(UntilFour(w) - 300)
    w.travel(WSG)
    w.pass(100)
    w.kill()
    w.honor(10, 6)
    w.pass(5)
    same(History(w), "Today: Warsong Gulch 10/0, 1 kills, on\nToday: Invaders of Alterac Valley 75/0, 0 kills",
        "before the day's end")
    w.pass(300)
    same(History(w), "Yesterday: Warsong Gulch 10/0, 1 kills, on\nYesterday: Invaders of Alterac Valley 75/0, 0 kills",
        "after it, the match going on")
    w.matchOver(0, 400)
    w.honor(30, 7)
    w.pass(5)
    same(History(w), "Today: Warsong Gulch 40/0, 1 kills, won\nYesterday: Invaders of Alterac Valley 75/0, 0 kills",
        "ended today: a game of today")
    same(w.line("today"), "bg:Warsong Gulch 40/0", "on the tab Today with all it brought")
end

-- A quest has an entry for each hand-in, at the moment of it; a zone, the arena and loot one for each day.
do
    local w = New({ game = Odoba() }).ready()
    w.answer()
    w.pass(5)
    w.kill()
    w.honor(10, 6)
    w.pass(60)
    w.handIn(8369)
    w.honor(75)
    w.pass(60)
    w.handIn(8369)
    w.honor(75)
    w.pass(60)
    w.kill()
    w.honor(7, 6)
    w.pass(60)
    w.honor(6, 9)
    w.pass(5)
    same(History(w), "Today: Loot 6/0, 0 kills\nToday: Tanaris 17/0, 2 kills\nToday: Invaders of Alterac Valley x2 150/0, 0 kills",
        "the newest first, a zone where its last came, a quest handed in twice as one")
    local rows = w.list("today")
    same(rows[2].at - rows[2].first .. " " .. rows[1].at - rows[1].first, "180 0", "when the first and the last of each came")
    -- The next day, and two days on.
    w.nextDay()
    w.kill()
    w.honor(5, 6)
    w.pass(5)
    same(w.days(), "Friday, December 18 0W 0L 5/0 (1); Thursday, December 17 0W 0L 173/0 (3); Before December 17 0W 0L 3145/5350 (7)",
        "a group for each day with its sums")
end

-- The same quest handed in several times in a row is one row of the list; whatever stands between two of them parts them.
do
    local w = New({ game = Odoba() }).ready()
    w.answer()
    w.pass(5)
    local function Turn(id, honor, points)
        w.handIn(id)
        w.honor(honor)
        if points then w.points(points) end
        w.pass(60)
    end
    -- A day's rows, the newest first: the name's first word, how often, what it gave. ago: so many days.
    local function Rows(ago)
        local words = {}
        for _, day in ipairs(w.ns.PageTotals.History()) do
            if day.day == w.ns.Game.DayOf(w.ns.Game.Time()) - (ago or 0) then
                for i, row in ipairs(day.rows) do
                    words[i] = ("%s %dx %d/%d"):format(row.name:match("%a+"), row.times or 0, row.honor, row.points)
                end
            end
        end
        return table.concat(words, ", ")
    end
    Turn(8369, 75)
    same(Rows(), "Invaders 1x 75/0", "one alone")
    Turn(8369, 75)
    Turn(8369, 75)
    same(Rows(), "Invaders 3x 225/0", "three in a row")
    same(#Char(w).log .. " " .. Char(w).log[1].honor, "3 75", "in the log each stays an entry of its own")
    Turn(8367, 500)
    same(Rows(), "For 1x 500/0, Invaders 3x 225/0", "another quest")
    Turn(8369, 75)
    same(Rows(), "Invaders 1x 75/0, For 1x 500/0, Invaders 3x 225/0", "and the first again: a row of its own")
    Turn(98891, 50)
    Turn(98893, 100)
    same(Rows(), "Conflict 2x 150/0, Invaders 1x 75/0, For 1x 500/0, Invaders 3x 225/0", "two of one name")
    Turn(96912, 300, 500)
    Turn(96913, 300, 500)
    Turn(96913, 300, 250)
    same(Rows():sub(1, 37), "Field 2x 600/750, Field 1x 300/500, C", "the weeks of a series stand each for itself; Rank Points add up")
    -- A battleground between two: with nothing come of it, it is not in the list and parts nothing.
    w.travel(AB)
    w.pass(60)
    w.travel(1446)
    w.pass(90)
    Turn(96913, 300, 250)
    same(Rows():sub(1, 38), "Field 3x 900/1000, Field 1x 300/500, C", "a battleground entered and left")
    w.travel(AB)
    w.pass(60)
    w.kill()
    w.honor(4, 6)
    w.pass(5)
    w.travel(1446)
    w.pass(90)
    Turn(96913, 300, 250)
    same(Rows():sub(1, 52), "Field 1x 300/250, Arathi 0x 4/0, Field 3x 900/1000, ", "one with a kill parts them")
    -- A zone's row stands where its last came: it parts two, and no more once it has moved on.
    w.kill()
    w.honor(9, 6)
    w.pass(60)
    Turn(96913, 300, 250)
    same(Rows():sub(1, 52), "Field 1x 300/250, Tanaris 0x 9/0, Field 1x 300/250, ", "a kill between")
    w.kill()
    w.honor(8, 6)
    w.pass(60)
    same(Rows():sub(1, 51), "Tanaris 0x 17/0, Field 2x 600/500, Arathi 0x 4/0, F", "the next one is no longer between")
    local day = w.ns.PageTotals.History()[1]
    same(day.honor .. "/" .. day.points, "2771/2000", "the day's sums have all")
    -- A night between.
    w.nextDay()
    Turn(96913, 300, 250)
    Turn(96913, 300, 250)
    same(Rows() .. " | " .. Rows(1):sub(1, 51), "Field 2x 600/500 | Tanaris 0x 17/0, Field 2x 600/500, Arathi 0x 4/0, F",
        "each day has its own")
end

-- Only quests: not two games of one battleground in a row, nor a quest beside something else of its name.
do
    local w = New({ game = Odoba() }).ready()
    for _, key in ipairs({ "bg:489", "bg:489", "other:unknown", "quest:0", "other:unknown", "quest:0", "quest:0", "bg:489" }) do
        local entry = w.ns.History.New(key)
        w.ns.History.Add(entry, "honor", 10)
        if key == "quest:0" then entry.times = 1 end
        w.pass(60)
    end
    Char(w).names["bg:489"] = "Unknown"
    local words = {}
    for i, row in ipairs(w.ns.PageTotals.History()[1].rows) do words[i] = row.kind .. " " .. row.honor end
    same(table.concat(words, ", "), "bg 10, quest 20, other 20, quest 10, bg 10, bg 10",
        "quests alone are put together in a row; the rest of a day by name, at its last")
end

-- A zone the game had no map of for a moment is the same row of the day still; a battleground and a zone of one name are not.
do
    local w = New({ game = Odoba() }).ready()
    w.kill()
    w.honor(10, 6)
    w.pass(5)
    local map = w.game.map
    w.game.map, w.game.zone = nil, "Tanaris"
    w.kill()
    w.honor(7, 6)
    w.pass(5)
    w.game.map, w.game.zone = map, nil
    same(History(w), "Today: Tanaris 17/0, 2 kills", "one row for the zone")
    local names = Char(w).names
    names["inst:30"], names["zone:9"] = "Alterac Valley", "Alterac Valley"
    w.ns.History.New("inst:30")
    w.ns.History.Daily("zone:9", w.ns.Game.Time())
    same(#Char(w).log, 3, "an instance and a zone of one name have an entry each")
end

-- A day's row made while a quest of the day before was still held: no second one for it. And what came before the row's
-- last is still of it.
do
    local w = New({ game = Odoba() }).ready()
    local now = w.ns.Game.Time()
    w.ns.History.New("quest:8369", now)
    w.pass(UntilFour(w) + 60)
    now = w.ns.Game.Time()
    local row = w.ns.History.Daily("zone:1446", now)
    w.ns.History.New("quest:8369", now - 120)
    same(Char(w).log[3].day, row.day - 1, "handed in before the day's end: yesterday's")
    w.ns.History.Daily("zone:1446", now + 5)
    same(#Char(w).log .. " " .. row.till - now, "3 5", "the zone's row found beyond it, its last moment kept")
    w.ns.History.Daily("zone:1446", now + 2)
    same(row.till - now, 5, "what is told late does not set it back")
end

-- What the last evenings found. Honor spent to nothing just after the interface was loaded anew, then told by the chat alone.
do
    local w = New({ game = Odoba({ honor = 64, here = { [8369] = true } }) }).ready()
    w = w.again()
    w.enter(nil, true)
    w.pass(2)
    w.honor(-64)
    w.pass(60)
    w.handIn(8369)
    w.honor(75, nil, nil, "silent")
    w.pass(10)
    same(w.line("today"), "quest:Invaders of Alterac Valley 75/0", "all of the next gain is there")
end
-- A kill's honor found just before a quest is handed in that gives less: it stays the kill's.
do
    local w = New({ game = Odoba({ here = { [8369] = true } }) }).ready()
    w.kill()
    w.honor(95, nil, nil, "silent")
    w.fire("CHAT_MSG_COMBAT_HONOR_GAIN", "95")
    w.pass(3.5)
    w.handIn(8369)
    w.honor(75, nil, nil, "silent")
    w.pass(10)
    same(w.line("today"), "world:Tanaris 95/0, quest:Invaders of Alterac Valley 75/0", "the kill's and the quest's")
end

-- The scoreboard's other sides: kept back still at the end, half told, told without an event, two counts of one place.
do
    local w = New({ game = Odoba() }).ready()
    w.travel(WSG)
    w.pass(60)
    w.game.score = { blows = w.secret(31337), deaths = 2, kills = 3, honor = 4, stats = {} }
    w.matchOver(0, 60)
    local entry = Char(w).log[1]
    same(tostring(entry.blows) .. " " .. tostring(entry.deaths) .. " " .. w.asked, "nil nil 1", "still kept back: asked for")
    w.game.score = { blows = 5, deaths = w.secret(31337), kills = 3, honor = 4, stats = {} }
    w.pass(4)
    same(tostring(entry.blows) .. " " .. tostring(entry.deaths), "nil nil", "half of it is nothing")
    w.game.score = { blows = 5, deaths = 2, kills = 3, honor = 4, stats = { { 9, "Second", 1, 1 }, { 8, "First", 1, 1 },
        { 7, "Kept back", w.secret(31337), 0 }, { nil, "No number", 4, 0 }, { 6, "Placeless", 2 } } }
    w.fire("PLAYER_PVP_KILLS_CHANGED")
    w.pass(4)
    same(entry.blows .. " " .. entry.deaths, "5 2", "read at the next look, no event telling of it")
    local words = {}
    for i, stat in ipairs(entry.stats) do words[i] = stat[1] .. "=" .. stat[2] end
    same(table.concat(words, " "), "6=2 8=1 9=1", "by the place the game gives each, then by number; none that is not told")
    local noted = 0
    for _, line in ipairs(Char(w).raw) do
        if line:find("score bg:489: 5 killing blows, 2 deaths, 3 kills, 4 honor, 6=2 8=1 9=1", 1, true) then noted = noted + 1 end
    end
    w.pass(4)
    same(noted, 1, "noted once")
end

-- The game tells of the battleground only after the loading screen: still one game, and not one for each kill.
do
    local w = New({ game = Odoba() }).ready()
    w.fire("PLAYER_ENTERING_WORLD", false, false)
    w.game.field, w.game.map = WSG, nil
    for _ = 1, 3 do
        w.kill()
        w.honor(10, 6)
        w.pass(5)
    end
    w.matchOver(0, 300)
    w.honor(40, 7)
    w.pass(5)
    w.travel(1446)
    w.pass(5)
    same(History(w), "Today: Warsong Gulch 70/0, 3 kills, won", "one game")
end

-- One quest handed in twice at once: each hand-in has its own gift. Two at the same moment: the later one first.
do
    local twice = { name = "Twice", honor = 40, points = 30 }
    local w = New({ game = Odoba({ quests = { [5] = twice }, finished = {}, here = { [5] = true } }) }).ready()
    w.handIn(5)
    w.pass(0.5)
    w.handIn(5)
    w.honor(40)
    w.honor(40)
    w.pass(1)
    w.points(30)
    w.points(30)
    w.pass(8)
    local log = Char(w).log
    same(#log .. ": " .. log[1].honor .. "/" .. log[1].points .. ", " .. log[2].honor .. "/" .. log[2].points, "2: 40/30, 40/30", "each its own")
    same(History(w), "Today: Twice x2 80/60, 0 kills", "in one row")
    for _, key in ipairs({ "quest:8367", "quest:8369" }) do w.ns.History.New(key, log[2].at).times = 1 end
    local rows = w.list("today")
    same(rows[1].number .. " " .. rows[2].number, "4 3", "of one moment the later first")
end

-- The honor on hand as nothing just after the interface was loaded anew is a figure still to come, whatever the event says.
for _, change in ipairs({ 0, false }) do
    local w = New({ game = Odoba({ honor = 900 }) }).ready()
    w = w.again(nil, 3)
    w.game.honor = 0
    w.enter(nil, true)
    w.pass(1)
    w.fire("CURRENCY_DISPLAY_UPDATE", 1792, 0, change or nil)
    w.pass(1)
    w.game.honor = 900
    w.pass(30)
    same(History(w), "", "no gain, change " .. tostring(change))
end
-- Spent to nothing later on, the event without a word of how much: all of the next gain is there.
do
    local w = New({ game = Odoba({ honor = 64, here = { [8369] = true } }) }).ready()
    w.game.honor = 0
    w.fire("CURRENCY_DISPLAY_UPDATE", 1792, 0)
    w.pass(60)
    w.handIn(8369)
    w.honor(75, nil, nil, "silent")
    w.pass(10)
    same(w.line("today"), "quest:Invaders of Alterac Valley 75/0", "spent is spent")
end

------------------------------------------------------------------ from version 0.4.0

local OLD = dofile("tests/older.lua")("0.4.0")

-- The same play with that version and an update after it, and with this one from the start: one history. more(w): what is
-- done once the update is in.
local function Both(play, what, change, more)
    local told = {}
    for i, build in ipairs(OLD and { OLD, addonDir } or { addonDir }) do
        local game = Odoba({ total = 8335, limit = 11, finished = {}, here = { [96918] = true, [96917] = true, [8369] = true } })
        for key, value in pairs(change or {}) do game[key] = value end
        local w = World(build, { game = game }).load().ready()
        play(w)
        w.pass(90)
        w = w.again(nil, 3, addonDir)
        w.enter(nil, true)
        w.pass(1)
        w.answer()
        w.pass(29)
        if more then
            more(w)
            w.pass(30)
        end
        local _, found = w.rows("all")
        told[i] = History(w) .. "\nbefore " .. tostring(found.before) .. ", in all " .. found.points .. ", season "
            .. tostring(Char(w).season.base) .. ", " .. tostring(Char(w).mended)
    end
    same(told[1], told[#told], what)
    return told[#told]
end
local function Play(w, where, winner, honor, points)
    w.travel(where)
    w.pass(60)
    w.theEnd(winner, honor, points)
    w.pass(20)
    w.travel(1446)
    w.pass(90)
end
same(Both(function(w)
    Play(w, AB, 1, 90, 25)
    Play(w, WSG, 0, 270, 100)
    Play(w, AB, 0, 800, 150)
end, "a rank gained by a match, a game after it"), "Today: Arathi Basin 800/150, 0 kills, won\n"
    .. "Today: Warsong Gulch 270/100, 0 kills, won\nToday: Arathi Basin 90/25, 0 kills, lost\n"
    .. "before 8335, in all 8610, season nil, true", "with all that came")
Both(function(w) Play(w, WSG, 0, 270, 100) end, "just then")
Both(function(w)
    w.handIn(96918)
    w.honor(300, 3)
    w.points(750, nil, "faction")
    w.pass(90)
    Play(w, AB, 1, 90, 25)
end, "a rank gained by a quest", { total = 7900 })
Both(function(w)
    Play(w, AB, 0, 800, 100)
    Play(w, AV, 0, 700, 0)
    w.handIn(96918)
    w.honor(300, 3)
    w.points(750, nil, "faction")
    w.pass(90)
    w.handIn(96917)
    w.honor(300, 3)
    w.points(750, nil, "faction")
    w.pass(90)
    Play(w, WSG, 0, 270, 100)
end, "two ranks in one evening, by a match and by a quest")
Both(function(w)
    Play(w, AB, 0, 800, 100)
    for _ = 1, 12 do Play(w, AB, 0, 800, 150) end
    Play(w, WSG, 1, 90, 25)
end, "two ranks by matches, many games between")
Both(function(w)
    Play(w, WSG, 0, 270, 100)
end, "more play once it is put right", nil, function(w)
    for _ = 1, 12 do Play(w, AB, 0, 800, 150) end
end)
Both(function(w)
    w.travel(WSG)
    w.pass(60)
    w.travel(1446)
    w.pass(90)
    w.kill()
    w.honor(9, 6)
end, "a game left before its end")

-- Where the leap was too great to be recorded (a rank of 2,100 by a quest of 500): the quest has what it gives, whether or not
-- the game knows of it as the log is opened, and one before it that had its own is not counted again.
for _, known in ipairs({ true, false }) do
    Both(function(w)
        w.handIn(96913)
        w.honor(300, 3)
        w.points(500, nil, "faction")
        w.pass(90)
        Play(w, AV, 0, 700, 0)
        w.handIn(7)
        w.honor(300, 3)
        w.points(500, nil, "faction")
        w.pass(90)
        if not known then w.game.here[7] = nil end
    end, "a rank too great, by a quest" .. (known and "" or " the game has to ask for"), { total = 13300, limit = 14,
        quests = { [96913] = QUESTS[96913], [7] = { name = "A Deed", honor = 300, points = 500 } }, here = { [96913] = true, [7] = true } })
end

-- What a match gives is still to come as the new version begins: what an earlier one brought a rank with is not put there.
if OLD then
    local w = World(OLD, { game = { total = 8335, limit = 11 } }).load().ready()
    Play(w, WSG, 0, 270, 100)
    w.travel(AB)
    w.pass(60)
    w.theEnd(0, 300, 0)
    w = w.again(nil, 3, addonDir)
    w.enter(nil, true)
    w.pass(10)
    w.points(150, nil, "faction")
    w.pass(10)
    same(w.sources("all"), "bg:Arathi Basin 300/150 (1, 1 won), bg:Warsong Gulch 270/100 (1, 1 won), earlier 0/8335", "each its own")
end

-- Two ranks whose leaps went to one zone's row, a game before them: the game keeps what it gave.
Both(function(w)
    Play(w, AB, 0, 300, 150)
    for id = 1, 2 do
        w.walk(1446)
        w.handIn(id)
        w.honor(50, 3)
        w.points(700, nil, "faction")
        w.pass(90)
    end
end, "two ranks in the world", { total = 400, limit = 14, here = { [1] = true, [2] = true },
    quests = { { name = "First", honor = 50, points = 700 }, { name = "Second", honor = 50, points = 700 } } })

-- A day of that version began at nine, with the game's; an entry between four and nine goes to the day it was played on.
if OLD then
    local w = World(OLD, { game = Odoba() }).load().ready()
    w.pass(10 * 3600)            -- six in the morning
    w.handIn(8369)
    w.honor(75)
    w.pass(60)
    w = w.again(nil, 3, addonDir)
    w.enter(nil, true)
    w.pass(10)
    same(w.days():match("^[^;]+"), "Friday, December 18 0W 0L 75/0 (1)", "in the new day")
    local day = w.ns.Game.DayOf(w.ns.Game.Time())
    same(Char(w).log[1].day, day, "by its own number")
    -- Once alone: a season that really ends later is not taken back, nor what is there touched again.
    w = w.again({ total = 0, season = 2 }, 4000)
    w.ready()
    w = w.again(nil, 3)
    w.ready(nil, true)
    same(Char(w).season.number .. " " .. Char(w).season.was, "2 5350", "once and no more")
end

-- The rank not told as the log is opened: put right as soon as it is.
if OLD then
    local w = World(OLD, { game = { total = 8335, limit = 11 } }).load().ready()
    Play(w, WSG, 0, 270, 100)
    local total = w.game.total
    w = w.again(nil, 3, addonDir)
    local Total = w.env.C_MajorFactions.GetTotalReputationForRenownLevel
    w.env.C_MajorFactions.GetTotalReputationForRenownLevel = function() return 0 end
    w.enter(nil, true)
    same(tostring(Char(w).mended), "nil", "nothing done without the ranks")
    w.pass(2)
    w.env.C_MajorFactions.GetTotalReputationForRenownLevel = Total
    w.pass(10)
    same(tostring(Char(w).mended) .. " " .. w.line("today") .. " " .. select(2, w.rows("all")).points, "true bg:Warsong Gulch 270/100 " .. total,
        "then it is")
end

-- A log as that version left one: a Warsong Gulch won at the rank's end without its points, games of Arathi Basin after it,
-- and a season that began a minute later.
if OLD then
    local w = World(OLD, { game = { total = 8335, limit = 11 } }).load().ready()
    Play(w, WSG, 1, 3, 25)
    w.game.total = 8360
    Play(w, WSG, 0, 582, 100)
    same(tostring(Char(w).log[2].points) .. " " .. tostring(Char(w).season ~= nil), "nil true", "the fault, as that version has it")
    Play(w, AB, 0, 1001, 150)
    Play(w, AB, 1, 354, 35)
    w = w.again(nil, 3, addonDir)
    w.enter(nil, true)
    w.pass(10)
    same(w.sources("all"), "bg:Arathi Basin 1355/185 (2, 1 won), bg:Warsong Gulch 585/125 (2, 1 won), earlier 0/8335", "put right")
    same(select(2, w.rows("all")).points, w.game.total, "the sum is the season's again")
end

------------------------------------------------------------------ final scores, and the most in one game

-- Read out of what stood at the top of the screen as a match ended: the player's side's first. The lines are those of his own
-- games; where they do not say how the match ended, or something else, there is none.
do
    local Final = New().ns.Game.FinalScore
    local function Said(words, side, result)
        local score = Final(words, side, result)
        return score and score[1] .. "-" .. score[2] or "none"
    end
    for _, its in ipairs({
        { "1640 (14); 1891 (0) 3/3; 1892 (0) 0/3", 0, "lost", "0-3" }, { "1640 (14); 1891 (0) 0/3; 1892 (0) 3/3", 0, "won", "3-0" },
        { "1640 (14); 1891 (0) 2/3; 1892 (0) 3/3", 0, "won", "3-2" }, { "1640 (14); 1891 (0) 2/3; 1892 (0) 3/3", 1, "lost", "2-3" },
        { "1645 (14); 7467 (3) 2000 of 2000, 160 of 2000", 0, "lost", "160-2000" },
        { "1645 (14); 7467 (3) 1780 of 2000, 2000 of 2000", 0, "won", "2000-1780" },
        { "1645 (14); 7467 (3) 1780 of 2000, 2000 of 2000", 1, "lost", "1780-2000" },
        { "1640 (14); 1891 (0) 1/3; 1892 (0) 1/3", 0, "draw", "1-1" },
        { "1640 (14); 1891 (0) 1/3; 1892 (0) 1/3", 0, "won", "none" }, { "1640 (14); 1891 (0) 2/3; 1892 (0) 3/3", 0, "lost", "none" },
        { "1645 (14); 7467 (3) 1780 of 2000, 2000 of 2000", nil, "won", "none" }, { "1640 (14); 1891 (0) 2/3; 1892 (0) 3/3", 2, "won", "none" },
        { "1640 (14); 1891 (0) 2/3", 0, "won", "none" }, { "1 (0) 1/3; 2 (0) 2/3; 3 (0) 3/3", 0, "won", "none" },
        { "1 (14); 2 (0) Reinforcements: 500; 3 (0) Reinforcements: 0", 0, "won", "none" }, { "", 0, "won", "none" },
        { "1640 (14); 1891 (0) 2/3; 1892 (0) 3/3", 0, nil, "none" } }) do
        same(Said(its[1], its[2], its[3]), its[4], ("%s, side %s, %s"):format(its[1], tostring(its[2]), tostring(its[3])))
    end
end

-- Kept with the game as its match ends, for either side; none for one that was left, nor where nothing was said.
do
    for _, side in ipairs({ 0, 1 }) do
        local bars = { leftBarValue = 670, leftBarMax = 2000, rightBarValue = 2000, rightBarMax = 2000 }
        local w = New({ game = { side = side, widgets = { { 7, 3, bars } } } })
        w.ready()
        w.travel(529)
        w.pass(60)
        w.matchOver(0)
        w.pass(5)
        w.travel(1446)
        w.pass(5)
        local entry = Char(w).log[1]
        same(entry.result .. " " .. table.concat(entry.score or {}, "-"), side == 0 and "won 2000-670" or "lost 670-2000", "for side " .. side)
        w.travel(529)
        w.pass(60)
        w.kill()
        w.travel(1446)
        w.pass(5)
        same(Char(w).log[2].result .. " " .. tostring(Char(w).log[2].score), "left nil", "none for one that was left")
        w.game.widgets = {}
        w.travel(529)
        w.pass(60)
        w.matchOver(0)
        w.pass(5)
        same(Char(w).log[3].result .. " " .. tostring(Char(w).log[3].score), (side == 0 and "won" or "lost") .. " nil", "nor where nothing is said")
    end
end

-- The scores of the games from before there were any kept, out of the lines the log has: once, each with its own game.
do
    local w = New({ game = { total = 0 } })
    local char, at = Char(w), w.server - 9000
    local function Game(key, ended, result, score)
        char.log[#char.log + 1] = { key = key, at = ended - 600, till = ended, day = 1, games = 1, result = result, honor = 1, score = score }
    end
    local function Told(key, ended, side, top, between)
        char.raw[#char.raw + 1] = ("%d match over %s: winner 0, own side %s, 600 seconds; asked: winner 0, 600 seconds"):format(ended, key, side)
        if between then char.raw[#char.raw + 1] = ended .. " " .. between end
        if top then char.raw[#char.raw + 1] = ended .. " top of the screen: " .. top end
    end
    local flags, bases = "1640 (14); 1891 (0) 1/3; 1892 (0) 3/3", "1645 (14); 7467 (3) 400 of 2000, 2000 of 2000"
    Game("bg:489", at, "won")
    Told("bg:489", at, 0, flags)
    Game("bg:529", at + 1000, "won")
    Told("bg:529", at + 1001, 0, bases)
    Game("bg:529", at + 2000, "lost")
    Told("bg:529", at + 2000, 0, bases)                                       -- its figures say it was won
    Game("bg:489", at + 3000, "won", { 9, 8 })
    Told("bg:489", at + 3000, 0, flags)                                       -- it has one already
    Game("bg:489", at + 4000, "won")
    Told("bg:489", at + 4010, 0, flags)                                       -- another one's end
    Game("bg:489", at + 5000, "won")
    Told("bg:489", at + 5000, "nil", flags)                                   -- nobody told the side
    Game("bg:489", at + 6000, "won")
    Told("bg:489", at + 6000, 0, flags, "score bg:489: 1 killing blows")      -- not the line after the match's end
    Game("bg:489", at + 7000, "lost")
    Told("bg:489", at + 7000, 1, flags)
    char.log[#char.log + 1] = { key = "bg:489", at = at + 7000, till = at + 7000, day = 1, honor = 1 }
    local function Scores()
        local words = {}
        for i, entry in ipairs(char.log) do words[i] = entry.score and table.concat(entry.score, "-") or "." end
        return table.concat(words, " ")
    end
    w.ready()
    same(Scores(), "3-1 2000-400 . 9-8 . . . 1-3 .", "each game with the line of its own end")
    char.log[1].score = nil
    w = w.again().ready()
    char = Char(w)
    same(tostring(char.scored) .. " " .. Scores(), "true . 2000-400 . 9-8 . . . 1-3 .", "not a second time")
end

-- The most there was in one game and the most won in a row, of all and of one battleground, and what a game had more of than
-- all before it: as one would count them by hand, over logs made by chance.
do
    local w = New().ready()
    local char, Totals = Char(w), w.ns.Totals
    for key, name in pairs({ ["bg:489"] = "Warsong Gulch", ["bg:2996"] = "Warsong Gulch", ["bg:529"] = "Arathi Basin" }) do
        char.names[key] = name
    end
    char.names["zone:1446"] = "Tanaris"
    math.randomseed(20261219)
    local function One(list) return list[math.random(#list)] end
    local wrong, rows, beaten = {}, 0, 0
    for round = 1, 300 do
        for i = #char.log, 1, -1 do char.log[i] = nil end
        for i = 1, math.random(0, 14) do
            local key = One({ "bg:489", "bg:489", "bg:529", "bg:2996", "zone:1446", "quest:1" })
            local game = key:find("^bg") and true or nil
            char.log[i] = { key = key, at = i, till = i, day = 1, games = game and 1,
                result = game and One({ "won", "won", "lost", "draw", "left" }) or nil,
                kills = One({ 0, 1, 2, 3, false }) or nil, blows = One({ 0, 1, 2, false }) or nil, honor = One({ 0, 10, 20, 30, false }) or nil }
        end
        for _, name in ipairs({ "bg:489", "bg:529", "bg:30", false }) do
            local most, row, best = { kills = nil }, 0, 0
            for i, entry in ipairs(char.log) do
                if entry.games and (not name or entry.key == name or entry.key == "bg:2996" and name == "bg:489") then
                    row = entry.result == "won" and row + 1 or 0
                    best = math.max(best, row)
                    if entry.result ~= "left" then
                        for _, field in ipairs({ "kills", "blows", "honor" }) do
                            local its = entry[field] or 0
                            if its > 0 and (not most[field] or its > char.log[most[field]][field]) then most[field] = i end
                        end
                    end
                end
            end
            local told = w.ns.PageTotals.Records(name or nil)
            rows = math.max(rows, best)
            for _, field in ipairs({ "kills", "blows", "honor" }) do
                if told[field] ~= most[field] then wrong[#wrong + 1] = ("round %d, %s, %s: %s, not %s"):format(round, tostring(name), field,
                    tostring(told[field]), tostring(most[field])) end
            end
            if told.row ~= best then wrong[#wrong + 1] = ("round %d, %s: %d in a row, not %d"):format(round, tostring(name), told.row, best) end
        end
        for number, entry in ipairs(char.log) do
            if entry.games then
                local told = Totals.Beaten(number)
                for _, field in ipairs({ "kills", "blows", "honor" }) do
                    local many, more = 0, true
                    for i = 1, number - 1 do
                        local its = char.log[i]
                        if its.games and its.result ~= "left" and (field ~= "blows" or its.blows) then
                            many, more = many + 1, more and (its[field] or 0) < (entry[field] or 0)
                        end
                    end
                    local want = many >= 5 and more and (entry[field] or 0) > 0 and entry[field] or nil
                    beaten = beaten + (want and 1 or 0)
                    if told[field] ~= want then wrong[#wrong + 1] = ("round %d, game %d, %s: %s, not %s"):format(round, number, field,
                        tostring(told[field]), tostring(want)) end
                end
            end
        end
    end
    same(table.concat(wrong, "; ", 1, math.min(3, #wrong)), "", "as counted by hand, " .. #wrong .. " not")
    check(rows >= 4 and beaten > 20, ("enough of them: %d in a row, %d beaten"):format(rows, beaten))
end

-- The week's Call to Arms, by the battlegrounds' keys.
do
    for number, want in pairs({ [1] = "bg:30", [2] = "bg:489", [3] = "bg:529", [1157] = "bg:2997", [5] = "" }) do
        local keys = {}
        for key in pairs(New({ game = { call = number } }).ns.Game.CallToArms()) do keys[#keys + 1] = key end
        table.sort(keys)
        same(table.concat(keys, " "), want, "called as the game numbers it, " .. number)
    end
    local w = New({ game = { call = 2 } })
    for _, its in ipairs({ { isHoliday = 1, battlegroundID = 2 }, { isHoliday = true }, { isHoliday = true, battlegroundID = "2" }, 7 }) do
        w.env.C_PvP.GetBattlegroundInfo = function() return its end
        same(tostring(next(w.ns.Game.CallToArms())), "nil", "what is not told so is none")
    end
end

------------------------------------------------------------------ what is kept, and what the game keeps back

-- The last fifteen hundred lines of what the game told.
do
    local w = New().ready()
    for i = 1, 800 do
        w.honor(1, 6)
        if i % 20 == 0 then w.pass(5) end
    end
    w.pass(5)
    same(#Char(w).raw, 1500, "no more than fifteen hundred lines")
    same(w.rows("today")["world:Tanaris"].honor, 800, "and every gain counted")
end

-- Values the game keeps from addons are neither compared nor kept.
do
    local w = New().ready()
    w.fire("CHAT_MSG_COMBAT_HONOR_GAIN", w.secret("a secret 99"))
    w.fire("CURRENCY_DISPLAY_UPDATE", w.secret(31792), 5, 5, 6)
    w.fire("CURRENCY_DISPLAY_UPDATE", 1792, w.secret(777777), w.secret(888888), w.secret(999999))
    w.pass(5)
    same(w.line("today"), "", "no gain from what is kept back")
    check(not table.concat(Char(w).raw, " "):find("777777", 1, true), "nothing of it written down")
    w.game.kills = w.secret(99813)
    w.fire("PLAYER_PVP_KILLS_CHANGED", "player")
    w.pass(5)
    same(w.line("today"), "", "nor a count kept back")
end

-- A game that tells nothing at all: no error, an empty log.
do
    local w = New({ bare = true }).ready()
    w.fire("CURRENCY_DISPLAY_UPDATE", 1792, 10, 10, 6)
    w.fire("UPDATE_FACTION")
    w.fire("QUEST_TURNED_IN", 8367, 0, 0)
    w.fire("PVP_MATCH_COMPLETE", 0, 10)
    w.fire("PLAYER_PVP_KILLS_CHANGED", "player")
    w.pass(10)
    local _, found = w.rows("all")
    same(found.honor, 10, "the one gain it told of")
    same(select(2, w.list("today")).honor, 10, "the day by the clock")
    same(#w.ns.PageTotals.Ranks() .. " " .. tostring(w.ns.PageTotals.Ranks()[1].left), "14 nil", "nothing of the ranks")
end

-- A saved table that is none, or has parts that are none, is made whole.
do
    local w = World(addonDir, { saved = "broken" }).load().ready()
    same(type(Char(w).log), "table", "made new")
    w = World(addonDir, { saved = { log = 5, names = 5, folded = 5, tab = "week", since = 100 } }).load().ready()
    same(type(Char(w).log) .. " " .. Char(w).since .. " " .. tostring(Char(w).tab), "table 100 nil",
        "its sound parts kept; the page it was left on not, it opens on Summary")
    same(type(Char(w).names) .. " " .. tostring(Char(w).folded), "table nil", "the others made new, what is no more taken out")
end

------------------------------------------------------------------ what breaking it on purpose showed untested

-- A gain is held its own three seconds, however long ago the look at it was called for: a hand-in told after the gain is
-- still in time for it.
for _, how in ipairs({ "currency", "faction" }) do
    local w = New({ game = Odoba({ finished = {}, here = { [96915] = true } }) }).ready()
    w.honor(5, 6)
    w.pass(2)
    w.points(750, nil, how)
    w.honor(300)
    w.pass(2)
    w.handIn(96915)
    w.pass(10)
    same(w.line("today"), "quest:Field of Honor: Week 4 300/750, world:Tanaris 5/0", "told by the " .. how .. ", then handed in")
end

-- A quest that gives more at once than any match, told by nothing but its hand-in.
do
    local w = New({ game = { quests = { [1] = { name = "A Great Deed", honor = 1900 } }, here = { [1] = true } } }).ready()
    w.handIn(1)
    w.honor(1900, nil, nil, "silent")
    w.pass(10)
    same(w.line("today"), "quest:A Great Deed 1900/0", "a great gift is no late figure")
end

-- It looks only when something happened.
do
    local w = New({ game = { total = false } }).ready()
    -- Twenty seconds after logging in it is looked at once more what he is listed for in the game's group finder (Queue.lua),
    -- half a minute after it whether there is a newer version (NewVersion.lua).
    same(#w.timers, 2, "these two alone are left to do once settled, no rank told")
    w.pass(40)
    same(#w.timers, 0, "then nothing is")
    w.honor(5, 6)
    w.pass(10)
    same(#w.timers, 0, "nor after a gain")
    w = New({ game = Odoba({ here = { [96912] = true } }) }).ready()
    w.pass(40)
    same(#w.timers, 0, "nor with a rank")
end

-- The honor on hand told as none for a moment, or not at all, and then as it is.
do
    local w = New().ready()
    for _, none in ipairs({ 0, false }) do
        w.game.honor = none
        w.kill()
        w.pass(5)
        w.game.honor = 1200
        w.kill()
        w.pass(5)
    end
    local row = w.rows("today")["world:Tanaris"]
    same(row.kills .. " " .. row.honor, "4 0", "no gain when it is back")
end

-- A match's end told outside of any battleground; and one whose winner the game keeps back.
do
    local w = New().ready()
    w.matchOver(0)
    w.pass(5)
    same(w.rows("today")["world:Tanaris"], nil, "no game in the open world")
    w.travel(489)
    w.pass(10)
    w.matchOver(w.secret(54321))
    w.pass(5)
    local row = w.rows("today")["bg:Warsong Gulch"]
    same(row.games .. " " .. row.won, "1 0", "a game, its winner not known")
    check(not table.concat(Char(w).raw, " "):find("54321", 1, true), "nor written down")
    -- In a battleground by the game's word though no arrival there was told.
    w = New().ready()
    w.game.field, w.game.map = 529, nil
    w.matchOver(0)
    w.matchOver(0)
    same(w.rows("today")["bg:Arathi Basin"].games, 1, "a game all the same, once")
end

-- Other currencies are none of this log's business; the rank kept as one is a sign of Rank Points.
do
    local w = New().ready()
    w.fire("CURRENCY_DISPLAY_UPDATE", 515, 10, 10, 5)
    w.points(50, nil, "faction")
    w.pass(5)
    same(w.line("today"), "world:Tanaris 0/50", "tickets sold say nothing of Rank Points")
    w.game.total = w.game.total + 40
    w.fire("CURRENCY_DISPLAY_UPDATE", 3473, 5, 0, 9)
    w.pass(5)
    same(w.line("today"), "world:Tanaris 0/50, other:Loot 0/40", "told by the rank's own currency")
end

-- A kill told by the chat alone, while an earlier look is on its way: its moment is the chat's.
do
    local w = New().ready()
    w.fire("CURRENCY_DISPLAY_UPDATE")
    w.pass(2.5)
    w.game.kills = w.game.kills + 1
    w.honor(14)
    w.fire("CHAT_MSG_COMBAT_HONOR_GAIN", "Somebody dies, honorable kill Rank: Grunt (Estimated Honor Points: 14)")
    w.pass(10)
    local row = w.rows("today")["world:Tanaris"]
    same(row and row.kills .. " " .. row.killHonor, "1 14", "a kill's honor by the chat")
    w.pass(60)
    w.game.honor = w.game.honor + 6
    w.fire("CHAT_MSG_COMBAT_HONOR_GAIN", "You have been awarded 6 honor points.")
    w.pass(7)
    same(w.rows("today")["other:Unknown"].honor, 6, "honor by nothing but the chat")
end

-- A kill told before the game's count has it: counted a moment later, where it was, with its honor.
do
    local w = New().ready()
    w.fire("PLAYER_PVP_KILLS_CHANGED", "player")
    w.pass(0.5)
    w.game.kills = w.game.kills + 1
    w.pass(5)
    same(w.rows("today")["world:Tanaris"].kills, 1, "a kill the count has a moment later")
end

-- Two loading screens in the first seconds, the figures told after the second: what was there all along is no gain.
do
    local w = New({ game = { honor = 0, total = 0 } })
    w.enter()
    w.pass(3)
    w.fire("PLAYER_ENTERING_WORLD", false, false)
    w.pass(4)
    w.honor(900)
    w.points(900)
    w.pass(20)
    same(w.line("today"), "", "figures told late")
    -- Kills too, few as they are.
    w = New({ game = { kills = 0 } })
    w.enter()
    w.pass(1)
    w.fire("PLAYER_PVP_KILLS_CHANGED", "player")
    w.game.kills = 4
    w.pass(20)
    same(w.rows("today")["world:Tanaris"], nil, "kills told late")
end

-- Honor that came in a loading screen, told by nothing: found on arriving, the match's just left.
do
    local w = New().ready()
    w.travel(489)
    w.pass(10)
    w.matchOver(1)
    w.pass(5)
    w.honor(50, nil, nil, "silent")
    w.travel(1446)
    w.pass(10)
    same(w.line("today"), "bg:Warsong Gulch 50/0", "found on arriving")
end

-- The game's numbers for where a gain came from, every one up to 70: those known, each in its row.
do
    local known = {}
    for source = 0, 70 do
        local w = New().ready()
        w.honor(30, source)
        w.pass(5)
        local line = w.line("today")
        if line ~= "other:Unknown 30/0" then known[#known + 1] = source .. " " .. line:gsub(" 30/0$", "") end
    end
    same(table.concat(known, ", "), table.concat({ "2 ", "3 quest:Unknown", "5 other:Vendors", "6 world:Tanaris",
        "7 world:Tanaris", "8 world:Tanaris", "9 other:Loot", "12 other:Trade", "13 other:Items used", "15 world:Tanaris",
        "16 world:Tanaris", "17 world:Tanaris", "19 world:Tanaris", "22 other:Loot", "24 world:Tanaris", "32 world:Tanaris",
        "38 quest:Unknown", "40 quest:Unknown", "49 world:Tanaris", "65 " }, ", "), "the numbers it knows")
end

-- Quests that gave as much: by name, its numbers by their size, whatever the quests' own numbers are.
do
    local quests, here = {}, {}
    for id, week in pairs({ [501] = 10, [502] = 9, [503] = 11 }) do
        quests[id], here[id] = { name = "Field of Honor: Week " .. week, honor = 300, points = 750 }, true
    end
    quests[504], here[504] = { name = "field of honor: Week 2", honor = 300, points = 750 }, true
    local finished = { [501] = true, [502] = true, [503] = true, [504] = true }
    local w = New({ game = { quests = quests, here = here, finished = finished } }).ready()
    local names = {}
    for _, row in ipairs((w.list())) do names[#names + 1] = row.name .. " " .. row.times end
    same(table.concat(names, ", "), "Earlier Games 0, Field of Honor 3, field of honor: Week 2 1", "the weeks of a series in one row")
    -- By name where they gave as much, their numbers by their size.
    for id, week in pairs({ [501] = 10, [502] = 9, [503] = 11, [504] = 2 }) do quests[id].name = "Week " .. week .. " of it" end
    w = New({ game = { quests = quests, here = here, finished = finished } }).ready()
    names = {}
    for _, row in ipairs((w.list())) do names[#names + 1] = row.name:match("%d+") end
    same(table.concat(names, " "), "2 9 10 11", "week 9 before week 10")
end

-- The known quests' names are the first thing asked for. The window hears of a quest found, and not of one known before.
do
    local w = New({ game = Odoba() })
    w.enter()
    w.pass(2.05)
    local first = {}
    for i = 1, 16 do first[i] = w.game.asks[i] end
    table.sort(first)
    same(table.concat(first, " "), "8367 8369 8370 8429 8430 8438 8439 96912 96913 96914 96915 96916 96917 96918 98891 98893",
        "asked for first")
    local function Told(world)
        local times = 0
        world.ns.OnChange(function() times = times + 1 end)
        world.enter()
        world.pass(3)
        world.answer()
        local found = times
        world.pass(20)
        return found .. " " .. times
    end
    local one = { quests = { [5] = { name = "Found", honor = 60 }, [6] = { name = "Nothing" } }, finished = { [5] = true, [6] = true } }
    w = New({ game = one })
    same(Told(w), "1 2", "told of the one found, and once settled")
    local second = w.again()
    same(Told(second), "0 1", "known before: only once settled")
    second.game.quests[5].honor = 70
    local third = second.again()
    same(Told(third), "1 2", "found to give something else")
    same(third.rows("all")["quest:Found"].honor, 70, "and that counts")
    third.game.quests[5] = { name = "Found", honor = 70, points = 5 }
    local fourth = third.again()
    same(Told(fourth) .. " " .. fourth.rows("all")["quest:Found"].points, "1 2 5", "Rank Points as well")
    fourth.game.quests[5].name = "Renamed"
    local fifth = fourth.again()
    same(Told(fifth) .. " " .. fifth.rows("all")["quest:Renamed"].honor, "1 2 70", "or another name")
    -- One known by its number, its name told later.
    local late = New({ game = { finished = { [8367] = true }, quests = { [8367] = QUESTS[8367] } } })
    same(Told(late), "2 3", "its gift at once, its name once answered")
end

-- Quests other addons ask the game for are not this log's; and it goes through the finished ones once a session.
do
    local w = New({ game = Odoba() })
    local list, times = w.env.C_QuestLog.GetAllCompletedQuestIDs, 0
    w.env.C_QuestLog.GetAllCompletedQuestIDs = function()
        times = times + 1
        return list()
    end
    w.ready()
    w.fire("QUEST_DATA_LOAD_RESULT", 9999, true)
    same(Char(w).asked[9999], nil, "another's question is not counted")
    w.travel(1452)
    w.pass(10)
    same(times, 1, "gone through once")
end

-- Names the game does not tell: its own words for them.
do
    local w = New().ready()
    w.env.C_Map.GetAreaInfo = function() return nil end
    for _, part in ipairs({ "Gurubashi Arena", "Battle Ring" }) do
        w.walk(1434, part)
        local key, name = w.ns.Game.Place()
        same(key .. " " .. name, "arena Gurubashi Arena", "the arena without the game's names for it: " .. part)
    end
end

-- A rank the game tells only half of is none.
do
    local w = New()
    w.env.C_MajorFactions.GetMajorFactionProgressionInfo = function() return { renownLevel = 5 } end
    same(w.ns.Game.Rank(), nil, "a rank without its points")
    w.env.C_MajorFactions.GetMajorFactionProgressionInfo = function() return { renownLevel = 0, renownReputationEarned = 0 } end
    same(w.ns.Game.Rank().total, 0, "no rank yet")
end

-- The hidden list: what an evening leaves there, to check the sorting by.
do
    local w = New({ game = Odoba({ finished = {}, here = { [96915] = true } }) }).ready()
    local from = #Char(w).raw
    w.travel(489)
    w.pass(10)
    w.kill()
    w.honor(11, 6)
    w.pass(5)
    w.honor(40, nil, nil, "silent")
    w.points(60, nil, "faction")
    w.matchOver(1)
    w.fire("POST_MATCH_CURRENCY_REWARD_UPDATE", { currencyType = 1792, quantityChanged = 40 })
    w.pass(5)
    w.travel(1446)
    w.handIn(96915)
    w.points(750, 3, "currency")
    w.fire("CHAT_MSG_COMBAT_HONOR_GAIN", "Somebody dies, honorable kill Rank: Grunt (Estimated Honor Points: 14)")
    w.pass(5)
    w.game.total = 0
    w.fire("UPDATE_FACTION")
    w.pass(70)
    w.game.total = 6160
    w.fire("UPDATE_FACTION")
    w.pass(5)
    local raw = {}
    for i = from + 1, #Char(w).raw do raw[#raw + 1] = Char(w).raw[i]:gsub("^%d+ ", "") end
    same(table.concat(raw, "\n"), table.concat({
        "in bg:489",
        "kills +1 bg:489",
        "currency 1792: 1211, change 11, source 6, lost nil",
        "-> honor +11 bg:489 (kill)",
        "rank 5, 5410 points",
        "match over bg:489: winner 1, own side 0, 900 seconds; asked: winner 1, nil seconds",
        "top of the screen: ",
        "match gave: currency 1792, 40",
        "honor on hand 1251, 40 more",
        "no place found in bg:489: 0 lines",
        "-> points +60 bg:489 (match)",
        "-> honor +40 bg:489 (match)",
        "left bg:489",
        "quest 96915: 300 honor, 750 points",
        "currency 3468: 0, change 750, source 3, lost nil",
        "rank 5, 6160 points",
        "chat line: 14",
        "-> points +750 quest:96915 (quest)",
        "rank 0 told, 0 points into it, 910 into the one before",
        "rank 0, 0 points",
        "a new season, 1, at 0 points",
        "rank 5 told, 910 points into it, 0 into the one before",
        "rank 5, 6160 points",
        "the season goes on at 6160 points" }, "\n"), "the whole of it")
    for i = 1, 1600 do w.fire("CHAT_MSG_COMBAT_HONOR_GAIN", "x " .. i) end
    same(Char(w).raw[1]:match("chat line: (%d+)$"), "101", "the oldest lines go first")
end

------------------------------------------------------------------ moments close together

-- Two quests handed in within seconds of each other, their Rank Points told of as one: each has its own.
do
    local two = { [1] = { name = "A", honor = 300, points = 500 }, [2] = { name = "B", honor = 300, points = 750 } }
    for _, gap in ipairs({ 0, 1, 2, 2.9, 3.1, 4, 5.5, 7 }) do
        for _, number in ipairs({ 3, false }) do
            local w = New({ game = { quests = two, here = { true, true } } }).ready()
            w.kill()
            w.honor(12, 6)
            w.pass(1)
            w.handIn(1)
            w.honor(300, number or nil)
            w.points(500, number or nil)
            w.pass(gap)
            w.handIn(2)
            w.honor(300, number or nil)
            w.points(750, number or nil)
            w.pass(15)
            same(w.line("today"), "quest:B 300/750, quest:A 300/500, world:Tanaris 12/0", "two quests " .. gap .. " s apart")
        end
    end
    -- Just after a match, whose own reward was told before it was left.
    local w = New({ game = { quests = two, here = { true, true } } }).ready()
    w.travel(489)
    w.pass(60)
    w.matchOver(1)
    w.honor(90, 7)
    w.points(150, 7)
    w.pass(8)
    w.travel(1446)
    w.pass(2)
    w.handIn(1)
    w.honor(300)
    w.points(500)
    w.pass(3.5)
    w.handIn(2)
    w.honor(300)
    w.points(750)
    w.pass(15)
    same(w.line("today"), "quest:B 300/750, quest:A 300/500, bg:Warsong Gulch 90/150", "two quests just after a match")
    -- One handed in well after a gain has nothing to do with it.
    w = New({ game = { quests = two, here = { true, true } } }).ready()
    w.walk(1434, "Battle Ring")
    w.points(100)
    w.pass(3.5)
    w.walk(1446)
    w.handIn(1)
    w.pass(15)
    same(w.line("today"), "world:Gurubashi Arena 0/100", "a quest that gave nothing this time")
end

-- A quest the game has no data of as it is handed in.
do
    local week = { [99001] = { name = "Field of Honor: Week 8", honor = 300, points = 500 } }
    for _, number in ipairs({ 3, false }) do
        local w = New({ game = { quests = week } }).ready()
        w.handIn(99001)
        same(table.concat(w.game.asks, " "), "99001", "its data is asked for")
        w.honor(300, number or nil)
        w.points(500, number or nil)
        w.pass(1)
        w.answer()
        w.pass(15)
        same(w.line("all"), "quest:Field of Honor: Week 8 300/500", "its data came a moment later")
        w = w.again().ready()
        same(w.line("all"), "quest:Field of Honor: Week 8 300/500", "counted once, the next time too")
        same(w.rows("all")["quest:Field of Honor: Week 8"].times, 1, "handed in once")
    end
    -- No answer at all: recorded by what came, and not once more when the data is there another day.
    local w = New({ game = { quests = week } }).ready()
    w.handIn(99001)
    w.honor(300, 3)
    w.points(500, 3)
    w.pass(15)
    same(w.line("all"), "quest:Quest 99001 300/500", "its row by the game's number")
    w = w.again({ here = { [99001] = true } }).ready()
    same(select(2, w.rows("all")).honor, 300, "its honor once")
    same(select(2, w.rows("all")).before, 5350, "its Rank Points once")
    -- One that gives nothing: no row, no name kept.
    w = New({ game = { quests = { [5] = { name = "A Threat Within" } }, here = { [5] = true } } }).ready()
    w.handIn(5)
    w.pass(15)
    same(w.line("all"), "", "a quest that gives none of either")
    same(Char(w).names["quest:5"], nil, "no name kept for it")
end

-- The game tells all there is as if it had just come, just after logging in: no gain.
do
    local w = New().ready()
    w = w.again({ honor = 3200 })
    w.enter()
    w.pass(1)
    w.fire("CURRENCY_DISPLAY_UPDATE", 1792, 3200, 3200)
    w.pass(20)
    same(w.line("all"), "", "honor that came while the log was off")
    w.honor(20, 9)
    w.pass(5)
    same(w.line("all"), "other:Loot 20/0", "what comes later counts from there")
    -- A character with none before whose quest gives the first there is.
    w = New({ game = { honor = 0, total = 0, quests = { { name = "A", honor = 300, points = 500 } }, here = { true } } }).ready()
    w = w.again()
    w.enter(nil, true)
    w.pass(1)
    w.handIn(1)
    w.honor(300, 3)
    w.points(500, 3)
    w.pass(20)
    same(w.line("all"), "quest:A 300/500", "the first honor there ever was, just after a reload")
end

-- The interface loaded anew twice within seconds: what came in between is kept.
do
    local w = New({ game = { quests = { { name = "A", honor = 300, points = 500 } }, here = { true } } }).ready()
    w = w.again(nil, 3)
    w.enter(nil, true)
    w.pass(2)
    w.handIn(1)
    w.honor(300, 3)
    w.points(500, 3)
    w.pass(2)
    w = w.again(nil, 3)
    w.enter(nil, true)
    w.pass(20)
    same(w.line("all"), "quest:A 300/500", "a quest handed in between two reloads")
    same(select(2, w.rows("all")).before, 5350, "its points are not from before")
    -- What came during the reload itself, with no word of it: here and now.
    w = w.again({ honor = w.game.honor + 25, total = w.game.total + 30, kills = w.game.kills + 1 }, 3)
    w.enter(nil, true)
    w.pass(20)
    same(w.line("all"), "quest:A 300/500, world:Tanaris 25/30", "what came during a reload")
    same(w.rows("all")["world:Tanaris"].kills, 1, "a kill during a reload")
    -- A kill in the first seconds after one.
    w = w.again(nil, 3)
    w.enter(nil, true)
    w.pass(1)
    w.kill()
    w.honor(10)
    w.pass(20)
    same(w.line("all"), "quest:A 300/500, world:Tanaris 35/30", "honor in the first seconds after a reload")
    same(w.rows("all")["world:Tanaris"].kills, 2, "a kill in the first seconds after a reload")
    same(w.rows("all")["world:Tanaris"].killHonor, 35, "the honor is the kills'")
    -- After a longer absence with nothing to account for it, what came unseen is none of the log's.
    w = w.again({ honor = 2500, total = 6100, kills = 900 }, 100)
    w.enter(nil, true)
    w.pass(2)
    w = w.again(nil, 3)
    w.enter(nil, true)
    w.pass(20)
    same(w.line("all"), "quest:A 300/500, world:Tanaris 35/30", "left again before the figures settled")
    same(w.rows("all")["world:Tanaris"].kills, 2, "nor any kills")
end

-- A kill explains honor, not Rank Points, and it counts where it was.
do
    local w = New().ready()
    w.travel(489)
    w.pass(60)
    w.matchOver(1)
    w.pass(1)
    w.travel(1446)
    w.pass(5)
    w.kill()
    w.honor(12, 6)
    w.pass(1)
    w.points(250)
    w.honor(100, 7)
    w.pass(15)
    same(w.line("today"), "bg:Warsong Gulch 100/250, world:Tanaris 12/0", "a match's reward just after a kill outside")
    w = New().ready()
    w.travel(489)
    w.pass(60)
    w.kill()
    w.pass(1)
    w.travel(1446)
    w.honor(12)
    w.pass(0.5)
    w.honor(9, 6)
    w.pass(15)
    same(w.line("today"), "bg:Warsong Gulch 21/0", "honor of a kill in the battleground just left")
    same(w.rows("today")["bg:Warsong Gulch"].killHonor, 21, "told as the kill's")
    -- The count follows once the player is out: the kill was inside.
    w = New().ready()
    w.travel(489)
    w.pass(60)
    w.fire("PLAYER_PVP_KILLS_CHANGED", "player")
    w.pass(1)
    w.travel(1446)
    w.game.kills = w.game.kills + 1
    w.pass(15)
    same(w.rows("today")["bg:Warsong Gulch"].kills, 1, "a kill counted late")
end

-- The interface loaded anew just after a battleground was left: its reward is still known as its own.
do
    local function Left(gap)
        local w = New().ready()
        w.travel(489)
        w.pass(60)
        w.matchOver(1)
        w.pass(1)
        w.travel(1446)
        w.pass(4)
        return w, gap
    end
    local w = Left().again(nil, 4)
    w.now = 12      -- the player's clock may have started anew
    w.enter(nil, true)
    w.pass(8)
    w.honor(100)
    w.points(250)
    w.pass(15)
    same(w.line("today"), "bg:Warsong Gulch 100/250", "a reward after the reload")
    w = Left().again({ honor = 1300, total = 5600 }, 4)
    w.now = 12
    w.enter(nil, true)
    w.pass(20)
    same(w.line("today"), "bg:Warsong Gulch 100/250", "a reward during the reload")
    w = Left().again({ honor = 1300, total = 5600 }, 70)
    w.enter()
    w.pass(20)
    same(w.line("today"), "bg:Warsong Gulch 0/0", "not what came while the game was off for longer")
    same(w.rows("today")["bg:Warsong Gulch"].games, 1, "the game it was is counted")
end

-- A match's reward and what follows it where rewards come of their own: in the Gurubashi Arena, in the next battleground.
do
    local w = New().ready()
    w.travel(489)
    w.pass(60)
    w.matchOver(1)
    w.honor(100, 8)
    w.points(250, 8)
    w.pass(10)
    w.game.sub = "Battle Ring"
    w.travel(1434)
    w.game.sub = "Battle Ring"
    w.pass(20)
    w.honor(30, 8)
    w.points(100, 8)
    w.pass(15)
    same(w.line("today"), "bg:Warsong Gulch 100/250, world:Gurubashi Arena 30/100", "an arena event after a match")
    for _, pause in ipairs({ 0, 4, 10 }) do
        w = New().ready()
        w.travel(489)
        w.pass(60)
        w.matchOver(1)
        w.travel(529)
        w.pass(4)
        w.honor(100, 8)
        w.pass(pause)
        w.honor(50)
        w.points(250)
        w.pass(15)
        same(w.line("today"), "bg:Warsong Gulch 150/250", "a reward in two parts, the second after "
            .. pause .. " s")
    end
end

-- Figures that come late after logging in are no gains.
do
    local w = New({ game = { honor = 0 } })
    w.enter()
    w.pass(8)
    w.game.honor = 1200
    w.fire("CURRENCY_DISPLAY_UPDATE")
    w.pass(20)
    same(w.line("all"), "", "honor there only after eight seconds, on the first day")
    w = New({ game = { honor = 0 } })
    w.enter()
    w.pass(8)
    w.game.honor = 1200
    w.fire("CURRENCY_DISPLAY_UPDATE", 1792, 1200, 1200)
    w.pass(20)
    same(w.line("all"), "", "the same, told as if it had just come")
    -- The first honor of a character that never had any: a kill accounts for it, and so does time.
    w = New({ game = { honor = 0 } }).ready()
    w.kill()
    w.honor(12)
    w.pass(5)
    same(w.line("all"), "world:Tanaris 12/0", "the first honor there ever was")
    w = New({ game = { honor = 0 } }).ready()
    w.pass(60)
    w.honor(12)
    w.pass(5)
    same(w.line("all"), "other:Unknown 12/0", "the first honor there ever was, from who knows where")
    -- The season's total gone for more than a minute and back as it was.
    w = New({ game = { total = 1200 } }).ready().again({ total = 0 })
    w.enter()
    w.pass(6)
    w.fire("UPDATE_FACTION")
    w.pass(80)
    w.game.total = 1200
    w.fire("UPDATE_FACTION")
    w.pass(20)
    same(w.line("all"), "", "Rank Points gone for a minute are no gain when they are back")
    same(select(2, w.rows("all")).points, 1200, "the sum is the season's again")
end

-- Rank Points found and still held stand nowhere yet: not before the log either.
do
    local w = New().ready()
    w.points(100)
    w.honor(50, 9)
    local _, found = w.rows("all")
    same(found.before .. " " .. found.points, "5350 5350", "held for a moment")
    w.pass(5)
    _, found = w.rows("all")
    same(found.before .. " " .. found.points, "5350 5450", "then in their row")
end

-- A new season after few points: its first gain is one, though it is more than there was before.
do
    local w = New({ game = { total = 300 } }).ready()
    w.game.total, w.game.season = 0, 2
    w.fire("UPDATE_FACTION")
    w.pass(70)
    w.points(500, 3)
    w.pass(10)
    same(w.line("all"), "quest:Unknown 0/500", "the first gain of a new season")
    same(select(2, w.rows("all")).before, 300, "what was before it stays")
end

-- The game's number may come ahead of the points: it is theirs, once, and forgotten where none follow.
do
    local w = New().ready()
    w.fire("CURRENCY_DISPLAY_UPDATE", 3468, 0, 40, 9)
    w.pass(1)
    w.points(40, nil, "faction")
    w.pass(0.5)
    w.walk(1452)
    w.points(7, nil, "faction")
    w.pass(10)
    same(w.line("today"), "other:Loot 0/40, world:Winterspring 0/7", "a number ahead of its points")
    w.fire("CURRENCY_DISPLAY_UPDATE", 3468, 0, 40, 9)
    w.pass(10)
    w.points(5, nil, "faction")
    w.pass(10)
    same(w.line("today"), "other:Loot 0/40, world:Winterspring 0/12", "a number without points is forgotten")
end

-- The count of kills in the first seconds: not to be trusted after a longer absence, nor where it is still to come.
do
    local w = New().ready()
    w = w.again({ kills = w.game.kills + 3 })
    w.enter()
    w.pass(1)
    w.fire("PLAYER_PVP_KILLS_CHANGED", "player")
    w.pass(20)
    same(w.line("all"), "", "kills from while the log was off")
    local kills = w.game.kills
    w = w.again({ kills = 0 }, 3)
    w.enter(nil, true)
    w.pass(1)
    w.fire("PLAYER_PVP_KILLS_CHANGED", "player")
    w.pass(1)
    w.game.kills = kills
    w.pass(20)
    same(w.line("all"), "", "the count comes a moment after a reload")
    w.kill()
    w.pass(5)
    same(w.rows("all")["world:Tanaris"].kills, 1, "and goes on from there")
    -- As the game is left it tells of no kills at all: what was known stays, and a kill in the first seconds back in the
    -- same match counts.
    w = New().ready()
    w.travel(489)
    w.pass(60)
    w.kill()
    w.honor(12, 6)
    w.pass(5)
    w = w.again()
    same(Char(w).kills, w.game.kills, "the count as it was before the game was left")
    w.enter()
    w.pass(1)
    w.kill()
    w.honor(9, 6)
    w.pass(20)
    same(History(w), "Today: Warsong Gulch 21/0, 2 kills, on", "a kill just after the game was entered again")
    -- None told for longer after a login, few as there are: none of them new when they are told.
    w = New({ game = { kills = 40 } }).ready()
    w = w.again({ kills = 0 })
    w.ready()
    w.pass(90)
    w.game.kills = 40
    w.fire("PLAYER_PVP_KILLS_CHANGED", "player")
    w.pass(5)
    same(w.line("all"), "", "kills told late, after none")
    -- The first day begun where gains are to be had: nothing is counted that was there.
    w = New({ game = { map = 1434, sub = "Battle Ring" } }).ready()
    same(w.line("all"), "", "the first login, in the arena")
    -- A source of 0 is none.
    w = New({ game = { honor = 0 } })
    w.enter()
    w.pass(8)
    w.game.honor = 1200
    w.fire("CURRENCY_DISPLAY_UPDATE", 1792, 1200, 1200, 0)
    w.pass(20)
    same(w.line("all"), "", "a figure that came late, its source 0")
end

-- A quest handed in, and something else that comes just then.
do
    local one = { quests = { { name = "A", honor = 300, points = 750 } }, here = { true } }
    local function Handed(where)
        local game = {}
        for key, value in pairs(one) do game[key] = value end
        for key, value in pairs(where or {}) do game[key] = value end
        return New({ game = game }).ready()
    end
    local w = Handed()
    w.handIn(1)
    w.honor(20, 9)
    w.honor(30, 8)
    w.points(60, 8)
    w.pass(10)
    same(w.line("today"), "world:Tanaris 30/60, other:Loot 20/0", "less than it gives, by a number of their own")
    w = Handed()
    w.handIn(1)
    w.honor(350)
    w.honor(300)
    w.pass(10)
    same(w.line("today"), "other:Unknown 350/0, quest:A 300/0", "more than it gives")
    -- Cut short, the player over the zone's border by then.
    w = Handed()
    w.handIn(1)
    w.pass(1)
    w.walk(1452)
    w.honor(120)
    w.points(400)
    w.pass(10)
    same(w.line("today"), "quest:A 120/400", "a gift cut short, told across the border")
    -- Handed in inside a battleground, its points told of with the match's in one.
    w = Handed()
    w.travel(30)
    w.pass(60)
    w.matchOver(0)
    w.handIn(1)
    w.honor(300)
    w.points(850)
    w.pass(10)
    same(w.line("today"), "quest:A 300/750, bg:Alterac Valley 0/100", "a quest's and a match's points in one")
    -- The match's points come late, just before the hand-in.
    w = Handed()
    w.travel(489)
    w.pass(60)
    w.matchOver(1)
    w.travel(1446)
    w.pass(6)
    w.points(100)
    w.pass(1)
    w.handIn(1)
    w.honor(300)
    w.points(750)
    w.pass(10)
    same(w.line("today"), "quest:A 300/750, bg:Warsong Gulch 0/100", "a match's points just before a hand-in")
end

------------------------------------------------------------------ what breaking 0.5.0 on purpose showed untested

-- A quest nobody knows of, the game answering only seconds after it was asked: what came waits for that word, the honor of a
-- kill does not.
for _, wait in ipairs({ 5, 8, 13 }) do
    local w = New({ game = { quests = { [99001] = { name = "Field of Honor: Week 8", honor = 300, points = 750 } } } }).ready()
    w.handIn(99001)
    w.honor(300)
    w.points(750, nil, "faction")
    w.kill()
    w.honor(9, 6)
    w.pass(4)
    same(w.line("today"), "world:Tanaris 9/0", "the kill's honor at once, the rest not yet")
    w.pass(wait - 4)
    w.answer()
    w.pass(5)
    same(w.line("today"), "quest:Field of Honor: Week 8 300/750, world:Tanaris 9/0", "the game tells of the quest after " .. wait .. " s")
end

-- From Alterac Valley straight into a game that is over within a minute: its Rank Points are its own.
do
    local w = New({ game = Odoba() }).ready()
    w.travel(AV)
    w.pass(600)
    w.theEnd(0, 400, 0)
    w.pass(12)
    w.travel(WSG)
    w.pass(30)
    w.theEnd(1, 60, 25)
    w.pass(10)
    same(w.line("today"), "bg:Alterac Valley 400/0, bg:Warsong Gulch 60/25", "each has its own")
end

-- Fewer Rank Points than there were for longer than a minute, the rank the same: a figure that was wrong, no new season.
do
    local w = New({ game = { total = 6000 } }).ready()
    w.game.total = 5900
    w.fire("UPDATE_FACTION")
    w.pass(80)
    w.points(100)
    w.pass(10)
    same(w.line("today") .. " " .. select(2, w.rows("all")).points .. " " .. tostring((Char(w).season or {}).was), "world:Tanaris 0/100 6000 nil",
        "fewer of the same rank")
end

-- A log put right that has Rank Points of quests from before it; one whose first entry of all has the leap.
Both(function(w)
    Play(w, AB, 1, 90, 25)
    Play(w, WSG, 0, 270, 100)
    Play(w, AB, 0, 800, 150)
end, "a rank gained, quests from before the log", { finished = { [96912] = true, [96913] = true, [8369] = true } })
Both(function(w) Play(w, WSG, 0, 270, 100) end, "a low rank by the very first game", { total = 2650, limit = 14 })
-- A rank gained by a game and a quest handed in before its minute is over: neither was recorded, each gets its own.
Both(function(w)
    w.travel(WSG)
    w.pass(60)
    w.theEnd(0, 270, 100)
    w.pass(10)
    w.travel(1446)
    w.pass(5)
    w.handIn(96918)
    w.honor(300, 3)
    w.points(750, nil, "faction")
    w.pass(90)
end, "a rank by a game, and a quest within the minute")
-- A season that was none in a log with nothing in it: put right at once where all that has to be known is.
if OLD then
    local w = World(OLD, { game = Odoba({ total = 8335, limit = 11 }) }).load().ready()
    w.game.total = 8435
    local char = Char(w)
    char.season = { base = w.ns.Totals and w.ns.Totals.Recorded and w.ns.Totals.Recorded() or 4600, before = 0, was = 9985 }
    char.folded = { ["day:1"] = true }
    char.total = 8435
    w = w.again(nil, 3, addonDir)
    w.enter(nil, true)
    same(tostring(Char(w).mended) .. " " .. tostring(Char(w).season and Char(w).season.base) .. " " .. tostring(Char(w).folded),
        "true nil nil", "at once, the season gone, and the groups folded then with it")
    w.pass(30)
    same(select(2, w.rows("all")).points, 8435, "and the sum as it was")
end

-- What a quest gives that the game never tells of: the log waits for its word until all has settled, and no longer.
if OLD then
    local deed = { [7] = { name = "A Deed", honor = 30 } }
    local w = World(OLD, { game = { total = 8335, limit = 11, quests = deed, here = { [7] = true } } }).load().ready()
    w.handIn(7)
    w.honor(30, 3)
    w.pass(60)
    Play(w, WSG, 0, 270, 100)
    w.game.here[7] = nil
    w = w.again(nil, 3, addonDir)
    w.enter(nil, true)
    w.pass(2)
    same(tostring(Char(w).mended), "nil", "not before it knows")
    w.pass(20)
    same(tostring(Char(w).mended) .. " " .. w.line("today") .. " " .. select(2, w.rows("all")).points,
        "true bg:Warsong Gulch 270/100, quest:A Deed 30/0 8435", "then all the same")
end

-- The scoreboard with a figure of the player's own kept back or not there, with a line that is not there or kept back, or
-- with the other side alone: no place. The same told twice is written down once.
do
    local function Place(change)
        local w = New({ game = Odoba() }).ready()
        w.travel(AB)
        w.pass(60)
        w.game.score = { blows = 1, deaths = 2, kills = 3, honor = 4, damage = 400, healing = 20,
            others = { { 1, 500, 0 }, { 0, 200, 900 }, { 1, 300, 40 } } }
        if change then change(w) end
        w.matchOver(0, 600)
        w.pass(5)
        local place = Char(w).log[1].place
        return place and ("%s %s of %s"):format(place.damage, tostring(place.healing), place.of) or "none", w
    end
    local function Line(number, make)
        return function(w)
            local old = w.env.C_PvP.GetScoreInfo
            w.env.C_PvP.GetScoreInfo = function(n) if n == number then return make and make(w, old(n)) end return old(n) end
        end
    end
    local function Own(field, make)
        return function(w)
            local old = w.env.C_PvP.GetScoreInfoByPlayerGuid
            w.env.C_PvP.GetScoreInfoByPlayerGuid = function(guid)
                local line = old(guid)
                line[field] = make and make(w)
                return line
            end
        end
    end
    local there, w = Place()
    same(there, "2 3 of 4", "with every line told")
    w.scored(w.game.score)
    w.scored(w.game.score)
    local noted = 0
    for _, line in ipairs(Char(w).raw) do if line:find("place bg:529", 1, true) then noted = noted + 1 end end
    same(noted, 1, "the same told again is not noted again")
    same((Place(function(its) its.game.listed = 1 end)), "2 3 of 4", "the other side alone, until both are asked for")
    same((Place(Line(2))), "none", "a line that is not there")
    for _, its in ipairs({ { nil, "not there" }, { true, "kept back as a whole" } }) do
        same((Place(function(made)
            made.env.C_PvP.GetScoreInfoByPlayerGuid = function() return its[1] and made.secret({}) or nil end
        end)), "none", "the player's own line " .. its[2])
    end
    same((Place(Line(1, function(its, line) return its.secret(line) end))), "none", "one kept back as a whole")
    same((Place(Own("damageDone"))), "none", "no figure for the player's own damage")
    same((Place(Own("healingDone", function(its) return its.secret(515151) end))), "none", "the player's healing kept back")
end

-- What the lines at the top of the screen said as a match ended: noted, every kind of them; nothing where there are none.
do
    local function Top(widgets, change)
        local w = New({ game = Odoba({ widgets = widgets }) }).ready()
        if change then change(w.env) end
        w.travel(WSG)
        w.pass(60)
        w.matchOver(0, 600)
        for _, line in ipairs(Char(w).raw) do
            local said = line:match("top of the screen: (.*)$")
            if said then return said end
        end
    end
    local bars = { leftBarValue = 1200, leftBarMax = 2000, rightBarValue = 1850, rightBarMax = 2000 }
    same(Top({ { 1640, 3, bars }, { 2, 0, { text = "Flags: 2" } }, { 7, 5 }, { 9, 0, {} } }),
        "1640 (3) 1200 of 2000, 1850 of 2000; 2 (0) Flags: 2; 7 (5); 9 (0) no words", "all of them")
    same(Top(), "", "none there")
    same(Top({ { 2, 0, { text = "x" } } }, function(env) env.C_UIWidgetManager.GetTopCenterWidgetSetID = function() return nil end end), "",
        "no set of them told")
    same(Top({ { 2, 0, { text = "x" } } }, function(env) env.C_UIWidgetManager.GetAllWidgetsBySetID = function() return nil end end), "",
        "nor what is in it")
end

-- Marks are noted and shown at once; those of Warsong Gulch count on its second map too. No season by the number 0.
do
    local w = New({ game = Odoba({ items = { [20558] = 17 } }) }).ready()
    w.travel(WSG)
    w.pass(60)
    w.matchOver(0, 600)
    w.pass(5)
    local told = 0
    w.ns.OnChange(function() told = told + 1 end)
    w.marks(20558, 3)
    w.marks(6948, 1)
    same(told, 1, "the window hears of them")
    same((Char(w).raw[#Char(w).raw]:gsub("^%d+ ", "")), "marks bg:489: 3", "and they are written down")
    local Game = w.ns.Game
    same(Game.Marks(Game.MARKS["bg:2996"]) .. " " .. tostring(Game.Marks(nil)), "20 nil", "the second map's; none of a place without")
    same(w.ns.Art.Face("bg:2996"), w.ns.Art.Face("bg:489"), "and its painting")
    w.game.season = 0
    same(w.ns.Game.Season(), nil, "no season told")
end

-- Kills in one place before and after the week's reset, one row of that day: the honor of all of them.
do
    local w = New().ready()
    w.pass(w.env.C_DateAndTime.GetSecondsUntilWeeklyReset() - 3600)
    for _ = 1, 2 do
        w.kill()
        w.honor(11, 6)
        w.honor(30, 7)
        w.pass(5400)
    end
    local rows = w.ns.PageTotals.History()[1].rows
    same(#Char(w).log .. " " .. #rows .. " " .. rows[1].honor .. " " .. rows[1].kills, "2 1 82 2", "added up")
end

-- Marks that come by mail, the bags having been full: those of the latest games there that have none, three for one won and
-- one for one lost.
do
    local function Played(w, where, minutes, winner)
        w.travel(where)
        w.pass(60)
        w.matchOver(winner or 0, 600)
        w.pass(5)
        w.travel(1446)
        w.pass(minutes * 60)
    end
    local function Told(w)
        local words = {}
        for i, entry in ipairs(Char(w).log) do words[i] = tostring(entry.marks or "-") end
        return table.concat(words, " ")
    end
    local w = New({ game = Odoba({ items = { [20558] = 5, [20559] = 24 } }) }).ready()
    Played(w, AB, 10)
    Played(w, AB, 10, 1)
    Played(w, AB, 10)
    Played(w, WSG, 10)
    same(Told(w), "- - - -", "four games, no marks yet")
    w.marks(20559, 8)
    same(Told(w), "- - - -", "more than its three games give: from elsewhere")
    w.marks(20559, 1)
    same(Told(w), "- 1 - -", "a single one is the lost game's")
    w.marks(20559, 1)
    same(Told(w), "- 1 - -", "one more is no won game's")
    w.marks(20559, 3)
    same(Told(w), "- 1 3 -", "three are the latest one's that was won")
    w.marks(20559, 3)
    same(Told(w), "3 1 3 -", "and the next three the one's before it")
    w.marks(20559, 3)
    same(Told(w), "3 1 3 -", "then all there have theirs")
    w.marks(20558, 3)
    same(Told(w), "3 1 3 3", "the other battleground's")
    -- Several at once, and one by one within the minute after a game.
    Played(w, AB, 10)
    Played(w, AB, 10, 1)
    Played(w, AB, 1)
    w.marks(20559, 7)
    same(Told(w), "3 1 3 3 3 1 3", "all three games' at once")
    Played(w, WSG, 5)
    Played(w, WSG, 0)
    w.pass(30)
    w.marks(20558, 3)
    w.pass(5)
    w.marks(20558, 3)
    same(Told(w), "3 1 3 3 3 1 3 3 3", "one mail's the last game's, the other's the one's before")
    -- Those of one battleground opened in another are none of its.
    Played(w, AB, 5)
    w.travel(WSG)
    w.pass(60)
    w.marks(20559, 3)
    w.marks(20558, 3)
    same(Told(w), "3 1 3 3 3 1 3 3 3 3 3", "each its own")
    -- Only of the last day, of games played to their end; and what is put into the bank or taken out of it is none.
    w = New({ game = Odoba({ items = { [20558] = 15, [20559] = 24 } }) }).ready()
    Played(w, AB, 24 * 60 - 1)
    w.marks(20559, 3)
    same(Told(w), "3", "a day later all but a minute")
    Played(w, AB, 24 * 60 + 1)
    w.marks(20559, 3)
    same(Told(w), "3 -", "a day later they are nobody's")
    w.travel(AB)
    w.pass(60)
    w.travel(1446)
    w.pass(120)
    w.marks(20559, 3)
    same(Told(w), "3 - -", "nor of a game that was left")
    Played(w, AB, 2)
    w.game.bank[20559] = 20
    w.marks(20559, -20)
    w.pass(5)
    w.game.bank[20559] = 0
    w.marks(20559, 20)
    same(Told(w), "3 - - -", "to the bank and back")
    w.marks(20559, 3)
    same(Told(w), "3 - - 3", "then those that came")
    -- Bought for with marks while the mail still holds some: what is spent hides none.
    Played(w, WSG, 2)
    w.marks(20558, -10)
    w.marks(20558, 3)
    same(Told(w), "3 - - 3 3", "ten spent, three come")
    -- In the battleground, its end not told yet, or never told: this match's, not those of the one before it.
    w = New({ game = Odoba({ items = { [20559] = 24 } }) }).ready()
    Played(w, AB, 5)
    w.travel(AB)
    w.pass(600)
    w.marks(20559, 10)
    same(Told(w), "- -", "more than a game gives: from elsewhere")
    w.marks(20559, 3)
    same(Told(w), "- 3", "before its end is told")
    w.matchOver(0, 600)
    w.pass(5)
    w.marks(20559, 1)
    same(Told(w), "- 3", "it has its own")
    w.travel(1446)
    w.pass(5)
    w.travel(AB)
    w.pass(600)
    w.fire("CURRENCY_DISPLAY_UPDATE")
    w.pass(5)
    w.game.over, w.game.winner, w.game.lasted = true, 1, 600
    w.marks(20559, 1)
    w.pass(1)
    w.fire("CURRENCY_DISPLAY_UPDATE")
    w.pass(5)
    same(Told(w) .. " " .. Char(w).log[3].result, "- 3 1 lost", "its end never told")
    -- The bags are gone as the game is left and not there yet as it is entered: what was in them is nobody's new marks.
    w = New({ game = Odoba({ items = { [20559] = 3 } }) }).ready()
    Played(w, AB, 5)
    w = w.again({ items = {} }, 600)
    w.enter()
    w.pass(1)
    w.fire("BAG_UPDATE_DELAYED")
    w.game.items[20559] = 3
    w.fire("BAG_UPDATE_DELAYED")
    w.pass(20)
    same(Told(w) .. " " .. Char(w).marks[20559], "- 3", "the same three as before")
    w.marks(20559, 3)
    same(Told(w) .. " " .. Char(w).marks[20559], "3 6", "three that came by mail since")
    -- What was in the bags as the log began is none's.
    w = New({ game = Odoba({ items = { [20558] = 5 } }) })
    w.enter(nil, true)
    w.pass(1)
    w.game.items[20558] = 8
    w.pass(20)
    same(next(Char(w).log), nil, "counted for the first time")
end

-- The damage and the healing of a match are kept with it, the last the scoreboard says.
do
    local w = New({ game = Odoba() }).ready()
    w.travel(AB)
    w.pass(60)
    w.game.score = { blows = 1, deaths = 2, kills = 3, honor = 4, damage = 42939, healing = 120 }
    w.matchOver(0, 600)
    w.pass(5)
    local entry = Char(w).log[1]
    same(entry.damage .. " " .. entry.healing, "42939 120", "both")
    w.scored({ blows = 1, deaths = 2, kills = 3, honor = 4, damage = 43000, healing = 120 })
    same(entry.damage, 43000, "the last figures")
    w.scored({ blows = 1, deaths = 2, kills = 3, honor = 4, damage = w.secret(515151), healing = 120 })
    same(tostring(entry.damage) .. " " .. entry.blows, "43000 1", "kept back: what was told stays")
end

-- What the game's statistics tell of the games before the log: how many were won and lost, if they fit the log's.
do
    local function Before(played, won, fights)
        local w = New({ game = { played = played, won = won } }).ready()
        for _, result in ipairs(fights or {}) do Put(w, "bg:489", 0, Fight(10, 25, result)) end
        local lines = w.history()
        return lines[#lines]
    end
    same(Before(), "Before December 17: Games 0/5350, 812 kills", "nothing told")
    same(Before("120", "70"), "Before December 17: Games 0/5350, 812 kills 70:50", "all of them before it")
    same(Before("1,234", "1,000"), "Before December 17: Games 0/5350, 812 kills 1000:234", "written with a comma")
    same(Before("120", "70", { "won", "won", "lost", "left", "draw" }), "Before December 17: Games 0/5225, 812 kills 68:47",
        "without the log's own: two won and three that were not")
    same(Before("3", "2", { "won", "won", "won" }), "Before December 17: Games 0/5275, 812 kills", "fewer won than the log has")
    same(Before("5", "5", { "lost" }), "Before December 17: Games 0/5325, 812 kills", "or fewer lost")
    same(Before("50", "70"), "Before December 17: Games 0/5350, 812 kills", "more won than played")
    same(Before("--", "--"), "Before December 17: Games 0/5350, 812 kills", "none yet")
    same(Before("120") .. Before(nil, "70"), ("Before December 17: Games 0/5350, 812 kills"):rep(2), "only one of the two told")
    local w = New({ game = { total = 0, kills = 0 } }).ready()
    same(#w.history(), 0, "nothing at all before it")
    w.game.played, w.game.won = "4", "2"
    same(w.history()[1], "Before December 17: Games 0/0, 0 kills 2:2", "games alone")
    for _, result in ipairs({ "won", "won", "lost" }) do Put(w, "bg:489", 0, Fight(10, 0, result)) end
    local lines = w.history()
    same(lines[#lines], "Before December 17: Games 0/0, 0 kills 0:1", "the log has all but one")
    Put(w, "bg:489", 0, Fight(10, 0, "lost"))
    check(not table.concat(w.history(), " "):find("Before", 1, true), "the log has them all")
    w = New({ game = { total = 0, kills = 1 } }).ready()
    same(w.history()[1], "Before December 17: Games 0/0, 1 kills", "a kill alone")
end

-- The quests finished before the log: one of a series by its whole name, several by the series'; those with the most Rank
-- Points first, then those with the most honor, then by their names.
do
    local function Before(...)
        local game = { total = 20000, kills = 0, quests = {}, finished = {}, here = {} }
        for i, its in ipairs({ ... }) do
            local id = 8369 + i
            game.quests[id], game.finished[id], game.here[id] = { name = its[1], honor = its[2], points = its[3] }, true, true
        end
        local words = {}
        for _, line in ipairs(New({ game = game }).ready().history()) do words[#words + 1] = line:match("^Before December 17: (%a.*), 0 kills$") end
        table.remove(words, 1)
        return table.concat(words, "; ")
    end
    same(Before({ "Field of Arms: Week 1", 30, 200 }), "Field of Arms: Week 1 30/200", "one of a series")
    same(Before({ "Field of Arms: Week 1", 30, 200 }, { "Field of Arms: Week 2", 30, 200 }, { "Field of Arms: Week 3", 30, 200 }),
        "Field of Arms x3 90/600", "three of it")
    same(Before({ "Arathi", 20 }, { "Beyond", 50 }, { "Coins", 50 }, { "Duels", 10, 100 }, { "Elders", 10, 300 }, { "Arathi", 5 }),
        "Elders 10/300; Duels 10/100; Beyond 50/0; Coins 50/0; Arathi x2 25/0", "in their order")
end

-- The reputation with those a battleground is fought for, by the player's side.
do
    local w = New({ game = { reputation = { [889] = { 4300, 5, 3000, 9000 }, [890] = { -10, 4, 0, 3000 }, [510] = { 42000, 8, 42000, 42000 },
        [2798] = { 100, 0, 0, 3000 } } } }).ready()
    local function Words(key)
        local its = w.ns.Game.Reputation(key)
        return its and ("%d %s %d of %d"):format(its.level, tostring(its.word), its.have, its.of) or "none"
    end
    same(Words("bg:489"), "5 Friendly 1300 of 6000", "the Horde's")
    same(Words("bg:2996"), "5 Friendly 1300 of 6000", "on both maps")
    same(Words("bg:529"), "8 Exalted 0 of 0", "at its end")
    w.game.reputation[510] = { 42700, 8, 42000, 42999 }
    same(Words("bg:529"), "8 Exalted 700 of 0", "where the game still counts there: no more to come")
    w.game.reputation[510] = { 41999, 7, 21000, 42000 }
    same(Words("bg:529"), "7 Revered 20999 of 21000", "just before its end")
    same(Words("bg:2997"), "0 nil 100 of 3000", "a standing the game has no word for")
    same(Words("bg:30") .. ", " .. Words("bg:2106") .. ", " .. Words("zone:1446"), "none, none, none", "not told, not known, no battleground")
    w.game.faction = "Alliance"
    same(Words("bg:489"), "4 Neutral 0 of 3000", "the Alliance's")
    -- Each battleground's, for both sides.
    for side, forces in pairs({ Horde = { 889, 889, 510, 729, 2798 }, Alliance = { 890, 890, 509, 730, 2799 } }) do
        w.game.faction = side
        for i, key in ipairs({ "bg:489", "bg:2996", "bg:529", "bg:30", "bg:2997" }) do
            w.game.reputation = { [forces[i]] = { 5, 4, 0, 3000 } }
            same(Words(key), "4 Neutral 5 of 3000", side .. ", " .. key)
        end
    end
    -- Its word as the game has it for a man or a woman, else the one for anybody; a figure kept back is none.
    local its = { 5, 4, 0, 3000 }
    w.game.reputation, w.game.faction = { [889] = its }, "Horde"
    w.env.GetText = function(label, sex) return label .. " for " .. sex end
    same(Words("bg:489"), "4 FACTION_STANDING_LABEL4 for 2 5 of 3000", "the word for a man")
    w.env.GetText = function(label) return label end
    same(Words("bg:489"), "4 Neutral 5 of 3000", "where the game has none such")
    w.env.GetText = nil
    same(Words("bg:489"), "4 Neutral 5 of 3000", "nor the call")
    for i, figure in ipairs({ 5, 4, 0, 3000 }) do
        its[i] = w.secret(figure)
        same(Words("bg:489"), "none", "a figure of it kept back: " .. i)
        its[i] = figure
    end
end

-- A piece of the game's newer art as the addon takes it from the game's answer; none where that is not whole.
do
    local w = New()
    local answer
    w.env.C_Texture.GetAtlasInfo = function() return answer end
    local function Piece(change)
        answer = { file = 12, width = 30, height = 20, leftTexCoord = 0.1, rightTexCoord = 0.4, topTexCoord = 0.2, bottomTexCoord = 0.6 }
        for key, value in pairs(change or {}) do answer[key] = value or nil end
        local its = w.ns.Game.Piece("anything")
        return its and table.concat({ its.file, its[1], its[2], its[3], its[4], tostring(its.shape) }, " ") or "none"
    end
    same(Piece(), "12 0.1 0.4 0.2 0.6 1.5", "its file, its edges and its shape")
    same(Piece({ file = false, filename = "some.blp" }), "some.blp 0.1 0.4 0.2 0.6 1.5", "its file by its name")
    same(Piece({ width = false }) .. ", " .. Piece({ height = false }) .. ", " .. Piece({ height = 0 }),
        "12 0.1 0.4 0.2 0.6 nil, 12 0.1 0.4 0.2 0.6 nil, 12 0.1 0.4 0.2 0.6 nil", "without its size no shape")
    for _, edge in ipairs({ "file", "leftTexCoord", "rightTexCoord", "topTexCoord", "bottomTexCoord" }) do
        same(Piece({ [edge] = false }), "none", "without its " .. edge)
    end
end

-- Into a battleground that is over already: none of his games, and his streak goes on, but where it gives him something.
do
    local w = New({ game = Odoba() }).ready()
    w.pass(10)
    local log = Char(w).log
    local function Late(winner)
        w.travel(489)
        w.pass(100)
        w.matchOver(winner)
        w.pass(5)
        w.travel(1446)
        w.pass(30)
    end
    local function Row() return tostring((w.ns.Teammates.Runs()).now) end
    for _ = 1, 3 do Late(0) end
    local before, many = Row(), #log
    w.travel(489)
    w.game.over, w.game.winner = true, 1
    w.pass(40)
    w.travel(1446)
    w.pass(5)
    same(#log .. " " .. Row(), many .. " " .. before, "over before he came: no game, and no end of his streak")
    check(Char(w).match == nil, "nor is one still on")
    -- The same with a quest handed in there: that has its own row, and the game's, with nothing in it, is not the last one.
    w.travel(489)
    w.game.over, w.game.winner = true, 1
    w.pass(5)
    w.kill()
    w.pass(5)
    w.travel(1446)
    w.pass(5)
    same(#log .. " " .. tostring(log[#log].result) .. " " .. tostring(log[#log].games) .. " " .. log[#log].kills,
        many + 1 .. " nil nil 1", "with a kill in it: a row, but no game")
    same(Row(), before, "and no end of his streak either")
    -- It gives him what only its end gives: he was in it.
    w.travel(489)
    w.game.over, w.game.winner = true, 0
    w.pass(5)
    w.points(100, nil, "faction")
    w.marks(20558, 3)
    w.pass(5)
    w.travel(1446)
    w.pass(10)
    local last = log[#log]
    same(("%s %s %s %s"):format(tostring(last.result), tostring(last.points), tostring(last.marks), Row()),
        "won 100 3 " .. tonumber(before) + 1, "but where it gave him its Rank Points and marks it is a win")
    -- Straight from one that is over into the next, of which the game tells for a moment that it was over.
    w.travel(489)
    w.pass(100)
    w.matchOver(0)
    w.pass(5)
    w.travel(529)
    w.game.over, w.game.winner = true, 0
    w.pass(4)
    w.game.over, w.game.winner = false, nil
    w.pass(60)
    w.travel(1446)
    w.pass(5)
    same(log[#log].key .. " " .. tostring(log[#log].result), "bg:529 left", "one left early is one, whatever it told at first")
end

-- Nothing of the addon's stands among the game's own names but these.
do
    local w = New({ game = Odoba() })
    local before = {}
    for name in pairs(World(addonDir).env) do before[name] = true end
    w.ready()
    w.ns.Toggle()
    local own = {}
    for name in pairs(w.env) do if not before[name] then own[#own + 1] = name end end
    table.sort(own)
    same(table.concat(own, " "), "BINDING_NAME_KINETIXPVPFOREVER_HELP BINDING_NAME_KINETIXPVPFOREVER_TOGGLE KinetixPVPForever "
        .. "KinetixPVPForeverChar KinetixPVPForeverDB KinetixPVPForeverFrame KinetixPVPForeverMinimapButton KinetixPVPForever_Help "
        .. "KinetixPVPForever_Toggle SLASH_KINETIXPVPFOREVER1 SLASH_KINETIXPVPFOREVER2 "
        .. "SLASH_KINETIXPVPFOREVER3", "its own names")
end

if failed > 0 then
    print(("pvp log: %d of %d FAILED"):format(failed, count))
    os.exit(1)
end
print(("pvp log: ok (%d checks)"):format(count))
