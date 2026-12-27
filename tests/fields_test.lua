-- KinetixPVPForever's pages under the Summary: a battleground's own (BattlegroundPage.lua), that of World PVP
-- (WorldPvpPage.lua) and those of the quests (QuestsPage.lua): what stands at the left and in the list, what is under the
-- pointer and what a click does. The logs are those of scenes.lua; every name in it is made up. Who else is out there or up
-- for something is looked at in fights_test.lua and evenings_test.lua.
-- usage (from the project's folder): lua tests/fields_test.lua KinetixPVPForever [stop]
local C = dofile("tests/company.lua")("pvp fields")
local Scenes = dofile("tests/scenes.lua")
local Places, Read, check, same = C.Places, C.Read, C.check, C.same
local Seen = Read.Seen

local DAY = 86400
local FIELDS = { "bg:489", "bg:529", "bg:30", "bg:2997" }
local CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }

------------------------------------------------------------------ what the tests do and look at

local function Char(w) return w.env.KinetixPVPForeverChar end
local function Here(w) return w.ns.Menu.At().here end
-- One of the logs of scenes.lua with one of the pages open: "bg:489", "world", "quest"; game: the made-up game's figures.
local function Open(scene, key, game, change)
    local w = Scenes[scene](C.addonDir, { game = game })
    if change then change(w) end
    w.ns.OpenPlace(key)
    C.Come(w)
    return w
end
local function Again(w)
    w.ns.Changed()
    w.ns.Redraw()
    C.Come(w)
end
local function Left(w) return Seen(w).Left() end
local function List(w) return Seen.Whole(w) end
local function Page(w) return Left(w) .. "\n--\n" .. List(w) end
local Tips = Seen.Tips
-- Nothing wrong in how what is in view stands, nothing red, and nothing cut short; but for a name as long as none is, where
-- that is said.
local function Stands(w, what, long)
    local at = Places(w)
    for _, wrong in ipairs(at.wrong) do check(false, what .. ": " .. wrong) end
    same(#w.errors, 0, "nothing red: " .. what .. " " .. tostring(w.errors[1]))
    for _, words in ipairs(at.cut) do check(long and #words > 30, what .. ", cut short: " .. words) end
end
-- The first line of the list that begins with some words; and everything from there on.
local function Line(w, begins)
    for line in (List(w) .. "\n"):gmatch("(.-)\n") do if line:sub(1, #begins) == begins then return line end end
end

------------------------------------------------------------------ a battleground's

do
    local w = Open("week", "bg:489", {})
    -- Its four games won gave 1,075 honor, the eight lost 855; what he died is known of four of them alone.
    same(Page(w), "‹ Summary\nWarsong Gulch\n4–8 | 33% won\n11 kills | 5 deaths\nYour 12 games › | I'm up for it\n--\nWhat it gives | "
        .. "honor | Rank Points\nA win | 269 | 100\nA loss | 107 | 25\n0",
        "Warsong Gulch: its games, how he does in one, what one gives, and its rewards")
    same(Seen(w).Tips(true), "Warsong Gulch / Rank Points = 495 / Levels = 10–60 / Largest group = 10\nPer game / Kills = "
        .. "11.1 / Killing blows = 1.2 / Deaths = 4.5\nPer game / Kills = 11.1 / Killing blows = 1.2 / Deaths = 4.5\nI'm up for it / Click: "
        .. "show your guild, communities and friends you're up for it", "at the left under the pointer")
    same(Tips(w), "Win / Games = 4 / Average honor = 269 / Rank Points this week = 100 / Length = 12 min\nLoss / Games = 8 / Average "
        .. "honor = 107 / Rank Points this week = 25 / Length = 12 min\nLegionnaire's Band /   / Kelm Hargunth = Mor'shan Base Camp\nScout's "
        .. "Medallion /   / Kelm Hargunth = Mor'shan Base Camp\nLegionnaire's Sword /   / Kelm Hargunth = Mor'shan Base Camp\nScout's Blade "
        .. "/   / Kelm Hargunth = Mor'shan Base Camp\nOutrider's Bow /   / Kelm Hargunth = Mor'shan Base Camp\nBerserker Bracers /   / Kelm "
        .. "Hargunth = Mor'shan Base Camp\nOutrider's Plate Legguards /   / Kelm Hargunth = Mor'shan Base Camp\nMarks / 0 in your bags and "
        .. "the bank. / 3 of them can be turned in for 100 honor.",
        "in the list under the pointer: none of its rewards within reach, as the game tells no reputation")
    Stands(w, "Warsong Gulch")
    same(Read.Where(w) .. " " .. Read.Lit(w), "pvp field Summary", "under the Summary")

    -- Its reputation: how far the next standing is, in wins too once some are known to have given some.
    w.game.reputation = { [889] = { 2950, 5, 0, 6000 } }
    Again(w)
    same(List(w), "What it gives | honor | Rank Points\nA win | 269 | 100\nA loss | 107 | 25\nFriendly | 2,950 / 6,000 | 3,050 to "
        .. "Honored\n0", "how far the next standing is")
    same(Seen(w).Tip("Friendly"), "Faction 889 / Friendly = 2,950 / 6,000 / To Honored = 3,050", "and under the pointer")
    for _, entry in ipairs(Char(w).log) do
        if entry.key == "bg:489" then entry.rep = entry.result == "won" and 35 or 5 end
    end
    w.game.items = { [20558] = 30 }
    Again(w)
    same(List(w), "What it gives | honor | Rank Points | rep\nA win | 269 | 100 | 35\nA loss | 107 | 25 | 5\nFriendly | 2,950 / 6,000 | "
        .. "88 wins to Honored\n30", "what a game gives of it, how many wins the next one is away, and thirty marks")
    same(Seen(w).Tip("Friendly") .. "\n" .. Seen(w).Tip("30") .. "\n" .. Seen(w).Tip("A win") .. "\n" .. Seen(w).Tip("A loss"), "Faction 8"
        .. "89 / Friendly = 2,950 / 6,000 / To Honored = 3,050 / Wins = 88 / Wins to Exalted = 1,030\nMarks / 30 in your bags and the bank. "
        .. "/ 3 of them can be turned in for 100 honor. / Turn-ins now = 10 / Honor = 1,000\nWin / Games = 4 / Average honor = 269 / Rank "
        .. "Points this week = 100 / Reputation = +35 / Length = 12 min\nLoss / Games = 8 / Average honor = 107 / Rank Points this week = 25 "
        .. "/ Reputation = +5 / Length = 12 min",
        "all of them under the pointer")
    Stands(w, "with its reputation")
    -- Honored, and the last there is.
    w.game.reputation = { [889] = { 11999, 6, 0, 12000 } }
    Again(w)
    same(Line(w, "Honored") .. "\n" .. Seen(w).Tip("Honored"), "Honored | 11,999 / 12,000 | 1 win to Revered\nFaction 889 / Honored = "
        .. "11,999 / 12,000 / To Revered = 1 / Wins = 1 / Wins to Exalted = 601", "one short of the next")
    Stands(w, "one reached")
    w.game.reputation = { [889] = { 42999, 8, 42000, 42000 } }
    Again(w)
    same(Line(w, "Exalted") .. "\n" .. Seen(w).Tip("Exalted"), "Exalted\nFaction 889 / Exalted", "all of them")
    Stands(w, "all of them")
end

-- A click on a piece leads to it on Gear, one on the marks to that page alone; and back.
do
    local w = Open("week", "bg:489", { honor = 20000, items = { [20558] = 30 }, reputation = { [889] = { 500, 6, 0, 12000 } } })
    local at, sold = Seen(w), 0
    for _, piece in ipairs(at.Icons()) do
        local words = at.Point(piece)
        if words:find("Legionnaire", 1, true) or words:find("Warsong", 1, true) and not words:find("Mark", 1, true) then
            w.click(piece)
            same(Read.Where(w), "pvp gear", "on Gear: " .. words:match("^[^/]+"))
            check(Here(w).slot ~= nil and Here(w).came ~= nil, "at its slot, and it is the first there")
            w.ns.Back()
            same(Read.Where(w) .. " " .. Here(w).place, "pvp field bg:489", "and back")
            sold, at = sold + 1, Seen(w)
        end
    end
    check(sold >= 7, "pieces clicked: " .. sold)
    Seen(w).Click("30")
    same(Read.Where(w), "pvp gear", "the marks lead there too")
end

-- The way to all its games, to the Summary, and what leaves the page.
do
    local w = Open("week", "bg:30", {})
    same(Page(w), "‹ Summary\nAlterac Valley\n4–8 | 33% won\n14 kills | 7 deaths\nYour 12 games › | I'm up for it\n--\nWhat it gives | "
        .. "honor\nA win | 279\nA loss | 210\n0\nfrom quests", "Alterac Valley's own: no Rank Points")
    same(Seen(w).Tip("A win"), "Win / Games = 4 / Average honor = 279 / Alterac Valley gives no Rank Points / Length = 25 min", "and why")
    local many = #w.sounds
    Seen(w).Click("‹ Summary")
    same(Read.Where(w) .. " " .. #w.sounds - many, "pvp summary 1", "back on the Summary, with a sound")
    w.ns.OpenPlace("bg:30")
    Seen(w).Click("Your 12 games ›")
    same(Read.Where(w) .. " " .. tostring(Here(w).only), "pvp history bg:30", "its games alone in the History")
    same(Seen(w).Right():match("^[^\n]+"), "All | Alterac", "the newest day of them")
    w.ns.Back()
    same(Read.Where(w), "pvp field", "and back to it")
    w.ns.OpenPlace("bg:529")
    same(Page(w), "‹ Alterac Valley\nArathi Basin\n0–1 | 0% won\n28 kills | 8 deaths\nYour game › | I'm up for it\n--\nWhat it gives | "
        .. "honor | Rank Points\nA win | 100\nA loss | 212 | 25\n0", "one game, and nothing of one won")
    w.ns.Toggle()
    w.ns.Toggle()
    same(Read.Where(w), "pvp summary", "after the window was closed the Summary is there")
    w.ns.OpenPlace("bg:529")
    w.ns.OpenGame(1)
    same(Read.Where(w) .. " " .. Here(w).pick, "pvp history 1", "a game looked for in the History leaves it")
end

-- His games by the game's own count where that has more; then what there was since the log began is under the pointer.
do
    local w = Open("week", "bg:489", { stats = { [52] = "18", [105] = "7" } })
    same(Left(w) .. "\n" .. Seen(w).Tip("7\u{2013}11"), "‹ Summary\nWarsong Gulch\n7–11 | 39% won\n11 kills | 5 deaths\nYour 12 games › | "
        .. "I'm up for it\nWarsong Gulch / Rank Points = 495 / Since December 14 = 4–8 / Levels = 10–60 / Largest group = 10",
        "all there ever were")
end

-- The averages, each by the games it is of: the honor by those that could give some, the others by those that tell of it.
do
    local w = Open("empty", "bg:489", {}, function(w)
        local log = Char(w).log
        for i, its in ipairs({
            { "won", honor = 300, kills = 10, deaths = 0, damage = 40000, healing = 0, seconds = 600, wait = 120, group = 1 },
            { "won", honor = 501, kills = 21, deaths = 3, seconds = 1200, wait = 60, group = 5 },
            { "won", kills = 5, full = true, seconds = 660, group = 5 },            -- his honor was at its cap: it could give none
            { "won", honor = 20, kills = 4, cut = true, group = 1 },                -- of this one a part of the honor is not known
            { "lost", honor = 100, kills = 2, deaths = 5, group = 1 },
            { "lost", kills = 1, deaths = 4, damage = 10001, healing = 900, seconds = 300, group = 1 },     -- this one gave none
            { "draw", honor = 9000, kills = 7, deaths = 2, seconds = 6000 },
            { "left", honor = 7000, kills = 500, deaths = 90, damage = 900000, seconds = 6000 } }) do
            local at = w.server - 7200 + i * 600
            local entry = { key = "bg:489", at = at, till = at, day = w.ns.Game.DayOf(at), games = 1, result = its[1] }
            for key, value in pairs(its) do if key ~= 1 then entry[key] = value end end
            log[#log + 1] = entry
        end
        Char(w).names["bg:489"] = "Warsong Gulch"
    end)
    same(Page(w), "‹ Summary\nWarsong Gulch\n4–2 | 67% won\n7 kills | 3 deaths | 25,001 damage a game\nYour 8 games › | I'm up for it\n"
        .. "--\nWhat it gives | honor | Rank Points\nA win | 401 | 100\nA loss | 50 | 25\n0", "each figure of the right games")
    same(Seen(w).Tips(true) .. "\n" .. Tips(w), "Warsong Gulch / Left early = 1 / Levels = 10–60 / Largest group = 10\nPer "
        .. "game / Kills = 7.1 / Deaths = 2.8 / Damage = 25,001 / Healing = 450 / Queued alone = 2–2 / Queued in a group = 2–0 / Average "
        .. "wait = 2 min / Best win streak = 4\nPer game / Kills = 7.1 / Deaths = 2.8 / Damage = 25,001 / Healing = 450 / Queued alone = 2–2 "
        .. "/ Queued in a group = 2–0 / Average wait = 2 min / Best win streak = 4\nPer game / Kills = 7.1 / Deaths = 2.8 / Damage = 25,001 "
        .. "/ Healing = 450 / Queued alone = 2–2 / Queued in a group = 2–0 / Average wait = 2 min / Best win streak = 4\nI'm up for it / "
        .. "Click: show your guild, communities and friends you're up for it\nWin / Games = 4 / Average honor = 401 / Rank Points this week "
        .. "= 100 / Length = 14 min\nLoss / Games = 2 / Average honor = 50 / Rank Points this week = 25 / Length = 5 min\nLegionnaire's Band "
        .. "/   / Kelm Hargunth = Mor'shan Base Camp\nScout's Medallion /   / Kelm Hargunth = Mor'shan Base Camp\nLegionnaire's Sword /   / "
        .. "Kelm Hargunth = Mor'shan Base Camp\nScout's Blade /   / Kelm Hargunth = Mor'shan Base Camp\nOutrider's Bow /   / Kelm Hargunth = "
        .. "Mor'shan Base Camp\nBerserker Bracers /   / Kelm Hargunth = Mor'shan Base Camp\nOutrider's Plate Legguards /   / Kelm Hargunth = "
        .. "Mor'shan Base Camp\nMarks / 0 in your bags and the bank. / 3 of them can be turned in for 100 honor.", "and of how many")
    Stands(w, "every figure")
    -- A game that ends while the page is open.
    local log = Char(w).log
    log[#log + 1] = { key = "bg:489", at = w.server - 60, till = w.server - 60, day = w.ns.Game.DayOf(w.server), games = 1, result = "won",
        honor = 999, kills = 1, score = { 3, 1 }, seconds = 480, damage = 20124, healing = 2 }
    Again(w)
    same(Page(w), "‹ Summary\nWarsong Gulch\n5–2 | 71% won\n6 kills | 3 deaths | 23,375 damage a game\nYour 9 games › | I'm up for it\n"
        .. "--\nWhat it gives | honor | Rank Points\nA win | 600 | 100\nA loss | 50 | 25\n0", "a game more")
end

-- Words where there is nothing to show; what was left early alone, and one won.
do
    local w = Open("empty", "bg:30", {})
    same(Page(w), "‹ Summary\nAlterac Valley\nNot played\nI'm up for it\n--\n0\nfrom quests", "never played")
    Stands(w, "never played")
    local log, at = Char(w).log, w.server
    local function Put(result, minutes, more)
        local entry = { key = "bg:30", at = at - minutes * 60, till = at - minutes * 60, day = w.ns.Game.DayOf(at), games = 1, result = result }
        for key, value in pairs(more or {}) do entry[key] = value end
        log[#log + 1] = entry
        Again(w)
    end
    Char(w).names["bg:30"] = "Alterac Valley"
    Put("left", 4, { kills = 2, honor = 12 })
    same(Page(w), "‹ Summary\nAlterac Valley\n1 left early\nYour game › | I'm up for it\n--\n0\nfrom quests", "left early, and nothing else")
    Stands(w, "left early")
    Put("won", 5, { kills = 20, honor = 300 })
    same(Page(w), "‹ Summary\nAlterac Valley\n1–0 | 100% won\n20 kills\nYour 2 games › | I'm up for it\n--\nWhat it gives | honor\nA win "
        .. "| 300\n0\nfrom quests", "one won")
    same(Seen(w).Tip("1\u{2013}0"), "Alterac Valley / Rank Points = None / Left early = 1 / Levels = 51–60 / Largest group = 5",
        "the one left early under the pointer")
    Stands(w, "one won")
end

-- The marks: what three of them are turned in for goes by his level.
do
    local w = Open("empty", "bg:489", { items = { [20558] = 2 } })
    local told = {}
    for i, many in ipairs({ 2, 3, 7 }) do
        w.game.items[20558] = many
        Again(w)
        told[i] = Seen(w).Tip(tostring(many))
    end
    same(table.concat(told, "\n"), "Marks / 2 in your bags and the bank. / 3 of them can be turned in for 100 honor.\nMarks / 3 in your "
        .. "bags and the bank. / 3 of them can be turned in for 100 honor. / Turn-ins now = 1 / Honor = 100\nMarks / 7 in your bags and the "
        .. "bank. / 3 of them can be turned in for 100 honor. / Turn-ins now = 2 / Honor = 200", "too few, once, twice and one left over")
    local gives = {}
    for level = 8, 60 do
        w.game.level = level
        local list = {}
        for _, key in ipairs(FIELDS) do list[#list + 1] = tostring(w.ns.PvpQuests.Gives(key) or "-") end
        local words = table.concat(list, " ")
        if words ~= gives.last then gives[#gives + 1], gives.last = level .. ": " .. words, words end
    end
    same(table.concat(gives, " | "), "8: - - - - | 10: 10 - - - | 20: 20 20 - - | 30: 30 30 - 30 | 40: 40 40 - 40 | 50: "
        .. "50 50 - 50 | 51: 50 50 75 50 | 60: 100 100 75 100", "by the level: Warsong, Arathi, Alterac, Darkspear")
end

-- For every class, on both sides: each battleground's rewards by standing, all within the page, each with its tooltip.
do
    local WANT = { Horde = "7 7 7 7 5 9 5 5 9, 5 8 5 5 6 10 6 6 10, 13 14 10 9 9 17 10 9 15, 5 10 3 4 7 11 7 7 10",
        Alliance = "7 8 7 7 5 8 5 5 9, 5 8 5 5 6 10 6 6 10, 13 14 9 10 9 17 10 9 16, 5 10 3 4 7 11 7 7 10" }
    local all = 0
    for _, side in ipairs({ "Horde", "Alliance" }) do
        local pieces = {}
        for _, class in ipairs(CLASSES) do
            local w = Open("empty", FIELDS[1], { faction = side, class = class, items = { [20558] = 30, [20559] = 30, [20560] = 30,
                [274895] = 30 }, finished = { [96912] = true }, taken = { [96913] = { 1, 3 } } })
            for i, key in ipairs(FIELDS) do
                w.ns.OpenPlace(key)
                C.Come(w)
                local what = ("%s, %s %s"):format(key, side, class)
                Stands(w, what)
                local at, many = Seen(w), 0
                for _, piece in ipairs(at.Icons()) do
                    local tip = at.Point(piece)
                    if tip == "" then check(false, "nothing told on a piece: " .. what) end
                    many = many + 1
                end
                pieces[i] = (pieces[i] and pieces[i] .. " " or "") .. many
                all = all + many
            end
            w.point(nil)
            same(#w.errors, 0, "nothing red: " .. side .. " " .. class .. " " .. tostring(w.errors[1]))
        end
        same(table.concat(pieces, ", "), WANT[side], "how many pieces each class has there, " .. side)
    end
    check(all > 500, "pieces looked at: " .. all)
end

------------------------------------------------------------------ World PVP's

-- What the log had before: no deaths, and no spots on a map.
do
    local w = Open("week", "world", {})
    same(Page(w), "‹ Summary\nWorld PVP\n14 | kills\n118 honor | 14 most in a day\nYour fights › | Call for help\n--\nWhere you fought | "
        .. "honor\nHillsbrad Foothills | 14–0 | 118", "World PVP: all there was, and where")
    same(Seen(w).Tips(true) .. "\n" .. Tips(w), "World PVP / Kills = 14 / Honor a kill = 7\nWorld PVP / Kills = 14 / Honor a kill = 7\n"
        .. "Most kills in a day / Thursday, Dec 17\nCall for help / Click: your guild, communities and friends who run KinetixPVPForever get "
        .. "an alert with where you are.\nHillsbrad Foothills / Kills = 14 / Honor = 118 / Last there = Yesterday, 8:40 PM / Deaths counted "
        .. "since December 18. / Click: its map, with every kill and death", "under the pointer: since when the deaths are counted")
    Stands(w, "World PVP")
    Seen(w).Click("Hillsbrad Foothills")
    same(Left(w) .. "\n" .. tostring(w.ns.WorldPvpPage.Parts().chart.Parts().map), "‹ Summary\nHillsbrad Foothills\n14–0 | kills and "
        .. "deaths\n118 honor | 1 day there\nCall for help\n1424", "that place at the left, with its map")
    same(Seen(w).Tip("Hillsbrad Foothills"), "Hillsbrad Foothills / Kills = 14 / Honor = 118 / Last there = Yesterday, 8:40 PM / Deaths "
        .. "counted since December 18. / Click: all places again", "and the way back")
    Stands(w, "a place")
    Seen(w).Click("Hillsbrad Foothills")
    same(Left(w):match("^[^\n]+\n[^\n]+"), "‹ Summary\nWorld PVP", "all of them again")
    Seen(w).Click("Your fights ›")
    same(Read.Where(w) .. " " .. Here(w).only, "pvp history world", "his fights in the History")
end

-- What one kill gave: whole from ten on and where it is, a tenth else, nothing for next to none.
do
    local w = Open("empty", "world", {})
    for _, its in ipairs({ { 23, 36, "0.6" }, { 118, 16, "7.4" }, { 98, 14, "7" }, { 236, 10, "24" }, { 12000, 5, "2,400" },
        { 1, 30, "nil" }, { 0, 5, "nil" }, { 5, 0, "nil" }, { 199, 20, "10" } }) do
        same(w.ns.PageTotals.PerKill(its[1], its[2]), its[3] ~= "nil" and its[3] or nil, its[1] .. " honor for " .. its[2])
    end
    same(Page(w), "‹ Summary\nWorld PVP\nCall for help\n--\nWhere you fought\nNo kills or deaths out in the world yet.",
        "one who has never fought out there")
    Stands(w, "nothing")
end

-- Played: kills and deaths in two zones and the arena, duels, and the arena's chest.
do
    local w = Open("empty", "world", { stats = { [381] = "0", [1501] = "4", [319] = "7", [320] = "2" }, items = {} })
    local function Kill(x, y, honor)
        w.game.at = { x, y }
        w.kill()
        w.game.stats[381] = tostring(tonumber(w.game.stats[381]) + 1)
        if honor then w.honor(honor, 6) end
        w.pass(3)
    end
    local function Die(x, y, by)
        w.game.at = { x, y }
        w.die(by)
        w.pass(10)
    end
    w.travel(1446)
    w.pass(5)
    Kill(0.30, 0.20, 9)
    Kill(0.32, 0.22, 7)
    Kill(0.31, 0.24)
    Die(0.33, 0.21, "player")
    Die(0.50, 0.90)                     -- fallen off something: no player's doing
    w.travel(1434)
    w.pass(5)
    Die(0.10, 0.10, "player")
    w.walk(1434, "Gurubashi Arena")
    w.pass(2)
    Kill(0.31, 0.47, 5)
    w.game.items[18706] = 1
    w.fire("BAG_UPDATE_DELAYED")
    w.pass(2)
    w.travel(1446)
    w.pass(5)
    w.duel("won", { name = "Gruntz Madeup", class = "WARRIOR", race = 1 })
    w.pass(10)
    w.duel("lost", { name = "Gruntz Madeup", class = "WARRIOR", race = 1 })
    w.pass(10)
    w.duel("won", { name = "Mateaa Madeup", class = "MAGE", race = 7 })
    w.pass(10)
    w.duel("won")
    w.pass(10)
    Again(w)
    same(Page(w), "‹ Summary\nWorld PVP\n4–2 | kills and deaths\n21 honor | 4 most in a day\nYour fights › | Call for help\n--\nWhere you "
        .. "fought | honor\nTanaris | 3–1 | 16\nGurubashi Arena | 1–0 | 5\nStranglethorn Vale | 0–1\nDuels | 10–3",
        "all of it: each place, and the duels")
    same(Seen(w).Tips(true) .. "\n" .. Tips(w), "World PVP / Kills and deaths = 4–2 / Counted since December 18. / Kills = 4 / Honor a "
        .. "kill = 5.3 / Arena chests = 1 of 12\nWorld PVP / Kills = 4 / Honor a kill = 5.3 / Arena chests = 1 of 12\nMost kills in a day / "
        .. "Friday, Dec 18\nCall for help / Click: your guild, communities and friends who run KinetixPVPForever get an alert with where you "
        .. "are.\nTanaris / Kills = 3 / Deaths = 1 / Honor = 16 / Last there = Today, 12:45 PM / Click: its map, with every kill and death\n"
        .. "Gurubashi Arena / Kills = 1 / Honor = 5 / Last there = Today, 12:46 PM / Click: its map, with every kill and death\n"
        .. "Stranglethorn Vale / Deaths = 1 / Last there = Today, 12:45 PM / Click: its map, with every kill and death\nDuels / By the "
        .. "game's own count.\nWarrior / Duels = 1–1 / Counted since December 18.\nMage / Duels = 1–0 / Counted since December 18.",
        "all of it under the pointer")
    Stands(w, "all of it")
    local chart = w.ns.WorldPvpPage.Parts().chart
    -- The dots are where it happened: green a kill, red a death.
    local function Dots()
        local at, list, its_ = Places(w), {}, chart.Parts()
        local all = at.Rect(its_.room)
        for _, some in ipairs(its_.dots) do
            for _, dot in ipairs(some) do
                if dot.its.shown then
                    local its = at.Rect(dot.its)
                    list[#list + 1] = ("%s %.2f %.2f"):format(Read.Tone(dot.its) == "73e073" and "kill" or "death",
                        ((its[1] + its[3]) / 2 - all[1]) / (all[3] - all[1]), ((its[2] + its[4]) / 2 - all[2]) / (all[4] - all[2]))
                end
            end
        end
        return its_.map .. ": " .. table.concat(list, ", ")
    end
    Seen(w).Click("Tanaris")
    same(Left(w) .. "\n" .. Seen(w).Tips(true), "‹ Summary\nTanaris\n3–1 | kills and deaths\n16 honor | 1 day there\nCall for help\n"
        .. "Tanaris / Kills = 3 / Deaths = 1\nHonor / Honor a kill = 5.3\nDays there / Last there = Today, 12:45 PM\nCall for help / Click: "
        .. "your guild, communities and friends who run KinetixPVPForever get an alert with where you are.", "a place, and what its map says")
    same(Dots(), "1446: kill 0.30 0.20, kill 0.32 0.22, kill 0.31 0.24, death 0.33 0.21", "each kill and death where it was")
    Stands(w, "Tanaris")
    Seen(w).Click("Gurubashi Arena")
    same(Left(w) .. "\n" .. Dots(), "‹ Summary\nGurubashi Arena\n1–0 | kills and deaths\n5 honor | 1 day there | 1 of 12 arena chests\n"
        .. "Call for help\n1434: kill 0.31 0.47", "the arena, with its chests")
    Stands(w, "the arena")
    Seen(w).Click("Stranglethorn Vale")
    same(Left(w) .. "\n" .. Dots(), "‹ Summary\nStranglethorn Vale\n0–1 | kills and deaths\n1 day there\nCall for help\n1434: death 0.10 "
        .. "0.10", "one he only died in")
    -- No pictures of maps: a click does nothing, and nothing says that it would.
    w.game.mapless = true
    Again(w)
    same(Left(w):match("^[^\n]+\n[^\n]+"), "‹ Summary\nWorld PVP", "nothing at the left of it any more")
    check(not Seen(w).Tip("Tanaris"):find("Click", 1, true), "no way to a map there is not")
    w.click(Seen(w).On("Tanaris"))
    same(tostring(Here(w).pick), "nil", "and a click leads nowhere")
    w.game.mapless = nil
    -- Another page, and back: nothing is picked any more.
    Again(w)
    Seen(w).Click("Tanaris")
    Seen(w).Click("Summary")
    w.ns.OpenPlace("world")
    same(tostring(Here(w).pick) .. " " .. Left(w):match("^[^\n]+\n([^\n]+)"), "nil World PVP", "begun anew")
end

-- Many places, the most kills first, of as many the one he was in last; more than there is room for scroll.
do
    local w = Open("empty", "world", {}, function(w)
        local names = { "Ashenvale", "Feralas", "Badlands", "Desolace", "Silithus", "Winterspring", "Azshara", "Felwood",
            "Hillsbrad Foothills", "The Hinterlands", "Swamp of Sorrows", "Blasted Lands", "Searing Gorge", "Burning Steppes",
            "Eastern Plaguelands", "Western Plaguelands" }
        for i, name in ipairs(names) do
            local key, at = "zone:" .. 9000 + i, w.server - i * DAY
            Char(w).names[key] = name
            Char(w).log[#Char(w).log + 1] = { key = key, kills = i % 5 + 1, deaths = i % 3 > 0 and i % 3 or nil, honor = (i % 5 + 1) * 6,
                killHonor = (i % 5 + 1) * 6, day = w.ns.Game.DayOf(at), at = at - 600, till = at }
        end
    end)
    same(Page(w), "‹ Summary\nWorld PVP\n0–16 | kills and deaths\n282 honor | 5 most in a day\nYour fights › | Call for help\n--\nWhere "
        .. "you fought | honor\nDesolace | 5–1 | 30\nHillsbrad Foothills | 5–0 | 30\nBurning Steppes | 5–2 | 30\nBadlands | 4–0 | 24\n"
        .. "Felwood | 4–2 | 24\nSearing Gorge | 4–1 | 24\nFeralas | 3–2 | 18\nAzshara | 3–1 | 18\nBlasted Lands | 3–0 | 18\nAshenvale | 2–1 "
        .. "| 12\nWinterspring | 2–0 | 12\nSwamp of Sorrows | 2–2 | 12\nWestern Plaguelands | 2–1 | 12\nSilithus | 1–2 | 6\nThe Hinterlands "
        .. "| 1–1 | 6\nEastern Plaguelands | 1–0 | 6", "many places, in order")
    check(w.ns.Column.Parts().pane.line.shown, "more than fits: a bar")
    Stands(w, "many places")
    w.ns.Column.Parts().pane.Move(1e6)
    Stands(w, "many places, their end")
end

------------------------------------------------------------------ the quests'

-- A click on one of the ten.
local function Week(w, week)
    local at = Seen(w)
    for _, piece in ipairs(at.Pieces()) do
        if at.Point(piece):find("^Week " .. week .. " /") then return check(w.click(piece), "a click on week " .. week) end
    end
    check(false, "no week " .. week)
end
do
    local w = Open("week", "quest", {})
    same(Page(w), "‹ Summary\nWeek 8 | Opens Dec 22\n25 | players killed in the Battle Ring\n300 honor | 1,000 Rank Points\n--\nField of "
        .. "Honor | 7 of 10 weeks\n1 / 6 | 2 / 7 | 3 | 8 | 4 | 9 | 5 | 10\nOne-time quests | 0 of 13 done ›",
        "the week he is at, all ten, and the way to the one-time quests")
    same(Seen(w).Tips(true) .. "\n" .. Tips(w), "Week 8 / Kill 25 players in the Battle Ring / Honor = 300 / Rank Points = 1,000 / Opens "
        .. "Dec 22\nWeek 8 / Kill 25 players in the Battle Ring / Honor = 300 / Rank Points = 1,000 / Opens Dec 22\nWeek 8 / Kill 25 players "
        .. "in the Battle Ring / Honor = 300 / Rank Points = 1,000 / Opens Dec 22\nField of Honor / Weeks done = 7 of 10 / Honor = 2,100 / "
        .. "Rank Points = 4,500 / Legacy Points = 2 of 3 / Weeks 4, 7 and 10 give one each.\nWeek 1 / Win 10 duels / Honor = 300 / Rank "
        .. "Points = 500\nWeek 2 / Complete 3 Warsong Gulch battles / Honor = 300 / Rank Points = 500\nWeek 3 / Kill 25 players in Warsong "
        .. "Gulch / Honor = 300 / Rank Points = 500\nWeek 4 / Complete 3 Arathi Basin battles / Honor = 300 / Rank Points = 750 / Legacy "
        .. "Point = 1\nWeek 5 / Kill 25 players in Arathi Basin / Honor = 300 / Rank Points = 750\nWeek 6 / Complete 3 Darkspear Islands "
        .. "battles / Honor = 300 / Rank Points = 750\nWeek 7 / Kill 25 players in Darkspear Islands / Honor = 300 / Rank Points = 750 / "
        .. "Legacy Point = 1\nWeek 8 / Kill 25 players in the Battle Ring / Honor = 300 / Rank Points = 1,000 / Opens Dec 22\nWeek 9 / Kill "
        .. "200 players in Alterac Valley / Opens Dec 29 / What it asks comes from the game's own files and may still change; what it gives "
        .. "isn't known yet.\nWeek 10 / Win in each battleground / Legacy Point = 1 / Opens Jan 5 / What it asks comes from the game's own "
        .. "files and may still change; what it gives isn't known yet.", "all ten weeks under the pointer")
    Stands(w, "the quests")
    -- A click puts one at the left.
    local many = #w.sounds
    Week(w, 4)
    same(#w.sounds - many .. " " .. Left(w), "1 ‹ Summary\nWeek 4 | done\n3 | battles in Arathi Basin\n300 honor | 750 Rank Points",
        "one that is done, with a sound")
    Stands(w, "one that is done")
    Week(w, 9)
    same(Left(w), "‹ Summary\nWeek 9 | Opens Dec 29\n200 | players killed in Alterac Valley", "one of which nobody knows yet what it gives")
    Stands(w, "one still to come")
    Seen(w).Click("Summary")
    w.ns.OpenPlace("quest")
    same(tostring(Here(w).week) .. " " .. Left(w):match("Week %d+"), "nil Week 8", "begun anew at the one he is at")
end

-- From the first week on: to be had, in his log, to be handed in, done; the next ones after that.
do
    local w = Open("empty", "quest", {})
    same(Left(w), "‹ Summary\nWeek 1 | Wizzik Dustfizz, Gadgetzan\n10 | duels won\n300 honor | 500 Rank Points\nI'm up for it",
        "nothing done yet: the first, and who gives it")
    same(Tips(w), "Field of Honor / Weeks done = 0 of 10 / Legacy Points = 0 of 3 / Weeks 4, 7 and 10 give one each.\nWeek 1 / Win 10 "
        .. "duels / Honor = 300 / Rank Points = 500 / From = Wizzik Dustfizz, Gadgetzan\nWeek 2 / Complete 3 Warsong Gulch battles / Honor = "
        .. "300 / Rank Points = 500 / After week 1\nWeek 3 / Kill 25 players in Warsong Gulch / Honor = 300 / Rank Points = 500 / After week "
        .. "2\nWeek 4 / Complete 3 Arathi Basin battles / Honor = 300 / Rank Points = 750 / Legacy Point = 1 / After week 3\nWeek 5 / Kill "
        .. "25 players in Arathi Basin / Honor = 300 / Rank Points = 750 / After week 4\nWeek 6 / Complete 3 Darkspear Islands battles / "
        .. "Honor = 300 / Rank Points = 750 / After week 5\nWeek 7 / Kill 25 players in Darkspear Islands / Honor = 300 / Rank Points = 750 "
        .. "/ Legacy Point = 1 / After week 6\nWeek 8 / Kill 25 players in the Battle Ring / Honor = 300 / Rank Points = 1,000 / Opens Dec "
        .. "22\nWeek 9 / Kill 200 players in Alterac Valley / Opens Dec 29 / What it asks comes from the game's own files and may still "
        .. "change; what it gives isn't known yet.\nWeek 10 / Win in each battleground / Legacy Point = 1 / Opens Jan 5 / What it asks comes "
        .. "from the game's own files and may still change; what it gives isn't known yet.", "all ten under the pointer")
    w.game.taken = { [96912] = { 4, 10 } }
    w.fire("QUEST_LOG_UPDATE")
    w.pass(2)
    same(Left(w), "‹ Summary\nWeek 1 | Wizzik Dustfizz, Gadgetzan\n4 | of | 10 | duels won\n300 honor | 500 Rank Points\nI'm up for it",
        "in his log")
    w.game.taken[96912] = { 10, 10, true }
    w.fire("QUEST_LOG_UPDATE")
    w.pass(2)
    same(Left(w), "‹ Summary\nWeek 1 | Turn in: Wizzik Dustfizz, Gadgetzan\n10 | of | 10 | duels won\n300 honor | 500 Rank Points",
        "to be handed in")
    w.game.taken = {}
    w.handIn(96912)
    w.honor(300)
    w.pass(5)
    same(Page(w), "‹ Summary\nWeek 2 | Wizzik Dustfizz, Gadgetzan\n3 | battles in Warsong Gulch\n300 honor | 500 Rank Points\nI'm up for "
        .. "it\n--\nField of Honor | 1 of 10 weeks\n1 | 6 | 2 / 7 | 3 / 8 | 4 / 9 | 10 | 5\nOne-time quests | 0 of 13 done ›",
        "done, and the next one to be had")
    Stands(w, "the second")
    -- One below the level the weeks ask for.
    w.game.level = 45
    Again(w)
    check(Tips(w):find("\nWeek 2 /[^\n]+" .. w.ns.W.WEEK_LEVEL:gsub("%p", "%%%0")) ~= nil, "what level they ask for: " .. Tips(w))
end

-- Handed in one after the other while the game says of none that it is done, as it may for a moment: the log has them.
do
    local w = Open("empty", "quest")
    w.env.C_QuestLog.IsQuestFlaggedCompleted = function() return false end
    for week = 1, 4 do
        w.handIn(96911 + week)
        w.honor(300)
        w.pass(5)
        check(List(w):find(("%d of 10"):format(week), 1, true) ~= nil, "by the log alone: " .. List(w):match("^[^\n]+"))
    end
end

-- Every one of them done; and the weeks of later: the ninth and the tenth open on their days.
do
    local all = {}
    for id = 96912, 96921 do all[id] = true end
    local w = Open("empty", "quest", { finished = all })
    same(Page(w) .. "\n" .. Seen(w).Tip("Field of Honor"), "‹ Summary\nWeek 10 | done\n4 | wins, one in each battleground\n--\nField of "
        .. "Honor | 10 of 10 weeks\n1 / 6 | 2 / 7 | 3 / 8 | 4 / 9 | 10 | 5\nOne-time quests | 0 of 13 done ›\n"
        .. "Field of Honor / Weeks done = 10 of 10 / Honor = 2,400 / Rank Points = 5,500 / Legacy Points = 3 of 3 / "
        .. "Weeks 4, 7 and 10 give one each.", "all ten done")
    Stands(w, "all ten done")
    w = Open("empty", "quest", { finished = all, level = 60 }, function(its)
        for id = 96919, 96921 do its.game.finished[id] = nil end
        its.server = its.server + 11 * DAY
    end)
    same(Tips(w):match("\n(Week 8 .*)"), "Week 8 / Kill 25 players in the Battle Ring / Honor = 300 / Rank Points = 1,000\nWeek 9 / Kill "
        .. "200 players in Alterac Valley / From = Wizzik Dustfizz, Gadgetzan\nWeek 10 / Win in each battleground / Legacy Point = 1 / Opens "
        .. "Jan 5 / What it asks comes from the game's own files and may still change; what it gives isn't known yet.", "eleven days on")
end

-- The marks: so many of each, and what they can be turned in for now; three of each of the four are one thing more.
do
    local w = Open("empty", "bg:489", { items = { [20558] = 30, [20559] = 26, [20560] = 2, [274895] = 4 } })
    local function Marks()
        local lines = {}
        for i, its in ipairs({ { "bg:489", 20558 }, { "bg:529", 20559 }, { "bg:30", 20560 }, { "bg:2997", 274895 } }) do
            w.ns.OpenPlace(its[1])
            C.Come(w)
            lines[i] = Seen(w).Tip(tostring(w.game.items[its[2]]))
            Stands(w, "his marks, " .. its[1])
        end
        return table.concat(lines, "\n")
    end
    same(Marks(), "Marks / 30 in your bags and the bank. / 3 of them can be turned in for 100 honor. / Turn-ins now = 10 / Honor = 1,000\n"
        .. "Marks / 26 in your bags and the bank. / 3 of them can be turned in for 100 honor. / Turn-ins now = 8 / Honor = 800\nMarks / 2 in "
        .. "your bags and the bank. / 3 of them can be turned in for 75 honor.\nMarks / 4 in your bags and the bank. / 3 of them can be "
        .. "turned in for 100 honor. / Turn-ins now = 1 / Honor = 100", "too few of Alterac's for the great one")
    w.game.items[20560] = 7
    same(Marks(), "Marks / 30 in your bags and the bank. / 3 of them can be turned in for 100 honor. / Turn-ins now = 10 / Honor = 1,000 "
        .. "/ 3 marks of each battleground can be turned in together for 500 honor. / Turn-ins now = 1 / Honor = 500\nMarks / 26 in your "
        .. "bags and the bank. / 3 of them can be turned in for 100 honor. / Turn-ins now = 8 / Honor = 800 / 3 marks of each battleground "
        .. "can be turned in together for 500 honor. / Turn-ins now = 1 / Honor = 500\nMarks / 7 in your bags and the bank. / 3 of them can "
        .. "be turned in for 75 honor. / Turn-ins now = 2 / Honor = 150 / 3 marks of each battleground can be turned in together for 500 "
        .. "honor. / Turn-ins now = 1 / Honor = 500\nMarks / 4 in your bags and the bank. / 3 of them can be turned in for 100 honor. / "
        .. "Turn-ins now = 1 / Honor = 100 / 3 marks of each battleground can be turned in together for 500 honor. / Turn-ins now = 1 / "
        .. "Honor = 500", "three of each at last")
    w.game.level = 50
    same(Marks(), "Marks / 30 in your bags and the bank. / 3 of them can be turned in for 50 honor. / Turn-ins now = 10 / Honor = 500\n"
        .. "Marks / 26 in your bags and the bank. / 3 of them can be turned in for 50 honor. / Turn-ins now = 8 / Honor = 400\nMarks / 7 in "
        .. "your bags and the bank.\nMarks / 4 in your bags and the bank. / 3 of them can be turned in for 50 honor. / Turn-ins now = 1 / "
        .. "Honor = 50", "one of level 50, whom Alterac Valley does not take")
end

-- The quests there are only once: those of his side and level he has not done, those in his log first; one whose name the game
-- has yet to tell is asked for, and there once it is.
do
    local ALL = { [8120] = "The Battle for Arathi Basin!", [8121] = "Take Four Bases", [7241] = "In Defense of Frostwolf",
        [7161] = "Proving Grounds", [7082] = "The Graveyards of Alterac", [7101] = "Towers and Bunkers", [7124] = "Capture a Mine",
        [7142] = "The Battle of Alterac", [98908] = "Win in the Darkspear Islands", [98916] = "Bases of the Islands",
        [98919] = "Flags of the Islands", [7810] = "Arena Master", [7838] = "Arena Grandmaster" }
    local quests, here = {}, {}
    for id, name in pairs(ALL) do quests[id], here[id] = { name = name, honor = id > 98000 and 100 or 0 }, true end
    local w = Open("empty", "quest", { quests = quests, here = here })
    same(Line(w, "One-time quests"), "One-time quests | 0 of 13 done ›", "all of them open")
    Seen(w).Click("0 of 13 done ›")
    same(Read.Where(w) .. "\n" .. Page(w), "pvp once\n‹ Quests\nOne-time quests\n0 | of | 13 | done\n--\nOpen\nThe Battle for Arathi "
        .. "Basin!\nTake Four Bases\nIn Defense of Frostwolf\nProving Grounds\nThe Graveyards of Alterac\nTowers and Bunkers\nCapture a "
        .. "Mine\nThe Battle of Alterac\nWin in the Darkspear Islands\nBases of the Islands\nFlags of the Islands\nArena Master\nArena "
        .. "Grandmaster", "their own page")
    Stands(w, "all one-time quests")
    w.game.taken = { [7101] = { 1, 4 }, [98916] = { 5, 5, true } }
    w.game.finished[8120], w.game.finished[7082], w.game.finished[7142] = true, true, true
    Again(w)
    same(Page(w), "‹ Quests\nOne-time quests\n3 | of | 13 | done\n--\nOpen\nTowers and Bunkers | In your log\nBases of the Islands | Turn "
        .. "in\nTake Four Bases\nIn Defense of Frostwolf\nProving Grounds\nCapture a Mine\nWin in the Darkspear Islands\nFlags of the "
        .. "Islands\nArena Master\nArena Grandmaster\nDone\nThe Battle for Arathi Basin!\nThe Graveyards of Alterac\nThe Battle of Alterac",
        "two in his log, three done")
    same(Tips(w), "Towers and Bunkers / For = Alterac Valley / In your log\nBases of the Islands / For = Darkspear Islands / Honor = 100 "
        .. "/ Turn in\nTake Four Bases / For = Arathi Basin\nIn Defense of Frostwolf / For = Alterac Valley\nProving Grounds / For = Alterac "
        .. "Valley\nCapture a Mine / For = Alterac Valley\nWin in the Darkspear Islands / For = Darkspear Islands / Honor = 100\nFlags of "
        .. "the Islands / For = Darkspear Islands / Honor = 100\nArena Master / For = World PVP\nArena Grandmaster / For = World PVP\nThe "
        .. "Battle for Arathi Basin! / For = Arathi Basin / Done\nThe Graveyards of Alterac / For = Alterac Valley / Done\nThe Battle of "
        .. "Alterac / For = Alterac Valley / Done", "the one-time quests under the pointer")
    Stands(w, "some one-time quests")
    w.game.level = 45
    Again(w)
    same(List(w), "Open\nArena Master\nArena Grandmaster\nDone\nThe Battle for Arathi Basin!\nThe Graveyards of Alterac\nThe Battle of "
        .. "Alterac", "one of level 45, with two whose names the game has yet to tell")
    for id in pairs(ALL) do w.game.finished[id] = true end
    w.game.level, w.game.taken = 60, {}
    Again(w)
    same(Page(w), "‹ Quests\nOne-time quests\n13 | of | 13 | done\n--\nOpen\nNone left for your level.\nDone\nThe Battle for Arathi "
        .. "Basin!\nTake Four Bases\nIn Defense of Frostwolf\nProving Grounds\nThe Graveyards of Alterac\nTowers and Bunkers\nCapture a "
        .. "Mine\nThe Battle of Alterac\nWin in the Darkspear Islands\nBases of the Islands\nFlags of the Islands\nArena Master\nArena "
        .. "Grandmaster", "every one done")
    Stands(w, "no one-time quests")
    w.ns.Back()
    same(Read.Where(w), "pvp quests", "and back")
    -- Not one of their names told yet.
    w = Open("empty", "quest", {})
    w.ns.Go("once")
    same(List(w), "Open\nLoading", "none of their names told yet")
    w.game.quests, w.game.here = quests, here
    w.fire("QUEST_DATA_LOAD_RESULT", 8120, true)
    w.pass(2)
    check(List(w):find("Take Four Bases", 1, true) ~= nil, "and there once the game has told them: " .. List(w))
end

------------------------------------------------------------------ all of them

-- In every log, for both sides, in another language and in the minimal view: nothing wrong in how any of the pages stands, nor
-- with any place or week picked on it.
for _, scene in ipairs({ "day", "week", "turnins", "long", "odds", "veteran" }) do
    for _, how in ipairs({ "Horde", "Alliance", "another language", "minimal" }) do
        local w = Open(scene, "world", { faction = how == "Alliance" and how or "Horde", tongue = how == "another language" and "deDE" or nil,
            call = 2, reputation = { [889] = { 2950, 5, 0, 6000 }, [890] = { 20999, 7, 0, 21000 } }, items = { [20558] = 1234 } },
            function(w) if how == "minimal" then w.env.KinetixPVPForeverDB.minimal = true end end)
        for _, key in ipairs({ "world", "quest", "bg:489", "bg:529", "bg:30", "bg:2997" }) do
            local what = ("%s, %s, %s"):format(scene, how, key)
            w.ns.OpenPlace(key)
            C.Come(w)
            Stands(w, what, scene == "long")
            for i = 1, key == "quest" and 10 or 0 do
                Here(w).week = i
                w.ns.Redraw()
                Stands(w, what .. ", week " .. i, scene == "long")
            end
            for i, place in ipairs(key == "world" and w.ns.PageTotals.Places() or {}) do
                Here(w).pick = place.key
                w.ns.Redraw()
                Stands(w, what .. ", place " .. i, scene == "long")
            end
        end
        for _, field in ipairs((w.ns.PageTotals.Summary())) do
            w.ns.OpenPlace(field.key)
            Stands(w, ("%s, %s, %s"):format(scene, how, field.name), scene == "long")
        end
    end
end

-- A battleground the game has brought since, which this addon knows nothing of: it has a row on the Summary and a page with
-- what he did there; nothing on any page goes wrong by it, and the challenges count its games.
do
    local net, w = C.Guild()
    local ns = w.ns
    for won = 0, 1 do
        w.travel(2106)
        C.Pass(net, 60)
        w.kill(4)
        w.matchOver(won, 600)
        w.travel(1446)
        C.Pass(net, 40)
    end
    -- All that has something to say on a page is pointed at.
    local function Every(what)
        for _, its in ipairs(w.frames) do if its.scripts and its.scripts.OnEnter and its:IsVisible() then w.point(its) end end
        w.point(nil)
        same(#w.errors, 0, "nothing red: " .. what .. " " .. tostring(w.errors[1]))
    end
    dofile("tests/every.lua")(w, function(name) Every("a new battleground, " .. name) end)
    ns.Page("summary", "pvp")
    C.Come(w)
    same(Line(w, ns.Game.FieldName("bg:2106") or "?"), "Somewhere New | 1–1", "its row on the Summary")
    Seen(w).Click(ns.Game.FieldName("bg:2106"))
    same(Read.Where(w) .. "\n" .. Page(w), "pvp field\n‹ Summary\nSomewhere New\n1–1 | 50% won\nYour 2 games ›\n--\n", "and its page")
    same(Seen(w).Tips(true) .. "\n" .. Tips(w), "Somewhere New\n", "what it says under the pointer")
    Stands(w, "a new battleground's page")
    -- Its games alone in the History, as from anywhere else.
    ns.Page("history", "pvp", { only = "bg:2106" })
    C.Come(w)
    Every("its games")
    same(ns.Challenges.Figure("won") .. " " .. ns.Challenges.Figure("whole"), "1 0", "a win; how many fill a group there is not known")
    C.Fine(net, "a new battleground")
end

C.Done()
