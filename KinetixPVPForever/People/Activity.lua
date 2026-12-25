local _, ns = ...

-- What a group is for that is up for nothing in the half of the window in view, so that one can tell whether to ask to join
-- it. A fight out in the world comes first (WorldFights.lua). Else what its leader has it listed for in the game's own group
-- finder: a dungeon, a raid or whatever else, by the number it has there, which the addon of anyone in it tells with his
-- queues (Queue.lua). Else what it is up for in the other half: a dungeon or raid among those for battlegrounds
-- (DungeonGroups.lua), and the other way round. Else where they are, as the game's own lists of the guild, the
-- communities and friends tell of each: the dungeon or the zone most of them are in.

local Activity = {}
ns.Activity = Activity
local W, Game = ns.W, ns.Game
local Ask, Text, Number = Game.Ask, Game.Text, ns.Number

local MOST = 3                          -- so many it is listed for are told
local LONGEST = 99999                   -- no number of the group finder's is as high

------------------------------------------------------------------ the group finder

-- What his own group is listed for, by the numbers there; nil for nothing, and where the game keeps it from addons.
function Activity.Mine()
    local its, list = Ask(C_LFGList and C_LFGList.GetActiveEntryInfo), {}
    local ids = not ns.Hidden(its) and type(its) == "table" and its.activityIDs
    for _, id in ipairs(not ns.Hidden(ids) and type(ids) == "table" and ids or ns.EMPTY) do
        id = Number(id)
        if id and #list < MOST then list[#list + 1] = math.floor(id) end
    end
    return list[1] and list or nil
end

-- The same as another one tells it, "805,837"; nil for none.
function Activity.Read(text)
    local list = {}
    for number in (text or ""):gmatch("%d+") do
        local id = tonumber(number)
        if #list < MOST and id > 0 and id < LONGEST then list[#list + 1] = id end
    end
    return list[1] and list or nil
end

-- What the game calls one of them, and how many it takes at the most; nil where it does not tell.
local function Listed(id)
    local its = Ask(C_LFGList and C_LFGList.GetActivityInfoTable, id)
    if type(its) ~= "table" then return nil end
    local most = Number(its.maxNumPlayers)
    return Text(its.fullName) or Text(its.shortName), most and most > 0 and most or nil
end

-- What a group is listed for, in words, and how many can be in it; nil for nothing the game knows.
function Activity.Listed(group)
    local names, most = {}, nil
    for _, id in ipairs(group.aim or ns.EMPTY) do
        local name, many = Listed(id)
        if name then names[#names + 1], most = name, math.max(most or 0, many or 0) end
    end
    if not names[1] then return nil end
    return table.concat(names, ", "), most > 0 and most or nil
end

------------------------------------------------------------------ where they are

-- The place most of those of it who are known are in, its leader's where as many are in another.
function Activity.Place(group, there)
    local many, best = {}, nil
    for _, name in ipairs(group.names) do
        local area = there[name] and there[name].area
        if area then
            many[area] = (many[area] or 0) + 1
            if not best or many[area] > many[best] then best = area end
        end
    end
    return best
end

------------------------------------------------------------------ in the other half

-- What a group is up for in the other half of the window, as its leader tells it, or else whoever of it does: the list, and
-- whether that is "queue" or "look"; nil for none, and where something else about it comes first.
function Activity.Other(group)
    if group.state ~= "online" or not group.pve and ns.WorldFights.In(group) or Activity.Listed(group) then return nil end
    for _, name in ipairs(group.names) do
        local up, state
        if group.pve then up, state = ns.Queue.Up(name) else up, state = ns.DungeonGroups.Held(name), "look" end
        if up and up[1] then return up, state end
    end
    return nil
end

------------------------------------------------------------------ in words

-- What a group is for, as a row says it; nil where nothing is known. And what stands under that, where there is more to
-- tell than how many they are: how the fight goes, and for how long; how many of how many they are. Of one for a dungeon or
-- raid (group.pve) no fight is told.
function Activity.Of(group, there)
    local fight = not group.pve and ns.WorldFights.In(group) or nil
    if fight then
        return W.FIGHTS_IN:format(fight.zone or W.WORLD),
            W.AT_CLOCK:format(ns.WorldFights.Score(fight), ns.Totals.Span(Game.Time() - fight.since))
    end
    local listed, most = Activity.Listed(group)
    if listed then return listed, most and W.OF:format(group.many, most) or nil end
    local place = Activity.Place(group, there)
    return place and W.IN_FIELD:format(ns.Dungeons.Brief(place)) or nil
end

-- The same under the pointer: what it is listed for; and who of it is where, where they are not all in one place. That one
-- place a fight or a call for help has already told, by what they say themselves: the game's lists can be behind.
function Activity.Tell(group, there)
    local lines, places, one = {}, {}, true
    local fight, listed = not group.pve and ns.WorldFights.In(group) or nil, Activity.Listed(group)
    local told = fight ~= nil or not group.pve and ns.WorldFights.Caller(group) ~= nil
    if fight then lines[1] = { W.FIGHTS_IN:format(fight.zone or W.WORLD), tone = ns.Look.BRIGHT } end
    for _, line in ipairs(fight and ns.WorldFights.Tell(fight) or ns.EMPTY) do lines[#lines + 1] = line end
    if listed then lines[#lines + 1] = { W.LISTED_FOR, listed } end
    local firsts = ns.GroupText.Firsts(group.names)
    for i, name in ipairs(group.names) do
        local area = there[name] and there[name].area
        if area then
            places[#places + 1] = { firsts[i], area }
            one = one and area == places[1][2]
        end
    end
    if one then places = places[1] and not told and { { W.WHERE, places[1][2] } } or {} end
    for _, line in ipairs(places) do lines[#lines + 1] = line end
    return lines
end
