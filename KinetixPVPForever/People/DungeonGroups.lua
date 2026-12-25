local _, ns = ...

-- Groups for dungeons and raids: what Queue.lua does for the battlegrounds. He says which of them he is up for; that goes
-- with the roles he plays (Roles.lua), or, where he has a group, with those it still needs: as he has said, or for a
-- dungeon by who is in it, as far as the roles of all of them are known. What he is up for is over once his group is full,
-- once it has killed a boss, as he comes into somebody else's, or after two hours. One can be up for these and for a
-- battleground at once.
-- It is told at the end of what he tells of his queues (Queue.lua): "TD;1766282400,797,1603": the roles, since when, and
-- the numbers of the dungeons and raids. Whose group is listed for one in the game's own group finder is up for it too, by
-- the word of one in it (Activity.lua), or of the game, which tells of guildmates and friends.

local DungeonGroups = {}
ns.DungeonGroups = DungeonGroups
local Game, Share, Queue, KnownPlayers = ns.Game, ns.Share, ns.Queue, ns.KnownPlayers
local Dungeons, Roles, Runs = ns.Dungeons, ns.Roles, ns.Runs
local Ask, Text = Game.Ask, Game.Text

local LONG = 7200                       -- so long he is up for one at most, unless he says so again
local DAY, SOON = 86400, 60             -- no one is up for one longer than a day, nor from a moment still to come
local PARTY, RAID = 5, 40               -- as many a party holds, and the largest raid
local DAMAGE = 3                        -- so many do damage in a dungeon
local MANY = 24                         -- no more of them are read from one message

local listed = {}                       -- since when his own group is listed for one in the group finder, by its key

------------------------------------------------------------------ himself

-- The one role of somebody in his group, as the game has him down or by his own word; nil where nothing tells which.
local function Role(name, unit)
    local role = Roles.Of(Text((Ask(UnitGroupRolesAssigned, unit))) or "")
    if role then return role end
    local its = ns.char.people[name] or ns.EMPTY
    local plays = unit == "player" and (Roles.Mine()) or (its.pve or ns.EMPTY).plays
    return plays and #plays == 1 and plays or nil
end

-- Whom his group still needs for a dungeon, by who is in it; "" where the role of one of them is not known.
local function Lacks(mine)
    local fellows, many = KnownPlayers.Fellows()
    local has = { T = 0, H = 0, D = 0 }
    if #fellows + 1 < many then return "" end
    for i = 0, #fellows do
        local role = Role(i == 0 and mine.names[1].name or fellows[i].name, i == 0 and "player" or fellows[i].unit)
        if not role then return "" end
        has[role] = has[role] + 1
    end
    local needs = (has.T == 0 and "T" or "") .. (has.H == 0 and "H" or "")
    return has.D < DAMAGE and many + #needs < PARTY and needs .. "D" or needs
end

-- What he is up for comes into the picture of himself (Queue.Mine): runs, { key, at, listed (his group is in the game's
-- group finder for it) } each, in the order of their list; and roles.
function DungeonGroups.Mine(mine)
    local seeks, now, there = ns.char.seeks, Game.Time(), {}
    if seeks and now - seeks.at >= LONG then seeks, ns.char.seeks = nil, nil end
    for _, id in ipairs(ns.Activity.Mine() or ns.EMPTY) do
        local key = Dungeons.Key(id)
        if Dungeons.Get(key) then there[key] = listed[key] or now end
    end
    listed, mine.runs = there, {}
    if seeks or next(there) then
        for _, its in ipairs(Dungeons.LIST) do
            local key = its.key
            if seeks and seeks[key] or there[key] then
                mine.runs[#mine.runs + 1] = { key = key, at = seeks and seeks[key] and seeks.at or there[key],
                    listed = there[key] ~= nil or nil }
            end
        end
    end
    if mine.many == 1 then
        mine.roles = (Roles.Mine())
    elseif seeks and seeks.needs then
        mine.roles = seeks.needs
    else
        mine.roles = mine.runs[1] and DungeonGroups.Room(mine) == PARTY and Lacks(mine) or ""
    end
end

-- How many his group can be for what he is up for; up for nothing, as many as it holds as it is.
function DungeonGroups.Room(mine) return mine.runs[1] and Queue.Room(mine.runs) or mine.raid and RAID or PARTY end

-- What he tells of it; nil where he is up for none. What the group finder has is told by its own numbers.
function DungeonGroups.Say(mine)
    local seeks, numbers = ns.char.seeks, {}
    for _, its in ipairs(seeks and mine.runs or ns.EMPTY) do
        if seeks[its.key] then numbers[#numbers + 1] = its.key:match("%d+") end
    end
    return numbers[1] and ("%s;%d,%s"):format(mine.roles, seeks.at, table.concat(numbers, ",")) or nil
end

-- Whether he can say that he is up for one: he shares, is in no battleground, of a level for it, and there is room in his
-- group.
function DungeonGroups.Can(key, mine)
    return Share.On("queue") and not mine.inside and Game.Range(key, mine.level) ~= nil and mine.many < Game.ROOMS[key][1]
end

-- He is up for one, or no longer.
function DungeonGroups.Turn(key)
    local mine, seeks = Queue.Mine(), ns.char.seeks or { at = Game.Time() }
    seeks[key], seeks.leader = not seeks[key] or nil, mine.leader
    if seeks[key] then seeks.at = Game.Time() end
    local some = false
    for _, its in ipairs(Dungeons.LIST) do some = some or seeks[its.key] == true end
    ns.char.seeks = some and seeks or nil
end

-- A role is picked: one he plays, or, for his group, one it needs.
function DungeonGroups.Role(role)
    local mine, seeks = Queue.Mine(), ns.char.seeks
    if mine.many == 1 then
        Roles.Turn(role)
    elseif seeks then
        local needs = mine.roles
        seeks.needs = Roles.Sorted(needs:find(role, 1, true) and (needs:gsub(role, "")) or needs .. role)
        seeks.with = mine.many
    end
    Queue.Changed()
end

-- His group has changed: what it is full for is over, and so is all of it where he is in somebody else's by now. One who
-- tanks or heals and has come to it since he said whom it needs is needed no more.
function DungeonGroups.Look(mine)
    local seeks = ns.char.seeks
    if not seeks then return end
    if mine.leader and seeks.leader ~= mine.leader then
        ns.char.seeks = nil
        return
    end
    local some = false
    for _, its in ipairs(Dungeons.LIST) do
        if seeks[its.key] and mine.many >= its.many then seeks[its.key] = nil end
        some = some or seeks[its.key] == true
    end
    if not some then ns.char.seeks = nil end
    if mine.many == 1 then
        seeks.needs, seeks.with = nil, nil
    elseif seeks.needs and mine.many > (seeks.with or 0) then
        for _, one in ipairs((KnownPlayers.Fellows())) do
            local role = Role(one.name, one.unit)
            if role and role ~= "D" then seeks.needs = seeks.needs:gsub(role, "") end
        end
        seeks.with = mine.many
    end
end
Runs.Hear(function(what)
    if what ~= "kill" or not ns.char.seeks or Queue.Mine().many == 1 then return end
    ns.char.seeks = nil
    Queue.Changed()
end)

------------------------------------------------------------------ the others

-- What one tells of it, read: { key, at } each, and the roles; none for no time that can be.
function DungeonGroups.Read(text, roles)
    local at, numbers = text:match("^(%d+),(.*)$")
    local now, runs, seen = Game.Time(), {}, {}
    at = tonumber(at)
    if not at or at <= now - DAY or at >= now + SOON then return runs, nil end
    for number in numbers:gmatch("%d+") do
        local key = Dungeons.Key(tonumber(number))
        if Dungeons.Get(key) and not seen[key] and #runs < MANY then
            seen[key] = true
            runs[#runs + 1] = { key = key, at = math.min(at, now) }
        end
    end
    return runs, Roles.Sorted(roles)
end

-- What one is up for as he has told it, for as long as it lasts, with what his group is listed for: { key, at } each.
local function Held(its)
    local runs, seen, now = {}, {}, Game.Time()
    for _, one in ipairs(its and its.runs or ns.EMPTY) do
        if now - one.at < LONG then
            runs[#runs + 1], seen[one.key] = one, true
        end
    end
    for _, id in ipairs(its and its.aim or ns.EMPTY) do
        local key = Dungeons.Key(id)
        if Dungeons.Get(key) and not seen[key] then
            runs[#runs + 1], seen[key] = { key = key, at = its.aimed or now }, true
        end
    end
    return runs
end
function DungeonGroups.Held(name) return Held(Queue.Heard(name)) end
-- Whether what one has told says that he is up for any.
function DungeonGroups.Up(its) return Held(its)[1] ~= nil end

-- Whether one who is up for none is worth a line all the same: he runs the addon, or was in a run with the player, and has
-- not asked to be forgotten.
local function Mate(name)
    if ns.char.people[name] then return true end
    local its = KnownPlayers.Of(name)
    return its ~= nil and not its.out and ns.Teammates.Pve.With(name) ~= nil
end

local ORDER = { look = 1, online = 2 }

-- The groups for dungeons and raids, as Queue.Groups has those for battlegrounds, each with pve = true: state "look" for
-- who is up for one, with roles: what he plays who is alone, else whom they still need; "online" for the others, by their
-- levels; busy: the battleground its leader is in just now; room: how many it can be, up for none: by the dungeon it is in.
function DungeonGroups.Groups()
    local there, own, busy = Share.There(), {}, {}
    for _, one in ipairs(Queue.Mine().names) do own[one.name] = true end
    local all = Queue.Gather(there, own)
    for _, name in ipairs(Queue.Online(there)) do
        local its, on, runs = Queue.Heard(name), there[name], DungeonGroups.Held(name)
        local field, group = Queue.Field(name, on), nil
        local facts = { leader = its.leader, many = its.many, level = its.level or on.level, aim = its.aim,
            roles = its.roles }
        if runs[1] then
            group = all.Add(name, facts, "look", runs)
        elseif field then
            busy[name] = true
        elseif its.aim or Mate(name) then
            all.Add(name, facts, "online", {})
        end
        if group and group.leader == name then group.busy = field end
    end
    all.Told(busy, true)
    all.Lead()
    for _, group in ipairs(all.list) do
        group.pve = true
        if group.state == "online" then
            local place, room = Dungeons.Named(ns.Activity.Place(group, there)), group.many > PARTY and RAID or PARTY
            for i, its in ipairs(place or ns.EMPTY) do room = math.max(i > 1 and room or 0, its.many) end
            group.room = room
        end
    end
    local function Gear(group) return ((ns.char.people[group.leader] or ns.EMPTY).pve or ns.EMPTY).level or 0 end
    table.sort(all.list, function(a, b)
        if a.state ~= b.state then return ORDER[a.state] < ORDER[b.state] end
        if a.state == "look" and a.fields[1].at ~= b.fields[1].at then return a.fields[1].at < b.fields[1].at end
        if a.state == "online" then
            if (a.level or 0) ~= (b.level or 0) then return (a.level or 0) > (b.level or 0) end
            if Gear(a) ~= Gear(b) then return Gear(a) > Gear(b) end
        end
        return a.leader < b.leader
    end)
    return all.list, ns.EMPTY
end

-- Whether a dungeon or raid is one for his level, neither too high for it nor outgrown.
function DungeonGroups.Suits(key, level) return level == nil or Dungeons.Fits(Dungeons.Get(key), level) end

-- Whether a group is one he can be of use to: he plays one of the roles it needs, as far as both are known. Whom he can
-- invite it is for his own group to need.
function DungeonGroups.Wanted(group, mine)
    local theirs, his = group.roles or "", mine.roles or ""
    if group.many == 1 and mine.many == 1 or theirs == "" or his == "" then return true end
    for _, role in ipairs(Roles.ALL) do
        if theirs:find(role, 1, true) and his:find(role, 1, true) then return true end
    end
    return false
end

-- The keys of those he can pick on the page Groups: the raids, the smallest first, then the dungeons for his level, the
-- highest first.
function DungeonGroups.Keys(level)
    local keys, raids, now = {}, Dungeons.For(level or 1, ns.RunTotals.Seen())
    for _, list in ipairs({ raids, now }) do
        for _, its in ipairs(list) do
            if Game.Range(its.key, level or 1) then keys[#keys + 1] = its.key end
        end
    end
    return keys
end

-- What it knows, for the tests.
function DungeonGroups.Parts() return { listed = listed } end
