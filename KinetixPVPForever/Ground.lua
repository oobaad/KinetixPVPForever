local _, ns = ...

-- A battleground's own page (Field.lua): what he plays it for, and with whom. On the stage he stands in it; under him are
-- its name, the games won and lost there ever, how its side thinks of him, what a game won gives and one lost, how he does
-- in one, how long he waits for it, and how he does alone and in a group. At the right are its rewards: a line for each
-- standing its quartermaster asks for, with the pieces for his class, how far that is and how many wins it takes; its marks
-- of honor, what they are turned in for and what they buy; and its week of the Field of Honor, while that is open. A click
-- on a piece puts it on him, and off again. Under that is who of his guild, communities and friends is up for it now, and
-- whom of those online he has played it with, and how that went.

local Ground = {}
ns.Field.VIEWS.bg = Ground
local W, Game, Look, Art, Totals, Goods = ns.W, ns.Game, ns.Look, ns.Art, ns.Totals, ns.Goods
local Rewards, Weekly, Kit, Crews, Queue = ns.Rewards, ns.Weekly, ns.Kit, ns.Crews, ns.Queue

-- On the stage: the middles of the name and of the line of its games; a standing: its left and its right end, the middle of
-- its words; what a game gives: the middle of the heads, of the first line under them, on to the next, and the columns'
-- right ends; and the middles of the two lines of figures, so many to a line.
local NAME, LINE = 382, 418
local STANDS, FAR, BAR = 262, 462, 412
local HEADS, FIRST, NEXT, COLUMNS = 447, 466, 19, { 180, 268, 356, 444 }
local CELLS, EACH = { 512, 552 }, 4
local WIDE = Look.END - Look.SIDE + 4
-- At the right: the middle of the heading, the first line's top, how high one is; its words' room; the pieces: the first
-- one's left, their size, from one to the next at the most; how far a line's writing is from its ends.
local TITLE, TOP, HIGH = 124, 142, 40
local WORDS, PIECES, SIZE, STEP, PAD = 158, 170, 28, 40, 6
local ROOM = Look.RIGHT - Look.LEFT
local FRIENDLY, EXALTED = 5, 8
-- How far it is from the beginning of a standing to that of the next one.
local TAKES = { 3000, 3000, 3000, 3000, 6000, 12000, 21000 }

local view, name, called, record, share, word, far, back, fill, over, standing, gives, facts, more
local ladder, shelf, title, seller, crews, looks     -- shelf: over the lines, for the pieces in them
local rows, pieces = {}, {}
local key, its_                                     -- which battleground, and its row of the Summary
local fitting = ns.Fitting()                        -- what is tried on him here

local function Whole(figure)
    figure = figure and math.floor(figure + 0.5)
    return figure and figure > 0 and figure or nil
end

------------------------------------------------------------------ on the stage

local function Tell()
    local lines, row = ns.Summary.Tell(its_), Totals.Records(key).row
    if row > 1 then table.insert(lines, 2, { W.ROW, ns.Thousands(row) }) end
    lines[#lines + 1] = { W.LEVELS, Game.ROOMS[key][2] < 60 and W.FROM_TO:format(Game.ROOMS[key][2], 60) or "60" }
    lines[#lines + 1] = { W.TOGETHER, tostring(Game.ROOMS[key][1]) }
    return lines
end

local function Standing()
    local force = Game.Reputation(key)
    if not force then return nil end
    local lines = { force.name or W.REPUTATION, force.word }
    if force.of > 0 and force.next then
        lines[2] = { force.word, W.LEFT_TO:format(ns.Thousands(math.max(0, force.of - force.have)), force.next) }
    end
    return lines
end

-- What a game won gives, and one lost: the columns there are, each with its head and the figure of either.
local function Gives()
    local all, points, columns = Totals.Averages(key), {}, {}
    points.won, points.lost = Game.PointsFor(key)
    local function Add(what, head, Of)
        local column = { what = what, head = head, won = all.won and Of(all.won, "won"),
            lost = all.lost and Of(all.lost, "lost") }
        if column.won or column.lost then columns[#columns + 1] = column end
    end
    Add("honor", W.HEADS.honor, function(its) return Whole(its.honor) end)
    -- Alterac Valley gives none, and that stands there.
    Add("points", W.HEADS.points, function(_, result) return points[result] or 0 end)
    Add("rep", W.HEADS.rep, function(its) return Whole(its.rep) end)
    Add("minutes", W.HEADS.minutes, function(its)
        return its.seconds and math.max(1, math.floor(its.seconds / 60 + 0.5))
    end)
    return columns, all
end
local function TellGives(result)
    local all, lines = Totals.Averages(key)[result], { W.A_RESULT[result], long = true }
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

local function DrawGives()
    local columns = Gives()
    for i, right in ipairs(COLUMNS) do
        local column = columns[i]
        for _, text in ipairs(gives[i]) do text:SetShown(column ~= nil) end
        if column then
            Look.Say(gives[i][1], column.head, "RIGHT", right, HEADS)
            for n, result in ipairs({ "won", "lost" }) do
                local figure = column[result]
                gives[i][n + 1]:SetShown(figure ~= nil and figure ~= false)
                if figure then Look.Say(gives[i][n + 1], ns.Thousands(figure), "RIGHT", right, FIRST + (n - 1) * NEXT) end
            end
        end
    end
    local all = Totals.Averages(key)
    for n, result in ipairs({ "won", "lost" }) do
        local y = FIRST + (n - 1) * NEXT
        gives[result]:SetShown(all[result] ~= nil)
        if all[result] then
            Look.Say(gives[result], W.A_RESULT[result], "LEFT", Look.SIDE, y)
            gives[result].over.Put(Look.SIDE - 4, y - NEXT / 2, WIDE, NEXT)
        else
            gives[result].over:Hide()
        end
    end
end

-- What he does in a game there on average, with the most he ever did in one; and how long he waits, how he does alone and in
-- a group, and the most won in a row.
local function DrawFacts()
    local did, games = {}, {}
    local each, of = ns.Career.Average(key)
    local most, queued = Totals.Records(key), Totals.Queued(key)
    for _, what in ipairs({ "kills", "deaths", "damage", "healing" }) do
        if each[what] then
            did[#did + 1] = { figure = each[what], word = W.A_GAMES[what], Tell = function()
                local lines, best = { W.A_GAMES[what], { W.GAMES, ns.Thousands(of[what]) } }, most[what]
                local entry = best and ns.char.log[best]
                if entry then
                    lines[3] = { W.YOUR_BEST, W.AT_CLOCK:format(ns.Thousands(entry[what]), Totals.DateShort(entry.day)) }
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
    local won, lost = ns.Summary.Games(its_)
    local long = record.Put(won, lost, "LEFT", Look.SIDE, LINE)
    local words = won + lost > 0 and W.WON_SHARE:format(math.floor(won / (won + lost) * 100 + 0.5))
        or ns.Summary.Instead(its_)
    share:SetShown(words ~= nil)
    if words then
        long = long + 14
        long = long + Look.Say(share, words, "LEFT", Look.SIDE + (won + lost > 0 and long or 0), LINE + 2)
    end
    return long
end

-- How its side thinks of him: the word for that in its color, how far into it he is, and the bar of that.
local function Stand()
    local force = Game.Reputation(key)
    local through = force and (force.of > 0 and math.min(1, force.have / force.of) or 1) or 0
    for _, piece in ipairs({ word, back, standing }) do piece:SetShown(force ~= nil) end
    far:SetShown(force ~= nil and force.of > 0)
    fill:SetShown(through > 0)
    if not force then return end
    local tone = ns.Liking(force.level)
    Look.Tone(word, tone)
    Look.Tint(fill, tone)
    local long = Look.Say(word, force.word or "", "LEFT", STANDS, BAR)
    if force.of > 0 then
        local words = W.PART:format(ns.Thousands(force.have), ns.Thousands(force.of))
        Look.Say(far, words, "RIGHT", FAR, BAR, FAR - STANDS - long - 8, 11)
    end
    Look.Place(back, STANDS, BAR + 14, FAR - STANDS, 4)
    Look.Place(fill, STANDS, BAR + 14, math.max(1, (FAR - STANDS) * through), 4)
    standing.Put(STANDS - 4, BAR - 12, FAR - STANDS + 8, 34)
end

local function DrawStage()
    local on = Game.CallToArms()[key] == true
    local long = Look.Say(name, its_.name, "LEFT", Look.SIDE, NAME, WIDE - (on and 90 or 0), 24)
    called:SetShown(on)
    if on then long = long + 14 + Look.Say(called, W.CALLED, "LEFT", Look.SIDE + long + 14, NAME + 9) end
    over.Put(Look.SIDE, NAME - 20, math.max(long, Line()), LINE - NAME + 34)
    Stand()
    DrawGives()
    DrawFacts()
end

------------------------------------------------------------------ the rewards

-- How much reputation is still to come to a standing, and how many wins that is by what one has given him so far; nil where
-- the game does not tell, or there is no telling.
local function Left(level)
    local force, won = Game.Reputation(key), Totals.Averages(key).won
    if not force or force.level >= level then return nil end
    local left = math.max(0, force.of - force.have)
    for i = force.level + 1, level - 1 do left = left + TAKES[i] end
    local each = won and won.rep
    return left, each and each > 0 and math.ceil(left / each) or nil
end

-- The lines there are: { kind, name, under, tone, reached, pieces, right, below, Tell, Click } each.
local function Lines(all)
    local lines, by, quests, sold = {}, {}, {}, {}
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
        lines[1] = { kind = "quest", name = W.QUEST, under = quests[1].quest, tone = Look.CREAM, pieces = quests,
            reached = true }
    end
    for level = FRIENDLY, EXALTED do
        if by[level] then
            local left, wins = Left(level)
            local line = { kind = "stand", level = level, name = Game.StandingName(level) or "", pieces = by[level],
                reached = force ~= nil and force.level >= level, tone = ns.Liking(level) }
            if left then
                line.under = wins and W.GO_WINS:format(ns.Thousands(left), Totals.WinsWord(wins))
                    or W.TO_GO_ALONE:format(ns.Thousands(left))
                line.Tell = function()
                    local told = { force.name or W.REPUTATION, { W.TO_GO, ns.Thousands(left) }, long = true }
                    if wins then told[3] = { W.WINS, W.WINS_EACH:format(ns.Thousands(wins),
                        W.GAINED:format(ns.Thousands(Whole(Totals.Averages(key).won.rep)))) } end
                    return told
                end
            end
            lines[#lines + 1] = line
        end
    end
    local many, times, honor, gives_ = Weekly.Turn(key)
    lines[#lines + 1] = { kind = "marks", name = W.MANY_MARKS:format(ns.Thousands(many)), pieces = sold, reached = true,
        tone = many > 0 and Look.CREAM or Look.GRAY, icon = Art.Face(key).marks,
        under = times > 0 and W.TURN_INS[times == 1 and 1 or 2]:format(times, ns.Thousands(honor))
            or gives_ and W.THREE_FOR:format(gives_) or nil,
        Tell = function()
            local told = { Kit.ItemName(Game.MARKS[key]) or W.HEAD_TIPS.marks[1],
                W.HAVE_MARKS:format(ns.Thousands(many)), long = true }
            if gives_ then told[3] = W.TURN_TIP:format(Weekly.MARKS, gives_) end
            return told
        end }
    local week = Weekly.Of(key)
    if week then
        lines[#lines + 1] = { kind = "week", name = W.WEEK_NAME:format(week.week), under = week.words, tone = Look.CREAM,
            reached = true, right = week.state == "ready" and W.TURN_IN or week.state == "open" and W.NOT_ACCEPTED
                or W.OF:format(ns.Thousands(week.have), ns.Thousands(week.need)), warm = week.state == "ready",
            below = Totals.Gave(week), Tell = function() return ns.Quests.TellWeek(week, true) end,
            Click = function()
                Look.Sound("IG_CHARACTER_INFO_TAB")
                ns.Field.Pick("quest")
                ns.Redraw()
            end }
    end
    return lines
end

local function Row(i)
    local row = CreateFrame("Button", nil, ladder)
    Look.Ground(row)
    row.icon, row.check = Look.Picture(row, nil, "ARTWORK"), Look.Picture(row, Art.CHECK, "ARTWORK")
    row.name, row.under = Look.Write(row, Look.PLAIN, Look.CREAM), Look.Write(row, Look.SMALL, Look.COLD)
    row.right, row.below = Look.Write(row, Look.PLAIN, Look.CREAM), Look.Write(row, Look.SMALL, Look.COLD)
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
    piece = ns.Piece(shelf, function()
        local its = piece.its
        local lines = Goods.Tell(its, its.seller, its.place, ns.char.goal == its.id)
        if ns.Seen(its.id) then lines[#lines + 1] = piece.lit and W.OFF_TIP or W.TRY_TIP end
        return lines
    end, function()
        Look.Sound("IG_CHARACTER_INFO_TAB")
        fitting.Try(ns.Gear.Where(piece.its.id), piece.its.id)
        ns.Redraw()
    end)
    piece.mark = Look.Picture(piece, Art.CHECK, "OVERLAY")
    pieces[i] = piece
    return piece
end

-- One line: its words at the left in one line or two, its pieces beside them, or its words at the right.
local function PutRow(i, line, y, n)
    local row = rows[i] or Row(i)
    row.its = line
    Look.Place(row, Look.LEFT, y, ROOM, HIGH)
    row.Ground(ROOM, HIGH, false, i % 2 == 1, 0.16)
    local x, middle, many = PAD, HIGH / 2, #(line.pieces or ns.EMPTY)
    row.icon:SetShown(line.icon ~= nil)
    if line.icon then
        Look.Icon(row.icon, line.icon)
        Look.Around(row.icon, x + 11, middle, 11)
        x = x + 30
    end
    local wide = (many > 0 and WORDS or ROOM - 150) - x
    Look.Tone(row.name, line.reached and line.tone or Look.PALE)
    local long = Look.Say(row.name, line.name, "LEFT", x, line.under and middle - 8 or middle, wide, 11)
    row.under:SetShown(line.under ~= nil)
    if line.under then Look.Say(row.under, line.under, "LEFT", x, middle + 9, wide, 9) end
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
        local seen = ns.Seen(its.id)
        local slot = seen and ns.Gear.Where(its.id)
        piece.Put(Kit.ItemIcon(its.id), Look.LEFT + PIECES + (k - 1) * step, y + (HIGH - SIZE) / 2, SIZE,
            { tone = ns.Tone(its.id), lit = slot ~= nil and fitting.On(slot) == its.id, dim = not line.reached
                and not its.mine,
                ready = Goods.Ready(its), dead = not seen })
        piece.mark:SetShown(its.mine == true)
        Look.Around(piece.mark, SIZE - 5, SIZE - 5, 9)
    end
    row:Show()
    return n
end

------------------------------------------------------------------ the page

function Ground.Make(page, caption)
    ladder, shelf, view = page, Look.Room(page, 1), caption
    over, standing = Look.Over(view, Tell), Look.Over(view, Standing)
    name, called = Look.Write(view, Look.GREAT, { 1, 0.98, 0.94 }), Look.Write(view, Look.SMALL, Look.GOLD)
    record, share = Look.Record(view, Look.BIG), Look.Write(view, Look.PLAIN, Look.PALE)
    word, far = Look.Write(view, Look.PLAIN, Look.CREAM), Look.Write(view, Look.PLAIN, Look.CREAM)
    back, fill = Look.Flat(view, "ARTWORK", 0, Look.WHITE, 0.16), Look.Flat(view, "ARTWORK", 1, Look.WHITE)
    gives = {}
    for i = 1, #COLUMNS do
        gives[i] = { Look.Write(view, Look.SMALL, Look.COLD), Look.Write(view, Look.PLAIN, Look.CREAM),
            Look.Write(view, Look.PLAIN, Look.CREAM) }
    end
    for _, result in ipairs({ "won", "lost" }) do
        gives[result] = Look.Write(view, Look.PLAIN, result == "won" and Look.GREEN or Look.RED)
        gives[result].over = Look.Over(view, function() return TellGives(result) end)
    end
    facts, more = ns.Facts(view), ns.Facts(view)
    title, seller = Look.Write(ladder, Look.LARGE, Look.GOLD), Look.Write(ladder, Look.SMALL, Look.COLD)
    looks = Crews.Looks(ladder)
    crews = Crews.List(ladder, W.PLAY_WITH, W.NOBODY_UP, function()
        Look.Sound("IG_MAINMENU_OPTION_CHECKBOX_ON")
        Queue.Say()
        ns.Redraw()
    end, function()
        local tip = ns.Speak.Can() and W.TELL_TIP or W.TELL_FIELD_TIP
        return { ("\"%s\""):format(Queue.Words()), tip, W.TELL_INV, long = true }
    end)
end

function Ground.Draw(its, right)
    key, its_ = its.key, its
    DrawStage()
    local mine = Queue.Mine()
    Crews.Fresh()
    looks.Put(key, right, Look.FIRST - 1, mine)

    local class, set = Kit.Class(), (ns.Wares.Mine())
    local list, n = Lines(class and Goods.All(class, set) or ns.EMPTY), 0
    Look.Say(title, W.REWARDS, "LEFT", Look.LEFT, TITLE)
    local who, where = Rewards.Seller(key)
    seller:SetShown(who ~= nil)
    if who then Look.Say(seller, W.WITH_PLACE:format(who, where or ""), "RIGHT", Look.RIGHT, TITLE + 1) end
    for i, line in ipairs(list) do n = PutRow(i, line, TOP + (i - 1) * HIGH, n) end
    for i = #list + 1, #rows do rows[i]:Hide() end
    for i = n + 1, #pieces do pieces[i]:Hide() end
    crews.Put(Crews.For(key, mine), mine, TOP + #list * HIGH + 26, Look.FOOT, { key = key,
        words = Queue.CanSay() and W.TELL or nil })
end

function Ground.Stage()
    local wear, empty = fitting.Wear()
    return { place = key, x = 234, y = 338, high = 241, wear = wear, empty = empty, top = NAME }
end
function Ground.Off() fitting.Clear() end

function Ground.Parts()
    return { view = view, name = name, called = called, record = record, share = share, word = word, far = far, back = back,
        fill = fill, over = over, standing = standing, gives = gives, facts = facts, more = more, title = title,
        seller = seller, looks = looks.chip, rows = rows, pieces = pieces, crews = crews, fitting = fitting }
end
