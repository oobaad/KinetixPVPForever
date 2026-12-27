-- The line under the zone's name as he zones in (Arrivals.lua): whether the copy of a dungeon or raid is a new one or one he
-- was in before, and how long a battleground's game has been on; alone, as a ghost, after a reset, in groups of his own and
-- of others, in raids with and without a lockout. Above all when nothing is said, as nobody can know. Every name in it but
-- the game's own is made up.
-- usage (from the project's folder): lua tests/arrivals_test.lua KinetixPVPForever [stop]
local addonDir = arg[1] or "KinetixPVPForever"
local World = dofile("tests/madeup_game.lua")

local count, failed = 0, 0
local function check(ok, what)
    count = count + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. what)
        if arg[2] == "stop" then os.exit(1) end
    end
end
local function same(got, want, what)
    check(got == want, ("%s: got [%s], wanted [%s]"):format(what, tostring(got), tostring(want)))
end

local SCHOLO, MONASTERY, ONYXIA, DEEPS, WARSONG, ARATHI = 289, 189, 249, 3052, 489, 529
local TANARIS = 1446
local NEW, OLD = "New instance", "Existing instance"

local function Start(game, opt)
    opt = opt or {}
    opt.game = game or {}
    local w = World(addonDir, opt):load():ready()
    w.pass(0.5)
    return w
end
-- So long passes for the line too, a tenth of a second at a time.
local function Runs(w, seconds)
    for _ = 1, math.floor(seconds * 10 + 0.5) do
        local frame = w.own.Arrivals.Parts().frame
        if frame and frame:IsShown() then frame.scripts.OnUpdate(frame, 0.1) end
    end
end
-- What the line says, and it is gone: "Existing instance / 3 of 8 bosses dead, you left 12 minutes ago".
local function Line(w)
    local frame = w.own.Arrivals.Parts().frame
    if not (frame and frame:IsShown()) then return "" end
    local rest = frame.rest:GetText() or ""
    local words = frame.words:GetText() .. (rest ~= "" and " / " .. rest or "")
    Runs(w, 10)
    check(not frame:IsShown(), "it is gone again: " .. words)
    return words
end
-- He goes in; what is said at once, and after his first spell there.
local copies = 100
local function In(w, map, copy)
    copies = copies + 1
    w.dungeon(map, copy or copies)
    w.pass(4)
    return Line(w)
end
local function Casts(w)
    w.casts()
    w.pass(0.5)
    return Line(w)
end
local function Out(w, seconds)
    w.out(TANARIS)
    w.pass(seconds or 600)
    same(Line(w), "", "nothing out in the world")
end
-- So many of its bosses die, by their order; how many it has.
local function Kill(w, map, many)
    local its = w.ns.Dungeons.Of(map)[1]
    for _, boss in ipairs(its.bosses) do
        if not boss.extra and many > 0 then
            many = many - 1
            w.boss(boss.id or boss[1], "Some Boss", 30)
            w.pass(5)
        end
    end
    return its.usual
end
local function Reset(w, name) w.fire("CHAT_MSG_SYSTEM", name .. " has been reset.") end
local GRIM, ZUL = { name = "Grimtusk Ironjaw", class = "SHAMAN" }, { name = "Zulgar Stormhoof", class = "PRIEST" }
local function Leads(its) return { name = its.name, class = its.class, lead = true } end

------------------------------------------------------------------ alone

do
    local w = Start()
    same(Line(w), "", "nothing as he comes into the game")
    same(In(w, SCHOLO, 11), NEW, "alone, for the first time")
    same(Casts(w), "", "his first spell says nothing more")
    -- He looks out, and nothing has happened in there.
    Out(w, 20)
    same(In(w, SCHOLO, 11), OLD, "out for a moment, and in again")
    same(Casts(w), "", "his spell has nothing to add")
    Out(w, 180)
    same(In(w, SCHOLO, 11), OLD .. " / You left 3 minutes ago", "and three minutes later")
    local of = Kill(w, SCHOLO, 3)
    w.pass(10)
    Out(w, 720)
    same(In(w, SCHOLO, 11), ("%s / 3 of %d bosses dead, you left 12 minutes ago"):format(OLD, of), "with three of them dead")
    Out(w, 5)
    same(In(w, SCHOLO, 11), ("%s / 3 of %d bosses dead"):format(OLD, of), "he left a moment ago")
    -- It is reset.
    Out(w, 60)
    Reset(w, "Scholomance")
    same(In(w, SCHOLO, 12), NEW, "it was reset")
    same(Casts(w), "", "which his spell bears out")
    -- Reset, and the game takes the same number once more.
    Kill(w, SCHOLO, 1)
    Out(w, 60)
    Reset(w, "Scholomance")
    same(In(w, SCHOLO, 12), NEW, "reset, whatever its number is")
    same(Casts(w), "", "the number says nothing against that")
    same(#w.ns.char.runs, 3, "and it is another run")
end

-- Longer ago than it stays by itself: only the number knows.
do
    local w = Start()
    In(w, SCHOLO, 21)
    Casts(w)
    local of = Kill(w, SCHOLO, 2)
    Out(w, 2700)
    same(In(w, SCHOLO, 21), "", "after three quarters of an hour nothing is said at once")
    same(Casts(w), ("%s / 2 of %d bosses dead, you left 45 minutes ago"):format(OLD, of), "his first spell tells that it is the same")
    same(#w.ns.char.runs, 1, "as it is in the log")
    Out(w, 7500)
    same(In(w, SCHOLO, 22), "", "nor after two hours")
    same(Casts(w), NEW, "it tells that it is another")
    Out(w, 7 * 3600)
    same(In(w, SCHOLO, 23), NEW, "and seven hours later it is new without a look")
    -- He casts nothing for a long time.
    Kill(w, SCHOLO, 1)
    Out(w, 2700)
    same(In(w, SCHOLO, 23), "", "the same later")
    w.pass(400)
    same(Casts(w), "", "so late it is told no more")
end

-- He dies, and runs back.
do
    local w = Start()
    In(w, SCHOLO, 31)
    Casts(w)
    Kill(w, SCHOLO, 1)
    w.game.dead = true
    w.die()
    Out(w, 90)
    w.game.dead = false
    same(In(w, SCHOLO, 31), "", "nothing as he runs back after a death")
    same(Casts(w), "", "nor with his next spell")
    w.game.dead = true
    w.die()
    Out(w, 90)
    w.game.dead = false
    same(In(w, SCHOLO, 32), "", "the same with another")
    same(Casts(w), NEW, "but where it turns out to be a new one")
    w.game.dead = true
    w.die()
    Out(w, 90)
    Reset(w, "Scholomance")
    w.game.dead = false
    same(In(w, SCHOLO, 33), NEW, "or was reset meanwhile")
end

-- The interface is loaded anew, or he logs in, in there and outside.
do
    local w = Start()
    In(w, SCHOLO, 41)
    Casts(w)
    local of = Kill(w, SCHOLO, 2)
    w.game.copy = 41
    local v = w.again({}, 3)
    v.fire("PLAYER_ENTERING_WORLD", false, true)
    v.pass(25)
    same(Line(v), "", "nothing after a /reload in there")
    same(Casts(v), "", "nor with a spell")
    Out(v, 300)
    v = v.again({}, 3).ready()
    same(In(v, SCHOLO, 41), ("%s / 2 of %d bosses dead, you left 5 minutes ago"):format(OLD, of), "what he left is known after a /reload")
    v = v.again({ inside = false, map = TANARIS }, 1200).ready()
    v.pass(1)
    same(Line(v), "", "nothing at a login")
    same(In(v, SCHOLO, 41), "", "he left the game in there: nothing at once")
    local words = Casts(v)
    check(words:find("^" .. OLD .. " / 2 of %d+ bosses dead, you left %d+ minutes ago$") ~= nil, "but with a spell: " .. words)
end

-- A log from before all this was kept: nothing at once, as nobody knows whether it was reset.
do
    local w = Start()
    In(w, SCHOLO, 51)
    Kill(w, SCHOLO, 1)
    Out(w, 60)
    w.ns.char.copies, w.ns.char.runs[1].copy = nil, nil
    same(In(w, SCHOLO, 52), "", "a run of an older version")
    same(Casts(w), "", "whose number nobody knows")
end

-- Several parts of one dungeon: all that died in it counts.
do
    local w = Start()
    same(In(w, MONASTERY, 61), NEW, "a dungeon of several parts")
    local parts = w.ns.Dungeons.Of(MONASTERY)
    for i = 1, 2 do
        w.boss(parts[i].bosses[1].id or parts[i].bosses[1][1], "Boss", 30)
        w.pass(5)
    end
    Out(w, 120)
    same(In(w, MONASTERY, 61), OLD .. " / 2 bosses dead, you left 2 minutes ago", "two died, in two of its parts")
end

------------------------------------------------------------------ in a group

-- Somebody else leads: they may have been in there long before him.
do
    local w = Start()
    w.joins({ Leads(GRIM) }, false)
    same(In(w, SCHOLO, 71), "", "in somebody's group, for the first time")
    same(Casts(w), "", "his spell tells nothing either")
    local of = Kill(w, SCHOLO, 2)
    Out(w, 240)
    same(In(w, SCHOLO, 71), "", "with the same group again: nobody tells at once")
    same(Casts(w), ("%s / 2 of %d bosses dead, you left 4 minutes ago"):format(OLD, of), "it is the same")
    Out(w, 240)
    same(In(w, SCHOLO, 72), "", "once more")
    same(Casts(w), NEW, "they have reset it")
    -- Another group, which is in there already.
    Kill(w, SCHOLO, 1)
    Out(w, 60)
    w.joins({ Leads(ZUL) }, false)
    same(In(w, SCHOLO, 73), "", "in another group")
    same(Casts(w), "", "another number: it may have been theirs for an hour")
    -- And his own again.
    Out(w, 60)
    w.joins(nil)
    same(In(w, SCHOLO, 74), "", "alone again, after theirs")
    same(Casts(w), NEW, "his own is a new one")
end

-- He goes from his own copy to a group, and back to being alone.
do
    local w = Start()
    In(w, SCHOLO, 81)
    Casts(w)
    Kill(w, SCHOLO, 1)
    Out(w, 60)
    w.joins({ Leads(GRIM) }, false)
    w.pass(60)
    w.joins(nil)
    same(In(w, SCHOLO, 82), "", "he was in somebody's group since: his own may be gone")
    same(Casts(w), NEW, "as his spell tells")
end

-- He leads.
do
    local w = Start()
    w.joins({ GRIM, ZUL }, true)
    same(In(w, SCHOLO, 91), NEW, "he leads his own group")
    Kill(w, SCHOLO, 1)
    Out(w, 60)
    same(In(w, SCHOLO, 91), "", "again: he may have gone without them")
    Casts(w)
    Out(w, 60)
    Reset(w, "Scholomance")
    same(In(w, SCHOLO, 92), NEW, "and he has reset it")
    Out(w, 60)
    -- One he had to himself, before he invited anyone.
    w.joins(nil)
    Reset(w, "Scholomance")
    In(w, SCHOLO, 93)
    local of = Kill(w, SCHOLO, 2)
    Out(w, 60)
    w.joins({ GRIM }, true)
    same(In(w, SCHOLO, 93), ("%s / 2 of %d bosses dead, you left 1 minute ago"):format(OLD, of), "his own from before, with company")
end

-- The lead comes to him in a group that was somebody else's.
do
    local w = Start()
    w.joins({ Leads(GRIM), ZUL }, false)
    w.pass(60)
    w.joins({ ZUL }, true)
    same(In(w, SCHOLO, 94), "", "the lead was handed to him: theirs may be there already")
    Out(w, 30)
    w.joins(nil)
    w.joins({ ZUL }, true)
    same(In(w, MONASTERY, 95), NEW, "a group of his own after it")
end

-- He who leads runs the addon, and tells that he has reset it.
do
    local w = Start()
    w.joins({ Leads(GRIM) }, false)
    In(w, SCHOLO, 96)
    Kill(w, SCHOLO, 1)
    Out(w, 60)
    w.fire("CHAT_MSG_ADDON", "KinetixPVP", "I1;289", "PARTY", GRIM.name)
    w.pass(1)
    same(In(w, SCHOLO, 97), NEW, "the leader has reset it, as his addon tells")
    Out(w, 60)
    w.fire("CHAT_MSG_ADDON", "KinetixPVP", "I1;289", "PARTY", GRIM.name)
    w.joins({ Leads(ZUL) }, false)
    same(In(w, SCHOLO, 98), "", "but not for another group's")
end

------------------------------------------------------------------ raids

do
    local w = Start({ saves = { { map = DEEPS, name = "The Barrow Deeps", left = 3 * 86400, dead = { Chillhowl = true, Amethrax = true },
        bosses = { "Chillhowl", "Amethrax", "Third", "Fourth", "Fifth", "Sixth", "Seventh", "Eighth", "Ninth" } } } })
    w.pass(5)
    w.joins({ Leads(GRIM) }, false, true)
    same(In(w, DEEPS, 101), OLD .. " / 2 of 9 bosses dead", "a raid he is saved to")
    same(Casts(w), "", "and that is that")
    Out(w, 600)
    same(In(w, DEEPS, 102), OLD .. " / 2 of 9 bosses dead, you left 10 minutes ago", "whatever its number")
    same(Casts(w), "", "which says nothing against the lockout")
end
do
    local w = Start()
    w.joins({ GRIM, ZUL }, true, true)
    same(In(w, ONYXIA, 103), NEW, "his own raid, nobody saved")
    Out(w, 60)
    w.joins({ Leads(GRIM), ZUL }, false, true)
    same(In(w, DEEPS, 104), "", "somebody else's: nobody knows")
    Out(w, 60)
    w.env.GetInstanceLockTimeRemaining = function() return 58, false, 9, 4 end
    same(In(w, DEEPS, 105), OLD .. " / 4 of 9 bosses dead, you left 1 minute ago", "but the game asks him about it")
end

------------------------------------------------------------------ battlegrounds

local function Field(field, state, lasted, late, game)
    local w = Start(game)
    w.queue(field == WARSONG and "Warsong Gulch" or "Arathi Basin", "active")
    w.travel(field)
    if not late then w.game.state, w.game.lasted = state, lasted end
    w.pass(2)
    w.game.state, w.game.lasted = state, lasted
    w.pass(3)
    return Line(w), w
end
do
    same(Field(WARSONG, 2, 40), "New game", "its gates are shut")
    same(Field(WARSONG, 3, 30), "New game", "they have just opened")
    same(Field(ARATHI, 3, 740), "Game in progress / Running for 12 minutes", "it has been on for a while")
    same(Field(ARATHI, 3, 740, true), "Game in progress / Running for 12 minutes", "and where the game tells it late")
    same(Field(ARATHI, 5, 900), "", "it is over")
    same(Field(ARATHI, 0, nil), "", "the game tells nothing")
    local _, w = Field(ARATHI, 3, 740)
    local v = w.again({}, 3)
    v.fire("PLAYER_ENTERING_WORLD", false, true)
    v.pass(10)
    same(Line(v), "", "nothing after a /reload in there")
end

------------------------------------------------------------------ the line, and its switches

do
    local w = Start()
    w.env.SubZoneTextString = w.env.CreateFrame("Frame", nil, w.env.UIParent)
    w.dungeon(SCHOLO, 111)
    w.pass(0.2)
    local frame = w.own.Arrivals.Parts().frame
    check(frame:IsShown() and frame.alpha == 0, "it comes into view")
    local at = frame.points[1]
    check(at[1] == "TOP" and at[2] == w.env.SubZoneTextString and at[3] == "BOTTOM", "under the zone's own lines")
    Runs(w, 0.3)
    check(frame.alpha > 0.4 and frame.alpha < 0.8, "more and more: " .. frame.alpha)
    -- A loading screen is before it.
    w.fire("LOADING_SCREEN_ENABLED")
    Runs(w, 30)
    check(frame:IsShown() and frame.alpha < 0.8, "it waits behind a loading screen")
    w.fire("LOADING_SCREEN_DISABLED")
    Runs(w, 1)
    same(frame.alpha, 1, "there in all")
    w.ns.Switches.Set({ "in:run" }, false)
    check(not frame:IsShown(), "turned off it goes")
    Out(w, 5)
    same(In(w, SCHOLO, 111), "", "and none comes")
    same((select(1, Field(WARSONG, 2, 40))), "New game", "the other one stays")
    w.ns.Switches.Set({ "in:run" }, true)
    Out(w, 5)
    same(In(w, SCHOLO, 111), OLD, "on again")
    -- Without the runs nobody knows.
    w.ns.Switches.Set({ "log:runs" }, false)
    Out(w, 5)
    same(In(w, SCHOLO, 112), "", "where his runs are not written down")
    w.pass(10)
    w.ns.Switches.Set({ "log:runs" }, true)
    w.pass(5)
    same(Line(w), "", "nothing as that is turned on in there")
end

print(failed == 0 and ("pvp arrivals: ok (%d checks)"):format(count) or ("pvp arrivals: %d of %d FAILED"):format(failed, count))
os.exit(failed == 0)
