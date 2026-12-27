-- The PVE tab of KinetixPVPForever's window: gold as the game writes it; the game's settings and the alerts there; what he
-- picked is there again after the next login; how far he is with each attunement, whatever of it is done; what all that comes
-- to at the others; and that what the pages say adds up, for runs made up at random. Every word on its pages, and that all
-- stands where it should, is tour_test.lua's. Every name in it but the game's own is made up.
-- usage (from the project's folder): lua tests/pve_test.lua KinetixPVPForever [stop|-] [how many random logs] [seed]
local C = dofile("tests/company.lua")("pvp pve tab")
local check, same, Read = C.check, C.same, C.Read
local Seen, Scenes, Boxes = Read.Seen, dofile("tests/scenes.lua"), dofile("tests/boxes.lua")
local LOGS, SEED = tonumber(arg[3]) or 24, tonumber(arg[4]) or 1

local function Char(w) return w.env.KinetixPVPForeverChar end
-- What is wrong with where things stand, and what was cut short.
local function Stands(w, what)
    C.Come(w)
    local at = C.Places(w)
    if at.wrong[1] then same(table.concat(at.wrong, "; "), "", "out of place: " .. what) end
    if at.cut[1] then same(table.concat(at.cut, "; "), "", "cut short: " .. what) end
end
local function Go(w, page, here)
    if page:find("^run:") then w.ns.OpenPlace(page) else w.ns.Page(page, "pve", here) end
    w.ns.Redraw()
    C.Come(w)
    return Seen(w)
end
local function Fine(w, what)
    same(#w.errors .. " " .. #w.blocked .. " " .. (Char(w).refused and "refused" or ""), "0 0 ", "nothing red: " .. what)
end

-- A click on what stands under the player opens the page that has all of it: the item level the gear, bosses and what he
-- cleared the Career.
do
    local w = Scenes.runs(C.addonDir)
    for words, page in pairs({ ["Item level 61"] = "gear", ["236 {bosses}"] = "career", ["142 {dungeons cleared}"] = "career" }) do
        Go(w, "summary")
        local plain = words:gsub("[{}]", "")
        check(Seen(w).Has(words:match("^[^{]+[^{ ]")), "it stands there: " .. plain)
        Seen(w).Click(words:match("^[^{]+[^{ ]"))
        same(Read.Where(w), "pve " .. page, "a click on " .. plain)
        if page == "career" then
            w.ns.Back()
            same(Read.Where(w), "pve summary", "and back from it")
        end
    end
    Fine(w, "the clicks under him")
end

------------------------------------------------------------------ gold

-- So much copper as the game writes it: each number with its coin, the two largest of them, none for what there is none of;
-- and with letters where the game's colorblind mode is on, as the game does it then.
do
    local w = Scenes.runs(C.addonDir)
    local Gold, SIGN = w.ns.Look.Gold, "%s|TInterface\\MoneyFrame\\UI-%sIcon:0:0:2:0|t"
    same(Gold(163600), SIGN:format(16, "Gold") .. " " .. SIGN:format(36, "Silver"), "the game's own coins, gold and silver")
    same(Gold(3456), SIGN:format(34, "Silver") .. " " .. SIGN:format(56, "Copper"), "and silver and copper")
    local AMOUNTS = { { 0, "0c" }, { 0.4, "0c" }, { 1, "1c" }, { 99, "99c" }, { 100, "1s" }, { 109, "1s 9c" }, { 9999, "99s 99c" },
        { 9999.6, "1g" }, { 10000, "1g" }, { 10049, "1g" }, { 10050, "1g 1s" }, { 163600, "16g 36s" }, { 999949, "99g 99s" },
        { 999950, "100g" }, { 1234999, "123g" }, { 1235000, "124g" }, { 12345678, "1,235g" } }
    for _, its in ipairs(AMOUNTS) do same(Read.Plain(Gold(its[1])), its[2], its[1] .. " copper") end
    local function Words()
        local list = {}
        for _, page in ipairs({ "summary", "history", "career", "run:1603" }) do
            Go(w, page)
            Stands(w, "in colorblind mode or not, " .. page)
            for _, line in ipairs(C.Places(w).pieces) do
                if line.seen and line.r.text and line.r.text:find("%d") then list[#list + 1] = line.r.text end
            end
        end
        local plain = {}
        for i, words in ipairs(list) do plain[i] = Read.Plain(words) end
        table.sort(plain)
        return table.concat(list, "\n"), table.concat(plain, "\n")
    end
    local coins, amounts = Words()
    w.game.settings.colorblindMode = { "1", "0" }
    local letters, same_ = Words()
    check(coins:find("|TInterface", 1, true) ~= nil and not letters:find("|T", 1, true), "letters in colorblind mode, coins else")
    same(same_, amounts, "and the same amounts")
    w.game.settings.colorblindMode = { "0", "0" }
    same((Words()), coins, "coins again")
    Fine(w, "gold")
end

------------------------------------------------------------------ the settings

-- All the game's settings as words; which of them are others now.
local function Settings(w)
    local list = {}
    for name, its in pairs(w.game.settings) do
        local bits = {}
        for i, on in pairs(its.bits or {}) do bits[#bits + 1] = i .. tostring(on) end
        table.sort(bits)
        list[name] = tostring(its[1]) .. table.concat(bits)
    end
    return list
end
local function Changed(was, now)
    local list = {}
    for name, words in pairs(now) do if was[name] ~= words then list[#list + 1] = name end end
    table.sort(list)
    return table.concat(list, " ")
end

do
    local w = C.World(C.addonDir, { game = { level = 60 } }):load():ready()
    -- The game's settings are the same ones in both tabs, but for the raid frames, which stand here alone (keys_test.lua clicks
    -- each of them).
    local function Heals() return Go(w, "settings", { part = "game", group = "group" }) end
    local first, heals = Settings(w), Heals().Box("Incoming heals")
    local function Click(at)
        at.Click("Incoming heals")
        C.Come(w)
    end
    Click(Seen(w))
    same(Changed(first, Settings(w)) .. " " .. tostring(Seen(w).Box("Incoming heals") ~= heals), "raidFramesDisplayIncomingHeals true",
        "a click changes that one alone")
    Click(Seen(w))
    same(Changed(first, Settings(w)), "", "and back")
    -- A profile keeps the settings of both tabs, whichever is in view.
    local function Profile(name)
        -- The one not in use has the button.
        local at = Go(w, "settings", { part = "profiles" })
        check(at.Row("Use it").its.name == name or at.Right():find("\n" .. name .. " | Use it", 1, true), "the button is that of " .. name)
        at.Click("Use it")
        C.Come(w)
        same(w.ns.Profiles.Used(), name, "a click on the profile " .. name)
    end
    Click(Heals())
    w.env.C_CVar.SetCVar("TargetPriorityPvp", "3")
    w.pass(0.5)
    Profile("PVP")
    Click(Heals())
    w.env.C_CVar.SetCVar("TargetPriorityPvp", "1")
    w.pass(0.5)
    Profile("PVE")
    same(tostring(Heals().Box("Incoming heals") ~= heals) .. " " .. w.game.settings.TargetPriorityPvp[1], "true 3",
        "a profile brings back those of both tabs")
    -- The alerts for dungeons and for raids.
    for _, its in ipairs({ { "raid", "dungeon" }, { "dungeon", "raid" } }) do
        Boxes.Click(w, its[1])
        same(tostring(w.ns.db.quiet[its[1]]) .. " " .. tostring(w.ns.db.quiet[its[2]]) .. " " .. Boxes.State(w, its[1]), "true nil off",
            "no more alerts: " .. its[1])
        Boxes.Click(w, its[1])
        same(tostring(w.ns.db.quiet[its[1]]) .. " " .. Boxes.State(w, its[1]), "nil on", "and again: " .. its[1])
    end
    Fine(w, "the settings")
end

------------------------------------------------------------------ what he picked stays

-- All that this tab keeps is still there after the next login, and nothing the other one or his profiles keep is written over:
-- the role picked on Gear once had the name under which his specialization stands, by which the profiles know their bars.
do
    local w = Scenes.runs(C.addonDir)
    Go(w, "gear")
    local first = w.ns.UpgradesPve.Role()
    local other = first == "Tank" and "Damage" or "Tank"
    same(tostring(Char(w).role), "nil", "none picked yet")
    Seen(w).Click(other)
    Go(w, "groups")
    w.ns.DungeonGroups.Turn("run:797")
    Go(w, "attune")
    local used, kinds = w.ns.Profiles.Used(), {}
    for key, value in pairs(Char(w)) do kinds[key] = type(value) end
    local next = w.again({}, 3600).ready()
    same(next.ns.Pve(), true, "the tab he left it in")
    same(next.ns.UpgradesPve.Role(), other, "the role he picked")
    same(tostring(Char(next).spec), tostring(next.game.spec), "his specialization is one of the game's")
    same(next.ns.Profiles.Used(), used, "the same profile")
    same(#Char(next).runs, #Char(w).runs, "his runs")
    for key, value in pairs(Char(next)) do
        if kinds[key] then same(type(value), kinds[key], "saved as " .. key) end
    end
    Go(next, "gear")
    same(next.ns.Column.Parts().list.picked, other, "and it is lit on Gear")
    Fine(next, "the next login")
end

------------------------------------------------------------------ the attunements

-- Whatever of its steps is done, in his log or neither: what the page shows holds together.
do
    math.randomseed(SEED)
    for n = 1, 60 do
        local side = n % 2 == 0 and "Alliance" or "Horde"
        local w = C.World(C.addonDir, { game = { level = 60, faction = side, items = {}, finished = {}, taken = {} } }):load():ready()
        local g, Attunements = w.game, w.ns.Attunements
        g.taken = g.taken or {}
        local raw = {}
        for place, its in ipairs(Attunements.LIST) do
            local steps = its.sides[side == "Alliance" and 2 or 1]
            local last = steps[1] and steps[#steps].stage or 0
            local far = math.random(0, last)
            raw[place] = {}
            for i, step in ipairs(steps) do
                local id = step.quests and step.quests[math.random(#step.quests)]
                local chance = math.random()
                if step.stage < far and chance < 0.8 or step.stage == far and chance < 0.5 then
                    if id then g.finished[id] = true elseif step.item then g.items[step.item] = 1 end
                    raw[place][i] = (id or step.item) and "done" or nil
                elseif step.stage == far and id and chance < 0.8 then
                    g.taken[id] = { math.random(0, 14), 15 }
                    raw[place][i] = "log"
                end
            end
            if its.item and math.random() < 0.15 then g.items[its.item] = 1 end
        end
        local seen = 0
        for place, its in ipairs(Attunements.LIST) do
            local sum, what = Attunements.State(its), ("attunements %d, %s, %d"):format(n, side, place)
            local count, open, was = { done = 0, log = 0, next = 0, later = 0 }, nil, 0
            local order = { done = 1, log = 2, next = 2, later = 3 }
            for i, one in ipairs(sum.steps) do
                count[one.state] = count[one.state] + 1
                if raw[place][i] == "done" then same(one.state, "done", what .. ": a step that is done, step " .. i) end
                if raw[place][i] == "log" and not sum.had then
                    check(one.state == "log" or one.state == "done", what .. ": one in his log, step " .. i)
                end
                if one.state == "log" or one.state == "next" then
                    check(not open or open == one.step.stage, what .. ": he is at one stage alone")
                    open = one.step.stage
                end
                if i > 1 and sum.steps[i - 1].step.stage < one.step.stage then
                    check(was <= order[one.state], what .. ": none open before one that is done")
                    was = 0
                end
                was = math.max(was, order[one.state])
            end
            same(sum.done, count.done, what .. ": as many as are done")
            same(sum.of, #sum.steps, what .. ": of all")
            if sum.had then same(sum.done, sum.of, what .. ": who has it has done all of it") end
            check((sum.now ~= nil) == (sum.done < sum.of), what .. ": where he is now")
            if sum.of > 0 and (not its.later or sum.begun) then seen = seen + 1 end
        end
        same(#Attunements.All(), seen, "as many are shown")
        if n <= 14 then
            Go(w, "attune")
            local rows = 0
            Seen.Each(w, function(row) rows = rows + (row.frame.its.Click and 1 or 0) end)
            same(rows, seen, "a row for each")
            for _, sum in ipairs(Attunements.All()) do
                local name = Attunements.Name(sum.its, true)
                local at = Seen.To(w, name)
                local right = sum.had and "" or sum.begun and (" | %d of %d"):format(sum.done, sum.of) or " | " .. sum.of
                same(at.Row(name) and table.concat({ name, right }), Seen.Whole(w):match("\n(" .. name:gsub("%p", "%%%0") .. "[^\n]*)"),
                    ("attunements %d, %s: how far with %s"):format(n, side, name))
                at.Click(name)
                Stands(w, ("attunements %d, %s, %s"):format(n, side, name))
                local left = Seen(w).Left()
                check(left:find(sum.had and "Done" or ("%d | of | %d | step"):format(sum.done, sum.of), 1, true),
                    ("attunements %d, %s, %s at the left: %s"):format(n, side, name, left))
            end
            Fine(w, "attunements " .. n)
        end
    end
end
-- The one to begin with: the one he is in the middle of; else the one he is the nearest to by his level.
do
    local function First(level, side, game)
        game = game or {}
        game.level, game.faction = level, side
        local w = C.World(C.addonDir, { game = game }):load():ready()
        return Go(w, "attune").Left():match("^[^\n]*")
    end
    same(First(60, "Horde"), "Onyxia's Lair", "at the highest level: the raid's")
    same(First(27, "Horde"), "City of Dalaran", "the nearest one, though it is not for his level yet")
    same(First(12, "Alliance"), "Scarlet Monastery", "for the Alliance there is none of Dalaran's")
    same(First(45, "Alliance"), "Zul'Farrak", "of those for his level the highest")
    same(First(60, "Horde", { finished = { [838] = true, [5098] = true } }), "Scholomance", "the one he is in the middle of")
end

------------------------------------------------------------------ a dungeon's upgrades

-- So many upgrades as All dungeons tells of each, and what is under the pointer there and on the Summary, where the raids are,
-- are on its page, every piece once, whoever has it: in the two halves of one, too, and for whoever wears little or much. It
-- tells none of those whose level he has long left behind, or is far from yet.
do
    local WORN = { 16866, 16861, 16867, 16868, 16864, 16865, 16862, 16863, 17076 }
    for _, its in ipairs({ { "WARRIOR", 60, false }, { "WARRIOR", 60, true }, { "PRIEST", 60, false }, { "HUNTER", 41, false } }) do -- in parts
        local worn = {}
        for i, slot in ipairs(its[3] and { 1, 9, 3, 7, 6, 10, 8, 5, 16 } or {}) do worn[slot] = WORN[i] end
        local w = C.World(C.addonDir, { game = { class = its[1], level = its[2], worn = worn } }).load().ready()
        Go(w, "dungeons")
        w.pass(3)
        w.ns.Redraw()
        local ns, told, under, sum = w.ns, {}, {}, 0
        for line in Seen.Whole(w):gmatch("[^\n]+") do
            local name, many = line:match("^(.-) | (%d+)$")
            if name then told[name] = tonumber(many) end
        end
        for _, page in ipairs({ "dungeons", "summary" }) do
            Go(w, page)
            for line in Seen.Tips(w):gmatch("[^\n]+") do
                local name, many = line:match("^(.-) / .*Upgrades for you = (%d+)")
                if name then under[name] = tonumber(many) end
            end
        end
        for _, place in ipairs(ns.Dungeons.LIST) do
            Go(w, "dungeon", { place = place.key, all = true })
            local there, many = {}, 0
            local name, whole = ns.Dungeons.Name(place.key, true), ns.Dungeons.Name(place.key)
            for line in Seen.Tips(w):gmatch("[^\n]+") do
                for piece in line:gmatch("/ ([^/=]+) = Upgrade") do
                    if not there[piece] then there[piece], many = true, many + 1 end
                end
            end
            local what = ("%s of level %d, %s: "):format(its[1], its[2], name)
            if under[whole] then
                same(under[whole], many, what .. "under the pointer")
                sum = sum + 1
            else
                check(many == 0 or place.high < its[2] - 5 or place.low > its[2], what .. many .. " on its page, none told")
            end
            if not place.raid and its[2] >= place.low then same(told[name], under[whole], what .. "in the list as under the pointer") end
        end
        check(sum >= 5, "there are some with upgrades in the list: " .. sum)
        Fine(w, "the upgrades of each")
    end
end

-- A run through both halves of Stratholme: one run, named for the half where more bosses died, with the other told beside it;
-- under the pointer both in the order he came to them, and every boss with the time it took until then; each cleared once.
do
    local w = C.World(C.addonDir, { game = { class = "WARRIOR", level = 60 } }).load().ready()
    w.dungeon(329)
    w.casts()
    for _, key in ipairs({ "run:816", "run:1603" }) do
        for _, boss in ipairs(w.ns.Dungeons.Get(key).bosses) do
            if not boss.extra then w.boss(boss.id, boss.name, 60) end
        end
    end
    w.pass(5)
    w.earns(120000)
    w.out()
    w.pass(5)
    local at = Go(w, "history")
    same(at.Left(), "Stratholme Main Gate | 8:13 PM, 7:00\nCleared | and Strat Service\n12g gold", "the run at the left")
    same(Seen.Whole(w), "Thursday, December 17\nStrat Main | cleared | 12g", "a row for it")
    local both = at.Tip("Strat Main", 1)
    same(both, "Stratholme Main Gate / When = 8:00 PM to 8:13 PM / Stratholme Main Gate = cleared / Stratholme Service "
        .. "Gate = cleared / The Unforgiven = 1:00 / Hearthsinger Forresten = 2:00 / Timmy the Cruel = 3:00 / Malor the Zealous = 4:00 / "
        .. "Cannon Master Willey = 5:00 / Archivist Galford = 6:00 / Balnazzar = 7:00 / Baroness Anastari = 8:00 / Nerub'enkan = 9:00 / "
        .. "Maleki the Pallid = 10:00 / Magistrate Barthilas = 11:00 / Ramstein the Gorger = 12:00 / Baron Rivendare = 13:00",
        "under the pointer both of them, and all their bosses")
    Stands(w, "a run through both halves")
    for place, words in pairs({ ["run:816"] = "‹ History\nStratholme Main Gate\n1 | cleared\n7:00 best time\nYour run › | I'm up for it",
        ["run:1603"] = "‹ History\nStratholme Service Gate\n1 | cleared\n6:00 best time\nYour run › | I'm up for it" }) do
        Go(w, "history")
        same(Go(w, place).Left(), words, "the page of " .. place)
    end
    same(Go(w, "career").Left(), "2 | dungeons cleared", "the Career counts two")
    Fine(w, "a run through both halves")
end

------------------------------------------------------------------ what is told to the others

local OLD = dofile("tests/older.lua")("1.2.0")
do
    local net, odoba, grim, zul = C.Guild(function(net, w)
        local g = w.game
        g.gearLevel, g.role = 61.4, "TANK"
        g.stats = { [1097] = "31", [6145] = "9", [1098] = "2", [927] = "5", [377] = "2", [932] = "50" }
        g.items = { [11000] = 1, [7146] = 1 }
        g.finished = { [98325] = true, [4903] = true, [4941] = true, [5096] = true }
        g.taken = { [4974] = { 0, 1 } }
        g.saves = { { map = 3052, left = 3 * 86400, dead = { Chillhowl = true, Amethrax = true }, bosses = { "Chillhowl",
            "Khalith the Dreadspinner", "Amethrax", "Ravus and Darlissa", "Elder Tangleclaw", "Well of Sorrow", "Del'lynar Songwood",
            "Sonya Darkhallow", "Umbrinoth" } } }
        -- One with 1.2.0 is there too, where it is to be had.
        if OLD then net.add("Thrallin", { total = 9000, class = "WARLOCK", raceID = 2 }, true, OLD) end
    end)
    C.Pass(net, 60)
    local function Same(w, what)
        local mine, pve = odoba.ns.SharePve.Mine(), (w.ns.char.people["Odoba Madeup"] or {}).pve
        check(pve ~= nil, what .. ": known")
        if not pve then return end
        same(pve.level .. " " .. pve.plays, mine.level .. " " .. mine.plays, what .. ": his gear and what he plays")
        for place in ipairs(odoba.ns.Attunements.LIST) do
            same(tostring(pve.keys[place]), tostring(mine.keys[place]), what .. ": attunement " .. place)
        end
        for _, its in ipairs(odoba.ns.Dungeons.LIST) do
            local got, want = pve.raids[its.key], mine.raids[its.key]
            same(got and ("%d %d %s"):format(got.killed, got.dead, tostring(got.reset and math.floor(got.reset / 3600 + 0.5))),
                want and ("%d %d %s"):format(want.killed, want.dead, tostring(want.reset and math.floor(want.reset / 3600 + 0.5))),
                what .. ": " .. its.name)
        end
        for _, feat in ipairs(odoba.ns.Challenges.Trials()) do
            same(pve.feats[feat.key] or 0, odoba.ns.Challenges.Figure(feat.key), what .. ": the challenge " .. feat.key)
        end
    end
    Same(grim, "told at login")
    local mine = odoba.ns.SharePve.Mine()
    same(("%d %s %s %s %d %d"):format(mine.level, tostring(mine.keys[1]), tostring(mine.keys[4]), tostring(mine.keys[8]),
        mine.raids["run:838"].killed, mine.raids["run:3052"].dead), "61 3 true true 1 2", "and that is what he has")
    if OLD then same(tostring(net.worlds[5].ns.char.people["Odoba Madeup"].pve), "nil", "a version before this one hears nothing of it") end
    -- One step more, and another boss: told anew after a while.
    odoba.game.finished[4974], odoba.game.taken[4974] = true, nil
    odoba.fire("QUEST_TURNED_IN", 4974, 0, 0)
    odoba.game.saves[1].dead["Elder Tangleclaw"] = true
    odoba.fire("UPDATE_INSTANCE_INFO")
    C.Pass(net, 320)
    same(odoba.ns.SharePve.Mine().keys[1] .. " " .. odoba.ns.SharePve.Mine().raids["run:3052"].dead, "4 3", "he is further")
    Same(zul, "told anew")
    -- What nobody would tell is not taken over, whatever it is.
    math.randomseed(SEED)
    local signs = { "R1", ";", ";", ",", ":", "x", "0", "1", "838", "3052", "61", "TD", "Z", "9999999999", "-4", "1e9", "%d", " ", "|c",
        "~", "999", ".5" }
    for n = 1, 400 do
        local words = { "R1;", tostring(math.random(0, 1)), ";" }
        for _ = 1, math.random(1, 60) do words[#words + 1] = signs[math.random(#signs)] end
        grim.ns.Share.ToAll((table.concat(words):sub(1, 240)))
        if n % 40 == 0 then C.Pass(net, 60) end
    end
    C.Pass(net, 300)
    local pve = odoba.ns.char.people["Grimtusk Madeup"].pve or { keys = {}, raids = {}, feats = {} }
    for place, far in pairs(pve.keys) do
        check(odoba.ns.Attunements.LIST[place] and (far == true or far >= 0 and far <= 300 and far % 1 == 0), "steps that can be: " .. tostring(far))
    end
    for key, raid in pairs(pve.raids) do
        check(odoba.ns.Dungeons.Get(key).raid and raid.killed <= 300 and raid.dead <= 300, "a raid that is one: " .. key)
    end
    check((pve.level or 0) <= 300 and not (pve.plays or ""):find("[^THD]"), "a level and roles that can be")
    for _, page in ipairs({ "people", "attune", "challenges", "groups" }) do
        Go(odoba, page)
        Stands(odoba, page .. " with what nobody would tell")
    end
    C.Fine(net, "what is told")
end

------------------------------------------------------------------ from a run to its group, and the greeting

do
    -- The names under a run lead to their group.
    local w = Scenes.runs(C.addonDir)
    Go(w, "history").Click("with Zulgar, Mortis and 2 more ›")
    C.Come(w)
    same(Read.Where(w) .. " " .. w.ns.Menu.At().here.list, "pve groups past", "the past groups")
    same(Seen(w).Left(), "7 | cleared together\nYour runs together › | Invite 2", "their group is the one at the left")
    local lit = {}
    for _, row in ipairs(Seen(w).Rows()) do if row.frame.its.lit then lit[#lit + 1] = row.words end end
    same(table.concat(lit, "; "), "Zulgar, Mortis, Kazgar and 1 more | 7 cleared", "and lit in the list")
    Stands(w, "a past group from the history")
    Fine(w, "a past group from the history")
end
do
    -- A group that lacks what he plays: he hears of it as he logs in.
    local net, odoba, grim, zul = C.Guild()
    net.logout(odoba)
    zul.ns.DungeonGroups.Role("H")
    net.unite(grim, zul)
    net.group({ grim, zul })
    C.Pass(net, 5)
    grim.ns.Queue.Look("run:797")
    C.Pass(net, 70)
    local next = net.again(odoba, 400, { role = "TANK" })
    next.ns.char.plays = "T"
    net.login(next)
    local got = "none"
    for _ = 1, 60 do
        C.Pass(net, 1)
        if C.Plain(Read.Alert(next)) ~= "none" then
            got = C.Plain(Read.Alert(next))
            break
        end
    end
    same(got, "Grimtusk +1 | need a tank and damage for | Scholomance | [Ask to join]", "the greeting")
    check(next.ns.Alerts.Parts().frame:IsVisible() and next.click(next.ns.Alerts.Parts().frame), "a click on it")
    C.Come(next)
    same(Read.Where(next), "pve groups", "leads to the groups for dungeons and raids")
    C.Fine(net, "the greeting")
end

------------------------------------------------------------------ runs made up at random

-- So many runs, one after another; and what they come to, counted here as they are made.
local DAY = 86400
local function Log(w, many)
    local ns, char = w.ns, Char(w)
    local list, want = ns.Dungeons.LIST, { runs = {}, of = {}, days = {} }
    local at = math.floor(w.server) - many * 40000 - 100000
    local function Of(key)
        want.of[key] = want.of[key] or { runs = 0, cleared = 0, deaths = 0, tries = 0, rep = 0, loot = 0, timed = 0, seconds = 0,
            golden = 0, gold = 0, kills = {}, lost = {} }
        return want.of[key]
    end
    -- The number of a fight that has none yet in the list: made up, and the addon told whose it is, as in the game.
    local function Number(place, boss)
        if boss.id > 0 then return boss.id end
        local id = 9000 + place.place * 50 + boss.place
        ns.Dungeons.Boss(id, boss.name, place.map)
        return id
    end
    for i = 1, many do
        local place = list[math.random(#list)]
        local alone = 0
        for _, its in ipairs(list) do if its.map == place.map then alone = alone + 1 end end
        at = at + math.random(300, 70000)
        local its = { place = place, at = at, kills = {}, dead = 0, of = 0, killed = 0, deaths = 0, wipes = 0, rep = 0, loot = 0,
            gold = 0 }
        local run = { map = place.map, name = "Nowhere", at = at, day = ns.Game.DayOf(at), level = 60, copy = 100 + i, many = place.many,
            role = ({ "TANK", "HEALER", "DAMAGER" })[math.random(4)] }
        local share, seconds = math.random(), 0
        for _, boss in ipairs(place.bosses) do
            if not boss.extra then its.of = its.of + 1 end
            local falls = math.random() < share
            if boss.last then falls = math.random() < 0.6 end
            if falls then
                seconds = seconds + math.random(20, 900)
                its.kills[#its.kills + 1] = { Number(place, boss), seconds }
                its.killed = its.killed + 1
                if not boss.extra then its.dead = its.dead + 1 end
                if boss.last then its.took = seconds end
                if math.random() < 0.3 then
                    run.tries = run.tries or {}
                    run.tries[#run.tries + 1] = { Number(place, boss), seconds - 10, math.random(1, 99) }
                    its.wipes = its.wipes + 1
                end
            end
        end
        run.kills = its.kills[1] and its.kills or math.random() < 0.5 and {} or nil
        its.pause = math.random() < 0.3 and math.random(1, 900) or 0
        its.spent = seconds + math.random(301, 2000)
        run.pause, run.till = its.pause > 0 and its.pause or nil, at + its.spent + its.pause
        run.inside = its.spent
        if math.random() < 0.6 then
            its.deaths = math.random(1, 9)
            run.deaths = its.deaths
        end
        if math.random() < 0.5 then
            its.rep = math.random(1, 1500)
            run.rep = { [529] = its.rep }
        end
        if math.random() < 0.4 then
            run.loot = {}
            for k = 1, math.random(1, 3) do run.loot[k] = 13141 end
            its.loot = #run.loot
        end
        if math.random() < 0.3 then run.xp = math.random(100, 90000) end
        its.xp, its.role = run.xp or 0, run.role
        -- One in four is from before gold was written down; and now and then there was none.
        if math.random() < 0.75 then
            run.coins = math.random() < 0.9 and math.random(0, 160000) or 0
            run.worth = math.random() < 0.8 and math.random(1, 900000) or nil
            its.golden, its.gold = true, ((run.coins + 50) // 100 + ((run.worth or 0) + 50) // 100) * 100
        end
        its.time = its.took or its.spent
        char.runs[#char.runs + 1] = run
        -- Without a kill nothing tells which part of a place with several it was.
        its.key = (its.dead + (its.killed > its.dead and 1 or 0) > 0 or alone == 1) and place.key or nil
        its.cleared = its.took ~= nil
        want.runs[i] = its
        if its.key then
            local sum = Of(its.key)
            sum.runs, sum.cleared = sum.runs + 1, sum.cleared + (its.cleared and 1 or 0)
            sum.deaths, sum.tries, sum.rep = sum.deaths + its.deaths, sum.tries + its.wipes, sum.rep + its.rep
            sum.loot, sum.gold, sum.golden = sum.loot + its.loot, sum.gold + its.gold, sum.golden + (its.golden and 1 or 0)
            if its.cleared and (place.tribute or its.dead * 2 >= its.of) then
                sum.timed, sum.seconds = sum.timed + 1, sum.seconds + its.took
                sum.best = math.min(sum.best or its.took, its.took)
            end
            for _, kill in ipairs(its.kills) do sum.kills[kill[1]] = (sum.kills[kill[1]] or 0) + 1 end
            for _, try in ipairs(run.tries or {}) do sum.lost[try[1]] = (sum.lost[try[1]] or 0) + 1 end
        end
        local day = want.days[#want.days]
        if not day or day.day ~= run.day then
            day = { day = run.day, runs = {}, bosses = 0, deaths = 0, rep = 0, loot = 0, time = 0, gold = 0, spent = 0, wipes = 0,
                cleared = 0 }
            want.days[#want.days + 1] = day
        end
        day.runs[#day.runs + 1] = its
        day.bosses, day.deaths, day.rep = day.bosses + its.killed, day.deaths + its.deaths, day.rep + its.rep
        day.loot, day.time, day.gold = day.loot + its.loot, day.time + its.time, day.gold + its.gold
        day.spent, day.wipes, day.cleared = day.spent + its.spent, day.wipes + its.wipes, day.cleared + (its.cleared and 1 or 0)
        at = run.till
    end
    -- All of it is behind him, however long it took.
    w.server = math.max(w.server, at + 3 * DAY)
    ns.RunTotals.Anew()
    ns.Changed()
    return want
end

local function Clock(seconds)
    if seconds >= 3600 then return ("%d:%02d:%02d"):format(seconds // 3600, seconds // 60 % 60, seconds % 60) end
    return ("%d:%02d"):format(seconds // 60, seconds % 60)
end
local function Thousands(n) return n < 1000 and tostring(n) or ("%d,%03d"):format(n // 1000, n % 1000) end
-- "12g 34s", each with the game's coin (Read.Plain): under a gold "34s 56c", from a hundred gold on without the silver.
local function Gold(copper)
    if copper >= 1000000 then return Thousands(math.floor(copper / 10000 + 0.5)) .. "g" end
    local unit, large, small = 1, "s", "c"
    if copper >= 10000 then unit, large, small = 100, "g", "s" end
    local all = math.floor(copper / unit + 0.5)
    if all == 10000 then return unit == 1 and "1g" or "100g" end
    if all < 100 then return all .. small end
    return all // 100 .. large .. (all % 100 > 0 and " " .. all % 100 .. small or "")
end
local function Join(cells)
    local list = {}
    for _, cell in ipairs(cells) do if cell and cell ~= "" then list[#list + 1] = cell end end
    return table.concat(list, " | ")
end

for n = 1, LOGS do
    math.randomseed(1000 * SEED + n)
    local w = C.World(C.addonDir, { game = { level = 60 } }):load():ready()
    local ns, what = w.ns, ("log %d of seed %d"):format(n, SEED)
    local want = Log(w, math.random(1, n % 4 == 0 and 60 or 12))

    -- The sums of each dungeon and raid.
    for _, place in ipairs(ns.Dungeons.LIST) do
        local got, its = ns.RunTotals.Of(place.key), want.of[place.key]
        check((got == nil) == (its == nil), what .. ": whether he was in " .. place.key)
        if got and its then
            local rep = 0
            for _, more in pairs(got.rep) do rep = rep + more end
            same(("%d %d %d %d %d %d %d %d %s"):format(got.runs, got.cleared, got.deaths, got.tries, rep, #got.loot, got.timed, got.seconds,
                tostring(got.best)), ("%d %d %d %d %d %d %d %d %s"):format(its.runs, its.cleared, its.deaths, its.tries, its.rep, its.loot,
                its.timed, its.seconds, tostring(its.best)), what .. ": the sums of " .. place.key)
        end
    end

    -- The page History: every line of it, and what each day comes to under the pointer.
    Go(w, "history")
    local lines, tips = {}, {}
    for d = #want.days, 1, -1 do
        local day = want.days[d]
        lines[#lines + 1] = ns.Dates.DayName(day.day)
        tips[#tips + 1] = Join({ ns.Dates.DayName(day.day), "Runs = " .. #day.runs, day.cleared > 0 and "Cleared = " .. day.cleared,
            "Time inside = " .. ns.Totals.Span(day.spent), day.gold > 0 and "Gold = " .. Gold(day.gold),
            day.wipes > 0 and "Wipes = " .. day.wipes }):gsub(" | ", " / ")
        for r = #day.runs, 1, -1 do
            local its = day.runs[r]
            lines[#lines + 1] = Join({ its.key and ns.Dungeons.Name(its.key, true) or ns.Dungeons.MapName(its.place.map),
                its.cleared and "cleared" or its.key and its.dead .. " of " .. its.of or false, its.gold > 0 and Gold(its.gold) })
        end
    end
    local got, i = Seen.Whole(w), 0
    for line in got:gmatch("[^\n]+") do
        i = i + 1
        same(line, lines[i], ("%s: line %d of the History"):format(what, i))
    end
    same(i, #lines, what .. ": as many lines in the History")
    got = "\n" .. Seen.Tips(w) .. "\n"
    for _, tip in ipairs(tips) do check(got:find("\n" .. tip .. "\n", 1, true), what .. ": a day comes to " .. tip) end
    -- The newest at the left: how far he came, and what it brought.
    local last = want.runs[#want.runs]
    local left = Seen(w).Left()
    for _, words in ipairs({ last.key and ns.Dungeons.Name(last.key) or ns.Dungeons.MapName(last.place.map),
        last.cleared and "Cleared" or last.key and ("%d | of | %d | bosses"):format(last.dead, last.of) or "0 | bosses",
        last.gold > 0 and Gold(last.gold) or "", last.deaths > 0 and last.deaths .. " | death" or "",
        last.wipes > 0 and last.wipes .. " | wipe" or "" }) do
        check(left:gsub("(%d) (%l)", "%1 | %2"):find(words, 1, true), ("%s: at the left %s, got %s"):format(what, words, left))
    end

    -- The page Career, in all and for one run: what comes from the log alone.
    local sum = { runs = 0, golden = 0 }
    for _, its in ipairs(want.runs) do
        for key, more in pairs({ runs = 1, wipes = its.wipes, spent = its.spent, loot = its.loot, cleared = its.cleared and 1 or 0,
            bosses = its.killed, deaths = its.deaths, gold = its.gold, golden = its.golden and 1 or 0 }) do
            sum[key] = (sum[key] or 0) + more
        end
        if its.role then sum[its.role] = (sum[its.role] or 0) + 1 end
    end
    local role, most = nil, 0
    for _, one in ipairs({ { "TANK", "Runs as tank" }, { "HEALER", "Runs as healer" }, { "DAMAGER", "Runs as damage" } }) do
        if (sum[one[1]] or 0) > most then role, most = one[2], sum[one[1]] end
    end
    local function Each(figure)
        if figure < 0.005 then return nil end
        return figure >= 100 and Thousands(math.floor(figure + 0.5)) or (figure < 0.095 and "%.2f" or "%.1f"):format(figure)
    end
    local function Line(words, figure) return figure and figure ~= 0 and Join({ words, tostring(figure) }) or nil end
    local function Count(figure) return figure > 0 and Thousands(figure) or nil end
    local wanted = {
        -- As many bosses as were cleared are no other fact.
        all = { Line("Bosses killed", sum.bosses ~= sum.cleared and Count(sum.bosses)), Line("Deaths", Count(sum.deaths)),
            Line("Wipes", Count(sum.wipes)), Line("Time inside", sum.spent > 0 and ns.Totals.Span(sum.spent)),
            Line("Gold", sum.gold > 0 and Gold(sum.gold)), Line("Rare and epic items", Count(sum.loot)), Line(role or "", role and most) },
        each = { Line("Bosses", Each(sum.bosses / sum.runs)), Line("Deaths", Each(sum.deaths / sum.runs)),
            Line("Wipes", Each(sum.wipes / sum.runs)), Line("Time", Clock(math.floor(sum.spent / sum.runs + 0.5))),
            Line("Gold", sum.gold > 0 and Gold(sum.gold / sum.golden)) } }
    for view, name in pairs({ all = "Total", each = "Per game" }) do
        Go(w, "career", { view = view })
        local list = {}
        for k = 1, 7 do if wanted[view][k] then list[#list + 1] = wanted[view][k] end end
        got = Seen.Whole(w)
        same(got, table.concat(list, "\n"), ("%s: in the Career, %s"):format(what, name))
    end

    -- All dungeons: how often cleared; and on the Summary, for those he was in last, the gold of a run too.
    Go(w, "dungeons")
    got = "\n" .. Seen.Whole(w) .. "\n"
    for _, place in ipairs(ns.Dungeons.LIST) do
        local its = want.of[place.key]
        if not place.raid then
            local start = Join({ ns.Dungeons.Name(place.key, true), its and its.cleared > 0 and tostring(its.cleared) })
            check(got:find("\n" .. start .. "\n", 1, true) or got:find("\n" .. start .. " |", 1, true),
                ("%s: among all dungeons: %s"):format(what, start))
        end
    end
    Go(w, "summary")
    got = "\n" .. Seen.Whole(w) .. "\n"
    local lately, has = 0, {}
    for k = #want.runs, 1, -1 do
        local place = want.runs[k].place
        if want.runs[k].key and not place.raid and not has[place] and lately < 4 then
            lately, has[place] = lately + 1, true
            local its = want.of[place.key]
            local start = Join({ ns.Dungeons.Name(place.key, true), its.cleared > 0 and tostring(its.cleared),
                its.gold > 0 and Gold(its.gold / its.golden) })
            check(got:find("\n" .. start .. "\n", 1, true) or got:find("\n" .. start .. " |", 1, true),
                ("%s: on the Summary: %s, got %s"):format(what, start, got))
        end
    end

    -- The own page of each he was in: how often he cleared it, his best time and the gold of a run; how often each boss fell to
    -- him, and the fights lost.
    for key, its in pairs(want.of) do
        local place = ns.Dungeons.Get(key)
        Go(w, key)
        w.ns.Menu.At().here.all = true
        w.ns.Redraw()
        Stands(w, what .. ", " .. key)
        left = Seen(w).Left():gsub(" | ", " ")
        for _, words in ipairs({ its.cleared > 0 and not place.raid and its.cleared .. " cleared" or "",
            its.best and not place.raid and Clock(its.best) .. " best time" or "", its.gold > 0 and Gold(its.gold / its.golden) .. " a run"
            or "" }) do
            check(left:find(words, 1, true), ("%s: %s, wanted %s, got %s"):format(what, key, words, left))
        end
        got = "\n" .. Seen.Tips(w) .. "\n"
        for _, boss in ipairs(place.bosses) do
            local id = boss.id > 0 and boss.id or 9000 + place.place * 50 + boss.place
            local tip = got:match("\n(" .. boss.name:gsub("%p", "%%%0") .. "[^\n]*)") or "none"
            same((tip:match("Killed = (%d+)") or 0) .. " " .. (tip:match("Wipes = (%d+)") or 0), (its.kills[id] or 0) .. " " .. (its.lost[id] or 0),
                ("%s: %s, %s, killed and lost"):format(what, key, boss.name))
        end
    end
    Fine(w, what)
end

C.Done()
