-- KinetixPVPForever's pages beside the first three and those with suites of their own: the Career; the week's Call to Arms, a
-- game told in the chat box, and what a game was the most of, on the card after it.
-- usage (from the project's folder): lua tests/pages_test.lua KinetixPVPForever [write]
local addonDir = arg[1] or "KinetixPVPForever"
local Scenes = dofile("tests/scenes.lua")
local Places = dofile("tests/places.lua")
local Read = dofile("tests/read_window.lua")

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
-- One of the logs of scenes.lua, its window open on a page; game: the made-up game's figures.
local function Open(scene, page, game, opt)
    opt = opt or {}
    opt.game = game
    local w = Scenes[scene](addonDir, opt)
    Char(w).tab = page
    w.ns.Toggle()
    return w
end
local function TabOf(w, key)
    for _, word in ipairs(w.ns.Tabs.Parts().words) do if word.key == key then return word end end
end
local function Click(w, piece, what) check(piece and w.click(piece), "a click on " .. what) end
-- The tooltip's lines, a word and its figure with a colon between; what a click does, which stands last there, as a "+", and
-- what one with Shift does after that as another; as a ">" that it opens another page.
local function Tip(w, piece)
    w.enterFrame(piece)
    local words = {}
    for i, line in ipairs(w.tooltip.shown and w.tooltip.lines or {}) do
        if line.text == w.ns.W.SAY_IT or line.text == w.ns.W.SHOW_IT then
            words[#words] = words[#words] .. " +"
            check(i == #w.tooltip.lines or line.text == w.ns.W.SHOW_IT and w.tooltip.lines[i + 1].text == w.ns.W.SAY_IT,
                "what a click does comes last")
        elseif line.text == w.ns.W.TO_FIELD or line.text == w.ns.W.TO_RANKS then
            words[#words] = words[#words] .. " >"
            check(i == #w.tooltip.lines, "that it opens a page comes last")
        else
            words[#words + 1] = line.right and line.text .. ": " .. line.right or line.text
        end
    end
    w.leaveFrame(piece)
    check(not w.tooltip.shown, "the tooltip goes with the pointer")
    return table.concat(words, " | ")
end
-- Nothing wrong in how what is in view stands; what was cut short, if anything, in a line.
local function Stands(w, what, frame)
    local at = Places(w, frame)
    for _, wrong in ipairs(at.wrong) do check(false, what .. ": " .. wrong) end
    count = count + 1
    return table.concat(at.cut, ", ")
end
local function Lines(...) return table.concat({ ... }, "\n") end

------------------------------------------------------------------ the career

local STATS = { [52] = "18", [105] = "7", [1115] = "400", [1497] = "61", [56] = "88", [395] = "2", [586] = "9",
    [55] = "1,204", [51] = "700", [1114] = "9,004", [1496] = "1", [59] = "5", [64348] = "41", [64349] = "77",
    [53] = "3", [49] = "1", [1113] = "90", [1495] = "12", [57] = "14", [394] = "1", [393] = "2",
    [64179] = "3", [64176] = "1", [64180] = "13", [64181] = "0", [64182] = "3", [64352] = "1", [64350] = "1", [64351] = "0",
    [381] = "812", [1488] = "97", [319] = "46", [320] = "29" }
-- What a figure under him is of, by the word beneath it, and the row of the Career's table that begins with a word.
local function Cell(w, page, word)
    for _, cell in ipairs(w.ns[page].Parts().facts.cells) do if cell:IsVisible() and cell.word.text == word then return cell end end
end
local function RowOf(w, word)
    for _, row in ipairs(w.ns.CareerPvp.Parts().rows) do if row:IsVisible() and row.word.text == word then return row end end
end
do
    local w = Open("week", "career", { stats = STATS })
    local BEST = Lines("41 Kills", "6 Killing blows", "2 Win streak", "565 Honor")
    -- By the game's own count; the log's where the game's knows of fewer: Arathi's killing blows and deaths, Darkspear's kills.
    -- Of Alterac it knows of fewer games than the log has: all of it is the log's.
    local EACH = Lines("Per game", "All 712–525: Won 58%, Kills 7.8, Killing blows 3.0, Deaths 4.6",
        "Warsong 7–11: Won 39%, Kills 22.2, Killing blows 3.4, Deaths 4.9, Flags captured 0.1, Flags returned 0.5",
        "Arathi 700–504: Won 58%, Kills 7.5, Killing blows 3.0, Deaths 8.0, Bases assaulted 0.03, Bases defended 0.06",
        "Alterac 4–8: Won 33%, Kills 14.4, Killing blows 6.0, Deaths 7.0",
        "Darkspear 1–2: Won 33%, Kills 20.0, Deaths 1.0, Flags captured 0.3, Bases assaulted 0.3", BEST)
    local ALL = Lines("Total", "All 712–525: Won 58%, Kills 9,617, Killing blows 70, Deaths 106",
        "Warsong 7–11: Won 39%, Kills 400, Killing blows 61, Deaths 88, Flags captured 2, Flags returned 9",
        "Arathi 700–504: Won 58%, Kills 9,004, Killing blows 3, Deaths 8, Bases assaulted 41, Bases defended 77",
        "Alterac 4–8: Won 33%, Kills 173, Killing blows 6, Deaths 7",
        "Darkspear 1–2: Won 33%, Kills 40, Deaths 3, Flags captured 1, Bases assaulted 1", "World PVP kills: 812", "Duels: 46–29", BEST)
    -- In one game on average: a whole figure from a hundred on, two places for next to none, none for less.
    same(Read.Career(w), EACH, "in one game")
    same(Stands(w, "the Career in one game"), "", "nothing cut")
    local its = w.ns.CareerPvp.Parts()
    same(Tip(w, its.views.choices[1]) .. " / " .. Tip(w, its.views.choices[2]), "Per game | Your average in one game. / Total | "
        .. "Everything you did there.", "what the two views are")
    -- Under the pointer: a battleground's games and what share of them was won, a row's figures in the other view. What the
    -- game does not count somewhere is not told of there.
    local function Told(want, what)
        for _, one in ipairs(want) do
            same(Tip(w, RowOf(w, one[1])), table.concat(one, " | ", 2), what .. ": " .. one[1])
        end
    end
    same(Tip(w, its.heads[1].over) .. " / " .. Tip(w, its.heads[2].over), "All battlegrounds | Played: 1,237 | Win rate: 58% / "
        .. "Warsong Gulch | Played: 18 | Win rate: 39% >", "a battleground's")
    -- The head of a battleground's column leads to its page; the one over all of them nowhere.
    Click(w, its.heads[1].over, "the head over all")
    same(Read.Tabs(w), "Career", "which leads nowhere")
    Click(w, its.heads[2].over, "a battleground's head")
    same(Read.Field(w):match("^[^\n,]+"), "Warsong Gulch 7–11", "its page")
    w.ns.Page("career")
    same(Read.Career(w), EACH, "and back on the Career")
    local RECORD = "Record: Played | All battlegrounds: 1,237 | Warsong Gulch: 18 | Arathi Basin: 1,204 | Alterac Valley: 12 | "
        .. "Darkspear Islands: 3 | Every game you didn't win counts as lost."
    Told({ { "Record", RECORD }, { "Won", "Win rate", "Every game you didn't win counts as lost." },
        { "Kills", "Kills: Total", "All battlegrounds: 9,617", "Warsong Gulch: 400", "Arathi Basin: 9,004", "Alterac Valley: 173",
            "Darkspear Islands: 40" },
        { "Flags captured", "Flags captured: Total", "Warsong Gulch: 2", "Darkspear Islands: 1" } }, "in one game")
    Click(w, its.views.choices[2], "Total")
    same(Read.Career(w), ALL, "all he ever did")
    same(Stands(w, "the Career"), "", "nothing cut")
    Told({ { "Record", RECORD }, { "Kills", "Kills: Per game", "All battlegrounds: 7.8", "Warsong Gulch: 22.2", "Arathi Basin: 7.5",
        "Alterac Valley: 14.4", "Darkspear Islands: 20.0" }, { "World PVP kills", "World PVP", "Kills outside of battlegrounds.",
        "Killing blows: 97" }, { "Duels", "Duels", "Won: 46", "Lost: 29" } }, "of all")
    Click(w, its.views.choices[1], "Per game")
    same(Read.Career(w), EACH, "and back")
    -- The most in one game: where and when that was, a light, and the way to that game.
    same(Tip(w, Cell(w, "CareerPvp", "Kills")), "Alterac Valley | Thursday, December 17, 9:52 PM +", "the most kills")
    same(Tip(w, Cell(w, "CareerPvp", "Killing blows")), "Alterac Valley | Thursday, December 17, 9:52 PM +", "the most killing blows")
    same(Tip(w, Cell(w, "CareerPvp", "Win streak")), "Best win streak | Since December 14", "the most won in a row")
    local best = Cell(w, "CareerPvp", "Honor")
    same(Tip(w, best), "Warsong Gulch | Friday, December 18, 11:28 AM +", "the most honor")
    local tone = Read.Tone(best.figure)
    w.enterFrame(best)
    same(Read.Tone(best.figure), "ffffff", "white under the pointer")
    w.leaveFrame(best)
    check(tone ~= "ffffff" and Read.Tone(best.figure) == tone, "and back")
    Click(w, Cell(w, "CareerPvp", "Win streak"), "the most won in a row")
    same(Read.Tabs(w), "Career", "which leads nowhere")
    Click(w, best, "the most honor")
    same(Read.Tabs(w), "History", "the History")
    same(Read.List(w):match("[^\n]+ lit"), "Warsong Won, 11:28 AM: 18 565 100 - green lit", "with that game in light")
    same(Read.Match(w):match("^[^\n]+"), "Victory | Warsong Gulch | Dec 18, 11:28 AM, 7 minutes", "and on the stage")

    -- The game may tell of none of it for a moment: then there is what the log knows.
    w.game.stats = {}
    w.ns.Tabs.Open("career")
    w.ns.Redraw()
    same(Read.Career(w), Lines("Per game", "All 9–17: Won 35%, Kills 13.9, Killing blows 2.3, Deaths 5.5",
        "Warsong 4–8: Won 33%, Kills 11.1, Killing blows 1.2, Deaths 4.5", "Arathi 0–1: Won 0%, Kills 28.0, Killing blows 3.0, Deaths 8.0",
        "Alterac 4–8: Won 33%, Kills 14.4, Killing blows 6.0, Deaths 7.0", "Darkspear 1–0: Won 100%, Kills 20.0", BEST), "the log's")
    same(Stands(w, "the log's"), "", "nothing cut")

    -- Only a battleground he has been in, only what there is any of, one and many: a single one has no column for all.
    w = Open("empty", "career", { stats = { [52] = "1", [105] = "1", [56] = "3", [381] = "1", [1488] = "1", [320] = "1" } })
    same(Read.Career(w), Lines("Per game", "Warsong 1–0: Won 100%, Deaths 3.0"), "a beginning")
    Click(w, w.ns.CareerPvp.Parts().views.choices[2], "Total")
    same(Read.Career(w), Lines("Total", "Warsong 1–0: Won 100%, Deaths 3", "World PVP kills: 1", "Duels: 0–1"), "all of it")
    same(Stands(w, "a beginning"), "", "nothing cut")
    w = Open("day", "career", {})
    same(Read.Career(w), Lines("Per game", "Warsong 1–4: Won 20%, Kills 9.4, Killing blows 0.7, Deaths 4.0", "18 Kills",
        "2 Killing blows", "1 Win streak", "565 Honor"), "a day of the log alone")
    same(Stands(w, "a day"), "", "nothing cut")
    -- The damage and the healing are the log's, by the games that tell of them.
    for i, its_ in ipairs({ { 30000, 0 }, { 60001, 500 } }) do Char(w).log[i].damage, Char(w).log[i].healing = its_[1], its_[2] end
    w.ns.Changed()
    check(Read.Career(w):find("Deaths 4.0, Damage 45,001, Healing 250\n", 1, true) ~= nil, "with the damage: " .. Read.Career(w))
    same(Tip(w, RowOf(w, "Damage")), "Damage: Total | Warsong Gulch: 90,001 | Since December 18", "since when")
    check(Read.Career(w):find("\n60,001 Damage\n500 Healing\n565 Honor", 1, true) ~= nil, "and the most of it in one")
    same(Stands(w, "with the damage"), "", "nothing cut")
    -- The duels alone: without a game there is no view to pick.
    w = Open("empty", "career", { stats = { [319] = "2" } })
    same(Read.Career(w), "Duels: 2–0", "duels alone")
    w = Open("empty", "career", {})
    same(Read.Career(w) .. Stands(w, "nothing"), "Your kills, wins and records will add up here", "nothing at all: what will be there")
    -- Not a game of it won.
    same(Read.Career(Open("empty", "career", { stats = { [52] = "2", [105] = "--" } })), Lines("Per game", "Warsong 0–2: Won 0%"),
        "that and no more")
    -- A figure that is none for the game ("--"), and one with a comma in it.
    local function Figure(words) return tostring(Open("day", "career", { stats = { [52] = words } }).ns.Game.Statistic(52)) end
    same(Figure(nil) .. " " .. Figure("12,345") .. " " .. Figure("0"), "nil 12345 0", "read")
    for _, scene in ipairs({ "long", "odds", "turnins" }) do
        w = Open(scene, "career", { stats = STATS })
        for i = 1, 2 do
            Click(w, w.ns.CareerPvp.Parts().views.choices[i], "a view")
            local cut = Stands(w, "the Career, " .. scene)
            check(cut == "" or scene == "long", "nothing cut but a name as long as none is: " .. cut)
        end
    end
    -- What comes while it is in view.
    w = Open("day", "career", {})
    Click(w, w.ns.CareerPvp.Parts().views.choices[2], "Total")
    w.game.stats[381], w.game.stats[1488] = "7", "0"
    w.kill()
    w.pass(5)
    check(Read.Career(w):find("World PVP kills: 7\n", 1, true) ~= nil, "a kill counts at once")
    same(Tip(w, RowOf(w, "World PVP kills")), "World PVP | Kills outside of battlegrounds.", "no word where there is no killing blow")
end

-- The climb to the season's Rank Points: its bars add up to them, one for each game and quest that gave some, each as high
-- as what there was with it, from the rank he had before the first of them up to the next one there is; a line for each rank
-- on the way, the insignia of that next one at the end. Each bar leads to its game; with more than there is room for several
-- share one.
do
    local w = Open("week", "career", {})
    local function Total(many)
        w.game.total = many
        w.ns.Changed()
    end
    -- The Rank Points of the highest rank he had before the first bar, and those of the next one after his own.
    local function Ends(first)
        local Game, low = w.ns.Game, 0
        for rank = 1, Game.LAST do
            if Game.RankTotal(rank) <= first.last.total - first.points then low = Game.RankTotal(rank) end
        end
        return low, Game.Rank().rank < Game.LAST and Game.RankTotal(Game.Rank().rank + 1) or nil
    end
    local function Climbs(what, whole)
        local parts, sum, before, top = w.ns.CareerPvp.Parts(), 0, nil, nil
        local low, aim
        for i, bar in ipairs(parts.bars) do
            local its = bar.shown and bar.its
            if its then
                if not before and whole then same(its.last.total - its.points, whole, "what there was before the first, " .. what) end
                sum = sum + its.points
                check(not before or its.last.total == before + its.points, what .. ", no step left out: " .. i)
                before = its.last.total
                if not low then low, aim = Ends(its) end
                top = top or bar.height
                local high = math.max(1, top * (its.last.total - low) / ((aim or w.ns.Game.Rank().total) - low))
                check(math.abs(bar.art.height - high) < 0.01, ("%s, as high as that: %s, %s"):format(what, bar.art.height, high))
            end
        end
        same(before, w.ns.Game.Rank().total, "the last one is where he stands, " .. what)
        -- A line at each rank over the lowest: as high as a bar that ends there; the next rank's insignia at its own.
        local at, foot = Places(w), nil
        for _, bar in ipairs(parts.bars) do if bar.shown then foot = at.Rect(bar)[4] break end end
        local lines, Game = 0, w.ns.Game
        for rank = 1, Game.LAST do
            local points = Game.RankTotal(rank)
            if points > low and points <= (aim or Game.Rank().total) then
                lines = lines + 1
                local step = parts.steps[lines]
                local middle = step and step.shown and (at.Rect(step)[2] + at.Rect(step)[4]) / 2 or 0
                local want = foot - top * (points - low) / ((aim or Game.Rank().total) - low)
                check(math.abs(middle - want) < 0.01, ("%s, the line at rank %d: %s, %s"):format(what, rank, middle, want))
            end
        end
        for i = lines + 1, #parts.steps do check(not parts.steps[i].shown, what .. ", no line of no rank") end
        same(parts.goal.sign.shown == true, aim ~= nil, "the next rank at its end, " .. what)
        if aim then
            local next = Game.Rank().rank + 1
            same(parts.goal.number.text .. " " .. Read.Art(parts.goal.sign), next .. " Icon-" .. next, "that one's insignia, " .. what)
            same(Tip(w, parts.goal.over), ("%d %s | To go: %s >"):format(next, Game.RankName(next),
                w.ns.Thousands(aim - Game.Rank().total)), "and how far it is, " .. what)
        end
        return sum, aim
    end
    local function Given()
        local sum, many = 0, 0
        for _, entry in ipairs(Char(w).log) do
            if (entry.points or 0) > 0 then sum, many = sum + entry.points, many + 1 end
        end
        return sum, many
    end
    local sum, many = Given()
    Total(sum)
    same(w.ns.Game.Rank().total, sum, "all the season's are in the log")
    same(Climbs("a week", 0), sum, "the bars add up to them")
    same(Read.Climb(w):match("^(.-) |") .. " " .. Read.Climb(w):match("(%d+) bars"), w.ns.Thousands(sum) .. " Rank Points " .. many,
        "and are one for each")
    same(Stands(w, "the climb"), "", "nothing cut")
    Click(w, w.ns.CareerPvp.Parts().goal.over, "the next rank")
    same(Read.Tabs(w), "Ranks", "all fourteen of them")
    w.ns.Page("career")
    same(Tip(w, w.ns.CareerPvp.Parts().total.over), "Rank Points | They raise your rank.", "what they are")
    w.game.seasonLeft = 10 * 86400
    same(Tip(w, w.ns.CareerPvp.Parts().total.over), "Rank Points | They raise your rank. | Season ends: Monday, December 28", "and until when")
    -- Under the pointer what gave them and when, how many, and the rank that was reached with them.
    local bars = w.ns.CareerPvp.Parts().bars
    same(Tip(w, bars[many]), "Warsong Gulch | Lost: Fri, Dec 18, 12:37 PM | Rank Points: +25 | Total: " .. w.ns.Thousands(sum) .. " +",
        "the last one")
    local ranks = {}
    for i = 1, many do
        local its = bars[i].its
        if its.rank then
            ranks[#ranks + 1] = its.rank
            check(w.ns.Game.RankTotal(its.rank) <= its.last.total and w.ns.Game.RankTotal(its.rank) > its.last.total - its.points,
                "the rank it was enough for: " .. its.rank)
            check(Tip(w, bars[i]):find("New rank: ", 1, true) ~= nil, "and tells of it")
        end
    end
    same(table.concat(ranks, " "), Read.Climb(w):match("| ([%d ]+) |"), "the ranks over it")
    for _, i in ipairs({ 1, 9, many }) do
        local entry = bars[i].its.last.entry
        w.enterFrame(bars[i])
        check(bars[i].light.shown, "lit under the pointer")
        w.leaveFrame(bars[i])
        Click(w, bars[i], "a bar")
        local lit
        for _, row in ipairs(w.ns.HistoryPvp.Parts().rows) do if row:IsVisible() and row.lit then lit = row.row.entry end end
        check(Read.Tabs(w) == "History" and lit == entry, "it leads to its game: " .. i)
        w.ns.Tabs.Open("career")
        w.ns.Redraw()
    end
    -- What was before the log is under the first bar.
    Total(sum + 3000)
    same(Climbs("with some before", 3000), sum, "the same bars")
    -- At the highest there is none to come: the last bar is the highest, and no insignia stands at the end.
    Total(w.ns.Game.RankTotal(w.ns.Game.LAST))
    same(select(2, Climbs("at the highest", w.game.total - sum)), nil, "none to come")
    Total(w.ns.Game.RankTotal(w.ns.Game.LAST) - 1)
    Climbs("one short of it", w.game.total - sum)
    -- Many more: a bar for several, which still leave nothing out.
    local log = Char(w).log
    for i = 1, 300 do
        local at = w.server - 9 * 86400 + i * 700
        table.insert(log, i, { key = "bg:489", at = at, till = at, day = w.ns.Game.DayOf(at), games = 1, result = "won", won = 1,
            points = 10, kills = 1 })
    end
    sum, many = Given()
    Total(sum)
    same(Climbs("very many", 0), sum, "all of them in the bars")
    local shown = tonumber(Read.Climb(w):match("(%d+) bars"))
    check(shown <= 126 and shown == math.ceil(many / math.ceil(many / 126)), "no more than there is room for: " .. shown)
    check(Tip(w, bars[1]):find(" | Rank Points: %+30 | Total: 30 %+$") ~= nil, "of several: " .. Tip(w, bars[1]))
    same(Stands(w, "a long climb"), "", "nothing cut")
end

-- The insignia over the climb, with few gains and many, small and large, the last of them just enough for a rank: each with its
-- number stands clear of the others, all of them within the window, and the rank reached last is always among them.
do
    local w = Open("empty", "career", {})
    local at, looked, most = Places(w), 0, 0
    local function Marks(what, rank)
        at = Places(w)
        for _, wrong in ipairs(at.wrong) do check(false, what .. ": " .. wrong) end
        local pieces, last = {}, nil
        for _, mark in ipairs(w.ns.CareerPvp.Parts().marks) do
            if mark.sign:IsVisible() then
                pieces[#pieces + 1] = { of = mark, r = at.Rect(mark.sign), name = "the insignia of " .. mark.number.text }
                pieces[#pieces + 1] = { of = mark, r = at.Rect(mark.number), name = "the number " .. mark.number.text }
                last = last or tonumber(mark.number.text)
            end
        end
        most = math.max(most, #pieces / 2)
        for i, a in ipairs(pieces) do
            for j = 1, i - 1 do
                local b = pieces[j]
                local over = a.of ~= b.of and a.r[1] < b.r[3] and b.r[1] < a.r[3] and a.r[2] < b.r[4] and b.r[2] < a.r[4]
                if over then check(false, ("%s: %s over %s"):format(what, a.name, b.name)) end
            end
        end
        looked = looked + 1
        same(last, rank, what .. ", the rank reached last")
    end
    for _, points in ipairs({ 10, 35, 100, 150, 900 }) do
        for _, many in ipairs({ 1, 2, 3, 6, 14, 40, 90, 126, 127, 400 }) do
            for _, rank in ipairs({ 1, 5, 9, 12, 14 }) do
                local total = w.ns.Game.RankTotal(rank)
                if many * points <= total then
                    local log = {}
                    for i = 1, many do
                        local when = w.server - (many - i + 1) * 1500
                        log[i] = { key = "bg:489", at = when, till = when, day = w.ns.Game.DayOf(when), games = 1, result = "won",
                            points = points, kills = 1 }
                    end
                    Char(w).log, w.game.total = log, total
                    w.ns.Changed()
                    Marks(("%d gains of %d to rank %d"):format(many, points, rank), rank)
                end
            end
        end
    end
    check(looked > 150 and most >= 6, ("looked at %d climbs, up to %d insignia on one"):format(looked, most))
end

-- What he does in one game on average is the same on the Career and on a battleground's own page.
for _, scene in ipairs({ "day", "week", "long", "odds" }) do
    for _, stats in ipairs({ {}, STATS }) do
        local w, compared = Open(scene, "career", { stats = stats }), 0
        local career = {}
        local parts = w.ns.CareerPvp.Parts()
        for _, row in ipairs(parts.rows) do
            for n, column in ipairs(row:IsVisible() and parts.columns or {}) do
                if column.key then career[column.key] = true end
                if row.its and column.key and row.cells[n].shown then career[column.key .. " " .. row.its.key] = row.cells[n].text end
            end
        end
        w.ns.Tabs.Open("summary")
        w.ns.Redraw()
        for _, its in ipairs((w.ns.PageTotals.Summary())) do
            if w.ns.DetailPage.Has(its) and career[its.key] then
                w.ns.DetailPage.Pick(its.key)
                w.ns.Redraw()
                for _, what in ipairs({ "kills", "deaths", "damage", "healing" }) do
                    local cell = Cell(w, "DetailPage", w.ns.W.A_GAMES[what])
                    same(cell and cell.figure.text, career[its.key .. " " .. what], ("%s, %s: %s"):format(scene, its.key, what))
                    compared = compared + (cell and 1 or 0)
                end
                w.ns.DetailPage.Pick(nil)
            end
        end
        check(compared > 0, scene .. ": compared " .. compared)
    end
end

------------------------------------------------------------------ the week's Call to Arms

-- A click on a row of the Summary: that one's own page (fields_test.lua has all there is on it).
local function Row(w, i, what) Click(w, w.ns.SummaryPvp.Parts().rows[i], what or "a row") end

do
    local function Called(w)
        local words = {}
        for _, card in ipairs(w.ns.SummaryPvp.Parts().rows) do
            if card.shown and card.called.shown then words[#words + 1] = card.its.short .. " " .. card.called.text end
        end
        return table.concat(words, ", ")
    end
    for number, want in pairs({ [1] = "Alterac Call to Arms", [2] = "Warsong Call to Arms", [3] = "Arathi Call to Arms",
        [1157] = "Darkspear Call to Arms", [99] = "" }) do
        local w = Open("week", "summary", { call = number })
        same(Called(w), want, "the week of " .. number)
        same(Stands(w, "with a Call to Arms"), "", "nothing cut")
        Row(w, 2, "Arathi Basin's row")
        same(Read.Field(w):match("^[^\n]+"), "Arathi Basin 0–1, 0% won" .. (number == 3 and ", Call to Arms" or ""), "and on its own page")
        check((Tip(w, w.ns.DetailPage.Parts().over):find(" | Call to Arms: 150 Rank Points a win this week, 35 a loss.", 1, true) ~= nil)
            == (number == 3), "what it gives under the pointer")
        same(Stands(w, "its page with a Call to Arms"), "", "nothing cut")
    end
    -- The words for it stand at the foot of the row's painting, on a dark strip of it, clear of the name and of what is under
    -- that, whatever else the row has.
    for _, its in ipairs({ { 24, 6, 27150, 20000 }, { 1, 1, 200, 20000 }, { 24, 6, 27150 }, { 38, 41, 1234567, 20000 }, { 0, 0, 0 } }) do
        local w = Open("empty", "summary", { call = 2 })
        local what = ("%d–%d, %d honor%s"):format(its[1], its[2], its[3], its[4] and "" or ", no reputation")
        w.game.reputation = its[4] and { [889] = { its[4], 6, 9000, 21000 } } or {}
        Char(w).names["bg:489"] = "Warsong Gulch"
        for i = 1, its[1] + its[2] do
            table.insert(Char(w).log, { key = "bg:489", at = w.server - 900, till = w.server - 300, day = w.ns.Game.DayOf(w.server),
                games = 1, result = i <= its[1] and "won" or "lost", won = i <= its[1] and 1 or nil, honor = i == 1 and its[3] or nil })
        end
        w.ns.Changed()
        local row, at = w.ns.SummaryPvp.Parts().rows[1], Places(w)
        same(row.back.shown and row.word.shown, its[4] ~= nil, "with a reputation or without: " .. what)
        local call, dark, name, all = at.Rect(row.called), at.Rect(row.dark), at.Rect(row.name), at.Rect(row)
        check(call[1] > all[1] and call[2] > all[2] and call[4] < all[4] and call[3] < name[1] - 8, "in the painting: " .. what)
        check(call[2] > (all[2] + all[4]) / 2, "at its foot: " .. what)
        check(dark[1] <= call[1] and dark[3] >= call[3] and dark[2] <= call[2] + 2, "on the dark: " .. what)
        check(row.called.fontSize >= 9, "large enough to read: " .. row.called.fontSize)
        same(Stands(w, "the row, " .. what), "", "nothing cut")
    end
    local w = Open("week", "summary", { call = 2 })
    w.env.C_PvP.GetBattlegroundInfo = nil
    w.ns.Redraw()
    same(Called(w), "", "not told")
    w.env.GetNumBattlegroundTypes = nil
    w.ns.Redraw()
    same(Called(w), "", "nor how many there are")
end

------------------------------------------------------------------ a game told in the chat

do
    local w = Open("week", "history", {})
    local log = Char(w).log
    local entry = log[#log]
    entry.score = { 3, 2 }
    entry.result, entry.blows, entry.deaths, entry.kills, entry.honor = "won", 7, 4, 60, 1621
    w.ns.Redraw()
    local row = Read.Piece(w, "Warsong 3\u{2013}2, 12:37 PM")
    check(Tip(w, row):find("Warsong Gulch | Length: 7 min", 1, true) == 1, "with a score")
    Click(w, row, "a game")
    same(#w.chat, 0, "a plain click says nothing")
    w.shift = true
    Click(w, row, "a game, with Shift")
    same(w.chat[1], "opened: Warsong Gulch: won 3\u{2013}2, 60 kills, 7 killing blows, 4 deaths, 1,621 honor", "a new line to write in, with it")
    Click(w, Read.Piece(w, "Warsong Lost, 12:26 PM"), "another, with Shift")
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
    for _, begins in ipairs({ "Alterac In progress", "Tanaris", "Items used" }) do Click(odds, Read.Piece(odds, begins), begins) end
    same(#odds.chat, 0, "only games that are over")
    odds.ns.OpenPlace("bg:30")
    Click(odds, odds.ns.DetailPage.Parts().past, "History")
    local its = Read.Piece(odds, "Won, 11:36 AM")
    Click(odds, its, "a game of one battleground alone")
    same(#odds.chat, 1, "one told: " .. tostring(odds.chat[1]))
    odds.env.ChatFrameUtil = nil
    Click(odds, its, "a game, with no chat to tell it in")
    odds.env.IsModifiedClick = nil
    Click(odds, its, "a game, where no click is told from another")
    same(#odds.chat, 1, "nothing more")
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
        same(Stands(w, "the card", card), "", "nothing cut")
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

------------------------------------------------------------------ everything on screen, as it was drawn and looked at

do
    local shape = dofile("tests/shape.lua")()
    shape.Add("the Career", Open("week", "career", { stats = STATS }))
    shape.Add("without a battleground", Open("day", "career", { stats = { [381] = "5", [319] = "3" } }))
    local w = Open("week", "summary", { call = 2 })
    shape.Add("the Summary with a Call to Arms", w)
    Row(w, 1)
    w.watch(1)
    shape.Add("a battleground's own page", w)
    Click(w, w.ns.DetailPage.Parts().past, "History")
    w.watch(1)
    shape.Add("its games alone", w)
    Click(w, TabOf(w, "summary"), "Summary")
    Row(w, 5)
    shape.Add("World PVP's page", w)
    Click(w, TabOf(w, "summary"), "Summary")
    Row(w, 6)
    shape.Add("the quests' page", w)
    w = Open("empty", "summary")
    shape.Add("the Summary before the first game", w)
    Row(w, 2)
    shape.Add("a battleground's page before the first game", w)
    w = Open("long", "summary", { faction = "Alliance" })
    for i, row in ipairs(w.ns.SummaryPvp.Parts().rows) do
        if row.shown and #row.its.name > 45 then
            Row(w, i, "the long one's row")
            break
        end
    end
    shape.Add("one with a name as long as none is", w)
    w = Scenes.week(addonDir)
    local log = Char(w).log
    log[#log].kills, log[#log].honor = 42, 1500
    Char(w).left = { key = log[#log].key, entry = #log, over = true, got = {} }
    w.ns.Switches.Set({ "card:bg", "card:run" }, false)
    w.ns.ResultCard.Switch()
    w.watch(5)
    shape.Add("the card of a game with the most of something", w, w.ns.ResultCard.Frame())
    -- A goal set: what he needs for it still, and all of it his.
    w = Open("week", "summary", { items = { [20560] = 14 } })
    w.ns.GearGoal.Set(272592)
    w.ns.Redraw()
    shape.Add("the Summary with a goal", w)
    w.ns.GearGoal.Set(274444)
    w.ns.Redraw()
    shape.Add("one he can buy", w)
    shape.Compare(same, "tests/pages_shape.txt", arg[2] == "write")
end

if failed > 0 then
    print(("pvp pages: %d of %d FAILED"):format(failed, count))
    os.exit(1)
end
print(("pvp pages: ok (%d checks)"):format(count))
