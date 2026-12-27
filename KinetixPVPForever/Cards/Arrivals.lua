local _, ns = ...

-- As he zones in, a line under the zone's name, written the way the game writes that: whether the copy of a dungeon or raid
-- he stands in is a new one, or one he was in before, with how many of its bosses are dead and when he left it; and of a
-- battleground whether its game is new, or how long it has been on.
-- What there is to know of a copy, for which his runs have to be written down (Runs.lua):
--   at once        It is new where he has not been in there for hours, or where the game said that it was reset, as long as
--                  it is his own: he is alone, or leads a group that nobody led before him. And it is the one he left within
--                  the last half hour where he was alone in that.
--   by its number  The first spell he casts in there tells it: that of the one he left, or another. Another one is new where
--                  it is his own, or his group's, where he has not left that since. Somebody else's group may have been in
--                  there long before he joined it: nothing is said then.
--   a raid         By its lockout: the bosses that are dead for him this week, or those the game tells of as it asks him
--                  whether he wants to be saved to it.
-- Nor is anything said where he knows: as he runs back in after a death, or comes into the game in there; but where it turns
-- out to be a new one after all.
-- ns.char.copies: what he left last in each dungeon and raid, by the game's number for its map: { at: when, copy: the
-- game's number for it, where it was known, alone: nobody else was in there with him, dead, of: how many of its bosses,
-- ghost: he left it as one, led: who led his group, he himself where he was in none, apart: somebody else has led it since,
-- reset: the game has said since that it was }.

local Arrivals = {}
ns.Arrivals = Arrivals
local W, Game, Dungeons, RunTotals, Totals, Share = ns.W.ZONED, ns.Game, ns.Dungeons, ns.RunTotals, ns.Totals, ns.Share
local Ask, Number = Game.Ask, ns.Number

local HOME = LE_PARTY_CATEGORY_HOME or 1
local HOURS, HALF = 21600, 1800         -- so many seconds after he left one it can still be the same; and so many it is
local SOON, RAID = 0.1, 3               -- after so long what is known at once is said; and of a raid, which takes longer
local FRESH = 10                        -- he came through a loading screen no longer ago than this
local LATE = 300                        -- so long after that the number still tells something
local MINUTE = 60                       -- it is told how long ago he left where that is longer; a game is new for so long
local TRIES, AGAIN = 4, 1.5             -- how often a battleground's game is asked for, and how far apart
local RUNS = 3                          -- (Enum.PvPMatchState) from here on it runs; before that its gates are shut
local COME, STAY, GO = 0.5, 4, 1        -- seconds: coming into view, there in all, fading away
local BIG, SMALL, STEP = 22, 16, 25     -- how large its two lines are, and from the top of the one to that of the other
local GREEN, ORANGE, CREAM = { 0.1, 1, 0.1 }, { 1, 0.7, 0 }, { 1, 0.93, 0.76 }  -- the game's own colors for zones

------------------------------------------------------------------ the line

local frame
local time = 0                          -- how long it has been there

local function Step(_, passed)
    if ns.Loading() then return end
    time = time + math.min(passed, 0.1)
    if time >= COME + STAY + GO then return frame:Hide() end
    frame:SetAlpha(time < COME and time / COME or time > COME + STAY and 1 - (time - COME - STAY) / GO or 1)
end
local function Write(size, y)
    local text = frame:CreateFontString(nil, "OVERLAY", _G.PVPInfoTextFont and "PVPInfoTextFont" or "GameFontNormal")
    local file, _, flags = text:GetFont()
    text:SetFont(file, size, flags ~= "" and flags or "OUTLINE")
    text:SetPoint("TOP", frame, "TOP", 0, y)
    return text
end
-- rest: the second line, if there is one.
local function Show(words, tone, rest)
    if not frame then
        frame = CreateFrame("Frame", nil, UIParent)
        frame:SetFrameStrata("LOW")
        frame:SetSize(1, 1)
        frame.words, frame.rest = Write(BIG, 0), Write(SMALL, -STEP)
        frame.rest:SetTextColor(CREAM[1], CREAM[2], CREAM[3])
        ns.Script(frame, "OnUpdate", Step)
    end
    -- Where the zone's part has a name of its own, that is the last of the game's lines.
    local above = _G.SubZoneTextString or _G.ZoneTextString
    frame:ClearAllPoints()
    if above then frame:SetPoint("TOP", above, "BOTTOM", 0, -4) else frame:SetPoint("CENTER", UIParent, "CENTER", 0, 160) end
    frame.words:SetText(words)
    frame.words:SetTextColor(tone[1], tone[2], tone[3])
    frame.rest:SetText(rest or "")
    time = 0
    frame:SetAlpha(0)
    frame:Show()
end
function Arrivals.Off() if frame then frame:Hide() end end

------------------------------------------------------------------ whose it is

local guest = false                     -- whether somebody else has led his group since he was alone last

-- Who leads his group, he himself where he is in none; nil where that is not known (Queue.lua).
local function Leader()
    if Game.Leads() then return Share.Me() end
    return ns.char.party and ns.char.party.leader
end
local function Company()
    if not ns.char then return end
    local leader = Leader()
    if Ask(IsInGroup, HOME) ~= true then guest = false elseif leader ~= Share.Me() then guest = true end
    for _, its in pairs(ns.char.copies or ns.EMPTY) do
        its.apart = its.apart or leader ~= nil and leader ~= its.led or nil
    end
end
ns.On({ "GROUP_ROSTER_UPDATE", "PARTY_LEADER_CHANGED" }, Company)

------------------------------------------------------------------ a dungeon or raid

local entered                           -- when he came through a loading screen last, but as he came into the game (GetTime)
local came                              -- what he came into: { map, at (GetTime), was: what he left there, own: it can only
                                        -- be his, or his group's; mine: he is alone or leads, raid, said: "new" or "old",
                                        -- locked: it is told by its lockout, left: how long ago he left it, dead, of }

-- How many of its bosses died in a run by its number, and of how many; of several parts the bosses of all of them.
local function Dead(number)
    local its = RunTotals.Run(number)
    if not its then return nil end
    if its.several or not its.of then return its.killed, nil, its.at end
    return its.dead, its.of, its.at
end

local function Say(what)
    local its, rest = came, nil
    if its.said == what then return end
    its.said = what
    if not ns.Wants("in:run") then return end
    if what == "old" then
        local dead = its.dead or 0
        rest = dead > 0 and (its.of and W.dead:format(dead, its.of) or dead == 1 and W.one or W.some:format(dead)) or nil
        local ago = its.left and its.left >= MINUTE and Totals.Span(its.left, true)
        if ago then rest = rest and W.both:format(rest, ago) or W.left:format(ago) end
    end
    Show(what == "new" and W.new or W.old, what == "new" and GREEN or ORANGE, rest)
end

-- What is known at once.
local function Judge(its)
    local was = its.was
    if not entered or its.at - entered > FRESH then its.said = its.said or "old" end
    if its.raid then
        local place = (Dungeons.Of(its.map) or ns.EMPTY)[1]
        local lock = place and ns.Lockouts.Of(place.key)
        local _, _, of, dead = Game.All(GetInstanceLockTimeRemaining)
        dead, of = lock and lock.dead or Number(dead) or 0, lock and lock.of or Number(of)
        if dead > 0 then
            its.locked, its.dead, its.of = true, dead, of
            return Say("old")
        end
    end
    if not was or was.reset then
        if its.own or was and not was.apart then Say("new") end
    elseif was.alone and its.mine and not was.apart and its.left <= HALF then
        Say("old")
    end
end
-- What its number tells.
local function Numbered(copy)
    local its = came
    local was = its and its.was
    if not (was and was.copy and copy) or its.locked or GetTime() - its.at > LATE then return end
    if was.copy == copy and not was.reset then return Say("old") end
    if its.own or not was.apart then Say("new") end
end

ns.Runs.Hear(function(what, run, id)
    local char, now = ns.char, Game.Time()
    char.copies = char.copies or {}
    local was = char.copies[run and run.map or id]
    if was and now - was.at > HOURS then was = nil end
    if what == "in" then
        Company()
        -- One he left before this was kept, or as he left the game in there, is in the log.
        if not was and id then
            local dead, of, at = Dead(id)
            was = { at = at, copy = char.runs[id].copy, apart = true, dead = dead, of = of }
        end
        local mine = Leader() == Share.Me()
        came = { map = run.map, at = GetTime(), was = was, mine = mine, own = mine and not guest,
            raid = RunTotals.IsRaid({ run = run }), said = was and was.ghost and "old" or nil, left = was and now - was.at,
            dead = was and was.dead, of = was and was.of }
        char.copies[run.map] = nil
        local its = came
        ns.After(its.raid and RAID or SOON, function() if came == its then Judge(its) end end)
    elseif what == "copy" then
        Numbered(run.copy)
    elseif what == "out" or what == "none" then
        local dead, of
        if what == "out" then dead, of = Dead(select(2, ns.Runs.Open())) end
        came, char.copies[run.map] = nil, { at = now, copy = run.copy, alone = (run.many or 1) == 1 or nil, dead = dead,
            of = of, led = Leader(), ghost = Ask(UnitIsDeadOrGhost, "player") == true or nil }
        for map, its in pairs(char.copies) do
            if now - its.at > HOURS then char.copies[map] = nil end
        end
    elseif what == "reset" then
        was = was or { at = now }
        was.reset, was.led, was.apart, was.ghost = true, Leader(), nil, nil
        char.copies[id] = was
    end
end)

------------------------------------------------------------------ a battleground

-- The game may tell only a moment after the loading screen how it stands with it.
local function Match(tries)
    if not (Game.IsField(Game.Place()) and ns.Wants("in:bg")) then return end
    local state, seconds = Number((Ask(C_PvP and C_PvP.GetActiveMatchState))) or 0, Game.MatchSeconds()
    if state > RUNS then return end
    if state > 0 and (state < RUNS or seconds and seconds < MINUTE) then return Show(W.game, GREEN) end
    if state == RUNS and seconds then return Show(W.on, ORANGE, W.long:format(Totals.Span(seconds, true))) end
    if tries > 1 then ns.After(AGAIN, function() Match(tries - 1) end) end
end
ns.On({ "PLAYER_ENTERING_WORLD" }, function(_, login, reload)
    entered = not (login or reload) and GetTime() or nil
    if ns.char and entered then ns.After(SOON, function() Match(TRIES) end) end
end)

-- The line, nil before the first; for the tests.
function Arrivals.Parts() return { frame = frame } end
