local _, ns = ...
if not ns.NAME then return end

-- The first page. Over it how he has done in all battlegrounds together: the games won and lost, the share of them won, and
-- his last ones, a stroke up for a win and one down for a loss. Under that a row for each battleground, played or not, then
-- one for World PVP and one for all quests, each over its painting: its name, the games won and lost, or World PVP's kills,
-- the honor and the Rank Points it brought, and how many of its marks of honor he has; under a battleground's name how its
-- side thinks of him, under the quests the weeks of the Field of Honor, and on the painting whether there is a Call to Arms
-- for it this week, and how many of his guild, communities and friends are up for it now. The games are all there ever were,
-- by the game's own count; the honor and the Rank Points those since the log began, but the quests' all there were, as is
-- told under the pointer. A click on a row opens its own page (DetailPage.lua). At the character's feet stands his rank
-- (RankCaption.lua).

local SummaryPvp = {}
ns.SummaryPvp = SummaryPvp
local W, Game, Look, Controls, Art, Totals, PageTotals, Dates, GroupRows = ns.W, ns.Game, ns.Look, ns.Controls, ns.Art,
    ns.Totals, ns.PageTotals, ns.Dates, ns.GroupRows

local WIDE = Look.RIGHT - Look.LEFT
local ABOVE, HEADS, TOP = 92, 142, 156              -- the middles of the games of all and of the heads, the first row's top
local ALONE, FIRST = Look.FIRST, Look.TOP           -- the heads' and the first row's where there is nothing over them
local HIGH, MOST, GAP = 64, 78, 6                   -- a row's height, the most it may be, and between two of them
local FACE, SIGN, MANY = 122, 56, 15                -- how far a row's painting reaches; the middle of a sign on it, and
                                                    -- from its corner that of the number of those up for it
local NAME, BAR = 112, 84                           -- where the names begin; how long the bar of a standing is
local NEAR, ALSO, AFTER = 12, 14, 16                -- in the minimal view: where the names begin; from the bar's end to the
                                                    -- Call to Arms beside it; from a name to that number
local UNDER = 34                                    -- from his rank to the last games under it there
local GAMES, LEAST, WORDS = 253, 0.5, 66            -- the middle of the games won and lost; no smaller than such a share;
                                                    -- and the room for words in their place
local KILLS, BELOW = 6, 5                           -- from the kills to their word, and how much lower that stands
local HONOR, POINTS, MARK, MARKS = 362, 442, 464, 497   -- the right ends of the figures, the mark's left, its count's right
local ENDS = { honor = HONOR, points = POINTS, marks = MARKS }
local SIZE, BESIDE, COUNT = 14, 5, 30               -- a mark's size, from there to its count, and the most room for that
local TICK, STEP, STROKE = 8, 12, 13                -- one of the last games: how wide, one to the next, how high
local LATELY, FEWER = 20, 5                         -- so many of them; so many fewer where the games of all need the room
local GLOW, BRIGHT = 0.10, 0.24                     -- how strong the light around a row is, and under the pointer
local PIP, WEEK = 7, 8.5                            -- a week of the Field of Honor, and from one to the next
local TOLD = 10                                     -- so many lines in the tooltip of one
local NAMES = { honor = W.HONOR, points = W.POINTS }  -- the columns' heads
local DONE, OPEN = { 1, 0.6, 0.24 }, { 1, 1, 1 }
local page, record, share, won, lately, ruler, latest
local near = ns.EMPTY                               -- the groups there are now that he could get together with
local heads, rows, ticks = {}, {}, {}

-- "December 18", the day the log began.
local function Began() return Dates.Date(Game.DayOf(ns.char.since or Game.Time())) end

------------------------------------------------------------------ what a row tells

-- All his games of a battleground there ever were, by the game's own count: won and lost; where it has none, or fewer than
-- the log knows, those.
function SummaryPvp.Games(its)
    local many, played = Game.GamesOf(its.key)
    if played and played >= its.won + its.lost and many >= its.won then return many, played - many end
    return its.won, its.lost
end

-- What there was since the log began, where that is not all: "Since December 18", "15–25"; and the games left early.
local function Lately(lines, its, wins, losses)
    if its.won + its.lost > 0 and its.won + its.lost < wins + losses then
        lines[#lines + 1] = { W.SINCE:format(Began()), Totals.Score(its.won, its.lost) }
    end
    if its.left > 0 then lines[#lines + 1] = { W.LEFT, ns.Thousands(its.left) } end
end

-- Of a battleground, under the pointer.
local function TellField(field)
    local lines = { field.name }
    Lately(lines, field, SummaryPvp.Games(field))
    if field.key == Game.POINTLESS then lines[#lines + 1] = { W.POINTS, W.NONE } end
    if Game.CallToArms()[field.key] then lines[#lines + 1] = { W.CALLED .. ": " .. W.CALLED_TIP, tone = Look.GOLD } end
    return lines
end

-- Of a battleground's reputation: its name, the standing and how far into it, and what is left to the next.
local function Standing(its)
    local force = its and not its.behind and Game.Reputation(its.key)
    if not force then return nil end
    local lines = { force.name or W.REPUTATION }
    lines[2] = force.of > 0 and { force.word, W.PART:format(ns.Thousands(force.have), ns.Thousands(force.of)) } or force.word
    if force.of > 0 and force.next then
        lines[3] = W.LEFT_TO:format(ns.Thousands(math.max(0, force.of - force.have)), force.next)
    end
    return lines
end

-- Of a figure: what it is, of what, and since when.
local function Figure(its, key)
    if not its or its[key] == 0 then return nil end
    if key == "marks" then
        local item = Game.MARKS[its.key]
        return { item and ns.Character.ItemName(item) or W.HEAD_TIPS.marks[1], W.HAVE_MARKS:format(ns.Thousands(its.marks)) }
    end
    local day = Began()
    local earned = its.key == "quest" and W.EARNED_QUESTS or its.key == "other" and W.EARNED_OTHER:format(day)
        or W.EARNED:format(its.name, day)
    local words = key == "honor" and W.EACH_HONOR or W.EACH_POINTS
    return { words:format(ns.Thousands(its[key])), earned, key == "points" and W.RAISES or nil }
end

-- Of any other: the Field of Honor by itself; then each quest or place, first what gave the most; and last what the quests
-- from before the log gave.
local function Behind(its)
    local lines, list, honor, points = { its.name }, PageTotals.Behind(its.behind), 0, 0
    if (its.weeks or 0) > 0 then
        local gave = PageTotals.Gave(its.field)
        if gave then lines[2] = { W.FIELD, gave } end
        lines[#lines + 1] = { gave and W.WEEKS_DONE or W.FIELD, (gave and W.OF or W.WEEKS_OF):format(its.weeks, Game.WEEKS) }
    end
    -- A battleground by itself: what it gave, its name not twice.
    if #list == 1 and list[1].name == its.name then
        local one = list[1]
        for _, sum in ipairs({ { W.HONOR, one.honor }, { W.POINTS, one.points }, { W.HEADS.kills, one.kills } }) do
            if sum[2] > 0 then lines[#lines + 1] = { sum[1], ns.Thousands(sum[2]) } end
        end
        return lines
    end
    for i, one in ipairs(list) do
        if i <= TOLD or i == #list and i == TOLD + 1 then
            local gave = PageTotals.Gave(one) or W.DONE
            if one.kills > 0 then
                gave = (one.kills == 1 and W.ONE_KILL or W.KILLS:format(ns.Thousands(one.kills))) .. ", " .. gave
            end
            lines[#lines + 1] = { its.weeks and one.times > 1 and W.TIMES:format(one.name, one.times) or one.name, gave }
        else
            honor, points = honor + one.honor, points + one.points
        end
    end
    if honor + points > 0 then
        lines[#lines + 1] = { W.MORE_OF:format(#list - TOLD), PageTotals.Gave({ honor = honor, points = points }) }
    end
    if its.key == "quest" then
        local earlier, day = PageTotals.Earlier()
        if PageTotals.Gave(earlier) then lines[#lines + 1] = { W.BEFORE:format(day), PageTotals.Gave(earlier) } end
    end
    if not lines[2] then lines[2], lines.long = its.weeks and W.QUESTS_TIP or W.WORLD_TIP, true end
    return lines
end

-- Of any row, for its own page too; and of a row, with who is up for it now under its name.
function SummaryPvp.Tell(its) return its.behind and Behind(its) or TellField(its) end
local function TellRow(its)
    local lines = SummaryPvp.Tell(its)
    for i, one in ipairs(GroupRows.Up(near, its.key)) do table.insert(lines, 1 + i, one) end
    return lines
end

-- What stands in the place of the games won and lost where there are none of either: how many there were, a draw or such
-- whose end nobody told; else how many were left early; else that there was none. Of the world its kills, and so many they
-- are; of it and the quests, where there was nothing yet; nil for none.
local function Instead(its)
    local wins, losses = SummaryPvp.Games(its)
    if wins + losses > 0 then return nil end
    local kills = its.key == "world" and PageTotals.InWorld(its.kills) or 0
    if kills > 0 then return kills == 1 and W.ONE_KILL or W.KILLS:format(ns.Thousands(kills)), kills end
    local played = its.games - its.left
    if played > 0 then return played == 1 and W.ONE_GAME or W.MANY_GAMES:format(ns.Thousands(played)) end
    if its.left > 0 then return W.MANY_LEFT:format(its.left) end
    if its.behind then return its.honor + its.points + (its.weeks or 0) == 0 and W.NONE_YET or nil end
    return W.UNPLAYED
end
SummaryPvp.Instead = Instead

------------------------------------------------------------------ a row

-- A piece over a row that tells of a part of it, Tip() its tooltip: a click on it is the row's, and the row stays lit under
-- it.
local function Over(row, Tip)
    local over = Look.Over(row, Tip, row.Open)
    function over.Light(on) row.Light(on or row:IsMouseOver()) end
    return over
end

local function Row(i)
    if rows[i] then return rows[i] end
    local row = CreateFrame("Button", nil, page)
    rows[i] = row
    row.glow = Look.Glow(page, "BACKGROUND", i - 1, Look.WHITE, GLOW)
    row.plate = Look.Flat(row, "BACKGROUND", -8, Look.WHITE, 0.035)
    row.light = Look.Flat(row, "BACKGROUND", -7, Look.WHITE, 0.05)
    row.painting = Look.Painting(row, "BACKGROUND", -6, 0.5)
    row.sign, row.dark = Look.Picture(row, nil, "BACKGROUND", -3), Look.Glow(row, "BACKGROUND", -3, Look.NIGHT, 0.95)
    row.called = Look.Write(row, Look.SMALL, Look.GOLD)
    row.many = Look.Badge(row)
    row.name, row.word = Look.Write(row, Look.LARGE, { 1, 0.98, 0.94 }), Look.Write(row, Look.SMALL, Look.COLD)
    row.back, row.fill = Look.Flat(row, "ARTWORK", 0, Look.WHITE, 0.13), Look.Flat(row, "ARTWORK", 1, Look.WHITE, 0.9)
    row.record, row.none = Controls.Record(row, Look.BIG), Look.Write(row, Look.SMALL, Look.PALE)
    row.kills, row.kill = Look.Write(row, Look.BIG, Look.CREAM), Look.Write(row, Look.SMALL, Look.COLD)
    -- A click opens its own page, where it has one.
    function row.Open()
        if not ns.DetailPage.Has(row.its) then return end
        Look.Sound("IG_CHARACTER_INFO_TAB")
        ns.DetailPage.Pick(row.its.key)
        ns.Redraw()
    end
    row.figures, row.overs, row.mark = {}, {}, Look.Picture(row, nil, "ARTWORK")
    for _, key in ipairs({ "honor", "points", "marks" }) do
        row.figures[key] = Look.Write(row, Look.PLAIN, Look.CREAM)
        row.overs[key] = Over(row, function() return Figure(row.its, key) end)
    end
    row.standing = Over(row, function() return Standing(row.its) end)
    row.weeks = {}
    for week = 1, Game.WEEKS do row.weeks[week] = Look.Picture(row, Art.WEEK, "ARTWORK") end
    Look.Tip(row, function() return row.its and TellRow(row.its) end)
    function row.Light(on)
        row.light:SetShown(on)
        Look.Tint(row.glow, Art.Face(row.its.key).glow, ns.Minimal() and 0 or on and BRIGHT or GLOW)
    end
    row:RegisterForClicks("LeftButtonUp")
    ns.Script(row, "OnClick", row.Open)
    return row
end

-- Where the names begin: at the row's left end, where there is no painting.
local function First() return ns.Minimal() and NEAR or NAME end

-- What is under its name: the word for its reputation and how far that is to the next one, or the weeks of the Field of
-- Honor. Whether there is any.
local function Under(row, its, middle, room)
    local force, weeks = not its.behind and Game.Reputation(its.key) or nil, (its.weeks or 0) > 0 and its.weeks or nil
    local first = First()
    row.word:SetShown(force ~= nil or weeks ~= nil)
    row.back:SetShown(force ~= nil)
    row.standing:SetShown(force ~= nil)
    local far = force and (force.of > 0 and math.min(1, force.have / force.of) or 1) or 0
    row.fill:SetShown(far > 0)
    if row.word:IsShown() then
        local tone = force and Look.Standing(force.level) or Look.COLD
        local long = Look.Say(row.word, force and force.word or W.FIELD, "LEFT", first, middle + 10, room, 9)
        Look.Tone(row.word, tone)
        Look.Tint(row.fill, tone, 0.9)
        if force then row.standing.Put(first - 4, middle + 1, math.max(BAR, long) + 8, 26) end
    end
    Look.Place(row.back, first, middle + 20, BAR, 3)
    Look.Place(row.fill, first, middle + 20, math.max(1, BAR * far), 3)
    for week, pip in ipairs(row.weeks) do
        pip:SetShown(weeks ~= nil)
        if weeks then
            local got = week <= weeks
            Look.Tint(pip, got and DONE or OPEN, got and 1 or 0.17)
            Look.Place(pip, first - 1 + (week - 1) * WEEK, middle + 18, PIP, PIP)
        end
    end
    return row.word:IsShown()
end

-- The world's kills, as large as the games won and lost over them, with a small word after them; smaller where they are too
-- long for that. None for nil.
local function PutKills(row, kills, middle, at)
    row.kills:SetShown(kills ~= nil)
    row.kill:SetShown(kills ~= nil)
    if not kills then return end
    local figure, word, from = ns.Thousands(kills), W.A_KILL[kills == 1 and 1 or 2], 0
    local function Write(size)
        row.kills.size = size
        local long = Look.Say(row.kills, figure, "LEFT", from, middle) + KILLS
        return long + Look.Say(row.kill, word, "LEFT", from + long, middle + BELOW)
    end
    local size = Look.BIG * at.scale
    local long
    long, size = Look.Fit(size, Write(size), at.wide, Look.PLAIN, Write)
    from = at.games - long / 2
    Write(size)
end

-- In its place; at: where its games stand, how large, and the room for its name (Columns); called: whether there is a
-- Call to Arms for it.
local function Put(row, its, y, high, at, called)
    local middle = high / 2
    row.its = its
    Look.Place(row, Look.LEFT, y, WIDE, high)
    for _, piece in ipairs({ row.plate, row.light }) do Look.Place(piece, 0, 0, WIDE, high) end
    Look.Around(row.glow, Look.LEFT + 125, y + middle, 165, middle + 26)
    row.Light(row:IsMouseOver())
    -- Its painting; over that of the quests the mark of one who has some; what came in other ways has a sign alone.
    local other = its.key == "other"
    if other then row.painting.Hide() else row.painting.Put(its.key, "line", 0, 0, FACE, high, 1) end
    local bare = ns.Minimal()
    row.sign:Hide()
    if other then Look.Icon(row.sign, Art.KINDS.other) elseif its.key == "quest" then Look.Cut(row.sign, Art.QUEST) end
    if bare then row.sign:Hide() end
    Look.Around(row.sign, SIGN, middle, other and 14 or 24)
    row.dark:SetShown(called and not bare)
    row.called:SetShown(called)

    local under = Under(row, its, middle, at.room)
    if called and bare then
        local bar = math.max(under and Look.Long(row.word) or 0, under and BAR or 0)
        Look.Say(row.called, W.CALLED, "LEFT", NEAR + bar + (under and ALSO or 0), middle + 10)
    elseif called then
        Look.Place(row.dark, -30, high - 30, 160, 44)
        Look.Say(row.called, W.CALLED, "LEFT", 8, high - 10, FACE - 16, 9)
    end
    local line = middle - ((under or called and bare) and 9 or 0)
    local long = Look.Say(row.name, its.short, "LEFT", First(), line, at.room, 11)
    row.many.Put(#GroupRows.Up(near, its.key), bare and NEAR + long + AFTER or MANY, bare and line or MANY)
    local wins, losses = SummaryPvp.Games(its)
    row.record.Put(wins, losses, "MIDDLE", at.games, middle, at.scale)
    local none, kills = Instead(its)
    PutKills(row, kills, middle, at)
    row.none:SetShown(none ~= nil and not kills)
    if row.none:IsShown() then Look.Say(row.none, none, "CENTER", at.games, middle, at.wide, 9) end
    for key, right in pairs(ENDS) do
        local figure = its[key] > 0 and its[key] or nil
        long = Controls.Count(row.figures[key], figure, "RIGHT", right, middle, key == "marks" and COUNT or nil, 10)
        row.overs[key]:SetShown(figure ~= nil)
        if figure then
            local from = key == "marks" and at.mark or right - long
            row.overs[key].Put(from - 4, middle - 12, right - from + 8, 24)
        end
    end
    row.mark:SetShown(its.marks > 0)
    if its.marks > 0 then
        Look.Icon(row.mark, Art.Face(its.key).marks)
        Look.Place(row.mark, at.mark, middle - SIZE / 2, SIZE, SIZE)
    end
    row:Show()
end

-- How wide words are in a size; written where nobody sees it.
local function Long(words, size)
    ruler.size = size
    local long = Look.Say(ruler, words, "LEFT", 0, 0)
    ruler:Hide()
    return long
end

-- Where the games of all rows stand, one under another, and how large: between the longest name and the longest figure of
-- honor, less than their full size only where those leave them no room; and the marks, before the longest count of them.
local function Columns(list)
    local name, games, honor, marks, first = BAR, 0, 0, 0, First()
    for _, its in ipairs(list) do
        local wins, losses = SummaryPvp.Games(its)
        name = math.max(name, Long(its.short, Look.LARGE))
        if wins + losses > 0 then
            games = math.max(games, Long(Totals.Score(wins, losses), Look.BIG) + 4)
        end
        honor = math.max(honor, its.honor > 0 and Long(ns.Thousands(its.honor), Look.PLAIN) or 0)
        marks = math.max(marks, its.marks > 0 and Long(ns.Thousands(its.marks), Look.PLAIN) or 0)
    end
    local to = HONOR - honor - 10
    local from = math.min(first + name + 8, to - math.max(games * LEAST, WORDS))
    local scale = games > 0 and math.min(1, (to - from) / games) or 1
    local half = math.max(games * scale, WORDS) / 2
    return { games = math.max(from + half, math.min(GAMES, to - half)), scale = scale, room = from - 8 - first,
        wide = to - from, mark = math.min(MARK, MARKS - math.min(COUNT, marks) - BESIDE - SIZE) }
end

------------------------------------------------------------------ all games together

local function TellAll()
    local lines, its = { W.ALL_FIELDS }, record.its
    lines[2] = { W.CAREER.played, ns.Thousands(its.wins + its.losses) }
    Lately(lines, its, its.wins, its.losses)
    lines[#lines + 1] = { W.TO_CAREER, tone = Look.GRAY }
    return lines
end

-- One of the last games: which, how it ended, and when.
local function TellTick(number)
    local entry = number and ns.char.log[number]
    if not entry then return nil end
    local score = entry.score and Totals.Score(entry.score[1], entry.score[2]) or ""
    local words = (W.RESULTS[entry.result] or W.FINISHED):format(score):gsub(" $", "")
    local at = W.AT_CLOCK:format(Dates.DayShort(entry.day), Dates.Clock(ns.History.When(entry)))
    return { ns.char.names[entry.key] or W.UNKNOWN, { words, at }, { W.SHOW_IT, tone = Look.GRAY } }
end
local function Tick(i)
    local tick = CreateFrame("Button", nil, page)
    tick.art = Look.Flat(tick, "ARTWORK", 0, Look.WHITE)
    function tick.Light(on) Look.Tint(tick.art, tick.tone, on and 1 or 0.85) end
    Look.Tip(tick, function() return TellTick(tick.number) end)
    tick:RegisterForClicks("LeftButtonUp")
    ns.Script(tick, "OnClick", function() ns.OpenGame(tick.number) end)
    ticks[i] = tick
    return tick
end

-- The last games won and lost, the newest at the right end; a stroke up for a win, one down for a loss. As many as there is
-- room for from there on. None in the minimal view, which has a line for each of them (LastGames.lua).
local function Strokes(from)
    local log, last = ns.char.log, {}
    for number = ns.Minimal() and 0 or #log, 1, -1 do
        local entry = log[number]
        local ended = entry.result == "won" or entry.result == "lost"
        if ended and Game.IsField(entry.key) then table.insert(last, 1, number) end
        if #last == LATELY then break end
    end
    while last[1] and Look.RIGHT - #last * STEP - 8 - Long(W.LATELY:format(#last), Look.SMALL) < from do
        for _ = 1, math.min(FEWER, #last) do table.remove(last, 1) end
    end
    for i = 1, math.max(#last, #ticks) do
        local tick, number = ticks[i] or Tick(i), last[i]
        tick:SetShown(number ~= nil)
        if number then
            local up = log[number].result == "won"
            local x = Look.RIGHT - (#last - i) * STEP - TICK
            tick.number, tick.tone = number, up and Look.GREEN or Look.RED
            Look.Place(tick, x - (STEP - TICK) / 2, ABOVE - STROKE - 3, STEP, 2 * STROKE + 6)
            Look.Place(tick.art, (STEP - TICK) / 2, up and 2 or STROKE + 4, TICK, STROKE)
            tick.Light(tick:IsMouseOver())
        end
    end
    lately:SetShown(last[1] ~= nil)
    if last[1] then
        Look.Say(lately, W.LATELY:format(#last), "RIGHT", Look.RIGHT - #last * STEP - 8, ABOVE)
    end
end

-- All games there ever were, those of the rows together, and how he has done of late. Whether there was any.
local function Together(list)
    local its = { wins = 0, losses = 0, won = 0, lost = 0, left = 0 }
    for _, row in ipairs(list) do
        local wins, losses = SummaryPvp.Games(row)
        its.wins, its.losses = its.wins + wins, its.losses + losses
        for _, key in ipairs({ "won", "lost", "left" }) do its[key] = its[key] + row[key] end
    end
    local some = its.wins + its.losses > 0
    record.its = its
    local long, x = record.Put(its.wins, its.losses, "LEFT", Look.LEFT, ABOVE), Look.LEFT
    for _, piece in ipairs({ share, won, record.over }) do piece:SetShown(some) end
    if some then
        x = x + long + 18
        local figure = W.SHARE:format(math.floor(its.wins / (its.wins + its.losses) * 100 + 0.5))
        local wide = Look.Say(share, figure, "LEFT", x, ABOVE - 7)
        wide = math.max(wide, (Look.Say(won, W.SAID.won, "LEFT", x, ABOVE + 11)))
        record.over.Put(Look.LEFT, ABOVE - 22, long + 18 + wide, 44)
        x = x + wide + 14
    end
    Strokes(x)
    return some
end

------------------------------------------------------------------ the page

function SummaryPvp.Make(window)
    page = ns.Stage.Page(window)
    ruler = Look.Write(page, Look.SMALL, Look.GRAY)
    record = Controls.Record(page, Look.GREAT)
    record.over = Look.Over(page, TellAll, function()
        Look.Sound("IG_CHARACTER_INFO_TAB")
        ns.Page("career")
    end)
    share, won = Look.Write(page, Look.LARGE, Look.CREAM), Look.Write(page, Look.SMALL, Look.COLD)
    lately = Look.Write(page, Look.SMALL, Look.COLD)
    for _, key in ipairs({ "honor", "points" }) do
        heads[key] = Look.Write(page, Look.SMALL, Look.COLD)
        heads[key].right = Look.LEFT + ENDS[key]
        heads[key].over = Look.Over(page, function()
            return { NAMES[key], W.SINCE:format(Began()), key == "points" and W.RAISES or nil }
        end)
    end
    ns.RankCaption.Make(page.caption)
    latest = ns.LastGames.New(page.caption)
end

function SummaryPvp.Draw()
    local fields, rest = PageTotals.Summary()
    local list, called, some = {}, Game.CallToArms(), {}
    for _, part in ipairs({ fields, rest }) do
        for _, its in ipairs(part) do
            its.marks = not its.behind and Game.Marks(Game.MARKS[its.key]) or 0
            some.honor, some.points = some.honor or its.honor > 0, some.points or its.points > 0
            list[#list + 1] = its
        end
    end
    local over = Together(list)
    near = ns.Wants("numbers") and ns.Queue.Near(false) or ns.EMPTY
    for key, head in pairs(heads) do
        local y = over and HEADS or ALONE
        head:SetShown(some[key] == true)
        head.over:SetShown(some[key] == true)
        if some[key] then
            local long = Look.Say(head, NAMES[key], "RIGHT", head.right, y)
            head.over.Put(head.right - long - 4, y - 9, long + 8, 18)
        end
    end
    local top, at = over and TOP or FIRST, Columns(list)
    local high = math.min(over and HIGH or MOST, (Look.FOOT - top + GAP) / #list - GAP)
    for i, its in ipairs(list) do Put(Row(i), its, top + (i - 1) * (high + GAP), high, at, called[its.key] == true) end
    for i = 1, #rows do
        if i > #list then rows[i]:Hide() end
        rows[i].glow:SetShown(i <= #list)
    end
    local RankCaption = ns.RankCaption
    RankCaption.Draw()
    if ns.Minimal() then
        latest.Put(RankCaption.FOOT + UNDER, Look.FOOT + RankCaption.TOP - ns.Stage.FIRST)
    else
        latest.Hide()
    end
end

function SummaryPvp.Stage()
    return { x = 234, y = 428, high = 316, ride = true, mount = { 432, 392 }, top = ns.RankCaption.TOP }
end
function SummaryPvp.Show(on) page.Turn(on) end

ns.Pages.Add(SummaryPvp, { key = "summary", side = "pvp", menu = 10, stays = true })

-- Its pieces, for the tests.
function SummaryPvp.Parts()
    return { page = page, record = record, share = share, won = won, lately = lately, ticks = ticks,
        heads = heads, rows = rows, latest = latest }
end
