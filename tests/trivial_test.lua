-- What is too easy counts for nothing: a dungeon the group has outgrown, and players of a lower level, out in the world and in
-- duels. Here somebody does nothing else, for days: no challenge, no Milestone, no record on the page Career, no line in the
-- guild's chat, no card and no gesture may come of it. Whatever is added to the addon and counts, praises or tells others of
-- something is held to that here, as every challenge there is gets asked. The same done at the right level does count; what
-- versions before 2.3.1 had counted is taken back; and what one of them tells is not taken.
-- Several made-up games, each a player with the addon (company.lua). Every name in it but the game's own is made up.
-- usage (from the project's folder): lua tests/trivial_test.lua KinetixPVPForever [stop]
local C = dofile("tests/company.lua")("pvp trivial")
local Read, Plain, check, same = C.Read, C.Plain, C.check, C.same
local Pass, Fine = C.Pass, C.Fine
local OLD = dofile("tests/older.lua")("2.3.0")

local DAY = 86400
local FARRAK, LIBRARY, DOWNS, SCHOLO = "run:808", "run:829", "run:806", "run:797"     -- the first three end at 54, 41 and 46
local LEGENDARY = "Legendary challenge"

------------------------------------------------------------------ what the tests do and look at

-- What may well grow by it, as it is said there: how many different dungeons he has cleared; and what the game itself counts
-- of the players he has killed, which has its own say in who is worth it.
local GROWS = { kinds = true, kills = true, world = true, zones = true }
local function Figures(w)
    local list = {}
    for _, feats in ipairs({ w.ns.Challenges.LIST, w.ns.Challenges.Trials() }) do
        for _, feat in ipairs(feats) do list[feat.key] = w.ns.Challenges.Figure(feat.key) end
    end
    return list
end
-- Which of them are not what they were: "cleared 3, day 2".
local function Grown(w, before)
    local list = {}
    for key, figure in pairs(Figures(w)) do
        if figure ~= before[key] and not GROWS[key] then list[#list + 1] = key .. " " .. figure end
    end
    table.sort(list)
    return table.concat(list, ", ")
end
-- How many steps he has reached, as the addon keeps it: "day 2, flawless 1"; his rank is not of today.
local function Steps(w)
    local list = {}
    for key, its in pairs(w.ns.char.feats) do
        if its.step > 0 and not GROWS[key] and key ~= "rank" then list[#list + 1] = key .. " " .. its.step end
    end
    table.sort(list)
    return table.concat(list, ", ")
end
local function Bosses(w, key) return w.ns.Dungeons.Get(key).bosses end
-- Those of a list go through one, all in the same copy, from its first boss to its last; what each does in between: Do(w).
local copies = 100
local function Through(net, list, key, seconds, Do)
    copies = copies + 1
    for _, w in ipairs(list) do
        w.dungeon(w.ns.Dungeons.Get(key).map, copies)
        w.sees("target")
    end
    Pass(net, 1)
    for place, boss in ipairs(Bosses(list[1], key)) do
        Pass(net, seconds or 30)
        for _, w in ipairs(list) do
            if Do then Do(w, place) end
            if not boss.extra then w.boss(boss.id > 0 and boss.id or 9000 + place, boss.name, 0) end
        end
    end
    Pass(net, 8)
end
local function Out(net, list)
    for _, w in ipairs(list) do w.out() end
    Pass(net, 3)
end
-- The words of all cards that come while Do() is done, but the one after a run and what the others are up for.
local function Cards(w, Do)
    local seen, before, Look = {}, nil, w.pass
    w.pass = function(...)
        Look(...)
        local now = Plain(Read.Alert(w))
        if now ~= "none" and now ~= before then seen[#seen + 1] = now end
        before = now
    end
    Do()
    w.pass = Look
    return table.concat(seen, " / ")
end
-- What he said in the guild's chat, and which gestures he made.
local function Loud(w)
    local list = {}
    for _, its in ipairs(w.told) do list[#list + 1] = Plain(its[1]) end
    for _, word in ipairs(w.emotes) do list[#list + 1] = word end
    return table.concat(list, " / ")
end
-- What stands at his feet on the page Career: "Gold in one run 8g 10s, ...".
local function Best(w)
    w.ns.Tabs.Turned("pve")
    w.ns.Page("career")
    w.ns.Redraw()
    C.Come(w)
    local list = {}
    for _, cell in ipairs(w.ns.CareerPve.Parts().facts.cells) do
        if cell:IsVisible() then list[#list + 1] = cell.word.text .. " " .. Read.Plain(cell.figure.text) end
    end
    return table.concat(list, ", ")
end
-- The game's number for what he does as a row of the page History is picked there, by its place: 68 is a cheer, 77 crying,
-- 0 standing.
local CHEERS, CRIES, STANDS = 68, 77, 0
local function Picked(w, page, row)
    w.click(page.Parts().rows[row])
    w.watch(0.5)
    local _, _, he = w.ns.Figure.Scene()
    return he.animation[1]
end
local function Alone(level, more, dir)
    local game = { level = level or 60, total = 11210, class = "WARRIOR", raceID = 2, stats = { [1197] = "12", [1488] = "0", [1501] = "0",
        [319] = "0", [320] = "0" } }
    for key, value in pairs(more or {}) do game[key] = value end
    local net = C.Network()
    local w = net.add("Odoba", game, nil, dir)
    net.login(w)
    Pass(net, 20)
    w.told, w.emotes = {}, {}
    return net, w
end

------------------------------------------------------------------ dungeons he has outgrown

-- Alone at 60 through Zul'Farrak, ten times in a day, every boss, not a death; and three other low ones the day after.
do
    local net, w = Alone()
    local before = Figures(w)
    local cards = Cards(w, function()
        for _ = 1, 10 do
            Through(net, { w }, FARRAK, 20, function() w.earns(13500) end)
            Out(net, { w })
        end
        same(#w.ns.char.runs, 10, "ten runs, all in the log")
        Pass(net, DAY)
        for _, key in ipairs({ LIBRARY, DOWNS, FARRAK }) do
            Through(net, { w }, key)
            Out(net, { w })
        end
        Pass(net, 90)
    end)
    same(cards, "", "no card")
    same(Grown(w, before), "", "no challenge and no Milestone has grown")
    same(Steps(w), "", "no step reached")
    same(w.ns.Challenges.Figure("kinds"), 3, "but he has cleared three different ones")
    same(Loud(w), "", "not a word, not a gesture")
    same(Best(w):gsub(" %d%S* ?%d*%a*", ""), "Gold in one run", "of the best there was in one run its gold alone: " .. Best(w))
    -- What happened stays what it was: the History, the dungeon's own figures, its best time.
    local its = w.ns.RunTotals.Of(FARRAK)
    same(("%d %d %d"):format(its.runs, its.cleared, its.trivial) .. " " .. tostring(its.best ~= nil), "11 11 11 true", "the dungeon's own figures")
    same(w.ns.RunTotals.Days()[1].cleared .. " " .. w.ns.RunTotals.Days()[2].cleared, "3 10", "and the History's")
    same(w.ns.Moves.Next(), nil, "nor does the figure in the window cheer")
    w.ns.Tabs.Turned("pve")
    w.ns.Page("history")
    w.ns.Redraw()
    C.Come(w)
    same(Picked(w, w.ns.HistoryPve, 1), STANDS, "nor as he picks one of them there")
    Fine(net, "alone through low ones")
end

-- A group of the guild, all of level 60; then one they take along who is of the right level himself: he is taken through it,
-- and nobody of them may boast of it, he least of all.
do
    local net, odoba, grim, zul, mortis = C.Guild(function(net) net.worlds[4].game.level = 38 end)
    local all = { odoba, grim, zul, mortis }
    for _, w in ipairs(all) do w.game.stats[1197] = "12" end
    net.group(all)
    Pass(net, 5)
    local before = {}
    for _, w in ipairs(all) do before[w], w.told, w.emotes = Figures(w), {}, {} end
    for _, list in ipairs({ { odoba, grim, zul }, all, all }) do
        Through(net, list, LIBRARY)
        Pass(net, 60)
        Out(net, list)
    end
    Pass(net, 60)
    for _, w in ipairs(all) do
        same(Grown(w, before[w]), "", w.short .. ": nothing has grown")
        same(Loud(w), "", w.short .. ": not a word, not a gesture")
        same(Steps(w), "", w.short .. ": no step")
    end
    same(mortis.ns.RunTotals.Trivial(mortis.ns.char.runs[1], LIBRARY), true, "he is 38, but they are 60")
    Fine(net, "a group through a low one")
end

-- The same at the right level is all that: every one of those that a clear counts for.
do
    local net, w = Alone(48)
    Through(net, { w }, FARRAK)
    Pass(net, 60)
    local figures, list = Figures(w), {}
    for _, key in ipairs({ "cleared", "flawless", "full", "day", "unhurt" }) do list[#list + 1] = key .. " " .. figures[key] end
    same(table.concat(list, ", "), "cleared 1, flawless 1, full 1, day 1, unhurt 1", "at 48: it counts")
    same(#w.emotes, 1, "and he cheers")
    w.ns.Tabs.Turned("pve")
    same((w.ns.Moves.Next() or {}).result, "won", "in the window too")
    w.ns.Page("history")
    w.ns.Redraw()
    C.Come(w)
    same(Picked(w, w.ns.HistoryPve, 1), CHEERS, "and as he picks it in the History")
    Out(net, { w })
    -- Once more that day: cleared twice, but one a day, and one in a row; he has it all the same as he is of level 60.
    Through(net, { w }, FARRAK)
    Out(net, { w })
    w.game.level = 60
    Pass(net, 60)
    figures, list = Figures(w), {}
    for _, key in ipairs({ "cleared", "flawless", "full", "day", "unhurt" }) do list[#list + 1] = key .. " " .. figures[key] end
    same(table.concat(list, ", "), "cleared 2, flawless 2, full 2, day 1, unhurt 1", "twice that day")
    check(Best(w):find("Fastest clear", 1, true) and Best(w):find("Cleared in a day 1, Deathless streak 1", 1, true),
        "at his feet on the page Career: " .. Best(w))
    -- The game's own count has all he ever cleared, at whatever level: only what the log knows to be too easy is out of it.
    w.game.stats[w.ns.Dungeons.Get(FARRAK).count] = "7"
    Through(net, { w }, FARRAK)
    Out(net, { w })
    Pass(net, 5)
    same(("%d %d %d"):format((w.ns.RunTotals.Cleared(FARRAK)), w.ns.RunTotals.Earned(FARRAK), w.ns.Challenges.Figure("cleared")), "7 6 6",
        "seven by the game's count, one of them at 60")
    w.game.stats[w.ns.Dungeons.Get(SCHOLO).count] = "5"
    w.ns.RunTotals.Anew()
    w.ns.Changed()
    Pass(net, 5)
    same(("%d %d"):format(w.ns.RunTotals.Earned(SCHOLO), w.ns.Challenges.Figure("cleared")), "5 11", "of one the log has no run of all count")
    local fair = {}
    for _, feats in ipairs({ w.ns.Challenges.LIST, w.ns.Challenges.Trials() }) do
        for _, feat in ipairs(feats) do
            if (w.ns.char.feats[feat.key].fair == true) ~= (feat.fair ~= nil) then fair[#fair + 1] = feat.key end
        end
    end
    same(table.concat(fair, " "), "", "which of them are counted in a new way stands in the save, and of no other")
    Fine(net, "at the right level")
end

-- Ten different ones at level 60, all in one day: that is what the last step means.
do
    local net, w = Alone()
    local cards = Cards(w, function()
        for _, key in ipairs({ "run:810", "run:811", "run:813", "run:814", "run:815", "run:812", "run:837", "run:797", "run:816", "run:1603" }) do
            Through(net, { w }, key, 60)
            Out(net, { w })
        end
        Pass(net, 200)
    end)
    same(w.ns.Challenges.Figure("day"), 10, "ten different ones in a day")
    check(cards:find("10 different dungeons in one day | Milestone | Step 5 of 5", 1, true) ~= nil, "and the card for it: " .. cards)
    Fine(net, "ten in a day")
end

------------------------------------------------------------------ players of a lower level

do
    local net, w = Alone()
    local before = Figures(w)
    local cards = Cards(w, function()
        for i = 1, 30 do
            w.slay({ name = ("Gruntz%s Nobody"):format(string.char(96 + i % 26 + 1)), class = i % 2 == 0 and "MAGE" or "ROGUE", level = 59 - i })
            Pass(net, 9)
            w.duel("won", { name = ("Mateaa%s Nobody"):format(string.char(96 + i % 26 + 1)), class = i % 2 == 0 and "MAGE" or "PRIEST",
                level = 59 - i })
            Pass(net, 9)
        end
        Pass(net, 60)
    end)
    same(cards, "", "no card for any of them")
    same(Grown(w, before), "", "thirty killed and thirty beaten: nothing has grown")
    same(Loud(w), "", "not a word")
    same(("%d %d"):format(w.ns.WorldPvp.Duels().won, #w.ns.char.duels), "30 30", "he has won them all the same")
    for i = 1, 3 do
        w.slay({ name = "Comrade" .. i .. " Nobody", class = "MAGE", level = 60 })
        Pass(net, 9)
        w.duel("won", { name = "Comrade" .. i .. " Nobody", class = "MAGE", level = 60 })
        Pass(net, 9)
    end
    same(Grown(w, before), "classes 1, duels 3, spree 3, streak 3", "three of his own level: they count")
    -- In the History he cheers for one of those, for none of the others; one lost he cries over, whoever it was lost to.
    w.duel("lost", { name = "Mateaa Nobody", class = "MAGE", level = 30 })
    Pass(net, 9)
    w.ns.Tabs.Turned("pvp")
    w.ns.Page("history")
    w.ns.HistoryPvp.Only("duel")
    w.ns.Redraw()
    C.Come(w)
    same(("%s %s %s"):format(Picked(w, w.ns.HistoryPvp, 1), Picked(w, w.ns.HistoryPvp, 2), Picked(w, w.ns.HistoryPvp, 5)),
        ("%s %s %s"):format(CRIES, CHEERS, STANDS), "one lost, one won, and one won against a lower level")
    Fine(net, "out in the world")
end

------------------------------------------------------------------ what waits to be told

-- A Legendary step he had not told the guild of as he logged out is told after he is back, as long as he has it: that it is
-- counted in another way since may have taken it from him. One of a challenge that never was counted otherwise is told
-- whatever its figure; and one no version knows is let go.
do
    local net, w = Alone(60, { guild = "The Made Up", members = { { name = "Grimtusk Ironjaw", online = true } } })
    local its = w.ns.Dungeons.Get(SCHOLO)
    for i = 1, 10 do
        local kills = {}
        for place, boss in ipairs(its.bosses) do kills[place] = { boss.id, 60 * place } end
        local at = math.floor(w.server) - (30 - i) * DAY
        w.ns.char.runs[i] = { map = its.map, at = at, till = at + 3000, day = w.ns.Game.DayOf(at), level = 60, high = 60, fell = 0, many = 1,
            kills = kills, inside = 3000 }
    end
    w.ns.RunTotals.Anew()
    w.ns.Changed()
    Pass(net, 60)
    same(w.ns.Challenges.Figure("unhurt"), 10, "ten without dying, each on a day of its own: just what the step wants")
    local function Number(key) return w.ns.Challenges.Get(key).number end
    w.ns.char.due = { { 999, 1 }, { Number("spree"), 4 }, { Number("unhurt"), 4 }, { Number("exalted"), 4 }, { Number("unhurt"), 5 } }
    local world = w.again({}, 3600).ready()
    world.pass(120)
    local said = Loud(world)
    check(said:find("10 deathless dungeons in a row", 1, true) ~= nil, "the one he has: " .. said)
    check(said:find("xalted", 1, true) ~= nil, "the one of a challenge that is counted as ever: " .. said)
    same(#world.told, 2, "and no other: " .. said)
    local left = {}
    for _, one in ipairs(world.ns.char.due or {}) do left[#left + 1] = one[1] .. ";" .. one[2] end
    same(table.concat(left, " "), "", "nothing waits any more")
    same(#world.errors, 0, "nothing red")
end

------------------------------------------------------------------ what older versions had counted

if OLD then
    -- Version 2.3.0, as it was: ten times through Zul'Farrak, and a card for it. And two years before, at the right level, a
    -- few clears whose steps he keeps, with their days.
    local net, w = Alone(nil, nil, OLD)
    local early = math.floor(w.server) - 700 * DAY
    for i, key in ipairs({ FARRAK, "run:807", SCHOLO }) do
        local its = w.ns.Dungeons.Get(key)
        local kills = {}
        for place, boss in ipairs(its.bosses) do kills[place] = { boss.id, 60 * place } end
        local at = early + i * 3000
        w.ns.char.runs[i] = { map = its.map, at = at, till = at + 3000, day = w.ns.Game.DayOf(at), level = 50, high = 50, fell = 0, many = 1,
            kills = kills, inside = 3000 }
    end
    w.ns.char.wild.longest, w.ns.char.wild.spree = 60, 7
    w.ns.char.duels[1] = { at = early, day = w.ns.Game.DayOf(early), result = "won", class = "MAGE", key = "zone:1446", low = true }
    w.ns.RunTotals.Anew()
    w.ns.Changed()
    Pass(net, 30)
    local cards = Cards(w, function()
        for _ = 1, 10 do
            Through(net, { w }, FARRAK, 20)
            Out(net, { w })
        end
        Pass(net, 60)
    end)
    check(cards:find("10 dungeons cleared in one day | Milestone | Step 5 of 5", 1, true) ~= nil, "2.3.0 made that a Milestone: " .. cards)
    same(w.ns.char.feats.day.step .. " " .. w.ns.char.feats.flawless.step .. " " .. w.ns.char.feats.spree.step, "5 3 4", "its steps")
    -- One of its Legendary steps was still to be told.
    w.ns.char.due = { { w.ns.Challenges.Get("spree").number, 4 }, { w.ns.Challenges.Get("solo").number, 5 } }
    local at = w.ns.char.feats.flawless[1]
    local world = w.again({ guild = "The Made Up", members = { { name = "Grimtusk Ironjaw", online = true } } }, 3600, C.addonDir).ready()
    cards = Cards(world, function() world.pass(90) end)
    same(world.ns.VERSION ~= "2.3.0", true, "now this version")
    local figures = Figures(world)
    same(("%d %d %d %d %d %d"):format(figures.day, figures.cleared, figures.flawless, figures.full, figures.spree, figures.unhurt), "3 3 3 3 0 3",
        "what is left: the three of long ago")
    same(("%d %d %d"):format(world.ns.char.feats.day.step, world.ns.char.feats.flawless.step, world.ns.char.feats.spree.step), "2 1 0",
        "the steps that he has not are taken back")
    same(world.ns.char.feats.flawless[1] == at and world.ns.char.feats.flawless[2], nil, "one that he has keeps its day, the others are gone")
    same(cards, "", "no card for any of it")
    local said = Loud(world)
    check(not said:find("world kills in a row", 1, true), "nor is that Legendary step told any more: " .. said)
    -- It is done once: a step reached from now on stays, whatever comes.
    local steps = Steps(world)
    world = world.again({}, 3600).ready()
    world.pass(60)
    same(Steps(world), steps, "the next login changes nothing")
    same(#world.errors, 0, "nothing red")

    -- What one with that version tells is counted in his way: none of it is shown, nor is his Legendary step; what both count
    -- alike is.
    local mine, odoba, grim, zul = C.Guild(function(net_) net_.add("Drozz", { total = 6000, level = 60, class = "MAGE", raceID = 5 }, nil, OLD) end)
    local old = mine.worlds[5]
    for _, one in ipairs({ old, zul }) do
        for i = 1, 12 do
            local its = one.ns.Dungeons.Get(SCHOLO)
            local kills = {}
            for place, boss in ipairs(its.bosses) do kills[place] = { boss.id, 60 * place } end
            local when = math.floor(one.server) - (40 - i) * DAY
            one.ns.char.runs[i] = { map = its.map, at = when, till = when + 3000, day = one.ns.Game.DayOf(when), level = 60, high = 60, fell = 0,
                many = 1, kills = kills, inside = 3000 }
        end
        one.ns.RunTotals.Anew()
        one.ns.Changed()
    end
    local news = Cards(odoba, function() Pass(mine, 90) end)
    Pass(mine, 320)
    local function Whose(key)
        local list = {}
        for _, its in ipairs(odoba.ns.Challenges.Of(key)) do list[#list + 1] = Plain(its.name) .. " " .. its.figure end
        return table.concat(list, ", ")
    end
    same(Whose("cleared") .. " | " .. Whose("unhurt") .. " | " .. Whose("solo"), "Zulgar 12 | Zulgar 12 | Drozz 1, Zulgar 1",
        "of the one with 2.3.0 only what is counted alike")
    check(news:find("Zulgar | " .. LEGENDARY .. " | 10 deathless dungeons in a row", 1, true) ~= nil, "the one with this version: his card: " .. news)
    check(not news:find("Drozz | " .. LEGENDARY .. " | 10 deathless", 1, true), "the other one: none for that: " .. news)
    same(#grim.errors + #old.errors, 0, "nothing red")
    Fine(mine, "what older ones tell")
end

C.Done()
