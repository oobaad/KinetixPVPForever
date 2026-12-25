local _, ns = ...

-- What his runs add up to (Runs.lua): each of them, by the part of the dungeon it was in and how far he came; and for every
-- dungeon and raid how often he was in it and cleared it, his best time, what he died there, how often each boss fell, and
-- what it gave. Cleared is one whose last boss died. All of it is worked out anew once a run has come or one of them has
-- changed (Runs.lua tells of it, by RunTotals.Anew), and only as it is asked for.
-- Older than his log is the game's own count of each last boss he ever killed: where there is one, that is how often he has
-- cleared it.

local RunTotals = {}
ns.RunTotals = RunTotals
local Game, Dungeons, Runs = ns.Game, ns.Dungeons, ns.Runs

local HALF = 2                          -- a time counts where at least one in so many of its bosses died in it

local kept                              -- all of it, for the runs as they are

------------------------------------------------------------------ one run

-- Some gold, in copper, to a whole silver: so what is written of several adds up.
local function Silver(copper) return math.floor((copper or 0) / 100 + 0.5) * 100 end

-- One run by its number: { run, number, key (its part, or the only one there is; nil where it is none of ours, or nothing
-- tells which part it was), name, parts: { [key] = { dead: how many of all its bosses, extra: how many of those met only at
-- times, cleared, took: the seconds to its last boss } }, dead, of: the same of its own part, cleared, took, spent: how long
-- it went on, time: what it took, to its last boss where it was cleared, else all of that }.
local function One(number, run)
    local its = { run = run, number = number, parts = {}, dead = 0, killed = #(run.kills or ns.EMPTY) }
    local list, most = Dungeons.Of(run.map), nil
    for _, kill in ipairs(run.kills or ns.EMPTY) do
        local boss = Dungeons.Boss(kill[1])
        if boss then
            local key = boss.of.key
            local part = its.parts[key] or { key = key, dead = 0, extra = 0 }
            its.parts[key] = part
            if boss.extra then part.extra = part.extra + 1 else part.dead = part.dead + 1 end
            if boss.last then part.cleared, part.took = true, kill[2] end
            if not most or part.dead > most.dead or part.dead == most.dead and boss.of.place > most.place then
                most = part
                most.place = boss.of.place
            end
        end
    end
    if not most and list and not list[2] then
        most = { key = list[1].key, dead = 0, extra = 0 }
        its.parts[most.key] = most
    end
    if most then
        its.key, its.dead, its.cleared, its.took = most.key, most.dead, most.cleared, most.took
        its.of = Dungeons.Get(most.key).usual
        its.name = Dungeons.Name(most.key)
    else
        its.name = Dungeons.MapName(run.map) or run.name or ns.W.UNKNOWN
    end
    its.spent = math.max(0, (run.till or run.at) - run.at - (run.pause or 0))
    its.time = its.cleared and its.took or its.spent
    its.at = run.till or run.at
    its.bosses, its.deaths, its.wipes, its.loot, its.rep = its.killed, run.deaths or 0, #(run.tries or ns.EMPTY),
        #(run.loot or ns.EMPTY), 0
    for _, more in pairs(run.rep or ns.EMPTY) do its.rep = its.rep + more end
    its.coins, its.worth = Silver(run.coins), Silver(run.worth)
    its.gold = its.coins + its.worth
    return its
end

-- Whether a time is one to go by: he was in it from its beginning, as far as its bosses tell.
local function Timed(part)
    local its = Dungeons.Get(part.key)
    return part.took ~= nil and (its.tribute or part.dead * HALF >= its.usual)
end
RunTotals.Timed = Timed

-- Whether one was too easy: the highest there was in the group has outgrown that dungeon (or that part of one), by its key,
-- as far as their levels were written down. It stays what it was in the History, on its card and on the dungeon's own page;
-- but nothing that praises him or tells others of it counts it: the challenges and their Milestones, "Your best" on the page
-- Career, the line in the guild's chat, the gesture after it. All of those ask here, and whatever comes to them has to.
function RunTotals.Trivial(run, key)
    return Dungeons.Outgrown(Dungeons.Get(key), math.max(run.high or 0, run.level or 0))
end

------------------------------------------------------------------ all of them

local function Sum(key)
    return { key = key, runs = 0, cleared = 0, trivial = 0, deaths = 0, tries = 0, timed = 0, seconds = 0, golden = 0,
        gold = 0, coins = 0, worth = 0, kills = {}, lost = {}, rep = {}, loot = {} }
end

local function All()
    local runs, now = ns.char.runs, Runs.Now()
    if kept and kept.list == runs and kept.many == #runs and not kept.stale then return kept end
    kept = { list = runs, many = #runs, of = {}, one = {}, last = nil }
    for number, run in ipairs(runs) do
        local its = One(number, run)
        its.on = run == now
        kept.one[number] = its
        for key, part in pairs(its.parts) do
            local sum = kept.of[key] or Sum(key)
            kept.of[key] = sum
            sum.runs = sum.runs + 1
            if part.cleared then
                sum.cleared = sum.cleared + 1
                if RunTotals.Trivial(run, key) then sum.trivial = sum.trivial + 1 end
            end
            if part.key == its.key then
                sum.deaths, sum.tries = sum.deaths + (run.deaths or 0), sum.tries + #(run.tries or ns.EMPTY)
                for id, more in pairs(run.rep or ns.EMPTY) do sum.rep[id] = (sum.rep[id] or 0) + more end
                for _, id in ipairs(run.loot or ns.EMPTY) do sum.loot[#sum.loot + 1] = id end
                -- The one that goes on now still has some to come.
                if run.coins and (its.cleared or not its.on) then
                    sum.golden, sum.gold = sum.golden + 1, sum.gold + its.gold
                    sum.coins, sum.worth = sum.coins + its.coins, sum.worth + its.worth
                    if its.gold > (sum.most or 0) then sum.most, sum.richest = its.gold, number end
                end
            end
            if Timed(part) then
                sum.timed, sum.seconds = sum.timed + 1, sum.seconds + part.took
                if not sum.best or part.took < sum.best then sum.best, sum.fastest = part.took, number end
            end
            sum.last, sum.latest = its.at, number
        end
        for _, kill in ipairs(run.kills or ns.EMPTY) do
            local boss = Dungeons.Boss(kill[1])
            local sum = boss and kept.of[boss.of.key]
            if sum then sum.kills[boss.place] = (sum.kills[boss.place] or 0) + 1 end
        end
        for _, try in ipairs(run.tries or ns.EMPTY) do
            local boss = Dungeons.Boss(try[1])
            local sum = boss and kept.of[boss.of.key]
            if sum then sum.lost[boss.place] = (sum.lost[boss.place] or 0) + 1 end
        end
    end
    return kept
end
function RunTotals.Anew() if kept then kept.stale = true end end

-- One run by its number, as above; on: it goes on now. All of them, the first one first. Of each there are also the sums a
-- list has: bosses, deaths, wipes, loot (how many rare pieces), rep (of all factions together), gold (in copper), and of
-- that coins and worth, what he looted.
function RunTotals.Run(number) return All().one[number] end
function RunTotals.Runs() return All().one end

-- Whether one was through a raid; where nothing tells which part of its map it was in, that is as with the map's first, and
-- on a map that is not known, by how many it is for.
function RunTotals.IsRaid(its)
    local place = its.key and Dungeons.Get(its.key) or (Dungeons.Of(its.run.map) or ns.EMPTY)[1]
    if place then return place.raid == true end
    return (its.run.many or 1) > Dungeons.PARTY
end

-- The runs day by day, the last one first: { day, rows: those of that day, and their sums: bosses, deaths, wipes, loot, rep,
-- gold, cleared (how many), time and spent (the seconds) } each. Fits(its): whether one is among them; nil: all are.
local SUMS = { "bosses", "deaths", "wipes", "loot", "rep", "gold", "time", "spent" }
function RunTotals.Days(Fits)
    local days, runs = {}, All().one
    for number = #runs, 1, -1 do
        local its = runs[number]
        if not Fits or Fits(its) then
            local day = days[#days]
            if not day or day.day ~= its.run.day then
                day = { day = its.run.day, rows = {}, cleared = 0 }
                for _, key in ipairs(SUMS) do day[key] = 0 end
                days[#days + 1] = day
            end
            day.rows[#day.rows + 1] = its
            day.cleared = day.cleared + (its.cleared and 1 or 0)
            for _, key in ipairs(SUMS) do day[key] = day[key] + its[key] end
        end
    end
    return days
end

-- What there is of a dungeon or raid: { runs, cleared, trivial (how many of those were too easy), deaths, tries (fights with
-- a boss lost), timed (how many of its times count), seconds (all those together), best, fastest (the number of that run),
-- kills and lost by the boss's place, rep by the faction's number, loot (all the numbers of rare pieces), golden (how many
-- of the runs have their gold written down), gold, coins and worth (of those together, in copper), most, richest (the number
-- of that run), last (when), latest (that run's number) }; nil for none.
function RunTotals.Of(key) return All().of[key] end
-- One of its bosses, by its place: { kills, lost (fights with it), closest (the least of its health that was left in one,
-- out of a hundred; nil where it was not told), last (when it died last), latest (the number of that run) }.
function RunTotals.Boss(key, place)
    local its, sum = Dungeons.Get(key), All().of[key]
    local boss = { kills = sum and sum.kills[place] or 0, lost = sum and sum.lost[place] or 0 }
    for number, run in ipairs(ns.char.runs) do
        for _, kill in ipairs(run.map == its.map and run.kills or ns.EMPTY) do
            if Dungeons.Boss(kill[1]) == its.bosses[place] then
                boss.last, boss.latest = run.at + (run.pause or 0) + kill[2], number
            end
        end
        for _, try in ipairs(run.map == its.map and run.tries or ns.EMPTY) do
            if try[3] and Dungeons.Boss(try[1]) == its.bosses[place] then
                boss.closest = math.min(boss.closest or 100, try[3])
            end
        end
    end
    return boss
end
-- The keys of those he has been in.
function RunTotals.Seen()
    local seen = {}
    for key in pairs(All().of) do seen[key] = true end
    return seen
end

-- How often he has cleared one: by the game's own count, where it has one and knows of no fewer than the log, else as the
-- log has it. whole: whether that is all there ever were.
function RunTotals.Cleared(key)
    local its, sum = Dungeons.Get(key), All().of[key]
    local own = sum and sum.cleared or 0
    local ever = its and its.count and Game.Statistic(its.count)
    if ever and ever >= own then return ever, true end
    return own, its and its.count ~= nil and Game.Counted() or false
end
-- How often he has earned it: all of those but the ones that were too easy, as far as the log knows of them. The game's own
-- count does not tell at which level that was.
function RunTotals.Earned(key)
    local sum = All().of[key]
    return (RunTotals.Cleared(key)) - (sum and sum.trivial or 0)
end

-- The most different ones he has cleared in one day, none of them too easy, each part of a dungeon by itself; Fits(its):
-- whether one is among them. Given back with the number of the run that made it so many.
function RunTotals.InADay(Fits)
    local most, best, day, had, many = 0, nil, nil, {}, 0
    for number, one in ipairs(All().one) do
        if one.run.day ~= day then day, had, many = one.run.day, {}, 0 end
        for key, part in pairs(one.parts) do
            if part.cleared and not had[key] and Fits(Dungeons.Get(key)) and not RunTotals.Trivial(one.run, key) then
                had[key], many = true, many + 1
            end
        end
        if many > most then most, best = many, number end
    end
    return most, best
end

-- How many of its bosses he has killed, each time one counted: the last one as often as it was cleared.
function RunTotals.Bosses(key)
    local its, sum = Dungeons.Get(key), All().of[key]
    local many = RunTotals.Cleared(key)
    for place, more in pairs(sum and sum.kills or ns.EMPTY) do
        if its.bosses[place] ~= its.last then many = many + more end
    end
    return many
end
