local _, ns = ...

-- The challenges of the window's other half: dungeons and raids. How they work, and how far he is told to others, is in
-- Challenges.lua and SharePve.lua; here is what they are, and how far he is with each: by the game's own count of every
-- last boss he ever killed, where it has one, else by his runs, which are written down since version 2.0.0.
-- A dungeon the highest in the group has outgrown is too easy for any of them (RunTotals.Trivial), but for those that have
-- each dungeon once and no more: how many different ones he has cleared. For a challenge that highest level has to be known,
-- as it is since version 2.1.0, and at least half of what usually is in it dead, as with a time (RunTotals.Timed). In a row,
-- and in a day, the same dungeon counts once a day. A raid may take several evenings: what counts of it is all of them.

local Challenges, Game, Dungeons, RunTotals = ns.Challenges, ns.Game, ns.Dungeons, ns.RunTotals

local TOP = 52                          -- the dungeons for the highest level are those nobody is meant to enter below this
local FEW = 3                           -- players
local FAIR = "2.3.1"                    -- the first version that leaves out what was too easy
-- In this order they are told to others: a new one comes after the last, and none is ever taken out or moved. What each
-- has is told in Challenges.lua; raid: he stands in a raid with it.
local LIST = {
    { key = "cleared", steps = { 10, 50, 100, 250, 500 }, quiet = true, fair = FAIR },
    { key = "kinds", steps = { 5, 10, 15, 20, 30 }, quiet = true },
    { key = "top", steps = { 1, 3, 5, 7, 9 }, quiet = true },
    { key = "flawless", steps = { 1, 5, 10, 25, 50 }, quiet = true, log = true, fair = FAIR },
    { key = "full", steps = { 1, 5, 10, 25, 50 }, quiet = true, log = true, fair = FAIR },
    { key = "day", steps = { 2, 3, 5, 7, 10 }, quiet = true, log = true, fair = FAIR },
    { key = "bosses", steps = { 5, 25, 50, 100, 250 }, quiet = true, log = true, raid = true },
    { key = "heads", steps = { 3, 6, 12, 18, 23 }, legend = 5, log = true, raid = true },
    { key = "raids", steps = { 1, 3, 5, 10, 25 }, quiet = true, raid = true },
    { key = "guildruns", steps = { 5, 10, 25, 50, 100 }, quiet = true, log = true, fair = FAIR },
    { key = "people", steps = { 10, 25, 50, 100, 250 }, quiet = true, log = true, fair = FAIR },
    { key = "keys", steps = { 1, 3, 5, 7, 10 }, quiet = true },
    { key = "epics", steps = { 1, 4, 8, 12, 16 }, quiet = true },
    { key = "factions", steps = { 1, 3, 5, 10, 15 }, quiet = true },
    { key = "few", steps = { 1, 3, 5, 7, 9 }, legend = 4, log = true },
    { key = "solo", steps = { 1, 2, 3, 5, 7 }, legend = 1, log = true },
    { key = "unhurt", steps = { 1, 3, 5, 10, 15 }, legend = 4, log = true, fair = FAIR },
    { key = "wipeless", steps = { 1, 3, 5, 10, 25 }, legend = 4, log = true, raid = true },
    { key = "half", steps = { 1, 2, 3, 5, 10 }, legend = 3, log = true, raid = true },
    { key = "standing", steps = { 1, 5, 10, 25, 50 }, legend = 4, log = true, raid = true },
}
local ORDER = { "few", "solo", "unhurt", "wipeless", "half", "standing", "heads" }
local EPICS, FACTIONS = 927, 377        -- the game's counts of the places he has worn an epic piece in, and of the most
                                        -- factions he was exalted with

-- Whether the highest level there was in a run's group was written down.
local function Known(run) return run.high ~= nil or (run.many or 1) == 1 end

-- What a raid that was cleared took in all: its last run, by the number, and those before it that same week, as long as
-- none of them killed what died later on, as that would be another week's by its own calendar. The fights lost, the most
-- players there were at once, and how many of its usual bosses died.
local function Evenings(runs, last)
    local own, dead = runs[last], {}
    local its, sum = Dungeons.Get(own.key), { tries = 0, many = 1, dead = 0 }
    for number = last, 1, -1 do
        local one, fell = runs[number], {}
        if one.run.map == own.run.map then
            if Game.WeekOf(one.run.at) ~= Game.WeekOf(own.run.at) then break end
            for _, kill in ipairs(one.run.kills or ns.EMPTY) do
                local boss = Dungeons.Boss(kill[1])
                if boss and boss.of == its then
                    if dead[boss.place] then return sum, its end
                    fell[boss.place] = boss
                end
            end
            for place, boss in pairs(fell) do
                dead[place], sum.dead = true, sum.dead + (boss.extra and 0 or 1)
            end
            sum.tries, sum.many = sum.tries + one.wipes, math.max(sum.many, one.run.many or 1)
        end
    end
    return sum, its
end

-- What takes skill, of all his runs.
local function Skill(sum)
    local few, solo, row, runs = {}, {}, 0, RunTotals.Runs()
    local day, today = nil, {}                          -- of the row, those that have counted on the day of the run before
    for number, one in ipairs(runs) do
        local run, its = one.run, one.key and Dungeons.Get(one.key)
        if run.day ~= day then day, today = run.day, {} end
        if its and its.raid then
            for _, kill in ipairs(run.kills or ns.EMPTY) do sum.standing = sum.standing + (kill[3] and 1 or 0) end
            if one.cleared then
                local all, place = Evenings(runs, number)
                if all.dead * 2 >= place.usual then
                    sum.wipeless = sum.wipeless + (all.tries == 0 and 1 or 0)
                    sum.half = sum.half + (all.many * 2 <= place.many and 1 or 0)
                end
            end
        elseif its and Known(run) then
            for _, part in ipairs(one.all) do
                local key = part.key
                local good = not RunTotals.Trivial(run, key) and RunTotals.Timed(part)
                if good and Dungeons.Get(key).low >= TOP then
                    few[key] = few[key] or part.many <= FEW
                    solo[key] = solo[key] or part.many == 1
                end
                if run.fell and part.deaths + part.fell > 0 then
                    if not RunTotals.Trivial(run, key) then row = 0 end
                elseif run.fell and good and not today[key] then
                    row, today[key] = row + 1, true
                    sum.unhurt = math.max(sum.unhurt, row)
                end
            end
            -- Who died in one that was not cleared; on the way out of one that was, nobody asks.
            if run.fell and one.left and one.late > 0 and not RunTotals.Trivial(run, one.left) then row = 0 end
        end
    end
    for _, on in pairs(few) do sum.few = sum.few + (on and 1 or 0) end
    for _, on in pairs(solo) do sum.solo = sum.solo + (on and 1 or 0) end
    sum.now.unhurt = row
end

local function Reckon(sum)
    for _, key in ipairs({ "cleared", "kinds", "top", "flawless", "full", "day", "bosses", "heads", "raids", "guildruns",
        "people", "keys", "few", "solo", "unhurt", "wipeless", "half", "standing" }) do sum[key] = 0 end
    Skill(sum)
    for _, its in ipairs(Dungeons.LIST) do
        local many = RunTotals.Cleared(its.key)
        if its.raid then
            sum.raids, sum.bosses = sum.raids + many, sum.bosses + RunTotals.Bosses(its.key)
            sum.heads = sum.heads + ns.SharePve.Killed(its)
        elseif many > 0 then
            sum.cleared, sum.kinds = sum.cleared + RunTotals.Earned(its.key), sum.kinds + 1
            if its.low >= TOP then sum.top = sum.top + 1 end
        end
    end
    local met = {}
    for _, one in ipairs(RunTotals.Runs()) do
        local good = false
        for _, part in ipairs(one.all) do
            if not RunTotals.Trivial(one.run, part.key) then
                good = true
                if not Dungeons.Get(part.key).raid then
                    if part.deaths == 0 then sum.flawless = sum.flawless + 1 end
                    if part.dead >= Dungeons.Get(part.key).usual then sum.full = sum.full + 1 end
                end
            end
        end
        if good then
            for _, n in ipairs(one.run.with or ns.EMPTY) do
                sum.people, met[n] = sum.people + (met[n] and 0 or 1), true
            end
            if one.run.guild then sum.guildruns = sum.guildruns + 1 end
        end
    end
    sum.day = RunTotals.InADay(function(its) return not its.raid end)
    for _, its in ipairs(ns.Attunements.All()) do sum.keys = sum.keys + (its.had and 1 or 0) end
    sum.epics, sum.factions = Game.Statistic(EPICS) or 0, Game.Statistic(FACTIONS) or 0
end

Challenges.Add(LIST, ORDER, Reckon)
