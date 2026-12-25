local _, ns = ...
if not ns.NAME then return end

-- The rows of a list of groups, on the page Groups and on the pages of a battleground and of World PVP: who leads one and
-- who is in it, what it is for and how it stands with that, and the one thing the player can do about it: go where one
-- calls for help (WorldFights.lua), invite, suggest it to who leads his own group, ask to join, or ask one who is alone
-- whether he wants to group up (Queue.Way). What a group is for that is up for no battleground: its fight in the world,
-- or what its leader has it listed for in the game's group finder (Activity.lua), else where he is: the dungeon, the raid
-- or the zone. And who is inside a battleground, together for each one.
-- The same rows for dungeons and raids (group.pve, DungeonGroups.lua): there one begins with what he plays, or with the
-- ring of his class, in place of his rank, and has his item level under his name; and what a group still needs stands
-- under what it is for.
-- Who is up for nothing has a row of one line, with a lower button: so has whoever is at the same quest as he
-- (QuestsPage.lua).

local GroupRows = {}
ns.GroupRows = GroupRows
local W, Game, Look, Controls, Art, Share, Queue, Totals = ns.W, ns.Game, ns.Look, ns.Controls, ns.Art, ns.Share, ns.Queue,
    ns.Totals
local Teammates, WorldFights, Roles, Dungeons = ns.Teammates, ns.WorldFights, ns.Roles, ns.Dungeons
local GroupText = ns.GroupText

GroupRows.HIGH, GroupRows.LOW = 42, 28                      -- how high a row is, and one of one line
local WIDE = Look.RIGHT - Look.LEFT                 -- how wide a row is
-- The emblem's middle and half its size, where the number of the rank ends, the name begins, and what it is for; the room at
-- the row's end.
local EMBLEM, SIZE, NUMBER, NAME, WHAT, PAD = 20, 14, 52, 60, 226, 6
local ONE, TWO = 14, 30                             -- the middles of its two lines
-- Of a row of one line: half the emblem's size, and the most half a role's; where the words begin who he is, and where he
-- is: "In Western Plaguelands" is to stand there whole, and before it no more than his class or his item level.
local SMALLER, SIGN, WHO, WHERE = 11, 9, 214, 295
-- Of so many roles in place of the emblem and the number: the middle of each, and half its size.
local SIGNS = { { 12, 30 }, { 11, 18, 42 }, { 8, 13, 30, 47 } }
local RING = 14                                     -- half the size of the ring of his class there
local APART = 10                                    -- between what stands beside each other
local KNOWN = 5                                     -- so many of those he has played a battleground with at the most

local there = {}                                    -- those online, as of the last drawing
-- Who is online is asked anew, once for each drawing of a page.
function GroupRows.Fresh() there = Share.There() end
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

------------------------------------------------------------------ what one is for

-- The games of a battleground he has won and lost together with one, or the runs through a dungeon or raid; nil for none.
local function Here(name, key)
    local run = Dungeons.Is(key)
    local with = (run or Game.IsField(key or "")) and Teammates.Of(run).With(name)
    local here = with and with.fields[key]
    return here and here.won + here.lost > 0 and here or nil
end

-- How many they are, "Group of 3", "Raid of 12"; nil for one alone.
local function Size(many) return many > 1 and (many > 5 and W.RAID_OF or W.GROUP_OF):format(many) or nil end
-- So many of those there is room for, or how many they are; nil for one alone where that is not known.
local function Many(group)
    local holds = Queue.Holds(group.fields)
    return holds and W.OF:format(group.many, holds) or Size(group.many)
end

-- How a group stands with something: "Queued 4 min", "Looking for more".
local function Stands(state, at, many)
    return state == "queue" and W.QUEUED_SO:format(Minutes(at)) or W.LOOKING[many > 1 and 2 or 1]
end

-- What a group that is up for nothing in this half of the window is up for in the other, and how it stands with that; short:
-- one is named in short too.
local function Else(group, short)
    local up, state = ns.Activity.Other(group)
    if not up then return nil end
    local _, names = Queue.Brief(up, short)
    local how, holds = Stands(state, up[1].at, group.many), Queue.Holds(up)
    return names, group.many > 1 and holds and W.AT_CLOCK:format(how, W.OF:format(group.many, holds)) or how
end

-- Of some groups those up for one thing, as a tooltip lists them: who, and how he stands with it. As many as there are is
-- the number on its painting on the Summary, in both halves of the window.
function GroupRows.Up(groups, key)
    local lines = {}
    for _, group in ipairs(groups) do
        for _, its in ipairs(group.fields) do
            if its.key == key then lines[#lines + 1] = { GroupText.Led(group), Stands(group.state, its.at, group.many) } end
        end
    end
    return lines
end

-- The same as What of a group for dungeons and raids: whom it still needs; what one alone plays stands before his name.
local function WhatRun(group, key)
    local many = group.many
    local count = Size(many) or W.ONLINE
    if group.state == "online" then
        local with = Here(group.leader, key)
        if with and with.won > 0 then
            return (with.won > 1 and W.CLEARS_WITH[2] or W.CLEARS_WITH[1]):format(with.won), count, Look.CREAM,
                many == 1 and Look.GREEN or nil
        end
        local up, state = Else(group)
        if up then return up, state, Look.CREAM end
        local aim, how = ns.Activity.Of(group, there)
        if not aim then return count, nil, Look.GREEN end
        return aim, how or count, Look.CREAM, not how and Look.GREEN
    end
    local needs = many > 1 and Roles.Needed(group.roles) or ""
    local state, tone = needs ~= "" and W.NEEDS:format(Roles.Words(needs, W.ROLES)) or W.LOOKING[many > 1 and 2 or 1], nil
    if group.busy then state, tone = W.IN_FIELD:format(Totals.Short(Game.FieldName(group.busy) or "", group.busy)),
        Look.COLD end
    local room = Many(group)
    if key then return state, room, tone or Look.CREAM end
    local _, names = Queue.Brief(group.fields)
    return names, many > 1 and room and W.AT_CLOCK:format(state, room) or state, Look.CREAM
end

-- What a group is for, in a line or as a list of several, and how it stands with that. key: the battleground whose page it
-- is on, which needs no name there; of those who are there only because he has played it with them, how that went.
local function What(group, key)
    local many, _, call = group.many, WorldFights.Caller(group)
    if group.state == "asks" then return W.ASKS_IN, nil, Look.BRIGHT end
    if group.pve then return WhatRun(group, key) end
    if call then
        return W.HELP_IN:format(Game.MapName(call.map) or W.WORLD), W.HELP_AT:format(GroupText.Percent(call)), Look.BRIGHT
    end
    local count = Size(many) or W.ONLINE
    local world, with = key == Game.WORLD, group.state == "online" and Here(group.leader, key)
    if with then
        return W.HERE_WITH_YOU:format(Look.Scored(with.won, with.lost)), count, Look.CREAM, many == 1 and Look.GREEN or nil
    end
    -- On the page of World PVP it is told how a fight goes, whatever else they are up for.
    if group.state == "online" or world and WorldFights.In(group) then
        local up, state = Else(group)
        if up then return up, state, Look.CREAM end
        local aim, how = ns.Activity.Of(group, there)
        if not aim then return count, nil, Look.GREEN end
        return aim, how or count, Look.CREAM, not how and Look.GREEN
    end
    if world then return W.LOOKING[many > 1 and 2 or 1], many > 1 and count or ns.Activity.Of(group, there), Look.CREAM end
    local first = group.fields[1]
    for _, its in ipairs(group.fields) do
        if its.key == key then first = its end
    end
    local state = Stands(group.state, first.at, many)
    local room = Many(group)
    if key then return state, room, Look.CREAM end
    local _, names = Queue.Brief(group.fields)
    return names, room and W.AT_CLOCK:format(state, room) or state, Look.CREAM
end

------------------------------------------------------------------ under the pointer

-- Everyone of a group who is known, who leads it first, and how many more there are; what for, with how long; why there is
-- no button. The button's own says what a click on it does; that of the row (row) tells of the right click.
local function TellGroup(group, mine, row)
    local lines, leader = { group.leader, long = true }, Its(group.leader)
    if leader.class then lines[2] = Share.Who(leader) end
    if group.level then lines[#lines + 1] = { W.LEVEL, tostring(group.level) } end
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
    if with and with.won + with.lost > 0 then lines[#lines + 1] = { W.WITH_YOU, ns.GroupCaption.Record(with, group.pve) } end
    if call and row then
        lines[#lines + 1] = { W.HELP_IN:format(Game.MapName(call.map) or W.WORLD), tone = Look.BRIGHT }
        if group.many > 1 then lines[#lines + 1] = { W.WHO, caller } end
    end
    local up, how = ns.Activity.Other(group)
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
        for _, line in ipairs(ns.Activity.Tell(group, there)) do lines[#lines + 1] = line end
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

-- Those inside a battleground: since when, and who.
local function Tell(its, mine, row)
    if not its then return nil end
    if its.leader then return TellGroup(its, mine, row) end
    local lines = { Game.FieldName(its.key) or "", long = true }
    if its.at then lines[2] = { W.FOR, Minutes(its.at) } end
    lines[#lines + 1] = { W.WHO, table.concat(its.names, ", ") }
    return lines
end

------------------------------------------------------------------ a row

-- A new row in a frame; Click(row's its): what a click on it does.
function GroupRows.Row(content, Click)
    local row = CreateFrame("Button", nil, content)
    Controls.Ground(row)
    row.emblem, row.number = Look.Picture(row, nil, "ARTWORK", 0), Look.Write(row, Look.PLAIN, Look.COLD)
    row.signs = { row.emblem }
    row.name, row.with = Look.Write(row, Look.PLAIN, Look.CREAM), Look.Write(row, Look.SMALL, Look.COLD)
    row.what, row.how = Look.Write(row, Look.PLAIN, Look.CREAM), Look.Write(row, Look.SMALL, Look.COLD)
    Look.Tip(row, function() return Tell(row.its, row.mine, true) end)
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    ns.Script(row, "OnClick", function(_, button)
        if button == "RightButton" then return row.its.leader and ns.PlayerMenu.Open(row, row.its.leader) end
        if Click then Click(row.its) end
    end)
    row.chip = Look.Chip(row, function()
        Look.Sound("IG_MAINMENU_OPTION_CHECKBOX_ON")
        if row.call then WorldFights.Go(row.call) else Queue.Act(row.its) end
        ns.Redraw()
    end, function() return row.call and GroupText.TellCall(row.call) or Tell(row.its, row.mine) end)
    return row
end

-- One's rank at the row's beginning, in its middle y: its emblem, half its size, and its number.
local function PutRank(row, rank, y, size)
    rank = rank or 0
    for i = 2, #row.signs do row.signs[i]:Hide() end
    row.emblem:Show()
    Look.Cut(row.emblem, Art.Emblem(rank))
    Look.Around(row.emblem, EMBLEM, y, size)
    row.number:SetShown(rank > 0)
    if rank > 0 then Look.Say(row.number, tostring(rank), "RIGHT", NUMBER, y) end
end

-- What one plays there instead: a sign for each; the ring of his class where that is not known. most: no sign is larger, by
-- half its size, and the ring then as an emblem in such a row.
function GroupRows.Signs(row, roles, class, y, most)
    local many = #roles
    row.number:Hide()
    row.emblem:SetShown(many > 0 or class ~= nil)
    for i = 1, math.max(many, #row.signs) do
        if i <= many then
            row.signs[i] = row.signs[i] or Look.Picture(row, nil, "ARTWORK", 0)
            Look.Cut(row.signs[i], Roles.ART[roles:sub(i, i)])
            Look.Around(row.signs[i], SIGNS[many][i + 1], y, math.min(SIGNS[many][1], most or math.huge))
            row.signs[i]:Show()
        elseif i > 1 then
            row.signs[i]:Hide()
        end
    end
    if many == 0 and class then
        Look.Cut(row.emblem, Art.Class(class))
        Look.Around(row.emblem, SIGNS[1][2], y, most and SMALLER or RING)
    end
end

-- None of them but the first, for one's rank.
function GroupRows.Unsigned(row)
    row.emblem:Show()
    for i = 2, #(row.signs or ns.EMPTY) do row.signs[i]:Hide() end
end

-- Who one is there, under his name: his class with his item level, or, where he has told none, with his level below 60.
function GroupRows.Worth(name, its, level)
    local class, worth = its.class and Share.Who({ class = its.class }), Pve(name).level or 0
    level = its.level or level
    if class and worth > 0 then return W.ITEM_LEVEL_OF:format(class, worth) end
    if worth > 0 then return W.ITEM_LEVEL:format(worth) end
    return class and (level and level < 60 and W.LEVEL_OF:format(level, class) or class) or nil
end

-- Words in one of a row's two columns: in two lines, or in the middle where the second has none.
local function Two(one, two, words, under, x, wide)
    two:SetShown(under ~= nil)
    if words then Look.Say(one, words, "LEFT", x, under and ONE or GroupRows.HIGH / 2, wide, 11) end
    if under then Look.Say(two, under, "LEFT", x, TWO, wide, 10) end
end

-- Of those inside one battleground: the highest rank there is among them, and their first names, of one alone the whole
-- name, each in the color of the class.
local function Inside(its)
    local best, words = 0, GroupText.Firsts(its.names)
    for i, name in ipairs(its.names) do
        best = math.max(best, Its(name).rank or 0)
        words[i] = GroupText.Colored(#its.names == 1 and name or words[i], Its(name))
    end
    return best, words
end
local function PutInside(row, its, key)
    local best, words = Inside(its)
    PutRank(row, best, GroupRows.HIGH / 2, SIZE)
    Look.Tone(row.name, Look.CREAM)
    GroupText.Some(row.name, words, NAME, GroupRows.HIGH / 2, WHAT - NAME - APART, Look.SMALL)
    row.with:Hide()
    row.chip:Hide()
    row.call = nil
    local long = its.at and W.PLAYING_SO:format(Minutes(its.at)) or W.PLAYING
    Two(row.what, row.how, key and long or W.IN_FIELD:format(Totals.Short(Game.FieldName(its.key) or "", its.key)),
        not key and long or nil, WHAT, WIDE - PAD - WHAT)
    Look.Tone(row.what, Look.PALE)
    Look.Tone(row.how, Look.COLD)
end

local function PutGroup(row, group, mine, key)
    local its, right = Its(group.leader), WIDE - PAD
    if group.pve then
        GroupRows.Signs(row, group.many == 1 and (group.roles or Pve(group.leader).plays) or "", its.class,
            GroupRows.HIGH / 2)
    else
        PutRank(row, its.rank, GroupRows.HIGH / 2, SIZE)
    end
    local others = {}
    for i = 2, #group.names do others[#others + 1] = group.names[i] end
    local alone = group.many == 1 and its.class and Share.Who(its) or nil
    if group.pve and group.many == 1 then alone = GroupRows.Worth(group.leader, its, group.level) end
    Two(row.name, row.with, group.leader, group.many > 1 and "" or alone, NAME, WHAT - NAME - APART)
    if group.many > 1 then
        GroupText.Some(row.with, GroupText.Firsts(others), NAME, TWO, WHAT - NAME - APART, 10, W.WITH_THEM,
            group.many - 1 - #others)
    end
    Look.Tone(row.name, Share.Tone(its))
    row.call = not group.pve and (WorldFights.Caller(group)) or nil
    if row.call then
        local going = WorldFights.Going(row.call)
        row.chip.Put(going and W.ON_WAY_SAID or W.ON_WAY, "RIGHT", right, GroupRows.HIGH / 2,
            { least = GroupText.BUTTON, pad = 10, lit = not going })
        Look.Dim(row.chip, going)
        right = right - GroupText.BUTTON - APART
    elseif GroupText.Button(row.chip, group, right, GroupRows.HIGH / 2, mine) then
        right = right - GroupText.BUTTON - APART
    end
    local words, under, tone, low = What(group, key)
    local several = type(words) == "table"
    Two(row.what, row.how, not several and words, under, WHAT, right - WHAT)
    if several then GroupText.Some(row.what, words, WHAT, under and ONE or GroupRows.HIGH / 2, right - WHAT, 11) end
    Look.Tone(row.what, tone)
    Look.Tone(row.how, low or Look.COLD)
end

-- What a row shows, a group or those inside a battleground; mine: himself (Queue.Mine); lit: it is the one picked; faint:
-- every other one; key: the battleground whose page it is on.
function GroupRows.Put(row, its, mine, lit, faint, key)
    row.its, row.mine = its, mine
    row:SetSize(WIDE, GroupRows.HIGH)
    row.Ground(WIDE, GroupRows.HIGH, lit, faint, 0.16)
    row.what:Show()
    if its.leader then PutGroup(row, its, mine, key) else PutInside(row, its, key) end
    row:Show()
end

-- All who are up for one battleground or inside it, and those online he has played it with, the most won first: rows as Put
-- takes them, those he can join or invite first. Of a dungeon or raid the same: who is up for it, those online he has
-- cleared it with, and who is in it.
function GroupRows.For(key, mine)
    local list, groups, playing = {}, Queue.Groups(Dungeons.Is(key))
    local later, known, inside = {}, {}, {}
    for _, group in ipairs(groups) do
        local with = group.state == "online" and Queue.Way(group, mine) and Here(group.leader, key)
        for _, its in ipairs(group.pve and group.state == "online" and Dungeons.Named(ns.Activity.Place(group, there))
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
    for i = 1, math.min(KNOWN, #known) do list[#list + 1] = known[i].group end
    for _, group in ipairs(inside) do list[#list + 1] = group end
    for _, its in ipairs(playing) do
        if its.key == key then list[#list + 1] = its end
    end
    return list
end

------------------------------------------------------------------ a row of one line

-- One by himself, or who leads some, by his name: his rank, or in dungeons and raids what he plays or the ring of his class;
-- and in a word or two who he is.
local function PutOne(row, name, pve, plays, who)
    local its, y = Its(name), GroupRows.LOW / 2
    if pve then GroupRows.Signs(row, plays, its.class, y, SIGN) else PutRank(row, its.rank, y, SMALLER) end
    Look.Say(row.name, name, "LEFT", NAME, y, WHO - NAME - APART, 10)
    Look.Tone(row.name, Share.Tone(its))
    row.with:SetShown(who ~= nil)
    if who then Look.Say(row.with, who, "LEFT", WHO, y, WHERE - WHO - 6, 10) end
end

-- Of one in the guild his class; of one who may run no addon there may be nothing.
local function Class(its) return its.class and Share.Who({ class = its.class }) or nil end

-- Its button, for a group he can be got together with. Where the room left of that ends.
local function PutLow(row, group, mine)
    local way, pressed = Queue.Way(group, mine), Queue.Pressed(group.leader)
    row.chip:SetShown((way or pressed) ~= nil)
    if not row.chip:IsShown() then return WIDE - PAD end
    row.chip.Low(pressed and W.PRESSED[pressed] or W.WAYS_IN[way], WIDE - PAD, GroupRows.LOW / 2)
    Look.Dim(row.chip, pressed ~= nil)
    return WIDE - PAD - Look.NARROW - 8
end

local function Lay(row, its, mine, lit, faint)
    row.its, row.mine, row.call = its, mine, nil
    row:SetSize(WIDE, GroupRows.LOW)
    row.Ground(WIDE, GroupRows.LOW, lit, faint, 0.16)
    row.what:Hide()
end

-- What a row of one line shows: one or a group that is up for nothing in this half of the window, with where they are, or
-- what they are up for in the other half; or those inside a battleground, and for how long. The rest as Put.
function GroupRows.Low(row, its, mine, lit, faint)
    local y = GroupRows.LOW / 2
    local up, where
    Lay(row, its, mine, lit, faint)
    if its.leader then
        local one, pve = Its(its.leader), its.pve and Pve(its.leader)
        local who
        if its.many > 1 then
            who = Size(its.many)
        elseif pve then
            -- The color of his name tells his class: beside his item level there is no room for that.
            local level = one.level or its.level
            who = (pve.level or 0) > 0 and W.ITEM_LEVEL_LOW:format(pve.level)
                or level and level < 60 and W.LEVEL_LOW:format(level) or Class(one)
        else
            who = Class(one)
        end
        PutOne(row, its.leader, pve, pve and its.many == 1 and (its.roles or pve.plays) or "", who)
        up = Else(its, true)
        where = up and W.UP_FOR:format(up[1]) .. (up[2] and " " .. W.PLUS:format(#up - 1) or "") or ns.Activity.Of(its,
            there)
    else
        local best, words = Inside(its)
        PutRank(row, best, y, SMALLER)
        Look.Tone(row.name, Look.CREAM)
        GroupText.Some(row.name, words, NAME, y, WHERE - NAME - APART, Look.SMALL)
        row.with:Hide()
        where = W.IN_FIELD:format(Totals.Short(Game.FieldName(its.key) or "", its.key))
        if its.at then where = W.AT_CLOCK:format(where, Minutes(its.at)) end
    end
    local right = its.leader and PutLow(row, its, mine) or WIDE - PAD
    if not its.leader then row.chip:Hide() end
    row.how:SetShown(where ~= nil)
    if where then Look.Say(row.how, where, "LEFT", WHERE, y, right - WHERE, 10) end
    Look.Tone(row.how, Look.PALE)
    row:Show()
end

-- The same of one who is at the same quest as the player: one: { its: { name, have, need }, group: what he can be got
-- together by, nil where he can not }: how far he is with it stands in the place where the others are.
function GroupRows.At(row, one, mine, faint)
    local name = one.its.name
    local its = Its(name)
    Lay(row, one.group or { leader = name, names = { name }, many = 1, fields = {}, state = "online" }, mine, false, faint)
    PutOne(row, name, nil, nil, Class(its))
    if one.group then PutLow(row, one.group, mine) else row.chip:Hide() end
    row.how:Show()
    Look.Say(row.how, W.OF:format(ns.Thousands(one.its.have), ns.Thousands(one.its.need)), "LEFT", WHERE, GroupRows.LOW / 2)
    Look.Tone(row.how, Look.CREAM)
    row:Show()
end

------------------------------------------------------------------ a list of them

-- A button that says he is up for something, lit while he does. Put(key, right, y, mine): for what, and its right end;
-- nothing where he can not say so.
function GroupRows.Looks(parent)
    local key
    local chip = Look.Chip(parent, function()
        local up = Queue.Looks(key)
        Look.Sound(up and "IG_MAINMENU_OPTION_CHECKBOX_OFF" or "IG_MAINMENU_OPTION_CHECKBOX_ON")
        Queue.Look(key)
        ns.Redraw()
    end, function() return { W.UP_FOR_IT, Queue.Looks(key) and W.LOOK_OFF_TIP or W.LOOK_TIP, long = true } end)
    local looks = { chip = chip }
    function looks.Put(its, right, y, mine)
        key = its
        if not Queue.CanLook(key, mine) then return chip:Hide() end
        chip.Put(W.UP_FOR_IT, "RIGHT", right, y, { lit = Queue.Looks(key, mine) })
    end
    return looks
end

-- Such rows on a page under a heading, with a button at that one's right end; none: what stands there while there are
-- none; Press, Tip: the button's; Click(its): what a click on a row does. Put(list, mine, y, foot, its): y: the middle of
-- the heading; foot: how far down they may reach, more of them scroll; its: key, the battleground whose page it is,
-- words: the button's, nil for none. How far down it reaches.
local BEGINS, EMPTY = 18, 46
function GroupRows.List(parent, title, none, Press, Tip, Click)
    local crews, list, mine, key = { rows = {} }, ns.EMPTY, nil, nil
    crews.head, crews.none = Look.Write(parent, Look.LARGE, Look.GOLD), Look.Write(parent, Look.PLAIN, Look.GRAY)
    crews.chip = Look.Chip(parent, Press, Tip)
    crews.pane = ns.ScrollPane.New(parent, Look.LEFT, WIDE, 2 * GroupRows.HIGH, function(offset)
        local n = 0
        for i, its in ipairs(list) do
            local at = (i - 1) * GroupRows.HIGH
            if at + GroupRows.HIGH > offset and at < offset + crews.high then
                n = n + 1
                local row = crews.rows[n] or GroupRows.Row(crews.pane.content, Click)
                crews.rows[n] = row
                Look.Place(row, 0, at, WIDE, GroupRows.HIGH)
                GroupRows.Put(row, its, mine, false, i % 2 == 1, key)
            end
        end
        for i = n + 1, #crews.rows do crews.rows[i]:Hide() end
    end)
    function crews.Put(some, him, y, foot, its)
        list, mine, key = some, him, its.key
        Look.Say(crews.head, title, "LEFT", Look.LEFT, y)
        crews.chip:SetShown(its.words ~= nil)
        if its.words then crews.chip.Put(its.words, "RIGHT", Look.RIGHT, y, { least = GroupText.BUTTON, pad = 10 }) end
        crews.none:SetShown(list[1] == nil)
        if not list[1] then Look.Say(crews.none, none, "LEFT", Look.LEFT, y + BEGINS + 14) end
        crews.high = math.min(#list * GroupRows.HIGH, foot - y - BEGINS)
        crews.pane.Put(y + BEGINS, crews.high)
        crews.pane.Set(#list * GroupRows.HIGH)
        return list[1] and y + BEGINS + crews.high or y + EMPTY
    end
    return crews
end
