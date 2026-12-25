-- How the window comes and goes (Core/Loader.lua, the window's Start.lua): that nothing of it is there until it is called for,
-- by whatever leads to it; that it waits for the end of a fight; what the player is told where its folder is turned off,
-- missing or of another version; that all the rest gets by without it for a whole evening; and that of its pages only those
-- are made that he opens. All of it by the addon's own table: the stand-in the other tests have (madeup_addons.lua) loads
-- the window by itself. Every name in it is made up.
-- usage (from the project's folder): lua tests/loading_test.lua KinetixPVPForever [stop]
local addonDir = arg[1] or "KinetixPVPForever"
local World = dofile("tests/madeup_game.lua")
local FOLDER = "KinetixPVPForever_Window"

local count, failed = 0, 0
local function check(ok, what)
    count = count + 1
    if not ok then
        failed = failed + 1
        if failed < 40 then print("FAIL " .. what) end
        if arg[2] == "stop" then os.exit(1) end
    end
end
local function same(got, want, what)
    check(got == want, ("%s: got [%s], wanted [%s]"):format(what, tostring(got), tostring(want)))
end
-- He is in the world; what he is told from then on, in the chat and in red.
local function New(game, opt)
    opt = opt or {}
    opt.game = game or {}
    local w = World(addonDir, opt):load():ready()
    w.said, w.errors = {}, {}
    return w
end
local function Told(w) return table.concat(w.said, " / ") .. " | " .. table.concat(w.errors, " / ") end
local function Frame(w) return w.env.KinetixPVPForeverFrame end
local function Loaded(w) return w.own.Window ~= nil end
local function Slash(w, words) w.env.SlashCmdList.KINETIXPVPFOREVER(words or "") end
local function Key(w) w.env.KinetixPVPForever_Toggle() end
local function Minimap(w)
    for _, f in ipairs(w.frames) do
        if f.parent == w.env.Minimap and f.kind == "Button" and f.scripts.OnClick then return f end
    end
end
-- The pages whose pieces were made, in the order of their names.
local function Made(w)
    local list = {}
    for _, its in ipairs(w.own.Pages.List()) do
        if its.made then list[#list + 1] = (its.side and its.side .. " " or "") .. its.key end
    end
    table.sort(list)
    return table.concat(list, ", ")
end
local LATER = "The window opens after this fight."

------------------------------------------------------------------ nothing of it is there until he wants it

do
    local w = New()
    local many = #w.frames
    check(not Loaded(w) and Frame(w) == nil, "no window as the game starts")
    same(w.own.IsOpen(), false, "it is not open")
    for _, name in ipairs({ "InView", "Redraw", "Again", "Close", "Resize", "Settle", "Grip" }) do
        same(w.own[name](), nil, name .. "(): nothing comes of it")
    end
    w.own.Changed()
    w.pass(5)
    check(not Loaded(w), "what is asked of it does not load it, nor does a change of the log")
    same(#w.frames, many, "and makes nothing")
    same(Told(w), " | ", "and nothing is said")
end
-- By each of the ways he has: typed, his key, the button at the minimap; and closed the same way.
for name, Way in pairs({ typed = Slash, key = Key, minimap = function(w) w.click(Minimap(w)) end }) do
    local w = New()
    Way(w)
    check(Loaded(w) and Frame(w).shown and w.own.IsOpen(), "opened: " .. name)
    same(w.own.InView(), "summary", "on the Summary: " .. name)
    Way(w)
    check(not Frame(w).shown and not w.own.IsOpen(), "closed: " .. name)
    local frames = #w.frames
    Way(w)
    same(#w.frames, frames, "opened once more nothing is made twice: " .. name)
    same(Told(w), " | ", "nothing is said: " .. name)
end
-- Straight to a page.
do
    local w = New()
    Slash(w, "settings")
    same(w.own.InView(), "settings", "/kpp settings, the first thing he types")
    same(Made(w), "settings", "and no other page is made")
end
-- What else leads into it: a game's card, a run's, a challenge, a rank, a place, the later version. Each the first thing he
-- does, with the window not loaded yet. What is asked for is what is in view.
do
    local Scenes = dofile("tests/scenes.lua")
    for name, its in pairs({
        OpenGame = { 3, "history", "week" }, OpenRun = { 2, "history", "runs" }, OpenPlace = { "bg:489", "field", "week" },
        OpenChallenge = { "streak", "challenges", "week" }, OpenRank = { 5, "rise", "week" } }) do
        local w = Scenes[its[3]](addonDir, {})
        check(not Loaded(w), "the window is not loaded yet: " .. name)
        local what = its[1]
        if name == "OpenChallenge" then what = w.own.Challenges.LIST[1].key end
        w.own[name](what)
        check(Loaded(w) and w.own.IsOpen(), "opened: " .. name)
        local Over = w.own.Pages.Over()
        same(Over and Over.key or w.own.Tabs.Picked(), its[2], "in view: " .. name)
        w.pass(1)
    end
end

------------------------------------------------------------------ in a fight

do
    local w = New({}, { inFight = true })
    Slash(w)
    check(not Loaded(w), "nothing is loaded in a fight")
    same(Told(w), " | " .. LATER, "he is told why")
    w.pass(30)
    check(not Loaded(w), "nor while it goes on")
    w.peace()
    check(Loaded(w) and w.own.IsOpen(), "it opens as the fight is over")
    same(#w.blocked, 0, "nothing the game forbids")
end
-- What he asked for last counts, with all he asked for; once opened it is not opened again after the next fight.
do
    local w = New({}, { inFight = true })
    Slash(w)
    w.own.Page("gear", "pve")
    w.peace()
    same(w.own.InView() .. " " .. tostring(w.own.char.side), "gear pve", "the page he asked for last")
    w.own.Close()
    w.fight()
    w.peace()
    check(not w.own.IsOpen(), "the next fight opens nothing")
end
-- Loaded before, it opens and closes in a fight like any other window.
do
    local w = New()
    Slash(w)
    Slash(w)
    w.fight()
    Slash(w)
    check(w.own.IsOpen(), "loaded before the fight, it opens in it")
    same(Told(w), " | ", "and nothing is said")
    w.peace()
    check(w.own.IsOpen(), "and stays as the fight is over")
end

------------------------------------------------------------------ its folder

-- Loaded by the game's own list of addons, not by him: nothing is seen of it, and it opens as ever.
do
    local w = New()
    check(w.env.C_AddOns.LoadAddOn(FOLDER), "the button in the game's list")
    check(Loaded(w) and Frame(w) == nil and not w.own.IsOpen(), "nothing is seen of it")
    Slash(w)
    check(w.own.IsOpen(), "and it opens")
    same(Told(w), " | ", "without a word")
end
-- Turned off in that list: he has just asked for it, so it is turned on.
do
    local w = New({ window = "DISABLED" })
    Slash(w)
    check(Loaded(w) and w.own.IsOpen(), "turned off, it is turned on")
    same(Told(w), " | ", "without a word")
end
-- What he is told where it is not to be had. The addon goes on, and he is told again as he asks again.
local ENDS = " Install the addon again, then restart the game."
for name, its in pairs({
    missing = { { window = "MISSING" }, "Its folder " .. FOLDER .. " is missing." .. ENDS },
    broken = { { window = "CORRUPT" }, "Its folder " .. FOLDER .. " is missing." .. ENDS },
    older = { { windowVersion = "1.9.9" }, "The addon is version %s, but its window is 1.9.9." .. ENDS } }) do
    local w = New(its[1])
    local words = "KinetixPVPForever: " .. its[2]:format(w.own.VERSION)
    for time = 1, 2 do
        w.said = {}
        Slash(w)
        same(Told(w), words .. " | ", name .. ": he is told, time " .. time)
        check(not Loaded(w) and Frame(w) == nil, name .. ": and nothing is opened")
    end
    w.own.Page("gear")
    w.own.OpenGame(1)
    w.own.Changed()
    w.pass(5)
    check(not Loaded(w), name .. ": the addon goes on without it")
    -- In a fight, too, it is only looked for afterwards.
    w.said, w.errors = {}, {}
    w.fight()
    Slash(w)
    same(Told(w), " | " .. LATER, name .. ": in a fight he is told that it opens later")
    w.peace()
    same(w.said[1], words, name .. ": and after it why it does not")
end
-- Updated while he plays: the game has the older addon in its memory, and reads the newer window's files. None of them does
-- anything, and he is told to load the interface anew.
do
    local w = New({ windowVersion = "1.9.9" })
    w.own.VERSION = "1.9.9"
    local frames, timers, keys = #w.frames, #w.timers, {}
    for key in pairs(w.own) do keys[key] = true end
    Slash(w)
    same(Told(w), "KinetixPVPForever: The addon was updated while you play. Type /reload to finish. | ", "newer files than the addon has")
    check(not Loaded(w) and Frame(w) == nil and not w.own.IsOpen(), "nothing of the window is there")
    same(#w.frames .. " " .. #w.timers, frames .. " " .. timers, "nothing was made, and nothing waits")
    for key in pairs(w.own) do check(keys[key], "nothing was put into the addon: " .. key) end
    w.said = {}
    Slash(w)
    same(Told(w), "KinetixPVPForever: The addon was updated while you play. Type /reload to finish. | ", "the same the next time")
    w.own.Changed()
    w.pass(5)
end

------------------------------------------------------------------ its pages

-- Each is made as it is opened for the first time, and stays.
do
    local w = New()
    Slash(w)
    same(Made(w), "pvp summary", "the first opening makes the Summary alone")
    w.own.Page("ranks")
    same(Made(w), "pvp ranks, pvp summary", "and the Ranks as he opens them")
    local frames = #w.frames
    w.own.Page("summary")
    w.own.Page("ranks")
    same(#w.frames, frames, "back and forth makes nothing anew")
    w.own.Page("summary", "pve")
    same(Made(w), "pve summary, pvp ranks, pvp summary", "the other half's Summary as he turns to it")
    -- What the page is told as the window opens or closes is told to those there are; one never made is not asked.
    w.own.Close()
    Slash(w)
    same(Made(w), "pve summary, pvp ranks, pvp summary", "closed and opened: no more than before")
end
-- Every page of either half as the very first one, and all that is asked of the pages while none but it is made.
do
    local keys = {}
    do
        local w = New()
        Slash(w)
        for _, side in ipairs({ "pvp", "pve" }) do
            for _, its in ipairs(w.own.Pages.Menu(side)) do keys[#keys + 1] = { its.key, side, (its.side and its.side .. " " or "") .. its.key } end
        end
    end
    check(#keys >= 20, "all pages of both halves")
    for _, its in ipairs(keys) do
        local w = New()
        w.own.Page(its[1], its[2])
        same(w.own.InView(), its[1], "the first he opens: " .. its[3])
        same(Made(w), its[3], "that one alone is made: " .. its[3])
        w.own.Changed()
        w.fire("PLAYER_EQUIPMENT_CHANGED", 1, false)
        w.fire("GUILD_ROSTER_UPDATE")
        w.watch(1)
        w.own.Resize()
        w.own.Close()
        w.pass(1)
        w.own.Toggle()
        same(w.own.InView(), "summary", "opened again it is on the Summary: " .. its[3])
    end
end

------------------------------------------------------------------ an evening without it

-- A battleground won, one left early, a kill in the world, a quest, a dungeon, one of the guild who hears of his gear: he never
-- opens the window. The log has it all, the card came and the messages went out. Then a rank gained, whose screen opens it by
-- itself; and what the window shows has all of the evening.
do
    local net = dofile("tests/network.lua")(World, addonDir)()
    local quests = { [7] = { name = "A Quest!", honor = 398, points = 250 } }
    local odoba = net.add("Odoba", { level = 60, total = 5300, limit = 14, honor = 100, quests = quests, here = { [7] = true } })
    local grim = net.add("Grimtusk", { level = 60, total = 8250, limit = 14, class = "SHAMAN" })
    for _, w in ipairs({ odoba, grim }) do net.login(w) end
    net.pass(30)
    local char, own = odoba.env.KinetixPVPForeverChar, odoba.own
    local function Card() return (own.ResultCard.Frame()) end
    odoba.travel(489)
    odoba.pass(400)
    odoba.kill(3)
    odoba.theEnd(0, 300, 100)
    odoba.pass(5)
    odoba.travel(1434)
    odoba.pass(5)
    check(Card() and Card():IsVisible(), "the card of the game came")
    odoba.pass(60)
    odoba.travel(529)
    odoba.pass(200)
    odoba.travel(1434)
    odoba.pass(30)
    odoba.kill(1)
    odoba.honor(40, 6)
    odoba.points(250)
    odoba.honor(398, 5)
    odoba.handIn(7)
    odoba.pass(10)
    local bosses = own.Dungeons.Get("run:798").bosses
    odoba.dungeon(own.Dungeons.Get("run:798").map)
    odoba.sees()
    for i, boss in ipairs(bosses) do
        odoba.pass(120)
        odoba.boss(boss.id > 0 and boss.id or 9000 + i, boss.name, 45)
    end
    odoba.pass(10)
    odoba.dungeon()
    odoba.pass(10)
    net.pass(30)
    local there = {}
    for _, entry in ipairs(char.log) do
        local kind = tostring(entry.key):match("^(bg:%d+)$") or tostring(entry.key):match("^%a+")
        there[kind] = (there[kind] or 0) + 1
    end
    same(there["bg:489"], 1, "in the log: the game won")
    same(there["bg:529"], 1, "in the log: the one he left")
    check(there.quest, "in the log: the quest")
    check(char.runs[1] and #char.runs == 1, "the dungeon's run is kept")
    for _, w in ipairs({ odoba, grim }) do
        check(not Loaded(w), "nothing that happened has loaded the window")
        same(#w.blocked, 0, "nothing the game forbids")
        check(not Told(w):find("missing", 1, true) and not Told(w):find("window", 1, true), "nobody was told of a window")
    end
    check(next(grim.env.KinetixPVPForeverChar.people), "what he shares arrived without either window")
    odoba.points(2000)
    odoba.pass(30)
    same(tostring(own.InView()), "rise", "a rank gained: its screen opens the window by itself")
    same(Made(odoba), "rise", "and nothing else of it is made")
    local rows = {}
    for _, its in ipairs((own.PageTotals.Summary())) do rows[its.key] = its end
    same(rows["bg:489"].won, 1, "with all of it: a win in Warsong Gulch")
end

print(("pvp loading: %s"):format(failed == 0 and ("ok (%d checks)"):format(count) or ("%d of %d FAILED"):format(failed, count)))
