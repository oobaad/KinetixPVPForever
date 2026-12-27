local _, ns = ...

-- What the cards, the messages and the pages all need of the history (History.lua): the Rank Points of the week, what a game
-- had more of than any before it, why one gave none, how many wins a rank still takes, and how such figures are written.
-- What only the window's pages add up is in its own folder (PageTotals.lua).

local Totals = {}
ns.Totals = Totals
local W, Game, History = ns.W, ns.Game, ns.History

local ENOUGH = 5                         -- so many games tell what one gives

-- A battleground's name as short as it is spoken: its first word, where the game speaks English and it is one of those the
-- log knows; a dungeon's as players say it; of a week of the Field of Honor only which one it is.
function Totals.Short(name, key)
    if ns.Dungeons.Is(key) then return ns.Dungeons.Name(key, true) or name end
    if Game.QuestWeek(key) then return W.WEEK_NAME:format(Game.QuestWeek(key)) end
    return Game.English() and Game.MARKS[key] and name:match("^%S+") or name
end

-- "2,000–1,450": the score of a game, or games won and lost.
function Totals.Score(one, other) return W.SCORE:format(ns.Thousands(one), ns.Thousands(other)) end

-- How long something took: "29 min", "1 h 5 min", in words for one: "29 minutes".
function Totals.Span(seconds, words)
    local minutes = math.max(1, math.floor(seconds / 60 + 0.5))
    if minutes >= 60 then return W.HOURS:format(math.floor(minutes / 60), minutes % 60) end
    if not words then return W.MINUTES:format(minutes) end
    return minutes == 1 and W.ONE_MINUTE or W.IN_MINUTES:format(minutes)
end

-- The sum of all Rank Points recorded, the quests' from before the log with them.
function Totals.Recorded()
    local sum = 0
    for _, entry in ipairs(ns.char.log) do sum = sum + (entry.points or 0) end
    for _, quest in pairs(ns.char.done) do sum = sum + quest.points end
    return sum
end

-- The Rank Points gained since the week began, as far as the log has seen them. What came last stands at its end; an entry
-- of a place in the world goes on for a day.
local DAY = 86400
function Totals.Week()
    local log, from, sum = ns.char.log, Game.Week(), 0
    for i = #log, 1, -1 do
        if log[i].at < from - DAY then break end
        if History.When(log[i]) > from then sum = sum + (log[i].points or 0) end
    end
    return sum
end

-- Whether an entry is a game, of one battleground (by its key, Game.Field) or of any (nil).
function Totals.Played(entry, field)
    return Game.IsField(entry.key) and (not field or Game.Field(entry.key) == field)
end

-- What a game had more of than every one before it, once there were enough of those to compare it with: its figures by the
-- same words (MOST), nil for what it did not.
local MOST = { "kills", "blows", "damage", "healing", "honor" }
Totals.MOST = MOST
function Totals.Beaten(number)
    local log, found = ns.char.log, {}
    for _, field in ipairs(MOST) do
        local its, before, games = log[number][field] or 0, 0, 0
        for i = 1, number - 1 do
            local entry = log[i]
            -- The kills and the honor are known of every game, all else of those only whose scoreboard was.
            local known = entry[field] or field == "kills" or field == "honor"
            if known and entry.games and entry.result ~= "left" and Totals.Played(entry) then
                before, games = math.max(before, entry[field] or 0), games + 1
            end
        end
        if games >= ENOUGH and its > before then found[field] = its end
    end
    return found
end

-- Why a game played to its end gave no Rank Points, and why no honor for its end: words for each, nil where it did or where
-- nobody knows.
function Totals.Why(entry, name)
    if not entry.games or entry.result == "left" then return nil, nil end
    local points = not entry.points and (entry.key == Game.POINTLESS and W.NO_POINTS:format(name) or entry.limit and W.LIMIT)
    return points or nil, entry.full and W.FULL or nil
end

-- The wins so many Rank Points take him, the fewest first: { wins, each, names, called, one } for the week's Call to Arms
-- battlegrounds (called), where one of them gives Rank Points, and for the others that give them; names: theirs, in the
-- pages' order, one: that of a single one, as short as it is spoken. Only those that take one of his level. Empty for none;
-- and where they lead to a rank (next, by its number) this week stops before, as no win gives any past the week's maximum,
-- and the Call to Arms moves on by the time it opens.
function Totals.Wins(points, next)
    local now = next and Game.Rank()
    if not points or points <= 0 or now and now.limit > 0 and next > now.limit then return ns.EMPTY end
    local called, level = Game.CallToArms(), ns.Character.Level()
    local kinds = { { names = {}, each = Game.CALLED_WIN, called = true }, { names = {}, each = Game.WIN } }
    for _, key in ipairs(Game.FIELDS) do
        if key ~= Game.POINTLESS and (level == 0 or level >= Game.ROOMS[key][2]) then
            local its = kinds[called[key] and 1 or 2]
            local name = Game.FieldName(key) or key
            its.one = not its.names[1] and Totals.Short(name, key) or nil
            its.names[#its.names + 1] = name
        end
    end
    local found = {}
    for _, its in ipairs(kinds) do
        if its.names[1] then
            its.wins = math.ceil(points / its.each)
            found[#found + 1] = its
        end
    end
    return found
end

-- "1 win", "6 wins".
function Totals.WinsWord(wins) return wins == 1 and W.ONE_WIN or W.MANY_WINS:format(ns.Thousands(wins)) end

-- Where the fewest of those wins are to be had: the name of the week's Call to Arms battleground, where it is one and the
-- others take more of them; nil where any will do.
function Totals.Where(kinds)
    local fewest, others = kinds[1], kinds[2]
    return fewest and fewest.called and not (others and others.wins <= fewest.wins) and fewest.one or nil
end

-- The fewest wins so many Rank Points to a rank (next, by its number) take, in words: "2 Warsong wins" where only the Call
-- to Arms battleground's are as few, else "3 wins"; nil where Wins has none.
function Totals.Fewest(points, next)
    local kinds = Totals.Wins(points, next)
    if not kinds[1] then return nil end
    local wins, one = kinds[1].wins, Totals.Where(kinds)
    if not one then return Totals.WinsWord(wins) end
    return wins == 1 and W.ONE_WIN_IN:format(one) or W.WINS_IN:format(ns.Thousands(wins), one)
end
