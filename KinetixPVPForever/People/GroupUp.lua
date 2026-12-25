local _, ns = ...

-- Getting together. Two who play alone are asked whether they want to group up, on a card at the top of the screen
-- (Alerts.lua): he as he begins a queue alone, as he talks to a battlemaster, as he comes out of a battleground, and as
-- another one begins while he is up himself; the other one in the same way. Where both say yes the addon does the rest: who
-- stands at the battlemaster invites, as a group has to queue there, and the other one's addon accepts. Several who play
-- alone get one question and one group. Only those who run this addon from version 1.1.0 on can be asked; whom he closed the
-- card on is not asked about again until his next login, and nobody more than once as long as he is at it. A yes makes a
-- group by itself for five minutes, whether the card is still there or not; what is older asks him again. Who is in a group
-- by then, but does not lead it, suggests the other one to who does, once. He may have to leave his own queue first, as the
-- game takes no group while one of it is queued alone: the card tells him once they are together.
-- After a game with a group each can say that he is in for one more, and all of it who run the addon see who is.
-- As he logs in he is told of one group that has room for him right now, where there is one.
-- Messages: "G1;post;queued": he wants to group up with the one who hears it; post 1: he is at a battlemaster; queued: since
-- when he is in the queue, by the newest of them, nothing where he is in none. "M1;1", to his group: he is in for one more.

local GroupUp = {}
ns.GroupUp = GroupUp
local W, Game, Share, Queue = ns.W, ns.Game, ns.Share, ns.Queue
local Ask, Text, Number = Game.Ask, Game.Text, ns.Number

local HOME = LE_PARTY_CATEGORY_HOME or 1
local FORM, SINCE = "1", "1.1.0"        -- the messages' form; the first version that knows them
local BATTLEMASTER = 132051             -- the picture the game puts before a battlemaster's choice in the talk window
local POST = 60                         -- so long after that window he is still at the battlemaster
local FRESH = 300                       -- so long a yes makes a group by itself
local LASTS = 1800                      -- so long it is told again to who comes out of a battleground; after so long he is
                                        -- asked about somebody again, too
local OUT = 120                         -- so long after a battleground he counts as up for the next one
local ANSWERS, GREETS = 75, 4           -- after a login the others have answered in so long; and so long after the first of
                                        -- them all who will have
local SECOND, AGAIN, TWICE = 8, 5, 20   -- who was to invite did not: the other one does after so long; tried again after;
                                        -- and nobody is invited twice within so long
local MOST, PARTY = 4, 5                -- the most one card asks about; as many a group made in this way holds
local ONCE = 900                        -- so long it counts that one is in for one more
local SOON = 60                         -- who was on the card after a game is asked about again after so long

local theirs = {}                       -- who wants to group up with him, by name: { at: when he said so (GetTime), post,
                                        -- queued }
local sent = {}                         -- how he himself stood as he told each of them, by name: { post, queued }
local bid = {}                          -- when he invited each of them last, by name (GetTime)
local settled = {}                      -- which yes to each of them he has invited or suggested him for from within a group,
                                        -- by name: when he had said it
local asked = {}                        -- about whom he was asked, by name: when (GetTime)
local talking, talked = false, nil      -- whether a battlemaster's window is open; when it was last (GetTime)
local out                               -- when he came out of a battleground last (GetTime)
local ins = {}                          -- who of his group is in for one more, by name: when (GetTime)
local made                              -- when his group came together by this (GetTime); nil once it is queued, or is none
local outside = false                   -- whether that was for World PVP, not for a battleground
local welcome                           -- when he logged in (GetTime), until he was told of a group with room; nil after it
local greeting = false                  -- whether that is about to be looked for

------------------------------------------------------------------ himself

-- Whether one runs a version that can be asked; since: or that one, or a later.
function GroupUp.Runs(name, since)
    local its = ns.char.people[name]
    return its ~= nil and its.version ~= nil and not Share.Above(since or SINCE, its.version)
end

-- Whether he stands at a battlemaster, or did a moment ago.
local function Post() return talking or talked ~= nil and GetTime() - talked < POST end
local function Out() return out ~= nil and GetTime() - out < OUT end

-- Whether he plays alone right now: in no group, and in a queue, up for one, at a battlemaster or just out of one.
function GroupUp.Alone(mine)
    return Share.On() and mine.many == 1 and not mine.inside
        and (mine.queues[1] ~= nil or mine.looking[1] ~= nil or Post() or Out())
end

local function Fresh(name)
    local at = ns.char.yes and ns.char.yes[name]
    return at ~= nil and Game.Time() - at < FRESH
end
-- Whether he has said yes to one a moment ago: the button tells it.
function GroupUp.Said(name) return Fresh(name) end
local function Wants(name)
    local its = theirs[name]
    return its ~= nil and GetTime() - its.at < FRESH
end
GroupUp.Wants = Wants
-- Whether he closed the card on one since he logged in.
local function Refused(name) return ns.char.no ~= nil and ns.char.no[name] == true end

local function In(mine, name)
    for _, one in ipairs(mine.names) do
        if one.name == name then return true end
    end
    return false
end

------------------------------------------------------------------ the question

-- Those of a card who can still be asked, or who want it: { name, fields, wants, inside (a battleground), queued, post (by
-- his own word he is at a battlemaster) } each.
function GroupUp.List(names)
    local mine, there, list = Queue.Mine(), Share.There(), {}
    if mine.many > 1 or mine.inside then return list end
    for _, name in ipairs(names) do
        local fields, many = Queue.Plays(name)
        if there[name] and (fields or Wants(name)) and (many or 1) < PARTY then
            local how = fields and Queue.State(name)
            list[#list + 1] = { name = name, fields = fields or ns.EMPTY, wants = Wants(name), inside = how == "inside",
                queued = how == "queue", post = Wants(name) and theirs[name].post }
        end
    end
    return list
end

-- Who is on the card after a game (ResultCard.lua) is not asked about by another one right after it.
function GroupUp.Shown(names)
    for _, name in ipairs(names) do
        if not asked[name] then asked[name] = GetTime() - LASTS + SOON end
    end
end

-- Who plays alone as he does and he was not asked about yet: one card for all of them, where he wants to be asked.
function GroupUp.Ask()
    if not ns.char or not ns.Wants("pair") then return end
    local mine, names = Queue.Mine(), {}
    if not GroupUp.Alone(mine) then return end
    for _, one in ipairs(Queue.Alone(mine)) do
        local name = one.name
        local lately = asked[name] and GetTime() - asked[name] < LASTS
        if #names < MOST and not lately and not Fresh(name) and not Refused(name) then
            names[#names + 1] = name
        end
    end
    if not names[1] then return end
    for _, name in ipairs(names) do asked[name] = GetTime() end
    ns.Alerts.Pair(names)
end

-- The card is closed: none of them is asked about again until the next login.
function GroupUp.No(names)
    ns.char.no = ns.char.no or {}
    for _, name in ipairs(names) do
        if not Fresh(name) then ns.char.no[name] = true end
    end
end

------------------------------------------------------------------ yes

-- One is told that he wants to: with how he stands now, by which both reckon who invites. Who shares nothing tells nobody.
local function Tell(name)
    local its = Share.There()[name]
    if not (its and Share.On()) then return end
    local mine, queued = Queue.Mine(), nil
    for _, one in ipairs(mine.queues) do queued = math.max(queued or 0, one.at) end
    sent[name] = { post = Post(), queued = queued }
    Share.Send(its.how, its.to, ("G%s;%d;%s"):format(FORM, sent[name].post and 1 or 0, queued or ""), 2)
end

-- Whether he leads, of the two: who is at the battlemaster; else who is in no queue, as he loses no place there; else who
-- came into it last; else by name. Both reckon it from what each told the other last.
local function Leads(name)
    local me, my, his = Share.Me() or "", sent[name], theirs[name]
    if my.post ~= his.post then return my.post end
    if (my.queued == nil) ~= (his.queued == nil) then return my.queued == nil end
    if my.queued ~= his.queued then return my.queued > his.queued end
    return me < name
end

-- One wants to group up with him: where he does too, they do; else he is asked. In a battleground, or asked into one, that
-- waits; in a group, who leads it is asked as by anyone who wants to join, and who does not suggests the one he has said yes
-- to, once for each yes: whom the game asks about it is not to be asked again and again.
local Meet, Take
local inviter                           -- who has asked him into a group last; the game's question may be there still
local function Bid(name)
    if bid[name] and GetTime() - bid[name] < TWICE then return false end
    bid[name] = GetTime()
    Queue.Invite(name)
    return true
end
local function Once(name)
    if Bid(name) then settled[name] = ns.char.yes[name] end
end
-- Whether he wants alerts for any battleground of his level.
local function Loud(mine)
    for _, key in ipairs(Game.UPS) do
        if not Queue.Quiet(key) and Game.Range(key, mine.level) then return true end
    end
    return false
end
local function Again(name, seconds)
    ns.After(seconds, function() if Wants(name) then Meet(name) end end)
end
local function Later(name)
    ns.After(SECOND, function()
        if Wants(name) and Fresh(name) then Meet(name, true) end
    end)
end
function Meet(name, second)
    local mine = Queue.Mine()
    if In(mine, name) or mine.inside or not Share.There()[name] or Queue.State(name) == "inside" then return end
    for _, one in ipairs(mine.queues) do
        if one.turn then return Again(name, AGAIN) end
    end
    -- Whoever is in a group by now invites from there.
    local _, many = Queue.Plays(name)
    if mine.many > 1 then
        -- To make a raid of a full party is for him to say.
        local full = mine.many >= PARTY and not mine.raid
        if (many or 1) > 1 or Fresh(name) and settled[name] == ns.char.yes[name] then return end
        if Fresh(name) and not full then
            if mine.may or second then return Once(name) end
            return Later(name)
        end
        if Fresh(name) then settled[name] = ns.char.yes[name] end
        if mine.may and Loud(mine) and not Refused(name) then Queue.Asked(name) end
        return
    end
    if not Fresh(name) then
        if Loud(mine) and not Refused(name) then ns.Alerts.Pair({ name }, true) end
        return
    end
    if inviter == name and Ask(StaticPopup_FindVisible, "PARTY_INVITE") then return Take(name) end
    if (many or 1) > 1 then return end
    -- He is not heard where he shares nothing: he invites.
    if not Share.On() then return Bid(name) end
    if not sent[name] then Tell(name) end
    if not sent[name] then return end
    if second or Leads(name) then return Bid(name) end
    Later(name)
end

-- He wants to group up with those: each is told so, and with who wants it too he does. Where one of these leads him, he is
-- in that one's group first, and the rest come after him.
function GroupUp.Say(names)
    local led = false
    ns.char.yes = ns.char.yes or {}
    for _, name in ipairs(names) do
        ns.char.yes[name] = Game.Time()
        Tell(name)
        led = led or Wants(name) and sent[name] ~= nil and not Leads(name)
    end
    for _, name in ipairs(names) do
        if Wants(name) then
            if led and sent[name] and Leads(name) then Later(name) else Meet(name) end
        end
    end
    ns.Soon(Queue.Show)
end

Share.Hear("G", function(name, text)
    local post, queued = text:match("^G" .. FORM .. ";([01]);(%d*)")
    if not post then return end
    theirs[name] = { at = GetTime(), post = post == "1", queued = tonumber(queued) }
    Meet(name)
    Share.Later(true)
end)

-- One shares nothing any more: what he wanted holds no longer.
function GroupUp.Forget(name) theirs[name] = nil end

-- One has come out of a battleground, where nothing reached him: what he was asked meanwhile he is asked again.
function GroupUp.Free(name)
    local at = ns.char.yes and ns.char.yes[name]
    if at and Game.Time() - at < LASTS and Queue.Mine().many == 1 then Tell(name) end
end

-- An invitation of one he has said yes to is taken for him, unless he has turned that off. The game's own question about it
-- goes once they are together: closed before, it would turn the other one down. Where the game does not let an addon take
-- it, it stays for him to answer.
function Take(name)
    if not (ns.Wants("auto:accept") and Fresh(name)) or Queue.Inside() then return end
    ns.After(0, function()
        for _, one in ipairs(Queue.Mine().queues) do
            if one.turn then return end
        end
        if Ask(IsInGroup, HOME) == true or not ns.Attempt("accept", false, AcceptGroup) then return end
        local dialog = Ask(StaticPopup_FindVisible, "PARTY_INVITE")
        if dialog then dialog.inviteAccepted = 1 end
    end)
end
ns.On({ "PARTY_INVITE_REQUEST" }, function(_, name, ...)
    if not ns.char then return end
    local guid = Text((select(7, ...)))
    inviter = guid and Share.Guids()[guid] or Share.Full(name)
    if inviter then Take(inviter) end
end)

------------------------------------------------------------------ together

-- What his group has come together by: the names of the others in it, and what comes next ("leave" his own queue, "here":
-- queue, "go" to a battlemaster, "wait" for who leads, whom; for World PVP "pin", the pin on his map shows where to, or
-- "out", the zone the others are in, which); nil once it is queued.
function GroupUp.Made()
    local mine = made and Queue.Mine()
    if not mine or mine.many == 1 or mine.inside then return nil end
    local names, own = {}, false
    for i = 2, #mine.names do names[i - 1] = mine.names[i].name end
    if ns.WorldFights.Goes(names) then return names, "pin" end
    if outside then
        local on = Share.There()[names[1]]
        return names, "out", on and on.area or W.WORLD
    end
    for _, one in ipairs(mine.queues) do
        if one.together then return nil end
        own = true
    end
    if own then return names, "leave" end
    if mine.leader ~= mine.names[1].name then return names, mine.leader and "wait" or "go", mine.leader end
    return names, Post() and "here" or "go"
end

-- His group has changed: whom he had said yes to and who is in it now needs none any more; who has said so too and is not
-- comes to them.
local function Rest()
    for name in pairs(ns.char.yes or ns.EMPTY) do
        if Fresh(name) and Wants(name) then Meet(name) end
    end
end
local function Changed()
    if not ns.char then return end
    local mine = Queue.Mine()
    if mine.many == 1 then
        made, ins = nil, {}
        return Rest()
    end
    if mine.inside then return end
    local dialog = Ask(StaticPopup_FindVisible, "PARTY_INVITE")
    local new = false
    for i = 2, #mine.names do
        local name = mine.names[i].name
        if Fresh(name) and (Wants(name) or dialog) then
            local fields = Queue.Plays(name)
            new, outside = true, fields ~= nil and fields[1].key == Game.WORLD and not fields[2]
        end
        if ns.char.yes then ns.char.yes[name] = nil end
        theirs[name], sent[name], bid[name], settled[name] = nil, nil, nil, nil
    end
    if ns.char.yes and not next(ns.char.yes) then ns.char.yes = nil end
    Rest()
    if not new then return end
    if dialog then
        dialog.inviteAccepted = 1
        Ask(dialog.Hide, dialog)
    end
    made = GetTime()
    ns.Alerts.Made()
end
ns.On({ "GROUP_ROSTER_UPDATE" }, Changed)

------------------------------------------------------------------ one more

-- Who of his group is in for one more, by name, the others first as they said it; whether he is; how many they are of how
-- many. nil where he is in no group.
function GroupUp.In()
    local mine = Queue.Mine()
    if mine.many == 1 then return nil end
    local names, me = {}, Share.Me() or ""
    for _, one in ipairs(mine.names) do
        local at = ins[one.name]
        if at and GetTime() - at >= ONCE then
            ins[one.name] = nil
        elseif at and one.name ~= me then
            names[#names + 1] = one.name
        end
    end
    table.sort(names, function(a, b)
        if ins[a] ~= ins[b] then return ins[a] < ins[b] end
        return a < b
    end)
    return names, ins[me] ~= nil, #names + (ins[me] and 1 or 0), mine.many
end

-- He is in for one more, and tells his group.
function GroupUp.More()
    local mine = Queue.Mine()
    if mine.many == 1 or not Share.On() then return end
    ins[Share.Me() or ""] = GetTime()
    Share.Send(mine.raid and "RAID" or "PARTY", nil, "M" .. FORM .. ";1", 2)
    ns.Soon(Queue.Show)
end

Share.Hear("M", function(name, text, how)
    if how ~= "GROUP" or not text:find("^M" .. FORM .. ";1") then return end
    local new = ins[name] == nil
    ins[name] = GetTime()
    -- The card after a game shows it itself, where it is in view.
    if new and not ns.ResultCard.Shows() then ns.Alerts.More() end
    Share.Later(true)
end)

------------------------------------------------------------------ when

-- A group with room for him, as he has logged in: who looks for more before who is queued, the larger one first.
local function Greet()
    local mine = Queue.Mine()
    greeting = false
    if not welcome or mine.many > 1 or mine.inside or mine.queues[1] or mine.looking[1] or mine.runs[1] then return end
    local best
    for _, pve in ipairs({ false, true }) do
        for _, group in ipairs((Queue.Groups(pve))) do
            local open = false
            for _, its in ipairs(group.fields) do
                open = open or not Queue.Quiet(its.key) and Queue.Same(its.key, group, mine.level)
                    and (not pve or ns.DungeonGroups.Suits(its.key, mine.level) and ns.DungeonGroups.Wanted(group, mine))
            end
            if open and group.many > 1 and Queue.Way(group, mine) == "ask" then
                local rank = (group.state == "look" and 100 or 0) + group.many
                if not best or rank > best.rank then best = { group = group, rank = rank, pve = pve } end
            end
        end
    end
    if not best then return end
    welcome = nil
    ns.Alerts.Greet(best.group.leader, best.pve)
end

-- Something was heard of the others' queues (Queue.lua): of those he may want to group up with as he comes out of a
-- battleground or is at a battlemaster; and after a login.
function GroupUp.Hears()
    if Out() or Post() then GroupUp.Ask() end
    if welcome and not greeting and GetTime() - welcome < ANSWERS then
        greeting = true
        ns.After(GREETS, Greet)
    end
end

-- What he does in queues has changed (Queue.lua). Who was in for one more is no news once the group is in a queue again, or
-- in a battleground; and out of one he is up for the next. together: the battlegrounds the group was in the queue for as
-- last looked at: one it is still in the queue for as it comes out of another is no new one.
local was, together
function GroupUp.Look(mine)
    local inside = mine.inside ~= nil
    if inside and not was then
        ins, made = {}, nil
    elseif was and not inside then
        out, asked = GetTime(), {}
        for name in pairs(ns.char.yes or ns.EMPTY) do GroupUp.Free(name) end
        for name in pairs(theirs) do
            if Wants(name) then Meet(name) end
        end
        GroupUp.Ask()
    end
    was = inside
    local now, new = {}, false
    for _, one in ipairs(mine.queues) do
        if one.together then now[one.key], new = true, new or not (together and together[one.key]) end
    end
    together = now
    if new then ins, made = {}, nil end
end

-- He talks to a battlemaster: who plays alone too is shown before he takes a place in the queue; and who waits for him to
-- group up is told that he is there.
local function Arrives()
    talked = GetTime()
    if not ns.char then return end
    for name in pairs(ns.char.yes or ns.EMPTY) do
        if Fresh(name) and Queue.Mine().many == 1 then Tell(name) end
    end
    GroupUp.Ask()
    ns.Alerts.Again()
end
ns.On({ "GOSSIP_SHOW" }, function()
    local options = Ask(C_GossipInfo and C_GossipInfo.GetOptions)
    for _, its in ipairs(type(options) == "table" and options or ns.EMPTY) do
        if type(its) == "table" and (Number(its.icon) == BATTLEMASTER or Number(its.overrideIconID) == BATTLEMASTER) then
            talking = true
            return Arrives()
        end
    end
end)
ns.On({ "BATTLEFIELDS_SHOW" }, Arrives)
ns.On({ "GOSSIP_CLOSED" }, function()
    if talking then talking, talked = false, GetTime() end
end)

ns.On({ "PLAYER_ENTERING_WORLD" }, function(_, login, reload)
    if not ns.char then return end
    talking = false
    if login then
        ns.char.yes, ns.char.no, welcome = nil, nil, GetTime()
    elseif not reload then
        talked = nil
    end
end)

-- What it knows, for the tests.
function GroupUp.Parts() return { theirs = theirs, sent = sent, asked = asked, ins = ins, made = made,
    welcome = welcome } end
