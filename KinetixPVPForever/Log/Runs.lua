local _, ns = ...

-- His runs through dungeons and raids, as they happen: which it was, from when to when, every boss killed and how often one
-- was not, his deaths, who was in it, what he got of rare worth, and what reputation and experience it gave. One begins as
-- he goes in, and goes on when he comes back to the same one: from the graveyard, or after a while outside. Every copy the
-- game makes of a dungeon has a number of its own: another number is another run. It stands in the names the game has for
-- the creatures there, which it keeps from addons, and in those of his own spells, which it does not: with the first spell
-- of his in there it is known. Until then, and where it is not told, one is over after half an hour outside, and as a boss
-- is fought again that was dead already; what has come since he went in is then the new one's (Another).
-- They have a list of their own, ns.char.runs, as older versions could not read them in the history:
--   map, name  the dungeon or raid by the game's number for its map (Dungeons.lua), and what the game calls it where it is
--            none of those
--   day, at, till   the day it counts for, when it began, when he was in it last; level: his as it began
--   inside   the seconds he was in it; pause: those of its time he was away for longer; copy: the game's number for it
--   many     how many they were at the most, with: who they were, by their places in the list of those he has met
-- (KnownPlayers.lua);
--            guild: true where they were a group of his guild
--   role, roles   what he was there, "TANK", "HEALER" or "DAMAGER", and the same of the others by those places, where the
--            game told
--   kills    the bosses killed, { the game's number for the fight, how many seconds after the beginning, true where
--            everyone of the group was alive then, what pause was by then } each, the last since 3.0.0; tries: the fights
--            with one that were lost, { number, seconds, the share of its health that was left, where told } each
--   clears   what many, high, deaths and fell were as the last boss of it died, or of a part of it, in that order, by the
--            key of that (Dungeons.lua): who comes later, or dies on the way out, was not in it. Not before 3.0.0
--   deaths, xp   how often he died, and the experience he got
--   high, fell   the highest level there was in the group, and how often one of it was seen to die; neither before 2.1.0
--   loot     what he got of rare worth or better, by the items' numbers
--   coins, worth   the gold it gave, in copper: what came in as coins, a quest's among them, and what a vendor gives for all
--            he looted, whether or not it is sold; neither before 2.1.0
--   rep      what others think of him more for it, by the numbers of their factions
-- Where he does not want them written down (Switches.lua: "log:runs") there are none, nor what comes of them: no card, no
-- line and no gesture after one.
-- ns.char.run is the one that may go on: { n, its number in the list, since: when he went in, nil while he is outside, back:
-- where he has come back and nothing has told yet that it is the same, what it was as he left it (Kept), was: the number of
-- one left some hours ago, which this may turn out to be, over: true where the game said that it was reset, done: its last
-- boss is dead, and none was fought since, name: what the game called it, before: all this of the one he was in before he
-- looked into another dungeon, told: how many bosses had died as the card after it came last (ResultCard.lua) }.

local Runs = {}
ns.Runs = Runs
local Game, Dungeons, KnownPlayers = ns.Game, ns.Dungeons, ns.KnownPlayers
local Ask, Text, Number, Hidden = Game.Ask, Game.Text, ns.Number, ns.Hidden
local Share = ns.Share

local FORM = "1"                                    -- of the messages to his group (Share.lua)
local INSIDE = { party = true, raid = true }        -- what the game calls the two
local BACK = 1800                                   -- so long outside and it may still be the same one
local SAME = 21600                                  -- and so long where the copy's number says that it is
local PAUSE = 600                                   -- outside for longer than this is no part of the time it took
local GLIMPSE = 300                                 -- shorter ones in which nothing happened are none
local BRIEF = 5                                     -- a fight over so soon was no try
local RARE = 3                                      -- what it takes to be written down: rare, epic, legendary
local SOME = 10000                                  -- so much gold, in copper, is something that happened
local SETTLES = 2                                   -- so long after the window of a vendor or a trade is closed what comes
                                                    -- in is still from there
local WATCH = 1                                     -- how often it is looked whether one of the others has died
local LOOK, LATER = 1, 3                            -- seconds until reputation is looked at, as it comes in several parts;
                                                    -- and until it is looked at once more where he is
-- Those whose reputation a run may raise, by the game's numbers: the cities, the goblins' towns, and all the rest there is.
local FACTIONS = { 76, 530, 81, 68, 72, 47, 54, 69, 21, 369, 470, 577, 529, 59, 576, 749, 270, 609, 910, 809, 909, 349,
    70, 87, 92, 93, 471, 2641, 2719, 2740, 2747, 2758, 2765, 2778, 2779, 2782, 2787, 2819, 2826, 2827 }

local stands                            -- how each of those thought of him as it was last looked at
local xp                                -- his experience then: { level, have, of }
local gold                              -- his gold then, in copper
local trades, traded = {}, nil          -- the windows open that gold is handed over in; when the last of them was closed
local dues = {}                         -- what he looted whose price the game has yet to tell: { run, item, how many } each
-- whose level is in the run's highest, by their places in the list (KnownPlayers.lua), or by
local levels = {}
                                        -- the name of one who is not kept there
local who = {}                          -- whom of the group each of the game's words for one means, "party1", by the same
local up, watching = {}, false          -- who of them was seen alive last; and whether they are looked at
local fights = {}                       -- since when each fight goes on, by its number (GetTime)
local casts                             -- hears his own spells, until the copy's number is known

local function Now() return Game.Time() end

------------------------------------------------------------------ who hears of it

-- One of them has changed: what they add up to is worked out anew, for which no other change is a reason, and whoever shows
-- it hears of it.
local function Changed()
    ns.RunTotals.Anew()
    ns.Changed()
end
-- fn(what, run, id) for what others do about it: "in" as he comes into one (id: the number of the one he was in there last,
-- where that is only hours ago; its own where it goes on), "copy" as the game's number for the copy is known, "kill" and
-- "try" (id: the fight), "out" as he leaves one, or "none" where nothing happened in it and it is in the list no longer; and
-- "reset", without a run, as the game says that the one of a dungeon (id: its map) was.
local ears = {}
function Runs.Hear(fn) ears[#ears + 1] = fn end
local function Tell(what, run, id)
    ns.RunTotals.Anew()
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

-- Whether anything happened in one. A while in it is enough where it gave him anything, if only some copper: who stood in
-- there and did nothing had no run. (Of one from before gold was written down that can not be told.)
local function Something(run)
    if run.kills or run.tries or run.deaths or run.loot or (run.coins or 0) + (run.worth or 0) >= SOME then return true end
    return (run.inside or 0) >= GLIMPSE and (run.coins ~= 0 or run.worth ~= nil or run.xp ~= nil or run.rep ~= nil)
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
local function Anew() stands, xp, gold = Standings(), Experience(), Number((Ask(GetMoney))) end

-- What reputation has come since it was looked at last.
local function Gained()
    local now, run = Standings(), Runs.Now()
    if run and stands then
        for id, figure in pairs(now) do
            local more = stands[id] and figure - stands[id] or 0
            if more > 0 then
                run.rep = run.rep or {}
                run.rep[id] = (run.rep[id] or 0) + more
            end
        end
    end
    stands = now
    return run
end
local looks = false
local function Reputation()
    if looks or not Runs.Now() then return end
    looks = true
    ns.After(LOOK, function()
        looks = false
        if Gained() then Changed() end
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

-- It has given more gold: drawn anew where it can be seen, else only counted anew as it is asked for, as every creature has
-- some.
local function Richer() if ns.IsOpen() then Changed() else ns.RunTotals.Anew() end end
-- What comes in, but not what a vendor or a trade gives: what is sold there was counted as it was looted.
local function Coins()
    local run, now, before = Runs.Now(), Number((Ask(GetMoney))), gold
    gold = now or gold
    if not (run and run.coins and now and before) or now <= before then return end
    if next(trades) or traded and GetTime() - traded < SETTLES then return end
    run.coins = run.coins + now - before
    Richer()
end
-- What he looted, so many of one, and what a vendor gives for that.
local function Worth(run, id, many)
    if not run.coins then return end
    local each = ns.Character.Sells(id)
    if not each then
        dues[#dues + 1] = { run, id, many }
    elseif each > 0 then
        run.worth = (run.worth or 0) + each * many
        Richer()
    end
end
local function Settle()
    local list = dues
    if not list[1] then return end
    dues = {}
    for _, its in ipairs(list) do Worth(its[1], its[2], its[3]) end
end

-- Whether everyone of the group is alive, he too; and the deaths there: no event tells an addon whose it was, so that they
-- are looked at once a second for as long as he is in one with others.
local function Everyone()
    local alive = Ask(UnitIsDeadOrGhost, "player") ~= true
    for unit in pairs(who) do alive = alive and Ask(UnitIsDeadOrGhost, unit) ~= true end
    return alive
end
local function Fallen(run)
    for unit, n in pairs(run.fell and who or ns.EMPTY) do
        local dead = Ask(UnitIsDeadOrGhost, unit)
        -- Who is too far away to be seen may have died somewhere else.
        if dead == true and up[n] and Ask(UnitIsVisible, unit) ~= false then
            run.fell = run.fell + 1
            ns.RunTotals.Anew()
        end
        up[n] = dead == false
    end
end
local function Watch()
    watching = false
    local run = Runs.Now()
    if not (run and run.fell and next(who)) then return end
    Fallen(run)
    watching = true
    ns.After(WATCH, Watch)
end

-- Who is in it with him, and what each of them is there. Whoever was in it once stays in it; who comes once its last boss
-- is dead was not, unless another is fought.
local ROLES = { TANK = true, HEALER = true, DAMAGER = true }
local function Role(unit)
    local role = Text((Ask(UnitGroupRolesAssigned, unit)))
    return ROLES[role] and role or nil
end
local function Take(run, one, there)
    local n = KnownPlayers.Keep(one.name, one.guid, one, true)
    local key = n or one.name
    if n and not there[n] then
        run.with, there[n] = run.with or {}, true
        run.with[#run.with + 1] = n
    end
    local level = run.high and not levels[key] and Number((Ask(UnitLevel, one.unit))) or 0
    if level > 0 then run.high, levels[key] = math.max(run.high, level), true end
    local role = n and Role(one.unit)
    if role then
        run.roles = run.roles or {}
        run.roles[n] = role
    end
    return key
end
local function Fellows(run)
    local fellows, count = KnownPlayers.Fellows()
    local over, there = ns.char.run.done, {}
    for _, n in ipairs(run.with or ns.EMPTY) do there[n] = true end
    who = {}
    for _, one in ipairs(fellows) do who[one.unit] = over and one.name or Take(run, one, there) end
    if not over then
        run.many, run.role = math.max(run.many or 1, count), Role("player") or run.role
        run.guild = KnownPlayers.IsGuild(run.with)
    end
    if not watching then Watch() end
end

------------------------------------------------------------------ in and out

-- Whether his own spells are listened to.
local SPELL = "UNIT_SPELLCAST_SUCCEEDED"
local function Listen(on)
    if on then casts:RegisterUnitEvent(SPELL, "player") else casts:UnregisterEvent(SPELL) end
end

local function Close(open, run)
    if open.since then
        run.inside, run.till = (run.inside or 0) + math.max(0, Now() - open.since), Now()
        open.since = nil
    end
    Listen(false)
end
-- Out of it, or somewhere else: it may go on later. One in which nothing happened is taken out again, and the one before it
-- may go on: he went through the wrong door. quiet: he is in it still, and nobody hears of it.
local function Leave(quiet)
    local open, run = ns.char.run, Runs.Now()
    if not run then return end
    Learn()
    Gained()
    Close(open, run)
    if not Something(run) and open.n == #ns.char.runs then
        table.remove(ns.char.runs)
        ns.char.run = open.before
        return Tell("none", run)
    end
    if quiet then return Changed() end
    Tell("out", run)
end

local function Begin(map, name, at, was)
    local runs, before = ns.char.runs, ns.char.run
    local level = Number((Ask(UnitLevel, "player")))
    local run = { map = map, name = not Dungeons.Of(map) and name or nil, day = Game.DayOf(at), at = at, level = level,
        high = level or 0, fell = 0, coins = 0 }
    if before and runs[before.n].map ~= map then before.before = nil else before = nil end
    runs[#runs + 1] = run
    levels, up = {}, {}
    ns.char.run = { n = #runs, since = at, was = was, name = name, before = before }
    Anew()
    Fellows(run)
    Listen(true)
    return run
end

-- He has come back, and until something tells, what he does since may belong to another run than the one it is taken for:
-- { run: what that one was as he left it, since: when he came back, spent: how long it had gone on by then, pause: and what
-- that was, inside: the seconds he had been in it, done: whether its last boss was dead }.
local function Same(its)
    if type(its) ~= "table" then return its end
    local same = {}
    for key, value in pairs(its) do same[key] = Same(value) end
    return same
end
local function Kept(run, gap)
    local its = Same(run)
    if gap > PAUSE then run.pause = (run.pause or 0) + gap end
    return { run = its, since = Now(), spent = Spent(run), pause = run.pause or 0, inside = run.inside or 0,
        done = ns.char.run.done }
end
-- It does: that one ended as he left it, and all that has come since is the new one's.
local SUMS = { "xp", "coins", "worth", "deaths", "fell" }
local function Another()
    local open, run = ns.char.run, Runs.Now()
    local back = open and open.back
    if not (run and back and back.run) then return run end      -- older versions kept no more than a few of its figures
    Learn()
    Gained()
    local now, was = {}, back.run
    for key, value in pairs(run) do now[key] = value end
    for key in pairs(now) do run[key] = nil end
    for key, value in pairs(was) do run[key] = value end
    local new = Begin(run.map, open.name or run.name, back.since)
    for _, key in ipairs(SUMS) do
        local more = (now[key] or 0) - (was[key] or 0)
        if more > 0 then new[key] = (new[key] or 0) + more end
    end
    for id, figure in pairs(now.rep or ns.EMPTY) do
        local more = figure - (was.rep and was.rep[id] or 0)
        if more > 0 then
            new.rep = new.rep or {}
            new.rep[id] = more
        end
    end
    for _, key in ipairs({ "loot", "kills", "tries" }) do
        for i = #(was[key] or ns.EMPTY) + 1, #(now[key] or ns.EMPTY) do
            local its = now[key][i]
            if key ~= "loot" then its[2] = math.max(0, its[2] - back.spent) end
            if key == "kills" then its[4] = math.max(0, (its[4] or 0) - back.pause) end
            new[key] = new[key] or {}
            new[key][#new[key] + 1] = its
        end
    end
    for key, its in pairs(now.clears or ns.EMPTY) do
        if not (was.clears and was.clears[key]) then
            new.clears = new.clears or {}
            new.clears[key] = { its[1], its[2], its[3] - (was.deaths or 0), its[4] - (was.fell or 0) }
        end
    end
    local pause, inside = (now.pause or 0) - back.pause, (now.inside or 0) - back.inside
    new.pause, new.inside = pause > 0 and pause or nil, inside > 0 and inside or nil
    new.copy = now.copy ~= was.copy and now.copy or nil
    ns.char.run.since = open.since                  -- since then he has been in it without a break
    ns.char.run.done = new.clears and open.done or nil
    Changed()
    return new
end
-- The one that was taken for a new one is the one he left longer ago, where nothing has happened in it yet.
local function Former()
    local open, run = ns.char.run, Runs.Now()
    local former = ns.char.runs[open.was]
    if Something(run) or open.n ~= #ns.char.runs then return run end
    table.remove(ns.char.runs)
    former.pause = (former.pause or 0) + open.since - former.till
    ns.char.run = { n = open.was, since = open.since, name = open.name }
    Fellows(former)
    return former
end
-- The number of the one he left some hours ago in that dungeon; counted: of one whose copy's number is known.
local function Earlier(map, counted)
    local runs = ns.char.runs
    for number = #runs, 1, -1 do
        local run = runs[number]
        if Now() - (run.till or run.at) > SAME then return nil end
        if run.map == map and (run.copy or not counted) then return number end
    end
end

-- He stands in a dungeon or a raid: the one he left goes on where it can be that, else a new one begins.
local function Enter(map, name)
    local open, run = ns.char.run, Runs.Open()
    if run and open.since and run.map == map then return Fellows(run) end
    if open and open.since then Leave() end
    open, run = ns.char.run, Runs.Open()
    local gap, former = run and Now() - (run.till or run.at), Earlier(map)
    -- After so long it is taken for the same only once the game's number for the copy says so; never one that was reset.
    if not run or run.map ~= map or open.over or gap > BACK then
        local was = not (run and run.map == map and open.over) and Earlier(map, true) or nil
        return Tell("in", Begin(map, name, Now(), was), former)
    end
    -- What it was as he first came back holds, as long as no boss has died since that could have told more; and after one
    -- that was through, as the next is likely to be another.
    local back = open.back
    if back and back.run and Now() - back.since < BACK
        and (back.done or #(back.run.kills or ns.EMPTY) == #(run.kills or ns.EMPTY)) then
        if gap > PAUSE then run.pause = (run.pause or 0) + gap end
    else
        open.back = Kept(run, gap)
    end
    open.since, open.name = Now(), name or open.name
    Anew()
    Fellows(run)
    Listen(true)
    Tell("in", run, open.n)
end

-- The number of the copy he is in, out of the name the game has for a spell of his own: "Cast-3-4372-209-7001-78-…", where
-- 209 is the dungeon's map and 7001 the copy. Another one than the run's is another run.
local function Copy(guid)
    local run = Runs.Now()
    local map, copy = (Text(guid) or ""):match("^Cast%-%d+%-%d+%-(%d+)%-(%d+)%-")
    map, copy = tonumber(map), tonumber(copy)
    if not (run and copy and copy > 0 and map == run.map) then return end
    Listen(false)
    local was, known = ns.char.run.was, run.copy ~= nil
    if was and ns.char.runs[was].copy == copy then
        run = Former()
    elseif known and run.copy ~= copy then
        run = Another()
    end
    run.copy, ns.char.run.was = copy, nil
    if known then ns.char.run.back = nil end
    Tell("copy", run)
end
casts = CreateFrame("Frame")
ns.Script(casts, "OnEvent", function(_, _, _, guid) if ns.char then Copy(guid) end end)

local function Look()
    if not ns.char then return end
    local map, name = Runs.Where()
    if map and ns.Wants("log:runs") then return Enter(map, name) end
    if ns.char.run and ns.char.run.since then Leave() end
end
-- He does not want them written down any more, or does again: the one he is in ends with that, or one begins.
function Runs.Turned()
    if not ns.char then return end
    if ns.Wants("log:runs") then Look() else Leave(true) end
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
    run.kills[#run.kills + 1] = { id, Spent(run), Everyone() or nil, run.pause or 0 }
    run.till = Now()
    ns.char.run.done = nil
    Fellows(run)
    local boss = Dungeons.Boss(id)
    if boss and boss.last then
        Fallen(run)
        run.clears = run.clears or {}
        run.clears[boss.of.key] = { run.many or 1, run.high or 0, run.deaths or 0, run.fell or 0 }
        ns.char.run.done = true
    end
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
    if ns.char.run.done then
        ns.char.run.done = nil
        Fellows(run)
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

-- One of the game's own lines, by its name there, as a pattern that finds what stands in it.
local function Pattern(key)
    local words = Text(_G[key])
    if not words then return nil end
    words = words:gsub("%%s", "\1"):gsub("%%d", "\2"):gsub("%p", "%%%0"):gsub("\1", "(.+)"):gsub("\2", "(%%d+)")
    return "^" .. words .. "$"
end
-- What the game says as he himself gets something: "You receive loot: [Hand of Justice]."; and several of one.
local patterns
local function Patterns()
    if patterns then return patterns end
    patterns = {}
    for _, key in ipairs({ "LOOT_ITEM_SELF_MULTIPLE", "LOOT_ITEM_SELF" }) do patterns[#patterns + 1] = Pattern(key) end
    return patterns
end
local function Loot(text)
    local run = Runs.Now()
    text = Text(text)
    if not (run and text) then return end
    for _, pattern in ipairs(Patterns()) do
        -- The number may stand before the thing in another tongue.
        local link, many = text:match(pattern)
        if link and many and not link:find("item:", 1, true) then link, many = many, link end
        local id = link and tonumber(link:match("item:(%d+)"))
        if id then
            Worth(run, id, tonumber(many) or 1)
            local worth = Number((Ask(C_Item and C_Item.GetItemQualityByID, id)))
            if worth and worth >= RARE then
                run.loot = run.loot or {}
                run.loot[#run.loot + 1] = id
                Changed()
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
    Changed()
end)
ns.On({ "GROUP_ROSTER_UPDATE", "PLAYER_ROLES_ASSIGNED" }, function()
    local run = ns.char and Runs.Now()
    if run then Fellows(run) end
end)
ns.On({ "CHAT_MSG_LOOT" }, function(_, text) if ns.char then Loot(text) end end)
ns.On({ "PLAYER_MONEY" }, function() if ns.char then Coins() end end)
ns.On({ "GET_ITEM_INFO_RECEIVED", "ITEM_DATA_LOAD_RESULT" }, Settle)
ns.On({ "MERCHANT_SHOW", "TRADE_SHOW" }, function(event) trades[event:match("^%a+")] = true end)
ns.On({ "MERCHANT_CLOSED", "TRADE_CLOSED" }, function(event) trades[event:match("^%a+")], traded = nil, GetTime() end)
ns.On({ "UPDATE_FACTION" }, function() if ns.char then Reputation() end end)
ns.On({ "PLAYER_XP_UPDATE" }, function() if ns.char then Learn() end end)
-- "The Deadmines has been reset.": what he left there is over. The game tells it by its own name for the map, and only to
-- him who did it: he passes it on to his group, "I1;36", as nobody is in there then, and what is sent arrives.
local function Over(map)
    local run = Runs.Open()
    if run and run.map == map and not ns.char.run.since then ns.char.run.over = true end
    Tell("reset", nil, map)
end
local function MapOf(name)
    local run = Runs.Open()
    if run and (name == run.name or name == ns.char.run.name) then return run.map end
    for _, its in ipairs(Dungeons.LIST) do
        if name == Dungeons.MapName(its.map) or name == Text((Ask(GetRealZoneText, its.map))) then return its.map end
    end
end
local reset
ns.On({ "CHAT_MSG_SYSTEM" }, function(_, text)
    text, reset = Text(text), reset or Pattern("INSTANCE_RESET_SUCCESS")
    local name = ns.char and text and reset and text:match(reset)
    local map = name and MapOf(name)
    if not map then return end
    Over(map)
    Share.ToGroup("I" .. FORM .. ";" .. map)
end)
Share.Hear("I", function(_, text, how)
    local map = how == "GROUP" and ns.char and text:match("^I" .. FORM .. ";(%d+)")
    if map then Over(tonumber(map)) end
end)
-- The game is left, or the interface loaded anew: as if he had gone out of it.
ns.On({ "PLAYER_LOGOUT" }, function()
    local run = Runs.Now()
    if not run then return end
    Gained()
    Close(ns.char.run, run)
end)

-- What is known now, for the tests.
function Runs.Parts() return { stands = stands, xp = xp, gold = gold, dues = dues, watching = watching } end
