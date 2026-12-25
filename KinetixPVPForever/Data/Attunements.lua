local _, ns = ...

-- What lets him into a dungeon or raid, or further into it: the attunements and the keys. Of each what it opens, the thing
-- one has in the end, whether everyone needs it or one in the group is enough, and the steps to it, each with the place
-- where it is done: quests by the game's numbers, for either side its own, or, where no quest leads to it, whoever has it.
-- How far he is the game tells: a step is done once its quest is, or as any step after it is there; the one he is at is in
-- his log, or can be had now, as all before it are done.

local Attunements = {}
ns.Attunements = Attunements
local W, Game, Character, Dungeons = ns.W, ns.Game, ns.Character, ns.Dungeons

-- In this order they are told to others (SharePve.lua): a new one comes after the last, and none is ever taken out or moved.
-- The first is the number of the dungeon whose painting it has, others are what else it opens; whole: it is called by the
-- name its map has; item: the thing; all: everyone needs it; unsure: whether one in the group is enough is not known;
-- level: from which on its first quest is to be had; later: it shows once he has begun it; news: that he has it is told to
-- the others (News.lua). One that has steps for one side alone is there for that side alone.
-- The steps, one after another with a blank between; "+": those side by side, in any order; "|": any one of them is
-- enough. Of each the quest, and after "@" where it is done: the game's number of the place, or "r" and the dungeon's.
-- Where no quest leads to it: a word for whoever has it, or what is made there (W.KEY_FROM), and of a thing got on the way
-- its number after "=".
local LIST = {
    { 838, item = 16309, all = true, news = true, level = { 55, 48 },
        horde = "98325@3 4903@r812 4941@1637 4974@r837 6566@1637 6567@405 6568@28 6569@1583 6570@15"
            .. " 6582@618+6583@8+6584@440 6585@11 6601@405 6602@r837",
        alliance = "4182@46 4183@44 4184@1519 4185@1519 4186@44 4223@46 4224@46 4241@r811 4242@46 4264@r811 4282@r811"
            .. " 4322@r811 6402@1519 6403|99435@1519 6501@618 6502@r837" },
    { 837, item = 12344, news = true, level = { 57, 57 }, both = "4742@r812 4743@15" },
    { 797, item = 13704, news = true, level = { 50, 50 },
        horde = "5096@28 5098@28 838@28 964@28 5514@440 5802@490 5804@28 5511@28",
        alliance = "5092@28 5097@28 5533@28 5537@28 5538@440 5801@490 5803@28 5505@28" },
    { 811, item = 11000, level = { 48, 48 }, both = "3801@r811 3802@r811" },
    { 1983, item = 279469, unsure = true, level = { 30 }, horde = "544@36+93680@279 545@36 92434@279" },
    { 814, 815, whole = true, item = 18249, both = "pusillin@r813" },
    { 1603, item = 12382, both = "barthilas@r1603" },
    { 827, 828, whole = true, item = 7146, both = "doan@r829" },
    { 808, item = 9240, both = "qiaga=9241@47 altar@47" },
    { 809, item = 17191, level = { 45, 45 }, both = "7044@r809 7046@r809" },
    { 839, all = true, later = true, news = true, level = { 55, 55 }, both = "7848@r811" },
    { 840, all = true, later = true, news = true, level = { 55, 55 }, both = "7761@r837" },
    { 841, all = true, later = true, news = true, level = { 60, 60 }, both = "9121|9122|9123@139" },
}
Attunements.LIST = LIST
local OPENS = {}                                     -- which of them opens a dungeon or raid, by its key

-- The steps of one side: { stage, quests, from, item, run (a dungeon's key), area } each.
local function Steps(text)
    local steps, stage = {}, 0
    for group in text:gmatch("%S+") do
        stage = stage + 1
        for word in group:gmatch("[^+]+") do
            local what, sign, place = word:match("^(.-)@(r?)(%d+)$")
            local step = { stage = stage }
            if sign == "r" then step.run = Dungeons.Key(place) else step.area = tonumber(place) end
            if what:find("^%d") then
                step.quests = {}
                for id in what:gmatch("%d+") do step.quests[#step.quests + 1] = tonumber(id) end
            else
                step.from, step.item = what:match("^(%a+)=?(%d*)$")
                step.item = tonumber(step.item)
            end
            steps[#steps + 1] = step
        end
    end
    return steps
end
-- Those of either side, by 1 for the Horde and 2: taken apart as somebody asks for them first.
local SIDES = { __index = function(sides, side)
    local its = rawget(sides, "of")
    local text = its.both or side == 1 and its.horde or side == 2 and its.alliance or ""
    sides[side] = Steps(text)
    return sides[side]
end }
for place, its in ipairs(LIST) do
    its.place, its.key = place, Dungeons.Key(its[1])
    its.sides = setmetatable({}, SIDES)
    its.sides.of = its
    for _, number in ipairs(its) do OPENS[Dungeons.Key(number)] = its end
end

-- His side's steps, none where it is not for his side, and from which level on the first of them is to be had.
local function Mine(its) return its.sides[Game.Alliance() and 2 or 1] end
function Attunements.Level(its) return its.level and its.level[Game.Alliance() and 2 or 1] end

------------------------------------------------------------------ how far he is

-- One step as it stands: "done", "log" (in his log: have, need, and whether it is ready to be handed in) or "open"; and the
-- quest it is about, which of several is the one he has or had.
local function Look(step)
    for _, id in ipairs(step.quests or ns.EMPTY) do
        if Game.Finished(id) then return "done", id end
    end
    for _, id in ipairs(step.quests or ns.EMPTY) do
        local on, ready, have, need = Game.Quest(id)
        if on then return "log", id, ready, have, need end
    end
    if step.item and Character.Has(step.item) then return "done" end
    return "open", step.quests and step.quests[1]
end

-- One of them as it stands with him: { its, steps: { step, state ("done", "log", "next": it can be had now, "later"), quest,
-- ready, have, need } each, done, of, had (he has what they lead to), now: the place of the step he is at, begun }.
function Attunements.State(its)
    local list, steps, reached, whole = Mine(its), {}, 0, {}
    for i, step in ipairs(list) do
        local state, quest, ready, have, need = Look(step)
        steps[i] = { step = step, state = state, quest = quest, ready = ready, have = have, need = need }
        if state ~= "open" then reached = math.max(reached, step.stage) end
        whole[step.stage] = whole[step.stage] ~= false and state == "done"
    end
    local last = list[1] and list[#list].stage
    local had = last ~= nil and (its.item ~= nil and Character.Has(its.item) or list[1].quests ~= nil
        and whole[last] == true)
    local sum = { its = its, steps = steps, done = 0, of = #steps, had = had, begun = reached > 0 }
    -- The stage that is open: the first one reached that is not whole, or the next.
    local open = reached == 0 and 1 or whole[reached] and reached + 1 or reached
    for i, one in ipairs(steps) do
        local stage = one.step.stage
        if had or stage < open then
            one.state = "done"
        elseif one.state == "open" then
            one.state = stage == open and "next" or "later"
        end
        if one.state == "done" then sum.done = sum.done + 1 end
        if one.state == "log" and (not sum.now or steps[sum.now].state ~= "log") then sum.now = i end
        if one.state == "next" then sum.now = sum.now or i end
    end
    return sum
end

-- All there are to be seen, in their order, as they stand: those of the raids to come once he has begun them.
function Attunements.All()
    local list = {}
    for _, its in ipairs(LIST) do
        local sum = Attunements.State(its)
        if sum.of > 0 and (not its.later or sum.begun) then list[#list + 1] = sum end
    end
    return list
end

-- The one that opens a dungeon or raid, by its key, as it stands; nil where there is none.
function Attunements.For(key)
    local its = OPENS[key]
    return its and not its.later and Mine(its)[1] and Attunements.State(its) or nil
end

------------------------------------------------------------------ in words

-- What it is called, by what it opens; short: where there is little room.
function Attunements.Name(its, short)
    if its.whole then return Dungeons.MapName(Dungeons.Get(its.key).map) end
    return Dungeons.Name(its.key, short)
end

-- Who needs it: everyone, or one in the group; nil where that is not known.
function Attunements.Whose(its) return its.all and W.KEY_ALL or not its.unsure and W.KEY_ONE or nil end

-- What a step is: the quest's name, as the game tells it, which it may have to be asked for; or who has the thing.
local asked = {}
function Attunements.StepName(one)
    local step, id = one.step, one.quest
    if step.from then return W.KEY_FROM[step.from] end
    local name = ns.char.names["quest:" .. id] or Game.QuestName(id)
    if name then return name end
    if not asked[id] then
        asked[id] = true
        Game.LoadQuest(id)
    end
    return W.QUEST
end
-- Where it is done.
function Attunements.StepPlace(one)
    local step = one.step
    return step.run and Dungeons.Name(step.run) or Game.Area(step.area) or ""
end
-- How far he is with the one in his log: "3/8", or that it is ready to be handed in; and whether it is.
function Attunements.StepFar(one)
    if one.state ~= "log" then return nil end
    if one.ready then return W.KEY_READY, true end
    return one.have and one.need > 1 and W.PART:format(ns.Thousands(one.have), ns.Thousands(one.need)) or nil
end
-- How far he is with all of it, in a word or two: "Attuned", "14 of 15 steps"; nil where it takes one step alone. good: he
-- has it.
function Attunements.Far(sum)
    if sum.had then return sum.its.all and W.ATTUNED or W.KEY_HAD, true end
    return sum.of > 1 and W.STEPS_OF:format(sum.done, sum.of) or nil, false
end
