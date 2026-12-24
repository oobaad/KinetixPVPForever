local _, ns = ...

-- The page History of the half for dungeons and raids: every run there was, day by day, the newest first (Count.lua): a
-- line for each day, where it had more than one with the sums of them, and under that a row for each run, over its painting:
-- how many bosses were killed, the time it took, the gold, how often he died, the reputation, and the rare pieces he got.
-- Over it are the heads of the columns, and under those the sums of all that is in view. A click on a head puts the rows
-- with the most of that first, of the time the fastest. The words at its top pick raids or dungeons alone, and a plate
-- beside them the one place the run in view was in; from the page Groups it opens on the runs with one group
-- (Journal.With). The run picked, the newest one by itself, stands on the stage with all there is to it; the names of those
-- with him lead to their group.

local Journal = {}
ns.Journal = Journal
local W, Game, Look, Totals = ns.W, ns.Game, ns.Look, ns.Totals
local Dungeons, Count, Kit, Met = ns.Dungeons, ns.Count, ns.Kit, ns.Met

-- The list: the middles of the heads and of the sums, where the rows begin; how large the part is that scrolls; a day's
-- line, the room over each but the first, from row to row, a row; the line at a row's left, its painting, and from where
-- that fades; where a name begins, over a painting and without one; how far a turn of the wheel goes.
local HEAD, SUM, TOP = 113, 131, 146
local WIDE, HIGH = Look.RIGHT - Look.LEFT, Look.FOOT - TOP
local DAY, APART, ROW, BODY = 26, 6, 29, 27
local EDGE, STRIP, FADES = 3, 43, 0.55
local NAME, BARE, WHEEL = 45, 14, 3 * ROW
local DATED = 130                                   -- the room there has to be for a name and the day beside it
local ORDER = { "bosses", "took", "gold", "deaths", "rep", "loot" }
local ROOM = { bosses = 58, took = 62, gold = 84, deaths = 46, rep = 49, loot = 41 }    -- how wide each of these is
local LAST = WIDE - 10                              -- the right end of the last one
-- On the stage: the middles of its lines, of the line that shows how it went, and of the figures; how wide those are
-- together, and how many stand in a line at least; the pieces he got: their size, from one to the next, the middle of their
-- line; the middle of the names of those with him.
local TITLE, NAMED, COURSE, CELLS = 400, 435, 464, 493
local FULL, EACH = Look.END - Look.SIDE + 4, 4
local SIZE, STEP, GOT, WITH = 26, 34, 544, 577
local PIP, LASTS = 5, 7.5                           -- half as large as a boss's mark on that line is, and the last boss's
local WORDS = { "all", "raid", "dungeon" }
local OPENS = 14                                    -- the room for the sign that the names open something

local page, nothing, switch, plate, pane, since
local heads, sums = {}, {}
local lines, rows, items = {}, {}, {}               -- the days' lines and the rows, and what there is of both from the top
local view, title, name, when, facts, with, sign, over, place
local fate                                          -- over how far he came: every boss with its time
local got = {}                                      -- the pieces he got, on the stage
local course, pips, lost = nil, {}, {}              -- the line that shows how it went, its marks, those of fights lost
local kind, only, fellows                           -- what is in view: raids or dungeons; the one place, by its key; the
                                                    -- runs with some others, by their names
local picked, shown                                 -- the run picked, by its number; and the one on the stage
local sort, seek, top
local ends, from = {}, 0                            -- the columns' right ends, and where the first of them begins

------------------------------------------------------------------ what there is to one

local function Named(its, brief) return its.key and Dungeons.Name(its.key, brief) or its.name end

-- How far one came: that it was cleared, or how many of its bosses died.
local function Far(its)
    if its.on then return W.ONGOING, Look.BRIGHT end
    if its.cleared then return W.CLEARED, Look.GREEN end
    if its.killed == 0 then return W.NO_BOSS, Look.PALE end
    if its.of then return W.BOSSES_OF:format(its.dead, its.of), Look.CREAM end
    return its.killed == 1 and W.ONE_BOSS or W.MANY_BOSSES:format(its.killed), Look.CREAM
end
-- Every boss with the time it died, and every fight lost with what was left of it.
local function TellBosses(its, told)
    local all = {}
    for _, kill in ipairs(its.run.kills or ns.EMPTY) do all[#all + 1] = { at = kill[2], id = kill[1] } end
    for _, try in ipairs(its.run.tries or ns.EMPTY) do all[#all + 1] = { at = try[2], id = try[1], left = try[3] or 0 } end
    table.sort(all, function(a, b)
        if a.at ~= b.at then return a.at < b.at end
        return a.id < b.id
    end)
    for _, one in ipairs(all) do
        local boss, at = Dungeons.BossName(one.id), ns.Clocked(one.at)
        if one.left then
            told[#told + 1] = { boss, one.left > 0 and W.LEFT_OF_IT:format(one.left) or W.BOSS_HEADS.lost, tone = Look.RED }
        else
            told[#told + 1] = { boss, at }
        end
    end
    return told
end
local function Tell(its)
    if not its then return nil end
    local told = { Named(its), (Far(its)), { W.FROM_TILL, W.SPAN:format(Totals.Clock(its.run.at), Totals.Clock(its.at)) } }
    if its.run.with then told[4] = { W.WENT_WITH, ns.Join.Names(Met.Named(its.run), true) } end
    told[#told + 1] = { W.SHOW_IT, tone = Look.GRAY }
    return told
end
local function TellDay(day)
    if not day then return nil end
    local told = { Totals.DayName(day.day), { W.RUNS, ns.Thousands(#day.rows) } }
    if day.cleared > 0 then told[3] = { W.CLEARED, ns.Thousands(day.cleared) } end
    told[#told + 1] = { W.TIME_INSIDE, Totals.Span(day.spent) }
    if day.wipes > 0 then told[#told + 1] = { W.WIPES, ns.Thousands(day.wipes) } end
    return told
end

-- What the plate says that leaves the runs through one place alone.
local function Only() return W.ONLY_HERE[Count.IsRaid(shown) and "raid" or "dungeon"] end

------------------------------------------------------------------ the list

local function Pick(number)
    Look.Sound("IG_CHARACTER_INFO_TAB")
    picked = number
    ns.Figure.Act(Count.Run(number).cleared and ns.Moves.Of("won") or nil)
    ns.Redraw()
end

local function NewDay()
    local line = CreateFrame("Frame", nil, pane.content)
    line.name, line.figures = Look.Write(line, Look.PLAIN, Look.BRIGHT), {}
    for _, key in ipairs(ORDER) do line.figures[key] = Look.Write(line, Look.PLAIN, Look.BRIGHT) end
    Look.Tip(line, function() return TellDay(line.day) end)
    return line
end
local function NewRow()
    local line = CreateFrame("Button", nil, pane.content)
    Look.Ground(line)
    line.painting, line.edge = Look.Painting(line, "BORDER", 0, FADES), Look.Flat(line, "ARTWORK", 0, Look.WHITE)
    Look.Place(line.edge, 0, 0, EDGE, BODY)
    line.name, line.clock = Look.Write(line, Look.PLAIN, Look.CREAM), Look.Write(line, Look.SMALL, Look.COLD)
    line.figures = {}
    for _, key in ipairs(ORDER) do line.figures[key] = Look.Write(line, Look.PLAIN, Look.CREAM) end
    Look.Tip(line, function() return Tell(line.its) end)
    line:RegisterForClicks("LeftButtonUp")
    ns.Script(line, "OnClick", function() Pick(line.its.number) end)
    return line
end

-- What a row or a day has in a column, in words; nil for nothing.
local function Figure(key, its)
    if key == "bosses" and its.run then
        if not its.of then return its.killed > 0 and tostring(its.killed) or nil end
        if its.killed == 0 and not its.on then return nil end
        -- "5/7 +1": one more that is not there every time; so the rows add up to what a day has.
        local more = its.killed - its.dead
        return W.PART:format(its.dead, its.of):gsub(" ", "") .. (more > 0 and " " .. W.PLUS:format(more) or "")
    end
    local figure = its[key == "took" and "time" or key]
    if not figure or figure <= 0 then return nil end
    if key == "took" then return ns.Clocked(figure) end
    if key == "gold" then return Look.Gold(figure) end
    return (key == "rep" and "+" or "") .. ns.Thousands(figure)
end
local function Figures(texts, its, middle)
    local first, before = LAST, nil
    for _, key in ipairs(ORDER) do
        local text, right = texts[key], ends[key]
        local words = right and Figure(key, its)
        text:SetShown(words ~= nil and words ~= false)
        if words then
            local long = Look.Say(text, words, "RIGHT", right, middle, before and right - before - 5 or nil, 10)
            first = math.min(first, right - long)
        end
        before = right or before
    end
    return first
end

local function PutDay(line, day)
    line.day = day
    local first = Figures(line.figures, #day.rows > 1 and day or ns.EMPTY, DAY / 2)
    Look.Say(line.name, Totals.DayLine(day.day), "LEFT", 0, DAY / 2, first - 10, 11)
end
local function PutRow(line, its)
    local middle, bare = BODY / 2, ns.Minimal()
    local _, tone = Far(its)
    line.its = its
    line.Ground(WIDE, BODY, shown ~= nil and its.number == shown.number, true)
    line.edge:SetShown(true)
    Look.Tint(line.edge, (its.cleared or its.on) and tone or Look.GRAY)
    if its.key then line.painting.Put(its.key, "row", EDGE, 0, STRIP, BODY, its.cleared and 1 or 0.55)
    else line.painting.Hide() end
    local free = Figures(line.figures, its, middle) - 5
    for _, key in ipairs(ORDER) do Look.Tone(line.figures[key], its.cleared and Look.CREAM or Look.PALE) end
    Look.Tone(line.figures.bosses, its.cleared and Look.GREEN or Look.CREAM)
    Look.Tone(line.name, its.cleared and Look.CREAM or Look.PALE)
    -- When it was is told under the pointer and on the stage: here a name needs the room, all that the figures of its row
    -- leave. In a list that is not by days the day stands beside it, where all of them have the room for that. Rather a
    -- place's short name than a small one.
    local x = bare and BARE or NAME
    local at = its.on and W.ONGOING or sort and from - x >= DATED and Totals.DateShort(its.run.day) or nil
    local left = math.min(from, free)
    local first = at and left - Look.Say(line.clock, at, "RIGHT", left, middle) - 8 or free
    Look.Tone(line.clock, its.on and Look.BRIGHT or Look.COLD)
    local _, cut = Look.Say(line.name, Named(its), "LEFT", x, middle, first - x, 14)
    if cut then _, cut = Look.Say(line.name, Named(its, true), "LEFT", x, middle, first - x, 11) end
    line.clock:SetShown(at ~= nil and not cut)
    if cut then Look.Say(line.name, Named(its, true), "LEFT", x, middle, free - x, 11) end
end

-- The pieces for what is in view, put where it stands in the whole.
local function DrawList(offset)
    local day, row = 0, 0
    for _, item in ipairs(items) do
        if item.at + item.high > offset and item.at < offset + HIGH then
            local line
            if item.its then
                row = row + 1
                rows[row] = rows[row] or NewRow()
                line = rows[row]
                Look.Place(line, 0, item.at, WIDE, BODY)
                PutRow(line, item.its)
            else
                day = day + 1
                lines[day] = lines[day] or NewDay()
                line = lines[day]
                Look.Place(line, 0, item.at, WIDE, DAY)
                PutDay(line, item.day)
            end
            line:Show()
        end
    end
    for i = day + 1, #lines do lines[i]:Hide() end
    for i = row + 1, #rows do rows[i]:Hide() end
end

-- The rows with the most of one figure first; of the time those cleared, the fastest first.
local function Most(days)
    local list = {}
    for _, day in ipairs(days) do
        for _, its in ipairs(day.rows) do
            local figure = sort == "took" and (its.cleared and its.took and -its.took) or sort ~= "took" and its[sort] or 0
            if figure ~= 0 then list[#list + 1] = { its = its, figure = figure } end
        end
    end
    table.sort(list, function(a, b)
        if a.figure ~= b.figure then return a.figure > b.figure end
        return a.its.number > b.its.number
    end)
    return list
end

local function Fill(days)
    local has, sum, height, begins = {}, {}, 0, nil
    for _, day in ipairs(days) do
        for _, key in ipairs(ORDER) do
            local more = day[key == "took" and "time" or key]
            has[key] = has[key] or more > 0
            sum[key] = (sum[key] or 0) + more
        end
        begins = day.day
    end
    ends, from, items = {}, LAST, {}
    for i = #ORDER, 1, -1 do
        local key = ORDER[i]
        if has[key] then ends[key], from = from, from - ROOM[key] end
    end
    if sort and not ends[sort] then sort = nil end
    if sort then
        for _, one in ipairs(Most(days)) do
            items[#items + 1] = { at = height, high = ROW, its = one.its }
            height = height + ROW
        end
    else
        for i, day in ipairs(days) do
            height = height + (i > 1 and APART or 0)
            items[#items + 1] = { at = height, high = DAY, day = day }
            height = height + DAY
            for _, its in ipairs(day.rows) do
                items[#items + 1] = { at = height, high = ROW, its = its }
                height = height + ROW
            end
        end
    end
    for _, key in ipairs(ORDER) do
        local head, right = heads[key], ends[key]
        head:SetShown(right ~= nil)
        head.over:SetShown(right ~= nil)
        sums[key]:SetShown(right ~= nil)
        if right then
            local long = Look.Say(head, W.JOURNAL_HEADS[key], "RIGHT", Look.LEFT + right, HEAD)
            head.over.Put(Look.LEFT + right - long - 5, HEAD - 10, long + 10, 30)
            head.over.Light(head.over:IsMouseOver())
            local words = key == "took" and ns.Clocked(sum.took) or key == "gold" and Look.Gold(sum.gold)
                or ns.Thousands(sum[key])
            Look.Say(sums[key], words, "RIGHT", Look.LEFT + right, SUM, ROOM[key] - 6, 10)
        end
    end
    since:SetShown(begins ~= nil)
    if begins then Look.Say(since, W.SINCE:format(Totals.DateShort(begins)), "LEFT", Look.LEFT, SUM, from - 10, 11) end
    local offset = top and 0 or nil
    if seek and shown then
        for _, item in ipairs(items) do
            if item.its and item.its.number == shown.number then offset = item.at - (HIGH - ROW) / 2 end
        end
    end
    seek, top = false, false
    pane.Set(height, offset)
end

------------------------------------------------------------------ on the stage

-- Its figures, each { figure, word, Tell, best: whether it is the best there was }: the time it took, how many of the bosses
-- died where it was cleared without some of them, the gold, the wipes, his deaths, the experience, the reputation.
local function Facts(its)
    local run, sum, list = its.run, its.key and Count.Of(its.key), {}
    local function Add(figure, words, Say, best)
        if figure and figure ~= 0 then list[#list + 1] = { figure = figure, word = words, Tell = Say, best = best } end
    end
    local best = sum ~= nil and sum.fastest == its.number and sum.timed > 1
    Add(ns.Clocked(its.time), best and W.BEST_TIME or W.JOURNAL_HEADS.took, function()
        local told = { best and W.BEST_RUN or W.JOURNAL_HEADS.took, { W.TIME_INSIDE, Totals.Span(run.inside or its.spent) } }
        if sum and sum.best and not best then told[3] = { W.BEST_TIME, ns.Clocked(sum.best) } end
        return told
    end, best)
    -- How many of its bosses died stands over it, unless that is told of as cleared.
    if its.cleared and its.of and its.dead < its.of then
        Add(W.OF:format(its.dead, its.of), W.BOSSES, function() return TellBosses(its, { W.BOSSES }) end)
    end
    local most = sum ~= nil and sum.richest == its.number and sum.golden > 1
    Add(its.gold > 0 and Look.Gold(its.gold) or nil, most and W.MOST_GOLD or W.GOLD, function()
        local told = ns.Halves({ most and W.MOST_RUN or W.GOLD }, its)
        if sum and sum.most and not most then told[#told + 1] = { W.MOST_GOLD, Look.Gold(sum.most) } end
        return told
    end, most)
    Add(its.wipes, W.WIPES, function()
        return TellBosses({ run = { tries = run.tries } }, { W.WIPES })
    end)
    Add(its.deaths, W.CAREER.deaths, function() return W.JOURNAL_TIPS.deaths end)
    Add(run.xp, W.XP, function() return { W.XP, W.GAINED:format(ns.Thousands(run.xp)) } end)
    Add(its.rep, W.REPUTATION, function()
        local told = { W.REPUTATION }
        for id, more in pairs(run.rep) do told[#told + 1] = { Game.ForceName(id) or W.UNKNOWN,
            W.GAINED:format(ns.Thousands(more)) } end
        table.sort(told, function(a, b) return type(a) == "string" or type(b) ~= "string" and a[1] < b[1] end)
        return told
    end)
    return list
end
local function DrawFacts(its)
    local list = Facts(its)
    local each = math.max(EACH, #list)
    return facts.Put(list, Look.SIDE, ns.Minimal() and COURSE + 16 or CELLS, { each = each, wide = FULL / each, high = 46,
        rows = true })
end

-- Where the marks of the bosses stand on that line, and how large they are: each at its time, but none over the one before.
local function Marks(kills, At)
    local list, large, before = {}, {}, nil
    for i, one in ipairs(kills) do
        local boss = Dungeons.Boss(one[1])
        large[i] = boss and boss.last and LASTS or PIP
        list[i] = math.max(At(one), i > 1 and list[i - 1] + large[i - 1] + large[i] + 1 or 0)
    end
    for i = #list, 1, -1 do
        list[i] = math.min(list[i], before and before - large[i] - large[i + 1] - 1 or Look.END)
        before = list[i]
    end
    return list, large
end

-- How it went, from going in to its end: a mark for each boss at the time it died, the last one's larger, and a red line
-- for each fight lost.
local function DrawCourse(its)
    local run, long, some = its.run, math.max(1, its.spent, its.time), its.killed + its.wipes > 0
    local function At(one) return Look.SIDE + math.min(1, one[2] / long) * (Look.END - Look.SIDE) end
    course:SetShown(some)
    course.over:SetShown(some)
    local list, large = Marks(run.kills or ns.EMPTY, At)
    for i, x in ipairs(list) do
        pips[i] = pips[i] or Look.Picture(view, ns.Art.WEEK, "ARTWORK", 1)
        Look.Around(pips[i], x, COURSE, large[i])
        Look.Tint(pips[i], Look.BRIGHT)
        pips[i]:Show()
    end
    for i, one in ipairs(run.tries or ns.EMPTY) do
        lost[i] = lost[i] or Look.Flat(view, "ARTWORK", 0, Look.RED)
        Look.Place(lost[i], At(one) - 1, COURSE - 7, 2, 14)
        lost[i]:Show()
    end
    for i = its.killed + 1, #pips do pips[i]:Hide() end
    for i = its.wipes + 1, #lost do lost[i]:Hide() end
end

local function Got(i)
    local piece
    piece = ns.Piece(view, function() return { item = piece.id } end, function() end)
    got[i] = piece
    return piece
end

local function DrawStage(its)
    view:SetShown(its ~= nil)
    if not its then return end
    local words, tone = Far(its)
    title.size = Look.GREAT
    Look.Tone(title, tone)
    fate.Put(Look.SIDE, TITLE - 20, Look.Say(title, words, "LEFT", Look.SIDE, TITLE, Look.END - Look.SIDE, 18), 40)
    local long = Look.Say(name, Named(its), "LEFT", Look.SIDE, NAMED)
    place.Put(Look.SIDE, NAMED - 11, long, 22)
    local at = W.AT_CLOCK:format(Totals.DateShort(its.run.day), Totals.Clock(its.at))
    Look.Say(when, at, "LEFT", Look.SIDE + long + 12, NAMED + 1, Look.END - Look.SIDE - long - 12, 9)
    DrawCourse(its)
    local foot, bare = DrawFacts(its), ns.Minimal()
    local loot, y = its.run.loot or ns.EMPTY, bare and foot + 22 or GOT
    local step = math.min(STEP, (Look.END - Look.SIDE - SIZE) / math.max(1, #loot - 1))
    for i, id in ipairs(loot) do
        local piece = got[i] or Got(i)
        piece.id = id
        piece.Put(Kit.ItemIcon(id), Look.SIDE + (i - 1) * step, y - SIZE / 2, SIZE, { tone = ns.Tone(id), dead = true })
    end
    for i = #loot + 1, #got do got[i]:Hide() end
    local names = its.run.with and Met.Named(its.run) or nil
    with:SetShown(names ~= nil)
    over:SetShown(names ~= nil)
    over.names, over.opens = names, names and ns.Allies.In(its.number) ~= nil
    sign:SetShown(over.opens == true)
    if names then
        local line = bare and y + (loot[1] and 32 or 0) or loot[1] and WITH or GOT + 6
        local reach = Look.Say(with, W.WITH_THEM:format(ns.Join.Names(names, true)), "LEFT", Look.SIDE, line,
            Look.END - Look.SIDE - OPENS, 11)
        if over.opens then Look.Say(sign, W.OPENS_SIGN, "LEFT", Look.SIDE + reach + 6, line - 1) end
        over.Put(Look.SIDE, line - 9, reach + OPENS, 18)
    end
end

------------------------------------------------------------------ the page

local function Head(key)
    local head = Look.Write(page, Look.SMALL, Look.COLD)
    head.over = Look.Over(page, function()
        local tip = W.JOURNAL_TIPS[key]
        return { tip[1], tip[2], { sort == key and W.BY_DAY or key == "took" and W.FASTEST_FIRST or W.MOST_FIRST,
            tone = Look.GRAY }, long = true }
    end, function()
        Look.Sound("IG_CHARACTER_INFO_TAB")
        sort, top = sort ~= key and key or nil, true
        ns.Redraw()
    end)
    function head.over.Light(on) Look.Tone(head, on and Look.WHITE or sort == key and Look.GOLD or Look.COLD) end
    heads[key], sums[key] = head, Look.Write(page, Look.PLAIN, Look.GOLD)
end

function Journal.Make(window)
    page = ns.Stage.Page(window)
    nothing = Look.Write(page, Look.PLAIN, Look.GRAY)
    Look.Say(nothing, W.NO_RUNS, "CENTER", (Look.LEFT + Look.RIGHT) / 2, 300)
    since = Look.Write(page, Look.PLAIN, Look.COLD)
    for _, key in ipairs(ORDER) do Head(key) end
    pane = ns.Pane(page, Look.LEFT, WIDE, WHEEL, DrawList)
    pane.Put(TOP, HIGH)
    switch = Look.Switch(page, Look.PLAIN, function(key)
        Look.Sound("IG_CHARACTER_INFO_TAB")
        kind, only, picked, sort, top = key ~= "all" and key or nil, nil, nil, nil, true
        ns.Redraw()
    end, function(key) return { W.RUN_WORD_TIPS[key] } end)
    plate = Look.Chip(page, function()
        Look.Sound("IG_CHARACTER_INFO_TAB")
        only, sort, top = not (only or fellows) and shown.key or nil, nil, true
        fellows = nil
        ns.Redraw()
    end, function()
        local its = only or shown and shown.key
        if fellows then
            local lines_ = { W.RUNS_WITH }
            for _, one in ipairs(fellows) do lines_[#lines_ + 1] = { one, tone = ns.Share.Tone(Met.Facts(one)) } end
            lines_[#lines_ + 1] = { W.ALL_AGAIN, tone = Look.GRAY }
            return lines_
        end
        if only then return { Dungeons.Name(its), { W.ALL_AGAIN, tone = Look.GRAY } } end
        return { Only(), W.ONLY_HERE_TIP:format(its and Dungeons.Name(its) or ""), long = true }
    end)
    view = Look.Room(page.caption, 0)
    title, name = Look.Write(view, Look.GREAT, Look.CREAM), Look.Write(view, Look.LARGE, Look.CREAM)
    when, with = Look.Write(view, Look.SMALL, Look.COLD), Look.Write(view, Look.PLAIN, Look.PALE)
    sign = Look.Write(view, Look.PLAIN, Look.COLD)
    facts = ns.Facts(view)
    local function TellAll()
        return shown and (shown.killed > 0 or shown.wipes > 0) and TellBosses(shown, { W.BOSSES }) or nil
    end
    fate = Look.Over(view, TellAll)
    course = Look.Flat(view, "BORDER", 0, Look.WHITE, 0.22)
    Look.Place(course, Look.SIDE, COURSE - 1, Look.END - Look.SIDE, 2)
    course.over = Look.Over(view, TellAll)
    course.over.Put(Look.SIDE - 6, COURSE - 10, Look.END - Look.SIDE + 12, 20)
    -- The name of the place leads to its own page.
    place = Look.Over(view, function() return shown and shown.key and { Named(shown), { W.ITS_PAGE, tone = Look.GRAY } } end,
        function()
            if not (shown and shown.key) then return end
            Look.Sound("IG_CHARACTER_INFO_TAB")
            ns.Field.Open(shown.key)
        end)
    function place.Light(on) Look.Tone(name, on and shown and shown.key and Look.WHITE or Look.CREAM) end
    over = Look.Over(view, function()
        local told = { W.WENT_WITH }
        for _, one in ipairs(over.names or ns.EMPTY) do told[#told + 1] = { one, tone = ns.Share.Tone(Met.Facts(one)) } end
        if over.opens then told[#told + 1] = { W.THEIR_GROUP, tone = Look.GRAY } end
        return told
    end, function()
        if not over.opens then return end
        Look.Sound("IG_CHARACTER_INFO_TAB")
        ns.Groups.Find(shown.number)
    end)
end

-- Whether a run is in view.
local group
local function Fits(its)
    if fellows then return group ~= nil and ns.Allies.In(its.number) == group end
    if only then return its.key == only end
    return not kind or Count.IsRaid(its) == (kind == "raid")
end

function Journal.Draw()
    local both, some = {}, Count.Runs()
    for _, its in ipairs(some) do
        both[Count.IsRaid(its) and "raid" or "dungeon"] = true
    end
    group = fellows and ns.Allies.Known(fellows) or nil
    if kind and not both[kind] then kind = nil end
    if only and not Count.Of(only) then only = nil end
    local days = Count.Days(Fits)
    shown = nil
    for _, day in ipairs(days) do
        for _, its in ipairs(day.rows) do
            if its.number == picked then shown = its end
        end
    end
    shown = shown or days[1] and days[1].rows[1] or nil
    local words = {}
    for i, key in ipairs(both.raid and both.dungeon and not (only or fellows) and WORDS or ns.EMPTY) do
        words[i] = { key, W.RUN_WORDS[key] }
    end
    switch.Put(words, kind or "all", "LEFT", Look.LEFT, Look.FIRST, Look.RIGHT - Look.LEFT)
    local more = fellows or shown and shown.key and (only or #days > 1 or #days[1].rows > 1)
    plate:SetShown(more ~= nil and more ~= false)
    if fellows then
        plate.Put(W.CLOSE_IT:format(W.WITH_THEM:format(ns.Join.Names(fellows, true))), "LEFT", Look.LEFT, Look.FIRST - 1,
            { most = WIDE, least = 62, lit = true })
    elseif more then
        plate.Put(only and W.CLOSE_IT:format(Dungeons.Name(only)) or Only(), only and "LEFT" or "RIGHT",
            only and Look.LEFT or Look.RIGHT, Look.FIRST - 1, { lit = only ~= nil, least = 62 })
    end
    Fill(days)
    DrawStage(shown)
    nothing:SetShown(items[1] == nil)
end

function Journal.Stage()
    if not shown then return ns.Overview.Stage() end
    return { place = shown.key or nil, x = 234, y = 356, high = 256, top = TITLE }
end
function Journal.Show(on) page.Turn(on) end

-- All of it from the top, the newest one picked; one run picked by its number and brought into view; those through one
-- place alone.
function Journal.Reset() kind, only, fellows, picked, sort, seek, top = nil, nil, nil, nil, nil, false, true end
function Journal.Find(number)
    Journal.Reset()
    picked, seek, top = number, true, false
end
-- The same as another page asks for it: the window shows it.
function Journal.Open(number)
    ns.Page("history")
    Journal.Find(number)
    ns.Redraw()
end
function Journal.Only(key)
    Journal.Reset()
    only = key
end
function Journal.With(names)
    Journal.Reset()
    fellows = names
end
-- A word of the menu was clicked: all of it is there again. Whether it was narrowed down.
function Journal.All()
    if not (kind or only or fellows) then return false end
    Journal.Reset()
    return true
end

-- What the card after a run says of it as well (Card.lua): how far he came, in its color; its name; its figures.
Journal.Far, Journal.Named, Journal.Facts = Far, Named, Facts

function Journal.Parts()
    return { page = page, nothing = nothing, switch = switch, plate = plate, pane = pane, since = since, heads = heads,
        sums = sums, lines = lines, rows = rows, items = items, view = view, title = title, name = name, when = when,
        facts = facts, with = with, sign = sign, over = over, place = place, fate = fate, got = got, course = course,
        pips = pips, lost = lost, kind = kind, only = only, fellows = fellows, picked = picked, sort = sort,
        dated = from - (ns.Minimal() and BARE or NAME) >= DATED }
end
