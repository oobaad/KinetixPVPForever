local _, ns = ...
if not ns.NAME then return end

-- A dungeon's or raid's own page (DetailPage.lua): what there is to kill, what that has for him, and with whom. On the
-- stage he stands in it; under him are its name, how often he has cleared it, how those it matters to think of him, or
-- how many of a raid's bosses are dead this week and until when; and his times, his gold and his deaths, or, as long as
-- he was never in there, whom it is for. Beside those is what lets him in or further in (Attunements.lua), with how far
-- he is with it, which a click opens on the page Attunements. At the right is a line for each boss: how often he has
-- killed it, how many fights with it were lost, and what it has for his class and role, lit where that is better than
-- what he wears; a mark before its name is lit where it is dead, this week or in the run he is in. Whoever else has
-- something there for him stands under them. A click on a piece puts it on him, and off again. At the foot is who of his
-- guild, communities and friends is up for it now, and whom of those online he has been in there with.

local DungeonPage = {}
ns.DungeonPage = DungeonPage
ns.DetailPage.VIEWS.run = DungeonPage
local W, Game, Look, Controls, Art, Dates = ns.W, ns.Game, ns.Look, ns.Controls, ns.Art, ns.Dates
local Dungeons, RunTotals, Lockouts, Runs, Attunements = ns.Dungeons, ns.RunTotals, ns.Lockouts, ns.Runs, ns.Attunements
local Upgrades, PvpGear, Character, GroupRows, Queue = ns.Upgrades, ns.PvpGear, ns.Character, ns.GroupRows, ns.Queue
local DetailPage = ns.DetailPage

-- On the stage: the middles of the name and of the line under it; what stands at that one's right: its left and its right
-- end, the middle of its words; and the middle of the first line of figures, from line to line, so many to one.
local NAME, LINE = DetailPage.NAME, DetailPage.LINE
local STANDS, FAR, BAR = 262, Look.END, LINE - 2
local CELLS, DOWN, EACH = DetailPage.CELLS, DetailPage.DOWN, DetailPage.EACH
-- What lets him in has the room of two figures: its picture's size, how far over their middle that begins, and from there to
-- the line under its name. In the minimal view it has a line under them: its picture's size there.
local PASS, OVER, UNDER, THING = 30, 8, 17, 22
local WIDE = Look.END - Look.SIDE
-- At the right: the middle of the heading, the first line's top, how high one is; where a line's mark stands, and where its
-- name begins with one and without; the right ends of the two figures, and where the pieces begin: their size, from one to
-- the next at the most. How far a turn of the wheel goes; how high the words are that nobody is up for it.
local TITLE, TOP, HIGH = DetailPage.TITLE, DetailPage.TOP, 25
local MARK, NAMED, BARE, PIP = 12, 26, 8, 9
local KILLS, LOST, PIECES, SIZE, STEP = 284, 336, 358, 20, 25
local WHEEL, NONE = 3 * HIGH, 28
local ROOM = Look.RIGHT - Look.LEFT
local DONE, OPEN = { 1, 0.6, 0.24 }, { 1, 1, 1 }
local HEADS = { kills = KILLS, lost = LOST, pieces = PIECES }

local page, view, name, many, clears, word, far, back, fill, over, standing, facts, pass
local title, pane, crews, looks
local heads, rows, pieces = {}, {}, {}
local its_                                          -- which one, by its line in Dungeons.lua
local lines = ns.EMPTY                              -- what there is at the right: { boss, place, who, dead, pieces } each
local fitting = ns.TryOn.New()                        -- what is tried on him here

------------------------------------------------------------------ on the stage

-- Beside the clears: of a raid he is saved to, how many of its bosses are dead and until when; else how the faction it
-- matters to thinks of him; how far that is, for the bar; nil for neither.
local function Stands()
    local lock, force = Lockouts.Of(its_.key), its_.faction and Game.Faction(its_.faction)
    if lock then
        local of = math.max(lock.of, lock.dead, 1)
        return { word = W.WEEK_DEAD:format(lock.dead, of), tone = DONE, share = lock.dead / of,
            far = W.RESETS:format(ns.SummaryPve.Resets(lock, true)), Tell = function()
                return { W.RESETS_ON, ns.SummaryPve.Resets(lock) }
            end }
    elseif force then
        local some = force.of > 0
        return { word = force.word or "", tone = Look.Standing(force.level), share = some and force.have / force.of or 1,
            far = some and W.PART:format(ns.Thousands(force.have), ns.Thousands(force.of)) or nil, Tell = function()
                local left = some and force.next and W.LEFT_TO:format(ns.Thousands(force.of - force.have), force.next)
                return { force.name or W.REPUTATION, left and { force.word, left } or force.word }
            end }
    end
end
local function DrawStands()
    local its = Stands()
    for _, piece in ipairs({ word, back, standing }) do piece:SetShown(its ~= nil) end
    far:SetShown(its ~= nil and its.far ~= nil)
    fill:SetShown(its ~= nil and its.share > 0)
    standing.its = its
    if not its then return end
    Look.Tone(word, its.tone)
    Look.Tint(fill, its.tone)
    local long = Look.Say(word, its.word, "LEFT", STANDS, BAR)
    if its.far then Look.Say(far, its.far, "RIGHT", FAR, BAR, FAR - STANDS - long - 8, 10) end
    Look.Place(back, STANDS, BAR + 14, FAR - STANDS, 4)
    Look.Place(fill, STANDS, BAR + 14, math.max(1, (FAR - STANDS) * math.min(1, its.share)), 4)
    standing.Put(STANDS - 4, BAR - 12, FAR - STANDS + 8, 34)
end

-- His times and all else there is to count, in two lines at the most, or whom it is for. Where the thing goes that lets him
-- in: the middle of that line, and its left where it is beside figures.
local function DrawFacts()
    local sum, list = RunTotals.Of(its_.key), {}
    local function Add(figure, words, Tell, Click)
        list[#list + 1] = { figure = figure, word = words, Tell = Tell, Click = Click }
    end
    if sum and sum.best then
        Add(ns.RunText.Clock(sum.best), W.BEST_TIME, function()
            return { W.BEST_TIME, W.RUN_HEAD_TIPS.best[2], { W.FROM_TILL, Dates.On(RunTotals.Run(sum.fastest).at) },
                W.OPEN_RUN, long = true }
        end, function()
            Look.Sound("IG_CHARACTER_INFO_TAB")
            ns.OpenRun(sum.fastest)
        end)
        if sum.timed > 1 then
            Add(ns.RunText.Clock(sum.seconds / sum.timed), W.AVERAGE_TIME, function()
                return { W.AVERAGE_TIME, W.OF_RUNS:format(ns.Thousands(sum.timed)) }
            end)
        end
    end
    if sum and sum.gold > 0 then
        Add(Look.Gold(sum.gold / sum.golden), W.RUN_HEADS.gold, function()
            return ns.RunText.GoldParts({ W.RUN_HEADS.gold, sum.golden > 1 and W.OF_RUNS:format(ns.Thousands(sum.golden))
                or nil }, sum,
                sum.golden)
        end)
        if sum.golden > 1 then
            Add(Look.Gold(sum.most), W.MOST_GOLD, function()
                local its = RunTotals.Run(sum.richest)
                local told = ns.RunText.GoldParts({ W.MOST_GOLD, Dates.On(its.at) }, its)
                told[#told + 1] = W.OPEN_RUN
                return told
            end, function()
                Look.Sound("IG_CHARACTER_INFO_TAB")
                ns.OpenRun(sum.richest)
            end)
        end
    end
    local key = pass.sum ~= nil
    if sum then
        -- Where he has cleared it each time that is what stands over it already; and there is room for two beside the thing.
        if sum.runs > sum.cleared and not (key and sum.tries > 0 and sum.deaths > 0) then
            Add(sum.runs, W.RUNS, function() return { W.RUNS, W.SINCE:format(Dates.Date(ns.char.runs[1].day)) } end)
        end
        if sum.tries > 0 then Add(sum.tries, W.WIPES, function() return W.BOSS_HEAD_TIPS.lost end) end
        if sum.deaths > 0 then
            Add(sum.deaths, W.CAREER.deaths, function() return { W.CAREER.deaths,
                W.IN_FIELD:format(Dungeons.Name(its_.key)) } end)
        end
        if not key then
            Add(Dates.DateShort(Game.DayOf(sum.last)), W.LAST_IN, function()
                return { W.LAST_IN, Dates.On(sum.last) }
            end)
        end
    else
        local levels, figure = Dungeons.Levels(its_)
        Add(figure, levels)
        if its_.many ~= Dungeons.PARTY then Add(its_.many, W.PLAYERS) end
    end
    local foot = facts.Put(list, Look.SIDE, CELLS, { each = EACH, wide = WIDE / EACH, high = DOWN, rows = true })
    if ns.Minimal() then return foot + THING end
    local at = #list
    if at % EACH > EACH - 2 then at = at + EACH - at % EACH end
    return CELLS + math.floor(at / EACH) * DOWN, Look.SIDE + at % EACH * WIDE / EACH
end

-- What lets him in, or further in: its picture, its name, and how far he is with it: as two figures, or in one line.
local function MakeKey()
    pass = Look.Over(view, function()
        local sum = pass.sum
        return { sum.its.item and Character.ItemName(sum.its.item) or Attunements.Name(sum.its), W.KEY_DOES[sum.its[1]],
            Attunements.Whose(sum.its) or W.KEY_PICK, Attunements.Whose(sum.its) and W.KEY_PICK or nil, long = true }
    end, function()
        Look.Sound("IG_CHARACTER_INFO_TAB")
        ns.Page("attune", nil, ns.AttunementsPage.Pick, pass.sum.its)
    end)
    pass.icon = Look.Picture(view, nil, "ARTWORK")
    pass.name, pass.far = Look.Write(view, Look.PLAIN, Look.CREAM), Look.Write(view, Look.PLAIN, Look.CREAM)
end
local function DrawKey(y, x)
    local sum = pass.sum
    for _, piece in ipairs({ pass, pass.icon, pass.name, pass.far }) do piece:SetShown(sum ~= nil) end
    if not sum then return end
    local item, words, good = sum.its.item, Attunements.Far(sum)
    local called = Character.ItemName(item) or ""
    words = words or W.ONE_STEP
    Look.Icon(pass.icon, Character.ItemIcon(item) or Look.UNKNOWN)
    pass.icon:SetDesaturation(sum.had and 0 or 1)
    Look.Tone(pass.name, ns.ItemPicture.Tone(item))
    Look.Tone(pass.far, good and Look.GREEN or Look.COLD)
    pass.far.size = x and Look.SMALL or Look.PLAIN
    if x then
        local from = x + PASS + 7
        Look.Place(pass.icon, x, y - OVER, PASS, PASS)
        local long = Look.Say(pass.name, called, "LEFT", from, y, Look.END - from, 11)
        long = math.max(long, (Look.Say(pass.far, words, "LEFT", from, y + UNDER)))
        return pass.Put(x - 4, y - OVER - 4, from - x + long + 8, PASS + 8)
    end
    local from = Look.SIDE + THING + 8
    Look.Place(pass.icon, Look.SIDE, y - THING / 2, THING, THING)
    local long = Look.Say(pass.name, called, "LEFT", from, y, 200, 11) + 10
    long = long + Look.Say(pass.far, words, "LEFT", from + long, y)
    pass.Put(Look.SIDE - 4, y - 14, from - Look.SIDE + long + 8, 28)
end

local function DrawStage()
    local cleared, whole = RunTotals.Cleared(its_.key)
    local long = Look.Say(name, Dungeons.Name(its_.key), "LEFT", Look.SIDE, NAME, WIDE, 24)
    many:SetShown(cleared > 0)
    local at = cleared > 0 and Look.Say(many, ns.Thousands(cleared), "LEFT", Look.SIDE, LINE) + 8 or 0
    local words = cleared > 0 and W.CLEARS[cleared == 1 and 1 or 2] or W.NOT_CLEARED
    at = at + Look.Say(clears, words, "LEFT", Look.SIDE + at, LINE + (cleared > 0 and 3 or 0))
    over.whole = whole
    over.Put(Look.SIDE, NAME - 20, math.max(long, at), LINE - NAME + 34)
    DrawStands()
    local key = Attunements.For(its_.key)
    pass.sum = key and key.its.item and key or nil
    DrawKey(DrawFacts())
end

------------------------------------------------------------------ the lines at the right

-- Its bosses in their order, each with what it has for him, and after them whoever else has something there: those with a
-- name, all that walks there, its quests. Of each what is better than what he wears comes first, then what is his.
local LATER = { other = 2, tribute = 1, trash = 3 }
local function Lines()
    local list, by, more = {}, {}, {}
    local dead, now = Lockouts.Dead(its_.key), Runs.Now()
    if now and now.map == its_.map then
        dead = dead or {}
        for _, kill in ipairs(now.kills or ns.EMPTY) do
            local boss = Dungeons.Boss(kill[1])
            if boss and boss.of == its_ then dead[boss.place] = true end
        end
    end
    for place, boss in ipairs(its_.bosses) do
        list[place] = { boss = boss, place = place, dead = dead and dead[place] == true, pieces = {} }
    end
    for _, its in ipairs(its_.from and Upgrades.Has(its_.from) or ns.EMPTY) do
        local places, whose = not its.quest and Dungeons.Whose(its_, its.who), { }
        for place in pairs(places or ns.EMPTY) do whose[#whose + 1] = list[place] end
        if not places and (its.quest or not Dungeons.Elsewhere(its_, its.who)) then
            local who = its.quest and its.who or Dungeons.With(its.who)
            if not by[who] then
                by[who] = { who = who, quest = its.quest, pieces = {}, after = its.quest and 4 or LATER[who] or 0,
                    place = #more + 1 }
                more[#more + 1] = by[who]
            end
            whose[1] = by[who]
        end
        for _, line in ipairs(whose) do
            for _, piece in ipairs(its.pieces) do line.pieces[#line.pieces + 1] = piece end
        end
    end
    table.sort(more, function(a, b)
        if a.after ~= b.after then return a.after < b.after end
        return a.place < b.place
    end)
    for _, line in ipairs(more) do list[#list + 1] = line end
    for _, line in ipairs(list) do
        local first = {}
        for i, piece in ipairs(line.pieces) do first[piece] = (piece.better and 0 or piece.mine and 1000 or 2000) + i end
        table.sort(line.pieces, function(a, b) return first[a] < first[b] end)
    end
    return list, dead ~= nil
end

local function Named(line)
    if line.boss then return line.boss.id > 0 and Dungeons.BossName(line.boss.id) or line.boss.name end
    return Upgrades.Whose(line.who, line.quest)
end

-- What it has for him by name, each with what goes there, or that it is better than what he wears or his.
local function TellPieces(line, told)
    if line.pieces[1] and told[2] then told[#told + 1] = " " end
    for _, its in ipairs(line.pieces) do
        local kind = Character.Place(its.id)
        told[#told + 1] = { Character.ItemName(its.id) or "", its.better and W.BETTER or its.mine and W.HIS
            or kind == "relic" and W.PLACE.relic or W.PLACES[kind] or "", tone = ns.ItemPicture.Tone(its.id) }
    end
    return told
end
local function TellLine(line)
    if not line.boss then return TellPieces(line, { Upgrades.Whose(line.who, line.quest, true) }) end
    local boss, told = RunTotals.Boss(its_.key, line.place), { Named(line) }
    if line.dead then told[2] = Runs.Now() and Runs.Now().map == its_.map and W.DEAD_NOW or W.DEAD_WEEK
    elseif Lockouts.Dead(its_.key) and not line.boss.extra then told[2] = W.ALIVE_WEEK end
    if line.boss.extra then told[#told + 1] = W.SOMETIMES end
    if boss.kills > 0 then told[#told + 1] = { W.BOSS_HEADS.kills, ns.Thousands(boss.kills) } end
    if boss.lost > 0 then told[#told + 1] = { W.BOSS_HEADS.lost, ns.Thousands(boss.lost) } end
    if boss.closest then told[#told + 1] = { W.CLOSEST, W.LEFT_OF_IT:format(boss.closest) } end
    if boss.last then told[#told + 1] = { W.LAST_KILLED, Dates.On(boss.last) } end
    return TellPieces(line, told)
end

local function Row(i)
    local row = CreateFrame("Frame", nil, pane.content)
    Controls.Ground(row)
    row.pip = Look.Picture(row, Art.WEEK, "ARTWORK")
    row.name = Look.Write(row, Look.PLAIN, Look.CREAM)
    row.kills, row.lost = Look.Write(row, Look.PLAIN, Look.CREAM), Look.Write(row, Look.PLAIN, Look.COLD)
    row.more = Look.Write(row, Look.SMALL, Look.COLD)
    Look.Tip(row, function() return row.its and TellLine(row.its) end)
    rows[i] = row
    return row
end

-- A piece in a line; under the pointer the game's own words of it, and what a click does: only what can be seen on him is
-- tried on.
local function Piece(i)
    local piece
    piece = ns.ItemPicture.New(pane.content, function()
        local told = PvpGear.Tell(piece.its, nil, nil, ns.char.goal == piece.its.id)
        if ns.TryOn.Seen(piece.its.id) then told[#told + 1] = piece.lit and W.OFF_TIP or W.TRY_TIP end
        return told
    end, function()
        Look.Sound("IG_CHARACTER_INFO_TAB")
        fitting.Try(ns.GearPage.Where(piece.its.id), piece.its.id)
        ns.Redraw()
    end)
    piece:SetFrameLevel(pane.content:GetFrameLevel() + 2)       -- over its row
    piece.mark = Look.Picture(piece, Art.CHECK, "OVERLAY")
    pieces[i] = piece
    return piece
end

-- As many as there is room for; where there are more, how many more in the last one's place: all of them are named under the
-- pointer.
local marked, sum_                                  -- whether its lines have marks; what there is of it (RunTotals.lua)
local MOST = math.floor((ROOM - PIECES - 2) / STEP)
local function PutPieces(line, row, y, n)
    local all = #line.pieces
    local shown = all > MOST and MOST - 1 or all
    for k = 1, shown do
        local its = line.pieces[k]
        n = n + 1
        local piece = pieces[n] or Piece(n)
        piece.its = its
        local seen = ns.TryOn.Seen(its.id)
        local slot = seen and ns.GearPage.Where(its.id)
        piece.Put(Character.ItemIcon(its.id), PIECES + (k - 1) * STEP, y + (HIGH - SIZE) / 2, SIZE,
            { tone = ns.ItemPicture.Tone(its.id),
            lit = slot ~= nil and fitting.On(slot) == its.id, dim = not (its.better or its.mine), dead = not seen })
        piece.mark:SetShown(its.mine == true)
        Look.Around(piece.mark, SIZE - 4, SIZE - 4, 7)
    end
    row.more:SetShown(all > shown)
    if all > shown then Look.Say(row.more, W.PLUS:format(all - shown), "LEFT", PIECES + shown * STEP, HIGH / 2) end
    return n
end
local function DrawLines(offset)
    local n, m, middle = 0, 0, HIGH / 2
    for i, line in ipairs(lines) do
        local y = (i - 1) * HIGH
        if y + HIGH > offset and y < offset + pane.high then
            n = n + 1
            local row = rows[n] or Row(n)
            row.its = line
            Look.Place(row, 0, y, ROOM, HIGH)
            row.Ground(ROOM, HIGH, false, i % 2 == 1, 0.16)
            row.pip:SetShown(marked and line.boss ~= nil)
            Look.Around(row.pip, MARK, middle, PIP / 2)
            Look.Tint(row.pip, line.dead and DONE or OPEN, line.dead and 1 or 0.17)
            local faint = line.dead or not line.boss or line.boss.extra
            Look.Tone(row.name, line.boss and line.boss.last and not line.dead and Look.GOLD or faint and Look.COLD
                or Look.CREAM)
            Look.Say(row.name, Named(line), "LEFT", marked and NAMED or BARE, middle, KILLS - 34 - (marked and NAMED
                or BARE), 11)
            local kills = line.boss and sum_ and sum_.kills[line.place] or 0
            local lost = line.boss and sum_ and sum_.lost[line.place] or 0
            row.kills:SetShown(kills > 0)
            row.lost:SetShown(lost > 0)
            if kills > 0 then Look.Say(row.kills, ns.Thousands(kills), "RIGHT", KILLS, middle) end
            if lost > 0 then Look.Say(row.lost, ns.Thousands(lost), "RIGHT", LOST, middle) end
            m = PutPieces(line, row, y, m)
            row:Show()
        end
    end
    for i = n + 1, #rows do rows[i]:Hide() end
    for i = m + 1, #pieces do pieces[i]:Hide() end
end

-- A heading over a column, where there is anything in it.
local function DrawHeads()
    local any = {}
    for _, line in ipairs(lines) do
        any.kills = any.kills or line.boss and sum_ and sum_.kills[line.place] ~= nil
        any.lost = any.lost or line.boss and sum_ and sum_.lost[line.place] ~= nil
        any.pieces = any.pieces or line.pieces[1] ~= nil
    end
    for key, at in pairs(HEADS) do
        local head, left = heads[key], key == "pieces"
        head:SetShown(any[key] == true)
        head.over:SetShown(any[key] == true)
        if any[key] then
            local x = Look.LEFT + at
            local long = Look.Say(head, W.BOSS_HEADS[key], left and "LEFT" or "RIGHT", x, TITLE + 3)
            head.over.Put((left and x or x - long) - 4, TITLE - 8, long + 8, 20)
        end
    end
end

------------------------------------------------------------------ the page

function DungeonPage.Make(room, caption)
    page, view = room, caption
    over = Look.Over(view, function()
        local told = ns.SummaryPve.Tell(its_)
        if RunTotals.Cleared(its_.key) > 0 then
            table.insert(told, 2, { W.RUN_HEADS.cleared, ns.Thousands((RunTotals.Cleared(its_.key))) })
            table.insert(told, 3, over.whole and W.EVER or W.SINCE:format(Dates.Date(ns.char.runs[1].day)))
        end
        return told
    end)
    standing = Look.Over(view, function() return standing.its and standing.its.Tell() end)
    name, many = Look.Write(view, Look.GREAT, { 1, 0.98, 0.94 }), Look.Write(view, Look.BIG, Look.CREAM)
    clears = Look.Write(view, Look.PLAIN, Look.PALE)
    word, far = Look.Write(view, Look.PLAIN, Look.CREAM), Look.Write(view, Look.PLAIN, Look.CREAM)
    back, fill = Look.Flat(view, "ARTWORK", 0, Look.WHITE, 0.16), Look.Flat(view, "ARTWORK", 1, Look.WHITE)
    facts = ns.Stage.Facts(view)
    MakeKey()
    title = Look.Write(page, Look.LARGE, Look.GOLD)
    for key in pairs(HEADS) do
        heads[key] = Look.Write(page, Look.SMALL, Look.COLD)
        heads[key].over = Look.Over(page, function()
            local tip = W.BOSS_HEAD_TIPS[key]
            return { tip[1], tip[2], long = true }
        end)
    end
    pane = ns.ScrollPane.New(page, Look.LEFT, ROOM, WHEEL, DrawLines)
    looks = GroupRows.Looks(page)
    crews = GroupRows.List(page, W.RUN_WITH, W.NOBODY_RUN, function()
        Look.Sound("IG_MAINMENU_OPTION_CHECKBOX_ON")
        Queue.Say(true)
        ns.Redraw()
    end, function()
        return { ("\"%s\""):format(Queue.Words(true)), ns.GuildChat.Can() and W.TELL_TIP or W.TELL_FIELD_TIP, W.TELL_INV,
            long = true }
    end)
end

function DungeonPage.Draw(its, right)
    if its ~= its_ and its_ and pane.height then pane.offset = 0 end
    its_ = its
    DrawStage()
    local mine = Queue.Mine()
    GroupRows.Fresh()
    looks.Put(its.key, right, Look.FIRST - 1, mine)
    sum_ = RunTotals.Of(its.key)
    lines, marked = Lines()
    Look.Say(title, W.BOSSES, "LEFT", Look.LEFT, TITLE)
    DrawHeads()
    -- As many lines as there is room for over those who are up for it: two of these at the least, or that there is none.
    local up = GroupRows.For(its.key, mine)
    local least = DetailPage.BEGINS + (up[1] and math.min(2, #up) * GroupRows.HIGH or NONE)
    pane.high = math.min(#lines * HIGH, math.floor((Look.FOOT - least - DetailPage.NEXT - TOP) / HIGH) * HIGH)
    pane.Put(TOP, pane.high)
    pane.Set(#lines * HIGH)
    crews.Put(up, mine, TOP + pane.high + DetailPage.NEXT, Look.FOOT, { key = its.key,
        words = Queue.CanSay(true) and W.TELL or nil })
end

function DungeonPage.Stage()
    local wear, empty = fitting.Wear()
    return { place = its_ and its_.key or DetailPage.Picked(), x = 234, y = DetailPage.STAND, high = DetailPage.TALL,
        wear = wear,
        empty = empty, top = NAME }
end
function DungeonPage.Off()
    fitting.Clear()
    pane.offset = 0
end

function DungeonPage.Parts()
    return { view = view, name = name, many = many, clears = clears, word = word, far = far, back = back, fill = fill,
        pass = pass, over = over, standing = standing, facts = facts, title = title, heads = heads, pane = pane,
        rows = rows, pieces = pieces, looks = looks.chip, crews = crews, fitting = fitting }
end
