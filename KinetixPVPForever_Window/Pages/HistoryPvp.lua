local _, ns = ...
if not ns.NAME then return end

-- The History of the tab PVP: every battleground game, the fights in the world, the duels and the quests, day by day, the
-- newest first, and at the end what there was before the log. The row picked, the newest game by itself, stands at the left
-- with how it ended and what it gave; the most he ever had in one game is in gold there. here.pick: its number in the log,
-- below nothing for a duel's; here.only and here.with: some of it alone (HistoryRows.lua).

local HistoryPvp = {}
ns.HistoryPvp = HistoryPvp
local W, Game, Look, Style, Art, Totals, Dates = ns.W, ns.Game, ns.Look, ns.Style, ns.Art, ns.Totals, ns.Dates
local PageTotals, CareerTotals, WorldPvp, HistoryRows = ns.PageTotals, ns.CareerTotals, ns.WorldPvp, ns.HistoryRows

local days, shown                                   -- what is in the list, and the row that stands at the left

local function One(words, figure) return words[figure == 1 and 1 or 2] end
local function Count(figure) return (figure or 0) > 0 and ns.Thousands(figure) or nil end

------------------------------------------------------------------ what there is to one

-- A game, all of it: how long it took, the damage and the healing with his place among all its players, what its
-- battleground counts besides, how much of the honor came from kills, how long he waited for it and with how many, and why
-- it gave none.
local function TellGame(row)
    local its, lines, place = row.entry, { row.name }, row.entry.place
    local function Add(word, figure) lines[#lines + 1] = figure and { word, figure } or nil end
    local function Placed(word, key)
        local words, at = Count(its[key]), place and place[key]
        if words then Add(word, at and W.AND_PLACE:format(words, PageTotals.Placed(at, place.of)) or words) end
    end
    if row.on then return { row.name, W.ONGOING } end
    if its.result == "left" then
        Add(W.STAYED, Totals.Span((its.till or its.at) - its.at))
    elseif its.seconds then
        Add(W.LENGTH, Totals.Span(its.seconds))
    end
    Placed(W.DAMAGE, "damage")
    Placed(W.HEALING, "healing")
    for _, stat in ipairs(its.stats or ns.EMPTY) do
        local name = ns.char.names["stat:" .. stat[1]]
        if name then Add(name, Count(stat[2])) end
    end
    if row.rep > 0 then Add(W.REPUTATION, W.GAINED:format(ns.Thousands(row.rep))) end
    if its.killHonor ~= its.honor then Add(W.KILL_HONOR, Count(its.killHonor)) end
    if its.wait then Add(W.IN_QUEUE, Totals.Span(its.wait)) end
    if its.group and not its.with then
        Add(W.QUEUED_WITH, its.group == 1 and W.ALONE or W.GROUP_OF:format(its.group))
    end
    local points, honor = Totals.Why(its, row.name)
    lines[#lines + 1] = points or honor
    if points and honor then lines[#lines + 1] = honor end
    lines[#lines + 1] = { W.SAY_IT, tone = Look.GRAY }
    return lines
end

-- What a row's duels were: against each class, how he did.
local function TellDuels(row)
    local lines, order, by = { row.name }, {}, {}
    for _, its in ipairs(row.parts) do
        local class = its.class or ""
        if not by[class] then by[class], order[#order + 1] = { won = 0, lost = 0 }, class end
        by[class][its.result] = by[class][its.result] + 1
    end
    for _, class in ipairs(order) do
        lines[#lines + 1] = { class ~= "" and ns.Share.Who({ class = class }) or W.UNKNOWN,
            Totals.Score(by[class].won, by[class].lost) }
    end
    return lines
end

-- Anything else: a quest, each time with what it gave; a place in the world, from when to when, and what a kill gave; and
-- what was before the log.
local function Tell(row)
    local its, lines = row.entry, { row.name }
    if row.kind == "bg" then return TellGame(row) end
    if row.kind == "duel" then return TellDuels(row) end
    if not its then
        lines[2], lines.long = row.kind == "earlier" and (row.before == "bg" and W.EARLIER_TIP or W.BEFORE_TIP)
            or W.EARLIER_QUEST_TIP, true
        if row.kills > 0 then lines[3] = { W.CAREER.kills, ns.Thousands(row.kills) } end
        if row.points > 0 then lines[#lines + 1] = { W.POINTS, ns.Thousands(row.points) } end
    elseif row.kind == "quest" then
        for _, part in ipairs(row.parts or { its }) do
            lines[#lines + 1] = { W.HANDED:format(Dates.Clock(part.at)), PageTotals.Gave(part) }
        end
    elseif row.kills + row.deaths > 0 then
        if row.at - row.from >= 60 then
            lines[2] = { W.FROM_TILL, W.SPAN:format(Dates.Clock(row.from), Dates.Clock(row.at)) }
        end
        local one = PageTotals.PerKill(row.killHonor, row.kills - row.void)
        if one then lines[#lines + 1] = { W.HONOR_EACH, one } end
    end
    return lines
end

-- A day: how many games, how long they took, the killing blows, and what gave honor.
local function TellDay(day)
    if not day.day then return { day.name, W.BEFORE_TIP, long = true } end
    local lines, seconds, blows, by = { Dates.DayName(day.day) }, 0, 0, { bg = 0, quest = 0, world = 0, other = 0, duel = 0 }
    for _, row in ipairs(day.rows) do
        local its = row.entry
        if row.kind == "bg" then seconds = seconds + (its.seconds or its.till and its.till - its.at or 0) end
        blows, by[row.kind] = blows + (its.blows or 0), by[row.kind] + row.honor
    end
    local function Add(word, figure) lines[#lines + 1] = figure and { word, figure } or nil end
    Add(W.GAMES, Count(day.games))
    if seconds > 0 then Add(W.TIME_IN, Totals.Span(seconds)) end
    Add(W.CAREER.blows, Count(blows))
    Add(W.POINTS, Count(day.points))
    for _, kind in ipairs({ "bg", "quest", "world", "other" }) do Add(W.HONOR_FROM[kind], Count(by[kind])) end
    return lines
end

------------------------------------------------------------------ at the left

-- One of the figures of a game: with his place among its players, how much it is in a game there on average, and the most he
-- ever had in one, which is in gold.
local function Did(row, key, word, most, each)
    local its = row.entry
    local figure, place, record = its[key] or 0, its.place and its.place[key], most[key] and ns.char.log[most[key]][key]
    local best = record ~= nil and figure == record and its.result ~= "left"
    local words = ns.Thousands(figure)
    return figure > 0 and { best and Look.Signed(words, Style.GOLD) or words, One(word, figure), Tip = function()
        local lines = { best and W.BEST[key] or W.CAREER[key] }
        if key == "honor" and Count(its.killHonor) then lines[2] = { W.KILL_HONOR, Count(its.killHonor) } end
        if place then lines[#lines + 1] = PageTotals.Placed(place, its.place.of) end
        local usual = each and CareerTotals.Each(each.sum[key], each.games[key])
        if usual then lines[#lines + 1] = { W.AVERAGE_IN:format(Totals.Short(row.name, its.key)), usual } end
        if record and not best then lines[#lines + 1] = { W.YOUR_BEST, ns.Thousands(record) } end
        return lines
    end } or nil
end

local MANY = 99                                     -- a score with more than this stands smaller behind how it ended
local TONES = { won = Style.WIN, lost = Style.LOSS }
local function Match(row)
    local its = row.entry
    local key = Game.Field(its.key) or its.key
    local most, each = PageTotals.Records(), CareerTotals.Field(key)
    local score = its.score and its.result ~= "left" and not row.on and Totals.Score(its.score[1], its.score[2]) or nil
    if score and math.max(its.score[1], its.score[2]) > MANY then score = "{" .. Look.Signed(score, Style.CREAM) .. "}" end
    local ended = row.on and W.ONGOING or W.TITLES[its.result] or W.ENDS[its.result] or W.ENDS.over
    local took = its.result == "left" and W.AFTER:format(Totals.Span((its.till or its.at) - its.at, true))
        or not row.on and its.seconds and Totals.Span(its.seconds, true) or nil
    local clock = its.late and W.BEFORE_TIME:format(Dates.Clock(row.at)) or Dates.Clock(row.at)
    local facts = { Did(row, "honor", W.SO_HONOR, most) }
    local function Add(one) facts[#facts + 1] = one or nil end
    local why = Totals.Why(its, row.name)
    if row.points > 0 then
        Add({ row.points, W.FIGURES.points, Tip = function() return { W.POINTS, why or W.RAISES } end })
    end
    if (its.marks or 0) > 0 then
        Add({ its.marks, One(W.SO_MARKS, its.marks), Tip = function()
            local has = Game.Marks(Game.MARKS[key])
            return { W.MARKS, has and W.HAVE_MARKS:format(ns.Thousands(has)) }
        end })
    end
    Add(Did(row, "blows", W.SO_BLOWS, most, each))
    Add(Did(row, "kills", W.KILLS_SO, most, each))
    Add(Did(row, "deaths", W.DEATHS_SO, ns.EMPTY, each))
    return { place = key, name = row.name, sub = took and W.AT_CLOCK:format(clock, took) or clock, facts = facts, small = 40,
        big = Look.Signed(ended, TONES[its.result] or Style.CREAM) .. (score and " " .. score or ""),
        link = HistoryRows.With(its, row.number), Tip = function() return TellGame(row) end }
end

-- Its duels: one with how it ended, those of a day together with how many he won and lost.
local function Against(row)
    local its = row.entry
    if row.parts[2] then return row.name end
    return its.class and W.DUEL_WITH:format(its.who and ns.GroupText.Firsts({ its.who })[1]
        or ns.Share.Who({ class = its.class })) or W.DUEL
end
local function Duels(row)
    local its, facts, all, by = row.entry, {}, WorldPvp.Duels()
    local one = not row.parts[2]
    local against = one and its.class and by[its.class]
    if against and against.won + against.lost > 1 then
        facts[1] = { Style.Record(against.won, against.lost), W.AGAINST:format(ns.Share.Who({ class = its.class })) }
    end
    local many = WorldPvp.Row(its)
    if many > 1 then facts[#facts + 1] = { many, W.SO_ROW, Tip = function() return { W.IN_A_ROW, W.DUEL_ROW_TIP } end } end
    if all.won + all.lost > row.won + row.lost then
        facts[#facts + 1] = { Style.Record(all.won, all.lost), W.SO_EVER, Tip = function()
            return { W.DUELS_EVER, W.BY_THE_GAME }
        end }
    end
    return { place = Game.WORLD, name = Against(row), sub = Dates.Clock(row.at), facts = facts,
        Tip = function() return TellDuels(row) end,
        big = one and Look.Signed(W.TITLES[its.result], TONES[its.result]) or Style.Record(row.won, row.lost),
        after = not one and W.SO_DUELS or nil }
end

-- A quest, a place in the world, or honor of another kind.
local PLACES = { world = Game.WORLD, duel = Game.WORLD, quest = "quest", other = "other" }
local function Other(row)
    local its, facts = row.entry, {}
    local left = { place = row.kind == "quest" and "quest" or Game.WORLD, name = row.name, facts = facts,
        sub = Dates.Clock(row.at), Tip = function() return Tell(row) end }
    if row.kills + row.deaths > 0 then
        left.big, left.after = Style.Record(row.kills, row.deaths), W.SO_FOUGHT
    end
    local function Give(figure, word)
        if figure == 0 then return end
        if left.big then facts[#facts + 1] = { figure, word } else left.big, left.after = figure, word end
    end
    Give(row.honor, W.FIGURES.honor)
    Give(row.points, W.FIGURES.points)
    Give(row.rep, W.FIGURES.rep)
    if (row.times or 1) > 1 then facts[#facts + 1] = { row.times, W.SO_TIMES } end
    if not left.big then left.line = W.SMALL:format(W.IS_DONE) end
    -- Where that was is on World PVP's own page, with its map.
    if row.kind == "world" and ns.ZoneMap.Has(WorldPvp.Map(its)) then
        left.link = { W.ON_MAP, function() ns.Go("world", { pick = its.key }) end }
    end
    return left
end

-- Of the games with some others: whether one is among them, by its number in the log. One other: every game with him; more:
-- those of the group they are.
local function Fits(with)
    if with[2] then
        local group = ns.Teammates.Known(with)
        return function(_, number) return group ~= nil and ns.Teammates.In(number) == group end
    end
    local who = ns.KnownPlayers.Number(with[1])
    return function(entry)
        for _, its in ipairs(entry.with or ns.EMPTY) do if its == who then return true end end
        return false
    end
end

function HistoryPvp.Left(here)
    local own = HistoryRows.Narrowed(here)
    days = PageTotals.History(own and here.only or nil, own and here.with and Fits(here.with) or nil)
    shown = PageTotals.Row(days, here.pick) or PageTotals.Row(days)
    if not shown then return ns.SummaryPvp.Left(here) end
    return shown.kind == "bg" and Match(shown) or shown.kind == "duel" and Duels(shown) or Other(shown)
end

------------------------------------------------------------------ the list

-- A game's result into the chat box open for writing, else into a new one, where he clicked for that. It is his to send.
local function Say(row)
    if not (IsModifiedClick and IsModifiedClick("CHATLINK") and row.kind == "bg" and not row.on) then return false end
    local words, util = PageTotals.Line(row.number), ChatFrameUtil
    local box = util and util.GetActiveWindow and util.GetActiveWindow()
    if box then
        box:Insert(words)
    elseif util and util.OpenChat then
        util.OpenChat(words)
    end
    return true
end

local function Ended(row)
    local its = row.entry
    if row.kind == "bg" then
        if row.on then return W.SMALL:format(W.ONGOING) end
        local score = its.score and its.result ~= "left" and Totals.Score(its.score[1], its.score[2])
        return Look.Signed(score or W.ENDS[its.result] or W.ENDS.over, TONES[its.result] or Style.DIM)
    elseif row.kind == "duel" and not row.parts[2] then
        return Look.Signed(W.ENDS[its.result], TONES[its.result])
    elseif row.won + row.lost > 0 then
        return Style.Record(row.won, row.lost)
    elseif row.kind == "world" and row.kills + row.deaths > 0 then
        return Style.Record(row.kills, row.deaths)
    elseif row.before == "world" then
        return ("%s {%s}"):format(ns.Thousands(row.kills), W.KILLS_SO[row.kills == 1 and 1 or 2])
    end
    if (row.times or 1) > 1 then return W.SMALL:format(W.SO_OFTEN:format(row.times)), HistoryRows.TIMES end
end
-- What a row is called in the list: a battleground by its short name, a week of the Field of Honor by its number.
local function Named(row)
    if row.kind == "bg" then return Totals.Short(row.name, row.entry.key) end
    if row.kind == "duel" then return Against(row) end
    local week = row.entry and row.kind == "quest" and Game.FieldWeek(tonumber(row.entry.key:match("%d+")) or 0)
    return week and W.WEEK_NAME:format(week) or row.name
end

-- Whose painting a row has; what is of all battlegrounds together has his side's crest.
local function Place(row, here)
    if row.kind == "bg" then return Game.Field(row.entry.key) or row.entry.key end
    if row.before == "bg" then return HistoryRows.Narrowed(here) and here.only or "other" end
    return PLACES[row.before or row.kind]
end

function HistoryPvp.Right(here)
    local list, crest = {}, Art.Side().crest
    HistoryRows.Words(list, here, here.with and ns.GroupUp.Names(here.with, true) or W.KINDS[here.only]
        or Totals.Short(Game.FieldName(here.only) or "", here.only))
    for _, day in ipairs(days) do
        list[#list + 1] = HistoryRows.Day(day.name, day.day and day.won + day.lost > 0
            and Style.Record(day.won, day.lost) or nil, function() return TellDay(day) end)
        for _, row in ipairs(day.rows) do
            local its = row.entry
            list[#list + 1] = HistoryRows.Row({ lit = row == shown, Tip = function() return Tell(row) end, Click = function()
                if Say(row) or not its then return end
                Look.Sound("IG_CHARACTER_INFO_TAB")
                here.pick = row.number
                ns.Redraw()
            end }, function()
                local ended, at = Ended(row)
                return { place = Place(row, here), name = Named(row), big = ended, at = at,
                    sign = row.honor > 0 and crest or nil,
                    right = row.honor > 0 and row.honor or its and its.full and W.SMALL:format(W.AT_CAP) or nil }
            end)
        end
    end
    if not days[1] and not HistoryRows.Narrowed(here) then
        list[1] = ns.Rows.Plain({ words = W.SMALL:format(W.NOTHING_BY.history), bare = true })
    end
    return list
end

ns.Pages.Add(HistoryPvp, { key = "history", side = "pvp", menu = 20 })
