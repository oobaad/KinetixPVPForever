local _, ns = ...

-- The page Career. At its top the Rank Points of the season, and the climb to them: a bar for each game and quest that gave
-- some, as far as the log goes back, from the rank he had then up to the next one he can reach, whose insignia stands at
-- the end; a line for each rank between, and its insignia where it was reached. Under that all he ever did, by the game's
-- own count, which goes on whether or not this log does: a column for all battlegrounds and one for each he has been in, a
-- row for the games won and lost, for what share of them was won and for everything the game counts there, in one game on
-- average or in all, as is picked; the damage and the healing, which the game does not count, are those of the log. In all,
-- the kills out in the world and the duels stand under them. On the stage he is ready to fight, and at his feet is the most
-- there ever was in one game, and won in a row; a click on that opens that game in the history.

local Career = {}
ns.Career = Career
local W, Game, Look, Art, Totals = ns.W, ns.Game, ns.Look, ns.Art, ns.Totals

local WIDE = Look.RIGHT - Look.LEFT
-- The climb: the middles of its figure and of the word beside it; the highest a bar may reach, and lower where an insignia
-- would stand on those; the bars' foot; so many at the most, and so wide at the most; how high a rank's insignia is over its
-- bar, how large, and how far its light reaches; how far they are apart at the least; the middle of the days' line; how far
-- beside an insignia its number is, and how wide that may be; and at the right end the room for the next rank's insignia:
-- beside that the number of another stands at the left.
local TOTAL, WORD, TOP, LOWER, BASE, MOST, THICK = 92, 98, 134, 162, 248, 126, 12
local ABOVE, SIGN, LIGHT, APART, DAYS, NUMBER, DIGITS, GOAL = 26, 32, 24, 52, 12, 19, 15, 48
local FOOT, HEAD = { 0.45, 0.10, 0.07 }, { 1, 0.60, 0.22 }
-- The table: the middle of its heads under the climb, and under the figure alone; the first row so far under that; a row,
-- and the lowest it may be; the room at its two ends; how far apart two columns are, and the room for the names.
local HEADS, NEAR, UNDER, ROW, LOW, PAD, ACROSS, NAMES = 296, 142, 18, 26, 20, 8, 104, 170
local BEST, CELLS, LINE, EACH = 428, 466, 62, 148   -- the middle of what is over the most, the first line of that, the next
local ORDER = { "kills", "blows", "deaths", "damage", "healing", "flags", "returned", "bases", "held", "towers", "guarded" }
-- The game's numbers for these counts (its statistics), for each battleground.
local COUNTS = {
    ["bg:489"] = { played = 52, won = 105, kills = 1115, blows = 1497, deaths = 56, flags = 395, returned = 586 },
    ["bg:529"] = { played = 55, won = 51, kills = 1114, blows = 1496, deaths = 59, bases = 64348, held = 64349 },
    ["bg:30"] = { played = 53, won = 49, kills = 1113, blows = 1495, deaths = 57, towers = 394, guarded = 393 },
    ["bg:2997"] = { played = 64179, won = 64176, kills = 64180, blows = 64181, deaths = 64182, flags = 64352,
        bases = 64350, held = 64351 },
}
local WORLD_KILLS, WORLD_BLOWS, DUELS_WON, DUELS_LOST = 381, 1488, 319, 320
local EVERYWHERE = { kills = true, blows = true, deaths = true, damage = true, healing = true }
local LOGGED = { damage = true, healing = true }
local page, climb, total, word, nothing, views, pane, best, facts
local each = true                                   -- in one game on average, not in all
local bars, marks, days, heads, rows = {}, {}, {}, {}, {}
local steps, goal = {}, nil                         -- the lines at the ranks; the next one's insignia
local columns, lines = {}, {}                       -- what the table shows: all together, then each battleground; its rows

-- The kills in all battlegrounds together, and those out in the world.
function Career.Kills()
    local sum = 0
    for _, its in pairs(COUNTS) do sum = sum + (Game.Statistic(its.kills) or 0) end
    return sum, Game.Statistic(WORLD_KILLS) or 0
end

-- The kills there ever were in one of them; nil where the game does not tell.
function Career.KillsIn(key) return COUNTS[key] and Game.Statistic(COUNTS[key].kills) end

-- How many games of a battleground were ever won, and played; nil for none.
function Career.Games(key)
    local its = COUNTS[key]
    local played = its and Game.Statistic(its.played) or 0
    if played > 0 then return Game.Statistic(its.won) or 0, played end
end

------------------------------------------------------------------ the climb

local function Name(entry) return entry.key and ns.char.names[entry.key] or W.UNKNOWN end

-- A bar: what gave them and when, how many, and how many there were with those; of several in one bar their days. And the
-- rank they were enough for.
local function TellBar(its)
    if not its then return nil end
    local entry, one = its.last.entry, its.first == its.last
    local told = one and { Name(entry), { (W.RESULTS[entry.result] or "%s"):format(entry.score
        and Totals.Score(entry.score[1], entry.score[2]) or ""):gsub("^ *(.-) *$", "%1"),
        W.AT_CLOCK:format(Totals.DayShort(its.day), Totals.Clock(its.last.at)) } }
        or { its.from == its.day and Totals.DayShort(its.day)
            or W.SPAN:format(Totals.DayShort(its.from), Totals.DayShort(its.day)) }
    told[#told + 1] = { W.POINTS, W.GAINED:format(ns.Thousands(its.points)) }
    told[#told + 1] = { W.IN_ALL, ns.Thousands(its.last.total) }
    if its.rank then told[#told + 1] = { W.RANK_UP, W.RANK_TITLE:format(its.rank, Game.RankName(its.rank)) } end
    if its.last.number then told[#told + 1] = { W.SHOW_IT, tone = Look.GRAY } end
    return told
end

local function Bar(i)
    local bar = CreateFrame("Button", nil, climb)
    bar.art = Look.Shade(bar, "ARTWORK", 0, "VERTICAL", FOOT, 0.55, HEAD, 0.95)
    bar.light = Look.Flat(bar, "ARTWORK", 1, Look.WHITE, 0.35)
    bar.light:Hide()
    function bar.Light(on) bar.light:SetShown(on) end
    Look.Tip(bar, function() return TellBar(bar.its) end)
    bar:RegisterForClicks("LeftButtonUp")
    ns.Script(bar, "OnClick", function() if bar.its.last.number then ns.Open(bar.its.last.number) end end)
    bars[i] = bar
    return bar
end

local function Mark(i)
    local mark = { glow = Look.Glow(climb, "OVERLAY", 0, Art.Side().shine, 0.5),
        stem = Look.Flat(climb, "OVERLAY", 1, Look.GOLD, 0.9), sign = Look.Picture(climb, nil, "OVERLAY", 2),
        number = Look.Write(climb, Look.SMALL, Look.GOLD) }
    marks[i] = mark
    return mark
end

-- The gains as bars: one each, or as many together as leave none more than there is room for; with the day of the last, and
-- the highest rank reached with them.
local function Bars(gains)
    local together, list = math.ceil(#gains / MOST), {}
    for i, its in ipairs(gains) do
        local at = math.floor((i - 1) / together) + 1
        local bar = list[at] or { first = its, points = 0, from = its.entry.day or Game.DayOf(its.at) }
        list[at], bar.last = bar, its
        bar.day, bar.points, bar.rank = its.entry.day or Game.DayOf(its.at), bar.points + its.points, its.rank or bar.rank
    end
    return list
end

-- What the climb stands on, the Rank Points of the rank he had before the first bar; how many it is from there to its top,
-- which are those of the next rank, or, with the highest, those he has; and that next rank, by its number.
local function Scale(first, sum)
    local his, low = Game.Rank().rank, 0
    for rank = 1, his do
        local points = Game.RankTotal(rank)
        if points and points <= first.total - first.points then low = points end
    end
    local aim = his < Game.LAST and Game.RankTotal(his + 1)
    return low, math.max(1, (aim or sum) - low), aim and his + 1 or nil
end

-- A line at each rank from the one the climb stands on up to the next, and that one's insignia at the end of its own, its
-- number under it as on the page Ranks.
local function Steps(Y, low, full, aim, sum)
    local many = 0
    for rank = 1, Game.LAST do
        local points = Game.RankTotal(rank)
        if points and points > low and points <= low + full then
            many = many + 1
            steps[many] = steps[many] or Look.Flat(climb, "ARTWORK", 3, Look.WHITE, 0.14)
            Look.Place(steps[many], Look.LEFT, Y(points) - 0.5, rank == aim and WIDE - SIGN - 4 or WIDE - GOAL, 1)
            steps[many]:Show()
        end
    end
    for i = many + 1, #steps do steps[i]:Hide() end
    for _, piece in ipairs({ goal.sign, goal.number, goal.over }) do piece:SetShown(aim ~= nil) end
    goal.rank, goal.left = aim, aim and Game.RankTotal(aim) - sum
    if not aim then return end
    local x, y = Look.RIGHT - SIGN / 2, Y(low + full)
    Look.Cut(goal.sign, Art.Emblem(aim))
    Look.Around(goal.sign, x, y, SIGN / 2)
    Look.Say(goal.number, tostring(aim), "CENTER", x, y + SIGN / 2 + 8)
    goal.over.Put(x - SIGN / 2, y - SIGN / 2, SIGN, SIGN + 16)
end

-- Whether there is any.
local function Climb(sum)
    local list = Bars(Totals.Climb())
    climb:SetShown(list[1] ~= nil)
    if not list[1] then return false end
    local across = math.min(THICK, (WIDE - GOAL) / #list)
    local low, full, aim = Scale(list[1].first, sum)
    local top = TOP
    local function Y(points) return BASE - (BASE - top) * math.max(0, points - low) / full end
    -- The insignia, from the last on: one too close before another is left out. Where one would stand on the figure over the
    -- climb, all of it is lower.
    local shown, before = {}, math.huge
    for i = #list, 1, -1 do
        local x = (i - 0.5) * across
        if list[i].rank and before - x >= APART then
            local last = x + NUMBER + DIGITS > WIDE - SIGN
            shown[#shown + 1], before = { i = i, x = x, rank = list[i].rank, last = last }, last and x - DIGITS - 3 or x
        end
    end
    local room = total.long + 40
    for _, mark in ipairs(shown) do
        if mark.x - LIGHT < room and Y(list[mark.i].last.total) - ABOVE - LIGHT < TOTAL + Look.GREAT / 2 then top = LOWER end
    end
    local high = BASE - top
    for i = 1, math.max(#list, #bars) do
        local bar, its = bars[i] or Bar(i), list[i]
        bar:SetShown(its ~= nil)
        bar.its = its
        if its then
            local tall = math.max(1, BASE - Y(its.last.total))
            Look.Place(bar, Look.LEFT + (i - 1) * across, top, across, high)
            for _, piece in ipairs({ bar.art, bar.light }) do
                Look.Place(piece, 0, high - tall, across > 2 and across - 1 or across, tall)
            end
        end
    end
    for i = 1, math.max(#shown, #marks) do
        local mark, its = marks[i] or Mark(i), shown[i]
        for _, piece in pairs(mark) do piece:SetShown(its ~= nil) end
        if its then
            local x, y = Look.LEFT + its.x, Y(list[its.i].last.total)
            Look.Place(mark.stem, x - 0.75, y - 10, 1.5, 10)
            Look.Around(mark.glow, x, y - ABOVE, LIGHT)
            Look.Cut(mark.sign, Art.Emblem(its.rank))
            Look.Around(mark.sign, x, y - ABOVE, SIGN / 2)
            local side, beside = its.last and "RIGHT" or "LEFT", its.last and -NUMBER or NUMBER
            Look.Say(mark.number, tostring(its.rank), side, x + beside, y - 17)
        end
    end
    Steps(Y, low, full, aim, sum)
    -- Where a day begins, a line, and its date under the bars, the month with the first and where another one begins; one
    -- with no room for its date is left out.
    local many, free, month = 0, -math.huge, nil
    for i, its in ipairs(list) do
        local x = (i - 1) * across
        if (i == 1 or its.day ~= list[i - 1].day) and x >= free then
            many = many + 1
            local day = days[many] or { line = Look.Flat(climb, "BACKGROUND", 0, Look.WHITE, 0.10),
                date = Look.Write(climb, Look.SMALL, Look.COLD) }
            local words = Totals.DateShort(its.day)
            local name = words:match("^%S+")
            days[many] = day
            Look.Place(day.line, Look.LEFT + x, top - 6, 1, high + 24)
            day.line:Show()
            free = x + 4 + Look.Say(day.date, name == month and words:match("%d+$") or words, "LEFT", Look.LEFT + x + 4,
                BASE + DAYS) + 6
            month = name
        end
    end
    for i = many + 1, #days do
        days[i].line:Hide()
        days[i].date:Hide()
    end
    return true
end

------------------------------------------------------------------ what the table shows

-- So many in so many games: "18.1" in one, a whole figure from a hundred on, "0.02" where it is that few; nil for next to
-- none.
local function Each(many, games)
    local one = many / games
    if one < 0.005 then return nil end
    return one >= 100 and ns.Thousands(math.floor(one + 0.5)) or (one < 0.095 and "%.2f" or "%.1f"):format(one)
end
local function Share(its) return W.SHARE:format(math.floor(its.won / (its.won + its.lost) * 100 + 0.5)) end

-- A battleground's column: the games won and lost, and of each count how much there was (sum, nil for none), in how many
-- games (games), those with none of it too: the game's own, where it is that which tells the games; or the log's, where the
-- game has none of it, or less.
local function Column(its)
    local won, lost = ns.Summary.Games(its)
    local column = { key = its.key, name = its.name, short = its.short, won = won, lost = lost, sum = {}, games = {} }
    local did, of = Totals.Each(its.key)
    local _, played = Career.Games(its.key)
    local counts = played == won + lost and COUNTS[its.key] or ns.EMPTY
    for _, key in ipairs(ORDER) do
        local figure, known = counts[key] and Game.Statistic(counts[key]) or 0, did[key] and did[key] * of[key] or 0
        local own = counts[key] ~= nil and figure >= known
        column.sum[key] = math.max(figure, known) > 0 and math.max(figure, known) or nil
        column.games[key] = own and won + lost or not own and of[key] or nil
    end
    return column
end

-- What he does in one game of a battleground on average, just as its column has it: the words for each count, nil for next
-- to none, and by how many games that is.
function Career.Average(key)
    for _, its in ipairs((Totals.Summary())) do
        if its.key == key then
            local column, words = Column(its), {}
            for what, sum in pairs(column.sum) do words[what] = Each(sum, column.games[what]) end
            return words, column.games
        end
    end
    return ns.EMPTY, ns.EMPTY
end

-- The columns, and the rows there is anything in.
local function Read()
    local all = { name = W.ALL_FIELDS, short = W.ALL, won = 0, lost = 0, sum = {}, games = {} }
    columns, lines = {}, {}
    for _, its in ipairs((Totals.Summary())) do
        local column = Column(its)
        if column.won + column.lost > 0 then
            columns[#columns + 1] = column
            all.won, all.lost = all.won + column.won, all.lost + column.lost
            for key in pairs(EVERYWHERE) do
                if column.sum[key] then all.sum[key] = (all.sum[key] or 0) + column.sum[key] end
                all.games[key] = (all.games[key] or 0) + (column.games[key] or 0)
            end
        end
    end
    if columns[2] then table.insert(columns, 1, all) end
    if columns[1] then lines[1], lines[2] = { key = "record" }, { key = "share" } end
    for _, key in ipairs(ORDER) do
        local some = false
        for _, column in ipairs(columns) do
            some = some or column.sum[key] ~= nil and (not each or Each(column.sum[key], column.games[key]) ~= nil)
        end
        if some then lines[#lines + 1] = { key = key } end
    end
    if each and columns[1] then return end
    local kills, duels = Game.Statistic(WORLD_KILLS) or 0, Game.Statistic(DUELS_WON) or 0
    local lost = Game.Statistic(DUELS_LOST) or 0
    if kills > 0 then lines[#lines + 1] = { key = "world", figure = kills } end
    if duels + lost > 0 then lines[#lines + 1] = { key = "duels", won = duels, lost = lost } end
end

------------------------------------------------------------------ the table, under the pointer

local function TellHead(column)
    if not column then return nil end
    return { column.name, { W.CAREER.played, ns.Thousands(column.won + column.lost) }, { W.IN_SHARE, Share(column) },
        column.key and { W.TO_FIELD, tone = Look.GRAY } or nil }
end

-- A row: what the other view has of it, in every column; since when, where that is the log's; and what it takes for lost.
local function TellRow(its)
    if not its then return nil end
    if its.key == "world" then
        local blows = Game.Statistic(WORLD_BLOWS) or 0
        return { W.WORLD, W.WORLD_TIP, blows > 0 and { W.CAREER.blows, ns.Thousands(blows) } or nil }
    elseif its.key == "duels" then
        return { W.DUELS, { W.CAREER.won, ns.Thousands(its.won) }, { W.LOST, ns.Thousands(its.lost) } }
    elseif its.key == "share" then
        return { W.IN_SHARE, W.REST_LOST }
    end
    local record = its.key == "record"
    local told = { { W.CAREER[its.key], record and W.CAREER.played or each and W.IN_ALL or W.A_GAME } }
    for _, column in ipairs(columns) do
        local sum = record and column.won + column.lost or column.sum[its.key]
        local figure = sum and ((record or each) and ns.Thousands(math.floor(sum + 0.5)) or Each(sum, column.games[its.key]))
        if figure then told[#told + 1] = { column.name, figure } end
    end
    if record then told[#told + 1] = W.REST_LOST end
    if LOGGED[its.key] then told[#told + 1] = W.SINCE:format(Totals.Date(Game.DayOf(ns.char.since or Game.Time()))) end
    return told
end

------------------------------------------------------------------ the table

local function Row(i)
    local row = CreateFrame("Frame", nil, pane.content)
    Look.Ground(row)
    row.word, row.cells, row.records = Look.Write(row, Look.PLAIN, Look.PALE), {}, {}
    Look.Tip(row, function() return TellRow(row.its) end)
    rows[i] = row
    return row
end

local WORDS = { record = W.CAREER.record, share = W.CAREER.won, world = W.WORLD_KILLS, duels = W.DUELS }
local function PutRow(row, its, i, high, ends)
    local middle = high / 2
    row.its = its
    Look.Place(row, 0, (i - 1) * high, WIDE, high)
    row.Ground(WIDE, high, false, i % 2 == 1)
    Look.Say(row.word, WORDS[its.key] or W.CAREER[its.key], "LEFT", PAD, middle, NAMES - 60, 11)
    for n = 1, math.max(#columns, #row.cells, 1) do
        local column = columns[n]
        row.cells[n] = row.cells[n] or Look.Write(row, Look.PLAIN, Look.CREAM)
        row.records[n] = row.records[n] or Look.Record(row, Look.PLAIN)
        local cell, record, words, won, lost = row.cells[n], row.records[n], nil, 0, 0
        if its.figure or its.won then
            -- The world and the duels are in no battleground: they stand in the first column.
            if n == 1 then words, won, lost = its.figure and ns.Thousands(its.figure), its.won or 0, its.lost or 0 end
        elseif column and its.key == "record" then
            won, lost = column.won, column.lost
        elseif column and its.key == "share" then
            words = Share(column)
        elseif column and column.sum[its.key] then
            local sum = column.sum[its.key]
            words = each and Each(sum, column.games[its.key]) or not each and ns.Thousands(math.floor(sum + 0.5)) or nil
        end
        local right = (ends[n] or ends[1] or Look.RIGHT - PAD) - Look.LEFT
        cell:SetShown(words ~= nil)
        if words then Look.Say(cell, words, "RIGHT", right, middle) end
        record.Put(won, lost, "RIGHT", right, middle)
    end
    row:Show()
end

local function Table(y)
    local step = math.min(ACROSS, (WIDE - NAMES) / math.max(1, #columns - 1))
    local ends = {}
    for i = 1, math.max(#columns, #heads) do
        local head, column = heads[i], columns[i]
        if not head then
            head = Look.Write(page, Look.SMALL, Look.COLD)
            head.over = Look.Over(page, function() return TellHead(head.its) end, function()
                if not (head.its and head.its.key) then return end
                Look.Sound("IG_CHARACTER_INFO_TAB")
                ns.Field.Open(head.its.key)
            end)
            heads[i] = head
        end
        head.its = column
        head:SetShown(column ~= nil)
        head.over:SetShown(column ~= nil)
        if column then
            ends[i] = Look.RIGHT - PAD - (#columns - i) * step
            local long = Look.Say(head, column.short, "RIGHT", ends[i], y + 1, step - 6, 10)
            head.over.Put(ends[i] - long - 4, y - 11, long + 8, 22)
        end
    end
    views.Put(columns[1] and { { "each", W.A_GAME }, { "all", W.IN_ALL } } or ns.EMPTY, each and "each" or "all", "LEFT",
        Look.LEFT, y)
    local top = columns[1] and y + UNDER or y - 13
    local high = math.max(LOW, math.min(ROW, (Look.FOOT - top) / math.max(1, #lines)))
    for i, its in ipairs(lines) do PutRow(rows[i] or Row(i), its, i, high, ends) end
    for i = #lines + 1, #rows do rows[i]:Hide() end
    pane.Put(top, Look.FOOT - top + 2)
    pane.Set(#lines * high)
end

------------------------------------------------------------------ at his feet

-- The most there was in one game since the log began, each with where and when that was, and the most won in a row.
local function Most()
    local most, list = Totals.Records(), {}
    for _, key in ipairs({ "kills", "blows", "row", "damage", "healing", "honor" }) do
        local number = most[key]
        if key == "row" then
            if number > 0 then
                list[#list + 1] = { figure = number, word = W.WIN_STREAK, Tell = function()
                    return { W.ROW, W.SINCE:format(Totals.Date(Game.DayOf(ns.char.since or Game.Time()))) }
                end }
            end
        elseif number then
            local entry = ns.char.log[number]
            list[#list + 1] = { figure = entry[key], word = W.CAREER[key], Click = function() ns.Open(number) end,
                Tell = function()
                    return { Name(entry), W.AT_CLOCK:format(Totals.DayName(entry.day), Totals.Clock(ns.History.When(entry))),
                        { W.SHOW_IT, tone = Look.GRAY } }
                end }
        end
    end
    best:SetShown(list[1] ~= nil)
    facts.Put(list, Look.SIDE, ns.Minimal() and BEST + 18 or CELLS, { each = 3, wide = EACH, high = LINE, size = Look.BIG,
        rows = true })
    return list[1] ~= nil
end

------------------------------------------------------------------ the page

function Career.Make(window)
    page = ns.Stage.Page(window)
    climb = Look.Room(page, 0)
    total, word = Look.Write(page, Look.GREAT, Look.GOLD), Look.Write(page, Look.PLAIN, Look.COLD)
    total.over = Look.Over(page, function()
        local ends = Game.SeasonEnds()
        return { W.POINTS, W.RAISES, ends and { W.SEASON_ENDS, Totals.DayName(ends) } or nil }
    end)
    goal = { sign = Look.Picture(climb, nil, "OVERLAY", 2), number = Look.Write(climb, Look.SMALL, Look.COLD) }
    Look.Tint(goal.sign, Look.WHITE, 0.6)
    goal.over = Look.Over(climb, function()
        return { W.RANK_TITLE:format(goal.rank, Game.RankName(goal.rank)), { W.TO_GO, ns.Thousands(goal.left) },
            { W.TO_RANKS, tone = Look.GRAY } }
    end, function()
        Look.Sound("IG_CHARACTER_INFO_TAB")
        ns.Page("ranks")
    end)
    nothing = Look.Write(page, Look.PLAIN, Look.GRAY)
    Look.Say(nothing, W.NOTHING_BY.career, "CENTER", (Look.LEFT + Look.RIGHT) / 2, 300)
    views = Look.Switch(page, Look.PLAIN, function(key)
        each = key == "each"
        ns.Redraw()
    end, function(key) return key == "each" and { W.A_GAME, W.A_GAME_TIP } or { W.IN_ALL, W.IN_ALL_TIP } end)
    pane = ns.Pane(page, Look.LEFT, WIDE, 3 * ROW, function() end)
    pane.Put(HEADS + UNDER, Look.FOOT - HEADS - UNDER)
    best, facts = Look.Write(page.caption, Look.LARGE, Look.GOLD), ns.Facts(page.caption)
    Look.Say(best, W.YOUR_BEST, "LEFT", Look.SIDE, BEST)
end

function Career.Draw()
    local now = Game.Rank()
    local sum = now and now.total or 0
    for _, piece in ipairs({ total, word, total.over }) do piece:SetShown(sum > 0) end
    if sum > 0 then
        total.long = Look.Say(total, ns.Thousands(sum), "LEFT", Look.LEFT, TOTAL)
        total.long = total.long + 14 + Look.Say(word, W.POINTS, "LEFT", Look.LEFT + total.long + 14, WORD)
        total.over.Put(Look.LEFT, TOTAL - 18, total.long, 36)
    end
    local climbs = Climb(math.max(1, sum))
    Read()
    Table(climbs and HEADS or sum > 0 and NEAR or Look.FIRST)
    local some = Most()
    nothing:SetShown(sum == 0 and not (lines[1] or some))
end

function Career.Stage()
    return { x = 234, y = 400, high = 296, pose = "ready", ride = true, mount = { 432, 366 }, top = BEST }
end
function Career.Show(on) page.Turn(on) end

-- Its pieces, for the tests.
function Career.Parts()
    return { page = page, total = total, word = word, nothing = nothing, views = views, climb = climb, bars = bars,
        marks = marks, steps = steps, goal = goal, days = days, heads = heads, rows = rows, lines = lines, columns = columns,
        best = best, facts = facts, pane = pane }
end
