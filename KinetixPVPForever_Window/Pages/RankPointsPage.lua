local _, ns = ...
if not ns.NAME then return end

-- His Rank Points, behind the page Ranks: at the left how many he has this season, with a bar for each day as far as the log
-- goes back, and over that of a day the insignia of the rank he reached on it; at the right where they came from.

local RankPointsPage = {}
ns.RankPointsPage = RankPointsPage
local W, Game, Look, Style, Art, Rows = ns.W, ns.Game, ns.Look, ns.Style, ns.Art, ns.Rows
local Totals, PageTotals, Dates = ns.Totals, ns.PageTotals, ns.Dates

-- The figure's middle and that of the word behind it; the bars' foot, how high the highest is, from one day to the next at
-- the most, and how much of that a bar takes; so many days at the most; the middles of the days and of the month.
local TOTAL, WORD, BASE, HIGH, STEP, THICK, MOST = 153, 165.4, 500, 250, 38, 30 / 38, 57
local WIDE, DAY, MONTH, APART = 456, 516.5, 542.5, 22
local SIGN, OVER = 36, 44                           -- a rank's insignia over its bar
local COLORS = { Style.Color("7c2a16"), Style.Color("e08a35") }

local climb                                         -- all that gave some, the oldest first (PageTotals.Climb)

-- What gave them: a battleground's key, "quest", or "other"; and the order they are told in.
local ORDER = { "quest", "other" }
for i, key in ipairs(Game.FIELDS) do table.insert(ORDER, i, key) end
local function From(entry)
    local key = entry.key or ""
    return Game.IsField(key) and Game.Field(key) or key:match("^quest") or "other"
end
local function Called(key) return Game.FieldName(key) or key == "quest" and W.QUESTS or W.OTHER end

------------------------------------------------------------------ day by day

-- From the first day there were some to today, the last of them where they are too many: { day, points, rank, by: how many
-- from each, number: the last one's in the log } each. And how many the best of them has.
local function Days()
    local by, days, most = {}, {}, 1
    local last = Game.DayOf(Game.Time())
    local from = last
    for _, its in ipairs(climb) do
        local at = its.entry.day or Game.DayOf(its.at)
        local day = by[at] or { points = 0, by = {} }
        local key = From(its.entry)
        by[at], from = day, math.min(from, at)
        day.points, day.by[key] = day.points + its.points, (day.by[key] or 0) + its.points
        day.rank, day.number = its.rank or day.rank, its.number or day.number
    end
    for at = math.max(from, last - MOST + 1), last do
        local day = by[at] or { points = 0, by = {} }
        day.day, days[#days + 1], most = at, day, math.max(most, day.points)
    end
    return days, most
end

local function Tell(day)
    local lines = { Dates.DayName(day.day), { W.POINTS, ns.Thousands(day.points) } }
    for _, key in ipairs(ORDER) do
        if day.by[key] and day.by[key] < day.points then lines[#lines + 1] = { Called(key), ns.Thousands(day.by[key]) } end
    end
    if day.rank then lines[#lines + 1] = { W.RANK_UP, W.RANK_TITLE:format(day.rank, Game.RankName(day.rank)) } end
    if day.number then lines[#lines + 1] = { W.SHOW_IT, tone = Look.GRAY } end
    return lines
end

local function Bars(pen)
    local days, most = Days()
    local step = math.min(STEP, WIDE / #days)
    local each, free, last = math.ceil(APART / step), -math.huge, -math.huge
    pen:Flat(Style.LEFT, BASE, WIDE, 1, Style.BRONZE, 1)
    for i, day in ipairs(days) do
        local x, high = Style.LEFT + (i - 1) * step, day.points / most * HIGH
        local middle = x + step * THICK / 2
        local name, number = Dates.Date(day.day):match("^(%S+) (%d+)$")
        if high > 0 then
            high = math.max(2, high)
            pen:Fade(x, BASE - high, step * THICK, high, "VERTICAL", COLORS[1], 1, 1, COLORS[2])
        end
        if (i - 1) % each == 0 then pen:Text(number, "CENTER", middle, DAY, Style.SMALL, Style.DIM) end
        if (i == 1 or number == "1") and x > free then
            free = x + pen:Text(name, "LEFT", x, MONTH, Style.SMALL, Style.DIM) + 8
        end
        if day.rank and middle - last > SIGN then
            pen:Piece(Art.Emblem(day.rank), middle - SIGN / 2, BASE - high - OVER, SIGN, SIGN)
            pen:Badge(day.rank, middle + 16, BASE - high - 12, 18)
            last = middle
        end
        if day.points > 0 then
            pen:Spot(x - 1, BASE - HIGH - 20, step, HIGH + 44, { Tip = function() return Tell(day) end,
                Click = day.number and function() ns.Go("history", { pick = day.number }) end or nil })
        end
    end
end

function RankPointsPage.Left()
    climb = PageTotals.Climb()
    local now = Game.Rank()
    return { none = true, dim = 0.45, falls = 300, Draw = function(pen)
        if now and now.total then
            local long = pen:Text(now.total, "LEFT", Style.LEFT - 2, TOTAL, Style.GREAT, Style.GOLD)
            pen:Text(W.POINTS, "LEFT", Style.LEFT + long + 14, WORD, Style.NAME, Style.DIM)
        end
        if climb[1] then Bars(pen) end
    end }
end

------------------------------------------------------------------ where they came from

function RankPointsPage.Right()
    local list, sum = { Rows.Heading({ words = W.CAME_FROM, columns = { { Style.WIDE - Style.INSET, W.POINTS } } }) }, {}
    for _, its in ipairs(climb) do
        local key = From(its.entry)
        sum[key] = (sum[key] or 0) + its.points
    end
    local function Add(key, figure, big)
        list[#list + 1] = Rows.Place({ place = key, name = Totals.Short(Called(key), key), right = figure,
            size = big, gap = 8, Click = key ~= "other" and function() ns.OpenPlace(key) end or nil })
    end
    for _, key in ipairs(ORDER) do
        if sum[key] then Add(key, sum[key]) end
    end
    if not sum[Game.POINTLESS] then Add(Game.POINTLESS, W.SMALL:format(W.GIVES_NONE)) end
    local now = Game.Rank()
    local before = now and now.total and (climb[1] and climb[1].total - climb[1].points or now.total) or 0
    if before > 0 then
        list[#list + 1] = Rows.Plain({ words = W.BEFORE_ADDON, figure = before, tone = Style.DIM, gap = 14 })
    end
    return list
end

ns.Pages.Add(RankPointsPage, { key = "climb", side = "pvp", under = "ranks" })
