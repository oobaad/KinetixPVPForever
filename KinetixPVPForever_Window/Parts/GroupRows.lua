local _, ns = ...
if not ns.NAME then return end

-- The rows about groups, wherever a list has some (Rows.lua: Person): who leads one, under the name what it is for or how it
-- stands with that, and the one thing the player can do about it: go where one calls for help (WorldFights.lua), invite,
-- suggest it to who leads his own group, ask to join, or ask one who is alone whether he wants to group up (Queue.Way). On
-- the PVP tab one begins with his rank; for dungeons and raids (group.pve, DungeonGroups.lua) with what he plays. All else
-- there is to know stands under the pointer. A click on a row opens him on the page Guild, a right click a small menu.

local GroupRows = {}
ns.GroupRows = GroupRows
local W, Game, Look, Style, Share, Queue, Totals = ns.W, ns.Game, ns.Look, ns.Style, ns.Share, ns.Queue, ns.Totals
local Teammates, WorldFights, Roles, Dungeons, Activity = ns.Teammates, ns.WorldFights, ns.Roles, ns.Dungeons, ns.Activity
local GroupText = ns.GroupText

local KNOWN = 5                                     -- so many of those he has played a place with at the most
local NAMED = 3                                     -- so many places are named in a line; one less where there is no room
local TWO = 2                                       -- a first name that more than one has

local there, firsts = ns.EMPTY, {}                  -- those online, as of the last drawing; and by each first name whose it
                                                    -- is, or that two have it
-- Who is online is asked anew, once for each drawing of a page.
function GroupRows.Fresh()
    there, firsts = Share.There(), {}
    for _, list in ipairs({ there, ns.char.people, { [Share.Me() or ""] = true } }) do
        for name in pairs(list) do
            local first = name:match("^%S+") or name
            firsts[first] = (firsts[first] or name) == name and name or TWO
        end
    end
end
-- What one is called in a row: his first name, or the whole of it where another one has the same.
function GroupRows.Short(name)
    local first = name:match("^%S+") or name
    return firsts[first] == TWO and name or first
end
local function Its(name) return ns.KnownPlayers.Facts(name, there) end
GroupRows.Its = Its
-- What one has told of himself in dungeons and raids (SharePve.lua); empty for nothing.
local function Pve(name) return (ns.char.people[name] or ns.EMPTY).pve or ns.EMPTY end

------------------------------------------------------------------ words

function GroupRows.Minutes(at)
    local minutes = math.max(0, math.floor((Game.Time() - at) / 60))
    if minutes < 1 then return W.UNDER_ONE end
    if minutes < 60 then return W.MINUTES:format(minutes) end
    return W.HOURS:format(math.floor(minutes / 60), minutes % 60)
end
local Minutes = GroupRows.Minutes

-- One thing and another, where there are both: "Warsong Gulch, group of 3".
local function Both(one, two) return one and two and W.AT_CLOCK:format(one, two) or one or two end
-- How many they are, "group of 3", "raid of 12"; nil for one alone.
local function Size(many) return many > 1 and W.SIZES[many > 5 and 2 or 1]:format(many) or nil end
-- So many of those there is room for, or how many they are.
local function Many(group)
    local holds = group.many > 1 and Queue.Holds(group.fields)
    return holds and W.OF:format(group.many, holds) or Size(group.many)
end

-- One's record with the player, "7–3", or the dungeons and raids cleared together, "3 clears".
function GroupRows.Record(sum, pve)
    if not pve then return Totals.Score(sum.won, sum.lost) end
    return W.CLEARS_SO[sum.won == 1 and 1 or 2]:format(ns.Thousands(sum.won))
end
-- The games of a battleground he has won and lost together with one, or the runs through a dungeon or raid; nil for none.
local function Here(name, key)
    local run = Dungeons.Is(key)
    local with = (run or Game.IsField(key or "")) and Teammates.Of(run).With(name)
    local here = with and with.fields[key]
    return here and here.won + here.lost > 0 and here or nil
end

-- Who somebody is, in a line: "Warrior, item level 61"; below the last level that in its place. nil where nothing is known.
function GroupRows.Worth(name, its, level)
    local class, worth = its.class and Share.Who({ class = its.class }), Pve(name).level or 0
    level = its.level or level
    local what = worth > 0 and W.ITEM_LEVEL_LOW:format(worth) or level and level < 60 and W.LEVEL_LOW:format(level) or nil
    return Both(class, what)
end

-- How a group stands with something: "Queued 4 min", "Looking for more".
local function Stands(state, at, many)
    return state == "queue" and W.QUEUED_SO:format(Minutes(at)) or W.LOOKING[many > 1 and 2 or 1]
end
-- Of some groups those up for one thing, as a tooltip lists them: who, and how he stands with it. As many as there are is
-- the number on its painting.
function GroupRows.Up(groups, key)
    local lines = {}
    for _, group in ipairs(groups) do
        for _, its in ipairs(group.fields) do
            if its.key == key then lines[#lines + 1] = { GroupText.Led(group), Stands(group.state, its.at, group.many) } end
        end
    end
    return lines
end

-- What a group is up for: "Warsong or Arathi", "BRD, LBRS or 4 more"; one alone by its whole name, or in short too (short).
-- most: so many are named at the most.
local function Names(fields, short, most)
    local _, names = Queue.Brief(fields, short)
    most = most or NAMED
    if #names > most then
        names[most] = W.MORE_OF:format(#names - most + 1)
        for i = #names, most + 1, -1 do names[i] = nil end
    end
    local last = table.remove(names)
    return names[1] and W.OR:format(table.concat(names, ", "), last) or last
end
GroupRows.Names = Names
-- The same with something behind it, in some wordings, each shorter than the one before: a row takes what there is room for.
local function Wordings(fields, more)
    return { Both(Names(fields, true), more), Both(Names(fields, true, NAMED - 1), more), more }
end

-- The line under a group's name, or some wordings for it; its color, where that is one of its own; and the roles the group
-- still needs. key: the place whose page it is on, which needs no name there: how it stands with it is told instead; of
-- those who are there only because he has played it with them, how that went.
local function Line(group, key)
    local _, call = WorldFights.Caller(group)
    if group.state == "asks" then return W.ASKS_IN, Style.BRIGHT end
    if call and not group.pve then
        local fight = WorldFights.In(group)
        return W.NEEDS_HELP:format(Game.MapName(call.map) or fight and fight.zone or W.WORLD), Style.BRIGHT
    end
    if group.busy then
        local where = Totals.Short(Game.FieldName(group.busy) or "", group.busy)
        local now = W.NOW_IN_LOW:format(where)
        return key and now or Wordings(group.fields, now), Style.LOW
    end
    local fight = not group.pve and (not key or key == Game.WORLD) and WorldFights.In(group)
    if fight then return Both(fight.zone or Game.MapName(fight.map), Size(group.many)) end
    if group.state == "online" then
        local with = Here(group.leader, key)
        if with and group.pve then
            return W.CLEARS_WITH[with.won == 1 and 1 or 2]:format(with.won)
        elseif with then
            return W.HERE_WITH_YOU:format(Style.Record(with.won, with.lost))
        end
        local where, how = Activity.Of(group, there)
        return Both(where, how or Size(group.many)) or GroupRows.Worth(group.leader, Its(group.leader), group.level)
    end
    local needs = group.pve and group.many > 1 and Roles.Needed(group.roles) or ""
    if key == Game.WORLD then return Both((Activity.Of(group, there)), Size(group.many)) or Stands("look", 0, group.many) end
    if key and group.pve then
        if group.many == 1 then return GroupRows.Worth(group.leader, Its(group.leader), group.level) end
        return needs ~= "" and Many(group) or Both(W.LOOKING[2], Many(group)), nil, needs
    elseif key then
        for _, its in ipairs(group.fields) do
            if its.key == key then return Both(Stands(group.state, its.at, group.many), Many(group)) end
        end
    end
    return Wordings(group.fields, needs == "" and Size(group.many) or nil), nil, needs
end

------------------------------------------------------------------ under the pointer

-- Everyone of a group who is known, who leads it first, and how many more there are; what for, with how long; why there is
-- no button. The button's own says what a click on it does; that of the row (row) tells of the right click.
local function TellGroup(group, mine, row)
    local lines, leader = { group.leader, long = true }, Its(group.leader)
    if leader.class then lines[2] = Share.Who(leader) end
    local level = leader.level or group.level
    if level and level < 60 then lines[#lines + 1] = { W.LEVEL, tostring(level) } end
    local pve = Pve(group.leader)
    local rank = not group.pve and leader.rank and leader.rank > 0 and Game.RankName(leader.rank, Share.Alliance(leader))
    if rank then lines[#lines + 1] = { W.A_RANK, W.RANK_TITLE:format(leader.rank, rank) } end
    if group.pve and (pve.level or 0) > 0 then lines[#lines + 1] = { W.ITEM_LEVEL_TIP[1], tostring(pve.level) } end
    local plays = group.pve and (group.many == 1 and group.roles or pve.plays) or ""
    if plays ~= "" then lines[#lines + 1] = { W.PLAYS, Roles.Words(plays, W.ROLES, W.OR) } end
    if group.many > 1 then
        local names = {}
        for i = 2, #group.names do names[#names + 1] = group.names[i] end
        local more = group.many - 1 - #names
        if more > 0 then names[#names + 1] = W.MORE_OF:format(more) end
        lines[#lines + 1] = { W.WITH, table.concat(names, ", ") }
    end
    local with, caller, call = Teammates.Of(group.pve).With(group.leader), nil, nil
    if not group.pve then caller, call = WorldFights.Caller(group) end
    if with and with.won + with.lost > 0 then lines[#lines + 1] = { W.WITH_YOU, GroupRows.Record(with, group.pve) } end
    if call and row then
        lines[#lines + 1] = { W.HELP_IN:format(Game.MapName(call.map) or W.WORLD), tone = Look.BRIGHT }
        if group.many > 1 then lines[#lines + 1] = { W.WHO, caller } end
    end
    local up, how = Activity.Other(group)
    local state = how or group.state
    if state == "asks" then
        lines[#lines + 1] = W.ASKS_TIP
    elseif state ~= "online" then
        local words = state == "look" and W.LOOKING[group.many > 1 and 2 or 1] or W.QUEUED
        lines[#lines + 1] = { words, tone = Look.BRIGHT }
        for _, its in ipairs(up or group.fields) do
            lines[#lines + 1] = { Game.FieldName(its.key) or "", Minutes(its.at) }
        end
        if group.pve and not up and group.many > 1 and Roles.Needed(group.roles) ~= "" then
            lines[#lines + 1] = { W.NEEDS_WORD, Roles.Words(group.roles, W.ROLES) }
        end
    else
        for _, line in ipairs(Activity.Tell(group, there)) do lines[#lines + 1] = line end
    end
    local way, why = Queue.Way(group, mine)
    if way and not row then
        lines[#lines + 1] = W.WAY_TIPS[way]
        if way == "ask" and group.state == "queue" then lines[#lines + 1] = W.LATE_TIPS[math.min(2, group.many)] end
        if group.pve then
            lines[#lines + 1] = way == "ask" and mine.queues[1] and W.LATE_RUN or nil
        elseif way ~= "ask" and mine.queues[1] or way == "pair" and group.state == "queue" then
            lines[#lines + 1] = W.LATE_OWN[way]
        end
    elseif why and not call then
        lines[#lines + 1] = W.WHY[why]
    end
    if row then lines[#lines + 1] = W.MENU_TIP end
    return lines
end

-- Those inside a battleground, the highest rank first; since when, and who.
local function Ranked(names)
    local list = {}
    for i, name in ipairs(names) do list[i] = name end
    table.sort(list, function(a, b)
        local one, other = Its(a).rank or 0, Its(b).rank or 0
        if one ~= other then return one > other end
        return a < b
    end)
    return list
end
local function TellInside(its)
    local lines = { Game.FieldName(its.key) or "", long = true }
    if its.at then lines[2] = { W.FOR, Minutes(its.at) } end
    lines[#lines + 1] = { W.WHO, table.concat(Ranked(its.names), ", ") }
    return lines
end

------------------------------------------------------------------ a row

-- What can be done about a group: { words, Click, Tip, dim: it was done a moment ago }; nil for nothing.
function GroupRows.Button(group, mine)
    local function Pressed(Do)
        return function()
            Look.Sound("IG_MAINMENU_OPTION_CHECKBOX_ON")
            Do()
            ns.Redraw()
        end
    end
    local call = not group.pve and (WorldFights.Caller(group)) or nil
    if call then
        local going = WorldFights.Going(call)
        return { going and W.ON_WAY_SAID or W.ON_WAY, Pressed(function() WorldFights.Go(call) end),
            function() return GroupText.TellCall(call) end, dim = going }
    end
    local way, pressed = Queue.Way(group, mine), Queue.Pressed(group.leader)
    if not (way or pressed) then return nil end
    return { pressed and W.PRESSED[pressed] or W.WAYS_IN[way], Pressed(function() Queue.Act(group) end),
        function() return TellGroup(group, mine) end, dim = pressed ~= nil }
end

-- The lit button of a place's own page: he is up for it, which those who see what he shares are told, and all he can be up
-- for comes into view; nil where he can not be. Once he is, it only leads there.
function GroupRows.Ready(key, mine)
    local up = Queue.Looks(key, mine)
    if not (up or Queue.CanLook(key, mine)) then return nil end
    local words = up and W.ARE_UP or W.UP_FOR_IT
    return { words, function()
        if not Queue.Looks(key) then
            Look.Sound("IG_MAINMENU_OPTION_CHECKBOX_ON")
            Queue.Look(key)
        end
        ns.Go("look")
    end, function() return { words, up and W.ARE_UP_TIP or W.LOOK_TIP, long = true } end }
end

-- One of them on the page Guild.
local function Open(name) return function() ns.Go("people", { pick = name }) end end

-- Of those inside one battleground: their first names, each in the color of the class, as many as there is room for, and the
-- rank of the first one, the highest there is among them.
local function Inside(its, key)
    local names = Ranked(its.names)
    local first, words = Its(names[1]), GroupText.Firsts(names)
    for i, name in ipairs(names) do words[i] = GroupText.Colored(words[i], Its(name)) end
    local long = its.at and W.PLAYING_SO:format(Minutes(its.at)) or W.PLAYING
    return ns.Rows.Person({ name = words, class = first.class, rank = first.rank,
        Tip = function() return TellInside(its) end,
        line = key and long or Both(W.IN_FIELD:format(Game.FieldName(its.key) or W.WORLD),
            its.at and Minutes(its.at)) })
end

-- The row of a group, or of those inside a battleground (Queue.Groups); mine: himself (Queue.Mine); key: the place whose
-- page it is on.
function GroupRows.Row(group, mine, key)
    if not group.leader then return Inside(group, key) end
    local its, name = Its(group.leader), group.leader
    local line, tone, needs = Line(group, key)
    return ns.Rows.Person({ name = GroupRows.Short(name), class = its.class, rank = its.rank, line = line, linetone = tone,
        needs = needs,
        roles = group.pve and (group.many == 1 and group.roles or Pve(name).plays or "") or nil,
        button = GroupRows.Button(group, mine), Click = Open(name),
        Tip = function() return TellGroup(group, mine, true) end,
        Menu = function(row) ns.PlayerMenu.Open(row, name) end })
end

-- The same of one who is at the same quest as the player: one: { its: { name, have, need }, group: what he can be got
-- together by, nil where he can not }: how far he is with it, and that he is up for it (key).
function GroupRows.At(one, mine, key)
    local name, stands = one.its.name, nil
    local group = one.group or { leader = name, names = { name }, many = 1, fields = {}, state = "online" }
    for _, its in ipairs(group.fields) do
        if its.key == key then stands = Stands(group.state, its.at, group.many) end
    end
    return ns.Rows.Person({ name = GroupRows.Short(name), class = Its(name).class, rank = Its(name).rank, Click = Open(name),
        line = Both(stands, W.OF:format(ns.Thousands(one.its.have), ns.Thousands(one.its.need))),
        button = one.group and GroupRows.Button(group, mine) or nil,
        Tip = function() return TellGroup(group, mine, true) end,
        Menu = function(row) ns.PlayerMenu.Open(row, name) end })
end

------------------------------------------------------------------ who there is

-- All who are up for one battleground or inside it, those he can join or invite first; and those online he has played it
-- with, the most won first. Of a dungeon or raid the same: who is up for it or in it, and those online he has cleared it
-- with.
function GroupRows.For(key, mine)
    local list, groups, playing = {}, Queue.Groups(Dungeons.Is(key))
    local later, known, inside = {}, {}, {}
    for _, group in ipairs(groups) do
        local with = group.state == "online" and Queue.Way(group, mine) and Here(group.leader, key)
        for _, its in ipairs(group.pve and group.state == "online" and Dungeons.Named(Activity.Place(group, there))
            or ns.EMPTY) do
            if its.key == key then inside[#inside + 1], with = group, nil end
        end
        if with and (with.won > 0 or not group.pve) then
            known[#known + 1] = { group = group, won = with.won, lost = with.lost }
        end
        for _, its in ipairs(group.fields) do
            if its.key == key then
                local some = (Queue.Way(group, mine) or Queue.Pressed(group.leader)) and list or later
                some[#some + 1] = group
            end
        end
    end
    for _, group in ipairs(later) do list[#list + 1] = group end
    table.sort(known, function(a, b)
        if a.won - a.lost ~= b.won - b.lost then return a.won - a.lost > b.won - b.lost end
        if a.won ~= b.won then return a.won > b.won end
        return a.group.leader < b.group.leader
    end)
    for i, its in ipairs(known) do known[i] = i <= KNOWN and its.group or nil end
    for _, group in ipairs(inside) do list[#list + 1] = group end
    for _, its in ipairs(playing) do
        if its.key == key then list[#list + 1] = its end
    end
    return list, known
end

-- The rows of both for the end of a place's own page, each part under its name, so far under what stands before it (gap);
-- high, near: how high a row is, and how far under the one before, where that is not as usual.
function GroupRows.Put(list, key, mine, gap, high, near)
    for i, part in ipairs({ GroupRows.For(key, mine) }) do
        if part[1] then
            list[#list + 1] = ns.Rows.Heading({ words = i == 1 and W.UP_NOW or W.ONLINE, gap = gap, Tip = function()
                return i == 1 and { W.UP_NOW, W.UP_NOW_TIP, long = true }
                    or { W.ONLINE, Dungeons.Is(key) and W.ONLINE_CLEARED or W.ONLINE_PLAYED, long = true }
            end })
        end
        for _, group in ipairs(part) do
            local row = GroupRows.Row(group, mine, key)
            row.high, row.gap = high or row.high, near or row.gap
            list[#list + 1] = row
        end
    end
    return list
end
