local _, ns = ...

-- His runs through dungeons and raids, as they happen: which it was, from when to when, every boss killed and how often one
-- was not, his deaths, who was in it, what he got of rare worth, and what reputation and experience it gave. One begins as
-- he goes in, and goes on when he comes back to the same one: from the graveyard, or after a while outside. Every copy the
-- game makes of a dungeon has a number of its own, which stands in the names it has for the creatures there: another number
-- is another run. Where it does not tell that, one is over after half an hour outside, and as a boss is fought again that
-- was dead already.
-- They have a list of their own, ns.char.runs, as older versions could not read them in the history:
--   map, name  the dungeon or raid by the game's number for its map (Dungeons.lua), and what the game calls it where it is
--            none of those
--   day, at, till   the day it counts for, when it began, when he was in it last; level: his as it began
--   inside   the seconds he was in it; pause: those of its time he was away for longer; copy: the game's number for it
--   many     how many they were at the most, with: who they were, by their places in the list of those he has met (Met.lua);
--            guild: true where they were a group of his guild
--   role, roles   what he was there, "TANK", "HEALER" or "DAMAGER", and the same of the others by those places, where the
--            game told
--   kills    the bosses killed, { the game's number for the fight, how many seconds after the beginning } each; tries: the
--            fights with one that were lost, { number, seconds, the share of its health that was left, where told } each
--   deaths, xp   how often he died, and the experience he got
--   loot     what he got of rare worth or better, by the items' numbers
--   rep      what others think of him more for it, by the numbers of their factions
-- ns.char.run is the one that may go on: { n, its number in the list, since: when he went in, nil while he is outside, back:
-- what it was as he left it, where he has come back, was: the number of one left longer ago, which this may turn out to be,
-- over: true where the game said that it was reset, told: how many bosses had died as the card after it came last (Card.lua)
-- }.

local Runs = {}
ns.Runs = Runs
local Game, Dungeons, Met = ns.Game, ns.Dungeons, ns.Met
local Ask, Text, Number, Hidden = Game.Ask, Game.Text, ns.Number, ns.Hidden

local INSIDE = { party = true, raid = true }        -- what the game calls the two
local BACK = 1800                                   -- so long outside and it may still be the same one
local SAME = 21600                                  -- and so long where the copy's number says that it is
local PAUSE = 600                                   -- outside for longer than this is no part of the time it took
local GLIMPSE = 300                                 -- shorter ones in which nothing happened are none
local BRIEF = 5                                     -- a fight over so soon was no try
local RARE = 3                                      -- what it takes to be written down: rare, epic, legendary
local LOOK, LATER = 1, 3                            -- seconds until reputation is looked at, as it comes in several parts;
                                                    -- and until it is looked at once more where he is
-- Those whose reputation a run may raise, by the game's numbers: the cities, the goblins' towns, and all the rest there is.
local FACTIONS = { 76, 530, 81, 68, 72, 47, 54, 69, 21, 369, 470, 577, 529, 59, 576, 749, 270, 609, 910, 809, 909, 349,
    70, 87, 92, 93, 471, 2641, 2719, 2740, 2747, 2758, 2765, 2778, 2779, 2782, 2787, 2819, 2826, 2827 }

local stands                            -- how each of those thought of him as it was last looked at
local xp                                -- his experience then: { level, have, of }
local fights = {}                       -- since when each fight goes on, by its number (GetTime)
local copied                            -- the copy's number is known since he came in, or there is no asking for it

local function Now() return Game.Time() end

------------------------------------------------------------------ who hears of it

-- fn(what, run, id) for what others do about it: "in", "kill" and "try" (id: the fight), "out" as he leaves one.
local ears = {}
function Runs.Hear(fn) ears[#ears + 1] = fn end
local function Tell(what, run, id)
    for i = 1, #ears do ears[i](what, run, id) end
    ns.Changed()
end

------------------------------------------------------------------ where he is

-- The dungeon or raid he is in: its map, what the game calls it, and how many may go in; nil elsewhere.
function Runs.Where()
    local _, name, kind, _, _, many, _, _, map = pcall(GetInstanceInfo)
    if Hidden(kind) or not INSIDE[kind] then return nil end
    return Number(map), Text(name), Number(many)
end

-- The run he is in now, and its number in the list; nil outside. The one that may go on, whether he is in it or not.
function Runs.Open()
    local open = ns.char.run
    return open and ns.char.runs[open.n], open and open.n
end
function Runs.Now()
    local open = ns.char and ns.char.run
    if not (open and open.since) then return nil end
    return ns.char.runs[open.n], open.n
end

-- How long it has gone on by now, or did.
local function Spent(run, at) return math.max(0, (at or Now()) - run.at - (run.pause or 0)) end
Runs.Spent = Spent

-- Whether anything happened in one.
local function Something(run)
    return run.kills ~= nil or run.tries ~= nil or run.deaths ~= nil or run.loot ~= nil or (run.inside or 0) >= GLIMPSE
end

------------------------------------------------------------------ what it brings

-- How each faction thinks of him, by the game's count.
local function Standings()
    local list = {}
    for _, id in ipairs(FACTIONS) do
        local info = Ask(C_Reputation and C_Reputation.GetFactionDataByID, id)
        list[id] = type(info) == "table" and Number(info.currentStanding) or nil
    end
    return list
end
local function Experience()
    return { level = Number((Ask(UnitLevel, "player"))) or 0, have = Number((Ask(UnitXP, "player"))) or 0,
        of = Number((Ask(UnitXPMax, "player"))) or 0 }
end
-- From now on what comes is the run's.
local function Anew() stands, xp = Standings(), Experience() end

local looks = false
local function Reputation()
    local run = Runs.Now()
    if not run or looks then return end
    looks = true
    ns.After(LOOK, function()
        looks = false
        local now, its = Standings(), Runs.Now()
        if its and stands then
            for id, figure in pairs(now) do
                local more = stands[id] and figure - stands[id] or 0
                if more > 0 then
                    its.rep = its.rep or {}
                    its.rep[id] = (its.rep[id] or 0) + more
                end
            end
        end
        stands = now
        if its then ns.Changed() end
    end)
end
local function Learn()
    local run, now = Runs.Now(), Experience()
    if run and xp then
        local more = now.level == xp.level and now.have - xp.have or now.level > xp.level and xp.of - xp.have + now.have or 0
        if more > 0 then run.xp = (run.xp or 0) + more end
    end
    xp = now
end

-- Who is in it with him, and what each of them is there. Whoever was in it once stays in it.
local ROLES = { TANK = true, HEALER = true, DAMAGER = true }
local function Role(unit)
    local role = Text((Ask(UnitGroupRolesAssigned, unit)))
    return ROLES[role] and role or nil
end
local function Fellows(run)
    local fellows, count = Met.Fellows()
    run.many = math.max(run.many or 1, count)
    run.role = Role("player") or run.role
    local there = {}
    for _, n in ipairs(run.with or ns.EMPTY) do there[n] = true end
    for _, one in ipairs(fellows) do
        local n = Met.Keep(one.name, one.guid, one, true)
        if not there[n] then
            run.with, there[n] = run.with or {}, true
            run.with[#run.with + 1] = n
        end
        local role = Role(one.unit)
        if role then
            run.roles = run.roles or {}
            run.roles[n] = role
        end
    end
    run.guild = Met.IsGuild(run.with)
end

------------------------------------------------------------------ in and out

local function Close(open, run)
    if open.since then
        run.inside, run.till = (run.inside or 0) + math.max(0, Now() - open.since), Now()
        open.since = nil
    end
end
-- Out of it, or somewhere else: it may go on later. One in which nothing happened is taken out again.
local function Leave()
    local open, run = ns.char.run, Runs.Now()
    if not run then return end
    Learn()
    Close(open, run)
    if not Something(run) and open.n == #ns.char.runs then
        table.remove(ns.char.runs)
        ns.char.run = nil
        return ns.Changed()
    end
    Tell("out", run)
end

local function Begin(map, name, at, was)
    local runs = ns.char.runs
    local run = { map = map, name = not Dungeons.Of(map) and name or nil, day = Game.DayOf(at), at = at,
        level = Number((Ask(UnitLevel, "player"))) }
    runs[#runs + 1] = run
    ns.char.run = { n = #runs, since = at, was = was }
    Anew()
    Fellows(run)
    Tell("in", run)
    return run
end

-- He has come back, and what he does since belongs to another run than the one it was taken for: that one ended as he left
-- it.
local function Another()
    local open, run = ns.char.run, Runs.Now()
    if not (run and open.back) then return run end
    local back, copy = open.back, run.copy
    run.pause, run.till, run.copy = back.pause, back.till, back.copy
    local new = Begin(run.map, run.name, open.since)
    new.copy = copy ~= back.copy and copy or nil
    return new
end
-- The one that was taken for a new one is the one he left longer ago, where nothing has happened in it yet.
local function Former()
    local open, run = ns.char.run, Runs.Now()
    local former = ns.char.runs[open.was]
    if Something(run) or open.n ~= #ns.char.runs then return run end
    table.remove(ns.char.runs)
    former.pause = (former.pause or 0) + open.since - former.till
    ns.char.run = { n = open.was, since = open.since }
    Fellows(former)
    return former
end

-- He stands in a dungeon or a raid: the one he left goes on where it can be that, else a new one begins.
local function Enter(map, name)
    local open, run = ns.char.run, Runs.Open()
    copied = false
    if run and open.since and run.map == map then return Fellows(run) end
    if open and open.since then Leave() end
    open, run = ns.char.run, Runs.Open()
    if not run or run.map ~= map or open.over then return Begin(map, name, Now()) end
    local gap = Now() - (run.till or run.at)
    -- After so long it is taken for the same only once the game's number for the copy says so.
    if gap > BACK then return Begin(map, name, Now(), gap <= SAME and run.copy and open.n or nil) end
    open.back = { pause = run.pause, till = run.till or run.at, copy = run.copy }
    if gap > PAUSE then run.pause = (run.pause or 0) + gap end
    open.since = Now()
    Anew()
    Fellows(run)
    Tell("in", run)
end

-- The number of the copy, out of the name the game has for a creature in it: another one than the run's is another run.
local CREATURES = { Creature = true, Vehicle = true }
local function Copy(unit)
    local run = not copied and Runs.Now()
    if not run then return end
    local guid = Text((Ask(UnitGUID, unit)))
    if not guid then return end
    local kind, map, copy = guid:match("^(%a+)%-%d+%-%d+%-(%d+)%-(%d+)%-")
    copy = tonumber(copy)
    if not (CREATURES[kind] and copy and copy > 0 and tonumber(map) == run.map) then return end
    copied = true
    local was, known = ns.char.run.was, run.copy ~= nil
    if was and ns.char.runs[was].copy == copy then
        run = Former()
    elseif run.copy and run.copy ~= copy then
        run = Another()
    end
    run.copy, ns.char.run.was = copy, nil
    if known then ns.char.run.back = nil end
end

local function Look()
    if not ns.char then return end
    local map, name = Runs.Where()
    if map then return Enter(map, name) end
    if ns.char.run and ns.char.run.since then Leave() end
end

------------------------------------------------------------------ the fights

local function Fighting(id, name)
    id, name = Number(id), Text(name)
    if not id then return nil end
    local run = Runs.Now()
    if not run then return nil end
    Dungeons.Boss(id, name, run.map)                -- its number may be learned here
    if name then ns.char.names["boss:" .. id] = name end
    return id, run
end

local function Killed(id, name)
    local run
    id, run = Fighting(id, name)
    if not id then return end
    for _, kill in ipairs(run.kills or ns.EMPTY) do
        if kill[1] == id then return end            -- the game tells of it twice
    end
    fights[id] = nil
    run.kills = run.kills or {}
    run.kills[#run.kills + 1] = { id, Spent(run) }
    run.till = Now()
    Fellows(run)
    Tell("kill", run, id)
end

local function Started(id, name)
    local run
    id, run = Fighting(id, name)
    if not id then return end
    fights[id] = GetTime()
    -- One that was dead already: this is another copy, though the game does not tell its number.
    for _, kill in ipairs(run.kills or ns.EMPTY) do
        if kill[1] == id then return Another() end
    end
end

-- The share of a boss's health that was left as the fight was lost, out of a hundred: of several the one that had most. The
-- game's description does not say whether it counts to a hundred or to one: once it has told of more than one it is known.
local function Remains(status)
    local most
    for _, its in ipairs(not Hidden(status) and type(status) == "table" and status or ns.EMPTY) do
        local left = type(its) == "table" and Number(its.remainingHealthPercent)
        if left and left >= 0 then most = math.max(most or 0, left) end
    end
    if not most then return nil end
    ns.db.hundred = ns.db.hundred or most > 1 or nil
    return math.min(100, math.ceil(ns.db.hundred and most or most * 100))
end

local function Ended(id, name, success, status)
    if not Hidden(success) and (success == 1 or success == true) then return Killed(id, name) end
    local run
    id, run = Fighting(id, name)
    if not id or Hidden(success) then return end
    local since = fights[id]
    fights[id] = nil
    if since and GetTime() - since < BRIEF then return end
    run.tries = run.tries or {}
    run.tries[#run.tries + 1] = { id, Spent(run), Remains(status) }
    Tell("try", run, id)
end

------------------------------------------------------------------ what he got

-- What the game says as he himself gets something: "You receive loot: [Hand of Justice]."; and several of one.
local patterns
local function Patterns()
    if patterns then return patterns end
    patterns = {}
    for _, key in ipairs({ "LOOT_ITEM_SELF_MULTIPLE", "LOOT_ITEM_SELF" }) do
        local words = Text(_G[key])
        if words then
            words = words:gsub("%%s", "\1"):gsub("%%d", "\2"):gsub("%p", "%%%0"):gsub("\1", "(.+)"):gsub("\2", "%%d+")
            patterns[#patterns + 1] = "^" .. words .. "$"
        end
    end
    return patterns
end
local function Loot(text)
    local run = Runs.Now()
    text = Text(text)
    if not (run and text) then return end
    for _, pattern in ipairs(Patterns()) do
        local link = text:match(pattern)
        local id = link and tonumber(link:match("item:(%d+)"))
        if id then
            local worth = Number((Ask(C_Item and C_Item.GetItemQualityByID, id)))
            if worth and worth >= RARE then
                run.loot = run.loot or {}
                run.loot[#run.loot + 1] = id
                ns.Changed()
            end
            return
        end
    end
end

------------------------------------------------------------------ what the game tells

-- As a loading screen goes the game may not tell yet where he is.
ns.On({ "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA" }, function(event)
    Look()
    if event == "PLAYER_ENTERING_WORLD" then ns.After(LATER, Look) end
end)
ns.On({ "ENCOUNTER_START" }, function(_, id, name) if ns.char then Started(id, name) end end)
ns.On({ "ENCOUNTER_END" }, function(_, id, name, _, _, success, status)
    if ns.char then Ended(id, name, success, status) end
end)
ns.On({ "BOSS_KILL" }, function(_, id, name) if ns.char then Killed(id, name) end end)
ns.On({ "PLAYER_DEAD" }, function()
    local run = ns.char and Runs.Now()
    if not run then return end
    run.deaths = (run.deaths or 0) + 1
    ns.Changed()
end)
ns.On({ "GROUP_ROSTER_UPDATE", "PLAYER_ROLES_ASSIGNED" }, function()
    local run = ns.char and Runs.Now()
    if run then Fellows(run) end
end)
ns.On({ "CHAT_MSG_LOOT" }, function(_, text) if ns.char then Loot(text) end end)
ns.On({ "UPDATE_FACTION" }, function() if ns.char then Reputation() end end)
ns.On({ "PLAYER_XP_UPDATE" }, function() if ns.char then Learn() end end)
ns.On({ "PLAYER_TARGET_CHANGED" }, function() Copy("target") end)
ns.On({ "UPDATE_MOUSEOVER_UNIT" }, function() Copy("mouseover") end)
ns.On({ "NAME_PLATE_UNIT_ADDED" }, function(_, unit) if Text(unit) then Copy(unit) end end)
-- "Scarlet Monastery has been reset.": what he left is over.
ns.On({ "CHAT_MSG_SYSTEM" }, function(_, text)
    local open, run = ns.char and ns.char.run, ns.char and Runs.Open()
    local words = Text(_G.INSTANCE_RESET_SUCCESS)
    text = Text(text)
    if not (run and text and words) or open.since then return end
    local name = Dungeons.MapName(run.map) or run.name
    if text == words:format(name or "") then open.over = true end
end)
-- The game is left, or the interface loaded anew: as if he had gone out of it.
ns.On({ "PLAYER_LOGOUT" }, function()
    local run = Runs.Now()
    if run then Close(ns.char.run, run) end
end)

-- What is known now, for the tests.
function Runs.Parts() return { copied = copied, stands = stands, xp = xp } end
