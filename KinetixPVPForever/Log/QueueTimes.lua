local _, ns = ...

-- How long he waited for a battleground, and with how many he was in the queue for it. The game tells that only as long as
-- he is in the queue, so it is kept from there, and goes into the history with the game it led to (Recorder.lua). On the way
-- in, and behind any loading screen, the game may tell of no queue at all for a while (no game of versions 0.17.0 and 0.17.1
-- got its wait, which counted on it): what is gone is kept for as long as that may take. It is saved with the character
-- (char.waits), and so outlasts a reload: by the battleground's key { at (since when he is in the queue), wait (the seconds
-- until it was his turn; nil till then), group (as many as queued together, 1 for him alone), with (who they are, by their
-- places in the list of those he has met: KnownPlayers.lua), gone (since when the game tells nothing of it; nil while it
-- does) }.

local QueueTimes = {}
ns.QueueTimes = QueueTimes
local Game, Ask, Number = ns.Game, ns.Game.Ask, ns.Number

local HOME = LE_PARTY_CATEGORY_HOME or 1
local LASTS = 300         -- so long what is gone is kept for the battleground it may have led to
local MOMENT = 30         -- a queue that is told of again so soon is the same one still

-- How many his own group is, he among them.
function QueueTimes.Many()
    if Ask(IsInGroup, HOME) ~= true then return 1 end
    return math.max(1, Number((Ask(GetNumGroupMembers, HOME))) or 1)
end

-- One place in a queue as it stands now, from what was kept of it.
local function One(its, was)
    local now = Game.Time()
    -- In one again, though his turn had come or he was out of it for longer: that one is over.
    local over = was and (was.wait and not its.turn or not was.wait and was.gone and now - was.gone > MOMENT)
    if over then was = nil end
    if its.turn then
        if not was then return its.waited > 0 and { at = now - its.waited, wait = its.waited } or nil end
        was.wait, was.gone = was.wait or math.max(0, now - was.at), nil
        return was
    end
    local group, with = 1, nil
    if its.together then
        group, with = ns.KnownPlayers.Together(was)
        if not was then ns.KnownPlayers.Look() end
    end
    return { at = (its.waited > 0 or not was) and now - its.waited or was.at, group = group, with = with }
end

-- What was kept of a battleground he is in already as a session begins goes, and what the game tells nothing of then: he was
-- in the queue as the log was last saved, and after a crash that may have been for another game, long ago. Each change of
-- what the game tells is noted, to see how he got in.
local first, told = true, "none"
local function Look()
    local char = ns.char
    if not char then return end
    local line = Game.QueueLine()
    if line ~= told then ns.Recorder.Note("queue: %s", line) end
    told = line
    local before, kept, there, now = char.waits or ns.EMPTY, {}, {}, Game.Time()
    for _, its in ipairs(Game.Queued()) do
        there[its.key] = true
        if not its.inside then
            kept[its.key] = One(its, before[its.key])
        elseif not first then
            kept[its.key] = before[its.key]
        end
    end
    for key, was in pairs(first and ns.EMPTY or before) do
        if not there[key] then
            was.gone = was.gone or now
            if now - was.gone <= LASTS then kept[key] = was end
        end
    end
    first, char.waits = false, next(kept) and kept or nil
end
ns.On({ "UPDATE_BATTLEFIELD_STATUS", "PLAYER_ENTERING_WORLD" }, Look)

-- What was kept of the queue that led into a battleground, once: the seconds he waited, how many queued together, and who
-- they are; nil for each that is not known.
function QueueTimes.Take(key)
    Look()
    key = Game.Field(key)
    local waits = ns.char.waits
    local its = waits and waits[key]
    if not its then return nil end
    waits[key] = nil
    if not next(waits) then ns.char.waits = nil end
    return its.wait or math.max(0, (its.gone or Game.Time()) - its.at), its.group, its.with
end
