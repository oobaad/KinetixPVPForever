local _, ns = ...
if not ns.NAME then return end

-- A battleground's own page (DetailPage.lua): what he plays it for, and with whom. On the stage he stands in it; under
-- him are its name, the games won and lost there ever, how he does in one, how long he waits for it, and how he does
-- alone and in a group. At the right are its rewards: what a game won gives, and one lost; a line for each standing its
-- quartermaster asks for, with the pieces for his class, how far that is and how many wins it takes, the next one with
-- the bar of that; its marks of honor, what they are turned in for and what they buy; and its week of the Field of Honor,
-- while that is open. A click on a piece puts it on him, and off again. Under that is who of his guild, communities and
-- friends is up for it now, and whom of those online he has played it with, and how that went.

local Ground = {}
ns.DetailPage.VIEWS.bg = Ground
local W, Game, Look, Controls, Art, Totals, PageTotals, Dates, PvpGear = ns.W, ns.Game, ns.Look, ns.Controls, ns.Art,
    ns.Totals, ns.PageTotals, ns.Dates, ns.PvpGear
local ReputationGear, PvpQuests, Character, GroupRows, Queue = ns.ReputationGear, ns.PvpQuests, ns.Character, ns.GroupRows,
    ns.Queue

-- On the stage: the middles of the name, of the line of its games, and of the two lines of figures, so many to a line.
local DetailPage = ns.DetailPage
local NAME, LINE = DetailPage.NAME, DetailPage.LINE
local CELLS, EACH = { DetailPage.CELLS, DetailPage.CELLS + DetailPage.DOWN }, DetailPage.EACH
local WIDE = Look.END - Look.SIDE
-- At the right: the middle of the heading, the first line's top, how high one is; its words' room; the pieces: the first
-- one's left, their size, from one to the next at the most; how far a line's writing is from its ends.
local TITLE, TOP, HIGH = DetailPage.TITLE, DetailPage.TOP, 40
local WORDS, PIECES, SIZE, STEP, PAD = 172, 184, 28, 40, 8
-- What a game gives: how high such a line is, the right ends of its figures, and from there to what each is of.
local LOW, GIVEN, UNIT = 27, { 208, 290, 402, 466 }, 4
local ROOM = Look.RIGHT - Look.LEFT
local FRIENDLY, EXALTED = 5, 8
-- How far it is from the beginning of a standing to that of the next one.
local TAKES = { 3000, 3000, 3000, 3000, 6000, 12000, 21000 }

local view, name, called, record, share, over, facts, more
local ladder, shelf, title, seller, crews, looks     -- shelf: over the lines, for the pieces in them
local rows, pieces = {}, {}
local key, its_                                     -- which battleground, and its row of the Summary
local fitting = ns.TryOn.New()                        -- what is tried on him here

local function Whole(figure)
    figure = figure and math.floor(figure + 0.5)
    return figure and figure > 0 and figure or nil
end

------------------------------------------------------------------ on the stage

local function Tell()
    local lines, row = ns.SummaryPvp.Tell(its_), PageTotals.Records(key).row
    if row > 1 then table.insert(lines, 2, { W.ROW, ns.Thousands(row) }) end
    lines[#lines + 1] = { W.LEVELS, Game.ROOMS[key][2] < 60 and W.FROM_TO:format(Game.ROOMS[key][2], 60) or "60" }
    lines[#lines + 1] = { W.TOGETHER, tostring(Game.ROOMS[key][1]) }
    return lines
end

-- What a game won gives, and one lost: the columns there are: { what, won, lost } each.
local function Gives()
    local all, points, columns = PageTotals.Averages(key), {}, {}
    points.won, points.lost = Game.PointsFor(key)
    local function Add(what, Of)
        local column = { what = what, won = all.won and Of(all.won, "won"), lost = all.lost and Of(all.lost, "lost") }
        if column.won or column.lost then columns[#columns + 1] = column end
    end
    Add("honor", function(its) return Whole(its.honor) end)
    -- Alterac Valley gives none, and that stands there.
    Add("points", function(_, result) return points[result] or 0 end)
    Add("rep", function(its) return Whole(its.rep) end)
    Add("minutes", function(its) return its.seconds and math.max(1, math.floor(its.seconds / 60 + 0.5)) end)
    return columns, all
end
local function TellGives(result)
    local all, lines = PageTotals.Averages(key)[result], { W.A_RESULT[result], long = true }
    if not all then return nil end
    if Whole(all.honor) then lines[2] = { W.HONOR_AVERAGE, ns.Thousands(Whole(all.honor)) } end
    local won, lost = Game.PointsFor(key)
    if won then
        lines[#lines + 1] = { W.POINTS_WEEK, ns.Thousands(result == "won" and won or lost) }
    else
        lines[#lines + 1] = W.NO_POINTS:format(its_.name)
    end
    if Whole(all.rep) then
        local force = Game.Reputation(key)
        lines[#lines + 1] = { force and force.name or W.REPUTATION, W.GAINED:format(ns.Thousands(Whole(all.rep))) }
    end
    lines[#lines + 1] = { W.GAMES, ns.Thousands(all.games) }
    return lines
end

-- What he does in a game there on average, with the most he ever did in one; and how long he waits, how he does alone and in
-- a group, and the most won in a row.
local function DrawFacts()
    local did, games = {}, {}
    local each, of = ns.CareerPvp.Average(key)
    local most, queued = PageTotals.Records(key), PageTotals.Queued(key)
    for _, what in ipairs({ "kills", "deaths", "damage", "healing" }) do
        if each[what] then
            did[#did + 1] = { figure = each[what], word = W.A_GAMES[what], Tell = function()
                local lines, best = { W.A_GAMES[what], { W.GAMES, ns.Thousands(of[what]) } }, most[what]
                local entry = best and ns.char.log[best]
                if entry then
                    lines[3] = { W.YOUR_BEST, W.AT_CLOCK:format(ns.Thousands(entry[what]), Dates.DateShort(entry.day)) }
                end
                return lines
            end }
        end
    end
    if queued.wait then
        games[1] = { figure = Totals.Span(queued.wait), word = W.USUAL_WAIT, Tell = function()
            return { W.USUAL_WAIT, W.WAITED_TIP }
        end }
    end
    if most.row > 1 then
        games[#games + 1] = { figure = most.row, word = W.ROW, Tell = function()
            return { W.ROW, W.IN_FIELD:format(its_.name) }
        end }
    end
    for _, part in ipairs({ "alone", "group" }) do
        local its = queued[part]
        if its then
            games[#games + 1] = { record = its, word = W.QUEUED_AS[part], Tell = function()
                local rate = W.SHARE:format(math.floor(its.won / (its.won + its.lost) * 100 + 0.5))
                return { W.QUEUED_AS[part], { W.IN_SHARE, rate } }
            end }
        end
    end
    local put = { each = EACH, wide = WIDE / EACH, high = 0, rows = true }
    local foot = facts.Put(did, Look.SIDE, CELLS[did[1] and 1 or 2], put)
    more.Put(games, Look.SIDE, ns.Minimal() and did[1] and foot or CELLS[did[1] and 2 or 1], put)
end

-- Under the name the games won and lost there ever were, and the share of those won; how wide that is.
local function Line()
    local won, lost = ns.SummaryPvp.Games(its_)
    local long = record.Put(won, lost, "LEFT", Look.SIDE, LINE)
    local words = won + lost > 0 and W.WON_SHARE:format(math.floor(won / (won + lost) * 100 + 0.5))
        or ns.SummaryPvp.Instead(its_)
    share:SetShown(words ~= nil)
    if words then
        long = long + 14
        long = long + Look.Say(share, words, "LEFT", Look.SIDE + (won + lost > 0 and long or 0), LINE + 2)
    end
    return long
end

local function DrawStage()
    local on = Game.CallToArms()[key] == true
    local long = Look.Say(name, its_.name, "LEFT", Look.SIDE, NAME, WIDE - (on and 90 or 0), 24)
    called:SetShown(on)
    if on then long = long + 14 + Look.Say(called, W.CALLED, "LEFT", Look.SIDE + long + 14, NAME + 9) end
    over.Put(Look.SIDE, NAME - 20, math.max(long, Line()), LINE - NAME + 34)
    DrawFacts()
end

------------------------------------------------------------------ the rewards

-- How much reputation is still to come to a standing, and how many wins that is by what one has given him so far; nil where
-- the game does not tell, or there is no telling.
local function Left(level)
    local force, won = Game.Reputation(key), PageTotals.Averages(key).won
    if not force or force.level >= level then return nil end
    local left = math.max(0, force.of - force.have)
    for i = force.level + 1, level - 1 do left = left + TAKES[i] end
    local each = won and won.rep
    return left, each and each > 0 and math.ceil(left / each) or nil
end

-- The lines there are: { kind, name, under, tone, reached, pieces, right, below, Tell, Click } each; of what a game gives
-- with gives: { figure, what } each, from the first or the second place on; of the next standing with far: how far that is,
-- for its bar, and part: the same in words.
local function Lines(all)
    local lines, by, quests, sold = {}, {}, {}, {}
    local columns, every = Gives()
    for _, result in ipairs({ "won", "lost" }) do
        if every[result] then
            -- "rank points" is too long for the first place: without honor before it that one stays empty.
            local gives = { from = columns[1] and columns[1].what == "points" and 1 or 0 }
            for i, column in ipairs(columns) do gives[i] = { figure = column[result], what = column.what } end
            lines[#lines + 1] = { kind = "game", name = W.A_RESULT[result], reached = true, gives = gives,
                tone = result == "won" and Look.GREEN or Look.RED, Tell = function() return TellGives(result) end }
        end
    end
    for _, its in ipairs(all) do
        if its.key == key and its.standing then
            by[its.standing] = by[its.standing] or {}
            table.insert(by[its.standing], its)
        elseif its.key == key then
            quests[#quests + 1] = its
        elseif its.price and its.price.marks == key and its.key ~= "rank" then
            sold[#sold + 1] = its
        end
    end
    local force = Game.Reputation(key)
    if quests[1] then
        lines[#lines + 1] = { kind = "quest", name = W.QUEST, under = quests[1].quest, tone = Look.CREAM, pieces = quests,
            reached = true }
    end
    local next_
    for level = FRIENDLY, EXALTED do
        if by[level] then
            local left, wins = Left(level)
            local line = { kind = "stand", level = level, name = Game.StandingName(level) or "", pieces = by[level],
                reached = force ~= nil and force.level >= level, tone = Look.Standing(level) }
            if left then
                line.under = wins and W.GO_WINS:format(ns.Thousands(left), Totals.WinsWord(wins))
                    or W.TO_GO_ALONE:format(ns.Thousands(left))
                if not next_ then
                    local whole = force.of
                    for i = force.level + 1, level - 1 do whole = whole + TAKES[i] end
                    next_, line.far = line, whole > 0 and 1 - left / whole or 0
                    line.part = W.PART:format(ns.Thousands(whole - left), ns.Thousands(whole))
                end
                line.Tell = function()
                    local told = { force.name or W.REPUTATION, { force.word, W.PART:format(ns.Thousands(force.have),
                        ns.Thousands(force.of)) }, { W.TO_GO, ns.Thousands(left) }, long = true }
                    if wins then told[4] = { W.WINS, W.WINS_EACH:format(ns.Thousands(wins),
                        W.GAINED:format(ns.Thousands(Whole(PageTotals.Averages(key).won.rep)))) } end
                    return told
                end
            end
            lines[#lines + 1] = line
        end
    end
    local many, times, honor, gives_ = PvpQuests.Turn(key)
    lines[#lines + 1] = { kind = "marks", name = W.MANY_MARKS:format(ns.Thousands(many)), pieces = sold, reached = true,
        tone = many > 0 and Look.CREAM or Look.GRAY, icon = Art.Face(key).marks,
        under = times > 0 and W.TURN_INS[times == 1 and 1 or 2]:format(times, ns.Thousands(honor))
            or gives_ and W.THREE_FOR:format(gives_) or nil,
        Tell = function()
            local told = { Character.ItemName(Game.MARKS[key]) or W.HEAD_TIPS.marks[1],
                W.HAVE_MARKS:format(ns.Thousands(many)), long = true }
            if gives_ then told[3] = W.TURN_TIP:format(PvpQuests.MARKS, gives_) end
            return told
        end }
    local week = PvpQuests.Of(key)
    if week then
        lines[#lines + 1] = { kind = "week", name = W.WEEK_NAME:format(week.week), under = week.words, tone = Look.CREAM,
            reached = true, right = week.state == "ready" and W.TURN_IN or week.state == "open" and W.NOT_ACCEPTED
                or W.OF:format(ns.Thousands(week.have), ns.Thousands(week.need)), warm = week.state == "ready",
            below = PageTotals.Gave(week), Tell = function() return ns.QuestsPage.TellWeek(week, true) end,
            Click = function()
                Look.Sound("IG_CHARACTER_INFO_TAB")
                ns.DetailPage.Pick("quest")
                ns.Redraw()
            end }
    end
    return lines
end

local function Row(i)
    local row = CreateFrame("Button", nil, ladder)
    Controls.Ground(row)
    row.icon, row.check = Look.Picture(row, nil, "ARTWORK"), Look.Picture(row, Art.CHECK, "ARTWORK")
    row.name, row.under = Look.Write(row, Look.PLAIN, Look.CREAM), Look.Write(row, Look.SMALL, Look.COLD)
    row.right, row.below = Look.Write(row, Look.PLAIN, Look.CREAM), Look.Write(row, Look.SMALL, Look.COLD)
    row.back, row.fill = Look.Flat(row, "ARTWORK", 0, Look.WHITE, 0.13), Look.Flat(row, "ARTWORK", 1, Look.WHITE, 0.9)
    row.part = Look.Write(row, Look.SMALL, Look.COLD)
    row.figures, row.units = {}, {}
    for k = 1, #GIVEN do
        row.figures[k], row.units[k] = Look.Write(row, Look.PLAIN, Look.CREAM), Look.Write(row, Look.SMALL, Look.COLD)
    end
    Look.Tip(row, function() return row.its and row.its.Tell and row.its.Tell() end)
    row:RegisterForClicks("LeftButtonUp")
    ns.Script(row, "OnClick", function() if row.its.Click then row.its.Click() end end)
    rows[i] = row
    return row
end

-- A piece in a line; under the pointer what it takes and who has it, and what a click does: only what can be seen on him is
-- tried on.
local function Piece(i)
    local piece
    piece = ns.ItemPicture.New(shelf, function()
        local its = piece.its
        local lines = PvpGear.Tell(its, its.seller, its.place, ns.char.goal == its.id)
        if ns.TryOn.Seen(its.id) then lines[#lines + 1] = piece.lit and W.OFF_TIP or W.TRY_TIP end
        return lines
    end, function()
        Look.Sound("IG_CHARACTER_INFO_TAB")
        fitting.Try(ns.GearPage.Where(piece.its.id), piece.its.id)
        ns.Redraw()
    end)
    piece.mark = Look.Picture(piece, Art.CHECK, "OVERLAY")
    pieces[i] = piece
    return piece
end

-- How high a line is.
local function High(line) return line.gives and LOW or HIGH end

-- What a game gives: each figure with what it is of.
local function PutGives(row, gives, middle)
    for k = 1, #GIVEN do
        local one = gives and gives[k - gives.from]
        local some = one ~= nil and one.figure ~= nil and one.figure ~= false
        row.figures[k]:SetShown(some)
        row.units[k]:SetShown(some)
        if some then
            Look.Say(row.figures[k], ns.Thousands(one.figure), "RIGHT", GIVEN[k], middle)
            Look.Say(row.units[k], W.UNITS[one.what], "LEFT", GIVEN[k] + UNIT, middle + 1)
        end
    end
end
-- How far the next standing is, along the foot of its words; how much higher up those stand.
local function PutBar(row, line)
    row.back:SetShown(line.far ~= nil)
    row.fill:SetShown((line.far or 0) > 0)
    if not line.far then return 0 end
    Look.Tint(row.fill, line.tone, 0.9)
    Look.Place(row.back, PAD, HIGH - 6, WORDS - PAD, 3)
    Look.Place(row.fill, PAD, HIGH - 6, math.max(1, (WORDS - PAD) * line.far), 3)
    return 3
end

-- One line: its words at the left in one line or two, its pieces beside them, or its words at the right.
local function PutRow(i, line, y, n)
    local row, high = rows[i] or Row(i), High(line)
    row.its = line
    Look.Place(row, Look.LEFT, y, ROOM, high)
    row.Ground(ROOM, high, false, i % 2 == 1, 0.16)
    local x, middle, many = PAD, high / 2, #(line.pieces or ns.EMPTY)
    PutGives(row, line.gives, middle)
    local up = PutBar(row, line)
    row.icon:SetShown(line.icon ~= nil)
    if line.icon then
        Look.Icon(row.icon, line.icon)
        Look.Around(row.icon, x + 11, middle, 11)
        x = x + 30
    end
    local wide = (many > 0 and WORDS or ROOM - 150) - x
    Look.Tone(row.name, line.reached and line.tone or Look.PALE)
    local long = Look.Say(row.name, line.name, "LEFT", x, line.under and middle - 8 - up or middle, wide, 11)
    row.under:SetShown(line.under ~= nil)
    if line.under then Look.Say(row.under, line.under, "LEFT", x, middle + 9 - up, wide, 9) end
    row.part:SetShown(line.part ~= nil)
    if line.part then Look.Say(row.part, line.part, "RIGHT", WORDS, middle - 8 - up, wide - long - 8, 9) end
    row.check:SetShown(line.kind == "stand" and line.reached)
    Look.Around(row.check, x + long + 14, middle, 9)
    row.right:SetShown(line.right ~= nil)
    row.below:SetShown(line.right ~= nil and line.below ~= nil)
    if line.right then
        Look.Say(row.right, line.right, "RIGHT", ROOM - PAD, line.below and middle - 8 or middle)
        Look.Tone(row.right, line.warm and Look.BRIGHT or Look.CREAM)
        if line.below then Look.Say(row.below, line.below, "RIGHT", ROOM - PAD, middle + 9) end
    end
    local step = math.min(STEP, (ROOM - PIECES) / math.max(1, many))
    for k, its in ipairs(line.pieces or ns.EMPTY) do
        n = n + 1
        local piece = pieces[n] or Piece(n)
        piece.its = its
        local seen = ns.TryOn.Seen(its.id)
        local slot = seen and ns.GearPage.Where(its.id)
        piece.Put(Character.ItemIcon(its.id), Look.LEFT + PIECES + (k - 1) * step, y + (HIGH - SIZE) / 2, SIZE,
            { tone = ns.ItemPicture.Tone(its.id), lit = slot ~= nil and fitting.On(slot) == its.id,
                dim = not line.reached and not its.mine, ready = PvpGear.Ready(its), dead = not seen })
        piece.mark:SetShown(its.mine == true)
        Look.Around(piece.mark, SIZE - 5, SIZE - 5, 9)
    end
    row:Show()
    return n
end

------------------------------------------------------------------ the page

function Ground.Make(page, caption)
    ladder, shelf, view = page, Look.Room(page, 1), caption
    over = Look.Over(view, Tell)
    name, called = Look.Write(view, Look.GREAT, { 1, 0.98, 0.94 }), Look.Write(view, Look.SMALL, Look.GOLD)
    record, share = Controls.Record(view, Look.BIG), Look.Write(view, Look.PLAIN, Look.PALE)
    facts, more = ns.Stage.Facts(view), ns.Stage.Facts(view)
    title, seller = Look.Write(ladder, Look.LARGE, Look.GOLD), Look.Write(ladder, Look.SMALL, Look.COLD)
    looks = GroupRows.Looks(ladder)
    crews = GroupRows.List(ladder, W.PLAY_WITH, W.NOBODY_UP, function()
        Look.Sound("IG_MAINMENU_OPTION_CHECKBOX_ON")
        Queue.Say()
        ns.Redraw()
    end, function()
        local tip = ns.GuildChat.Can() and W.TELL_TIP or W.TELL_FIELD_TIP
        return { ("\"%s\""):format(Queue.Words()), tip, W.TELL_INV, long = true }
    end)
end

function Ground.Draw(its, right)
    key, its_ = its.key, its
    DrawStage()
    local mine = Queue.Mine()
    GroupRows.Fresh()
    looks.Put(key, right, Look.FIRST - 1, mine)

    local class, set = Character.Class(), (ns.HonorGear.Mine())
    local list, n = Lines(class and PvpGear.All(class, set) or ns.EMPTY), 0
    Look.Say(title, W.REWARDS, "LEFT", Look.LEFT, TITLE)
    local who, where = ReputationGear.Seller(key)
    seller:SetShown(who ~= nil)
    if who then Look.Say(seller, W.WITH_PLACE:format(who, where or ""), "RIGHT", Look.RIGHT, TITLE + 1) end
    local y = TOP
    for i, line in ipairs(list) do
        n = PutRow(i, line, y, n)
        y = y + High(line)
    end
    for i = #list + 1, #rows do rows[i]:Hide() end
    for i = n + 1, #pieces do pieces[i]:Hide() end
    crews.Put(GroupRows.For(key, mine), mine, y + DetailPage.NEXT, Look.FOOT, { key = key,
        words = Queue.CanSay() and W.TELL or nil })
end

function Ground.Stage()
    local wear, empty = fitting.Wear()
    return { place = key, x = 234, y = DetailPage.STAND, high = DetailPage.TALL, wear = wear, empty = empty, top = NAME }
end
function Ground.Off() fitting.Clear() end

function Ground.Parts()
    return { view = view, name = name, called = called, record = record, share = share, over = over, facts = facts,
        more = more, title = title, seller = seller, looks = looks.chip, rows = rows, pieces = pieces, crews = crews,
        fitting = fitting }
end
