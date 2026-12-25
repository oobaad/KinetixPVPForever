local _, ns = ...

-- What a run through a dungeon or raid is told with, on the card after it (ResultCard.lua) and on the pages: its name, how
-- far it came, its time as a clock has it, and its figures with what each is made of. A run is one of RunTotals.Runs.

local RunText = {}
ns.RunText = RunText
local W, Game, Look, Dungeons, RunTotals, Totals = ns.W, ns.Game, ns.Look, ns.Dungeons, ns.RunTotals, ns.Totals

function RunText.Name(its, brief) return its.key and Dungeons.Name(its.key, brief) or its.name end

-- So many seconds as a clock has them: "48:20", "1:12:05".
function RunText.Clock(seconds)
    seconds = math.floor(seconds + 0.5)
    local hours, minutes = math.floor(seconds / 3600), math.floor(seconds / 60) % 60
    if hours > 0 then return ("%d:%02d:%02d"):format(hours, minutes, seconds % 60) end
    return ("%d:%02d"):format(minutes, seconds % 60)
end

-- How far one came: that it was cleared, or how many of its bosses died.
function RunText.Far(its)
    if its.on then return W.ONGOING, Look.BRIGHT end
    if its.cleared then return W.CLEARED, Look.GREEN end
    if its.killed == 0 then return W.NO_BOSS, Look.PALE end
    if its.of then return W.BOSSES_OF:format(its.dead, its.of), Look.CREAM end
    return its.killed == 1 and W.ONE_BOSS or W.MANY_BOSSES:format(its.killed), Look.CREAM
end

-- Every boss with the time it died, and every fight lost with what was left of it: more lines for a tooltip.
function RunText.TellBosses(run, told)
    local all = {}
    for _, kill in ipairs(run.kills or ns.EMPTY) do all[#all + 1] = { at = kill[2], id = kill[1] } end
    for _, try in ipairs(run.tries or ns.EMPTY) do all[#all + 1] = { at = try[2], id = try[1], left = try[3] or 0 } end
    table.sort(all, function(a, b)
        if a.at ~= b.at then return a.at < b.at end
        return a.id < b.id
    end)
    for _, one in ipairs(all) do
        local boss, at = Dungeons.BossName(one.id), RunText.Clock(one.at)
        if one.left then
            told[#told + 1] = { boss, one.left > 0 and W.LEFT_OF_IT:format(one.left) or W.BOSS_HEADS.lost, tone = Look.RED }
        else
            told[#told + 1] = { boss, at }
        end
    end
    return told
end

-- What some gold is made of, for a tooltip, below what it has: the coins, and what a vendor gives for the rest; of so many
-- runs together the average of one.
local LEAST = 0.5                                   -- less than half a copper is none
function RunText.GoldParts(told, its, many)
    for _, half in ipairs({ { W.COINS, its.coins }, { W.LOOTED, its.worth } }) do
        local copper = half[2] / (many or 1)
        if copper >= LEAST then told[#told + 1] = { half[1], Look.Gold(copper) } end
    end
    return told
end

-- Its figures, each { figure, word, Tell, best: whether it is the best there was }: the time it took, how many of the bosses
-- died where it was cleared without some of them, the gold, the wipes, his deaths, the experience, the reputation.
function RunText.Facts(its)
    local run, sum, list = its.run, its.key and RunTotals.Of(its.key), {}
    local function Add(figure, words, Say, best)
        if figure and figure ~= 0 then list[#list + 1] = { figure = figure, word = words, Tell = Say, best = best } end
    end
    local best = sum ~= nil and sum.fastest == its.number and sum.timed > 1
    Add(RunText.Clock(its.time), best and W.BEST_TIME or W.JOURNAL_HEADS.took, function()
        local told = { best and W.BEST_RUN or W.JOURNAL_HEADS.took, { W.TIME_INSIDE, Totals.Span(run.inside or its.spent) } }
        if sum and sum.best and not best then told[3] = { W.BEST_TIME, RunText.Clock(sum.best) } end
        return told
    end, best)
    -- How many of its bosses died stands over it, unless that is told of as cleared.
    if its.cleared and its.of and its.dead < its.of then
        Add(W.OF:format(its.dead, its.of), W.BOSSES, function() return RunText.TellBosses(run, { W.BOSSES }) end)
    end
    local most = sum ~= nil and sum.richest == its.number and sum.golden > 1
    Add(its.gold > 0 and Look.Gold(its.gold) or nil, most and W.MOST_GOLD or W.GOLD, function()
        local told = RunText.GoldParts({ most and W.MOST_RUN or W.GOLD }, its)
        if sum and sum.most and not most then told[#told + 1] = { W.MOST_GOLD, Look.Gold(sum.most) } end
        return told
    end, most)
    Add(its.wipes, W.WIPES, function() return RunText.TellBosses({ tries = run.tries }, { W.WIPES }) end)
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
