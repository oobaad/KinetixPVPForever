-- KinetixPVPForever's pages over the Summary (DetailPage.lua): a battleground's own (BattlegroundPage.lua), that of World PVP
-- (WorldPvpPage.lua) and that of the quests (QuestsPage.lua): what stands on the stage and at the right, what is under the
-- pointer and what a click does. The logs are those of scenes.lua; every name in it is made up. Who else is out there or up
-- for something is looked at in fights_test.lua.
-- usage (from the project's folder): lua tests/fields_test.lua KinetixPVPForever [stop|write]
local C = dofile("tests/company.lua")("pvp fields")
local Scenes = dofile("tests/scenes.lua")
local Places, Read, check, same, Tip = C.Places, C.Read, C.check, C.same, C.Tip
local shape = dofile("tests/shape.lua")()

local DAY = 86400
local FIELDS = { "bg:489", "bg:529", "bg:30", "bg:2997" }
local CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }

------------------------------------------------------------------ what the tests do and look at

local function Char(w) return w.env.KinetixPVPForeverChar end
local function Parts(w) return w.ns.DetailPage.Parts() end
-- One of the logs of scenes.lua with one of the three pages open; game: the made-up game's figures.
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
-- Nothing wrong in how what is in view stands; what was cut short, if anything, in a line.
local function Stands(w, what)
    local at = Places(w)
    for _, wrong in ipairs(at.wrong) do check(false, what .. ": " .. wrong) end
    same(#w.errors, 0, "nothing red: " .. what)
    return table.concat(at.cut, ", ")
end
local function TabOf(w, key)
    for _, word in ipairs(w.ns.Tabs.Parts().words) do if word.key == key then return word end end
end
local function Click(w, piece, what) check(piece ~= nil and w.click(piece), "a click on " .. what) end
-- What a figure under him is of, by the word beneath it, and what is under the pointer there.
local function Cell(w, word)
    for _, part in ipairs({ "facts", "more", "so" }) do
        for _, cell in ipairs(Parts(w)[part] and Parts(w)[part].cells or {}) do
            if cell:IsVisible() and cell.word.text == word then return cell end
        end
    end
end
local function Tells(w, ...)
    local told = {}
    for i, word in ipairs({ ... }) do told[i] = Tip(w, Cell(w, word)) end
    return table.concat(told, "\n")
end
-- A line of the rewards by how it begins, and a piece in one by its number.
local function Line(w, begins)
    for _, row in ipairs(Parts(w).rows) do if row.shown and row.name.text:sub(1, #begins) == begins then return row end end
end
local function Piece(w, id)
    for _, piece in ipairs(Parts(w).pieces) do if piece.shown and piece.its.id == id then return piece end end
end
local function In(w, page) return w.ns[page].Parts().page.shown end

------------------------------------------------------------------ a battleground's

do
    local w = Open("week", "bg:489", {})
    -- Its four games won gave 1,075 honor, the eight lost 855; what he died is known of four of them alone.
    same(Read.Field(w), "Warsong Gulch 4–8, 33% won\nKills a game 11.1\nDeaths a game 4.5", "its games, and how he does in one")
    same(Read.Rewards(w), "Rewards | Kelm Hargunth, Mor'shan Base Camp\nWin: 269 honor, 100 rank points, 12 min\nLoss: "
        .. "107 honor, 25 rank points, 12 min\nHonored: 19510~, 19534~\nRevered: 19550~, 19542~, 19558~\nExalted: "
        .. "19578~, 22651~\n0 marks, 3 give 100 honor: 272579, 272478, 272481",
        "what a game gives; its rewards for a warrior, none within reach as the game tells no reputation")
    same(Read.Crews(w), "Play it with\nNobody you share with right now.", "and nobody to play it with")
    same(Stands(w, "Warsong Gulch"), "", "nothing cut")
    shape.Add("Warsong Gulch, a week", w)
    check(In(w, "DetailPage") and not In(w, "SummaryPvp"), "in the place of the Summary")
    same(Read.Tabs(w), "Summary", "the Summary's still")

    -- Its reputation: with each line of the rewards what is still to come to that, with the next one how far it is; and with
    -- what a win gave him of it how many wins that is.
    w.game.reputation = { [889] = { 2950, 5, 0, 6000 } }
    Again(w)
    local function Pieces() return (Read.Rewards(w):gsub("\nWin:[^\n]+\nLoss:[^\n]+", "")) end
    same(Pieces(), "Rewards | Kelm Hargunth, Mor'shan Base Camp\nHonored, 3,050 to go 2,950 / 6,000: 19510~, 19534~\n"
        .. "Revered, 15,050 to go: 19550~, 19542~, 19558~\nExalted, 36,050 to go: 19578~, 22651~\n0 marks, 3 give 100 "
        .. "honor: 272579, 272478, 272481", "how far each standing is, the next one with its bar")
    same(Tip(w, Line(w, "Honored")), "Faction 889 | Friendly: 2,950 / 6,000 | To go: 3,050", "under the pointer: how its side thinks of him")
    for _, entry in ipairs(Char(w).log) do
        if entry.key == "bg:489" then entry.rep = entry.result == "won" and 35 or 5 end
    end
    w.game.items = { [20558] = 30 }
    Again(w)
    same(Read.Rewards(w), "Rewards | Kelm Hargunth, Mor'shan Base Camp\nWin: 269 honor, 100 rank points, 35 rep, 12 min\n"
        .. "Loss: 107 honor, 25 rank points, 5 rep, 12 min\nHonored, 3,050 to go, 88 wins 2,950 / 6,000: 19510~, 19534~\n"
        .. "Revered, 15,050 to go, 430 wins: 19550~, 19542~, 19558~\nExalted, 36,050 to go, 1,030 wins: 19578~, 22651~\n30 "
        .. "marks, 10 turn-ins, 1,000 honor: 272579!, 272478!, 272481", "what a game gives of it, how many wins each is away; thirty marks")
    same(Tip(w, Line(w, "Honored")) .. "\n" .. Tip(w, Line(w, "30 marks")), "Faction 889 | Friendly: 2,950 / 6,000 | To "
        .. "go: 3,050 | Wins: 88, +35 each\nMarks of Honor | 30 in your bags and the bank. | 3 of them can be turned in for "
        .. "100 honor.", "under the pointer")
    same(Stands(w, "with its reputation"), "", "nothing cut")
    shape.Add("Warsong Gulch, his reputation", w)

    -- What is under the pointer on the stage.
    local parts = Parts(w)
    same(Tip(w, parts.over), "Warsong Gulch | Levels: 10–60 | Largest group: 10", "on its name")
    same(Tip(w, Line(w, "Win")) .. "\n" .. Tip(w, Line(w, "Loss")), "Win | Average honor: 269 | Rank Points "
        .. "this week: 100 | Faction 889: +35 | Games: 4\nLoss | Average honor: 107 | Rank Points this week: 25 | Faction "
        .. "889: +5 | Games: 8", "on what a game gives")
    same(Tells(w, "Kills a game", "Deaths a game"), "Kills a game | Games: 12 | Your best: 18, Dec 18\nDeaths a game | "
        .. "Games: 4", "on his own figures")
    Click(w, Cell(w, "Kills a game"), "a figure")
    check(In(w, "DetailPage"), "which leads nowhere")

    -- Honored, and the last there is.
    w.game.reputation = { [889] = { 11999, 6, 0, 12000 } }
    Again(w)
    same(Pieces(), "Rewards | Kelm Hargunth, Mor'shan Base Camp\nHonored (reached): 19510!, 19534!\nRevered, 1 to go, 1 "
        .. "win 11,999 / 12,000: 19550~, 19542~, 19558~\nExalted, 21,001 to go, 601 wins: 19578~, 22651~\n30 marks, 10 turn-ins, "
        .. "1,000 honor: 272579!, 272478!, 272481", "one reached, his level's pieces there to be had")
    same(Stands(w, "one reached"), "", "nothing cut")
    w.game.reputation = { [889] = { 42999, 8, 42000, 42000 } }
    Again(w)
    same(Pieces(), "Rewards | Kelm Hargunth, Mor'shan Base Camp\nHonored (reached): 19510!, 19534!\nRevered "
        .. "(reached): 19550!, 19542!, 19558!\nExalted (reached): 19578!, 22651!\n30 marks, 10 turn-ins, 1,000 honor: "
        .. "272579!, 272478!, 272481", "all of them")
    same(Stands(w, "all of them"), "", "nothing cut")
end

-- A click on a piece puts it on him, and the same again takes it off; one for another place comes to it, one for the same in
-- its place. Under the pointer what it takes. Gone with the page.
do
    local w = Open("week", "bg:489", { honor = 20000, items = { [20558] = 30 }, reputation = { [889] = { 500, 6, 0, 12000 } } })
    local many = #w.sounds
    same(Tip(w, Piece(w, 19510)), "Legionnaire's Band |   | Warsong Gulch: Honored, 500 of 12,000 | Kelm Hargunth: "
        .. "Mor'shan Base Camp", "a ring he can have, which nobody could see on him")
    same(Tip(w, Piece(w, 19550)), "Legionnaire's Sword |   | Warsong Gulch: Honored, 500 of 12,000 | Kelm Hargunth: "
        .. "Mor'shan Base Camp | Click: try it on", "and a sword he can't have yet")
    w.click(Piece(w, 19510))
    same(#w.sounds .. " " .. tostring(next(w.ns.DetailPage.Stage().wear or {})), many .. " nil", "so no click there")
    Click(w, Piece(w, 19550), "a sword")
    same(#w.sounds, many + 1, "with a sound")
    local worn = w.ns.DetailPage.Stage()
    local function Wears()
        local list = {}
        for slot, its in pairs(w.ns.DetailPage.Stage().wear or {}) do
            list[#list + 1] = slot .. ":" .. tostring(type(its) == "table" and (its.id or its[1]) or its)
        end
        table.sort(list)
        return table.concat(list, " ")
    end
    same(Wears(), "1:19550", "on him")
    check(worn.place == "bg:489", "where he stands")
    same(Read.Rewards(w):match("Revered[^\n]+"), "Revered, 11,500 to go 500 / 12,000: 19550*, 19542~, 19558~", "and in light")
    check(Tip(w, Piece(w, 19550)):find(w.ns.W.OFF_TIP, 1, true) ~= nil, "a click takes it off again")
    Click(w, Piece(w, 19558), "a bow")
    same(Wears(), "1:19558", "another place's with it")
    Click(w, Piece(w, 19542), "a dagger")
    same(Wears(), "1:19542", "one for the same place in place of the first")
    Click(w, Piece(w, 19542), "the same")
    same(Wears(), "", "off again")
    Click(w, TabOf(w, "summary"), "Summary")
    check(In(w, "SummaryPvp") and not In(w, "DetailPage"), "back to the Summary")
    w.ns.OpenPlace("bg:489")
    same(Wears(), "", "and he wears his own again")
end

-- The plate that leads back, and the one to all its games in the History; another page, or the window closed, leaves it.
do
    local w = Open("week", "bg:30", {})
    same(Read.Field(w) .. "\n" .. Read.Rewards(w):match("\n(Win:.-Loss:[^\n]+)"), "Alterac Valley 4–8, 33% won\nKills a "
        .. "game 14.4\nDeaths a game 7.0\nWin: 279 honor, 0 rank points, 25 min\nLoss: 210 honor, 0 rank points, 24 min",
        "Alterac Valley's own")
    same(Tip(w, Line(w, "Win")), "Win | Average honor: 279 | Alterac Valley gives no Rank Points | Games: 4", "no Rank Points, and why")
    local plate, past = Parts(w).plate, Parts(w).past
    same(Read.Button(plate) .. ": " .. Tip(w, plate), "Back: Click: back to Summary", "what it does")
    same(Read.Button(past) .. ": " .. Tip(w, past), "History: History | Every game in Alterac Valley.", "and the other one")
    local many = #w.sounds
    Click(w, plate, "Back")
    check(In(w, "SummaryPvp") and not In(w, "DetailPage") and #w.sounds == many + 1, "back on the Summary, with a sound")
    w.ns.OpenPlace("bg:30")
    Click(w, Parts(w).past, "History")
    same(Read.Tabs(w) .. " / " .. Read.Kinds(w), "History / All, Warsong, Arathi, [Alterac], Darkspear, World PVP, "
        .. "Quests", "its games alone in the History")
    Click(w, TabOf(w, "summary"), "Summary")
    check(In(w, "SummaryPvp"), "the Summary")
    w.ns.OpenPlace("bg:529")
    same(Read.Field(w) .. "\n" .. Read.Rewards(w):match("\n([^\n]+)"), "Arathi Basin 0–1, 0% won\nKills a game 28.0\n"
        .. "Deaths a game 8.0\nLoss: 212 honor, 25 rank points, 18 min", "one game, and nothing of one won")
    w.ns.Toggle()
    w.ns.Toggle()
    check(In(w, "SummaryPvp") and not In(w, "DetailPage"), "also after the window was closed")
    w.ns.OpenPlace("bg:529")
    w.ns.OpenGame(1)
    check(In(w, "HistoryPvp") and not In(w, "DetailPage"), "a game looked for in the History leaves it")
end

-- His games by the game's own count where that has more; then what there was since the log began is under the pointer.
do
    local w = Open("week", "bg:489", { stats = { [52] = "18", [105] = "7" } })
    same(Read.Field(w):match("^[^\n]+") .. " / " .. Tip(w, Parts(w).over), "Warsong Gulch 7–11, 39% won / Warsong Gulch "
        .. "| Since December 14: 4–8 | Levels: 10–60 | Largest group: 10", "all there ever were")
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
    local function Gives() return Read.Rewards(w):match("\n(Win:.-Loss:[^\n]+)") end
    same(Gives(), "Win: 401 honor, 100 rank points, 14 min\nLoss: 50 honor, 25 rank points, 5 min", "what each gave")
    same(Read.Field(w), "Warsong Gulch 4–2, 67% won\nKills a game 7.1\nDeaths a game 2.8\nDamage a game 25,001\n"
        .. "Healing a game 450\nAverage wait 2 min\nBest win streak 4\n"
        .. "Queued alone 2–2\nQueued in a group 2–0", "of the right games")
    same(Tells(w, "Kills a game", "Deaths a game", "Damage a game", "Healing a game", "Average wait", "Best win streak", "Queued alone",
        "Queued in a group"), "Kills a game | Games: 7 | Your best: 21, Dec 18\nDeaths a game | Games: 5\nDamage a game "
        .. "| Games: 2 | Your best: 40,000, Dec 18\nHealing a game | Games: 2 | Your best: 900, Dec 18\nAverage wait | How "
        .. "long you were in the queue.\nBest win streak | In Warsong Gulch\nQueued alone | Win rate: 50%\nQueued in a "
        .. "group | Win rate: 100%", "and of how many")
    same(Tip(w, Parts(w).over), "Warsong Gulch | Best win streak: 4 | Left early: 1 | Levels: 10–60 | Largest group: 10",
        "the rest under the pointer")
    same(Stands(w, "every figure"), "", "nothing cut")
    shape.Add("every figure of a battleground", w)
    -- A game that ends while the page is open.
    local log = Char(w).log
    log[#log + 1] = { key = "bg:489", at = w.server - 60, till = w.server - 60, day = w.ns.Game.DayOf(w.server), games = 1, result = "won",
        honor = 999, kills = 1, score = { 3, 1 }, seconds = 480, damage = 20124, healing = 2 }
    Again(w)
    same(Read.Field(w):match("^[^\n]+") .. " / " .. Gives():match("^[^\n]+"), "Warsong Gulch 5–2, 71% won / Win: 600 honor, "
        .. "100 rank points, 12 min", "a game more")
end

-- Words where there is nothing to show; what was left early alone, and one won.
do
    local w = Open("empty", "bg:30", {})
    same(Read.Field(w), "Alterac Valley, Not played", "never played")
    same(Stands(w, "never played"), "", "nothing cut")
    local log, at = Char(w).log, w.server
    local function Put(result, minutes, more)
        local entry = { key = "bg:30", at = at - minutes * 60, till = at - minutes * 60, day = w.ns.Game.DayOf(at), games = 1, result = result }
        for key, value in pairs(more or {}) do entry[key] = value end
        log[#log + 1] = entry
        Again(w)
    end
    Char(w).names["bg:30"] = "Alterac Valley"
    Put("left", 4, { kills = 2, honor = 12 })
    same(Read.Field(w), "Alterac Valley, 1 left early", "left early, and nothing else")
    same(Stands(w, "left early"), "", "nothing cut")
    Put("won", 5, { kills = 20, honor = 300 })
    same(Read.Rewards(w):match("\n([^\n]+)"), "Win: 300 honor, 0 rank points", "what it gave")
    same(Read.Field(w) .. " / " .. Tip(w, Parts(w).over), "Alterac Valley 1–0, 100% won\nKills a game 20.0 / "
        .. "Alterac Valley | Left early: 1 | Rank Points: None | Levels: 51–60 | Largest group: 5",
        "one won, the one left early under the pointer")
    same(Stands(w, "one won"), "", "nothing cut")
end

-- The marks: what three of them are turned in for goes by his level; and the week of the Field of Honor that is about it,
-- while that can be done, with the way to its own page.
do
    local w = Open("empty", "bg:489", { items = { [20558] = 2 } })
    local function Marks() return Read.Rewards(w):match("[^\n]*marks?[^\n]*") end
    same(Marks(), "2 marks, 3 give 100 honor: 272579, 272478, 272481", "too few")
    w.game.items[20558] = 3
    Again(w)
    same(Marks(), "3 marks, 1 turn-in, 100 honor: 272579, 272478, 272481", "once")
    w.game.items[20558] = 7
    Again(w)
    same(Marks(), "7 marks, 2 turn-ins, 200 honor: 272579, 272478, 272481", "twice, one left over")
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
    w.game.level = 60
    check(Read.Rewards(w):find("Week", 1, true) == nil, "no week of it: the first is about duels")
    w.game.finished = { [96912] = true }
    Again(w)
    same(Read.Rewards(w):match("Week[^\n]+"), "Week 2, Complete 3 Warsong Gulch battles: Not accepted, 300 honor, 500 "
        .. "Rank Points", "the second, to be had")
    same(Tip(w, Line(w, "Week 2")), "Week 2 | Complete 3 Warsong Gulch battles | Honor: 300 | Rank Points: 500 | From: "
        .. "Wizzik Dustfizz, Gadgetzan | Click: all ten weeks", "from whom")
    w.game.taken = { [96913] = { 1, 3 } }
    Again(w)
    same(Read.Rewards(w):match("Week[^\n]+"), "Week 2, Complete 3 Warsong Gulch battles: 1 of 3, 300 honor, 500 Rank "
        .. "Points", "in his log")
    w.game.taken[96913] = { 3, 3, true }
    Again(w)
    same(Read.Rewards(w):match("Week[^\n]+"), "Week 2, Complete 3 Warsong Gulch battles: Turn in, 300 honor, 500 Rank "
        .. "Points", "done, to be handed in")
    same(Stands(w, "with its week"), "", "nothing cut")
    shape.Add("a battleground with its week", w)
    local many = #w.sounds
    Click(w, Line(w, "Week 2"), "the week")
    same(w.ns.DetailPage.Picked() .. " " .. #w.sounds - many, "quest 1", "its own page, with a sound")
    w.game.finished[96913], w.game.taken = true, {}
    w.ns.OpenPlace("bg:489")
    same(Read.Rewards(w):match("Week[^\n]+"), "Week 3, Kill 25 players in Warsong Gulch: Not accepted, 300 honor, 500 "
        .. "Rank Points", "and the next one")
end

-- For every class, on both sides: each battleground's rewards by standing, all within the page, each with its tooltip, and
-- whatever can be seen on him can be tried on.
do
    local pieces, all = {}, 0
    for _, side in ipairs({ "Horde", "Alliance" }) do
        for _, class in ipairs(CLASSES) do
            local w = Open("empty", FIELDS[1], { faction = side, class = class, items = { [20558] = 30, [20559] = 30, [20560] = 30,
                [274895] = 30 }, finished = { [96912] = true }, taken = { [96913] = { 1, 3 } } })
            for _, key in ipairs(FIELDS) do
                w.ns.OpenPlace(key)
                local what = ("%s, %s %s"):format(key, side, class)
                same(Stands(w, what), "", "nothing cut: " .. what)
                local many = {}
                for _, line in ipairs(Parts(w).rows) do
                    if line.shown then many[#many + 1] = #(line.its.pieces or {}) end
                end
                pieces[key] = pieces[key] or {}
                pieces[key][#pieces[key] + 1] = table.concat(many, "/")
                for _, piece in ipairs(Parts(w).pieces) do
                    if piece.shown then
                        all = all + 1
                        local tip = Tip(w, piece)
                        if #tip < 12 then check(false, "a tooltip that tells nothing: " .. what .. " " .. piece.its.id .. ": " .. tip) end
                    end
                end
            end
            check(#w.errors == 0, "nothing red: " .. side .. " " .. class .. " " .. tostring(w.errors[1]))
        end
    end
    local WANT = {
        ["bg:489"] = "2/3/2/3/0 4/1/2/3/0 2/3/2/3/0 2/3/2/3/0 2/1/2/3/0 4/2/3/3/0 2/1/2/3/0 2/1/2/3/0 4/2/3/3/0 "
            .. "2/3/2/3/0 4/1/3/3/0 2/3/2/3/0 2/3/2/3/0 2/1/2/3/0 4/2/2/3/0 2/1/2/3/0 2/1/2/3/0 4/2/3/3/0",
        ["bg:529"] = "1/1/1/2/5 1/2/2/3/5 1/1/1/2/5 1/1/1/2/5 1/1/1/3/5 1/2/2/5/5 1/1/1/3/5 1/1/1/3/5 1/2/2/5/5 "
            .. "1/1/1/2/5 1/2/2/3/5 1/1/1/2/5 1/1/1/2/5 1/1/1/3/5 1/2/2/5/5 1/1/1/3/5 1/1/1/3/5 1/2/2/5/5",
        ["bg:30"] = "3/3/2/5/1 2/5/1/6/1 2/3/2/3/1 2/3/1/3/1 1/3/1/4/1 1/5/3/8/1 1/3/1/5/1 1/3/1/4/1 1/5/2/7/1 "
            .. "3/3/2/5/1 2/5/1/6/1 2/3/1/3/1 2/3/2/3/1 1/3/1/4/1 1/5/3/8/1 1/3/1/5/1 1/3/1/4/1 1/5/3/7/1",
        ["bg:2997"] = "1/2/2/1 4/3/3/1 1/1/1/1 1/1/2/1 3/2/2/1 4/4/3/1 3/2/2/1 3/2/2/1 4/3/3/1 "
            .. "1/2/2/1 4/3/3/1 1/1/1/1 1/1/2/1 3/2/2/1 4/4/3/1 3/2/2/1 3/2/2/1 4/3/3/1" }
    for _, key in ipairs(FIELDS) do same(table.concat(pieces[key], " "), WANT[key], "how many in each line, " .. key) end
    check(all > 700, "pieces looked at: " .. all)
end

------------------------------------------------------------------ World PVP's

-- What the log had before: no deaths, and no spots on a map.
do
    local w = Open("week", "world", {})
    same(Read.Field(w), "World PVP, 14 kills\nHonor a kill 7\nMost kills in a day 14", "all there was")
    same(Read.Places(w), "Your places: Kills–deaths Honor Last there\nHillsbrad Foothills 14–0 118 Dec 17", "where")
    same(Tip(w, Parts(w).rows[1]), "Hillsbrad Foothills | Kills: 14 | Honor: 118 | Deaths counted since December 18. | "
        .. "Click: its map, with every kill and death", "that place: since when the deaths are counted")
    same(Tip(w, Parts(w).over), "World PVP | Hillsbrad Foothills: 14 kills, 118 honor", "on the page's name")
    same(Tells(w, "Honor a kill", "Most kills in a day"), "Honor a kill | What one kill gave on average.\nMost kills in "
        .. "a day | Thursday, Dec 17", "its figures")
    same(Stands(w, "World PVP"), "", "nothing cut")
    shape.Add("World PVP, a week", w)
    Click(w, Parts(w).rows[1], "the place")
    same(Read.Field(w), "Hillsbrad Foothills 14–0, Kills–deaths | map 1424, 0 dots\nHonor 118\nHonor a kill 7", "its map, with nothing on it")
    same(Tip(w, Parts(w).rows[1]):match("[^|]+$"), " Click: all places again", "and the way back")
    same(Stands(w, "a place"), "", "nothing cut")
    Click(w, Parts(w).rows[1], "the place")
    same(Read.Field(w):match("^[^\n]+"), "World PVP, 14 kills", "all of them again")
end

-- What one kill gave: whole from ten on and where it is, a tenth else, nothing for next to none.
do
    local w = Open("empty", "world", {})
    for _, its in ipairs({ { 23, 36, "0.6" }, { 118, 16, "7.4" }, { 98, 14, "7" }, { 236, 10, "24" }, { 12000, 5, "2,400" },
        { 1, 30, "nil" }, { 0, 5, "nil" }, { 5, 0, "nil" }, { 199, 20, "10" } }) do
        same(w.ns.PageTotals.PerKill(its[1], its[2]), its[3] ~= "nil" and its[3] or nil, its[1] .. " honor for " .. its[2])
    end
    same(Read.Field(w) .. "\n" .. Read.Places(w), "World PVP, No kills yet\nYour places: No kills or deaths out in the "
        .. "world yet.", "one who has never fought out there")
    same(Stands(w, "nothing"), "", "nothing cut")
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
    same(Read.Field(w), "World PVP, 4 kills\nHonor a kill 5.3\nMost kills in a day 4\nKills–deaths 4–2\nArena chests 1 "
        .. "of 12", "all of it")
    same(Read.Places(w), "Your places: Kills–deaths Honor Last there\nTanaris 3–1 16 Dec 18\nGurubashi Arena 1–0 5 Dec "
        .. "18\nStranglethorn Vale 0–1 - Dec 18\nDuels 10–3: Warrior 1–1, Mage 1–0", "each place, and the duels")
    same(Tip(w, Parts(w).rows[1]) .. "\n" .. Tip(w, Parts(w).fought) .. "\n" .. Tip(w, Parts(w).foes[1]),
        "Tanaris | Kills: 3 | Deaths: 1 | Honor: 16 | Click: its map, with every kill and death\nDuels | By the game's "
        .. "own count.\nWarrior | Duels: 1–1 | Counted since December 18.", "under the pointer")
    same(Tells(w, "Kills–deaths", "Arena chests"), "Kills–deaths | Counted since December 18.\nArena chests | Trinkets "
        .. "from the chest in the Gurubashi Arena. Twelve of them make the better one.", "since when, and what the chests are")
    same(Stands(w, "all of it"), "", "nothing cut")
    shape.Add("World PVP, played", w)
    local function Row(name)
        for _, row in ipairs(Parts(w).rows) do if row.shown and row.name.text == name then return row end end
    end
    Click(w, Row("Tanaris"), "a place")
    same(Read.Field(w), "Tanaris 3–1, Kills–deaths | map 1446, 4 dots\nHonor 16\nHonor a kill 5.3", "each kill and death on its map")
    same(Tip(w, Parts(w).chart.Parts().room), "Tanaris | Kills: 3 | Deaths: 1", "what the dots are")
    same(Stands(w, "Tanaris"), "", "nothing cut")
    shape.Add("World PVP, a place on its map", w)
    -- The dots are where it happened: green a kill, red a death.
    local function Dots()
        local at, list = Places(w), {}
        local chart = Parts(w).chart.Parts()
        local all = at.Rect(chart.room)
        for _, some in ipairs(chart.dots) do
            for _, dot in ipairs(some) do
                if dot.its.shown then
                    local its = at.Rect(dot.its)
                    list[#list + 1] = ("%s %.2f %.2f"):format(Read.Tone(dot.its) == "73e073" and "kill" or "death",
                        ((its[1] + its[3]) / 2 - all[1]) / (all[3] - all[1]), ((its[2] + its[4]) / 2 - all[2]) / (all[4] - all[2]))
                end
            end
        end
        return table.concat(list, ", ")
    end
    same(Dots(), "kill 0.30 0.20, kill 0.32 0.22, kill 0.31 0.24, death 0.33 0.21", "where each was")
    Click(w, Row("Gurubashi Arena"), "the arena")
    same(Read.Field(w), "Gurubashi Arena 1–0, Kills–deaths | map 1434, 1 dot\nHonor 5\nHonor a kill 5\nArena chests 1 "
        .. "of 12", "the arena, with its chests")
    same(Stands(w, "the arena"), "", "nothing cut")
    Click(w, Row("Stranglethorn Vale"), "one he only died in")
    same(Read.Field(w), "Stranglethorn Vale 0–1, Kills–deaths | map 1434, 1 dot", "a death alone")
    -- No pictures of maps: a click does nothing, and nothing says that it would.
    w.game.mapless = true
    Again(w)
    same(Read.Field(w):match("^[^\n]+"), "World PVP, 4 kills", "nothing on the stage any more")
    check(not Tip(w, Row("Tanaris")):find("Click", 1, true), "no way to a map there is not")
    w.click(Row("Tanaris"))
    same(Read.Field(w):match("^[^\n]+"), "World PVP, 4 kills", "and a click leads nowhere")
    w.game.mapless = nil
    -- Another page, and back: nothing is picked any more.
    Click(w, Row("Tanaris"), "a place")
    Click(w, TabOf(w, "summary"), "Summary")
    w.ns.OpenPlace("world")
    same(Read.Field(w):match("^[^\n]+"), "World PVP, 4 kills", "begun anew")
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
    same(Read.Places(w), "Your places: Kills–deaths Honor Last there\nDesolace 5–1 30 Dec 14\nHillsbrad Foothills 5–0 "
        .. "30 Dec 9\nBurning Steppes 5–2 30 Dec 4\nBadlands 4–0 24 Dec 15\nFelwood 4–2 24 Dec 10\nSearing Gorge 4–1 24 "
        .. "Dec 5\nFeralas 3–2 18 Dec 16\nAzshara 3–1 18 Dec 11\nBlasted Lands 3–0 18 Dec 6\nAshenvale 2–1 12 Dec 17\n"
        .. "Winterspring 2–0 12 Dec 12\nSwamp of Sorrows 2–2 12 Dec 7\nWestern Plaguelands 2–1 12 Dec 2\nSilithus 1–2 6 "
        .. "Dec 13\nThe Hinterlands 1–1 6 Dec 8\nEastern Plaguelands 1–0 6 Dec 3", "in order")
    local parts = Parts(w)
    check(parts.pane.line.shown and parts.pane.height > parts.pane.high, "more than fits: a bar")
    same(Stands(w, "many places"), "", "nothing cut")
    parts.pane.scroll.scripts.OnMouseWheel(parts.pane.scroll, -50)
    same(Stands(w, "many places, their end"), "", "nothing cut at the end")
    shape.Add("World PVP, many places", w)
end

------------------------------------------------------------------ the quests'

do
    local w = Open("week", "quest", {})
    same(Read.Field(w), "Week 8, Kill 25 players in the Battle Ring\nWeeks done 7 of 10 | Honor 2,100 | Rank Points 4,500 "
        .. "| Legacy Points 2 of 3", "the week he is at, and what they gave him so far")
    same(Read.Weeks(w), "1 Win 10 duels: 300 500 done\n2 Complete 3 Warsong Gulch battles: 300 500 done\n3 Kill 25 "
        .. "players in Warsong Gulch: 300 500 done\n4 Complete 3 Arathi Basin battles: 300 750 done\n5 Kill 25 players in "
        .. "Arathi Basin: 300 750 done\n6 Complete 3 Darkspear Islands battles: 300 750 done\n7 Kill 25 players in "
        .. "Darkspear Islands: 300 750 done\n8 Kill 25 players in the Battle Ring: 300 1,000 Opens Dec 22*\n9 Kill 200 "
        .. "players in Alterac Valley: - - Opens Dec 29\n10 Win in each battleground: - - Opens Jan 5\nMarks: 0 "
        .. "(100 honor), 0 (100 honor), 0 (75 honor), 0 (100 honor), 3 of each (500 honor)", "all ten, the marks, and those there are once")
    same(Stands(w, "the quests"), "", "nothing cut")
    shape.Add("the quests, a week", w)
    local tips = {}
    for i, n in ipairs({ 1, 4, 8, 9, 10 }) do tips[i] = Tip(w, Parts(w).weeks[n]) end
    same(table.concat(tips, "\n"), "Week 1 | Win 10 duels | Honor: 300 | Rank Points: 500\nWeek 4 | Complete 3 Arathi "
        .. "Basin battles | Honor: 300 | Rank Points: 750 | Legacy Point: 1\nWeek 8 | Kill 25 players in the Battle Ring | "
        .. "Honor: 300 | Rank Points: 1,000\nWeek 9 | Kill 200 players in Alterac Valley | What it asks comes from the "
        .. "game's own files and may still change; what it gives isn't known yet.\nWeek 10 | Win in each battleground | "
        .. "Legacy Point: 1 | What it asks comes from the game's own files and may still change; what it gives isn't known "
        .. "yet.", "weeks under the pointer")
    same(Tells(w, "Honor", "Rank Points", "Weeks done", "Legacy Points"), "Honor | By what each week gives.\n"
        .. "Rank Points | They raise your rank.\nWeeks done | By what each week gives.\nLegacy Points | Weeks 4, 7 and 10 "
        .. "give one each.", "the figures under the pointer")
    -- A click puts one on the stage.
    local many = #w.sounds
    Click(w, Parts(w).weeks[4], "the fourth")
    same(#w.sounds .. " " .. Read.Field(w), many + 1 .. " Week 4, Complete 3 Arathi Basin battles\nWeeks done 7 of 10 | Honor "
        .. "2,100 | Rank Points 4,500 | Legacy Points 2 of 3", "that one, done")
    same(Stands(w, "one that is done"), "", "nothing cut")
    Click(w, Parts(w).weeks[9], "the ninth")
    same(Read.Field(w), "Week 9, Kill 200 players in Alterac Valley\nWeeks done 7 of 10 | Honor "
        .. "2,100 | Rank Points 4,500 | Legacy Points 2 of 3", "one of which nobody knows yet what it gives")
    same(Stands(w, "one still to come"), "", "nothing cut")
    Click(w, TabOf(w, "summary"), "Summary")
    w.ns.OpenPlace("quest")
    same(Read.Field(w):match("^[^\n]+"), "Week 8, Kill 25 players in the Battle Ring", "begun anew at the one he is at")
end

-- From the first week on: to be had, in his log, to be handed in, done; the next ones after that.
do
    local w = Open("empty", "quest", {})
    local function First(n)
        local list = {}
        for line in Read.Weeks(w):gmatch("[^\n]+") do if #list < n then list[#list + 1] = line end end
        return table.concat(list, "\n")
    end
    same(First(10), "1 Win 10 duels: 300 500 Not accepted*\n2 Complete 3 Warsong Gulch battles: 300 500 After week 1\n3 "
        .. "Kill 25 players in Warsong Gulch: 300 500 After week 2\n4 Complete 3 Arathi Basin battles: 300 750 After week "
        .. "3\n5 Kill 25 players in Arathi Basin: 300 750 After week 4\n6 Complete 3 Darkspear Islands battles: 300 750 "
        .. "After week 5\n7 Kill 25 players in Darkspear Islands: 300 750 After week 6\n8 Kill 25 players in the Battle "
        .. "Ring: 300 1,000 Opens Dec 22\n9 Kill 200 players in Alterac Valley: - - Opens Dec 29\n10 Win in each "
        .. "battleground: - - Opens Jan 5", "nothing done yet")
    same(Read.Field(w), "Week 1, Win 10 duels, Wizzik Dustfizz, Gadgetzan", "the first on the stage, and who gives it")
    same(Tip(w, Parts(w).weeks[1]), "Week 1 | Win 10 duels | Honor: 300 | Rank Points: 500 | From: Wizzik Dustfizz, "
        .. "Gadgetzan", "from whom")
    w.game.taken = { [96912] = { 4, 10 } }
    w.fire("QUEST_LOG_UPDATE")
    w.pass(2)
    same(First(2) .. "\n" .. Read.Field(w), "1 Win 10 duels: 300 500 4 of 10*\n2 Complete 3 Warsong Gulch battles: 300 "
        .. "500 After week 1\nWeek 1, Win 10 duels, 4 of 10, 40%", "in his log")
    w.game.taken[96912] = { 10, 10, true }
    w.fire("QUEST_LOG_UPDATE")
    w.pass(2)
    same(First(2) .. "\n" .. Read.Field(w), "1 Win 10 duels: 300 500 Turn in*\n2 Complete 3 Warsong Gulch battles: 300 "
        .. "500 After week 1\nWeek 1, Win 10 duels, Turn in, 100%", "to be handed in")
    w.game.taken = {}
    w.handIn(96912)
    w.honor(300)
    w.pass(5)
    same(First(2) .. "\n" .. Read.Field(w), "1 Win 10 duels: 300 500 done\n2 Complete 3 Warsong Gulch battles: 300 500 "
        .. "Not accepted*\nWeek 2, Complete 3 Warsong Gulch battles, Wizzik Dustfizz, Gadgetzan\nWeeks done 1 of 10 | Honor "
        .. "300 | Rank Points 500", "done, and the next one to be had")
    same(Stands(w, "the second"), "", "nothing cut")
    -- One below the level the weeks ask for.
    w.game.level = 45
    Again(w)
    check(Tip(w, Parts(w).weeks[2]):find(w.ns.W.WEEK_LEVEL, 1, true) ~= nil, "what level they ask for: " .. Tip(w, Parts(w).weeks[2]))
end

-- Handed in one after the other while the game says of none that it is done, as it may for a moment: the log has them.
do
    local w = Open("empty", "quest")
    w.env.C_QuestLog.IsQuestFlaggedCompleted = function() return false end
    for week = 1, 4 do
        w.handIn(96911 + week)
        w.honor(300)
        w.pass(5)
        same(Read.Field(w):match("Weeks done [^|]+"), ("Weeks done %d of 10 "):format(week), "by the log alone")
    end
end

-- Every one of them done; and the weeks of later: the ninth and the tenth open on their days.
do
    local all = {}
    for id = 96912, 96921 do all[id] = true end
    local w = Open("empty", "quest", { finished = all })
    same(Read.Field(w), "Week 10, Win in each battleground\nWeeks done 10 of 10 | Honor 2,400 | Rank Points 5,500 | Legacy "
        .. "Points 3 of 3", "all ten done")
    same(Read.Weeks(w):match("\n(10 [^\n]+)"), "10 Win in each battleground: - - done*", "the last")
    same(Stands(w, "all ten done"), "", "nothing cut")
    shape.Add("the quests, all done", w)
    w = Open("empty", "quest", { finished = all, level = 60 }, function(its)
        for id = 96919, 96921 do its.game.finished[id] = nil end
        its.server = its.server + 11 * DAY
    end)
    local list = {}
    for n = 8, 10 do list[#list + 1] = Read.Weeks(w):match("\n(" .. n .. " [^\n]+)") end
    same(table.concat(list, "\n"), "8 Kill 25 players in the Battle Ring: 300 1,000 done\n9 Kill 200 players in Alterac "
        .. "Valley: - - Not accepted*\n10 Win in each battleground: - - Opens Jan 5", "eleven days on")
end

-- The marks: so many of each, and what they can be turned in for now; three of each of the four are one thing more.
do
    local w = Open("empty", "quest", { items = { [20558] = 30, [20559] = 26, [20560] = 2, [274895] = 4 } })
    same(Read.Weeks(w):match("Marks[^\n]+"), "Marks: 30 1,000 honor, 26 800 honor, 2 (75 honor), "
        .. "4 100 honor, 3 of each (500 honor)", "too few of Alterac's")
    local tips = {}
    for i, cell in ipairs(Parts(w).cells) do tips[i] = Tip(w, cell) end
    same(table.concat(tips, "\n"), "Warsong Gulch marks | 30 in your bags and the bank. | Turn-ins now: 10 | Honor: "
        .. "1,000 | 3 of them can be turned in for 100 honor.\nArathi Basin marks | 26 in your bags and the bank. | "
        .. "Turn-ins now: 8 | Honor: 800 | 3 of them can be turned in for 100 honor.\nAlterac Valley marks | 2 in your "
        .. "bags and the bank. | Turn-ins now: 0 | Honor: 0 | 3 of them can be turned in for 75 honor.\nDarkspear Islands "
        .. "marks | 4 in your bags and the bank. | Turn-ins now: 1 | Honor: 100 | 3 of them can be turned in for 100 "
        .. "honor.\n3 of each | Turn-ins now: 0 | Honor: 0 | 3 marks of each battleground can be turned in together for "
        .. "500 honor.", "under the pointer")
    w.game.items[20560] = 7
    Again(w)
    same(Read.Weeks(w):match("Marks[^\n]+"), "Marks: 30 1,000 honor, 26 800 honor, 7 150 honor, 4 "
        .. "100 honor, 3 of each 500 honor", "three of each at last")
    w.game.level = 50
    Again(w)
    same(Read.Weeks(w):match("Marks[^\n]+"), "Marks: 30 500 honor, 26 400 honor, 7 (nothing), 4 "
        .. "50 honor, 3 of each (500 honor)", "one of level 50, whom Alterac Valley does not take")
    same(Stands(w, "his marks"), "", "nothing cut")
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
    local function Once() return Read.Weeks(w):match("One%-time quests[^\n]+") end
    same(Once(), "One-time quests: The Battle for Arathi Basin!, Take Four Bases, In Defense of Frostwolf, Proving "
        .. "Grounds, The Graveyards of Alterac, Towers and Bunkers, Capture a Mine, The Battle of Alterac, Win in the "
        .. "Darkspear Islands, Bases of the Islands, Flags of the Islands, Arena Master, Arena Grandmaster", "all thirteen, in three columns")
    same(Stands(w, "all one-time quests"), "", "nothing cut")
    shape.Add("the quests, every one-time quest", w)
    w.game.taken = { [7101] = { 1, 4 }, [98916] = { 5, 5, true } }
    w.game.finished[8120], w.game.finished[7082], w.game.finished[7142] = true, true, true
    Again(w)
    same(Once(), "One-time quests: Towers and Bunkers (In your log), Bases of the Islands (Turn in), Take Four Bases, "
        .. "In Defense of Frostwolf, Proving Grounds, Capture a Mine, Win in the Darkspear Islands, Flags of the Islands, "
        .. "Arena Master, Arena Grandmaster", "two in his log, three done")
    local tips = {}
    for _, one in ipairs(Parts(w).names) do if one.shown then tips[#tips + 1] = Tip(w, one) end end
    same(table.concat(tips, "\n"), "Towers and Bunkers | For: Alterac Valley | In your log\nBases of the Islands | For: "
        .. "Darkspear Islands | Honor: 100 | Turn in\nTake Four Bases | For: Arathi Basin\nIn Defense of Frostwolf | For: "
        .. "Alterac Valley\nProving Grounds | For: Alterac Valley\nCapture a Mine | For: Alterac Valley\nWin in the "
        .. "Darkspear Islands | For: Darkspear Islands | Honor: 100\nFlags of the Islands | For: Darkspear Islands | "
        .. "Honor: 100\nArena Master | For: World PVP\nArena Grandmaster | For: World PVP", "under the pointer")
    w.game.level = 45
    Again(w)
    same(Once(), "One-time quests: Arena Master, Arena Grandmaster", "one of level 45, with two whose names the game has yet to tell")
    for id in pairs(ALL) do w.game.finished[id] = true end
    w.game.level, w.game.taken = 60, {}
    Again(w)
    same(Once(), "One-time quests: None left for your level.", "every one done")
    same(Stands(w, "no one-time quests"), "", "nothing cut")
    -- Not one of their names told yet.
    w = Open("empty", "quest", {})
    same(tostring(Once()), "nil", "no heading over nothing")
    w.game.quests, w.game.here = quests, here
    w.fire("QUEST_DATA_LOAD_RESULT", 8120, true)
    w.pass(2)
    check(Once() ~= nil, "and there once the game has told them")
end

------------------------------------------------------------------ all of them

-- In every log, for both sides, in another language and in the minimal view: nothing wrong in how any of the six pages stands,
-- nor with any place or week picked on it.
for _, scene in ipairs({ "day", "week", "turnins", "long", "odds", "veteran" }) do
    for _, how in ipairs({ "Horde", "Alliance", "another language", "minimal" }) do
        local w = Open(scene, "world", { faction = how == "Alliance" and how or "Horde", tongue = how == "another language" and "deDE" or nil,
            call = 2, reputation = { [889] = { 2950, 5, 0, 6000 }, [890] = { 20999, 7, 0, 21000 } }, items = { [20558] = 1234 } },
            function(w) if how == "minimal" then w.env.KinetixPVPForeverDB.minimal = true end end)
        local function Uncut(what)
            for name in (Stands(w, what) .. ", "):gmatch("(.-), ") do
                check(name == "" or scene == "long" and #name > 30, "cut short: " .. name .. ", " .. what)
            end
        end
        for _, key in ipairs({ "world", "quest", "bg:489", "bg:529", "bg:30", "bg:2997" }) do
            local what = ("%s, %s, %s"):format(scene, how, key)
            w.ns.OpenPlace(key)
            C.Come(w)
            Uncut(what)
            for i, row in ipairs(key == "world" and Parts(w).rows or key == "quest" and Parts(w).weeks or {}) do
                if row:IsVisible() then
                    w.click(row)
                    Uncut(what .. ", row " .. i)
                end
            end
        end
        for _, field in ipairs((w.ns.PageTotals.Summary())) do
            if w.ns.DetailPage.Has(field) then
                w.ns.OpenPlace(field.key)
                Uncut(("%s, %s, %s"):format(scene, how, field.name))
            end
        end
    end
end
-- In the minimal view the figures are lines, and nobody stands there.
do
    local w = Open("week", "bg:489", { reputation = { [889] = { 2950, 5, 0, 6000 } } }, function(w) w.env.KinetixPVPForeverDB.minimal = true end)
    for _, key in ipairs({ "bg:489", "world", "quest" }) do
        w.ns.OpenPlace(key)
        C.Come(w)
        same(tostring(w.ns.Stage.Shown and w.ns.Stage.Shown()), "nil", "nobody asked for")
        shape.Add("the minimal view, " .. key, w)
    end
end

-- A battleground the game has brought since, which this addon knows nothing of: it has a row on the Summary, but no page of
-- its own; nothing on any page goes wrong by it, and the challenges count its games.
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
    for _, side in ipairs({ "pvp", "pve" }) do
        ns.Tabs.Turned(side)
        for _, key in ipairs({ "summary", "history", "ranks", "attune", "career", "challenges", "people", "groups", "gear", "macros", "settings" }) do
            ns.Page(key)
            C.Come(w)
            Every("a new battleground, " .. side .. " " .. key)
        end
    end
    ns.Tabs.Turned("pvp")
    ns.Page("summary")
    C.Come(w)
    local row
    for _, one in ipairs(ns.SummaryPvp.Parts().rows) do if one.shown and one.its.key == "bg:2106" then row = one end end
    Click(w, row, "the new battleground")
    C.Come(w)
    same(ns.Tabs.Picked() .. " " .. tostring(ns.DetailPage.Picked()), "summary nil", "no page of its own")
    -- Its games alone in the History, as from anywhere else.
    ns.HistoryPvp.Only("bg:2106")
    ns.Page("history")
    C.Come(w)
    Every("its games")
    same(ns.Challenges.Figure("won") .. " " .. ns.Challenges.Figure("whole"), "1 0", "a win; how many fill a group there is not known")
    C.Fine(net, "a new battleground")
end

shape.Compare(same, "tests/fields_shape.txt", arg[2] == "write")
C.Done()
