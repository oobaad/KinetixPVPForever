local _, ns = ...

-- The recording. Both figures are measured by what the character has: whatever the honor on hand or the season's Rank
-- Points grew by is a gain, so what is recorded adds up to what there is. The game's events say when to look, and where
-- a gain came from. A gain is held for a moment (the game may tell of it before it tells of the quest, the kill or the
-- match that gave it) and then put in the history (History.lua), in the entry it belongs to (Sources.lua).

local Recorder = {}
ns.Recorder = Recorder
local Game, Sources, History, Number = ns.Game, ns.Sources, ns.History, ns.Number
local Add = History.Add

local WAIT = 3            -- seconds a gain is held once it is found
local ANSWER = 15         -- and those it is held at most for what a quest just handed in gives, where the game has to ask
local SETTLE = 5          -- seconds after logging in until the game's figures are taken for true
local LATELY = 120        -- seconds a hand-in or a kill is remembered
local KEEP = 1500         -- the lines kept of what the game told
-- A leap by more than this, of honor or Rank Points, or of kills, is a figure that came late, not a gain: no match or
-- event gives as much at once. What quests just handed in give is reckoned in on top (Leap).
local MOST, KILLS = 1500, 100
local FIRST = 5           -- no more kills than this at once before the figures have settled, nor from none just after
local BRIEF = 60          -- seconds: the interface away for no longer was loaded anew, and what came meanwhile came there
local RESET = 60          -- seconds a figure may be wrong after logging in, or lower than it was, before it is believed
local TURN, STILL = 2, 15 -- seconds until a new rank's points are believed; those they may be the old rank's (Halfway)
local GIVES = { { "won", 3 }, { "lost", 1 } }   -- the marks of honor a game gives that ended so
local ONE, WIN = 250, 75  -- Rank Points: no game gives more; one won no fewer than these, one lost fewer
local AGAIN = { 1.5, 4 }  -- seconds after a match's end the scoreboard is asked for once more, where no place was found
local APART = 10          -- seconds: a match that began so long after the log was last saved is another than the one in it
local GATES = 180         -- and its gates opened no later than this after he came into it: they do so two minutes after
local MAIL = 86400        -- seconds after a game in which they may come by mail
local THANKS, GIFT = 60, 15   -- seconds after leaving a game, or after a hand-in, its side's reputation may come
local ESTEEM = 5000       -- none of them gives more of that at once: a leap by more is a figure that came late

local waiting = {}        -- the gains held
local sign                -- the game told of Rank Points that are not in the season's total yet: a moment, and its number
local due                 -- a look is on its way: the moment it was first called for
local more                -- called for again since: another follows it, for what came from that moment on
-- What happened lately: quests handed in ({ id, at, time, place, honor, points, got: which of the two have come, entry:
-- the history's, once something has }) and kills ({ at, till, place, entry }: told of then, or found some time after).
local lately = { quests = {}, kills = {} }
local calm = false        -- the figures have settled since logging in, and when they did
local since = 0
local brief = false       -- the interface was away only for a moment before this session
local resumed = false     -- he came back into the match he was in as the log was last saved
local leaving = false     -- the game is being left
local lower, least        -- since when the season's total has been lower than it was, and the least it has been since
-- Another rank than the one recorded: { at: since when the game has told it, rank, into: the points into the old one }.
local turned
local arrived, came = 0   -- counts the arrivals, so that only the last one's settling counts; the moment of the last

local Look                -- looks at what has come

------------------------------------------------------------------ writing it down

-- A line among the last gains as the game told them.
local function Note(text, ...)
    local raw = ns.char.raw
    raw[#raw + 1] = Game.Time() .. " " .. text:format(...)
    while #raw > KEEP do table.remove(raw, 1) end
end
Recorder.Note = Note

-- Where the player stands, its name kept.
local function Here()
    local key, name = Game.Place()
    if name and (ns.Wants("log:world") or not (key == "arena" or key:sub(1, 5) == "zone:")) then
        ns.char.names[key] = name
    end
    return key
end

-- The entry of a battleground game (char.match, char.left), where it is one at that place.
local function GameAt(match, place)
    return match and match.key == place and History.Get(match.entry) or nil
end

-- Into a battleground: a game with an entry of its own, which has how long he waited for it and with how many he queued.
local function Enter(key)
    local entry, number = History.New(key)
    local wait, group, with = ns.QueueTimes.Take(key)
    entry.wait, entry.group = wait, group
    ns.char.match = { key = key, entry = number, got = {}, with = with }
    Note("in %s", key)
    if not entry.wait then return end
    Note("%s seconds in the queue, %s together; in his own group now: %s", entry.wait, tostring(entry.group),
        ns.QueueTimes.Many())
end

-- This moment: when, by the game's clock and by the server's, which goes on while the interface is down; where, and the
-- entry of the battleground game that is on there. The game may tell of the battleground only after the loading screen.
local function Moment()
    local place = Here()
    if Game.IsField(place) and not ns.char.match then Enter(place) end
    return { at = GetTime(), time = Game.Time(), place = place, entry = GameAt(ns.char.match, place) }
end

-- A gain that came at a moment, or since: from, the figure it grew from; source, the game's number; till, when it was
-- found.
local function Gain(what, amount, moment, from, source)
    return { what = what, amount = amount, from = from, source = source, place = moment.place, entry = moment.entry,
        at = moment.at, time = moment.time, till = GetTime() }
end

-- A look a moment from now; the first call for it says when and where what it finds came. What a later call is about may
-- come only once this look has been: it has one of its own after it, and what that finds came since this one.
local function Soon(from)
    if due then
        more = more or Moment()
        return
    end
    due = from or Moment()
    ns.After(WAIT, function()
        local first, next = due, more
        due, more = nil, nil
        Look(first)
        if not next then return end
        next.at = GetTime()
        if due then due = next else Soon(next) end
    end)
end

-- The reward of a match that is over has come: when its first part did is kept.
local function Given(match, entry, gain)
    if match and match.over and History.Get(match.entry) == entry then
        match.got[gain.what] = match.got[gain.what] or gain.time
    end
end

-- Whether anything accounts for a gain that came just after logging in: an absence of a moment, the game's number for it, a
-- quest just handed in, a kill, a match.
local function Cause(gain)
    local left = ns.char.left
    return brief or gain.source ~= nil or lately.quests[1] ~= nil or gain.what == "honor" and lately.kills[1] ~= nil
        or gain.place == "arena" or Game.IsField(gain.place) or Sources.Leaving(gain, left) and left.over == true
end

-- Whether the most honor there can be is on hand.
local function Full()
    local honor, most = Game.Honor()
    return honor ~= nil and most > 0 and honor >= most
end

-- A gain sorted and written down, piece by piece. What grew from nothing just after logging in, with nothing to account
-- for it, is a figure that came late, not a gain. A game's honor that filled up what there was room for may be a part of
-- what it gives alone (cut).
local function Store(gain)
    if gain.from == 0 and GetTime() - since <= RESET and not Cause(gain) then return end
    for _, piece in ipairs(Sources.Of(gain, lately)) do
        local quest, entry = piece.quest, piece.entry
        if quest then
            ns.char.names[piece.key] = Game.QuestName(quest.id) or ns.char.names[piece.key]
            quest.got[gain.what] = true
            if not quest.entry then
                quest.entry = History.New(piece.key, quest.time)
                quest.entry.times = 1
            end
            entry = quest.entry
        end
        entry = entry or History.Daily(piece.key, gain.time)
        Add(entry, gain.what, piece.amount)
        if gain.what == "honor" and piece.how == "kill" then Add(entry, "killHonor", piece.amount) end
        if gain.what == "honor" and Game.IsField(entry.key) and Full() then entry.cut = true end
        if piece.how == "match" then
            Given(ns.char.match, entry, gain)
            Given(ns.char.left, entry, gain)
        end
        Note("-> %s +%s %s (%s)", gain.what, piece.amount, piece.key, piece.how)
    end
end

-- Whether a figure grew by more than can have been given at once.
local function Leap(what, by, most)
    most = most or MOST
    for _, quest in ipairs(lately.quests) do most = most + quest[what] end
    return by > most
end

-- Rank Points that came with no word of where from: they are in no entry, but with the "Earlier Games". When that was is
-- kept, as no day a rank was reached on can be told from what is on either side of it (PageTotals.lua).
local function Unseen(points)
    if points <= 0 then return end
    ns.char.unseen = ns.char.unseen or {}
    table.insert(ns.char.unseen, { at = Game.Time(), points = points })
    Note("%s points came unseen", points)
end

------------------------------------------------------------------ the season's Rank Points

-- The Rank Points nothing recorded tells the source of, out of so many in all this season: those from before the log and
-- any that came while it was not watching. recorded: the sum of all there is (Totals.Recorded). After a new season, char's
-- season.base is that sum at its start, and season.before what stood here then.
function Recorder.Before(total, recorded)
    local season = ns.char.season or ns.EMPTY
    for _, gain in ipairs(waiting) do
        if gain.what == "points" then recorded = recorded + gain.amount end
    end
    return (season.before or 0) + math.max(0, (total or 0) - (recorded - (season.base or 0)))
end

-- A new season: the points start again from nothing. What was recorded and what came before stay as they are.
local function NewSeason(number, total)
    local char, recorded = ns.char, ns.Totals.Recorded()
    char.season = { number = number, at = Game.Time(), base = recorded, before = Recorder.Before(char.total, recorded),
        was = char.total, last = char.season }
    Note("a new season, %s, at %s points", tostring(number), total)
end

-- The season's number kept, where the game tells one.
local function Season()
    local number = Game.Season()
    if not number then return end
    ns.char.season = ns.char.season or {}
    ns.char.season.number = number
end

-- A season believed to be new was none: the old total is back at once, and nothing was recorded since.
local function Returned(total, leap)
    local season = ns.char.season
    if season and season.was and (total == season.was or leap and total > season.was)
        and ns.Totals.Recorded() == season.base then
        ns.char.season = season.last
        Note("the season goes on at %s points", total)
        return true
    end
    return false
end

-- Whether quests just handed in, whose Rank Points have not come yet, give just as many. Those of some may be held.
local function Owed(points)
    for _, gain in ipairs(waiting) do
        if gain.what == "points" then points = points + gain.amount end
    end
    for _, quest in ipairs(lately.quests) do
        if not quest.got.points then points = points - quest.points end
    end
    return points == 0
end

-- Whether the game tells another rank than the one recorded, but not its points yet. As a rank is gained it tells the new
-- one for a moment with the points into the one before, the sum of which is far too much (seen 2026-12-19). It is believed
-- once its points are others or quests give just as many, and no sooner than a moment after; where they stay the same, after
-- a while: so many may have come. all: the game is left now.
local function Halfway(rank, before, all)
    local was, into = nil, nil
    if before then was, into = Game.RankAt(before) end
    if not was or was == rank.rank then
        turned = nil
        return false
    end
    if not turned or turned.rank ~= rank.rank then
        -- Where another one follows before the first is believed, its points so far are taken for those of that one.
        turned = { at = GetTime(), rank = rank.rank, into = turned and rank.points or into }
        Note("rank %s told, %s points into it, %s into the one before", rank.rank, rank.points, turned.into)
    end
    local long, same = GetTime() - turned.at, rank.points == turned.into and not Owed(rank.total - before)
    if all then return same end
    return long < TURN or same and long < STILL
end

-- What the season's total grew by since it was last looked at: a gain, held like any other. Whether it has to be looked at
-- again. first: the moment it came, where no sign of it was told before; all: the game is left now.
local function Points(first, all)
    local rank, now = Game.Rank(), GetTime()
    local total, before = rank and rank.total, ns.char.total
    if not total then return false end
    if Halfway(rank, before, all) then
        sign = sign or first
        return true
    end
    if before and total ~= before and not lower then Note("rank %s, %s points", rank.rank, total) end
    if before and total < before then
        -- Fewer than there were: a new season, where the rank is a lower one for long enough, or the season has another
        -- number; else a figure that was wrong before.
        -- What it has risen by since it fell came then; the fall itself is no sign of any.
        if not lower then
            lower, sign = now, nil
        elseif total > least then
            sign = sign or first
        end
        least = math.min(least or total, total)
        local number, season, was = Game.Season(), ns.char.season, Game.RankAt(before)
        local other = number and season and season.number and number ~= season.number
        if not other and now - lower < RESET then return true end
        if other or was and rank.rank < was then NewSeason(number, least) end
        before = least
    end
    if before and total > before then
        local leap = Leap("points", total - before)
        if not Returned(total, leap) then
            first = sign or first
            if leap then
                Unseen(total - before)
            else
                waiting[#waiting + 1] = Gain("points", total - before, first, before, first.source)
            end
        end
        sign = nil
    end
    ns.char.total, lower, least, turned = total, nil, nil, nil
    Season()
    return false
end

------------------------------------------------------------------ honor and kills

-- The honor on hand, where it grew without an event telling of it: a gain held like any other. None at all is no
-- figure to go by where there was some: only an event tells that it was spent.
local function Honor(first)
    local honor, held = Game.Honor(), ns.char.held
    if not honor or honor == 0 and held then return end
    if held and honor > held and not Leap("honor", honor - held) then
        waiting[#waiting + 1] = Gain("honor", honor - held, first, held)
        Note("honor on hand %s, %s more", honor, honor - held)
    end
    ns.char.held = honor
end

-- All honorable kills there ever were. None at all is no figure to go by where there were some: as the game is left it
-- tells of none.
local function AllKills()
    local kills = Game.Kills()
    if kills == 0 and ns.char.kills then return nil end
    return kills
end

-- Honorable kills since they were last looked at; moment: when and where they came.
local function Kills(moment)
    local kills, before = AllKills(), ns.char.kills
    if not kills then return end
    local by = before and kills - before or 0
    local most = (not calm or before == 0 and GetTime() - since <= RESET) and FIRST or KILLS
    local real = by > 0 and by <= most
    if not (calm or brief and real) then return end
    ns.char.kills = kills
    if not real then return end
    local entry = moment.entry or History.Daily(moment.place, moment.time)
    lately.kills[#lately.kills + 1] = { at = moment.at, till = GetTime(), place = moment.place, entry = entry }
    Add(entry, "kills", by)
    if not Game.IsField(entry.key) then
        -- With as much honor as he can have none of them gives any.
        if Full() then Add(entry, "void", by) end
        ns.WorldPvp.Kill(entry)
        ns.WorldFights.Killed(ns.Wants("log:world") and entry.key or moment.place, by)
    end
    Note("kills +%s %s", by, moment.place)
    ns.Changed()
end

------------------------------------------------------------------ battleground games

-- Out of a battleground. Where its match was not over, it is a game left early; where that was over before he came, it is
-- none of his, and has no row unless something came of it. at: when the player went, where that was not just now.
local function Leave(at)
    local char = ns.char
    local match = char.match
    match.time = Game.Time()
    if match.past and not match.over then
        local entry = History.Get(match.entry)
        if match.entry == #char.log and not (entry.honor or entry.points or entry.kills or entry.rep or entry.marks) then
            table.remove(char.log)
        end
        char.match = nil
        Note("%s was over as he came", match.key)
        return ns.Changed()
    end
    if not match.over then
        match.away = at ~= nil or nil
        local entry = History.Get(match.entry)
        entry.games, entry.result, entry.guild = 1, "left", ns.KnownPlayers.IsGuild(match.with)
        History.Close(entry, at or match.time)
        ns.Teammates.Anew()
    end
    ns.KnownPlayers.Done(match, History.Get(match.entry))
    char.left, char.match = match, nil
    Note("left %s", match.key)
    if not match.over then ns.Changed() end
end

-- The player's place among all players, as the scoreboard of a match that is over has them, and what it tells of those who
-- were in it with him (KnownPlayers.lua). Who leaves goes from it: the last reading with the most players counts. whole:
-- where the scoreboard shows one side alone, both are asked for.
local function Stand(match, entry, whole)
    local place, lines = Game.Standing(whole and not entry.place)
    if lines then ns.KnownPlayers.Board(match, entry, lines) end
    if not place or entry.place and entry.place.of > place.of then return end
    entry.place = place
    local told = ("damage %s, healing %s of %s"):format(place.damage, tostring(place.healing), place.of)
    if told ~= match.stood then Note("place %s: %s", match.key, told) end
    match.stood = told
end

-- What the scoreboard of a match that is over says of the player. The game may have the last of it only a moment after the
-- end, so it is read again as long as the player stays. The game's own results ask for it; where there is nothing of it
-- yet this does too, once. whole: as Stand has it.
local function Score(whole)
    local match = ns.char.match
    local entry = match and match.over and GameAt(match, Here())
    local score = entry and Game.Score()
    if entry and not score and not match.asked then
        match.asked = true
        Game.LoadScore()
    end
    if not score then return end
    local stood = match.stood
    Stand(match, entry, whole)
    local words = {}
    entry.blows, entry.deaths, entry.stats = score.blows, score.deaths, nil
    entry.damage, entry.healing = score.damage or entry.damage, score.healing or entry.healing
    for _, stat in ipairs(score.stats) do
        words[#words + 1] = ("%s=%s"):format(stat.id, stat.figure)
        if stat.figure > 0 then
            entry.stats = entry.stats or {}
            entry.stats[#entry.stats + 1] = { stat.id, stat.figure }
            ns.char.names["stat:" .. stat.id] = stat.name or ns.char.names["stat:" .. stat.id]
        end
    end
    local told = ("score %s: %s killing blows, %s deaths, %s kills, %s honor, %s"):format(match.key, score.blows,
        score.deaths, tostring(score.kills), tostring(score.honor), table.concat(words, " "))
    if told == match.told and match.stood == stood then return end
    if told ~= match.told then Note("%s", told) end
    match.told = told
    ns.Changed()
end

-- So many marks for a game.
local function Give(entry, many)
    entry.marks = many
    Note("marks %s: %s", entry.key, many)
end

-- Whose marks they are that came. In a battleground they are its match's, whether or not its end is known yet. Else they
-- came by mail, the bags having been full: those of the latest games there that have none yet, as many for each as it
-- gives. More than all these give came from elsewhere, as for something sold back.
local function Came(item, many)
    local match, owed, sum = ns.char.match, {}, 0
    if match and Game.MARKS[match.key] == item then
        local entry = History.Get(match.entry)
        if not entry.marks and many <= GIVES[1][2] then Give(entry, many) end
        return
    end
    for _, its in ipairs(GIVES) do
        for number = #ns.char.log, 1, -1 do
            local entry = ns.char.log[number]
            if entry.result == its[1] and Game.MARKS[entry.key] == item and not entry.marks
                and Game.Time() - History.When(entry) <= MAIL then
                owed[#owed + 1], sum = { entry, its[2] }, sum + its[2]
            end
        end
    end
    if many > sum then return end
    for _, its in ipairs(owed) do
        if its[2] <= many then
            Give(its[1], its[2])
            many = many - its[2]
        end
    end
end

-- The marks counted again: every time there are more than the last time, some have come. What is spent in between hides
-- none. Not as the game is left: the bags may be gone by then, and all that was in them would come with the next login.
local function Marks()
    if leaving then return end
    local counted, news = ns.char.marks, false
    for _, item in pairs(Game.MARKS) do
        local now, before = Game.Marks(item), counted[item]
        if now and now ~= before then
            counted[item], news = now, news or before ~= nil
            if before and now > before then Came(item, now - before) end
        end
    end
    if news then ns.Changed() end
end

-- What a battleground's side thinks more of him belongs to: the game of it that is on, or was left just now; else a quest
-- handed in a moment ago, which has an entry with it; nil for neither.
local function Thanked(key)
    local match, left, now = ns.char.match, ns.char.left, GetTime()
    if match and Game.Field(match.key) == key then return History.Get(match.entry) end
    if left and Game.Field(left.key) == key and Game.Time() - left.time <= THANKS then return History.Get(left.entry) end
    for i = #lately.quests, 1, -1 do
        local quest = lately.quests[i]
        if now - quest.at <= GIFT then
            if not quest.entry then
                quest.entry = History.New("quest:" .. quest.id, quest.time)
                quest.entry.times = 1
                ns.char.names[quest.entry.key] = Game.QuestName(quest.id) or ns.char.names[quest.entry.key]
            end
            quest.entry.force = key
            return quest.entry
        end
    end
end

-- The reputation with each battleground's side looked at again: what it has gone up by since goes to the game or the quest
-- that gave it. all: only taken for what it is now.
local function Esteem(all)
    local counted, news = ns.char.esteem, false
    for _, key in ipairs(Game.FIELDS) do
        local now, before = Game.Esteem(key), counted[key]
        if now and now ~= before then
            counted[key] = now
            local by = before and now - before or 0
            local entry = not all and by > 0 and by <= ESTEEM and Thanked(key) or nil
            if entry then
                Add(entry, "rep", by)
                news = true
            end
            Note("reputation %s: %s, %s more (%s)", key, now, by, entry and entry.key or "nobody's")
        end
    end
    if news then ns.Changed() end
end

-- Where the scoreboard told no place at a match's end, it is asked once more while he is still there: in some games it had
-- the lines of one side alone (8 of 53, seen 2026-12-22). last: nothing comes after this one; what it has then is kept, to
-- learn why.
local function Placeless(match, entry, last)
    if ns.char.match ~= match or entry.place then return end
    Game.LoadScore()
    Score(true)
    if not last or entry.place then return end
    local lines, side = Game.ListedNow()
    Note("no place found in %s: %s lines%s", match.key, lines, side and ", of side " .. side .. " alone" or "")
end

-- A match over with the player still in it: how it ended and how long it took. Once for each match.
local function Over(winner, seconds)
    local key = Here()
    if not Game.IsField(key) then return end
    if not GameAt(ns.char.match, key) then Enter(key) end
    local match = ns.char.match
    if match.over then return end
    match.over = true
    winner, seconds = Number(winner), Number(seconds)
    -- By the winner the game's own results screen goes by, else by the one the event told.
    local entry, side, shown = History.Get(match.entry), Game.Side(), Game.MatchWinner()
    entry.games, entry.result = 1, Game.Result(shown or winner, side)
    if entry.result == "won" then entry.won = 1 end
    entry.seconds = seconds and seconds > 0 and seconds or Game.MatchSeconds()
    -- Why it will give none of the one or the other, where that is so.
    entry.full = Full() or nil
    entry.limit = Game.AtLimit(ns.char.total) or nil
    ns.KnownPlayers.With(entry, match.with)
    History.Close(entry, Game.Time())
    Note("match over %s: winner %s, own side %s, %s seconds; asked: winner %s, %s seconds", key, tostring(winner),
        tostring(side), tostring(seconds), tostring(shown), tostring(Game.MatchSeconds()))
    local top = Game.Top()
    Note("top of the screen: %s", top)
    entry.score = Game.FinalScore(top, side, entry.result)
    Score(true)
    for i, later in ipairs(AGAIN) do ns.After(later, function() Placeless(match, entry, i == #AGAIN) end) end
    ns.Teammates.Anew()
    ns.Changed()
    ns.Wins.Ended(match.entry)
    ns.Emotes.Ended(entry.result)
end

-- Whether a match has given what only its end gives: Rank Points or marks.
local function Rewarded(match)
    local entry = History.Get(match.entry)
    for _, gain in ipairs(waiting) do
        if gain.entry == entry and gain.what == "points" then return true end
    end
    return entry.points ~= nil or entry.marks ~= nil
end

-- A match's end the game told nothing of, or while the interface was down: it is over by the game's word and was not
-- before (on), so it is no word about the match before this one. Where it was over from the first on (past) it ended before
-- he came, but where he gets something for it all the same.
local function Finished()
    local match = ns.char.match
    if not match or match.over then return end
    if not Game.MatchOver() then
        match.on, match.past = true, nil
    elseif match.on or Rewarded(match) then
        Over(Game.MatchWinner())
    elseif not match.past then
        match.past = true
        ns.After(SETTLE, Finished)                  -- the word may have been about the one before, for a moment
    end
end
-- What has come just now may tell that the one that was over as he came was his after all.
local function Late() if ns.char.match and ns.char.match.past then Finished() end end

------------------------------------------------------------------ looking

-- What a quest handed in gives: asked again at each look where the game had nothing to tell of it yet.
local function Learn(quest)
    if quest.honor + quest.points > 0 then return end
    quest.honor, quest.points = Game.QuestGives(quest.id)
    if quest.honor + quest.points > 0 then
        Note("quest %s: %s honor, %s points", quest.id, quest.honor, quest.points)
    elseif not Game.HasQuest(quest.id) then
        Game.LoadQuest(quest.id)
    end
end

-- Looks at what has come: kills, a match's end, Rank Points, and the honor held long enough. first: the moment it was
-- called for; all: everything, as the game is left.
function Look(first, all)
    if not (ns.char and calm) then return end
    local now, rest = GetTime(), {}
    for _, quest in ipairs(lately.quests) do Learn(quest) end
    Kills(first)
    Finished()
    Score()
    Marks()
    Esteem()
    Honor(first)
    local again = Points(first, all)
    if not again then sign = nil end
    Late()
    for _, gain in ipairs(waiting) do
        local held = now - gain.till
        local early = held < WAIT - 0.1 or held < ANSWER and Sources.Asked(gain, lately.quests)
        if all or not early then Store(gain) else rest[#rest + 1] = gain end
    end
    waiting = rest
    while lately.quests[1] and now - lately.quests[1].at > LATELY do table.remove(lately.quests, 1) end
    while lately.kills[1] and now - lately.kills[1].at > LATELY do table.remove(lately.kills, 1) end
    if again or rest[1] then Soon() end
    ns.Changed()
end

------------------------------------------------------------------ what the game tells

ns.On({ "CURRENCY_DISPLAY_UPDATE" }, function(_, id, quantity, change, source, lost)
    if not ns.char or ns.Hidden(id) then return end
    if id == nil then return Soon() end
    if id ~= Game.HONOR and id ~= Game.POINTS and id ~= Game.RANK then return end
    quantity, change, source = Number(quantity), Number(change), Number(source)
    Note("currency %s: %s, change %s, source %s, lost %s", id, tostring(quantity), tostring(change), tostring(source),
        tostring(Number(lost)))
    if source == 0 then source = nil end
    -- Just after logging in the game may tell all there is as if it had just come.
    local whole = not calm and change ~= nil and change == quantity
    if id ~= Game.HONOR then
        sign = sign or Moment()
        if calm or change and change > 0 and not whole then sign.source = sign.source or source end
        if calm then Points(sign) end
        return Soon()
    end
    if whole then return end
    local held, hand = ns.char.held, Game.Honor() or quantity
    if hand and held and hand < held then
        -- Honor spent. None at all just after logging in is a figure still to come, but where the game tells of less.
        if calm or hand > 0 or change and change < 0 then ns.char.held = hand end
        return
    end
    -- A gain is never more than the honor on hand grew by: at the most that can be held the game may tell of more than
    -- came, and it may tell of one gain twice. Where no honor on hand is known, what the game tells has to do.
    local room = hand and held and hand - held
    local amount = change or room or 0
    if room then amount = math.min(amount, room) end
    if amount > 0 and (room or calm) then
        if held then ns.char.held = held + amount end
        waiting[#waiting + 1] = Gain("honor", amount, Moment(), held, source)
    end
    Soon()
end)

ns.On({ "UPDATE_FACTION", "MAJOR_FACTION_RENOWN_LEVEL_CHANGED" }, function()
    if not (ns.char and calm) then return end
    Esteem()
    local rank = Game.Rank()
    if rank and rank.total and rank.total ~= ns.char.total then
        Points(Moment())
        Soon()
    end
end)

-- The count itself may follow this a moment later: looked at again then.
ns.On({ "PLAYER_PVP_KILLS_CHANGED" }, function()
    if not ns.char then return end
    Kills(Moment())
    Soon()
end)

-- The line the chat shows for honor. It names the player killed, so nothing of it is kept but its figures.
ns.On({ "CHAT_MSG_COMBAT_HONOR_GAIN" }, function(_, text)
    if not ns.char then return end
    local figures = {}
    if type(text) == "string" and not ns.Hidden(text) then
        for figure in text:gmatch("%d+") do figures[#figures + 1] = figure end
    end
    Note("chat line: %s", table.concat(figures, " "))
    Kills(Moment())
    Soon()
end)

ns.On({ "QUEST_TURNED_IN" }, function(_, id)
    if not ns.char or not Number(id) then return end
    -- Recorded as it is handed in: no quest finished before the log (EarlierQuests.lua).
    ns.char.seen[id] = true
    local quest = { id = id, at = GetTime(), time = Game.Time(), place = Here(), honor = 0, points = 0, got = {} }
    Learn(quest)
    lately.quests[#lately.quests + 1] = quest
    Soon()
end)

ns.On({ "PVP_MATCH_COMPLETE" }, function(_, winner, seconds)
    if not ns.char then return end
    Over(winner, seconds)
    Soon()
end)

-- The scoreboard has news: after a match's end its last figures.
ns.On({ "UPDATE_BATTLEFIELD_SCORE" }, function()
    if ns.char then Score() end
end)

ns.On({ "BAG_UPDATE_DELAYED" }, function()
    if not (ns.char and calm) then return end
    Marks()
    Late()
end)

-- What the game says a match gave, kept for checking the sorting by.
ns.On({ "POST_MATCH_CURRENCY_REWARD_UPDATE" }, function(_, reward)
    if not ns.char or type(reward) ~= "table" then return end
    Note("match gave: currency %s, %s", tostring(Number(reward.currencyType)), tostring(Number(reward.quantityChanged)))
    Soon()
end)

------------------------------------------------------------------ coming and going

-- The match he was in as the game was left, as after a lost connection, and that was gone as he came back (Leave): where he
-- has more marks or Rank Points by now, which one gives at its end alone, it ended with him in it. The marks tell how, else
-- how many Rank Points came, but where the week's limit has cut them. Honor by itself, as for a flag, came while it went on.
-- More than one match gives is no word of it. The moment what came belongs to: the match's then.
local function Ended(first)
    local char = ns.char
    local match = char.left
    if not (match and match.away) then return first end
    match.away = nil
    local rank, item, entry = Game.Rank(), Game.MARKS[match.key], History.Get(match.entry)
    local counted, now = item and char.marks[item], item and Game.Marks(item)
    local points = rank and rank.total and char.total and rank.total - char.total or 0
    local honor, marks = (Game.Honor() or 0) - (char.held or 0), counted and now and now - counted or 0
    if points <= 0 and honor <= 0 and marks <= 0 then return first end
    if points > ONE or honor > MOST or marks > GIVES[1][2] then return first end
    if points > 0 or marks > 0 then
        local result = points >= WIN and "won" or points > 0 and not Game.AtLimit(rank.total) and "lost" or nil
        for _, its in ipairs(GIVES) do
            if marks == its[2] then result = its[1] end
        end
        match.over, entry.result, entry.won = true, result, result == "won" and 1 or nil
        if result then ns.KnownPlayers.With(entry, match.with) end
        ns.Teammates.Anew()
        Note("%s ended while the game was left: %s", match.key, tostring(result))
    end
    return { at = first.at, time = first.time, source = first.source, place = match.key, entry = entry }
end

-- Whether something accounts for what the figures grew by while the interface was down: an absence of a moment; the match he
-- was in as the log was last saved, whether he is back in it or it ended without him (own); one left just before; the
-- game's number for it, or a quest handed in since. The log is saved only as the interface goes down: after a crash all
-- since then is there at once, however many games that was, and to stand in a battleground now says nothing of it. So it is
-- no more than one match gives, with what those quests do.
local function Accounted(first, own)
    if brief then return true end
    local char, left, rank = ns.char, ns.char.left, Game.Rank()
    if not (own or first.source or lately.quests[1] or Sources.Leaving(first, left) and left.over) then return false end
    return not Leap("points", (rank and rank.total or 0) - (char.total or 0), ONE)
        and not Leap("honor", (Game.Honor() or 0) - (char.held or 0)) and (AllKills() or 0) - (char.kills or 0) <= KILLS
end

-- Whether the match going on in the battleground he is in is another than the one he was in there as the log was last saved,
-- as after a crash in a later one: its gates opened after that, and later than those of that one can have. How long it has
-- been going on the game counts from there, and may tell only a moment after the loading screen.
local function Another(match)
    local seconds = ns.char.off and Game.MatchSeconds()
    local began = seconds and Game.Time() - seconds
    return began ~= nil and began > ns.char.off + APART and began > History.Get(match.entry).at + GATES
end

-- The figures have settled after logging in: from here on whatever they grow by is a gain. What they grew by while the
-- interface was down is one only where something accounts for it. Else no row can tell of it: honor and kills are left out,
-- Rank Points are with the "Earlier Games".
local function Settled(number)
    if number ~= arrived then return end
    ns.Repairs.Mend(true)
    calm, since = true, GetTime()
    Note("settled: %s", Game.Figures())
    local last, match = sign or came, ns.char.match
    if resumed and match and Another(match) then
        Leave(ns.char.off)
        Enter(match.key)
        resumed = false
    end
    local first = Ended(last)
    if not Accounted(first, resumed or first ~= last) then
        local rank, honor, char = Game.Rank(), Game.Honor(), ns.char
        if rank and rank.total and rank.total > (char.total or 0) then
            if char.total then Unseen(rank.total - char.total) end
            char.total = rank.total
        end
        if honor and honor > (char.held or 0) then char.held = honor end
        char.kills = AllKills() or char.kills
        Esteem(true)
    end
    ns.WorldPvp.Settled()
    Look(first)
    ns.News.Settled()
    ns.Challenges.Settled()
end

-- Whether the figures have settled since logging in.
function Recorder.Calm() return calm end

ns.On({ "PLAYER_ENTERING_WORLD" }, function(_, login, reload)
    local char = ns.char
    if not char then return end
    ns.Repairs.Mend()
    char.since = char.since or Game.Time()
    if arrived == 0 then brief = char.off ~= nil and Game.Time() - char.off <= BRIEF end
    local key, match = Here(), char.match
    -- In the same battleground it is the same match still, but where that one is over and a loading screen led to the next,
    -- or where the game says that the one going on is another.
    if match and (match.key ~= key or arrived == 0 and Another(match) or match.over and not (login or reload)) then
        Leave(arrived == 0 and char.off or nil)
    end
    if arrived == 0 then resumed = char.match ~= nil end
    if Game.IsField(key) and not char.match then Enter(key) end
    if calm then return Soon() end
    arrived, came = arrived + 1, Moment()
    local number = arrived
    ns.After(SETTLE, function() Settled(number) end)
end)

-- The game is left, or the interface loaded anew: whatever is still held is sorted by what is known now.
ns.On({ "PLAYER_LOGOUT" }, function()
    if not ns.char then return end
    leaving = true
    if came and not calm then Settled(arrived) end
    Look(due or Moment(), true)
    ns.char.off = Game.Time()
end)
