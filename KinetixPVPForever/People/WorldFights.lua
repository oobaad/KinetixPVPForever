local _, ns = ...

-- Fights out in the world, and help in them. His own begins with a kill there or with a death by another player
-- (Recorder.lua and WorldPvp.lua tell of both): from the second of these on it is one, told to those who run the addon,
-- once a minute at most, and over once nothing has happened in it for ten minutes. What they tell of theirs stands on the
-- page of World PVP and on the page Groups (Activity.lua), and a card tells of one that has just begun
-- (WorldFightCards.lua).
-- He can call for help: who runs the addon gets a card with where he is, and the guild's chat a line. Who says there that he
-- is on his way gets a pin on his map, and both get into one group: the one who called invites him, and his addon accepts,
-- unless he is in a queue, which he would lose by it; each of the three as long as he has not turned that off
-- (Switches.lua), else a button invites. Killed twice in one place within ten minutes he is asked, once a
-- fight, whether to call.
-- Messages: "W1;map;x;y;kills;deaths;since;last": his fight, x and y in thousandths of the map's width and height, the last
-- two by the game's own time. "S1;map;x;y": he calls for help. "O1;1": on his way to who hears it; 1: he is in no group and
-- can be invited, else 0.

local WorldFights = {}
ns.WorldFights = WorldFights
local W, Game, Share, Queue = ns.W, ns.Game, ns.Share, ns.Queue

local FORM = "1"
local OVER = 600                        -- so long nothing has happened in a fight that is over
local MANY = 2                          -- so many kills and deaths together make one
local PACE = 60                         -- it is told once in so long at most; and so long after a call he can call again
local OPEN = 300                        -- so long a call holds
local QUIET = 1800                      -- of whose fight a card has told, the next is no news for so long
local TWICE = 2                         -- killed so often he is asked whether to call
local DAY, SOON = 86400, 60             -- no fight is older than a day, nor from a moment still to come
local PARTY = 5
local THOUSAND = 1000
-- Where many stand about and nobody fights: the cities, by their maps.
local CITIES = { ["zone:1453"] = true, ["zone:1454"] = true, ["zone:1455"] = true, ["zone:1456"] = true,
    ["zone:1457"] = true, ["zone:1458"] = true }

local theirs = {}                       -- the others' fights, by name
local news = {}                         -- when a card told of whose fight (GetTime), by name
-- What goes on over a reload of the interface, by the game's own time (char.fights): own, his fight: { key, map, x, y,
-- kills, deaths, since, last, died (when), asked }; called, his last call: { at, map, x, y }; coming, who said since that he
-- is on his way, by name: when; alone, of these who can be invited and was not, as he does that himself; and calls, those of
-- the others by name: { map, x, y, at, going, pinned, there, yes (when he said that he comes, and can be invited) }.
local function Kept()
    local its = ns.char.fights or { coming = {}, alone = {}, calls = {} }
    ns.char.fights = its
    return its
end

local function On(its) return its ~= nil and Game.Time() - its.last < OVER end

------------------------------------------------------------------ his own

-- His own fight, as long as it goes on; nil for none.
function WorldFights.Mine()
    local kept = Kept()
    if not On(kept.own) then kept.own = nil end
    return kept.own and kept.own.kills + kept.own.deaths >= MANY and kept.own or nil
end

local function Part(share) return math.floor(math.max(0, math.min(1, share)) * THOUSAND + 0.5) end
local told, waiting = nil, false
local function Tell()
    local its = WorldFights.Mine()
    if waiting or not (its and its.map and Share.On("fight")) then return end
    local left = told and told + PACE - GetTime() or 0
    if left > 0 then
        waiting = true
        return ns.After(left, function()
            waiting = false
            Tell()
        end)
    end
    told = GetTime()
    Share.ToAll(("W%s;%d;%d;%d;%d;%d;%d;%d"):format(FORM, its.map, Part(its.x), Part(its.y), its.kills, its.deaths,
        its.since, its.last))
end

-- What he shares, or with whom, was turned on or off (Share.Turned): his fight is told where it is news to them (wide: the
-- guild has come to it, or his friends); one they know of and are to see no longer is told as one long over.
function WorldFights.Turned(wide)
    local its = WorldFights.Mine()
    if Share.On("fight") then
        if wide or not told then Tell() end
    elseif told and its and its.map then
        local ago = Game.Time() - OVER
        Share.ToAll(("W%s;%d;0;0;0;0;%d;%d"):format(FORM, its.map, ago, ago))
        told = nil
    end
end

-- So many kills or deaths more, in a place in the world (its key), at a spot on a map where the game told it. In another
-- place it is another fight.
local function Happens(key, what, by, map, x, y)
    local now, kept = Game.Time(), Kept()
    local own = On(kept.own) and kept.own.key == key and kept.own or { key = key, kills = 0, deaths = 0, since = now }
    kept.own, own[what], own.last = own, own[what] + by, now
    if map then own.map, own.x, own.y = map, x, y end
    Tell()
end
function WorldFights.Killed(key, by) Happens(key, "kills", by, Game.Spot()) end
function WorldFights.Died(key, map, x, y)
    Happens(key, "deaths", 1, map, x, y)
    local own, now = Kept().own, Game.Time()
    local before = own.died
    own.died = now
    if own.deaths >= TWICE and before and now - before < OVER and not own.asked and WorldFights.Can() then
        own.asked = true
        ns.Alerts.Offer()
    end
end

------------------------------------------------------------------ his call for help

-- Where help is needed: where he stands; as a ghost, where he fought last. nil where the game does not tell.
local function Where()
    local own, map, x, y = Kept().own, Game.Spot()
    if On(own) and own.map and (not map or Game.Ask(UnitIsDeadOrGhost, "player") == true) then
        return own.map, own.x, own.y
    end
    return map, x, y
end

-- Whether he can call now: out in the world, where there is anyone to hear it, and not again within a minute.
local function Just()
    local called = ns.char and Kept().called
    return called ~= nil and Game.Time() - called.at < PACE
end
function WorldFights.Can()
    if Just() then return false end
    local key = Game.Place()
    if Game.IsField(key) or key:sub(1, 5) == "inst:" or not Where() then return false end
    return Share.On() or Game.Ask(IsInGuild) == true
end
-- Whether he has just called: a button tells it.
WorldFights.Called = Just

-- "Need help in The Barrens (52, 30)! Whisper me "inv"."
function WorldFights.Words()
    local map, x, y = Where()
    if not map then return nil end
    local function Of(share) return math.floor(share * 100 + 0.5) end
    return W.HELP_SAY:format(Game.MapName(map) or W.WORLD, Of(x), Of(y))
end

-- Under the pointer on a button that calls: what a click does, and the line in the guild's chat.
function WorldFights.TellCall()
    if WorldFights.Called() then return { W.HELP, W.HELP_AGAIN, long = true } end
    local lines, words = { W.HELP, long = true }, WorldFights.Can() and WorldFights.Words()
    if not words then
        lines[2] = W.HELP_NOT
        return lines
    end
    local on, can = Share.On(), ns.GuildChat.Can()
    if on then lines[2] = W.HELP_TIP end
    if Game.Ask(IsInGuild) == true then
        if on then lines[3] = W.HELP_CHAT[can and 1 or 2] end
        lines[#lines + 1] = { ("\"%s\""):format(words), tone = ns.Look.WHITE }
        if not on then lines[#lines + 1] = can and W.TELL_TIP or W.TELL_FIELD_TIP end
    end
    return lines
end

function WorldFights.Call()
    if not WorldFights.Can() then return end
    local map, x, y = Where()
    local words, kept = WorldFights.Words(), Kept()
    kept.called, kept.coming, kept.alone = { at = Game.Time(), map = map, x = x, y = y }, {}, {}
    if kept.own then kept.own.asked = true end
    if Share.On() then Share.ToAll(("S%s;%d;%d;%d"):format(FORM, map, Part(x), Part(y))) end
    Queue.Open()
    ns.GuildChat.Guild(words)
    ns.After(PACE, function() ns.Soon(Queue.Show) end)
    ns.Soon(Queue.Show)
end

-- One is on his way: he is invited, or suggested to who leads the group, where there is room.
local function Can(name, mine)
    for _, one in ipairs(mine.names) do if one.name == name then return false end end
    return not mine.inside and (mine.many < PARTY or mine.raid)
end
Share.Hear("O", function(name, text)
    local free = text:match("^O" .. FORM .. ";([01])")
    local kept = ns.char and Kept()
    if not (free and kept and kept.called) or Game.Time() - kept.called.at >= OPEN then return end
    kept.coming[name] = Game.Time()
    if free == "1" and Can(name, Queue.Mine()) then
        if ns.Wants("auto:invite") then Queue.Invite(name) else kept.alone[name] = true end
    end
    ns.Alerts.Comes(name)
    Share.Later(true)
end)
-- Who is, the first who said it first; and to which map.
function WorldFights.Coming()
    local list, kept = {}, Kept()
    local coming = kept.coming
    for name, at in pairs(coming) do
        if Game.Time() - at < OPEN then list[#list + 1] = name end
    end
    table.sort(list, function(a, b)
        if coming[a] ~= coming[b] then return coming[a] < coming[b] end
        return a < b
    end)
    return list, kept.called and kept.called.map
end
-- Of these the one he has still to invite himself, the first who said it first; those he has just asked come last. nil:
-- none.
function WorldFights.Alone()
    local mine, asked = Queue.Mine(), nil
    for _, name in ipairs((WorldFights.Coming())) do
        if Kept().alone[name] and Can(name, mine) then
            if not Queue.Pressed(name) then return name end
            asked = asked or name
        end
    end
    return asked
end

------------------------------------------------------------------ the others'

-- A spot read: the map's number, and x and y as shares; nil for what can be none.
local function Spot(map, x, y)
    map, x, y = tonumber(map), tonumber(x), tonumber(y)
    if map and x and y and map > 0 and map < 100000 and x <= THOUSAND and y <= THOUSAND then
        return map, x / THOUSAND, y / THOUSAND
    end
end

-- One's fight as he told it last, as long as it goes on; nil for none. His call for help, as long as it holds.
function WorldFights.Of(name) return On(theirs[name]) and theirs[name] or nil end
function WorldFights.Calling(name)
    local its = Kept().calls[name]
    return its and Game.Time() - its.at < OPEN and Share.There()[name] and its or nil
end

Share.Hear("W", function(name, text)
    local map, x, y, kills, deaths, since, last =
        text:match("^W" .. FORM .. ";(%d+);(%d+);(%d+);(%d%d?%d?%d?);(%d%d?%d?%d?);(%d+);(%d+)")
    map, x, y = Spot(map, x, y)
    since, last = tonumber(since), tonumber(last)
    local now = Game.Time()
    if not (map and ns.char) or since < now - DAY or last > now + SOON or last < since then return end
    theirs[name] = { map = map, x = x, y = y, kills = tonumber(kills), deaths = tonumber(deaths), since = since,
        last = math.min(last, now) }
    if On(theirs[name]) and not (news[name] and GetTime() - news[name] < QUIET) and Queue.Beside(name) then
        news[name] = GetTime()
        ns.Alerts.Fight(name, map)
    end
    Share.Later(true)
end)
Share.Hear("S", function(name, text)
    local map, x, y = Spot(text:match("^S" .. FORM .. ";(%d+);(%d+);(%d+)"))
    if not (map and ns.char) then return end
    Kept().calls[name] = { map = map, x = x, y = y, at = Game.Time() }
    if Queue.Beside(name) then ns.Alerts.Help(name) end
    ns.After(OPEN, function() ns.Soon(Queue.Show) end)
    Share.Later(true)
end)

-- One shares nothing any more, or has gone.
function WorldFights.Forget(name)
    local kept = Kept()
    theirs[name], kept.calls[name], kept.coming[name], kept.alone[name] = nil, nil, nil, nil
end

-- The fight a group is in: that of its own that was told of last, in one zone. As the kills of a group count for each of it
-- they are those of the one who has the most; the deaths are everybody's. { map, zone, kills, deaths, since, last, names };
-- nil for none.
function WorldFights.In(group)
    local best
    for _, name in ipairs(group.names) do
        local its = WorldFights.Of(name)
        if its and (not best or its.last > best.last) then best = its end
    end
    if not best then return nil end
    local sum = { map = best.map, zone = Game.MapName(best.map), kills = 0, deaths = 0, since = best.since,
        last = best.last, names = {} }
    for _, name in ipairs(group.names) do
        local its = WorldFights.Of(name)
        if its and its.map == best.map then
            sum.kills, sum.deaths = math.max(sum.kills, its.kills), sum.deaths + its.deaths
            sum.since, sum.names[#sum.names + 1] = math.min(sum.since, its.since), name
        end
    end
    return sum
end

-- How it goes, as a tooltip has it: the kills green and the deaths red, and how long it has gone on.
function WorldFights.Tell(its)
    return { { W.CAREER.kills, ns.Thousands(its.kills), tone = ns.Look.GREEN },
        { W.CAREER.deaths, ns.Thousands(its.deaths), tone = ns.Look.RED },
        { W.FIGHTING_FOR, ns.Totals.Span(Game.Time() - its.since) } }
end

-- Of some of them those who still fight on one map.
function WorldFights.There(names, map)
    local list = {}
    for _, name in ipairs(names) do
        local its = WorldFights.Of(name)
        if its and its.map == map then list[#list + 1] = name end
    end
    return list
end

------------------------------------------------------------------ on his way

-- Once he is in the zone of a call he goes to, he has answered it: counted once for each (ns.char.wild.helped).
local function Arrives()
    local map = ns.char and Game.Spot()
    for _, its in pairs(map and Kept().calls or ns.EMPTY) do
        if its.going and not its.there and its.map == map and Game.Time() - its.going < OVER then
            its.there = true
            ns.char.wild.helped = (ns.char.wild.helped or 0) + 1
            ns.Recorder.Note("answered a call for help")
            if ns.Challenges then ns.Challenges.Anew() end
            ns.Changed()
        end
    end
end
ns.On({ "ZONE_CHANGED_NEW_AREA", "PLAYER_ENTERING_WORLD" }, function() ns.After(1, Arrives) end)

-- He goes to one who has called: the pin, the word to him, and the yes to his invitation, unless that would take him out of
-- a queue (GroupUp.lua takes it for him: Comes). Whether the pin stands.
function WorldFights.Go(name)
    local call, its = WorldFights.Calling(name), Share.There()[name]
    if not call then return false end
    local mine = Queue.Mine()
    local single = mine.many == 1 and not mine.inside
    call.going, call.pinned = Game.Time(), ns.Wants("auto:pin") and Game.Pin(call.map, call.x, call.y)
    if its and Share.On() then
        call.yes = single and not mine.queues[1] and Game.Time() or nil
        Share.Send(its.how, its.to, ("O%s;%d"):format(FORM, single and 1 or 0), 2)
    end
    Arrives()
    ns.Soon(Queue.Show)
    return call.pinned
end
-- Whether the invitation of one who has called is taken: he said a moment ago that he comes, and could be invited.
function WorldFights.Comes(name)
    local its = ns.char and Kept().calls[name]
    return its ~= nil and its.yes ~= nil and Game.Time() - its.yes < OPEN
end
-- Who of a group calls for help, the latest of them, and his call; nil for none.
function WorldFights.Caller(group)
    local who, call
    for _, name in ipairs(group.names) do
        local its = WorldFights.Calling(name)
        if its and (not call or its.at > call.at) then who, call = name, its end
    end
    return who, call
end
-- Whether he has said so to one whose call still holds; and to any of some of them.
function WorldFights.Going(name)
    local call = WorldFights.Calling(name)
    return call ~= nil and call.going ~= nil
end
function WorldFights.Goes(names)
    for _, name in ipairs(names) do
        if WorldFights.Going(name) then return name end
    end
end

------------------------------------------------------------------ out there now

-- All there is to join or to help out in the world right now, for the page of World PVP: rows as GroupRows.Put takes
-- them. Who calls for help, the latest first; who fights, the one of whom was heard last first; who is up for World PVP;
-- and who of his guild, his communities and friends is in the zone he is in himself, whether or not he runs the addon.
function WorldFights.List(mine)
    local groups, there, own_ = Queue.Groups(), Share.There(), {}
    local rank, at, list, seen = {}, {}, {}, {}
    local here = not CITIES[Game.Place()] and Game.Here() or nil
    for _, one in ipairs(mine.names) do own_[one.name] = true end
    local function Add(group, order, when)
        rank[group], at[group], list[#list + 1] = order, when or 0, group
    end
    for _, group in ipairs(groups) do
        local fight, up, near = WorldFights.In(group), false, false
        local _, call = WorldFights.Caller(group)
        for _, name in ipairs(group.names) do
            near, seen[name] = near or there[name] ~= nil and there[name].area == here, true
        end
        for _, its in ipairs(group.fields) do up = up or its.key == Game.WORLD end
        if call then Add(group, 1, call.at)
        elseif fight then Add(group, 2, fight.last)
        elseif up then Add(group, 3, -group.fields[1].at)
        elseif near and group.state == "online" then Add(group, 4)
        end
    end
    for name, its in pairs(there) do
        if here and its.area == here and not (seen[name] or own_[name]) and Queue.Beside(name) and not Queue.State(name) then
            Add({ leader = name, names = { name }, many = 1, state = "online", fields = {}, level = its.level }, 4)
        end
    end
    table.sort(list, function(a, b)
        if rank[a] ~= rank[b] then return rank[a] < rank[b] end
        if at[a] ~= at[b] then return at[a] > at[b] end
        return a.leader < b.leader
    end)
    return list
end

ns.On({ "PLAYER_ENTERING_WORLD" }, function(_, login)
    if login and ns.char then ns.char.fights = nil end
end)
