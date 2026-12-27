-- That the addon stays light: how much of the computer's memory it takes as the game starts, and as the window is opened;
-- that nothing of it runs while nothing happens; that it does not listen to what the game tells many times a second; and how
-- much work it is to draw each page again, after some weeks of play and after a year or more. The work is counted in steps
-- of the language, so that it comes out the same on every computer. The figures are those of the made-up game: they say what
-- a change adds, not what the real game shows.
-- usage (from the project's folder): lua tests/light_test.lua KinetixPVPForever [show]     show: all of the figures
local addonDir = arg[1] or "KinetixPVPForever"
local SHOW = arg[2] == "show"

local count, failed = 0, 0
local function check(ok, what)
    count = count + 1
    if ok then return end
    failed = failed + 1
    print("FAIL " .. what)
end

-- What each file leaves in memory, its code, words and tables together: in KB, as it is read.
local real, files, phase = loadfile, {}, "at login"
local function Now()
    collectgarbage()
    collectgarbage()
    return collectgarbage("count")
end
loadfile = function(path, mode, env)
    local before = Now()
    local chunk, why = real(path, mode, env)
    if not chunk then return chunk, why end
    return function(...)
        chunk(...)
        chunk = nil
        files[#files + 1] = { name = path:match("([^/\\]+)$"), size = Now() - before, phase = phase }
    end
end
local World = dofile("tests/madeup_game.lua")

------------------------------------------------------------------ memory

-- What it may come to: some room over what it is now. Who has a good reason for more raises it.
local AT_LOGIN, FIRST_OPENED = 1600, 2900
do
    local w = World(addonDir, {})
    local start = Now()
    w.load()
    w.ready()
    local login = Now() - start
    phase = "as the window opens"
    start = Now()
    w.own.Toggle()
    local opened = Now() - start
    if SHOW then
        table.sort(files, function(a, b) return a.size > b.size end)
        for _, its in ipairs(files) do print(("%7.1f KB  %-24s %s"):format(its.size, its.name, its.phase)) end
        print(("\nmemory: %.0f KB at login, %.0f KB more as the window is opened for the first time\n"):format(login, opened))
    end
    check(login <= AT_LOGIN, ("it takes %.0f KB as the game starts, more than %d. What only the window needs belongs in its own folder; "
        .. "a long list may stay as text until somebody asks for it (Dungeons.lua)"):format(login, AT_LOGIN))
    check(opened <= FIRST_OPENED, ("opening the window takes %.0f KB, more than %d. What only one page needs is made as that page is "
        .. "opened (its Make)"):format(opened, FIRST_OPENED))
end
loadfile = real

------------------------------------------------------------------ nothing runs while nothing happens

-- What it set going in ten quiet minutes: timers, and pieces in view that are drawn on in each frame. Before that it has
-- some seconds to end what it had begun.
local function Quiet(w, where)
    w.watch(5)
    w.pass(300)
    local After, by = w.env.C_Timer.After, {}
    w.env.C_Timer.After = function(seconds, fn)
        for level = 2, 8 do
            local at = debug.getinfo(level, "Sl")
            if at and at.short_src:find("KinetixPVPForever", 1, true) and not at.short_src:find("Core.lua", 1, true) then
                by[#by + 1] = ("%s:%d"):format(at.short_src:match("[^/\\]+$"), at.currentline)
                break
            end
        end
        return After(seconds, fn)
    end
    w.pass(600)
    w.env.C_Timer.After = After
    check(#by == 0, ("%s: %d timers in ten quiet minutes, set in %s"):format(where, #by, table.concat(by, ", ", 1, math.min(#by, 3))))
    local moving = 0
    for _, f in ipairs(w.frames) do
        if f.scripts.OnUpdate and f:IsVisible() then moving = moving + 1 end
    end
    check(moving == 0, ("%s: %d pieces still have an OnUpdate, though nothing moves"):format(where, moving))
end
do
    local w = World(addonDir, {}):load():ready()
    Quiet(w, "the window not opened yet")
    w.own.Toggle()
    Quiet(w, "the window open on the Summary")
    w.own.Page("summary", "pve")
    Quiet(w, "the window open on dungeons and raids")
    w.own.Toggle()
    Quiet(w, "the window closed again")
end

------------------------------------------------------------------ what it listens to

-- What the game tells very often, in a fight above all. For two of them there is a reason, and what they set off is little:
-- who is under the pointer or comes into view, for the health of a boss (Runs.lua).
local OFTEN = {}
for name in ([[COMBAT_LOG_EVENT COMBAT_LOG_EVENT_UNFILTERED UNIT_AURA UNIT_HEALTH UNIT_HEALTH_FREQUENT UNIT_MAXHEALTH
    UNIT_POWER_UPDATE UNIT_POWER_FREQUENT UNIT_COMBAT UNIT_TARGET UNIT_THREAT_LIST_UPDATE UNIT_THREAT_SITUATION_UPDATE UNIT_ABSORB_AMOUNT_CHANGED
    UNIT_SPELLCAST_START UNIT_SPELLCAST_SUCCEEDED UNIT_SPELLCAST_CHANNEL_START UNIT_PORTRAIT_UPDATE
    SPELL_UPDATE_COOLDOWN SPELL_UPDATE_USABLE SPELL_UPDATE_CHARGES ACTIONBAR_UPDATE_COOLDOWN ACTIONBAR_UPDATE_USABLE
    ACTIONBAR_UPDATE_STATE BAG_UPDATE BAG_UPDATE_COOLDOWN CURSOR_CHANGED UPDATE_MOUSEOVER_UNIT NAME_PLATE_UNIT_ADDED NAME_PLATE_UNIT_REMOVED
    PLAYER_STARTED_MOVING PLAYER_STOPPED_MOVING PLAYER_STARTED_LOOKING PLAYER_STARTED_TURNING GLOBAL_MOUSE_DOWN GLOBAL_MOUSE_UP
    MODIFIER_STATE_CHANGED UPDATE_UI_WIDGET NEW_RECIPE_LEARNED CHAT_MSG_COMBAT_XP_GAIN]]):gmatch("%S+") do
    OFTEN[name] = true
end
local WELL = { UPDATE_MOUSEOVER_UNIT = true, NAME_PLATE_UNIT_ADDED = true }
do
    local w = World(addonDir, {}):load():ready()
    w.own.Toggle()
    local heard = {}
    for _, f in ipairs(w.frames) do
        for event in pairs(f.events) do heard[event] = true end
    end
    local many = 0
    for event in pairs(heard) do
        many = many + 1
        check(not OFTEN[event] or WELL[event], event .. " comes many times a second: is there one that says it once?")
    end
    if SHOW then print(("it listens to %d events"):format(many)) end
    check(many > 50, "the events were found: " .. many)
end

------------------------------------------------------------------ the pages

-- One who has played for so many entries, 13 a day: battlegrounds, a zone's kills, quests, a run every other day.
local function Player(many)
    local w = World(addonDir, { game = { total = 8795, class = "WARRIOR" } }):load():ready()
    local ns = w.own
    local char, now = ns.char, ns.Game.Time()
    for i = 1, many do
        local at = now - (many - i) * 86400 / 13 - 60
        local won = i % 2 == 0
        local its = { key = i % 3 == 0 and "bg:529" or "bg:489", at = at, till = at + 600, honor = 400, points = 65, kills = 20,
            killHonor = 60, games = 1, won = won and 1 or nil, result = won and "won" or "lost", seconds = 900, blows = 3, deaths = 6,
            damage = 20000 + i, healing = 100, stats = { { 122, 1 }, { 123, 0 } }, group = 1 }
        if i % 13 == 3 then its = { key = "zone:1446", at = at, till = at, kills = 4, killHonor = 300, honor = 300 } end
        if i % 13 == 7 then its = { key = "quest:8367", at = at, honor = 100, times = 1 } end
        its.day = ns.Game.DayOf(at)
        char.log[i] = its
    end
    for i = 1, many // 26 do
        local at = now - (many // 26 - i) * 86400 * 2 - 7200
        char.runs[i] = { map = 209, name = "Zul'Farrak", day = ns.Game.DayOf(at), at = at, till = at + 2400, many = 5, deaths = 1,
            kills = { { 594, 300 }, { 595, 700 }, { 600, 2300 } }, coins = 40000, worth = 90000, loot = { 9379 } }
    end
    ns.Teammates.Anew()
    ns.RunTotals.Anew()
    ns.Changed()
    return w
end
-- How many thousand steps fn() takes.
local EACH = 100
local function Steps(fn)
    local n = 0
    debug.sethook(function() n = n + 1 end, "", EACH)
    fn()
    debug.sethook()
    return n * EACH / 1000
end
-- What a page may take to be drawn again after a year's play, in thousands of steps: nothing changed, and something did; and
-- how many times as much as after some weeks, a tenth of that.
local AGAIN, CHANGED, TIMES = 1300, 5000, 5
do
    local WEEKS, YEAR = 500, 5000
    local few, long = Player(WEEKS), Player(YEAR)
    if SHOW then print("\nthousands of steps to draw a page again, and in brackets after a change; after 500 and after 5,000 entries") end
    few.own.Toggle()
    long.own.Toggle()
    local OF = { field = "bg:489", dungeon = "run:808" }
    for _, its in ipairs(few.own.Pages.List()) do
        if not its.alone then
            local said = {}
            for i, w in ipairs({ few, long }) do
                local ns = w.own
                ns.Page(its.key, its.side, { place = OF[its.key] })
                ns.Redraw()
                said[i] = { Steps(ns.Redraw), Steps(function()
                    ns.Changed()
                    ns.Redraw()
                end) }
            end
            local name = its.key .. (its.side and " (" .. its.side .. ")" or "")
            if SHOW then
                print(("%-20s %6.0f (%5.0f) %8.0f (%5.0f)"):format(name, said[1][1], said[1][2], said[2][1], said[2][2]))
            end
            local much, why = "%s: %.0f thousand steps to draw it again after a year's play, more than %.0f. ",
                "Keep what takes a walk through the history until something changes (PageTotals.lua)"
            check(said[2][1] <= AGAIN, much:format(name, said[2][1], AGAIN) .. "What the game says once and for all is asked for once "
                .. "(Needs in Character.lua)")
            check(said[2][1] <= said[1][1] * TIMES, much:format(name, said[2][1], said[1][1] * TIMES) .. why)
            check(said[2][2] <= CHANGED, ("%s: %.0f thousand steps after a change, more than %d"):format(name, said[2][2], CHANGED))
        end
    end
end

print(failed == 0 and ("pvp light: ok (%d checks)"):format(count) or ("pvp light: %d of %d FAILED"):format(failed, count))
os.exit(failed == 0 and 0 or 1)
