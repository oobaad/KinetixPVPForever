local _, ns = ...

-- The first page of the half for dungeons and raids. Over it how many he has cleared, how many bosses he has killed and how
-- often he died there. Under that all there are, in a list that scrolls: the raids, each over its painting with a mark for
-- every boss, lit where that one is dead this week, and until when; then the dungeons he has cleared, whatever their level,
-- the one he did most often first; then what is left of those for his level, of those he has outgrown, and those he is too
-- low for yet; as long as the raids are above his level too, they come last. Of each how often he has cleared it, his best
-- time, the gold a run gives, and how many of its pieces are better than what he wears. A click on one opens its own page
-- (Lair.lua). On the stage he stands before the one he was in last; at his feet are his class and level, his experience as
-- long as there is a level to come, and his gear's worth.

local Overview = {}
ns.Overview = Overview
local W, Game, Look, Art, Totals = ns.W, ns.Game, ns.Look, ns.Art, ns.Totals
local Dungeons, Count, Locks, Runs, Kit, Keys = ns.Dungeons, ns.Count, ns.Locks, ns.Runs, ns.Kit, ns.Keys
local Paths = ns.Paths

local WIDE = Look.RIGHT - Look.LEFT
local ABOVE, HEADS, TOP = 84, 142, 156              -- the middles of the figures over it and of the heads; the list's top
local ALONE, FIRST = Look.FIRST, Look.TOP           -- the heads' and the list's where there is nothing over them
-- How high a row of each kind is, and the room between two.
local HIGH, GAP = { raid = 58, done = 38, now = 38, past = 32, ahead = 32 }, 5
local HEAD = 26                                     -- the room for the name of a kind
local FACE, NAME, NEAR = 140, 132, 12               -- how far a painting reaches, where the names begin, and where in the
                                                    -- minimal view
local WITHOUT = { cleared = 338, best = 422, gear = 494 }  -- the right ends of the columns; and where there is gold as well
local GOLDEN = { cleared = 288, best = 354, gold = 434, gear = 494 }
local PIP, STEP = 7, 8.5                            -- a boss's mark, and from one to the next
local WHEEL = 86
local DONE, OPEN = { 1, 0.6, 0.24 }, { 1, 1, 1 }
local KEYS = { "cleared", "best", "gold", "gear" }
local RAIDS_FIRST = { "raid", "done", "now", "past", "ahead" }
local RAIDS_LAST = { "done", "now", "past", "ahead", "raid" }
local page, figures, pane, block
local heads, rows, names = {}, {}, {}
local better                                        -- how many pieces of each place are (Paths.lua)
local ends = WITHOUT                                -- where the columns end now

------------------------------------------------------------------ what a row tells

-- So many seconds as a clock has them: "48:20", "1:12:05".
function ns.Clocked(seconds)
    seconds = math.floor(seconds + 0.5)
    local hours, minutes = math.floor(seconds / 3600), math.floor(seconds / 60) % 60
    if hours > 0 then return ("%d:%02d:%02d"):format(hours, minutes, seconds % 60) end
    return ("%d:%02d"):format(minutes, seconds % 60)
end

-- What some gold is made of, for a tooltip, below what it has: the coins, and what a vendor gives for the rest; of so many
-- runs together the average of one.
local LEAST = 50                                    -- less than half a silver is none
function ns.Halves(told, its, many)
    for _, half in ipairs({ { W.COINS, its.coins }, { W.LOOTED, its.worth } }) do
        local copper = half[2] / (many or 1)
        if copper >= LEAST then told[#told + 1] = { half[1], Look.Gold(copper) } end
    end
    return told
end

-- "Tuesday, 8:00 AM": when a raid's bosses are back; brief: only the day.
function Overview.Resets(lock, brief)
    local day = date("%A", lock.reset)
    return brief and day or W.AT_CLOCK:format(day, Totals.Clock(lock.reset))
end

-- Since when the runs are written down.
local function Began()
    local first = ns.char.runs[1]
    return first and Totals.Date(first.day) or nil
end

-- All there is of one, for its row, and for its own page.
function Overview.Tell(its)
    local lines, sum, lock = { Dungeons.Name(its.key) }, Count.Of(its.key), Locks.Of(its.key)
    lines[2] = { Dungeons.Levels(its) }
    if its.many ~= Dungeons.PARTY then lines[3] = { W.PLAYERS, tostring(its.many) } end
    if sum then
        if sum.runs > sum.cleared then lines[#lines + 1] = { W.RUNS, ns.Thousands(sum.runs) } end
        if sum.timed > 1 then
            lines[#lines + 1] = { W.AVERAGE_TIME, ns.Clocked(sum.seconds / sum.timed) }
        end
        if sum.gold > 0 then
            lines[#lines + 1] = { W.RUN_HEADS.gold, Look.Gold(sum.gold / sum.golden) }
            ns.Halves(lines, sum, sum.golden)
        end
        lines[#lines + 1] = { W.LAST_IN, Totals.On(sum.last) }
    end
    if lock then
        lines[#lines + 1] = { W.RESETS_ON, Overview.Resets(lock) }
        for _, boss in ipairs(lock.bosses) do
            lines[#lines + 1] = { boss.name, boss.dead and W.DEAD or W.ALIVE, tone = boss.dead and Look.GRAY or Look.CREAM }
        end
    end
    return lines
end

------------------------------------------------------------------ a row

local function Row(i)
    if rows[i] then return rows[i] end
    local row = CreateFrame("Button", nil, pane.content)
    rows[i] = row
    row.plate = Look.Flat(row, "BACKGROUND", -8, Look.WHITE, 0.035)
    row.light = Look.Flat(row, "BACKGROUND", -7, Look.WHITE, 0.05)
    row.painting = Look.Painting(row, "BACKGROUND", -6, 0.5)
    row.name, row.word = Look.Write(row, Look.LARGE, { 1, 0.98, 0.94 }), Look.Write(row, Look.SMALL, Look.COLD)
    row.pips, row.figures = {}, {}
    for _, key in ipairs(KEYS) do row.figures[key] = Look.Write(row, Look.PLAIN, Look.CREAM) end
    Look.Tip(row, function() return row.its and Overview.Tell(row.its) end)
    function row.Light(on) row.light:SetShown(on) end
    row:RegisterForClicks("LeftButtonUp")
    ns.Script(row, "OnClick", function()
        Look.Sound("IG_CHARACTER_INFO_TAB")
        ns.Field.Pick(row.its.key)
        ns.Redraw()
    end)
    return row
end

-- A mark for each boss of a raid that has several, lit where it is dead this week; and what stands beside them.
local function Pips(row, its, x, y)
    local lock, dead, n = Locks.Of(its.key), Locks.Dead(its.key) or ns.EMPTY, 0
    for _, boss in ipairs(its.usual > 1 and its.bosses or ns.EMPTY) do
        if not boss.extra then
            n = n + 1
            local pip = row.pips[n] or Look.Picture(row, Art.WEEK, "ARTWORK")
            row.pips[n] = pip
            Look.Tint(pip, dead[boss.place] and DONE or OPEN, dead[boss.place] and 1 or 0.17)
            Look.Place(pip, x - 1 + (n - 1) * STEP, y - PIP / 2, PIP, PIP)
            pip:Show()
        end
    end
    if not lock then return x end
    local words = W.RESETS:format(Overview.Resets(lock, true))
    if n == 0 then return x, W.AT_CLOCK:format(W.DEAD, words) end
    return x + n * STEP + 6, W.AT_CLOCK:format(W.OF:format(lock.dead, math.max(lock.of, lock.dead)), words)
end

-- What is under its name: of a raid its bosses; where he is in it now, how far he is.
local function Under(row, its, x, middle, kind)
    local now, words = Runs.Now(), nil
    local run = now and Count.Run(select(2, Runs.Now()))
    if run and run.parts[its.key] and run.key == its.key then words = W.NOW_IN:format(run.dead, run.of) end
    for _, pip in ipairs(row.pips) do pip:Hide() end
    if kind == "raid" then
        local told
        x, told = Pips(row, its, x, middle + 12)
        words = words or told
        -- Of one that nobody gets into without it: how far he is with his attunement, as long as he lacks it.
        local need = not words and Keys.For(its.key)
        if need and need.its.all and not need.had then words = W.ATTUNEMENT:format((Keys.Far(need))) end
    end
    row.word:SetShown(words ~= nil)
    if words then
        Look.Tone(row.word, run and run.key == its.key and Look.GOLD or Look.COLD)
        Look.Say(row.word, words, "LEFT", x, middle + (kind == "raid" and 12 or 9),
            (kind == "raid" and WIDE - NEAR or ends.cleared - 40) - x, 9)
    end
    return words ~= nil or kind == "raid" and its.usual > 1
end

local function Put(row, its, y, kind)
    local high, bare, dim = HIGH[kind], ns.Minimal(), kind == "ahead"
    local middle, x = high / 2, bare and NEAR or NAME
    row.its = its
    Look.Place(row, 0, y, WIDE, high)
    for _, piece in ipairs({ row.plate, row.light }) do Look.Place(piece, 0, 0, WIDE, high) end
    row.Light(row:IsMouseOver())
    row.painting.Put(its.key, kind == "raid" and "line" or "row", 0, 0, FACE, high, dim and 0.5 or kind == "past" and 0.75
        or 1)
    local under = Under(row, its, x, middle, kind)
    row.name.size = kind == "raid" and Look.LARGE or Look.PLAIN
    Look.Tone(row.name, dim and Look.GRAY or kind == "past" and Look.PALE or Look.CREAM)
    local line = middle - (under and (kind == "raid" and 9 or 8) or 0)
    if kind == "raid" then middle = line end
    local cleared, sum = Count.Cleared(its.key), Count.Of(its.key)
    local figure = { cleared = cleared > 0 and ns.Thousands(cleared) or nil, best = sum and sum.best
        and ns.Clocked(sum.best), gold = sum and sum.gold > 0 and Look.Gold(sum.gold / sum.golden) or nil,
        gear = not dim and Overview.Upgrades(its.key) or nil }
    local till = WIDE                               -- how far the name can go: to the first of his figures
    for _, key in ipairs(KEYS) do
        local text = row.figures[key]
        text:SetShown(figure[key] ~= nil and figure[key] ~= false)
        if figure[key] then
            till = math.min(till, ends[key] - Look.Say(text, tostring(figure[key]), "RIGHT", ends[key], middle))
        end
        Look.Tone(text, kind == "past" and Look.PALE or Look.CREAM)
    end
    -- Too low for it yet: from which level on stands there instead.
    if dim and not figure.cleared then
        till = math.min(till, ends.gear - Look.Say(row.figures.gear, W.AT_LEAST:format(its.low), "RIGHT", ends.gear, middle))
        Look.Tone(row.figures.gear, Look.GRAY)
        row.figures.gear:Show()
    end
    local room = till - NEAR - x
    local _, cut = Look.Say(row.name, Dungeons.Name(its.key), "LEFT", x, line, room, 13)
    if cut then Look.Say(row.name, Dungeons.Name(its.key, true), "LEFT", x, line, room, 11) end
    row:Show()
end

-- How many of its pieces are better than what he wears, as the page was drawn last; nil for none.
function Overview.Upgrades(key)
    local from = Dungeons.Get(key).from
    local many = better and from and (better[from] or 0) + (better[Paths.WHOLE[from] or ""] or 0) or 0
    return many > 0 and many or nil
end

------------------------------------------------------------------ over it

-- All he has cleared, by the game's own counts where it has them; the bosses he has killed, the last ones by those too, the
-- others since they are written down; and how often he died in there, by the game's count.
local DEATHS = 321
local function Above()
    local cleared, killed, list, ever = 0, 0, {}, false
    for _, its in ipairs(Dungeons.LIST) do
        local many, whole = Count.Cleared(its.key)
        cleared, killed, ever = cleared + many, killed + Count.Bosses(its.key), ever or whole
    end
    local deaths = Game.Statistic(DEATHS) or 0
    if cleared > 0 then
        list[1] = { figure = cleared, word = W.RUN_HEADS.cleared,
            Tell = function() return { W.RUN_ALL.cleared, ever and W.EVER or Began() and W.SINCE:format(Began())
                or nil } end }
    end
    -- Of what was before the log the game counts last bosses alone: those are the same as how many it were.
    if killed > cleared then
        list[#list + 1] = { figure = killed, word = W.BOSSES, Tell = function()
            return { W.RUN_ALL.bosses, ever and W.BOSSES_EVER or nil, Began() and W.SINCE:format(Began()) or nil,
                long = true }
        end }
    end
    if deaths > 0 then
        list[#list + 1] = { figure = deaths, word = W.CAREER.deaths, Tell = function()
            return { W.RUN_ALL.deaths, W.EVER }
        end }
    end
    figures.Put(list, Look.LEFT, ABOVE, { each = 3, wide = WIDE / 3, high = 0, size = Look.BIG })
    return list[1] ~= nil
end

------------------------------------------------------------------ the page

-- The dungeon or raid behind him: the one he is in or was in last, else the first one for his level; raid: only a raid.
function Overview.Place(raid)
    for number = #ns.char.runs, 1, -1 do
        local run = Count.Run(number)
        if run.key and (not raid or Dungeons.Get(run.key).raid) then return run.key end
    end
    local raids, now, past, ahead = Dungeons.For(Kit.Level())
    local its = raid and raids[1] or now[1] or ahead[1] or past[1]
    return its and its.key
end

function Overview.Make(window)
    page = ns.Stage.Page(window)
    figures = ns.Facts(page)
    pane = ns.Pane(page, Look.LEFT, WIDE, WHEEL, function(offset) pane.Scroll(offset) end)
    function pane.Scroll() end
    for _, key in ipairs(KEYS) do
        heads[key] = Look.Write(page, Look.SMALL, Look.COLD)
        heads[key].over = Look.Over(page, function()
            local tip = W.RUN_HEAD_TIPS[key]
            return { tip[1], tip[2], long = true }
        end)
    end
    block = ns.Block(Look.Room(page.caption, 0))
end

-- Out of some lists of dungeons those he has cleared, the most often cleared first; and what is left of each.
local function Done(...)
    local done, left, place = {}, {}, {}
    for i, list in ipairs({ ... }) do
        left[i] = {}
        for _, its in ipairs(list) do
            local to = Count.Cleared(its.key) > 0 and done or left[i]
            to[#to + 1] = its
            place[its] = #to
        end
    end
    table.sort(done, function(a, b)
        local one, other = Count.Cleared(a.key), Count.Cleared(b.key)
        if one ~= other then return one > other end
        return place[a] < place[b]
    end)
    return done, left[1], left[2], left[3]
end

function Overview.Draw()
    local over = Above()
    local top = over and TOP or FIRST
    local raids, now, past, ahead = Dungeons.For(Kit.Level(), Count.Seen())
    local lists = { raid = raids }
    lists.done, lists.now, lists.past, lists.ahead = Done(now, past, ahead)
    -- What a kind is called: those for his level "Dungeons", unless some of them stand under those he has cleared.
    local function Called(kind) return kind == "now" and lists.done[1] and W.RUN_LEFT or W.RUN_KINDS[kind] end
    local first = raids[1] and Dungeons.Fits(raids[1], Kit.Level())
    local some, n, y, k = {}, 0, 0, 0
    better, ends = Paths.Upgrades(), WITHOUT
    for key in pairs(Count.Seen()) do
        if Count.Of(key).gold > 0 then ends = GOLDEN end
    end
    pane.Put(top, Look.FOOT - top)
    for _, kind in ipairs(first and RAIDS_FIRST or RAIDS_LAST) do
        if lists[kind][1] then
            k = k + 1
            names[k] = names[k] or Look.Write(pane.content, Look.SMALL, Look.GOLD)
            -- The first one's name stands in the line of the heads.
            Look.Say(names[k], Called(kind), "LEFT", k > 1 and 2 or 0, y + HEAD / 2 + 2)
            names[k]:SetShown(k > 1)
            if k > 1 then y = y + HEAD else some.first = Called(kind) end
            for _, its in ipairs(lists[kind]) do
                n = n + 1
                Put(Row(n), its, y, kind)
                y = y + HIGH[kind] + GAP
                for _, key in ipairs(KEYS) do some[key] = some[key] or rows[n].figures[key]:IsShown() and kind ~= "ahead" end
            end
        end
    end
    for i = n + 1, #rows do rows[i]:Hide() end
    for i = k + 1, #names do names[i]:Hide() end
    pane.Set(y - GAP, pane.offset)
    local line = over and HEADS or ALONE
    heads.first = heads.first or Look.Write(page, Look.SMALL, Look.GOLD)
    Look.Say(heads.first, some.first, "LEFT", Look.LEFT + 2, line)
    for _, key in ipairs(KEYS) do
        local head = heads[key]
        head:SetShown(some[key] == true)
        head.over:SetShown(some[key] == true)
        if some[key] then
            local right = Look.LEFT + ends[key]
            local long = Look.Say(head, W.RUN_HEADS[key], "RIGHT", right, line)
            head.over.Put(right - long - 4, line - 9, long + 8, 18)
        end
    end
    block.Put(ns.Person.Pve())
end

function Overview.Stage()
    return { place = Overview.Place(), x = 234, y = 428, high = 316, ride = true, mount = { 432, 392 }, top = ns.Person.TOP }
end
function Overview.Show(on) page.Turn(on) end

-- Its pieces, for the tests.
function Overview.Parts()
    return { page = page, figures = figures, pane = pane, heads = heads, rows = rows, names = names, block = block }
end
