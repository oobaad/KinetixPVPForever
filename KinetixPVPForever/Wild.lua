local _, ns = ...

-- What happens out in the world beside the honor it gives (Record.lua has that): his deaths by the hands of other players,
-- where each of those and each of his kills was, his duels, and the chests won in the Gurubashi Arena. The game tells of a
-- death or a duel's end, but not by whom or for whom: its own statistics do, which go up by one a moment later.
-- Neither places nor deaths nor duels are written down where he does not want that (Switches.lua: "log:world", "log:duels").
-- With an entry of the history (History.lua): deaths, how often he died there that day; map, the number of the zone's map;
-- and dots: a number for each kill and each death, which it was and where on that map (Wild.Dots).
-- The duels have a list of their own, ns.char.duels, as older versions could not read them in the history: { at, day, result
-- ("won" or "lost"), key (where), class and race (its number) of who he fought, nil where he had not picked him out, who
-- (his name, only where he is of the guild, a community or a friend), even (true against his own level or a higher one),
-- again (true where he had beaten the same one that day already) } each; the last two since version 2.1.0.
-- How many players he has killed out there in a row, each with a blow of his own, since one of them killed him last: spree,
-- and the most it ever was: longest, both in ns.char.wild, since the same version.

local Wild = {}
ns.Wild = Wild
local Game, History = ns.Game, ns.History

local COUNTS = { deaths = 1501, won = 319, lost = 320, blows = 1488 }   -- the game's numbers for these statistics
local LATER = { 1, 3, 8 }                           -- seconds after a kill, a death or a duel's end they are looked at
local FEW = 3                                       -- they never go up by more at once: a figure that came late does
local MANY = 20                                     -- nor does the one of his kills, of which several may come together
local MOST = 200                                    -- so many dots a day's entry has at the most
local KILL, DEATH = 1, 2                            -- what a dot is
local AGES = 600                                    -- seconds an opponent once picked out may be the one of a duel
local TRINKET = 18706                               -- what the arena's chest has for the one who opens it

local foe                                           -- the player he had picked out last whom he could fight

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

-- His blows since they were last looked at.
local function Blows()
    local kept, now = ns.char.wild, Now("blows")
    local before = kept.blows
    if not now then return end
    kept.blows = now
    if not before or now <= before or now - before > MANY then return end
    kept.spree = (kept.spree or 0) + now - before
    kept.longest = math.max(kept.longest or 0, kept.spree)
    ns.Record.Note("%s blows in a row", kept.spree)
    ns.Feats.Anew()
end
-- The most of them in a row, and how many it is now.
function Wild.Spree() return ns.char.wild.longest or 0, ns.char.wild.spree or 0 end

-- A kill out in the world, of the day's entry there.
function Wild.Kill(entry)
    Mark(entry, Dot(KILL, Game.Spot()))
    for _, seconds in ipairs(LATER) do ns.After(seconds, function() if ns.char then Blows() end end) end
end

-- An entry's dots, or those of several: { x, y (shares of the map's width and height), death } each.
function Wild.Dots(entry)
    local list = {}
    for i, its in ipairs(entry.dots or ns.EMPTY) do
        local kind = math.floor(its / 1000000)
        list[i] = { x = math.floor(its / 1000) % 1000 / 999, y = its % 1000 / 999, death = kind == DEATH }
    end
    return list
end

-- The map a place in the world is on, by its entry: as it was told, else the zone's own.
local ARENA = 1434
function Wild.Map(entry)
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
            ns.Record.Note("died in %s", key)
        end
        ns.Fights.Died(key, map, x, y)
        ns.Changed()
        return true
    end)
end)

------------------------------------------------------------------ duels

-- Whom he has beaten today, so that the same one counts once a day: by no more than a number made of the game's own for
-- him, gone the day after.
local PRIME, SIGNS = 31, 1000003
local function Sign(guid)
    local sum = guid and 0 or nil
    for i = 1, guid and #guid or 0 do sum = (sum * PRIME + guid:byte(i)) % SIGNS end
    return sum
end
local function Again(sign, day)
    local kept = ns.char.wild
    if not kept.beaten or kept.beaten.day ~= day then kept.beaten = { day = day } end
    if not sign then return nil end
    local again = kept.beaten[sign] or nil
    kept.beaten[sign] = true
    return again
end

-- Whom he has picked out, where that is a player he can fight: in a duel, or an enemy.
local function Pick()
    local Ask, unit = Game.Ask, "target"
    if Ask(UnitIsPlayer, unit) ~= true or Ask(UnitCanAttack, "player", unit) ~= true then return end
    local _, class = Ask(UnitClass, unit)
    local _, _, race = Ask(UnitRace, unit)
    local level, own = ns.Number((Ask(UnitLevel, unit))), ns.Number((Ask(UnitLevel, "player")))
    -- One so much higher that the game does not tell by how much is below nothing there.
    foe = { class = Game.Text(class), race = ns.Number(race), name = ns.Share.Full(Ask(UnitName, unit)), at = GetTime(),
        even = level ~= nil and own ~= nil and (level < 0 or level >= own) or nil,
        sign = Sign(Game.Text((Ask(UnitGUID, unit)))) }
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
            race = its.race, who = its.name and ns.Share.Tie(its.name) and its.name or nil, even = its.even }
        if won then duel.again = Again(its.sign, duel.day) end
        ns.char.duels[#ns.char.duels + 1] = duel
        ns.Record.Note("duel %s, %s", duel.result, tostring(duel.class))
        ns.Feats.Anew()
        ns.Changed()
        return true
    end)
end)

-- The duels he has ever won and lost, by the game's own count; and those the log has against each class: { won, lost } by
-- its name.
function Wild.Duels()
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

-- The most duels won in a row that are a challenge, and how many it is now: against his own level or a higher one, the same
-- one once a day. Another one won is not of the row, nor does it end it; one lost does.
function Wild.Fair()
    local most, run = 0, 0
    for _, duel in ipairs(ns.char.duels) do
        if duel.result ~= "won" then run = 0 elseif duel.even and not duel.again then run = run + 1 end
        most = math.max(most, run)
    end
    return most, run
end
-- How many duels he had won in a row with one of them.
function Wild.Row(duel)
    local run = 0
    for _, its in ipairs(ns.char.duels) do
        run = its.result == "won" and run + 1 or 0
        if its == duel then return run end
    end
    return 0
end

-- How often other players have ever killed him, by the same count; nil where the game does not tell.
function Wild.Deaths() return Game.Statistic(COUNTS.deaths) end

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
        ns.Record.Note("the arena's chest")
        ns.Feats.Anew()
        ns.Changed()
    end
end
function Wild.Chests()
    local grand = ns.Rewards.Arena()[2]
    local has = (Game.Marks(TRINKET) or 0) + (ns.Kit.Has(grand.id) and grand.many or 0)
    return math.max(ns.char.wild.chests or 0, has)
end
ns.On({ "BAG_UPDATE_DELAYED" }, function() if ns.char and ns.Record.Calm() then Trinkets() end end)

------------------------------------------------------------------ coming and going

-- The figures have settled after logging in (Record.lua): from here on what they go up by is news.
function Wild.Settled()
    Anew()
    ns.char.wild.from = ns.char.wild.from or Game.Time()
    ns.char.wild.trinkets = Game.Marks(TRINKET) or ns.char.wild.trinkets
end
-- Out of a battleground: what he died there of is told by its scoreboard.
ns.On({ "PLAYER_ENTERING_WORLD" }, function()
    if ns.char and ns.Record.Calm() then ns.After(LATER[2], function() if ns.char then Anew() end end) end
end)

-- For the tests.
function Wild.Foe() return foe end
