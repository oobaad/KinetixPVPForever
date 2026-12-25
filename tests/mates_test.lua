-- KinetixPVPForever's memory of whom he played with: who queued with him (QueueTimes.lua, KnownPlayers.lua), what the
-- scoreboard and a look at them tell, and what is reckoned from it (Teammates.lua): records with each of them and with the
-- groups, alone, with the guild, and runs of games won. One made-up game; every name in it is made up.
-- usage (from the project's folder): lua tests/mates_test.lua KinetixPVPForever [stop] [how many random plays: 60]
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

local WARSONG, ARATHI = "Warsong Gulch", "Arathi Basin"
local WSG, AB = 489, 529
local SCORE = { blows = 3, deaths = 2, kills = 20, honor = 200, damage = 9000, healing = 0 }

local function Odoba(change)
    local game = { name = "Odoba", surname = "Madeup", guild = "The Made Up", honor = 1000, points = 100, rank = 3, kills = 50, members = {
        { name = "Odoba Madeup", online = true, class = "WARRIOR", guid = "Player-1-0000" } } }
    for key, value in pairs(change or {}) do game[key] = value end
    return game
end
-- Somebody: "Grimtusk" is Grimtusk Madeup, with a number of his own.
local function One(name, class, more)
    local its = { name = name .. " Madeup", class = class or "WARRIOR", guid = "Player-7-" .. name }
    for key, value in pairs(more or {}) do its[key] = value end
    return its
end
local function Party(names)
    local list = {}
    for name in names:gmatch("%S+") do list[#list + 1] = One(name) end
    return list
end
-- His line on the scoreboard, of the player's side: { damage, healing, blows }.
local function Line(w, name, damage, healing, blows, more)
    local its = { w.game.side or 0, damage or 100, healing or 0, name = name .. " Madeup", guid = "Player-7-" .. name, blows = blows,
        class = "WARRIOR", race = 2, sex = 2, rank = 0 }
    for key, value in pairs(more or {}) do its[key] = value end
    return its
end
local function Char(w) return w.ns.char end
local function Names(w, list)
    local names = {}
    for i, n in ipairs(list or {}) do names[i] = Char(w).met[n].name:gsub(" Madeup", "") end
    return table.concat(names, " ")
end
local function Met(w)
    local names = {}
    for i, its in ipairs(Char(w).met) do names[i] = its.name:gsub(" Madeup", "") end
    return table.concat(names, " ")
end
local function Record(its) return its and ("%d-%d-%d of %d"):format(its.won, its.lost, its.draw, its.games) or "none" end

-- A game from the queue to the way out: field, how it ends for him ("won", "lost", "draw", or "left": he goes early), who
-- stands on his side of the scoreboard as it ends (nil: those of his group), and the time in the queue.
local MAPS = { [WARSONG] = WSG, [ARATHI] = AB }
local function Play(w, field, result, lines, waits, noQueue)
    if not noQueue then w.queue(field, nil, nil, w.game.group ~= nil) end
    w.pass(waits or 30)
    w.queue(field, "confirm")
    w.pass(5)
    w.game.over = false
    w.travel(MAPS[field])
    w.queue(field, "active")
    w.pass(400)
    if result ~= "left" then
        if not lines then
            lines = {}
            for _, its in ipairs(w.game.group and w.game.group.members or {}) do lines[#lines + 1] = Line(w, its.name:match("^%S+")) end
        end
        lines[#lines + 1] = { 1 - (w.game.side or 0), 500, 10 }
        w.game.score = {}
        for key, value in pairs(SCORE) do w.game.score[key] = value end
        w.game.score.others = lines
        local side = w.game.side or 0
        w.matchOver(result == "won" and side or result == "lost" and 1 - side or 255, 600)
        w.scored(w.game.score)
        w.pass(10)
    end
    w.leaves(field)
    w.travel(1446)
    w.game.over = false
    w.pass(20)
end
local function New(change, more)
    local opt = { game = Odoba(change) }
    for key, value in pairs(more or {}) do opt[key] = value end
    return World(addonDir, opt).load().ready()
end
local function Last(w) return Char(w).log[#Char(w).log] end
-- The connection lost in a game that ends without him: by the marks and the Rank Points there are as he is back it was won, or
-- lost. That is known only a while later, when all of this has been asked for already, as what he tells the others has his run.
local function Lost(w, field, result)
    w.queue(field, nil, nil, w.game.group ~= nil)
    w.pass(30)
    w.travel(MAPS[field])
    w.queue(field, "active")
    w.pass(200)
    local won = result == "won"
    local item, items = w.ns.Game.MARKS["bg:" .. MAPS[field]], {}
    for key, many in pairs(w.game.items) do items[key] = many end
    items[item] = (items[item] or 0) + (won and 3 or 1)
    w = w.again({ total = w.game.total + (won and 100 or 25), honor = w.game.honor + 90, items = items, field = false, map = 1446,
        queues = {} }, 300)
    w.enter(true)
    same((w.ns.Teammates.Runs()).now, 0, "left early, as it seems at first")
    w.pass(30)
    return w
end

------------------------------------------------------------------ who queued with him

do
    local w = New()
    Play(w, WARSONG, "won")
    same(tostring(Last(w).with) .. " " .. tostring(Last(w).group), "nil 1", "alone: nobody with him")
    same(#Char(w).met, 0, "and nobody met")
    w.joins(Party("Grimtusk Zulgar"), true)
    w.pass(5)
    same(#Char(w).met, 0, "a group by itself is nobody he has queued with")
    Play(w, WARSONG, "won")
    same(Names(w, Last(w).with) .. ", " .. Last(w).group, "Grimtusk Zulgar, 3", "two with him")
    same(Met(w), "Grimtusk Zulgar", "both met")
    same(Char(w).met[1].guid .. " " .. Char(w).met[1].class, "Player-7-Grimtusk WARRIOR", "with the game's number for him, and his class")
    -- Who comes into the group once it is queued is not in the queue; who leaves it is out of it.
    w.queue(ARATHI, nil, nil, true)
    w.pass(20)
    w.joins(Party("Grimtusk Mortis"), true)
    w.pass(5)
    w.queue(ARATHI)
    w.pass(5)
    same(Names(w, Char(w).waits["bg:529"].with) .. ", " .. Char(w).waits["bg:529"].group, "Grimtusk, 2", "Zulgar left, Mortis came")
    Play(w, ARATHI, "lost", nil, 30, true)
    same(Names(w, Last(w).with) .. ", " .. Last(w).group, "Grimtusk, 2", "so it stands in the history")
    -- A name the game does not know at first is there once it does.
    w.joins(nil)
    w.pass(5)
    w.game.slowNames = 1000
    w.joins({ One("Velka"), One("Skarn") }, true)
    w.queue(WARSONG, nil, nil, true)
    same(#(Char(w).waits["bg:489"].with or {}), 0, "no names yet")
    same(Char(w).waits["bg:489"].group, 3, "but how many they are")
    w.pass(3)
    w.game.slowNames = 0
    w.fire("UPDATE_BATTLEFIELD_STATUS", 1)
    same(Names(w, Char(w).waits["bg:489"].with), "Velka Skarn", "both once the game knows them")
    -- Behind a loading screen, or once he is out of the group by himself, those who queued with him are the same.
    w.joins(nil)
    w.fire("UPDATE_BATTLEFIELD_STATUS", 1)
    same(Names(w, Char(w).waits["bg:489"].with) .. ", " .. Char(w).waits["bg:489"].group, "Velka Skarn, 3", "the group gone, the queue his still")
    -- What is kept outlasts a reload.
    w = w.again(nil, 5)
    w.enter(w, true)
    w.pass(20)
    same(Names(w, Char(w).waits["bg:489"].with), "Velka Skarn", "and a reload")
    -- One the game has another name for by now is the same one by its number for him.
    w.leaves()
    w.joins({ One("Velka", "WARRIOR", { name = "Velkara Madeup" }) }, true)
    Play(w, WARSONG, "won")
    same(Met(w), "Grimtusk Zulgar Mortis Velkara Skarn", "renamed, not met anew")
    same(Names(w, Last(w).with), "Velkara", "and with him in the game")
end

------------------------------------------------------------------ the scoreboard

do
    local w = New()
    w.joins(Party("Grimtusk Zulgar Mortis"), true)
    -- Who was gone before the end is not of the record; what each did counts once.
    Play(w, WARSONG, "won", { Line(w, "Grimtusk", 5000, 100, 6, { rank = 9, sex = 3, race = 8 }),
        Line(w, "Zulgar", 200, 7000, 0, { class = "PRIEST" }) })
    same(Names(w, Last(w).with) .. ", " .. Last(w).group, "Grimtusk Zulgar, 4", "Mortis had left")
    local grim, zul = Char(w).met[1], Char(w).met[2]
    same(("%s %s %s %s %s"):format(grim.class, grim.race, grim.sex, grim.rank, tostring(grim.heals)), "WARRIOR 8 3 9 false",
        "class, race, sex and rank by the scoreboard")
    same(zul.class .. " " .. tostring(zul.heals), "PRIEST true", "who healed more than he damaged heals")
    same(("%d %d %d %d"):format(grim.of, grim.blows, grim.damage, grim.healing), "1 6 5000 100", "what he did, once")
    Play(w, WARSONG, "lost", { Line(w, "Grimtusk", 1000, 0, 2), Line(w, "Zulgar", 100, 100), Line(w, "Mortis", 50, 60) })
    same(("%d %d %d %d"):format(grim.of, grim.blows, grim.damage, grim.healing), "2 8 6000 100", "and added up")
    same(tostring(zul.heals) .. tostring(Char(w).met[3].heals), "falsetrue", "as in the last game")
    same(Names(w, Last(w).with), "Grimtusk Zulgar Mortis", "all three")
    -- He leaves early himself: nobody's record, and nobody's figures.
    Play(w, WARSONG, "left")
    same(tostring(Last(w).result) .. " " .. tostring(Last(w).with), "left nil", "left early: with nobody")
    same(grim.of, 2, "and no figures")
    -- A scoreboard without a line of theirs: nobody was there to its end.
    Play(w, WARSONG, "won", {})
    same(tostring(Last(w).with), "nil", "none of them on it")
    -- He goes at once, with no scoreboard: all who queued with him count.
    w.queue(WARSONG, nil, nil, true)
    w.pass(30)
    w.travel(WSG)
    w.queue(WARSONG, "active")
    w.pass(100)
    w.game.score = nil
    w.matchOver(w.game.side or 0, 600)
    w.leaves(WARSONG)
    w.travel(1446)
    w.game.over = false
    w.pass(20)
    same(Names(w, Last(w).with), "Grimtusk Zulgar Mortis", "no scoreboard: all who queued")
    -- The other side alone is listed: both are asked for once, and theirs are read then.
    w.game.listed = 1 - (w.game.side or 0)
    w.turned = 0
    Play(w, WARSONG, "won", { Line(w, "Grimtusk", 10, 0, 1) })
    same(Names(w, Last(w).with) .. " " .. w.turned, "Grimtusk 2", "read as both sides are listed for a moment")
    w.game.listed = nil
    -- The scoreboard names one otherwise than the lists do: the game's number tells who it is.
    Play(w, WARSONG, "won", { Line(w, "Grimtusk", 10, 0, 1, { name = "Grimtusk" }), Line(w, "Zulgar", 10, 0, 1, { name = "Zulgar-Madeup" }) })
    same(Names(w, Last(w).with) .. ", " .. #Char(w).met, "Grimtusk Zulgar, 3", "by the number")
end

-- Those of the guild and friends who play without the addon, and were in the game but not in his group.
do
    local w = New({ friends = { { name = "Hexla Madeup", connected = true, class = "MAGE", guid = "Player-7-Hexla" } } })
    table.insert(w.game.members, { name = "Kazgar Madeup", online = true, class = "HUNTER", guid = "Player-7-Kazgar" })
    table.insert(w.game.members, { name = "Gorm Madeup", online = true, class = "ROGUE", guid = "Player-7-Gorm" })
    w.fire("GUILD_ROSTER_UPDATE")
    w.joins(Party("Grimtusk"), true)
    Play(w, WARSONG, "won", { Line(w, "Grimtusk"), Line(w, "Kazgar", 10, 0, 1, { rank = 6, class = "HUNTER" }),
        Line(w, "Gorm", 10, 0, 1, { rank = 0 }), Line(w, "Hexla", 10, 0, 1, { rank = 2, class = "MAGE" }),
        Line(w, "Stranger", 10, 0, 1, { rank = 14 }) })
    same(Met(w), "Grimtusk Kazgar Hexla", "of the guild and a friend with a rank, no stranger, and nobody without a rank")
    same(Char(w).met[2].rank .. " " .. Char(w).met[2].class .. " " .. tostring(Char(w).met[2].guid), "6 HUNTER Player-7-Kazgar", "his rank and class")
    same(Names(w, Last(w).with), "Grimtusk", "they did not queue with him")
    local near = {}
    for name in pairs(Char(w).left.near) do near[#near + 1] = name:gsub(" Madeup", "") end
    table.sort(near)
    same(table.concat(near, " "), "Gorm Hexla Kazgar", "but were there: for the card after the game")
    same(Record(w.ns.Teammates.With("Kazgar Madeup")), "none", "and he has no record with them")
end

-- A group of the guild: three of it at least, and more than half.
do
    local w = New()
    for _, name in ipairs({ "Grimtusk", "Zulgar", "Mortis" }) do
        table.insert(w.game.members, { name = name .. " Madeup", online = true, class = "WARRIOR", guid = "Player-7-" .. name })
    end
    w.fire("GUILD_ROSTER_UPDATE")
    local function Guild(names)
        w.joins(nil)
        w.joins(Party(names), true)
        Play(w, WARSONG, "won")
        return tostring(Last(w).guild)
    end
    same(Guild("Grimtusk"), "nil", "two of the guild are no group of it")
    same(Guild("Grimtusk Zulgar"), "true", "three are")
    same(Guild("Grimtusk Zulgar Velka Skarn"), "true", "three of five: more than half")
    same(Guild("Grimtusk Zulgar Velka Skarn Ashka"), "nil", "three of six: not more than half")
    local own, ours = w.ns.Teammates.Runs()
    same(own.now .. " " .. own.best .. ", " .. ours.now .. " " .. ours.best, "4 4, 2 2", "four in a row, two of them with the guild")
    same(Record(w.ns.Teammates.Guild()), "2-0-0 of 2", "his record with the guild")
    -- He leaves one early with the guild: both runs are over.
    w.joins(nil)
    w.joins(Party("Grimtusk Zulgar"), true)
    Play(w, WARSONG, "left")
    own, ours = w.ns.Teammates.Runs()
    same(own.now .. " " .. own.best .. ", " .. ours.now .. " " .. ours.best, "0 4, 0 2", "left early: both runs are over")
    same(Record(w.ns.Teammates.Guild()), "2-0-0 of 2", "and it is on no record")
    w.game.guild = nil
    w.fire("PLAYER_GUILD_UPDATE", "player")
    same(Guild("Grimtusk Zulgar"), "nil", "in no guild: none of it")
end

------------------------------------------------------------------ records

do
    local w = New()
    local Teammates = w.ns.Teammates
    same(#Teammates.People() .. " " .. #Teammates.Groups() .. " " .. tostring(Teammates.Alone()), "0 0 nil", "nothing yet")
    Play(w, WARSONG, "won")
    Play(w, WARSONG, "lost")
    w.joins(Party("Grimtusk Zulgar Mortis"), true)
    Play(w, WARSONG, "won")
    Play(w, ARATHI, "won")
    -- One in four is another: the same group, of those who were in it last.
    w.joins(Party("Grimtusk Zulgar Velka"), true)
    Play(w, WARSONG, "lost")
    same(#Teammates.Groups(), 1, "one of four changed: one group")
    same(Names(w, Teammates.Groups()[1].with) .. ", " .. Record(Teammates.Groups()[1]), "Grimtusk Zulgar Velka, 2-1-0 of 3", "its record together")
    -- One more than one in four: another group.
    w.joins(Party("Grimtusk Skarn Velka Ashka"), true)
    Play(w, WARSONG, "won")
    same(#Teammates.Groups(), 2, "another group")
    same(Names(w, Teammates.Groups()[1].with) .. ", " .. Record(Teammates.Groups()[1]), "Grimtusk Skarn Velka Ashka, 1-0-0 of 1", "the latest first")
    -- Two of them: a group of two is another as soon as one is another.
    w.joins(Party("Grimtusk"), true)
    Play(w, WARSONG, "won")
    w.joins(Party("Zulgar"), true)
    Play(w, WARSONG, "draw")
    same(#Teammates.Groups(), 4, "a pair is its own")
    same(Record(Teammates.With("Grimtusk Madeup")), "4-1-0 of 5", "with one of them")
    same(Record(Teammates.With("Zulgar Madeup")), "2-1-1 of 4", "a draw is a draw")
    same(Record(Teammates.With("Grimtusk Madeup").fields["bg:529"]) .. ", " .. Record(Teammates.With("Grimtusk Madeup").fields["bg:489"]),
        "1-0-0 of 1, 3-1-0 of 4", "by battleground")
    same(Record(Teammates.Alone()), "1-1-0 of 2", "alone")
    local names = {}
    for i, its in ipairs(Teammates.People()) do names[i] = Char(w).met[its.n].name:gsub(" Madeup", "") end
    same(table.concat(names, " "), "Zulgar Grimtusk Velka Skarn Ashka Mortis", "everyone, the latest first")
    same(#Teammates.People(), 6, "each once")
    local known = Teammates.Known({ "Grimtusk Madeup", "Zulgar Madeup", "Mortis Madeup" })
    same(known and Record(known), "2-1-0 of 3", "the group those names are")
    same(tostring(Teammates.Known({ "Grimtusk Madeup", "Nobody Madeup" })), "nil", "none for a pair he never queued with")
    -- All of it is there after a reload, and after a login.
    w = w.again()
    w.ready()
    same(Record(w.ns.Teammates.With("Grimtusk Madeup")) .. ", " .. #w.ns.Teammates.Groups(), "4-1-0 of 5, 4", "kept over a login")
end

-- Runs: only games won, one after the other; a draw or a loss ends one; each step's date is that of the first time.
do
    local w = New()
    local function Won(many) for _ = 1, many do Play(w, WARSONG, "won") end end
    Won(4)
    local own = w.ns.Teammates.Runs()
    same(own.now .. " " .. tostring(own.steps[5]), "4 nil", "four")
    Won(1)
    own = w.ns.Teammates.Runs()
    local first = own.steps[5]
    same(own.now .. " " .. tostring(first == w.ns.History.When(Last(w))), "5 true", "five: with its date")
    same(w.ns.Teammates.Streak(#Char(w).log), 5, "as that game ended")
    Play(w, WARSONG, "draw")
    own = w.ns.Teammates.Runs()
    same(own.now .. " " .. own.best, "0 5", "a draw ends it")
    Won(6)
    own = w.ns.Teammates.Runs()
    same(own.now .. " " .. own.best .. " " .. tostring(own.steps[5] == first), "6 6 true", "again five: the first date stays")
    w.joins(Party("Grimtusk Zulgar"), true)
    Won(2)
    same(w.ns.Teammates.Row(#Char(w).log), 2, "the group's own run")
    w.joins(nil)
    Won(1)
    w.joins(Party("Grimtusk Zulgar"), true)
    Won(1)
    same(w.ns.Teammates.Row(#Char(w).log), 3, "goes on whatever was in between without it")
    Play(w, WARSONG, "lost")
    same(w.ns.Teammates.Row(#Char(w).log), 0, "and ends as it loses")
end

-- The guild's list comes only after the game is over, and the scoreboard is read again: it is a win with the guild from then
-- on.
do
    local w = New()
    w.joins(Party("Grimtusk Zulgar Mortis"), true)
    w.queue(WARSONG, nil, nil, true)
    w.pass(30)
    w.travel(WSG)
    w.queue(WARSONG, "active")
    w.pass(300)
    w.game.score = { blows = 1, deaths = 1, kills = 9, honor = 200, damage = 900, healing = 0,
        others = { Line(w, "Grimtusk"), Line(w, "Zulgar"), Line(w, "Mortis"), { 1, 500, 10 } } }
    w.matchOver(0, 600)
    w.scored(w.game.score)
    w.pass(3)
    same(tostring(w.ns.Teammates.Guild() ~= nil and w.ns.Teammates.Guild().won or 0), "0", "nobody is known to be of the guild yet")
    for _, name in ipairs({ "Grimtusk", "Zulgar", "Mortis" }) do
        table.insert(w.game.members, { name = name .. " Madeup", online = true, class = "WARRIOR", guid = "Player-7-" .. name })
    end
    w.fire("GUILD_ROSTER_UPDATE")
    w.scored(w.game.score)
    w.pass(3)
    same(tostring(Last(w).guild), "true", "a group of the guild")
    same((w.ns.Teammates.Guild() or { won = 0 }).won, 1, "and a win with it")
end

-- He loses the connection in a match that ends without him, and it was won: one more in a row, alone and in a group.
for _, party in ipairs({ "", "Grimtusk Zulgar" }) do
    local w = New()
    if party ~= "" then w.joins(Party(party), true) end
    Play(w, WARSONG, "won")
    Play(w, WARSONG, "won")
    same((w.ns.Teammates.Runs()).now, 2, "two in a row")
    w = Lost(w, WARSONG, "won")
    same(Last(w).result, "won", "it was won")
    same((w.ns.Teammates.Runs()).now, 3, "and is the third in a row" .. (party ~= "" and ", in a group" or ""))
end

------------------------------------------------------------------ a look at his group

do
    local w = New({ inspect = { ["Grimtusk Madeup"] = { items = { [1] = 16963, [16] = 19334 },
        suffix = { [16] = -12 }, rank = 10, points = 300, kills = 4321 },
        ["Zulgar Madeup"] = { items = { [5] = 16966 }, rank = 0, points = 0, kills = 0, far = true } } })
    w.joins(Party("Grimtusk Zulgar"), true)
    w.pass(200)
    same(#w.looked, 0, "nobody he has not queued with is looked at")
    w.queue(WARSONG, nil, nil, true)
    w.pass(12)
    local grim = Char(w).met[1]
    same(table.concat(w.looked, ","), "Grimtusk Madeup", "in the queue together: one after the other, not who is too far away")
    same(("%s %s %s %s"):format(grim.items[1], grim.items[16], grim.suffix[16], tostring(grim.items[5])), "16963 19334 -12 nil", "what he wears")
    same(("%s %s %s"):format(grim.rank, grim.points, grim.kills), ("10 %d 4321"):format(w.ns.Game.RankTotal(10) + 300),
        "his rank, his points of the season, his kills")
    -- Who was too far away is looked at once he is near; in no fight, and not while the game's own window is open.
    w.game.inspect["Zulgar Madeup"].far = nil
    w.game.inspecting = true
    w.pass(60)
    same(#w.looked, 1, "not while he inspects somebody himself")
    w.game.inspecting = false
    w.fight()
    w.pass(60)
    same(#w.looked, 1, "nor in a fight")
    w.peace()
    w.pass(60)
    same(table.concat(w.looked, ","), "Grimtusk Madeup,Zulgar Madeup", "then once")
    same(Char(w).met[2].items[5] .. " " .. tostring(Char(w).met[2].rank) .. " " .. tostring(Char(w).met[2].points), "16966 nil nil",
        "the game tells him to have no rank and no kill, or has nothing of him yet: neither is known")
    w.pass(3600)
    w.fire("GROUP_ROSTER_UPDATE")
    w.pass(60)
    same(#w.looked, 2, "once a day")
    w.server = w.server + 86400
    w.fire("GROUP_ROSTER_UPDATE")
    w.pass(60)
    same(#w.looked, 4, "and again the day after")
    -- One who runs the addon tells it himself.
    Char(w).people["Mortis Madeup"] = { class = "ROGUE", items = {}, suffix = {}, heard = w.server, seen = w.server }
    w.joins(Party("Mortis"), true)
    w.leaves()
    w.queue(ARATHI, nil, nil, true)
    w.pass(60)
    same(#w.looked, 4, "who runs the addon is not looked at")
    -- The game never answers: the others have their turn.
    w.game.inspect["Velka Madeup"] = { mute = true }
    w.game.inspect["Skarn Madeup"] = { items = { [1] = 5 }, rank = 3, points = 1, kills = 2 }
    w.joins(Party("Velka Skarn"), true)
    w.leaves()
    w.queue(WARSONG, nil, nil, true)
    w.pass(60)
    check(Char(w).met[w.ns.KnownPlayers.Number("Skarn Madeup")].items ~= nil, "one the game does not answer for does not hold up the rest")
    local before = #w.looked
    w.pass(4000)
    check(#w.looked - before <= 20, "and he is not asked for without end")
    -- In a battleground nobody is.
    before = #w.looked
    w.queue(WARSONG, "active")
    w.travel(WSG)
    w.pass(200)
    same(#w.looked, before, "nobody in a battleground")
end

-- What the game tells of one's rank and kills may come after the rest, and until then be the last one's: it is nobody else's.
for _, keeps in ipairs({ false, true }) do
    local w = New({ keeps = keeps, inspect = {
        ["Grimtusk Madeup"] = { items = { [1] = 16963 }, rank = 10, points = 300, kills = 4321 },
        ["Zulgar Madeup"] = { items = { [5] = 16966 }, rank = 4, points = 20, kills = 77, late = 2 },
        ["Mortis Madeup"] = { items = { [5] = 16966 }, rank = 2, points = 1, kills = 9, late = 900 } } })
    w.joins(Party("Grimtusk Zulgar Mortis"), true)
    w.queue(WARSONG, nil, nil, true)
    w.pass(5.6)
    local met = Char(w).met
    same(met[1].rank .. " " .. met[1].kills, "10 4321", "the first one's")
    w.pass(5)
    same(tostring(met[2].items ~= nil) .. " " .. tostring(met[2].rank) .. " " .. tostring(met[2].kills), "true nil nil",
        "the next one's gear, and nothing of the first one's" .. (keeps and ", which the game still has" or ""))
    w.pass(2)
    same(tostring(met[2].rank) .. " " .. tostring(met[2].kills), "4 77", "his own as it comes")
    w.pass(60)
    same(tostring(met[3].items ~= nil) .. " " .. tostring(met[3].rank), "true nil", "of whom it tells none has none")
end

-- What one wears can come a while after the game's word that it has him, and piece by piece: the most there was is kept.
-- Whose gear never came was not looked at, and is tried again; so is one whom 1.1.0 has down as looked at without a piece.
do
    local function Wears(its)
        local list = {}
        for slot, id in pairs(its.items or {}) do list[#list + 1] = slot .. ":" .. id end
        table.sort(list)
        return table.concat(list, " ")
    end
    local gear = { [1] = 16963, [5] = 16966, [7] = 19334 }
    local w = New({ inspect = { ["Grimtusk Madeup"] = { items = gear, slow = 2.2, first = { 5 }, rank = 10, points = 300, kills = 4321 },
        ["Zulgar Madeup"] = { items = {}, rank = 4, points = 20, kills = 77 },
        ["Mortis Madeup"] = { items = { [1] = 5 }, slow = 60, rank = 4, points = 20, kills = 77 } } })
    w.joins(Party("Grimtusk Zulgar Mortis"), true)
    w.queue(WARSONG, nil, nil, true)
    w.pass(5.8)
    local met = Char(w).met
    same(Wears(met[1]), "5:16966", "the first piece")
    w.pass(3)
    same(Wears(met[1]), "1:16963 5:16966 7:19334", "all of them, a moment later")
    w.pass(120)
    same(tostring(met[2].items) .. " " .. tostring(met[2].looked) .. " " .. tostring(met[2].kills), "nil nil 77",
        "none: not looked at, but his kills are known")
    local times = {}
    for _, name in ipairs(w.looked) do times[name] = (times[name] or 0) + 1 end
    same(times["Grimtusk Madeup"] .. " " .. times["Zulgar Madeup"] .. " " .. times["Mortis Madeup"], "1 3 3", "tried again, three times at most")
    w.pass(3600)
    same(#w.looked, 7, "and not without end")
    -- The next evening the game tells it at once.
    w.game.inspect["Zulgar Madeup"].items, w.game.inspect["Mortis Madeup"].slow = { [5] = 16966 }, nil
    w.leaves()
    w.queue(ARATHI, nil, nil, true)
    w.pass(60)
    same(Wears(met[2]) .. " " .. Wears(met[3]) .. " " .. #w.looked, "5:16966 1:5 9", "both learned with the next queue, nobody else asked")
    -- As 1.1.0 left it: looked at today, and nothing of what he wears.
    met[2].items, met[2].suffix, met[2].looked = nil, nil, math.floor(w.server)
    w.leaves()
    w.queue(WARSONG, nil, nil, true)
    w.pass(60)
    same(Wears(met[2]) .. " " .. #w.looked, "5:16966 10", "tried again although it was today")
    same(#w.errors, 0, "nothing red")
end

-- He queued with them from another place of the world: they stand side by side only in the battleground, until its gates open.
do
    local w = New({ inspect = { ["Grimtusk Madeup"] = { items = { [1] = 16963 }, rank = 10, points = 300, kills = 4321, far = true },
        ["Zulgar Madeup"] = { items = { [5] = 16966 }, rank = 4, points = 20, kills = 77, far = true } } })
    w.joins(Party("Grimtusk Zulgar"), true)
    w.queue(WARSONG, nil, nil, true)
    w.pass(60)
    same(#w.looked, 0, "far away: nobody")
    w.game.inspect["Grimtusk Madeup"].far, w.game.inspect["Zulgar Madeup"].far = nil, nil
    w.game.state, w.game.beside = 2, { [3] = One("Grimtusk"), [7] = One("Zulgar") }
    w.queue(WARSONG, "active")
    w.travel(WSG)
    w.pass(8)
    same(table.concat(w.looked, ","), "Grimtusk Madeup", "before the gates open: the first")
    w.pass(15)
    same(table.concat(w.looked, ","), "Grimtusk Madeup,Zulgar Madeup", "and the next; none of the strangers")
    local met = Char(w).met
    same(met[1].items[1] .. " " .. met[2].items[5] .. " " .. #met, "16963 16966 2", "learned")
    -- Once it runs nobody is looked at, and those who came in later stay as they were.
    w.game.state = 3
    met[2].items, met[2].looked = nil, nil
    w.pass(300)
    same(#w.looked, 2, "the gates are open: nobody")
    same(#w.errors + #w.blocked, 0, "nothing red")
end

-- He looks at somebody himself: that goes first, is not taken for a look of the addon's, and is not disturbed by one.
do
    local w = New({ inspect = { ["Grimtusk Madeup"] = { items = { [1] = 16963 }, rank = 10, points = 300, kills = 4321, late = 3 },
        ["Zulgar Madeup"] = { items = { [5] = 16966 }, rank = 4, points = 20, kills = 77 },
        ["Mortis Madeup"] = { items = { [1] = 5 }, rank = 3, points = 1, kills = 2, mute = true } } })
    w.joins(Party("Grimtusk Zulgar Mortis"), true)
    w.queue(WARSONG, nil, nil, true)
    w.pass(5.6)
    local met = Char(w).met
    same(table.concat(w.looked, ",") .. " " .. tostring(met[1].items ~= nil), "Grimtusk Madeup true", "a look at the first one")
    w.inspects("party2")
    w.pass(1)
    same(tostring(w.game.inspecting), "true", "his own window opens")
    same(tostring(met[1].rank) .. " " .. tostring(met[2].rank), "nil nil", "what it tells is nobody's whom the addon had looked at")
    w.pass(120)
    same(#w.looked, 2, "none by the addon as long as it is open")
    w.closes()
    w.pass(40)
    same(met[2].rank .. " " .. w.looked[3], "4 Zulgar Madeup", "then they go on")
    -- One the game does not answer him about: its window would open as soon as anybody asks for that one.
    w = New({ inspect = { ["Grimtusk Madeup"] = { items = { [1] = 16963 }, rank = 10, points = 300, kills = 4321, mute = true } } })
    w.joins(Party("Grimtusk"), true)
    w.inspects("party1")
    w.queue(WARSONG, nil, nil, true)
    w.pass(100)
    same(#w.looked .. " " .. tostring(w.game.inspecting), "1 false", "his window waits for the game: no look, and it does not pop up")
    w.game.inspect["Grimtusk Madeup"].mute = nil
    w.closes()
    w.pass(40)
    same(tostring(w.game.inspecting) .. " " .. tostring(Char(w).met[1].rank), "false 10", "closed: he is looked at, and no window opens")
    -- Another addon looks at one while this one's look is on its way.
    w = New({ inspect = { ["Grimtusk Madeup"] = { items = { [1] = 16963 }, rank = 10, points = 300, kills = 4321 },
        ["Zulgar Madeup"] = { items = { [5] = 16966 }, rank = 4, points = 20, kills = 77 } } })
    w.joins(Party("Grimtusk Zulgar"), true)
    w.queue(WARSONG, nil, nil, true)
    while #w.looked == 0 do w.pass(0.1) end
    w.env.NotifyInspect("party2")
    w.pass(4.8)
    same(tostring(Char(w).met[1].items) .. " " .. tostring(Char(w).met[1].rank), "nil nil", "the other one's gear is not his")
    same(#w.looked, 2, "and that one's look is left alone for a while")
    w.pass(40)
    same(Char(w).met[1].rank .. " " .. Char(w).met[2].rank, "10 4", "each gets his own later")
end

-- The game tells of a change in the group again and again: who does not answer is not asked again for each.
do
    local w = New({ inspect = { ["Grimtusk Madeup"] = { mute = true } } })
    w.joins(Party("Grimtusk"), true)
    w.queue(WARSONG, nil, nil, true)
    for _ = 1, 120 do
        w.fire("GROUP_ROSTER_UPDATE")
        w.pass(10)
    end
    same(#w.looked, 3, "three times in all")
    w.joins(Party("Grimtusk Zulgar"), true)
    w.pass(200)
    check(#w.looked > 3 and #w.looked <= 9, "another group: tried again, not without end (" .. #w.looked .. ")")
end

-- One of his group asks to be forgotten: of him only his name and class are left; one who shares again is known again.
do
    local w = New({ inspect = { ["Grimtusk Madeup"] = { items = { [1] = 16963 }, rank = 10, points = 300, kills = 4321 } } })
    table.insert(w.game.members, { name = "Grimtusk Madeup", online = true, class = "WARRIOR", guid = "Player-7-Grimtusk" })
    w.fire("GUILD_ROSTER_UPDATE")
    w.joins(Party("Grimtusk"), true)
    Play(w, WARSONG, "won", { Line(w, "Grimtusk", 10, 0, 1, { rank = 10 }) })
    same(Char(w).met[1].rank .. " " .. tostring(Char(w).met[1].items ~= nil), "10 true", "known")
    w.fire("CHAT_MSG_ADDON", "KinetixPVP", "F1", "GUILD", "Grimtusk Madeup")
    local its = Char(w).met[1]
    same(("%s %s %s %s"):format(its.name, its.class, tostring(its.rank), tostring(its.items)), "Grimtusk Madeup WARRIOR nil nil", "forgotten")
    Play(w, WARSONG, "won", { Line(w, "Grimtusk", 10, 0, 1, { rank = 10 }) })
    same(("%s %s %s %s"):format(tostring(its.rank), tostring(its.of), tostring(its.blows), tostring(its.damage)), "nil nil nil nil",
        "and nothing is learned of him again")
    same(Record(w.ns.Teammates.With("Grimtusk Madeup")), "2-0-0 of 2", "the games with him are his own history")
    -- One he has not played with yet: known as such from then on.
    table.insert(w.game.members, { name = "Zulgar Madeup", online = true, class = "SHAMAN", guid = "Player-7-Zulgar" })
    w.fire("GUILD_ROSTER_UPDATE")
    w.fire("CHAT_MSG_ADDON", "KinetixPVP", "F1", "GUILD", "Zulgar Madeup")
    w.joins(nil)
    Play(w, WARSONG, "won", { Line(w, "Zulgar", 900, 0, 3, { rank = 7, class = "SHAMAN" }) })
    local zul = Char(w).met[w.ns.KnownPlayers.Number("Zulgar Madeup")]
    same(("%s %s %s"):format(zul.class, tostring(zul.rank), tostring(zul.out)), "SHAMAN nil true", "one who asked before they met")
    same(#w.ns.KnownPlayers.Others(), 0, "and he stands on no list")
end

-- The game tells nothing at all: nothing goes wrong.
do
    local w = World(addonDir, { bare = true }).load()
    w.enter(w)
    w.pass(60)
    w.fire("GROUP_ROSTER_UPDATE")
    w.fire("INSPECT_READY", "Player-1-1")
    w.pass(60)
    same(#w.ns.Teammates.People() .. #w.ns.Teammates.Groups(), "00", "an empty game")
end

------------------------------------------------------------------ random plays, against a tally of their own

local PLAYS = tonumber(arg[3]) or 60
for play = 1, PLAYS do
    math.randomseed(play)
    local w = New()
    for _, name in ipairs({ "Grimtusk", "Zulgar", "Mortis", "Kazgar" }) do
        table.insert(w.game.members, { name = name .. " Madeup", online = true, class = "WARRIOR", guid = "Player-7-" .. name })
    end
    w.fire("GUILD_ROSTER_UPDATE")
    local ALL, OURS = { "Grimtusk", "Zulgar", "Mortis", "Kazgar", "Velka", "Skarn", "Ashka", "Brugg" },
        { Grimtusk = true, Zulgar = true, Mortis = true, Kazgar = true }
    local people, alone, own, ours, groups = {}, {}, { 0, 0 }, { 0, 0 }, {}
    local function Add(sum, result) sum[result], sum.games = (sum[result] or 0) + 1, (sum.games or 0) + 1 end
    local function Of(sum) return sum and ("%d-%d-%d of %d"):format(sum.won or 0, sum.lost or 0, sum.draw or 0, sum.games or 0) or "none" end
    for _ = 1, math.random(3, 14) do
        local many = math.random(0, 5)
        local names, pool = {}, {}
        for i, name in ipairs(ALL) do pool[i] = name end
        for _ = 1, many do names[#names + 1] = table.remove(pool, math.random(#pool)) end
        w.joins(nil)
        if many > 0 then w.joins(Party(table.concat(names, " ")), true) end
        local result = ({ "won", "won", "won", "lost", "draw", "left" })[math.random(6)]
        local lines, stayed = {}, {}
        for _, name in ipairs(names) do
            if math.random(5) > 1 then
                stayed[#stayed + 1] = name
                lines[#lines + 1] = Line(w, name, math.random(1000), math.random(1000), math.random(9))
            end
        end
        local field = math.random(2) == 1 and WARSONG or ARATHI
        if (result == "won" or result == "lost") and math.random(5) == 1 then
            w, stayed = Lost(w, field, result), names
        else
            Play(w, field, result, lines)
        end
        same((w.ns.Teammates.Runs()).now, result == "won" and own[1] + 1 or 0, "play " .. play .. ", the run after each")
        if math.random(6) == 1 then
            w = w.again(nil, math.random(2) == 1 and 5 or 500)
            w.ready()
        end
        local there = result ~= "left" and stayed or names
        local mates = 1
        for _, name in ipairs(there) do mates = mates + (OURS[name] and 1 or 0) end
        local guild = #there > 0 and mates >= 3 and mates * 2 > #there + 1
        own[1] = result == "won" and own[1] + 1 or 0
        own[2] = math.max(own[1], own[2])
        if guild then
            ours[1] = result == "won" and ours[1] + 1 or 0
            ours[2] = math.max(ours[1], ours[2])
        end
        if result ~= "left" then
            if many == 0 then Add(alone, result) end
            for _, name in ipairs(stayed) do
                people[name] = people[name] or {}
                Add(people[name], result)
            end
            if stayed[1] then
                -- The same group: the best match of those that differ in no more than one in four, then the latest.
                local best
                for _, group in ipairs(groups) do
                    local both, in_ = 1, {}
                    for _, name in ipairs(group.names) do in_[name] = true end
                    for _, name in ipairs(stayed) do both = both + (in_[name] and 1 or 0) end
                    local size = math.max(#group.names, #stayed) + 1
                    if (size - both) / size <= 0.25 and (not best or both > best.both or both == best.both and group.at > best.group.at) then
                        best = { group = group, both = both }
                    end
                end
                local group = best and best.group
                if not group then
                    group = {}
                    groups[#groups + 1] = group
                end
                group.names, group.at = stayed, #Char(w).log
                Add(group, result)
            end
        end
    end
    local Teammates = w.ns.Teammates
    for _, name in ipairs(ALL) do
        same(Record(Teammates.With(name .. " Madeup")), Of(people[name]), "play " .. play .. ", with " .. name)
    end
    same(Record(Teammates.Alone()), Of(alone.games and alone), "play " .. play .. ", alone")
    local a, b = Teammates.Runs()
    same(("%d %d, %d %d"):format(a.now, a.best, b.now, b.best), ("%d %d, %d %d"):format(own[1], own[2], ours[1], ours[2]),
        "play " .. play .. ", runs")
    table.sort(groups, function(x, y) return x.at > y.at end)
    local got, want = {}, {}
    for i, group in ipairs(Teammates.Groups()) do got[i] = Names(w, group.with) .. " " .. Record(group) end
    for i, group in ipairs(groups) do want[i] = table.concat(group.names, " ") .. " " .. Of(group) end
    same(table.concat(got, "; "), table.concat(want, "; "), "play " .. play .. ", the groups")
end

print(failed == 0 and ("pvp mates: ok (%d checks)"):format(count) or ("pvp mates: %d of %d FAILED"):format(failed, count))
os.exit(failed == 0 and 0 or 1)
