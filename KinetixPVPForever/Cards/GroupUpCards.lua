local _, ns = ...

-- What the cards about getting together say (GroupUp.lua): the question whether to group up, that a group has come
-- together and what comes next, and who of it is in for one more. Alerts.lua puts them on the screen, one after the other
-- with all its others. And the lines at the foot of the card after a game (ResultCard.lua): one more with the same group,
-- who else he knows was in the game, and what the game has let no addon write in the guild's chat (Wins.lua).
-- A card's words: { names: whom it is about, what: what of them, fields: the battlegrounds at its foot, or line: words
-- there, button, pressed: whether it was, title: words in place of the names, with rank: whose emblem };
-- a line's: { words, button, pressed, Press, Tell }.

local GroupUp = ns.GroupUp
local W, Look, Share, Queue = ns.W, ns.Look, ns.Share, ns.Queue

local PARTY = 5                         -- as many a party holds
local SHORTLY = 30                      -- so long a button on the card after a game tells that it was pressed

local function In(mine, name)
    for _, one in ipairs(mine.names) do
        if one.name == name then return true end
    end
    return false
end

-- "Grimtusk", "Grimtusk and Zulgar", "Grimtusk, Zulgar and 2 more": by their first names, each in his class's color;
-- whole: one alone by his whole name.
local function Said(names, whole)
    if whole and #names == 1 then return ns.GroupText.Colored(names[1], ns.KnownPlayers.Facts(names[1])) end
    local words, some = {}, {}
    for i = 1, math.min(#names, 3) do some[i] = names[i] end
    for i, first in ipairs(ns.GroupText.Firsts(some)) do
        words[i] = ns.GroupText.Colored(first, ns.KnownPlayers.Facts(some[i]))
    end
    if #names == 1 then return words[1] end
    local last = #names > 3 and W.MORE_OF:format(#names - 2) or #names == 3 and words[3] or words[2]
    if #names == 2 then return W.AND:format(words[1], last) end
    return W.AND:format(words[1] .. ", " .. words[2], last)
end
GroupUp.Names = Said

local function Whole(names) return { table.concat(names, ", "), tone = Look.WHITE } end

------------------------------------------------------------------ the cards

local CARDS = {}
GroupUp.CARDS = CARDS

-- Who plays alone too, or wants to group up; the button says yes to all of them.
CARDS.pair = {}
function CARDS.pair.Now(its)
    local list, card, seen, wants, open = GroupUp.List(its.names, its.pve), { names = {}, fields = {} }, {}, 0, false
    if not list[1] then return nil end
    for i, one in ipairs(list) do
        card.names[i] = one.name
        wants, open = wants + (one.wants and 1 or 0), open or not GroupUp.Said(one.name)
        for _, field in ipairs(one.fields) do
            if not seen[field.key] then
                seen[field.key], card.fields[#card.fields + 1] = true, field
            end
        end
    end
    local how = list[2] and 2 or 1
    -- Of one alone who is up for the same dungeon: as what he goes.
    local roles = its.pve and how == 1 and ns.Queue.Heard(list[1].name).roles or ""
    card.what = wants == #list and W.WANTS_PAIR[how]
        or roles ~= "" and W.LOOKS_AS:format(ns.Roles.Words(roles, W.ROLES, W.OR))
        or its.pve and W.SAME_RUN[how] or W.ALONE_TOO[how]
    if wants > 0 and wants < #list then card.what = W.SOME_WANT:format(card.what, wants) end
    if not (card.fields[1] or its.pve) then card.fields, card.line = nil, list[1].post and W.AT_POST or W.FOR_NEXT end
    card.button, card.pressed = open and W.WAYS_IN.pair or W.PRESSED.pair, not open
    return card
end
-- Whether it is still a question as its turn comes.
function CARDS.pair.New(its)
    for _, one in ipairs(GroupUp.List(its.names, its.pve)) do
        if not GroupUp.Said(one.name) then return true end
    end
    return false
end
function CARDS.pair.Press(its)
    local names = {}
    for _, one in ipairs(GroupUp.List(its.names, its.pve)) do
        if not GroupUp.Said(one.name) then names[#names + 1] = one.name end
    end
    GroupUp.Say(names, its.pve)
end
function CARDS.pair.Tell(its)
    local list, names, inside, queued = GroupUp.List(its.names, its.pve), {}, false, Queue.Mine().queues[1] ~= nil
    for i, one in ipairs(list) do
        names[i], inside, queued = one.name, inside or one.inside, queued or one.queued
    end
    local lines = { W.WAYS_IN.pair, Whole(names), W.PAIR_TIPS[list[2] and 2 or 1], long = true }
    if inside then lines[#lines + 1] = W.PAIR_INSIDE end
    if queued and not its.pve then lines[#lines + 1] = W.LATE_OWN.pair end
    return lines
end
function CARDS.pair.Close(its)
    local names = {}
    for i, one in ipairs(GroupUp.List(its.names, its.pve)) do names[i] = one.name end
    GroupUp.No(names)
end

-- A group has come together: who is in it, and what comes next.
CARDS.made = {}
function CARDS.made.Now()
    local names, next, leader = GroupUp.Made()
    if not (names and names[1]) then return nil end
    local card = { names = names, what = W.IN_NOW[names[2] and 2 or 1], line = W.NEXT[next], step = next }
    if next == "run" then
        card.fields = leader
    elseif next == "out" and not leader then
        card.fields, card.line = { { key = ns.Game.WORLD } }, nil
    elseif leader then
        card.line = card.line:format(next == "out" and leader or ns.GroupText.Firsts({ leader })[1])
    end
    return card
end

-- Who of his group is in for one more, and how many of them; the button says that he is.
CARDS.more = {}
function CARDS.more.Now()
    local names, mine, many, all = GroupUp.In()
    if not (names and names[1]) then return nil end
    return { names = names, what = W.IN_FOR[names[2] and 2 or 1], button = not mine and W.ONE_MORE or nil,
        line = many == all and W.ALL_IN or W.SO_FAR:format(many, all) }
end
function CARDS.more.Press() GroupUp.More() end
function CARDS.more.Tell()
    return { W.ONE_MORE, Whole((GroupUp.In()) or ns.EMPTY), W.ONE_MORE_TIP, long = true }
end

------------------------------------------------------------------ after a game

-- One more with the group he is in, where somebody of it runs the addon: who is in for it, and the button for himself.
local function OneMore(mine)
    if mine.many == 1 or not Share.On() then return nil end
    local names, me, many, all = GroupUp.In()
    local heard = names[1] ~= nil
    for _, one in ipairs(mine.names) do heard = heard or one.name ~= Share.Me() and GroupUp.Runs(one.name) end
    if not heard then return nil end
    local words = W.ONE_MORE_ASK
    if many == all then
        words = W.ALL_IN_MORE
    elseif me then
        words = W.SO_FAR_MORE:format(many, all)
    elseif names[1] then
        words = W.IN_FOR_MORE[names[2] and 2 or 1]:format(Said(names))
    end
    return { words = words, button = not me and W.ONE_MORE or nil, Press = GroupUp.More, Tell = function()
        local lines = { W.ONE_MORE, long = true }
        if names[1] then lines[2] = Whole(names) end
        if not me then lines[#lines + 1] = W.ONE_MORE_TIP end
        return lines
    end }
end

-- Who else of those he knows was in the battleground and is online still: to group up with, those who are in a group of
-- their own by asking to join it. In a group himself he can only invite who is in none, where there is room; and where he
-- shares nothing he invites as well, as nobody would hear that he wants to group up.
local invited, by = nil, nil            -- when it was pressed (GetTime), after which game
local function Alone(name) return (select(2, Queue.Plays(name)) or 1) == 1 end
local function Near(mine)
    local left, there, names = ns.char.left, Share.There(), {}
    if mine.many >= PARTY and not mine.raid then return nil end
    for name in pairs(left and left.near or ns.EMPTY) do
        if there[name] and not In(mine, name) and (mine.many == 1 or Alone(name)) then names[#names + 1] = name end
    end
    if not names[1] then return nil end
    local wants = 0
    local function Rank(name) return ns.KnownPlayers.Facts(name, there).rank or 0 end
    table.sort(names, function(a, b)
        if GroupUp.Wants(a) ~= GroupUp.Wants(b) then return GroupUp.Wants(a) end
        if Rank(a) ~= Rank(b) then return Rank(a) > Rank(b) end
        return a < b
    end)
    for _, name in ipairs(names) do wants = wants + (GroupUp.Wants(name) and 1 or 0) end
    local how = names[2] and 2 or 1
    local way = mine.many == 1 and Share.On() and "pair" or mine.may and "invite" or "suggest"
    local pressed = by == left and invited ~= nil and GetTime() - invited < SHORTLY
    local function Press()
        local room, some, group = mine.raid and #names or PARTY - mine.many, {}, nil
        invited, by = GetTime(), left
        for _, name in ipairs(names) do
            if not Alone(name) then
                -- Of several groups the largest.
                local its = Queue.Group(name)
                if its and Queue.Way(its, mine) == "ask" and (not group or its.many > group.many) then group = its end
            elseif room > 0 then
                room = room - 1
                if way == "pair" and GroupUp.Runs(name) then some[#some + 1] = name else Queue.Invite(name) end
            end
        end
        if some[1] then GroupUp.Say(some) end
        if group then Queue.Act(group) end
        ns.After(SHORTLY, function() ns.Soon(Queue.Show) end)
    end
    return { words = (wants == #names and W.WANT_UP or W.WAS_THERE)[how]:format(Said(names)), names = names,
        button = pressed and W.PRESSED[way] or W.WAYS_IN[way], pressed = pressed, Press = Press,
        Tell = function() return { W.WAYS_IN[way], Whole(names), W.NEAR_TIPS[way], long = true } end }
end

-- The lines there are for the game he has left last.
function GroupUp.After()
    local mine, lines = Queue.Mine(), {}
    if mine.inside or ns.char.match then return lines end
    lines[1] = OneMore(mine)
    lines[#lines + 1] = Near(mine)
    lines[#lines + 1] = ns.Wins.After()
    return lines
end
