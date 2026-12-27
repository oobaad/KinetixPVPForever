-- KinetixPVPForever's challenges: what counts for each of them, when a step is reached and who is told of that (Challenges.lua,
-- News.lua, Wins.lua, WorldFightCards.lua), how far everyone else is, and when that is told and asked for; and the page that has
-- all of it, the challenges and the Milestones (ChallengesPage.lua). One made-up game, or several, each a player with the addon
-- (company.lua). Every name in it is made up.
-- usage (from the project's folder): lua tests/feats_test.lua KinetixPVPForever [stop|-] [random plays: 12]
--   [other ones: 1, 2, ...]
local C = dofile("tests/company.lua")("pvp feats")
local World, Places, Read, Plain, check, same = C.World, C.Places, C.Read, C.Plain, C.check, C.same
local Pass, Come, Tip, Fine, Guild, Played = C.Pass, C.Come, C.Tip, C.Fine, C.Guild, C.Played
local Seen = Read.Seen

local DAY, HOUR = 86400, 3600
local WARSONG, ARATHI, ALTERAC, DARKSPEAR = 489, 529, 30, 2997

------------------------------------------------------------------ what the tests do and look at

local function Open(w)
    w.ns.Page("challenges")
    Come(w)
end
-- All of the list, a line each: its name, a mark for each step, "+" once it is reached, and how far he is: "Rank ++--- 8"; "!"
-- behind a figure that is orange.
local function List(w)
    local lines, style = {}, w.ns.Style
    Seen.Each(w, function(row, at)
        local marks, figure = {}, ""
        for _, p in ipairs(at.pieces) do
            local rect = p.r.parent == row.frame and p.seen and at.Rect(p.r)
            if rect and p.kind == 1 and math.abs(rect[3] - rect[1] - 13) < 0.1 then
                marks[#marks + 1] = { rect[1], p.r.color[1] == style.STEP[1] and "+" or p.r.color[1] == style.UNREACHED[1] and "-" or "?" }
            elseif rect and p.kind == 2 and p.r.color[1] == style.LEGENDARY[1] and p.r.color[2] == style.LEGENDARY[2] then
                figure = "!"
            end
        end
        table.sort(marks, function(a, b) return a[1] < b[1] end)
        for i, mark in ipairs(marks) do marks[i] = mark[2] end
        local name, rest = row.words:match("^(.-) | (.*)$")
        lines[#lines + 1] = (name or row.words) .. " " .. table.concat(marks) .. (rest and " " .. rest or "") .. figure
    end)
    return Plain(table.concat(lines, "\n"))
end
-- What stands at the left; of the steps there, "+" before one that is golden, "!" behind an orange one.
local function Stage(w)
    Come(w)
    local at, style = Seen(w), w.ns.Style
    local function Is(r, color) return r.color[1] == color[1] and r.color[2] == color[2] and r.color[3] == color[3] end
    local words = at.Left():gsub("\n([%d,k]+ |[%d,k |]+)", function(steps)
        return "\n" .. steps:gsub("[%d,k]+", function(step)
            local r
            for _, p in ipairs(at.pieces) do
                if p.kind == 2 and p.r.text == step and at.Rect(p.r)[1] < 489 and p.r.points[1][1] == "CENTER" then r = p.r end
            end
            if not r then return step end
            return (Is(r, style.GOLD) or Is(r, style.LEGENDARY)) and "+" .. step .. (Is(r, style.LEGENDARY) and "!" or "")
                or step .. (Is(r, style.UNREACHED_LEGENDARY) and "!" or "")
        end)
    end)
    return Plain(words)
end
-- The line of one of them in the list in view, by what it is called there: what stands behind the name.
local function Line(w, name)
    for line in List(w):gmatch("[^\n]+") do
        local rest = line:sub(1, #name) == name and line:sub(#name + 1):match("^ ([%+%-].*)$")
        if rest then return rest end
    end
    return "no such line"
end
-- How far he is with it, by its key.
local function Figure(w, key) return w.ns.Challenges.Figure(key) end
-- All there are, of either list of the half in view.
local function Every(w)
    local list = {}
    for _, quiet in ipairs({ false, true }) do
        for _, its in ipairs(w.ns.Challenges.All(quiet)) do list[#list + 1] = its end
    end
    return list
end
-- One of the two lists, by a click on its word: 1 the challenges, 2 the Milestones.
local function Part(w, n)
    Seen(w).Click(n == 1 and "Challenges" or "Milestones", n == 1 and 2 or 1)
    Come(w)
end
-- One of them told of at the left, as a click elsewhere does; its row.
local function Pick(w, key)
    w.ns.OpenChallenge(key)
    w.ns.Redraw()
    Come(w)
    return Seen(w).Row(w.ns.Challenges.Name(w.ns.Challenges.Get(key)))
end
-- Which one that is, by its key, and in which of the lists.
local function Shown(w)
    local here = w.ns.Menu.At().here
    return Read.Where(w) .. " " .. here.list .. " " .. tostring(here.pick)
end
local function Stands(w, what)
    Come(w)
    local at = Places(w)
    same(table.concat(at.wrong, "; ") .. table.concat(at.cut, "; "), "", "nothing out of place or cut: " .. what)
end
-- The game hands its statistics out as words.
local function Stats(list)
    for id, figure in pairs(list) do list[id] = tostring(figure) end
    return list
end
local function Alone(game)
    game = game or {}
    Stats(game.stats or {})
    game.level, game.total, game.class = game.level or 60, game.total or 11210, game.class or "WARRIOR"
    local w = World(C.addonDir, { game = game }).load().ready()
    w.pass(5)
    return w
end
-- A day's entry out in the world: so many kills there.
local function Out(w, key, kills, ago)
    w.ns.char.log[#w.ns.char.log + 1] = { key = key, at = math.floor(w.server) - (ago or HOUR), day = 20000, kills = kills }
end
local function Dueled(w, result, class, ago)
    w.ns.char.duels[#w.ns.char.duels + 1] = { at = math.floor(w.server) - (ago or HOUR), day = 20000, result = result,
        key = "zone:1446", class = class }
end
-- What the made-up game's statistics have from now on, by their numbers, and he is told.
local function Counts(w, list)
    for id, figure in pairs(list) do w.game.stats[id] = tostring(figure) end
    w.fire("CRITERIA_UPDATE")
end
-- What goes out from there on that is about a challenge: "GUILD T, WHISPER Zulgar T, GUILD E1;c;12;3".
local function Told(w, from)
    local list = {}
    for i = from, #w.sent do
        local its = w.sent[i]
        local kind = its.text:sub(1, 1)
        if kind == "T" or kind == "E" then
            list[#list + 1] = its.how .. (its.to and " " .. Plain(tostring(its.to)) or "") .. " " .. (kind == "E" and its.text
                or its.text:sub(1, 4))
        end
    end
    return table.concat(list, ", ")
end
local function Card(w) return Plain(Read.Alert(w)) end

------------------------------------------------------------------ the page of one who begins

do
    local w = Alone()
    Open(w)
    same(List(w), "Win streak -----\nGuild win streak -----\nKilling blows in a game -----\nBlows without dying -----\nTop of the "
        .. "scoreboard -----\nAll three flags -----\nWorld kill streak -----\nGurubashi chests -----\nDuel streak -----\nFull group wins "
        .. "-----\nRank ++--- 8\nExalted ----", "the challenges; nobody else to look at")
    same(Stage(w), "Win streak\nBattlegrounds won in a row.\n5 | 10 | 15 | 25! | 50!",
        "the first of them at the left, with the steps that are Legendary")
    Stands(w, "one who begins")
    same(Tip(w, Seen(w).Row("Win streak")), "Win streak | Battlegrounds won in a row. | Next step: 5 | To go: 5 | "
        .. "Counted since December 17.", "under the pointer: the log alone counts it, so since when")
    same(Tip(w, Pick(w, "clean")), "Blows without dying | Killing blows in one battleground without dying once. | The most of any "
        .. "battleground you played to its end. | Next step: 5 | To go: 5 | Counted since December 17.", "and what the rule is")
    same((Seen(w).Tip("Blows without dying", 2):gsub(" / ", " | "):gsub(" = ", ": ")), Tip(w, Pick(w, "clean")), "the same at its name at the left")
    Pick(w, "run")
    same(Seen(w).Tip("5") .. " # " .. Seen(w).Tip("25"), "5 wins in a row / To go = 5 # 25 wins in a row / To go = 25 / Legendary / The "
        .. "hardest steps. Everyone in your guild, communities and friends list who runs KinetixPVPForever hears when you reach one, and "
        .. "your guild chat does too.", "two of its steps, the one of them Legendary, and what that is")
    -- The Milestones, by the other word.
    Part(w, 2)
    same(List(w), "Battlegrounds won -----\nWarsong Gulch -----\nArathi Basin -----\nAlterac Valley -----\nDarkspear Islands -----\nFlags "
        .. "captured -----\nBases and towers taken -----\nDefended -----\nKilling blows -----\nHonorable kills ----- 812\nWins without dying "
        .. "-----\nWorld kills -----\nZones with a kill -----\nGurubashi Arena kills -----\nCalls answered -----\nDuels won -----\nClasses "
        .. "beaten ----\nPlayers won with -----\nGuild wins -----\nField of Honor ----", "the Milestones, a line each")
    same(Stage(w), "Battlegrounds won\nAll of them together.\n25 | 100 | 250 | 500 | 1,000", "the first of those; nothing in it is Legendary")
    Stands(w, "the Milestones of one who begins")
    same(Seen(w).Tip("Challenges", 2) .. " # " .. Seen(w).Tip("Milestones"), "Challenges / The hard ones. From a certain step on they are "
        .. "Legendary. # Milestones / Everything that adds up as you play, step by step.", "what the two words are")
    same(Tip(w, Pick(w, "kills")), "Honorable kills | Every one you ever had. | Next step: 1,000 | To go: 188", "the game counts that itself")
    same(Tip(w, Pick(w, "bg:30")):match("^[^|]+| [^|]+"), "Alterac Valley | Games won in Alterac Valley. ", "one of a battleground")
    -- Every one of them picked; its row in view.
    for _, its in ipairs(Every(w)) do
        local row = Pick(w, its.feat.key)
        check(row.its.lit == true, its.feat.key .. ": in view and lit")
        check(w.ns.Challenges.Icon(its.feat) ~= nil, its.feat.key .. ": it has a picture")
        Stands(w, its.feat.key)
    end
    same(#Every(w), 32, "twelve challenges and twenty Milestones")
    -- A click on a row; the other list from its first one again.
    Part(w, 1)
    Seen(w).Click("Rank")
    Come(w)
    same(Shown(w), "pvp challenges hard rank", "a click: it is told of at the left")
    Part(w, 2)
    Part(w, 1)
    same(Shown(w) .. " " .. Stage(w):match("^[^\n]+"), "pvp challenges hard nil Win streak", "from one list to the other and back: the first of it")
    -- The window closed and opened: the challenges again, from the top.
    Part(w, 2)
    w.ns.Toggle()
    w.ns.Toggle()
    Open(w)
    same(Shown(w), "pvp challenges hard nil", "opened again")
    same(#w.errors + #w.blocked, 0, "nothing red, nothing forbidden")
end

------------------------------------------------------------------ what counts

do
    -- By the game's own counts, where it keeps one.
    local w = Alone({ stats = { [840] = "1,312", [105] = 40, [52] = 90, [51] = 400, [55] = 700, [49] = 9, [53] = 30, [64176] = 25, [64179] = 26,
        [395] = 20, [64352] = 6, [64348] = 400, [64350] = 70, [394] = 31, [586] = 11, [64349] = 40, [64351] = 9, [393] = 2, [1487] = "2,600",
        [588] = "4,813", [381] = 260, [319] = 57, [320] = 40 } })
    Open(w)
    local function Of(list)
        local words = {}
        for i, key in ipairs(list) do words[i] = key .. " " .. Figure(w, key) end
        return table.concat(words, ", ")
    end
    same(Of({ "won", "bg:489", "bg:529", "bg:30", "bg:2997", "flags", "bases", "held", "blows", "kills", "world", "duels" }),
        "won 1312, bg:489 40, bg:529 400, bg:30 9, bg:2997 25, flags 26, bases 501, held 62, blows 2600, kills 4813, world 260, duels 57",
        "what the game counts; flags and bases of several battlegrounds together")
    Part(w, 2)
    same(Line(w, "Battlegrounds won"), "+++++ 1,312", "every step reached: all there is")
    same(Tip(w, Pick(w, "won")), "Battlegrounds won | All of them together. | Every step reached", "said so")
    same(Line(w, "Bases and towers taken"), "++++- 501", "all but one of them")
    same(Stage(w), "Battlegrounds won\nAll of them together.\n+25 | +100 | +250 | +500 | +1,000", "all of them golden")
    Stands(w, "every step reached")
    same(Seen(w).Tip("250"), "250 battlegrounds won / Reached before the log began", "a step under the pointer: reached before anybody looked")
    -- The log has more than the game tells of: that counts.
    for _ = 1, 45 do Played(w, 30 * HOUR, WARSONG, "won", "", nil) end
    Out(w, "zone:1446", 300)
    w.ns.Changed()
    w.pass(2)
    same(Of({ "bg:489", "world", "won" }), "bg:489 45, world 300, won 1312", "whichever is more")

    -- What the log alone knows. Games won in a row and with the guild; no loss, no draw, no leaving between them.
    w = Alone()
    local function Game(ago, field, result, more)
        Played(w, ago, field, result, more and more.names or "")
        local entry = w.ns.char.log[#w.ns.char.log]
        for key, value in pairs(more or {}) do if key ~= "names" then entry[key] = value end end
    end
    -- With what stands on the scoreboard: the flags one captured (42), and by what he was first.
    local function Flags(n) return { { 42, n }, { 44, 9 } } end
    Game(95 * HOUR, WARSONG, "left", { blows = 40, deaths = 0, stats = Flags(2) })
    Game(90 * HOUR, WARSONG, "won", { blows = 12, deaths = 0, stats = Flags(3), place = { damage = 1, healing = 9, of = 10 } })
    Game(80 * HOUR, WARSONG, "won", { blows = 3, deaths = 2, stats = Flags(2), place = { damage = 2, healing = 1, of = 10 }, group = 10 })
    Game(70 * HOUR, ARATHI, "won", { deaths = 0, names = "Velka Skarn", guild = true, stats = { { 122, 7 } }, place = { damage = 2, healing = 3 } })
    Game(60 * HOUR, ARATHI, "lost", { blows = 17, deaths = 0, place = { damage = 1 }, group = 15 })
    Game(50 * HOUR, ALTERAC, "won", { names = "Velka Drozz", guild = true, group = 5 })
    Game(40 * HOUR, DARKSPEAR, "left", { names = "Hexla" })
    Game(30 * HOUR, DARKSPEAR, "won", { names = "Hexla", deaths = 1, group = 10 })
    Game(20 * HOUR, DARKSPEAR, "lost", { names = "Moktar", blows = 19, deaths = 1 })
    -- Kills outside: three zones, the same one on two days, a dungeon and the arena, which are no zones.
    Out(w, "zone:1446", 4, 95 * HOUR)
    Out(w, "zone:1446", 2, 45 * HOUR)
    Out(w, "zone:1452", 1)
    Out(w, "zone:1434", 9)
    Out(w, "zone:1424", nil)
    Out(w, "arena", 7)
    Out(w, "inst:230", 1)
    -- Duels: result, class, against his own level or a higher one (even), the same one again that day (again), against a lower
    -- one (low): these count for nothing.
    for _, its in ipairs({ { "won", "MAGE", true }, { "won", "MAGE", true, true }, { "won", "ROGUE" }, { "won", "ROGUE", true }, { "won", "MAGE",
        true }, { "won", "HUNTER", nil, nil, true }, { "won", "MAGE", nil, nil, true },
        { "lost", "PRIEST", true }, { "won" }, { "won", "PRIEST", true } }) do
        Dueled(w, its[1], its[2])
        local duel = w.ns.char.duels[#w.ns.char.duels]
        duel.even, duel.again, duel.low = its[3], its[4], its[5]
    end
    local wild = w.ns.char.wild
    wild.helped, wild.chests, wild.longest, wild.spree = 6, 2, 31, 4
    w.ns.Changed()
    w.pass(2)
    Open(w)
    same(Of({ "run", "ours", "won", "bg:489", "bg:529", "bg:30", "bg:2997", "alive", "world", "zones", "arena", "chests", "helped", "duels",
        "classes", "mates", "guild" }), "run 3, ours 2, won 5, bg:489 2, bg:529 1, bg:30 1, bg:2997 1, alive 2, world 24, "
        .. "zones 3, arena 7, chests 2, helped 6, duels 7, classes 3, mates 4, guild 2", "all of it by the log")
    same(Of({ "best", "clean", "most", "three", "whole", "spree", "streak" }), "best 40, clean 17, most 2, three 1, whole 2, spree 31, streak 3",
        "the most blows in any game, and in one he played to its end without dying; first in damage or healing and won; all three flags; "
        .. "won with ten in Warsong and five in Alterac, not ten of fifteen; in a row outside; duels but for a lower one and the same one twice")
    -- Of a streak how long it is right now, where that is less.
    Pick(w, "run")
    same(Stage(w), "Win streak | 0 right now\nBattlegrounds won in a row.\n5 | 10 | 15 | 25! | 50!", "none right now")
    Pick(w, "ours")
    same(Stage(w):match("^[^\n]+"), "Guild win streak", "it goes on: nothing more to say")
    Pick(w, "streak")
    same(Stage(w):match("^[^\n]+"), "Duel streak | 1 right now", "less right now")
    Pick(w, "spree")
    same(Stage(w), "World kill streak | 4 right now\nKilling blows without a player killing you.\n+5 | +10 | +25 | 50! | 100!",
        "of those outside too")
    same(Seen(w).Tip("10"), "10 world kills in a row / Reached Thursday, December 17", "reached a moment ago")
    Stands(w, "a streak right now")

    -- The season's: weeks done, the highest rank, those he is Exalted with.
    local REP = { [889] = { 42100, 8, 42000, 42999 }, [510] = { 22000, 7, 21000, 42000 }, [729] = { 42500, 8, 42000, 42999 },
        [2798] = { 100, 4, 0, 3000 } }
    w = Alone({ total = 21800, reputation = REP, finished = { [96912] = true, [96913] = true, [96914] = true } })
    same(Of({ "weeks", "rank", "exalted" }), "weeks 3, rank 13, exalted 2", "weeks, rank, Exalted")
    Open(w)
    same(Line(w, "Rank") .. " / " .. Line(w, "Exalted"), "++++- 13 / ++-- 2", "in the list")
    Part(w, 2)
    same(Line(w, "Field of Honor"), "+--- 3", "the weeks are a Milestone")
    Pick(w, "rank")
    same(Seen(w).Tip("14"), "14 High Warlord / To go = 1 / Legendary / The hardest steps. Everyone in your guild, communities and friends "
        .. "list who runs KinetixPVPForever hears when you reach one, and your guild chat does too.", "a rank by its name")
    -- A lower rank in the next season takes nothing away.
    w.ns.char.told.ranks["1"] = 14
    w.ns.Changed()
    w.pass(2)
    same(Figure(w, "rank"), 14, "the highest of any season")
    w.ns.Redraw()
    Come(w)
    same(Line(w, "Rank") .. " / " .. Stage(w), "+++++ 14! / Rank\nThe highest you reached.\n+3 | +7 | +10 | +13 | +14!",
        "a Legendary one: its figure in orange")
    same(Seen(w).Tip("Challenges", 2), "Challenges / The hard ones. From a certain step on they are Legendary. / 14 High Warlord",
        "and named under the pointer at the word over the list")
    Stands(w, "a Legendary one")
    same(#w.errors + #w.blocked, 0, "nothing red, nothing forbidden")
end

------------------------------------------------------------------ steps reached

do
    local net, odoba, grim, zul, mortis = Guild()
    same(Card(odoba) .. Card(grim), "nonenone", "what there was before is no news")
    same(odoba.ns.char.feats.rank.step .. " " .. tostring(odoba.ns.char.feats.rank[1]) .. " " .. odoba.ns.char.feats.kills.step, "2 nil 0",
        "how many steps he had, not when")
    -- What goes out about challenges as something happens, and what stands in the guild's chat then.
    local function Reach(what, seconds)
        local from, said = #odoba.sent + 1, #odoba.told
        if type(what) == "table" then Counts(odoba, what) else what() end
        Pass(net, seconds or 4)
        local lines = {}
        for i = said + 1, #odoba.told do lines[#lines + 1] = odoba.told[i][1] end
        return Told(odoba, from) .. (lines[1] and " / " .. table.concat(lines, " / ") or "")
    end
    -- A lost game with so many blows in it; without a death.
    local function Lost(blows, deaths)
        return function()
            Played(odoba, 60, WARSONG, "lost", "")
            local entry = odoba.ns.char.log[#odoba.ns.char.log]
            entry.blows, entry.deaths = blows, deaths
            odoba.ns.Changed()
        end
    end
    -- A Milestone: no word of its steps, his new figures for the others; at its last one a card for himself alone.
    same(Reach({ [588] = 1004 }) .. " # " .. Card(odoba), "GUILD T1;0 # none", "a step of a Milestone: the figures alone, no card")
    same(odoba.ns.char.feats.kills.step .. " " .. tostring(math.abs(odoba.ns.char.feats.kills[1] - odoba.server) < 10), "1 true",
        "it is known, and when")
    same(Reach({ [588] = 10001 }) .. " # " .. Card(odoba), "GUILD T1;0 # none", "two more of them: the same")
    same(Reach({ [588] = 50000 }), "GUILD T1;0", "its last: no word to the others, no line in the guild's chat")
    same(Card(odoba) .. " # " .. Card(grim), "50,000 honorable kills | Milestone | Step 5 of 5 # none", "his own card, none for the others")
    same(Read.Face(odoba), "kills", "with that one's own picture")
    -- A click on the card: the page, with that one in its list.
    odoba.click(odoba.ns.Alerts.Parts().frame)
    Come(odoba)
    same(Shown(odoba), "pvp challenges quiet kills", "a click on it opens that Milestone")
    same(Stage(odoba) .. " # " .. Seen(odoba).Tip("5,000"), "Honorable kills\nEvery one you ever had.\n+1,000 | +5,000 | +10k | +25k | "
        .. "+50k\nYou 50,000 | Grimtusk 812 | Mortis 812 | Zulgar 812 # 5,000 honorable kills / Reached Thursday, December 17",
        "with the days they were reached, and the others")
    Pass(net, 70)
    same(Reach({ [588] = 50300 }), "", "nothing any more; what he has goes out in a while")
    Pass(net, 310)
    same(grim.ns.char.people["Odoba Madeup"].feats.kills, 50300, "and is known then")
    -- A challenge: at every step his own card; the others hear nothing of it before the first Legendary one.
    same(Reach(Lost(12, 3)), "GUILD T1;0", "the first step of a challenge")
    same(Card(odoba) .. " # " .. Card(grim), "10 killing blows in one game | Challenge | Step 1 of 5 # none", "his own card alone")
    same(Read.Face(odoba), "best", "its picture on it")
    Pass(net, 70)
    same(Reach(Lost(21, 3)), "GUILD T1;0", "two steps at once")
    same(Card(odoba) .. " # " .. Card(grim), "20 killing blows in one game | Challenge | Step 3 of 5 # none", "one card, the last of them")
    Pass(net, 70)
    -- A Legendary one: a word to all who run the addon, a line in the guild's chat, and the card in orange.
    same(Reach(Lost(31, 3)), "GUILD E1;c;13;4, GUILD T1;0 / Legendary challenge done: 30 killing blows in one game!",
        "a Legendary step: told to everyone")
    same(Card(odoba) .. " # " .. Card(grim), "30 killing blows in one game | Legendary challenge | Step 4 of 5! # Odoba | Legendary challenge | "
        .. "30 killing blows in one game | [Grats]!", "a card for him, and one for them")
    same(Read.Face(odoba) .. " " .. Read.Face(grim), "best! best!", "both with its picture, in an orange edge")
    grim.click(grim.ns.Alerts.Parts().frame)
    Come(grim)
    same(Shown(grim), "pvp challenges hard best", "a click on theirs: that challenge too")
    Pass(net, 70)
    -- What the others hear in other words already is told by none of it: a rank, a reputation, games won in a row.
    local from = #odoba.sent + 1
    for i = 1, 5 do Played(odoba, i * 60, WARSONG, "won", "") end
    odoba.ns.Changed()
    Pass(net, 6)
    same(Told(odoba, from):gsub("E1;s[^,]*", "a run"), "GUILD T1;0", "five won in a row: no step by its own word")
    Pass(net, 70)
    -- Where he posts none in the guild's chat, or shares none.
    C.Turn(odoba, "post:legend", false)
    same(Reach(Lost(16, 0)), "GUILD E1;c;28;3, GUILD T1;0", "no line where he wants none")
    C.Turn(odoba, "post:legend", true)
    Pass(net, 70)
    C.Turn(odoba, "tell:feats", false)
    Pass(net, 5)
    same(Reach(Lost(21, 0)), " / Legendary challenge done: 20 killing blows without dying!",
        "who shares no challenges tells it by his own line alone")
    same(Card(odoba) .. " # " .. Card(grim), "20 killing blows without dying | Legendary challenge | Step 4 of 5! # none", "and has his card")
    same(tostring(next(grim.ns.char.people["Odoba Madeup"].feats)), "nil", "nor do the others know his figures any more")
    C.Turn(odoba, "tell:feats", true)
    Pass(net, 70)
    -- His own cards off: the others hear of it all the same.
    C.Turn(odoba, "own:step", false)
    same(Reach(Lost(26, 0)) .. " # " .. Card(odoba), "GUILD E1;c;28;5, GUILD T1;0 / Legendary challenge done: 25 killing blows without dying! # none",
        "no card of his own where he wants none")
    C.Turn(odoba, "own:step", true)
    Pass(net, 70)
    -- Another one's: a card only where he wants those.
    C.Turn(grim, "news:legend", false)
    local before = Card(grim)
    zul.ns.News.Out("c;13;5")
    Pass(net, 3)
    same(before .. " " .. Card(grim), "none none", "no cards of others where he wants none")
    same(Card(mortis), "Zulgar | Legendary challenge | 40 killing blows in one game | [Grats]!", "another has it")
    same(Read.Face(mortis), "best!", "with the picture too")
    -- What can not be is no news; nor what is no Legendary step, as those before 2.1.0 told of.
    for _, words in ipairs({ "c;99;1", "c;13;9", "c;13", "c;13;4;4", "c;0;1", "c;12;3", "c;12;5", "c;13;3", "c;27;3", "c;13;0", "c;13;", "s;5;1",
        "r;14;2" }) do
        Pass(net, 70)
        zul.ns.News.Out(words)
        Pass(net, 3)
        same(Card(mortis), "none", "what can not be is no news: " .. words)
    end
    -- From one with an older version the Legendary step of a challenge that is the same is; of one that is counted in another
    -- way there, is not: duels in a row before 2.1.0, kills in a row and deathless dungeons before 2.3.1.
    local unhurt = ("c;%d;4"):format(zul.ns.Challenges.Get("unhurt").number)
    for _, its in ipairs({ { "2.0.0", "c;21;5" }, { "2.0.0", "c;13;4", "30 killing blows in one game" }, { "2.3.0", "c;31;4" }, { "2.3.0", unhurt },
        { "2.3.0", "c;21;5", "25 duels won in a row" }, { "2.3.1", "c;31;4", "50 world kills in a row" },
        { "2.3.1", unhurt, "10 deathless dungeons in a row" } }) do
        mortis.ns.char.people["Zulgar Madeup"].version = its[1]
        Pass(net, 70)
        zul.ns.News.Out(its[2])
        Pass(net, 3)
        same(Card(mortis), its[3] and "Zulgar | Legendary challenge | " .. its[3] .. " | [Grats]!" or "none",
            "from one with " .. its[1] .. ": " .. its[2])
    end
    Fine(net, "steps reached")
end

-- A Legendary step reached by a whole group in the same moment: one line for all, with their names; each hears of it by one
-- card.
do
    local net, odoba, grim, zul = Guild()
    net.group({ odoba, grim, zul })
    Pass(net, 5)
    local from = {}
    for _, w in ipairs({ odoba, grim, zul }) do
        from[w] = #w.told
        for i = 1, 25 do
            Played(w, 7200 * i, ALTERAC, "lost", "")
            Played(w, 7200 * i - 3600, ALTERAC, "won", "")
            w.ns.char.log[#w.ns.char.log].group = 5
        end
        w.ns.Changed()
    end
    Pass(net, 40)
    local lines = {}
    for _, w in ipairs({ odoba, grim, zul }) do
        for i = from[w] + 1, #w.told do lines[#lines + 1] = w.told[i][1] end
    end
    same(table.concat(lines, " / "), "Legendary challenge done with Odoba and Zulgar: 25 wins in a full group!",
        "one line for the whole group, by the first of "
        .. "them")
    Fine(net, "a group's step")
end

-- Reached while he was away, as the game counts on whatever addon runs: told after the next login. Before the game's own
-- counts are there nothing is looked at, or all of them would be news.
do
    local w = Alone({ stats = { [588] = 900 } })
    w = w.again({ stats = { [588] = "1,200", [1197] = "none yet" } }, 3600).ready()
    w.pass(30)
    same(tostring(w.ns.Game.Counted()) .. " " .. w.ns.char.feats.kills.step .. " " .. Card(w), "false 0 none", "the counts are not there yet")
    Counts(w, { [1197] = "4,812" })
    w.pass(3)
    same(w.ns.char.feats.kills.step .. " " .. Card(w), "1 none", "now they are: a step of a Milestone, of which there is no card")
    w = w.again({ stats = { [588] = "51,200", [1197] = "4,812" } }, 3600).ready()
    w.pass(30)
    same(w.ns.char.feats.kills.step .. " " .. Card(w), "5 50,000 honorable kills | Milestone | Step 5 of 5", "the last of it, the next time")
    same(#w.errors + #w.blocked, 0, "nothing red, nothing forbidden")
end

------------------------------------------------------------------ how far the others are

do
    local STATS = { Odoba = Stats({ [588] = 4000, [319] = 12, [381] = 90 }), Grimtusk = Stats({ [588] = 9000 }),
        Zulgar = Stats({ [319] = 70, [840] = 260 }) }
    local net = C.Network()
    local odoba = net.add("Odoba", { total = 11210, level = 60, class = "WARRIOR", raceID = 2, stats = STATS.Odoba })
    local grim = net.add("Grimtusk", { total = 12500, level = 60, class = "ROGUE", raceID = 2, stats = STATS.Grimtusk })
    local zul = net.add("Zulgar", { total = 1500, level = 60, class = "SHAMAN", raceID = 8, stats = STATS.Zulgar })
    local Older = dofile("tests/older.lua")
    local dir, last = Older("1.1.0"), Older("2.0.0")
    local old = dir and net.add("Mortis", { total = 6000, level = 60, kills = 33, class = "MAGE", raceID = 5 }, nil, dir)
    local late = last and net.add("Drozz", { total = 6000, level = 60, class = "MAGE", raceID = 5, stats = Stats({ [588] = 7000 }) }, nil, last)
    for _, w in ipairs({ odoba, grim }) do net.login(w) end
    -- Some of what the log alone counts, of which those before 2.1.0 tell nothing.
    for i, w in ipairs({ odoba, grim }) do
        for _ = 1, 2 + i do
            Dueled(w, "won", "MAGE")
            w.ns.char.duels[#w.ns.char.duels].even = true
        end
        w.ns.char.wild.longest = 10 * i
        w.ns.Changed()
    end
    if old then net.login(old) end
    if late then
        for _ = 1, 4 do Dueled(late, "won", "MAGE") end
        net.login(late)
    end
    Pass(net, 60)
    -- Each knows of the other just what that one has himself.
    local function Knows(w, other)
        local feats, wrong = (w.ns.char.people[other.full] or {}).feats, {}
        if not feats then return "nothing" end
        for _, feat in ipairs(other.ns.Challenges.LIST) do
            if (feats[feat.key] or 0) ~= Figure(other, feat.key) then wrong[#wrong + 1] = feat.key end
        end
        return wrong[1] and table.concat(wrong, ", ") or "all"
    end
    same(Knows(odoba, grim) .. " " .. Knows(grim, odoba), "all all", "each has the other's figures")
    if old then
        same(tostring(odoba.ns.char.people["Mortis Madeup"].feats) .. " " .. #old.errors, "nil 0",
            "one of an older version tells none, and takes none amiss")
        same(Told(odoba, 1):find("Mortis", 1, true), nil, "and is told none: " .. Told(odoba, 1))
    end
    if late then
        local has_ = {}
        for i, key in ipairs({ "kills", "streak", "duels" }) do
            has_[i] = key .. ":"
            for _, its in ipairs(odoba.ns.Challenges.Of(key)) do has_[i] = has_[i] .. " " .. Plain(its.name) end
        end
        same(table.concat(has_, ", ") .. " " .. odoba.ns.char.people["Drozz Madeup"].feats.duels, "kills: Grimtusk Drozz Odoba "
            .. "Mortis, streak: Grimtusk Odoba, duels: Odoba Grimtusk 4",
            "one with 2.0.0 tells what he has; what is counted in another way there is left out")
        local has = late.ns.char.people["Odoba Madeup"].feats
        same(("%s %s %d"):format(tostring(has.kills), tostring(has.streak), #late.errors), "4000 3 0", "and he reads ours, as far as he knows them")
    end
    -- One comes later: he says it to all himself, and has it from each once.
    local from = #odoba.sent + 1
    net.login(zul)
    Pass(net, 60)
    same(Knows(zul, odoba) .. " " .. Knows(odoba, zul) .. " " .. Told(odoba, from), "all all WHISPER Zulgar T1;0", "one who comes later is told once")
    same(Told(zul, 1), "GUILD T1;0", "and tells all of them at once")
    -- He comes back with nothing changed: he is told nothing twice.
    from = #odoba.sent + 1
    zul.ns.Share.Hello(true)
    Pass(net, 60)
    same(Told(odoba, from), "", "the same is not told twice")
    -- What changes goes out once in five minutes at most, whatever comes.
    from = #odoba.sent + 1
    for i = 1, 8 do
        Counts(odoba, { [588] = 4000 + i })
        Pass(net, 20)
    end
    Pass(net, 310)
    same(Told(odoba, from), "GUILD T1;0, GUILD T1;0", "kill after kill over eight minutes: told twice")
    check(odoba.sent[#odoba.sent].at - odoba.sent[#odoba.sent - 1].at >= 300, "five minutes from one to the next")
    same(Knows(grim, odoba), "all", "all of it")
    -- One of whom nothing came is asked, once; he answers.
    grim.ns.char.people["Odoba Madeup"].feats = nil
    grim.ns.Challenges.Parts().telling.Parts().asked["Odoba Madeup"] = nil
    from = #grim.sent + 1
    odoba.ns.Share.Hello(false)
    Pass(net, 15)
    same(Told(grim, from), "", "not at once")
    Pass(net, 15)
    same(Told(grim, from) .. " " .. Knows(grim, odoba), "WHISPER Odoba T1;1 all", "asked, and answered")
    local answers = #odoba.sent + 1
    for _ = 1, 5 do
        grim.ns.Share.Send("WHISPER", "Odoba Madeup", grim.ns.Challenges.Parts().Words(true))
        Pass(net, 3)
    end
    Pass(net, 20)
    same(Told(odoba, answers), "", "who asks again and again is answered once a minute at most")

    -- What can not be is taken as not told; what there is besides is read all the same.
    local its = odoba.ns.char.people["Grimtusk Madeup"]
    local function Reads(text)
        odoba.fire("CHAT_MSG_ADDON", "KinetixPVP", text, "GUILD", "Grimtusk Madeup")
        return ("%s %s %s %s"):format(its.at and its.at.week .. ":" .. its.at.have .. "/" .. its.at.need or "none", tostring(its.feats.run),
            tostring(its.feats.ours), tostring(its.feats.won))
    end
    for text, want in pairs({ ["T1;0;8;12;25;3;4;5"] = "8:12/25 3 4 5", ["T1;0;11;1;25;3"] = "none 3 nil nil", ["T1;0;0;1;25;3"] = "none 3 nil nil",
        ["T1;0;3;;25"] = "3:0/25 nil nil nil", ["T1;0;3;2"] = "none nil nil nil", ["T1;0;;;;-3;4.5;x"] = "none nil nil nil",
        ["T1;0;;;;99999999;7"] = "none nil 7 nil", ["T1;0"] = "none nil nil nil",
        ["T1;0;1;2;3" .. (";4"):rep(80)] = "1:2/3 4 4 4" }) do
        same(Reads(text), want, "read: " .. text:sub(1, 40))
    end
    Reads("T1;0;8;12;25;3;4;5")
    for _, text in ipairs({ "T2;0;1;1;1;9", "T1;2;1;1;1;9", "T1", "T", "T10;1;1;1;9" }) do
        same(Reads(text), "8:12/25 3 4 5", "not of this form: " .. text)
    end
    odoba.fire("CHAT_MSG_ADDON", "KinetixPVP", "T1;0;1;1;1;9", "GUILD", "Nobody Madeup")
    same(odoba.ns.char.people["Nobody Madeup"], nil, "of whom there is no card there are no figures")
    Fine(net, "how far the others are")

    -- Who is at the same week, and online; who can be grouped up with first.
    local list = odoba.ns.Challenges.AtWeek(8)
    same(#list .. " " .. Plain(list[1].name) .. " " .. list[1].have .. "/" .. list[1].need .. " " .. #odoba.ns.Challenges.AtWeek(7),
        "1 Grimtusk 12/25 0",
        "one at that week, none at another")
    net.logout(grim)
    Pass(net, 5)
    same(#odoba.ns.Challenges.AtWeek(8), 0, "gone: not there any more")
end

------------------------------------------------------------------ everyone on the page

do
    local net, odoba, grim, zul, mortis = Guild(function(_, w) w.game.stats[588] = "4,000" end)
    local NAMES = { "Kazgar Madeup", "Kazgar Ironjaw", "Velka Shadowmoonvalley", "Borgul Madeup", "Ashka Madeup", "Hexla Madeup" }
    for i, name in ipairs(NAMES) do
        odoba.game.members[#odoba.game.members + 1] = { name = name, class = "MAGE", online = true, level = 60, guid = "Player-7-F" .. i }
    end
    odoba.fire("GUILD_ROSTER_UPDATE")
    Pass(net, 2)
    Open(odoba)
    Pick(odoba, "rank")
    same(Stage(odoba), "Rank\nThe highest you reached.\n+3 | +7 | 10 | 13 | 14!\nGrimtusk 9 | You 8 | Zulgar 1", "who has the most of it")
    Pick(odoba, "run")
    same(Stage(odoba), "Win streak\nBattlegrounds won in a row.\n5 | 10 | 15 | 25! | 50!", "where nobody has any nobody is named")
    -- He himself, by "You"; one with a Legendary figure, in orange.
    Played(odoba, 60, WARSONG, "lost", "")
    odoba.ns.char.log[#odoba.ns.char.log].blows = 14
    odoba.ns.Changed()
    odoba.pass(2)
    odoba.fire("CHAT_MSG_ADDON", "KinetixPVP", "T1;0;;;;27;;;;;;;;;;;;11", "GUILD", "Zulgar Madeup")
    odoba.pass(2)
    Come(odoba)
    same(Stage(odoba), "Win streak\nBattlegrounds won in a row.\n5 | 10 | 15 | 25! | 50!\nZulgar 27", "another has a streak, he none")
    Stands(odoba, "with others")
    Pick(odoba, "best")
    same(Stage(odoba), "Killing blows in a game\nThe most you had in a single battleground.\n+10 | 15 | 20 | 30! | 40!\nYou 14 | Zulgar 11",
        "he has the most")
    Pick(odoba, "kills")
    same(Stage(odoba), "Honorable kills\nEvery one you ever had.\n+1,000 | 5,000 | 10k | 25k | 50k\nYou 4,000 | Grimtusk 812 | Mortis 812 "
        .. "| Zulgar 812", "the most first, then by name")
    for i, name in ipairs(NAMES) do
        odoba.fire("CHAT_MSG_ADDON", "KinetixPVP", ("C1;2;MAGE;8;11000;%d;;1.2.0;0;2"):format(3000 + 500 * i), "GUILD", name)
    end
    odoba.pass(2)
    Come(odoba)
    same(Line(odoba, "Honorable kills"), "+---- 4,000", "in the list nobody is named")
    same(Stage(odoba), "Honorable kills\nEvery one you ever had.\n+1,000 | 5,000 | 10k | 25k | 50k\nHexla 6,000 | Ashka 5,500 | You 4,000 "
        .. "| 7 more", "the first of ten, he among them; how many more there are")
    same(Seen(odoba).Tip("7 more"), "Honorable kills / Hexla = 6,000 / Ashka = 5,500 / Borgul = 5,000 / Velka Shadowmoonvalley = 4,500 / "
        .. "Odoba = 4,000 / Kazgar Ironjaw = 4,000 / Kazgar = 3,500 / Grimtusk = 812 / Mortis = 812 / Zulgar = 812",
        "all of them under the pointer")
    Stands(odoba, "ten of them")
    local tip = Tip(odoba, Pick(odoba, "kills"))
    same(tip, "Honorable kills | Every one you ever had. | Next step: 5,000 | To go: 1,000 | Hexla: 6,000 | Ashka: 5,500 | Borgul: 5,000 "
        .. "| Velka Shadowmoonvalley: 4,500 | Odoba: 4,000 | 5 more", "the first five under the pointer")
    Seen(odoba).Click("Hexla 6,000")
    same(Read.Where(odoba) .. " " .. odoba.ns.Menu.At().here.pick, "pvp people Hexla Madeup", "a click on one of them: what is known of her")
    Pick(odoba, "kills")
    -- One who asks to be forgotten is in it no longer.
    odoba.fire("CHAT_MSG_ADDON", "KinetixPVP", "F1", "GUILD", "Hexla Madeup")
    odoba.pass(2)
    Come(odoba)
    same(Stage(odoba):match("[^\n]*$"), "Ashka 5,500 | Borgul 5,000 | You 4,000 | 6 more", "who asked to be forgotten is gone")
    -- In the minimal view nobody stands there, and all of it begins under the menu.
    odoba.ns.db.minimal = true
    odoba.ns.Redraw()
    same(Stage(odoba):match("^[^\n]+"), "Honorable kills", "the same words in the minimal view")
    Stands(odoba, "the minimal view")
    for _, its in ipairs(Every(odoba)) do
        Pick(odoba, its.feat.key)
        Stands(odoba, "the minimal view: " .. its.feat.key)
    end
    odoba.ns.db.minimal = nil
    Fine(net, "everyone on the page")
    same(#grim.errors + #zul.errors + #mortis.errors, 0, "nor with the others")
end

------------------------------------------------------------------ random play

-- Four play on with and without each other, kill and duel out in the world; what the page says of each of them is what comes
-- of what they did, reckoned here by itself.
do
    math.randomseed(20261224 + (tonumber(arg[4]) or 0))
    local FIELDS = { WARSONG, ARATHI, ALTERAC, DARKSPEAR }
    local WON = { [WARSONG] = 105, [ARATHI] = 51, [ALTERAC] = 49, [DARKSPEAR] = 64176 }
    local PLAYED = { [WARSONG] = 52, [ARATHI] = 55, [ALTERAC] = 53, [DARKSPEAR] = 64179 }
    local SUMS = { flags = { 395, 64352 }, bases = { 64348, 64350, 394 }, held = { 586, 64349, 64351, 393 }, blows = { 1487 }, kills = { 588 } }
    local ZONES, CLASSES = { 1446, 1452, 1434, 1424 }, { "MAGE", "ROGUE", "PRIEST", "WARRIOR", "HUNTER" }
    local MATES = { "Velka", "Skarn", "Drozz", "Hexla", "Moktar", "Brugg" }
    local function Life(w)
        local its = { run = 0, ours = 0, won = 0, best = 0, alive = 0, guild = 0, streak = 0, clean = 0, most = 0, three = 0, whole = 0 }
        for _, field in ipairs(FIELDS) do its["bg:" .. field] = 0 end
        local row, own, luck, mates = 0, 0, 0.35 + 0.6 * math.random(), {}
        local at = 30 * DAY
        for _ = 1, math.random(0, 50) do
            at = at - math.random(HOUR, 10 * HOUR)
            if at < HOUR then break end
            local field, roll = FIELDS[math.random(4)], math.random()
            local result = roll < luck and "won" or roll > 0.97 and "left" or roll > 0.94 and "draw" or "lost"
            local names = {}
            for _, name in ipairs(MATES) do if math.random() < 0.2 then names[#names + 1] = name end end
            local ours, blows, deaths = #names > 1 and math.random() < 0.5, math.random(0, 45), math.random(0, 5)
            Played(w, at, field, result, table.concat(names, " "))
            local entry = w.ns.char.log[#w.ns.char.log]
            entry.blows, entry.deaths, entry.guild = blows, deaths, ours or nil
            -- What he was first in; how many flags he captured in Warsong; with how many he came.
            local first, flags, many = math.random(3), math.random(0, 4), math.random() < 0.3 and 5 * math.random(3) or #names + 1
            entry.place = math.random() < 0.7 and { damage = first == 1 and 1 or 4, healing = first == 2 and 1 or 5, of = 10 } or nil
            entry.stats, entry.group = field == WARSONG and { { 42, flags }, { 44, 6 } } or { { 122, 5 } }, many
            if deaths == 0 and result ~= "left" then its.clean = math.max(its.clean, blows) end
            if field == WARSONG and flags >= 3 then its.three = its.three + 1 end
            if result == "won" then
                its.most = its.most + (entry.place and first < 3 and 1 or 0)
                its.whole = its.whole + (many >= ({ [WARSONG] = 10, [ARATHI] = 15, [ALTERAC] = 5, [DARKSPEAR] = 15 })[field] and 1 or 0)
            end
            row = result == "won" and row + 1 or 0
            if ours then own = result == "won" and own + 1 or 0 end
            its.run, its.ours, its.best = math.max(its.run, row), math.max(its.ours, own), math.max(its.best, blows)
            if result == "won" then
                its.won, its["bg:" .. field] = its.won + 1, its["bg:" .. field] + 1
                its.alive, its.guild = its.alive + (deaths == 0 and 1 or 0), its.guild + (ours and 1 or 0)
                for _, name in ipairs(names) do mates[name] = true end
            end
        end
        local kills, zones, arena, classes, duels, lower, now = 0, {}, 0, {}, 0, 0, 0
        for _ = 1, math.random(0, 12) do
            local n, map = math.random(0, 9), ZONES[math.random(4)]
            local inside = math.random() < 0.2
            Out(w, inside and "arena" or "zone:" .. map, n)
            kills = kills + n
            if inside then arena = arena + n elseif n > 0 then zones[map] = true end
        end
        for _ = 1, math.random(0, 14) do
            local won, class = math.random() < luck, math.random() < 0.9 and CLASSES[math.random(5)] or nil
            Dueled(w, won and "won" or "lost", class)
            local duel = w.ns.char.duels[#w.ns.char.duels]
            duel.even, duel.again = math.random() < 0.7 or nil, won and math.random() < 0.2 or nil
            -- Of who is not of his level or higher, the game may not have told it.
            duel.low = not duel.even and math.random() < 0.6 or nil
            if not won then now = 0 elseif duel.even and not duel.again then now = now + 1 end
            its.streak, duels = math.max(its.streak, now), duels + (won and 1 or 0)
            if won and duel.low then lower = lower + 1 elseif won and class then classes[class] = true end
        end
        -- What the game counts: all of it from the first day on, so at least as much; or it does not tell.
        local stats = {}
        local function Counted(id, least, more)
            local figure = least + (math.random() < 0.7 and math.random(0, more) or 0)
            stats[id] = figure
            return figure
        end
        if math.random() < 0.8 then
            its.won = Counted(840, its.won, 900)
            for _, field in ipairs(FIELDS) do
                its["bg:" .. field] = Counted(WON[field], its["bg:" .. field], 200)
                stats[PLAYED[field]] = its["bg:" .. field] + math.random(1, 50)
            end
            kills, duels = Counted(381, kills, 3000), Counted(319, duels, 200)
        end
        for key, numbers in pairs(SUMS) do
            its[key] = 0
            for _, id in ipairs(numbers) do its[key] = its[key] + Counted(id, 0, key == "kills" and 30000 or 400) end
        end
        w.ns.char.wild.helped = math.random(0, 12)
        w.ns.char.wild.chests, w.ns.char.wild.longest = math.random(0, 14), math.random(0, 120)
        w.ns.char.wild.spree = math.random(0, w.ns.char.wild.longest)
        its.world, its.arena, its.duels, its.helped = kills, arena, duels - lower, w.ns.char.wild.helped
        its.chests, its.spree = w.ns.char.wild.chests, w.ns.char.wild.longest
        its.zones, its.classes, its.mates, its.weeks, its.exalted = 0, 0, 0, 0, 0
        for _ in pairs(zones) do its.zones = its.zones + 1 end
        for _ in pairs(classes) do its.classes = its.classes + 1 end
        for _ in pairs(mates) do its.mates = its.mates + 1 end
        its.rank, its.kills = w.ns.Game.Rank().rank, math.max(its.kills, w.ns.Game.Kills())
        Counts(w, stats)
        w.ns.Changed()
        return its
    end
    local function Random()
        local net, odoba = Guild()
        local want = {}
        for _, w in ipairs(net.worlds) do want[w.full] = Life(w) end
        Pass(net, 320)
        Open(odoba)
        local kinds = {}
        for part = 1, 2 do
            for _, its in ipairs(odoba.ns.Challenges.All(part == 2)) do
                its.best = odoba.ns.Challenges.Of(its.feat.key)
                local key, list, got = its.feat.key, {}, {}
                for name, figures in pairs(want) do
                    if figures[key] > 0 then list[#list + 1] = { name = name, figure = figures[key] } end
                end
                table.sort(list, function(a, b)
                    if a.figure ~= b.figure then return a.figure > b.figure end
                    if (a.name == odoba.full) ~= (b.name == odoba.full) then return a.name == odoba.full end
                    return a.name < b.name
                end)
                for i, one in ipairs(list) do list[i] = Plain(one.name) .. " " .. one.figure end
                for i, one in ipairs(its.best) do got[i] = Plain(one.name) .. " " .. one.figure end
                same(table.concat(got, ", "), table.concat(list, ", "), "random play: " .. key)
                local steps = 0
                for _, step in ipairs(its.feat.steps) do steps = steps + (want[odoba.full][key] >= step and 1 or 0) end
                same(its.figure .. " " .. its.reached, want[odoba.full][key] .. " " .. steps, "random play: his own " .. key)
                kinds[#kinds + 1] = key
            end
        end
        same(#kinds, 32, "random play: every one of them")
        for _ = 1, 6 do
            local key = kinds[math.random(#kinds)]
            Pick(odoba, key)
            local at = Places(odoba)
            if at.wrong[1] or at.cut[1] then
                same(table.concat(at.wrong, "; ") .. table.concat(at.cut, "; "), "", "random play: out of place: " .. key)
                return false
            end
        end
        Fine(net, "random play")
        return C.Failed() == 0
    end
    for _ = 1, tonumber(arg[3]) or 12 do
        if not Random() then break end
    end
end

C.Done()
