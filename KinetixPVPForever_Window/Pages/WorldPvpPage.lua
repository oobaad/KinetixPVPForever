local _, ns = ...
if not ns.NAME then return end

-- World PVP's own page: at the left the world with the kills and deaths out there, the honor of that, his fights in the
-- History, and the button that calls for help; at the right who fights out there now or is up for it, the places he has
-- fought at, and his duels, against each class. A click on a place, or on a fight, shows it on its map at the left
-- (ZoneMap.lua), another click all of it again. here.pick: the key of the place; here.whose: whose fight.

local WorldPvpPage = {}
ns.WorldPvpPage = WorldPvpPage
local W, Game, Look, Style, Art, Totals, Dates, Rows = ns.W, ns.Game, ns.Look, ns.Style, ns.Art, ns.Totals, ns.Dates, ns.Rows
local PageTotals, WorldPvp, WorldFights, GroupRows, Share = ns.PageTotals, ns.WorldPvp, ns.WorldFights, ns.GroupRows,
    ns.Share

local BLOWS = 1488                                  -- the game's number for the killing blows out there
local END = Style.WIDE - Style.INSET
local MAP = { 40, 88, 480, 262 }                    -- the map: its left, its top, how wide, and its top in the minimal view

local view, chart, shown                            -- shown: the map there is now: { map, dots, Tip }

-- The day since which deaths and the like are counted.
local function Since() return Dates.Date(Game.DayOf(ns.char.wild.from or Game.Time())) end
local function Fact(list, figure, word, Tip) list[#list + 1] = figure and { figure, word, Tip = Tip } or nil end

------------------------------------------------------------------ at the left

-- All of the world: what World PVP came to.
local function All()
    local its
    for _, one in ipairs(select(2, PageTotals.Summary())) do its = one.key == Game.WORLD and one or its end
    local all, kills, deaths, days, best, when = PageTotals.InWorld(its.kills), 0, 0, {}, 0, nil
    for _, place in ipairs(PageTotals.Places()) do
        kills, deaths = kills + place.since, deaths + place.deaths
        for _, entry in ipairs(place.entries) do
            days[entry.day] = (days[entry.day] or 0) + (entry.kills or 0)
            if days[entry.day] > best then best, when = days[entry.day], entry.day end
        end
    end
    local facts = {}
    local function Tell()
        local lines = { W.WORLD, { W.CAREER.kills, ns.Thousands(all) } }
        local function Add(words, figure) lines[#lines + 1] = figure and { words, figure } or nil end
        local function Count(words, many) Add(words, (many or 0) > 0 and ns.Thousands(many)) end
        Count(W.CAREER.blows, Game.Statistic(BLOWS))
        Add(W.HONOR_EACH, PageTotals.PerKill(its.killHonor, its.kills - its.void))
        Count(W.HELPED, ns.char.wild.helped)
        local chests = WorldPvp.Chests()
        Add(W.CHESTS, chests > 0 and W.OF:format(chests, WorldPvp.ARENA.many))
        return lines
    end
    Fact(facts, its.honor > 0 and its.honor, W.FIGURES.honor, Tell)
    Fact(facts, best > 0 and best, W.IN_A_DAY, function() return { W.MOST_KILLS, Dates.DayLine(when) } end)
    local left = { name = W.WORLD, facts = facts }
    if kills + deaths > 0 then
        left.big, left.after = Style.Record(kills, deaths), W.SO_FOUGHT
        left.Tip = function()
            local lines = Tell()
            table.insert(lines, 2, W.COUNTED_SINCE:format(Since()))
            table.insert(lines, 2, { W.KILLS_DEATHS, Totals.Score(kills, deaths) })
            return lines
        end
    elseif all > 0 then
        left.big, left.after, left.Tip = all, W.KILLS_SO[all == 1 and 1 or 2], Tell
    end
    if PageTotals.Places()[1] then
        left.link = { W.YOUR_FIGHTS, function() ns.Go("history", { only = Game.WORLD }) end }
    end
    return left
end

-- One place, with all its dots; its: what PageTotals.Places has of it.
local function AtPlace(its)
    local dots, facts = {}, {}
    for _, entry in ipairs(its.entries) do
        if WorldPvp.Map(entry) == its.map then
            for _, dot in ipairs(WorldPvp.Dots(entry)) do dots[#dots + 1] = dot end
        end
    end
    shown = { map = its.map, dots = dots, Tip = function() return ns.ZoneMap.Tell(its.name, its.kills, its.deaths) end }
    Fact(facts, its.honor > 0 and its.honor, W.FIGURES.honor, function()
        local each = PageTotals.PerKill(its.killHonor, its.kills - its.void)
        return { W.HONOR, each and { W.HONOR_EACH, each } or nil }
    end)
    Fact(facts, #its.entries, W.SO_DAYS[#its.entries == 1 and 1 or 2], function()
        return { W.DAYS_THERE, { W.LAST_THERE, Dates.When(its.last) } }
    end)
    if its.key == "arena" then
        Fact(facts, W.OF:format(WorldPvp.Chests(), WorldPvp.ARENA.many), W.SO_CHESTS, function()
            return { W.CHESTS, W.CHESTS_TIP, long = true }
        end)
    end
    return { name = its.name, big = Style.Record(its.kills, its.deaths), after = W.SO_FOUGHT, facts = facts }
end

-- A fight of others, or a call for help: its: where that is; group: whose.
local function AtSpot(its, group)
    local zone = Game.MapName(its.map) or W.WORLD
    shown = { map = its.map, dots = { { x = its.x, y = its.y, spot = true } }, Tip = function()
        return { W.AT_SPOT:format(zone, math.floor(its.x * 100 + 0.5), math.floor(its.y * 100 + 0.5)) }
    end }
    local some = (its.kills or 0) + (its.deaths or 0) > 0
    return { name = zone, big = some and Style.Record(its.kills, its.deaths) or nil, after = W.SO_FOUGHT,
        line = ns.GroupText.Colored(ns.GroupUp.Names(group.names), GroupRows.Its(group.leader)) }
end

-- Whose fight or call is picked, as long as it goes on.
local function Spot(here)
    if not here.whose then return nil end
    for _, group in ipairs(WorldFights.List(ns.Queue.Mine())) do
        if group.leader == here.whose then
            local _, call = WorldFights.Caller(group)
            local fight = WorldFights.In(group)
            local its = call or fight and WorldFights.Of(fight.names[1])
            if its and ns.ZoneMap.Has(its.map) then return its, group end
        end
    end
    here.whose = nil
end

function WorldPvpPage.Make(window)
    view = Look.Room(window, 12)
    chart = ns.ZoneMap.New(view)
end

function WorldPvpPage.Left(here)
    shown = nil
    GroupRows.Fresh()
    local left
    for _, place in ipairs(here.pick and PageTotals.Places() or ns.EMPTY) do
        if place.key == here.pick and ns.ZoneMap.Has(place.map) then left = AtPlace(place) end
    end
    if not left then
        here.pick = nil
        local its, group = Spot(here)
        left = its and AtSpot(its, group) or All()
    end
    left.place = Game.WORLD
    if Share.On() or Game.Ask(IsInGuild) == true then
        left.button = { WorldFights.Called() and W.HELP_DONE or W.HELP, function()
            if not WorldFights.Can() then return end
            Look.Sound("IG_MAINMENU_OPTION_CHECKBOX_ON")
            WorldFights.Call()
            ns.Redraw()
        end, WorldFights.TellCall, dim = not WorldFights.Can() }
    end
    return left
end

function WorldPvpPage.Draw()
    local high = shown and chart.Put(shown.map, shown.dots, MAP[1], ns.Minimal() and MAP[4] or MAP[2], MAP[3], shown.Tip)
    if not high then chart.Hide() end
end
function WorldPvpPage.Show(on) view:SetShown(on) end
-- The map, for the tests.
function WorldPvpPage.Parts() return { chart = chart } end

------------------------------------------------------------------ at the right

-- One of them picked, or none any more.
local function Pick(here, key, whose)
    return function()
        Look.Sound("IG_CHARACTER_INFO_TAB")
        here.pick, here.whose = here.pick ~= key and key or nil, here.whose ~= whose and whose or nil
        ns.Redraw()
    end
end

-- Who is out there: those who fight or call for help, with how it goes, those up for it, and who else is near.
local HEADS = { W.FIGHTING, W.UP_NOW, W.NEAR_YOU }
local function Others(list, here)
    local mine, was = ns.Queue.Mine(), nil
    for _, group in ipairs(WorldFights.List(mine)) do
        local _, call = WorldFights.Caller(group)
        local fight = WorldFights.In(group)
        local part = (call or fight) and 1 or group.state == "online" and 3 or 2
        if part ~= was then list[#list + 1], was = Rows.Heading({ words = HEADS[part] }), part end
        local row = GroupRows.Row(group, mine, Game.WORLD)
        local its = call or fight and WorldFights.Of(fight.names[1])
        if part == 1 then
            row.high, row.gap = 54, 6
            if fight and fight.kills + fight.deaths > 0 then row.big = Style.Record(fight.kills, fight.deaths) end
            if its and ns.ZoneMap.Has(its.map) then
                local Tell = row.Tip
                row.Click, row.lit = Pick(here, nil, group.leader), here.whose == group.leader
                row.Tip = function()
                    local lines = Tell()
                    lines[#lines + 1] = row.lit and W.MAP_OFF_TIP or W.SPOT_TIP
                    return lines
                end
            end
        end
        list[#list + 1] = row
    end
end

local function TellPlace(its, can, lit)
    local lines = ns.ZoneMap.Tell(its.name, its.kills, its.deaths)
    if its.honor > 0 then lines[#lines + 1] = { W.HONOR, ns.Thousands(its.honor) } end
    lines[#lines + 1] = { W.LAST_THERE, Dates.When(its.last) }
    -- The kills are told from the log's first day on, the deaths only since version 1.2.0.
    if its.kills > its.since then lines[#lines + 1] = W.DEATHS_SINCE:format(Since()) end
    if can then lines[#lines + 1] = lit and W.MAP_OFF_TIP or W.MAP_TIP end
    return lines
end
local function Places(list, here)
    local places = PageTotals.Places()
    list[#list + 1] = Rows.Heading({ words = W.FOUGHT, gap = 16,
        columns = { places[1] and { END, W.FIGURES.honor } or nil } })
    if not places[1] then list[#list + 1] = Rows.Plain({ words = W.SMALL:format(W.NO_PLACES), bare = true }) end
    for _, its in ipairs(places) do
        local can, lit = ns.ZoneMap.Has(its.map), here.pick == its.key
        list[#list + 1] = Rows.Plain({ words = its.name, big = Style.Record(its.kills, its.deaths), high = 42, lit = lit,
            figure = its.honor > 0 and its.honor or nil, Click = can and Pick(here, its.key) or nil,
            Tip = function() return TellPlace(its, can, lit) end })
    end
end

-- Won and lost in all, and under that against each class he has met in one, the most met first.
local FACE, STEP, FOES = 42, 57, 8                  -- how large a class is, from one to the next, and so many side by side
local function Duels(list)
    local all, by = WorldPvp.Duels()
    if all.won + all.lost == 0 then return end
    list[#list + 1] = Rows.Heading({ words = W.DUELS, gap = 16, right = Style.Record(all.won, all.lost), size = Style.NAME,
        Tip = function() return { W.DUELS, W.BY_THE_GAME } end })
    local foes = {}
    for class, its in pairs(by) do foes[#foes + 1] = { class = class, won = its.won, lost = its.lost } end
    table.sort(foes, function(a, b)
        local one, other = a.won + a.lost, b.won + b.lost
        if one ~= other then return one > other end
        return a.class < b.class
    end)
    local step = #foes > FOES and (Style.WIDE - 8 - FACE) / (#foes - 1) or STEP
    if foes[1] then
        list[#list + 1] = { high = 58, bare = true, Draw = function(pen)
            for i, its in ipairs(foes) do
                local x, share = 4 + (i - 1) * step, its.won / (its.won + its.lost)
                pen:Piece(Art.ClassSign(its.class), x, 0, FACE, FACE)
                pen:Flat(x, 50, FACE, 5, Style.LOSS)
                if share > 0 then pen:Flat(x, 50, FACE * share, 5, Style.WIN, 1, 1) end
                pen:Spot(x - 5, -4, FACE + 10, 62, { Tip = function()
                    return { Share.Who({ class = its.class }), { W.DUELS, Totals.Score(its.won, its.lost) },
                        W.COUNTED_SINCE:format(Since()) }
                end })
            end
        end }
    end
end

function WorldPvpPage.Right(here)
    local list = {}
    Others(list, here)
    Places(list, here)
    Duels(list)
    return list
end

ns.Pages.Add(WorldPvpPage, { key = "world", side = "pvp", under = "summary" })
