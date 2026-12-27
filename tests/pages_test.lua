-- KinetixPVPForever's Career, by the game's own count and by the log: what he did in all, in one game and at best; his Rank
-- Points day by day; the week's Call to Arms; a game told in the chat box; and what a game was the most of, on the card after
-- it.
-- usage (from the project's folder): lua tests/pages_test.lua KinetixPVPForever
local addonDir = arg[1] or "KinetixPVPForever"
local Scenes = dofile("tests/scenes.lua")
local Places = dofile("tests/places.lua")
local Read = dofile("tests/read_cards.lua")
local Seen = Read.Seen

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

local function Char(w) return w.env.KinetixPVPForeverChar end
-- One of the logs of scenes.lua, its window open on a page of the PVP tab; game: the made-up game's figures; here: what the
-- page shows of what it can.
local function Open(scene, page, game, here, opt)
    opt = opt or {}
    opt.game = game
    local w = Scenes[scene](addonDir, opt)
    w.ns.Page(page, "pvp", here)
    return w
end
local function Go(w, page, here)
    w.ns.Page(page, "pvp", here)
    return Seen(w)
end
-- Nothing wrong in how what is in view stands, and nothing cut short; but for a name as long as none is, where that is said.
local function Stands(w, what, long, frame)
    local at = Places(w, frame)
    for _, wrong in ipairs(at.wrong) do check(false, what .. ": " .. wrong) end
    check(long or #at.cut == 0, what .. ", cut short: " .. table.concat(at.cut, ", "))
end
-- What each row of the list says under the pointer, a line for each of them.
local function Tips(w)
    local lines = {}
    Seen.Each(w, function(row, at) lines[#lines + 1] = row.first.words .. ": " .. at.Point(row.piece) end)
    w.point(nil)
    return table.concat(lines, "\n")
end

------------------------------------------------------------------ the career

local STATS = { [52] = "18", [105] = "7", [1115] = "400", [1497] = "61", [56] = "88", [395] = "2", [586] = "9",
    [55] = "1,204", [51] = "700", [1114] = "9,004", [1496] = "1", [59] = "5", [64348] = "41", [64349] = "77",
    [53] = "3", [49] = "1", [1113] = "90", [1495] = "12", [57] = "14", [394] = "1", [393] = "2",
    [64179] = "3", [64176] = "1", [64180] = "13", [64181] = "0", [64182] = "3", [64352] = "1", [64350] = "1", [64351] = "0",
    [381] = "812", [1488] = "97", [319] = "46", [320] = "29" }
-- The place of the block of one of the last games at the left, the newest is 1; of so many there.
local function Block(w, n, of) return w.ns.Style.LEFT + (of - n) * 17 + 6, 555 end

do
    local w = Open("week", "career", { stats = STATS })
    -- By the game's own count; the log's where the game's knows of fewer: Arathi's killing blows and deaths, Darkspear's kills.
    -- Of Alterac it knows of fewer games than the log has: all of it is the log's.
    same(Seen(w).Left(), "712–525 | 58% won\nlast 20", "all the battlegrounds he won and lost, and the last ones")
    same(Seen(w).Tip("712\u{2013}525"), "Games = 1,237 / Warsong Gulch = 7–11 / Arathi Basin = 700–504 / Alterac Valley = 4–8 / Darkspear "
        .. "Islands = 1–2 / Flags captured = 3 / Flags returned = 9 / Bases assaulted = 42 / Bases defended = 77 / Every game you didn't win "
        .. "counts as lost.", "how many of each, and what only one of them counts")
    same(Seen(w).Right(), "Total | Per game | Best\nKills | 10,429\nKilling blows | 167\nDeaths | 106\nHonor | 9,631\nDuels | 46–29",
        "what he did in all of them")
    same(Tips(w), "Kills: Kills / Warsong Gulch = 400 / Arathi Basin = 9,004 / Alterac Valley = 173 / Darkspear Islands = 40 / World PVP "
        .. "= 812\nKilling blows: Killing blows / Warsong Gulch = 61 / Arathi Basin = 3 / Alterac Valley = 6 / World PVP = 97\nDeaths: "
        .. "Deaths / Warsong Gulch = 88 / Arathi Basin = 8 / Alterac Valley = 7 / Darkspear Islands = 3\nHonor: Honor / Warsong Gulch = "
        .. "1,930 / Arathi Basin = 212 / Alterac Valley = 2,796 / Darkspear Islands = 490 / World PVP = 118 / Quests = 4,085 / Since "
        .. "December 14\nDuels: All duels / Won = 46 / Lost = 29", "and where")
    Stands(w, "in all")
    local at = Seen(w)
    same(at.Tip("Total") .. "\n" .. at.Tip("Per game") .. "\n" .. at.Tip("Best"), "Everything you did there.\nYour average in one game.\n"
        .. "The most you had in one game.", "what the three views are")
    at.Click("Per game")
    same(Seen(w).Right(), "Total | Per game | Best\nKills | 7.8\nKilling blows | 3.0\nDeaths | 4.6\nHonor | 201",
        "in one game: a whole figure from a hundred on, two places for next to none, none for less")
    same(Tips(w), "Kills: Kills = Per game / Warsong Gulch = 22.2 / Arathi Basin = 7.5 / Alterac Valley = 14.4 / Darkspear Islands = "
        .. "20.0\nKilling blows: Killing blows = Per game / Warsong Gulch = 3.4 / Arathi Basin = 3.0 / Alterac Valley = 6.0\nDeaths: Deaths "
        .. "= Per game / Warsong Gulch = 4.9 / Arathi Basin = 8.0 / Alterac Valley = 7.0 / Darkspear Islands = 1.0\nHonor: Honor = Per game "
        .. "/ Warsong Gulch = 161 / Arathi Basin = 212 / Alterac Valley = 233 / Darkspear Islands = 245 / Since December 14", "in one game of each")
    Stands(w, "in one game")
    Seen(w).Click("Best")
    same(Seen(w).Right(), "Total | Per game | Best\nKills | 41\nKilling blows | 6\nHonor | 565\nWin streak | 2", "the most there was in one")
    same(Tips(w), "Kills: Alterac Valley / Thursday, December 17, 9:52 PM / Click: show it\nKilling blows: Alterac Valley / Thursday, "
        .. "December 17, 9:52 PM / Click: show it\nHonor: Warsong Gulch / Friday, December 18, 11:28 AM / Click: show it\nWin streak: Best "
        .. "win streak / Since December 14", "where and when that was")
    Stands(w, "at best")
    -- A best leads to its game, the most won in a row nowhere.
    check(not pcall(at.Click, "Win streak"), "a click on the most won in a row")
    Seen(w).Click("Honor")
    same(Read.Where(w) .. "\n" .. Seen(w).Left(), "pvp history\nWarsong Gulch | 11:28 AM, 7 minutes\nVictory\n565 honor | 100 Rank Points "
        .. "| 18 kills", "the most honor: that game on History")
    w.ns.Back()
    same(Read.Where(w) .. " " .. tostring(w.ns.Menu.At().here.view), "pvp career best", "and back to the bests")

    -- The last games at the left, the newest at the right: which it was, and a click on it leads to it.
    local log, last = Char(w).log, {}
    for i = #log, 1, -1 do
        if #last < 20 and log[i].result and w.ns.Game.IsField(log[i].key) then last[#last + 1] = i end
    end
    at = Seen(w)
    local told = {}
    for i, n in ipairs({ 1, 2, #last }) do told[i] = at.Point(at.At(Block(w, n, #last))) end
    same(table.concat(told, "\n"), "Warsong Gulch / Lost / Friday, December 18, 12:37 PM / Click: show it\n"
        .. "Warsong Gulch / Lost / Friday, December 18, 12:26 PM / Click: show it\n"
        .. "Alterac Valley / Lost / Wednesday, December 16, 1:50 PM / Click: show it", "the last games, and the oldest of them")
    w.click(at.At(Block(w, 2, #last)))
    same(Read.Where(w) .. " " .. tostring(w.ns.Menu.At().here.pick), "pvp history " .. last[2], "it leads there")
    -- The duels lead to them.
    Go(w, "career").Click("Duels")
    same(Read.Where(w) .. " " .. tostring(w.ns.Menu.At().here.only), "pvp history duel", "the duels alone")

    -- The game may tell of none of it for a moment: then there is what the log knows.
    w.game.stats = {}
    same(Go(w, "career").Left() .. "\n" .. Seen(w).Right(), "9–17 | 35% won\nlast 20\nTotal | Per game | Best\nKills | 2,190\nKilling "
        .. "blows | 14\nDeaths | 33\nHonor | 9,631", "the log's")
    Seen(w).Click("Per game")
    same(Seen(w).Right(), "Total | Per game | Best\nKills | 13.9\nKilling blows | 2.3\nDeaths | 5.5\nHonor | 201", "the log's in one game")
    Stands(w, "the log's")

    -- Only a battleground he has been in, only what there is any of, one and many.
    w = Open("empty", "career", { stats = { [52] = "1", [105] = "1", [56] = "3", [381] = "1", [1488] = "1", [320] = "1" } })
    same(Seen(w).Left() .. "\n" .. Seen(w).Right(), "1–0 | 100% won\nTotal | Per game | Best\nKills | 1\nKilling blows | 1\nDeaths | 3\n"
        .. "Duels | 0–1", "a beginning")
    same(Tips(w), "Kills: Kills / World PVP = 1\nKilling blows: Killing blows / World PVP = 1\nDeaths: Deaths / Warsong Gulch = 3\nDuels: "
        .. "All duels / Won = 0 / Lost = 1", "a beginning, under the pointer")
    Seen(w).Click("Per game")
    same(Seen(w).Right(), "Total | Per game | Best\nDeaths | 3.0", "a beginning in one game")
    Seen(w).Click("Best")
    same(Seen(w).Right(), "Total | Per game | Best\nNone yet", "no best yet, as no game is in the log")
    Stands(w, "a beginning")
    -- The damage and the healing are the log's, by the games that tell of them.
    w = Open("day", "career", {})
    same(Seen(w).Left() .. "\n" .. Seen(w).Right(), "1–4 | 20% won\nlast 5\nTotal | Per game | Best\nKills | 2,190\nKilling blows | 2\n"
        .. "Deaths | 12\nHonor | 4,020", "a day of the log alone")
    for i, its in ipairs({ { 30000, 0 }, { 60001, 500 } }) do Char(w).log[i].damage, Char(w).log[i].healing = its[1], its[2] end
    w.ns.Changed()
    w.ns.Redraw()
    same(Seen(w).Right(), "Total | Per game | Best\nKills | 2,190\nKilling blows | 2\nDeaths | 12\nHonor | 4,020\nDamage | 90,001\n"
        .. "Healing | 500", "with the damage and the healing")
    same(Seen(w).Tip("Damage"), "Damage / Warsong Gulch = 90,001 / Since December 18", "of where, and since when")
    Seen(w).Click("Per game")
    same(Seen(w).Right(), "Total | Per game | Best\nKills | 9.4\nKilling blows | 0.7\nDeaths | 4.0\nHonor | 127\nDamage | 45,001\nHealing "
        .. "| 250", "in one of the games that tell of it")
    Seen(w).Click("Best")
    same(Seen(w).Right(), "Total | Per game | Best\nKills | 18\nKilling blows | 2\nHonor | 565\nDamage | 60,001\nHealing | 500\nWin "
        .. "streak | 1", "and the most of it in one")
    Stands(w, "with the damage")
    -- The duels alone; nothing at all; not a game of it won.
    same(Seen(Open("empty", "career", { stats = { [319] = "2" } })).Right(), "Total | Per game | Best\nDuels | 2–0", "duels alone")
    w = Open("empty", "career", {})
    same(Seen(w).Left() .. "\n" .. Seen(w).Right(), "\nTotal | Per game | Best\nYour kills, wins and records will add up here",
        "nothing at all: what will be there")
    Stands(w, "nothing")
    w = Open("empty", "career", { stats = { [52] = "2", [105] = "--" } })
    same(Seen(w).Left() .. "\n" .. Seen(w).Right(), "0–2 | 0% won\nTotal | Per game | Best\nYour kills, wins and records will add up here",
        "none won, and nothing else known")
    -- A figure that is none for the game ("--"), and one with a comma in it.
    local function Figure(words) return tostring(Open("day", "career", { stats = { [52] = words } }).ns.Game.Statistic(52)) end
    same(Figure(nil) .. " " .. Figure("12,345") .. " " .. Figure("0"), "nil 12345 0", "read")
    for _, scene in ipairs({ "long", "odds", "turnins", "veteran" }) do
        w = Open(scene, "career", { stats = STATS })
        for _, view in ipairs({ "Total", "Per game", "Best" }) do
            Seen(w).Click(view)
            Stands(w, ("the Career, %s, %s"):format(scene, view), scene == "long")
        end
    end
    -- What comes while it is in view.
    w = Open("day", "career", {})
    w.game.stats[381], w.game.stats[1488] = "7", "0"
    w.kill()
    w.pass(5)
    same(Seen(w).Tip("Kills"), "Kills / Warsong Gulch = 47 / World PVP = 7 / Other = 2,137", "a kill out in the world counts at once")
end

------------------------------------------------------------------ the Rank Points of a season

-- The bars of the page: what each of them says under the pointer, from the left: { points, words, piece } each.
local function Bars(w)
    local at, bars, before = Seen(w), {}, nil
    for x = w.ns.Style.LEFT, w.ns.Style.LEFT + 456 do
        local piece = at.At(x, 400)
        if piece and piece ~= before and piece.kind == "Button" then
            local words = at.Point(piece)
            local points = words:match("Rank Points = ([%d,]+)")
            if points then bars[#bars + 1] = { points = tonumber((points:gsub(",", ""))), words = words, piece = piece } end
        end
        before = piece
    end
    w.point(nil)
    return bars
end
-- All that is in the log, in how many entries, on how many days.
local function Given(w)
    local sum, many, days, seen = 0, 0, 0, {}
    for _, entry in ipairs(Char(w).log) do
        if (entry.points or 0) > 0 then
            sum, many = sum + entry.points, many + 1
            if not seen[entry.day] then days, seen[entry.day] = days + 1, true end
        end
    end
    return sum, many, days
end

do
    local w = Open("week", "climb", {})
    local function Total(many)
        w.game.total = many
        w.ns.Changed()
        w.ns.Redraw()
    end
    -- What the bars add up to, and the figures of the list but for what was before the addon.
    local function Adds(what)
        local sum, rows = 0, 0
        for _, bar in ipairs(Bars(w)) do sum = sum + bar.points end
        for line in Seen.Whole(w):gmatch("[^\n]+") do
            local name, figure = line:match("^(.-) | ([%d,]+)$")
            if name and name ~= w.ns.W.BEFORE_ADDON then rows = rows + tonumber((figure:gsub(",", ""))) end
        end
        Stands(w, what)
        return sum .. " " .. rows
    end
    local sum, _, days = Given(w)
    Total(sum)
    same(w.ns.Game.Rank().total, sum, "all the season's are in the log")
    same(Adds("a week") .. " " .. #Bars(w), sum .. " " .. sum .. " " .. days, "the bars add up to them, one for each day, and so do the rows")
    same(Seen(w).Left() .. "\n" .. Seen(w).Right(), "‹ Ranks\n2,180 | Rank Points\n2\n1\n15 | 16 | 17 | 18\nDecember\nWhere they came "
        .. "from | Rank Points\nWarsong | 495\nArathi | 25\nAlterac | 540\nDarkspear | 120\nQuests | 1,000", "none before the addon")
    local words = {}
    for i, bar in ipairs(Bars(w)) do words[i] = bar.words end
    same(table.concat(words, "\n"), "Tuesday, December 15 / Rank Points = 520 / Warsong Gulch = 270 / Quests = 250 / Click: show it\n"
        .. "Wednesday, December 16 / Rank Points = 440 / New rank = 1 Scout / Click: show it\nThursday, December 17 / Rank Points = 1,020 / "
        .. "Warsong Gulch = 25 / Arathi Basin = 25 / Alterac Valley = 100 / Darkspear Islands = 120 / Quests = 750 / New rank = 2 Grunt / "
        .. "Click: show it\nFriday, December 18 / Rank Points = 200 / Click: show it", "the days")
    -- A day leads to the last thing on it that gave some; a row to the page of its place.
    local bars = Bars(w)
    for i, bar in ipairs(bars) do
        w.click(bar.piece)
        local here = w.ns.Menu.At().here
        local entry = Char(w).log[here.pick]
        check(Read.Where(w) == "pvp history" and entry and (entry.points or 0) > 0, "a bar leads to a game: " .. i)
        local later = false
        for n = (here.pick or 0) + 1, #Char(w).log do
            local other = Char(w).log[n]
            later = later or other.day == entry.day and (other.points or 0) > 0
        end
        check(not later, "to the last one of that day: " .. i)
        w.ns.Back()
        same(Read.Where(w), "pvp climb", "and back")
    end
    for _, its in ipairs({ { "Warsong", "field bg:489" }, { "Alterac", "field bg:30" }, { "Quests", "quests nil" } }) do
        if Seen(w).Has(its[1]) then
            Seen(w).Click(its[1])
            same(w.ns.InView() .. " " .. tostring(w.ns.Menu.At().here.place), its[2], "a row leads to its page: " .. its[1])
            w.ns.Back()
        end
    end
    -- What was before the log is told in a line of its own.
    Total(sum + 3000)
    same(Adds("with some before") .. " " .. Seen.Whole(w):match("Before the addon | ([%d,]+)"), sum .. " " .. sum .. " 3,000", "before the addon")
    Total(w.ns.Game.RankTotal(w.ns.Game.LAST))
    Adds("at the highest")
    -- Many more: no more days than there is room for, the last ones.
    local log = Char(w).log
    for i = 1, 300 do
        local at = w.server - 90 * 86400 + i * 20000
        table.insert(log, i, { key = "bg:489", at = at, till = at, day = w.ns.Game.DayOf(at), games = 1, result = "won", won = 1,
            points = 10, kills = 1 })
    end
    sum = Given(w)
    Total(sum)
    bars = Bars(w)
    check(#bars > 30 and #bars <= 57, "no more than there is room for: " .. #bars)
    same(bars[#bars].words:match("^[^/]+ "), "Friday, December 18 ", "the last day is among them")
    Stands(w, "a long season")
end

-- The insignia over the bars, with few gains and many, small and large, the last of them just enough for a rank: each with
-- its number stands clear of the others, and the rank reached last is always among them.
do
    local w = Open("empty", "climb", {})
    local looked, most = 0, 0
    for _, points in ipairs({ 10, 35, 100, 150, 900 }) do
        for _, many in ipairs({ 1, 2, 3, 6, 14, 40, 90, 126, 127, 400 }) do
            for _, rank in ipairs({ 1, 5, 9, 12, 14 }) do
                for _, apart in ipairs({ 1500, 40000 }) do
                    local total = w.ns.Game.RankTotal(rank)
                    if many * points <= total then
                        local log = {}
                        for i = 1, many do
                            local when = w.server - (many - i + 1) * apart
                            log[i] = { key = "bg:489", at = when, till = when, day = w.ns.Game.DayOf(when), games = 1,
                                result = "won", points = points, kills = 1 }
                        end
                        Char(w).log, w.game.total = log, total
                        w.ns.Changed()
                        w.ns.Redraw()
                        local what = ("%d gains of %d to rank %d, %d apart"):format(many, points, rank, apart)
                        Stands(w, what)
                        local at, signs, told = Places(w), {}, nil
                        for _, p in ipairs(at.pieces) do
                            local r = p.kind == 1 and p.seen and at.Rect(p.r)
                            if r and r[1] < 520 and math.abs(r[3] - r[1] - 36) < 0.1 and math.abs(r[4] - r[2] - 36) < 0.1 then
                                signs[#signs + 1] = r
                            end
                        end
                        for i, a in ipairs(signs) do
                            for j = 1, i - 1 do
                                local b = signs[j]
                                check(a[1] >= b[3] or b[1] >= a[3], what .. ": two insignia over one another")
                            end
                        end
                        for _, bar in ipairs(Bars(w)) do told = bar.words:match("New rank = (%d+)") or told end
                        same(told, tostring(rank), what .. ", the rank reached last")
                        looked, most = looked + 1, math.max(most, #signs)
                    end
                end
            end
        end
    end
    check(looked > 300 and most >= 5, ("looked at %d seasons, up to %d insignia on one"):format(looked, most))
end

-- What he does in one game on average is the same on the Career and on a battleground's own page.
for _, scene in ipairs({ "day", "week", "long", "odds" }) do
    for _, stats in ipairs({ {}, STATS }) do
        local w, compared = Open(scene, "career", { stats = stats }, { view = "each" }), 0
        local career = {}
        for _, what in ipairs({ "Kills", "Deaths" }) do
            if Seen(w).Has(what) then
                for name, figure in Seen(w).Tip(what):gmatch("([^/=]+) = ([%d.,]+)") do
                    career[what:lower() .. " " .. name:match("^%s*(.-)%s*$")] = figure
                end
            end
        end
        for _, its in ipairs((w.ns.PageTotals.Summary())) do
            local left = Go(w, "field", { place = its.key }).Left()
            for _, what in ipairs({ "kills", "deaths" }) do
                local there, figure = left:match("([%d.,]+) " .. what), career[what .. " " .. its.name]
                if there and figure then
                    -- The page tells whole ones, but for less than ten.
                    same(tonumber(there) and math.abs(tonumber(there) - tonumber(figure)) <= 0.5, true,
                        ("%s, %s: %s, %s and %s"):format(scene, its.key, what, there, figure))
                    compared = compared + 1
                end
            end
        end
        check(compared > 0, scene .. ": compared " .. compared)
    end
end

------------------------------------------------------------------ the week's Call to Arms

-- What the rows of the Summary say of it, and what the pages of the battlegrounds do.
do
    for number, want in pairs({ [1] = "bg:30", [2] = "bg:489", [3] = "bg:529", [1157] = "bg:2997", [99] = "" }) do
        local w = Open("week", "summary", { call = number })
        local called = {}
        Seen.Each(w, function(row, at)
            if at.Point(row.piece):find("Call to Arms", 1, true) then called[#called + 1] = row.first.words end
        end)
        same(table.concat(called, ", "), want == "" and "" or w.ns.Totals.Short(w.ns.Game.FieldName(want), want), "the week of " .. number)
        Stands(w, "with a Call to Arms")
        for _, key in ipairs(w.ns.Game.FIELDS) do
            local at = Go(w, "field", { place = key })
            same(at.Left():find("Call to Arms", 1, true) ~= nil, key == want, "on its own page alone: " .. key)
            Stands(w, "its page with a Call to Arms")
        end
    end
    local w = Open("week", "summary", { call = 2 })
    same(Seen(w).Row("Warsong") and Seen(w).Tip("Warsong"), "Warsong Gulch / Rank Points = 495 / Call to Arms: 150 Rank "
        .. "Points a win this week, 35 a loss.", "what the row tells")
    same(Go(w, "field", { place = "bg:489" }).Left() .. "\n" .. Seen(w).Right(), "‹ Summary\nWarsong Gulch | Call to Arms\n4–8 | 33% won\n"
        .. "11 kills | 5 deaths\nYour 12 games › | I'm up for it\nWhat it gives | honor | Rank Points\nA win | 269 | 150\nA loss | 107 | 35\n"
        .. "0", "and its page")
    w.env.C_PvP.GetBattlegroundInfo = nil
    w.ns.Redraw()
    check(not Seen(w).Has("Call to Arms"), "not told")
    w.env.GetNumBattlegroundTypes = nil
    w.ns.Redraw()
    check(not Seen(w).Has("Call to Arms"), "nor how many there are")
end

------------------------------------------------------------------ a game told in the chat

do
    local w = Open("week", "history", {})
    local log = Char(w).log
    local entry = log[#log]
    entry.score = { 3, 2 }
    entry.result, entry.blows, entry.deaths, entry.kills, entry.honor = "won", 7, 4, 60, 1621
    w.ns.Changed()
    w.ns.Redraw()
    same(Seen(w).Tip("Warsong"), "Warsong Gulch / Length = 7 min / Honor from kills = 14 / Shift-click: write it in the chat",
        "a game under the pointer")
    Seen(w).Click("Warsong", 2)
    same(#w.chat .. " " .. w.ns.Menu.At().here.pick, "0 " .. #log - 1, "a plain click says nothing, and picks it")
    w.shift = true
    Seen(w).Click("Warsong")
    same(w.chat[1], "opened: Warsong Gulch: won 3\u{2013}2, 60 kills, 7 killing blows, 4 deaths, 1,621 honor", "a new line to write in, with it")
    same(w.ns.Menu.At().here.pick, #log - 1, "and that alone")
    Seen(w).Click("Warsong", 2)
    same(w.chat[2], "Warsong Gulch: lost, 1 kill, 3 deaths, 2 honor", "into the line being written; no word of what was none, one as one")
    for what, want in pairs({ left = "left early", draw = "draw" }) do
        entry.result, entry.score = what, nil
        same(w.ns.PageTotals.Line(#log), "Warsong Gulch: " .. want .. ", 60 kills, 7 killing blows, 4 deaths, 1,621 honor", what)
    end
    entry.result, entry.kills, entry.blows, entry.deaths, entry.honor = nil, 0, 1, 1, nil
    same(w.ns.PageTotals.Line(#log), "Warsong Gulch: finished, 1 killing blow, 1 death", "one nobody told the winner of")
    -- Not a game, or one still going on: nothing. Of one battleground alone as of all.
    local odds = Open("odds", "history", {})
    odds.shift = true
    local clicked = 0
    for _, row in ipairs(Seen(odds).Rows()) do
        local its = row.words
        if its:find("In progress") or its:find("Tanaris") or its:find("Items used") then
            odds.click(row.piece)
            clicked = clicked + 1
        end
    end
    same(clicked .. " " .. #odds.chat, "3 0", "only games that are over")
    Go(odds, "field", { place = "bg:30" })
    odds.shift = nil
    Seen(odds).Click(Seen(odds).Left():match("Your [^\n|]*games? ›"))
    odds.shift = true
    same(Read.Where(odds) .. " " .. tostring(odds.ns.Menu.At().here.only), "pvp history bg:30", "one battleground's games alone")
    local game
    for _, row in ipairs(Seen(odds).Rows()) do if row.words:find("Won") then game = row.piece break end end
    odds.click(game)
    same(#odds.chat, 1, "one told: " .. tostring(odds.chat[1]))
    odds.env.ChatFrameUtil = nil
    odds.click(game)
    odds.env.IsModifiedClick = nil
    odds.click(game)
    same(#odds.chat, 1, "nothing more where there is no chat to tell it in, or no click is told from another")
end

------------------------------------------------------------------ what a game was the most of

-- On the card after it, once there were five before it to compare it with.
do
    local w = Scenes.week(addonDir)
    local log = Char(w).log
    local last = log[#log]
    local function CardWith(kills, blows, honor)
        last.kills, last.blows, last.honor = kills, blows, honor
        Char(w).left = { key = last.key, entry = #log, over = true, got = {} }
        w.ns.Switches.Set({ "card:bg", "card:run" }, false)
        w.ns.ResultCard.Switch()
        w.watch(5)
        local card = w.ns.ResultCard.Frame()
        Stands(w, "the card", false, card)
        return Read.Card(w):match("^Defeat / Warsong Gulch | (.-) | [%d,]+ / ") .. " " .. card.height
    end
    same(CardWith(42, 6, 1500), "Best kills 42* | Deaths 5 | Best honor 1,500* | Rank Points 25 150", "more than in any before; as many is no more")
    same(CardWith(41, 7, 1), "Kills 41 | Deaths 5 | Honor 1 | Rank Points 25 | Best killing blows 7* 190",
        "killing blows alone, which stand nowhere else on it")
    same(CardWith(99, 99, 123456), "Best kills 99* | Deaths 5 | Best honor 123,456* | Rank Points 25 | Best killing blows 99* 190", "all three")
    same(CardWith(41, 6, 1), "Kills 41 | Deaths 5 | Honor 1 | Rank Points 25 150", "none: the card as ever")
    -- The damage and the healing as the killing blows, once five games before it told of theirs.
    last.damage, last.healing = 50123, 12
    same(CardWith(1, 1, 1), "Kills 1 | Deaths 5 | Honor 1 | Rank Points 25 150", "the first one told")
    local told = 0
    for i = 1, #log - 1 do
        if log[i].games and told < 5 then told, log[i].damage, log[i].healing = told + 1, 40000 + i, 0 end
    end
    same(CardWith(1, 1, 1), "Kills 1 | Deaths 5 | Honor 1 | Rank Points 25 | Best damage 50,123* | Best healing 12* 190", "the most of five")
    log[1].damage, log[1].healing = 60000, 12
    same(CardWith(1, 1, 1), "Kills 1 | Deaths 5 | Honor 1 | Rank Points 25 150", "no more than before")
    for i = 1, #log - 1 do log[i].kills, log[i].blows = 0, 0 end
    same(CardWith(1, 1, 1), "Best kills 1* | Deaths 5 | Honor 1 | Rank Points 25 | Best killing blows 1* 190", "one as one")
end

if failed > 0 then
    print(("pvp pages: %d of %d FAILED"):format(failed, count))
    os.exit(1)
end
print(("pvp pages: ok (%d checks)"):format(count))
