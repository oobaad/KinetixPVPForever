local _, ns = ...

-- Who of the guild and among the friends is up for a battleground right now, to get into one together: the groups in a
-- queue, those who look for more, those inside one, and who else is online. Each player who runs this addon tells the others
-- as he enters a queue or a battleground, leaves it, or says what he is up for (Share.lua carries it). Of those who do not
-- run it, the game's own list of guildmates and friends in a queue tells, where it has one, and the zone they stand in.
-- A message: "Q1;level;many;leader;queues;inside;looking", or "A1;..." the same and asking for theirs. many: how many his
-- group is, leader: whose it is. The last three are battlegrounds, each its number and since when, by the game's own time,
-- which is the same for all: "489:1766282400,529:1766282500". Of a group that is up for none who leads it tells how many
-- they are, or, where that one does not run the addon, the others, once a minute at most, so that a raid coming together is
-- no flood of messages; all of it is empty for who is alone and up for none. World PVP, which has no queue, has the number
-- 0 among what he is looking for (older versions leave it out). What the group is listed for in the game's own group finder
-- comes after all that, by the numbers it has there, and since when: "805,837,1766282400" (Activity.lua); the battlegrounds
-- of it are among those he is looking for as well, and count as said. Last are the dungeons and raids one is up for, with
-- the roles that go with them (DungeonGroups.lua).
-- "J1": he asks to join the group of the one who hears it (OpenSpots.lua).

local Queue = {}
ns.Queue = Queue
local W, Game, Share = ns.W, ns.Game, ns.Share
local Ask, Text, Number = Game.Ask, Game.Text, ns.Number

local FORM, NOTHING = "1", ";;;;;;"
local HOME = LE_PARTY_CATEGORY_HOME or 1
local SETTLE = 2                        -- so long a change must stand before it is told
local AGAIN = 60                        -- each one is answered once in so long at most
local ANSWERS = 75                      -- and has done so in so long after he was asked, where he is up for one
local QUIET = 1800                      -- who was up for one less than so long ago is no news again: a game was between
local FRESH = 180                       -- what began longer ago than this is no news either
local LONG = 7200                       -- so long he is up for one at most, unless he says so again
local EARLY = 20                        -- the queues the game tells of so soon after he came began before that
local PRESSED = 30                      -- so long a button tells that it was pressed
local PACE = 60                         -- so often at most one tells how many a group is that he does not lead
local BEGUN = 60                        -- what he is in or up for longer than this he has not just begun
local PARTY = 5                         -- as many a party holds; for one more the game asks whether to make it a raid
local LATE = { 5, 15, 40 }              -- who is not known to be online yet as he is heard is looked for again after these
local DAY, SOON = 86400, 60             -- no one is up for one longer than a day, nor from a moment still to come
local MOST = 0                          -- the largest group that can queue for any battleground
for _, room in pairs(Game.ROOMS) do MOST = math.max(MOST, room[1]) end

local others = {}                       -- what the others told, by name: { level, many, leader, queues, inside, looking,
                                        -- heard: when (GetTime) }
local since = {}                        -- since when he is in a queue or inside, by the battleground's key
local told = NOTHING                    -- what he told last; and the same without how many they are, where he told that of a
local plain, spoke = nil, 0             -- group he does not lead; and when (GetTime)
local bidden = {}                       -- who was asked to forget him, by name, as he does not share with them
local social = { pvp = {}, pve = {} }   -- a group the game tells of in a queue, or as listed for a dungeon or raid, by its
                                        -- number there: { at: since when, old }
local entered = 0                       -- when he came into the world, by login or reload (GetTime)

------------------------------------------------------------------ himself

-- His group: names ({ name, class } each, himself first), many, leader (nil where not known), may: whether he can invite,
-- raid: whether it is one.
-- Whom a battleground puts him together with is not of it. There the game's "raid1" and the like are all those: his own are
-- then the ones he went in with, as long as they are as many: kept with his log, for a reload in there.
local function Party()
    local me, was = Share.Me() or "", ns.char.party
    local fellows, many, inside = ns.KnownPlayers.Fellows()
    local party = { names = { { name = me, class = ns.Character.Class() } }, many = many, leader = me, may = true }
    ns.char.party = nil
    if many == 1 then return party end
    local leads = Ask(UnitIsGroupLeader, "player", HOME) == true
    party.may = leads or Ask(UnitIsGroupAssistant, "player", HOME) == true
    party.leader = leads and me or nil
    if inside then
        if was and was.many == many then
            ns.char.party, party.names = was, was.names
            if was.leader ~= me then party.leader = party.leader or was.leader end
        end
        return party
    end
    ns.char.party = party
    party.raid = Ask(IsInRaid, HOME) == true
    for _, one in ipairs(fellows) do
        party.names[#party.names + 1] = { name = one.name, class = one.class }
        if Ask(UnitIsGroupLeader, one.unit, HOME) == true then party.leader = one.name end
    end
    return party
end

-- Himself now: his group as above; level; queues ({ key, at, average, together (with his group), turn (he is asked to
-- enter) } each), inside (one such, or nil) and looking (the battlegrounds he says he is up for, or is listed for in the
-- game's group finder: { key, at, listed } each); runs: the same of dungeons and raids, and roles: those he plays, or his
-- group still needs (DungeonGroups.lua). aim: all his group is listed for there, by the numbers, and aimed: since when.
function Queue.Mine()
    local mine, now, there = Party(), Game.Time(), {}
    mine.level, mine.queues, mine.looking = Number((Ask(UnitLevel, "player"))), {}, {}
    for _, its in ipairs(Game.Queued()) do
        local key = (its.inside and "in " or "") .. its.key
        there[key] = true
        since[key] = since[key] or now - (its.inside and 0 or its.waited)
        local one = { key = its.key, at = since[key], average = its.average, together = its.together, turn = its.turn }
        if its.inside then mine.inside = one else mine.queues[#mine.queues + 1] = one end
    end
    for key in pairs(since) do
        if not there[key] then since[key] = nil end
    end
    local looking = ns.char.looking
    if looking and now - looking.at >= LONG then looking, ns.char.looking = nil, nil end
    -- What his group is listed for in the game's group finder, too: by the keys of the battlegrounds, dungeons and raids.
    local listed, aim, times, last = {}, ns.Activity.Mine()
    mine.aim, mine.aimed = aim, last
    for _, id in ipairs(aim or ns.EMPTY) do
        local key = ns.Activity.Key(id)
        if key then listed[key] = math.min(listed[key] or times[id], times[id]) end
    end
    for _, key in ipairs(Game.LOOKS) do
        if looking and looking[key] or listed[key] then
            mine.looking[#mine.looking + 1] = { key = key, at = looking and looking[key] and looking.at or listed[key],
                listed = listed[key] ~= nil or nil }
        end
    end
    ns.DungeonGroups.Mine(mine, listed)
    return mine
end

-- Whether he has come into the world just now: some of what the game knows comes a moment later.
function Queue.Early() return GetTime() - entered < EARLY end

-- Whether he is in a battleground now: asked with every picture while an alert is in view.
function Queue.Inside()
    for _, its in ipairs(Game.Queued()) do
        if its.inside then return true end
    end
    return false
end

local function List(list)
    local parts = {}
    for i, its in ipairs(list) do parts[i] = ("%s:%d"):format(its.key:match("%d+") or "0", its.at) end
    return table.concat(parts, ",")
end
-- Whether one is in a queue, inside or up for one, as he told it.
local function Up(its)
    return its and its.queues and (its.inside or its.queues[1] or its.looking[1]) ~= nil or false
end

-- What he tells of it; nothing where he does not share that. How many they are is told by who leads them, and by the others
-- where he is not known to run the addon: then the same without it comes second.
local function State()
    if not Share.On("queue") then return NOTHING end
    local mine = Queue.Mine()
    -- What his group is listed for is no word of his own: each of them would tell anew how many they are.
    local says = (mine.inside or mine.queues[1] or ns.char.looking or ns.char.seeks) ~= nil
    if not says and not mine.aim and (mine.many == 1 or not mine.leader) then return NOTHING end
    local leads = says or mine.leader == mine.names[1].name
    local aim = mine.aim and ("%s,%d"):format(table.concat(mine.aim, ","), mine.aimed) or ""
    -- In a queue or a battleground he looks for none, whatever his group is listed for.
    local looking = not (mine.queues[1] or mine.inside) and mine.looking or ns.EMPTY
    local function Words(many, brief)
        local seeks = ns.DungeonGroups.Say(mine, brief)
        local state = (";%s;%s;%s;%s;%s;%s;%s;%s"):format(mine.level or "", many, mine.leader or "", List(mine.queues),
            List({ mine.inside }), List(looking), aim, seeks or ""):gsub("^(;.-;.-;.-;.-;.-;.-);+$", "%1")
        -- The kind and the form come before it.
        return (brief or #state + 2 <= Share.LONGEST) and state or Words(many, true)
    end
    if leads or ns.char.people[mine.leader] then return Words(leads and mine.many or "") end
    return Words(mine.many), Words("")
end

------------------------------------------------------------------ telling it

-- What shows it all is drawn anew: the window, the alert, the number at the minimap's button.
local function Show()
    ns.Again()
    ns.Alerts.Again()
    ns.ResultCard.Again()
    ns.MinimapButton.Count()
    ns.GroupUp.Hears()
end
Queue.Show = Show

-- How many a group is that somebody else leads is no news in a hurry: a raid that comes together would be a flood of it.
local slow = false
local function Tell()
    local state, bare = State()
    if state == told or not Share.On() then return end
    local left = bare and bare == plain and spoke + PACE - GetTime() or 0
    if left > 0 then
        if slow then return end
        slow = true
        return ns.After(left, function()
            slow = false
            Tell()
        end)
    end
    told, plain, spoke = state, bare, GetTime()
    Share.ToAll("Q" .. FORM .. state)
end

-- Something of his changed. What he was up for has come once he is in a queue or inside one, or in another one's group.
-- Out of a battleground he asks the others anew, for all of it: what they told meanwhile may not have reached him there.
local waiting, played = false, false
local began                             -- what he was in the queue for or up for, by its key, as last looked at; nil till
                                        -- then, after a login or a reload
-- What he has just begun himself, a queue, or what he says he is up for or has himself listed for in the game's group
-- finder: who of the others is up for it already is shown to him at once (Alerts.lua). What he was at as he came into the
-- world is no news, nor a queue he is still in as he comes out of a battleground, nor one the game tells of again, having
-- told of none behind a loading screen.
local function Begins()
    local mine, was = Queue.Mine(), began
    began = {}
    for _, half in ipairs({ { mine.queues, mine.looking }, { mine.runs, pve = true } }) do
        local new = {}
        for _, list in ipairs(half) do
            for _, its in ipairs(list) do
                if was and not was[its.key] and not began[its.key] and Game.Time() - its.at < BEGUN then
                    new[#new + 1] = its.key
                end
                began[its.key] = true
            end
        end
        -- Who plays alone as he does comes first (GroupUp.lua).
        if new[1] then
            ns.GroupUp.Ask(half.pve)
            ns.Alerts.Match(new)
        end
    end
end
-- Whether what he is up for (char.looking, char.seeks) goes on in his group as it is now: not once he is in somebody else's,
-- nor out of it. Where the lead is handed over it does: who leads now was in it before (among).
function Queue.Stays(its, mine)
    if mine.leader and its.leader ~= mine.leader then
        if mine.many == 1 or not (its.among and its.among[mine.leader]) then return false end
        its.leader = mine.leader
    end
    its.among = {}
    for _, one in ipairs(mine.names) do its.among[one.name] = true end
    return true
end
-- Whether he is up for any of what he says still. Up for a week of the Field of Honor one is until he has all it asks for.
local function Any(looking)
    local some = false
    for _, key in ipairs(Game.LOOKS) do
        local week = looking[key] and Game.QuestWeek(key)
        if week and not ns.PvpQuests.At(week) then looking[key] = nil end
        some = some or looking[key] == true
    end
    return some
end
local function Changed()
    if not ns.char then return end
    local mine, looking = Queue.Mine(), ns.char.looking
    if looking and (mine.inside or mine.queues[1] or not Queue.Stays(looking, mine) or not Any(looking)) then
        ns.char.looking = nil
    end
    ns.DungeonGroups.Look(mine)
    ns.Soon(Show)
    if waiting then return end
    waiting = true
    ns.After(SETTLE, function()
        waiting = false
        local was, now = played, Queue.Mine()
        played = now.inside ~= nil
        if was and not played then Share.Anew() else Tell() end
        ns.GroupUp.Look(now)
        Begins()
    end)
end
ns.On({ "UPDATE_BATTLEFIELD_STATUS", "GROUP_ROSTER_UPDATE", "PARTY_LEADER_CHANGED", "PLAYER_LEVEL_UP",
    "LFG_LIST_ACTIVE_ENTRY_UPDATE", "LFG_LIST_ROLE_UPDATE" }, Changed)
Queue.Changed = Changed
-- A quest is done, or has all it asks for: he may be up for that week no more.
ns.On({ "QUEST_TURNED_IN", "QUEST_WATCH_UPDATE" }, function()
    if ns.char and ns.char.looking then ns.After(1, Changed) end
end)

-- In the world: all are told how it stands with him, and asked how it stands with them. Those he does not share with he asks
-- all the same, with a message that says nothing of him, as long as anything here would show it. Who is up for nothing does
-- not answer: of whom nothing was heard since, nothing holds any more. That he left a queue may have been told while the
-- player was in a battleground, and never came.
local function Watches()
    return ns.Wants("page:groups") or ns.Wants("count") or ns.Switches.Many(ns.Switches.Group("pair")) > 0
end
function Queue.Arrive()
    if not ns.char then return end
    told, plain = State()
    -- Who is of both, a friend in a guild he does not share with, hears what is so last.
    local at, long = GetTime(), Watches() and Share.ToAll("A" .. FORM .. NOTHING, true) or 0
    spoke, long = at, long + Share.ToAll("A" .. FORM .. told)
    if not next(others) then return end
    ns.After(long + ANSWERS, function()
        for name, its in pairs(others) do
            if its.heard < at then others[name] = nil end
        end
        Share.Later(true)
    end)
end
-- With whom he shares was turned on or off, or what of him (Share.Turned): who does not see him may have to be asked anew to
-- forget him. ask: the guild has come to it, or his friends, or what asked them was dropped; anew: all are to be told once
-- more, whatever they were told.
function Queue.Turned(ask, anew)
    bidden = {}
    if anew then told, plain = nil, nil end
    if ask then Queue.Arrive() else Changed() end
end
-- The same for one alone, who is new among them.
function Queue.Greet(how, to) Share.Send(how, to, "A" .. FORM .. State()) end

-- Once what he is up for has lasted long enough it is over, and told so.
local function Lasts()
    for _, key in ipairs({ "looking", "seeks" }) do
        local its = ns.char[key]
        if its then ns.After(math.max(0, its.at + LONG - Game.Time()) + 1, Changed) end
    end
end
ns.On({ "PLAYER_ENTERING_WORLD" }, function(_, login, reload)
    if not ns.char then return end
    if login or reload then
        entered = GetTime()
        ns.After(EARLY + 1, Changed)
    end
    if login then ns.char.looking, ns.char.seeks, ns.char.listed = nil, nil, nil end
    if reload then Lasts() end
    for _, last in ipairs({ ns.char.up, ns.char.sought }) do
        for name, at in pairs(last) do
            if Game.Time() - at >= QUIET then last[name] = nil end
        end
    end
    Changed()
end)

-- Whether it is one he can do: of the weeks of the Field of Honor only the one he is at.
local function Suits(key)
    local week = Game.QuestWeek(key)
    return not week or ns.PvpQuests.At(week)
end
-- Whether he can say now that he is up for one: he shares, is in no battleground and in no queue, and of a level for it.
function Queue.CanLook(key, mine)
    if ns.Dungeons.Is(key) then return ns.DungeonGroups.Can(key, mine) end
    return Share.On("queue") and not mine.inside and not mine.queues[1] and Game.Range(key, mine.level) ~= nil and Suits(key)
end
-- Whether he says so now.
function Queue.Looks(key, mine)
    for _, its in ipairs((mine or Queue.Mine())[ns.Dungeons.Is(key) and "runs" or "looking"]) do
        if its.key == key then return true end
    end
    return false
end
-- He says that he is up for a battleground, for World PVP or for the week's quest, or no longer; who is up for it already,
-- at once. A dungeon or raid he can only pick where those stand right under it.
function Queue.Look(key)
    if ns.Dungeons.Is(key) then
        ns.DungeonGroups.Turn(key)
        Lasts()
        return Changed()
    end
    local mine, looking = Queue.Mine(), ns.char.looking or { at = Game.Time() }
    looking[key], looking.leader = not looking[key] or nil, mine.leader
    if looking[key] then looking.at = Game.Time() end
    ns.char.looking = Any(looking) and looking or nil
    Lasts()
    Changed()
    Begins()
end

-- The battlegrounds of a list by name: "Warsong Gulch and Arathi Basin".
function Queue.Names(list)
    local names = {}
    for i, its in ipairs(list) do names[i] = Game.FieldName(its.key) or "" end
    local final = table.remove(names)
    return names[1] and W.AND:format(table.concat(names, ", "), final) or final or ""
end

-- The same where there is little room: one by its name, or in short too (short), several in short: "Warsong, Arathi"; and
-- each of those by itself.
function Queue.Brief(list, short)
    if #list == 1 and not short then return Queue.Names(list), { Queue.Names(list) } end
    local names = {}
    for i, its in ipairs(list) do names[i] = ns.Totals.Short(Game.FieldName(its.key) or "", its.key) end
    return table.concat(names, ", "), names
end

------------------------------------------------------------------ hearing it

-- "489:1766282400,529:1766282500" read; what no battleground is, or no time that can be, is left out, and so is one told
-- twice. 0 is World PVP, 1 to 10 are the weeks of the Field of Honor: before 3.0.0 those are left out.
local function Pairs(text)
    local list, seen, now = {}, {}, Game.Time()
    for number, at in text:gmatch("(%d+):(%d+)") do
        local key = Game.Field("bg:" .. number)
        number, at = tonumber(number), tonumber(at)
        if number <= Game.WEEKS then key = number == 0 and Game.WORLD or "week:" .. number end
        if Game.ROOMS[key] and not seen[key] and at > now - DAY and at < now + SOON then
            seen[key] = true
            list[#list + 1] = { key = key, at = math.min(at, now) }
        end
    end
    return list
end

-- A message read, as it is kept; nil for what is none, false for one who is alone and up for none.
local function Read(text)
    local level, many, leader, queues, inside, looking, aim, roles, runs = text:match("^[AQ]" .. FORM
        .. ";(%d*);(%d*);([^;]*);([%d:,]*);([%d:,]*);([%d:,]*);?([%d,]*);?(%a*);?([%d,]*)")
    if not level then return nil end
    local its = { level = tonumber(level), many = tonumber(many) or 1, queues = Pairs(queues), inside = Pairs(inside)[1],
        looking = Pairs(looking) }
    its.aim, its.aimed = ns.Activity.Read(aim)
    its.runs, its.roles = ns.DungeonGroups.Read(runs, roles)
    if #leader <= 80 and leader:find("^[^|%c%s]+ ?[^|%c%s]*$") then its.leader = Share.Full(leader) end
    if its.level and (its.level < 1 or its.level > 99) then its.level = nil end
    if its.many < 1 or its.many > 40 then its.many = 1 end
    return (Up(its) or its.runs[1] or its.leader or its.aim) and its or false
end

-- What one of the others has just begun calls for an alert, where the player can get together with him, for a battleground
-- he wants alerts for; not again while he, or one of his group, goes on, nor for a while after (char.up). Of what called for
-- none nothing is kept: what he begins next may. The alert is told which battleground called for it. The game may tell of
-- one a moment before he does: who can be asked whether he wants to group up is waited for until then. For dungeons and
-- raids (pve) the same, counted by themselves.
local function Last(pve) return pve and ns.char.sought or ns.char.up end
local function Begun(group)
    local now, last, new = Game.Time(), Last(group.pve), true
    for _, one in ipairs(group.names) do
        if last[one] and now - last[one] < QUIET then new = false end
    end
    local key = new and Queue.Calls(group)
    if new and not key then return end
    local pair = new and ns.Wants("pair") and Queue.Way(group) == "pair"
    if pair and not group.pve and not Queue.Plays(group.leader) then return end
    for _, one in ipairs(group.names) do last[one] = now end
    if not new then return end
    if pair then ns.GroupUp.Ask(group.pve) else ns.Alerts.Put(group.leader, key) end
end
local function News(name, tries, pve)
    local its, last = others[name], Last(pve)
    if not pve and its and its.inside and last[name] then last[name] = Game.Time() end
    if pve and not ns.DungeonGroups.Up(its) or not pve and (not Up(its) or its.inside) then return end
    local group = Queue.Group(name, pve)
    if not group or group.state == "online" then
        local later = others[name] and LATE[tries]
        if later then ns.After(later, function() News(name, tries + 1, pve) end) end
        return
    end
    Begun(group)
end

-- One who asks is told how it stands with him, where there is anything to tell; asked again within the minute, once that is
-- over. One he does not share with is asked to forget him, once: he may not have been there as that was turned off.
local answered, later = {}, {}
local function Answer(name, how, to)
    if not Share.With(name) then
        if not bidden[name] then Share.Send(how, to, Share.FORGET) end
        bidden[name] = true
        return
    end
    if later[name] then return end
    local left = answered[name] and answered[name] + AGAIN - GetTime() or 0
    if left > 0 then
        later[name] = true
        return ns.After(left, function()
            later[name], answered[name] = nil, nil
            Answer(name, how, to)
        end)
    end
    local state = State()
    if state == NOTHING then return end
    answered[name] = GetTime()
    Share.Send(how, to, "Q" .. FORM .. state)
end

-- What one is listed for in the game's group finder: since when, and the battlegrounds among it, which he is up for then.
-- Before 3.0.0 he told neither.
local function Listed(its, was)
    if not its.aimed then
        local same = was and was.aim and table.concat(was.aim, ",") == table.concat(its.aim, ",")
        -- What he hears of right after he has come into the world himself was there before.
        local old = not was and GetTime() - entered < ANSWERS
        its.aimed = same and was.aimed or Game.Time() - (old and FRESH or 0)
    end
    -- He tells one time for all of them, that of the last to come; those that were there before are as old as they were.
    its.since = {}
    for _, id in ipairs(its.aim) do
        local key, there = ns.Activity.Key(id), nil
        its.since[id] = was and was.since and was.since[id] or its.aimed
        for _, one in ipairs(its.looking) do there = there or one.key == key and one or nil end
        if there then
            there.listed = true
        elseif key and not ns.Dungeons.Is(key) then
            its.looking[#its.looking + 1] = { key = key, at = its.since[id], listed = true }
        end
    end
end

local function Heard(name, text, how, to)
    if not ns.char or text:sub(2, 2) ~= FORM then return end
    local kind = text:sub(1, 1)
    if kind == "J" then return Queue.Asked(name) end
    local its, was = Read(text), others[name]
    if its == nil then return end
    -- Before 0.12.1 one who leads told his name without the surname.
    if its and its.leader and name:find(its.leader .. " ", 1, true) == 1 then its.leader = name end
    others[name] = its or { queues = ns.EMPTY, looking = ns.EMPTY }
    others[name].heard = GetTime()
    -- What one says to play who is up for a dungeon by himself holds in a group too, which may be before he tells it again
    -- with the rest (SharePve.lua).
    local pve = its and its.many == 1 and (its.runs[1] or its.roles) and (ns.char.people[name] or ns.EMPTY).pve
    if pve then pve.plays = its.roles or "" end
    if its and its.aim then Listed(its, was) end
    -- Out of a battleground one asks all: that he was in it may not have reached him.
    if (was and was.inside or kind == "A") and not others[name].inside then ns.GroupUp.Free(name) end
    if Up(was) and ns.char.up[name] then ns.char.up[name] = Game.Time() elseif Up(its) then News(name, 1) end
    local seeks = ns.DungeonGroups.Up(its)
    if ns.DungeonGroups.Up(was) and ns.char.sought[name] then
        ns.char.sought[name] = Game.Time()
    elseif seeks then
        News(name, 1, true)
    end
    if kind == "A" then Answer(name, how, to) end
    Share.Later(true)
end
Share.Hear("AQJ", Heard)

-- One who shares nothing any more; and one who has gone, of whom nothing holds any more.
function Queue.Forget(name)
    others[name], ns.char.up[name], ns.char.sought[name] = nil, nil, nil
    ns.GroupUp.Forget(name)
    ns.WorldFights.Forget(name)
    Share.Later(true)
end
function Queue.Gone(name)
    others[name] = nil
    ns.WorldFights.Forget(name)
end

-- What one has told last: as Read has it, with heard: when (GetTime); aim: what his group is listed for, since: since when,
-- by its numbers, aimed: the last of these. Empty of who has told nothing.
function Queue.Heard(name) return others[name] or ns.EMPTY end
-- The battlegrounds one is up for, by what he told: the list, and whether that is "queue" or "look"; nil for none. What he
-- says he is up for he is for so long; what he is listed for as long as he is.
local function Lasting(one) return one.listed or Game.Time() - one.at < LONG end
function Queue.Up(name)
    local its, list = others[name], {}
    if not (its and its.queues) then return nil end
    if its.queues[1] then return its.queues, "queue" end
    for _, one in ipairs(its.looking) do list[#list + 1] = Lasting(one) and one or nil end
    if list[1] then return list, "look" end
    return nil
end

------------------------------------------------------------------ the groups there are

local ORDER = { queue = 1, look = 2, online = 3 }

-- Whether one who is up for nothing is worth a line all the same: he runs the addon, or has queued with the player before,
-- and has not asked to be forgotten.
local function Mate(name)
    if ns.char.people[name] then return true end
    local its = ns.KnownPlayers.Of(name)
    return its ~= nil and not its.out and ns.Teammates.With(name) ~= nil
end

-- Whether one of those online is of his own side, as far as that is known; on: what the game tells of him.
local function Beside(name, on)
    local its = ns.char.people[name]
    if its and its.race then return Share.Alliance(its) == Game.Alliance() end
    return on.alliance == nil or on.alliance == Game.Alliance()
end

-- The same of one by his name; false for one who is not online.
function Queue.Beside(name)
    local on = Share.There()[name]
    return on ~= nil and Beside(name, on)
end

-- What a queue the game tells of is for, in one half: a battleground's key, "queue"; or those its group is listed for in
-- the game's group finder, "look".
local function For(data, pve)
    if type(data) ~= "table" then return ns.EMPTY end
    if data.queueType == "pvp" then
        return { not pve and Game.FieldCalled(Text(data.mapName)) or nil }, "queue"
    end
    if data.queueType ~= "lfglist" then return ns.EMPTY end
    local its, keys, seen = data.lfgListID and Ask(C_LFGList and C_LFGList.GetSearchResultInfo, data.lfgListID), {}, {}
    local ids = not ns.Hidden(its) and type(its) == "table" and its.activityIDs or { data.activityID }
    for _, id in ipairs(not ns.Hidden(ids) and type(ids) == "table" and ids or ns.EMPTY) do
        local key = Number(id) and ns.Activity.Key(math.floor(Number(id)))
        if key and not seen[key] and ns.Dungeons.Is(key) == (pve == true) then keys[#keys + 1], seen[key] = key, true end
    end
    return keys, "look"
end

-- The groups the game itself tells of, guildmates and friends in a queue, or listed in its group finder: { number, names,
-- leader, many, state ("queue" or "look"), fields, old (they were there before he was), roles (whom they need for a dungeon
-- or raid, where the game tells that) } each. Its players are numbers there; whose they are is known of those online. A
-- Battle.net friend may be of the other side, whose groups are none of his.
local function Told(there, pve)
    local found, C, known = {}, C_SocialQueue, social[pve and "pve" or "pvp"]
    if not C or Ask(C.IsSystemSupported) == false then return found end
    local names, seen = {}, {}
    for name, its in pairs(there) do
        if its.guid and Beside(name, its) then names[its.guid] = name end
    end
    local list = Ask(C.GetAllGroups, true, false)
    for _, number in ipairs(type(list) == "table" and list or ns.EMPTY) do
        local group = { number = number, names = {}, many = 0, fields = {} }
        local queues, members = Ask(C.GetGroupQueues, number), Ask(C.GetGroupMembers, number)
        for _, its in ipairs(type(queues) == "table" and queues or ns.EMPTY) do
            local keys, state = For(type(its) == "table" and its.queueData, pve)
            -- In a queue they are past looking for one.
            if keys[1] and state == "queue" and group.state == "look" then group.fields = {} end
            for _, key in ipairs(group.state == "queue" and state == "look" and ns.EMPTY or keys) do
                known[number] = known[number] or { at = Game.Time(), old = Queue.Early() }
                seen[number], group.old, group.state = true, known[number].old, state
                group.fields[#group.fields + 1] = { key = key, at = known[number].at }
                group.roles = pve and (its.needTank == true and "T" or "") .. (its.needHealer == true and "H" or "")
                    .. (its.needDamage == true and "D" or "") or nil
            end
        end
        for _, its in ipairs(type(members) == "table" and members or ns.EMPTY) do
            group.many = group.many + 1
            local name = type(its) == "table" and names[Text(its.guid) or ""]
            if name then group.names[#group.names + 1] = name end
        end
        group.leader = group.names[1]
        if group.fields[1] and group.leader then found[#found + 1] = group end
    end
    for number in pairs(known) do
        if not seen[number] then known[number] = nil end
    end
    return found
end

-- The battlegrounds of two lists, in their order, each since when the first of them is up for it; or the dungeons and raids.
local function Together(one, other)
    local at, list = {}, {}
    for _, fields in ipairs({ one, other }) do
        for _, its in ipairs(fields) do at[its.key] = math.min(at[its.key] or its.at, its.at) end
    end
    local function Take(key)
        if at[key] then list[#list + 1] = { key = key, at = at[key] } end
    end
    for _, key in ipairs(Game.LOOKS) do Take(key) end
    for _, its in ipairs(ns.Dungeons.LIST) do Take(its.key) end
    return list
end

-- Groups as they come together out of what each of those online tells: list, by (the same by the name of each in one), and
-- Add(name, its, state, fields), which takes one more: its: what he told of his group, { leader, many, level, aim, roles }.
-- Then Told(busy, pve): those the game tells of come to them, but for the ones of somebody who has told it himself or is
-- busy; and Lead(): a group goes by one of it who is online. there: those online; own: the player's own group, who are in
-- none of these.
function Queue.Gather(there, own)
    local its_ = { list = {}, by = {} }
    local list, by = its_.list, its_.by
    function its_.Add(name, its, state, fields)
        local leader = its.leader or name
        if own[name] or own[leader] then return end
        local group = by[leader] or by[name]
        -- Who leads tells it for all of them. Where he says nothing, all that the others look for counts.
        local led = name == leader and state ~= "online"
        if not group then
            group = { leader = leader, names = { leader }, many = 1, state = state, fields = fields, led = led }
            list[#list + 1], by[leader] = group, group
        elseif led or ORDER[state] < ORDER[group.state] then
            group.state, group.fields, group.led, group.roles = state, fields, led, nil
        elseif state == "look" and group.state == "look" and not group.led then
            group.fields = Together(group.fields, fields)
        end
        if name ~= group.leader and by[name] ~= group then group.names[#group.names + 1] = name end
        by[name], group.aim = group, group.aim or its.aim
        group.roles = group.roles or state == group.state and its.roles or nil
        group.many = math.max(group.many, its.many or 1, #group.names)
        group.level = name == leader and its.level or group.level or its.level
        return group
    end
    function its_.Told(busy, pve)
        for _, its in ipairs(Told(there, pve)) do
            local known = false
            for _, name in ipairs(its.names) do
                known = known or own[name] or busy[name] or by[name] and by[name].state ~= "online"
            end
            if not known then
                for _, name in ipairs(its.names) do
                    local group = by[name]
                    for i = #list, 1, -1 do
                        if list[i] == group then table.remove(list, i) end
                    end
                    by[name] = nil
                end
                for _, name in ipairs(its.names) do
                    its_.Add(name, { leader = its.leader, many = its.many, level = there[name].level, roles = its.roles },
                        its.state, its.fields)
                end
                if by[its.leader] then by[its.leader].old = its.old end
            end
        end
    end
    function its_.Lead()
        for _, group in ipairs(list) do
            for i, name in ipairs(group.names) do
                if there[name] then
                    table.insert(group.names, 1, table.remove(group.names, i))
                    group.leader = name
                    break
                end
            end
        end
    end
    return its_
end

-- The battleground one is inside, by his own word; or by the zone the game tells he stands in, where he has told nothing
-- since. nil: none.
function Queue.Field(name, on)
    local its = others[name] or ns.EMPTY
    return its.inside and its.inside.key or (its.heard or -1) < on.at and Game.FieldCalled(on.area) or nil
end

-- The names of those online who are of his own side, in their order.
function Queue.Online(there)
    local names = {}
    for name, on in pairs(there) do names[#names + 1] = Beside(name, on) and name or nil end
    table.sort(names)
    return names
end

-- All of them but his own: { leader, names (of those in it who are known, the leader first), many, level, state: "queue",
-- "look" for those who look for more, "online" for one who is up for none, by himself or in a group, and runs the addon or
-- has queued with the player before; fields: the battlegrounds it is about, { key, at } each; old: they were at it before
-- he came } each. A group whose leader is not of the guild, nor a friend online, goes by the one of it who is. Those in the
-- queue first, the longest there before the others. aim: what it is listed for in the game's group finder, where one of
-- them told that. And those inside a battleground, together for each one: { key, names,
-- at: since when the first of them is, where known }. pve: those for dungeons and raids instead (DungeonGroups.lua).
function Queue.Groups(pve)
    if pve then return ns.DungeonGroups.Groups() end
    local there, own, inside, busy = Share.There(), {}, {}, {}
    for _, its in ipairs(Queue.Mine().names) do own[its.name] = true end
    local all = Queue.Gather(there, own)
    local list, Add = all.list, all.Add

    local function In(name, key, at)
        if own[name] then return end
        inside[key] = inside[key] or { key = key, names = {} }
        local its = inside[key]
        its.names[#its.names + 1], busy[name] = name, true
        its.at = at and math.min(at, its.at or at) or its.at
    end

    for _, name in ipairs(Queue.Online(there)) do
        local its, on = others[name] or ns.EMPTY, there[name]
        local field, up, state = Queue.Field(name, on), Queue.Up(name)
        local facts = { leader = its.leader, many = its.many, level = its.level or on.level, aim = its.aim }
        if field then
            In(name, field, its.inside and its.inside.at)
        elseif up then
            Add(name, facts, state, up)
        elseif its.aim or ns.DungeonGroups.Up(its) or Mate(name) then
            Add(name, facts, "online", {})
        end
    end
    all.Told(busy)
    all.Lead()

    local function At(group) return group.fields[1] and group.fields[1].at or math.huge end
    local function Rank(group) return ns.KnownPlayers.Facts(group.leader, there).rank or 0 end
    table.sort(list, function(a, b)
        if a.state ~= b.state then return ORDER[a.state] < ORDER[b.state] end
        if a.state ~= "online" and At(a) ~= At(b) then return At(a) < At(b) end
        if a.state == "online" and Rank(a) ~= Rank(b) then return Rank(a) > Rank(b) end
        return a.leader < b.leader
    end)
    local playing = {}
    for _, key in ipairs(Game.FIELDS) do playing[#playing + 1] = inside[key] end
    return list, playing
end

-- The group one is of; nil for none. pve: of those for dungeons and raids.
function Queue.Group(name, pve)
    for _, group in ipairs((Queue.Groups(pve))) do
        for _, its in ipairs(group.names) do
            if its == name then return group end
        end
    end
end

-- How it stands with one by his own word: "inside" a battleground, in the "queue", up for one ("look"); nil for none of it.
-- What it is for, nil where he is up for nothing; and how many his group is, nil where he has told nothing.
function Queue.State(name)
    local its = others[name]
    if not Up(its) then return nil end
    return its.inside and "inside" or its.queues[1] and "queue" or "look"
end
function Queue.Plays(name)
    local its = others[name]
    if not its then return nil end
    local fields = Up(its) and (its.inside and { its.inside } or its.queues[1] and its.queues or its.looking) or nil
    local grouped = its.leader ~= nil and its.leader ~= name
    return fields, math.max(its.many or 1, grouped and 2 or 1)
end

-- Those online who play alone as he does, in a queue, up for a battleground or inside one, and can be asked whether they
-- want to group up (GroupUp.lua): { name, fields: those of his level he wants alerts for } each, those inside one last, the
-- longest at it first.
function Queue.Alone(mine)
    local list = {}
    for name, on in pairs(Share.There()) do
        local fields, many = Queue.Plays(name)
        if fields and many == 1 and ns.GroupUp.Runs(name) and Beside(name, on) then
            local its, some = { level = others[name].level or on.level }, {}
            for _, one in ipairs(fields) do
                if not Queue.Quiet(one.key) and Lasting(one) and Queue.Same(one.key, its, mine.level)
                    and Suits(one.key) then
                    some[#some + 1] = one
                end
            end
            if some[1] then list[#list + 1] = { name = name, fields = some, inside = others[name].inside ~= nil } end
        end
    end
    table.sort(list, function(a, b)
        if a.inside ~= b.inside then return b.inside end
        if a.fields[1].at ~= b.fields[1].at then return a.fields[1].at < b.fields[1].at end
        return a.name < b.name
    end)
    return list
end

------------------------------------------------------------------ getting together

-- The most that can queue together for any battleground of a list; for any there is, where that is empty.
function Queue.Room(fields)
    local most = 0
    for _, its in ipairs(fields) do most = math.max(most, Game.ROOMS[its.key][1]) end
    return most > 0 and most or MOST
end
-- The same as it is told: by the battlegrounds among them; nil for what is out in the world alone, where no such number
-- means anything, and for dungeons and raids that take not as many each.
function Queue.Holds(fields)
    local some, room = {}, nil
    for _, its in ipairs(fields) do
        if not Game.ROOMS[its.key].open then some[#some + 1] = its end
        if ns.Dungeons.Is(its.key) then
            if room and room ~= Game.ROOMS[its.key][1] then return nil end
            room = Game.ROOMS[its.key][1]
        end
    end
    return some[1] and Queue.Room(some) or nil
end

-- Whether he wants no alerts for one: each battleground and World PVP have a switch of their own, the dungeons have one
-- together, and so have the raids, and the weeks of the Field of Honor.
function Queue.Quiet(key)
    local its = ns.Dungeons.Get(key)
    return ns.db.quiet[its and (its.raid and "raid" or "dungeon") or Game.QuestWeek(key) and "week" or key] == true
end

-- Whether his level is of the same range as theirs for one battleground; and for any of those it is about, or any there is.
local function Same(key, group, level)
    if not (level and group.level) then return true end
    local range = Game.Range(key, level)
    return range ~= nil and range == Game.Range(key, group.level)
end
Queue.Same = Same
local function Fits(group, level)
    if group.pve and not group.fields[1] then return true end
    for _, its in ipairs(group.fields[1] and group.fields or Game.UPS) do
        if Same(type(its) == "table" and its.key or its, group, level) then return true end
    end
    return false
end

-- How he gets together with a group: "invite", "suggest" (to who leads his own), "ask", to join it, or "pair": both play
-- alone, and are asked (GroupUp.lua). nil, and why, where he can not: "inside" a battleground himself, "range" of their
-- levels, "full" (or "own": his own group is), or both of them are in groups ("both"). Which of these it is goes by the
-- game's own rule: whoever is in a queue stays where he is, and the other one joins. For a dungeon or raid (group.pve) there
-- is no queue: who is up for the same by himself is asked, whoever else invited; "low": one of them is too low for it,
-- "busy": they are in a battleground.
function Queue.Way(group, mine)
    mine = mine or Queue.Mine()
    if mine.inside then return nil, "inside" end
    if group.busy then return nil, "busy" end
    if not Fits(group, mine.level) then return nil, group.pve and "low" or "range" end
    if group.many >= (group.room or Queue.Room(group.fields)) then return nil, "full" end
    if mine.many > 1 then
        if group.many > 1 then return nil, "both" end
        local own = group.pve and ns.DungeonGroups.Room(mine) or Queue.Room(mine.queues[1] and mine.queues or mine.looking)
        if mine.many >= math.min(own, Queue.Room(group.fields)) then return nil, "own" end
        -- Only who leads a full party can make it a raid.
        if not mine.may and not mine.raid and mine.many >= PARTY then return nil, "own" end
        return mine.may and "invite" or "suggest"
    end
    if group.many > 1 then return "ask" end
    if (group.state == "queue" or group.state == "look") and ns.GroupUp.Alone(mine, group.pve)
        and ns.GroupUp.Runs(group.leader, group.pve)
        and (not group.pve or ns.DungeonGroups.Both(group.leader, mine)[1]) then
        return "pair"
    end
    if group.pve then return "invite" end
    if mine.queues[1] then return "invite" end
    return group.state == "queue" and "ask" or "invite"
end

-- Whether a group is worth an alert: they have just begun, he can get together with them, now or once he is out of the
-- battleground he plays in, and one of those it is about is of his level and one he wants alerts for. Which one that is, the
-- first; nil for none. key: of that battleground alone. long: how long ago they may have begun, where not FRESH. Of a
-- dungeon or raid besides: that it is one for his level still, or one he is up for himself, and that he plays what they
-- need; of a week of the Field of Honor that he is at the same one.
function Queue.Calls(group, key, long)
    local mine, now = Queue.Mine(), Game.Time()
    local _, why = Queue.Way(group, mine)
    if group.old or why and why ~= "inside" or group.pve and not ns.DungeonGroups.Wanted(group, mine) then return nil end
    for _, its in ipairs(group.pve and ns.DungeonGroups.Suiting(group, mine) or group.fields) do
        if (key == nil or its.key == key) and now - its.at < (long or FRESH)
            and not Queue.Quiet(its.key) and Same(its.key, group, mine.level) and Suits(its.key) then
            return its.key
        end
    end
    return nil
end

-- All the groups up for one battleground, or in its queue, that he can get together with, of his level for it: in their
-- order (Queue.Groups); those he has just asked or invited too. Not who plays alone as he does: that is another question,
-- where he wants to be asked it.
function Queue.For(key, mine)
    mine = mine or Queue.Mine()
    local list = {}
    for _, group in ipairs((Queue.Groups(ns.Dungeons.Is(key)))) do
        local of, way = false, Queue.Way(group, mine)
        for _, its in ipairs(group.fields) do of = of or its.key == key end
        if of and group.state ~= "online" and (way ~= "pair" or not ns.Wants("pair")) and Same(key, group, mine.level)
            and (way or Queue.Pressed(group.leader)) then
            list[#list + 1] = group
        end
    end
    return list
end

-- One invited, or suggested to who leads.
function Queue.Invite(name)
    Queue.Done(name)
    local its = Share.There()[name]
    if its and its.id then return Ask(C_BattleNet and C_BattleNet.InviteFriend, its.id) end
    Ask(C_PartyInfo and C_PartyInfo.InviteUnit, name)
end

-- It is done; invite: he is invited, though he could be asked whether he wants to group up. Who leads the group hears of it
-- from the addon too: the game may not ask him on its own.
local pressed = {}
function Queue.Act(group, invite)
    local way, name = Queue.Way(group), group.leader
    if way == "pair" and invite then way = "invite" end
    if not way or Queue.Pressed(name) then return end
    Queue.Ask(name, way, group.pve)
end
-- The same with one who is asked for himself, not for a group he is up with. pve: for a dungeon or raid.
function Queue.Ask(name, way, pve)
    if not name or Queue.Pressed(name) then return end
    pressed[name] = { way = way, at = GetTime() }
    if way == "pair" then
        ns.GroupUp.Say({ name }, pve)
    elseif way == "ask" then
        local its = Share.There()[name]
        if its and its.id then
            Ask(BNRequestInviteFriend, its.id)
        else
            Ask(C_PartyInfo and C_PartyInfo.RequestInviteFromUnit, name)
        end
        if its and ns.char.people[name] then Share.Send(its.how, its.to, "J" .. FORM, 2) end
    else
        Queue.Invite(name)
    end
    ns.After(PRESSED, function() ns.Soon(Show) end)
    ns.Soon(Show)
end
-- What was pressed for one a moment ago ("invite", "suggest", "ask", "pair"); nil for nothing.
function Queue.Pressed(name)
    if ns.GroupUp.Said(name) then return "pair" end
    local its = pressed[name]
    return its and GetTime() - its.at < PRESSED and its.way or nil
end

-- Those he can invite, each by himself, who look for more for a battleground he is up for or in the queue for, or for
-- those of a list ({ key } each); and how many of them at once: as many as his group has room for, those counted who were
-- invited a moment ago. A full party has room for one, as the game then asks whether to make it a raid.
function Queue.Others(list, mine, fields)
    local own, some, open = {}, {}, 0
    fields = fields or mine.queues[1] and mine.queues or mine.looking
    for _, its in ipairs(fields) do own[its.key] = true end
    for _, group in ipairs(list) do
        local same = false
        for _, its in ipairs(group.fields) do same = same or own[its.key] and Same(its.key, group, mine.level) end
        local way = same and group.state == "look" and Queue.Way(group, mine)
        if way == "invite" or way == "pair" then
            if Queue.Pressed(group.leader) then open = open + 1 else some[#some + 1] = group end
        end
    end
    local room = Queue.Room(fields)
    if not mine.raid then room = math.min(room, math.max(PARTY, mine.many + 1)) end
    return some, math.max(0, room - mine.many - open)
end
function Queue.InviteAll(pve)
    local mine = Queue.Mine()
    local some, room = Queue.Others(Queue.Groups(pve), mine, pve and mine.runs or nil)
    for i = 1, math.min(room, #some) do Queue.Act(some[i], true) end
end

-- The groups there are now that he could get together with: for battlegrounds, for dungeons and raids (pve true), or both
-- (nil), one after the other; and how many.
function Queue.Near(pve)
    local list, mine = {}, ns.char and Queue.Mine()
    for _, half in ipairs(mine and { false, true } or ns.EMPTY) do
        for _, group in ipairs(pve ~= not half and (Queue.Groups(half)) or ns.EMPTY) do
            if group.state ~= "online" and Queue.Way(group, mine) then list[#list + 1] = group end
        end
    end
    return list
end
function Queue.Count(pve) return #Queue.Near(pve) end

-- What the game tells of itself: who is in a queue, and where the others stand.
ns.On({ "SOCIAL_QUEUE_UPDATE" }, function()
    if not ns.char then return end
    for _, half in ipairs({ false, true }) do
        for _, group in ipairs((Queue.Groups(half))) do
            -- Of who tells it himself his own message is the word: it may come later than the game's.
            local tells = others[group.leader] and ns.char.people[group.leader]
            if group.state ~= "online" and not tells then Begun(group) end
        end
    end
    Share.Later(true)
end)
