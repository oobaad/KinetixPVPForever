-- The PVE half of KinetixPVPForever's window: the two plates that lead from one half to the other; every word on each of its
-- pages, and under the pointer there, as they were read and judged (tests/pve_pages.txt); that nothing stands where it
-- should not, is cut short or asks for a picture the game has not, whoever plays and wherever he clicks; and that what the
-- pages say adds up, for runs made up at random. Every name in it but the game's own is made up.
-- usage (from the project's folder): lua tests/pve_test.lua KinetixPVPForever [stop|write|-] [how many random logs] [seed]
local C = dofile("tests/company.lua")("pvp pve half")
local check, same, Read = C.check, C.same, C.Read
local Scenes = dofile("tests/scenes.lua")
local LOGS, SEED = tonumber(arg[3]) or 24, tonumber(arg[4]) or 1
local KEPT = "tests/pve_pages.txt"
local PVE = { "summary", "history", "attune", "career", "challenges", "people", "groups", "gear", "macros", "settings" }
local PVP = { "summary", "history", "ranks", "career", "challenges", "people", "groups", "gear", "macros", "settings" }

local Boxes = dofile("tests/boxes.lua")
local function Char(w) return w.env.KinetixPVPForeverChar end

------------------------------------------------------------------ what is asked of every page

-- The pictures the game has (pictures.txt), and the addon's own.
local known, asked = {}, 0
for line in io.lines("tests/pictures.txt") do known[line:gsub("\r", "")] = true end
for _, name in ipairs({ "Glow", "Cross", "Diamond" }) do known["Interface\\AddOns\\KinetixPVPForever\\" .. name .. ".tga"] = true end
local missing = {}
local function Pictures(w)
    for file in pairs(w.pictures) do
        asked = asked + 1
        if not known[tostring(file)] then missing[tostring(file)] = true end
    end
    for name in pairs(w.strange or {}) do missing[tostring(name)] = true end
end

-- What is wrong with where things stand, and what was cut short.
local function Stands(w, what)
    local at = C.Places(w)
    if at.wrong[1] then same(table.concat(at.wrong, "; "), "", "out of place: " .. what) end
    if at.cut[1] then same(table.concat(at.cut, "; "), "", "cut short: " .. what) end
end
local function Go(w, page)
    if page:find("^run:") then w.ns.OpenPlace(page) else
        w.ns.Tabs.Turned("pve")
        w.ns.Page(page)
    end
    w.ns.Redraw()
    C.Come(w)
end
local function Fine(w, what)
    same(#w.errors .. " " .. #w.blocked .. " " .. (Char(w).refused and "refused" or ""), "0 0 ", "nothing red: " .. what)
end

-- The words of everything the pointer finds on a page, each once, one after the other from the top, the stage first; menu:
-- those of the menu too.
local function Under(w, menu)
    local at, list, seen = C.Places(w), {}, {}
    for i = 1, #w.frames do
        local f = w.frames[i]
        if f:IsVisible() and f.scripts.OnEnter and f ~= w.env.KinetixPVPForeverMinimapButton and at.Inside(f) then
            local rect = at.Rect(f)
            w.enterFrame(f)
            local words = {}
            for _, line in ipairs(w.tooltip.shown and w.tooltip.lines or {}) do
                words[#words + 1] = Read.Plain(line.text or "") .. (line.right and ": " .. Read.Plain(line.right) or "")
            end
            w.leaveFrame(f)
            local text = table.concat(words, " | ")
            if text ~= "" and not seen[text] and (menu or rect[2] > 60) then
                seen[text] = true
                list[#list + 1] = { text = text, half = rect[2] > 60 and rect[1] < 500 and 1 or 2, y = rect[2], x = rect[1] }
            end
        end
    end
    table.sort(list, function(a, b)
        if a.half ~= b.half then return a.half < b.half end
        if math.abs(a.y - b.y) > 0.5 then return a.y < b.y end
        if a.x ~= b.x then return a.x < b.x end
        return a.text < b.text
    end)
    for i, one in ipairs(list) do list[i] = "> " .. one.text end
    return table.concat(list, "\n")
end

------------------------------------------------------------------ the plates

do
    local w = C.World(C.addonDir, { game = { level = 60 } }):load():ready()
    local function Sides() return Read.Button(w.ns.Tabs.Parts().sides[1]) .. " " .. Read.Button(w.ns.Tabs.Parts().sides[2]) end
    local function Turn(i) check(w.click(w.ns.Tabs.Parts().sides[i]), "a click on a plate") end
    w.ns.Toggle()
    same(Sides() .. ", " .. w.ns.Tabs.Picked(), "[PVP] PVE, summary", "a new one's window opens on the PVP half")
    for i, page in ipairs(PVP) do
        w.ns.Page(page)
        Turn(2)
        same(Sides() .. ", " .. w.ns.Tabs.Picked(), "PVP [PVE], " .. (PVE[i] == page and page or "summary"), "from " .. page)
        w.ns.Page(PVE[i])
        Turn(1)
        same(Sides() .. ", " .. w.ns.Tabs.Picked(), "[PVP] PVE, " .. (PVE[i] == page and page or "summary"), "and back from " .. PVE[i])
    end
    Turn(2)
    w.ns.Page("gear")
    w.ns.Toggle()
    w.ns.Toggle()
    same(Sides() .. ", " .. w.ns.Tabs.Picked(), "PVP [PVE], summary", "opened again: the same half, on its Summary")
    Fine(w, "the plates")
    w = w.again().ready()
    w.ns.Toggle()
    same(Sides() .. ", " .. w.ns.Tabs.Picked(), "PVP [PVE], summary", "and at the next login")
    -- A battleground's page over the Summary goes as the half is turned; that of a dungeon too.
    w.ns.OpenPlace("bg:489")
    same(w.ns.Tabs.Side() .. " " .. tostring(w.ns.DetailPage.Picked()), "pvp bg:489", "a battleground's page is of the PVP half")
    Turn(2)
    same(tostring(w.ns.DetailPage.Picked()), "nil", "closed as the half is turned")
    w.ns.OpenPlace("run:797")
    same(w.ns.Tabs.Side() .. " " .. tostring(w.ns.DetailPage.Picked()), "pve run:797", "a dungeon's is of this one")
    Turn(1)
    same(w.ns.Tabs.Side() .. " " .. tostring(w.ns.DetailPage.Picked()), "pvp nil", "closed again")
    Fine(w, "the plates again")
end

-- A click on what stands at his feet opens the page that has all of it, of this half: the item level the gear, bosses and
-- what he cleared the Career. His class and his level open nothing.
do
    local w = Scenes.runs(C.addonDir)
    Go(w, "summary")
    local block = w.ns.SummaryPve.Parts().block
    for i, page in ipairs({ "gear", "career", "career" }) do
        local fact = block.facts[i]
        local words = fact.words.text
        check(fact.words:IsVisible() and w.click(fact.over), "a click on " .. words)
        w.pass(1)
        same(w.ns.Tabs.Side() .. " " .. w.ns.Tabs.Picked(), "pve " .. page, "a click on " .. words)
        Go(w, "summary")
        same(block.facts[i].words.text, words, "and back from it")
    end
    for i = 1, 3 do
        if block.overs[i]:IsVisible() then w.click(block.overs[i]) end
        same(w.ns.Tabs.Picked(), "summary", "nothing opens there, " .. i)
    end
    Fine(w, "the clicks at his feet")
end

------------------------------------------------------------------ every word on every page

local pages, names = {}, {}
local function Keep(w, name, under)
    C.Come(w)
    Pictures(w)
    Stands(w, name)
    names[#names + 1] = name
    pages[name] = Read.Page(w) .. (under and "\n" .. Under(w, name == "summary") or "")
    Pictures(w)
end
-- A click on the choice of a switch with that name.
local function Choose(w, switch, words)
    for _, choice in ipairs(switch.choices) do
        if choice.shown and choice.text and choice.text.text == words then return check(w.click(choice), "a click on " .. words) end
    end
    check(false, "no such choice: " .. words)
end

do
    local w = Scenes.runs(C.addonDir)
    for _, page in ipairs(PVE) do
        Go(w, page)
        Keep(w, page, true)
    end
    for _, key in ipairs({ "run:3052", "run:797", "run:811", "run:838", "run:815", "run:828", "run:798" }) do
        Go(w, key)
        Keep(w, key, true)
    end
    -- The page History: one kind alone, one place alone, by a column; a run picked.
    local HistoryPve = w.ns.HistoryPve
    Go(w, "history")
    Choose(w, HistoryPve.Parts().switch, "Raids")
    Keep(w, "history, raids")
    Choose(w, HistoryPve.Parts().switch, "Dungeons")
    w.click(HistoryPve.Parts().rows[2])
    Keep(w, "history, dungeons, the second picked")
    w.click(HistoryPve.Parts().plate)
    Keep(w, "history, only that place")
    w.click(HistoryPve.Parts().plate)
    w.click(HistoryPve.Parts().heads.took.over)
    Keep(w, "history, the fastest first")
    w.click(HistoryPve.Parts().heads.loot.over)
    Keep(w, "history, the most drops first")
    -- Career: a run on average. Challenges: a raid's. Attunements: others.
    Go(w, "career")
    Choose(w, w.ns.CareerPve.Parts().views, "Per run")
    Keep(w, "career, per run")
    Go(w, "challenges")
    w.ns.OpenChallenge("heads")
    Keep(w, "challenges, one picked")
    w.click(w.ns.ChallengesPage.Parts().switch.choices[2])
    Keep(w, "challenges, the Milestones")
    w.click(w.ns.ChallengesPage.Parts().switch.choices[1])
    Go(w, "attune")
    for _, place in ipairs({ 2, 3, 4, 5, 9, 10 }) do
        w.ns.Page("attune", nil, w.ns.AttunementsPage.Pick, w.ns.Attunements.LIST[place])
        Keep(w, "attune " .. place)
    end
    -- Guild: himself, and one who is not there. Gear: another role, one slot.
    Go(w, "people")
    for _, row in ipairs(w.ns.GuildPage.Parts().rows) do
        if row:IsVisible() and (row.name.text:find("^Odoba") or row.name.text:find("^Kazgar")) then
            w.click(row)
            Keep(w, "people, " .. row.name.text:match("^%S+"))
        end
    end
    Go(w, "gear")
    Choose(w, w.ns.GearPage.Parts().roles, "Damage")
    Keep(w, "gear, damage")
    w.ns.GearPage.Open(5)
    w.ns.Redraw()
    Keep(w, "gear, chest")
    Go(w, "macros")
    w.click(w.ns.MacrosPage.Parts().kinds.choices[2])
    Keep(w, "macros, advanced")
    Fine(w, "the runs")
end
-- Nothing at all yet, for one of the highest level, one on the way there and one too low for any dungeon; and for the Alliance.
for _, its in ipairs({ { 60, "Horde" }, { 27, "Horde" }, { 9, "Horde" }, { 41, "Alliance" } }) do
    local w = C.World(C.addonDir, { game = { level = its[1], total = 0, faction = its[2], race = its[2] == "Alliance" and "Human" or nil } })
        :load():ready()
    for _, page in ipairs({ "summary", "history", "attune", "career", "challenges", "people", "groups", "gear" }) do
        Go(w, page)
        Keep(w, ("nothing yet, level %d, %s, %s"):format(its[1], its[2], page))
    end
    Go(w, "run:797")
    Keep(w, ("nothing yet, level %d, %s, run:797"):format(its[1], its[2]))
    Fine(w, "nothing yet, level " .. its[1])
end
-- The first look of one who has played for months: the game's own counts are there, the log has no run yet. What is the same
-- by those counts (a last boss killed, a dungeon cleared) stands there once.
do
    local w = C.World(C.addonDir, { game = { level = 60, total = 0, gearLevel = 62.3, stats = { [1095] = "14",
        [6145] = "9", [1096] = "6", [1097] = "31", [15030] = "17", [6146] = "4", [1094] = "5", [932] = "171", [933] = "2",
        [321] = "143", [918] = "129", [917] = "14", [927] = "2", [377] = "1" } } }):load():ready()
    for _, page in ipairs({ "summary", "history", "career", "challenges", "run:811", "run:797", "run:1603" }) do
        Go(w, page)
        Keep(w, "the first look, " .. page, true)
    end
    Fine(w, "the first look")
end

-- No scene of its own (part.lua): each part has pages, and looks at those.
local function Judged()
    local list = {}
    for _, name in ipairs(names) do list[#list + 1] = "== " .. name .. "\n" .. pages[name] end
    local now = table.concat(list, "\n") .. "\n"
    if arg[2] == "write" then
        local file = assert(io.open(KEPT, "wb"))
        file:write("-- Every word on the pages of KinetixPVPForever's PVE half, line by line, and under the pointer (>), as read and judged.\n",
            "-- Written anew by: lua tests/pve_test.lua KinetixPVPForever write\n", now)
        file:close()
        print("written: " .. KEPT)
    end
    local file, was, name = io.open(KEPT, "rb"), {}, nil
    for line in file and file:lines() or function() end do
        line = line:gsub("\r", "")
        local head = line:match("^== (.+)$")
        if head then
            name, was[head] = head, {}
        elseif name then
            was[name][#was[name] + 1] = line
        end
    end
    if file then file:close() end
    for _, one in ipairs(names) do
        local before, n = was[one] or {}, 0
        for line in (pages[one] .. "\n"):gmatch("([^\n]*)\n") do
            n = n + 1
            same(line, before[n], ("%s, line %d"):format(one, n))
        end
        same(before[n + 1], nil, one .. ": no more")
    end
end
Judged()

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
    Pictures(w)
end

------------------------------------------------------------------ a click on everything

do
    local PAGES = { "summary", "history", "attune", "career", "challenges", "people", "groups", "gear", "macros", "settings", "run:797",
        "run:3052" }
    for _, page in ipairs(PAGES) do                                                                                 -- in parts
        local w = Scenes.runs(C.addonDir)
        Go(w, page)
        local clicks, i = 0, 1
        while i <= #w.frames and clicks < 60 do
            local f = w.frames[i]
            if f:IsVisible() and f.scripts.OnClick and f ~= w.env.KinetixPVPForeverMinimapButton and f ~= w.ns.Tabs.Parts().cross then
                clicks = clicks + 1
                w.click(f)
                C.Come(w)
                local at = C.Places(w)
                if at.wrong[1] then same(table.concat(at.wrong, "; "), "", ("out of place after click %d on %s"):format(clicks, page)) end
                w.ns.Dialog.Close()
                w.pass(0.3)
                if not w.env.KinetixPVPForeverFrame.shown then w.ns.Toggle() end
                Go(w, page)
            end
            i = i + 1
        end
        check(clicks > 8, "enough to click on " .. page .. ": " .. clicks)
        Fine(w, "clicks on " .. page)
        Pictures(w)
    end
end

------------------------------------------------------------------ whoever plays

do
    local CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }
    local LEVELS = { 1, 10, 13, 19, 26, 34, 45, 52, 57, 59, 60, 60, 60 }
    for n = 1, 36 do                                                                                                -- in parts
        math.randomseed(1000 * SEED + n)
        local class, level = CLASSES[(n - 1) % 9 + 1], LEVELS[math.random(#LEVELS)]
        local side = (n % 2 == 0) and "Alliance" or "Horde"
        local w = Scenes[n % 3 == 0 and "runs" or "empty"](C.addonDir, { game = { class = class, level = level, faction = side } })
        local what = ("a %s of level %d, %s"):format(class, level, side)
        Char(w).side = "pve"
        w.ns.Toggle()
        for _, page in ipairs(PVE) do
            Go(w, page)
            Stands(w, what .. ", " .. page)
        end
        local list = w.ns.Dungeons.LIST
        for _ = 1, 4 do
            local its = list[math.random(#list)]
            Go(w, its.key)
            Stands(w, what .. ", " .. its.key)
        end
        Fine(w, what)
        Pictures(w)
    end
end
------------------------------------------------------------------ the settings of this half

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
    Char(w).side = "pve"
    w.ns.Toggle()
    Go(w, "settings")
    local parts = w.ns.SettingsPage.Parts()
    -- The game's settings are the same ones in both halves (keys_test.lua clicks each of them).
    local function Row(name, group)
        parts.Lead("game", group or "group")
        w.ns.Redraw()
        for _, row in ipairs(parts.rows) do if row.shown and row.name.text == name then return row end end
    end
    local first, heals = Settings(w), Row("Incoming heals").box.state
    w.click(Row("Incoming heals"))
    C.Come(w)
    same(Changed(first, Settings(w)) .. " " .. tostring(Row("Incoming heals").box.state ~= heals), "raidFramesDisplayIncomingHeals true",
        "a click changes that one alone")
    w.click(Row("Incoming heals"))
    C.Come(w)
    same(Changed(first, Settings(w)), "", "and back")
    w.click(parts.foot)
    C.Come(w)
    for _, name in ipairs({ "raidFramesDisplayPowerBars", "showSwingTimer", "nameplateShowEnemyMinions", "TargetPriorityPvp" }) do
        check((" " .. Changed(first, Settings(w)) .. " "):find(" " .. name .. " ", 1, true), "all on: " .. name)
    end
    w.click(parts.foot)
    C.Come(w)
    same(Changed(first, Settings(w)), "", "all as they were")
    -- A profile keeps the settings of both halves, whichever is in view.
    local function Profile(name)
        parts.Lead("profiles")
        w.ns.Redraw()
        for _, card in ipairs(parts.cards) do
            if card.shown and card.name.text == name and card.use.shown then return check(w.click(card.use), "a click on the profile " .. name) end
        end
        check(false, "no such profile: " .. name)
        C.Come(w)
    end
    w.click(Row("Incoming heals"))
    w.env.C_CVar.SetCVar("TargetPriorityPvp", "3")
    w.pass(0.5)
    Profile("PVP")
    w.click(Row("Incoming heals"))
    w.env.C_CVar.SetCVar("TargetPriorityPvp", "1")
    w.pass(0.5)
    Profile("PVE")
    same(tostring(Row("Incoming heals").box.state ~= heals) .. " " .. w.game.settings.TargetPriorityPvp[1], "true 3",
        "a profile brings back those of both halves")
    -- The alerts for dungeons and for raids.
    for _, its in ipairs({ { "raid", "dungeon" }, { "dungeon", "raid" } }) do
        w.click(Boxes.Row(w, its[1]))
        C.Come(w)
        same(tostring(w.ns.db.quiet[its[1]]) .. " " .. tostring(w.ns.db.quiet[its[2]]) .. " " .. Boxes.Row(w, its[1]).box.state, "true nil off",
            "no more alerts: " .. its[1])
        w.click(Boxes.Row(w, its[1]))
        same(tostring(w.ns.db.quiet[its[1]]) .. " " .. Boxes.Row(w, its[1]).box.state, "nil on", "and again: " .. its[1])
    end
    -- In the other half it is the same page, where he left it.
    local words = Read.Settings(w)
    w.click(w.ns.Tabs.Parts().sides[1])
    C.Come(w)
    same(tostring(w.ns.Pve()) .. " " .. Read.Settings(w), "false " .. words, "the other half: the same page")
    Fine(w, "the settings")
end

------------------------------------------------------------------ what he picked stays

-- All that this half keeps is still there after the next login, and nothing the other half or his profiles keep is written over:
-- the role picked on Gear once had the name under which his specialization stands, by which the profiles know their bars.
do
    local w = Scenes.runs(C.addonDir)
    Go(w, "gear")
    local first = w.ns.UpgradesPve.Role()
    local other = first == "Tank" and "Damage" or "Tank"
    same(tostring(Char(w).role), "nil", "none picked yet")
    Choose(w, w.ns.GearPage.Parts().roles, other)
    Go(w, "groups")
    w.ns.DungeonGroups.Turn("run:797")
    Go(w, "attune")
    local used, kinds = w.ns.Profiles.Used(), {}
    for key, value in pairs(Char(w)) do kinds[key] = type(value) end
    local next = w.again({}, 3600).ready()
    same(next.ns.Pve(), true, "the half he left it in")
    same(next.ns.UpgradesPve.Role(), other, "the role he picked")
    same(tostring(Char(next).spec), tostring(next.game.spec), "his specialization is one of the game's")
    same(next.ns.Profiles.Used(), used, "the same profile")
    same(#Char(next).runs, #Char(w).runs, "his runs")
    for key, value in pairs(Char(next)) do
        if kinds[key] then same(type(value), kinds[key], "saved as " .. key) end
    end
    Go(next, "gear")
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
            Char(w).side = "pve"
            w.ns.Toggle()
            Go(w, "attune")
            local tiles = 0
            for _, tile in ipairs(w.ns.AttunementsPage.Parts().tiles) do tiles = tiles + (tile.shown and 1 or 0) end
            same(tiles, seen, "a tile for each")
            Stands(w, ("attunements %d, %s"):format(n, side))
            for _, tile in ipairs(w.ns.AttunementsPage.Parts().tiles) do
                if tile.shown then
                    w.click(tile)
                    C.Come(w)
                    Stands(w, ("attunements %d, %s, %s"):format(n, side, tile.name.text))
                end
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
        Char(w).side = "pve"
        w.ns.Toggle()
        Go(w, "attune")
        return w.ns.AttunementsPage.Parts().name.text
    end
    same(First(60, "Horde"), "Onyxia's Lair", "at the highest level: the raid's")
    same(First(27, "Horde"), "City of Dalaran", "the nearest one, though it is not for his level yet")
    same(First(12, "Alliance"), "Scarlet Monastery", "for the Alliance there is none of Dalaran's")
    same(First(45, "Alliance"), "Zul'Farrak", "of those for his level the highest")
    same(First(60, "Horde", { finished = { [838] = true, [5098] = true } }), "Scholomance", "the one he is in the middle of")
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
    -- The names under a run lead to their group, whichever half the page Groups showed last.
    local w = Scenes.runs(C.addonDir)
    w.ns.Tabs.Turned("pvp")
    w.ns.Page("groups")
    C.Come(w)
    w.ns.Tabs.Turned("pve")
    Go(w, "history")
    local over = w.ns.HistoryPve.Parts().over
    check(over.opens and w.click(over), "a click on the names under a run")
    C.Come(w)
    local page = Read.Page(w)
    same(w.ns.Tabs.Side() .. " " .. w.ns.Tabs.Picked(), "pve groups", "their group is shown")
    check(page:find("Group of 5", 1, true) and page:find("Grimtusk Ironjaw", 1, true) and page:find("Your runs", 1, true),
        "with those who were there: " .. page)
    Stands(w, "a past group from the history")
    Fine(w, "a past group from the history")
end
do
    -- A group that lacks what he plays: he hears of it as he logs in, in the half it is about.
    local net, odoba, grim, zul = C.Guild()
    net.logout(odoba)
    grim.ns.Tabs.Turned("pve")
    zul.ns.Tabs.Turned("pve")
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
    same(next.ns.Tabs.Side() .. " " .. next.ns.Tabs.Picked(), "pve groups", "leads to the groups of this half")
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
            day = { day = run.day, runs = {}, bosses = 0, deaths = 0, rep = 0, loot = 0, time = 0, gold = 0 }
            want.days[#want.days + 1] = day
        end
        day.runs[#day.runs + 1] = its
        day.bosses, day.deaths, day.rep = day.bosses + its.killed, day.deaths + its.deaths, day.rep + its.rep
        day.loot, day.time, day.gold = day.loot + its.loot, day.time + its.time, day.gold + its.gold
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

-- The writing within a list that scrolls, all of it: read from the top to the bottom, turn by turn; each line once.
local function Scrolled(w, pane)
    local got = {}
    local seen = C.Places(w).Rect(pane.scroll)
    pane.Set(pane.height, 0)
    repeat
        local last = pane.offset
        C.Come(w)
        local at, now = C.Places(w), {}
        for _, p in ipairs(at.pieces) do
            local r, frame = p.r, p.r.parent
            while frame and frame ~= pane.content do frame = frame.parent end
            if frame and r.kind == "FontString" and r.text and r.text ~= "" and p.seen and at.Alpha(r) > 0 then
                local rect, top = at.Rect(r), at.Rect(pane.content)[2]
                now[#now + 1] = { text = Read.Plain(r.text), x = rect[1], y = (rect[2] + rect[4]) / 2 - top }
            end
        end
        for _, one in ipairs(now) do
            local y = math.floor(one.y / 7 + 0.5)
            local line = got[y] or got[y - 1] or got[y + 1]
            if not line then
                line = { y = one.y, cells = {} }
                got[y] = line
            end
            line.cells[math.floor(one.x + 0.5) .. one.text] = one
        end
        pane.Move(math.max(10, (seen[4] - seen[2]) / 2))
    until pane.offset == last
    local lines = {}
    for _, line in pairs(got) do
        local cells = {}
        for _, one in pairs(line.cells) do cells[#cells + 1] = one end
        table.sort(cells, function(a, b) return a.x < b.x end)
        for i, one in ipairs(cells) do cells[i] = one.text end
        lines[#lines + 1] = { y = line.y, text = table.concat(cells, " | ") }
    end
    table.sort(lines, function(a, b) return a.y < b.y end)
    for i, line in ipairs(lines) do lines[i] = line.text end
    pane.Set(pane.height, 0)
    return lines
end

for n = 1, LOGS do
    math.randomseed(1000 * SEED + n)
    local w = C.World(C.addonDir, { game = { level = 60 } }):load():ready()
    local ns, what = w.ns, ("log %d of seed %d"):format(n, SEED)
    local want = Log(w, math.random(1, n % 4 == 0 and 60 or 12))
    Char(w).side = "pve"
    ns.Toggle()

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

    -- The page History: the sums over it, and every line, as it opens.
    Go(w, "history")
    local all = { bosses = 0, time = 0, gold = 0, deaths = 0, rep = 0, loot = 0 }
    for _, day in ipairs(want.days) do for key in pairs(all) do all[key] = all[key] + day[key] end end
    local function Cells(its, sum)
        local plus = sum and "" or "+"
        return { its.bosses > 0 and Thousands(its.bosses), its.time > 0 and Clock(its.time), its.gold > 0 and Gold(its.gold),
            its.deaths > 0 and Thousands(its.deaths), its.rep > 0 and plus .. Thousands(its.rep), its.loot > 0 and Thousands(its.loot) }
    end
    local function Row(its, clock)
        local name, brief = its.key and ns.Dungeons.Name(its.key) or ns.Dungeons.MapName(its.place.map),
            its.key and ns.Dungeons.Name(its.key, true)
        -- Those not there every time stand beside the others: so the rows add up to what the day has.
        local more = its.killed > its.dead and " +" .. its.killed - its.dead or ""
        local rest = Join({ clock or false, its.key and its.killed > 0 and its.dead .. "/" .. its.of .. more
            or its.killed > 0 and tostring(its.killed), Clock(its.time), its.gold > 0 and Gold(its.gold), its.deaths > 0 and tostring(its.deaths),
            its.rep > 0 and "+" .. Thousands(its.rep), its.loot > 0 and tostring(its.loot) })
        return Join({ name, rest }), brief and Join({ brief, rest })
    end
    local lines, lists = Scrolled(w, ns.HistoryPve.Parts().pane), {}
    for d = #want.days, 1, -1 do
        local day = want.days[d]
        -- Of a day with one run the name alone: the run under it says the rest.
        lists[#lists + 1] = { Join({ ns.Dates.DayLine(day.day), day.runs[2] and Join(Cells(day)) or false }) }
        for r = #day.runs, 1, -1 do lists[#lists + 1] = { Row(day.runs[r]) } end
    end
    same(#lines, #lists, what .. ": as many lines in the History")
    for i, line in ipairs(lists) do
        same(lines[i] == line[2] and line[1] or lines[i], line[1], ("%s: line %d of the History"):format(what, i))
    end
    local page = Read.Page(w)
    check(page:find("| " .. Join(Cells(all, true)), 1, true) or page:find(Join(Cells(all, true)), 1, true),
        what .. ": the sums over the History: " .. Join(Cells(all, true)))

    -- By a column: the most first; of the time the fastest of those cleared.
    for _, key in ipairs({ "bosses", "took", "gold", "deaths", "rep", "loot" }) do
        local head = ns.HistoryPve.Parts().heads[key]
        if head.shown then
            local list = {}
            for i, its in ipairs(want.runs) do
                local figure = key == "took" and (its.cleared and -its.took or 0) or key == "bosses" and its.killed or key ~= "took" and its[key]
                if figure ~= 0 then list[#list + 1] = { its = its, figure = figure, number = i } end
            end
            table.sort(list, function(a, b)
                if a.figure ~= b.figure then return a.figure > b.figure end
                return a.number > b.number
            end)
            w.click(head.over)
            lines = Scrolled(w, ns.HistoryPve.Parts().pane)
            same(#lines, #list, ("%s: as many by %s"):format(what, key))
            for i, one in ipairs(list) do
                local date = ns.HistoryPve.Parts().dated and ns.Dates.DateShort(ns.Game.DayOf(one.its.at)) or nil
                local full, brief = Row(one.its, date)
                -- A name as long as "Wailing Caverns", which has no shorter one, may need the room of the day.
                local bare, short = Row(one.its)
                local long = #(one.its.key and ns.Dungeons.Name(one.its.key, true) or "Scarlet Monastery") > 14
                local line = (lines[i] == brief or long and (lines[i] == bare or lines[i] == short)) and full or lines[i]
                same(line, full, ("%s: line %d by %s"):format(what, i, key))
            end
            Stands(w, what .. ", by " .. key)
            w.click(head.over)
        end
    end

    -- The page Career, in all: what comes from the log alone; and the bosses of the raids.
    Go(w, "career")
    local by = { all = {}, dungeon = {}, raid = {} }
    for _, its in ipairs(want.runs) do
        for _, column in ipairs({ by.all, by[its.place.raid and "raid" or "dungeon"] }) do
            for key, more in pairs({ runs = 1, wipes = its.wipes, spent = its.spent, loot = its.loot, xp = its.xp, cleared = its.cleared and 1 or 0,
                bosses = its.killed, deaths = its.deaths, gold = its.gold }) do column[key] = (column[key] or 0) + more end
            if its.role then column[its.role] = (column[its.role] or 0) + 1 end
        end
    end
    -- A run of which nothing is known but the map counts with its kind all the same.
    lines = "\n" .. table.concat(Scrolled(w, ns.CareerPve.Parts().pane), "\n") .. "\n"
    local columns = by.raid.runs and by.dungeon.runs and { by.all, by.dungeon, by.raid } or { by.dungeon.runs and by.dungeon or by.raid }
    for word, key in pairs({ Entered = "runs", Cleared = "cleared", ["Bosses killed"] = "bosses", Wipes = "wipes", Deaths = "deaths",
        ["Time inside"] = "spent", ["Rare and epic items"] = "loot", Experience = "xp", ["Runs as tank"] = "TANK", ["Runs as healer"] = "HEALER",
        ["Runs as damage"] = "DAMAGER", Gold = "gold" }) do
        local cells = { word }
        -- As many bosses as were cleared are no other fact.
        local twice = key == "bosses" and columns[1].bosses == columns[1].cleared
        for i, column in ipairs(columns) do
            local figure = twice and 0 or column[key] or 0
            cells[i + 1] = figure > 0 and (key == "spent" and ns.Totals.Span(figure) or key == "gold" and Gold(figure)
                or ns.Thousands(figure)) or false
        end
        local line, some = Join(cells), false
        for i = 2, #cells do some = some or cells[i] end
        if some then
            check(lines:find("\n" .. line .. "\n", 1, true) ~= nil, ("%s: in the Career: %s, got %s"):format(what, line,
                lines:match("\n(" .. word .. " |[^\n]*)") or "nothing"))
        else
            check(lines:find("\n" .. word .. " |", 1, true) == nil, ("%s: nothing in the Career: %s"):format(what, word))
        end
    end

    -- The Summary's rows: how often cleared, the best time, and the gold of a run. The names of the raids he has
    -- not cleared stand in one size: they have the room up to the first figure of their row.
    Go(w, "summary")
    for _, row in ipairs(ns.SummaryPve.Parts().rows) do
        if row:IsVisible() and row.its.many > 10 and not row.figures.cleared:IsShown() then
            check(select(2, row.name:GetFont()) == ns.Look.LARGE, ("%s: smaller than the other raids: %s"):format(what, row.its.name))
        end
    end
    lines = Scrolled(w, ns.SummaryPve.Parts().pane)
    for _, place in ipairs(ns.Dungeons.LIST) do
        local its = want.of[place.key]
        if its or not place.later then
            local found, name
            for _, line in ipairs(lines) do
                for _, one in ipairs({ place.name, ns.Dungeons.Name(place.key, true) }) do
                    if line == one or line:find(one .. " |", 1, true) == 1 then found, name = line, one end
                end
            end
            local start = Join({ name or place.name, its and its.cleared > 0 and tostring(its.cleared), its and its.best and Clock(its.best),
                its and its.gold > 0 and Gold(its.gold / its.golden) })
            check(found and (found == start or found:find(start .. " |", 1, true) == 1), ("%s: in the Summary: %s, got %s"):format(what, start,
                tostring(found)))
        end
    end

    -- The own page of each he was in: how often each boss fell to him, and the fights lost.
    for key, its in pairs(want.of) do
        Go(w, key)
        Stands(w, what .. ", " .. key)
        local place = ns.Dungeons.Get(key)
        lines = Scrolled(w, ns.DungeonPage.Parts().pane)
        for i, boss in ipairs(place.bosses) do
            local id = boss.id > 0 and boss.id or 9000 + place.place * 50 + boss.place
            local kills, lost = its.kills[id] or 0, its.lost[id] or 0
            if boss.last then kills = math.max(kills, 0) end
            local start = Join({ boss.name, kills > 0 and tostring(kills), lost > 0 and tostring(lost) })
            check(lines[i] and (lines[i] == start or lines[i]:find(start, 1, true) == 1), ("%s: %s, wanted %s, got %s"):format(what, key, start,
                tostring(lines[i])))
        end
    end
    Fine(w, what)
end

-- Every picture any of them asked for is one the game has: in each part of the test those of its own scenes.
local list = {}
for name in pairs(missing) do list[#list + 1] = name end
table.sort(list)
check(asked > (_G.PART and 100 or 1000), "enough pictures asked for: " .. asked)
same(table.concat(list, " "), "", "every picture is one the game has (tests/pictures.txt)")
C.Done()
