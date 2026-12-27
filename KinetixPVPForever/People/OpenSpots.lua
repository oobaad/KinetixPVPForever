local _, ns = ...

-- Room for more in his group: the line in the guild's chat that says so, for those too who do not run this addon, and who
-- asks to join. The line goes out only as he clicks for it, and once a minute at most: what he is up for or in the queue
-- for, with whom of the guild, how many more there is room for, and whom to whisper what to get in. For a while after it
-- such a whisper from somebody of his guild, his communities or his friends is a wish to join; so is what the addon of one
-- tells who has clicked "Ask to join" (Queue.lua). A wish comes on a card (Alerts.lua), where the game does not ask him
-- itself; and it stands on the page Groups until he was invited, is in the group, or long ago.
-- And for all who would get together with somebody: how it stands with him (Reach).

local Queue = ns.Queue
local W, Game, Share = ns.W, ns.Game, ns.Share
local Ask, Text = Game.Ask, Game.Text

local AGAIN = 60                        -- from one such line to the next at the least
local OPEN, LASTS = 900, 600            -- seconds: such a whisper counts after it; a wish stands
local OWN = 2.5                         -- so long the game has to ask on its own whether someone may join
local NAMES = 3                         -- so many of the guild the line names at most
local WORDS = { inv = true, invite = true }
local LONG = 255                        -- so many letters the game takes in one line of the chat

local spoken                            -- when he told the guild last (GetTime)
local open                              -- since when who whispers "inv" asks to join: after that, or a call for help
local wants = {}                        -- who asks to join, by name: since when (GetTime)

------------------------------------------------------------------ how it stands with someone

-- With everyone, for one drawing: { mine (Queue.Mine), there (those online: Share.There), groups and playing (Queue.Groups),
-- Stands(name) }. How it stands with one: "own", in the player's group; "inside" a battleground, and which; "there", online,
-- and the group he is of, he alone where he is of none; "away", as the game tells; "stranger", of whom it tells nothing, and
-- the same.
function Queue.Reach()
    local its = { mine = Queue.Mine(), there = Share.There() }
    local own, inside, of, ties = {}, {}, {}, nil
    for _, one in ipairs(its.mine.names) do own[one.name] = true end
    -- In the half for dungeons and raids what they are up for there.
    local groups, playing = Queue.Groups(ns.Pve())
    its.groups, its.playing = groups, playing
    if ns.Pve() then
        for name, on in pairs(its.there) do inside[name] = Queue.Field(name, on) end
    end
    for _, group in ipairs(groups) do
        for _, name in ipairs(group.names) do of[name] = group end
    end
    for _, field in ipairs(playing) do
        for _, name in ipairs(field.names) do inside[name] = field.key end
    end
    function its.Stands(name)
        if own[name] then return "own" end
        if inside[name] then return "inside", inside[name] end
        local on = its.there[name]
        if not (of[name] or on) then
            ties = ties or Share.Ties()
            if ties[name] then return "away" end
        end
        return on and "there" or "stranger", of[name]
            or { leader = name, names = { name }, many = 1, state = "online", fields = {}, level = on and on.level }
    end
    return its
end

------------------------------------------------------------------ the line

-- What he is up for: the battlegrounds he is in the queue for, or those he says; and whether it is the queue. pve, here and
-- in all of these: the dungeons and raids instead.
local function For(mine, pve)
    local waits = not pve and mine.queues[1] ~= nil
    return pve and mine.runs or waits and mine.queues or mine.looking, waits
end

function Queue.CanSay(pve)
    if Ask(IsInGuild) ~= true or spoken and GetTime() - spoken < AGAIN then return false end
    local mine = Queue.Mine()
    local fields = For(mine, pve)
    return not mine.inside and fields[1] ~= nil and mine.many < Queue.Room(fields)
end

-- With whom, by the names of the others and how many they all are with him: up to three of the guild by their first names,
-- whoever else there is by their number.
function Queue.With(others, many)
    local mates = {}
    for _, name in ipairs(others) do
        local met = ns.KnownPlayers.Of(name)
        if #mates < NAMES and Share.Tie(name) == "guild" and not (met and met.out) then mates[#mates + 1] = name end
    end
    local names, more = ns.GroupText.Firsts(mates), many - 1 - #mates
    if not names[1] then return W.TELL_US:format(many) end
    if more > 0 then names[#names + 1] = W.MORE_OF:format(more) end
    return W.TELL_WITH:format(Queue.And(names))
end
-- "Grimtusk", "Grimtusk and Zulgar", "Grimtusk, Zulgar and Mortis".
function Queue.And(names)
    local last = names[#names]
    return names[2] and W.AND:format(table.concat(names, ", ", 1, #names - 1), last) or last
end

-- Of dungeons and raids it says besides what he plays, or whom his group still needs, that in place of how many there is
-- room for; so many of them that the line gets too long go by their short names, and the last ones by their number.
local function Line(mine, names, others, pve, fields, waits)
    local words = W.TELL_GUILD[waits and "queue" or "look"]:format(names)
    if mine.many == 1 then
        local plays = pve and ns.Roles.Words(mine.roles, W.ROLES, W.OR) or ""
        return words .. (plays ~= "" and W.TELL_AS:format(plays) or "") .. W.TELL_ALONE
    end
    local holds = Queue.Holds(fields)
    local room = holds and holds > mine.many and W.TELL_ROOM:format(holds - mine.many) or ""
    local needs = pve and ns.Roles.Words(ns.Roles.Needed(mine.roles), W.A_ROLE, W.AND) or ""
    if needs ~= "" then room = W.TELL_NEEDS:format(needs) end
    local whom = mine.may and W.TELL_ME or mine.leader and W.TELL_OTHER:format(mine.leader) or ""
    return words .. (others and Queue.With(others, mine.many) or W.TELL_US:format(mine.many)) .. room .. whom .. "."
end
function Queue.Words(pve)
    local mine = Queue.Mine()
    local fields, waits = For(mine, pve)
    local others, all = {}, Queue.Names(fields)
    for i = 2, #mine.names do others[i - 1] = mine.names[i].name end
    local line = Line(mine, all, others, pve, fields, waits)
    if #line > LONG then line = Line(mine, all, nil, pve, fields, waits) end
    if #line <= LONG then return line end
    local _, brief = Queue.Brief(fields, true)
    for many = #brief, 1, -1 do
        local some = { table.concat(brief, ", ", 1, many) }
        if many < #brief then some[2] = W.MORE_OF:format(#brief - many) end
        line = Line(mine, table.concat(some, ", "), nil, pve, fields, waits)
        if #line <= LONG then break end
    end
    return line
end

function Queue.Open() open = GetTime() end
function Queue.Say(pve)
    if not Queue.CanSay(pve) then return end
    spoken = GetTime()
    Queue.Open()
    ns.GuildChat.Guild(Queue.Words(pve))
    ns.After(AGAIN, function() ns.Soon(Queue.Show) end)
end

------------------------------------------------------------------ who asks

-- One asks to join. Where he did by the game's own way too (not whispered), the game may ask the player itself: no card
-- then.
local asked                             -- about whom it did last: { at (GetTime), name: nil where it does not tell }
ns.On({ "GROUP_INVITE_CONFIRMATION" }, function()
    local invite, _, name, guid = Ask(GetNextPendingInviteConfirmation), nil, nil, nil
    if invite ~= nil then _, name, guid = Ask(GetInviteConfirmationInfo, invite) end
    guid = Text(guid)
    asked = { at = GetTime(), name = guid and Share.Guids()[guid] or Share.Full(name) }
end)
local function Questioned(name)
    if not asked or GetTime() - asked.at >= 2 * OWN then return false end
    return asked.name == nil or asked.name == name or name:find(asked.name .. " ", 1, true) == 1
end
function Queue.Asked(name, whispered)
    local function Come()
        local mine = Queue.Mine()
        for _, its in ipairs(mine.names) do
            if its.name == name then return end
        end
        wants[name] = GetTime()
        if not mine.inside and mine.may and (whispered or not Questioned(name)) then ns.Alerts.Asks(name) end
        ns.Soon(Queue.Show)
    end
    if whispered then Come() else ns.After(OWN, Come) end
end

-- Those who ask now and can be invited, the first who did first. Invited, one does not ask any more.
function Queue.Wants(mine)
    local own, there, list = {}, Share.There(), {}
    for _, one in ipairs(mine.names) do own[one.name] = true end
    for name, at in pairs(wants) do
        if own[name] or GetTime() - at > LASTS then wants[name] = nil elseif there[name] then list[#list + 1] = name end
    end
    if mine.inside or not mine.may then return ns.EMPTY end
    table.sort(list, function(a, b)
        if wants[a] ~= wants[b] then return wants[a] < wants[b] end
        return a < b
    end)
    return list
end
function Queue.Done(name) wants[name] = nil end

ns.On({ "CHAT_MSG_WHISPER" }, function(_, text, name)
    text, name = Text(text), Share.Full(name)
    if not (ns.char and open and text and name) or GetTime() - open > OPEN then return end
    if WORDS[text:lower():match("^%s*(%a+)[%s%p]*$") or ""] and Share.Tie(name) then Queue.Asked(name, true) end
end)
