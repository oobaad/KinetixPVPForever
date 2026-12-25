-- Logs to draw KinetixPVPForever's window with (draw.lua) and to test it with: a made-up game with the window open, its log
-- filled in by hand. Places, quests, honor and times are as the game has them; whose they are is nobody's.
-- usage: local Scenes = dofile("tests/scenes.lua"); local w = Scenes[name](addonDir)

local World = dofile("tests/madeup_game.lua")
local NOON = 1797616800                  -- December 18, 2026, 12:00 by the player's clock

local NAMES = { ["bg:489"] = "Warsong Gulch", ["bg:529"] = "Arathi Basin", ["bg:30"] = "Alterac Valley",
    ["bg:2997"] = "Darkspear Islands", ["bg:2106"] = "Somewhere New", ["zone:1424"] = "Hillsbrad Foothills",
    ["zone:1446"] = "Tanaris", ["zone:1434"] = "Stranglethorn Vale", ["arena"] = "Gurubashi Arena",
    ["stat:42"] = "Flag Captures", ["stat:44"] = "Flag Returns", ["stat:61"] = "Towers Assaulted",
    ["stat:63"] = "Graveyards Assaulted", ["stat:64"] = "Towers Defended", ["stat:65"] = "Graveyards Defended",
    ["stat:82"] = "Secondary Objectives", ["stat:122"] = "Bases Assaulted", ["stat:123"] = "Bases Defended" }

-- The PvP quests done before the log began: 24 of them, 3,385 honor and 4,500 Rank Points.
local DONE = {}
local function Done(id, name, honor, points) DONE[id] = { name = name, honor = honor, points = points or 0 } end
for week, points in ipairs({ 500, 500, 500, 750, 750, 750, 750 }) do
    Done(96911 + week, "Field of Honor: Week " .. week, 300, points)
end
Done(8367, "For Great Honor", 500)
Done(8369, "Invaders of Alterac Valley", 75)
for i, honor in ipairs({ 10, 20, 30, 40, 50, 100 }) do Done(8425 + i, "Battle of Warsong Gulch", honor) end
for i, honor in ipairs({ 20, 30, 40, 50, 100 }) do Done(8435 + i, "Conquering Arathi Basin", honor) end
for i, honor in ipairs({ 20, 50, 50, 100 }) do Done(98885 + 2 * i, "Conflict at Darkspear Islands", honor) end

-- A game with that log: at (minutes from that noon) is now; entries { key, minutes from noon, figures }.
local function Make(addonDir, at, entries, game, opt)
    opt = opt or {}
    local more = opt.game
    opt.game = { honor = 8177, total = 7885, limit = 11, kills = 2190, today = 176, yesterday = 633 }
    for _, its in ipairs({ game or {}, more or {} }) do for key, value in pairs(its) do opt.game[key] = value end end
    local w = World(addonDir, opt)
    w.server = NOON + at * 60
    w.load()
    local char = w.env.KinetixPVPForeverChar
    char.since = NOON + (opt.since or -38) * 60
    for key, name in pairs(NAMES) do char.names[key] = name end
    if not opt.fresh then
        for id, quest in pairs(DONE) do
            char.done[id], char.names["quest:" .. id] = { honor = quest.honor, points = quest.points }, quest.name
        end
    end
    w.ready()
    for _, its in ipairs(entries) do
        -- A quest has no end.
        local entry, ends = { key = its[1] }, NOON + its[2] * 60
        for key, value in pairs(its[3]) do entry[key] = value end
        entry.day = w.ns.Game.DayOf(ends)
        entry.at = entry.times and ends or ends - (entry.seconds or 600)
        entry.till = not entry.times and ends or nil
        char.log[#char.log + 1] = entry
    end
    return w
end

local function Game(honor, points, kills, killHonor, result, minutes, more)
    local entry = { honor = honor, points = points, kills = kills, killHonor = killHonor, games = 1, result = result,
        won = result == "won" and 1 or nil, seconds = minutes * 60 }
    for key, value in pairs(more or {}) do entry[key] = value end
    return entry
end

local Scenes = {}

-- Five games of Warsong Gulch, the first one won: the day the mockup was drawn from.
local DAY = {
    { "bg:489", -32, Game(565, 100, 18, 25, "won", 7) },
    { "bg:489", -16, Game(15, 25, 8, 15, "lost", 9) },
    { "bg:489", 11, Game(39, 25, 13, 24, "lost", 12, { blows = 2, deaths = 4, stats = { { 44, 1 } } }) },
    { "bg:489", 26, Game(2, 25, 1, 2, "lost", 6, { blows = 0, deaths = 3 }) },
    { "bg:489", 37, Game(14, 25, 7, 14, "lost", 7, { blows = 0, deaths = 5 }) },
}
function Scenes.day(addonDir, opt) return Make(addonDir, 45, DAY, nil, opt) end

-- A full week and a history with every kind of row.
local function Week(addonDir, opt)
    local DAYS = 24 * 60
    local entries = {}
    local function Put(key, day, minutes, figures) entries[#entries + 1] = { key, day * DAYS + minutes, figures } end
    for i = 1, 6 do Put("bg:489", -3, 60 + i * 30, Game(170, 45, 12, 60, i % 2 == 0 and "won" or "lost", 14)) end
    Put("quest:96918", -3, 300, { times = 1, honor = 400, points = 250 })
    for i = 1, 11 do Put("bg:30", -2, 60 + i * 25, Game(210, 40, 12, 60, i % 3 == 0 and "won" or "lost", 24)) end
    for i = 1, 2 do Put("bg:2997", -1, 60 + i * 25, Game(245, 60, 20, 100, i == 1 and "won" or "draw", 16)) end
    Put("bg:489", -1, 460, Game(275, 25, 14, 75, "lost", 21, { blows = 3, deaths = 6, stats = { { 42, 1 }, { 44, 3 } } }))
    Put("zone:1424", -1, 520, { kills = 14, killHonor = 98, honor = 118 })
    Put("bg:529", -1, 544, Game(212, 25, 28, 112, "lost", 18, { blows = 3, deaths = 8, stats = { { 122, 4 }, { 123, 2 } } }))
    Put("quest:96918", -1, 560, { times = 1, honor = 300, points = 750 })
    Put("bg:30", -1, 592, Game(486, 100, 41, 190, "won", 26, { blows = 6, deaths = 7,
        stats = { { 63, 2 }, { 65, 1 }, { 61, 3 }, { 82, 12 } } }))
    for _, its in ipairs(DAY) do entries[#entries + 1] = its end
    opt = opt or {}
    opt.since = -4 * DAYS
    return Make(addonDir, 45, entries, nil, opt)
end
Scenes.week = Week

-- Quests handed in over and over: nine times one in a row, then another, two of one name by two numbers, a game, one that
-- gives Rank Points twice.
function Scenes.turnins(addonDir, opt)
    local entries = { { "bg:489", -60, Game(565, 100, 18, 25, "won", 7) } }
    local function Put(id, minutes, honor, points)
        entries[#entries + 1] = { "quest:" .. id, minutes, { times = 1, honor = honor, points = points } }
    end
    for i = 1, 9 do Put(98893, -40 + i / 10, 100) end
    Put(8367, -30, 500)
    Put(98893, -29, 100)
    Put(98891, -28, 50)
    entries[#entries + 1] = { "bg:489", -10, Game(14, 25, 7, 14, "lost", 7, { blows = 0, deaths = 5 }) }
    Put(96918, -5, 300, 250)
    Put(96918, -4, 300, 250)
    return Make(addonDir, 45, entries, nil, opt)
end

-- A log that has only just begun.
function Scenes.empty(addonDir, opt)
    opt = opt or {}
    opt.fresh = true
    return Make(addonDir, 45, {}, { total = 0, honor = 0, kills = 0, today = 0, yesterday = 0, limit = 0 }, opt)
end

-- The same for one who has played for years: the game's own count of his games, his quests done, marks and reputations.
function Scenes.veteran(addonDir, opt)
    opt = opt or {}
    local w = Make(addonDir, 45, {}, { total = 7885, honor = 8177, kills = 2190, limit = 11 }, opt)
    local stats = w.game.stats
    for number, many in pairs({ [52] = "74", [105] = "38", [1115] = "1,412", [1497] = "207", [56] = "326", [395] = "24", [586] = "43",
        [55] = "61", [51] = "33", [1114] = "1,104", [1496] = "171", [59] = "287", [64348] = "85", [64349] = "55", [381] = "308" }) do
        stats[number] = many
    end
    w.ns.Redraw()
    return w
end

-- A day with more than the window holds, in long names.
function Scenes.long(addonDir, opt)
    local entries = {}
    for i = 1, 17 do
        entries[i] = { i % 4 == 0 and "bg:2106" or i % 3 == 0 and "bg:529" or "bg:2997", -150 + i * 12,
            Game(i * 1111, 125, 40 + i, i * 900, i % 2 == 0 and "won" or "lost", i == 9 and 75 or 11,
                { blows = 12, deaths = 103, stats = { { 122, 14 }, { 123, 22 } } }) }
    end
    local w = Make(addonDir, 100, entries, { honor = 24999, kills = 123456, today = 1234, yesterday = 4321 }, opt)
    local char = w.env.KinetixPVPForeverChar
    char.names["bg:2106"] = "The Battle for the Darkspear Islands and Beyond"
    for i = 1, 22 do
        local id = 70000 + i
        char.names["quest:" .. id] = ("Quest number %d with a name as long as names ever get"):format(i)
        char.log[#char.log + 1] = { key = "quest:" .. id, day = w.ns.Game.DayOf(NOON - i * 60), at = NOON - i * 60, times = 1, honor = 12345,
            points = 1500 }
    end
    return w
end

-- A day with every kind of row: a game that was left, one nobody told the winner of, a draw, one that could give neither
-- honor nor Rank Points, World PVP, things used and traded, a game still going on.
function Scenes.odds(addonDir, opt)
    local w = Make(addonDir, 45, {
        { "bg:529", -120, Game(212, 25, 28, 112, "lost", 18, { blows = 3, deaths = 8, stats = { { 122, 4 }, { 123, 2 } },
            place = { damage = 3, healing = 21, of = 30 }, marks = 1 }) },
        { "bg:529", -90, { honor = 31, kills = 3, killHonor = 31, games = 1, result = "left" } },
        { "bg:489", -60, { honor = 50, kills = 5, killHonor = 20, games = 1, seconds = 540 } },
        { "zone:1424", -50, { kills = 1, killHonor = 14, honor = 14 } },
        { "bg:30", -24, Game(nil, nil, 41, nil, "won", 26, { blows = 6, deaths = 7, full = true, marks = 3,
            place = { damage = 1, of = 78 } }) },
        { "zone:1446", -12, { kills = 3, killHonor = 40, honor = 140 } },
        { "arena", -10, { honor = 60, points = 75 } },
        { "other:loot", -8, { honor = 20 } },
        { "other:item", -6, { honor = 398 } },
        { "bg:2997", -2, Game(140, 50, 4, 40, "draw", 20, { blows = 1, deaths = 1 }) },
    }, nil, opt)
    w.travel(30)
    w.kill()
    w.honor(11, 6)
    w.pass(5)
    return w
end

-- One who goes into dungeons: his runs of the last nine days, one after another, what he is saved to, and the game's own
-- counts of the last bosses. level: another than 60. Whom he was with is made up.
local WITH = { { "Grimtusk Ironjaw", "PRIEST", 5, 2, "HEALER" }, { "Velka Stormhoof", "SHAMAN", 6, 3, "HEALER" },
    { "Zulgar Plainstrider", "ROGUE", 8, 2, "DAMAGER" }, { "Mortis Graves", "MAGE", 5, 2, "DAMAGER" },
    { "Kazgar Skullsplitter", "HUNTER", 2, 2, "DAMAGER" }, { "Hexla Shadowbrew", "WARLOCK", 8, 3, "DAMAGER" } }
-- { which, days ago, the hour, minutes, how many of its bosses were left alive, his deaths, fights lost, the group (by the
-- places above), what dropped for him, its reputation }.
local RUNS = {
    { 811, 9, 19, 74, 3, 2, 1, { 1, 3, 4, 5 }, { 11684 }, 120 }, { 812, 8, 20, 61, 0, 1, 0, { 1, 3, 4, 6 }, { 13179 } },
    { 797, 7, 18, 48, 0, 0, 0, { 2, 3, 4, 5 }, {}, 210 }, { 1603, 7, 20, 41, 0, 0, 0, { 2, 3, 4, 5 }, { 13349 }, 340 },
    { 1603, 6, 19, 36, 0, 1, 0, { 2, 3, 4, 6 }, {}, 325 }, { 816, 6, 21, 52, 1, 3, 2, { 1, 3, 4, 6 }, {}, 260 },
    { 815, 5, 20, 44, 0, 0, 0, { 1, 3, 5, 6 }, { 18520, 18538 } }, { 837, 4, 20, 66, 0, 1, 1, { 1, 2, 3, 4, 5, 6 }, { 12590 } },
    { 3052, 3, 20, 141, 3, 6, 7, { 1, 2, 3, 4, 5, 6 }, {}, 0 }, { 814, 2, 19, 39, 0, 0, 0, { 1, 3, 4, 5 }, {} },
    { 1603, 1, 20, 33, 0, 0, 0, { 2, 3, 4, 5 }, { 13505 }, 330 }, { 797, 1, 21, 43, 0, 2, 1, { 1, 3, 4, 5 }, { 13314 }, 205 },
    { 811, 0, 11, 21, 9, 0, 0, { 1, 3, 4, 5 }, {}, 40 },
}
-- The gold each gave, in silver: coins, and what a vendor gives for the loot; the first three are from before that was
-- written down.
local GOLD = { [4] = { 212, 468 }, [5] = { 198, 512 }, [6] = { 265, 604 }, [7] = { 320, 955 }, [8] = { 140, 610 },
    [9] = { 96, 1120 }, [10] = { 301, 772 }, [11] = { 187, 398 }, [12] = { 245, 651 }, [13] = { 88, 214 } }
-- What others have told of theirs: class, race, sex, rank, days since they were last there, item level, what they play, how
-- far they are with each attunement, and with the raids.
local TOLD = {
    ["Grimtusk Ironjaw"] = { "PRIEST", 5, 2, 7, 0, 58, "H", { 14, 2, true, true, 4, true }, { ["run:3052"] = { killed = 6, dead = 6 } } },
    ["Velka Stormhoof"] = { "SHAMAN", 6, 3, 9, 0, 63, "HD", { true, true, true, true, 4 }, { ["run:838"] = { killed = 1, dead = 0 },
        ["run:3052"] = { killed = 8, dead = 6 } } },
    ["Zulgar Plainstrider"] = { "ROGUE", 8, 2, 5, 0, 57, "D", { 12, 1, 4, 1 }, {} },
    ["Mortis Graves"] = { "MAGE", 5, 2, 3, 1, 55, "D", { 9, 0, 3 }, {} },
    ["Kazgar Skullsplitter"] = { "HUNTER", 2, 2, 6, 3, 54, "D", { 6, true, true }, {} },
    ["Hexla Shadowbrew"] = { "WARLOCK", 8, 3, 2, 0, 52, "D", { 3, 0, 6, 2 }, {} },
}
function Scenes.runs(addonDir, opt)
    opt = opt or {}
    local stats = { [321] = "143", [1095] = "14", [6145] = "9", [1096] = "6", [1097] = "31", [15030] = "17", [6146] = "4", [6144] = "3",
        [6143] = "2", [1094] = "5", [6142] = "3", [6786] = "11", [6141] = "2", [6139] = "4", [6140] = "3", [63572] = "2", [15029] = "3",
        [6137] = "2", [1092] = "4", [63570] = "5", [63571] = "1", [15028] = "3", [15027] = "6", [1098] = "1", [932] = "171", [933] = "2",
        [918] = "129", [917] = "14", [927] = "5", [377] = "2" }
    local bosses = { "Chillhowl", "Khalith the Dreadspinner", "Amethrax", "Ravus and Darlissa", "Elder Tangleclaw", "Well of Sorrow",
        "Del'lynar Songwood", "Sonya Darkhallow", "Umbrinoth" }
    local dead = {}
    for i = 1, 6 do dead[bosses[i]] = true end
    local game = { stats = stats, gearLevel = 61.4, role = "TANK", saves = { { map = 3052, left = 4.4 * 86400, dead = dead, bosses = bosses } },
        reputation = { [529] = { 9400, 6, 9000, 21000 }, [59] = { 1240, 4, 0, 3000 } }, items = { [7146] = 1, [11000] = 1, [17191] = 1, [9241] = 1 },
        taken = { [6602] = { 0, 1 }, [964] = { 9, 15 } }, finished = {}, here = {} }
    for id in ("98325 4903 4941 4974 6566 6567 6568 6569 6570 6582 6583 6584 6585 6601 5096 5098 838 3801 3802 544 93680 545 92434"
        .. " 7044 7046"):gmatch("%d+") do game.finished[tonumber(id)] = true end
    local w = Make(addonDir, 45, {}, game, opt)
    local ns, char = w.ns, w.env.KinetixPVPForeverChar
    local level = ns.Character.Level()
    for i, its in ipairs(RUNS) do
        local place = ns.Dungeons.Get("run:" .. its[1])
        local at = NOON - its[2] * 86400 + (its[3] - 12) * 3600
        local run = { map = place.map, day = ns.Game.DayOf(at), at = at, till = at + its[4] * 60 + 90, inside = its[4] * 60 + 90, level = level,
            copy = 4000 + i, many = #its[8] + 1, role = "TANK", roles = {}, with = {}, kills = {}, xp = level < 60 and 18400 or nil,
            deaths = its[6] > 0 and its[6] or nil, loot = its[9][1] and its[9] or nil,
            rep = (its[10] or 0) > 0 and { [place.faction or 59] = its[10] } or nil }
        if GOLD[i] then run.coins, run.worth, run.high, run.fell = GOLD[i][1] * 100, GOLD[i][2] * 100, level, its[6] end
        for k, who in ipairs(its[8]) do
            local one = WITH[who]
            run.with[k] = ns.KnownPlayers.Keep(one[1], "Player-9-" .. who, { class = one[2], race = one[3], sex = one[4] }, true)
            run.roles[run.with[k]] = one[5]
        end
        local usual = {}
        for _, boss in ipairs(place.bosses) do if not boss.extra then usual[#usual + 1] = boss end end
        local many = #usual - its[5]
        local least
        for k = 1, many do
            local boss = its[5] > 0 and k == many and i ~= 13 and i ~= 9 and place.last or usual[k]
            local id = boss.id
            if id == 0 then
                id = 9000 + boss.place
                ns.Dungeons.Boss(id, boss.name, place.map)
            end
            least = math.floor(its[4] * 60 * (k - 0.2) / many + (k * 37 % 50))
            if k == many then least = its[4] * 60 end
            run.kills[k] = { id, least }
            if its[7] > 0 and k == many then
                run.tries = {}
                for t = 1, its[7] do run.tries[t] = { id, least - (its[7] - t + 1) * 240, 60 - t * 7 } end
            end
        end
        char.runs[#char.runs + 1] = run
    end
    char.side = "pve"
    -- What the others have told of theirs.
    for name, its in pairs(TOLD) do
        -- Their challenges: the higher their gear, the further.
        local feats = {}
        for i, feat in ipairs(ns.Challenges.Trials()) do feats[feat.key] = math.floor(feat.steps[3] * (its[6] - 50) / (5 + i % 4)) end
        char.people[name] = { class = its[1], race = its[2], sex = its[3], rank = its[4], points = 2000, kills = 900, items = {},
            heard = w.server - 3600, seen = w.server - (its[5] or 0) * 86400, version = w.ns.VERSION, via = "guild",
            pve = { level = its[6], plays = its[7], keys = its[8], raids = its[9] or {}, feats = feats } }
    end
    local members = { { name = ns.Share.Me(), online = true, class = "WARRIOR", level = level } }
    for name, its in pairs(TOLD) do
        members[#members + 1] = { name = name, online = its[5] == 0, class = its[1], level = 60 }
    end
    table.sort(members, function(a, b) return a.name < b.name end)
    w.game.guild, w.game.members = "The Made Up", members
    w.fire("GUILD_ROSTER_UPDATE", false)
    -- The names of quests come once they are asked for.
    for _ = 1, 2 do
        for _, sum in ipairs(ns.Attunements.All()) do for _, one in ipairs(sum.steps) do ns.Attunements.StepName(one) end end
        w.answer()
    end
    ns.RunTotals.Anew()
    ns.Changed()
    return w
end

return Scenes
