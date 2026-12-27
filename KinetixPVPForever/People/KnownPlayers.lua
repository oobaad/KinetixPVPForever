local _, ns = ...

-- Whom he has met: those he has queued with, and of his guild, communities and friends those who do not run this addon but
-- have a rank. Of who runs it his own word is kept (char.people, Share.lua); of the others what the game tells where they
-- play beside him: the final scoreboard their class, rank and what they did (Board), and, once a day each, a look at those
-- of his own group, as the game's own "Inspect" has it, what they wear, their Rank Points and their kills (Glance). Of a
-- stranger he has not queued with nothing is kept, and none of it leaves this PC.
-- The list only grows (char.met), as the history keeps who queued with him by their place in it (entry.with). One of it:
-- { name, guid, class, race, sex, rank, points, kills, items, suffix, seen (when the game told of him last), looked (when
-- he was looked at), heals (whether he healed more than he damaged in the last game with him), of (the games with him whose
-- scoreboard told what he did), blows, damage, healing (in all of those), out (true where he asked to be forgotten:
-- nothing is kept of him but his name, the game's number for him and his class, for the history, and to know him by), was
-- (what was kept of him till then, and since when: for a moment, as he may tell of himself again right after it) }.

local KnownPlayers = {}
ns.KnownPlayers = KnownPlayers
local Game, Share = ns.Game, ns.Share
local Ask, Text, Number = Game.Ask, Game.Text, ns.Number

local HOME, INSTANCE = LE_PARTY_CATEGORY_HOME or 1, LE_PARTY_CATEGORY_INSTANCE or 2
local DAY = 86400
local ENGAGED = 3                       -- from then on a match in a battleground runs (Enum.PvPMatchState)
local RACES = 60                        -- the game's numbers for races are looked through as far as this
local FACTS = { "class", "race", "sex", "rank", "points", "kills", "items", "suffix", "heals", "looked" }
local DID = { "blows", "damage", "healing" }
local GUILD = 3                         -- so many of the guild at least make a group the guild's
local OWN = { class = true }            -- what is kept of one who asked to be forgotten
local BACK = 900                        -- and for so long the rest, out of sight

------------------------------------------------------------------ the list

-- Each one's place in the list, by his name and by the game's number for him.
local list, many, names, guids
local function Index()
    local met = ns.char.met
    if met ~= list or #met < many then list, many, names, guids = met, 0, {}, {} end
    for n = many + 1, #met do
        names[met[n].name] = n
        if met[n].guid then guids[met[n].guid] = n end
    end
    many = #met
end

function KnownPlayers.Number(name, guid)
    Index()
    return guid and guids[guid] or names[name]
end
function KnownPlayers.Get(n) return ns.char.met[n] end
function KnownPlayers.Of(name) return ns.char.met[KnownPlayers.Number(name) or 0] end
-- What is known of one: his own word, where he runs this addon, else what the game told as they played, else what it tells
-- of him while he is online; an empty list for nothing. there: those online (Share.There), for who looks up many at once.
function KnownPlayers.Facts(name, there)
    return ns.char.people[name] or KnownPlayers.Of(name) or (there or Share.There())[name] or ns.EMPTY
end

-- Those of his guild, his communities and his friends who do not run this addon and have a rank, as far as he has seen it.
function KnownPlayers.Others()
    local some, ties = {}, Share.Ties()
    for _, its in ipairs(ns.char.met) do
        local shares = its.out or ns.char.people[its.name]
        if (its.rank or 0) > 0 and ties[its.name] and not shares then some[#some + 1] = its end
    end
    return some
end

-- What is known of one is kept, over what was. new: he goes into the list where he is not in it yet. His place; nil where
-- he has none. He may have another name by now, or be another one of the same name. Where he does not want players kept
-- (Switches.lua: "log:players") nobody new comes into it.
function KnownPlayers.Keep(name, guid, facts, new)
    local met, n = ns.char.met, KnownPlayers.Number(name, guid)
    if not n then
        if not (new and (new == "out" or ns.Wants("log:players"))) then return nil end
        n = #met + 1
        met[n] = { name = name, guid = guid }
        Index()
    end
    local its = met[n]
    if its.name ~= name then
        if names[its.name] == n then names[its.name] = nil end
        its.name, names[name] = name, n
    end
    if guid and its.guid ~= guid then
        if its.guid then guids[its.guid] = nil end
        its.guid, guids[guid] = guid, n
    end
    for _, key in ipairs(FACTS) do
        if facts[key] ~= nil and (not its.out or OWN[key]) then its[key] = facts[key] end
    end
    its.seen = Game.Time()
    return n
end

-- What was kept of those who asked to be forgotten, and told nothing of themselves since, goes for good.
local function Clear()
    for _, its in ipairs(ns.char and ns.char.met or ns.EMPTY) do
        if its.was and Game.Time() - its.was.at >= BACK then its.was = nil end
    end
end
ns.On({ "PLAYER_ENTERING_WORLD" }, Clear)

-- One asked to be forgotten, or shares again (on): the one who does so right after it is as he was. That he asked is kept
-- of one who was not in the list yet, too: he may come into it.
function KnownPlayers.Out(name, on)
    local its = KnownPlayers.Of(name)
    if on then
        for key, value in pairs(its and its.was or ns.EMPTY) do
            if key ~= "at" and its[key] == nil then its[key] = value end
        end
        if its then its.out, its.was = nil, nil end
        return
    end
    its = its or KnownPlayers.Get(KnownPlayers.Keep(name, nil, ns.EMPTY, "out"))
    if its.out then return end
    its.out, its.was, its.of = true, { at = Game.Time(), of = its.of }, nil
    for _, keys in ipairs({ FACTS, DID }) do
        for _, key in ipairs(keys) do
            if not OWN[key] then its.was[key], its[key] = its[key], nil end
        end
    end
    ns.After(BACK + 1, Clear)
end

------------------------------------------------------------------ his own group

-- Those of his own group but himself: { name, guid, class, unit } each, as far as the game knows their names; how many they
-- are with him; and whether he is in a battleground: "raid1" and the like are then all those he is put together with there,
-- and none is told.
function KnownPlayers.Fellows()
    local fellows = {}
    if Ask(IsInGroup, HOME) ~= true then return fellows, 1, false end
    local count = math.max(1, Number((Ask(GetNumGroupMembers, HOME))) or 1)
    if Ask(IsInGroup, INSTANCE) == true then return fellows, count, true end
    local kind, me = Ask(IsInRaid, HOME) == true and "raid" or "party", Share.Me()
    for i = 1, count do
        local unit = kind .. i
        local name, surname = Ask(UnitName, unit)
        name = Text(name) and name ~= UNKNOWNOBJECT and Share.Full(name, surname)
        if name and name ~= me then
            local _, class = Ask(UnitClass, unit)
            local _, _, race = Ask(UnitRace, unit)
            local sex = Number((Ask(UnitSex, unit)))
            fellows[#fellows + 1] = { name = name, guid = Text((Ask(UnitGUID, unit))), class = Text(class), unit = unit,
                race = Number(race), sex = (sex == 2 or sex == 3) and sex or nil }
        end
    end
    return fellows, count, false
end

-- Those he queued with, in a battleground whose match has not begun: all of its side stand side by side then, though they
-- may have come from all over the world. As Fellows() has them; none once it runs.
local function Beside()
    local match, fellows, of = ns.char.match, {}, {}
    local state = Number((Ask(C_PvP and C_PvP.GetActiveMatchState)))
    if not (match and match.with) or not state or state >= ENGAGED then return fellows end
    for _, n in ipairs(match.with) do of[ns.char.met[n].guid or ""] = ns.char.met[n] end
    for i = 1, Number((Ask(GetNumGroupMembers))) or 0 do
        local unit = "raid" .. i
        local guid = Text((Ask(UnitGUID, unit)))
        local its = guid and of[guid]
        if its then fellows[#fellows + 1] = { name = its.name, guid = guid, class = its.class, unit = unit } end
    end
    return fellows
end

-- Who is in a queue with him: how many they are, himself among them, and their places in the list. was: what this was at the
-- last look; nil as the queue begins. Who comes into the group after that is not in the queue, who leaves it is out of it;
-- one whose name the game did not know at first is there once it does.
function KnownPlayers.Together(was)
    local fellows, count, inside = KnownPlayers.Fellows()
    if was and (count == 1 or inside) then return was.group or 1, was.with end
    if count == 1 then return 1, nil end
    local before = was and was.group and was.with or nil
    local there, with, had = {}, {}, {}
    local group = before and was.group or count
    for _, one in ipairs(fellows) do there[#there + 1] = KnownPlayers.Keep(one.name, one.guid, one, true) end
    local present = {}
    for _, n in ipairs(there) do present[n] = true end
    for _, n in ipairs(before or ns.EMPTY) do
        -- Whoever is missing has left only where the game knows the names of all who are there.
        if present[n] or #fellows < count - 1 then with[#with + 1], had[n] = n, true else group = group - 1 end
    end
    for _, n in ipairs(there) do
        if not had[n] and #with < group - 1 then with[#with + 1] = n end
    end
    return group, with[1] and with or nil
end

------------------------------------------------------------------ the scoreboard

-- The number of a race by its name, as the game has it in his language.
local races
local function Race(name)
    if not name then return nil end
    if not races then
        races = {}
        for id = 1, RACES do
            local info = Ask(C_CreatureInfo and C_CreatureInfo.GetRaceInfo, id)
            local its = type(info) == "table" and Text(info.raceName)
            if its and not races[its] then races[its] = id end
        end
    end
    return races[name]
end

-- One's race, sex and class, for who stands on the stage: as they are known of him, else as the game has them by its own
-- number for him, once it has seen him. there: those online (Share.There).
function KnownPlayers.Body(name, its, there)
    local race, sex, class = its.race, its.sex, its.class
    if race and sex and class then return race, sex, class end
    local met = KnownPlayers.Of(name)
    local guid = met and met.guid or there and there[name] and there[name].guid
    if guid then
        local _, token, word, _, other = Ask(GetPlayerInfoByGUID, guid)
        other = Number(other)
        race, class = race or Race(Text(word)), class or Text(token)
        sex = sex or (other == 2 or other == 3) and other or nil
    end
    return race, sex, class
end

-- One line of the final scoreboard, as it is kept.
local function Facts(line)
    local rank, sex = Number(line.honorLevel), Number(line.gender)
    local damage, healing, heals = Number(line.damageDone), Number(line.healingDone), nil
    if damage and healing and damage + healing > 0 then heals = healing > damage end
    return { class = Text(line.classToken), race = Race(Text(line.raceName)), sex = (sex == 2 or sex == 3) and sex or nil,
        rank = rank and rank >= 0 and rank <= Game.LAST and rank or nil, heals = heals }
end

-- Whether those in a queue with him, by their places in the list, are a group of the guild with him: so many of it at least,
-- himself among them, and more than half of all in the group; true, or nil.
function KnownPlayers.IsGuild(with)
    if not with then return nil end
    local mates, ties = Share.Tie(Share.Me()) == "guild" and 1 or 0, Share.Ties()
    for _, n in ipairs(with) do
        if ties[ns.char.met[n].name] == "guild" then mates = mates + 1 end
    end
    return mates >= GUILD and mates * 2 > #with + 1 or nil
end

-- Those a game's entry has as queued with him, by their whole names.
function KnownPlayers.Named(entry)
    local with = {}
    for i, n in ipairs(entry.with or ns.EMPTY) do with[i] = ns.char.met[n].name end
    return with
end

-- Who queued with him, as a game's entry has it, and whether that was a group of the guild: of which the game may tell only
-- as the scoreboard is read again.
function KnownPlayers.With(entry, with)
    local function Whole() return table.concat(entry.with or ns.EMPTY, " ") .. " " .. tostring(entry.guild) end
    local before = Whole()
    entry.with = with and with[1] and with or nil
    entry.guild = KnownPlayers.IsGuild(entry.with)
    if Whole() == before then return end
    ns.Teammates.Anew()
    ns.Changed()
end

-- The scoreboard of a match that is over, by the lines of his own side, read for who was in it with him: those who queued
-- with him and were there to its end (entry.with; all who queued, until it is read), what each of them did (match.did, by
-- his place in the list), and by name those of his guild, his communities and friends who were there besides (match.near).
-- Who leaves goes from the scoreboard: it is read again as long as he stays, and whoever stood on it once was there. Its
-- names are taken for what the game's lists call them, by the numbers it has for them.
function KnownPlayers.Board(match, entry, lines)
    local me, of, known, ties = Ask(UnitGUID, "player"), {}, Share.Guids(), Share.Ties()
    for _, n in ipairs(match.with or ns.EMPTY) do of[n] = true end
    match.did, match.near = match.did or {}, match.near or {}
    for _, line in ipairs(lines) do
        local guid = Text(line.guid)
        local name = known[guid or ""] or Share.Full(line.name)
        if name and guid ~= me and name ~= Share.Me() then
            local n = KnownPlayers.Number(name, guid)
            if n then name = known[guid or ""] or ns.char.met[n].name end
            local with, tie, facts = n ~= nil and of[n] == true, ties[name], Facts(line)
            if with or tie and (n or (facts.rank or 0) > 0) then n = KnownPlayers.Keep(name, guid, facts, true) end
            if with then
                local blows, damage, healing = Number(line.killingBlows), Number(line.damageDone), Number(line.healingDone)
                match.did[n] = { blows or 0, damage or 0, healing or 0 }
            elseif tie then
                match.near[name] = true
            end
        end
    end
    local with = {}
    for _, n in ipairs(match.with or ns.EMPTY) do
        if match.did[n] then with[#with + 1] = n end
    end
    KnownPlayers.With(entry, with)
end

-- The match is behind him: what those who queued with him did in it goes to what they did in all, once.
function KnownPlayers.Done(match, entry)
    for _, n in ipairs(match.over and entry.with or ns.EMPTY) do
        local its, did = ns.char.met[n], match.did and match.did[n]
        if its and not its.out and did then
            its.of = (its.of or 0) + 1
            for i, key in ipairs(DID) do its[key] = (its[key] or 0) + did[i] end
        end
    end
    match.did = nil
end

------------------------------------------------------------------ a look at his group

-- One after the other, each once a day, of those of his group who do not run the addon: what they wear, their Rank Points
-- and their kills. The game has room for one such look at a time, and the player's own goes first: none is taken while the
-- game's window for it is open or waited for, nor in a fight or a battleground once its match runs, nor where he does not
-- want it (Switches.lua: "auto:look"). Who is too far away is tried again later: a group from all over the world stands
-- together for the first time as it waits for the gates to open.
local WAIT, LATER, SOON = 5, 30, 10     -- seconds: for the game's answer; until those left are tried again; before a match
local READ, MORE = 1, 3                 -- what one wears may come piece by piece: so many seconds after it is read again,
                                        -- and so often
local TRIES, VAIN = 20, 3               -- how often that is, and how often the game may leave one unanswered
local glance, tries, vain, due          -- the one looked at now: { n, guid, unit, at, was: the figures the game had before,
                                        -- done: once it has answered }; since the group changed: how often it was tried, and
                                        -- how often each was looked at; whether it is on its way
local own, other = false, nil           -- whether it is this that asks the game now; when anything else asked last (GetTime)
local Glance

-- Whether another look is under way: the game's own windows about another player are open, or the one for his gear waits for
-- the game's answer, whoever that is about. It opens by itself as soon as the game tells of that one, whoever had asked.
local function Taken()
    for _, window in ipairs({ InspectFrame or false, PlayerSpellsFrame or false }) do
        if window and Ask(window.IsShown, window) == true then return true end
    end
    return InspectFrame ~= nil and InspectFrame.unit ~= nil or other ~= nil and GetTime() - other < WAIT
end

-- The player asks for a look at someone, or another addon does: from then on what the game tells is about that one.
if hooksecurefunc and NotifyInspect then
    hooksecurefunc("NotifyInspect", function()
        if not own then glance, other = nil, GetTime() end
    end)
end

local function Again(seconds)
    if due then return end
    due = true
    ns.After(seconds, function()
        due = false
        Glance()
    end)
end

-- The rank, the points in it and the kills the game has of the one looked at. It may tell of these a moment after the rest,
-- and until then have those of the one before him.
local function Figures()
    local _, _, _, _, kills, _, rank, points = Game.All(GetInspectHonorData)
    return Number(rank), Number(points), Number(kills)
end
local function Word()
    local rank, points, kills = Figures()
    return tostring(rank) .. " " .. tostring(points) .. " " .. tostring(kills)
end
local function Honor(n)
    local rank, points, kills = Figures()
    if not rank or rank < 0 or rank > Game.LAST then return end
    local from = rank > 0 and Game.RankTotal(rank) or 0
    KnownPlayers.Keep(ns.char.met[n].name, nil, { rank = rank, points = from and points and points >= 0 and from + points
        or nil,
        kills = kills and kills > 0 and kills or nil })
end

local function Wears(unit)
    local items, suffix = {}, {}
    for _, slot in ipairs(Share.SLOTS) do
        local id = Number((Ask(GetInventoryItemID, unit, slot)))
        if id and id > 0 then
            items[slot] = id
            local link = Text((Ask(GetInventoryItemLink, unit, slot)))
            local found = link and link:match("item:%d+:[^:]*:[^:]*:[^:]*:[^:]*:[^:]*:(%-?%d+)")
            local number = found and tonumber(found)
            if number and number ~= 0 then suffix[slot] = number end
        end
    end
    return next(items) and items or nil, items and suffix or nil
end

-- What the one looked at wears, as often as that is read, with the most there was: he counts as looked at once there was
-- anything.
local function Dressed(its, left)
    if glance ~= its or Text((Ask(UnitGUID, its.unit))) ~= its.guid then return end
    local items, suffix = Wears(its.unit)
    local count = 0
    for _ in pairs(items or ns.EMPTY) do count = count + 1 end
    if count > (its.many or 0) then
        its.many = count
        KnownPlayers.Keep(ns.char.met[its.n].name, its.guid, { items = items, suffix = suffix, looked = Game.Time() })
        Share.Later()
        ns.Changed()
    end
    if left > 0 then ns.After(READ, function() Dressed(its, left - 1) end) end
end

ns.On({ "INSPECT_READY" }, function(_, guid)
    local its = glance
    if not (ns.char and its) or ns.Hidden(guid) then return end
    if guid ~= its.guid then
        glance = nil
        return
    end
    if its.done or Ask(UnitGUID, its.unit) ~= guid then return end
    its.done = true
    Dressed(its, MORE)
    if Word() ~= its.was then Honor(its.n) end
    Share.Later()
end)
ns.On({ "INSPECT_HONOR_UPDATE" }, function()
    if ns.char and glance and glance.done then
        Honor(glance.n)
        Share.Later()
    end
end)

function Glance()
    if not (ns.char and ns.Wants("auto:look")) then return end
    if glance and not glance.done and GetTime() - glance.at < WAIT then return Again(WAIT) end
    glance = nil
    local fellows, _, inside = KnownPlayers.Fellows()
    if inside then fellows = Beside() end
    if not fellows[1] or tries >= TRIES then return end
    local left, first, ties = false, nil, nil
    for _, one in ipairs(fellows) do
        local n = one.guid and not ns.char.people[one.name] and KnownPlayers.Number(one.name, one.guid)
        if n == nil and one.guid and not ns.char.people[one.name] then
            ties = ties or Share.Ties()
            if ties[one.name] then n = KnownPlayers.Keep(one.name, one.guid, one, true) end
        end
        local its = n and ns.char.met[n]
        -- One whose gear nobody has told yet was not looked at, whatever the log says.
        local looked = next(its and its.items or ns.EMPTY) and its.looked or 0
        if its and not its.out and Game.Time() - looked >= DAY and (vain[n] or 0) < VAIN then
            left = true
            if Ask(CanInspect, one.unit) == true and not (first and (vain[first.n] or 0) <= (vain[n] or 0)) then
                first = { n = n, guid = one.guid, unit = one.unit, at = GetTime() }
            end
        end
    end
    if first and not (Taken() or ns.InFight() or ns.Loading()) then
        vain[first.n] = (vain[first.n] or 0) + 1
        own = true
        Ask(ClearInspectPlayer)
        glance, first.was = first, Word()
        Ask(NotifyInspect, first.unit)
        own = false
        return Again(WAIT)
    end
    tries = tries + 1
    if left then Again(inside and SOON or LATER) end
end
-- His group has changed, or stands in a queue with him now, or he has come somewhere else. The game tells of a change in it
-- for a great many reasons: only where others are in it than before it is tried all over again.
local before
function KnownPlayers.Look(event)
    local fellows = {}
    for i, one in ipairs(ns.char and KnownPlayers.Fellows() or ns.EMPTY) do fellows[i] = one.name end
    table.sort(fellows)
    local now = table.concat(fellows, ",")
    if event ~= "GROUP_ROSTER_UPDATE" or now ~= before then tries, vain = 0, {} end
    before = now
    if ns.char then Again(WAIT) end
end
ns.On({ "GROUP_ROSTER_UPDATE", "PLAYER_ENTERING_WORLD" }, function(event) KnownPlayers.Look(event) end)

-- Whether one heals: of the player's group by the role the game has him down for, else by what he did last.
function KnownPlayers.Heals(name)
    for _, one in ipairs((KnownPlayers.Fellows())) do
        if one.name == name and Text((Ask(UnitGroupRolesAssigned, one.unit))) == "HEALER" then return true end
    end
    local its = KnownPlayers.Of(name)
    return its ~= nil and its.heals == true
end

-- What waits, for the tests.
function KnownPlayers.Parts() return { glance = glance, tries = tries } end
