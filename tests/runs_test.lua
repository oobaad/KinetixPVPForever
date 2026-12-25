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
        for _, one in ipairs(type(its) == "table" and its or { its }) do
            if one ~= true then figures[#figures + 1] = tostring(one) end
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
    w.sees()
    same(run.copy, w.game.copy, "the copy by the name of a creature")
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
    w.sees("nameplate3")
    w.pass(60)
    w.boss(229, "Houndmaster Grebmar", 60)
    same(All(w), "230 [227@160 228@283 229@707] 4m", "back after five minutes: the same run, its time with those")
    w.out()
    same(run.inside, 407, "and how long he was in it, both times together")
    -- After longer it goes on too, but the time outside is none of its own.
    w.pass(1200)
    w.dungeon(230, w.game.copy)
    w.sees("mouseover")
    w.boss(230, "Ring of Law", 60)
    same(Line(run.kills), "227@160 228@283 229@707 230@767", "after twenty minutes: these are no part of it")
    same(run.pause, 1200, "as is kept")
end

------------------------------------------------------------------ another one

do
    local w = New()
    w.dungeon(189)
    w.sees()
    w.boss(448, "Herod", 60)
    w.out()
    w.pass(60)
    w.dungeon(189)
    w.sees()
    w.pass(30)
    w.boss(448, "Herod", 60)
    w.out()
    same(All(w), "189 [448@60] 1m; 189 [448@90] 1m", "another copy is another run, however soon")
    check(w.ns.char.runs[1].pause == nil and w.ns.char.runs[1].copy ~= w.ns.char.runs[2].copy, "each with its own number")
    -- He was in it alone, and goes in again right after it with two: the first one stays as it was.
    w = New({ level = 48 })
    w.dungeon(209)
    w.sees()
    w.boss(600, "Chief Ukorz Sandscalp", 60)
    w.out()
    w.joins({ { name = GRIM.name, class = GRIM.class, guid = GRIM.guid, role = "HEALER", level = 60 }, ZUL }, true)
    w.pass(30)
    w.dungeon(209)
    w.sees()
    local one, two = w.ns.char.runs[1], w.ns.char.runs[2]
    same(("%d %s %s %s"):format(one.many, one.high, tostring(one.with), tostring(one.roles)), "1 48 nil nil", "alone, and still so")
    same(("%d %s %d %s"):format(two.many, two.high, #two.with, two.roles[two.with[1]]), "3 60 2 HEALER", "with two, one of them level 60")
    -- The other way round: those who are gone were in the first one, and are not in the next.
    w.boss(600, "Chief Ukorz Sandscalp", 60)
    w.out()
    w.joins(nil)
    w.pass(30)
    w.dungeon(209)
    w.sees()
    two = w.ns.char.runs[2]
    local three = w.ns.char.runs[3]
    same(("%d %d / %d %s"):format(two.many, #two.with, three.many, tostring(three.with)), "3 2 / 1 nil", "alone again")
    -- Of the first one no creature was seen: the next one's number is known at once, and that it is another run once a boss
    -- comes that was dead already. It keeps its number, the first one has none.
    w = World(addonDir):load():ready()
    w.dungeon(189)
    w.boss(448, "Loksey", 60)
    w.pass(60)
    w.out()
    w.pass(60)
    w.dungeon(189)
    w.sees("target")
    local number = w.game.copy
    w.boss(448, "Loksey", 30)
    w.pass(5)
    same(#w.ns.char.runs, 2, "a boss dead already, in a copy with a number: another run")
    same(tostring(w.ns.char.runs[1].copy) .. " " .. tostring(w.ns.char.runs[2].copy), "nil " .. number, "whose number that is")
    same(#w.ns.char.runs[2].kills, 1, "and whose kill")
    -- Where the game keeps the creatures' names from addons: as a boss is fought that was dead.
    w = New({ noCopies = true })
    w.dungeon(189)
    w.sees()
    w.boss(448, "Herod", 60)
    w.out()
    w.pass(60)
    w.dungeon(189)
    w.sees()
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
    w.sees()
    w.boss(1084, "Onyxia", 200, 60)
    w.out()
    w.pass(4000)
    w.dungeon(249, w.game.copy)
    same(#w.ns.char.runs, 2, "after an hour it is taken for another one")
    w.sees()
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
    w.sees()
    w.boss(586, "Lord Cobrahn", 60)
    w.gains(500)
    w.gains(700)
    same(w.ns.char.runs[1].xp .. " " .. w.game.level, "1200 21", "the experience of a level gained in it")
    local inside, copy = w.game.inside, w.game.copy
    w = w.again({ inside = inside, copy = copy }, 20)
    w:ready(true)
    w.sees()
    w.boss(585, "Lady Anacondra", 60)
    same(All(w), "43 [586@60 585@160] 1m", "the interface loaded anew: the same run")
    w.gains(50)
    w.out()
    same(w.ns.char.runs[1].xp, 1250, "and what comes later is its own too")
    same(w.ns.char.runs[1].inside, 140, "with the time of both")
    -- Logged in again the next day, still inside: another run.
    w = New()
    w.dungeon(3052)
    w.sees()
    w.boss(4001, "Chillhowl", 100)
    copy = w.game.copy
    w = w.again({ inside = w.game.inside, copy = copy + 1 }, 80000)
    w:ready()
    w.sees()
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
    w = New({ tongue = "deDE", activities = { [811] = { "Schwarzfelstiefen", 5, "BRT" } }, places = { [2981] = "Der Hyjal",
        [189] = "Das Scharlachrote Kloster" } })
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
        local face = w.ns.Art.Face(its.key)
        for _, part in ipairs({ face.line, face.row, face.wide }) do
            check(part[2] >= 0.17 and part[3] <= 0.83 and part[2] < part[3], its.name .. "'s painting lies in its file")
        end
        check(face.stage[1] >= 0 and face.stage[2] <= 1 and face.stage[3] < face.stage[4], its.name .. "'s behind him too")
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
        w.sees()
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
    w.sees()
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
    w.earns(300)
    same(run.coins, 2300, "back in the same one it goes on")
    w.out()
    -- The next one is another; what the first gave stays with it.
    w.dungeon(209)
    w.sees()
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
    w.sees()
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
    w.sees()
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

print(failed == 0 and ("pvp runs: ok (%d checks)"):format(count) or ("pvp runs: %d of %d FAILED"):format(failed, count))
os.exit(failed == 0)
