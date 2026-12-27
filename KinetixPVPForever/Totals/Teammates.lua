local _, ns = ...

-- His games with others, added up from the history (KnownPlayers.lua keeps who queued with him): his record with each of
-- them, the groups he has queued with, how he does alone, and his runs of games won, all of them and those with the
-- guild. Only a game he was in to its end counts, with those who were in it to its end too; one he left early himself
-- ends his run, and is nobody's record. All of it is worked out anew once a game has come to the log or one of it has
-- changed (Anew), and only as it is asked for: the log changes with every kill, and may have thousands of games.
-- A group is the same one as long as no more than one in four of it is another, himself counted: it has the ones who were
-- in it last. A run goes on with each game won; anything else ends it.
-- Teammates has all of this of the battlegrounds. Teammates.Pve has the same of his runs through dungeons and raids
-- (RunTotals.lua): there one is won that was cleared, and lost any other. Teammates.Of(pve): the one or the other.

local Teammates, Pve = {}, {}
ns.Teammates, Teammates.Pve = Teammates, Pve
local Game, History, KnownPlayers = ns.Game, ns.History, ns.KnownPlayers

local STEPS = { 5, 10, 15, 25, 50 }     -- the runs that are a challenge
Teammates.STEPS = STEPS
local ENDS = { won = true, lost = true, draw = true }

local function Record() return { won = 0, lost = 0, draw = 0, games = 0 } end
local function Reckon(sum, result, at) sum[result], sum.games, sum.last = sum[result] + 1, sum.games + 1, at end
-- The same with one for each battleground besides (fields).
local function Tally()
    local its = Record()
    its.fields = {}
    return its
end
local function Count(sum, key, result, at)
    sum.fields[key] = sum.fields[key] or Record()
    Reckon(sum, result, at)
    Reckon(sum.fields[key], result, at)
end
local function Run() return { now = 0, best = 0, steps = {} } end
local function Go(run, result, at)
    if result ~= "won" then
        run.now = 0
        return
    end
    run.now = run.now + 1
    run.best = math.max(run.best, run.now)
    for _, step in ipairs(STEPS) do
        if run.now == step and not run.steps[step] then run.steps[step] = at end
    end
end

-- What these are made from: List(): the list it is, another one where it has changed; Each(Take): Take(number, result, key,
-- at, with, guild, alone) for each of them, in their order; and Sums gives all that the pages ask of them to its.
local function Sums(its_, List, Each)
    local kept                              -- all of it, for the games of the log as they are

    -- The group that so many are, each by his place in the list of those he has met: of several the one that has the most of
    -- them, of these the one that played last; nil for none. Any two that are one have somebody in both besides himself:
    -- only those are looked at that one of them is in (kept.of: the groups by who is in them). round: which search it is,
    -- some: those it looks at, both: how many of them are in one; used again and again, as there may be thousands.
    local round, some, marks = 0, {}, {}
    local function Find(with)
        local many, found = 0, nil
        round = round + 1
        for _, n in ipairs(with) do
            for _, group in ipairs(kept.of[n] or ns.EMPTY) do
                if group.round ~= round then
                    many = many + 1
                    group.round, group.both, some[many] = round, 1, group
                end
                group.both = group.both + 1
            end
        end
        for i = 1, many do
            local group = some[i]
            local all = math.max(#group.with, #with) + 1
            if (all - group.both) * 4 <= all and (not found or group.both > found.both
                or group.both == found.both and group.number > found.number) then
                found = group
            end
            some[i] = nil
        end
        return found
    end
    -- From now on these are in a group.
    local function Fill(group, with)
        local of = kept.of
        round = round + 1
        for _, n in ipairs(with) do marks[n] = round end
        for _, n in ipairs(group.with or ns.EMPTY) do
            if marks[n] == round then
                marks[n] = 0
            else
                for i, its in ipairs(of[n]) do
                    if its == group then
                        table.remove(of[n], i)
                        break
                    end
                end
            end
        end
        for _, n in ipairs(with) do
            if marks[n] == round then
                of[n] = of[n] or {}
                of[n][#of[n] + 1] = group
            end
        end
        group.with = with
    end

    local function All()
        local log = List()
        if kept and kept.log == log and kept.many == #log then return kept end
        kept = { log = log, many = #log, people = {}, groups = {}, of = {}, alone = Tally(), grouped = Record(),
            guild = Record(), own = Run(), ours = Run(), streak = {}, run = {}, game = {} }
        Each(function(number, result, key, at, with, guild, alone)
            Go(kept.own, result, at)
            kept.streak[number] = kept.own.now
            if guild then Go(kept.ours, result, at) end
            if not ENDS[result] then return end
            if guild then Reckon(kept.guild, result, at) end
            if alone then Count(kept.alone, key, result, at) end
            for _, n in ipairs(with or ns.EMPTY) do
                local its = kept.people[n]
                if not its then
                    its = Tally()
                    its.n, kept.people[n] = n, its
                end
                Count(its, key, result, at)
            end
            if not with then return end
            Reckon(kept.grouped, result, at)
            local group = Find(with)
            if not group then
                group = Tally()
                group.run, group.first, kept.groups[#kept.groups + 1] = 0, number, group
            end
            group.number, kept.game[number] = number, group
            Fill(group, with)
            Count(group, key, result, at)
            group.run = result == "won" and group.run + 1 or 0
            kept.run[number] = group.run
        end)
        table.sort(kept.groups, function(a, b)
            if a.last ~= b.last then return a.last > b.last end
            return a.number > b.number
        end)
        return kept
    end
    -- A game of the log has changed: how it ended, or who was in it with him.
    function its_.Anew() kept = nil end

    ------------------------------------------------------------------ what the pages ask for

    -- His record with one, by his name: { won, lost, draw, games, last (when the last of them ended), fields: the same by
    -- the battleground's key }; nil where he never queued with him.
    function its_.With(name) return All().people[KnownPlayers.Number(name) or 0] end

    -- Everyone he has queued with: those records, each with its n, his place in the list of those he has met. The latest
    -- first.
    function its_.People()
        local list = {}
        for _, its in pairs(All().people) do list[#list + 1] = its end
        table.sort(list, function(a, b)
            if a.last ~= b.last then return a.last > b.last end
            if a.games ~= b.games then return a.games > b.games end
            return a.n < b.n
        end)
        return list
    end

    -- The groups he has queued with, the latest first: such a record each, with: who was in it last, but himself; run: how
    -- many games in a row they have won now; first: the number of their first game in the log. The record of the games he
    -- queued for alone, by battleground too, of those with any of them, and of those with the guild; nil where there are
    -- none.
    function its_.Groups() return All().groups end
    function its_.Alone() return All().alone.games > 0 and All().alone or nil end
    function its_.Grouped() return All().grouped.games > 0 and All().grouped or nil end
    function its_.Guild() return All().guild.games > 0 and All().guild or nil end

    -- The names of so many, each by his place in the list of those he has met: the one he has played with most first.
    function its_.Names(with)
        local names, played = {}, {}
        for i, n in ipairs(with) do
            names[i] = KnownPlayers.Get(n).name
            played[names[i]] = (All().people[n] or ns.EMPTY).games or 0
        end
        table.sort(names, function(a, b)
            if played[a] ~= played[b] then return played[a] > played[b] end
            return a < b
        end)
        return names
    end

    -- The group among those that a list of names is, as far as he has met them; nil for none.
    function its_.Known(list)
        local with = {}
        for _, name in ipairs(list) do with[#with + 1] = KnownPlayers.Number(name) or -#with - 1 end
        All()
        return Find(with)
    end

    -- The group he was in for a game, by its number in the log; nil for none.
    function its_.In(number) return All().game[number] end

    -- His runs: { now, best, steps: when each of STEPS was reached first } of all his games, and of those with the guild.
    -- And how many he had won in a row as a game ended, by its number in the log: he himself, and the group he was in for
    -- it.
    function its_.Runs() return All().own, All().ours end
    function its_.Streak(number) return All().streak[number] or 0 end
    function its_.Row(number) return All().run[number] or 0 end
end

Sums(Teammates, function() return ns.char.log end, function(Take)
    for number, entry in ipairs(ns.char.log) do
        if entry.games and Game.IsField(entry.key) then
            Take(number, entry.result, Game.Field(entry.key), History.When(entry), entry.with, entry.guild, entry.group == 1)
        end
    end
end)
-- One he is still in does not count yet.
Sums(Pve, function() return ns.RunTotals.Runs() end, function(Take)
    for number, its in ipairs(ns.RunTotals.Runs()) do
        if its.key and not its.on then
            local run = its.run
            Take(number, its.cleared and "won" or "lost", its.key, its.at, run.with, run.guild, (run.many or 1) == 1)
        end
    end
end)
function Teammates.Of(pve) return pve and Pve or Teammates end
