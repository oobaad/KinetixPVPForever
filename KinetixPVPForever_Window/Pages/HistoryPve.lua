local _, ns = ...
if not ns.NAME then return end

-- The History of the tab PVE: every run through a dungeon or raid, day by day, the newest first. The one picked, the newest
-- by itself, stands at the left: how far he came, what it brought, and the rare pieces he got, each of which leads to what
-- he wears in that place. here.pick: its number; here.only and here.with: some of them alone (HistoryRows.lua).

local HistoryPve = {}
ns.HistoryPve = HistoryPve
local W, Look, Style, Totals, Dates, HistoryRows = ns.W, ns.Look, ns.Style, ns.Totals, ns.Dates, ns.HistoryRows
local Dungeons, RunTotals, RunText = ns.Dungeons, ns.RunTotals, ns.RunText

local days, shown                                   -- what is in the list, and the run that stands at the left

------------------------------------------------------------------ what there is to one

-- When it was, with every boss and when it died; and of a run through several parts of one place how far he came in each.
local function Tell(its)
    local lines = { RunText.Name(its), { W.FROM_TILL, W.SPAN:format(Dates.Clock(its.run.at), Dates.Clock(its.at)) } }
    if its.several then
        for _, part in ipairs(its.came) do
            local done = part.cleared and W.IS_CLEARED or W.BOSSES_OF:format(part.dead, Dungeons.Get(part.key).usual)
            lines[#lines + 1] = { Dungeons.Name(part.key), done, tone = part.cleared and Look.GREEN or nil }
        end
    end
    return RunText.TellBosses(its.run, lines)
end
local function TellDay(day)
    local lines = { Dates.DayName(day.day), { W.RUNS, ns.Thousands(#day.rows) } }
    if day.cleared > 0 then lines[3] = { W.CLEARED, ns.Thousands(day.cleared) } end
    lines[#lines + 1] = { W.TIME_INSIDE, Totals.Span(day.spent) }
    if day.gold > 0 then lines[#lines + 1] = { W.GOLD, Look.Gold(day.gold) } end
    if day.wipes > 0 then lines[#lines + 1] = { W.WIPES, ns.Thousands(day.wipes) } end
    return lines
end

------------------------------------------------------------------ at the left

-- What it brought, in this order: the figures as the card after it has them (RunText.lua), with the words behind each.
local ORDER = { "gold", "rep", "deaths", "wipes", "xp", "bosses" }
local WORDS = { gold = { W.SO_GOLD, W.SO_GOLD }, rep = { W.FIGURES.rep, W.FIGURES.rep }, deaths = W.DEATHS_SO,
    wipes = W.SO_WIPES, xp = { W.SO_XP, W.SO_XP }, bosses = { W.SO_BOSSES[2], W.SO_BOSSES[2] } }
local function Facts(its)
    local by, facts = {}, {}
    for _, one in ipairs(RunText.Facts(its)) do by[one.key] = one end
    if by.bosses then by.bosses.figure = W.OUT_OF:format(its.dead, its.of) end
    for _, key in ipairs(ORDER) do
        local one = by[key]
        if one then
            local figure = type(one.figure) == "number" and ns.Thousands(one.figure) or one.figure
            facts[#facts + 1] = { one.best and Look.Signed(figure, Style.GOLD) or figure,
                WORDS[key][one.figure == 1 and 1 or 2], Tip = one.Tell }
        end
    end
    return facts, by.took
end

-- The pieces he got, at the lower right: the last one outermost, and how many more there were.
local SIZE, NEXT, TOP, MOST = 36, 42, 551, 5
local function Drops(left, loot)
    local many = math.min(#loot, MOST)
    local from = Style.LAST - many * NEXT + NEXT - SIZE
    left.room = from - Style.LEFT - 50
    function left.Draw(pen, up)
        for i = 1, many do
            local id, x = loot[i], from + (i - 1) * NEXT
            pen:Item(id, x, TOP - up, SIZE)
            pen:Spot(x, TOP - up, SIZE, SIZE, { Click = function() ns.GearSlots.Open(id) end,
                Tip = function() return { item = id } end })
        end
        if #loot > many then
            pen:Text(W.SOME_MORE:format(#loot - many), "RIGHT", from - 8, TOP + SIZE / 2 - up, Style.LINE, Style.DIM)
        end
    end
end

local function Run(its)
    local facts, took = Facts(its)
    local clock = Dates.Clock(its.at)
    local left = { place = its.key, name = RunText.Name(its), facts = facts, Tip = function() return Tell(its) end,
        link = HistoryRows.With(its.run, its.number, true) }
    if its.key then
        left.Click = function() ns.Go("dungeon", { place = its.key }) end
        left.NameTip = function() return { RunText.Name(its), { W.ITS_PAGE, tone = Look.GRAY } } end
    end
    if took then
        local words = took.best and Look.Signed(W.SO_BEST:format(took.figure), Style.GOLD) or took.figure
        left.sub = W.AT_CLOCK:format(clock, words)
    end
    if its.on then
        left.sub, left.big = clock, W.ONGOING
    elseif its.cleared then
        left.big = Look.Signed(W.CLEARED, Style.WIN)
        local also = {}
        for _, part in ipairs(its.all) do
            if part.key ~= its.key then also[#also + 1] = Dungeons.Name(part.key, true) end
        end
        left.after = also[1] and W.AND_ALSO:format(table.concat(also, ", ")) or nil
    elseif its.of then
        left.big, left.after = W.OUT_OF:format(its.dead, its.of), W.SO_BOSSES[2]
    else
        left.big, left.after = its.killed, W.SO_BOSSES[its.killed == 1 and 1 or 2]
    end
    if its.run.loot and its.run.loot[1] then Drops(left, its.run.loot) end
    return left
end

-- Whether a run is one of those the page was opened for.
local function Fits(here)
    if here.only then return function(its) return its.key == here.only end end
    local group = ns.Teammates.Pve.Known(here.with)
    return function(its) return group ~= nil and ns.Teammates.Pve.In(its.number) == group end
end

function HistoryPve.Left(here)
    days = RunTotals.Days(HistoryRows.Narrowed(here) and Fits(here) or nil)
    shown = days[1] and days[1].rows[1]
    for _, day in ipairs(days) do
        for _, its in ipairs(day.rows) do if its.number == here.pick then shown = its end end
    end
    return shown and Run(shown) or ns.SummaryPve.Left(here)
end

------------------------------------------------------------------ the list

local function Ended(its)
    if its.on then return W.SMALL:format(W.ONGOING) end
    if its.cleared then return Look.Signed(W.IS_CLEARED, Style.WIN) end
    return its.of and W.OUT_OF:format(its.dead, its.of)
        or its.killed > 0 and ns.Thousands(its.killed) .. " {" .. W.SO_BOSSES[its.killed == 1 and 1 or 2] .. "}" or nil
end

function HistoryPve.Right(here)
    local list = {}
    HistoryRows.Words(list, here,
        here.with and ns.GroupUp.Names(here.with, true) or here.only and Dungeons.Name(here.only, true))
    for _, day in ipairs(days) do
        list[#list + 1] = HistoryRows.Day(Dates.DayName(day.day), nil, function() return TellDay(day) end)
        for _, its in ipairs(day.rows) do
            list[#list + 1] = HistoryRows.Row({ place = its.key, name = RunText.Name(its, true), big = Ended(its),
                right = its.gold > 0 and Look.Gold(its.gold) or nil, lit = its == shown,
                Tip = function() return Tell(its) end, Click = function()
                    Look.Sound("IG_CHARACTER_INFO_TAB")
                    here.pick = its.number
                    ns.Redraw()
                end })
        end
    end
    if not days[1] and not HistoryRows.Narrowed(here) then
        list[1] = ns.Rows.Plain({ words = W.SMALL:format(W.NO_RUNS), bare = true })
    end
    return list
end

ns.Pages.Add(HistoryPve, { key = "history", side = "pve", menu = 20 })
