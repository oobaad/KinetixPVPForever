local _, ns = ...

-- What the game tells: the honor on hand, the rank and its points, the season, honorable kills, reputations and marks, a
-- match and its scoreboard, where the player stands, the day and the week, what a quest gives, and where a piece of its art
-- is. Every call is the client's own (WoW Forever 1.60.1), named as in its interface code's documentation, and asked so that
-- one that is missing or fails reads as "not told".

local Game = {}
ns.Game = Game
local Number, W = ns.Number, ns.W

Game.HONOR, Game.POINTS = 1792, 3468     -- the currencies: honor, Rank Points
Game.RANK = 3473                         -- the rank itself, kept as a currency too
local RANKS = 2800                       -- the faction of the PvP ranks: its levels are the ranks, its points Rank Points
Game.LAST = 14                           -- the highest rank
local ARENA, RING, VALE = 1741, 2177, 33 -- the Gurubashi Arena's numbers among the game's areas, and its zone's
local WEEK, DAY, HOUR = 604800, 86400, 3600
local DAWN = 4                           -- the hour a day of the log begins at
local ZONE = 3                           -- a map of a zone's size

-- What a quest gives in honor and in Rank Points, for the quests known to give any (read from the game's own answers,
-- 2026-12-18): what stands in where the game tells nothing of a quest handed in long ago. The Field of Honor's first
-- eight weeks, then the battlegrounds' quests.
local GIVES = {
    [96912] = { 300, 500 }, [96913] = { 300, 500 }, [96914] = { 300, 500 }, [96915] = { 300, 750 },
    [96916] = { 300, 750 }, [96917] = { 300, 750 }, [96918] = { 300, 750 }, [96919] = { 300, 1000 },
    [8367] = { 500, 0 }, [8388] = { 500, 0 },
    [8369] = { 75, 0 }, [8387] = { 75, 0 },
    [8370] = { 20, 0 }, [8429] = { 50, 0 }, [8438] = { 50, 0 }, [98891] = { 50, 0 },
    [8430] = { 100, 0 }, [8435] = { 100, 0 }, [8439] = { 100, 0 }, [8443] = { 100, 0 }, [98893] = { 100, 0 },
    [98894] = { 100, 0 }, [98908] = { 100, 0 }, [98919] = { 100, 0 },
}
Game.GIVES = GIVES
-- The weeks of the Field of Honor, a quest each, whose numbers follow one another.
local WEEK_ONE = 96912
Game.WEEKS = 10

-- The marks of honor a battleground gives, by the game's number for it: the items' numbers. 2996 is Warsong Gulch in the
-- snow.
local MARKS = { ["bg:489"] = 20558, ["bg:2996"] = 20558, ["bg:529"] = 20559, ["bg:30"] = 20560, ["bg:2997"] = 274895 }
Game.MARKS = MARKS
-- Those a battleground is fought for, by the numbers of their reputation: the Horde's and the Alliance's.
local FORCES = { ["bg:489"] = { 889, 890 }, ["bg:2996"] = { 889, 890 }, ["bg:529"] = { 510, 509 }, ["bg:30"] = { 729, 730 },
    ["bg:2997"] = { 2798, 2799 } }
local BEST = 8                           -- the level of the best reputation
Game.BEST = BEST
-- The battlegrounds ever played and ever won, among the game's statistics.
local PLAYED, WON = 839, 840
-- The battlegrounds in the order they stand in on every page, by their keys; one that has two keys, as Warsong Gulch in the
-- snow, by the first of them; their names where the game tells none; and the game's numbers for what one queues for.
Game.FIELDS = { "bg:489", "bg:529", "bg:30", "bg:2997" }
local SAME = { ["bg:2996"] = "bg:489" }
local ENGLISH = { ["bg:489"] = "Warsong Gulch", ["bg:529"] = "Arathi Basin", ["bg:30"] = "Alterac Valley",
    ["bg:2997"] = "Darkspear Islands" }
local QUEUES = { [1] = "bg:30", [2] = "bg:489", [3] = "bg:529", [1157] = "bg:2997" }
-- How many of one group can queue for a battleground together, and the lowest level it takes (the game's own table); the
-- same of each dungeon and raid (Dungeons.lua), and of the weeks of the Field of Honor (PvpQuests.lua). open: it is out in
-- the world, where no such number means anything.
Game.ROOMS = { ["bg:489"] = { 10, 10 }, ["bg:529"] = { 15, 20 }, ["bg:30"] = { 5, 51 }, ["bg:2997"] = { 15, 30 },
    world = { 40, 1, open = true } }
-- What one can be up for at any time: the battlegrounds, and World PVP, which has no queue. LOOKS: with the ten weeks of
-- the Field of Honor, each by a key of its own, "week:8"; one is at one of them at a time.
Game.WORLD = "world"
Game.UPS = { "bg:489", "bg:529", "bg:30", "bg:2997", Game.WORLD }
Game.LOOKS = {}
for i, key in ipairs(Game.UPS) do Game.LOOKS[i] = key end
for week = 1, Game.WEEKS do Game.LOOKS[#Game.LOOKS + 1] = "week:" .. week end
function Game.QuestWeek(key) return key and tonumber(key:match("^week:(%d+)$")) end
-- The battleground whose matches give no Rank Points: Alterac Valley.
Game.POINTLESS = "bg:30"
-- The Rank Points a game won gives, and one lost: in the others, and in the week's Call to Arms battleground.
Game.WIN, Game.CALLED_WIN = 100, 150
local LOSS, CALLED_LOSS = 25, 35

-- fn(...), its first three answers; nothing where there is no such call or it fails.
local function Ask(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c = pcall(fn, ...)
    if ok then return a, b, c end
end
-- The same with all of them.
function Game.All(fn, ...)
    local function Pass(ok, ...)
        if ok then return ... end
    end
    if type(fn) == "function" then return Pass(pcall(fn, ...)) end
end

local function Text(value)
    if ns.Hidden(value) or type(value) ~= "string" or value == "" then return nil end
    return value
end
Game.Ask, Game.Text = Ask, Text

------------------------------------------------------------------ the chat

-- Whether the game holds the chat back: in a dungeon or raid, and as long as a battleground goes on. It sends nothing for an
-- addon then, hidden messages neither, and hides from it what is said.
function Game.Held() return Ask(C_ChatInfo and C_ChatInfo.InChatMessagingLockdown) == true end
-- fn() once it does not: at once, or as that ends, all who wait for it in their turn. The game tells of each change, but not
-- yet how it stands: it is looked at a moment later, and every few seconds besides as long as somebody waits.
local LOOK = 5
local waits, looks = {}, false
local function Look()
    if not waits[1] or Game.Held() then return end
    local all = waits
    waits = {}
    for _, fn in ipairs(all) do ns.Safe(fn)() end
end
local function Watch()
    if looks then return end
    looks = true
    ns.After(LOOK, function()
        looks = false
        Look()
        if waits[1] then Watch() end
    end)
end
function Game.Free(fn)
    if not Game.Held() then return fn() end
    waits[#waits + 1] = fn
    Watch()
end
ns.On({ "ADDON_RESTRICTION_STATE_CHANGED" }, function() if waits[1] then ns.After(0.1, Look) end end)

------------------------------------------------------------------ honor, rank, kills

-- The honor on hand, the most that can be held (0: no such limit told) and its picture; nil where none is told.
function Game.Honor()
    local info = Ask(C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo, Game.HONOR)
    if type(info) ~= "table" then return nil end
    return Number(info.quantity), Number(info.maxQuantity) or 0, info.iconFileID
end

-- The rank: { rank, points and need (into it, and for the next), limit (the rank this week stops at, 0: none told),
-- total (the season's Rank Points: those of the ranks behind and the points into this one; nil where not told) }. nil
-- where the game tells none.
function Game.Rank()
    local info = Ask(C_MajorFactions and C_MajorFactions.GetMajorFactionProgressionInfo, RANKS)
    if type(info) ~= "table" then return nil end
    local rank, points = Number(info.renownLevel), Number(info.renownReputationEarned)
    if not (rank and points) then return nil end
    local behind = rank <= 0 and 0 or Number(Ask(C_MajorFactions.GetTotalReputationForRenownLevel, RANKS, rank))
    return { rank = rank, points = points, need = Number(info.renownLevelThreshold) or 0,
        limit = Number(info.currentWeekProgressiveMaxLevel) or 0, total = behind and behind + points or nil }
end

-- A rank's title, as the game's own rank page finds it ("Sergeant"); "Rank 3" where the game has none. alliance: of that
-- side, for another player; his own by default.
function Game.RankName(rank, alliance)
    local first, mine = Enum and Enum.PvPRanks and Enum.PvPRanks.Rank_1 or 5, alliance == nil
    if mine then alliance = Game.Alliance() end
    local key = "PVP_RANK_" .. (first + rank - 1) .. "_" .. (alliance and 1 or 0)
    local name = Text(Ask(GetText, key, mine and (Ask(UnitSex, "player")) or nil))
    if name == key then name = nil end
    return name or Text(_G[key]) or W.RANK:format(rank)
end

-- The Rank Points a rank takes in all; nil where the game does not tell.
function Game.RankTotal(rank)
    local total = Number((Ask(C_MajorFactions and C_MajorFactions.GetTotalReputationForRenownLevel, RANKS, rank)))
    return total and total > 0 and total or nil
end

-- Where so many Rank Points of a season stand: the rank, the points into it, and those it takes from there to the next, 0 at
-- the highest. nil where the game does not tell.
function Game.RankAt(total)
    local rank, behind = 0, 0
    while rank < Game.LAST do
        local needs = Game.RankTotal(rank + 1)
        if not needs then return nil end
        if needs > total then return rank, total - behind, needs - behind end
        rank, behind = rank + 1, needs
    end
    return rank, total - behind, 0
end

-- What a rank unlocks, in the words of the game's own rank page: { words, icon } each. The same words stand once: the two
-- sides' mounts have them.
function Game.RankGifts(rank)
    local list = Ask(C_MajorFactions and C_MajorFactions.GetRenownRewardsForLevel, RANKS, rank)
    local gifts, known = {}, {}
    for _, reward in ipairs(type(list) == "table" and list or ns.EMPTY) do
        local words = Text(reward.description)
        if words and not known[words] then
            known[words] = true
            gifts[#gifts + 1] = { words = words, icon = reward.icon }
        end
    end
    return gifts
end

-- The highest rank each week of a season lets one have, from its first on (the client's own table, read on 2026-12-20).
local WEEKLY = { 3, 5, 6, 7, 8, 9, 11, 12, 13, 14 }

-- The day a rank opens that this week still stops before, by the player's calendar (Game.Today), and by how far this week
-- lets one come; nil for one that is open, and where the game's limit is none of those known.
function Game.Opens(rank)
    local its, now, first = Game.Rank(), nil, nil
    if not its or rank <= its.limit then return nil end
    for week, most in ipairs(WEEKLY) do
        if most == its.limit then now = week end
        if most >= rank then first = first or week end
    end
    return now and first and Game.Today(Game.Week() + (first - now) * WEEK) or nil
end

-- The day the season ends, by the player's calendar; nil where the game does not tell.
function Game.SeasonEnds()
    local left = Number((Ask(C_SeasonInfo and C_SeasonInfo.GetTimeUntilCurrentPVPSeasonEnd)))
    return left and left > 0 and Game.Today(Game.Time() + left) or nil
end

-- Whether so many Rank Points are all this week lets one have: the rank it stops at is reached.
function Game.AtLimit(total)
    local rank = Game.Rank()
    local most = rank and rank.limit > 0 and Game.RankTotal(rank.limit)
    return most and total and total >= most or false
end

-- The number of the season the Rank Points are of; nil where none is told.
function Game.Season()
    local number = Number((Ask(GetCurrentArenaSeason)))
    return number and number > 0 and number or nil
end

function Game.Alliance() return Ask(UnitFactionGroup, "player") == "Alliance" end

-- All honorable kills there ever were; nil where not told.
function Game.Kills() return Number((Ask(GetPVPLifetimeStats))) end

-- A figure of the game's own statistics, by its number there; nil where it has none.
function Game.Statistic(number)
    local text = Text(Ask(GetStatistic, number))
    return text and tonumber((text:gsub("%D", ""))) or nil
end

-- Whether they are there: some time after logging in, and not all at once with the rest. One of them everybody has.
local COUNTED = 1197
function Game.Counted() return Game.Statistic(COUNTED) ~= nil end

-- What it counts of each battleground, by the numbers of those statistics.
Game.COUNTS = {
    ["bg:489"] = { played = 52, won = 105, kills = 1115, blows = 1497, deaths = 56, flags = 395, returned = 586 },
    ["bg:529"] = { played = 55, won = 51, kills = 1114, blows = 1496, deaths = 59, bases = 64348, held = 64349 },
    ["bg:30"] = { played = 53, won = 49, kills = 1113, blows = 1495, deaths = 57, towers = 394, guarded = 393 },
    ["bg:2997"] = { played = 64179, won = 64176, kills = 64180, blows = 64181, deaths = 64182, flags = 64352,
        bases = 64350, held = 64351 },
}
-- How many games of a battleground were ever won, and played; nil for none. And the kills there ever were in it; nil where
-- the game does not tell.
function Game.GamesOf(key)
    local its = Game.COUNTS[key]
    local played = its and Game.Statistic(its.played) or 0
    if played > 0 then return Game.Statistic(its.won) or 0, played end
end
function Game.KillsIn(key) return Game.COUNTS[key] and Game.Statistic(Game.COUNTS[key].kills) end

-- His experience, and how much the next level takes; nil at the highest one.
function Game.Experience()
    local have, of = Number((Ask(UnitXP, "player"))), Number((Ask(UnitXPMax, "player")))
    local level = Number((Ask(UnitLevel, "player"))) or 0
    if not (have and of) or of <= 0 or level >= 60 then return nil end
    return math.min(have, of), of
end

-- The average level of what he wears, whole, as the game counts it; and that with the best of what is in his bags; nil where
-- it does not tell.
function Game.GearLevel()
    local most, worn = Ask(GetAverageItemLevel)
    most, worn = Number(most), Number(worn)
    if not worn or worn < 1 then return nil end
    return math.floor(worn + 0.5), math.floor(math.max(most or 0, worn) + 0.5)
end

-- The gold he has, whole.
function Game.Gold() return math.floor((Number((Ask(GetMoney))) or 0) / 10000) end

-- Whether the game shows him letters where others see a color or a coin, by its own setting for that.
function Game.Letters() return Text(Ask(C_CVar and C_CVar.GetCVar, "colorblindMode")) == "1" end

-- How many battlegrounds were ever played and ever won, by the game's statistics; nil where they have nothing.
function Game.Battles()
    local played, won = Game.Statistic(PLAYED), Game.Statistic(WON)
    if played and won then return played, won end
end

-- The game's word for a standing, by its level (1 to 8), as it says it of a man or a woman.
function Game.StandingName(level)
    local label = "FACTION_STANDING_LABEL" .. level
    local word = Text(Ask(GetText, label, (Ask(UnitSex, "player"))))
    if word == label then word = nil end
    return word or Text(_G[label])
end

-- What a faction thinks of him, by its number: { level (1 to 8), word (its name), have, of (so far into it, out of so much;
-- none at the end, whatever the game still counts there), name and id (the faction's) }. nil where the game does not tell.
function Game.Faction(id)
    local info = Ask(C_Reputation and C_Reputation.GetFactionDataByID, id)
    if type(info) ~= "table" then return nil end
    local level, stands = Number(info.reaction), Number(info.currentStanding)
    local from, to = Number(info.currentReactionThreshold), Number(info.nextReactionThreshold)
    if not (level and stands and from and to) then return nil end
    local of = level < BEST and math.max(0, to - from) or 0
    return { level = level, word = Game.StandingName(level), have = math.max(0, stands - from), of = of,
        name = Text(info.name), next = level < BEST and Game.StandingName(level + 1) or nil, id = id }
end

-- The same of those a battleground is fought for, by its key.
function Game.Reputation(key)
    local force = FORCES[key]
    return force and Game.Faction(force[Game.Alliance() and 2 or 1])
end

-- What those a battleground is fought for think of him in all, as the game counts it: the figure that goes up with whatever
-- he gains, however well they think of him already. nil where the game does not tell.
function Game.Esteem(key)
    local force = FORCES[key]
    local info = force and Ask(C_Reputation and C_Reputation.GetFactionDataByID, force[Game.Alliance() and 2 or 1])
    return type(info) == "table" and Number(info.currentStanding) or nil
end

-- The battleground a faction is fought for, by the faction's number, either side's; nil for any other.
function Game.ForceField(id)
    for key, force in pairs(FORCES) do
        if not SAME[key] and (force[1] == id or force[2] == id) then return key end
    end
end

-- A faction's name as the game tells it, by its number; nil where it does not.
function Game.ForceName(id)
    local info = Ask(C_Reputation and C_Reputation.GetFactionDataByID, id)
    return type(info) == "table" and Text(info.name) or nil
end

------------------------------------------------------------------ the character

function Game.Name() return Text(Ask(UnitName, "player")) end

-- His race, by the game's number for it, and his sex: 2 a man, 3 a woman.
function Game.Body()
    local _, _, race = Ask(UnitRace, "player")
    return Number(race), Number((Ask(UnitSex, "player")))
end

-- Whether the game speaks English, in which a battleground's name may be shortened to its first word.
function Game.English()
    local tongue = Text(Ask(GetLocale))
    return tongue ~= nil and tongue:sub(1, 2) == "en"
end

------------------------------------------------------------------ a match

-- The side the player is on in the match, as the match names its winner; whether the match is over, who won it, and how
-- many seconds it took (nil where not told).
function Game.Side() return Number((Ask(GetBattlefieldArenaFaction))) end
function Game.MatchOver() return Ask(C_PvP and C_PvP.IsMatchComplete) == true end
function Game.MatchWinner() return Number((Ask(C_PvP and C_PvP.GetActiveMatchWinner))) end
function Game.MatchSeconds()
    local seconds = Number((Ask(C_PvP and C_PvP.GetActiveMatchDuration)))
    return seconds and seconds > 0 and seconds or nil
end

-- What the game tells of each battleground one can queue for, by its key (GetBattlegroundInfo).
local function Queues()
    local found = {}
    for number = 1, Number((Ask(GetNumBattlegroundTypes))) or 0 do
        local info = Ask(C_PvP and C_PvP.GetBattlegroundInfo, number)
        local key = type(info) == "table" and QUEUES[Number(info.battlegroundID) or 0]
        if key then found[key] = info end
    end
    return found
end

-- The days from January 1, 1970 to a date, counted in years from March to February, the odd day at their end.
local function Days(year, month, day)
    if month < 3 then year, month = year - 1, month + 12 end
    return 365 * year + math.floor(year / 4) - math.floor(year / 100) + math.floor(year / 400)
        + math.floor((153 * month - 457) / 5) + day - 719469
end

-- The realm's own clock, as the game's calendar has it: the seconds since January 1, 1970 as they would be if it were the
-- time in London; nil where the game tells none.
local function Realm()
    local at = Ask(C_DateAndTime and C_DateAndTime.GetCurrentCalendarTime)
    if type(at) ~= "table" then return nil end
    local year, month, day = Number(at.year), Number(at.month), Number(at.monthDay)
    local hour, minute = Number(at.hour), Number(at.minute)
    if not (year and month and day and hour and minute) then return nil end
    return Days(year, month, day) * DAY + hour * HOUR + minute * 60
end

-- The week's Call to Arms by the game's own table of holidays (Holidays 1840 to 1842): Darkspear Islands from April 21,
-- 2026, eight in the morning by the realm's clock, for a week; Arathi Basin the week after, Warsong Gulch the one after
-- that; and so on by turns.
local TURNS, TURNS_FROM = { "bg:2997", "bg:529", "bg:489" }, Days(2026, 4, 21) * DAY + 8 * HOUR

-- The battlegrounds whose games over since a moment gave what one in the Call to Arms battleground does: 150 Rank Points
-- won, 35 lost; what a game gives comes at its end. nil for none. The log goes by time, the moments some of its entries
-- begin at less than a day out of turn.
local function Shown(since)
    local log, found = ns.char and ns.char.log or ns.EMPTY, nil
    for number = #log, 1, -1 do
        local entry = log[number]
        if entry.at < since - DAY then break end
        local points = not entry.limit and (entry.till or entry.at) >= since and entry.points
        local field = points and Game.IsField(entry.key) and Game.Field(entry.key)
        if field and field ~= Game.POINTLESS and (entry.result == "won" and points == Game.CALLED_WIN
            or entry.result == "lost" and points == CALLED_LOSS) then
            found = found or {}
            found[field] = true
        end
    end
    return found
end

-- The battlegrounds there is a Call to Arms for this week, by their keys: as the game tells it, where it does; else as the
-- games since the week's began showed it, one having given the Call to Arms' Rank Points; else by the game's own table of
-- holidays. Its week begins with the table's, by the realm's clock; with the weekly reset where the game tells no clock.
function Game.CallToArms()
    local called = {}
    for key, info in pairs(Queues()) do called[key] = info.isHoliday == true or nil end
    if next(called) then return called end
    local realm = Realm()
    local shown = Shown(realm and Game.Time() - (realm - TURNS_FROM) % WEEK or Game.Week())
    if shown then return shown end
    if realm and realm >= TURNS_FROM then called[TURNS[math.floor((realm - TURNS_FROM) / WEEK) % #TURNS + 1]] = true end
    return called
end

-- The Rank Points a battleground's games give this week, won and lost; nil for the one that gives none.
function Game.PointsFor(key)
    if key == Game.POINTLESS then return nil end
    if Game.CallToArms()[key] then return Game.CALLED_WIN, CALLED_LOSS end
    return Game.WIN, LOSS
end

-- A battleground's key, the one it is summed up by; and its name, as the log has it from the game or as the game tells it
-- of one never played.
function Game.Field(key) return SAME[key] or key end
function Game.FieldName(key)
    if key == Game.WORLD then return W.WORLD end
    if ns.Dungeons.Is(key) then return ns.Dungeons.Name(key) end
    if Game.QuestWeek(key) then return W.WEEK_LONG:format(Game.QuestWeek(key)) end
    if ns.char.names[key] then return ns.char.names[key] end
    local info = Queues()[key]
    return info and Text(info.name) or ENGLISH[key]
end

-- The battleground of a name, as the game calls it where one queues for it or stands in it; nil for any other. The game is
-- asked for their names until it has told them all.
local called, all = {}, false
function Game.FieldCalled(name)
    if not name then return nil end
    if not all then
        all = true
        local told = Queues()
        for _, key in ipairs(Game.FIELDS) do
            local its = told[key] and Text(told[key].name)
            called[its or ENGLISH[key]], called[ENGLISH[key]] = key, key
            all = all and its ~= nil
        end
    end
    if called[name] then return called[name] end
    for _, key in ipairs(Game.FIELDS) do
        if ns.char.names[key] == name then return key end
    end
end

-- Which of a battleground's ranges of levels one is in: only those of the same one can queue for it together. nil below
-- its lowest. Alterac Valley has one range, the others one for every ten levels, and 60 for itself; the world has one, and
-- so has each dungeon and raid, and each week of the Field of Honor.
function Game.Range(key, level)
    local room = Game.ROOMS[key]
    if not (room and level) or level < room[2] then return nil end
    return Game.IsField(key) and key ~= Game.POINTLESS and math.floor(level / 10) or 1
end

-- The battlegrounds he is in the queue for, or in now: { key, waited (how many seconds), average (how long the game
-- expects it to take, nil where it does not tell), turn (it is his turn: he can enter), together (he is in the queue with
-- his group), inside } each, in the game's order.
local function Status(i)
    local ok, status, name, _, _, _, _, _, _, together = pcall(GetBattlefieldStatus, i)
    if ok then return status, name, together == true end
end
function Game.Queued()
    local list = {}
    for i = 1, Number((Ask(GetMaxBattlefieldID))) or 0 do
        local status, name, together = Status(i)
        local key = (status == "queued" or status == "confirm" or status == "locked" or status == "active")
            and Game.FieldCalled(Text(name))
        if key then
            local average = Number((Ask(GetBattlefieldEstimatedWaitTime, i))) or 0
            list[#list + 1] = { key = key, waited = math.floor((Number((Ask(GetBattlefieldTimeWaited, i))) or 0) / 1000),
                average = average > 0 and math.floor(average / 1000) or nil, turn = status == "confirm",
                together = together, inside = status == "active" }
        end
    end
    return list
end

-- The same in one line, as the game tells it, for the notes: "queued bg:489, confirm bg:529"; "none" where he is in none. A
-- queue for none of these battlegrounds is there by its name.
function Game.QueueLine()
    local parts = {}
    for i = 1, Number((Ask(GetMaxBattlefieldID))) or 0 do
        local status, name = Status(i)
        status, name = Text(status), Text(name)
        if status and status ~= "none" then
            parts[#parts + 1] = status .. " " .. (Game.FieldCalled(name) or name or "?")
        end
    end
    return parts[1] and table.concat(parts, ", ") or "none"
end

-- How a match ended for the player: "won", "lost" or "draw"; nil where its winner or the player's side is not told.
function Game.Result(winner, side)
    if not (winner and side) then return nil end
    return winner == side and "won" or winner == (side + 1) % 2 and "lost" or "draw"
end

-- The player's own line of the match's scoreboard: { blows, deaths, damage, healing, kills, honor, stats }; the stats are
-- what the battleground counts besides (flags, bases), in the game's order, { id, name, figure } each. nil where none is
-- told: until the match is over the game keeps it from addons.
function Game.Score()
    local info = Ask(C_PvP and C_PvP.GetScoreInfoByPlayerGuid, (Ask(UnitGUID, "player")))
    if ns.Hidden(info) or type(info) ~= "table" then return nil end
    local blows, deaths = Number(info.killingBlows), Number(info.deaths)
    if not (blows and deaths) then return nil end
    local stats = {}
    for _, stat in ipairs(type(info.stats) == "table" and info.stats or ns.EMPTY) do
        local id, figure = Number(stat.pvpStatID), Number(stat.pvpStatValue)
        if id and figure then
            stats[#stats + 1] = { id = id, name = Text(stat.name), figure = figure, order = Number(stat.orderIndex) or 0 }
        end
    end
    table.sort(stats, function(a, b)
        if a.order ~= b.order then return a.order < b.order end
        return a.id < b.id
    end)
    return { blows = blows, deaths = deaths, damage = Number(info.damageDone), healing = Number(info.healingDone),
        kills = Number(info.honorableKills), honor = Number(info.honorGained), stats = stats }
end

-- The player's place among all players of the match by what they did, as the scoreboard lists them now: { damage, healing,
-- of }, healing nil where the player healed nothing, of how many players there are. nil as long as not every line is told:
-- until the match is over the game keeps them from addons. nil too where it lists one side alone, and then which one. And
-- the lines of his own side, as the game has them; nil where none are told.
local function Listed()
    local own = Ask(C_PvP and C_PvP.GetScoreInfoByPlayerGuid, (Ask(UnitGUID, "player")))
    if ns.Hidden(own) or type(own) ~= "table" then return nil end
    local damage, healing = Number(own.damageDone), Number(own.healingDone)
    if not (damage and healing) then return nil end
    local place, sides, mine = { damage = 1, healing = healing > 0 and 1 or nil, of = 0 }, {}, {}
    for number = 1, Number((Ask(GetNumBattlefieldScores))) or 0 do
        local line = Ask(C_PvP.GetScoreInfo, number)
        if ns.Hidden(line) or type(line) ~= "table" then return nil end
        local its, healed, side = Number(line.damageDone), Number(line.healingDone), Number(line.faction)
        if not (its and healed and side) then return nil end
        place.of, sides[side] = place.of + 1, true
        if side == Number(own.faction) then mine[#mine + 1] = line end
        if its > damage then place.damage = place.damage + 1 end
        if place.healing and healed > healing then place.healing = place.healing + 1 end
    end
    mine = mine[1] and mine or nil
    if sides[0] and sides[1] then return place, nil, mine end
    return nil, sides[0] and 0 or sides[1] and 1 or nil, mine
end

-- The same of both sides. Its window has a list of all and one of either side, and what was picked there last, be it in a
-- match before, holds for what the game tells (SetBattlefieldScoreFaction): where one side stands alone all are listed for a
-- moment, and that one again after. whole: whether this may be done; it brings the event the scoreboard has news with. And
-- the lines of his own side.
local ALL = { false, -1 }
local turning = false
function Game.Standing(whole)
    local place, alone, lines = Listed()
    if place or not alone or not whole or turning then return place, lines end
    turning = true
    for _, both in ipairs(ALL) do
        Ask(SetBattlefieldScoreFaction, both or nil)
        local more
        place, _, more = Listed()
        lines = more or lines
        if place then break end
    end
    Ask(SetBattlefieldScoreFaction, place and alone or nil)
    turning = false
    return place, lines
end
-- How many lines it lists, and of which side alone, where that is so: kept where no place is found, to learn why.
function Game.ListedNow()
    local _, alone = Listed()
    return Number((Ask(GetNumBattlefieldScores))) or 0, alone
end

-- Asks the game for the scoreboard; it comes with UPDATE_BATTLEFIELD_SCORE.
function Game.LoadScore() Ask(RequestBattlefieldScoreData) end

-- How many marks of an item's number the player has, in the bags and in the bank; nil where the game does not tell.
function Game.Marks(item)
    return item and Number((Ask(C_Item and C_Item.GetItemCount, item, true))) or nil
end

-- What the game's lines at the top of the screen say, in one: there a battleground has its score. Kept with the match's
-- end, the score read out of it.
function Game.Top()
    local lines, words = C_UIWidgetManager or ns.EMPTY, {}
    local set = Number((Ask(lines.GetTopCenterWidgetSetID)))
    local list = set and Ask(lines.GetAllWidgetsBySetID, set)
    for _, its in ipairs(type(list) == "table" and list or ns.EMPTY) do
        local id = Number(its.widgetID)
        local bars = id and Ask(lines.GetDoubleStatusBarWidgetVisualizationInfo, id)
        local line = id and Ask(lines.GetIconAndTextWidgetVisualizationInfo, id)
        local word = tostring(id) .. " (" .. tostring(Number(its.widgetType)) .. ")"
        if type(bars) == "table" then
            word = word .. (" %s of %s, %s of %s"):format(tostring(Number(bars.leftBarValue)),
                tostring(Number(bars.leftBarMax)), tostring(Number(bars.rightBarValue)), tostring(Number(bars.rightBarMax)))
        end
        if type(line) == "table" then word = word .. " " .. (Text(line.text) or "no words") end
        words[#words + 1] = word
    end
    return table.concat(words, "; ")
end

-- The final score in what those lines said (Game.Top), the player's side's first: a pair of figures in one line, as Arathi
-- Basin's "400 of 2000, 2000 of 2000", or one in each of two, as Warsong Gulch's "0/3" and "3/3". The Alliance's is the
-- first of them (seen at the end of eight games, 2026-12-19). result: how the match ended: where the figures do not say the
-- same, or there are others, there is no score. side: 0 for the Horde.
function Game.FinalScore(words, side, result)
    local first, second = words:match("(%d+) of %d+, (%d+) of %d+")
    if not first then
        local found = {}
        for figure in words:gmatch(" (%d+)/%d+") do found[#found + 1] = figure end
        if #found == 2 then first, second = found[1], found[2] end
    end
    local own, other = tonumber(side == 0 and second or first), tonumber(side == 0 and first or second)
    if not own or (side ~= 0 and side ~= 1) then return nil end
    local ended = own > other and "won" or own < other and "lost" or "draw"
    return ended == result and { own, other } or nil
end

-- The game's own figures for honor, Rank Points and the rank in one line, kept to check what they mean by.
function Game.Figures()
    local words = {}
    for _, id in ipairs({ Game.HONOR, Game.POINTS, Game.RANK }) do
        local info = Ask(C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo, id)
        if type(info) == "table" then
            words[#words + 1] = ("%s: %s of %s, earned %s, this week %s"):format(id, tostring(Number(info.quantity)),
                tostring(Number(info.maxQuantity)), tostring(Number(info.totalEarned)),
                tostring(Number(info.quantityEarnedThisWeek)))
        end
    end
    local rank = Game.Rank()
    if rank then
        words[#words + 1] = ("rank %s, %s of %s, limit %s, in all %s"):format(rank.rank, rank.points, rank.need, rank.limit,
            tostring(rank.total))
    end
    words[#words + 1] = ("season %s; kills %s"):format(tostring(Game.Season()), tostring(Game.Kills()))
    return table.concat(words, "; ")
end

------------------------------------------------------------------ its art, and the screen

-- A piece of the game's newer art, by its name: its file, the edges of the part of it the piece fills (left, right, top,
-- bottom, as shares of the whole), and how wide it is to its height. nil where the game has none of that name.
function Game.Piece(name)
    local info = Ask(C_Texture and C_Texture.GetAtlasInfo, name)
    if type(info) ~= "table" then return nil end
    local file, wide, high = info.file or info.filename, Number(info.width), Number(info.height)
    local left, right = Number(info.leftTexCoord), Number(info.rightTexCoord)
    local top, bottom = Number(info.topTexCoord), Number(info.bottomTexCoord)
    if not (file and left and right and top and bottom) then return nil end
    return { file = file, left, right, top, bottom, shape = wide and high and high > 0 and wide / high or nil }
end

-- The height of one of the screen's own dots, in the units of a piece of the window.
function Game.Dot(piece)
    local _, high = Ask(GetPhysicalScreenSize)
    high = Number(high)
    local scale = Number(piece:GetEffectiveScale())
    return high and high > 0 and scale and scale > 0 and 768 / high / scale or 0.6
end

------------------------------------------------------------------ places

local function Area(number) return Text(Ask(C_Map and C_Map.GetAreaInfo, number)) end
Game.Area = Area

-- What the game calls the Gurubashi Arena, where the player stands in it: on its stands, or in its ring, which has a name
-- of its own. nil elsewhere.
local function Arena()
    local here, zone, vale = Text(Ask(GetSubZoneText)), Text(Ask(GetRealZoneText)), Area(VALE)
    if not here or zone and vale and zone ~= vale then return nil end
    local name = Area(ARENA) or W.ARENA
    return (here == name or here == (Area(RING) or W.RING)) and name or nil
end

-- The zone the player stands in, as the game's own lists have it of the others.
function Game.Here() return Text(Ask(GetRealZoneText)) end

-- The map of the zone the player stands in: its number and its name. A cellar's or a cave's own map is left for the
-- zone's around it.
local function Zone()
    local map = Number((Ask(C_Map and C_Map.GetBestMapForUnit, "player")))
    for _ = 1, 10 do
        local info = map and Ask(C_Map.GetMapInfo, map)
        if type(info) ~= "table" then return nil end
        if info.mapType == ZONE then return map, Text(info.name) end
        map = Number(info.parentMapID)
    end
end

-- Where the player stands: the key of its row, and its name. "bg:" and the game's number for a battleground, "arena" for
-- the Gurubashi Arena, "zone:" and its map's number for a zone, "inst:" and its number for a dungeon or a raid.
function Game.Place()
    local ok, name, kind, _, _, _, _, _, number = pcall(GetInstanceInfo)
    if not ok then name, kind, number = nil, nil, nil end
    if kind == "pvp" then return "bg:" .. tostring(number), Text(name) end
    local arena = Arena()
    if arena then return "arena", arena end
    if kind and kind ~= "none" then return "inst:" .. tostring(number), Text(name) end
    local map, zone = Zone()
    if map then return "zone:" .. map, zone end
    zone = Text(Ask(GetRealZoneText))
    return "zone:" .. (zone or "?"), zone
end

function Game.IsField(key) return key:sub(1, 3) == "bg:" end

-- Whether nobody leads him: he is alone, or it is his group; not the one a battleground puts him in.
local HOME = LE_PARTY_CATEGORY_HOME or 1
function Game.Leads() return Ask(IsInGroup, HOME) ~= true or Ask(UnitIsGroupLeader, "player", HOME) == true end

-- The name of a map, by its number.
function Game.MapName(map)
    local info = map and Ask(C_Map and C_Map.GetMapInfo, map)
    return type(info) == "table" and Text(info.name) or nil
end

-- A mark on his own map, at a place of one: the game's own pin, which its arrow then leads to. Whether it stands there.
function Game.Pin(map, x, y)
    if Ask(C_Map and C_Map.CanSetUserWaypointOnMap, map) ~= true then return false end
    local at = Ask(UiMapPoint and UiMapPoint.CreateFromCoordinates, map, x, y)
        or { uiMapID = map, position = { x = x, y = y } }
    if not pcall(C_Map.SetUserWaypoint, at) then return false end
    Ask(C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint, true)
    return true
end

-- Where he stands on the map of his zone: its number, and how far across and down, as shares of its width and height; nil
-- where the game does not tell, as in a dungeon.
function Game.Spot()
    local map = Zone()
    local at = map and Ask(C_Map.GetPlayerMapPosition, map, "player")
    if ns.Hidden(at) or type(at) ~= "table" then return nil end
    local x, y = Number(at.x), Number(at.y)
    if x and y and x > 0 and y > 0 and x < 1 and y < 1 then return map, x, y end
end

------------------------------------------------------------------ the day and the week

function Game.Time() return Number((Ask(GetServerTime))) or time() end

-- The number of the day a moment is on by the player's own clock and calendar: the days since January 1, 1970; and its hour.
function Game.Today(at)
    local year, month, day, hour = date("%Y %m %d %H", at):match("(%d+) (%d+) (%d+) (%d+)")
    return Days(tonumber(year), tonumber(month), tonumber(day)), tonumber(hour)
end

-- The number of the log's day a moment fell in. That one begins at four in the morning, so that the games of a night stay
-- together.
function Game.DayOf(at)
    local day, hour = Game.Today(at)
    return day - (hour < DAWN and 1 or 0)
end

-- When the week began that is running: at the game's own weekly reset, with which its limit of Rank Points goes.
function Game.Week()
    local now, left = Game.Time(), Number((Ask(C_DateAndTime and C_DateAndTime.GetSecondsUntilWeeklyReset)))
    return left and left >= 0 and left <= WEEK and now + left - WEEK or now - now % WEEK
end

-- How many weeks ago a moment was: 0 for this one, 1 for the one before.
function Game.WeekOf(at) return math.max(0, math.ceil((Game.Week() - at) / WEEK)) end

------------------------------------------------------------------ quests

-- Which week of the Field of Honor a quest is; nil for any other.
function Game.FieldWeek(questID)
    local week = questID - WEEK_ONE + 1
    return week >= 1 and week <= Game.WEEKS and week or nil
end
function Game.FieldQuest(week) return WEEK_ONE + week - 1 end

-- What a quest gives in honor and in Rank Points, 0 for none of either.
function Game.QuestGives(questID)
    local list = Ask(C_QuestLog and C_QuestLog.GetQuestRewardCurrencies, questID)
    local honor, points = 0, 0
    for _, given in ipairs(type(list) == "table" and list or ns.EMPTY) do
        local amount = Number(given.totalRewardAmount) or 0
        if given.currencyID == Game.HONOR then honor = honor + amount end
        if given.currencyID == Game.POINTS then points = points + amount end
    end
    -- The game keeps a quest's Rank Points in hundredths and shows whole ones (75,000 and 750). Whichever it hands out:
    -- no quest gives 2,000 whole ones, nor fewer than 20.
    if points >= 2000 then points = points / 100 end
    local known = GIVES[questID]
    if known and honor + points == 0 then return known[1], known[2] end
    return honor, points
end

function Game.QuestName(questID)
    return Text(Ask(C_QuestLog and C_QuestLog.GetTitleForQuestID, questID))
end

-- Whether the game has a quest's data, so that it can tell of it; and the asking for it.
function Game.HasQuest(questID) return Ask(HaveQuestData, questID) == true end
function Game.LoadQuest(questID) Ask(C_QuestLog and C_QuestLog.RequestLoadQuestByID, questID) end

-- How it stands with a quest of his log: whether it is there, done and to be handed in; and how much of what it asks he
-- has, all its parts together: have, need; nil where the game tells none of it.
function Game.Quest(questID)
    local log = C_QuestLog
    if Ask(log and log.IsOnQuest, questID) ~= true then return false end
    local ready, have, need = Ask(log.IsComplete, questID) == true, 0, 0
    local parts = Ask(log.GetQuestObjectives, questID)
    for _, its in ipairs(type(parts) == "table" and parts or ns.EMPTY) do
        have = have + (Number(its.numFulfilled) or 0)
        need = need + (Number(its.numRequired) or 0)
    end
    return true, ready, need > 0 and have or nil, need > 0 and need or nil
end

function Game.Finished(questID)
    return Ask(C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted, questID) == true
end

-- The numbers of every quest the character has finished.
function Game.AllFinished()
    local list = Ask(C_QuestLog and C_QuestLog.GetAllCompletedQuestIDs)
    return type(list) == "table" and list or ns.EMPTY
end
