local _, ns = ...
if not ns.NAME then return end

-- The rows of the places (Rows.lua: Place): of a battleground, of World PVP and of the quests with what he has done and won
-- there; of a raid with how far he is this week; of a dungeon with how often he has cleared it. On the painting of each
-- stands how many of his guild, communities and friends are up for it now; what else there is to know, and who they are,
-- under the pointer; a click opens its own page.

local PlaceRows = {}
ns.PlaceRows = PlaceRows
local W, Game, Look, Style, Rows, Dates, Totals = ns.W, ns.Game, ns.Look, ns.Style, ns.Rows, ns.Dates, ns.Totals
local PageTotals, CareerTotals, GroupRows, PvpQuests = ns.PageTotals, ns.CareerTotals, ns.GroupRows, ns.PvpQuests
local Dungeons, RunTotals, Lockouts, Attunements, Upgrades = ns.Dungeons, ns.RunTotals, ns.Lockouts, ns.Attunements,
    ns.Upgrades

local near = ns.EMPTY                               -- the groups there are now that he could get together with
local better                                        -- how many pieces of each are better than his (Upgrades.lua)

-- Before a page's rows are made: who is up for something is looked at once for all of them. pve: of dungeons and raids.
function PlaceRows.Fresh(pve)
    near, better = ns.Wants("numbers") and ns.Queue.Near(pve) or ns.EMPTY, nil
end

-- A row of one of them: { place, …: as Rows.Place has it }, with who is up for it under the first line of what Tell gives;
-- page: the key of its own page, nil for none; key: what they are up for, where that is not the place itself.
local function Row(its, Tell, page, key)
    local place = its.place
    key = key or place
    its.up = #GroupRows.Up(near, key)
    its.Tip = function()
        local lines = Tell()
        for i, one in ipairs(GroupRows.Up(near, key)) do table.insert(lines, 1 + i, one) end
        return lines
    end
    its.Click = page and function() ns.Go(page, { place = place }) end
    return Rows.Place(its)
end

local function Some(many) return (many or 0) > 0 and ns.Thousands(many) or nil end
local function Small(words) return W.SMALL:format(words) end

------------------------------------------------------------------ battlegrounds, the world, the quests

-- "December 18", the day the log began.
function PlaceRows.Began() return Dates.Date(Game.DayOf(ns.char.since or Game.Time())) end

-- How a battleground's side thinks of him, and how far that is to the next: "Honored", "7,320 / 12,000"; nil for none.
function PlaceRows.Standing(key)
    local force = Game.Reputation(key)
    if not force then return nil end
    if force.of <= 0 then return { W.REPUTATION, force.word } end
    return { force.word, W.PART:format(ns.Thousands(force.have), ns.Thousands(force.of)) }
end

-- its: what PageTotals.Summary has of it.
function PlaceRows.TellField(its)
    local lines, wins, losses = { its.name, long = true }, CareerTotals.Games(its)
    if its.key == Game.POINTLESS then
        lines[2] = { W.POINTS, W.NONE }
    elseif its.points > 0 then
        lines[2] = { W.POINTS, ns.Thousands(its.points) }
    end
    local marks = Game.Marks(Game.MARKS[its.key]) or 0
    if marks > 0 then lines[#lines + 1] = { W.MARKS, ns.Thousands(marks) } end
    lines[#lines + 1] = PlaceRows.Standing(its.key)
    -- What there was since the log began, where that is not all.
    if its.won + its.lost > 0 and its.won + its.lost < wins + losses then
        lines[#lines + 1] = { W.SINCE:format(PlaceRows.Began()), Totals.Score(its.won, its.lost) }
    end
    if its.left > 0 then lines[#lines + 1] = { W.LEFT, ns.Thousands(its.left) } end
    if Game.CallToArms()[its.key] then lines[#lines + 1] = { W.CALLED .. ": " .. W.CALLED_TIP, tone = Look.GOLD } end
    return lines
end

-- What stands in the place of the games won and lost where there are none of either: how many there were, a draw or such
-- whose end nobody told; else how many were left early; else that there was none.
local function Instead(its)
    local played = its.games - its.left
    if played > 0 then return played == 1 and W.ONE_GAME or W.MANY_GAMES:format(ns.Thousands(played)) end
    return its.left > 0 and W.MANY_LEFT:format(its.left) or W.UNPLAYED
end
function PlaceRows.Record(its)
    local wins, losses = CareerTotals.Games(its)
    return wins + losses > 0 and Style.Record(wins, losses) or Small(Instead(its))
end

function PlaceRows.Field(its)
    local called = Game.CallToArms()[its.key]
    return Row({ place = its.key, name = its.short, sub = called and W.CALLED or nil, subtone = Style.GOLD,
        high = 70, gap = 9, big = PlaceRows.Record(its), right = Some(its.honor) },
        function() return PlaceRows.TellField(its) end,
        Game.IsField(its.key) and "field" or nil)
end

function PlaceRows.World(its)
    local kills = PageTotals.InWorld(its.kills)
    return Row({ place = Game.WORLD, name = W.WORLD, high = 70, gap = 9, right = Some(its.honor),
        big = kills > 0 and W.SO_KILLED[kills == 1 and 1 or 2]:format(ns.Thousands(kills)) or Small(W.NONE_YET) }, function()
            local lines, died, won, lost = { W.WORLD }, 0, CareerTotals.Duels()
            for _, one in ipairs(PageTotals.Places()) do died = died + one.deaths end
            if kills + died > 0 then lines[2] = { W.KILLS_DEATHS, Totals.Score(kills, died) } end
            if won + lost > 0 then lines[#lines + 1] = { W.DUELS, Totals.Score(won, lost) } end
            if not lines[2] then lines[2], lines.long = W.WORLD_TIP, true end
            return lines
        end, "world")
end

-- Who is up for the same week of the Field of Honor as he is at stands there with it.
function PlaceRows.Quests(its)
    local week = PvpQuests.Current()
    return Row({ place = "quest", name = W.QUESTS, high = 70, gap = 9, right = Some(its.honor),
        big = W.OUT_OF:format(its.weeks, Game.WEEKS) }, function()
            local open, late, done = PvpQuests.Once()
            local lines = { W.QUESTS, { W.WEEKLY, W.OF:format(its.weeks, Game.WEEKS) } }
            local all = #open + late + #done
            if all > 0 then lines[3] = { W.ONE_TIMES, W.OF:format(#done, all) } end
            if its.points > 0 then lines[#lines + 1] = { W.POINTS, ns.Thousands(its.points) } end
            local earlier, day = PageTotals.Earlier()
            if PageTotals.Gave(earlier) then lines[#lines + 1] = { W.BEFORE:format(day), PageTotals.Gave(earlier) } end
            return lines
        end, "quests", week and "week:" .. week.week or nil)
end

------------------------------------------------------------------ dungeons and raids

-- "Tuesday, 8:00 AM": when a raid's bosses are back; brief: only the day.
function PlaceRows.Resets(lock, brief)
    local day = date("%A", lock.reset)
    return brief and day or W.AT_CLOCK:format(day, Dates.Clock(lock.reset))
end

-- How many of its pieces are better than what he wears; nil for none, and while the game has yet to tell.
function PlaceRows.Upgrades(its)
    if better == nil then better = Upgrades.Upgrades() or false end
    return better and better[its.key]
end

-- All there is of one, for its own page too.
function PlaceRows.TellRun(its)
    local lines, sum, lock = { Dungeons.Name(its.key) }, RunTotals.Of(its.key), Lockouts.Of(its.key)
    local cleared = RunTotals.Cleared(its.key)
    lines[2] = { Dungeons.Levels(its) }
    if its.many ~= Dungeons.PARTY then lines[3] = { W.PLAYERS, tostring(its.many) } end
    if cleared > 0 then lines[#lines + 1] = { W.CLEARED, ns.Thousands(cleared) } end
    if sum and sum.best then lines[#lines + 1] = { W.BEST_TIME, ns.RunText.Clock(sum.best) } end
    if sum and sum.timed > 1 then lines[#lines + 1] = { W.AVERAGE_TIME, ns.RunText.Clock(sum.seconds / sum.timed) } end
    local upgrades = PlaceRows.Upgrades(its)
    if upgrades then lines[#lines + 1] = { W.UPGRADES_FOR, tostring(upgrades) } end
    if sum and sum.last then lines[#lines + 1] = { W.LAST_IN, Dates.On(sum.last) } end
    if lock then lines[#lines + 1] = { W.RESETS_ON, PlaceRows.Resets(lock) } end
    return lines
end

-- A raid: how many of its bosses are dead this week; else, where nobody gets in without an attunement he lacks, how far he
-- is with that.
function PlaceRows.Raid(its)
    local lock, need = Lockouts.Of(its.key), Attunements.For(its.key)
    local right = Small(W.NOT_ENTERED)
    if lock and its.usual == 1 then
        right = Small(W.BOSS_DEAD)
    elseif lock then
        right = W.OUT_OF:format(lock.dead, math.max(lock.of, lock.dead))
    elseif need and need.its.all and not need.had then
        right = W.TO_ATTUNE:format(need.done, need.of)
    end
    return Row({ place = its.key, name = Dungeons.Name(its.key, true), high = 62, gap = 8, right = right },
        function() return PlaceRows.TellRun(its) end, "dungeon")
end

-- A dungeon; all: in the list of all of them, where its upgrades stand in the place of its gold.
function PlaceRows.Dungeon(its, all)
    local cleared, sum = RunTotals.Cleared(its.key), RunTotals.Of(its.key)
    local ahead = ns.Character.Level() < its.low
    local right
    if all then
        right = ahead and Small(W.AT_LEAST:format(its.low)) or Some(PlaceRows.Upgrades(its))
    elseif sum and sum.gold > 0 then
        right = Look.Gold(sum.gold / sum.golden)
    elseif cleared == 0 then
        right = Small(W.FOR_LEVEL:format(select(2, Dungeons.Levels(its))))
    end
    return Row({ place = its.key, name = Dungeons.Name(its.key, true), high = all and 41 or 46, gap = all and 5 or 7,
        wide = all and 70 or nil, size = all and Style.NAME or nil, big = Some(cleared), right = right,
        tone = ahead and Style.LOW or nil }, function() return PlaceRows.TellRun(its) end, "dungeon")
end
