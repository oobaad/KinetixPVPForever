-- His runs through dungeons and raids, as KinetixPVPForever keeps them: which it was, how it goes on and when another begins,
-- the bosses, what it gave, who was in it, and what all of them add up to. Every name in it but the game's own is made up.
-- usage (from the project's folder): lua tests/runs_test.lua KinetixPVPForever [stop]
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
-- All of a table in words, each thing in it by its name's order.
local function Text(its, depth)
    if type(its) ~= "table" then return tostring(its) end
    if (depth or 0) > 6 then return "..." end
    local words = {}
    for key, one in pairs(its) do words[#words + 1] = tostring(key) .. "=" .. Text(one, (depth or 0) + 1) end
    table.sort(words)
    return "{" .. table.concat(words, " ") .. "}"
end
-- What the runs add up to is kept until one of them changes: after all that happens it must be what it is worked out anew.
local wrong = false
local function Kept(w, after)
    local ns = w.own
    if wrong or not ns.char or after == "PLAYER_LOGOUT" then return end
    local function Now()
        local words = { Text(ns.RunTotals.Runs()) }
        for key in pairs(ns.RunTotals.Seen()) do words[#words + 1] = key .. " " .. Text(ns.RunTotals.Of(key)) end
        table.sort(words)
        return table.concat(words, " ")
    end
    local had = Now()
    ns.RunTotals.Anew()
    local now = Now()
    if had == now then return end
    wrong = true
    local at = 1
    while had:sub(at, at) == now:sub(at, at) do at = at + 1 end
    check(false, ("the runs' sums kept, after %s: [%s] for [%s]"):format(after, had:sub(math.max(1, at - 30), at + 60),
        now:sub(math.max(1, at - 30), at + 60)))
end
local function New(game, opt)
    opt = opt or {}
    opt.game = game or {}
    local w = World(addonDir, opt):load():ready()
    w.after = Kept
    w.pass(0.5)                                     -- not on the stroke of a second, where one more or less counts
    return w
end
-- A list of figures in a line, one of lists too: "227@60 228@120".
local function Line(list, sign)
    local words = {}
    for i, its in ipairs(list or {}) do
        local figures = {}
        for k, one in ipairs(type(its) == "table" and its or { its }) do
            if one ~= true and k < 4 then figures[#figures + 1] = tostring(one) end   -- without a kill's pause
        end
        words[i] = table.concat(figures, sign or "@")
    end
    return table.concat(words, " ")
end
-- All runs in a line: "230 [227@60 228@180] 5m; 189 [] 6m".
local function All(w)
    local words = {}
    for i, run in ipairs(w.ns.char.runs) do
        words[i] = ("%d [%s] %dm"):format(run.map, Line(run.kills), math.floor((run.inside or 0) / 60))
    end
    return table.concat(words, "; ")
end
local GRIM = { name = "Grimtusk Ironjaw", class = "SHAMAN", guid = "Player-9-1", role = "HEALER", race = 2, sex = 2 }
local ZUL = { name = "Zulgar Bloodeye", class = "MAGE", guid = "Player-9-2", role = "DAMAGER", race = 8, sex = 3 }
local VEL = { name = "Velka Graves", class = "ROGUE", guid = "Player-9-3", race = 5, sex = 3 }

------------------------------------------------------------------ one run

do
    local w = New({ reputation = { [59] = { 100, 4, 0, 3000 }, [529] = { 0, 4, 0, 3000 } }, role = "TANK" })
    same(#w.ns.char.runs, 0, "none at first")
    w.joins({ GRIM, ZUL }, true)
    w.dungeon(230)
    local run = w.ns.Runs.Now()
    same(run and run.map, 230, "one begins as he goes in")
    same(run.many, 3, "three of them")
    same(run.role .. " " .. run.roles[run.with[1]] .. " " .. run.roles[run.with[2]], "TANK HEALER DAMAGER", "with their roles")
    w.casts()
    same(run.copy, w.game.copy, "the copy by the name of a spell of his")
    w.pass(100)
    w.boss(227, "High Interrogator Gerstahn", 60)
    same(Line(run.kills), "227@160", "a boss killed, once, though the game tells it twice")
    w.boss(228, "Lord Roccor", 60, 34.2)
    same(Line(run.tries), "228@220@35", "one that was not, and how much of it was left")
    w.boss(228, "Lord Roccor", 3, 99)
    same(#run.tries, 1, "a fight of three seconds is no try")
    w.die()
    w.boss(228, "Lord Roccor", 60)
    same(Line(run.kills) .. " " .. run.deaths, "227@160 228@283 1", "killed the next time; one death")
    w.loots(11631, 3)
    w.loots(11111, 1)
    w.loots(11632, 4, 2)
    same(Line(run.loot), "11631 11632", "what is rare or better is kept")
    w.rep(59, 25)
    w.rep(59, 5)
    w.pass(2)
    w.rep(529, 3)
    w.pass(2)
    same(run.rep[59] .. " " .. run.rep[529], "30 3", "the reputation it gave")
    w.joins({ GRIM, ZUL, VEL }, true)
    same(#run.with .. " " .. run.many, "3 4", "one who came later is in it too")
    w.joins({ GRIM }, true)
    same(#run.with .. " " .. run.many, "3 4", "and who leaves was in it")
    w.out()
    check(w.ns.Runs.Now() == nil, "it is over as he goes out")
    same(run.inside, 287, "how long he was in it")
    same(w.ns.char.names["boss:228"], "Lord Roccor", "a boss's name as the game told it")
    -- Back within a while: the same one.
    w.pass(300)
    w.dungeon(230, w.game.copy)
    w.casts()
    w.pass(60)
    w.boss(229, "Houndmaster Grebmar", 60)
    same(All(w), "230 [227@160 228@283 229@707] 4m", "back after five minutes: the same run, its time with those")
    w.out()
    same(run.inside, 407, "and how long he was in it, both times together")
    -- After longer it goes on too, but the time outside is none of its own.
    w.pass(1200)
    w.dungeon(230, w.game.copy)
    w.casts()
    w.boss(230, "Ring of Law", 60)
    same(Line(run.kills), "227@160 228@283 229@707 230@767", "after twenty minutes: these are no part of it")
    same(run.pause, 1200, "as is kept")
end

------------------------------------------------------------------ another one

do
    local w = New()
    w.dungeon(189)
    w.casts()
    w.boss(448, "Herod", 60)
    w.out()
    w.pass(60)
    w.dungeon(189)
    w.casts()
    w.pass(30)
    w.boss(448, "Herod", 60)
    w.out()
    same(All(w), "189 [448@60] 1m; 189 [448@90] 1m", "another copy is another run, however soon")
    check(w.ns.char.runs[1].pause == nil and w.ns.char.runs[1].copy ~= w.ns.char.runs[2].copy, "each with its own number")
    -- He was in it alone, and goes in again right after it with two: the first one stays as it was.
    w = New({ level = 48 })
    w.dungeon(209)
    w.casts()
    w.boss(600, "Chief Ukorz Sandscalp", 60)
    w.out()
    w.joins({ { name = GRIM.name, class = GRIM.class, guid = GRIM.guid, role = "HEALER", level = 60 }, ZUL }, true)
    w.pass(30)
    w.dungeon(209)
    w.casts()
    local one, two = w.ns.char.runs[1], w.ns.char.runs[2]
    same(("%d %s %s %s"):format(one.many, one.high, tostring(one.with), tostring(one.roles)), "1 48 nil nil", "alone, and still so")
    same(("%d %s %d %s"):format(two.many, two.high, #two.with, two.roles[two.with[1]]), "3 60 2 HEALER", "with two, one of them level 60")
    -- The other way round: those who are gone were in the first one, and are not in the next.
    w.boss(600, "Chief Ukorz Sandscalp", 60)
    w.out()
    w.joins(nil)
    w.pass(30)
    w.dungeon(209)
    w.casts()
    two = w.ns.char.runs[2]
    local three = w.ns.char.runs[3]
    same(("%d %d / %d %s"):format(two.many, #two.with, three.many, tostring(three.with)), "3 2 / 1 nil", "alone again")
    -- In the first one he cast no spell: the next one's number is known at once, and that it is another run once a boss
    -- comes that was dead already. It keeps its number, the first one has none.
    w = World(addonDir):load():ready()
    w.dungeon(189)
    w.boss(448, "Loksey", 60)
    w.pass(60)
    w.out()
    w.pass(60)
    w.dungeon(189)
    w.casts()
    local number = w.game.copy
    w.boss(448, "Loksey", 30)
    w.pass(5)
    same(#w.ns.char.runs, 2, "a boss dead already, in a copy with a number: another run")
    same(tostring(w.ns.char.runs[1].copy) .. " " .. tostring(w.ns.char.runs[2].copy), "nil " .. number, "whose number that is")
    same(#w.ns.char.runs[2].kills, 1, "and whose kill")
    -- Where his spells' names do not tell it: as a boss is fought that was dead.
    w = New({ noCopies = true })
    w.dungeon(189)
    w.casts()
    w.boss(448, "Herod", 60)
    w.out()
    w.pass(60)
    w.dungeon(189)
    w.casts()
    w.pass(30)
    same(#w.ns.char.runs, 1, "without them it goes on at first")
    w.boss(448, "Herod", 60)
    same(All(w), "189 [448@60] 1m; 189 [448@90] 0m", "until one fights again who was dead")
    w.out()
    same(All(w), "189 [448@60] 1m; 189 [448@90] 1m", "and that one has its own time")
    -- And as the game says that it was reset.
    w.fire("CHAT_MSG_SYSTEM", "Scarlet Monastery has been reset.")
    w.pass(30)
    w.dungeon(189)
    same(#w.ns.char.runs, 3, "once it was reset the next one is another")
    w.boss(446, "Houndmaster Loksey", 60)
    w.out()
    -- After half an hour another one; the same by its number until some hours later.
    w.pass(2000)
    w.dungeon(189)
    w.boss(446, "Houndmaster Loksey", 60)
    same(#w.ns.char.runs, 4, "after half an hour another one")
    w = New()
    w.dungeon(249)
    w.casts()
    w.boss(1084, "Onyxia", 200, 60)
    w.out()
    w.pass(4000)
    w.dungeon(249, w.game.copy)
    same(#w.ns.char.runs, 2, "after an hour it is taken for another one")
    w.casts()
    same(#w.ns.char.runs, 1, "until its number tells it is the same")
    w.boss(1084, "Onyxia", 200)
    same(Line(w.ns.char.runs[1].kills) .. " " .. w.ns.char.runs[1].pause, "1084@400 4000", "the hour is no part of it")
    -- A look inside is none.
    w = New()
    w.dungeon(43)
    w.pass(120)
    w.out()
    same(#w.ns.char.runs, 0, "a look inside is no run")
    check(w.ns.char.run == nil, "and none goes on")
    w.dungeon(43)
    w.pass(3000)
    w.out()
    same(#w.ns.char.runs, 0, "nor is a long stay in which nothing happened at all")
    check(w.ns.char.run == nil, "and none of that goes on")
    w.dungeon(43)
    w.pass(200)
    w.earns(7)
    w.pass(200)
    w.out()
    same(#w.ns.char.runs, 1, "five minutes are one with no more than a few copper")
    -- From one straight into another.
    w.dungeon(36)
    w.boss(2741, "Rhahk'Zor", 30)
    w.dungeon(33)
    same(All(w), "43 [] 6m; 36 [2741@30] 0m; 33 [] 0m", "one after another")
    -- A battleground is none, nor is the world.
    w.travel(489)
    w.pass(500)
    w.fire("ENCOUNTER_END", 1, "Somebody", 1, 5, 1, {})
    w.travel(1446)
    w.pass(500)
    same(#w.ns.char.runs, 2, "a battleground is no run, and a look inside is gone")
end

------------------------------------------------------------------ over a reload, and a login

do
    local w = New({ xp = { 400, 1000 }, level = 20 })
    w.dungeon(43)
    w.casts()
    w.boss(586, "Lord Cobrahn", 60)
    w.gains(500)
    w.gains(700)
    same(w.ns.char.runs[1].xp .. " " .. w.game.level, "1200 21", "the experience of a level gained in it")
    local inside, copy = w.game.inside, w.game.copy
    w = w.again({ inside = inside, copy = copy }, 20)
    w:ready(true)
    w.casts()
    w.boss(585, "Lady Anacondra", 60)
    same(All(w), "43 [586@60 585@160] 1m", "the interface loaded anew: the same run")
    w.gains(50)
    w.out()
    same(w.ns.char.runs[1].xp, 1250, "and what comes later is its own too")
    same(w.ns.char.runs[1].inside, 140, "with the time of both")
    -- Logged in again the next day, still inside: another run.
    w = New()
    w.dungeon(3052)
    w.casts()
    w.boss(4001, "Chillhowl", 100)
    copy = w.game.copy
    w = w.again({ inside = w.game.inside, copy = copy + 1 }, 80000)
    w:ready()
    w.casts()
    w.boss(4002, "Khalith the Dreadspinner", 100)
    same(All(w), "3052 [4001@100] 1m; 3052 [4002@120] 0m", "the next evening is another run")
end

------------------------------------------------------------------ the bosses' numbers and names

do
    local w = New()
    w.dungeon(3052)
    w.boss(4003, "Ravus", 100)
    local boss = w.ns.Dungeons.Boss(4003)
    same(boss and boss.name, "Ravus and Darlissa", "one without a number is known by his name")
    same(w.ns.db.fights[4003].map, 3052, "and by his number from then on")
    w.boss(4004, "Somebody Else", 100)
    check(w.ns.Dungeons.Boss(4004) == nil, "one that is none of them is none")
    same(w.ns.Dungeons.BossName(4004), "Somebody Else", "but has the name the game told")
    w = w.again({}, 100)
    w:ready()
    same(w.ns.Dungeons.Boss(4003).name, "Ravus and Darlissa", "after a login too")
    same(w.ns.Dungeons.BossName(1084), "Onyxia", "one never fought has his name in English")
    -- Names of places in another tongue, as the game has them.
    w = New({ tongue = "deDE", activities = { [811] = { "Schwarzfelstiefen", 5, "BRT" }, [816] = false },
        places = { [2981] = "Der Hyjal", [189] = "Das Scharlachrote Kloster" } })
    local D = w.ns.Dungeons
    same(D.Name("run:811") .. ", " .. D.Name("run:811", true), "Schwarzfelstiefen, BRT", "as the game's group finder has it")
    same(D.Name("run:2981"), "Der Hyjal", "or its map")
    same(D.MapName(189), "Das Scharlachrote Kloster", "the whole of one with parts too")
    same(D.Name("run:816"), "Stratholme", "what has no name there has its map's")
    w = New()
    D = w.ns.Dungeons
    same(D.Name("run:828") .. ", " .. D.Name("run:828", true) .. ", " .. D.MapName(189),
        "Scarlet Cathedral, SM Cathedral, Scarlet Monastery", "in English by their own words")
    -- Each boss once, each dungeon with a last one, and the levels in order.
    local seen, places = {}, 0
    for _, its in ipairs(D.LIST) do
        places = places + 1
        check(its.last ~= nil and not its.last.extra, its.name .. " has a last boss")
        check(its.low <= its.high and its.usual > 0, its.name .. " has levels and bosses")
        for _, one in ipairs(its.bosses) do
            check(one.id == 0 or not seen[one.id], one.name .. " is there once")
            seen[one.id] = true
            check(one.name:find("^%u") and not one.name:find("%s$"), "a name: " .. one.name)
        end
        -- What is cut out of its painting lies within the part of the file that has one.
        local face = w.ns.Art.Face(its.key)
        local across, middle, high = table.unpack(face.cut)
        for _, part in ipairs({ { middle - high / 2, middle + high / 2 }, { face.wide[2], face.wide[3] }, face.open }) do
            check(part[1] > 0.16 and part[2] < 0.86 and part[1] < part[2], its.name .. "'s painting lies in its file")
        end
        check(across > 0 and across < 1, its.name .. "'s middle, too")
    end
    same(places, 39, "all of them")
    -- Whom they are for.
    local function Keys(list)
        local words = {}
        for i, its in ipairs(list) do words[i] = its.short end
        return table.concat(words, ", ")
    end
    local raids, now, past, ahead = D.For(60)
    same(Keys(raids), "Barrow Deeps, Hyjal, Onyxia", "the raids there are")
    same(Keys(now), "UBRS, Scholomance, Strat Main, Strat Service, DM West, DM North, LBRS, DM East, BRD, Sunken Temple",
        "the dungeons for level 60")
    same(#past .. " " .. #ahead, "20 0", "all others are behind him")
    raids, now, past, ahead = D.For(20, { ["run:839"] = true })
    same(Keys(raids), "Barrow Deeps, Hyjal, Onyxia, Molten Core", "one to come stands there once he was in it")
    same(Keys(now), "Shadowfang, Deadmines, Wailing Caverns, Lordaeron, Thanes", "those for level 20")
    same(#past .. " " .. ahead[1].short, "1 Blackfathom", "the one behind him, and the next one")
end

------------------------------------------------------------------ what they add up to

do
    local w = New({ stats = {} })
    local function Clear(map, bosses, wait, die)
        w.dungeon(map)
        w.casts()
        w.pass(wait or 0)
        for _, id in ipairs(bosses) do w.boss(id, "Boss " .. id, 60) end
        if die then w.die() end
        w.out()
        w.pass(100)
    end
    Clear(189, { 446, 447 }, 600)
    Clear(189, { 446, 447 }, 300, true)
    Clear(189, { 446 })
    Clear(189, { 447 }, 10)
    Clear(189, { 448 })
    local C = w.ns.RunTotals
    local library = C.Of("run:829")
    same(library.runs .. " " .. library.cleared, "4 3", "the Library four times, cleared three times")
    same(library.best .. " " .. library.fastest, "70 4", "the best time")
    same(library.kills[1] .. " " .. library.kills[2], "3 3", "each boss of it")
    same(library.deaths, 1, "and one death")
    same(C.Of("run:827").cleared .. " " .. tostring(C.Of("run:805")), "1 nil", "the Armory once, the Graveyard never")
    same(C.Run(1).name .. " " .. C.Run(1).dead .. " of " .. C.Run(1).of, "Scarlet Library 2 of 2", "one run")
    same(tostring(C.Run(3).cleared) .. " " .. C.Run(3).dead, "nil 1", "one that was not cleared")
    -- A time counts only where half of its bosses died in it; not the King's with his tribute.
    Clear(230, { 2790 }, 100)
    same(C.Of("run:811").cleared .. " " .. tostring(C.Of("run:811").best), "1 nil", "called in for the last one: no time")
    Clear(429, { 368 }, 100)
    same(C.Of("run:815").cleared .. " " .. tostring(C.Of("run:815").best), "1 160", "the tribute has one")
    -- Two parts in one go.
    Clear(229, { 267, 268, 275, 3062, 3069 })
    same(C.Of("run:812").cleared .. " " .. C.Of("run:837").cleared, "1 1", "both halves of the Spire in one run")
    same(C.Run(8).key .. " " .. C.Run(8).name, "run:812 Lower Blackrock Spire", "it is the one more bosses died in")
    -- Those met only at times are none of all there are.
    Clear(329, { 484, 2800 })
    same(C.Run(9).dead .. " of " .. C.Run(9).of .. ", " .. C.Run(9).parts["run:1603"].extra, "1 of 6, 1", "a rare one besides")
    -- One that is none of ours, and one of parts where nothing died.
    w.dungeon(9999)
    w.pass(400)
    w.earns(5)
    w.out()
    same(C.Run(10).name .. " " .. tostring(C.Run(10).key), "Somewhere Else nil", "one the addon does not know")
    w.dungeon(429)
    w.pass(400)
    same(C.Run(11).name .. " " .. tostring(C.Run(11).on), "Dire Maul true", "one with parts, as long as nothing tells which")
    w.out()
    -- The game's own count.
    same(select(1, C.Cleared("run:811")), 1, "as the log has it")
    w.game.stats[1095] = "12"
    local ever, whole = C.Cleared("run:811")
    same(ever .. " " .. tostring(whole), "12 true", "or as the game counts, where it knows of more")
    w.game.stats[1095] = "0"
    same(select(1, C.Cleared("run:811")), 1, "never fewer than the log")
end

------------------------------------------------------------------ what is dead this week

do
    local bosses = { "Chillhowl", "Khalith the Dreadspinner", "Amethrax" }
    local w = New({ saves = { { map = 3052, left = 200000, dead = { Chillhowl = true }, bosses = bosses } } })
    local lock = w.ns.Lockouts.Of("run:3052")
    same(lock and lock.dead .. " of " .. lock.of, "1 of 3", "what he is saved to")
    same(lock.bosses[1].name .. " " .. tostring(lock.bosses[1].dead) .. " " .. tostring(lock.bosses[2].dead),
        "Chillhowl true false", "and who is dead there")
    check(math.abs(lock.reset - (w.server + 200000)) <= 25, "until when")
    check(w.ns.Lockouts.Of("run:838") == nil and w.ns.Lockouts.Of("run:811") == nil, "nothing of any other")
    local asked = w.raidsAsked
    w.dungeon(3052)
    w.boss(4002, "Khalith the Dreadspinner", 60)
    w.pass(10)
    check(w.raidsAsked >= asked + 3, "asked again as a boss died")
    same(w.ns.Lockouts.Of("run:3052").dead, 2, "and it is dead for the week")
    w = New({ saves = { { map = 249, left = 0, dead = { Onyxia = true }, bosses = { "Onyxia" } } } })
    check(w.ns.Lockouts.Of("run:838") == nil, "one that is over is none")
end

------------------------------------------------------------------ a game that tells nothing

do
    local w = World(addonDir, { bare = true }):load():ready()
    w.fire("ENCOUNTER_START", 227, "Somebody", 1, 5)
    w.fire("ENCOUNTER_END", 227, "Somebody", 1, 5, 1, {})
    w.fire("NAME_PLATE_UNIT_ADDED", "nameplate1")
    w.fire("CHAT_MSG_LOOT", "You receive loot: nothing.")
    w.fire("PLAYER_XP_UPDATE", "player")
    w.fire("UPDATE_FACTION")
    w.fire("UPDATE_INSTANCE_INFO")
    w.fire("CHAT_MSG_SYSTEM", "Something has been reset.")
    same(#w.ns.char.runs, 0, "no run where the game tells nothing")
    same(w.ns.Dungeons.Name("run:811"), "Blackrock Depths", "their names all the same")
end
------------------------------------------------------------------ the gold

do
    local w = New({ gold = 50, strange = { [4404] = true } })
    local ns = w.ns
    w.earns(1000)
    w.dungeon(209)
    w.casts()
    local run = ns.Runs.Now()
    same(run.coins, 0, "no gold yet: what he had before is none of it")
    w.earns(1234)
    w.earns(66)
    same(run.coins, 1300, "coins, added up")
    w.loots(4401, 0, nil, 250)
    w.loots(4402, 1, 5, 120)
    w.loots(4403, 3, nil, 21500)
    same(run.worth, 250 + 600 + 21500, "what a vendor gives for what he looted, each of several")
    same(Line(run.loot), "4403", "gray and white ones are not kept by name")
    w.loots(4404, 2, 2, 5000)
    same(run.worth, 22350, "of one the game has yet to tell of nothing")
    w.named()
    same(run.worth, 32350, "and all of it once it has")
    w.loots(4405, 0, nil, 0)
    w.loots(4406, 3, nil, 0)
    same(run.worth, 32350, "one that nobody buys")
    -- What a vendor or somebody else hands him is no gold of the run: the loot sold there was counted as he got it.
    w.fire("MERCHANT_SHOW")
    w.earns(22350)
    w.fire("MERCHANT_CLOSED")
    w.pass(1)
    w.earns(100)
    w.pass(2)
    w.fire("TRADE_SHOW")
    w.earns(50000)
    w.fire("TRADE_CLOSED")
    w.pass(3)
    same(run.coins, 1300, "gold from a vendor and from a trade does not count")
    w.earns(-9000)
    w.earns(700)
    same(run.coins, 2000, "what he spends is not taken off, and what comes after that counts")
    local its = ns.RunTotals.Run(1)
    same(its.gold .. " " .. its.coins .. " " .. its.worth, "34400 2000 32400", "to a whole silver, both parts and all")
    local sum = ns.RunTotals.Of("run:808")
    same(sum.golden .. " " .. sum.gold, "0 0", "the run that goes on is in no average yet")
    w.boss(600, "Chief Ukorz Sandscalp", 60)
    same(ns.RunTotals.Of("run:808").golden, 1, "but once it is cleared")
    w.pass(400)
    w.out()
    w.earns(80000)
    same(run.coins, 2000, "gold outside is none of it")
    w.pass(60)
    w.dungeon(209, w.game.copy)
    w.casts()
    w.earns(300)
    same(run.coins, 2300, "back in the same one it goes on")
    w.out()
    -- The next one is another; what the first gave stays with it.
    w.dungeon(209)
    w.casts()
    w.earns(90000)
    w.pass(120)
    w.out()
    same(#ns.char.runs .. " " .. ns.char.runs[2].coins, "2 90000", "two minutes in which nothing died, but with gold: a run")
    sum = ns.RunTotals.Of("run:808")
    same(sum.golden .. " " .. sum.gold .. " " .. sum.most .. " " .. sum.richest, "2 124700 90000 2",
        "all of it, how many runs that is, the most there was, and in which")
    -- A run from before gold was written down is in no average, and stays without.
    ns.char.runs[1].coins, ns.char.runs[1].worth = nil, nil
    ns.RunTotals.Anew()
    sum = ns.RunTotals.Of("run:808")
    same(sum.runs .. " " .. sum.golden .. " " .. sum.gold, "2 1 90000", "an older run counts as a run, not for the gold")
end
do
    local w = New({ gold = 1 })
    w.dungeon(209)
    w.casts()
    w.earns(9000)
    w.pass(120)
    w.out()
    same(#w.ns.char.runs, 0, "a look in that gave less than a gold is none")
    w.dungeon(209)
    local run = w.ns.Runs.Now()
    run.coins = nil                                 -- one that was going on as the addon came to write it down
    w.earns(5000)
    w.loots(4401, 0, nil, 250)
    same(tostring(run.coins) .. tostring(run.worth), "nilnil", "of one that had begun before there is none, not a part of it")
end

-- Over a reload in it, and with the game left and come back to: what he has by then is no gain, what comes after it is.
do
    local w = New({ gold = 50 })
    w.joins({ GRIM }, true)
    w.dungeon(209)
    w.casts()
    w.earns(400)
    w.loots(4401, 0, nil, 250)
    for _, gap in ipairs({ 5, 100 }) do
        w = w.again(nil, gap).ready()
        w.pass(5)
        w.earns(300)
        w.loots(4401, 0, nil, 250)
    end
    local run = w.ns.Runs.Now()
    same(#w.ns.char.runs .. " " .. run.coins .. " " .. run.worth, "1 1000 750", "the same run, and all it gave")
    same(w.ns.Runs.Parts().watching, true, "who is with him is still looked at")
end

------------------------------------------------------------------ who fell, and how high the highest is

do
    local w = New({ level = 45 })
    w.joins({ { name = "Grimtusk Ironjaw", class = "SHAMAN", guid = "Player-9-1", level = 47 },
        { name = "Zulgar Bloodeye", class = "MAGE", guid = "Player-9-2", level = 52 } }, true)
    w.dungeon(209)
    local run = w.ns.Runs.Now()
    same(run.high .. " " .. run.level, "52 45", "the highest level there is in the group")
    w.pass(5)
    same(run.fell, 0, "nobody has died")
    w.boss(595, "Antu'sul", 10)
    w.game.fallen = { ["Zulgar Bloodeye"] = true }
    w.pass(5)
    same(run.fell, 1, "one has, and is counted once")
    w.boss(596, "Theka the Martyr", 10)
    w.game.fallen = nil
    w.pass(3)
    w.game.fallen = { ["Zulgar Bloodeye"] = true, ["Grimtusk Ironjaw"] = true }
    w.pass(3)
    same(run.fell, 3, "again, and another one")
    w.game.fallen, w.game.far = nil, { ["Zulgar Bloodeye"] = true }
    w.pass(3)
    w.game.fallen = { ["Zulgar Bloodeye"] = true }
    w.pass(3)
    same(run.fell, 3, "who is too far away to be seen may have died elsewhere")
    w.game.fallen, w.game.far = nil, nil
    w.game.dead = true
    w.boss(597, "Witch Doctor Zum'rah", 10)
    w.game.dead = false
    w.boss(600, "Chief Ukorz Sandscalp", 10)
    local alive = {}
    for i, kill in ipairs(run.kills) do alive[i] = kill[3] and "yes" or "no" end
    same(table.concat(alive, " "), "yes no no yes", "whether everyone was alive as a boss died, he too")
    w.out()
    same(w.ns.Runs.Parts().watching, true, "one more look is on its way as he goes out")
    w.pass(3)
    same(w.ns.Runs.Parts().watching, false, "and that is the last")
end

-- What the game keeps to itself is left alone.
do
    local w = New()
    w.dungeon(230)
    w.fire("ENCOUNTER_START", w.secret(227), w.secret("Somebody"), 1, 5)
    w.fire("ENCOUNTER_END", w.secret(227), w.secret("Somebody"), 1, 5, w.secret(1), w.secret({}))
    w.fire("CHAT_MSG_LOOT", w.secret("You receive loot: something."))
    same(Line(w.ns.char.runs[1].kills), "", "a fight nobody may know of is none")
end

------------------------------------------------------------------ two of them, one after the other

-- What a run was: its bosses, and what it gave.
local function Whole(run)
    return ("[%s] %s gold %d+%d xp %s loot [%s] deaths %s fell %s"):format(Line(run.kills), run.tries and Line(run.tries) or "-",
        run.coins or 0, run.worth or 0, tostring(run.xp), Line(run.loot), tostring(run.deaths), tostring(run.fell))
end
-- Another one leads, who tells nobody that he reset it. told: whether his spells tell the copy.
for _, told in ipairs({ true, false }) do
    local w = New({ noCopies = not told, level = 38, xp = { 0, 90000 },
        reputation = { [59] = { 100, 4, 0, 3000 }, [529] = { 0, 4, 0, 3000 } } })
    local how = told and "told by his spells: " or "told by nothing: "
    local mate = { name = ZUL.name, class = ZUL.class, guid = ZUL.guid, level = 38 }
    w.joins({ mate }, false)
    w.dungeon(189)
    w.casts()
    w.pass(300)
    w.boss(446, "Houndmaster Loksey", 60)
    w.boss(447, "Arcanist Doan", 60)
    w.earns(4000)
    w.loots(5001, 3, nil, 20000)
    w.gains(3000)
    w.rep(59, 50)
    w.out()
    w.pass(60)
    w.dungeon(189)
    w.pass(20)
    w.gains(500)                                    -- before he does anything there
    w.rep(59, 20)
    w.rep(529, 5)
    w.casts()
    w.earns(700)
    w.loots(5002, 3, nil, 10000)
    w.boss(448, "Herod", 20)                        -- one that was alive in the first
    mate.dead = true
    w.game.fallen = { [ZUL.name] = true }
    w.pass(3)
    w.game.fallen = nil
    w.pass(3)
    w.die()
    w.out()
    w.pass(60)
    w.dungeon(189, w.game.copy)
    w.casts()
    w.boss(446, "Houndmaster Loksey", 30, 40)
    w.boss(446, "Houndmaster Loksey", 60)
    w.boss(447, "Arcanist Doan", 60)
    w.out()
    w.pass(5)
    local runs = w.ns.char.runs
    same(#runs, 2, how .. "two runs, not one")
    same(Whole(runs[1]), "[446@360 447@420] - gold 4000+20000 xp 3000 loot [5001] deaths nil fell 0", how .. "the first one")
    same(Whole(runs[2]), "[448@40 446@196 447@256] 446@136@40 gold 700+10000 xp 500 loot [5002] deaths 1 fell 1",
        how .. "the second, with all since he went in")
    same(Text(runs[1].rep) .. " " .. Text(runs[2].rep), "{59=50} {529=5 59=20}", how .. "the reputation of each")
    same(runs[2].at - runs[1].at, 480, how .. "which began then")
    same(runs[2].inside, 196, how .. "and how long he was in it")
    same(runs[1].inside, 420, how .. "as in the first")
    local sum = w.ns.RunTotals.Of("run:829")
    same(("%d %d %d %d %d %d"):format(sum.runs, sum.cleared, sum.best, sum.fastest, sum.most, sum.deaths), "2 2 216 2 24000 1",
        how .. "what they add up to")
end
-- The interface loaded anew in the second one, before a boss of it died; and a break in it.
for _, gap in ipairs({ 10, 900 }) do
    local w = New({ noCopies = true, level = 60 })
    w.dungeon(289)
    w.pass(300)
    w.boss(2801, "Darkmaster Gandling", 60)
    w.out()
    w.pass(120)
    w.dungeon(289)
    w.pass(400)
    w.earns(10000)
    w = w.again(nil, gap).ready(nil, true)
    w.pass(200)
    w.boss(2801, "Darkmaster Gandling", 60)
    w.pass(40)
    w.out()
    w.pass(5)
    local runs = w.ns.char.runs
    same(#runs .. " " .. Line(runs[1].kills) .. " / " .. Line(runs[2].kills), "2 2801@360 / 2801@" .. 680 + (gap < 600 and gap or 0),
        "loaded anew in the second: it began as he went in")
    same(runs[1].coins .. " " .. runs[2].coins .. " " .. tostring(runs[2].pause), "0 10000 " .. tostring(gap > 600 and gap or nil),
        "with its gold, and its own break")
    same(runs[2].inside, 720, "and the time in it, before that and after")
end
-- It has been reset: told by the game's own name for the map, which is not always the one here.
for _, its in ipairs({ { 189, 446, 447 }, { 36, 2741, 2742 }, { 109, 3582, 3588 }, { 9999, 11, 12 } }) do
    local w = New({ noCopies = true, level = 50 })
    w.dungeon(its[1])
    w.boss(its[2], "Somebody", 60)
    w.out()
    w.pass(30)
    w.fire("CHAT_MSG_SYSTEM", "Somewhere Nobody Was has been reset.")
    check(not w.ns.char.run.over, "another one's reset is none of its own")
    w.fire("CHAT_MSG_SYSTEM", w.secret("Something nobody may know of has been reset."))
    w.fire("CHAT_MSG_SYSTEM", w.env.GetRealZoneText(its[1]) .. " has been reset.")
    w.dungeon(its[1])
    w.boss(its[3], "Somebody Else", 60)
    same(#w.ns.char.runs, 2, w.env.GetRealZoneText(its[1]) .. " reset: the next one is another run")
end
-- Through the wrong door and back, or a few things done in another: the first one goes on.
for _, told in ipairs({ true, false }) do
    local w = New({ noCopies = not told, level = 60 })
    w.dungeon(289)
    w.casts()
    local copy = w.game.copy
    w.boss(2804, "Jandice Barov", 60)
    w.earns(20000)
    w.out()
    w.pass(20)
    w.dungeon(230)
    w.pass(10)
    w.out()
    w.pass(30)
    w.dungeon(289, copy)
    w.casts()
    w.boss(2801, "Darkmaster Gandling", 60)
    w.out()
    same(All(w), "289 [2804@60 2801@180] 2m", "through the wrong door in between: one run")
    if told then
        w.pass(20)
        w.dungeon(230)
        w.casts()
        w.boss(227, "High Interrogator Gerstahn", 60)
        w.out()
        w.pass(20)
        w.dungeon(289, copy)
        w.casts()
        w.pass(100)
        w.boss(2807, "Lord Alexei Barov", 60)
        w.out()
        same(All(w), "289 [2804@60 2801@180 2807@340] 4m; 230 [227@60] 1m", "a while in another in between: the same by its number")
    end
end

------------------------------------------------------------------ several parts of one in one go

do
    local w = New({ level = 40 })
    local ns = w.ns
    local function Of(key)
        local sum = ns.RunTotals.Of(key)
        return ("%d/%d best %s gold %s/%s deaths %d lost %d"):format(sum.cleared, sum.runs, tostring(sum.best), sum.golden, sum.gold,
            sum.deaths, sum.tries)
    end
    w.dungeon(189)
    w.casts()
    w.pass(480)
    w.earns(10000)
    w.boss(446, "Houndmaster Loksey", 60)
    w.boss(447, "Arcanist Doan", 60)
    w.die()
    w.out()
    w.pass(60)
    w.dungeon(189, w.game.copy)
    w.casts()
    w.pass(540)
    w.earns(30000)
    w.boss(450, "High Inquisitor Whitemane", 30, 50)
    w.boss(450, "High Inquisitor Whitemane", 60)
    w.die()
    w.out()
    w.pass(5)
    same(Of("run:829"), "1/1 best 600 gold 0/0 deaths 0 lost 0", "the first part: its own time, and no gold, as nothing tells whose")
    same(Of("run:828"), "1/1 best 690 gold 0/0 deaths 2 lost 1", "the second: from the last boss of the first on")
    local one = ns.RunTotals.Run(1)
    same(#one.all .. " " .. tostring(one.several) .. " " .. one.gold .. " " .. one.late, "2 true 40000 1", "both of one run")
    same(one.parts["run:829"].deaths .. " " .. one.parts["run:828"].deaths, "0 1", "and where he died")
    local had = {}
    for _, key in ipairs({ "cleared", "kinds", "flawless", "full", "unhurt", "day" }) do
        had[#had + 1] = key .. " " .. ns.Challenges.Figure(key)
    end
    same(table.concat(had, ", "), "cleared 2, kinds 2, flawless 1, full 2, unhurt 1, day 2", "each a dungeon of its own")
    -- The Main Gate halfway, and then the Service Entrance to its end: that one was cleared.
    w = New({ level = 60 })
    w.dungeon(329)
    for i, id in ipairs({ 472, 473, 474, 476, 482, 483, 484 }) do w.boss(id, "Boss " .. i, 60) end
    w.out()
    w.pass(5)
    one = w.ns.RunTotals.Run(1)
    same(one.key .. " " .. tostring(one.cleared) .. " " .. one.time, "run:1603 true 180", "named for the part that was cleared")
    same(w.ns.Challenges.Figure("unhurt") .. " " .. w.ns.Challenges.Figure("full"), "1 0", "which counts")
    -- Only lost fights: they tell which part it was.
    w = New({ level = 60 })
    w.dungeon(229)
    w.boss(3062, "Pyroguard Emberseer", 60, 20)
    w.pass(300)
    w.out()
    same(w.ns.RunTotals.Run(1).key .. " " .. w.ns.RunTotals.Of("run:837").tries, "run:837 1", "a part known by a lost fight")
end

------------------------------------------------------------------ once its last boss is dead

do
    local w = New({ level = 60 })
    local ns = w.ns
    local function Has()
        local had = {}
        for _, key in ipairs({ "cleared", "solo", "few", "people", "unhurt", "flawless", "day" }) do
            had[#had + 1] = key .. " " .. ns.Challenges.Figure(key)
        end
        return table.concat(had, ", ")
    end
    local ALONE = "cleared 1, solo 1, few 1, people 0, unhurt 1, flawless 1, day 1"
    w.dungeon(289)
    w.casts()
    for i, boss in ipairs(ns.Dungeons.Get("run:797").bosses) do w.boss(boss.id, "Boss " .. i, 60) end
    w.pass(5)
    same(Has(), ALONE, "alone through it")
    w.joins({ GRIM, ZUL, VEL }, true, true)
    w.pass(5)
    w.die()
    w.game.fallen = { [ZUL.name] = true }
    w.pass(3)
    w.out()
    w.pass(5)
    same(Has(), ALONE, "who comes after that, and dies on the way out, takes nothing away")
    same(ns.char.runs[1].many .. " " .. tostring(ns.char.runs[1].with), "1 nil", "nor was he in it")
    same(ns.char.runs[1].deaths, 1, "that he died there is told all the same")
    -- 48 in one for that level, and then invited by one of level 60.
    w = New({ level = 48 })
    ns = w.ns
    w.dungeon(209)
    w.casts()
    for i, boss in ipairs(ns.Dungeons.Get("run:808").bosses) do w.boss(boss.id, "Boss " .. i, 60) end
    local before = Has()
    w.joins({ { name = ZUL.name, class = ZUL.class, guid = ZUL.guid, level = 60 } }, true)
    w.pass(3)
    same(Has() .. " " .. ns.char.runs[1].high, before .. " 48", "nor does one of a higher level")
    -- Unless another boss is fought with them, whose part is theirs too; the first stays as it was.
    w = New({ level = 38 })
    ns = w.ns
    w.dungeon(189)
    w.casts()
    w.boss(446, "Houndmaster Loksey", 60)
    w.boss(447, "Arcanist Doan", 60)
    w.joins({ { name = ZUL.name, class = ZUL.class, guid = ZUL.guid, level = 60 } }, true)
    w.pass(60)
    w.boss(450, "High Inquisitor Whitemane", 60)
    local one = ns.RunTotals.Run(1)
    same(one.parts["run:829"].many .. "/" .. one.parts["run:829"].high .. " " .. one.parts["run:828"].many .. "/"
        .. one.parts["run:828"].high, "1/38 2/60", "how many and how high they were by the end of each part")
    same(tostring(ns.RunTotals.Trivial(one.run, "run:829")) .. " " .. tostring(ns.RunTotals.Trivial(one.run, "run:828")),
        "false true", "only the second was too easy")
    same(ns.Challenges.Figure("cleared") .. " " .. ns.Challenges.Figure("unhurt"), "1 1", "and only the first counts")
end

------------------------------------------------------------------ to the last second, and when it was

do
    local w = New({ level = 60, reputation = { [529] = { 3000, 5, 3000, 9000 } } })
    w.dungeon(329)
    w.casts()
    w.boss(484, "Baron Rivendare", 60)
    w.rep(529, 100)
    w.pass(3)
    w.rep(529, 50)
    w.pass(0.4)
    w.out()
    w.pass(5)
    same(w.ns.char.runs[1].rep[529], 150, "what reputation came as he went out")
    -- When a boss died last, with a break after it and one before.
    w = New({ level = 60 })
    local at = {}
    w.dungeon(230)
    w.casts()
    w.boss(227, "High Interrogator Gerstahn", 60)
    at[1] = w.ns.Game.Time()
    w.out()
    w.pass(1700)
    w.dungeon(230, w.game.copy)
    w.casts()
    w.boss(228, "Lord Roccor", 60)
    at[2] = w.ns.Game.Time()
    w.pass(3)
    for i, when in ipairs(at) do
        check(math.abs(w.ns.RunTotals.Boss("run:811", i).last - when) <= 1, "boss " .. i .. " died when he did, whatever breaks there were")
    end
end

------------------------------------------------------------------ the one who leads resets it

do
    local Network = dofile("tests/network.lua")(World, addonDir)
    local net = Network()
    local odoba = net.add("Odoba", { level = 60, noCopies = true, guild = false }, false)
    local zul = net.add("Zulgar", { level = 60, noCopies = true, guild = false }, false)
    net.login(odoba)
    net.login(zul)
    net.group({ zul, odoba })
    local function Pass(seconds)
        for _ = 1, seconds do
            for _, w in ipairs(net.worlds) do w.pass(1) end
            net.carry()
        end
    end
    Pass(20)
    for _, w in ipairs({ odoba, zul }) do
        w.dungeon(289)
        w.boss(2804, "Jandice Barov", 60)
        w.out()
    end
    Pass(20)
    zul.fire("CHAT_MSG_SYSTEM", "Scholomance has been reset.")
    Pass(10)
    for _, w in ipairs({ odoba, zul }) do
        w.dungeon(289)
        w.boss(2811, "Rattlegore", 60)
        same(#w.ns.char.runs, 2, "reset by the leader, whom the game tells: another run for " .. w.short)
    end
end

print(failed == 0 and ("pvp runs: ok (%d checks)"):format(count) or ("pvp runs: %d of %d FAILED"):format(failed, count))
os.exit(failed == 0)
