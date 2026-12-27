local _, ns = ...
if not ns.NAME then return end

-- A dungeon's or raid's own page. At the left it itself: how often he has cleared it, or how many of a raid's bosses are
-- dead this week, his best time, his wipes and deaths, the gold in a run, and the way to all his runs there. At the right
-- its bosses with what each has that is better than what he wears: of a raid all of them, those that are dead with a tick;
-- of a dungeon those that have something for him, and all of them after a click. Under them what lets him in, as long as he
-- has not got that (Attunements.lua), and who of his guild, communities and friends is up for it. here.place: which one;
-- here.all: all of its bosses.

local DungeonPage = {}
ns.DungeonPage = DungeonPage
local W, Game, Look, Style, Dates, Rows, PlaceRows = ns.W, ns.Game, ns.Look, ns.Style, ns.Dates, ns.Rows, ns.PlaceRows
local Dungeons, RunTotals, Lockouts, Runs, Attunements = ns.Dungeons, ns.RunTotals, ns.Lockouts, ns.Runs, ns.Attunements
local Upgrades, PvpGear, Character, GroupRows = ns.Upgrades, ns.PvpGear, ns.Character, ns.GroupRows

------------------------------------------------------------------ at the left

-- All there is of it, and what the faction it matters to thinks of him.
local function Tell(its)
    local lines = PlaceRows.TellRun(its)
    local force = its.faction and Game.Faction(its.faction)
    if force then
        lines[#lines + 1] = { force.name or W.REPUTATION, force.of > 0 and W.AT_CLOCK:format(force.word or "",
            W.PART:format(ns.Thousands(force.have), ns.Thousands(force.of))) or force.word }
    end
    return lines
end

local function Facts(its, sum)
    local facts = {}
    if not sum then return facts end
    local function Open(number, lines) return lines, function() ns.OpenRun(number) end end
    if not its.raid and sum.best then
        local Tip, Click = Open(sum.fastest, function()
            return { W.BEST_TIME, W.BEST_TIME_TIP, { W.FROM_TILL, Dates.On(RunTotals.Run(sum.fastest).at) }, W.OPEN_RUN,
                long = true }
        end)
        facts[1] = { ns.RunText.Clock(sum.best), W.FIGURES.best, Tip = Tip, Click = Click }
    end
    if its.raid then
        if sum.tries > 0 then
            facts[1] = { sum.tries, W.SO_WIPES[sum.tries == 1 and 1 or 2], Tip = function() return W.WIPES_TIP end }
        end
        if sum.deaths > 0 then facts[#facts + 1] = { sum.deaths, W.DEATHS_SO[sum.deaths == 1 and 1 or 2],
            Tip = function() return { W.CAREER.deaths, W.IN_FIELD:format(Dungeons.Name(its.key)) } end } end
    end
    if sum.gold > 0 then
        facts[#facts + 1] = { Look.Gold(sum.gold / sum.golden), W.FIGURES.run,
            shift = #facts == 1 and not its.raid and 24 or nil, Tip = function()
                return ns.RunText.GoldParts({ W.GOLD_RUN, sum.golden > 1 and W.OF_RUNS:format(ns.Thousands(sum.golden))
                    or nil }, sum, sum.golden)
            end }
    end
    return facts
end

function DungeonPage.Left(here)
    local its = Dungeons.Get(here.place)
    local sum, lock, cleared = RunTotals.Of(its.key), Lockouts.Of(its.key), RunTotals.Cleared(its.key)
    local left = { place = its.key, name = Dungeons.Name(its.key), facts = Facts(its, sum),
        Tip = function() return Tell(its) end,
        button = GroupRows.Ready(its.key, ns.Queue.Mine()), big = its.usual, after = W.SO_BOSSES[its.usual == 1 and 1 or 2] }
    if its.raid and lock then
        left.big, left.after = W.OUT_OF:format(lock.dead, math.max(lock.of, lock.dead)),
            W.RESETS:format(PlaceRows.Resets(lock, true))
    elseif not its.raid and cleared > 0 then
        left.big, left.after = cleared, W.IS_CLEARED
    end
    if sum then
        left.link = { W.YOUR_RUNS[sum.runs == 1 and 1 or 2]:format(ns.Thousands(sum.runs)), function()
            ns.Go("history", { only = its.key })
        end }
    end
    return left
end

------------------------------------------------------------------ its bosses

-- Its bosses in their order, each with what it has for him, and after them whoever else has something there: those with a
-- name, all that walks there, its quests. Of each what is better than what he wears comes first, then what is his. And
-- whether it is known which of them are dead: this week, or in the run he is in.
local LATER = { other = 2, tribute = 1, trash = 3 }
local function Bosses(its)
    local list, by, more = {}, {}, {}
    local dead, now = Lockouts.Dead(its.key), Runs.Now()
    if now and now.map == its.map then
        dead = dead or {}
        for _, kill in ipairs(now.kills or ns.EMPTY) do
            local boss = Dungeons.Boss(kill[1])
            if boss and boss.of == its then dead[boss.place] = true end
        end
    end
    for place, boss in ipairs(its.bosses) do
        list[place] = { boss = boss, place = place, dead = dead and dead[place] == true, pieces = {} }
    end
    for _, has in ipairs(Upgrades.Has(its)) do
        local places, whose = not has.quest and Dungeons.Whose(its, has.who), {}
        for place in pairs(places or ns.EMPTY) do whose[#whose + 1] = list[place] end
        if not places then
            local who = has.quest and has.who or Dungeons.With(has.who)
            if not by[who] then
                by[who] = { who = who, quest = has.quest, pieces = {}, after = has.quest and 4 or LATER[who] or 0,
                    place = #more + 1 }
                more[#more + 1] = by[who]
            end
            whose[1] = by[who]
        end
        for _, line in ipairs(whose) do
            for _, piece in ipairs(has.pieces) do line.pieces[#line.pieces + 1] = piece end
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
        line.better = line.pieces[1] ~= nil and line.pieces[1].better == true
    end
    return list, dead ~= nil
end

local function Named(line)
    if line.boss then return line.boss.id > 0 and Dungeons.BossName(line.boss.id) or line.boss.name end
    return Upgrades.Whose(line.who, line.quest)
end

-- How often he has killed it, and what it has for him by name, each with what goes there, or that it is better or his.
local function TellLine(its, line)
    local told = { line.boss and Named(line) or Upgrades.Whose(line.who, line.quest, true) }
    if line.boss then
        local boss = RunTotals.Boss(its.key, line.place)
        if line.dead then told[2] = Runs.Now() and Runs.Now().map == its.map and W.DEAD_NOW or W.DEAD_WEEK
        elseif Lockouts.Dead(its.key) and not line.boss.extra then told[2] = W.ALIVE_WEEK end
        if line.boss.extra then told[#told + 1] = W.SOMETIMES end
        if boss.kills > 0 then told[#told + 1] = { W.BOSS_HEADS.kills, ns.Thousands(boss.kills) } end
        if boss.lost > 0 then told[#told + 1] = { W.BOSS_HEADS.lost, ns.Thousands(boss.lost) } end
        if boss.closest then told[#told + 1] = { W.CLOSEST, W.LEFT_OF_IT:format(boss.closest) } end
        if boss.last then told[#told + 1] = { W.LAST_KILLED, Dates.On(boss.last) } end
    end
    if line.pieces[1] and told[2] then told[#told + 1] = " " end
    for _, piece in ipairs(line.pieces) do
        local kind = Character.Place(piece.id)
        told[#told + 1] = { Character.ItemName(piece.id) or "", piece.better and W.BETTER or piece.mine and W.HIS
            or kind == "relic" and W.PLACE.relic or W.PLACES[kind] or "", tone = Style.Item(piece.id) }
    end
    return told
end

-- A line: the pieces that are better, so many at the most, at its right end.
local SIZE, STEP, MOST, TICK, NAMED = 28, 33, 4, 21, 40
local function Line(its, line, high, marked)
    local better = {}
    for _, piece in ipairs(line.pieces) do if piece.better then better[#better + 1] = piece end end
    return { high = high, gap = 4, Tip = function() return TellLine(its, line) end, Draw = function(pen, wide)
        local shown = #better > MOST and MOST - 1 or #better
        local x = wide - 12 - math.min(#better, MOST) * STEP + 5
        local from = marked and NAMED or Style.INSET
        if line.dead then pen:Tick(TICK, high / 2, 18) end
        pen:Text(Named(line), "LEFT", from, high / 2, Style.LINE, (line.dead or not line.boss) and Style.DIM or nil,
            { wide = x - 10 - from })
        for i = 1, shown do
            local piece, top = better[i], (high - SIZE) / 2
            local left = x + (i - 1) * STEP
            pen:Item(piece.id, left, top, SIZE)
            pen:Spot(left, top, SIZE, SIZE, { Click = function() ns.GearSlots.Open(piece.id) end, Tip = function()
                return PvpGear.Tell(piece, nil, nil, ns.char.goal == piece.id)
            end })
        end
        if #better > shown then
            pen:Text(W.PLUS:format(#better - shown), "LEFT", x + shown * STEP + 2, high / 2, Style.SMALL, Style.DIM)
        end
    end }
end

------------------------------------------------------------------ the list

-- What lets him in, with how far he is: nil where he has it, or there is no such thing.
local function Key(its)
    local need = Attunements.For(its.key)
    if not need or need.had then return nil end
    local item = need.its.item and Character.ItemName(need.its.item)
    local row = Rows.Heading({ words = item or W.ATTUNEMENT, gap = 12, link = { W.STEPS_DONE[need.of == 1 and 1 or 2]
        :format(need.done, need.of), function() ns.Go("attune", { pick = need.its[1] }) end }, Tip = function()
            return { item or Attunements.Name(need.its), W.KEY_DOES[need.its[1]], Attunements.Whose(need.its), long = true }
        end })
    row.heads = nil
    return row
end

-- How high a line is, so that all of them are in view where that can be: between these.
local LOWEST, HIGHEST, ROOM = 35, 42, 464
local PERSON = { high = 54, gap = 4 }

function DungeonPage.Right(here)
    local its, mine = Dungeons.Get(here.place), ns.Queue.Mine()
    local lines, marked = Bosses(its)
    GroupRows.Fresh()
    local key, foot, taken = Key(its), GroupRows.Put({}, its.key, mine, 14, PERSON.high, PERSON.gap), 0
    for i, row in ipairs(foot) do taken = taken + (i > 1 and foot[i - 1].heads and 0 or row.gap) + row.high end
    -- Those that have something for him, unless it is a raid, or he wants to see all.
    local some, others = {}, false
    for _, line in ipairs(lines) do
        if line.better then
            some[#some + 1] = line
            others = others or not line.boss
        end
    end
    local all = its.raid or here.all or not some[1]
    if all then some = lines end
    local any = false
    for _, line in ipairs(some) do any = any or line.better end
    local list = { Rows.Heading({ words = all and W.BOSSES or others and W.UPGRADES or W.WITH_UPGRADES,
        columns = { all and any and { Style.WIDE - Style.INSET, W.FIGURES.gear } or nil } }) }
    local room = ROOM - (key and 40 or 0) - taken - (all and 0 or 36)
    local high = math.max(LOWEST, math.min(HIGHEST, math.floor(room / #some) - 4))
    for _, line in ipairs(some) do list[#list + 1] = Line(its, line, high, marked) end
    if not all then
        list[#list + 1] = Rows.Links({ { W.ALL_BOSSES:format(#its.bosses), function()
            Look.Sound("IG_CHARACTER_INFO_TAB")
            here.all = true
            ns.Redraw()
        end }, gap = 8 })
    end
    list[#list + 1] = key
    for _, row in ipairs(foot) do list[#list + 1] = row end
    return list
end

function DungeonPage.Name(here) return Dungeons.Name(here.place, true) end

ns.Pages.Add(DungeonPage, { key = "dungeon", side = "pve", under = "summary" })
