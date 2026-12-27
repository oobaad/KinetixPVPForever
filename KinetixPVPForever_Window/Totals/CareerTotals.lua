local _, ns = ...
if not ns.NAME then return end

-- What he ever did, not only since this log began: by the game's own count, which goes on whether or not anything is written
-- down, and by the log where the game has no count of something, or less of it. For the page Career, for the Summary, and
-- for what he does in a game of a battleground on average.

local CareerTotals = {}
ns.CareerTotals = CareerTotals
local Game, PageTotals, Dungeons, RunTotals = ns.Game, ns.PageTotals, ns.Dungeons, ns.RunTotals

CareerTotals.ORDER = { "kills", "blows", "deaths", "damage", "healing", "flags", "returned", "bases", "held", "towers",
    "guarded" }
local COUNTS = Game.COUNTS                          -- the game's numbers for these counts, for each battleground
local WORLD_KILLS, WORLD_BLOWS, DUELS_WON, DUELS_LOST = 381, 1488, 319, 320

------------------------------------------------------------------ battlegrounds

-- All his games of a battleground, or of whatever PageTotals.Summary has: won and lost.
function CareerTotals.Games(its)
    local many, played = Game.GamesOf(its.key)
    if played and played >= its.won + its.lost and many >= its.won then return many, played - many end
    return its.won, its.lost
end

-- The kills in all battlegrounds together, and those out in the world; the killing blows out there.
function CareerTotals.Kills()
    local sum = 0
    for _, its in pairs(COUNTS) do sum = sum + (Game.Statistic(its.kills) or 0) end
    return sum, Game.Statistic(WORLD_KILLS) or 0, Game.Statistic(WORLD_BLOWS) or 0
end
-- The duels: won and lost.
function CareerTotals.Duels() return Game.Statistic(DUELS_WON) or 0, Game.Statistic(DUELS_LOST) or 0 end

-- So many in so many games: "18.1" in one, a whole figure from a hundred on, "0.02" where it is that few; nil for next to
-- none.
function CareerTotals.Each(many, games)
    local one = many and games and games > 0 and many / games or 0
    if one < 0.005 then return nil end
    return one >= 100 and ns.Thousands(math.floor(one + 0.5)) or (one < 0.095 and "%.2f" or "%.1f"):format(one)
end

-- Of a battleground the games won and lost, and of each count how much there was (sum, nil for none), in how many games
-- (games), those with none of it too: the game's own, where it is that which tells the games; or the log's.
local function Field(its)
    local won, lost = CareerTotals.Games(its)
    local field = { key = its.key, name = its.name, won = won, lost = lost, sum = {}, games = {} }
    local did, of = PageTotals.Each(its.key)
    local _, played = Game.GamesOf(its.key)
    local counts = played == won + lost and COUNTS[its.key] or ns.EMPTY
    for _, what in ipairs(CareerTotals.ORDER) do
        local figure, known = counts[what] and Game.Statistic(counts[what]) or 0, did[what] and did[what] * of[what] or 0
        local own = counts[what] ~= nil and figure >= known
        field.sum[what] = math.max(figure, known) > 0 and math.max(figure, known) or nil
        field.games[what] = own and won + lost or not own and of[what] or nil
    end
    return field
end
-- Of one, by its key; of all those he has been in, in their order.
function CareerTotals.Field(key)
    for _, its in ipairs((PageTotals.Summary())) do
        if its.key == key then return Field(its) end
    end
end
function CareerTotals.Fields()
    local list = {}
    for _, its in ipairs((PageTotals.Summary())) do
        local field = Field(its)
        if field.won + field.lost > 0 then list[#list + 1] = field end
    end
    return list
end
-- All of them together, in the same way; and those (fields).
function CareerTotals.All()
    local all = { won = 0, lost = 0, sum = {}, games = {}, fields = CareerTotals.Fields() }
    for _, field in ipairs(all.fields) do
        all.won, all.lost = all.won + field.won, all.lost + field.lost
        for _, what in ipairs(CareerTotals.ORDER) do
            if field.sum[what] then all.sum[what] = (all.sum[what] or 0) + field.sum[what] end
            all.games[what] = (all.games[what] or 0) + (field.games[what] or 0)
        end
    end
    return all
end

------------------------------------------------------------------ dungeons and raids

-- How many dungeons he has cleared, and how many raids; how many bosses he has killed in all of them; whether the game tells
-- any of it, which goes further back than the log.
function CareerTotals.Cleared()
    local dungeons, raids, killed, ever = 0, 0, 0, false
    for _, its in ipairs(Dungeons.LIST) do
        local many, whole = RunTotals.Cleared(its.key)
        if its.raid then raids = raids + many else dungeons = dungeons + many end
        killed, ever = killed + RunTotals.Bosses(its.key), ever or whole
    end
    return dungeons, raids, killed, ever
end

-- The game's numbers for its own counts: how often he went into one, and died in one; and all those deaths.
local INSIDE = { dungeon = { entered = { 932 }, deaths = { 918 } },
    raid = { entered = { 933, 934, 64184 }, deaths = { 917, 64183, 64185 } } }
local DEATHS = 321
local SUMS = { "bosses", "wipes", "deaths", "spent", "gold", "coins", "worth", "loot" }

local function Statistics(list)
    local sum = 0
    for _, id in ipairs(list) do sum = sum + (Game.Statistic(id) or 0) end
    return sum
end

-- His runs through dungeons and through raids, and all of them (dungeon, raid, all): how many the log has (runs), of how
-- many of those the gold is written down (golden), what was in them (sum: those above, xp, and as what he went, by the
-- game's word for the role), and what there is in all, where the game counts that too (whole: entered, cleared, bosses,
-- deaths).
function CareerTotals.Runs()
    local found = {}
    for _, kind in ipairs({ "all", "dungeon", "raid" }) do
        found[kind] = { runs = 0, golden = 0, sum = {}, whole = { entered = 0, cleared = 0, bosses = 0, deaths = 0 } }
    end
    for _, its in ipairs(RunTotals.Runs()) do
        for _, kind in ipairs({ "all", RunTotals.IsRaid(its) and "raid" or "dungeon" }) do
            local column = found[kind]
            local sum, role = column.sum, its.run.role
            column.runs, column.golden = column.runs + 1, column.golden + (its.run.coins and 1 or 0)
            for _, key in ipairs(SUMS) do sum[key] = (sum[key] or 0) + its[key] end
            sum.xp = (sum.xp or 0) + (its.run.xp or 0)
            if role then sum[role] = (sum[role] or 0) + 1 end
        end
    end
    for kind, counts in pairs(INSIDE) do
        local column = found[kind]
        local whole = column.whole
        whole.entered = math.max(column.runs, Statistics(counts.entered))
        whole.deaths = math.max(column.sum.deaths or 0, Statistics(counts.deaths))
        for _, its in ipairs(Dungeons.LIST) do
            if (its.raid == true) == (kind == "raid") then
                whole.cleared = whole.cleared + (RunTotals.Cleared(its.key))
                whole.bosses = whole.bosses + RunTotals.Bosses(its.key)
            end
        end
    end
    local whole = found.all.whole
    for key in pairs(whole) do whole[key] = found.dungeon.whole[key] + found.raid.whole[key] end
    whole.deaths = math.max(whole.deaths, Game.Statistic(DEATHS) or 0)
    return found
end

-- The best there was in one run, or one after another, by its name: { figure, its: the run it was in, or that made it so
-- many; name: of the dungeon, where the run went through more } each. A run that was too easy (RunTotals.Trivial) is among
-- them only for what it gave.
function CareerTotals.BestRuns()
    local most, streak, day, today = {}, 0, nil, {}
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
        for _, part in ipairs(its.came) do
            if RunTotals.Timed(part) and not RunTotals.Trivial(run, part.key)
                and (not most.fastest or part.took < most.fastest.figure) then
                most.fastest = { figure = part.took, its = its, name = Dungeons.Name(part.key) }
            end
        end
    end
    local many, number = RunTotals.InADay(function() return true end)
    if number then More("day", many, RunTotals.Run(number)) end
    return most
end
