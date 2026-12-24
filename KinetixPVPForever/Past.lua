local _, ns = ...

-- The quests finished while the log was not watching: before it was there, or while it was switched off. The game says
-- which quests are finished and what each gives, so the honor and Rank Points of these have a row of their own from the
-- first day on. Those known to give any are looked up at once; all others are gone through in the background, a few at a
-- time, the game asked once for each whose data it does not have at hand. Once all there were have been gone through, one
-- that is found later was handed in since: the game crashed after it, before the log was saved, or the addon was off.

local Game = ns.Game

local START = 2                  -- seconds after logging in
local AT_ONCE, PAUSE = 40, 0.1   -- so many quests at a time, and the pause until the next
local ASKED = 20                 -- so many questions may be open
local PATIENCE = 10              -- seconds after which an answer is no longer waited for
local TRIES = 3                  -- a quest the game has no answer for is asked for so many times, once a session

local list, at                   -- the finished quests, and how far they have been gone through
local open, asking, since = {}, 0, 0   -- the questions open, how many they are, when the last was asked
local walked                               -- whether all had been gone through before this session (char.walked)
local through, whole = false, true         -- whether all have been in this one, and no question was given up on
local Walk

-- A finished quest's gift kept, where it gives any and was not recorded as it was handed in; whether that is news. One of
-- those from before the log is with them (char.done). One that was handed in since goes into the history, as of now, for
-- nobody knows when it was. asked: the game was asked for it in an earlier session: it was there.
local function Take(id, asked)
    local char, honor, points = ns.char, Game.QuestGives(id)
    if honor + points <= 0 then return false end
    local key, name, known = "quest:" .. id, Game.QuestName(id), char.done[id]
    local news = name ~= nil and char.names[key] ~= name
    char.names[key] = name or char.names[key]
    if char.seen[id] then return news end
    if walked and not known and not asked then
        local entry = ns.History.New(key)
        entry.times, entry.late = 1, true
        entry.honor, entry.points = honor > 0 and honor or nil, points > 0 and points or nil
        char.seen[id] = true
        return true
    end
    char.done[id] = { honor = honor, points = points }
    return news or not known or known.honor ~= honor or known.points ~= points
end

local function Ask(id)
    open[id], asking, since = true, asking + 1, GetTime()
    Game.LoadQuest(id)
end

-- Whether a quest the game has no data of is still to be asked for: not once it answered, nor after so many tries.
local function Open(id)
    local tries = ns.char.asked[id]
    return not open[id] and tries ~= true and (tries or 0) < TRIES
end

-- All there are have been gone through and each question is answered: one found in a later session was handed in since.
local function Done()
    if through and whole and asking == 0 then ns.char.walked = true end
end

function Walk()
    local news = false
    if asking > 0 and GetTime() - since > PATIENCE then open, asking, whole = {}, 0, false end
    for _ = 1, AT_ONCE do
        local id = list[at]
        if not id then break end
        if Game.HasQuest(id) then
            news = Take(id, ns.char.asked[id] ~= nil) or news
        elseif Open(id) then
            if asking >= ASKED then break end
            Ask(id)
        end
        at = at + 1
    end
    if news then ns.Changed() end
    if list[at] then return ns.After(PAUSE, Walk) end
    through = true
    Done()
end

-- The game's answer for a quest asked for: its data is there now, or there is none to be had.
ns.On({ "QUEST_DATA_LOAD_RESULT" }, function(_, id, success)
    if not (ns.char and open[id]) then return end
    local asked = ns.char.asked[id]
    open[id], asking = nil, asking - 1
    ns.char.asked[id] = success == true or (asked or 0) + 1
    if success and Take(id, asked ~= nil) then ns.Changed() end
    Done()
end)

-- The quests known to give honor or Rank Points first, their names asked for before anything else, then all others.
local function Begin()
    if not ns.char then return end
    local news = false
    walked = ns.char.walked == true
    for id in pairs(Game.GIVES) do
        if Game.Finished(id) then
            news = Take(id) or news
            if not Game.QuestName(id) and not open[id] then Ask(id) end
        end
    end
    if news then ns.Changed() end
    list, at = Game.AllFinished(), 1
    Walk()
end

ns.On({ "PLAYER_ENTERING_WORLD" }, function()
    if list then return end
    list = ns.EMPTY
    ns.After(START, Begin)
end)
