local _, ns = ...

-- The figures of the pages, added up from the history's entries (History.lua): for the Summary what each battleground
-- brought and what everything else did, for the History what there was day by day, and for the Ranks all there are. What the
-- quests finished before the log began gave (Past.lua) is told apart from that, as what was before.

local Totals = {}
ns.Totals = Totals
local W, Game, History = ns.W, ns.Game, ns.History

local OTHER = { loot = W.LOOT, item = W.ITEMS, trade = W.TRADE, vendor = W.VENDOR, unknown = W.UNKNOWN }
local ENOUGH = 5                         -- so many games tell what one gives
local SPARE = 2                          -- so many more there may be on the first page than its six

-- What an entry is, by its key (Game.Place, Sort.Of): "bg", "quest", "world" or "other", its name, and a quest's number.
-- A duel's (Wild.lua) is none of these.
local function Kind(key)
    local word, rest = key:match("^(%a+):?(.*)$")
    local kind = (word == "bg" or word == "quest" or word == "other") and word or "world"
    if kind == "other" then return kind, OTHER[rest] or W.UNKNOWN end
    local name, id = ns.char.names[key], kind == "quest" and tonumber(rest) or nil
    if key == "zone:?" then name = W.WORLD end          -- where he did not want the place written down
    if not name and id and id > 0 then name = W.A_QUEST:format(id) end
    return kind, name or W.UNKNOWN, id
end

-- A battleground's name as short as it is spoken: its first word, where the game speaks English and it is one of those the
-- log knows; a dungeon's as players say it.
function Totals.Short(name, key)
    if ns.Dungeons.Is(key) then return ns.Dungeons.Name(key, true) or name end
    return Game.English() and Game.MARKS[key] and name:match("^%S+") or name
end

-- A sum begun in its, and an entry's figures reckoned into one.
local function Begin(its)
    its.honor, its.points, its.kills, its.killHonor, its.won, its.lost, its.left, its.games = 0, 0, 0, 0, 0, 0, 0, 0
    its.rep, its.deaths, its.void = 0, 0, 0
    return its
end
local function Reckon(sum, entry)
    sum.honor, sum.points = sum.honor + (entry.honor or 0), sum.points + (entry.points or 0)
    sum.kills, sum.games = sum.kills + (entry.kills or 0), sum.games + (entry.games or 0)
    sum.killHonor = sum.killHonor + (entry.killHonor or 0)
    sum.rep, sum.deaths = sum.rep + (entry.rep or 0), sum.deaths + (entry.deaths or 0)
    -- Where none of them gave any, none could: with the most honor on hand, or in a place that gives none.
    sum.void = sum.void + (entry.void or (entry.killHonor or 0) == 0 and entry.kills or 0)
    for _, result in ipairs({ "won", "lost", "left" }) do
        if entry.result == result then sum[result] = sum[result] + 1 end
    end
end

-- What an entry gave, or a sum of them: "398 honor, 115 Rank Points"; nil for nothing.
function Totals.Gave(its)
    local honor, points = its.honor or 0, its.points or 0
    local words = honor > 0 and W.EACH_HONOR:format(ns.Thousands(honor)) or nil
    if points == 0 then return words end
    local more = W.EACH_POINTS:format(ns.Thousands(points))
    return words and words .. ", " .. more or more
end

-- The sum of all Rank Points recorded, the quests' from before the log with them.
function Totals.Recorded()
    local sum = 0
    for _, entry in ipairs(ns.char.log) do sum = sum + (entry.points or 0) end
    for _, quest in pairs(ns.char.done) do sum = sum + quest.points end
    return sum
end

-- The Rank Points gained since the week began, as far as the log has seen them. What came last stands at its end; an entry
-- of a place in the world goes on for a day.
local DAY = 86400
function Totals.Week()
    local log, from, sum = ns.char.log, Game.Week(), 0
    for i = #log, 1, -1 do
        if log[i].at < from - DAY then break end
        if History.When(log[i]) > from then sum = sum + (log[i].points or 0) end
    end
    return sum
end

------------------------------------------------------------------ the Summary

-- How many weeks of the Field of Honor are done: those the log has, and those the game says are.
local function Weeks()
    local done, many = {}, 0
    for id in pairs(ns.char.done) do done[id] = true end
    for _, entry in ipairs(ns.char.log) do
        local _, _, id = Kind(entry.key)
        if id then done[id] = true end
    end
    for week = 1, Game.WEEKS do
        local id = Game.FieldQuest(week)
        if done[id] or Game.Finished(id) then many = many + 1 end
    end
    return many
end

-- Which part of the Summary an entry is of, by its key: a battleground's, the Field of Honor's, or that of its kind. And
-- its kind, its name and a quest's number.
local function Part(key)
    local kind, name, id = Kind(key)
    return kind == "bg" and Game.Field(key) or id and Game.FieldWeek(id) and "field" or kind, kind, name, id
end

-- What the first page shows, its figures each, since the log began. The battlegrounds in their order, those never played
-- too: { key, name, short }. And after them: any battleground the log does not know, World PVP and all quests, these two in
-- any case, and what came in other ways, where anything did: { key, name, short, behind (the keys of what is in it, for
-- Totals.Behind) }; with the quests what those from before the log gave, and the weeks of the Field of Honor done, whenever
-- that was (weeks), and what those gave since (field). Of the first and the last there are no more than SPARE: what is over
-- is with the last.
function Totals.Summary()
    local sums, fields, new, rest = {}, {}, {}, {}
    for i, key in ipairs(Game.FIELDS) do
        local name = Game.FieldName(key)
        fields[i] = Begin({ key = key, name = name, short = Totals.Short(name, key) })
        sums[key] = fields[i]
    end
    local function Of(key)
        sums[key] = sums[key] or Begin({ key = key })
        return sums[key]
    end
    for _, entry in ipairs(ns.char.log) do
        local part, kind, name = Part(entry.key)
        local sum = Of(part)
        if kind == "bg" and not sum.name then sum.name, new[#new + 1] = name, sum end
        Reckon(sum, entry)
    end

    local function Row(sum, name)
        sum.name, sum.short, sum.behind = name, name, sum.behind or { sum.key }
        rest[#rest + 1] = sum
    end
    local function Join(sum, more)
        for figure, many in pairs(more) do if type(many) == "number" then sum[figure] = (sum[figure] or 0) + many end end
    end
    local other = Of("other")
    other.behind = { "other" }
    table.sort(new, function(a, b) return a.name < b.name end)
    while #new + (other.honor + other.points > 0 and 1 or 0) > SPARE do
        local last = table.remove(new)
        Join(other, last)
        table.insert(other.behind, last.key)
    end
    for _, sum in ipairs(new) do Row(sum, sum.name) end
    Row(Of("world"), W.WORLD)
    local quests, field = Of("quest"), Of("field")
    quests.weeks, quests.field = Weeks(), { honor = field.honor, points = field.points }
    Join(quests, field)
    local before = Totals.Earlier()
    quests.honor, quests.points = quests.honor + before.honor, quests.points + before.points
    Row(quests, W.QUESTS)
    if other.honor + other.points > 0 then Row(other, W.OTHER) end
    return fields, rest
end

-- What is in one or several of those (keys), since the log began: each quest but the Field of Honor's, each place in the
-- world, each battleground the log does not know, { name, times } and its figures, first what gave the most.
function Totals.Behind(keys)
    local by, list, among = {}, {}, {}
    for _, key in ipairs(keys) do among[key] = true end
    local function Add(its, entry)
        local part, _, name = Part(its)
        if not among[part] then return end
        if not by[name] then
            by[name] = Begin({ name = name, times = 0 })
            list[#list + 1] = by[name]
        end
        by[name].times = by[name].times + 1
        Reckon(by[name], entry)
    end
    for _, entry in ipairs(ns.char.log) do Add(entry.key, entry) end
    table.sort(list, function(a, b)
        if a.honor ~= b.honor then return a.honor > b.honor end
        if a.points ~= b.points then return a.points > b.points end
        return a.name < b.name
    end)
    return list
end

-- What the quests handed in before the log began gave, how many they were with it (times); and since when the log is there,
-- as a date.
function Totals.Earlier()
    local sum = Begin({ times = 0 })
    for _, quest in pairs(ns.char.done) do
        sum.times = sum.times + 1
        Reckon(sum, quest)
    end
    return sum, Totals.Date(Game.DayOf(ns.char.since or Game.Time()))
end

-- Whether an entry is a game, of one battleground (by its key, Game.Field) or of any (nil).
local function Played(entry, field)
    return Game.IsField(entry.key) and (not field or Game.Field(entry.key) == field)
end

-- What honor a game won gave on average, and one lost, and how long it took, of one battleground's, or of all (field nil)
-- for each result: { games, honor, seconds } each. One that could give no more of it, or not all of it, the most being
-- there, says nothing of the honor.
function Totals.Averages(field)
    local found = {}
    for _, entry in ipairs(ns.char.log) do
        local result = entry.result
        if (result == "won" or result == "lost") and Played(entry, field) then
            found[result] = found[result] or { games = 0, held = 0, honor = 0, timed = 0, seconds = 0, thanked = 0,
                rep = 0 }
            local its = found[result]
            its.games = its.games + 1
            if not (entry.full or entry.cut) then its.held, its.honor = its.held + 1, its.honor + (entry.honor or 0) end
            if entry.seconds then its.timed, its.seconds = its.timed + 1, its.seconds + entry.seconds end
            if entry.rep then its.thanked, its.rep = its.thanked + 1, its.rep + entry.rep end
        end
    end
    for _, its in pairs(found) do
        its.rep = its.thanked > 0 and its.rep / its.thanked or nil
        its.honor = its.held > 0 and its.honor / its.held or nil
        its.seconds = its.timed > 0 and its.seconds / its.timed or nil
    end
    return found
end

-- What he did in a game of one battleground's on average, or of all (nil), by those played to their end that tell it: his
-- kills, killing blows, deaths, damage and healing, nil for what none tells; and by how many games each is.
local DID = { "kills", "blows", "deaths", "damage", "healing" }
function Totals.Each(field)
    local found, games = {}, {}
    for _, entry in ipairs(ns.char.log) do
        if entry.games and entry.result ~= "left" and Played(entry, field) then
            for _, what in ipairs(DID) do
                -- The scoreboard has all but the kills, and what is nothing of those is left out.
                local figure = entry[what] or what == "kills" and 0
                if figure then found[what], games[what] = (found[what] or 0) + figure, (games[what] or 0) + 1 end
            end
        end
    end
    for what, sum in pairs(found) do found[what] = sum / games[what] end
    return found, games
end

-- By the games that tell how long he waited in the queue for them, and with how many: the average wait, in seconds (wait),
-- and the games won and lost of those he queued for alone, and with others (alone, group: { won, lost }); nil for none.
function Totals.Queued(field)
    local its, sum, waits = {}, 0, 0
    for _, entry in ipairs(ns.char.log) do
        if Played(entry, field) then
            local part, result = entry.group and (entry.group > 1 and "group" or "alone"), entry.result
            if entry.wait then sum, waits = sum + entry.wait, waits + 1 end
            if part and (result == "won" or result == "lost") then
                its[part] = its[part] or { won = 0, lost = 0 }
                its[part][result] = its[part][result] + 1
            end
        end
    end
    its.wait = waits > 0 and sum / waits or nil
    return its
end

-- The most there was in one game played to its end, of one battleground's or of all (nil): the number of the first that
-- had so many kills, killing blows, so much damage, healing and honor each, nil where none had any; and the most won in a
-- row (row), nothing in between, be it a game left early.
local MOST = { "kills", "blows", "damage", "healing", "honor" }
function Totals.Records(field)
    local log, most, row = ns.char.log, { row = 0 }, 0
    for number, entry in ipairs(log) do
        if entry.games and Played(entry, field) then
            row = entry.result == "won" and row + 1 or 0
            most.row = math.max(most.row, row)
            for _, what in ipairs(entry.result ~= "left" and MOST or ns.EMPTY) do
                if (entry[what] or 0) > (most[what] and log[most[what]][what] or 0) then most[what] = number end
            end
        end
    end
    return most
end

-- What a game had more of than every one before it, once there were enough of those to compare it with: its figures by the
-- same words, nil for what it did not.
function Totals.Beaten(number)
    local log, found = ns.char.log, {}
    for _, field in ipairs(MOST) do
        local its, before, games = log[number][field] or 0, 0, 0
        for i = 1, number - 1 do
            local entry = log[i]
            -- The kills and the honor are known of every game, all else of those only whose scoreboard was.
            local known = entry[field] or field == "kills" or field == "honor"
            if known and entry.games and entry.result ~= "left" and Played(entry) then
                before, games = math.max(before, entry[field] or 0), games + 1
            end
        end
        if games >= ENOUGH and its > before then found[field] = its end
    end
    return found
end

------------------------------------------------------------------ the History

-- A date, "December 19", by the day's number (Game.DayOf): its noon in no time zone at all ("!"), and in short, "Dec 19";
-- and with its day of the week before it, as "Saturday, December 19", "Saturday, Dec 19" and "Sat, Dec 19".
local function In(words, day)
    local at = day * 86400 + 43200
    return date(words, at) .. tonumber(date("!%d", at))
end
function Totals.Date(day) return In("!%B ", day) end
function Totals.DateShort(day) return In("!%b ", day) end
function Totals.DayName(day) return In("!%A, %B ", day) end
function Totals.DayLine(day) return In("!%A, %b ", day) end
function Totals.DayShort(day) return In("!%a, %b ", day) end

-- Every place in the world he has fought in since the log began, as far as that was written down (Switches.lua:
-- "log:world"), the one with the most kills first: its figures, with key,
-- name, map (nil: the game has none), entries (all of the log's of it), last (when he fought there last), and since (the
-- kills of the time the deaths are counted, too).
function Totals.Places()
    local by, list, from = {}, {}, ns.char.wild.from or Game.Time()
    for _, entry in ipairs(ns.char.log) do
        local kind, name = Kind(entry.key)
        if kind == "world" and entry.key ~= "zone:?" and (entry.kills or 0) + (entry.deaths or 0) > 0 then
            local its, when = by[entry.key], History.When(entry)
            if not its then
                its = Begin({ key = entry.key, name = name, entries = {}, last = 0, since = 0 })
                by[entry.key], list[#list + 1] = its, its
            end
            Reckon(its, entry)
            its.entries[#its.entries + 1], its.last = entry, math.max(its.last, when)
            its.map = its.map or ns.Wild.Map(entry)
            if entry.at >= from then its.since = its.since + (entry.kills or 0) end
        end
    end
    table.sort(list, function(a, b)
        if a.kills ~= b.kills then return a.kills > b.kills end
        if a.last ~= b.last then return a.last > b.last end
        return a.key < b.key
    end)
    return list
end

-- What one kill gave on average: "23", "7", "0.6"; nil for nothing, or next to it.
function Totals.PerKill(honor, kills)
    local one = kills > 0 and math.floor(honor / kills * 10 + 0.5) / 10 or 0
    if one <= 0 then return nil end
    if one >= 10 or one % 1 == 0 then return ns.Thousands(math.floor(one + 0.5)) end
    return ("%.1f"):format(one)
end

-- "2,000–1,450": the score of a game, or games won and lost.
function Totals.Score(one, other) return W.SCORE:format(ns.Thousands(one), ns.Thousands(other)) end

-- "3rd of 30"; "3rd" without the second.
function Totals.Placed(at, of)
    local last = at % 10
    local words = at .. ((at % 100 - last ~= 10) and W.NTH[last] or W.NTH[0])
    return of and W.PLACED:format(words, of) or words
end

-- A time of day, "9:35 PM"; and how long something took: "29 min", "1 h 5 min", in words for one: "29 minutes".
function Totals.Clock(at) return (date("%I:%M %p", at):gsub("^0", "")) end
function Totals.Span(seconds, words)
    local minutes = math.max(1, math.floor(seconds / 60 + 0.5))
    if minutes >= 60 then return W.HOURS:format(math.floor(minutes / 60), minutes % 60) end
    if not words then return W.MINUTES:format(minutes) end
    return minutes == 1 and W.ONE_MINUTE or W.IN_MINUTES:format(minutes)
end

-- How long ago something was: "12 min ago", "2 hours ago", "Yesterday", "3 days ago"; and when, by the calendar: "Today,
-- 9:40 PM", "Monday, December 21". nil for no time.
local CALENDAR, MINUTE, HOUR = "%Y %m %d", 60, 3600
function Totals.Ago(at)
    if not at then return nil end
    local now = Game.Time()
    local past = math.max(0, now - at)
    if past < HOUR then return W.MINUTES_AGO:format(math.max(1, math.floor(past / MINUTE))) end
    if past < DAY / 2 or date(CALENDAR, at) == date(CALENDAR, now) then
        local hours = math.floor(past / HOUR)
        return hours == 1 and W.HOUR_AGO or W.HOURS_AGO:format(hours)
    end
    if date(CALENDAR, at) == date(CALENDAR, now - DAY) then return W.YESTERDAY end
    return W.DAYS_AGO:format(math.max(2, math.floor(past / DAY + 0.5)))
end
-- The day alone: "Today", "Yesterday", "Monday, December 21".
function Totals.On(at)
    local day, now = date(CALENDAR, at), Game.Time()
    if day == date(CALENDAR, now) then return W.TODAY end
    if day == date(CALENDAR, now - DAY) then return W.YESTERDAY end
    return date("%A, %B ", at) .. tonumber(date("%d", at))
end
function Totals.When(at)
    if not at then return nil end
    local day, now = date(CALENDAR, at), Game.Time()
    if day == date(CALENDAR, now) then return W.TODAY_AT:format(Totals.Clock(at)) end
    if day == date(CALENDAR, now - DAY) then return W.YESTERDAY_AT:format(Totals.Clock(at)) end
    return Totals.On(at)
end

-- The game's own counts before the log, by its statistics: of all battlegrounds or of one (its key), the games won and lost
-- and the kills there; the kills out in the world; the duels. What the log has of each is taken off. nil for one the game
-- does not tell, or where the log has more than it.
local WORLD_KILLS = 381
-- All his kills out in the world: by the game's own count, where the log knows of no more.
function Totals.InWorld(kills) return math.max(Game.Statistic(WORLD_KILLS) or 0, kills) end
local function Earlier(field)
    local log = Begin({})
    for _, entry in ipairs(ns.char.log) do
        if Played(entry, field) then Reckon(log, entry) end
    end
    local won, played
    if field then won, played = ns.Career.Games(field) else played, won = Game.Battles() end
    local its = Begin({ kind = "earlier", name = W.GAMES, before = "bg" })
    if played and won >= log.won and played - won >= log.games - log.won then
        its.won, its.lost = won - log.won, played - won - (log.games - log.won)
    end
    return its, log
end
local function Rest(all, logged) return all and math.max(0, all - logged) or 0 end

-- What there was before the log, of a kind (only, as History has it) or of all: the games, of which the game tells only the
-- Rank Points no one else gave, the kills, and how many of them were won; the kills in the world; the duels; and the quests
-- finished, those of a series ("Field of Honor: Week 3") together. nil where there was nothing.
local function Before(only)
    local char, rows, field = ns.char, {}, only and Game.IsField(only) and only or nil
    local recorded, outside = Begin({}), Begin({})
    for _, entry in ipairs(char.log) do
        Reckon(recorded, entry)
        if not Game.IsField(entry.key) then Reckon(outside, entry) end
    end
    local world = Begin({ kind = "earlier", name = W.WORLD, before = "world" })
    world.kills = Rest(Game.Statistic(WORLD_KILLS), outside.kills)
    if not only or field then
        local games, log = Earlier(field)
        if field then
            games.kills = Rest(ns.Career.KillsIn(field), log.kills)
        else
            games.points = ns.Record.Before(char.total, Totals.Recorded())
            games.kills = math.max(0, (char.kills or 0) - recorded.kills - world.kills)
        end
        if games.points + games.kills + games.won + games.lost > 0 then rows[1] = games end
    end
    if (not only or only == "world") and world.kills > 0 then rows[#rows + 1] = world end
    if not only or only == "duel" then
        local all, duels = ns.Wild.Duels(), Begin({ kind = "earlier", name = W.DUELS, before = "duel" })
        duels.won, duels.lost = all.won, all.lost
        for _, its in ipairs(char.duels) do duels[its.result] = math.max(0, duels[its.result] - 1) end
        if duels.won + duels.lost > 0 then rows[#rows + 1] = duels end
    end

    local series, finished = {}, {}
    for id, quest in pairs((not only or only == "quest") and char.done or ns.EMPTY) do
        local _, name = Kind("quest:" .. id)
        local word = name:match("^(.-): ") or name
        local its = series[word]
        if not its then
            its = Begin({ kind = "quest", name = name, times = 0 })
            series[word], finished[#finished + 1] = its, its
        end
        if its.name ~= name then its.name = word end
        its.times = its.times + 1
        Reckon(its, quest)
    end
    table.sort(finished, function(a, b)
        if a.points ~= b.points then return a.points > b.points end
        if a.honor ~= b.honor then return a.honor > b.honor end
        return a.name < b.name
    end)
    for _, quest in ipairs(finished) do rows[#rows + 1] = quest end
    if not rows[1] then return nil end
    local group = Begin({ name = W.BEFORE:format(Totals.Date(Game.DayOf(char.since or Game.Time()))), rows = rows })
    for _, row in ipairs(rows) do
        group.honor, group.points, group.kills = group.honor + row.honor, group.points + row.points, group.kills + row.kills
        group.rep = group.rep + row.rep
        if only and row.before then group.won, group.lost = group.won + row.won, group.lost + row.lost end
    end
    return group
end

-- The duels as rows: each by itself, or those of one day together (all), with parts, the last first.
local function Duels(all)
    local rows, by = {}, {}
    for i = #ns.char.duels, 1, -1 do
        local its = ns.char.duels[i]
        local row = Begin({ kind = "duel", name = W.DUELS, number = -i, entry = its, from = its.at, at = its.at,
            parts = { its } })
        row[its.result] = 1
        if not all then
            rows[#rows + 1] = row
        elseif by[its.day] then
            local sum = by[its.day]
            sum[its.result], sum.from, sum.parts[#sum.parts + 1] = sum[its.result] + 1, its.at, its
        else
            by[its.day], rows[#rows + 1] = row, row
        end
    end
    return rows
end

-- The history, the newest first, a group for each day: { name, rows, and the day's figures }; at its end what was before
-- the log. A row: { kind, name, number and entry (the history's), on (a game still going on), from and at (when it began and
-- ended), times and parts (the same quest handed in several times in a row, and each entry of it) } and its figures. A place
-- in the world has one a day, though it has two entries on the day of the weekly reset (all: both of them), and so have the
-- duels, with all of them in parts and the number of the last, below nothing as they are no entries of the log. What gave
-- nothing has none, but a game played to its end. only: the games of one battleground by its key, every one of them;
-- "world", "quest" or "duel": what came of that kind alone, each duel by itself; with what the game tells of the time
-- before the log of either. Fits(entry, number): of the games only those it says yes to, and nothing else.
local KINDS = { world = true, quest = true, duel = true }
function Totals.History(only, Fits)
    local char, days, by = ns.char, {}, {}
    local rows, kind = {}, KINDS[only] and only or nil
    for number, entry in ipairs(kind ~= "duel" and char.log or ns.EMPTY) do
        local row = Begin({ number = number, entry = entry, from = entry.at, at = History.When(entry),
            times = entry.times })
        Reckon(row, entry)
        row.kind, row.name = Kind(entry.key)
        if (row.honor + row.points + row.kills + row.rep + row.deaths > 0 or row.games > (only and 0 or row.left))
            and (not only or kind and row.kind == kind or not kind and Played(entry, only))
            and (not Fits or row.kind == "bg" and Fits(entry, number)) then
            row.on = char.match ~= nil and char.match.entry == number and not char.match.over
            rows[#rows + 1] = row
        end
    end
    for _, row in ipairs(not Fits and (not only or kind == "duel") and Duels(not only) or ns.EMPTY) do
        rows[#rows + 1] = row
    end
    table.sort(rows, function(a, b)
        if a.at ~= b.at then return a.at > b.at end
        return a.number > b.number
    end)
    for _, row in ipairs(rows) do
        local day = by[row.entry.day]
        if not day then
            day = Begin({ day = row.entry.day, name = Totals.DayLine(row.entry.day), rows = {}, places = {}, damage = 0 })
            by[row.entry.day], days[#days + 1] = day, day
        end
        if row.kind ~= "duel" or only then Reckon(day, row.entry) end
        day.damage = day.damage + (row.entry.damage or 0)
        local last, place = day.rows[#day.rows], row.kind .. ":" .. row.name
        local same = row.kind == "quest" and last and last.kind == "quest" and last.name == row.name and last
            or (row.kind == "world" or row.kind == "other") and day.places[place]
        if same then
            Reckon(same, row.entry)
            same.from = math.min(same.from, row.from)
            same.all = same.all or { same.entry }
            same.all[#same.all + 1] = row.entry
            if same.times then
                same.times, same.parts = same.times + 1, same.parts or { same.entry }
                same.parts[#same.parts + 1] = row.entry
            end
        else
            day.rows[#day.rows + 1], day.places[place] = row, row
        end
    end
    if not Fits then days[#days + 1] = Before(only) end
    return days
end

-- What all days of the log have together, and how many rows that is.
function Totals.Sum(days)
    local sum = Begin({ many = 0, damage = 0 })
    for _, day in ipairs(days) do
        if day.day then
            for key in pairs(sum) do sum[key] = sum[key] + (day[key] or 0) end
            sum.many = sum.many + #day.rows
        end
    end
    return sum
end

-- Of which kinds there is something in it, by the key a list of them alone has.
function Totals.Has()
    local some = {}
    for _, entry in ipairs(ns.char.log) do
        local key = Game.IsField(entry.key) and Game.Field(entry.key) or Kind(entry.key)
        some[key] = some[key] or (entry.honor or 0) + (entry.points or 0) + (entry.kills or 0) + (entry.rep or 0)
            + (entry.deaths or 0) + (entry.games or 0) > 0
    end
    for _, key in ipairs(Game.FIELDS) do some[key] = some[key] or ns.Career.Games(key) ~= nil end
    local duels = ns.Wild.Duels()
    some.duel, some.quest = duels.won + duels.lost > 0, some.quest or next(ns.char.done) ~= nil
    some.world = some.world or (Game.Statistic(WORLD_KILLS) or 0) > 0
    return some
end

-- The row among those that an entry stands in, by its number; the newest game's for none, else the newest of all. nil where
-- there is none.
function Totals.Row(days, number)
    local first, entry = nil, number and (number > 0 and ns.char.log[number] or ns.char.duels[-number])
    for _, day in ipairs(days) do
        for _, row in ipairs(day.rows) do
            if entry then
                if row.entry == entry then return row end
                for _, part in ipairs(row.parts or ns.EMPTY) do
                    if part == entry then return row end
                end
                -- What a place gave on one day stands in one row, though it has two entries.
                if (row.kind == "world" or row.kind == "other") and row.entry and row.entry.day == entry.day
                    and number > 0 and row.name == select(2, Kind(entry.key)) then return row end
            elseif row.entry then
                if row.kind == "bg" then return row end
                first = first or row
            end
        end
    end
    return first
end

-- A game in one line, as for the chat: its battleground, how it ended and with what score, and the player's figures.
function Totals.Line(number)
    local entry = ns.char.log[number]
    local _, name = Kind(entry.key)
    local result = W.SAID[entry.result] or W.SAID.over
    if entry.score then result = result .. " " .. Totals.Score(entry.score[1], entry.score[2]) end
    local parts = { result }
    for _, its in ipairs({ { entry.kills, W.KILLS, W.ONE_KILL }, { entry.blows, W.BLOWS, W.ONE_BLOW },
        { entry.deaths, W.DEATHS, W.ONE_DEATH }, { entry.honor, W.EACH_HONOR } }) do
        local figure = its[1] or 0
        if figure > 0 then parts[#parts + 1] = figure == 1 and its[3] or its[2]:format(ns.Thousands(figure)) end
    end
    return name .. ": " .. table.concat(parts, ", ")
end

-- Why a game played to its end gave no Rank Points, and why no honor for its end: words for each, nil where it did or where
-- nobody knows.
function Totals.Why(entry, name)
    if not entry.games or entry.result == "left" then return nil, nil end
    local points = not entry.points and (entry.key == Game.POINTLESS and W.NO_POINTS:format(name) or entry.limit and W.LIMIT)
    return points or nil, entry.full and W.FULL or nil
end

------------------------------------------------------------------ the Ranks

-- What a rank unlocks, in one line: "Elite Wrist Upgrade" and "Elite Waist Upgrade" are "Elite Wrist and Waist".
local PLURAL = { Boot = "Boots", Glove = "Gloves", Leg = "Legs", Shoulder = "Shoulders" }
local function Words(gifts)
    local parts, others = {}, {}
    for _, gift in ipairs(gifts) do
        local part = gift.words:match("^Elite (%a+) Upgrade$")
        if part then parts[#parts + 1] = PLURAL[part] or part else others[#others + 1] = gift.words end
    end
    if parts[1] then table.insert(others, 1, "Elite " .. table.concat(parts, " and ")) end
    return table.concat(others, ", ")
end

-- The climb: all that gave Rank Points this season as far as the log goes back, the oldest first: { entry, number (its
-- number in the log; nil for what came unseen, Record.lua, which has no day), at, points, total (how many there were with
-- it), rank (the highest one reached with it, nil for none) and first (the lowest, where it was more than one) }: his
-- Rank Points now, and from there back. None where those that came are more than there are now. What a quest gave that
-- was found later (late) is among what came unseen.
function Totals.Climb()
    local now, season, list, climb = Game.Rank(), ns.char.season, {}, {}
    local total, from, rank = now and now.total, season and season.at or 0, Game.LAST
    if not total then return climb end
    for part, some in ipairs({ ns.char.log, ns.char.unseen or ns.EMPTY }) do
        for number, entry in ipairs(some) do
            local at = History.When(entry)
            if (entry.points or 0) > 0 and not entry.late and at >= from then
                list[#list + 1] = { entry = entry, number = part == 1 and number or nil, at = at, points = entry.points }
            end
        end
    end
    table.sort(list, function(a, b)
        if a.at ~= b.at then return a.at > b.at end
        return (a.number or 0) > (b.number or 0)
    end)
    for i, its in ipairs(list) do
        local before = total - its.points
        if before < 0 then return ns.EMPTY end
        while rank > 0 and (Game.RankTotal(rank) or math.huge) > before do
            if (Game.RankTotal(rank) or math.huge) <= total then its.rank, its.first = its.rank or rank, rank end
            rank = rank - 1
        end
        its.total, climb[#list - i + 1] = total, its
        total = before
    end
    return climb
end

-- The days the ranks were reached on that fell in the log's time, by the ranks' numbers.
local function Reached()
    local days = {}
    for _, its in ipairs(Totals.Climb()) do
        for rank = its.first or 1, its.rank or 0 do days[rank] = its.entry.day end
    end
    return days
end

-- The wins so many Rank Points take him, the fewest first: { wins, each, names, called, one } for the week's Call to Arms
-- battlegrounds (called), where one of them gives Rank Points, and for the others that give them; names: theirs, in the
-- pages' order, one: that of a single one, as short as it is spoken. Only those that take one of his level. Empty for none;
-- and where they lead to a rank (next, by its number) this week stops before, as no win gives any past the week's maximum,
-- and the Call to Arms moves on by the time it opens.
function Totals.Wins(points, next)
    local now = next and Game.Rank()
    if not points or points <= 0 or now and now.limit > 0 and next > now.limit then return ns.EMPTY end
    local called, level = Game.CallToArms(), ns.Kit.Level()
    local kinds = { { names = {}, each = Game.CALLED_WIN, called = true }, { names = {}, each = Game.WIN } }
    for _, key in ipairs(Game.FIELDS) do
        if key ~= Game.POINTLESS and (level == 0 or level >= Game.ROOMS[key][2]) then
            local its = kinds[called[key] and 1 or 2]
            local name = Game.FieldName(key) or key
            its.one = not its.names[1] and Totals.Short(name, key) or nil
            its.names[#its.names + 1] = name
        end
    end
    local found = {}
    for _, its in ipairs(kinds) do
        if its.names[1] then
            its.wins = math.ceil(points / its.each)
            found[#found + 1] = its
        end
    end
    return found
end

-- "1 win", "6 wins".
function Totals.WinsWord(wins) return wins == 1 and W.ONE_WIN or W.MANY_WINS:format(ns.Thousands(wins)) end

-- Where the fewest of those wins are to be had: the name of the week's Call to Arms battleground, where it is one and the
-- others take more of them; nil where any will do.
local function Where(kinds)
    local fewest, others = kinds[1], kinds[2]
    return fewest and fewest.called and not (others and others.wins <= fewest.wins) and fewest.one or nil
end

-- The fewest wins so many Rank Points to a rank (next, by its number) take, in words: "2 Warsong wins" where only the Call
-- to Arms battleground's are as few, else "3 wins"; nil where Wins has none.
function Totals.Fewest(points, next)
    local kinds = Totals.Wins(points, next)
    if not kinds[1] then return nil end
    local wins, one = kinds[1].wins, Where(kinds)
    if not one then return Totals.WinsWord(wins) end
    return wins == 1 and W.ONE_WIN_IN:format(one) or W.WINS_IN:format(ns.Thousands(wins), one)
end

-- Every rank there is, from the first up: { rank, name, takes (the Rank Points it takes from the one before) and total (from
-- the season's beginning), words and icon (what it unlocks), now (the player has it), reached, day (the one it was reached
-- on, where the log knows it), left (the Rank Points still to come; nil where the game does not tell), wins (how many those
-- take, the fewest: in the week's Call to Arms battleground, else in any) and where (that one's name, for a rank this week
-- lets one have), beyond (this week stops before it), opens (the day it does, where that is known) }.
function Totals.Ranks()
    local now, ranks, days = Game.Rank(), {}, Reached()
    local at = now and now.rank or 0
    for rank = 1, Game.LAST do
        local gifts = Game.RankGifts(rank)
        local its = { rank = rank, name = Game.RankName(rank), total = Game.RankTotal(rank),
            words = Words(gifts), icon = gifts[1] and gifts[1].icon, now = rank == at, reached = rank <= at,
            day = rank <= at and days[rank] or nil,
            beyond = now ~= nil and now.limit > 0 and rank > math.max(now.limit, at) }
        its.opens = its.beyond and Game.Opens(rank) or nil
        local before = rank == 1 and 0 or ranks[rank - 1].total
        its.takes = its.total and before and its.total - before or nil
        if not its.reached and its.total and now and now.total then
            its.left = math.max(0, its.total - now.total)
            local kinds = Totals.Wins(its.left)
            its.wins, its.where = (kinds[1] or ns.EMPTY).wins, not its.beyond and Where(kinds) or nil
        end
        ranks[rank] = its
    end
    return ranks
end
