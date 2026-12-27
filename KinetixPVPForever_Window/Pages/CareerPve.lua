local _, ns = ...
if not ns.NAME then return end

-- The Career of the tab PVE: at the left the player himself, before the dungeon or raid he was in last, with how many
-- dungeons he has cleared, and how many of all the raids' bosses he has ever killed; at the right what there was in all his
-- runs, in one of them on average, or the best there was in a single one, as is picked (here.view: "all", "each", "best").
-- What the game has a count of its own for is taken from that, as it goes further back than the log (CareerTotals.lua). How
-- much of a figure is from dungeons and how much from raids stands under the pointer; a click on a best leads to its run.

local CareerPve = {}
ns.CareerPve = CareerPve
local W, Look, Style, Totals, Dates, Rows = ns.W, ns.Look, ns.Style, ns.Totals, ns.Dates, ns.Rows
local Dungeons, RunText, CareerTotals, Stage = ns.Dungeons, ns.RunText, ns.CareerTotals, ns.Stage

local BIG, FACT = 503, 559.4                        -- the middles of the large figure, and of the line under it
local HE = { 257, 448, 310 }                        -- where he stands, and how tall
local ROW, GAP = 44, 6                              -- a row of the list, and from one to the next
local TOP = 60                                      -- at this level there is no more experience to earn
local ALL = { "bosses", "deaths", "wipes", "spent", "gold", "loot", "xp" }
local EACH = { "bosses", "deaths", "wipes", "spent", "gold", "xp" }
local BEST = { "fastest", "gold", "bosses", "loot", "xp", "day", "streak" }

local function Since()
    local first = ns.char.runs[1]
    return first and W.SINCE:format(Dates.Date(first.day)) or nil
end

------------------------------------------------------------------ at the left

-- How many of all the raids' bosses fell to him at least once, how many there are, and each raid with as much.
local function Raids()
    local killed, of, parts = 0, 0, {}
    for _, its in ipairs(ns.SummaryPve.Raids() or ns.EMPTY) do
        local many = ns.SharePve.Killed(its)
        killed, of = killed + many, of + its.usual
        parts[#parts + 1] = { Dungeons.Name(its.key), W.OF:format(many, its.usual) }
    end
    return killed, of, parts
end

function CareerPve.Left()
    local runs, cleared, bosses, ever = CareerTotals.Runs(), CareerTotals.Cleared()
    local killed, of, parts = Raids()
    return { x = HE[1], y = HE[2], high = HE[3], pose = "ready", dim = ns.SummaryPve.DIM, Draw = function(pen)
        local up = ns.Standing.Rise()
        if cleared + runs.all.whole.entered > 0 then
            Stage.Big(pen, { big = cleared, after = W.SO_CLEARED[cleared == 1 and 1 or 2], Tip = function()
                local lines = { { W.DEEDS.cleared, ns.Thousands(cleared) } }
                local entered = runs.dungeon.whole.entered
                if entered > cleared then lines[2] = { W.DEEDS.entered, ns.Thousands(entered) } end
                if bosses > 0 then lines[#lines + 1] = { W.RAIDS_CLEARED, ns.Thousands(bosses) } end
                lines[#lines + 1] = ever and W.EVER or Since()
                return lines
            end }, BIG - up)
        end
        if killed > 0 then
            Stage.Fact(pen, { W.OUT_OF:format(killed, of), W.SO_RAID_BOSSES, Tip = function()
                local lines = { W.RAID_BOSSES }
                for _, part in ipairs(parts) do lines[#lines + 1] = part end
                return lines
            end }, Style.LEFT, FACT - up)
        end
    end }
end

------------------------------------------------------------------ the list

local function Row(words, figure, its)
    its.words, its.figure, its.high, its.gap = words, figure, ROW, GAP
    return Rows.Plain(its)
end

-- How a figure is written, in all or for one run; nil for none.
local function Written(key, sum, each)
    if not sum or sum < 0.005 then return nil end
    if key == "gold" then return Look.Gold(sum) end
    if key == "spent" then return each and RunText.Clock(math.floor(sum + 0.5)) or Totals.Span(sum) end
    return each and CareerTotals.Each(sum, 1) or ns.Thousands(sum)
end
local function In(column, key, each)
    if not each then return column.whole[key] or column.sum[key] end
    local runs = key == "gold" and column.golden or column.runs
    return runs > 0 and (column.sum[key] or 0) / runs or nil
end

-- What of it is from dungeons and what from raids, where he was in both; what it is; and since when.
local function Tell(runs, key, each)
    local lines = { each and { W.DEEDS[key], W.A_RUN } or W.DEEDS[key], long = true }
    if runs.dungeon.runs > 0 and runs.raid.runs > 0 then
        for _, kind in ipairs({ "dungeon", "raid" }) do
            local words = Written(key, In(runs[kind], key, each), each)
            if words then lines[#lines + 1] = { W.RUN_WORDS[kind], words } end
        end
    end
    if key == "gold" then RunText.GoldParts(lines, runs.all.sum, each and runs.all.golden or 1) end
    lines[#lines + 1] = W.DEED_TIPS[key]
    if each or not runs.all.whole[key] then lines[#lines + 1] = Since() end
    return lines
end

-- As what he went in most often, the others under the pointer.
local function Role(runs)
    local sum, most = runs.all.sum, nil
    for _, role in ipairs({ "TANK", "HEALER", "DAMAGER" }) do
        if (sum[role] or 0) > (most and sum[most] or 0) then most = role end
    end
    if not most then return nil end
    return Row(W.DEEDS[most], sum[most], { Tip = function()
        local lines = { W.DEEDS[most] }
        for _, role in ipairs({ "TANK", "HEALER", "DAMAGER" }) do
            if role ~= most and sum[role] then lines[#lines + 1] = { W.DEEDS[role], ns.Thousands(sum[role]) } end
        end
        lines[#lines + 1], lines[#lines + 2] = W.DEED_TIPS[most], Since()
        return lines
    end })
end

local function Sums(each)
    local runs, list = CareerTotals.Runs(), {}
    -- The game counts last bosses alone: as long as the log has no others, those are as many as he has cleared.
    local whole = runs.all.whole
    for _, key in ipairs(each and EACH or ALL) do
        local words = Written(key, In(runs.all, key, each), each)
        if words and not (key == "bosses" and not each and whole.bosses == whole.cleared)
            and not (key == "xp" and ns.Character.Level() >= TOP) then
            list[#list + 1] = Row(each and W.IN_A_RUN[key] or W.DEEDS[key], words, { Tip = function()
                return Tell(runs, key, each)
            end })
        end
    end
    if not each then list[#list + 1] = Role(runs) end
    return list
end

local function Best()
    local most, list = CareerTotals.BestRuns(), {}
    for _, key in ipairs(BEST) do
        local one = most[key]
        if one and not (key == "xp" and ns.Character.Level() >= TOP) then
            local its, tip = one.its, W.DEED_BEST[key]
            local figure = key == "fastest" and RunText.Clock(one.figure) or key == "gold" and Look.Gold(one.figure)
                or one.figure
            list[#list + 1] = Row(tip[1], figure, { Click = function() ns.OpenRun(its.number) end, Tip = function()
                return { one.name or its.name, Dates.DayName(its.run.day), tip[2], W.OPEN_RUN, long = true }
            end })
        end
    end
    return list
end

local VIEWS = { { "all", W.IN_ALL }, { "each", W.A_RUN }, { "best", W.THE_BEST } }
local TIPS = { all = W.RUN_ALL_TIP, each = W.A_RUN_TIP, best = W.THE_BEST_RUN_TIP }
function CareerPve.Right(here)
    local view = here.view or "all"
    local list = view == "best" and Best() or Sums(view == "each")
    if not list[1] then
        list = { Rows.Plain({ words = W.SMALL:format(view == "all" and W.NO_RUNS or W.NONE_YET), bare = true }) }
    end
    list.choices, list.picked, list.Pick = VIEWS, view, function(key) here.view = key end
    list.Tip = function(key) return { TIPS[key], long = true } end
    return list
end

ns.Pages.Add(CareerPve, { key = "career", side = "pve", menu = 40 })
