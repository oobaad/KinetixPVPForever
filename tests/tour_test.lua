-- A tour of KinetixPVPForever's window: every page in both tabs, with each of the lists it has (every.lua). Every word on it
-- and all the pointer is told there, as they were read and judged (tests/tour_pages.txt), and that it looks as it did
-- then (looks.lua). That nothing stands where it should not, is cut short or asks for a picture the game has not, whoever
-- plays, however his interface is set, and before the game has told a single item's name. That each click leads somewhere
-- without an error, and the way back is the one he came by. Every name in it but the game's own is made up.
-- usage (from the project's folder): lua tests/tour_test.lua KinetixPVPForever [stop|write|-] [seed]
--    or: lua tests/tour_test.lua KinetixPVPForever looks "runs, pve summary"   prints each piece of the pages whose name
--        has these words: before a change and after it, to see what of them looks another way
local C = dofile("tests/company.lua")("pvp tour")
local check, same, Read = C.check, C.same, C.Read
local Seen, Scenes, Every = Read.Seen, dofile("tests/scenes.lua"), dofile("tests/every.lua")
local Looks = dofile("tests/looks.lua")
local SEED = tonumber(arg[3]) or 1
local KEPT = "tests/tour_pages.txt"

local function Char(w) return w.env.KinetixPVPForeverChar end
local function Fine(w, what)
    same(#w.errors .. " " .. #w.blocked .. " " .. tostring(Char(w).refused), "0 0 nil", "nothing red: " .. what)
end

------------------------------------------------------------------ what is asked of every page

-- The pictures the game has (pictures.txt), and the addon's own.
local known, missing, asked = {}, {}, 0
for line in io.lines("tests/pictures.txt") do known[line:gsub("\r", "")] = true end
for _, name in ipairs({ "Glow", "Cross", "Diamond" }) do known["Interface\\AddOns\\KinetixPVPForever\\" .. name .. ".tga"] = true end
-- And the tiles of the made-up maps (madeup_wild.lua).
for tile = 1, 12 do known[tostring(270000 + tile)], known[tostring(271000 + tile)] = true, true end
local function Pictures(w)
    for file in pairs(w.pictures) do
        asked = asked + 1
        if not known[tostring(file)] then missing[tostring(file)] = true end
    end
    for name in pairs(w.strange or {}) do missing[tostring(name)] = true end
end

-- What is wrong with where things stand, and what was cut short, the list scrolled from its first row to its last; long: how
-- long a name may be that is cut.
local function Stands(w, what, long)
    C.Come(w)
    local pane = w.ns.Column.Parts().pane
    local start, told = pane.offset, {}
    pane.Move(-1e6)
    repeat
        local before, at = pane.offset, C.Places(w)
        for _, wrong in ipairs(at.wrong) do told[wrong] = "out of place" end
        for _, words in ipairs(at.cut) do if #words < (long or 999) then told[words] = "cut short" end end
        pane.Move(260)
        C.Come(w)
    until pane.offset == before
    pane.Move(start - pane.offset)
    local list = {}
    for words, how in pairs(told) do list[#list + 1] = how .. ": " .. words end
    table.sort(list)
    same(table.concat(list, "; "), "", what)
end

------------------------------------------------------------------ every word

local pages, names, looks = {}, {}, {}
-- How it looks as it opens, and with its list at the end.
local function Look(w, name, frame)
    local first, last = Looks.Lines(w, frame), nil
    if not frame then
        local pane = w.ns.Column.Parts().pane
        local top = pane.offset
        pane.Move(1e6)
        C.Come(w)
        last = pane.offset ~= top and Looks.Lines(w) or nil
        pane.Move(top - pane.offset)
        C.Come(w)
    end
    looks[name] = Looks.Signs(first, last)
    if arg[2] ~= "looks" or not name:find(arg[3] or "", 1, true) then return end
    print("== " .. name)
    for _, lines in ipairs({ first, last }) do
        for _, kind in ipairs(Looks.KINDS) do for _, line in ipairs(lines[kind]) do print(kind .. "  " .. line) end end
    end
end
-- frame: not a page but what comes by itself, or over the page.
local function Keep(w, name, frame)
    C.Come(w)
    names[#names + 1] = name
    local lines = {}
    Look(w, name, frame)
    for _, words in ipairs(frame and { Seen(w, frame).All() } or { Seen(w).Left(), "--", Seen.Whole(w, true) }) do
        if words ~= "" then lines[#lines + 1] = words end
    end
    for tip in (frame and "" or Seen(w).Tips(true) .. "\n" .. Seen.Tips(w)):gmatch("[^\n]+") do lines[#lines + 1] = "> " .. tip end
    pages[name] = table.concat(lines, "\n"):gsub(" Madeup", "")
    Pictures(w)
end
local function All(w, scene, only) Every(w, function(name) Keep(w, scene .. ", " .. name) end, only) end

do
    -- One who has played a while: each tab by the log that has something for it.
    local w = Scenes.week(C.addonDir)
    All(w, "a week of battlegrounds", "^pvp")
    Fine(w, "a week of battlegrounds")
    w = Scenes.runs(C.addonDir)
    All(w, "runs", "^pve")
    Fine(w, "runs")
end
do
    -- With others of his guild, some of them up for something.
    local net, odoba, grim, zul, mortis = C.Guild(function(_, w)
        w.game.gearLevel, w.game.role = 61.4, "TANK"
        w.game.stats = { [1097] = "31", [6145] = "9", [1098] = "2", [927] = "5", [377] = "2", [932] = "50" }
        w.game.finished = { [98325] = true, [4903] = true, [4941] = true }
    end)
    net.unite(grim, zul)
    net.group({ grim, zul })
    C.Pass(net, 5)
    grim.ns.Queue.Look("bg:489")
    grim.ns.Queue.Look("run:797")
    mortis.ns.Queue.Look("world")
    C.Pass(net, 70)
    C.Played(odoba, 90000, 489, "won", "Grimtusk Zulgar", { 5, 40000, 0 })
    C.Played(odoba, 86000, 489, "lost", "Grimtusk Zulgar", { 2, 21000, 900 })
    C.Played(odoba, 5000, 529, "won", "Drozz")
    odoba.ns.Changed()
    odoba.pass(2)
    for _, only in ipairs({ " summary", " groups", " look", " people", " challenges", " attune", " field bg:489", " dungeon run:797" }) do
        All(odoba, "with his guild", only)
    end
    C.Fine(net, "with his guild")
end
-- Nothing at all yet, for one of the highest level, one on the way there and one too low for any of it; and for the Alliance.
for _, its in ipairs({ { 60, "Horde" }, { 27, "Horde" }, { 9, "Horde" }, { 41, "Alliance" } }) do
    local w = Scenes.empty(C.addonDir, { game = { level = its[1], total = 0, faction = its[2],
        race = its[2] == "Alliance" and "Human" or nil } })
    local all = { " history", " career", " challenges", " people", " groups", " gear", " climb", " world", " once", " mount" }
    for _, only in ipairs({ " summary", " ranks", " attune", " look", " quests", " dungeons", " field bg:489", " dungeon run:797",
        table.unpack(its[1] == 60 and all or {}) }) do
        All(w, ("nothing yet, level %d, %s"):format(its[1], its[2]), only)
    end
    Fine(w, "nothing yet, level " .. its[1])
end
-- The first look of one who has played for months: the game's own counts are there, the log has nothing yet.
do
    local w = C.World(C.addonDir, { game = { level = 60, total = 0, gearLevel = 62.3, stats = { [1095] = "14",
        [6145] = "9", [1096] = "6", [1097] = "31", [15030] = "17", [6146] = "4", [1094] = "5", [932] = "171", [933] = "2",
        [321] = "143", [918] = "129", [917] = "14", [927] = "2", [377] = "1" } } }):load():ready()
    for _, only in ipairs({ " summary", " history", " career", " challenges", " dungeons", " dungeon run:811" }) do
        All(w, "the first look", only)
    end
    Fine(w, "the first look")
end
-- What comes over the page: a new rank, one with the war mounts and the last one, too; and the questions.
do
    local w = Scenes.week(C.addonDir, { game = { bars = { [73] = { "spell", 1715 }, [74] = { "spell", 100 } } } })
    for _, rank in ipairs({ 8, 11, 14 }) do
        w.ns.OpenRank(rank)
        w.watch(6)
        Keep(w, "a new rank, " .. rank, w.env.KinetixPVPForeverFrame)
        w.ns.NewRankPage.Close()
    end
    local function Asked(name)
        local parts = w.ns.Dialog.Parts()
        check(parts.room:IsShown(), "it asks: " .. name)
        Keep(w, "the question, " .. name, parts.room)
        w.ns.Dialog.Close()
    end
    w.ns.Switches.Set({ "bg:489", "news:rank" }, false)
    w.ns.Page("settings", "pvp", {})
    w.ns.Redraw()
    Seen(w).Click("Defaults")
    Asked("all as it came")
    w.ns.Page("macros", "pvp", {})
    w.ns.Redraw()
    Seen(w).Click("Replace all")
    Asked("the macros on his bars")
    Fine(w, "over the page")
end
-- The cards beside it: after a game and after a run, news of somebody, a battleground that is ready, a line as he zones in.
do
    for _, scene in ipairs({ "week", "runs" }) do
        local w = Scenes[scene](C.addonDir)
        local log, number = Char(w).log, nil
        for i, entry in ipairs(log) do if entry.games then number = i end end
        Char(w).left = number and scene == "week" and { key = log[number].key, entry = number, over = true, got = {} } or nil
        -- Off and on again: then it shows the last one.
        for _ = 1, 2 do w.ns.ResultCard.Switch() end
        w.watch(4)
        Keep(w, "the card after it, " .. scene, (w.ns.ResultCard.Frame()))
        w.ns.ResultCard.Off()
        for _, what in ipairs(scene == "runs" and { { rank = 10 }, { force = 729 } } or {}) do
            -- There is a minute between two of them, and the steps he has just reached himself come first.
            for _ = 1, 4 do
                w.pass(70)
                w.watch(1)
                local card = w.ns.Alerts.Parts().frame
                if card and card:IsVisible() then w.click(card.cross) end
            end
            w.pass(70)
            w.ns.Alerts.News("Grimtusk Ironjaw", what)
            w.pass(1)
            w.watch(2)
            Keep(w, "news of somebody, " .. (what.rank and "a new rank" or "Exalted"), w.ns.Alerts.Parts().frame)
        end
        if scene == "week" then
            w.queue("Warsong Gulch", "confirm")
            w.watch(2)
            Keep(w, "a battleground that is ready", w.ns.ReadyTime.Parts().frame)
        else
            w.dungeon(289)
            w.watch(2)
            Keep(w, "as he zones in", w.ns.Arrivals.Parts().frame)
        end
        Fine(w, "the cards, " .. scene)
    end
end

-- No scene of its own (part.lua): each part has pages, and looks at those.
local function Judged()
    if arg[2] == "write" then
        -- One that says what another one before it says is written down once.
        local list, by = {}, {}
        for i, name in ipairs(names) do
            list[i] = ("== %s | %s\n"):format(name, looks[name]) .. (by[pages[name]] and "as: " .. by[pages[name]] or pages[name])
            by[pages[name]] = by[pages[name]] or name
        end
        local file = assert(io.open(KEPT, "wb"))
        file:write("-- Every word on the pages of KinetixPVPForever's window, line by line, what is at the left first, and what the\n",
            "-- pointer is told there (>), as read and judged; beside the name of each, how it looked then: " ..
                table.concat(Looks.KINDS, ", ") .. " (looks.lua).\n",
            "-- Written anew by: lua tests/tour_test.lua KinetixPVPForever write\n",
            table.concat(list, "\n"), "\n")
        file:close()
        print("written: " .. KEPT)
    end
    local file, was, name, looked = io.open(KEPT, "rb"), {}, nil, {}
    for line in file and file:lines() or function() end do
        line = line:gsub("\r", "")
        local head, signs = line:match("^== (.-) | ([%x ]+)$")
        if head then
            name, was[head], looked[head] = head, {}, signs
        elseif name and line:find("^as: ") then
            was[name] = was[line:sub(5)]
        elseif name then
            was[name][#was[name] + 1] = line
        end
    end
    if file then file:close() end
    for _, one in ipairs(names) do
        local before, n = was[one] or {}, 0
        for line in (pages[one] .. "\n"):gmatch("([^\n]*)\n") do
            n = n + 1
            same(line, before[n], ("%s, line %d as it was read"):format(one, n))
        end
        same(before[n + 1], nil, one .. ": no more than was read")
        -- What of it looks another way, where its words are the same.
        local other, signs = {}, {}
        for sign in (looked[one] or ""):gmatch("%x+") do signs[#signs + 1] = sign end
        for sign in looks[one]:gmatch("%x+") do
            local kind = Looks.KINDS[#other + 1]
            other[#other + 1] = sign ~= signs[#other + 1] and kind or ""
        end
        same(table.concat(other, " "):gsub("^ +", ""):gsub(" +$", ""):gsub("  +", " "), "", one .. " looks as it was looked at, but for")
    end
end
Judged()
if arg[2] == "write" or arg[2] == "looks" then C.Done() return end

------------------------------------------------------------------ in its place, and whole

-- Every page with each of the logs (scenes.lua), of both sides, with all the pictures and in the minimal view; and where the
-- game speaks another tongue. Only names as long as that log's own may be cut short.
do
    local LOGS = { "day", "week", "veteran", "long", "empty", "odds", "runs", "turnins", "week", "runs" }
    for n = 0, 4 * #LOGS - 1 do                                                                                     -- in parts
        local log, alliance, small = LOGS[n // 4 + 1], n % 2 == 1, n % 4 > 1
        local w = Scenes[log](C.addonDir, { game = { level = 60, faction = alliance and "Alliance" or "Horde",
            race = alliance and "Human" or nil, tongue = n >= 32 and "deDE" or nil } })
        w.ns.db.minimal = small or nil
        local what = ("%s, %s%s%s"):format(log, alliance and "Alliance" or "Horde", small and ", minimal" or "",
            n >= 32 and ", in German" or "")
        -- In another tongue the places have but one name, the whole one.
        Every(w, function(name) Stands(w, what .. ", " .. name, log == "long" and 40 or n >= 32 and 22 or nil) end)
        Fine(w, what)
        Pictures(w)
    end
end
-- Before the game has told the name of a single item, and once it has told them all: then every page says what it says where
-- they were known all along.
do
    for _, its in ipairs({ { "week", "^pvp" }, { "runs", "^pve" } }) do                                             -- in parts
        local told = {}
        local w = Scenes[its[1]](C.addonDir, { game = { strange = setmetatable({}, {
            __index = function(_, id) return not told[id] end, __newindex = function(_, id) told[id] = true end }) } })
        w.quiet = true
        local early, late = {}, {}
        Every(w, function(name)
            Stands(w, "no item told yet, " .. name)
            early[name] = Seen.Whole(w, true)
        end, its[2])
        Fine(w, "no item told yet, " .. its[1])
        w.quiet = false
        for _ = 1, 4 do
            w.named()
            w.pass(1)
            Every(w, function() Seen.Tips(w) end, its[2])
        end
        Every(w, function(name) late[name] = Seen.Whole(w, true) end, its[2])
        local other = Scenes[its[1]](C.addonDir)
        Every(other, function(name) same(late[name], Seen.Whole(other, true), "all of them told by now, " .. name) end, its[2])
        local fewer = 0
        for name, words in pairs(early) do fewer = fewer + (words ~= late[name] and 1 or 0) end
        check(fewer >= 1, "pages that were waiting for a name, " .. its[1] .. ": " .. fewer)
        Fine(w, "all told, " .. its[1])
    end
end

------------------------------------------------------------------ a click on everything

-- Each piece that takes the mouse is clicked on its page as it opens, at the top of the list and at its end: no error, all in
-- its place after it; and a question it asks is closed again.
local function Clicks(w, what, button, only)
    local clicks = 0
    Every(w, function(name, key, side)
        local was = {}
        for field, value in pairs(w.ns.Menu.At().here) do was[field] = value end
        local function Open(foot)
            local here = {}
            for field, value in pairs(was) do here[field] = value end
            w.ns.Dialog.Close()
            if not w.env.KinetixPVPForeverFrame.shown then w.ns.Toggle() end
            w.ns.Page(key, side, here)
            w.ns.Redraw()
            local pane = w.ns.Column.Parts().pane
            local top = pane.offset
            if foot then pane.Move(1e6) end
            C.Come(w)
            return not (foot and pane.offset == top) and Seen(w) or nil
        end
        for turn = 1, 3 do
            local n = 1
            repeat
                local at = Open(turn == 3)
                local piece = at and at.Pieces(turn == 1)[n]
                if piece then
                    clicks = clicks + 1
                    w.click(piece, button)
                    w.pass(0.3)
                    local wrong = ""
                    if w.env.KinetixPVPForeverFrame.shown then
                        C.Come(w)
                        wrong = table.concat(C.Places(w).wrong, "; ")
                    end
                    same(#w.errors .. " " .. wrong, "0 ", ("%s, %s, a click on piece %d of part %d"):format(what, name, n, turn))
                end
                n = n + 1
            until not piece
        end
    end, only)
    Fine(w, "clicks, " .. what)
    Pictures(w)
    return clicks
end
do
    for _, its in ipairs({ { "week", "^pvp [hrcf]", 280 }, { "week", "^pvp [wqogl]", 80 }, { "week", "^pvp m", 190 },
        { "week", "^pvp s", 560 }, { "runs", "^pve [hac]", 140 }, { "runs", "^pve d", 440 }, { "runs", "^pve [gm]", 270 },
        { "runs", "^pve [spl]", 590 } }) do                                                                         -- in parts
        local clicks = Clicks(Scenes[its[1]](C.addonDir), its[1] .. " " .. its[2], "LeftButton", its[2])
        check(clicks >= its[3], ("enough to click on, %s: %d"):format(its[2], clicks))
    end
end
-- With others around him, the right button too: the small menu of a player, and what its lines do.
do
    for _, button in ipairs({ "LeftButton", "RightButton" }) do                                                     -- in parts
        local net, odoba, grim, zul, mortis = C.Guild()
        net.unite(grim, zul)
        net.group({ grim, zul })
        C.Pass(net, 5)
        grim.ns.Queue.Look("bg:489")
        zul.ns.Queue.Look("run:797")
        mortis.ns.Queue.Look("world")
        C.Pass(net, 70)
        C.Played(odoba, 90000, 489, "won", "Grimtusk Zulgar", { 5, 40000, 0 })
        C.Played(odoba, 5000, 529, "won", "Drozz")
        odoba.ns.Changed()
        odoba.pass(2)
        local clicks = 0
        for _, only in ipairs({ " summary", " people", " groups", "field bg:489", " world" }) do
            clicks = clicks + Clicks(odoba, "with his guild", button, only)
        end
        check(clicks > 60, "enough to click on with the " .. button .. ": " .. clicks)
        C.Fine(net, "clicks with his guild, " .. button)
    end
end

------------------------------------------------------------------ whoever plays

do
    local CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }
    local LEVELS = { 1, 10, 13, 19, 26, 34, 45, 52, 57, 59, 60, 60, 60 }
    local LOGS = { "empty", "week", "runs" }
    for n = 1, 36 do                                                                                                -- in parts
        math.randomseed(1000 * SEED + n)
        local class, level = CLASSES[(n - 1) % 9 + 1], LEVELS[math.random(#LEVELS)]
        local side = (n % 2 == 0) and "Alliance" or "Horde"
        local w = Scenes[LOGS[n % 3 + 1]](C.addonDir, { game = { class = class, level = level, faction = side } })
        local what = ("a %s of level %d, %s"):format(class, level, side)
        Every(w, function(name) Stands(w, what .. ", " .. name) end)
        -- Dungeons as they come, besides those of every.lua.
        local list = w.ns.Dungeons.LIST
        for _ = 1, 4 do
            local its = list[math.random(#list)]
            w.ns.OpenPlace(its.key)
            Stands(w, what .. ", " .. its.key)
        end
        Fine(w, what)
        Pictures(w)
    end
end

------------------------------------------------------------------ the tabs, and the way back

-- On which page he is, and which others the way back leads through.
local function Trail(w)
    local list = {}
    local function At() return Read.Where(w) .. (w.ns.Menu.At().here.place and " " .. w.ns.Menu.At().here.place or "") end
    list[1] = At()
    while w.ns.Menu.Before() and #list < 20 do
        w.ns.Back()
        list[#list + 1] = At()
    end
    return table.concat(list, " < ")
end
do
    local w = C.World(C.addonDir, { game = { level = 60 } }):load():ready()
    local function Tab(name)
        check(Seen(w).Click(name), "a click on the tab " .. name)
        C.Come(w)
    end
    w.ns.Toggle()
    same(Read.Where(w), "pvp summary", "a new one's window opens on the tab PVP")
    -- A page both tabs have stays as the other one is clicked, any other leads to that tab's Summary.
    local STAYS = { summary = true, history = true, career = true, challenges = true, people = true, groups = true, gear = true,
        macros = true, settings = true, look = true, mount = true }
    local done = {}
    for _, turn in ipairs({ { "pvp", "PVE", "pve" }, { "pve", "PVP", "pvp" } }) do
        Every(w, function(name, key, side)
            if side ~= turn[1] or done[side .. key] then return end
            done[side .. key] = true
            w.ns.Go(key, { place = w.ns.Menu.At().here.place })
            Tab(turn[2])
            same(Read.Where(w), turn[3] .. " " .. (STAYS[key] and key or "summary"), "the other tab from " .. name)
            Tab(turn[2] == "PVE" and "PVP" or "PVE")
            same(Read.Where(w), side .. " " .. (STAYS[key] and key or "summary"), "and back again, " .. name)
            -- Nothing is behind it but the page it is under.
            local under = STAYS[key] and w.ns.Pages.Get(key, side).under
            Tab(turn[2])
            same(Trail(w), turn[3] .. " " .. (STAYS[key] and key or "summary") .. (under and " < " .. turn[3] .. " " .. under or ""),
                "a new way, " .. name)
        end)
    end
    Fine(w, "the tabs")
end
do
    -- Which one he used last is where the window opens the next time, on its Summary; after the next login too.
    local w = C.World(C.addonDir, { game = { level = 60 } }):load():ready()
    w.ns.Toggle()
    Seen(w).Click("PVE")
    Seen(w).Click("Gear")
    same(Read.Where(w), "pve gear", "the other tab's Gear")
    w.ns.Toggle()
    same(Read.Where(w), "closed", "closed")
    w.ns.Toggle()
    same(Read.Where(w), "pve summary", "opened again: the same tab, on its Summary")
    w = w.again().ready()
    w.ns.Toggle()
    same(Read.Where(w), "pve summary", "and at the next login")
    -- A page of the other tab turns the tab; one about a place is gone as the tab is clicked.
    w.ns.OpenPlace("bg:489")
    same(Trail(w), "pvp field bg:489 < pve summary", "a battleground's page is of the tab PVP, and leads back")
    w.ns.OpenPlace("bg:489")
    Seen(w).Click("PVE")
    same(Trail(w), "pve summary", "the tab clicked: its Summary")
    w.ns.OpenPlace("run:797")
    same(Read.Where(w), "pve dungeon", "a dungeon's is of the tab PVE")
    Seen(w).Click("PVP")
    same(Trail(w), "pvp summary", "and gone as well")
    -- One page after the other, and the way back by the words over the name at the left.
    Seen(w).Click("Summary")
    w.ns.Go("field", { place = "bg:529" })
    w.ns.Go("history", { only = "bg:529" })
    w.ns.Go("field", { place = "bg:489" })
    check(Seen(w).Has("‹ History"), "back to the page before")
    Seen(w).Click("‹ History")
    same(Read.Where(w) .. " " .. tostring(w.ns.Menu.At().here.only), "pvp history bg:529", "as it was left")
    check(not Seen(w).Has("‹ Arathi Basin"), "a page with a word in the menu has none over it")
    w.ns.Back()
    check(Seen(w).Has("‹ Summary"), "back to the Summary")
    -- A page opened from itself, a dungeon's from a dungeon's, stands behind itself only where it was another one.
    w.ns.Page("dungeon", "pve", { place = "run:797" })
    w.ns.Page("dungeon", "pve", { place = "run:797" })
    w.ns.Page("dungeon", "pve", { place = "run:808" })
    same(Trail(w), "pve dungeon run:808 < pve dungeon run:797 < pvp field bg:529 < pvp summary", "each once")
    -- Opened by a card, with nothing before it: the page it is under.
    w.ns.Toggle()
    w.ns.OpenPlace("run:797")
    check(Seen(w).Has("‹ Summary") or Seen(w).Has("‹ All dungeons"), "with nothing before it: the page it is under")
    Fine(w, "the way back")
end
do
    -- With one of the two turned off there are no tabs; a page of the other one opens all the same.
    for _, its in ipairs({ { "pvp", "pve summary", "run:797", "pve dungeon", "bg:489", "pvp field" },
        { "pve", "pvp summary", "bg:489", "pvp field", "run:797", "pve dungeon" } }) do
        local w = C.World(C.addonDir, { game = { level = 60 } }):load():ready()
        C.Turn(w, "page:" .. its[1], false)
        w.ns.Toggle()
        same(Read.Where(w) .. ": " .. Seen(w).Tabs(), its[2] .. ": ", "no tabs without " .. its[1])
        w.ns.OpenPlace(its[3])
        same(Read.Where(w), its[4], "its own places")
        w.ns.OpenPlace(its[5])
        same(Read.Where(w), its[6], "and one of the other")
        Fine(w, "without " .. its[1])
    end
end

local list = {}
for name in pairs(missing) do list[#list + 1] = name end
table.sort(list)
check(asked > (_G.PART and 100 or 1000), "enough pictures asked for: " .. asked)
same(table.concat(list, " "), "", "every picture is one the game has (tests/pictures.txt)")
C.Done()
