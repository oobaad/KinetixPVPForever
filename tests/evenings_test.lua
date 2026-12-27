-- Evenings at random: battlegrounds, kills, deaths and duels in the world, quests, some of them handed in again and again, the
-- reputation games and quests give, honor spent, ranks gained, reloads, the game left and entered again, hours in between.
-- What came, and where from, is known here; what the log has of it must be the same: the sums of every source, each single
-- game, quest and day, their rows in their order, the card after each game, the screen for each new rank, and what every
-- page of the window shows, those of each battleground, World PVP and the quests too; at the end anything in the window is
-- clicked and dragged in any order. One in three begins with the version 0.4.0 and is updated on the way:
-- that one is played a second time with this version from the start, and both logs must be one.
-- usage (from the project's folder): lua tests/evenings_test.lua KinetixPVPForever [how many] [the first one's number]
local addonDir = arg[1] or "KinetixPVPForever"
local OLD = dofile("tests/older.lua")("0.4.0")
local evenings, first = tonumber(arg[2]) or 300, tonumber(arg[3]) or 1
local World = dofile("tests/madeup_game.lua")
local Read, Places = dofile("tests/read_cards.lua"), dofile("tests/places.lua")
local Seen = Read.Seen
local R = math.random

-- The battlegrounds, their marks, whether they give Rank Points, and the number of the Horde's faction there.
local FIELDS = { { 489, "Warsong Gulch", 20558, true, 889 }, { 529, "Arathi Basin", 20559, true, 510 },
    { 30, "Alterac Valley", 20560, false, 729 }, { 2997, "Darkspear Islands", 274895, true, 2798 } }
local ZONES = { { 1446, "Tanaris" }, { 1452, "Winterspring" }, { 1434, "Stranglethorn Vale" } }
local CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }
local TOTALS = { [0] = 0, 750, 1650, 2700, 3900, 5250, 6750, 8400, 10200, 12150, 14250, 16600, 19100, 21750, 24750 }
-- What the game may do, as it is not known yet: give the number of each gain's source, of none, of some, or send no event
-- for honor at all, so that only the chat's line tells of it.
local TOLD = { "each source told", "no source told", "a source told now and then", "honor told by the chat alone" }

local function Figure(n) return (tostring(math.floor(n)):reverse():gsub("(%d%d%d)(%d)", "%1,%2"):gsub("(%d%d%d)(%d)", "%1,%2"):reverse()) end
-- A score as the window writes it: "2,000–1,450".
local function Score(words) return (words:gsub("(%d)(%d%d%d)%f[%D]", "%1,%2")) end
local function Count(many, one) return Figure(many) .. " " .. one .. (many == 1 and "" or "s") end
local function Whole(figure) return math.floor(figure + 0.5) end
-- "9th", as the window writes a place.
local function Placed(at)
    local ends = ({ "st", "nd", "rd" })[at % 10]
    if not ends or at % 100 >= 11 and at % 100 <= 13 then ends = "th" end
    return at .. ends
end
-- What he had the most of in one game, by its words in gold.
local NAMES_ = { kills = "Kills", blows = "Killing blows", deaths = "Deaths", damage = "Damage", healing = "Healing" }
local GREEN, RED = "ff7ddf72", "ffff806a"
local BEST = { kills = "Best kills", blows = "Best killing blows", damage = "Best damage", healing = "Best healing",
    honor = "Best honor" }

-- One evening: { differences }, what happened in words, how the game told, whether it began with the old version, and the
-- character's log at its end. anew: with this version from the start, whatever it began with before.
local function Evening(seed, anew)
    math.randomseed(seed)
    local told = R(4)
    local quests, here = {}, {}
    for id = 1, 12 do
        quests[id] = { name = "Quest " .. id .. "!", honor = R(20, 500), points = R(3) == 1 and 50 * R(5, 15) or nil }
        if R(8) > 1 then here[id] = true end
    end
    -- Three that can be handed in again and again, two of them of one name.
    for id = 13, 15 do
        quests[id] = { name = id == 13 and "Again!" or "Either way!", honor = R(20, 200), points = R(3) == 1 and 50 * R(5) or nil }
        if R(4) > 1 then here[id] = true end
    end
    local old = R(3) == 1 and OLD ~= nil
    local began, fresh = old, false
    for id = 1, old and 15 or 0 do here[id] = true end
    local start = ({ 0, 5350, 8250, 14100 })[R(4)]
    local liked = {}
    for _, field in ipairs(FIELDS) do liked[field[5]] = { 3000 + R(0, 900), 5, 3000, 9000 } end
    local w = World(old and not anew and OLD or addonDir, { game = { quests = quests, here = here, total = start, limit = 14,
        honor = R(0, 3000), late = R(0, 25) / 10, retold = R(2) == 1, reputation = liked,
        stats = { [1501] = tostring(R(0, 40)), [319] = "7", [320] = "4" } } })
    w.server = w.server + R(0, 47) * 1800
    w.load().ready()
    local want, story, nextQuest, wrong = {}, {}, 1, {}
    -- What the log has to hold: the battleground games in their order, what else each day brought, and the quests.
    local games, days, game, duels = {}, {}, nil, {}
    local turned, count = {}, 0
    -- When each came, counted: a hand-in as it was done, a game as it ended, a zone's day as the last of it came.
    local function Now()
        count = count + 1
        return count
    end

    -- The day of the log, at this version: from four in the morning.
    local function Today() return math.floor((w.server - 21600 - 4 * 3600) / 86400) end
    local function Say(...) story[#story + 1] = (...):format(select(2, ...)) end
    local function Compare(what, got, truth)
        if got ~= truth then wrong[#wrong + 1] = ("%s: [%s], it is [%s]"):format(what, got, truth) end
    end
    local function Number(number)
        if told == 1 or told == 3 and R(2) == 1 then return number end
    end
    local function Nothing()
        return { honor = 0, points = 0, kills = 0, games = 0, won = 0, killHonor = 0, times = 0, rep = 0, deaths = 0 }
    end
    local function Came(key, what)
        local day = Today()
        local to = key:sub(1, 3) == "bg:" and game or nil
        if not to then
            days[day] = days[day] or {}
            days[day][key] = days[day][key] or Nothing()
            to = days[day][key]
            to.at = Now()
        end
        want[key] = want[key] or Nothing()
        for field, amount in pairs(what) do
            want[key][field], to[field] = want[key][field] + amount, to[field] + amount
        end
    end
    local function Rank()
        local rank = 0
        for i = 1, 14 do if w.game.total >= TOTALS[i] then rank = i end end
        return rank
    end
    -- Whether this version runs; the rank it knew him by: what it found, or the last one whose screen came; and since when it
    -- runs: a rank that comes in its first seconds it may take for what was there (either).
    local function Runs() return not old or anew end
    local known, since, either = nil, nil, false
    local function Met() known, since, either = Rank(), w.server, false end
    -- What the addon keeps of his runs of games won and of his games with others and alone is what it comes to, reckoned
    -- anew: nothing changes a game in the log unnoticed.
    local function Kept(what)
        local Teammates = w.ns.Teammates
        if not Teammates then return end
        local function All()
            local own, ours = Teammates.Runs()
            local alone, guild = Teammates.Alone() or {}, Teammates.Guild() or {}
            return table.concat({ own.now, own.best, ours.now, ours.best, #Teammates.People(), #Teammates.Groups(), alone.won or 0,
                alone.lost or 0, alone.games or 0, guild.games or 0 }, " ")
        end
        local kept = All()
        Teammates.Anew()
        Compare("the records kept, " .. what, kept, All())
    end
    -- What the window keeps of the log's sums (PageTotals.lua), and the challenges of theirs, is what they come to, added up
    -- anew, after each single thing that happens. In one evening of four, as it takes its time.
    local function Text(value)
        if type(value) ~= "table" then return tostring(value) end
        local words = {}
        for key, its in pairs(value) do
            -- An entry of the log is itself, however much of it is known by now: only how many there are is told.
            local list = key == "parts" or key == "all" or key == "entries"
            words[#words + 1] = tostring(key) .. "=" .. (key == "entry" and "." or list and #its or Text(its))
        end
        table.sort(words)
        return "{" .. table.concat(words, " ") .. "}"
    end
    -- The first of it that is not the same.
    local function Unlike(kept, now)
        local at = 1
        while kept:sub(at, at) == now:sub(at, at) do at = at + 1 end
        while at > 1 and not kept:sub(at, at):find("[{ ]") do at = at - 1 end
        return kept:sub(at, at + 60), now:sub(at, at + 60)
    end
    local function Added(world, after)
        -- By the addon's own table: the tests' (madeup_addons.lua) makes a page he never opened as soon as it is asked for.
        local own = world.own
        if not own.char or wrong.kept then return end
        if not own.Window then world.env.C_AddOns.LoadAddOn("KinetixPVPForever_Window") end
        local Page = own.PageTotals
        local function All()
            local words = {}
            for _, only in ipairs({ "all", "bg:489", "bg:529", "world", "quest", "duel" }) do
                words[#words + 1] = Text(Page.History(only ~= "all" and only or nil))
            end
            for _, field in ipairs({ "all", "bg:489", "bg:2997" }) do
                field = field ~= "all" and field or nil
                words[#words + 1] = Text({ Page.Records(field), Page.Averages(field), Page.Queued(field), { Page.Each(field) } })
            end
            words[#words + 1] = Text({ { Page.Summary() }, Page.Places(), Page.Climb() })
            return words
        end
        local kept = All()
        Page.Forget()
        for i, words in ipairs(All()) do
            if kept[i] ~= words then
                wrong.kept = true
                Compare(("the sums kept (%d), after %s"):format(i, after), Unlike(kept[i], words))
            end
        end
        local had, now = own.Challenges.Parts().Logged()
        if had and Text(had) ~= Text(now) then
            wrong.kept = true
            Compare("the challenges' sums kept, after " .. after, Unlike(Text(had), Text(now)))
        end
    end
    if seed % 4 == 0 and (not old or anew) then w.after = Added end
    if Runs() then Met() end
    local function Again(change, gap, must)
        local update = old and (must or R(2) == 1)
        -- A new rank's points are there by the time it is loaded anew.
        while w.game.stale do w.pass(1) end
        fresh = true
        -- A new rank's screen in view has been seen.
        local seen = Runs() and Read.Rise(w):match("^Rank (%d+)")
        if seen then known, either = tonumber(seen), false end
        local begun = update and not anew
        if update then
            old = false
            Say("updated")
        end
        w = w.again(change, gap, update and addonDir or nil)
        w.enter(nil, gap ~= nil)
        if begun then Met() end
        Kept("just back")
        w.pass(1)
        w.answer()
    end
    local function Into(field)
        game = Nothing()
        game.name, game.field, game.began, game.deaths = field[2], field, w.game.total, nil
        games[#games + 1] = game
        w.travel(field[1])
    end
    local function Ended() game.at, game.day, game.clock = Now(), Today(), w.server end
    -- The wins so many Rank Points take: 100 a win, as no battleground has the Call to Arms on these evenings (a win in one
    -- gives 150: the log's suite and the pages' look at that).
    local function Wins(left)
        local many = math.ceil(left / 100)
        return many == 1 and "1 win" or Figure(many) .. " wins"
    end
    -- How many he has won in a row with this one, from two on; in gold where he never won more.
    local function Row()
        local now, most = 0, 0
        for _, one in ipairs(games) do
            now = one.result == "won" and now + 1 or 0
            most = math.max(most, now)
        end
        return now > 1 and (", %d wins in a row%s"):format(now, now == most and "*" or "") or ""
    end
    -- The card a while after the player has left a battleground, its bar at its end; any: whether there is one to come.
    local function TheCard(any)
        w.watch(6)
        -- That of 0.4.0 has other words.
        if not Runs() then return end
        local words = ""
        -- A new rank has a screen of its own in the card's place.
        if any and Rank() == known then
            local total, next = game.began + game.points, nil
            for rank = 1, 14 do if total < TOTALS[rank] then next = next or rank end end
            -- In gold, and by that word, what he had more of than in any game before, five of them at the least of which that is
            -- known: his kills and the honor are of each, all else of those whose scoreboard was.
            local list, best = { ("%s%s / %s%s"):format(game.result == "won" and "Victory" or "Defeat",
                game.score and " " .. Score(game.score) or "", game.name, Row()) }, {}
            for key in pairs(BEST) do
                local most, many = 0, 0
                for _, one in ipairs(games) do
                    if one ~= game and one.result ~= "left" and one[key] then most, many = math.max(most, one[key]), many + 1 end
                end
                best[key] = many >= 5 and (game[key] or 0) > most
            end
            local function Add(key, word, some)
                if some then list[#list + 1] = (best[key] and BEST[key] or word) .. " " .. Figure(game[key]) .. (best[key] and "*" or "") end
            end
            Add("kills", "Kills", true)
            Add("deaths", "Deaths", game.deaths)
            Add("honor", "Honor", game.honor > 0)
            Add("points", "Rank Points", game.points > 0)
            Add("rep", "Reputation", game.rep > 0)
            for _, key in ipairs({ "blows", "damage", "healing" }) do Add(key, "", best[key]) end
            if game.field[4] then
                list[#list + 1] = ("%s / %s"):format(Figure(total - (TOTALS[next - 1] or 0)), Figure(TOTALS[next] - (TOTALS[next - 1] or 0)))
                list[#list + 1] = ("%s to %s"):format(Wins(TOTALS[next] - total), w.env[("PVP_RANK_%d_0"):format(next + 4)])
            else
                list[#list + 1] = "Alterac Valley gives no Rank Points"
            end
            words = table.concat(list, " | ")
            local places = Places(w, w.ns.ResultCard.Frame())
            for _, faults in ipairs({ places.wrong, places.cut }) do
                for _, fault in ipairs(faults) do wrong[#wrong + 1] = "the card: " .. fault end
            end
        end
        Compare("the card", Read.Card(w), words)
    end
    -- The window as it stands: each piece in its place, no word cut short.
    local function Stands(what)
        local at = Places(w)
        for _, list in ipairs({ at.wrong, at.cut }) do
            for _, words in ipairs(list) do wrong[#wrong + 1] = what .. ": " .. words end
        end
    end
    -- The screen for a new rank, once he is out in the world: of the highest he came to in all that, and each once. It has
    -- opened the window for itself, and a click closes both.
    local function Risen()
        w.pass(3)
        if not Runs() then return end
        local rank, rise = Rank(), Read.Rise(w)
        local shown = rise:match("^Rank (%d+)")
        if rank > known or either and shown then
            local name = w.env[("PVP_RANK_%d_0"):format(rank + 4)]
            Compare("the screen for a new rank", rise:match("^Rank %d+ | " .. name) or rise, ("Rank %d | %s"):format(rank, name))
            Stands("the screen for a new rank")
            if shown then w.click(w.ns.NewRankPage.Parts().click) end
            Say("rank %d", rank)
        elseif shown then
            Compare("the screen for a new rank", rise, "none")
        end
        Compare("the window after it", tostring(w.ns.IsOpen()), "false")
        known, either = rank, false
    end
    -- As a rank is gained the old version is at a loss for a minute. What comes in that minute besides, or a reload in it,
    -- can not all be put right; such haste is left out of its part, and more than one rank, a quest the game knows nothing of
    -- yet, and Rank Points from the arena or none from a battleground that has some for everybody.
    local started = Rank()
    local function Calm()
        if not old then return end
        w.pass(70)
        if Rank() > started then Again(nil, R(2, 6), true) end
    end
    -- A reload now and then, the interface back for a moment or for long.
    local function Reload()
        if R(6) > 1 then return end
        Again(nil, R(2, 6))
        w.pass(R(0, 9))
        Say("a reload")
    end
    -- What a battleground's side thinks more of him; the old version knows nothing of it, and the new one not of what comes in
    -- its first seconds, as it has yet to see how much they thought of him before.
    local function Thanks(field, by, key)
        if Runs() and w.server - since < 20 then return end
        w.rep(field[5], by)
        Say("%d reputation", by)
        if Runs() then Came(key, { rep = by }) end
    end
    local function Honor(amount, number)
        w.honor(amount, Number(number), nil, told == 4 and "silent" or nil)
        if told == 4 then w.fire("CHAT_MSG_COMBAT_HONOR_GAIN", "You have been awarded " .. amount .. " honor.") end
    end
    -- One kill, or a few at once.
    local function Kill(key)
        local many, before = R(4) == 1 and R(2, 4) or 1, R(2) == 1
        if before then w.kill(many) end
        for _ = 1, many do
            local honor = R(5, 30)
            Honor(honor, 6)
            Came(key, { honor = honor, killHonor = honor })
            Say("a kill for %d", honor)
        end
        if not before then w.kill(many) end
        Came(key, { kills = many })
        w.pass(R(0, 60) / 10)
    end
    local function Give(honor, points, number)
        local how = R(2) == 1 and "faction" or nil
        if R(2) == 1 then
            Honor(honor, number)
            if points > 0 then w.points(points, not how and Number(number) or nil, how) end
        else
            if points > 0 then w.points(points, not how and Number(number) or nil, how) end
            Honor(honor, number)
        end
        Say("gives %d/%d", honor, points)
        if Runs() and Rank() > known and w.server - since < 7 then known, either = Rank(), true end
    end

    local function HandIn(most)
        local some = {}
        for _ = 1, R(most) do
            if R(3) == 1 then
                local again = 12 + R(3)
                for _ = 1, R(4) do some[#some + 1] = again > 13 and 13 + R(2) or again end
            elseif nextQuest <= 12 then
                some[#some + 1], nextQuest = nextQuest, nextQuest + 1
            end
        end
        for _, id in ipairs(some) do
            local quest = quests[id]
            local points, before = quest.points or 0, R(2) == 1
            Say("quest %d", id)
            if before then Give(quest.honor, points, 3) end
            w.pass(R(0, 10) / 10)
            w.handIn(id)
            local at = { at = Now(), day = Today() }
            w.pass(R(0, 10) / 10)
            if not before then Give(quest.honor, points, 3) end
            w.answer()
            Came("quest:" .. quest.name, { honor = quest.honor, points = points, times = 1 })
            local one = { at = at.at, day = at.day, name = quest.name, honor = quest.honor, points = points, times = 1, rep = 0,
                quest = true }
            turned[#turned + 1] = one
            -- One that makes a battleground's side think more of him; not that of a game he left just now, whose it would be.
            local field = FIELDS[R(12)]
            if field and (not game or game.field ~= field) then
                local by = 10 * R(1, 9)
                local had = want["quest:" .. quest.name].rep
                Thanks(field, by, "quest:" .. quest.name)
                one.rep = want["quest:" .. quest.name].rep - had
            end
            w.pass(R(2, 7))
            if points > 0 then Calm() end
        end
    end
    -- The scoreboard of a match that is over, and the marks it gives: what a game tells of the player's place.
    local function Board()
        if R(3) == 1 then return end
        local of, mine = R(3, 20), { damage = R(0, 4000), healing = R(0, 2) * 500, blows = R(0, 9), deaths = R(0, 9), kills = R(0, 40),
            honor = R(0, 500), others = {} }
        local place = { damage = 1, healing = 1, of = of }
        for i = 1, of - 1 do
            local other = { i % 2, R(0, 4000), R(0, 2000) }
            mine.others[i] = other
            if other[2] > mine.damage then place.damage = place.damage + 1 end
            if other[3] > mine.healing then place.healing = place.healing + 1 end
        end
        w.scored(mine)
        game.blows, game.deaths = mine.blows, mine.deaths
        want["bg:" .. game.name].deaths = want["bg:" .. game.name].deaths + mine.deaths
        -- The old version keeps no place, and no marks.
        if old and not anew then return end
        game.place = ("%d %s of %d"):format(place.damage, mine.healing > 0 and place.healing or "-", of)
        game.damage, game.healing, game.places = mine.damage, mine.healing, place
    end
    -- What the top of the screen says as a match ends: the Alliance's figure, then the Horde's; now and then nothing, or what
    -- does not go with how it ended.
    local function Top(winner)
        w.game.widgets = {}
        if R(5) == 1 then return end
        local most = game.field[1] == 529 and 2000 or 3
        local lost = most == 3 and R(0, 2) or 10 * R(0, 199)
        local horde, alliance = winner == 0 and most or lost, winner == 0 and lost or most
        local odd = R(8) == 1
        if odd then horde, alliance = alliance, horde end
        if game.field[1] == 529 then
            w.game.widgets = { { 1645, 14 }, { 7467, 3, { leftBarValue = alliance, leftBarMax = most, rightBarValue = horde, rightBarMax = most } } }
        elseif game.field[4] then
            w.game.widgets = { { 1640, 14 }, { 1891, 0, { text = alliance .. "/3" } }, { 1892, 0, { text = horde .. "/3" } } }
        else
            w.game.widgets = { { 1700, 0, { text = "Reinforcements: " .. R(0, 600) } }, { 1701, 0, { text = "Reinforcements: " .. R(0, 600) } } }
            return
        end
        if not odd and (anew or not old) then game.score = horde .. "\u{2013}" .. alliance end
    end
    -- Its marks: as the match ends, or by mail, the bags being full; none by mail of what the old version sees.
    local mail = {}
    local function Marks(won)
        local many = won and 3 or 1
        if R(3) > 1 or old then
            w.marks(game.field[3], many)
        else
            mail[#mail + 1] = { game.field[3], many }
            Say("%d marks by mail", many)
        end
        if anew or not old then game.marks = many end
    end
    -- The mail opened, all of it at the end: one by one in any order, or several at once. Some marks are spent in between,
    -- but not in the seconds after a reload in which the log does not look yet.
    local function Open(all)
        w.pass(6)
        while mail[1] and (all or R(3) > 1) do
            local its = table.remove(mail, R(#mail))
            for i = #mail, 1, -1 do
                if mail[i][1] == its[1] and R(2) == 1 then its[2] = its[2] + table.remove(mail, i)[2] end
            end
            Say("%d marks out of the mail", its[2])
            w.marks(its[1], its[2])
            w.pass(R(0, 20) / 10)
        end
        if R(3) == 1 then
            local item = FIELDS[R(4)][3]
            w.marks(item, -R(0, w.game.items[item] or 0))
        end
    end
    local function Battle()
        local field = FIELDS[R(4)]
        local key = "bg:" .. field[2]
        Into(field)
        Say("into %s", field[2])
        w.pass(R(6, 60))
        for _ = 1, R(0, 6) do Kill(key) end
        if R(2) == 1 then Thanks(field, R(5, 45), key) end
        if R(8) == 1 then
            w.travel(1446)
            Came(key, { games = 1 })
            game.result = "left"
            Ended()
            Say("out before the end")
            w.pass(R(65, 90))
            return TheCard(false)
        end
        if R(5) == 1 then
            Say("a reload in the match")
            Again(nil, R(2, 6))
            w.pass(R(6, 20))
            for _ = 1, R(0, 3) do Kill(key) end
        end
        local honor, points, when, winner = R(20, 400), R(3) == 1 and 0 or R(25, 150), R(4), R(0, 1)
        if not field[4] then points = 0 elseif old then points = math.max(points, 25) end
        -- Never what a game in the week's Call to Arms battleground gives (150 won, 35 lost), which would tell the addon of
        -- one: these evenings have none (the log's suite and the window's look at that).
        if points == (winner == 0 and 150 or 35) then points = points - 1 end
        if when == 1 then Give(honor, points, 7) end
        w.pass(R(0, 20) / 10)
        local early = R(4) == 1
        if early then Marks(winner == 0) end
        w.pass(R(0, 10) / 10)
        Top(winner)
        if R(6) == 1 then
            w.game.over, w.game.winner = true, winner      -- no event tells of the end
            w.fire("CURRENCY_DISPLAY_UPDATE")
            w.pass(4)
            Say("over, untold")
        else
            w.matchOver(winner)
            Say("over")
        end
        Came(key, { honor = honor, points = points, games = 1, won = winner == 0 and 1 or 0 })
        Ended()
        game.result, game.ranked = winner == 0 and "won" or "lost", field[4]
        w.pass(R(0, 20) / 10)
        if R(3) > 1 then Thanks(field, R(5, 45), key) end
        Board()
        if when == 2 then Give(honor, points, 7) end
        w.pass(R(0, 15))
        if not early then Marks(winner == 0) end
        w.pass(R(0, 3))
        if when == 4 and R(2) == 1 then
            local straight = FIELDS[R(4)]
            Into(straight)
            Say("straight into %s", straight[2])
            w.pass(R(0, 5))
            Give(honor, points, 7)
            w.pass(10)
            w.travel(1446)
            Came("bg:" .. straight[2], { games = 1 })
            game.result = "left"
            Ended()
            w.pass(R(65, 90))
            return TheCard(false)
        end
        w.travel(1446)
        Say("out")
        fresh = false                            -- loaded anew after this the interface has no card
        if when >= 3 then
            w.pass(R(0, 5))
            Reload()
            if R(3) == 1 and not old then
                w.pass(4)
                HandIn(1)
            end
            Give(honor, points, 7)
            w.pass(R(0, 5))
            Calm()
            Reload()
        end
        if R(3) == 1 then
            w.pass(R(4, 9))
            Calm()
            HandIn(2)
        end
        if R(3) == 1 then Open() end
        w.pass(R(65, 90))
        TheCard(not fresh)
    end
    -- He is killed out there, by another player or by anything else; the game's own count of the first goes up a moment later.
    local function Die(key)
        local by = R(3) > 1 and "player" or nil
        w.game.at = { R(0, 100) / 100, R(0, 100) / 100 }
        w.die(by)
        Say(by and "killed by a player" or "dead")
        if by and Runs() then Came(key, { deaths = 1 }) end
        w.pass(R(9, 14))
    end
    -- A duel or two, with somebody he has picked out or not; one in three ends with neither the winner.
    local function Duel()
        w.pass(R(5, 9))
        for _ = 1, R(2) do
            local class, result = R(3) > 1 and CLASSES[R(#CLASSES)] or nil, ({ "won", "lost" })[R(3)]
            w.duel(result, class and { name = "Gruntz Madeup", class = class, race = "Orc" })
            Say("a duel, %s", result or "nobody's")
            if result and Runs() then duels[#duels + 1] = { result = result, class = class, day = Today(), at = Now() } end
            w.pass(R(9, 14))
        end
        Reload()
    end
    local function Hunt()
        local zone = ZONES[R(3)]
        w.walk(zone[1])
        w.pass(R(1, 10))
        Say("in %s", zone[2])
        for _ = 1, R(1, 4) do
            Kill("world:" .. zone[2])
            if R(4) == 1 then Die("world:" .. zone[2]) end
        end
        w.pass(R(4, 9))
        Calm()
        Reload()
    end
    local function Arena()
        w.walk(1434, "Battle Ring")
        Say("in the arena")
        w.pass(R(1, 10))
        for _ = 1, R(0, 3) do Kill("world:Gurubashi Arena") end
        if R(2) == 1 then Die("world:Gurubashi Arena") end
        if R(2) == 1 then
            w.pass(3)
            local honor, points = R(20, 60), R(50, 150)
            if old then points = 0 end
            Give(honor, points, 8)
            Came("world:Gurubashi Arena", { honor = honor, points = points })
        end
        w.pass(R(4, 9))
        Calm()
        Reload()
        w.pass(R(5, 12))
    end
    local function Quests()
        HandIn(3)
        Calm()
        Reload()
        w.pass(R(5, 12))
    end
    local function Spend()
        w.honor(-R(0, math.min(500, w.game.honor)))
        Say("spent")
        w.pass(R(1, 10))
    end
    local function Leave()
        Open(true)
        Say("out of the game")
        Again(nil, R(3) == 1 and R(100, 40000) or nil)
        w.pass(R(6, 20))
    end
    local function Hours()
        Open(true)
        w.pass(10)
        w.pass(R(1, 30) * 3600)
        Say("hours")
    end

    local ACTS = { Battle, Battle, Battle, Battle, Hunt, Hunt, Quests, Quests, Arena, Spend, Leave, Hours, Duel }
    for _ = 1, R(4, 14) do
        ACTS[R(#ACTS)]()
        Calm()
        Kept("after all that")
        Risen()
    end
    w.pass(10)
    Open(true)
    while old do
        Leave()
        w.pass(10)
    end

    ------------------------------------------------------------------ the sums

    local char = w.env.KinetixPVPForeverChar
    local whole = not began or anew               -- played with this version from its beginning
    local rows, found = w.rows("all")
    local recorded = 0
    for key, came in pairs(want) do
        for field, amount in pairs(came) do
            local has = rows[key] and rows[key][field] or 0
            -- What a match gave just after a kill can only be told from the kill's honor by the game's number.
            if has ~= amount and (field ~= "killHonor" or told == 1) then
                wrong[#wrong + 1] = ("%s %s: came %d, recorded %d"):format(key, field, amount, has)
            end
        end
        recorded = recorded + came.points
    end
    for key, row in pairs(rows) do
        if not want[key] and row.honor + row.points + row.kills + row.games > 0 then
            wrong[#wrong + 1] = ("%s: %d/%d from nothing"):format(key, row.honor, row.points)
        end
    end
    Compare("Rank Points in all", found.points .. ", before the log " .. (found.before or 0), w.game.total .. ", before the log " .. start)
    if char.season and char.season.last then wrong[#wrong + 1] = "a new season, and there was none" end

    ------------------------------------------------------------------ each game, and what each day brought

    local played, has = {}, {}
    for _, row in ipairs((w.list("all"))) do
        if row.kind == "bg" then
            played[#played + 1] = row
        elseif row.entry then
            local day = row.entry.day
            has[day] = has[day] or {}
            local key = row.kind .. ":" .. row.name
            local its = has[day][key]
            -- Its day went from nine to nine in the old version: there a zone may have two entries on one, one row on the page.
            if whole and its and row.kind ~= "quest" then wrong[#wrong + 1] = ("%s twice in a day"):format(row.name) end
            its = its or Nothing()
            for field in pairs(Nothing()) do its[field] = its[field] + row[field] end
            has[day][key] = its
        end
    end
    table.sort(played, function(a, b) return a.number < b.number end)
    Compare("games", tostring(#played), tostring(#games))
    local function Differs(what, row, came)
        for _, field in ipairs({ "honor", "points", "kills", "killHonor", "rep", "deaths" }) do
            local amount = came[field] or 0
            if row[field] ~= amount and (field ~= "killHonor" or told == 1) then
                wrong[#wrong + 1] = ("%s, %s: came %d, recorded %d"):format(what, field, amount, row[field])
            end
        end
    end
    for i, came in ipairs(games) do
        local row = played[i]
        if row then
            local what, entry = ("game %d, %s"):format(i, came.name), row.entry
            Compare(what, ("%s %s%s day %d"):format(row.name, tostring(entry.result), row.on and ", on" or "", entry.day),
                ("%s %s day %d"):format(came.name, came.result, came.day))
            Differs(what, row, came)
            local place = entry.place
            Compare(what .. ", its place", place and ("%d %s of %d"):format(place.damage, place.healing or "-", place.of) or "none",
                came.place or "none")
            Compare(what .. ", its line", ("%s %s"):format(entry.blows, entry.deaths), ("%s %s"):format(came.blows, came.deaths))
            Compare(what .. ", its marks", tostring(entry.marks), tostring(came.marks))
            Compare(what .. ", its score", entry.score and entry.score[1] .. "\u{2013}" .. entry.score[2] or "none", came.score or "none")
        end
    end
    -- An older version's day went from nine in the morning: what a zone brought before and after four stays one.
    for day, rows_ in pairs(whole and days or {}) do
        for key, came in pairs(rows_) do
            local row = has[day] and has[day][key]
            if row then
                Differs(("day %d, %s"):format(day, key), row, came)
                has[day][key] = nil
            elseif came.honor + came.points + came.kills + came.rep + came.deaths > 0 then
                wrong[#wrong + 1] = ("day %d: nothing of %s"):format(day, key)
            end
        end
    end
    for day, rows_ in pairs(whole and has or {}) do
        for key in pairs(rows_) do wrong[#wrong + 1] = ("day %d: %s from nothing"):format(day, key) end
    end

    ------------------------------------------------------------------ the rows in their order

    -- The truth: the newest first; the same quest several times in a row is one, how often before its name; a battleground
    -- left with nothing come of it is none.
    local function Any(one) return one.honor + one.points + (one.kills or 0) + one.rep + (one.deaths or 0) > 0 end
    local function Order(day)
        local came, truth, sum = {}, {}, { won = 0, lost = 0, honor = 0, points = 0, rep = 0 }
        for _, list in ipairs({ turned, games }) do
            for _, one in ipairs(list) do
                if one.day == day and (one.result ~= "left" or Any(one)) then came[#came + 1] = one end
            end
        end
        for key, one in pairs(days[day] or {}) do
            if not key:find("^quest:") and Any(one) then
                one.name = key:match(":(.*)$")
                came[#came + 1] = one
            end
        end
        -- The duels of a day are one row, at the time of the last.
        local fought = Nothing()
        for _, one in ipairs(duels) do
            if one.day == day then fought.name, fought.at = "Duels", one.at end
        end
        if fought.at then came[#came + 1] = fought end
        table.sort(came, function(a, b) return a.at > b.at end)
        local last
        for _, one in ipairs(came) do
            sum.honor, sum.points, sum.rep = sum.honor + one.honor, sum.points + one.points, sum.rep + one.rep
            if sum[one.result] then sum[one.result] = sum[one.result] + 1 end
            if last and last.quest and one.times > 0 and last.name == one.name then
                last.times, last.honor, last.points = last.times + one.times, last.honor + one.honor, last.points + one.points
                last.rep = last.rep + one.rep
            else
                last = { name = one.name, times = one.times, honor = one.honor, points = one.points, rep = one.rep,
                    quest = one.times > 0 }
                truth[#truth + 1] = last
            end
        end
        for i, one in ipairs(truth) do truth[i] = ("%s x%d %d/%d/%d"):format(one.name, one.times, one.honor, one.points, one.rep) end
        return ("%dW %dL %d/%d/%d: "):format(sum.won, sum.lost, sum.honor, sum.points, sum.rep) .. table.concat(truth, ", ")
    end
    local shown, history = {}, w.ns.PageTotals.History()
    for i, day in ipairs(history) do
        if day.day then
            local got = {}
            for n, row in ipairs(day.rows) do
                got[n] = ("%s x%d %d/%d/%d"):format(row.name, row.times or 0, row.honor, row.points, row.rep)
            end
            if shown[day.day] then wrong[#wrong + 1] = "two groups of one day" end
            shown[day.day] = true
            if whole then
                Compare("day " .. day.day, ("%dW %dL %d/%d/%d: "):format(day.won, day.lost, day.honor, day.points, day.rep)
                    .. table.concat(got, ", "), Order(day.day))
            end
        else
            -- What was there before the log: the made-up character's kills, and the Rank Points it began with.
            local row = day.rows[1]
            Compare("before the log", ("%d of %d: %s %d/%d, %d kills"):format(i, #history, row.name, row.honor, row.points, row.kills),
                ("%d of %d: Games 0/%d, 812 kills"):format(#history, #history, start))
        end
    end

    ------------------------------------------------------------------ the window, as it is seen

    local DASH = "\u{2013}"
    local function Join(list, between)
        local some = {}
        for i = 1, list.n or 12 do if list[i] and list[i] ~= "" then some[#some + 1] = tostring(list[i]) end end
        return table.concat(some, between or " | ")
    end
    local function Won(sum) return Whole(sum.won / (sum.won + sum.lost) * 100) .. "%" end
    local function Both(won, lost) return won .. DASH .. lost end
    -- A page by its word in the menu, or by what leads to it.
    local function Page(word)
        Seen(w).Click(word)
        w.pass(0.1)
        return Seen(w)
    end
    local function Lines(words, many)
        local list = {}
        for line in words:gmatch("[^\n]+") do if #list < many then list[#list + 1] = line end end
        return table.concat(list, "\n")
    end
    -- Of the games that count (Of(one)): those won, lost and left early; the sum of each figure and how many games tell it;
    -- the most won in a row, nothing in between.
    local DID = { "kills", "blows", "deaths", "damage", "healing" }
    local function Sum(Of)
        local sum = { won = 0, lost = 0, left = 0, row = 0, did = {}, of = {} }
        local row = 0
        for _, one in ipairs(games) do
            if Of(one) then
                sum[one.result] = sum[one.result] + 1
                row = one.result == "won" and row + 1 or 0
                sum.row = math.max(sum.row, row)
                for _, key in ipairs(one.result ~= "left" and DID or {}) do
                    if one[key] then sum.did[key], sum.of[key] = (sum.did[key] or 0) + one[key], (sum.of[key] or 0) + 1 end
                end
            end
        end
        return sum
    end
    local function Each(sum, key)
        local one = sum.did[key] and sum.did[key] / sum.of[key] or 0
        if one < 0.005 then return nil, 0 end
        return one >= 100 and Figure(Whole(one)) or (one < 0.095 and "%.2f" or "%.1f"):format(one), one
    end
    -- The most there was in one game played to its end, of all battlegrounds.
    local most = {}
    for _, one in ipairs(games) do
        for key in pairs(one.result ~= "left" and BEST or {}) do
            if (one[key] or 0) > (most[key] or 0) then most[key] = one[key] end
        end
    end
    char.side = nil
    w.ns.Toggle()
    w.pass(0.1)

    -- Who he is now, and how far it is to the next rank.
    local rank = Rank()
    local under = TOTALS[rank] or 0
    local function Title(n) return w.env[("PVP_RANK_%d_0"):format(n + 4)] end
    Compare("his rank", Seen(w).Left(), Join({ Join({ rank > 0 and Title(rank) or w.ns.Game.Name(),
        w.game.honor > 0 and Figure(w.game.honor) .. " honor" }), Figure(w.game.total - under) .. " / " .. Figure(TOTALS[rank + 1] - under),
        rank > 0 and rank, ("%s to %s, %s"):format(Figure(TOTALS[rank + 1] - w.game.total), Title(rank + 1),
        Wins(TOTALS[rank + 1] - w.game.total)) }, "\n"))

    -- A row for each battleground, in their own order, with the honor of it or that he has not been in; one for the world, one
    -- for all quests.
    local got = 0
    for _, came in pairs(want) do got = got + came.honor end
    local cards, tips = { Join({ "Battlegrounds", got > 0 and "honor" }) }, {}
    local function Liking(field) return w.game.reputation[field[5]][1] - 3000 end
    for i, field in ipairs(FIELDS) do
        local its, sum = want["bg:" .. field[2]] or { honor = 0, points = 0 }, Sum(function(one) return one.field == field end)
        cards[#cards + 1] = Join({ field[2]:match("^%S+"), sum.won + sum.lost > 0 and Both(sum.won, sum.lost)
            or sum.left > 0 and sum.left .. " left early" or "Not played", its.honor > 0 and Figure(its.honor) })
        tips[i] = { field[2]:match("^%S+"), Join({ field[2], not field[4] and "Rank Points = None" or its.points > 0
            and "Rank Points = " .. Figure(its.points), (w.game.items[field[3]] or 0) > 0 and "Marks = " .. Figure(w.game.items[field[3]]),
            ("Friendly = %s / 6,000"):format(Figure(Liking(field))), sum.left > 0 and "Left early = " .. sum.left }, " / ") }
    end
    local quest, world = { 0, 0, 0 }, { 0, 0, 0 }
    for key, came in pairs(want) do
        local sum = key:find("^quest:") and quest or key:find("^world:") and world
        if sum then sum[1], sum[2], sum[3] = sum[1] + came.honor, sum[2] + came.points, sum[3] + came.kills end
    end
    cards[#cards + 1] = Join({ "World PVP", world[3] > 0 and Count(world[3], "kill") or "None yet", world[1] > 0 and Figure(world[1]) })
    cards[#cards + 1] = Join({ "Quests", "0 of 10", quest[1] > 0 and Figure(quest[1]) })
    cards = table.concat(cards, "\n")
    Compare("the Summary", Seen(w).Right(), cards)
    for _, its in ipairs(tips) do Compare("under the pointer", Seen(w).Tip(its[1]), its[2]) end
    Stands("the Summary")

    -- When a game was: the time is the log's own, which is at most some seconds off; how long it took is the log's.
    local function Clock(entry) return (w.env.date("%I:%M %p", entry.till or entry.at):gsub("^0", "")) end
    local function Date(day)
        local noon = day * 86400 + 43200
        return os.date("!%A, %B", noon) .. " " .. tonumber(os.date("!%d", noon))
    end
    local function Of(many, one) return many .. " " .. one .. (many == "1" and "" or "s") end
    -- One game at the left: how it ended, when, and all its figures; under the pointer the damage and healing with his place in
    -- it, and which figure there never was more of in one game.
    local function Shown(one, entry)
        local ended = one.result ~= "left"
        local score = ended and one.score and Score(one.score)
        local list = { one.name .. " | " .. Clock(entry), (one.result == "won" and "Victory" or one.result == "lost" and "Defeat"
            or "Left early") .. (score and (one.field[1] == 529 and " | " or " ") .. score or "") }
        local function Add(key, word)
            if (one[key] or 0) > 0 then list[#list + 1] = word == "honor" and Figure(one[key]) .. " honor"
                or word == "Rank Points" and Figure(one[key]) .. " Rank Points" or Of(Figure(one[key]), word) end
        end
        Add("honor", "honor")
        Add("points", "Rank Points")
        Add("marks", "mark")
        Add("blows", "killing blow")
        Add("kills", "kill")
        Add("deaths", "death")
        return Join({ n = #list, table.unpack(list) })
    end
    local function AtLeft() return (Seen(w).Left():gsub("( %d+:%d+ [AP]M)[^\n]*", "%1", 1):gsub("\n", " | ")) end
    local function Told(what, one)
        local lines = "\n" .. Seen(w).Tips(true) .. "\n"
        for _, key in ipairs({ "damage", "healing" }) do
            local place = one.places and one.places[key]
            if key == "healing" and (one[key] or 0) == 0 then place = nil end
            Compare(what .. ", " .. key, lines:match(" / " .. key:gsub("^%l", string.upper) .. " = ([^/\n]-) ?[/\n]") or "none",
                (one[key] or 0) > 0 and Figure(one[key]) .. (place and (" (%s of %d)"):format(Placed(place), one.places.of) or "") or "none")
        end
        for _, key in ipairs({ "honor", "blows", "kills" }) do
            local best = one.result ~= "left" and (one[key] or 0) > 0 and one[key] == most[key]
            Compare(what .. ", whether it's the best: " .. key, tostring(lines:find("\n" .. BEST[key], 1, true) ~= nil), tostring(best))
        end
    end

    -- Each battleground's own page: the games won and lost, and what he does in one on average; what one won gives and one
    -- lost, and how long it takes, how far the next standing is, and what his marks can be turned in for.
    -- How far each standing is from that of a friend.
    local FAR = { Honored = 6000, Revered = 18000, Exalted = 39000 }
    local together
    for i, field in ipairs(FIELDS) do
        local all = math.floor((w.game.items[field[3]] or 0) / 3)
        together = i == 1 and all or math.min(together, all)
    end
    for i, field in ipairs(FIELDS) do
        local name, short, its = field[2], field[2]:match("^%S+"), {}
        for n, came in ipairs(games) do if came.field == field then table.insert(its, 1, { one = came, n = n }) end end
        local sum, gives = Sum(function(came) return came.field == field end), {}
        for _, came in ipairs(its) do
            local result, took = came.one.result, played[came.n].entry.seconds
            if result ~= "left" then
                gives[result] = gives[result] or { honor = 0, many = 0, rep = 0, thanked = 0, seconds = 0, timed = 0 }
                local part = gives[result]
                part.honor, part.many = part.honor + came.one.honor, part.many + 1
                if came.one.rep > 0 then part.rep, part.thanked = part.rep + came.one.rep, part.thanked + 1 end
                if took then part.seconds, part.timed = part.seconds + took, part.timed + 1 end
            end
        end
        local words, facts, average = { "\u{2039} Summary", name }, {}, { "Per game" }
        for _, key in ipairs(DID) do
            local figure, one = Each(sum, key)
            if figure then average[#average + 1] = ("%s = %s"):format(NAMES_[key], figure) end
            if one > 0 and key ~= "blows" and key ~= "healing" then
                figure = one < 1 and figure or Figure(Whole(one))
                facts[#facts + 1] = key == "damage" and (figure or "") .. " damage a game" or figure and Of(figure, key:sub(1, -2))
            end
        end
        if sum.won + sum.lost > 0 then
            words[3] = Both(sum.won, sum.lost) .. " | " .. Won(sum) .. " won"
        elseif not its[1] or sum.left == #its then
            words[3] = its[1] and #its .. " left early" or "Not played"
        end
        words[#words + 1] = facts[1] and Join(facts)
        words[#words + 1] = Join({ its[1] and (#its == 1 and "Your game" or ("Your %d games"):format(#its)) .. " \u{203a}", "I'm up for it" })
        Page(short)
        Compare("the page of " .. name, Seen(w).Left(), table.concat(words, "\n"))
        Stands("the page of " .. name)
        if sum.row > 1 then average[#average + 1] = "Best win streak = " .. sum.row end
        if facts[1] then Compare("a game of " .. name, ("\n" .. Seen(w).Tips(true)):match("\n(Per game[^\n]*)"), table.concat(average, " / ")) end
        -- What there is of a game won and of one lost, a line each.
        local lines, column, told_ = {}, {}, {}
        for _, result in ipairs({ "won", "lost" }) do
            local part = gives[result] or { honor = 0, many = 0, rep = 0, thanked = 0, timed = 0 }
            local honor, rep = part.many > 0 and Whole(part.honor / part.many) or 0, part.thanked > 0 and Whole(part.rep / part.thanked) or 0
            column.honor, column.rep = column.honor or honor > 0, column.rep or rep > 0
            local points = field[4] and (result == "won" and 100 or 25)
            if points or honor > 0 or rep > 0 then
                lines[#lines + 1] = Join({ result == "won" and "A win" or "A loss", honor > 0 and Figure(honor), points, rep > 0 and rep })
            end
            if part.many > 0 and (points or honor > 0 or rep > 0) then
                told_[#told_ + 1] = Join({ result == "won" and "Win" or "Loss", "Games = " .. part.many,
                    honor > 0 and "Average honor = " .. Figure(honor),
                    points and "Rank Points this week = " .. points or name .. " gives no Rank Points", rep > 0 and "Reputation = +" .. rep,
                    part.timed > 0 and ("Length = %d min"):format(math.max(1, Whole(part.seconds / part.timed / 60))) }, " / ")
            end
        end
        if lines[1] then
            table.insert(lines, 1, Join({ "What it gives", column.honor and "honor", field[4] and "Rank Points", column.rep and "rep" }))
        end
        -- The next standing there is: how many wins that is, or how much is left to it, and the bar's figures.
        local liking = Liking(field)
        local win = gives.won and gives.won.thanked > 0 and gives.won.rep / gives.won.thanked or 0
        local far = FAR.Honored - liking
        lines[#lines + 1] = ("Friendly | %s / 6,000 | %s to Honored"):format(Figure(liking), win > 0 and Wins(far / win * 100) or Figure(far))
        Compare("what " .. name .. " gives", Lines(Seen(w).Right(), #lines), table.concat(lines, "\n"))
        local list = "\n" .. Seen.Tips(w) .. "\n"
        for _, tip in ipairs(told_) do
            if not list:find("\n" .. tip .. "\n", 1, true) then wrong[#wrong + 1] = ("%s: nowhere told: %s, but %s"):format(name, tip, list) end
        end
        -- His marks, and what they can be turned in for now.
        local many = w.game.items[field[3]] or 0
        local times, each = math.floor(many / 3), i == 3 and 75 or 100
        Compare("the marks of " .. name, list:match("\n[^\n]- / (%d[%d,]* in your bags[^\n]*)"), Join({ Figure(many) .. " in your bags and the bank.",
            ("3 of them can be turned in for %d honor."):format(each), times > 0 and "Turn-ins now = " .. times,
            times > 0 and "Honor = " .. Figure(times * each),
            together > 0 and "3 marks of each battleground can be turned in together for 500 honor.",
            together > 0 and "Turn-ins now = " .. together, together > 0 and "Honor = " .. Figure(500 * together) }, " / "))

        -- A click on his games there leads to them alone, by their days, the newest first; any of them can be picked.
        if its[1] then
            Seen(w).Click((#its == 1 and "Your game" or ("Your %d games"):format(#its)) .. " \u{203a}")
            w.pass(0.1)
            Compare("its games alone", Read.Where(w) .. " " .. tostring(w.ns.Menu.At().here.only), "pvp history bg:" .. field[1])
            local list_, day = {}, nil
            for _, came in ipairs(its) do
                local one, entry = came.one, played[came.n].entry
                if math.abs((entry.till or entry.at) - one.clock) > 12 then wrong[#wrong + 1] = "another time" end
                if one.day ~= day then
                    day = one.day
                    local of = { won = 0, lost = 0, left = 0 }
                    for _, other in ipairs(its) do
                        if other.one.day == day then of[other.one.result] = of[other.one.result] + 1 end
                    end
                    list_[#list_ + 1] = Join({ Date(day), of.won + of.lost > 0 and Both(of.won, of.lost) })
                end
                local score = one.result ~= "left" and one.score and Score(one.score)
                list_[#list_ + 1] = Join({ short, score or one.result == "won" and "Won" or one.result == "lost" and "Lost" or "Left early",
                    one.honor > 0 and Figure(one.honor) })
            end
            if whole then
                Compare("the games of " .. name, Seen.Whole(w), table.concat(list_, "\n"))
                Compare("the newest of them", AtLeft(), Shown(its[1].one, played[its[1].n].entry))
                Told("the newest of them", its[1].one)
                -- One of them in view: it is the one at the left after a click, and lit; a win is green and a loss red.
                local some = {}
                for _, row in ipairs(Seen(w).Rows()) do if row.words:find("^" .. short .. " |") then some[#some + 1] = row end end
                local row, at = some[R(#some)], 1
                w.click(row.frame)
                w.pass(0.1)
                for k, came in ipairs(its) do if played[came.n].number == w.ns.Menu.At().here.pick then at = k end end
                Compare("one of them", AtLeft(), Shown(its[at].one, played[its[at].n].entry))
                Told("one of them", its[at].one)
                for _, other in ipairs(Seen(w).Rows()) do
                    if other.frame.its.lit then Compare("the row lit", other.words, row.words) end
                    local ended = other.words:match("^" .. short .. " | ([^|]*[^| ])")
                    if ended then
                        local green, red
                        for _, p in ipairs(Seen(w).pieces) do
                            local up = p.r
                            while up and up ~= other.frame do up = up.parent end
                            if up and p.kind == 2 and Seen.Plain(p.r.text or "") == ended then
                                green, red = p.r.text:find(GREEN, 1, true), p.r.text:find(RED, 1, true)
                            end
                        end
                        local how = ended == "Won" and "won" or ended == "Lost" and "lost" or ended == "Left early" and "left" or nil
                        if how then
                            Compare("the color of " .. ended, (green and "green" or "") .. (red and "red" or ""), how == "won" and "green"
                                or how == "lost" and "red" or "")
                        elseif (green ~= nil) == (red ~= nil) then
                            wrong[#wrong + 1] = "neither green nor red: " .. ended
                        end
                    end
                end
            end
            Stands("the games of " .. name)
        end
        Page("Summary")
        Compare("the word Summary", Read.Where(w), "pvp summary")
    end

    -- World PVP: the kills and deaths, the most in a day; the places by their kills; his duels, by the game's own count, and
    -- those of the log by the class he fought.
    if whole then
        local lands, sum, by = {}, Nothing(), {}
        sum.best = 0
        for day, rows_ in pairs(days) do
            local many = 0
            for key, came in pairs(rows_) do
                if key:find("^world:") and came.kills + came.deaths > 0 then
                    local name = key:match(":(.*)$")
                    by[name] = by[name] or { name = name, kills = 0, deaths = 0, honor = 0, at = 0 }
                    local its = by[name]
                    for _, field in ipairs({ "kills", "deaths", "honor" }) do its[field] = its[field] + came[field] end
                    for _, field in ipairs({ "kills", "deaths", "killHonor" }) do sum[field] = sum[field] + came[field] end
                    if came.at > its.at then its.at, its.day = came.at, day end
                    many = many + came.kills
                end
            end
            sum.best = math.max(sum.best, many)
        end
        for _, its in pairs(by) do lands[#lands + 1] = its end
        table.sort(lands, function(a, b) return a.kills > b.kills or a.kills == b.kills and a.at > b.at end)
        Page("World PVP")
        Compare("the page of World PVP", Seen(w).Left(), Join({ "\u{2039} Summary", "World PVP",
            sum.kills + sum.deaths > 0 and Both(sum.kills, sum.deaths) .. " | kills and deaths",
            Join({ world[1] > 0 and Figure(world[1]) .. " honor", sum.best > 0 and sum.best .. " most in a day" }),
            Join({ lands[1] and "Your fights \u{203a}", "Call for help" }) }, "\n"))
        Stands("the page of World PVP")
        local each = sum.kills > 0 and w.ns.PageTotals.PerKill(sum.killHonor, sum.kills)
        -- What a match gave just after a kill can be told by its source alone.
        if told == 1 and each then
            Compare("the honor of a kill", Seen(w).Tips(true):match("Honor a kill = ([%d.,]+)"), tostring(each))
        end
        local list = { Join({ "Where you fought", lands[1] and "honor" }), not lands[1] and "No kills or deaths out in the world yet." or nil }
        for _, its in ipairs(lands) do list[#list + 1] = Join({ its.name, Both(its.kills, its.deaths), its.honor > 0 and Figure(its.honor) }) end
        local foes, count_ = {}, { won = 7, lost = 4 }
        for _, duel in ipairs(duels) do
            count_[duel.result] = count_[duel.result] + 1
            if duel.class then
                foes[duel.class] = foes[duel.class] or { won = 0, lost = 0 }
                foes[duel.class][duel.result] = foes[duel.class][duel.result] + 1
            end
        end
        list[#list + 1] = "Duels | " .. Both(count_.won, count_.lost)
        Compare("the places of World PVP", Seen.Whole(w), table.concat(list, "\n"))
        local against, said = {}, {}
        for class, its in pairs(foes) do
            against[#against + 1] = w.ns.Share.Who({ class = class }) .. " / Duels = " .. Both(its.won, its.lost)
        end
        for tip in Seen.Tips(w):gmatch("[^\n]+") do
            said[#said + 1] = tip:match("^(%a+ / Duels = %d+" .. DASH .. "%d+) / Counted since")
        end
        table.sort(against)
        table.sort(said)
        Compare("against each class", table.concat(said, "; "), table.concat(against, "; "))
        -- Each place at the left, with its map.
        for _, its in ipairs(lands) do
            Seen.To(w, its.name).Click(its.name)
            w.pass(0.1)
            Compare("a place of World PVP", Lines(Seen(w).Left(), 3), ("\u{2039} Summary\n%s\n%s | kills and deaths"):format(its.name,
                Both(its.kills, its.deaths)))
            Stands("a place of World PVP")
            -- Another click takes it away again.
            Seen(w).Click(its.name)
            w.pass(0.1)
        end
        Page("Summary")
    end
    Page("Quests")
    Stands("the page of the quests")

    -- The Career: all of it, one game on average, and the best in one.
    local all, rest = Sum(function() return true end), 0
    for key, came in pairs(want) do if key:find("^world:") then rest = rest + came.deaths end end
    Page("Career")
    local ended = {}
    for n = #games, 1, -1 do if #ended < 20 then table.insert(ended, 1, games[n]) end end
    Compare("the Career", Seen(w).Left(), Join({ all.won + all.lost > 0 and Both(all.won, all.lost) .. " | " .. Won(all) .. " won",
        ended[1] and "last " .. #ended }, "\n"))
    local blocks, truth = {}, {}
    for tip in Seen(w).Tips(true):gmatch("[^\n]+") do blocks[#blocks + 1] = tip:match("^(.-) / %a+, %a+ %d+, ") end
    for i, one in ipairs(ended) do
        local score = one.result ~= "left" and one.score and " " .. Score(one.score) or ""
        truth[i] = one.name .. " / " .. (one.result == "won" and "Won" or one.result == "lost" and "Lost" or "Left early") .. score
    end
    Compare("his last games", table.concat(blocks, "; "), table.concat(truth, "; "))
    local fought = Both(w.game.stats[319], w.game.stats[320])
    local function Table(...)
        local lines = {}
        for _, its in ipairs({ ... }) do if its[2] and its[2] ~= "0" then lines[#lines + 1] = its[1] .. " | " .. its[2] end end
        return table.concat(lines, "\n")
    end
    local function Many(figure) return Figure(figure or 0) end
    Compare("the Career in all", Seen.Whole(w), Table({ "Kills", Many(w.game.kills) }, { "Killing blows", Many(all.did.blows) },
        { "Deaths", Many((all.did.deaths or 0) + rest) }, { "Honor", Many(got) }, { "Damage", Many(all.did.damage) },
        { "Healing", Many(all.did.healing) }, { "Duels", fought }))
    Stands("the Career in all")
    Page("Per game")
    local honor = 0
    for _, one in ipairs(games) do honor = honor + one.honor end
    local one = Table({ "Kills", (Each(all, "kills")) }, { "Killing blows", (Each(all, "blows")) },
        { "Deaths", (Each(all, "deaths")) }, { "Honor", games[1] and (Each({ did = { honor = honor }, of = { honor = #games } }, "honor")) },
        { "Damage", (Each(all, "damage")) }, { "Healing", (Each(all, "healing")) })
    Compare("the Career, one game", Seen.Whole(w), one ~= "" and one or "None yet")
    Stands("the Career, one game")
    Page("Best")
    local best = Table({ "Kills", Many(most.kills) }, { "Killing blows", Many(most.blows) }, { "Honor", Many(most.honor) },
        { "Damage", Many(most.damage) }, { "Healing", Many(most.healing) }, { "Win streak", Many(all.row) })
    Compare("the Career, the best", Seen.Whole(w), best ~= "" and best or "None yet")
    Stands("the Career, the best")

    -- The ranks: what each takes and how many wins it still is, the next one at the left. What one unlocks is looked at in
    -- the pages' suite; the day it was reached, where the log knows it, in the log's own.
    Page("Ranks")
    Compare("the rank at the left", Lines(Seen(w).Left(), 1), Title(math.min(rank + 1, 14)))
    local lines = "\n" .. Seen.Tips(w) .. "\n"
    for n = 1, 14 do
        local left = TOTALS[n] - w.game.total
        local tip = lines:match("\n(" .. n .. " " .. Title(n) .. " / [^\n]*)") or "nothing"
        tip = tip:gsub("Unlocks = .- / Rank", "Rank"):gsub("Reached = .*", "Reached")
        Compare("rank " .. n, tip, ("%d %s / Rank Points it takes = %s / Season total = %s / %s"):format(n, Title(n),
            Figure(TOTALS[n] - TOTALS[n - 1]), Figure(TOTALS[n]),
            left <= 0 and "Reached" or "To go = " .. Figure(left) .. " / Wins = " .. Figure(math.ceil(left / 100))))
    end
    Stands("the Ranks")

    -- The Rank Points: day by day, and where they came from.
    -- As long as there are none since the log began there is no way there.
    if recorded == 0 then
        Compare("the way to his Rank Points", tostring(Seen(w).Has("Your Rank Points \u{203a}")), "false")
        w.ns.Go("climb")
    else
        Page("Your Rank Points \u{203a}")
    end
    if whole and recorded > 0 then
        local from, sum, high = {}, 0, 0
        for key, came in pairs(want) do
            local of = key:match("^bg:(%S+)") or key:find("^quest:") and "Quests" or "Other"
            from[of] = (from[of] or 0) + came.points
        end
        local list = { "Where they came from | Rank Points" }
        for _, name in ipairs({ "Warsong", "Arathi", "Alterac", "Darkspear", "Quests", "Other" }) do
            if (from[name] or 0) > 0 then list[#list + 1] = name .. " | " .. Figure(from[name]) end
        end
        -- Without any there, that it gives none.
        list[#list + 1] = "Alterac | gives none"
        list[#list + 1] = start > 0 and "Before the addon | " .. Figure(start) or nil
        Compare("where the Rank Points came from", Seen.Whole(w), table.concat(list, "\n"))
        for tip in Seen(w).Tips(true):gmatch("[^\n]+") do
            local points = (tip:match(" / Rank Points = ([%d,]+)") or "0"):gsub(",", "")
            sum = sum + tonumber(points)
            high = math.max(high, tonumber(tip:match("New rank = (%d+)")) or 0)
        end
        Compare("the days' Rank Points", Figure(sum) .. " up to rank " .. high, Figure(recorded) .. " up to rank " .. (rank > started and rank or 0))
        Compare("over them", Lines(Seen(w).Left(), 2), "\u{2039} Ranks\n" .. Figure(w.game.total) .. " | Rank Points")
    end
    Stands("the Rank Points")

    -- The History, every row as the figures have it; and of each kind alone.
    local function Wanted(only)
        local list = {}
        for _, day in ipairs((w.ns.PageTotals.History(only))) do
            list[#list + 1] = Join({ day.name, day.day and day.won + day.lost > 0 and Both(day.won, day.lost) })
            for _, row in ipairs(day.rows) do
                local entry, words = row.entry, nil
                local name = row.kind == "bg" and row.name:match("^%S+") or row.name
                if row.kind == "bg" then
                    local score = entry.score and entry.result ~= "left" and Score(Both(entry.score[1], entry.score[2]))
                    words = score or ({ won = "Won", lost = "Lost", left = "Left early" })[entry.result]
                elseif row.kind == "duel" and not row.parts[2] then
                    words = ({ won = "Won", lost = "Lost" })[entry.result]
                    name = entry.class and "Duel vs " .. (entry.who and "Gruntz" or w.ns.Share.Who({ class = entry.class })) or "Duel"
                elseif row.won + row.lost > 0 then
                    words = Both(row.won, row.lost)
                elseif row.kind == "world" and row.kills + row.deaths > 0 then
                    words = Both(row.kills, row.deaths)
                elseif row.before == "world" then
                    words = Count(row.kills, "kill")
                elseif (row.times or 1) > 1 then
                    words = row.times .. " times"
                end
                list[#list + 1] = Join({ name, words, row.honor > 0 and Figure(row.honor) })
            end
        end
        return table.concat(list, "\n")
    end
    Page("History")
    Compare("the History", Seen.Whole(w), Wanted())
    local newest
    for n, its in ipairs(games) do if its.result ~= "left" or Any(its) then newest = n end end
    if newest then
        w.ns.OpenGame(played[newest].number)
        w.pass(0.1)
        Compare("the newest game", AtLeft(), Shown(games[newest], played[newest].entry))
        Told("the newest game", games[newest])
        local lit = 0
        Seen.Each(w, function(row) lit = lit + (row.frame.its.lit and 1 or 0) end)
        Compare("rows picked in it", tostring(lit), "1")
    end
    Stands("the History")
    for _, key in ipairs({ "bg:489", "bg:529", "bg:30", "bg:2997", "world", "duel", "quest" }) do
        if w.ns.PageTotals.History(key)[1] then
            w.ns.Go("history", { only = key })
            w.pass(0.1)
            Compare("the History of " .. key, Seen.Whole(w), Wanted(key))
            Stands("the History of " .. key)
        end
    end
    -- In half of them a guild that runs the addon too: of any class and rank, in any of their sets' pieces, some of them gone.
    if R(2) == 1 then
        local Share, members = w.ns.Share, { { name = w.ns.Share.Me(), online = true } }
        for n = 1, R(24) do members[n + 1] = { name = ("Comrade%d %s"):format(n, w.game.surname), online = R(2) == 1 } end
        w.game.guild, w.game.members = "The Made Up", members
        w.fire("GUILD_ROSTER_UPDATE", false)
        for n = 2, #members do
            local class, high, items = CLASSES[R(#CLASSES)], R(0, 14), {}
            local set = w.ns.HonorGear.Sets(class)[1]
            for i = 1, #Share.SLOTS do
                local piece = set[R(#set)]
                items[i] = R(3) == 1 and tostring(R(2) == 1 and piece.epic or piece.blue) or ""
            end
            -- Some have a version that tells his week and whether he is a man or a woman.
            w.fire("CHAT_MSG_ADDON", "KinetixPVP", ("C1;%d;%s;%d;%d;%d;%s%s"):format(R(8), class, high, TOTALS[high] + R(0, 700),
                R(0, 30000), table.concat(items, ","), R(2) == 1 and (";%s;%d;%d"):format(w.ns.VERSION, R(0, 2000), R(2, 3)) or ""),
                "GUILD", members[n].name)
        end
    end
    -- Then the pages of both tabs, the wheel, the pointer, and a click on anything there is, or a drag, in any order: each
    -- piece in its place.
    for _ = 1, R(6, 18) do
        local act, at = R(6), Seen(w)
        if act == 1 then
            local words = {}
            for word in (at.Menu() .. ", PVP, PVE"):gmatch("%a[%a ]*") do words[#words + 1] = word end
            local word = words[R(#words)]
            if at.Has(word) then Page(word) end
        elseif act == 2 then
            w.ns.Column.Parts().pane.Move(R(2) == 1 and 300 or -200)
        elseif act == 3 and #char.log > 0 then
            w.ns.OpenGame(R(#char.log))
        elseif act == 4 then
            for _, side in ipairs({ true, false }) do for _, piece in ipairs(at.Pieces(side)) do at.Point(piece) end end
        else
            local any = {}
            for _, f in ipairs(w.frames) do
                local own = f == w.env.KinetixPVPForeverMinimapButton
                if f:IsVisible() and (f.scripts.OnClick or f.scripts.OnDragStart) and not own then any[#any + 1] = f end
            end
            local f = any[R(#any)]
            w.shift = R(3) == 1
            w.enterFrame(f)
            if f.scripts.OnDragStart and f.its and f.its.Drag then f.scripts.OnDragStart(f) elseif f.scripts.OnClick then w.click(f) end
            if f:IsVisible() then w.leaveFrame(f) end
            w.shift = nil
            w.pass(R(0, 4) / 10)
            if not w.env.KinetixPVPForeverFrame.shown then w.ns.Toggle() end
        end
        w.pass(0.1)
        Stands("the page " .. Read.Where(w))
    end
    w.env.KinetixPVPForeverDB.minimal = nil              -- that view has no paintings (its box may have been ticked)
    w.ns.Page("history", "pvp")
    w.ns.Page("summary", "pvp")
    w.pass(0.1)
    Compare("the Summary after that", Seen(w).Right(), cards)
    table.sort(wrong)
    return wrong, table.concat(story, ", "), TOLD[told], began, char.log
end

-- The entries of a log in one order whatever their numbers, each in words. Beside them the moments that may be some
-- seconds off: a quest's hand-in, and when a game began and ended. What a zone brought is left out: one day's was another.
local function Entries(log)
    local list = {}
    for _, entry in ipairs(log) do
        local kind = entry.key:match("^%a+")
        if kind == "bg" or kind == "quest" then
            list[#list + 1] = { at = entry.at, till = entry.till, text = ("%s day %s: %s/%s, %s kills (%s), %s games, %s won, %s, "
                .. "%s s, %s times"):format(entry.key, entry.day, entry.honor, entry.points, entry.kills, entry.killHonor, entry.games,
                entry.won, entry.result, entry.seconds, entry.times) }
        end
    end
    table.sort(list, function(a, b)
        if a.text ~= b.text then return a.text < b.text end
        return (a.at or 0) < (b.at or 0)
    end)
    return list
end
local function Near(a, b) return a == b or a and b and math.abs(a - b) <= 12 end

local failed = 0
for seed = first, first + evenings - 1 do
    local wrong, story, told, old, log = Evening(seed)
    if old then
        local one, other = Entries(log), Entries(select(5, Evening(seed, true)))
        for i = 1, math.max(#one, #other) do
            local a, b = one[i], other[i]
            if not (a and b and a.text == b.text and Near(a.at, b.at) and Near(a.till, b.till)) then
                a, b = a or {}, b or {}
                wrong[#wrong + 1] = ("updated [%s %s], from the start [%s %s]"):format(a.text, a.at, b.text, b.at)
                break
            end
        end
    end
    if wrong[1] then
        failed = failed + 1
        if failed <= 5 then
            print(("FAIL evening %d (%s%s): %s\n   %s"):format(seed, told, old and ", updated" or "", table.concat(wrong, "; "), story))
        end
    end
end
if failed > 0 then
    print(("pvp evenings: %d of %d FAILED"):format(failed, evenings))
    os.exit(1)
end
print(("pvp evenings: ok (%d evenings)"):format(evenings))
