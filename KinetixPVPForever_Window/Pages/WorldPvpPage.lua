local _, ns = ...
if not ns.NAME then return end

-- The page of World PVP (DetailPage.lua): where there is a fight, help in one, and how he does out there. At the right is
-- who of his guild, communities and friends is out there now: who calls for help, who fights and how that goes, who is up
-- for it, and who is in the zone he is in; with the button in the page's first line that calls for help himself
-- (WorldFights.lua). Under that is every place he has fought in since the log began, with his kills and deaths there, and
-- under those his duels, by the class of the other. On the stage he stands with all there ever was; or, of a place or a
-- fight that is clicked on, there is its map, with a dot for each kill and each death, or where the fight is
-- (ZoneMap.lua).

local WorldPvpPage = {}
ns.WorldPvpPage = WorldPvpPage
ns.DetailPage.VIEWS.world = WorldPvpPage
local W, Game, Look, Controls, Totals, PageTotals, Dates, WorldPvp = ns.W, ns.Game, ns.Look, ns.Controls, ns.Totals,
    ns.PageTotals, ns.Dates, ns.WorldPvp
local GroupRows, Queue, Share, WorldFights = ns.GroupRows, ns.Queue, ns.Share, ns.WorldFights

-- On the stage: the middles of the name, of the line under it and of the first line of figures, the same with a map in his
-- place; from line to line, so many to one; the map's left, its top, how wide it is.
local DetailPage = ns.DetailPage
local NAME, LINE, CELLS, HIGH, EACH = DetailPage.NAME, DetailPage.LINE, DetailPage.CELLS, DetailPage.DOWN, DetailPage.EACH
local PLACE, SCORE, UNDER = 402, 440, 484
local MAP = { Look.SIDE, 82, Look.END - Look.SIDE }
local WIDE = Look.END - Look.SIDE
-- At the right: the middle of the first heading, so many rows of who is out there at the most; from there to the heading of
-- the places, from that to their first row; how high a row is, how far a turn of the wheel goes, and the columns' right
-- ends.
local FIRST, MOST, NEXT, BEGINS, ROW, WHEEL = DetailPage.TITLE, 4, DetailPage.NEXT, DetailPage.BEGINS, 24, 72
local ACROSS = Look.RIGHT - Look.LEFT
local PLACES, SCORES, HONOR, LAST = 14, 318, 400, ACROSS - 10
local BLOWS = 1488                                  -- the game's number for that count
-- The duels under the places: half the height of their heading's line; so many classes in a line, how wide and high each is.
local HALF, EACH_LINE, CELL, CLASS = 14, 4, ACROSS / 4, 21

local view, name, line, record, facts, more, chart, over
local page, looks, crews, title, heads, none, pane
local duels, score, fought, help
local rows, places, foes = {}, {}, {}
local its_                                          -- his row of the Summary
local picked, spot                                  -- the place in view on the stage, by its key; or whose fight, by the
                                                    -- name of who leads the group

------------------------------------------------------------------ on the stage

local function Add(list, figure, word, Tell, record_)
    if figure and figure ~= 0 or record_ and record_.won + record_.lost > 0 then
        list[#list + 1] = { figure = figure, record = record_, word = word, Tell = Tell }
    end
end
local function Since() return Dates.Date(Game.DayOf(ns.char.wild.from or Game.Time())) end

-- All there ever was: the kills by the game's own count, then what the log has.
local function DrawAll()
    local all, days, kills, deaths, best, when = PageTotals.InWorld(its_.kills), {}, 0, 0, 0, nil
    for _, its in ipairs(places) do
        kills, deaths = kills + its.since, deaths + its.deaths
        for _, entry in ipairs(its.entries) do
            days[entry.day] = (days[entry.day] or 0) + (entry.kills or 0)
            if days[entry.day] > best then best, when = days[entry.day], entry.day end
        end
    end
    Look.Say(name, W.WORLD, "LEFT", Look.SIDE, NAME)
    record.Put(0, 0, "LEFT", Look.SIDE, LINE)
    Look.Say(line, all > 0 and (all == 1 and W.ONE_KILL or W.KILLS:format(ns.Thousands(all))) or W.NO_KILLS, "LEFT",
        Look.SIDE, LINE)
    local did, else_ = {}, {}
    Add(did, Game.Statistic(BLOWS), W.CAREER.blows, function() return { W.CAREER.blows, W.BY_THE_GAME } end)
    Add(did, PageTotals.PerKill(its_.killHonor, its_.kills - its_.void), W.HONOR_EACH, function()
        return { W.HONOR_EACH, W.HONOR_EACH_TIP }
    end)
    Add(did, best, W.MOST_KILLS, function() return { W.MOST_KILLS, Dates.DayLine(when) } end)
    Add(did, nil, W.KILLED_DIED, function()
        return { W.KILLED_DIED, W.COUNTED_SINCE:format(Since()) }
    end, { won = kills, lost = deaths })
    local helped, chests = ns.char.wild.helped or 0, WorldPvp.Chests()
    Add(else_, helped, W.HELPED, function() return { W.HELPED, W.HELPED_TIP, long = true } end)
    Add(else_, chests > 0 and W.OF:format(chests, WorldPvp.ARENA.many) or nil, W.CHESTS, function()
        return { W.CHESTS, W.CHESTS_TIP, long = true }
    end)
    local put = { each = EACH, wide = WIDE / EACH, high = 0, rows = true }
    local foot = facts.Put(did, Look.SIDE, CELLS, put)
    more.Put(else_, Look.SIDE, ns.Minimal() and foot or CELLS + (did[1] and HIGH or 0), put)
    chart.Hide()
end

-- A place, with all its dots.
local function DrawPlace(its)
    local dots, did = {}, {}
    for _, entry in ipairs(its.entries) do
        if WorldPvp.Map(entry) == its.map then
            for _, dot in ipairs(WorldPvp.Dots(entry)) do dots[#dots + 1] = dot end
        end
    end
    if not chart.Put(its.map, dots, MAP[1], MAP[2], MAP[3], function() return ns.ZoneMap.Tell(its.name, its.kills,
        its.deaths) end)
    then chart.Hide() end
    Look.Say(name, its.name, "LEFT", Look.SIDE, PLACE, WIDE, 18)
    local long = record.Put(its.kills, its.deaths, "LEFT", Look.SIDE, SCORE)
    Look.Say(line, W.KILLED_DIED, "LEFT", Look.SIDE + long + 12, SCORE + 2)
    Add(did, its.honor, W.HONOR, function() return { W.HONOR, W.HEAD_TIPS.honor[2] } end)
    Add(did, PageTotals.PerKill(its.killHonor, its.kills - its.void), W.HONOR_EACH, function()
        return { W.HONOR_EACH, W.HONOR_EACH_TIP }
    end)
    if its.entries[2] then
        Add(did, #its.entries, W.DAYS_THERE, function() return { W.DAYS_THERE, { W.LAST_THERE, Dates.When(its.last) } } end)
    end
    if its.key == "arena" then
        local chests = WorldPvp.Chests()
        Add(did, W.OF:format(chests, WorldPvp.ARENA.many), W.CHESTS, function()
            return { W.CHESTS, W.CHESTS_TIP, long = true }
        end)
    end
    facts.Put(did, Look.SIDE, UNDER, { each = EACH, wide = WIDE / EACH, high = 0 })
    more.Put(ns.EMPTY, Look.SIDE, UNDER, { each = EACH, wide = WIDE / EACH, high = 0 })
end

-- A fight of others, or a call for help: where on the map it is.
local function DrawSpot(its, group)
    chart.Put(its.map, { { x = its.x, y = its.y, spot = true } }, MAP[1], MAP[2], MAP[3], function()
        return { W.AT_SPOT:format(Game.MapName(its.map) or W.WORLD, math.floor(its.x * 100 + 0.5),
            math.floor(its.y * 100 + 0.5)) }
    end)
    Look.Say(name, Game.MapName(its.map) or W.WORLD, "LEFT", Look.SIDE, PLACE, WIDE, 18)
    local long = record.Put(its.kills or 0, its.deaths or 0, "LEFT", Look.SIDE, SCORE)
    long = long > 0 and long + 12 or 0
    Look.Say(line, ns.GroupUp.Names(group.names), "LEFT", Look.SIDE + long, SCORE + (long > 0 and 2 or 0), WIDE - long, 11)
    for _, part in ipairs({ facts, more }) do part.Put(ns.EMPTY, Look.SIDE, UNDER, { each = 1, wide = WIDE, high = 0 }) end
end

------------------------------------------------------------------ the places

local function Pick(key, whose)
    Look.Sound("IG_CHARACTER_INFO_TAB")
    picked, spot = picked ~= key and key or nil, spot ~= whose and whose or nil
    ns.Redraw()
end

local function TellPlace(its)
    if not its then return nil end
    local lines = { its.name }
    if its.kills > 0 then lines[2] = { W.CAREER.kills, ns.Thousands(its.kills), tone = Look.GREEN } end
    if its.deaths > 0 then lines[#lines + 1] = { W.CAREER.deaths, ns.Thousands(its.deaths), tone = Look.RED } end
    if its.honor > 0 then lines[#lines + 1] = { W.HONOR, ns.Thousands(its.honor) } end
    -- The kills are told from the log's first day on, the deaths only since version 1.2.0.
    if its.kills > its.since then lines[#lines + 1] = W.DEATHS_SINCE:format(Since()) end
    if chart.Can(its.map) then
        lines[#lines + 1] = { picked == its.key and W.MAP_OFF_TIP or W.MAP_TIP, tone = Look.GRAY }
    end
    return lines
end

local function Row(i)
    local row = CreateFrame("Button", nil, pane.content)
    Controls.Ground(row)
    row.name, row.honor = Look.Write(row, Look.PLAIN, Look.CREAM), Look.Write(row, Look.PLAIN, Look.CREAM)
    row.last, row.record = Look.Write(row, Look.PLAIN, Look.COLD), Controls.Record(row, Look.PLAIN)
    Look.Tip(row, function() return TellPlace(row.its) end)
    row:RegisterForClicks("LeftButtonUp")
    ns.Script(row, "OnClick", function() if chart.Can(row.its.map) then Pick(row.its.key) end end)
    rows[i] = row
    return row
end

local function DrawPlaces(offset)
    local n, middle = 0, ROW / 2
    for i, its in ipairs(places) do
        local at = (i - 1) * ROW
        if at + ROW > offset and at < offset + pane.high then
            n = n + 1
            local row = rows[n] or Row(n)
            row.its = its
            Look.Place(row, 0, at, ACROSS, ROW)
            row.Ground(ACROSS, ROW, picked == its.key, i % 2 == 1, 0.16)
            Look.Say(row.name, its.name, "LEFT", PLACES, middle, SCORES - PLACES - 80, 11)
            row.record.Put(its.kills, its.deaths, "RIGHT", SCORES, middle)
            row.honor:SetShown(its.honor > 0)
            if its.honor > 0 then Look.Say(row.honor, ns.Thousands(its.honor), "RIGHT", HONOR, middle) end
            Look.Say(row.last, Dates.DateShort(Game.DayOf(its.last)), "RIGHT", LAST, middle)
            row:Show()
        end
    end
    for i = n + 1, #rows do rows[i]:Hide() end
end

------------------------------------------------------------------ the duels

local function Against(i)
    local cell
    cell = Look.Over(page, function()
        local its = cell.its
        return { Share.Who({ class = its.class }), { W.DUELS, Totals.Score(its.won, its.lost) },
            W.COUNTED_SINCE:format(Since()), long = true }
    end)
    cell.name, cell.record = Look.Write(cell, Look.PLAIN, Look.CREAM), Controls.Record(cell, Look.PLAIN)
    foes[i] = cell
    return cell
end

-- How high the duels are, with the room over them; none where there were none.
local function Room()
    local all, by = WorldPvp.Duels()
    local many = 0
    for _ in pairs(by) do many = many + 1 end
    return all.won + all.lost > 0 and NEXT + HALF + math.ceil(many / EACH_LINE) * CLASS or 0
end
-- Won and lost in all, and against each class he has met in one, the most met first; y: the middle of their heading.
local function DrawDuels(y)
    local all, by = WorldPvp.Duels()
    local any, list = all.won + all.lost > 0, {}
    for class, its in pairs(by) do list[#list + 1] = { class = class, won = its.won, lost = its.lost } end
    table.sort(list, function(a, b)
        local one, other = a.won + a.lost, b.won + b.lost
        if one ~= other then return one > other end
        return a.class < b.class
    end)
    duels:SetShown(any)
    fought:SetShown(any)
    local long = any and Look.Say(duels, W.DUELS, "LEFT", Look.LEFT, y) or 0
    score.Put(any and all.won or 0, any and all.lost or 0, "LEFT", Look.LEFT + long + 14, y)
    if any then fought.Put(Look.LEFT, y - HALF, ACROSS, 2 * HALF) end
    for i = 1, math.max(#foes, #list) do
        local its, cell = list[i], foes[i] or Against(i)
        cell:SetShown(its ~= nil)
        if its then
            cell.its = its
            cell.Put(Look.LEFT + (i - 1) % EACH_LINE * CELL, y + HALF + math.floor((i - 1) / EACH_LINE) * CLASS, CELL, CLASS)
            local wide = Look.Say(cell.name, Share.Who({ class = its.class }), "LEFT", 0, CLASS / 2)
            Look.Tone(cell.name, Share.Tone({ class = its.class }))
            cell.record.Put(its.won, its.lost, "LEFT", wide + 8, CLASS / 2)
        end
    end
end

------------------------------------------------------------------ the page

function WorldPvpPage.Make(room, caption)
    page, view = room, caption
    name, line = Look.Write(view, Look.GREAT, { 1, 0.98, 0.94 }), Look.Write(view, Look.LARGE, Look.PALE)
    record, chart = Controls.Record(view, Look.BIG), ns.ZoneMap.New(view)
    facts, more = ns.Stage.Facts(view), ns.Stage.Facts(view)
    over = Look.Over(view, function() return not (picked or spot) and ns.SummaryPvp.Tell(its_) or nil end)
    looks = GroupRows.Looks(page)
    help = Look.Chip(page, function()
        if not WorldFights.Can() then return end
        Look.Sound("IG_MAINMENU_OPTION_CHECKBOX_ON")
        WorldFights.Call()
        ns.Redraw()
    end, WorldFights.TellCall)
    crews = GroupRows.List(page, W.OUT_THERE, W.NOBODY_OUT, function() end, nil, function(group)
        local _, call = WorldFights.Caller(group)
        if call or WorldFights.In(group) then Pick(nil, group.leader) end
    end)
    title, none = Look.Write(page, Look.LARGE, Look.GOLD), Look.Write(page, Look.PLAIN, Look.GRAY)
    heads = {}
    for i, words in ipairs({ W.KILLED_DIED, W.HEADS.honor, W.LAST_THERE }) do
        heads[i] = Look.Write(page, Look.SMALL, Look.COLD)
        heads[i].words = words
    end
    pane = ns.ScrollPane.New(page, Look.LEFT, ACROSS, WHEEL, DrawPlaces)
    duels, score = Look.Write(page, Look.LARGE, Look.GOLD), Controls.Record(page, Look.LARGE)
    fought = Look.Over(page, function() return { W.DUELS, W.BY_THE_GAME } end)
end

-- Whose fight or call is in view, as long as it goes on.
local function Spot(list)
    for _, group in ipairs(spot and list or ns.EMPTY) do
        if group.leader == spot then
            local _, call = WorldFights.Caller(group)
            local fight = WorldFights.In(group)
            local its = call or fight and WorldFights.Of(fight.names[1])
            if its and chart.Can(its.map) then return its, group end
        end
    end
    spot = nil
end

function WorldPvpPage.Draw(its, right)
    its_ = its
    local mine = Queue.Mine()
    GroupRows.Fresh()
    looks.Put(Game.WORLD, right, Look.FIRST - 1, mine)
    local can, heard = WorldFights.Can(), Share.On() or Game.Ask(IsInGuild) == true
    help:SetShown(heard)
    if heard then
        if looks.chip:IsShown() then right = right - looks.chip.wide - 8 end
        help.Put(WorldFights.Called() and W.HELP_DONE or W.HELP, "RIGHT", right, Look.FIRST - 1, { lit = can })
        Look.Dim(help, not can)
    end
    local list = WorldFights.List(mine)
    local foot = crews.Put(list, mine, FIRST, FIRST + BEGINS + MOST * GroupRows.HIGH, { key = Game.WORLD })

    places = PageTotals.Places()
    local y, one = foot + NEXT, nil
    for _, place in ipairs(places) do one = one or place.key == picked and chart.Can(place.map) and place or nil end
    if not one then picked = nil end
    Look.Say(title, W.YOUR_PLACES, "LEFT", Look.LEFT, y)
    none:SetShown(places[1] == nil)
    if not places[1] then Look.Say(none, W.NO_PLACES, "LEFT", Look.LEFT, y + BEGINS + 14) end
    for i, at in ipairs({ SCORES, HONOR, LAST }) do
        heads[i]:SetShown(places[1] ~= nil)
        if places[1] then Look.Say(heads[i], heads[i].words, "RIGHT", Look.LEFT + at, y + 3) end
    end
    pane.high = math.min(#places * ROW, math.floor((Look.FOOT - Room() - y - BEGINS) / ROW) * ROW)
    pane.Put(y + BEGINS, pane.high)
    pane.Set(#places * ROW)
    DrawDuels(y + BEGINS + (places[1] and pane.high or 28) + NEXT)

    local whose, group = Spot(list)
    name.size = (one or whose) and Look.BIG or Look.GREAT
    if one then DrawPlace(one) elseif whose then DrawSpot(whose, group) else DrawAll() end
    over:SetShown(not (one or whose))
    if not (one or whose) then over.Put(Look.SIDE, NAME - 20, WIDE / 2, LINE - NAME + 34) end
end

function WorldPvpPage.Stage()
    if picked or spot then return { place = "world", x = 234, y = 370, high = 251, none = true } end
    return { place = "world", x = 234, y = DetailPage.STAND, high = DetailPage.TALL, top = NAME }
end
function WorldPvpPage.Off() picked, spot = nil, nil end

function WorldPvpPage.Parts()
    return { view = view, name = name, line = line, record = record, facts = facts, more = more, chart = chart, help = help,
        over = over, duels = duels, score = score, fought = fought, foes = foes, looks = looks.chip, crews = crews,
        title = title, heads = heads, none = none, pane = pane, rows = rows, places = places, picked = picked, spot = spot }
end
