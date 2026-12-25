local _, ns = ...
if not ns.NAME then return end

-- The list of the page History (HistoryPvp.lua): all there was, day by day, the newest first, a line for each day with
-- its games won and lost and the sums of what it had, and under that a row for each game, each quest handed in, each
-- place in the world and the duels. Over it are the heads of its columns, and under those the sums of all that is in it.
-- A click on a head puts the rows with the most of that first, each with its date then, and one more on it the days
-- again. A click on a row picks it, to be seen on the stage with all there is to it (HistoryDetail.lua); one with Shift
-- puts a game's result into the chat box. Only what is in view is drawn, however long the log is.

local HistoryList = {}
ns.HistoryList = HistoryList
local W, Look, Controls, Art, Totals, PageTotals, Dates = ns.W, ns.Look, ns.Controls, ns.Art, ns.Totals, ns.PageTotals,
    ns.Dates

local HEAD, SUM, TOP = 113, 131, 146                -- the middles of the heads and of the sums, and where the rows begin
local WIDE, HIGH = Look.RIGHT - Look.LEFT, Look.FOOT - TOP      -- how large the part is that scrolls
local DAY, APART, ROW, BODY = 28, 6, 29, 27         -- a day's line, the room over each but the first; from row to row, a row
local EDGE, STRIP, FADES = 3, 62, 0.55              -- the line at a game's left; its painting, and from where that fades
local ICON, WHEEL = 18, 3 * ROW                     -- another row's icon; how far a turn of the wheel goes
local LAST = WIDE - 10                              -- the right end of the last column
local ORDER = { "kills", "deaths", "damage", "honor", "points", "rep" }
local ROOM = { kills = 40, deaths = 48, damage = 64, honor = 54, points = 78, rep = 44 }    -- how wide each of these is
local CLOCK, FREE = 8, 26                           -- a row's time reaches so far over the first of them; and the first of
                                                    -- the sums so far out of its own room, as no time is in that line
-- What there is in a list of each kind, and what stands where: its columns (has), of which one that has nothing is left out,
-- but the reputation, which is told of a game from version 1.2.0 on (stays); where a name begins (name), a score (score), a
-- day's name (day), a duel's place (place); and whether each row has its painting (art). "all": of everything; "bg": of one
-- battleground's games; "world": of World PVP; "duel", "quest": of the duels, and of the quests; "bare": of everything, in
-- the minimal view, which has no paintings.
local STYLES = {
    all = { has = { kills = true, honor = true, points = true, rep = true }, stays = { rep = true }, name = 64, score = 145,
        day = 64, art = true },
    bare = { has = { kills = true, honor = true, points = true, rep = true }, stays = { rep = true }, name = 14, score = 104,
        day = 64, art = true },
    bg = { has = { kills = true, deaths = true, damage = true, honor = true, points = true, rep = true },
        stays = { rep = true }, score = 14, day = 64 },
    world = { has = { kills = true, deaths = true, honor = true }, name = 14, day = 0 },
    duel = { has = {}, name = 14, score = 150, place = 230, day = 64 },
    quest = { has = { honor = true, points = true, rep = true }, name = 14, day = 0 },
}
-- Those whose figures the game or the log tells of only since then: "Counted since December 24."
local YOUNG = { rep = true, deaths = { world = true } }

-- How a game or a duel ended, in a word, and the color of that: green won, red lost, gold while it is on.
local function Ended(row)
    if row.on then return W.ONGOING, Look.BRIGHT end
    local result = (row.entry or ns.EMPTY).result
    return W.ENDS[result] or W.OVER, result == "won" and Look.GREEN or result == "lost" and Look.RED or Look.COLD
end

-- Whether a game could give no honor, the most being there; and whether a day gave none for that reason.
local function Capped(row)
    local its = row.entry
    return row.kind == "bg" and its ~= nil and its.games ~= nil and its.result ~= "left" and its.full and row.honor == 0
end
local function AtCap(day)
    if day.honor > 0 then return false end
    for _, row in ipairs(day.rows) do
        if Capped(row) then return true end
    end
    return false
end

------------------------------------------------------------------ what is under the pointer

-- A game: how long it took, the player's killing blows, the damage and the healing, with the place among all its players,
-- what its battleground counts besides, the marks, how much of the honor came from kills, how long he waited for it and with
-- how many, why it gave none, and what a click does.
local function TellGame(row)
    local its, lines, char = row.entry, { row.name }, ns.char
    local place = its.place
    local function Add(word, figure) lines[#lines + 1] = figure and { word, figure } or word end
    local function Done(word, figure, at)
        local words, placed = figure and ns.Thousands(figure), at and PageTotals.Placed(at, place.of)
        if figure == 0 or not (words or placed) then return end
        Add(word, words and placed and W.AND_PLACE:format(words, placed) or words or placed)
    end
    if row.on then return { row.name, W.ONGOING } end
    if its.result == "left" then
        Add(W.STAYED, Totals.Span((its.till or its.at) - its.at))
    elseif its.seconds then
        Add(W.LENGTH, Totals.Span(its.seconds))
    end
    Done(W.CAREER.blows, its.blows)
    Done(W.DAMAGE, its.damage, place and place.damage)
    Done(W.HEALING, its.healing, place and place.healing)
    for _, stat in ipairs(its.stats or ns.EMPTY) do
        local name = char.names["stat:" .. stat[1]]
        if name and stat[2] > 0 then Add(name, ns.Thousands(stat[2])) end
    end
    Done(W.MARKS, its.marks)
    if its.killHonor ~= its.honor then Done(W.KILL_HONOR, its.killHonor) end
    if its.wait then Add(W.IN_QUEUE, Totals.Span(its.wait)) end
    if its.with then
        Add(W.QUEUED_WITH, W.WITH_THEM:format(ns.GroupUp.Names(ns.KnownPlayers.Named(its), true)))
    elseif its.group then
        Add(W.QUEUED_WITH, its.group == 1 and W.ALONE or W.GROUP_OF:format(its.group))
    end
    local points, honor = Totals.Why(its, row.name)
    if points then Add(points) end
    if honor then Add(honor) end
    for _, words in ipairs({ W.SHOW_IT, W.SAY_IT }) do lines[#lines + 1] = { words, tone = Look.GRAY } end
    return lines
end

-- Duels: of one whom it was with, and where; of a day's each class, with how it went against those.
local function TellDuels(row, lines)
    local by, order = {}, {}
    for _, its in ipairs(row.parts) do
        local class = its.class or ""
        if not by[class] then by[class], order[#order + 1] = { won = 0, lost = 0 }, class end
        by[class][its.result] = by[class][its.result] + 1
    end
    if row.parts[2] then
        for _, class in ipairs(order) do
            local its = by[class]
            local name = class ~= "" and ns.Share.Who({ class = class }) or W.UNKNOWN
            lines[#lines + 1] = { name, W.SCORE:format(its.won, its.lost) }
        end
    else
        local its = row.entry
        lines[1] = its.class and W.DUEL_WITH:format(its.who or ns.Share.Who(its)) or W.DUEL
        lines[2] = { W.WHERE, ns.char.names[its.key] or W.UNKNOWN }
    end
end

-- Any row: a game; a quest handed in several times in a row, each time with what it gave; a place in the world, from when to
-- when, and what a kill there gave; duels; and what was before the log. timed: whether the row itself says when it was.
local function Tell(row, timed)
    local its = row and row.entry
    if not row then return nil end
    if row.kind == "bg" then return TellGame(row) end
    local lines = { row.name }
    if not its then
        lines[2], lines.long = row.kind == "earlier" and (row.before == "bg" and W.EARLIER_TIP or W.BEFORE_TIP)
            or W.EARLIER_QUEST_TIP, true
        return lines
    elseif row.kind == "duel" then
        TellDuels(row, lines)
    elseif row.kind == "quest" and (row.parts or not timed) then
        for _, part in ipairs(row.parts or { its }) do
            lines[#lines + 1] = { W.HANDED:format(Dates.Clock(part.at)), PageTotals.Gave(part) }
        end
    elseif row.kind == "world" and row.kills + row.deaths > 0 then
        local first, last, killed = row.from, row.at, row.killHonor
        if last - first >= 60 then lines[2] = { W.FROM_TILL, W.SPAN:format(Dates.Clock(first), Dates.Clock(last)) } end
        local one = PageTotals.PerKill(killed, row.kills - row.void)
        if one then lines[#lines + 1] = { W.HONOR_EACH, one } end
    end
    lines[#lines + 1] = { W.SHOW_IT, tone = Look.GRAY }
    return lines
end

-- A day: how many games, how long they took, the killing blows, and what else gave honor than the games.
local function TellDay(day)
    if not day then return nil end
    if not day.day then return { day.name, W.BEFORE_TIP, long = true } end
    local lines, seconds, blows = { Dates.DayName(day.day) }, 0, 0
    local by = { bg = 0, quest = 0, world = 0, other = 0, duel = 0 }
    local function Add(word, figure) if figure > 0 then lines[#lines + 1] = { word, ns.Thousands(figure) } end end
    for _, row in ipairs(day.rows) do
        local its = row.entry
        if row.kind == "bg" then seconds = seconds + (its.seconds or its.till and its.till - its.at or 0) end
        blows = blows + (its.blows or 0)
        by[row.kind] = by[row.kind] + row.honor
    end
    Add(W.GAMES, day.games)
    if seconds > 0 then lines[#lines + 1] = { W.TIME_IN, Totals.Span(seconds) } end
    Add(W.CAREER.blows, blows)
    if by.bg < day.honor then
        for _, kind in ipairs({ "bg", "quest", "world", "other" }) do Add(W.HONOR_FROM[kind], by[kind]) end
    end
    if AtCap(day) then lines[#lines + 1] = W.FULL end
    return lines[2] and lines or nil
end

-- A game's result into the chat box open for writing, else into a new one. It is the player's to send. Whether that was
-- what was clicked for.
local function Say(row)
    local link = IsModifiedClick and IsModifiedClick("CHATLINK")
    if not (link and row and row.kind == "bg" and not row.on) then return false end
    local words, util = PageTotals.Line(row.number), ChatFrameUtil
    local box = util and util.GetActiveWindow and util.GetActiveWindow()
    if box then
        box:Insert(words)
    elseif util and util.OpenChat then
        util.OpenChat(words)
    end
    return true
end

------------------------------------------------------------------ its pieces

local function NewDay(content)
    local line = CreateFrame("Frame", nil, content)
    line.record, line.name = Controls.Record(line, Look.LARGE), Look.Write(line, Look.PLAIN, Look.BRIGHT)
    line.cap, line.sums = Look.Write(line, Look.SMALL, Look.COLD), {}
    for _, key in ipairs(ORDER) do line.sums[key] = Look.Write(line, Look.PLAIN, Look.BRIGHT) end
    Look.Tip(line, function() return TellDay(line.day) end)
    return line
end

local function NewRow(content, Pick)
    local line = CreateFrame("Button", nil, content)
    Controls.Ground(line)
    line.painting, line.icon = Look.Painting(line, "BORDER", 0, FADES), Look.Picture(line, nil, "ARTWORK")
    Look.Around(line.icon, EDGE + STRIP * 0.4, BODY / 2, ICON / 2)
    line.edge = Look.Flat(line, "ARTWORK", 0, Look.WHITE)
    Look.Place(line.edge, 0, 0, EDGE, BODY)
    line.name, line.score = Look.Write(line, Look.PLAIN, Look.CREAM), Look.Write(line, Look.PLAIN, Look.CREAM)
    line.clock, line.cap = Look.Write(line, Look.SMALL, Look.COLD), Look.Write(line, Look.SMALL, Look.COLD)
    line.place = Look.Write(line, Look.PLAIN, Look.PALE)
    line.record, line.figures = Controls.Record(line, Look.PLAIN), {}
    for _, key in ipairs(ORDER) do line.figures[key] = Look.Write(line, Look.PLAIN, Look.CREAM) end
    Look.Tip(line, function() return Tell(line.row, line.clock:IsShown()) end)
    line:RegisterForClicks("LeftButtonUp")
    ns.Script(line, "OnClick", function()
        if not Say(line.row) and line.row.entry then Pick(line.row) end
    end)
    return line
end

-- The columns a list has: the right end of each, and where the first of them begins.
local function Columns(style, has)
    local ends, right = {}, LAST
    for i = #ORDER, 1, -1 do
        local key = ORDER[i]
        if style.has[key] and (has[key] or style.stays and style.stays[key]) then
            ends[key], right = right, right - ROOM[key]
        end
    end
    return ends, right
end

-- The figures of a line, each at its column's end, and smaller where it would reach into the one before, the first of them
-- into the row's time (timed); the left end of the first of them.
local function Figures(texts, found, ends, timed)
    local first, before = LAST, nil
    for _, key in ipairs(ORDER) do
        local right = ends[key]
        local room = right and (before and right - before or timed and ROOM[key] - CLOCK)
        room = room and room - 5
        local long = Controls.Count(texts[key], right and found[key], "RIGHT", right, texts.middle, room, 10)
        if long > 0 then first = math.min(first, right - long) end
        before = right or before
    end
    return first
end

-- What a sum has, nothing for none.
local function Sums(its)
    local sums = {}
    for _, key in ipairs(ORDER) do sums[key] = (its[key] or 0) > 0 and its[key] or nil end
    return sums
end

-- A day's line: how many games it had won and lost, its name, and at their columns' ends the sums of what its rows have;
-- where it gave no honor, the most being there, that it was so. Of a day with one row alone it is the name: the row says
-- the rest right under it.
local function PutDay(line, day, style, ends)
    local one = #day.rows == 1
    local middle, capped = DAY / 2, not one and AtCap(day)
    line.day, line.sums.middle = day, middle
    local first = Figures(line.sums, one and ns.EMPTY or Sums(day), ends)
    line.cap:SetShown(capped and ends.honor ~= nil)
    if capped and ends.honor then Look.Say(line.cap, W.AT_CAP, "RIGHT", ends.honor, middle) end
    line.record.Put(one and 0 or day.won, one and 0 or day.lost, "LEFT", 0, middle)
    Look.Say(line.name, day.name, "LEFT", style.day, middle, first - 10 - style.day, 11)
end

-- How a row is called where the list has no other place for it: a battleground as it is spoken, a quest and how often it was
-- handed in, whom a duel was with.
local function Name(row, style)
    if row.kind == "bg" then return Totals.Short(row.name, row.entry.key) end
    if row.kind == "duel" and not style.art and row.entry then
        local its = row.entry
        return its.who and ns.GroupText.Firsts({ its.who })[1] or its.class and ns.Share.Who({ class = its.class })
            or W.UNKNOWN
    end
    if row.times and row.times > 1 then return W.TIMES:format(row.name, row.times) end
    return row.name
end

-- capped: its day has told already that it gave no honor; dated: the days are not told, it has its own.
local function PutRow(line, row, style, ends, from, lit, capped, dated)
    local game, middle, its = row.kind == "bg", BODY / 2, row.entry or ns.EMPTY
    local duel = row.kind == "duel" and not style.art and row.entry ~= nil
    local bright = not (game or duel) or row.on or its.result == "won"
    local words, color = Ended(row)
    line.row = row
    line.Ground(WIDE, BODY, lit, true)
    line.edge:SetShown(game or duel)
    Look.Tint(line.edge, (row.on or its.result == "won" or its.result == "lost") and color or Look.GRAY)
    local face = style.art and (game and its.key or (row.kind == "world" or row.kind == "quest") and row.kind
        or row.kind == "duel" and "world") or nil
    if face then line.painting.Put(face, "row", EDGE, 0, STRIP, BODY, bright and 1 or 0.55) else line.painting.Hide() end
    -- Over that of a quest the mark of one who has some, as on the Summary; what came in other ways has a sign alone.
    line.icon:Hide()
    if face == "quest" then
        Look.Cut(line.icon, Art.QUEST)
    elseif style.art and (not face or row.kind == "duel") then
        Look.Icon(line.icon, Art.KINDS[row.kind])
    end
    if ns.Minimal() then line.icon:Hide() end

    -- That there were no kills is told of a game played to its end alone; of one that could give no honor, that this was so.
    local whole = game and its.games and its.result ~= "left"
    local full = Capped(row) and ends.honor ~= nil
    local function Some(figure) return figure > 0 and figure or nil end
    local found = { kills = whole and row.kills or Some(row.kills), deaths = game and its.deaths or Some(row.deaths),
        damage = its.damage, honor = not full and (whole and row.honor or Some(row.honor)) or nil, points = Some(row.points),
        rep = Some(row.rep) }
    line.figures.middle = middle
    local timed = row.entry ~= nil and not row.on
    local first = math.min(from, Figures(line.figures, found, ends, timed))
    line.cap:SetShown(full and not capped)
    if full and not capped then Look.Say(line.cap, W.AT_CAP, "RIGHT", ends.honor, middle) end

    line.clock:SetShown(timed)
    if timed then
        local at = dated and Dates.DateShort(its.day) or Dates.Clock(row.at)
        if its.late and not dated then at = W.BEFORE_TIME:format(at) end
        first = from + CLOCK - Look.Say(line.clock, at, "RIGHT", from + CLOCK, middle)
    end
    line.place:SetShown(duel)
    if duel then
        Look.Say(line.place, ns.char.names[its.key] or "", "LEFT", style.place, middle, first - 6 - style.place, 11)
    end
    local some = row.won + row.lost > 0 and (not row.entry or row.kind == "duel" and not duel)
    line.score:SetShown(game or duel)
    if some then line.record.Put(row.won, row.lost, "LEFT", style.score or 0, middle) else line.record.Hide() end
    if game or duel then
        local score = its.score and its.result ~= "left" and not row.on
        Look.Tone(line.score, color)
        Look.Say(line.score, score and Totals.Score(its.score[1], its.score[2]) or words, "LEFT", style.score, middle,
            (duel and style.place or first) - 6 - style.score, 11)
        first = style.score
    end
    line.name:SetShown(style.name ~= nil)
    if style.name then
        local called = Name(row, style)
        local _, cut = Look.Say(line.name, called, "LEFT", style.name, middle, (some and style.score
            or first) - 6 - style.name, 11)
        -- One too long for that gets the room of the time too, which is told under the pointer then.
        if cut and line.clock:IsShown() and not (some or line.score:IsShown()) then
            line.clock:Hide()
            Look.Say(line.name, called, "LEFT", style.name, middle, from - 6 - style.name, 10)
        end
    end
    for _, text in ipairs({ line.name, line.figures.kills, line.figures.deaths, line.figures.damage, line.figures.honor,
        line.figures.points, line.figures.rep }) do Look.Tone(text, bright and Look.CREAM or Look.PALE) end
    if duel and its.class then Look.Tone(line.name, ns.Share.Tone(its)) end
end

------------------------------------------------------------------ the list

-- The rows of all days with the most of one figure first, the newer one first of two that have as much; those without any
-- are left out.
local function Most(days, key)
    local rows = {}
    for _, day in ipairs(days) do
        for _, row in ipairs(day.rows) do
            local figure = key == "damage" and (row.entry or ns.EMPTY).damage or row[key] or 0
            if row.entry and figure > 0 then rows[#rows + 1] = { row = row, figure = figure } end
        end
    end
    table.sort(rows, function(a, b)
        if a.figure ~= b.figure then return a.figure > b.figure end
        if a.row.at ~= b.row.at then return a.row.at > b.row.at end
        return a.row.number > b.row.number
    end)
    for i, its in ipairs(rows) do rows[i] = its.row end
    return rows
end

-- The list on its page; Pick(row): a click on one of its rows. Given back: Fill(days, kind, picked) puts what there is in it
-- (PageTotals.History), by which kind of list (STYLES), and lights the row of the entry picked, by its number; Find() brings
-- that row into view as it is filled next; Reset() leaves it at its top, day by day; Empty() lets go of what is in it, as
-- the window is closed.
function HistoryList.New(page, Pick)
    -- The pieces it is drawn with, as many as are in view at most; items: the days' lines and the rows, from the top down.
    local list = { days = {}, rows = {}, items = {}, heads = {}, sums = { middle = SUM } }
    local style, ends, from, lit, seek, top, sort, now = STYLES.all, {}, 0, nil, false, false, nil, nil

    -- The pieces for what is in view, put where it stands in the whole.
    local function Draw(offset)
        local day, row = 0, 0
        for _, item in ipairs(list.items) do
            if item.at + item.high > offset and item.at < offset + HIGH then
                local line
                if item.row then
                    row = row + 1
                    list.rows[row] = list.rows[row] or NewRow(list.pane.content, Pick)
                    line = list.rows[row]
                    Look.Place(line, 0, item.at, WIDE, BODY)
                    PutRow(line, item.row, style, ends, from, lit ~= nil and item.row == lit, item.capped, sort ~= nil)
                else
                    day = day + 1
                    list.days[day] = list.days[day] or NewDay(list.pane.content)
                    line = list.days[day]
                    Look.Place(line, 0, item.at, WIDE, DAY)
                    PutDay(line, item.day, style, ends)
                end
                line:Show()
            end
        end
        for i = day + 1, #list.days do list.days[i]:Hide() end
        for i = row + 1, #list.rows do list.rows[i]:Hide() end
    end

    -- A column's head: what is in it, since when that is counted where it is not from the log's first day on, and what a
    -- click does.
    local function TellHead(key)
        local lines, young = { W.HEAD_TIPS[key][1], W.HEAD_TIPS[key][2], long = true }, YOUNG[key]
        local since = ns.char.wild.from
        if since and (young == true or young and young[now]) then
            lines[3] = W.COUNTED_SINCE:format(Dates.Date(ns.Game.DayOf(since)))
        end
        lines[#lines + 1] = { sort == key and W.BY_DAY or W.MOST_FIRST, tone = Look.GRAY }
        return lines
    end
    list.record, list.since = Controls.Record(page, Look.LARGE), Look.Write(page, Look.PLAIN, Look.COLD)
    for _, key in ipairs(ORDER) do
        local head = Look.Write(page, Look.SMALL, Look.COLD)
        head.over = Look.Over(page, function() return TellHead(key) end, function()
            Look.Sound("IG_CHARACTER_INFO_TAB")
            sort, top = sort ~= key and key or nil, true
            ns.Redraw()
        end)
        function head.over.Light(on) Look.Tone(head, on and Look.WHITE or sort == key and Look.GOLD or Look.COLD) end
        list.heads[key], list.sums[key] = head, Look.Write(page, Look.PLAIN, Look.GOLD)
    end
    list.pane = ns.ScrollPane.New(page, Look.LEFT, WIDE, WHEEL, Draw)
    list.pane.Put(TOP, HIGH)

    -- What all of its days have together, under the heads: their games won and lost, since when, and the sums.
    local function PutSum(days)
        local sum = PageTotals.Sum(days)
        -- All in one size: as large as the longest of them can be in its column; the first may reach out of its own to the
        -- left, where the rows have their time.
        local size, begin = Look.PLAIN, from
        for turn = 1, 2 do
            local first = true
            for _, key in ipairs(ORDER) do
                local text, figure = list.sums[key], ends[key] and (sum[key] or 0) > 0 and sum[key] or nil
                text.size = turn == 1 and Look.PLAIN or size
                local long, _, small = Controls.Count(text, figure, "RIGHT", Look.LEFT + (ends[key] or 0), SUM,
                    ROOM[key] - 6 + (first and FREE or 0), 10)
                size = math.min(size, small or size)
                if ends[key] then
                    if first then begin = math.min(from, ends[key] - long) end
                    first = false
                end
            end
        end
        -- What stands beside the record begins where the days' names do, unless that is too long.
        local long = list.record.Put(sum.won, sum.lost, "LEFT", Look.LEFT, SUM)
        local at = long > 0 and math.max(style.day, long + 12) or 0
        list.begins = Look.LEFT + at
        list.since:SetShown(sum.many > 0)
        if sum.many > 0 then
            Look.Say(list.since, W.SINCE:format(Dates.DateShort(ns.Game.DayOf(ns.char.since or ns.Game.Time()))), "LEFT",
                list.begins, SUM, begin - at - 10, 11)
        end
    end

    -- What stands in it, from the top down, how high that is, and the columns it has: worked out anew only where it is of
    -- other days, of another kind or in another order than it was last (made), as there may be thousands of rows.
    local made, height = {}, 0
    local function Arrange(days)
        local has, items = {}, {}
        list.items, height = items, 0
        for _, day in ipairs(days) do
            local capped = AtCap(day)
            for _, row in ipairs(day.rows) do
                local its = row.entry or ns.EMPTY
                for _, key in ipairs({ "kills", "honor", "points", "rep", "deaths" }) do
                    has[key] = has[key] or row[key] > 0
                end
                has.deaths, has.damage = has.deaths or its.deaths ~= nil, has.damage or its.damage ~= nil
                has.honor = has.honor or capped
            end
        end
        ends, from = Columns(style, has)
        if sort and not ends[sort] then sort = nil end
        if sort then
            for _, row in ipairs(Most(days, sort)) do
                items[#items + 1] = { at = height, high = ROW, row = row }
                height = height + ROW
            end
        else
            for i, day in ipairs(days) do
                local capped = #day.rows > 1 and AtCap(day)
                height = height + (i > 1 and APART or 0)
                items[#items + 1] = { at = height, high = DAY, day = day }
                height = height + DAY
                for _, row in ipairs(day.rows) do
                    items[#items + 1] = { at = height, high = ROW, row = row, capped = capped }
                    height = height + ROW
                end
            end
        end
        made = { days = days, style = style, sort = sort }
    end

    function list.Fill(days, kind, picked)
        style, now = STYLES[kind == "all" and ns.Minimal() and "bare" or kind], kind
        lit = picked and PageTotals.Row(days, picked) or nil
        if days ~= made.days or style ~= made.style or sort ~= made.sort then Arrange(days) end
        for key, head in pairs(list.heads) do
            local right = days[1] and ends[key]
            head:SetShown(right ~= nil)
            head.over:SetShown(right ~= nil)
            if right then
                local long = Look.Say(head, W.HEADS[key], "RIGHT", Look.LEFT + right, HEAD, ROOM[key] - 6, 9)
                head.over.Put(Look.LEFT + right - long - 5, HEAD - 10, long + 10, 30)
                head.over.Light(head.over:IsMouseOver())
            end
        end
        PutSum(days)
        local offset = top and 0 or nil
        if seek and lit then
            for _, item in ipairs(list.items) do
                if item.row == lit then offset = item.at - (HIGH - ROW) / 2 end
            end
        end
        seek, top = false, false
        list.pane.Set(height, offset)
    end
    function list.Find() seek, sort = true, nil end
    function list.Reset() seek, top, sort = false, true, nil end
    function list.Empty() made, list.items = {}, {} end
    function list.Sorted() return sort end
    return list
end
