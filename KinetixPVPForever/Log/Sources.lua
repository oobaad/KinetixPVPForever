local _, ns = ...

-- Which row a gain belongs to. The game says how much came and gives a number for its source, whose meaning this client
-- does not tell. Two were seen often enough to go by: a kill's honor, and a match's. The others below are retail's, and
-- they only decide where the moment does not. The moment comes first: a quest handed in just then that gives as much, the
-- battleground the player is in, a kill just then.

local Sources = {}
ns.Sources = Sources

local BEFORE, AFTER = 3, 10        -- a quest's gain: so many seconds before its hand-in is told, or after it
local BY_KILL = 2                  -- a kill's honor: so many seconds from the kill, either way
local LEAVING = 60                 -- a match's reward: so many seconds from leaving its battleground, either way
local PARTS = 10                   -- and so many from its first part, where it comes in several
local KILL, MATCH = 6, 49
local QUEST = { [3] = true, [38] = true, [40] = true }
-- What PvP itself gives for other than a kill: a match won, an event, a bonus.
local AWARD = { [7] = true, [8] = true, [15] = true, [16] = true, [17] = true, [19] = true, [24] = true, [32] = true,
    [MATCH] = true }
-- What has nothing to do with PvP, by the row of Other it stands in.
local THING = { [5] = "vendor", [9] = "loot", [12] = "trade", [13] = "item", [22] = "loot" }
-- Honor that was the player's before: an item given back to its vendor, honor moved from another character.
local BACK = { [2] = true, [65] = true }

-- The kill nearest to when the gain came. Either may be found late: it came some time between at and till.
local function KillOf(gain, lately)
    local nearest, gap = nil, BY_KILL
    for _, kill in ipairs(lately.kills) do
        local its = math.max(0, gain.at - kill.till, kill.at - gain.till)
        if its <= gap then nearest, gap = kill, its end
    end
    return nearest
end

-- A quest handed in about when the gain came.
local function Then(quest, gain)
    return gain.at - quest.at <= AFTER and quest.at - gain.till <= BEFORE
end

-- Whether a gain may be the gift of a quest handed in about then of which the game has not told yet what it gives.
function Sources.Asked(gain, quests)
    if gain.source == KILL or gain.source == MATCH then return false end
    for _, quest in ipairs(quests) do
        if quest.honor + quest.points == 0 and Then(quest, gain) and not ns.Game.HasQuest(quest.id) then return true end
    end
    return false
end

-- Whether the player left that battleground about when the gain came.
function Sources.Leaving(gain, left)
    return left ~= nil and math.abs(gain.time - left.time) <= LEAVING
end

-- Whether that battleground's reward was still to come as the gain came: its match was over, and nothing of the kind had
-- come from it, or its first part only just.
local function Awaited(gain, left)
    if not (Sources.Leaving(gain, left) and left.over) then return false end
    local got = left.got[gain.what]
    return not got or gain.time - got <= PARTS
end

-- The part of a gain that came from quests just handed in: a piece for each, and what is left of the gain.
local function FromQuests(gain, lately, kill)
    local pieces, amount, source, last = {}, gain.amount, gain.source, nil
    local function Piece(quest, part)
        pieces[#pieces + 1] = { key = "quest:" .. quest.id, how = "quest", amount = part, quest = quest }
        amount = amount - part
    end
    -- One that gives exactly as much is the one, whatever else goes on, but where the game says what it came for.
    for _, quest in ipairs(source ~= KILL and source ~= MATCH and lately.quests or ns.EMPTY) do
        if Then(quest, gain) and not quest.got[gain.what] and quest[gain.what] == amount then
            Piece(quest, amount)
            return pieces, 0
        end
    end
    -- Less than a quest gives is its gift cut short, by the week's limit or by the most honor that can be held, where
    -- nothing else accounts for it. More of it is all that was given in one where it was found late, as Rank Points may
    -- always be; the game tells of honor one gift at a time. Not what was found before the hand-in where a kill accounts for
    -- it. What came in a battleground is no such gift of a quest handed in outside.
    local other = kill or AWARD[source] or THING[source] or Awaited(gain, ns.char.left)
    local sum = gain.what == "points" or gain.till > gain.at
    for _, quest in ipairs(lately.quests) do
        if Then(quest, gain) and (quest.place == gain.place or not ns.Game.IsField(gain.place)) then
            last = quest
            local gives = not quest.got[gain.what] and quest[gain.what] or 0
            local more = sum and not (kill and quest.at > gain.till)
            local its = QUEST[source] or amount < gives and not other or amount >= gives and more
            if gives > 0 and amount > 0 and its then Piece(quest, math.min(amount, gives)) end
        end
    end
    if last and amount > 0 and QUEST[source] then Piece(last, amount) end
    return pieces, amount
end

-- Where the rest of a gain belongs: the key of its row, how it came there ("kill", "match", "event", "other"), and its
-- entry in the history where it is a certain kill's or game's.
local function Elsewhere(gain, kill)
    local place, source, left = gain.place, gain.source, ns.char.left
    -- Where the kill was: the player may have left there since.
    if kill then return kill.place, "kill", kill.entry end
    -- The reward of the match before: anything that comes just after it was left, but in the next battleground and in the
    -- Gurubashi Arena, which have rewards of their own, only what it still owes; and nothing once the next match is over
    -- too, as long as that one's own reward may be what came.
    local field, now = ns.Game.IsField(place), ns.char.match
    local near = not field and place ~= "arena" and Sources.Leaving(gain, left)
    local own = field and now and now.key == place and now.over
        and (not now.got[gain.what] or gain.time - now.got[gain.what] <= PARTS)
    if not THING[source] and not own and (near or Awaited(gain, left)) then
        return left.key, "match", ns.History.Get(left.entry)
    end
    if field then return place, "match", gain.entry end
    -- A quest's by its number, though none was seen handed in.
    if QUEST[source] then return "quest:0", "quest" end
    if place == "arena" or AWARD[source] then return place, "event" end
    if THING[source] then return "other:" .. THING[source], "other" end
    -- Rank Points come from battlegrounds, quests and the world's PvP events; nothing known gives them elsewhere.
    if gain.what == "points" then return place, "event" end
    return "other:unknown", "other"
end

-- The pieces a gain falls into: { key, how, amount, quest, entry } each; none for what is no gain at all.
--   gain: { what ("honor" or "points"), amount, source (the game's number or nil), place (a row's key), entry (that of the
--   battleground game it came in), at, time, till }
--   lately: the quests handed in and the kills just then (both: Recorder.lua)
function Sources.Of(gain, lately)
    if BACK[gain.source] then return ns.EMPTY end
    local kill
    if gain.source == KILL then
        kill = KillOf(gain, lately) or gain
    elseif gain.what == "honor" and not AWARD[gain.source] and not QUEST[gain.source] then
        -- Not Rank Points: no kill gives any.
        kill = KillOf(gain, lately)
    end
    local pieces, amount = FromQuests(gain, lately, kill)
    if amount > 0 then
        local key, how, entry = Elsewhere(gain, kill)
        pieces[#pieces + 1] = { key = key, how = how, amount = amount, entry = entry }
    end
    return pieces
end
