-- What KinetixPVPForever keeps beside honor, kills and Rank Points: the reputation each game and each quest gave with its
-- battleground's side, how often other players killed him out in the world and where, where his kills there were and how many
-- of them in a row, his duels, and the chests of the Gurubashi Arena. Every name in it is made up.
-- usage (from the project's folder): lua tests/wild_test.lua KinetixPVPForever [stop]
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
local function same(got, want, what)
    check(got == want, ("%s: got [%s], wanted [%s]"):format(what, tostring(got), tostring(want)))
end
local WARSONG, DEFILERS, FROSTWOLF, SPEAR = 889, 510, 729, 2798
local function Reps() return { [WARSONG] = { 8000, 5, 3000, 9000 }, [DEFILERS] = { 3500, 5, 3000, 9000 },
    [FROSTWOLF] = { 100, 4, 0, 3000 }, [SPEAR] = { 0, 4, 0, 3000 } } end
local function New(game, opt)
    game = game or {}
    game.reputation = game.reputation or Reps()
    opt = opt or {}
    opt.game = game
    return World(addonDir, opt):load():ready()
end
local function Entry(w, back) return w.ns.char.log[#w.ns.char.log - (back or 0)] end
-- The entries with a reputation, in a line: "bg:489 +45, quest:1 +50 (bg:489)".
local function Given(w)
    local words = {}
    for _, its in ipairs(w.ns.char.log) do
        if its.rep then words[#words + 1] = its.key .. " +" .. its.rep .. (its.force and " (" .. its.force .. ")" or "") end
    end
    return table.concat(words, ", ")
end

------------------------------------------------------------------ the reputation of a game

do
    local w = New()
    same(Given(w), "", "nothing before anything was gained")
    w.travel(489)
    w.pass(200)
    w.rep(WARSONG, 35)
    w.pass(100)
    w.rep(WARSONG, 35)
    w.matchOver(0)
    w.rep(WARSONG, 10)
    w.pass(5)
    same(Given(w), "bg:489 +80", "all that came in a game is that game's")
    w.travel(1446)
    w.pass(2)
    w.rep(WARSONG, 5)
    w.pass(5)
    same(Given(w), "bg:489 +85", "and what comes just after it is left")
    w.pass(100)
    w.rep(WARSONG, 7)
    w.pass(5)
    same(Given(w), "bg:489 +85", "but nothing long after")
    w.rep(WARSONG, -50)
    w.pass(5)
    w.travel(529)
    w.pass(300)
    w.rep(WARSONG, 50)
    w.rep(DEFILERS, 20)
    w.pass(5)
    same(Given(w), "bg:489 +85, bg:529 +20", "each side's to its own battleground, though it was less in between")
    w.matchOver(1)
    w.pass(5)
    w.travel(1446)
    w.pass(5)
    w.travel(2996)
    w.pass(100)
    w.rep(WARSONG, 11)
    w.pass(5)
    same(Given(w), "bg:489 +85, bg:529 +20, bg:2996 +11", "Warsong Gulch in the snow is Warsong Gulch")
end

-- The interface loaded anew in a game and after it, and the game left for the night.
do
    local w = New()
    w.travel(489)
    w.pass(100)
    w.rep(WARSONG, 35)
    w.pass(5)
    w = w.again({ }, 10):enter(true)
    w.game.field = 489
    w.travel(489, false, true)
    w.pass(10)
    w.rep(WARSONG, 35)
    w.pass(5)
    same(Given(w), "bg:489 +70", "a game that goes on after the interface was loaded anew")
    w.matchOver(0)
    w.pass(5)
    w.travel(1446)
    w.pass(100)
    local rep = Reps()
    rep[WARSONG][1] = 8500
    w = w.again({ reputation = rep }, 40000):ready()
    w.pass(20)
    same(Given(w), "bg:489 +70", "what came while nobody watched is nobody's")
    w.rep(WARSONG, 6000)
    w.pass(5)
    w.travel(489)
    w.pass(60)
    w.rep(WARSONG, 6000)
    w.pass(5)
    same(Given(w), "bg:489 +70", "nor is a leap no game gives")
    w.rep(WARSONG, 35)
    w.pass(5)
    same(Given(w), "bg:489 +70, bg:489 +35", "the next gain counts again")
end

-- The game tells no reputation, or only later.
do
    local w = New({ reputation = {} })
    w.travel(489)
    w.pass(100)
    w.game.reputation[WARSONG] = { 8000, 5, 3000, 9000 }
    w.fire("UPDATE_FACTION")
    w.pass(5)
    same(Given(w), "", "the first figure told is no gain")
    w.rep(WARSONG, 35)
    w.pass(5)
    same(Given(w), "bg:489 +35", "what it goes up by after that is one")
end

-- A quest handed in: its reputation goes with its honor, or makes an entry of its own.
do
    local quests = { [8290] = { name = "Marks for Honor", honor = 100 }, [8291] = { name = "Thanks" }, [8292] = { name = "Other" } }
    local w = New({ quests = quests, here = { [8290] = true, [8291] = true, [8292] = true } })
    w.handIn(8290)
    w.honor(100, 40)
    w.rep(WARSONG, 50)
    w.pass(20)
    same(Given(w), "quest:8290 +50 (bg:489)", "a hand-in's, and whose it is")
    same(#w.ns.char.log, 1, "one entry for both")
    same(Entry(w).honor, 100, "with the honor")
    w.handIn(8291)
    w.pass(1)
    w.rep(DEFILERS, 30)
    w.pass(20)
    same(Given(w), "quest:8290 +50 (bg:489), quest:8291 +30 (bg:529)", "one that gives nothing else")
    same(w.ns.char.names["quest:8291"], "Thanks", "by its name")
    same(Entry(w).times, 1, "as a quest handed in")
    w.handIn(8292)
    w.pass(30)
    w.rep(DEFILERS, 30)
    w.pass(5)
    same(#w.ns.char.log, 2, "nothing long after one")
    -- Handed in in the battleground itself, it is the game's.
    w.travel(30)
    w.pass(50)
    w.handIn(8292)
    w.rep(FROSTWOLF, 12)
    w.pass(5)
    same(Given(w), "quest:8290 +50 (bg:489), quest:8291 +30 (bg:529), bg:30 +12", "one handed in in a game")
end

-- For the Alliance the other side's numbers count.
do
    local rep = { [890] = { 100, 4, 0, 3000 }, [889] = { 5000, 5, 3000, 9000 } }
    local w = New({ faction = "Alliance", side = 1, reputation = rep })
    w.travel(489)
    w.pass(50)
    w.rep(889, 40)
    w.rep(890, 35)
    w.pass(5)
    same(Given(w), "bg:489 +35", "the Alliance's own")
end

------------------------------------------------------------------ deaths and dots

local function Dots(w, entry)
    local words = {}
    for _, dot in ipairs(w.ns.WorldPvp.Dots(entry)) do
        words[#words + 1] = ("%s %.2f %.2f"):format(dot.death and "death" or "kill", dot.x, dot.y)
    end
    return table.concat(words, ", ")
end

do
    local w = New()
    w.game.at = { 0.25, 0.75 }
    w.kill()
    w.pass(5)
    local entry = Entry(w)
    same(entry.key .. " " .. entry.kills .. " " .. tostring(entry.map), "zone:1446 1 1446", "a kill in the world")
    same(Dots(w, entry), "kill 0.25 0.75", "where it was")
    w.game.at = { 0.5, 0.1 }
    w.die("player")
    w.game.at = { 0.9, 0.9 }
    w.pass(10)
    same(entry.deaths, 1, "killed by another player")
    same(Dots(w, entry), "kill 0.25 0.75, death 0.50 0.10", "there, though he lies elsewhere by now")
    w.die()
    w.pass(10)
    same(entry.deaths, 1, "killed by anything else")
    same(#w.ns.char.log, 1, "one entry for the day")
    w.game.slowCount = 6
    w.die("player")
    w.pass(12)
    same(entry.deaths, 2, "the statistic comes late")
    w.game.slowCount = nil
    w.walk(1452)
    w.die("player")
    w.pass(10)
    same(Entry(w).key .. " " .. Entry(w).deaths .. " " .. tostring(Entry(w).kills), "zone:1452 1 nil", "a day's entry of deaths alone")
    -- In a cave the zone's map around it counts.
    w.walk(9001)
    w.game.at = { 0.3, 0.3 }
    w.kill()
    w.pass(5)
    same(Dots(w, entry), "kill 0.25 0.75, death 0.50 0.10, death 0.90 0.90, kill 0.30 0.30", "in a cellar of it")
    -- In a battleground neither counts, nor what its deaths make of the statistic.
    w.travel(489)
    w.pass(100)
    w.kill()
    w.die("player")
    w.die("player")
    w.pass(20)
    same(tostring(Entry(w).deaths) .. " " .. tostring(Entry(w).dots), "nil nil", "in a battleground its scoreboard tells of them")
    w.travel(1446)
    w.pass(20)
    w.die()
    w.pass(10)
    same(entry.deaths, 2, "nor are they the world's once he is out")
    w.travel({ "Deadmines", name = "Deadmines", kind = "party", id = 36 })
    w.die("player")
    w.pass(10)
    same(#w.ns.char.log, 3, "nor in a dungeon")
    w = w.again({}, 5000):ready()
    same(w.ns.char.log[1].deaths, 2, "saved")
    w.game.noSpot = true
    w.travel(1446)
    w.kill()
    w.pass(5)
    same(#w.ns.WorldPvp.Dots(w.ns.char.log[1]), 4, "a kill the game tells no place of has no dot")
    same(w.ns.char.log[1].kills, 3, "but is a kill")
end

-- A statistic that was not there yet, and one that never goes up by one.
do
    local w = New({ stats = { [1501] = "57" } })
    w.die("player")
    w.pass(10)
    same(Entry(w).deaths, 1, "with many before")
    w = New({ stats = {} })
    w.die("player")
    w.pass(10)
    same(Entry(w).deaths, 1, "the very first one")
    w.game.stats[1501] = "40"
    w.die()
    w.pass(10)
    same(Entry(w).deaths, 1, "a leap is a figure that came late")
    w.die("player")
    w.pass(10)
    same(Entry(w).deaths, 2, "and counts from there")
    -- So many dots a day and no more.
    for _ = 1, 230 do
        w.kill()
        w.pass(4)
    end
    same(#Entry(w).dots, 200, "two hundred dots at the most")
end

-- His own blows out there in a row, until a player kills him: by the game's own count of them, which comes a moment later;
-- none of a lower level, and each player once a day.
do
    local w = New({ level = 58, stats = { [1488] = "97", [1501] = "5" } })
    local function Row() return ("%d, now %d"):format(w.ns.WorldPvp.Spree()) end
    local number = 0
    -- One nobody has seen before, of this level.
    local function One(level)
        number = number + 1
        return { name = "Gruntz" .. string.char(96 + number) .. " Nobody", class = "MAGE", level = level or 58 }
    end
    local function Slay(want, what, ...)
        w.slay(...)
        w.pass(10)
        same(Row(), want, what)
    end
    Slay("1, now 1", "the first: what he had before counts for nothing", One())
    Slay("1, now 1", "a kill with somebody else's blow", One(), "other")
    Slay("1, now 1", "one of a lower level", One(57))
    Slay("2, now 2", "one of a higher one, and the lower one ended nothing", One(60))
    Slay("3, now 3", "one so high that the game does not tell how high", One(-1))
    local again = One()
    Slay("4, now 4", "another", again)
    Slay("4, now 4", "the same one again that day", again)
    for _ = 1, 3 do w.slay(One()) end
    w.slay(One(20))
    w.pass(10)
    same(Row(), "7, now 7", "three at once, and a low one with them")
    -- By his pet; and by the pet of another one.
    w.game.pet = "Pet-0-1-1-1-1-0000000001"
    Slay("8, now 8", "his pet's blow is his", One(), w.game.pet)
    Slay("8, now 8", "another one's pet is not his", One(), "Pet-0-1-1-1-1-0000000002")
    -- One he has not before him: nobody knows how high he was, unless he had picked him out.
    Slay("8, now 8", "one he never picked out", One(), nil, false)
    local seen = One()
    w.game.foe = seen
    w.fire("PLAYER_TARGET_CHANGED")
    w.game.foe = nil
    Slay("9, now 9", "one he had picked out before", seen, nil, false)
    w.game.unseen = true
    Slay("10, now 10", "the game has no word for him, but he is the one picked out", One())
    w.game.unseen = nil
    w.die()
    w.pass(10)
    same(Row(), "10, now 10", "a fall ends nothing")
    w.slay(One())
    w.die("player")
    w.pass(10)
    same(Row(), "11, now 0", "the last one he took with him is of the row that ends")
    Slay("11, now 1", "it begins anew, and the most stays", One())
    local many = 0
    for sign, is in pairs(w.ns.char.wild.killed) do
        many = many + 1
        check(sign == "day" and type(is) == "number" or type(sign) == "number" and is == true, "of whom he killed a number alone is kept")
    end
    same(many, 13, "twelve of them, and the day")
    w = w.again({}, 90000):ready()
    w.pass(20)
    same(Row(), "11, now 1", "it goes on after a night")
    Slay("11, now 2", "and the same one counts again the day after", again)
    w.travel(489)
    w.pass(60)
    w.slay(One())
    w.die("player")
    w.pass(10)
    w.travel(1446)
    w.pass(20)
    same(Row(), "11, now 2", "what happens in a battleground is nothing to it")
    w.game.stats[1488] = tostring(tonumber(w.game.stats[1488]) + 50)
    Slay("11, now 2", "a leap is a figure that came late", One())
    Slay("11, now 3", "and it counts from there", One())
    same(w.ns.Challenges.Figure("spree"), 11, "the challenge has the most")
    -- One of his level who falls in a battleground or a dungeon is none of them, nor is a low one killed right after it taken
    -- for him.
    w.pass(20)
    local Id = w.env.UnitGUID("player")
    local function Falls(one, by)
        w.game.foe = one
        w.fire("PLAYER_TARGET_CHANGED")
        w.fire("PARTY_KILL", by or Id, (w.env.UnitGUID("target")))
        w.game.foe = nil
    end
    w.travel(489)
    Falls(One())
    w.travel(1446)
    Slay("11, now 3", "a kill in a battleground is none out in the world", One(20))
    w.dungeon(209, 77)
    Falls(One())
    w.out()
    Slay("11, now 3", "nor is one in a dungeon", One(20))
    w.travel(1446)
    -- What the game keeps from addons is nobody's: whose blow it was, who fell, or how high he is. It counts for nothing and
    -- ends nothing.
    w.game.pet = nil
    Falls(One(), w.secret("Player-9-Hidden"))
    Slay("11, now 3", "somebody's blow, and nobody knows whose", One(20))
    local hidden = One()
    w.secret("Player-9-" .. hidden.name:gsub(" ", "") .. "")
    Slay("11, now 3", "nobody knows who it was", hidden)
    Slay("11, now 3", "nor how high he was", One(w.secret(61)))
    Slay("11, now 4", "the next one it tells of counts", One())
    w.fire("PARTY_KILL", w.secret(Id), "Player-9-Someone")
    w.fire("PARTY_KILL")
    w.pass(10)
    same(Row() .. " " .. #w.errors, "11, now 4 0", "nothing told, nothing counted, nothing red")
end

-- Where the game tells of nobody's blow, the one he has picked out and who lies dead is taken for the one it killed.
do
    local w = New({ level = 60, silent = true, stats = { [1488] = "97", [1501] = "5" } })
    local function Slay(want, what, name, level, by, picked)
        w.slay({ name = name .. " Nobody", class = "MAGE", level = level }, by, picked)
        w.pass(10)
        same(("%d, now %d"):format(w.ns.WorldPvp.Spree()), want, "silent: " .. what)
    end
    Slay("1, now 1", "one of his level", "Gruntz", 60)
    Slay("1, now 1", "the same one again", "Gruntz", 60)
    Slay("1, now 1", "a lower one", "Mateaa", 59)
    Slay("1, now 1", "somebody else's blow: the game's count of his own stays", "Mateab", 60, "other")
    w.pass(20)
    Slay("1, now 1", "one he has not picked out", "Mateac", 60, nil, false)
    Slay("2, now 2", "another", "Matead", 60)
    -- Once it has told of one, what it tells is all there is.
    w.game.silent = nil
    Slay("3, now 3", "now it tells of him", "Mateae", 60)
    w.game.silent = true
    Slay("3, now 3", "and only of whom it tells", "Mateaf", 60)
end
-- It may tell of blows in a group and not of one alone, or the other way round: each counts in its own way.
for _, first in ipairs({ "alone", "in a group" }) do
    local w = New({ level = 60, stats = { [1488] = "97", [1501] = "5" } })
    local many = 0
    local function Slay(grouped, silent, counts, name)
        w.game.group = grouped and { members = { { name = "Comrade1 Nobody" } } } or nil
        w.game.silent = silent
        w.slay({ name = name .. " Nobody", class = "MAGE", level = 60 })
        w.pass(10)
        many = many + (counts and 1 or 0)
        same((w.ns.WorldPvp.Spree()), many, ("told of one %s; now %s, %s"):format(first, grouped and "in a group" or "alone",
            silent and "silent" or "told"))
    end
    local told = first == "in a group"
    Slay(told, false, true, "Gruntz")
    Slay(told, true, false, "Mateaa")
    Slay(not told, true, true, "Mateab")
    Slay(told, true, false, "Mateac")
    Slay(told, false, true, "Matead")
    Slay(not told, true, true, "Mateae")
    same(#w.errors, 0, "nothing red")
end

-- What a version before 2.3.1 had in a row, whatever their level, is none; it is taken away once.
do
    local w = New({ level = 60, stats = { [1488] = "97" } })
    w.ns.char.wild.fair, w.ns.char.wild.longest, w.ns.char.wild.spree = nil, 60, 12
    w = w.again({}, 5000):ready()
    w.pass(20)
    same(("%d, now %d"):format(w.ns.WorldPvp.Spree()), "0, now 0", "counted in another way: it begins anew")
    w.slay({ name = "Gruntz Nobody", class = "MAGE" })
    w.pass(10)
    w = w.again({}, 5000):ready()
    w.pass(20)
    same(("%d, now %d"):format(w.ns.WorldPvp.Spree()), "1, now 1", "and from then on it stays")
end

------------------------------------------------------------------ duels

local function Duels(w)
    local words = {}
    for _, its in ipairs(w.ns.char.duels) do
        words[#words + 1] = its.result .. " " .. tostring(its.class) .. (its.who and " " .. its.who or "") .. " " .. its.key
    end
    return table.concat(words, ", ")
end

do
    local w = New({ guild = "The Made Up", members = { { name = "Grimtusk Ironjaw", online = true } } })
    w.duel("won", { name = "Stranger Nobody", class = "MAGE", race = "Troll" })
    w.pass(10)
    same(Duels(w), "won MAGE zone:1446", "one won, and no word of whom it was")
    w.duel("lost", { name = "Grimtusk Ironjaw", class = "ROGUE", race = "Orc" })
    w.pass(10)
    same(Duels(w):match(", (.+)$"), "lost ROGUE Grimtusk Ironjaw zone:1446", "and one lost, to one of his guild")
    w.duel("won")
    w.pass(10)
    same(Duels(w):match("([^,]+)$"), " won nil zone:1446", "one against somebody he had not picked out")
    w.duel()
    w.pass(10)
    same(#w.ns.char.duels, 3, "one that was called off is none")
    local all, by = w.ns.WorldPvp.Duels()
    same(all.won .. "-" .. all.lost, "2-1", "his record")
    same(by.MAGE.won .. " " .. by.ROGUE.lost, "1 1", "and against each class")
    w.game.stats[319] = "250"
    same(w.ns.WorldPvp.Duels().won, 250, "by the game's own count, which goes further back")
    w = w.again({}, 5000):ready()
    same(#w.ns.char.duels, 3, "saved")
    same(#w.ns.char.log, 0, "and nothing of them in the history older versions read")
end

-- So many won in a row as a challenge: against his own level or a higher one, the same one once a day.
do
    local w = New({ level = 60, stats = { [319] = "8", [320] = "3" } })
    local function Row() return ("%d, now %d"):format(w.ns.WorldPvp.Fair()) end
    local function Duel(result, name, level, want, what)
        w.duel(result, name and { name = name .. " Nobody", class = "MAGE", level = level })
        w.pass(10)
        same(Row(), want, what)
    end
    Duel("won", "Stranger", 60, "1, now 1", "one of his own level")
    Duel("won", "Stranger", 60, "1, now 1", "the same one again that day")
    Duel("won", "Gruntz", 59, "1, now 1", "a lower one counts for nothing")
    Duel("won", "Mateaa", -1, "2, now 2", "one so high that the game does not tell how high")
    Duel("won", nil, nil, "2, now 2", "one he had not picked out: nobody knows his level")
    Duel("lost", "Comrade1", 40, "2, now 0", "lost to anyone: over")
    Duel("won", "Gruntz", 60, "2, now 0", "beaten that day already, whatever his level was then")
    Duel("won", "Comrade1", 61, "2, now 1", "it begins anew")
    same(w.ns.Teammates.Runs ~= nil and w.ns.Challenges.Figure("streak"), 2, "the challenge has the most")
    local kept = 0
    for sign, is in pairs(w.ns.char.wild.beaten) do
        kept = kept + 1
        check(sign == "day" and type(is) == "number" or type(sign) == "number" and is == true, "of whom he beat a number alone is kept")
    end
    same(kept, 5, "four of them, and the day")
    -- The next day the same ones count again.
    w = w.again({}, 90000):ready()
    w.pass(20)
    same(Row(), "2, now 1", "saved")
    Duel("won", "Stranger", 60, "2, now 2", "the same one a day later")
    Duel("won", "Gruntz", 60, "3, now 3", "and another")
    same(w.ns.char.wild.beaten.day, w.ns.char.duels[#w.ns.char.duels].day, "those of the day before are gone")
    -- How many he has won, and against how many classes, but for those against a lower level: one was.
    same(("%d %d, %d in all"):format(w.ns.WorldPvp.Earned(), select(2, w.ns.WorldPvp.Earned()), w.ns.WorldPvp.Duels().won),
        "16 1, 17 in all", "a lower one is none of them, whoever he had not picked out is")
    w.duel("won", { name = "Mateab Nobody", class = "ROGUE", level = 30 })
    w.pass(10)
    same(("%d %d"):format(w.ns.WorldPvp.Earned()), "16 1", "nor is his class beaten")
    w.duel("won", { name = "Mateac Nobody", class = "ROGUE", level = 60 })
    w.pass(10)
    same(("%d %d"):format(w.ns.WorldPvp.Earned()) .. " " .. w.ns.Challenges.Figure("duels") .. " " .. w.ns.Challenges.Figure("classes"),
        "17 2 17 2", "now it is, and the Milestones have the same")
    -- What the game keeps from addons: of one it does not tell who he is nobody knows that he was beaten that day already;
    -- and one it does not tell the level of is none of the row, nor does he end it, and he is not taken for a lower one.
    local _, run = w.ns.WorldPvp.Fair()
    w.secret("Player-9-MateadNobody")
    for i = 1, 2 do
        w.duel("won", { name = "Matead Nobody", class = "MAGE", level = 60 })
        w.pass(10)
        same(select(2, w.ns.WorldPvp.Fair()), run + i, "nobody knows who he is: " .. i)
    end
    w.duel("won", { name = "Mateae Nobody", class = "PRIEST", level = w.secret(61) })
    w.pass(10)
    same(("%d, %d %d"):format(select(2, w.ns.WorldPvp.Fair()), w.ns.WorldPvp.Earned()), ("%d, 20 3"):format(run + 2), "nor how high he is")
    same(#w.errors, 0, "nothing red")
end

------------------------------------------------------------------ the arena's chest

do
    local w = New({ items = { [18706] = 1 } })
    same(w.ns.WorldPvp.Chests(), 1, "one trinket in the bags is one chest at least")
    w.travel(1434)
    w.walk(1434, "Gurubashi Arena")
    w.marks(18706, 1)
    w.pass(5)
    same(w.ns.char.wild.chests, 1, "one more won in the arena")
    same(w.ns.WorldPvp.Chests(), 2, "two in all")
    w.game.items[18706] = 0
    w.fire("BAG_UPDATE_DELAYED")
    same(w.ns.WorldPvp.Chests(), 1, "the one he saw won, once they are gone")
    w.walk(1434, "Elsewhere")
    w.marks(18706, 1)
    w.pass(5)
    same(w.ns.char.wild.chests, 1, "out of the bank, or anywhere else, it is none")
end

------------------------------------------------------------------ nothing told at all

do
    local ok, why = pcall(function()
        local w = World(addonDir, { bare = true }):load():ready()
        w.fire("PLAYER_DEAD")
        w.fire("DUEL_FINISHED")
        w.fire("PLAYER_TARGET_CHANGED")
        w.fire("BAG_UPDATE_DELAYED")
        w.fire("UPDATE_FACTION")
        w.pass(30)
        same(#w.ns.char.log + #w.ns.char.duels, 0, "no game that tells anything")
        same(w.ns.WorldPvp.Chests(), 0, "no chest")
    end)
    check(ok, "a game that tells nothing at all: " .. tostring(why))
end

print(("pvp wild: %s (%d checks)"):format(failed == 0 and "ok" or failed .. " FAILED", count))
if failed > 0 then os.exit(1) end
