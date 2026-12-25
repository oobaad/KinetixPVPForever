local _, ns = ...

-- A log that an older version kept, put right once, on the way into the world.
--   As a rank was gained the versions up to 0.4.0 believed the game's first word of it (Recorder.lua, Halfway): the season's
--   total leapt by a whole rank, nothing was recorded of what had come, and a minute later, the total being right again,
--   they took it for a new season's. Where a quest's Rank Points brought the rank, the leap itself was recorded. What such
--   a season kept (base: the sum recorded as it was believed to begin; was: the total of the leap) tells how many had come
--   in truth. No season has ended since there is this log, so every one it has is of that kind.
--   A day began at nine in the morning, with the game's own; now it begins at four (Game.DayOf).
--   A battleground left before its match was over was no game; now it is one, left early.
--   Versions up to 0.6.0 kept a game's final score only among what the game had told (char.raw), and showed it nowhere.
--   Versions before 2.3.1 had everyone he killed out in the world in one row, however far below his level: how many of them
--   were, nobody wrote down, so the row begins anew (WorldPvp.lua).

local Repairs = {}
ns.Repairs = Repairs
local Game, History = ns.Game, ns.History

-- The final scores out of the lines kept: the one that says a match is over, and the one after it, what stood at the top of
-- the screen then. The game is the one that ended then.
local function Scores(char)
    local key, side, at
    for _, line in ipairs(char.raw) do
        local top = key and line:match("top of the screen: (.*)$")
        for _, entry in ipairs(top and char.log or ns.EMPTY) do
            if entry.key == key and entry.games and not entry.score and math.abs(History.When(entry) - at) <= 2 then
                entry.score = Game.FinalScore(top, side, entry.result)
            end
        end
        local time, field, own = line:match("^(%d+) match over (%S+): winner %S+, own side (%d+),")
        key, side, at = field, tonumber(own), tonumber(time)
    end
end

-- The sum of the Rank Points recorded up to each entry, those of the quests from before the log in all of them.
local function Sums(char)
    local sum = 0
    for _, quest in pairs(char.done) do sum = sum + quest.points end
    local sums = { [0] = sum }
    for number, entry in ipairs(char.log) do
        sum = sum + (entry.points or 0)
        sums[number] = sum
    end
    return sums
end

local function QuestOf(entry) return tonumber(entry.key:match("%d+")) or 0 end

-- Whether the game can tell what the quests give that have no Rank Points; it is asked for what it cannot.
local function Known(char)
    local known = true
    for _, entry in ipairs(char.log) do
        local id = entry.times and not entry.points and QuestOf(entry)
        if id and not (Game.GIVES[id] or Game.HasQuest(id)) then
            Game.LoadQuest(id)
            known = false
        end
    end
    return known
end

-- The seasons that were none, taken back from the last to the first, and what came as each rank was gained put where it
-- belongs.
local function Ranks(char)
    local log, sums = char.log, Sums(char)
    -- What the season had, and what was recorded, just before the rank gained next.
    local total, recorded = char.total, sums[#log]
    local season = char.season
    while season and season.base and season.was and total do
        local rank, into = Game.RankAt(season.was)
        if not rank or rank < 1 then break end
        local before = (Game.RankTotal(rank - 1) or 0) + into
        local came, leap = total - (recorded - season.base) - before, season.was - before
        local last = #log
        while last > 0 and sums[last] > season.base do last = last - 1 end
        -- The leap as it was recorded: too much by so many, in the row that had what no quest accounted for. It is a zone's,
        -- which has no Rank Points else, or the last game's.
        local more = leap - came
        local function Seek(from, field)
            for number = from, 1, -1 do
                local entry = log[number]
                if not entry.times and Game.IsField(entry.key) == field and (entry.points or 0) >= more then return entry end
            end
        end
        local wrong = more > 0 and (Seek(#log, false) or Seek(last, true))
        if wrong then
            wrong.points = wrong.points > more and wrong.points - more or nil
        elseif came > 0 and came < leap then
            -- Nothing was recorded. Of what came since the last that was, quests have what they give; the rest is the first
            -- game's that was played to its end and has none: what one after it gives may be still to come.
            local number, game = last, nil
            while number > 0 and sums[number] == season.base do
                local entry = log[number]
                if entry.times and not entry.points then
                    local _, points = Game.QuestGives(QuestOf(entry))
                    if points > 0 and points <= came then entry.points, came = points, came - points end
                elseif entry.games and not entry.points and entry.key ~= Game.POINTLESS then
                    game = entry
                end
                number = number - 1
            end
            if game and came > 0 then game.points = came end
        end
        total, recorded = before, season.base - (wrong and leap or 0)
        season, sums = season.last, Sums(char)
    end
    char.season = nil
end

-- Nothing is done until the game tells what the ranks take, and what the quests give; last: whether or not it does.
function Repairs.Mend(last)
    local char = ns.char
    if not char.scored then
        char.scored = true
        Scores(char)
    end
    local wild = char.wild
    if not wild.fair then wild.fair, wild.spree, wild.longest = true, nil, nil end
    if char.mended or char.season and not (Game.RankTotal(1) and (Known(char) or last)) then return end
    char.mended = true
    Ranks(char)
    for number, entry in ipairs(char.log) do
        entry.day = Game.DayOf(History.When(entry))
        if Game.IsField(entry.key) and not entry.games and not (char.match and char.match.entry == number) then
            entry.games, entry.result = 1, "left"
        end
    end
    ns.Teammates.Anew()
end
