-- The challenges of dungeons and raids and their Milestones (ChallengesPve.lua), and the best there was on the page Career
-- (CareerPve.lua): what counts for each, by runs played through in the made-up game, and by made-up lists of runs, all of them
-- counted a second time here in a plainer way. Every name in it but the game's own is made up.
-- usage (from the project's folder): lua tests/trials_test.lua KinetixPVPForever [stop|-] [random plays: 40]
local addonDir = arg[1] or "KinetixPVPForever"
local World = dofile("tests/madeup_game.lua")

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
local function New(level)
    local w = World(addonDir, { game = { level = level or 60 } }):load():ready()
    w.pass(0.5)
    return w
end
-- How far he is with those that take skill: "few 1, solo 1, unhurt 2 (2)", those with nothing left out; in parentheses how
-- many dungeons in a row right now.
local SKILL = { "few", "solo", "unhurt", "wipeless", "half", "standing", "heads" }
local function Has(w)
    local Challenges, list = w.ns.Challenges, {}
    for _, key in ipairs(SKILL) do
        local figure = Challenges.Figure(key)
        if figure > 0 then
            local now = key == "unhurt" and Challenges.Now(Challenges.Get(key)) or 0
            list[#list + 1] = key .. " " .. figure .. (now > 0 and " (" .. now .. ")" or "")
        end
    end
    return table.concat(list, ", ")
end
local MATES = { "Grimtusk Ironjaw", "Zulgar Bloodeye", "Velka Graves", "Mortis Plainstrider", "Skarn Spearfang", "Hexla Nightwind",
    "Drozz Axegrind", "Kazgar Shadowbrew", "Moktar Thunderhorn" }
local CLASSES = { "SHAMAN", "MAGE", "ROGUE", "PRIEST", "HUNTER", "WARLOCK", "DRUID", "WARRIOR", "PALADIN" }
-- So many with him, of that level each.
local function With(w, many, level)
    local list = {}
    for i = 1, many do list[i] = { name = MATES[i], class = CLASSES[i], guid = "Player-9-" .. i, level = level or 60 } end
    w.joins(many > 0 and list or nil, true, many > 4)
    w.pass(3)
end
-- He goes through one: its bosses from that place of the list to that one, but the rare ones; between two of them Do(place).
local function Through(w, key, from, to, Do, copy)
    local its = w.ns.Dungeons.Get(key)
    w.dungeon(its.map, copy)
    w.sees()
    w.pass(5)
    for place, boss in ipairs(its.bosses) do
        if place >= (from or 1) and place <= (to or #its.bosses) and not boss.extra then
            if Do then Do(place, boss) end
            w.pass(60)
            w.boss(boss.id > 0 and boss.id or 9000 + place, boss.name, 45)
        end
    end
    w.pass(5)
end
local function Out(w)
    w.out()
    w.pass(30)
end
local function Fine(w, what) same(#w.errors + #w.blocked, 0, "nothing red, nothing forbidden: " .. what .. " " .. tostring(w.errors[1])) end

------------------------------------------------------------------ dungeons

do
    local w = New()
    same(Has(w), "", "nothing yet")
    Through(w, "run:797")                       -- Scholomance, alone
    same(Has(w), "few 1, solo 1, unhurt 1 (1)", "a dungeon for level 60, alone")
    Out(w)
    Through(w, "run:797")
    Out(w)
    same(Has(w), "few 1, solo 1, unhurt 1 (1)", "the same one again that day: it is not another one, nor one more in a row")
    w.pass(86400)
    Through(w, "run:797")
    Out(w)
    same(Has(w), "few 1, solo 1, unhurt 2 (2)", "the day after it is one more in a row")
    With(w, 2)
    Through(w, "run:816")                       -- Stratholme, three of them
    Out(w)
    same(Has(w), "few 2, solo 1, unhurt 3 (3)", "with three")
    With(w, 3)
    Through(w, "run:811")                       -- Blackrock Depths, four of them
    Out(w)
    same(Has(w), "few 2, solo 1, unhurt 4 (4)", "with four")
    -- One who comes later is one of them; who goes again was.
    With(w, 2)
    Through(w, "run:812", nil, nil, function(place)
        if place == 2 then With(w, 4) elseif place == 3 then With(w, 2) end
    end)
    Out(w)
    same(Has(w), "few 2, solo 1, unhurt 5 (5)", "five for a while: no more than that counts")
    -- He dies; one of the others does.
    With(w, 0)
    Through(w, "run:814", nil, nil, function(place) if place == 2 then w.die() end end)
    Out(w)
    same(Has(w), "few 3, solo 2, unhurt 5", "his own death ends the row, and the clear counts")
    With(w, 4)
    Through(w, "run:814")
    Out(w)
    Through(w, "run:813", nil, nil, function(place)
        w.game.fallen = place == 2 and { [MATES[3]] = true } or nil
    end)
    Out(w)
    same(Has(w), "few 3, solo 2, unhurt 5", "and so does another one's")
    Through(w, "run:813")
    Out(w)
    same(Has(w), "few 3, solo 2, unhurt 5 (1)", "it begins anew")
    -- Left before its end: neither the one nor the other, unless somebody died.
    Through(w, "run:813", 1, 2)
    Out(w)
    same(Has(w), "few 3, solo 2, unhurt 5 (1)", "left halfway with nobody dead: as it was")
    Through(w, "run:813", 1, 2, function(place) if place == 2 then w.die() end end)
    Out(w)
    same(Has(w), "few 3, solo 2, unhurt 5", "left halfway, he died: over")
    -- The last boss alone; but in the north of Dire Maul to leave the others alive is the hard way.
    With(w, 0)
    Through(w, "run:1603", #w.ns.Dungeons.Get("run:1603").bosses)
    Out(w)
    same(Has(w), "few 3, solo 2, unhurt 5", "only the last boss: nothing")
    Through(w, "run:815", #w.ns.Dungeons.Get("run:815").bosses)
    Out(w)
    same(Has(w), "few 4, solo 3, unhurt 5 (1)", "the tribute of Dire Maul North")
    Fine(w, "dungeons")
    -- It is all there after the next login.
    local had = Has(w)
    w = w.again(nil, 86400).ready()
    w.pass(30)
    same(Has(w), had, "after the next login")
end

-- One for lower levels counts for nobody who has outgrown it, nor for whom he takes along; for those it is meant for it counts
-- in a row, but not among those of level 60.
do
    local w = New(60)
    Through(w, "run:808")                       -- Zul'Farrak ends at 54
    Out(w)
    same(Has(w), "", "Zul'Farrak at 60: nothing")
    w = New(48)
    Through(w, "run:808")
    Out(w)
    same(Has(w), "unhurt 1 (1)", "at 48: in a row")
    w.pass(86400)
    With(w, 1, 60)
    Through(w, "run:808")
    Out(w)
    same(Has(w), "unhurt 1 (1)", "with one of level 60 along: no more of it")
    With(w, 1, 54)
    Through(w, "run:808")
    Out(w)
    same(Has(w), "unhurt 2 (2)", "with one of 54, the same day: the other one had not counted")
    With(w, 0)
    Through(w, "run:811")                       -- Blackrock Depths begins at 52
    Out(w)
    same(Has(w), "few 1, solo 1, unhurt 3 (3)", "one he is too low for yet: it counts all the more")
    Fine(w, "levels")
end

------------------------------------------------------------------ raids

-- The Barrow Deeps, ten players at the most, nine bosses.
local DEEPS = "run:3052"
do
    local w = New()
    local bosses = #w.ns.Dungeons.Get(DEEPS).bosses
    With(w, 9)
    Through(w, DEEPS, 1, 4)
    Out(w)
    w.pass(80000)
    Through(w, DEEPS, 5, bosses)
    Out(w)
    same(Has(w), ("wipeless 1, standing %d, heads %d"):format(bosses, bosses), "cleared over two evenings without a wipe")
    -- The next week, with one, on the first of them.
    w.pass(7 * 86400)
    Through(w, DEEPS, 1, 4, function(place, boss)
        if place == 3 then w.boss(boss.id > 0 and boss.id or 9000 + place, boss.name, 60, 30) end
        w.game.fallen = place == 4 and { [MATES[1]] = true, [MATES[2]] = true } or nil
    end)
    Out(w)
    w.pass(80000)
    w.game.fallen = nil
    Through(w, DEEPS, 5, bosses)
    Out(w)
    same(Has(w), ("wipeless 1, standing %d, heads %d"):format(2 * bosses - 1, bosses), "a wipe the day before counts")
    -- Five of them; and once more, but six for a while.
    w.pass(7 * 86400)
    With(w, 4)
    Through(w, DEEPS)
    Out(w)
    same(Has(w), ("wipeless 2, half 1, standing %d, heads %d"):format(3 * bosses - 1, bosses), "with half of the players")
    w.pass(7 * 86400)
    Through(w, DEEPS, nil, nil, function(place) if place == 2 then With(w, 5) elseif place == 3 then With(w, 4) end end)
    Out(w)
    same(Has(w), ("wipeless 3, half 1, standing %d, heads %d"):format(4 * bosses - 1, bosses), "one more for a while: not half")
    -- Only the last bosses of it, where others have cleared the rest: not half of it.
    w.pass(7 * 86400)
    With(w, 9)
    Through(w, DEEPS, bosses - 1)
    Out(w)
    same(Has(w), ("wipeless 3, half 1, standing %d, heads %d"):format(4 * bosses + 1, bosses), "two bosses alone: no clear of a raid")
    Fine(w, "raids")
end

------------------------------------------------------------------ random ones

-- Runs as they stand in his log, put there as they come; and all of it counted a second time, run by run.
local Random = math.random
local DUNGEONS = { "run:797", "run:816", "run:1603", "run:811", "run:812", "run:813", "run:814", "run:815", "run:837", "run:808", "run:809",
    "run:810", "run:798" }
local RAIDS = { DEEPS, "run:2981", "run:838" }
local function Entry(w, at, last)
    -- Now and then the same one once more.
    local key = last and Random(3) == 1 and last or Random(3) == 1 and RAIDS[Random(#RAIDS)] or DUNGEONS[Random(#DUNGEONS)]
    local raid = w.ns.Dungeons.Get(key).raid == true
    local its = w.ns.Dungeons.Get(key)
    local run = { map = its.map, at = at, till = at + 3600, day = w.ns.Game.DayOf(at), inside = 3600, level = Random(4) == 1 and 52 or 60,
        many = raid and Random(its.many) or Random(5), kills = {}, tries = {}, deaths = Random(3) == 1 and Random(3) or 0 }
    if Random(6) > 1 then run.high, run.fell = math.max(run.level, Random(50, 60)), Random(3) == 1 and Random(4) or 0 end
    if run.many == 1 and run.high then run.high = run.level end
    local from, to = 1, #its.bosses
    if Random(4) == 1 then to = Random(#its.bosses) end
    if Random(4) == 1 then from = Random(to) end
    for place = from, to do
        local boss = its.bosses[place]
        if boss.id > 0 and not (boss.extra and Random(2) == 1) then
            run.kills[#run.kills + 1] = { boss.id, place * 120, Random(2) == 1 or nil }
        end
    end
    if Random(4) == 1 then run.tries[1] = { its.bosses[1].id, 60, 40 } end
    -- Who was with him; whether they were a group of the guild; and what it gave.
    for n = 1, #MATES do
        if run.many > 1 and Random(4) == 1 then
            run.with = run.with or {}
            run.with[#run.with + 1] = n
        end
    end
    run.guild = run.with and #run.with > 1 and Random(2) == 1 or nil
    if Random(3) > 1 then run.coins, run.worth = Random(0, 90000), Random(0, 90000) end
    if Random(3) == 1 then run.xp = Random(5000) end
    if Random(3) == 1 then run.loot = { 13141, Random(2) == 1 and 13142 or nil } end
    return run, key
end
-- What counts, in a plainer way: a dungeon by dungeon, a raid's week by the days since its first evening.
local function Plain(w)
    local D, sum, few, solo, row = w.ns.Dungeons, { few = 0, solo = 0, unhurt = 0, wipeless = 0, half = 0, standing = 0 }, {}, {}, 0
    local runs = w.ns.char.runs
    local function Killed(run, key)
        local dead, usual, last = {}, 0, false
        for _, kill in ipairs(run.kills) do
            local boss = D.Boss(kill[1])
            if boss.of.key == key and not dead[boss.place] then
                dead[boss.place] = true
                if not boss.extra then usual = usual + 1 end
                last = last or boss.last == true
            end
        end
        return usual, last, dead
    end
    for n, run in ipairs(runs) do
        local keys = {}
        for _, kill in ipairs(run.kills) do keys[D.Boss(kill[1]).of.key] = true end
        local high = run.high or run.many == 1 and run.level or nil
        for key in pairs(keys) do
            local its = D.Get(key)
            local usual, last = Killed(run, key)
            if its.raid then
                for _, kill in ipairs(run.kills) do sum.standing = sum.standing + (kill[3] and 1 or 0) end
                if last then
                    -- All evenings of this week before it in which nothing died that died later on.
                    local _, _, gone = Killed(run, key)
                    local wipes, most, bosses = #run.tries, run.many, usual
                    for i = n - 1, 1, -1 do
                        local other = runs[i]
                        if other.map == run.map then
                            if w.ns.Game.WeekOf(other.at) ~= w.ns.Game.WeekOf(run.at) then break end
                            local many, _, dead = Killed(other, key)
                            local twice = false
                            for place in pairs(dead) do twice = twice or gone[place] end
                            if twice then break end
                            for place in pairs(dead) do gone[place] = true end
                            wipes, most, bosses = wipes + #other.tries, math.max(most, other.many), bosses + many
                        end
                    end
                    if bosses >= its.usual / 2 then
                        sum.wipeless = sum.wipeless + (wipes == 0 and 1 or 0)
                        sum.half = sum.half + (most <= its.many / 2 and 1 or 0)
                    end
                end
            elseif high and last and (usual >= its.usual / 2 or its.tribute) and high <= its.high and its.low >= 52 then
                few[key], solo[key] = few[key] or run.many <= 3, solo[key] or run.many == 1
            end
        end
    end
    local counted = {}
    for _, one in ipairs(w.ns.RunTotals.Runs()) do
        local run = one.run
        local its, high = one.key and D.Get(one.key), run.high or run.many == 1 and run.level or nil
        if its and not its.raid and high and high <= its.high and run.fell then
            local usual, last = Killed(run, one.key)
            if run.fell > 0 or run.deaths > 0 then
                row = 0
            elseif last and (usual >= its.usual / 2 or its.tribute) and not counted[run.day .. one.key] then
                row, counted[run.day .. one.key] = row + 1, true
                sum.unhurt = math.max(sum.unhurt, row)
            end
        end
    end
    for _, on in pairs(few) do sum.few = sum.few + (on and 1 or 0) end
    for _, on in pairs(solo) do sum.solo = sum.solo + (on and 1 or 0) end
    return sum, row
end
-- The same of what adds up, and of the best there was: nothing of a dungeon that somebody of the group had outgrown, but for
-- how many different ones he has cleared, and what it gave.
local function Adds(w)
    local D = w.ns.Dungeons
    local sum = { cleared = 0, kinds = 0, flawless = 0, full = 0, day = 0, guildruns = 0, people = 0 }
    local best = { gold = 0, bosses = 0, loot = 0, day = 0, streak = 0, xp = 0 }
    local kinds, days, all, met, row, counted = {}, {}, {}, {}, 0, {}
    local function Silver(copper) return ((copper or 0) + 50) // 100 * 100 end
    -- How many of a list there are, whose names are its keys.
    local function Many(list)
        local many = 0
        for _ in pairs(list or {}) do many = many + 1 end
        return many
    end
    for _, one in ipairs(w.ns.RunTotals.Runs()) do
        local run, parts = one.run, {}
        for _, kill in ipairs(run.kills) do
            local boss = D.Boss(kill[1])
            local part = parts[boss.of.key] or { dead = 0 }
            parts[boss.of.key] = part
            part.dead = part.dead + (boss.extra and 0 or 1)
            if boss.last then part.took = kill[2] end
        end
        local function Low(key) return math.max(run.high or 0, run.level) > D.Get(key).high end
        for key, part in pairs(parts) do
            local its = D.Get(key)
            if part.took then
                if not its.raid then kinds[key] = true end
                if not Low(key) then
                    days[run.day], all[run.day] = days[run.day] or {}, all[run.day] or {}
                    all[run.day][key] = true
                    if not its.raid then
                        sum.cleared = sum.cleared + 1
                        days[run.day][key] = true
                    end
                    if its.tribute or part.dead * 2 >= its.usual then best.fastest = math.min(best.fastest or part.took, part.took) end
                end
            end
        end
        local own = one.key and parts[one.key]
        if own and own.took and not Low(one.key) then
            local its = D.Get(one.key)
            sum.guildruns = sum.guildruns + (run.guild and 1 or 0)
            for _, n in ipairs(run.with or {}) do met[n] = true end
            if not its.raid then
                sum.flawless = sum.flawless + (run.deaths == 0 and 1 or 0)
                sum.full = sum.full + (own.dead >= its.usual and 1 or 0)
            end
        end
        if not (one.key and Low(one.key)) then
            best.bosses = math.max(best.bosses, #run.kills)
            if run.deaths > 0 then
                row = 0
            elseif own and own.took and not counted[run.day .. one.key] then
                row, counted[run.day .. one.key] = row + 1, true
                best.streak = math.max(best.streak, row)
            end
        end
        best.gold, best.xp = math.max(best.gold, Silver(run.coins) + Silver(run.worth)), math.max(best.xp, run.xp or 0)
        best.loot = math.max(best.loot, #(run.loot or {}))
    end
    sum.kinds, sum.people = Many(kinds), Many(met)
    for day in pairs(days) do sum.day, best.day = math.max(sum.day, Many(days[day])), math.max(best.day, Many(all[day])) end
    return sum, best
end
-- What stands at his feet on the page Career: a figure and its word, of the six it has room for.
local Letters = dofile("tests/read_window.lua").Plain
local BEST = { { "fastest", "Fastest clear" }, { "gold", "Gold in one run" }, { "bosses", "Bosses in one run" }, { "loot", "Items in one run" },
    { "day", "Cleared in a day" }, { "streak", "Deathless streak" }, { "xp", "Experience in one run" } }
local function Best(w)
    w.ns.OpenPlace("run:808")
    w.ns.Page("career")
    w.ns.Redraw()
    local list = {}
    for _, cell in ipairs(w.ns.CareerPve.Parts().facts.cells) do
        if cell:IsVisible() then list[#list + 1] = cell.word.text .. " " .. Letters(cell.figure.text) end
    end
    return table.concat(list, ", ")
end
local function Wanted(w, best)
    local list = {}
    for _, its in ipairs(BEST) do
        local figure = best[its[1]] or 0
        if figure > 0 and #list < 6 then
            list[#list + 1] = its[2] .. " " .. (its[1] == "fastest" and w.ns.RunText.Clock(figure)
                or its[1] == "gold" and Letters(w.ns.Look.Gold(figure)) or w.ns.Thousands(figure))
        end
    end
    return table.concat(list, ", ")
end
local some = {}
for play = 1, tonumber(arg[3]) or 40 do
    math.randomseed(play)
    local w = New()
    local at, last = w.server - 60 * 86400, nil
    for i, name in ipairs(MATES) do w.ns.char.met[i] = { name = name, class = CLASSES[i], last = at } end
    for _ = 1, Random(5, 40) do
        at = at + Random(4) * (play % 2 == 0 and 30000 or 8000)
        w.ns.char.runs[#w.ns.char.runs + 1], last = Entry(w, at, last)
    end
    w.ns.Runs.Turned()
    w.ns.Changed()
    w.pass(3)
    local want, row = Plain(w)
    for key, figure in pairs(want) do
        same(w.ns.Challenges.Figure(key), figure, "random play " .. play .. ": " .. key)
        some[key] = math.max(some[key] or 0, figure)
    end
    same(w.ns.Challenges.Now(w.ns.Challenges.Get("unhurt")), row, "random play " .. play .. ": in a row now")
    local sum, best = Adds(w)
    for key, figure in pairs(sum) do
        same(w.ns.Challenges.Figure(key), figure, "random play " .. play .. ": " .. key)
        some[key] = math.max(some[key] or 0, figure)
    end
    same(Best(w), Wanted(w, best), "random play " .. play .. ": the best there was")
    for key, figure in pairs(best) do some["best " .. key] = math.max(some["best " .. key] or 0, figure) end
    Fine(w, "random play " .. play)
end
for key, most in pairs(some) do check(most > 0, "random plays: enough of " .. key) end

print(("pvp trials: %s"):format(failed == 0 and "ok (" .. count .. " checks)" or failed .. " of " .. count .. " FAILED"))
if failed > 0 then os.exit(1) end
