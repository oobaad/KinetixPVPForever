local _, ns = ...

-- What happens out in the world beside the honor it gives (Recorder.lua has that): his deaths by the hands of other players,
-- where each of those and each of his kills was, his duels, and the chests won in the Gurubashi Arena. The game tells of a
-- death or a duel's end, but not by whom or for whom: its own statistics do, which go up by one a moment later.
-- Neither places nor deaths nor duels are written down where he does not want that (Switches.lua: "log:world", "log:duels").
-- With an entry of the history (History.lua): deaths, how often he died there that day; map, the number of the zone's map;
-- and dots: a number for each kill and each death, which it was and where on that map (WorldPvp.Dots).
-- The duels have a list of their own, ns.char.duels, as older versions could not read them in the history: { at, day, result
-- ("won" or "lost"), key (where), class and race (its number) of who he fought, nil where he had not picked him out, who
-- (his name, only where he is of the guild, a community or a friend), even (true against his own level or a higher one),
-- again (true where he had beaten the same one that day already) } each, the last two since version 2.1.0; and low (true
-- against a lower level), since 2.3.1.
-- How many players he has killed out there in a row, each with a blow of his own, since one of them killed him last: spree,
-- and the most it ever was: longest, both in ns.char.wild. Those of a lower level are none of them, nor the same one twice a
-- day; fair: true since they are counted so, from 2.3.1 on (Repairs.lua). The game tells whom a blow finished (PARTY_KILL),
-- and its statistic, that it was one out in the world.

local WorldPvp = {}
ns.WorldPvp = WorldPvp
local Game, History = ns.Game, ns.History

local COUNTS = { deaths = 1501, won = 319, lost = 320, blows = 1488 }   -- the game's numbers for these statistics
local LATER = { 1, 3, 8 }                           -- seconds after a kill, a death or a duel's end they are looked at
local FEW = 3                                       -- they never go up by more at once: a figure that came late does
local MANY = 20                                     -- nor does the one of his kills, of which several may come together
local MOST = 200                                    -- so many dots a day's entry has at the most
local KILL, DEATH = 1, 2                            -- what a dot is
local AGES = 600                                    -- seconds an opponent once picked out may be the one of a duel
local LATELY = 15                                   -- and one he has killed the one of a blow the statistic comes with
-- What the arena's chest has for the one who opens it; and what so many of those make.
WorldPvp.ARENA = { chest = 18706, grand = 19024, many = 12 }
local TRINKET = WorldPvp.ARENA.chest


local foe                                           -- the player he had picked out last whom he could fight
local finished, tells = {}, {}                      -- those no lower than he is whom a blow of his has killed, until the
                                                    -- statistic has it: { sign, at (GetTime) } each; and whether the game
                                                    -- tells of his blows, by whether he is in a group: it may do so in one
                                                    -- and not of one alone

------------------------------------------------------------------ the statistics

local function Now(what)
    local figure = Game.Statistic(COUNTS[what])
    return figure or Game.Counted() and 0 or nil
end
-- Taken for what they are now: nothing before counts.
local function Anew()
    local kept = ns.char.wild
    for what in pairs(COUNTS) do kept[what] = Now(what) or kept[what] end
end
-- Whether one has gone up since it was last looked at.
local function Up(what)
    local kept, now = ns.char.wild, Now(what)
    local before = kept[what]
    if not now then return false end
    kept[what] = now
    return before ~= nil and now > before and now - before <= FEW
end
-- fn() a few times over, until it says that it found what it looks for.
local function Watch(fn)
    local found = false
    for _, seconds in ipairs(LATER) do
        ns.After(seconds, function() found = found or ns.char ~= nil and fn() end)
    end
end

------------------------------------------------------------------ kills and deaths

-- A spot on a map as a dot: its number, and the map's; nil where the game did not tell it.
local function Dot(kind, map, x, y)
    if not map then return nil end
    return kind * 1000000 + math.floor(x * 999 + 0.5) * 1000 + math.floor(y * 999 + 0.5), map
end
local function Mark(entry, dot, map)
    if not (dot and History.Placed(entry.key)) or entry.map and entry.map ~= map then return end
    entry.map, entry.dots = map, entry.dots or {}
    if #entry.dots < MOST then entry.dots[#entry.dots + 1] = dot end
end

-- Who counts once a day, by no more than a number made of the game's own for him, gone the day after: whether he has
-- counted today already among those of that kind ("beaten" in a duel, "killed").
local PRIME, SIGNS = 31, 1000003
local function Sign(guid)
    local sum = guid and 0 or nil
    for i = 1, guid and #guid or 0 do sum = (sum * PRIME + guid:byte(i)) % SIGNS end
    return sum
end
local function Again(kind, sign, day)
    local kept = ns.char.wild
    if not kept[kind] or kept[kind].day ~= day then kept[kind] = { day = day } end
    if not sign then return nil end
    local again = kept[kind][sign] or nil
    kept[kind][sign] = true
    return again
end
-- Of somebody he stands before, by the game's word for him: whether he is of his own level or a higher one, and whether of a
-- lower one; neither where the game does not tell. One so much higher that it does not tell by how much is below nothing
-- there.
local function Level(unit)
    local its, own = ns.Number((Game.Ask(UnitLevel, unit))), ns.Number((Game.Ask(UnitLevel, "player")))
    if not (its and own) then return nil, nil end
    local even = its < 0 or its >= own
    return even or nil, not even or nil
end

local function Grouped() return Game.Ask(IsInGroup) == true end
-- A player lies dead by a blow of his: whether he stands before one of the game's words for them (unit), or was picked out
-- last, tells his level.
local function Finished(sign, unit)
    local even = unit and Level(unit) or foe and foe.sign == sign and foe.even
    for _, one in ipairs(finished) do even = even and one.sign ~= sign end
    if even then finished[#finished + 1] = { sign = sign, at = GetTime() } end
end
-- A blow of his, or of his pet's, has killed somebody; out in the world it may be a player.
ns.On({ "PARTY_KILL" }, function(_, by, who)
    by, who = Game.Text(by), Game.Text(who)
    if not (ns.char and by and who) then return end
    if by ~= Game.Text((Game.Ask(UnitGUID, "player"))) and by ~= Game.Text((Game.Ask(UnitGUID, "pet"))) then return end
    tells[Grouped()] = true
    local place = who:find("^Player%-") and Game.Place()
    if not place or Game.IsField(place) or place:sub(1, 5) == "inst:" then return end
    Finished(Sign(who), Game.Text((Game.Ask(UnitTokenFromGUID, who))))
end)

-- His blows since they were last looked at: as many of those he has finished are in the row.
local function Blows()
    local kept, now = ns.char.wild, Now("blows")
    local before = kept.blows
    if not now then return end
    kept.blows = now
    while finished[1] and GetTime() - finished[1].at > LATELY do table.remove(finished, 1) end
    if not before or now <= before or now - before > MANY then return end
    local day, new = Game.DayOf(Game.Time()), 0
    for _ = 1, math.min(now - before, #finished) do
        if not Again("killed", table.remove(finished, 1).sign, day) then new = new + 1 end
    end
    if new == 0 then return end
    kept.spree = (kept.spree or 0) + new
    kept.longest = math.max(kept.longest or 0, kept.spree)
    ns.Recorder.Note("%s blows in a row", kept.spree)
    ns.Challenges.Anew()
end
-- The most of them in a row, and how many it is now.
function WorldPvp.Spree() return ns.char.wild.longest or 0, ns.char.wild.spree or 0 end

-- A kill out in the world, of the day's entry there. As long as the game has told of none of his blows, alone or in a group
-- as he is now, it is taken for one where the player he had picked out lies dead; whether it was, the statistic says.
function WorldPvp.Kill(entry)
    Mark(entry, Dot(KILL, Game.Spot()))
    if not tells[Grouped()] and foe and Game.Ask(UnitIsDeadOrGhost, "target") == true
        and Sign(Game.Text((Game.Ask(UnitGUID, "target")))) == foe.sign then
        Finished(foe.sign)
    end
    for _, seconds in ipairs(LATER) do ns.After(seconds, function() if ns.char then Blows() end end) end
end

-- An entry's dots, or those of several: { x, y (shares of the map's width and height), death } each.
function WorldPvp.Dots(entry)
    local list = {}
    for i, its in ipairs(entry.dots or ns.EMPTY) do
        local kind = math.floor(its / 1000000)
        list[i] = { x = math.floor(its / 1000) % 1000 / 999, y = its % 1000 / 999, death = kind == DEATH }
    end
    return list
end

-- The map a place in the world is on, by its entry: as it was told, else the zone's own.
local ARENA = 1434
function WorldPvp.Map(entry)
    return entry.map or tonumber(entry.key:match("^zone:(%d+)$")) or entry.key == "arena" and ARENA or nil
end

ns.On({ "PLAYER_DEAD" }, function()
    if not ns.char then return end
    local key, name = Game.Place()
    if Game.IsField(key) or key:sub(1, 5) == "inst:" then return end
    local at, map, x, y = Game.Time(), Game.Spot()
    Watch(function()
        if not Up("deaths") then return false end
        -- Whom he killed before that is of the row it ends.
        Blows()
        ns.char.wild.spree = nil
        if History.Placed(key) then
            if name then ns.char.names[key] = name end
            local entry = History.Daily(key, at)
            History.Add(entry, "deaths", 1)
            Mark(entry, Dot(DEATH, map, x, y))
            ns.Recorder.Note("died in %s", key)
        end
        ns.WorldFights.Died(key, map, x, y)
        ns.Changed()
        return true
    end)
end)

------------------------------------------------------------------ duels

-- Whom he has picked out, where that is a player he can fight: in a duel, or an enemy.
local function Pick()
    local Ask, unit = Game.Ask, "target"
    if Ask(UnitIsPlayer, unit) ~= true or Ask(UnitCanAttack, "player", unit) ~= true then return end
    local _, class = Ask(UnitClass, unit)
    local _, _, race = Ask(UnitRace, unit)
    foe = { class = Game.Text(class), race = ns.Number(race), name = ns.Share.Full(Ask(UnitName, unit)), at = GetTime(),
        sign = Sign(Game.Text((Ask(UnitGUID, unit)))) }
    foe.even, foe.low = Level(unit)
end
ns.On({ "PLAYER_TARGET_CHANGED", "DUEL_INBOUNDS", "PLAYER_REGEN_DISABLED" }, function() if ns.char then Pick() end end)

ns.On({ "DUEL_FINISHED" }, function()
    if not ns.char then return end
    Pick()
    local key, name = Game.Place()
    local at, its = Game.Time(), foe and GetTime() - foe.at <= AGES and foe or ns.EMPTY
    foe = nil
    Watch(function()
        local won, lost = Up("won"), Up("lost")
        if won == lost then return false end
        if not ns.Wants("log:duels") then return true end
        if name then ns.char.names[key] = name end
        local duel = { at = at, day = Game.DayOf(at), result = won and "won" or "lost", key = key, class = its.class,
            race = its.race, who = its.name and ns.Share.Tie(its.name) and its.name or nil, even = its.even,
            low = its.low }
        if won then duel.again = Again("beaten", its.sign, duel.day) end
        ns.char.duels[#ns.char.duels + 1] = duel
        ns.Recorder.Note("duel %s, %s", duel.result, tostring(duel.class))
        ns.Challenges.Anew()
        ns.Changed()
        return true
    end)
end)

-- The duels he has ever won and lost, by the game's own count; and those the log has against each class: { won, lost } by
-- its name.
function WorldPvp.Duels()
    local won, lost, by = Game.Statistic(COUNTS.won) or 0, Game.Statistic(COUNTS.lost) or 0, {}
    local mine = { won = 0, lost = 0 }
    for _, duel in ipairs(ns.char.duels) do
        mine[duel.result] = mine[duel.result] + 1
        if duel.class then
            by[duel.class] = by[duel.class] or { won = 0, lost = 0 }
            by[duel.class][duel.result] = by[duel.class][duel.result] + 1
        end
    end
    return { won = math.max(won, mine.won), lost = math.max(lost, mine.lost) }, by
end

-- How many of the duels he has ever won he has earned: all but those the log knows were against a lower level; and how many
-- classes he has beaten in one of them.
function WorldPvp.Earned()
    local won, classes, many = (WorldPvp.Duels()).won, {}, 0
    for _, duel in ipairs(ns.char.duels) do
        if duel.result == "won" and duel.low then
            won = won - 1
        elseif duel.result == "won" and duel.class and not classes[duel.class] then
            classes[duel.class], many = true, many + 1
        end
    end
    return won, many
end

-- The most duels won in a row that are a challenge, and how many it is now: against his own level or a higher one, the same
-- one once a day. Another one won is not of the row, nor does it end it; one lost does.
function WorldPvp.Fair()
    local most, run = 0, 0
    for _, duel in ipairs(ns.char.duels) do
        if duel.result ~= "won" then run = 0 elseif duel.even and not duel.again then run = run + 1 end
        most = math.max(most, run)
    end
    return most, run
end
-- How many duels he had won in a row with one of them.
function WorldPvp.Row(duel)
    local run = 0
    for _, its in ipairs(ns.char.duels) do
        run = its.result == "won" and run + 1 or 0
        if its == duel then return run end
    end
    return 0
end

------------------------------------------------------------------ the arena's chest

-- How many of its trinkets he has won since the log counts them, and at least how many ever: those he has, and the twelve
-- the second trinket is made of.
local function Trinkets()
    local kept, now = ns.char.wild, Game.Marks(TRINKET)
    if not now then return end
    local before = kept.trinkets
    kept.trinkets = now
    if before and now > before and (Game.Place()) == "arena" then
        kept.chests = (kept.chests or 0) + now - before
        ns.Recorder.Note("the arena's chest")
        ns.Challenges.Anew()
        ns.Changed()
    end
end
function WorldPvp.Chests()
    local its = WorldPvp.ARENA
    local has = (Game.Marks(TRINKET) or 0) + (ns.Character.Has(its.grand) and its.many or 0)
    return math.max(ns.char.wild.chests or 0, has)
end
ns.On({ "BAG_UPDATE_DELAYED" }, function() if ns.char and ns.Recorder.Calm() then Trinkets() end end)

------------------------------------------------------------------ coming and going

-- The figures have settled after logging in (Recorder.lua): from here on what they go up by is news.
function WorldPvp.Settled()
    Anew()
    ns.char.wild.from = ns.char.wild.from or Game.Time()
    ns.char.wild.trinkets = Game.Marks(TRINKET) or ns.char.wild.trinkets
end
-- Out of a battleground: what he died there of is told by its scoreboard.
ns.On({ "PLAYER_ENTERING_WORLD" }, function()
    if ns.char and ns.Recorder.Calm() then ns.After(LATER[2], function() if ns.char then Anew() end end) end
end)
