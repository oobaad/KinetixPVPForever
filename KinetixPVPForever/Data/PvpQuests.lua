local _, ns = ...

-- The quests of PVP: the ten weeks of the Field of Honor, what each asks, how far he is with it and what it gives; what the
-- battlegrounds' marks of honor can be turned in for; and the quests there are only once. What the weeks ask is the game's
-- own (its tables, and the quests as they were given): the last two were not out yet as this was written and may change.
-- A week comes after the one before it, none is lost by waiting, and all of them are had from Wizzik Dustfizz in Gadgetzan.

local PvpQuests = {}
ns.PvpQuests = PvpQuests
local W, Game = ns.W, ns.Game

local WEEK = 604800
-- When the first week opened in the Americas (Tuesday, November 3, 2026, 15:00 UTC); elsewhere up to two days later, which
-- the half of a week takes in.
local FIRST = 1793718000
-- How many each week asks for, where the quest itself is not there to tell; and the battleground it is about, or the world.
local ASKS = { { 10, "world" }, { 3, "bg:489" }, { 25, "bg:489" }, { 3, "bg:529" }, { 25, "bg:529" }, { 3, "bg:2997" },
    { 25, "bg:2997" }, { 25, "world" }, { 200, "bg:30" }, { 4, "bg" } }
local LEGACY = { [4] = true, [7] = true, [10] = true }      -- done with these he has a Legacy Point
local LEVEL = 60                                            -- what they ask for
PvpQuests.GIVER, PvpQuests.TOWN = "Wizzik Dustfizz", "Gadgetzan"
-- One can say that he is up for a week, as for a battleground (Queue.lua): as many as that takes can do it together; what
-- is about all of the battlegrounds, as many as the smallest of them.
for week, its in ipairs(ASKS) do
    local room = Game.ROOMS[its[2]] or Game.ROOMS[Game.POINTLESS]
    Game.ROOMS["week:" .. week] = { room[1], LEVEL, open = room.open }
end

------------------------------------------------------------------ the weeks

-- Which of them is the newest one open now: 1 to 10; 0 before the first.
function PvpQuests.Now()
    local now = math.floor((Game.Week() - FIRST + WEEK / 2) / WEEK) + 1
    return math.max(0, math.min(Game.WEEKS, now))
end
-- When a week that is still to come opens, by the game's time.
local function Opens(week)
    return Game.Week() + (week - math.floor((Game.Week() - FIRST + WEEK / 2) / WEEK) - 1) * WEEK
end

-- Those the log has as done, by their quest's number. It only ever grows: each look goes on where the last one ended.
local seen = {}
local function Logged()
    local log = ns.char.log
    if seen.log ~= log then seen = { log = log, upto = 0, done = {} } end
    for number = seen.upto + 1, #log do
        local id = log[number].key:match("^quest:(%d+)$")
        if id then seen.done[tonumber(id)] = true end
    end
    seen.upto = #log
    return seen.done
end

-- All of them: { week, id, words (what it asks), field (the battleground it is about, "world", or "bg" for all of them),
-- have, need, honor, points (what it gives; 0 where that is not known yet), legacy, state } each. state: "done"; "ready",
-- to be handed in; "on", in his log; "open", to be had; "shut", the one before it is not done; "later", with when it opens
-- (opens).
function PvpQuests.All()
    local list, done, now, before = {}, Logged(), PvpQuests.Now(), true
    for week = 1, Game.WEEKS do
        local id = Game.FieldQuest(week)
        local on, ready, have, need = Game.Quest(id)
        local honor, points = Game.QuestGives(id)
        local its = { week = week, id = id, words = W.WEEK_ASKS[week], field = ASKS[week][2], have = have or 0,
            need = need or ASKS[week][1], honor = honor, points = points, legacy = LEGACY[week] == true }
        if done[id] or ns.char.done[id] or Game.Finished(id) then
            its.state, its.have = "done", its.need
        elseif on then
            its.state = ready and "ready" or "on"
            if ready then its.have = its.need end
        elseif week > now then
            its.state, its.opens = "later", Opens(week)
        else
            its.state = before and "open" or "shut"
        end
        before = its.state == "done"
        list[week] = its
    end
    return list
end

-- The one he is at: the first that is not done, as each comes after the one before it; nil once all of them are. list: as
-- above.
function PvpQuests.Current(list)
    for _, its in ipairs(list or PvpQuests.All()) do
        if its.state ~= "done" then return its end
    end
end
-- Whether he is at this week and has not all yet that it asks for.
function PvpQuests.At(week)
    local its = PvpQuests.Current()
    return its ~= nil and its.week == week and (its.state == "on" or its.state == "open")
end
function PvpQuests.Early()
    local level = ns.Character.Level()
    return level > 0 and level < LEVEL
end

-- How many Legacy Points the weeks have given him so far, and how many they can.
function PvpQuests.Legacy(list)
    local has, all = 0, 0
    for _, its in ipairs(list) do
        if its.legacy then has, all = has + (its.state == "done" and 1 or 0), all + 1 end
    end
    return has, all
end

------------------------------------------------------------------ the marks

-- What three marks of one battleground are turned in for, by the level: from the first of the two on. Alterac Valley has
-- less, and takes nobody under 51; and three of each of the four are one more thing.
local THREE, EACH, ALTERAC, ALL = 3, { { 60, 100 }, { 50, 50 }, { 40, 40 }, { 30, 30 }, { 20, 20 }, { 10, 10 } }, 75, 500
PvpQuests.MARKS = THREE
local LATE = 51

-- The honor three marks of a battleground give at his level; nil where he is too low for it.
function PvpQuests.Gives(key)
    local level = ns.Character.Level()
    level = level > 0 and level or LEVEL
    if key == Game.POINTLESS then return level >= LATE and ALTERAC or nil end
    if level < Game.ROOMS[key][2] then return nil end
    for _, its in ipairs(EACH) do
        if level >= its[1] then return its[2] end
    end
end
-- What he can turn in of a battleground's now: how many marks he has, how often that makes three, and the honor of all.
function PvpQuests.Turn(key)
    if not key then return nil end
    local many, gives = Game.Marks(Game.MARKS[key]) or 0, PvpQuests.Gives(key)
    local times = gives and math.floor(many / THREE) or 0
    return many, times, times * (gives or 0), gives
end
-- The same for three of each of the four at once.
function PvpQuests.Great()
    local times = math.huge
    for _, key in ipairs(Game.FIELDS) do times = math.min(times, math.floor((Game.Marks(Game.MARKS[key]) or 0) / THREE)) end
    local level = ns.Character.Level()
    if level > 0 and level < LATE then return 0, 0, ALL end
    return times, times * ALL, ALL
end

------------------------------------------------------------------ those there are only once

-- By their numbers, the Horde's and the Alliance's: the battleground each is about, the level it asks for, and the last one
-- it is there for. What only turns in marks is not among them.
local ONCE = {
    { "bg:529", 20, 8171, 8168, 29 }, { "bg:529", 30, 8170, 8167, 39 }, { "bg:529", 40, 8169, 8166, 49 },
    { "bg:529", 50, 8120, 8105 }, { "bg:529", 60, 8121, 8114 },
    { "bg:30", 51, 7241, 7261 }, { "bg:30", 51, 7161, 7162 }, { "bg:30", 51, 7082, 7081 }, { "bg:30", 51, 7101, 7102 },
    { "bg:30", 51, 7124, 7122 }, { "bg:30", 58, 7142, 7141 },
    { "bg:2997", 30, 98906, 98903, 39 }, { "bg:2997", 40, 98907, 98904, 49 }, { "bg:2997", 50, 98908, 98905 },
    { "bg:2997", 50, 98916, 98917 }, { "bg:2997", 50, 98919, 98918 },
    { "world", 1, 7810, 7810 }, { "world", 1, 7838, 7838 },
}
-- Those of his side and level he has not done: { id, name, field, on, ready, honor } each, those in his log first. One the
-- game has no name for yet is asked for, and there the next time; how many there are of these. And those of his side he
-- has done, whatever his level.
function PvpQuests.Once()
    local list, side, level, done, late = {}, Game.Alliance() and 4 or 3, ns.Character.Level(), Logged(), 0
    local over = {}
    for i, its in ipairs(ONCE) do
        local id = its[side]
        local fits = level == 0 or level >= its[2] and level <= (its[5] or level)
        local gone = done[id] or Game.Finished(id)
        if fits or gone then
            local name = ns.char.names["quest:" .. id] or Game.QuestName(id)
            if gone then
                over[#over + 1] = { id = id, name = name, field = its[1], honor = (Game.QuestGives(id)) }
                if not name then Game.LoadQuest(id) end
            elseif name then
                local on, ready = Game.Quest(id)
                list[#list + 1] = { id = id, name = name, field = its[1], on = on, ready = ready, at = i,
                    honor = (Game.QuestGives(id)) }
            else
                Game.LoadQuest(id)
                late = late + 1
            end
        end
    end
    table.sort(list, function(a, b)
        if a.on ~= b.on then return a.on end
        return a.at < b.at
    end)
    return list, late, over
end
