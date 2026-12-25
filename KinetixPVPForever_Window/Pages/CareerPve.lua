local _, ns = ...
if not ns.NAME then return end

-- The page Career of the window's other half. At its top how far he ever came in the raids: how many of all their bosses he
-- has killed, and each raid with a mark for every boss, lit where it fell to him at least once; a click opens that raid.
-- Under that all he ever did in dungeons and raids, together and each by itself: how often he went into one and cleared it,
-- the bosses, the fights lost, his deaths, the time, the gold, what he got, and as what he went; in all, or in one run on
-- average, as is picked. What the game has a count of its own for is taken from that, as it goes further back than this log
-- does. On the stage he is ready to fight, and at his feet is the best there ever was in one run; a click on that opens the
-- run in the history.

local CareerPve = {}
ns.CareerPve = CareerPve
local W, Game, Look, Controls, Art, Totals, Dates = ns.W, ns.Game, ns.Look, ns.Controls, ns.Art, ns.Totals, ns.Dates
local Dungeons, RunTotals = ns.Dungeons, ns.RunTotals

local WIDE = Look.RIGHT - Look.LEFT
-- The raids: the middles of the figure over them and of the words beside it, the first one's top, how high one is and how
-- far apart two are; in one: how wide its painting is, where its name begins, in the minimal view too, the first of its
-- marks, from one to the next, how large they are, and the room for how many it were. The room for all of them: with many
-- of them each is lower.
local FIGURE, WORD, RAIDS, HIGH, GAP, ROOM = 92, 98, 126, 34, 4, 200
local FACE, NAME, BARE, PIPS, STEP, PIP, FAR = 120, 126, 10, 300, 12, 11, 62
-- The table: its heads so far under the raids, its first row so far under those; a row, and the lowest it may be; the room
-- at its two ends; how far apart two columns are, and the room for the names.
local UNDER, NEAR, ROW, LOW, PAD, ACROSS, NAMES = 30, 20, 26, 22, 8, 105, 200
local BEST, CELLS, LINE, EACH = 428, 466, 62, 148   -- the middle of what is over the best, the first line of that, the next
local ORDER = { "entered", "cleared", "bosses", "wipes", "deaths", "spent", "gold", "loot", "xp", "TANK", "HEALER",
    "DAMAGER" }
local A_RUN = { bosses = true, wipes = true, deaths = true, spent = true, gold = true, loot = true, xp = true }
-- The game's numbers for its counts (its statistics): how often he went into one, and died in one; and all those deaths.
local COUNTS = { dungeon = { entered = { 932 }, deaths = { 918 } },
    raid = { entered = { 933, 934, 64184 }, deaths = { 917, 64183, 64185 } } }
local DEATHS = 321

local page, figure, word, nothing, views, pane, best, facts
local each = false                                  -- in one run on average, not in all
local raids, heads, rows, columns, lines = {}, {}, {}, {}, {}

local function Since() return W.SINCE:format(Dates.Date(ns.char.runs[1].day)) end

------------------------------------------------------------------ the raids

-- The bosses of one, with how often each fell to him.
local function TellRaid(its)
    local told, sum, fell = { Dungeons.Name(its.key) }, RunTotals.Of(its.key), ns.SharePve.Fell(its)
    for place, boss in ipairs(its.bosses) do
        local many = boss.last and RunTotals.Cleared(its.key) or sum and sum.kills[place] or 0
        if not boss.extra or many > 0 then
            told[#told + 1] = { boss.name, many > 1 and W.SO_OFTEN:format(many) or many == 1 and W.KILLED_ONCE
                or fell[place] and W.DEAD_ONCE or W.ONE_STEP,
                tone = (many > 0 or fell[place]) and Look.CREAM or Look.GRAY }
        end
    end
    told[#told + 1] = W.TO_PAGE
    return told
end

local function Raid(i)
    local row = CreateFrame("Button", nil, page)
    row.plate, row.light = Look.Flat(row, "BACKGROUND", -8, Look.WHITE, 0.035), Look.Flat(row, "BACKGROUND", -7, Look.WHITE,
        0.05)
    row.painting = Look.Painting(row, "BACKGROUND", -6, 0.5)
    row.name, row.far = Look.Write(row, Look.PLAIN, Look.CREAM), Look.Write(row, Look.PLAIN, Look.CREAM)
    row.pips = {}
    Look.Tip(row, function() return row.its and TellRaid(row.its) end)
    function row.Light(on) row.light:SetShown(on) end
    row:RegisterForClicks("LeftButtonUp")
    ns.Script(row, "OnClick", function()
        Look.Sound("IG_CHARACTER_INFO_TAB")
        ns.OpenPlace(row.its.key)
    end)
    raids[i] = row
    return row
end

local function PutRaid(row, its, y, high)
    local fell, many = ns.SharePve.Fell(its)
    local middle, x, n = high / 2, ns.Minimal() and BARE or NAME, 0
    -- As many as fifteen of them are smaller and stand closer together, so that how many it were has its room.
    local step = math.min(STEP, (WIDE - 10 - FAR - PIPS) / math.max(1, its.usual))
    local size = math.min(PIP, step)
    row.its = its
    Look.Place(row, Look.LEFT, y, WIDE, high)
    for _, piece in ipairs({ row.plate, row.light }) do Look.Place(piece, 0, 0, WIDE, high) end
    row.Light(row:IsMouseOver())
    row.painting.Put(its.key, "row", 0, 0, FACE, high, 1)
    Look.Say(row.name, Dungeons.Name(its.key), "LEFT", x, middle, PIPS - x - 8, 11)
    for place, boss in ipairs(its.bosses) do
        if not boss.extra then
            n = n + 1
            local pip = row.pips[n] or Look.Picture(row, Art.WEEK, "ARTWORK")
            row.pips[n] = pip
            Look.Tint(pip, fell[place] and Look.GOLD or Look.WHITE, fell[place] and 1 or 0.17)
            Look.Place(pip, PIPS + (n - 1) * step, middle - size / 2, size, size)
            pip:Show()
        end
    end
    for i = n + 1, #row.pips do row.pips[i]:Hide() end
    row.far:SetShown(many > 0)
    if many > 0 then
        Look.Say(row.far, many < its.usual and W.OF:format(many, its.usual) or W.ALL, "RIGHT", WIDE - 10, middle)
        Look.Tone(row.far, many < its.usual and Look.CREAM or Look.GOLD)
    end
    row:Show()
    return many, its.usual
end

-- How far down they reach; nil where there is none for his level.
local function Raids()
    local list = Dungeons.For(ns.Character.Level(), RunTotals.Seen())
    local killed, of, y = 0, 0, RAIDS
    local each_ = math.min(HIGH + GAP, math.floor(ROOM / math.max(1, #list)))
    local gap = each_ < 30 and GAP / 2 or GAP
    for i, its in ipairs(list) do
        local many, usual = PutRaid(raids[i] or Raid(i), its, y, each_ - gap)
        killed, of, y = killed + many, of + usual, y + each_
    end
    for i = #list + 1, #raids do raids[i]:Hide() end
    figure:SetShown(killed > 0)
    word:SetShown(list[1] ~= nil)
    if not list[1] then return nil end
    local long = killed > 0 and Look.Say(figure, ns.Thousands(killed), "LEFT", Look.LEFT, FIGURE) + 12 or 0
    word.size = killed > 0 and Look.PLAIN or Look.LARGE
    Look.Tone(word, killed > 0 and Look.COLD or Look.GOLD)
    Look.Say(word, killed > 0 and W.RAID_BOSSES:format(of) or W.RUN_KINDS.raid, "LEFT", Look.LEFT + long, WORD)
    return y - gap
end

------------------------------------------------------------------ what the table shows

local function Statistics(list)
    local sum = 0
    for _, id in ipairs(list) do sum = sum + (Game.Statistic(id) or 0) end
    return sum
end

-- The columns: how many runs of the log there are (runs), and how many of those have their gold written down (golden), what
-- they have together (sum), and what there is in all (whole).
local function Read()
    local all = { key = "all", runs = 0, golden = 0, sum = {}, whole = {} }
    local by = { dungeon = { key = "dungeon", runs = 0, golden = 0, sum = {}, whole = {} },
        raid = { key = "raid", runs = 0, golden = 0, sum = {}, whole = {} } }
    for _, its in ipairs(RunTotals.Runs()) do
        for _, column in ipairs({ all, by[RunTotals.IsRaid(its) and "raid" or "dungeon"] }) do
            local sum = column.sum
            column.runs = column.runs + 1
            for _, key in ipairs({ "bosses", "wipes", "deaths", "spent", "gold", "coins", "worth", "loot" }) do
                sum[key] = (sum[key] or 0) + its[key]
            end
            column.golden = column.golden + (its.run.coins and 1 or 0)
            sum.xp, sum.cleared = (sum.xp or 0) + (its.run.xp or 0), (sum.cleared or 0) + (its.cleared and 1 or 0)
            if its.run.role then sum[its.run.role] = (sum[its.run.role] or 0) + 1 end
        end
    end
    for kind, column in pairs(by) do
        local whole = column.whole
        whole.entered = math.max(column.runs, Statistics(COUNTS[kind].entered))
        whole.deaths = math.max(column.sum.deaths or 0, Statistics(COUNTS[kind].deaths))
        whole.cleared, whole.bosses = 0, 0
        for _, its in ipairs(Dungeons.LIST) do
            if (its.raid == true) == (kind == "raid") then
                whole.cleared, whole.bosses = whole.cleared + RunTotals.Cleared(its.key),
                    whole.bosses + RunTotals.Bosses(its.key)
            end
        end
    end
    for key, many in pairs(by.dungeon.whole) do all.whole[key] = many + by.raid.whole[key] end
    all.whole.deaths = math.max(all.whole.deaths, Game.Statistic(DEATHS) or 0)
    columns, lines = {}, {}
    for _, column in ipairs({ by.dungeon, by.raid }) do
        if column.whole.entered + column.whole.cleared > 0 then columns[#columns + 1] = column end
    end
    if columns[2] then table.insert(columns, 1, all) end
    if all.runs == 0 then each = false end
end

-- A figure of a column in one of the two views, as it is written there; nil for none.
local function Written(column, key, one)
    if one then
        local runs = key == "gold" and column.golden or column.runs
        local sum = A_RUN[key] and runs > 0 and column.sum[key] / runs or 0
        if key == "spent" then return sum > 0 and Totals.Span(sum) or nil end
        if key == "gold" then return sum > 0 and Look.Gold(sum) or nil end
        if sum < 0.005 then return nil end
        return sum >= 100 and ns.Thousands(math.floor(sum + 0.5)) or (sum < 0.095 and "%.2f" or "%.1f"):format(sum)
    end
    local sum = column.whole[key] or column.sum[key] or 0
    if key == "gold" then return sum > 0 and Look.Gold(sum) or nil end
    return sum > 0 and (key == "spent" and Totals.Span(sum) or ns.Thousands(sum)) or nil
end

------------------------------------------------------------------ the table

-- What the other view has of a row, in every column; and since when, where that is the log's.
local function TellRow(key)
    if not key then return nil end
    local told = { A_RUN[key] and { W.DEEDS[key], each and W.IN_ALL or W.A_RUN } or W.DEEDS[key], long = true }
    if A_RUN[key] then
        for _, column in ipairs(columns) do
            local words = Written(column, key, not each)
            if words then told[#told + 1] = { W.RUN_WORDS[column.key], words } end
        end
    end
    if key == "gold" then ns.RunText.GoldParts(told, columns[1].sum, each and columns[1].golden or 1) end
    told[#told + 1] = W.DEED_TIPS[key]
    if each or not columns[1].whole[key] then told[#told + 1] = Since() end
    return told
end

local function Row(i)
    local row = CreateFrame("Frame", nil, pane.content)
    Controls.Ground(row)
    row.word, row.cells = Look.Write(row, Look.PLAIN, Look.PALE), {}
    Look.Tip(row, function() return TellRow(row.its) end)
    rows[i] = row
    return row
end

local function Table(y)
    -- The game counts last bosses alone: as long as the log has no others, those are the same as how many were cleared.
    local whole = not each and columns[1] and columns[1].whole or ns.EMPTY
    local twice = whole.bosses and whole.bosses == whole.cleared
    for _, key in ipairs(ORDER) do
        for _, column in ipairs(columns) do
            if Written(column, key, each) and not (key == "bosses" and twice) then
                lines[#lines + 1] = key
                break
            end
        end
    end
    for i = 1, math.max(#columns, #heads) do
        local head, column = heads[i] or Look.Write(page, Look.SMALL, Look.COLD), columns[i]
        heads[i] = head
        head:SetShown(column ~= nil)
        if column then
            Look.Say(head, W.RUN_WORDS[column.key], "RIGHT", Look.RIGHT - PAD - (#columns - i) * ACROSS, y + 1,
                ACROSS - 6, 10)
        end
    end
    local logged = ns.char.runs[1] ~= nil
    views.Put(logged and { { "each", W.A_RUN }, { "all", W.IN_ALL } } or ns.EMPTY, each and "each" or "all", "LEFT",
        Look.LEFT, y)
    local top = y + NEAR
    local high = math.max(LOW, math.min(ROW, (Look.FOOT - top) / math.max(1, #lines)))
    for i, key in ipairs(lines) do
        local row = rows[i] or Row(i)
        row.its = key
        Look.Place(row, 0, (i - 1) * high, WIDE, high)
        row.Ground(WIDE, high, false, i % 2 == 1)
        Look.Say(row.word, W.DEEDS[key], "LEFT", PAD, high / 2, NAMES - 10, 11)
        for n = 1, math.max(#columns, #row.cells) do
            local cell = row.cells[n] or Look.Write(row, Look.PLAIN, Look.CREAM)
            local words = columns[n] and Written(columns[n], key, each)
            row.cells[n] = cell
            cell:SetShown(words ~= nil)
            if words then Look.Say(cell, words, "RIGHT", WIDE - PAD - (#columns - n) * ACROSS, high / 2) end
        end
        row:Show()
    end
    for i = #lines + 1, #rows do rows[i]:Hide() end
    pane.Put(top, Look.FOOT - top + 2)
    pane.Set(#lines * high)
end

------------------------------------------------------------------ at his feet

-- The best there was in one run, or one after another: each with the run it was in, or that made it so many; no more of
-- them than there is room for. A run that was too easy (RunTotals.Trivial) is among them only for what it gave.
local KINDS, MOST = { "fastest", "gold", "bosses", "loot", "day", "streak", "xp" }, 6
local function Most()
    local most, streak, day, today, list = {}, 0, nil, {}, {}
    local function More(key, many, its)
        if many > 0 and (not most[key] or many > most[key].figure) then most[key] = { figure = many, its = its } end
    end
    for _, its in ipairs(RunTotals.Runs()) do
        local run = its.run
        More("gold", its.gold, its)
        More("loot", its.loot, its)
        More("xp", run.xp or 0, its)
        if run.day ~= day then day, today = run.day, {} end
        if not (its.key and RunTotals.Trivial(run, its.key)) then
            More("bosses", its.bosses, its)
            -- The same one counts once a day, as in the challenges.
            if its.deaths > 0 then
                streak = 0
            elseif its.cleared and not today[its.key] then
                streak, today[its.key] = streak + 1, true
                More("streak", streak, its)
            end
        end
        for key, part in pairs(its.parts) do
            if RunTotals.Timed(part) and not RunTotals.Trivial(run, key)
                and (not most.fastest or part.took < most.fastest.figure) then
                most.fastest = { figure = part.took, its = its, name = Dungeons.Name(key) }
            end
        end
    end
    local many, number = RunTotals.InADay(function() return true end)
    if number then More("day", many, RunTotals.Run(number)) end
    for _, key in ipairs(KINDS) do
        local one = most[key]
        if one and #list < MOST then
            local its = one.its
            list[#list + 1] = { figure = key == "fastest" and ns.RunText.Clock(one.figure)
                or key == "gold" and Look.Gold(one.figure) or one.figure,
                word = W.DEED_BEST[key][1],
                Click = function() ns.OpenRun(its.number) end,
                Tell = function()
                    return { one.name or its.name, Dates.DayName(its.run.day), W.DEED_BEST[key][2], W.OPEN_RUN,
                        long = true }
                end }
        end
    end
    best:SetShown(list[1] ~= nil)
    facts.Put(list, Look.SIDE, ns.Minimal() and BEST + 18 or CELLS, { each = 3, wide = EACH, high = LINE, size = Look.BIG,
        rows = true })
    return list[1] ~= nil
end

------------------------------------------------------------------ the page

function CareerPve.Make(window)
    page = ns.Stage.Page(window)
    figure, word = Look.Write(page, Look.GREAT, Look.GOLD), Look.Write(page, Look.PLAIN, Look.COLD)
    nothing = Look.Write(page, Look.PLAIN, Look.GRAY)
    Look.Say(nothing, W.NO_RUNS, "CENTER", (Look.LEFT + Look.RIGHT) / 2, 300)
    views = Controls.Switch(page, Look.PLAIN, function(key)
        each = key == "each"
        ns.Redraw()
    end, function(key) return key == "each" and { W.A_RUN, W.A_RUN_TIP } or { W.IN_ALL, W.RUN_ALL_TIP } end)
    pane = ns.ScrollPane.New(page, Look.LEFT, WIDE, 3 * ROW, function() end)
    best, facts = Look.Write(page.caption, Look.LARGE, Look.GOLD), ns.Stage.Facts(page.caption)
    Look.Say(best, W.YOUR_BEST, "LEFT", Look.SIDE, BEST)
end

function CareerPve.Draw()
    local foot = Raids()
    Read()
    Table(foot and foot + UNDER or Look.FIRST)
    local some = Most()
    nothing:SetShown(not (foot or lines[1] or some))
end

function CareerPve.Stage()
    return { place = ns.SummaryPve.Place(true), x = 234, y = 400, high = 296, pose = "ready", ride = true,
        mount = { 432, 366 }, top = BEST }
end
function CareerPve.Show(on) page.Turn(on) end

ns.Pages.Add(CareerPve, { key = "career", side = "pve", menu = 40 })

-- Its pieces, for the tests.
function CareerPve.Parts()
    return { page = page, figure = figure, word = word, nothing = nothing, views = views, raids = raids, heads = heads,
        rows = rows, lines = lines, columns = columns, best = best, facts = facts, pane = pane }
end
