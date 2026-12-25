local _, ns = ...
if not ns.NAME then return end

-- A row of the history on the stage, with all there is to it. A game: he stands in its battleground, and under him are how
-- it ended and its final score, which one it was, when, and how long it took, every figure of it: what it gave, what he did,
-- what that battleground counts besides, and how long he waited for it; what was the most he ever had in one game is in
-- gold; and who queued with him. A quest: what it gave. A place in the world: its map in his place, with a dot for each kill
-- and each death there (ZoneMap.lua), and his kills and deaths and their honor. Duels: how he did against that class. The
-- page History has it (HistoryPvp.lua).

local HistoryDetail = {}
ns.HistoryDetail = HistoryDetail
local W, Look, Totals, PageTotals, Dates = ns.W, ns.Look, ns.Totals, ns.PageTotals, ns.Dates

local TITLE, NAME, CELLS = 414, 449, 488            -- the middles of its lines, and of the first line of figures
local WIDE, HIGH, LOW = Look.END - Look.SIDE + 4, 52, 40    -- how wide those are; from line to line, where there are three
local FIRST, UP, MOST = 468, 16, 12                 -- where the first one stands then, so much higher what is over it, and
                                                    -- he, who is as much smaller; so many figures at the most
local GAP = 16                                      -- between how it ended and the score
local MAP = { Look.SIDE, 82, Look.END - Look.SIDE } -- the map: its left, its top, how wide it is
local NAMES, NAMED = 577, { 10, 16 }                -- the middle of the line of names; so much higher all else is over it,
                                                    -- in two lines and in three

------------------------------------------------------------------ a game's figures

-- One of what he did: what it is, his place among all its players, where the game told that, how much it is in a game of
-- that battleground on average, and the most he ever had in one.
local function Did(row, key, most, each)
    local its = row.entry
    local figure, place = its[key] or 0, its.place and its.place[key]
    local record = most[key] and ns.char.log[most[key]][key]
    local best = record ~= nil and figure == record and its.result ~= "left"
    local word = best and W.BEST[key] or W.CAREER[key]
    return { figure = figure, best = best, word = place and not best and W.WITH_PLACE:format(word, PageTotals.Placed(place))
        or word, Tell = function()
        local lines, short = { W.CAREER[key] }, Totals.Short(row.name, its.key)
        if place then lines[2] = PageTotals.Placed(place, its.place.of) end
        if each[key] then lines[#lines + 1] = { W.AVERAGE_IN:format(short), each[key] } end
        if record then lines[#lines + 1] = { W.YOUR_BEST, ns.Thousands(record) } end
        return lines
    end }
end

local function Game(row)
    local its, list = row.entry, {}
    local whole = its.games and its.result ~= "left"
    local most, each = PageTotals.Records(), ns.CareerPvp.Average(ns.Game.Field(its.key))
    local why, full = Totals.Why(its, row.name)
    local function Add(one) if #list < MOST then list[#list + 1] = one end end
    -- What it gave.
    if row.honor > 0 then
        local one = Did(row, "honor", most, ns.EMPTY)
        one.figure = row.honor
        one.Tell = function()
            local lines = { W.HONOR }
            if (its.killHonor or 0) > 0 then lines[2] = { W.KILL_HONOR, ns.Thousands(its.killHonor) } end
            if full then lines[#lines + 1] = full end
            if most.honor then lines[#lines + 1] = { W.YOUR_BEST, ns.Thousands(ns.char.log[most.honor].honor) } end
            return lines
        end
        Add(one)
    end
    if row.points > 0 or why and its.limit then
        Add({ figure = row.points, word = W.POINTS, Tell = function() return { W.POINTS, why or W.RAISES } end })
    end
    if row.rep > 0 then
        local key = ns.Game.Field(its.key)
        Add({ figure = row.rep, word = W.REPUTATION, Tell = function()
            local now = ns.Game.Reputation(key)
            return { now and now.name or W.REPUTATION, now and { W.NOW, ns.PvpGear.Standing(key) } }
        end })
    end
    if (its.marks or 0) > 0 then
        Add({ figure = its.marks, word = W.MARKS, Tell = function()
            local has = ns.Game.Marks(ns.Game.MARKS[ns.Game.Field(its.key)])
            return { W.MARKS, has and W.HAVE_MARKS:format(ns.Thousands(has)) }
        end })
    end
    -- What he did.
    if whole or row.kills > 0 then Add(Did(row, "kills", most, each)) end
    if its.blows then Add(Did(row, "blows", most, each)) end
    if its.deaths then
        local one = Did(row, "deaths", ns.EMPTY, each)
        Add(one)
    end
    for i, stat in ipairs(its.stats or ns.EMPTY) do
        local name = ns.char.names["stat:" .. stat[1]]
        -- Written as all else is here: "Bases assaulted".
        if name and ns.Game.English() then name = name:sub(1, 1) .. name:sub(2):lower() end
        if name and stat[2] > 0 and i <= 4 then
            Add({ figure = stat[2], word = name, Tell = function() return { name, W.COUNTED_HERE:format(row.name) } end })
        end
    end
    for _, key in ipairs({ "damage", "healing" }) do
        if (its[key] or 0) > 0 then Add(Did(row, key, most, each)) end
    end
    if its.wait then
        local with = its.group and (its.group == 1 and W.ALONE or W.GROUP_OF:format(its.group))
        Add({ figure = Totals.Span(its.wait), word = W.IN_QUEUE, Tell = function()
            return { W.IN_QUEUE, with and { W.QUEUED_WITH, with } or W.WAITED_TIP }
        end })
    end
    return list
end

-- What any other row gave.
local function Gave(row)
    local list = {}
    local function Add(figure, word, tip)
        if figure and figure ~= 0 then
            list[#list + 1] = { figure = figure, word = word, Tell = function() return { word, tip } end }
        end
    end
    Add(row.kills, W.CAREER.kills, W.HEAD_TIPS.kills[2])
    Add(row.deaths, W.CAREER.deaths, W.KILLED_THERE)
    Add(row.honor, W.HONOR, W.HEAD_TIPS.honor[2])
    Add(row.points, W.POINTS, W.RAISES)
    Add(row.rep, W.REPUTATION, row.entry.force and W.REP_WITH:format(ns.Game.FieldName(row.entry.force) or ""))
    Add(PageTotals.PerKill(row.killHonor, row.kills - row.void), W.HONOR_EACH, W.HONOR_EACH_TIP)
    if (row.times or 1) > 1 then Add(row.times, W.TIMES_DONE, W.TIMES_DONE_TIP) end
    return list
end

-- Of a duel: how he did against that class, in all of them, and how many of them he had won in a row with it. Of several of
-- one day: how he did against each class then.
local function Duels(row)
    local list, all, by = {}, ns.WorldPvp.Duels()
    local function Add(record, word, tip)
        if record.won + record.lost > 0 then
            list[#list + 1] = { record = record, word = word, Tell = function() return { word, tip } end }
        end
    end
    if row.parts[2] then
        local order, those = {}, {}
        for _, its in ipairs(row.parts) do
            local class = its.class or W.UNKNOWN
            if not those[class] then those[class], order[#order + 1] = { won = 0, lost = 0 }, class end
            those[class][its.result] = those[class][its.result] + 1
        end
        for i, class in ipairs(order) do
            if i < MOST then Add(those[class], class ~= W.UNKNOWN and ns.Share.Who({ class = class }) or class) end
        end
    elseif row.entry.class then
        Add(by[row.entry.class], W.AGAINST:format(ns.Share.Who({ class = row.entry.class })))
    end
    Add(all, W.DUELS_EVER, W.BY_THE_GAME)
    local run = ns.WorldPvp.Row(row.entry)
    if run > 1 then
        list[#list + 1] = { figure = run, word = W.IN_A_ROW, Tell = function() return { W.IN_A_ROW, W.DUEL_ROW_TIP } end }
    end
    return list
end

-- The dots of a place in the world that day, on which map they are; that is nil where the game has none of it.
local function Place(row)
    local map, dots = nil, {}
    if row.kind ~= "world" then return nil, dots end
    for _, entry in ipairs(row.all or { row.entry }) do
        map = map or ns.WorldPvp.Map(entry)
        if ns.WorldPvp.Map(entry) == map then
            for _, dot in ipairs(ns.WorldPvp.Dots(entry)) do dots[#dots + 1] = dot end
        end
    end
    return map, dots
end

-- All there is to a row, whether that takes three lines, how much higher all of it stands then, and with a line of names
-- under it; and those (nil for none).
local function Figures(row)
    local game = row.kind == "bg"
    local list = game and Game(row) or row.kind == "duel" and Duels(row) or Gave(row)
    local names = game and row.entry.with and ns.KnownPlayers.Named(row.entry) or nil
    local three = #list > 8
    return list, three, (three and UP or 0) + (names and NAMED[three and 2 or 1] or 0), names
end

------------------------------------------------------------------ on the stage

local SIGN = 14                                     -- the room for the sign that the names under a game open something
local TITLES = { won = Look.GREEN, lost = Look.RED }
local KINDS = { quest = W.QUESTS, world = W.WORLD }
local chart                                         -- the map, of which there is one at a time

-- What stands under how a duel was won or lost: whom it was with, by his class or as he is called; the place of a quest or
-- one in the world is told as its kind.
local function Kind(row)
    if row.kind ~= "duel" then return KINDS[row.kind] end
    local its = row.entry
    if row.parts[2] then return nil end
    if not its.class then return W.DUEL end
    return W.DUEL_WITH:format(its.who and ns.GroupText.Firsts({ its.who })[1] or ns.Share.Who({ class = its.class }))
end

-- A page's view of one: Put(row), a row of PageTotals.History; nil: none.
function HistoryDetail.Make(caption)
    local room = Look.Room(caption, 0)
    local match = { room = room, facts = ns.Stage.Facts(room) }
    chart = ns.ZoneMap.New(room)
    match.chart = chart
    match.title, match.score = Look.Write(room, Look.GREAT, Look.CREAM), Look.Write(room, Look.BIG, Look.CREAM)
    match.name, match.when = Look.Write(room, Look.LARGE, Look.CREAM), Look.Write(room, Look.SMALL, Look.COLD)
    match.with, match.sign = Look.Write(room, Look.PLAIN, Look.PALE), Look.Write(room, Look.PLAIN, Look.COLD)
    -- Under the pointer all of them, by their whole names; a click opens their group, where he can invite them again.
    match.over = Look.Over(room, function()
        local lines = { W.QUEUED_WITH }
        for _, name in ipairs(match.names) do
            lines[#lines + 1] = { name, tone = ns.Share.Tone(ns.KnownPlayers.Facts(name)) }
        end
        lines[#lines + 1] = { W.THEIR_GROUP, tone = Look.GRAY }
        return lines
    end, function()
        Look.Sound("IG_CHARACTER_INFO_TAB")
        ns.GroupsPage.Find(match.number)
    end)

    -- When it was: "Dec 20, 9:35 PM, 29 minutes".
    local function When(row)
        local its = row.entry
        local clock = Dates.Clock(row.at)
        if row.kind ~= "bg" and row.kind ~= "quest" and row.at - row.from >= 60 then
            clock = W.SPAN:format(Dates.Clock(row.from), clock)
        end
        if its.late then clock = W.BEFORE_TIME:format(clock) end
        local words = W.AT_CLOCK:format(Dates.DateShort(its.day), clock)
        if row.kind ~= "bg" or row.on then return words end
        local took = its.result ~= "left" and its.seconds and Totals.Span(its.seconds, true)
            or its.result == "left" and W.AFTER:format(Totals.Span((its.till or its.at) - its.at, true))
        return took and W.AT_CLOCK:format(words, took) or words
    end

    function match.Put(row)
        room:SetShown(row ~= nil)
        if not row then return end
        local its, game, x, room_ = row.entry, row.kind == "bg", Look.SIDE, Look.END - Look.SIDE
        local one = row.kind == "duel" and not row.parts[2]
        local list, three, up, names = Figures(row)
        local top, line = TITLE - up, NAME - up
        local score = game and its.score and its.result ~= "left" and not row.on
        local words = not (game or one) and row.name or row.on and W.ONGOING or W.TITLES[its.result] or W.ENDS[its.result]
            or W.OVER
        match.title.size = (game or one) and Look.GREAT or Look.BIG
        Look.Tone(match.title, (game or one) and TITLES[its.result] or Look.CREAM)
        local long = Look.Say(match.title, words, "LEFT", x, (game or one) and top or top + 3, room_, 15)
        match.score:SetShown(score == true)
        if score then
            Look.Say(match.score, Totals.Score(its.score[1], its.score[2]), "LEFT", x + long + GAP, top + 4)
        end
        local name = game and row.name or Kind(row)
        local map, dots = Place(row)
        if map then
            chart.Put(map, dots, MAP[1], MAP[2], MAP[3], function() return ns.ZoneMap.Tell(row.name, row.kills,
                row.deaths) end)
        else
            chart.Hide()
        end
        match.name:SetShown(name ~= nil)
        local at = x
        if name then at = at + Look.Say(match.name, name, "LEFT", x, line) + 12 end
        Look.Say(match.when, When(row), "LEFT", at, line + (name and 1 or 0), Look.END - at, 9)
        local each = (#list > 6 and #list ~= 9) and 4 or 3     -- nine of them three by three
        local rows = ns.Minimal() and not map
        local foot = match.facts.Put(list, x, rows and line + 24 or (three and FIRST + UP or CELLS) - up,
            { each = each, wide = WIDE / each, high = three and LOW or HIGH, rows = not map })
        match.names, match.number = names, row.number
        match.with:SetShown(names ~= nil)
        match.sign:SetShown(names ~= nil)
        match.over:SetShown(names ~= nil)
        if names then
            local at_ = rows and foot + 22 or NAMES
            local reach = Look.Say(match.with, W.WITH_THEM:format(ns.GroupUp.Names(names, true)), "LEFT", x, at_,
                room_ - SIGN,
                11)
            Look.Say(match.sign, W.OPENS_SIGN, "LEFT", x + reach + 6, at_ - 1)
            match.over.Put(x, at_ - 9, reach + SIGN, 18)
        end
    end
    return match
end

-- The stage for one: in its place, he somewhat lower where he has his arms up; nobody where a map stands in his place.
function HistoryDetail.Stage(row)
    local place = row and (row.kind == "bg" and row.entry.key or KINDS[row.kind] and row.kind
        or row.kind == "duel" and "world") or nil
    if row and row.kind == "world" and chart.Can(ns.WorldPvp.Map(row.entry)) then
        return { place = place, x = 234, y = 370, high = 251, none = true }
    end
    local lost, up = row and row.entry and row.entry.result == "lost", row and select(3, Figures(row)) or 0
    return { place = place, x = 234, y = 370 - up, high = (lost and 267 or 251) - up, top = TITLE - up }
end
