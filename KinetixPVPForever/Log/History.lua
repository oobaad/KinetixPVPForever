local _, ns = ...

-- The history: an entry for each battleground game, for each quest handed in, and for everything else one day brought of a
-- row (a zone, the Gurubashi Arena, loot). Every figure of the window is added up from the entries (Totals.lua). An entry:
--   key      its row (Game.Place, Sources.Of); day, the day it counts for (Game.DayOf)
--   at       when it began: the battleground entered, the quest handed in, the first that came of a day's row
--   till     when it ended: the match over, or left before; of a day's row when its last came, where that is not its first.
--            A quest has none, nor a game that is still going on
--   honor, points, kills, killHonor   what it brought, killHonor the honor from kills; what is nothing is left out
--   games, won, result, seconds       a game played: 1; 1 if won; "won", "lost", "draw", or "left" where the player went
--            before its end (nil where the game did not tell who won); the match's length
--   score    its final score: { the own side's, the other's }, where the game showed one
--   blows, deaths, damage, healing, stats   the player's line of its scoreboard: killing blows, deaths, the damage and the
--            healing done, and what the battleground counts besides, { number, figure } each (its name is kept with the
--            rows' names)
--   place    the player's place among all its players: { damage, healing, of } (Game.Standing)
--   marks    the marks of honor that came with it
--   limit, full   true where it could give no Rank Points, this week's being all there already, or no honor, the most being
--            on hand; cut: true where the most was reached by what it gave
--   wait, group   how many seconds he waited in the queue for it, and how many had queued together, 1 for him alone; nil
--            where that is not known, as of every game before version 0.17.2 (QueueTimes.lua)
--   with, guild   who queued with him and was in it to its end, by their places in the list of those he has met; true where
--            that was a group of the guild; nil for none, and for every game before version 1.1.0 (KnownPlayers.lua)
--   times    1 for a quest handed in; late: true where that was some time before, while nobody watched (EarlierQuests.lua)
--   rep      how much more the battleground's side thinks of him for it; nil for none, and for every game before version
--            1.2.0; force: whose that is, by the battleground's key, for a quest (Recorder.lua)
--   void     of a place in the world: so many of the kills could give no honor, the most being on hand; nil for none,
--            and for every day before version 1.2.0
--   deaths, map, dots   of a place in the world too: how often another player killed him there that day, the number of its
--            map, and where on it each kill and each death was (WorldPvp.lua)
-- An entry is known by its number in the list, which stays: none is ever taken out.

local History = {}
ns.History = History
local Game = ns.Game

function History.Get(number) return ns.char.log[number] end

-- A new entry for a row, from a moment on, and its number.
function History.New(key, at)
    local log = ns.char.log
    at = at or Game.Time()
    log[#log + 1] = { key = key, day = Game.DayOf(at), at = at }
    return log[#log], #log
end

-- Whether two keys are one row's: the same, or both a zone's and of one name (one the game had no map of for a moment
-- goes by its name).
local function Same(a, b)
    if a == b then return true end
    local names = ns.char.names
    return names[a] ~= nil and names[a] == names[b] and a:sub(1, 5) == "zone:" and b:sub(1, 5) == "zone:"
end

-- Where he does not want the places out in the world written down (Switches.lua: "log:world") what comes there is all of one
-- row, without a place.
local NOWHERE = "zone:?"
function History.Placed(key)
    return key ~= NOWHERE and (key == "arena" or key:sub(1, 5) == "zone:") and ns.Wants("log:world")
end
local function Row(key)
    return (key == "arena" or key:sub(1, 5) == "zone:") and not ns.Wants("log:world") and NOWHERE or key
end

-- The entry of a row that has one a day, for a moment something came of it. On the day of the weekly reset there may be
-- two, one for each week.
function History.Daily(key, at)
    key = Row(key)
    local log, day, week = ns.char.log, Game.DayOf(at), Game.WeekOf(at)
    for number = #log, 1, -1 do
        local entry = log[number]
        if entry.day == day and Same(entry.key, key) and Game.WeekOf(entry.at) == week then
            entry.till = math.max(entry.till or entry.at, at)
            return entry
        end
    end
    return (History.New(key, at))
end

-- A game's end, or its being left before: it counts for the day that fell in.
function History.Close(entry, at)
    entry.till, entry.day = at, Game.DayOf(at)
end

-- When an entry stands in the history: when it ended, or began where it has no end.
function History.When(entry) return entry.till or entry.at end

function History.Add(entry, field, amount) entry[field] = (entry[field] or 0) + amount end
