local _, ns = ...

-- What a group is listed for in the game's own group finder, by the numbers there: dungeons, raids, battlegrounds or
-- whatever else, up to sixteen at once. The addon of anyone in it tells them with his queues (Queue.lua), and since when.
-- Whoever is listed for a battleground is up for it as if he had said so, and for a dungeon or raid the same
-- (DungeonGroups.lua).
-- And what a group is for that is up for nothing in the half of the window in view, so that one can tell whether to ask to
-- join it. A fight out in the world comes first (WorldFights.lua). Else what it is listed for. Else what it is up for in
-- the other half: a dungeon or raid among those for battlegrounds, and the other way round. Else where they are, as the
-- game's own lists of the guild, the communities and friends tell of each: the dungeon or the zone most of them are in.

local Activity = {}
ns.Activity = Activity
local W, Game = ns.W, ns.Game
local Ask, Text, Number = Game.Ask, Game.Text, ns.Number

local MOST = 16                         -- so many one group can be listed for at once
local LONGEST = 99999                   -- no number of the group finder's is as high: what is higher there is a time
local BEFORE = 600                      -- so old at least is what the game has as he comes into the world
local DAY, SOON = 86400, 60             -- no one is listed for longer than a day, nor from a moment still to come
local NAMES = 2                         -- so many are named in one line, where there are more

------------------------------------------------------------------ the group finder

-- What one of its numbers is here: the key of a dungeon or raid, or of a battleground, which has one there for each range
-- of levels; nil for whatever else one can be listed for. A number not known here goes by its map, where that is no dungeon
-- of several parts.
local keys = {}
function Activity.Key(id)
    if keys[id] == nil then
        local key = ns.Dungeons.Key(id)
        if not ns.Dungeons.Get(key) then
            local its = Ask(C_LFGList and C_LFGList.GetActivityInfoTable, id)
            if type(its) ~= "table" then return nil end
            local map = math.floor(Number(its.mapID) or 0)
            local parts = ns.Dungeons.Of(map)
            key = parts and not parts[2] and parts[1].key or Game.Field(("bg:%d"):format(map))
            if not Game.ROOMS[key] then key = false end
        end
        keys[id] = key
    end
    return keys[id] or nil
end

-- The numbers his own group is listed for as the game has them; nil where it keeps them from addons.
local function Numbers()
    local its, list = Ask(C_LFGList and C_LFGList.GetActiveEntryInfo), {}
    if ns.Hidden(its) then return nil end
    local ids = type(its) == "table" and its.activityIDs or nil
    if ns.Hidden(ids) then return nil end
    for _, id in ipairs(type(ids) == "table" and ids or ns.EMPTY) do
        id = Number(id)
        if id and #list < MOST then list[#list + 1] = math.floor(id) end
    end
    return list
end

-- What his own group is listed for, the lowest number first, as the game has them in no order; since when each of them is,
-- by its number; and since when nothing new came to them. nil for nothing. It is kept with his log (char.listed) for a
-- reload: what the game does not tell, or not yet as he comes into the world, is as it was.
function Activity.Mine()
    local list, was, early, at = Numbers(), ns.char.listed or ns.EMPTY, ns.Queue.Early(), 0
    if not list or early and not list[1] then
        list = {}
        for id in pairs(was) do list[#list + 1] = id end
    end
    ns.char.listed = nil
    if not list[1] then return nil end
    table.sort(list)
    local since = {}
    for _, id in ipairs(list) do
        since[id] = was[id] or Game.Time() - (early and BEFORE or 0)
        at = math.max(at, since[id])
    end
    ns.char.listed = since
    return list, since, at
end

-- The same as another one tells it, "805,837,1766282400": the numbers, and since when; nil for none, and for no time that
-- can be, as versions before 3.0.0 tell none.
function Activity.Read(text)
    local list, now, at = {}, Game.Time(), nil
    for number in (text or ""):gmatch("%d+") do
        local id = tonumber(number)
        if id >= LONGEST then
            at = id > now - DAY and id < now + SOON and math.min(id, now) or nil
        elseif id > 0 and #list < MOST then
            list[#list + 1] = id
        end
    end
    if not list[1] then return nil end
    return list, at
end

-- What the game calls one of them, and how many it takes at the most; nil where it does not tell.
local function Listed(id)
    local its = Ask(C_LFGList and C_LFGList.GetActivityInfoTable, id)
    if type(its) ~= "table" then return nil end
    local most = Number(its.maxNumPlayers)
    return Text(its.fullName) or Text(its.shortName), most and most > 0 and most or nil
end

-- What a group is listed for, in words, two of them by name and how many more; how many can be in it; and the names of all.
-- nil for nothing the game knows. A battleground has the same name for each range of levels, and so have some dungeons.
function Activity.Listed(group)
    local names, seen, most = {}, {}, nil
    for _, id in ipairs(group.aim or ns.EMPTY) do
        local name, many = Listed(id)
        if name and not seen[name] then names[#names + 1], seen[name] = name, true end
        if name then most = math.max(most or 0, many or 0) end
    end
    if not names[1] then return nil end
    local left = #names - NAMES
    local words = table.concat(names, ", ", 1, math.min(NAMES, #names))
    if left > 0 then words = words .. ", " .. W.MORE_OF:format(left) end
    return words, most > 0 and most or nil, names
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

-- What a group is for, as a row says it; nil where nothing is known. And how many of how many they are, where the game
-- tells that.
function Activity.Of(group, there)
    local listed, most = Activity.Listed(group)
    if listed then return listed, most and W.OF:format(group.many, most) or nil end
    local place = Activity.Place(group, there)
    return place and W.IN_FIELD:format(ns.Dungeons.Brief(place)) or nil
end

-- The same under the pointer: what it is listed for; and who of it is where, where they are not all in one place. That one
-- place a fight or a call for help has already told, by what they say themselves: the game's lists can be behind.
function Activity.Tell(group, there)
    local lines, places, one = {}, {}, true
    local fight, _, _, listed = not group.pve and ns.WorldFights.In(group) or nil, Activity.Listed(group)
    local told = fight ~= nil or not group.pve and ns.WorldFights.Caller(group) ~= nil
    if fight then lines[1] = { W.FIGHTS_IN:format(fight.zone or W.WORLD), tone = ns.Look.BRIGHT } end
    for _, line in ipairs(fight and ns.WorldFights.Tell(fight) or ns.EMPTY) do lines[#lines + 1] = line end
    for i, name in ipairs(listed or ns.EMPTY) do lines[#lines + 1] = { i == 1 and W.LISTED_FOR or " ", name } end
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
