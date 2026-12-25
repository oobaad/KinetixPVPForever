-- KinetixPVPForever's window: the pages Summary, History and Ranks with what each of them has on the stage, the way between
-- the pages, how the window is dragged and how large it is, the card after a game, the button on the minimap, and what a
-- fight forbids. The character's figure and the page Mount are stage_test.lua's, the other pages pages_test.lua's and
-- keys_test.lua's.
-- usage (from the project's folder): lua tests/window_test.lua KinetixPVPForever [write]
local addonDir = arg[1] or "KinetixPVPForever"
local World = dofile("tests/madeup_game.lua")
local Scenes = dofile("tests/scenes.lua")
local Places = dofile("tests/places.lua")
local Read = dofile("tests/read_window.lua")
local Boxes = dofile("tests/boxes.lua")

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

local function New(opt) return World(addonDir, opt).load() end
local function Frame(w) return w.env.KinetixPVPForeverFrame end
local function Char(w) return w.env.KinetixPVPForeverChar end
-- One of the logs of scenes.lua, its window open on a page.
local function Open(scene, page, opt)
    local w = Scenes[scene](addonDir, opt)
    Char(w).tab = page
    w.ns.Toggle()
    return w
end
local PAGES = { "summary", "history", "ranks", "career", "challenges", "macros", "gear", "groups", "settings", "mount", "people" }
local GOLD, WHITE = "1 0.82 0", "1 1 1"

-- The tooltip's lines, a word and its figure with a colon between; "" where there is none.
-- What a click does stands last there, in gray: a "+" behind the rest for one that shows something, "/" for one with Shift,
-- "^" for one that puts the most of it first, ">" for one that opens another page.
-- The Call to Arms on a battleground is in the window's gold.
local function Tip(w, piece)
    w.enterFrame(piece)
    local words, clicks = {}, ""
    for i, line in ipairs(w.tooltip.shown and w.tooltip.lines or {}) do
        local W = w.ns.W
        local click = line.text == W.SAY_IT and "/" or i > 1 and (line.text == W.SHOW_IT and "+" or line.text == W.MOST_FIRST
            and "^" or (line.text == W.TO_CAREER or line.text == W.TO_RANKS or line.text == W.BUYS_TIP) and ">") or nil
        local its = line.right and line.text .. ": " .. line.right or line.text
        check(click or clicks == "", "what a click does comes last")
        if click then clicks = clicks .. click else words[i] = its end
        local color = table.concat(line.color, " ") .. (line.right and ", " .. table.concat(line.rightColor, " ") or "")
        local wanted = click and table.concat(w.ns.Look.GRAY, " ") or line.right and GOLD .. ", " .. WHITE or i == 1 and WHITE
            or line.text:find(w.ns.W.CALLED, 1, true) == 1 and table.concat(w.ns.Look.GOLD, " ") or GOLD
        if color ~= wanted then same(color, wanted, "the color of " .. its) end
    end
    w.leaveFrame(piece)
    check(not w.tooltip.shown, "the tooltip goes with the pointer")
    return table.concat(words, " | ") .. (clicks ~= "" and " " .. clicks or "")
end
local function TabOf(w, key)
    if key == "mount" then return w.ns.MountButton.Parts().button end
    for _, word in ipairs(w.ns.Tabs.Parts().words) do if word.key == key then return word end end
end
local function Click(w, piece, what) check(piece and w.click(piece), "a click on " .. what) end
local function Pane(w) return w.ns.HistoryPvp.Parts().pane end
local function Wheel(w, turn) Pane(w).scroll.scripts.OnMouseWheel(Pane(w).scroll, turn) end
-- The row whose words begin so, the history scrolled to it where it is out of view.
local function Row(w, begins, n)
    local pane = Pane(w)
    if not Read.Piece(w, begins, n) then pane.Set(pane.height, 0) end
    while not Read.Piece(w, begins, n) do
        local before = pane.offset
        pane.Move(40)
        if pane.offset == before then return nil end
    end
    return Read.Piece(w, begins, n)
end
-- The rows of the history that are lit, in view; and the whole of it without that.
local function Lit(w)
    local found = {}
    for line in Read.List(w):gmatch("[^\n]+") do if line:find(" lit$") then found[#found + 1] = line:sub(1, -5) end end
    return table.concat(found, "; ")
end
local function Unlit(words) return (words:gsub(" lit%f[\n\0]", "")) end
-- Nothing wrong in how what is in view stands; what was cut short, if anything, in a line.
local function Stands(w, what, frame)
    local at = Places(w, frame)
    for _, wrong in ipairs(at.wrong) do check(false, what .. ": " .. wrong) end
    count = count + 1
    return table.concat(at.cut, ", ")
end

-- The card of the game with that number, as it begins; the made-up game.
local function CardOf(w, number)
    local char = Char(w)
    char.left = { key = char.log[number].key, entry = number, over = true, got = {} }
    w.ns.Switches.Set({ "card:bg", "card:run" }, false)
    w.ns.ResultCard.Switch()
    return w
end

------------------------------------------------------------------ built, opened, closed, moved

do
    local w = New()
    w.ready()
    check(Frame(w) == nil and not w.env.C_AddOns.IsAddOnLoaded("KinetixPVPForever_Window"), "nothing of the window until he opens it")
    w.env.SlashCmdList.KINETIXPVPFOREVER("")
    local f = Frame(w)
    same(f.width .. "x" .. f.height, "1040x600", "its size")
    local function At() return ("%s %s %.5g %.5g"):format(f.points[1][1], f.points[1][3], f.points[1][4], f.points[1][5]) end
    same(At(), "CENTER CENTER 0 0", "in the middle of the screen")
    check(f.shown, "/kpp opens it")
    same(("%s %s %s"):format(w.env.SLASH_KINETIXPVPFOREVER1, w.env.SLASH_KINETIXPVPFOREVER2, w.env.SLASH_KINETIXPVPFOREVER3),
        "/kpp /kpvp /opl", "the command, and those it had before")
    same(f.raised, 1, "above another window in the same place")
    same(w.sounds[#w.sounds], 839, "with the character window's sound")
    w.env.SlashCmdList.KINETIXPVPFOREVER("")
    check(not f.shown, "and closes it")
    same(w.sounds[#w.sounds], 840, "with its other sound")
    w.env.KinetixPVPForever_Toggle()
    check(f.shown, "the key's call opens it")
    check(w.click(w.ns.Tabs.Parts().cross) and not f.shown, "the cross closes it")
    same(Char(w).place, nil, "no place to be kept, as it was not dragged")
    check(w.env.BINDING_NAME_KINETIXPVPFOREVER_TOGGLE == "Open or close", "the key's name in the game's Keybindings")
    check(f.strata == "MEDIUM" and f.mouse and f.clamped and f.toplevel, "a window like the game's own")
    same(f.insets, nil, "nothing of it stands out of it but its edge")
    same(w.ns.look, nil, "no other addon's art asked for")

    -- Dragged by its empty parts, by a card, a row and the rank's bar; where it is let go it stays.
    w.ns.Toggle()
    w.drag(f, 100, -50)
    same(At() .. " " .. tostring(f.userPlaced), "CENTER CENTER 100 -50 false", "dragged, the game keeping no place of its own for it")
    local over = w.ns.RankCaption.Parts().block.overs[3]
    w.drag(over, -30.4, 20.2)
    same(At(), "CENTER CENTER 70 -30", "by a part that has a tooltip")
    same(table.concat(Char(w).place, " "), "70 -30", "kept with the character")
    w.drag(f, 5000, 5000)
    same(At(), "CENTER CENTER 180 94", "never out of the screen")
    f.scripts.OnDragStart(f)
    w.dragged = { -180, -94 }
    w.ns.Toggle()
    same(At() .. " " .. tostring(f.moving), "CENTER CENTER 0 0 nil", "closed while it is dragged: let go there")
    over.scripts.OnDragStop(over)
    same(At(), "CENTER CENTER 0 0", "and the mouse let go after that moves nothing")
    w.drag(f, 40, 10)
    local next = w.again().ready()
    next.ns.Toggle()
    same(("%.5g %.5g"):format(Frame(next).points[1][4], Frame(next).points[1][5]), "40 10", "the same at the next login")
    same(#w.blocked + #next.blocked, 0, "nothing the game forbids")
end
-- By any piece of it at all that takes the mouse, but for what is there to be dragged itself: a macro, onto a bar, the
-- piece of a bar that scrolls, and the character, who turns; and for the cross and a field to write in.
for _, scene in ipairs({ "week", "odds" }) do
    for _, page in ipairs(PAGES) do
        local w, taken = Open(scene, page), 0
        local macros, own = w.ns.MacrosPage.Parts(), { [w.ns.Tabs.Parts().cross] = true }
        for _, its in pairs(w.ns) do
            -- One that was not in view yet has no pieces.
            local there, parts = pcall(type(its) == "table" and its ~= w.ns.Switches and its.Parts or error)
            if there and parts.pane then own[parts.pane.knob] = true end
        end
        w.dragged = { 0, 0 }
        own[select(2, w.ns.Figure.Scene())] = true
        local at = Places(w)
        for _, f in ipairs(w.frames) do
            -- A button that has nothing to do is dim, and the mouse goes past it.
            if (f.Tell or f.mouse or f.kind == "Button") and f:IsVisible() and f.alpha ~= 0.38 and at.Inside(f)
                and not own[f] and f.kind ~= "EditBox" then
                taken = taken + 1
                check((f.mouse or f.kind == "Button") and f.drags and f.drags[1] == "LeftButton", "what takes the mouse can be dragged, on " .. page)
                f.scripts.OnDragStart(f)
                same(Frame(w).moving == true, f ~= macros.face and (f.its == nil or f.its.text == nil),
                    "and moves the window, but for a macro, on " .. page)
                if f.scripts.OnDragStop then f.scripts.OnDragStop(f) end
                check(not Frame(w).moving, "until it is let go")
            end
        end
        check(taken > 3, "some of those on " .. page .. ": " .. taken)
    end
end

-- In each of its three sizes: as many times as large, with its place kept in the screen's units, and never out of the
-- screen; nothing lies wrong in it, and dragged it goes as far as the mouse does.
do
    local w = Open("week", "settings")
    local f = Frame(w)
    local function Middle()
        local x, y = f:GetCenter()
        return ("%.0f %.0f"):format(x * f:GetScale() - 1399 / 2, y * f:GetScale() - 787 / 2)
    end
    w.drag(f, 60, -20)
    same(Middle(), "60 -20", "dragged")
    for i, its in ipairs({ { "90%", 0.9, "231 -123" }, { "100%", 1, "180 -93" }, { "115%", 1.15, "102 -48" } }) do
        w.ns.Page("settings")
        local sizes = Boxes.Row(w, "size").pick
        Click(w, sizes.choices[i], its[1])
        same(sizes.choices[i].text.text .. " " .. f:GetScale(), its[1] .. " " .. its[2], "its size")
        same(Middle(), "60 -20", "where it stood, at " .. its[1])
        for _, page in ipairs({ "summary", "history", "ranks" }) do
            w.ns.Page(page)
            w.watch(0.5)
            same(Stands(w, page .. " at " .. its[1]), "", "nothing cut")
        end
        w.drag(f, 10, 5)
        same(Middle(), "70 -15", "dragged on as far as the mouse goes, at " .. its[1])
        w.drag(f, 5000, -5000)
        same(Middle(), its[3], "and no further than the screen, at " .. its[1])
        w.drag(f, 60 - Char(w).place[1], -20 - Char(w).place[2])
    end
    local next = w.again().ready()
    next.ns.Toggle()
    same(("%g %.0f %.0f"):format(Frame(next):GetScale(), next.ns.char.place[1], next.ns.char.place[2]), "1.15 60 -20",
        "size and place the same at the next login")
end

------------------------------------------------------------------ since when a figure counts

do
    local w = Open("day", "summary")
    local parts = w.ns.SummaryPvp.Parts()
    local function Since() return Tip(w, parts.heads.honor.over) .. " / " .. Tip(w, parts.heads.points.over) end
    same(Since(), "Honor | Since December 18 / Rank Points | Since December 18 | They raise your rank.", "over the columns of the Summary")
    -- The game counts every game he ever played, of a battleground it tells of; what of those the log knows is told beside
    -- them, and what it gave is from then on.
    w.game.stats[52], w.game.stats[105] = "74", "38"
    w.ns.Redraw()
    same(Read.Fields(w):match("^[^\n]+"), "Warsong 38–36 | honor 635 | points 200", "all there ever were")
    same(Read.All(w), "38–36, 51% won | Last 5: WLLLL | Honor, Rank Points", "over the rows too")
    same(Tip(w, parts.rows[1]) .. " / " .. Tip(w, parts.record.over), "Warsong Gulch | Since December 18: 1–4 / "
        .. "All battlegrounds | Played: 74 | Since December 18: 1–4 >", "and of those the log's")
    same(Tip(w, parts.rows[1].overs.honor), "635 honor | Earned in Warsong Gulch since December 18.", "its honor since then")
    -- Won and lost: what the game counts as played and not won. Fewer than the log knows: the log's.
    w.game.stats[52], w.game.stats[105] = "4", "1"
    w.ns.Redraw()
    same(Read.All(w), "1–4, 20% won | Last 5: WLLLL | Honor, Rank Points", "a count that is behind the log's")
    same(Tip(w, parts.rows[1]) .. " / " .. Tip(w, parts.record.over), "Warsong Gulch / All battlegrounds | Played: 5 >", "nothing more of them")
    w = Open("empty", "summary")
    parts = w.ns.SummaryPvp.Parts()
    check(not (parts.heads.honor.shown or parts.heads.honor.over.shown or parts.heads.points.shown), "no head over nothing at all")
end

------------------------------------------------------------------ who he is

do
    local w = Open("day", "summary")
    local block = w.ns.RankCaption.Parts().block
    local HIM = "Stone Guard Odoba | 1,135 / 1,650 | 515 to Blood Guard, 6 wins | 8,177 honor | 2,190 kills | Icon-6"
    for _, page in ipairs(PAGES) do
        w.click(TabOf(w, page))
        w.watch(0.2)
        -- At his feet on the Summary; every other page has its own words there.
        same(block.name:IsVisible(), page == "summary", "his rank, on " .. page)
        if block.name:IsVisible() then same(Read.Block(block), HIM, "his rank on " .. page) end
        same(Read.Filled(w, 1650), "0-1135, none", "filled as far as the points go, on " .. page)
    end
    w.click(TabOf(w, "summary"))
    same(Read.Person(w), HIM, "on the Summary again")
    same(Read.Tone(block.title) .. " " .. Read.Tone(block.name), "ffd27d f6ecd9", "the title gold, the name light")
    same(("%g %g"):format(block.title.fontSize, block.name.fontSize), "28 18", "the title the larger")
    local more = "6 Stone Guard | Rank Points: 7,885 | Weekly maximum: Lieutenant General"
        .. " | Warsong Gulch, Arathi Basin, Darkspear Islands: 6 wins, 100 each >"
    for i, piece in ipairs({ "medal", "names", "bar" }) do same(Tip(w, block.overs[i]), more, "more of it under the pointer: " .. piece) end
    -- Each of those lies over what it tells of.
    local at = Places(w)
    for i, pieces in ipairs({ { block.medal.sign, block.medal.number }, { block.title, block.name }, { block.bar.edge[1], block.rest } }) do
        local over = at.Rect(block.overs[i])
        for _, piece in ipairs(pieces) do
            local its = at.Rect(piece)
            check(over[1] <= its[1] + 0.01 and over[2] <= its[2] + 0.01 and over[3] >= its[3] - 0.01 and over[4] >= its[4] - 0.01,
                "all of it under the pointer, " .. i)
        end
    end
    same(Tip(w, block.facts[2].over), "Kills >", "and of the kills their name alone, as long as the game's statistics have none")
    w.game.stats[1115], w.game.stats[1114], w.game.stats[381] = "1,900", "290", "38"
    same(Tip(w, block.facts[2].over), "Kills | In battlegrounds: 2,190 | World PVP: 38 >", "where they were")
    w.game.stats[1115], w.game.stats[1114], w.game.stats[381] = nil, nil, nil
    -- A click on any of it opens the page that has all of it: his rank the Ranks, his honor what there is for it, his kills
    -- and all he won and lost the Career; and nothing of that is left on the Summary.
    for _, its in ipairs({ { block.overs[1], "Ranks", "his medal" }, { block.overs[2], "Ranks", "his name" },
        { block.overs[3], "Ranks", "the bar" }, { block.facts[1].over, "Gear", "his honor" },
        { block.facts[2].over, "Career", "his kills" }, { w.ns.SummaryPvp.Parts().record.over, "Career", "all he won and lost" } }) do
        Click(w, its[1], its[3])
        w.pass(1)
        same(Read.Tabs(w), its[2], "a click on " .. its[3])
        if its[2] == "Gear" then same(Read.Slot(w):match("^[^\n]+"), "Honor", "all there is for honor") end
        Click(w, TabOf(w, "summary"), "Summary")
        w.pass(1)
        same(Read.Tabs(w) .. ", " .. Read.Person(w), "Summary, " .. HIM, "and back from " .. its[3])
    end

    -- Rank Points that come while it is open move it at once.
    w.points(515)
    w.pass(5)
    w.ns.NewRankPage.Close()
    same(Read.Person(w) .. ", " .. Read.Filled(w, 1800),
        "Blood Guard Odoba | 0 / 1,800 | 1,800 to Legionnaire, 18 wins | 8,177 honor | 2,190 kills | Icon-7, none, none",
        "a rank reached: its emblem, and from nothing")
    w.points(450)
    w.pass(5)
    same(Read.Filled(w, 1800), "0-450, none", "and on from there")
    w.kill()
    w.pass(5)
    check(Read.Person(w):find("2,191 kills", 1, true) ~= nil, "a kill counts at once")
    -- The game tells of a rank and of the points into it one after the other: for a moment they may be too many, or none.
    for _, its in ipairs({ { 99999, "1,800 / 1,800 | 0 to Legionnaire", "0-1800, none" },
        { -50, "0 / 1,800 | 1,800 to Legionnaire, 18 wins", "none, none" } }) do
        w.game.stale = its[1]
        w.ns.Redraw()
        same(block.bar.text.text .. " | " .. block.rest.text .. ", " .. Read.Filled(w, 1800), its[2] .. ", " .. its[3],
            "told " .. its[1] .. " points into it")
    end
    w.game.stale = nil
    w.ns.Redraw()

    -- At the highest where the game tells a threshold all the same (topNeed), as it may: nothing to come, no wins.
    w = New({ game = { total = 24750, limit = 14, topNeed = 2500 } }).ready()
    w.ns.Toggle()
    same(Read.Person(w), "High Warlord Odoba | Highest rank | 1,200 honor | 812 kills | Icon-14", "the highest, a threshold told")
    same(Tip(w, w.ns.RankCaption.Parts().block.overs[1]), "14 High Warlord | Rank Points: 24,750 >", "and no wins under the pointer")

    -- Below the first rank, at the highest, with a single kill or none, and where the game tells of no rank.
    for _, its in ipairs({ { 100, "Odoba | 100 / 750 | 650 to Scout, 7 wins | 1,200 honor | 1 kill | Icon-Horde", "0-100, none", 750, 1 },
        { 0, "Odoba | 0 / 750 | 750 to Scout, 8 wins | 1,200 honor | Icon-Horde", "none, none", 750, 0 },
        { 800, "Scout Odoba | 50 / 900 | 850 to Grunt | 1,200 honor | 812 kills | Icon-1", "0-50, none", 900, nil, 1,
            "1 Scout | Rank Points: 800 | Weekly maximum: Scout >" },
        { 24750, "High Warlord Odoba | Highest rank | 1,200 honor | 812 kills | Icon-14", "0-1, none", 1 },
        { 30000, "High Warlord Odoba | Highest rank | 1,200 honor | 812 kills | Icon-14", "0-1, none", 1 } }) do
        w = New({ game = { total = its[1], limit = its[6] or 14, kills = its[5] or 812 } }).ready()
        w.ns.Toggle()
        same(Read.Person(w) .. ", " .. Read.Filled(w, its[4]), its[2] .. ", " .. its[3], "at " .. its[1] .. " Rank Points")
        block = w.ns.RankCaption.Parts().block
        local medal = block.medal
        same(medal.number.shown and medal.number.text or "none", its[1] < 750 and "none" or its[1] < 24750 and "1" or "14",
            "the rank's number on its medal at " .. its[1])
        check(medal.rim.shown == medal.number.shown and medal.disc.shown == medal.number.shown, "the number whole, or none of it")
        same(Tip(w, block.overs[1]), its[7] or its[1] > 1000 and "14 High Warlord | Rank Points: " .. w.ns.Thousands(its[1])
            .. " >" or "",
            "under the pointer at " .. its[1])
        w.game.limit = 0
        w.ns.Redraw()
        check(not Tip(w, block.overs[1]):find("maximum", 1, true), "no limit told, none of it at " .. its[1])
    end
    w = Scenes.day(addonDir)
    w.env.C_MajorFactions = nil
    w.ns.Toggle()
    same(Read.Person(w), "Odoba | 8,177 honor | 2,190 kills | Icon-Horde", "no rank told")
    local medal = w.ns.RankCaption.Parts().block.medal
    check(not (medal.number.shown or medal.rim.shown or medal.disc.shown), "and no number")
    same(Tip(w, w.ns.RankCaption.Parts().block.overs[1]), "", "nothing more of it")
    same(Stands(w, "no rank told"), "", "nothing cut")
    w = Scenes.day(addonDir, { game = { faction = "Alliance" } })
    w.env.C_MajorFactions = nil
    w.ns.Toggle()
    same(Read.Person(w), "Odoba | 8,177 honor | 2,190 kills | Icon-Alliance", "nor the Alliance's")
    w = Scenes.day(addonDir)
    for rank = 5, 18 do w.env["PVP_RANK_" .. rank .. "_0"] = nil end
    w.ns.Toggle()
    same(Read.Person(w), "Rank 6 Odoba | 1,135 / 1,650 | 515 to Rank 7, 6 wins | 8,177 honor | 2,190 kills | Icon-6",
        "no titles told: the ranks' numbers")
    same(Tip(w, w.ns.RankCaption.Parts().block.overs[1]), "6 Rank 6 | Rank Points: 7,885 | Weekly maximum: Rank 11"
        .. " | Warsong Gulch, Arathi Basin, Darkspear Islands: 6 wins, 100 each >", "under the pointer")
    w.ns.Page("ranks")
    same(Read.Ranks(w):match("^[^:]+") .. " / " .. Read.RankStage(w):match("^[^|]+"), "[7 Rank 7], 515 to go, 6 wins, 1,135 / 1,650 / Rank 7 ",
        "on the Ranks")
    CardOf(w, 1).watch(5)
    same(Read.Card(w):match("[^|]+|[^|]+$"), " 1,035 / 1,650 | 7 wins to Rank 7", "and on the card")

    -- Every rank of both sides, at its beginning and just before its end: its words have room, here and on the card; the
    -- longest title with the longest name the game allows.
    for _, side in ipairs({ "Horde", "Alliance" }) do
        local s = New({ game = { total = 0, limit = 14, faction = side } }).ready()
        s.travel(489)
        s.pass(60)
        s.matchOver(side == "Horde" and 0 or 1, 600)
        s.honor(100, 49)
        s.points(100)
        s.travel(1446)
        s.pass(5)
        s.watch(5)
        s.ns.Toggle()
        for _, total in ipairs({ 0, 1, 749, 750, 1649, 1650, 2699, 2700, 3899, 3900, 5249, 5250, 6749, 6750, 8399, 8400, 10199, 10200,
            12149, 12150, 14249, 14250, 16599, 16600, 19099, 19100, 21749, 21750, 24749, 24750 }) do
            s.game.total, Char(s).total = total, total
            s.ns.Redraw()
            s.ns.ResultCard.Switch()
            s.ns.ResultCard.Switch()
            s.watch(4)
            same(Stands(s, side .. " at " .. total), "", "room at " .. total)
            same(Stands(s, side .. "'s card at " .. total, s.ns.ResultCard.Frame()), "", "room on the card at " .. total)
            -- "515 to Blood Guard, 6 wins" under him, and "6 wins to Blood Guard" on the card.
            local words, card = s.ns.RankCaption.Parts().block.rest, s.ns.ResultCard.Frame().words
            local next, wins = words.text:match("^[%d,]+ to (.-), (.*wins?)$")
            same(card.text .. " " .. card.fontSize, (next and wins .. " to " .. next or words.text) .. " 12",
                "the card says the same, in its own size")
            same(words.fontSize, 15, "in its own size: " .. words.text)
        end
        s.game.name, s.game.total = "Wwwwwwwwwwww", side == "Horde" and 16600 or 3900
        s.ns.Redraw()
        same(Stands(s, side .. ": a long name"), "", "nothing cut")
        local p = s.ns.RankCaption.Parts().block
        check(p.title.fontSize < 28 and p.title.fontSize >= 16 and math.abs(p.name.fontSize / p.title.fontSize - 18 / 28) < 0.01,
            "both smaller: " .. p.title.fontSize .. " and " .. p.name.fontSize)
        local at_ = Places(s)
        check(at_.Rect(p.name)[3] <= at_.Rect(p.bar.edge[1])[3] + 0.01, "they end where the bar under them does")
    end
end

------------------------------------------------------------------ the way between the pages

do
    local w = Open("day", nil)
    local parts = w.ns.Tabs.Parts()
    same(Read.Menu(w) .. " / " .. Read.Tabs(w), "Summary, History, Ranks, Career, Challenges, Guild, Groups, Gear, "
        .. "Macros, Settings / Summary",
        "a word for every page, the Summary first")
    local function Seen()
        local words = {}
        for key, its in pairs({ summary = w.ns.SummaryPvp, history = w.ns.HistoryPvp, ranks = w.ns.RanksPage, career = w.ns.CareerPvp,
            macros = w.ns.MacrosPage, gear = w.ns.GearPage, groups = w.ns.GroupsPage, people = w.ns.GuildPage, settings = w.ns.SettingsPage,
            challenges = w.ns.ChallengesPage, mount = w.ns.MountsPage, ["a battleground"] = w.ns.DetailPage, ["a new rank"] = w.ns.NewRankPage }) do
            local page = its.Parts().page
            if page:IsVisible() then words[#words + 1] = key end
            -- What a page writes on the stage comes and goes with it.
            check(page.caption:IsVisible() == page:IsVisible() and page.caption.alpha == page.alpha, "its words on the stage with it: " .. key)
        end
        return table.concat(words, " ")
    end
    same(Seen(), "summary", "that page alone")
    same(Read.Tone(parts.words[1].text) .. " " .. Read.Tone(parts.words[2].text), "ffdf9a cfc6d8", "the one in view bright")
    -- They stand along the window's top, in one line and one size, the first over his left side and the last before the
    -- cross, as far from each other as any two; every one is there on every page, and none ever moves.
    local function Line()
        local at, apart, last, all = Places(w), nil, nil, {}
        for i, word in ipairs(parts.words) do
            local text = at.Rect(word.text)
            local gap = last and text[1] - last
            apart, last = apart or gap, text[3]
            check(word:IsVisible() and word.text.fontSize == 15 and math.abs((text[2] + text[4]) / 2 - 30) < 0.01, "in line: " .. word.key)
            check(not gap or math.abs(gap - apart) < 0.01 and gap > 30, ("room before %s: %s"):format(word.key, gap))
            all[i] = ("%.1f"):format(text[1])
        end
        local cross = at.Rect(parts.cross)
        check(math.abs(last - 976) < 0.01 and cross[1] > last + 15 and cross[3] < 1035, "then the cross, before the window's edge")
        check(math.abs((cross[2] + cross[4]) / 2 - 30) < 0.01, "in one line with them")
        return table.concat(all, " ")
    end
    local stood = Line()
    same(stood:match("^%S+"), "168.0", "from the left, after the two halves of the window")
    -- Those are two plates as wide as each other at the window's left end, the one in view lit, and a thin line after them.
    do
        local at = Places(w)
        local one, other = at.Rect(parts.sides[1]), at.Rect(parts.sides[2])
        same(("%.0f %.0f %.0f %.0f"):format(one[1], one[3], other[1], other[3]), "32 84 88 140", "two halves, over his left side")
        check(math.abs((one[2] + one[4]) / 2 - 30) < 0.01 and one[2] == other[2] and one[4] == other[4], "in line with the words")
        same(Read.Button(parts.sides[1]) .. " " .. Read.Button(parts.sides[2]), "[PVP] PVE", "the first one lit")
        check(Tip(w, parts.sides[2]):find("^PVE | ") ~= nil, "what the other one has: " .. Tip(w, parts.sides[2]))
    end
    -- Under the one in view a short line of light, gone at both its ends, a little longer than the word.
    local function Under(word)
        local at = Places(w)
        local one, other, text = at.Rect(word.line[1]), at.Rect(word.line[2]), at.Rect(word.text)
        return math.abs(one[3] - other[1]) < 0.01 and math.abs((one[1] + other[3]) / 2 - (text[1] + text[3]) / 2) < 0.01
            and math.abs(one[1] + 9 - text[1]) < 0.01 and one[2] > text[4] and math.abs(one[4] - one[2] - 2) < 0.01
    end
    check(Under(parts.words[1]), "a line of light under the Summary")
    Click(w, TabOf(w, "history"), "History")
    same(Read.Tabs(w) .. " " .. Seen() .. " " .. w.sounds[#w.sounds], "History history " .. w.env.SOUNDKIT.IG_CHARACTER_INFO_TAB,
        "the History, with a sound")
    check(Under(TabOf(w, "history")), "and under the History")
    -- A page comes up softly, and all there after a moment.
    local page = w.ns.HistoryPvp.Parts().page
    same(page.alpha, 0, "not to be seen at first")
    w.watch(0.1)
    check(page.alpha > 0.5 and page.alpha < 0.8, "on its way: " .. page.alpha)
    w.watch(0.1)
    same(page.alpha .. " " .. page.caption.alpha, "1 1", "all of it there")
    w.ns.Redraw()
    same(page.alpha, 1, "and it does not come again as it is drawn anew")
    local many = #w.sounds
    Click(w, TabOf(w, "history"), "History again")
    same(#w.sounds, many, "once more: nothing")
    local ranks = TabOf(w, "ranks")
    w.enterFrame(ranks)
    same(Read.Tone(ranks.text), "ffffff", "white under the pointer")
    w.leaveFrame(ranks)
    same(Read.Tone(ranks.text), "cfc6d8", "and back")
    w.enterFrame(TabOf(w, "history"))
    same(Read.Tone(TabOf(w, "history").text), "ffdf9a", "the lit one as it is")
    w.leaveFrame(TabOf(w, "history"))
    -- Every word leads to its page, says what is on it, and is there on every other; the same is on the page Mount, which a
    -- button of its own leads to, and on a battleground's.
    local tips = {}
    for _, from in ipairs({ "summary", "gear", "settings", "mount" }) do
        for _, word in ipairs(parts.words) do
            Click(w, TabOf(w, "summary"), "Summary")
            if from ~= "summary" then Click(w, TabOf(w, from), from) end
            Click(w, word, word.key)
            same(Read.Tabs(w) .. " " .. Seen(), word.text.text .. " " .. word.key, "its page, from " .. from)
            same(Line(), stood, "where they were, on " .. word.key)
            local tip = Tip(w, word)
            check(tip == w.ns.W.PAGE_TIPS[word.key] and (tips[tip] or word.key) == word.key, "what is on it: " .. tip)
            tips[tip] = word.key
            same(Stands(w, "the menu on " .. word.key), "", "nothing cut")
        end
    end
    Click(w, TabOf(w, "summary"), "Summary")
    Click(w, w.ns.SummaryPvp.Parts().rows[1], "Warsong Gulch's row")
    same(Read.Tabs(w) .. " " .. Seen(), "Summary a battleground", "on a battleground's page the Summary's is lit")
    Click(w, TabOf(w, "summary"), "Summary")
    same(Seen(), "summary", "and leads back to it")
    Click(w, ranks, "Ranks")
    same(Seen(), "ranks", "the Ranks")
    local next = w.again().ready()
    next.ns.Toggle()
    same(Read.Tabs(next), "Summary", "it opens on Summary again, whatever page it was left on")
    -- An older version's page, which is no more.
    Char(next).tab = "week"
    next.ns.Redraw()
    same(Read.Tabs(next), "Summary", "the first one instead")
    -- Closed on another page and opened again in the same session, it is on Summary too.
    Click(next, TabOf(next, "career"), "Career")
    next.ns.Toggle()
    next.ns.Toggle()
    same(Read.Tabs(next), "Summary", "closed and opened again: on Summary")
    -- Hidden with the whole interface (Alt-Z) it is not closed: it comes back as it was, without a sound; and while nothing
    -- is to be seen its key does nothing.
    next.ns.Page("ranks")
    local heard, window = #next.sounds, next.env.KinetixPVPForeverFrame
    next.env.UIParent:Hide()
    check(not window:IsVisible(), "hidden with the rest")
    next.ns.Toggle()
    next.pass(1)
    next.env.UIParent:Show()
    check(window:IsVisible(), "and back")
    same(Read.Tabs(next), "Ranks", "on the same page")
    same(#next.sounds, heard, "without a sound")
    next.ns.Toggle()
    next.ns.Toggle()
    same(Read.Tabs(next), "Summary", "closed after that: on Summary once more")

    -- The honor on hand, beside his kills, out of the most that can be held; spent it is less at once, and none is nothing.
    local fact = next.ns.RankCaption.Parts().block.facts[1]
    same(Tip(next, fact.over), "Honor: 8,177 of 25,000 >", "under the pointer")
    next.honor(25000 - 8177)
    next.pass(1)
    same(Tip(next, fact.over), "Honor: 25,000 of 25,000 | " .. next.ns.W.AT_CAP_TIP .. " >", "the most there can be")
    check(Read.Person(next):find("| 25,000 honor at cap |", 1, true) ~= nil and Read.Tone(fact.note) == "ffd27d", "said beside it, in gold")
    next.honor(8177 - 25000)
    next.pass(1)
    next.honor(-177)
    next.pass(1)
    check(Read.Person(next):find("| 8,000 honor |", 1, true) ~= nil, "spent")
    next.honor(-8000)
    next.pass(1)
    check(not Read.Person(next):find("honor", 1, true), "none left")
    check(not Tip(next, fact.over):find("Honor", 1, true), "nor anything of it under the pointer")
    next.env.C_CurrencyInfo.GetCurrencyInfo = function() return { quantity = 500 } end
    next.ns.Redraw()
    same(Tip(next, fact.over), "Honor: 500 >", "the most there is not told")
    next.env.C_CurrencyInfo = nil
    next.ns.Redraw()
    check(not Read.Person(next):find("honor", 1, true), "not told")
    local cross = next.ns.Tabs.Parts().cross
    next.enterFrame(cross)
    same(Read.Tone(cross.art), "ffffff", "the cross lights up")
    next.leaveFrame(cross)
    same(Read.Tone(cross.art), "cfc6d8", "and goes back")
end

------------------------------------------------------------------ the Summary

do
    local FORCES = { [889] = { 5950, 5, 3000, 9000 }, [510] = { 100, 4, 0, 3000 }, [729] = { -500, 3, -3000, 0 },
        [2798] = { 42700, 8, 42000, 42999 } }
    local w = Open("week", "summary", { game = { reputation = FORCES, items = { [20558] = 3, [20559] = 20, [274895] = 6 }, bank = { [20559] = 4 } } })
    same(Read.Fields(w), table.concat({ "Warsong 4–8 | honor 1,930 | points 495 | marks of Warsong 3 | Friendly 49%",
        "Arathi 0–1 | honor 212 | points 25 | marks of Arathi 24 | Neutral 3%",
        "Alterac 4–8 | honor 2,796 | points 540 | Unfriendly 83%",
        "Darkspear 1–0 | honor 490 | points 120 | marks of Darkspear 6 | Exalted 100%" }, "\n"), "a row for each battleground")
    same(Read.Others(w), "World PVP, 14 kills | honor 118\nQuests, 7 of 10 | honor 4,085 | points 5,500", "then the world with its kills, "
        .. "then the quests, of those since the log began")
    same(Read.All(w), "9–17, 35% won | Last 20: LLWLLWLLWLLWLLWWLLLL | Honor, Rank Points", "over them all games together, and the last ones")
    same(Stands(w, "the Summary"), "", "nothing cut")
    local parts = w.ns.SummaryPvp.Parts()
    local tones, files = {}, {}
    for i, row in ipairs(parts.rows) do
        tones[i] = row.back.shown and Read.Tone(row.word) or "-"
        files[i] = tostring(row.painting.whole[1].file):match("[^\\]+$") .. (row.painting.whole[1].gray and " gray" or "")
            .. (row.sign.shown and " " .. Read.Art(row.sign) or "")
    end
    same(table.concat(tones, " "), "85d173 e8c66b de674d 85d173 - -", "a reputation green from Friendly up, yellow below that, red below Neutral")
    same(table.concat(files, ", "), "131883, 131820, 131861, 8423398 gray, 7963779, QuestBG questnormal",
        "each over its own painting, the quests with the mark of one who has some")
    -- Its whole name under the pointer; over its reputation how far that is, of how much, and what is left to the next.
    for i, want in ipairs({ "Warsong Gulch", "Arathi Basin", "Alterac Valley | Rank Points: None", "Darkspear Islands" }) do
        same(Tip(w, parts.rows[i]), want, "under the pointer, row " .. i)
    end
    for i, want in ipairs({ "Faction 889 | Friendly: 2,950 / 6,000 | 3,050 to Honored",
        "Faction 510 | Neutral: 100 / 3,000 | 2,900 to Friendly", "Faction 729 | Unfriendly: 2,500 / 3,000 | 500 to Neutral",
        "Faction 2798 | Exalted" }) do
        same(Tip(w, parts.rows[i].standing), want, "over its reputation, row " .. i)
        local at = Places(w)
        local over, word, bar = at.Rect(parts.rows[i].standing), at.Rect(parts.rows[i].word), at.Rect(parts.rows[i].back)
        check(over[1] < math.min(word[1], bar[1]) and over[3] > math.max(word[3], bar[3]), "over the word and the bar, row " .. i)
    end
    for i = 5, 6 do check(not parts.rows[i].standing.shown, "no reputation there, row " .. i) end
    -- Over each figure what it is, and since when.
    local since = w.ns.Dates.Date(w.ns.Game.DayOf(Char(w).since))
    local function Figures(i)
        local words = {}
        for _, key in ipairs({ "honor", "points", "marks" }) do
            local over = parts.rows[i].overs[key]
            if over.shown then words[#words + 1] = Tip(w, over) end
        end
        return table.concat(words, " || ")
    end
    same(Figures(1), ("1,930 honor | Earned in Warsong Gulch since %s. || 495 Rank Points | Earned in Warsong Gulch since "
        .. "%s. | They raise your rank. || Marks of Honor | 3 in your bags and the bank."):format(since, since), "a battleground's")
    same(Figures(5), ("118 honor | Earned in World PVP since %s."):format(since), "the world's")
    same(Figures(6), "4,085 honor | Earned from PVP quests. || 5,500 Rank Points | Earned from PVP quests. | They raise your rank.",
        "the quests', what they gave before the log with them")
    local ByID = w.env.C_Item.GetItemNameByID
    w.env.C_Item.GetItemNameByID = function(id) return id == 20559 and "Arathi Basin Mark of Honor" or ByID(id) end
    same(Tip(w, parts.rows[2].overs.marks), "Arathi Basin Mark of Honor | 24 in your bags and the bank.", "a mark by its name")
    w.env.C_Item.GetItemNameByID = ByID
    -- The row stays lit under them, and a click there is the row's; the plate at the page's top leads back.
    for _, over in ipairs({ parts.rows[1].overs.honor, parts.rows[1].standing }) do
        w.enterFrame(over)
        check(parts.rows[1].light.shown, "the row lit under it")
        w.leaveFrame(over)
        Click(w, over, "a figure or a reputation")
        same(Read.Field(w):match("^[^\n]+"), "Warsong Gulch 4–8, 33% won", "the row's own page")
        Click(w, w.ns.DetailPage.Parts().plate, "back")
    end
    -- The row under the pointer is lit all over, and no longer than that.
    for i, row in ipairs(parts.rows) do
        w.enterFrame(row)
        local at = Places(w)
        local one, other = at.Rect(row.light), at.Rect(row)
        check(row.light.shown and math.abs(one[1] - other[1]) + math.abs(one[2] - other[2]) + math.abs(one[3] - other[3])
            + math.abs(one[4] - other[4]) < 0.01, "lit, row " .. i)
        w.leaveFrame(row)
        check(not row.light.shown, "and dark again, row " .. i)
    end
    -- A click on a battleground's opens its page, and so does one on the world's or the quests'.
    for i, want in pairs({ [5] = "World PVP, 14 kills", [6] = "Week 8, Kill 25 players in the Battle Ring" }) do
        Click(w, parts.rows[i], "row " .. i)
        same(Read.Field(w):match("^[^\n]+"), want, "its own page, row " .. i)
        Click(w, w.ns.DetailPage.Parts().plate, "back")
    end
    local many = #w.sounds
    Click(w, parts.rows[2], "a battleground's")
    check(not parts.page:IsVisible() and #w.sounds == many + 1 and w.sounds[many + 1] == w.env.SOUNDKIT.IG_CHARACTER_INFO_TAB,
        "its own page, with the sound of a page turned")
    Click(w, w.ns.DetailPage.Parts().plate, "back")
    check(parts.page:IsVisible(), "and back")
    -- What comes while it is in view: marks, a reputation, a game.
    w.marks(20560, 3)
    w.game.reputation[510] = { 3000, 5, 3000, 9000 }
    w.fire("UPDATE_FACTION")
    w.pass(0.02)
    same(Read.Fields(w):match("Arathi[^\n]+\n[^\n]+"), "Arathi 0–1 | honor 212 | points 25 | marks of Arathi 24 | Friendly 0%\n"
        .. "Alterac 4–8 | honor 2,796 | points 540 | marks of Alterac 3 | Unfriendly 83%", "marks and a reputation that came")
    w.travel(529)
    w.pass(60)
    w.theEnd(0, 900, 150)
    w.pass(5)
    same(Read.Fields(w):match("Arathi[^\n]+"), "Arathi 1–1, Call to Arms | honor 1,112 | points 175 | marks of Arathi 24 | Friendly 0%",
        "and a game: a win of 150 Rank Points tells of the Call to Arms")
    same(Read.All(w), "10–17, 37% won | Last 20: LWLLWLLWLLWLLWWLLLLW | Honor, Rank Points", "it is the last one now, and the oldest is gone")
end

-- The last games over the rows, the newest at the right end: a stroke up for a win, one down for a loss, no word of a draw
-- or of one that was left; under the pointer which game it was, and a click opens it in the History.
do
    local w = Open("week", "summary")
    local parts, log = w.ns.SummaryPvp.Parts(), Char(w).log
    local numbers = {}
    for number, entry in ipairs(log) do
        if entry.result == "won" or entry.result == "lost" then numbers[#numbers + 1] = number end
    end
    same(#numbers .. " " .. #parts.ticks .. " " .. parts.lately.text, "26 20 Last 20", "twenty of them")
    local at, before, middle = Places(w), nil, nil
    for i, tick in ipairs(parts.ticks) do
        local entry = log[numbers[#numbers - 20 + i]]
        same(log[tick.number], entry, "in their order, " .. i)
        local its = at.Rect(tick.art)
        local won = entry.result == "won"
        middle = middle or (won and its[4] or its[2])
        check(Read.Tone(tick.art) == (won and "73e073" or "ff7361") and (won and its[4] <= middle + 2.01 or not won and its[2] >= middle - 2.01)
            and its[4] - its[2] == 13, "up and green for a win, down and red for a loss, " .. i)
        check(not before or math.abs(its[1] - before - 12) < 0.01, "as far apart as any two, " .. i)
        before = its[1]
    end
    check(math.abs(before + 8 - 1016) < 0.01, "the last one at the page's right end")
    log[#log].score = { 0, 3 }
    same(Tip(w, parts.ticks[20]) .. " / " .. Tip(w, parts.ticks[14]), "Warsong Gulch | Lost 0–3: Fri, Dec 18, 12:37 PM + / "
        .. "Arathi Basin | Lost: Thu, Dec 17, 9:04 PM +", "which one it was")
    w.enterFrame(parts.ticks[3])
    same(parts.ticks[3].art.color[4], 1, "brighter under the pointer")
    w.leaveFrame(parts.ticks[3])
    same(parts.ticks[3].art.color[4], 0.85, "and back")
    Click(w, parts.ticks[14], "a stroke")
    same(Read.Tabs(w) .. " / " .. Lit(w) .. " / " .. Read.Match(w):match("^[^\n]+"),
        "History / Arathi Lost, 9:04 PM: 28 212 25 - red / Defeat | Arathi Basin | Dec 17, 9:04 PM, 18 minutes", "that game in the History")
    -- Fewer of them: as many strokes, still at the right end; none, and no word of them.
    for i = #log, 3, -1 do log[i] = nil end
    w.ns.Page("summary")
    same(Read.All(w), "1–1, 50% won | Last 2: LW | Honor, Rank Points", "two of them")
    check(math.abs(Places(w).Rect(parts.ticks[2].art)[3] - 1016) < 0.01, "at the right end")
    log[1].result, log[2].result = "draw", "left"
    w.ns.Redraw()
    same(Read.All(w), "nothing | Honor, Rank Points", "a draw, and one that was left")
end

-- The rows one under another over the whole width and down to the foot, whatever was played: the four battlegrounds, the world
-- and the quests; every scene and both sides. Before the first game there is nothing over them, and they are the higher.
do
    local function Down(w)
        local words = {}
        for i, row in ipairs(w.ns.SummaryPvp.Parts().rows) do
            if row.shown then words[i] = ("%g+%g %.4g+%.4g"):format(row.points[1][4], row.width, -row.points[1][5], row.height) end
        end
        return table.concat(words, ", ")
    end
    -- How near to each other two things in one row come that stand beside each other: at the least so much. The marks and
    -- their picture belong together, and are looked at by themselves further down.
    local function Near(w)
        local near, at = math.huge, Places(w)
        for _, row in ipairs(w.ns.SummaryPvp.Parts().rows) do
            if row.shown then
                local spans = {}
                local function Add(piece) if piece.shown then spans[#spans + 1] = at.Rect(piece) end end
                Add(row.name)
                for i = 1, 3, 2 do Add(row.record[i]) end
                Add(row.none)
                for _, key in ipairs({ "honor", "points" }) do Add(row.figures[key]) end
                Add(row.mark)
                for i = 2, #spans do near = math.min(near, spans[i][1] - spans[i - 1][3]) end
            end
        end
        return near
    end
    -- The games stand under each other by their middle, whichever of won and lost is the longer.
    for _, its in ipairs({ { 120, 3 }, { 3, 120 }, { 24, 6 }, { 1, 1 } }) do
        local w = New({ game = { total = 0 } }).ready()
        Char(w).names["bg:489"], Char(w).names["bg:529"] = "Warsong Gulch", "Arathi Basin"
        for i = 1, its[1] + its[2] + 1 do
            table.insert(Char(w).log, { key = i == 1 and "bg:529" or "bg:489", at = w.server - 900, till = w.server - 300,
                day = w.ns.Game.DayOf(w.server), games = 1, result = i <= its[1] + 1 and "won" or "lost", won = i <= its[1] + 1 and 1 or nil,
                honor = 400 })
        end
        w.ns.Toggle()
        same(Read.Fields(w):match("^Warsong [^ ]+"), ("Warsong %d–%d"):format(its[1], its[2]), "its games")
        local at = Places(w)
        for i = 1, 2 do
            local record = w.ns.SummaryPvp.Parts().rows[i].record
            local middle = (at.Rect(record[1])[1] + at.Rect(record[3])[3]) / 2
            check(math.abs(middle - 765) < 2, ("%d–%d in their column, row %d: %.1f"):format(its[1], its[2], i, middle))
        end
    end
    -- The marks' count beside their picture, however many there are.
    for _, many in ipairs({ 1, 24, 106, 1234 }) do
        local w = New({ game = { items = { [20558] = many } } }).ready()
        w.ns.Toggle()
        local row, at = w.ns.SummaryPvp.Parts().rows[1], Places(w)
        check(at.Rect(row.figures.marks)[1] >= at.Rect(row.mark)[3] + 1, many .. " marks clear of their picture")
    end
    -- All games together, over the rows: their share and the last games beside them, however many there were.
    for _, its in ipairs({ { 99, 60 }, { 148, 160 }, { 1234, 1100 } }) do
        local w = Scenes.week(addonDir)
        w.game.stats[52], w.game.stats[105] = tostring(its[1] + its[2] - 14), tostring(its[1] - 5)
        w.ns.Toggle()
        local all = ("%s–%s, "):format(w.ns.Thousands(its[1]), w.ns.Thousands(its[2]))
        same(Read.All(w):sub(1, #all), all, "all of them")
        same(Stands(w, ("%d–%d, all games"):format(its[1], its[2])), "", "nothing cut")
    end
    local names = { { "bg:489", "Warsong Gulch" }, { "bg:529", "Arathi Basin" }, { "bg:30", "Alterac Valley" }, { "bg:2997", "Darkspear Islands" } }
    for many = 0, 4 do
        local w = New({ game = { total = 0, reputation = { [889] = { 20000, 6, 9000, 21000 } }, items = { [20558] = 1234 } } }).ready()
        for i = 1, many do
            Char(w).names[names[i][1]] = names[i][2]
            table.insert(Char(w).log, { key = names[i][1], at = w.server - 900, till = w.server - 300, day = w.ns.Game.DayOf(w.server),
                games = 1, result = "won", won = 1, honor = 123456, points = 23456, kills = 10, seconds = 600 })
        end
        w.ns.Toggle()
        same(Down(w), many == 0 and "512+504 98+75.33, 512+504 179.3+75.33, 512+504 260.7+75.33, 512+504 342+75.33, 512+504 423.3+75.33, "
            .. "512+504 504.7+75.33" or "512+504 156+64, 512+504 226+64, 512+504 296+64, 512+504 366+64, 512+504 436+64, 512+504 506+64",
            "six rows, played: " .. many)
        same(Read.All(w), many == 0 and "nothing" or ("%d–0, 100%% won | Last %d: %s | Honor, Rank Points"):format(many, many, ("W"):rep(many)),
            "what is over them, played: " .. many)
        same(Stands(w, "played: " .. many), "", "nothing cut")
        check(Near(w) >= 5, ("played %d: %.1f between two at the least"):format(many, Near(w)))
        for i = 1, 4 do
            local row = w.ns.SummaryPvp.Parts().rows[i]
            same(row.name.text .. (row.none.shown and ", " .. row.none.text or Read.Record(row.record)),
                names[i][2]:match("^%S+") .. (i > many and ", Not played" or " 1–0"), "row " .. i)
            same(Tip(w, row), names[i][2] .. (i == 3 and " | Rank Points: None" or ""),
                "its whole name, and that Alterac Valley gives no Rank Points")
            same(row.standing.shown and Tip(w, row.standing) or "-", i == 1 and "Faction 889 | Honored: 11,000 / 12,000 | "
                .. "1,000 to Revered" or "-", "and over its reputation")
        end
        same(Read.Others(w), "World PVP, None yet\nQuests, None yet", "nothing in the world, no quest")
        same(Tip(w, w.ns.SummaryPvp.Parts().rows[5]) .. " / " .. Tip(w, w.ns.SummaryPvp.Parts().rows[6]),
            "World PVP | Kills outside of battlegrounds. / Quests | PVP quests, the weekly Field of Honor among them.", "what they are of")
        table.insert(Char(w).log, { key = "zone:1446", at = w.server, day = w.ns.Game.DayOf(w.server), honor = 5, kills = 1 })
        w.ns.Redraw()
        same(Read.Others(w), "World PVP, 1 kill | honor 5\nQuests, None yet", "the first of either")
    end
    for _, scene in ipairs({ "day", "week", "turnins", "long", "odds", "empty", "veteran" }) do
        for _, side in ipairs({ "Horde", "Alliance" }) do
            local w = Open(scene, "summary", { game = { faction = side, reputation = { [889] = { 1, 5, 0, 2 }, [890] = { 1, 5, 0, 2 } } } })
            local cut = Stands(w, scene .. ", " .. side)
            same(cut, scene == "long" and "The Battle for the Darkspear Islands and Beyond" or "", "only a name as long as none is, " .. scene)
            check(Near(w) >= 5, ("%s: %.1f between two at the least"):format(scene, Near(w)))
            -- What stands in the place of the games is of one size in all rows, but for the kills in the world, which are a
            -- figure; and none shows the end of a painting: the Darkspear Islands' ends at 0.84 of its file.
            local sizes = {}
            for i, row in ipairs(w.ns.SummaryPvp.Parts().rows) do
                if row.shown then
                    if row.none.shown and not row.none.text:find("kill") then sizes[row.none.fontSize] = true end
                    local foot = row.painting.whole[1].shown and row.painting.whole[1].coords[4] or 0
                    check(foot < (i == 4 and 0.84 or 0.96), ("no end of a painting in view, row %d, %s: %s"):format(i, scene, foot))
                    check((foot > 0) == (row.its.key ~= "other") and row.sign.shown == (row.its.key == "other" or row.its.key == "quest"),
                        "a painting, or a sign, " .. scene)
                end
            end
            check(next(sizes) == nil or next(sizes, next(sizes)) == nil and next(sizes) >= 10, "all notes as large, " .. scene)
            for _, row in ipairs(w.ns.SummaryPvp.Parts().rows) do
                if row.its.key == "world" then
                    same(row.painting.whole[1].file, side == "Alliance" and 7963776 or 7963779, "the continent of his side")
                end
            end
        end
    end
    -- What is in the rows of the world, the quests and all else stands under the pointer, first what gave the most.
    local function Low(w)
        local words, all = {}, {}
        for _, row in ipairs(w.ns.SummaryPvp.Parts().rows) do
            if row.shown and row.its.behind then words[#words + 1], all[#all + 1] = row.name.text, Tip(w, row) end
        end
        return table.concat(words, ", "), all
    end
    local EARLIER = "Before December 14: 3,385 honor, 4,500 Rank Points"
    local words, behind = Low(Open("week", "summary"))
    same(words, "World PVP, Quests", "two of them")
    same(behind[1], "World PVP | Hillsbrad Foothills: 14 kills, 118 honor", "place by place")
    same(behind[2], "Quests | Field of Honor: 700 honor, 1,000 Rank Points | Weeks done: 7 of 10 | " .. EARLIER,
        "the Field of Honor by itself, and last what those from before the log gave, all of it together")
    -- A week handed in while the log was not there: the game says it is done; what it gave is not known.
    local gap = Open("day", "summary")
    Char(gap).done[96913], gap.game.finished[96913] = nil, true
    gap.ns.Redraw()
    same(Read.Others(gap), "World PVP, None yet\nQuests, 7 of 10 | honor 3,085 | points 4,000", "nothing of the row's figures is from before the log")
    same(select(2, Low(gap))[2], "Quests | Field of Honor: 7 of 10 weeks | Before December 18: 3,085 honor, 4,000 Rank Points",
        "counted, without what it gave")
    gap = Open("empty", "summary")
    for _, id in ipairs({ 96912, 96913, 96914 }) do gap.game.finished[id] = true end
    gap.ns.Redraw()
    same(Read.Others(gap), "World PVP, None yet\nQuests, 3 of 10", "weeks alone")
    same(select(2, Low(gap))[2], "Quests | Field of Honor: 3 of 10 weeks", "nothing known of them")
    gap = Open("empty", "summary")
    gap.game.finished[96912] = true
    gap.ns.Redraw()
    same(Read.Others(gap), "World PVP, None yet\nQuests, 1 of 10", "a single week")
    same(select(2, Low(gap))[2], "Quests | Field of Honor: 1 of 10 weeks", "told as any")
    table.insert(Char(gap).log, { key = "quest:8369", at = gap.server, day = 20804, times = 1, honor = 1 })
    gap.ns.Redraw()
    same(Read.Others(gap), "World PVP, None yet\nQuests, 1 of 10 | honor 1", "and as little as there can be")
    behind = select(2, Low(Open("turnins", "summary")))
    same(behind[2]:match("7 of 10[^|]* | (.*)$"), "Conflict at Darkspear Islands x11: 1,050 honor | For Great Honor: 500 honor | "
        .. "Before December 18: 3,385 honor, 4,500 Rank Points", "quests handed in over and over")
    behind = select(2, Low(Open("long", "summary")))
    check(behind[3]:find(" | 12 more: 148,140 honor, 18,000 Rank Points | Before December 18: 3,385 honor, 4,500 Rank Points", 1, true) ~= nil
        and select(2, behind[3]:gsub(" | ", "")) == 13, "ten of them told, the rest together, then those from before the log: " .. behind[3])
    words, behind = Low(Open("odds", "summary"))
    same(words, "World PVP, Quests, Other", "a third")
    same(behind[1], "World PVP | Tanaris: 3 kills, 140 honor | Gurubashi Arena: 60 honor, 75 Rank Points | "
        .. "Hillsbrad Foothills: 1 kill, 14 honor", "the arena among them")
    same(behind[3], "Other | Items used: 398 honor | Loot: 20 honor", "what else there was")
    -- Battlegrounds the log does not know come after those it does. There are eight rows at the most: what is over is with
    -- all else there was.
    local function Gates(w, list)
        for i, its in ipairs(list) do
            local key = "bg:300" .. i
            Char(w).names[key] = its[1]
            table.insert(Char(w).log, { key = key, at = w.server, till = w.server, day = 20804, games = 1, won = 1, result = "won",
                honor = its[2], points = 40, kills = 9 })
        end
        w.ns.Redraw()
    end
    local more = Open("odds", "summary")
    Gates(more, { { "The Northern Gates", 300 }, { "The Southern Gates", 100 } })
    words, behind = Low(more)
    same(words, "The Northern Gates, World PVP, Quests, Other", "the second is with the rest")
    same(Read.Others(more):match("^[^\n]+"), "The Northern Gates 1–0 | honor 300 | points 40", "its games too")
    same(Stands(more, "eight rows"), "", "nothing cut")
    same(behind[1], "The Northern Gates | Honor: 300 | Rank Points: 40 | Kills: 9", "a battleground new to the log")
    same(behind[4], "Other | Items used: 398 honor | The Southern Gates: 9 kills, 100 honor, 40 Rank Points | Loot: 20 honor", "all that is in it")
    more = Open("empty", "summary")
    Gates(more, { { "The Northern Gates", 300 }, { "The Southern Gates", 100 }, { "The Eastern Gates", 200 } })
    words, behind = Low(more)
    same(words, "The Eastern Gates, World PVP, Quests, Other", "three of them")
    same(behind[4], "Other | The Northern Gates: 9 kills, 300 honor, 40 Rank Points | The Southern Gates: 9 kills, 100 honor, 40 Rank Points",
        "the others together")

    -- One who has played for years as the log begins: all his games there ever were, by the game's own count.
    local old = Open("veteran", "summary")
    same(Read.Fields(old), "Warsong 38–36\nArathi 33–28\nAlterac, Not played\nDarkspear, Not played", "played before the log, or never")
    same(Read.All(old), "71–64, 53% won | Honor, Rank Points", "all together; no last ones, as the log has none; the quests gave some")
    same(Tip(old, old.ns.SummaryPvp.Parts().record.over), "All battlegrounds | Played: 135 >", "how many there were")
    same(Tip(old, old.ns.SummaryPvp.Parts().rows[1]), "Warsong Gulch", "the log knows none of them")
    same(Stands(old, "a veteran's first day"), "", "nothing cut")

    local w = Open("empty", "summary")
    local none, bare = "Warsong, Not played\nArathi, Not played\nAlterac, Not played\nDarkspear, Not played", "World PVP, None yet\nQuests, None yet"
    same(Read.Fields(w) .. "\n" .. Read.Others(w), none .. "\n" .. bare, "nothing at all but the six")
    same(Read.All(w), "nothing", "and nothing over them")
    same(Read.Tabs(w) .. ", " .. Read.Person(w), "Summary, Odoba | 0 / 750 | 750 to Scout, 8 wins | Icon-Horde",
        "no honor, no rank, no kills")
    w.kill()
    w.honor(7, 6)
    w.pass(5)
    same(Read.Fields(w) .. " " .. Read.Others(w), none .. " World PVP, 1 kill | honor 7\nQuests, None yet", "the first that comes")
    same(Read.All(w), "nothing | Honor", "its head over it")
    same(Stands(w, "a head over the rows alone"), "", "nothing cut")
    -- A battleground that was only left early says so.
    w = New({ game = { total = 0 } }).ready()
    Char(w).names["bg:489"] = "Warsong Gulch"
    table.insert(Char(w).log, { key = "bg:489", at = w.server, till = w.server, day = 20804, games = 1, result = "left", honor = 4, kills = 2 })
    table.insert(Char(w).log, { key = "quest:8369", at = w.server, day = 20804, times = 1, honor = 75 })
    w.ns.Toggle()
    local others = none:match("\nArathi.*$")
    same(Read.Fields(w) .. "\n" .. Read.Others(w), "Warsong, 1 left early | honor 4" .. others
        .. "\nWorld PVP, None yet\nQuests | honor 75", "left early once")
    same(Tip(w, w.ns.SummaryPvp.Parts().rows[1]), "Warsong Gulch | Left early: 1", "under the pointer too")
    -- So too where nobody won or lost: a draw, and one whose end nobody told; those left early then count for nothing.
    table.insert(Char(w).log, { key = "bg:489", at = w.server, till = w.server, day = 20804, games = 1, result = "draw", honor = 1 })
    w.ns.Redraw()
    same(Read.Fields(w):match("^[^\n]+"), "Warsong, 1 game | honor 5", "a draw")
    w.ns.DetailPage.Pick("bg:489")
    w.ns.Redraw()
    same(Read.Field(w):match("^[^\n]+"), "Warsong Gulch, 1 game", "and on its own page")
    w.ns.DetailPage.Pick(nil)
    w.ns.Redraw()
    table.insert(Char(w).log, { key = "bg:489", at = w.server, till = w.server, day = 20804, games = 1, honor = 1 })
    w.ns.Redraw()
    same(Read.Fields(w):match("^[^\n]+"), "Warsong, 2 games | honor 6", "and one nobody knows the end of")
    Char(w).log[4], Char(w).log[3] = nil, nil
    -- A battleground the log does not know, its name longer than there is room for.
    Char(w).log[1].key, Char(w).names["bg:3001"] = "bg:3001", "The Second Battle for the Northern Gates of the Darkspear Islands"
    Char(w).log[1].honor, Char(w).log[1].points = 123456, 12345
    w.ns.Redraw()
    local row = w.ns.SummaryPvp.Parts().rows[5]
    same(row.name.text .. " " .. row.name.fontSize .. (row.name.width > 0 and " cut" or ""),
        Char(w).names["bg:3001"] .. " 11 cut", "as large as can be read, and cut")
    same(Tip(w, row):match("^[^|]+"), Char(w).names["bg:3001"] .. " ", "whole under the pointer")
    check(Near(w) >= 5, "and it leaves room for its figures")
    Char(w).log[1].key, Char(w).log[1].honor, Char(w).log[1].points = "bg:489", 4, nil
    Char(w).log[2] = { key = "bg:489", at = w.server, till = w.server, day = 20804, games = 1, result = "lost", honor = 50, points = 25, kills = 2 }
    w.ns.Redraw()
    same(Read.Fields(w) .. "\n" .. Read.Others(w), "Warsong 0–1 | honor 54 | points 25" .. others .. "\n" .. bare,
        "its games once one was played to its end")
    check(not w.ns.SummaryPvp.Parts().rows[7].shown and not w.ns.SummaryPvp.Parts().rows[7].glow.shown, "and the seventh row is gone")
    -- Won and lost stand in one size in all rows, one line between them under the other, as large as there is room for, and
    -- smaller only where the figures need that; the names and the figures keep their size, and each ends under its head.
    w = Open("week", "summary", { game = { items = { [20558] = 3, [20559] = 24, [20560] = 1, [274895] = 106 } } })
    local Sum, before = w.ns.PageTotals.Summary, 28
    for _, its in ipairs({ { 8, 11, 5058, 1075, 1 }, { 24, 36, 9150, 3810, 0.95 }, { 24, 36, 27150, 13810, 0.9 },
        { 124, 136, 127150, 23810, 0.6 }, { 1234, 1678, 1234567, 123456, 0.5 } }) do
        w.ns.PageTotals.Summary = function()
            local fields, rest = Sum()
            for i, field in ipairs(fields) do
                field.won, field.lost, field.honor, field.points = 8, 8, 1234, 560
                if i == 3 then field.won, field.lost, field.honor, field.points = its[1], its[2], its[3], its[4] end
            end
            return fields, rest
        end
        w.ns.Redraw()
        local at, all, sizes = Places(w), w.ns.SummaryPvp.Parts().rows, {}
        local told, middle = ("%s–%s, %s, %s"):format(its[1], its[2], its[3], its[4]), nil
        for i = 1, 4 do
            local record = all[i].record
            local its_ = (at.Rect(record[1])[1] + at.Rect(record[3])[3]) / 2
            middle = middle or its_
            check(math.abs(its_ - middle) < 0.01, told .. ": one under another, row " .. i)
            sizes[record[1].fontSize .. " " .. record[2].fontSize .. " " .. record[3].fontSize] = true
            check(all[i].name.fontSize == 18 or its[5] < 0.6 and all[i].name.fontSize >= 11, told .. ": the name's own size, row " .. i)
            check(all[i].figures.honor.fontSize == 15 and all[i].figures.points.fontSize == 15, told .. ": the figures' own size, row " .. i)
        end
        check(next(sizes, next(sizes)) == nil, told .. ": in one size")
        local size = all[3].record[1].fontSize
        check(size >= 28 * its[5] - 0.01 and size <= before, ("%s: large enough: %s"):format(told, size))
        check(Near(w) >= (its[5] > 0.6 and 7 or 2), ("%s: %.1f between two at the least"):format(told, Near(w)))
        check(size == 28 or Near(w) < 13, told .. ": and as large as there is room for")
        check(not Read.Fields(w):find("head"), told .. ": under their heads")
        local heads = w.ns.SummaryPvp.Parts().heads
        check(at.Rect(heads.points)[1] - at.Rect(heads.honor)[3] >= 12, told .. ": two heads, not one of three words")
        before = size
    end
    -- What is not there any more is gone from the rows.
    w = Open("week", "summary")
    for i = #Char(w).log, 8, -1 do Char(w).log[i] = nil end
    w.ns.Redraw()
    same(Read.Fields(w), "Warsong 3–3 | honor 1,020 | points 270" .. others, "one left")
end

-- Where the game speaks another language the names stand whole, and nothing lies over them, played or not.
for _, scene in ipairs({ "empty", "week", "odds", "veteran" }) do
    local w = Open(scene, "summary", { game = { tongue = "deDE" } })
    same(w.ns.SummaryPvp.Parts().rows[4].name.text, "Darkspear Islands", "the whole name, " .. scene)
    same(Stands(w, "in another language, " .. scene), "", "nothing cut")
end

-- Every history is what the log's figures say, for both sides, nothing wrong in how it stands wherever it is scrolled to,
-- nothing cut short but names as long as none are, and only as many pieces as are in view.
for _, scene in ipairs({ "day", "week", "turnins", "long", "odds", "empty" }) do
    for _, side in ipairs({ "Horde", "Alliance" }) do
        local w = Open(scene, "history", { game = { faction = side } })
        -- One of its rows is lit, the newest game, and stands on the stage; every other row is the log's word for word.
        local whole = Read.Whole(w)
        same(select(2, (whole .. "\n"):gsub(" lit\n", "")), scene == "empty" and 0 or 1, "one row lit, " .. scene)
        same(Unlit(whole), Read.Wanted(w), scene .. ", " .. side)
        local pane = Pane(w)
        while true do
            for name in (Stands(w, scene .. " at " .. pane.offset) .. ", "):gmatch("(.-), ") do
                check(name == "" or scene == "long" and #name > 45, "cut short in " .. scene .. ": " .. name)
            end
            local before = pane.offset
            pane.Move(33)
            if pane.offset == before then break end
        end
        local parts = w.ns.HistoryPvp.Parts()
        check(#parts.rows <= 18 and #parts.days <= 6, "no more pieces than are in view: " .. #parts.rows .. " and " .. #parts.days)
        same(parts.nothing.shown, scene == "empty", "words for nothing, " .. scene)
    end
end

do
    local w = Open("odds", "history")
    same(Read.Whole(w), table.concat({ "== Friday, Dec 18 1–1: 86 1,076 150 -", "Alterac In progress: 1 11 - - gold lit",
        "Darkspear Draw, 11:58 AM: 4 140 50 - cold", "Items used, 11:54 AM: - 398 - -", "Loot, 11:52 AM: - 20 - -",
        "Gurubashi Arena, 11:50 AM: - 60 75 -", "Tanaris, 11:48 AM: 3 140 - -", "Alterac Won, 11:36 AM: 41 at cap - - green",
        "Hillsbrad Foothills, 11:10 AM: 1 14 - -", "Warsong Finished, 11:00 AM: 5 50 - - cold",
        "Arathi Left early, 10:30 AM: 3 31 - - cold", "Arathi Lost, 10:00 AM: 28 212 25 - red", "== Before December 18: 2,105 3,385 7,735 -",
        "Games: 2,105 - 3,235 -",
        "Field of Honor x7: - 2,100 4,500 -", "For Great Honor: - 500 - -", "Battle of Warsong Gulch x6: - 250 - -",
        "Conquering Arathi Basin x5: - 240 - -", "Conflict at Darkspear Islands x4: - 220 - -",
        "Invaders of Alterac Valley: - 75 - -" }, "\n"),
        "every kind of row")
    same(Read.Heads(w), "Kills Honor Rank Points Rep", "the heads over their columns")
    -- More of each game under the pointer, of a day and of a place in the world, and of every row that can be picked what
    -- a click does.
    for _, its in ipairs({ { "Alterac In", "Alterac Valley | In progress" },
        { "Darkspear", "Darkspear Islands | Length: 20 min | Killing blows: 1 | Honor from kills: 40 +/" }, { "Items", "Items used +" },
        { "Loot", "Loot +" }, { "Tanaris", "Tanaris | When: 11:38 AM to 11:48 AM | Honor a kill: 13 +" },
        { "Gurubashi", "Gurubashi Arena +" },
        { "Alterac Won", "Alterac Valley | Length: 26 min | Killing blows: 6 | Damage: 1st of 78 | Marks: 3 | "
            .. "Alterac Valley gives no Rank Points | You were at the honor cap +/" },
        { "Warsong", "Warsong Gulch | Length: 9 min | Honor from kills: 20 +/" },
        { "Arathi Left", "Arathi Basin | Left after: 10 min +/" },
        { "Arathi Lost", "Arathi Basin | Length: 18 min | Killing blows: 3 | Damage: 3rd of 30 | Healing: 21st of 30 | "
            .. "Bases Assaulted: 4 | Bases Defended: 2 | Marks: 1 | Honor from kills: 112 +/" },
        { "== Fri", "Friday, December 18 | Games: 5 | Time in games: 1 h 23 min | Killing blows: 10 | Honor from games: 444 | "
            .. "Honor from World PVP: 214 | Other honor: 418" } }) do
        same(Tip(w, Read.Piece(w, its[1])), its[2], "under the pointer: " .. its[1])
    end
    local entry = Char(w).log[1]
    entry.healing, entry.damage, entry.seconds = 25123, 91234, 3720
    w.ns.Redraw()
    same(Tip(w, Read.Piece(w, "Arathi Lost")):match("^(.-) | Bases"), "Arathi Basin | Length: 1 h 2 min | Killing blows: 3 | "
        .. "Damage: 91,234 (3rd of 30) | Healing: 25,123 (21st of 30)", "with their figures, where they are known, and a long game")
    for at, words in pairs({ [2] = "2nd", [4] = "4th", [10] = "10th", [11] = "11th", [12] = "12th", [13] = "13th", [20] = "20th",
        [22] = "22nd", [23] = "23rd", [30] = "30th", [101] = "101st", [111] = "111th" }) do
        entry.place.damage = at
        same(Tip(w, Read.Piece(w, "Arathi Lost")):match("%((%w+) of 30%) | Healing"), words, "place " .. at)
    end
    entry.damage = 0
    check(not Tip(w, Read.Piece(w, "Arathi Lost")):find("Damage", 1, true), "no place for no damage")
    entry.place = nil
    same(Tip(w, Read.Piece(w, "Arathi Lost")):match("Healing[^|]+"), "Healing: 25,123 ", "without a place among the players")
    entry.limit, entry.points = true, nil
    check(Tip(w, Read.Piece(w, "Arathi Lost")):find("Weekly maximum reached: no Rank Points", 1, true) ~= nil, "why it gave no Rank Points")
    for _, its in ipairs({ { 20, "1 min" }, { 89, "1 min" }, { 91, "2 min" }, { 3569, "59 min" }, { 3570, "1 h 0 min" }, { 3600, "1 h 0 min" },
        { 7140, "1 h 59 min" }, { 7260, "2 h 1 min" } }) do
        entry.seconds = its[1]
        same(Tip(w, Read.Piece(w, "Arathi Lost")):match("Length: ([^|]+) "), its[2], its[1] .. " seconds")
    end
    -- One left before anything came of it but a little honor: no figure for what it was not played to the end for.
    entry.result, entry.kills, entry.blows, entry.deaths, entry.damage, entry.points = "left", 0, nil, nil, nil, nil
    w.ns.Redraw()
    same(Read.Words(w, Read.Piece(w, "Arathi Left early, 10:00 AM")), "Arathi Left early, 10:00 AM: - 212 - - cold", "no kills, and no 0 for them")

    -- Over the columns only what something stands under; the reputation always, as of games it is told from now on.
    local function Heads(...)
        local one = New({ game = { total = 0, kills = 0 } }).ready()
        for i, its in ipairs({ ... }) do
            its.key, its.at, its.till, its.day = its.key or "bg:489", one.server - i, one.server - i, one.ns.Game.DayOf(one.server)
            table.insert(Char(one).log, its)
        end
        Char(one).tab = "history"
        one.ns.Toggle()
        return Read.Heads(one), one
    end
    same(Heads({ key = "quest:8369", times = 1, honor = 75 }), "Honor Rep", "honor alone")
    same(Heads({ key = "quest:8369", times = 1, points = 75 }), "Rank Points Rep", "Rank Points alone")
    same(Heads({ key = "zone:1446", kills = 2 }), "Kills Rep", "kills alone")
    same(Heads({ games = 1, result = "won", blows = 0, deaths = 0, damage = 0 }), "Rep", "a game in which nothing was done")
    local none, empty = Heads()
    same(none, "", "nothing at all")
    local words = empty.ns.HistoryPvp.Parts().nothing
    same(("%s %s %g %g"):format(words.text, words.points[1][1], words.points[1][4], words.points[1][5]), "Your battlegrounds, duels and PVP "
        .. "quests will show up here CENTER 764 -300", "but words for it in the middle: what will stand there")

    -- The first figure of a row beside the time it has: of four digits hardly smaller than any, a longer one smaller rather
    -- than into the time.
    for _, its in ipairs({ { 75, 15 }, { 1882, 14 }, { 9999, 14 }, { 23456, 11 }, { 99999, 11 } }) do
        for _, kind in ipairs({ "honor", "points" }) do
            local _, one = Heads({ key = "quest:8369", times = 1, [kind] = its[1] })
            local at, line = Places(one), nil
            for _, row in ipairs(one.ns.HistoryPvp.Parts().rows) do
                if row:IsVisible() and row.row and row.clock.shown then line = row end
            end
            local figure = line.figures[kind]
            local free = at.Rect(figure)[1] - at.Rect(line.clock)[3]
            check(free >= 5 and figure.fontSize >= its[2],
                ("%s %s beside its time: %.1f between them, letters of %g"):format(figure.text, kind, free, figure.fontSize))
            same(table.concat(at.wrong, "; ") .. table.concat(at.cut, "; "), "", "nothing over anything: " .. figure.text)
        end
    end

    -- The longest name a day can have between its games and its sums: nothing over anything, and as large as any, beside
    -- more than any day can bring.
    local _, large = Heads({ games = 1, result = "won", honor = 5, points = 5, kills = 1, rep = 5 }, { key = "zone:1446", kills = 2 })
    local History = large.ns.PageTotals.History
    for _, its in ipairs({ { 12, 13, 987, 88, 9999, 2400, "15" }, { 45, 45, 2468, 288, 24999, 16600, "15" },
        { 99, 99, 23456, 999, 99999, 24750, "15" } }) do
        large.ns.PageTotals.History = function()
            local days = History()
            local day = days[1]
            day.name, day.won, day.lost, day.kills, day.honor, day.points = "Wednesday, Sep 30", its[1], its[2], its[3], its[5], its[6]
            day.rep = 9 * its[4]
            return days
        end
        large.ns.Redraw()
        local line, at = large.ns.HistoryPvp.Parts().days[1], Places(large)
        same(line.name.fontSize .. (line.name.width > 0 and ", cut" or ""), its[7], "its name beside " .. its[5])
        local before = { at.Rect(line.record[3])[3], "the games lost" }
        for _, one in ipairs({ { line.name, "its name" }, { line.sums.kills, "the kills" }, { line.sums.honor, "the honor" },
            { line.sums.points, "the points" }, { line.sums.rep, "the reputation" } }) do
            local span = at.Rect(one[1])
            check(span[1] >= before[1] + 5, ("%s, %d: %.1f after %s"):format(one[2], its[5], span[1] - before[1], before[2]))
            before = { span[3], one[2] }
        end
        local ends = {}
        for i, key in ipairs({ "kills", "honor", "points", "rep" }) do
            ends[i] = ("%.3g"):format(at.Rect(line.sums[key])[3] - at.Rect(line)[1])
        end
        same(table.concat(ends, " "), "318 372 450 494", "which end where their columns do")
    end
    large.ns.PageTotals.History = History

    -- The games of before the log, where the game's statistics tell of them; names cut short are whole under the pointer.
    w = Open("week", "history", { game = { played = "140", won = "80" } })
    check(Read.Whole(w):find("\n== Before December 14: 1,802 3,385 5,705 -\nGames 71–42: 1,802 ", 1, true) ~= nil, "won and lost before it")
    w = Open("empty", "history", { game = { played = "4", won = "2" } })
    same(Read.List(w):match("\n(.+)$"), "Games 2–2: -", "as many of the one as of the other")
    w = Open("turnins", "history")
    Char(w).names["quest:8369"] = "Invaders of Alterac Valley, the Hold of the Stormpikes and the Keep of the Frostwolves"
    w.ns.Redraw()
    same(Tip(w, Row(w, "Invaders")), Char(w).names["quest:8369"] .. " | Finished before this log began.", "a name cut short")
    w = Open("turnins", "history")
    same(Tip(w, Row(w, "Conflict")), "Conflict at Darkspear Islands | Turned in 11:32 AM: 50 honor | Turned in 11:31 AM: 100 honor +",
        "each time one was handed in, where that was several times in a row")
    same(Tip(w, Row(w, "For Great")), "For Great Honor +", "nothing more of one handed in once")
end

-- The wheel, the bar's piece and its ends; where it was scrolled to stays as something comes, and opening begins at the top.
do
    local w = Open("week", "history")
    local pane = Pane(w)
    check(pane.line.shown and pane.knob.shown, "more than fits: a bar")
    local items = w.ns.HistoryPvp.Parts().items
    local high = items[#items].at + items[#items].high
    same(pane.content.height .. " " .. pane.height, high .. " " .. high, "what is scrolled is as high as all its rows")
    same(pane.offset, 0, "from the top")
    local top = pane.knob.points[1][5]
    Wheel(w, -1)
    same(pane.offset, 87, "three rows down")
    check(pane.knob.points[1][5] < top, "the bar with it")
    Wheel(w, 1)
    Wheel(w, 1)
    same(pane.offset .. " " .. pane.knob.points[1][5], "0 " .. top, "never above its top")
    for _ = 1, 60 do Wheel(w, -1) end
    same(pane.offset, pane.height - 434, "nor below its end")
    same(Read.List(w):match("([^\n]+)$"), "Invaders of Alterac Valley: - 75 - -", "the last one whole in view")
    -- Its piece dragged: from one end to the other, and as far as the pointer goes.
    local knob = pane.knob
    w.mouse = { 900, 400 }
    knob.scripts.OnMouseDown(knob)
    local way = pane.line.height - knob.height
    w.mouse = { 900, 400 + way / 2 }
    knob.scripts.OnUpdate(knob)
    check(math.abs(pane.offset - (pane.height - 434) / 2) < 0.01, "half way up")
    w.mouse = { 900, 3000 }
    knob.scripts.OnUpdate(knob)
    same(pane.offset, 0, "to the top and no further")
    knob.mouseOver = true
    knob.scripts.OnMouseUp(knob)
    check(knob.scripts.OnUpdate == nil, "let go")
    same(knob.art.color[4], 1, "still bright, as the pointer is on it")
    knob.mouseOver = nil
    w.enterFrame(knob)
    same(knob.art.color[4], 1, "bright under the pointer")
    w.leaveFrame(knob)
    same(knob.art.color[4], 0.55, "and back")
    knob.scripts.OnMouseDown(knob)
    w.ns.Toggle()
    knob.scripts.OnHide(knob)
    check(knob.scripts.OnUpdate == nil, "let go as the window closes")
    w.ns.Toggle()
    Click(w, TabOf(w, "history"), "History again: the window opens on Summary")
    -- What comes while one reads further down leaves that where it is.
    Wheel(w, -1)
    Wheel(w, -1)
    local before = pane.offset
    w.kill()
    w.honor(9, 6)
    w.pass(5)
    same(pane.offset, before, "not moved by what comes")
    local first = "== Friday, Dec 18 1–4: 48 644 200 -\nTanaris, 12:45 PM: 1 9"
    same(Read.Whole(w):sub(1, #first), first, "which is at its top")
    Click(w, TabOf(w, "ranks"), "Ranks")
    Click(w, TabOf(w, "history"), "History")
    same(pane.offset, before, "nor by a look at another page")
    w.ns.Toggle()
    w.ns.Toggle()
    Click(w, TabOf(w, "history"), "History")
    same(pane.offset, 0, "opened again it begins at the top")
    -- A short one has no bar.
    w = Open("day", "history", { fresh = true, game = { total = 200, kills = 47 } })
    pane = Pane(w)
    same(Read.List(w):gsub("[^\n]", ""):len() .. tostring(pane.line.shown) .. tostring(pane.knob.shown), "5falsefalse", "all in view, no bar")
    Wheel(w, -1)
    same(pane.offset, 0, "nothing to scroll")
end

-- What is under the pointer is told anew as the list moves under it, and its words go with it.
do
    local w = Open("week", "history")
    local row = Read.Piece(w, "Warsong Won")
    w.enterFrame(row)
    same(w.tooltip.lines[2].right, "7 min", "the first game's length")
    local told = {}
    for _ = 1, 4 do
        Wheel(w, -1)
        local now = row.row
        same(w.tooltip.shown and w.tooltip.lines[1].text, now.name, "of the row there now")
        told[now.name .. " " .. (now.at or 0)] = true
    end
    check(next(told, next(told)) ~= nil, "of more than one")
    w.ns.Toggle()
    check(not w.tooltip.shown, "closed, nothing is told any more")
end

-- ns.Open: the window on a game, lit, in view and on the stage; the newest one again once the window was closed.
do
    local w = Scenes.week(addonDir)
    local log = Char(w).log
    local NEWEST = "Warsong Lost, 12:37 PM: 7 14 25 - red"
    local other = Open("week", "summary")
    other.ns.OpenGame(1)
    same(Lit(other), "Warsong Lost, 1:30 PM: 12 170 45 - red", "from the Summary, the History never looked at yet")
    w.ns.OpenGame(#log)
    same(Read.Tabs(w), "History", "the History")
    same(Lit(w), NEWEST, "the last game, lit")
    w.ns.OpenGame(1)
    same(Lit(w), "Warsong Lost, 1:30 PM: 12 170 45 - red", "the first one, scrolled to")
    same(Read.Match(w):match("^[^\n]+"), "Defeat | Warsong Gulch | Dec 15, 1:30 PM, 14 minutes", "and on the stage")
    local pane = Pane(w)
    check(pane.offset > 500, "further down")
    w.ns.OpenGame(2)
    same(Lit(w), "Warsong Won, 2:00 PM: 12 170 45 - green", "a game won, in its own light")
    w.ns.OpenGame(9999)
    same(Lit(w), NEWEST, "one that is not there: the newest")
    w.ns.OpenGame(3)
    w.ns.Toggle()
    w.ns.Toggle()
    Click(w, TabOf(w, "history"), "History")
    same(Lit(w) .. " " .. pane.offset, NEWEST .. " 0", "closed and opened again: the newest lit, at the top")
end

-- A click on a row picks it: that row alone is lit, and on the stage stands how it ended, where and when, and every figure
-- of it, his best in gold. With Shift it goes into the chat box instead.
do
    local w = Open("week", "history")
    w.watch(1)
    local match = w.ns.HistoryPvp.Parts().match
    same(Read.Match(w), "Defeat | Warsong Gulch | Dec 18, 12:37 PM, 7 minutes\nHonor 14 | Rank Points 25 | Kills 7 | "
        .. "Killing blows 0 | Deaths 5", "the newest game by itself")
    local pane, many = Pane(w), #w.sounds

    for _, its in ipairs({ { "Arathi Lost, 9:04 PM", "Defeat | Arathi Basin | Dec 17, 9:04 PM, 18 minutes\nHonor 212 | Rank Points 25 | "
            .. "Kills 28 | Killing blows 3 | Deaths 8 | Bases assaulted 4 | Bases defended 2" },
        { "Hillsbrad", "Hillsbrad Foothills | World PVP | Dec 17, 8:30 PM to 8:40 PM\nKills 14 | Honor 118 | Honor a kill 7" },
        { "Field of Honor: Week 7, 5:", "Field of Honor: Week 7 | Quests | Dec 15, 5:00 PM\nHonor 400 | Rank Points 250" },
        { "Darkspear Draw", "Draw | Darkspear Islands | Dec 17, 1:50 PM, 16 minutes\nHonor 245 | Rank Points 60 | Kills 20" },
        { "Warsong Won, 11:28", "Victory | Warsong Gulch | Dec 18, 11:28 AM, 7 minutes\nBest honor 565* | Rank Points 100 | Kills 18" } }) do
        local row = Row(w, its[1])
        check(row ~= nil, "a row to click: " .. its[1])
        if row then
            local was = pane.offset
            Click(w, row, its[1])
            same(Lit(w), (Read.Words(w, Row(w, its[1])):gsub(" lit$", "")), "lit alone: " .. its[1])
            same(pane.offset, was, "the list not moved")
            same(Read.Match(w), its[2], "on the stage")
            same(Stands(w, its[1]), "", "nothing cut")
        end
    end
    same(#w.sounds, many + 5, "with a sound each")
    -- Under the pointer each figure tells what it is, how he does on average there, and his best.
    local told = {}
    for _, cell in ipairs(match.facts.cells) do if cell.shown then told[#told + 1] = Tip(w, cell) end end
    same(table.concat(told, " || "), "Honor | Honor from kills: 25 | Your best: 565 || Rank Points | They raise your "
        .. "rank. || Kills | Your average in Warsong: 11.1 | Your best: 41", "more of each figure")
    same(Read.Tone(match.facts.cells[2].figure) .. " " .. Read.Tone(match.facts.cells[1].figure), "f6ecd9 ffd27d", "his best in gold, and no other")
    -- What was before the log can not be picked: it is no game of a day.
    local before = Read.Match(w)
    for _, words in ipairs({ "Games", "Field of Honor x7", "For Great Honor" }) do
        local row = Row(w, words)
        if row then w.click(row) end
        same(Read.Match(w), before, "not picked: " .. words)
        check(row == nil or not Tip(w, row):find("[+/]"), "and no word of a click")
        check(row == nil or not Read.Words(w, row):find(" lit"), "nor lit")
    end
    -- With Shift: into the chat box, and what was picked stays.
    w.ns.OpenGame(1)
    before = Read.Match(w)
    pane.Set(pane.height, 0)
    w.shift = true
    Click(w, Read.Piece(w, "Warsong Lost, 12:37 PM"), "a game with Shift")
    w.shift = nil
    same(w.chat[#w.chat], "opened: Warsong Gulch: lost, 7 kills, 5 deaths, 14 honor", "its result in the chat box")
    same(Read.Match(w), before, "and it is not picked")
    -- Games as long as none are: all their figures, none over another.
    w = Open("long", "history")
    w.watch(1)
    check(Read.Match(w):find("Best honor 18,887*", 1, true) ~= nil, "his most honor")
    local gold = 0
    for _, cell in ipairs(w.ns.HistoryPvp.Parts().match.facts.cells) do
        if cell.shown and cell.word.text:find("^Best ") then
            gold = gold + 1
            same(Read.Tone(cell.figure), "ffd27d", "in gold: " .. cell.word.text)
        end
    end
    same(gold, 3, "his bests")
    for number = 1, 12 do
        w.ns.OpenGame(#Char(w).log + 1 - number)
        w.watch(0.5)
        Stands(w, "a long game, " .. number)
    end
end

------------------------------------------------------------------ the Ranks

------------------------------------------------------------------ the Ranks

do
    local w = Open("week", "ranks")
    local ROWS = { "[7 Blood Guard], 515 to go, 6 wins, 1,135 / 1,650: Battle Standard", "8 Legionnaire, 2,315 to go, 24 wins: 272511 272512",
        "9 Centurion, 4,265 to go, 43 wins: 272510", "10 Champion, 6,365 to go, 64 wins: 272513",
        "11 Lieutenant General, 8,715 to go, 88 wins: Black War Mounts",
        "12 General, 11,215 to go, 113 wins, Opens Dec 22: 272509 272508",
        "13 Warlord, 13,865 to go, 139 wins, Opens Dec 29: 272507 272506",
        "14 High Warlord, 16,865 to go, 169 wins, Opens Jan 5: 272592 272593 272594 272591" }
    same(Read.Ranks(w), table.concat(ROWS, "\n"), "every rank to come, with what is still to go, when it opens and what it unlocks; "
        .. "the next one lit")
    same(Read.Signs(w), "1 2 3 4 5 6*", "those he has over them, his own bright")
    same(Read.RankStage(w), "Blood Guard | Battle Standard", "and what the next one unlocks on the stage")
    same(Stands(w, "the Ranks"), "", "nothing cut")
    local parts = w.ns.RanksPage.Parts()
    -- The figures of the small rows stand in columns, a head over each that tells what they are; the next rank says its own
    -- in words, over the heads.
    local function Heads(one)
        local list, at = {}, Places(one)
        local its = one.ns.RanksPage.Parts()
        for _, key in ipairs({ "left", "wins", "opens" }) do
            local head, under = its.heads[key], 0
            same(head.over.shown == true, head.shown == true, "to be pointed at as long as it is there: " .. key)
            for _, row in ipairs(its.rows) do
                local figure = row.figures[key]
                if row.shown and figure.shown then
                    under = under + 1
                    if head.shown then
                        check(math.abs(at.Rect(figure)[3] - at.Rect(head)[3]) < 0.01, "each at its head's end: " .. figure.text)
                        check(at.Rect(figure)[2] > at.Rect(head)[4], "and under it: " .. figure.text)
                    end
                end
            end
            same(under > 0, head.shown == true, "a head over figures alone: " .. key)
            if head.shown then list[#list + 1] = head.text .. " [" .. Tip(one, head.over) .. "]" end
        end
        return table.concat(list, ", ")
    end
    same(Heads(w), "To go [To go | Rank Points from where you are now.], Wins [Wins | The fewest battleground wins that takes.], "
        .. "Opens [Opens | Before that day the week's maximum stops you.]", "the heads, and what they are of")
    local tips = 0
    for i, want in pairs({ [1] = "1 Scout | Unlocks: Faction Tabard | Rank Points it takes: 750 | Season total: 750 | Reached",
        [6] = "6 Stone Guard | Unlocks: Elite Faction Tabard | Rank Points it takes: 1,500 | Season total: 6,750 | "
            .. "Reached: Thursday, December 17",
        [7] = "7 Blood Guard | Unlocks: Battle Standard | Rank Points it takes: 1,650 | Season total: 8,400 | To go: 515 | Wins: 6",
        [8] = "8 Legionnaire | Unlocks: Elite Wrist and Waist | Rank Points it takes: 1,800 | Season total: 10,200 | To go: 2,315 | Wins: 24",
        [11] = "11 Lieutenant General | Unlocks: Black War Mounts | Rank Points it takes: 2,350 | Season total: 16,600 | "
            .. "To go: 8,715 | Wins: 88",
        [12] = "12 General | Unlocks: Elite Legs and Shoulders | Rank Points it takes: 2,500 | Season total: 19,100 | To go: 11,215 | "
            .. "Wins: 113 | Opens: Tuesday, December 22",
        [14] = "14 High Warlord | Unlocks: Weapon Arsenal | Rank Points it takes: 3,000 | Season total: 24,750 | To go: 16,865 | "
            .. "Wins: 169 | Opens: Tuesday, January 5" }) do
        same(Tip(w, i <= 6 and parts.signs[i] or parts.rows[i - 6]), want, "under the pointer, rank " .. i)
        tips = tips + 1
    end
    same(tips, 7, "all looked at")

    -- A click picks a rank, on its row, on one of the pictures in it or on its insignia over them: it alone is lit, and the
    -- stage shows what it unlocks; those he has with the day he came to it.
    local function Picked(what, lit, stage)
        local rows, found = Read.Ranks(w), {}
        for line in rows:gmatch("[^\n]+") do if line:find("^%[") then found[#found + 1] = line:match("^%[(%d+)") end end
        for number in Read.Signs(w):gmatch("%[(%d+)[^%]]*%]") do found[#found + 1] = number end
        same(table.concat(found, " "), lit, what .. ": lit")
        same(Read.RankStage(w), stage, what .. ": on the stage")
        same(Stands(w, what), "", "nothing cut")
    end
    local many = #w.sounds
    Click(w, parts.rows[2], "Legionnaire")
    Picked("a row", "8", "Legionnaire | 272511 honor 5,700, marks of Warsong 0/10? | "
        .. "272512 honor 7,500, marks of Arathi 0/10?")
    Click(w, parts.rows[3].faces[1], "a picture in Centurion's row")
    Picked("a picture", "9", "Centurion | 272510 honor 9,000?, marks of Darkspear 0/10?")
    Click(w, parts.rows[8], "High Warlord")
    Picked("the last", "14", "High Warlord | You, with everything the ranks unlock | "
        .. "272592 honor 12,000?, marks of Darkspear 0/10?")
    Click(w, parts.signs[6], "his own insignia")
    Picked("an insignia", "6", "Stone Guard | Reached December 17 | Elite Faction Tabard")
    Click(w, parts.signs[2], "Grunt's")
    Picked("an earlier one", "2", "Grunt | 274444 honor 5,250")
    same(#w.sounds, many + 5, "with a sound each")
    Click(w, TabOf(w, "history"), "History")
    Click(w, TabOf(w, "ranks"), "Ranks")
    Picked("a look at another page", "2", "Grunt | 274444 honor 5,250")
    w.ns.Toggle()
    w.ns.Toggle()
    Click(w, TabOf(w, "ranks"), "Ranks")
    Picked("opened again", "7", "Blood Guard | Battle Standard")

    -- A rank reached goes up among those he has, and the next one is lit.
    w.points(515)
    w.pass(5)
    w.ns.NewRankPage.Close()
    same(Read.Signs(w) .. " / " .. Read.Ranks(w):match("^[^\n]+"), "1 2 3 4 5 6 7* / [8 Legionnaire], 1,800 to go, 18 wins, 0 / 1,800: 272511 272512",
        "a rank reached moves the light")
    -- As he climbs there are fewer rows, never less than three, and none stands over another; up to two he has are rows too.
    for rank, its in ipairs({ { 750, 0, 14 }, { 1650, 0, 14 }, { 2700, 3, 11 }, { 3900, 4, 10 }, { 5250, 5, 9 }, { 6750, 6, 8 }, { 8400, 7, 7 },
        { 10200, 8, 6 }, { 12150, 9, 5 }, { 14250, 10, 4 }, { 16600, 11, 3 }, { 19100, 11, 3 }, { 21750, 11, 3 }, { 24750, 11, 3 } }) do
        local one = Open("day", "ranks", { game = { total = its[1], limit = 14 } })
        local signs, rows = 0, 0
        for _, sign in ipairs(one.ns.RanksPage.Parts().signs) do if sign.shown then signs = signs + 1 end end
        for _, row in ipairs(one.ns.RanksPage.Parts().rows) do if row.shown then rows = rows + 1 end end
        same(signs .. " " .. rows, its[2] .. " " .. its[3], "insignias and rows at rank " .. rank)
        check((Heads(one) ~= "") == (rank < 9), "heads as long as the rows are small ones, at rank " .. rank)
        same(Stands(one, "the Ranks at " .. rank), "", "nothing cut at " .. rank)
    end

    w = Open("day", "ranks", { game = { faction = "Alliance", total = 100, limit = 3 } })
    same(Read.Ranks(w):match("^[^\n]+\n[^\n]+"), "[1 Private], 650 to go, 7 wins, 100 / 750: Faction Tabard\n"
        .. "2 Corporal, 1,550 to go, 16 wins: 274445", "the Alliance's, none reached")
    same(Read.Signs(w), "", "and none over them")
    same(Tip(w, w.ns.RanksPage.Parts().rows[1]), "1 Private | Unlocks: Faction Tabard | Rank Points it takes: 750 | Season total: 750 | "
        .. "To go: 650 | Wins: 7", "one to come")
    same(Stands(w, "the Alliance's ranks"), "", "nothing cut")
    w = Open("day", "ranks", { game = { total = 749, limit = 3 } })
    same(Tip(w, w.ns.RanksPage.Parts().rows[1]), "1 Scout | Unlocks: Faction Tabard | Rank Points it takes: 750 | Season total: 750 | "
        .. "To go: 1 | Wins: 1", "a single win")
    same(Read.Ranks(w):match("^[^:]+"), "[1 Scout], 1 to go, 1 win, 749 / 750", "in its row too")
    w.ns.Page("summary")
    check(Read.Person(w):find("| 1 to Scout, 1 win |", 1, true), "and under him")
    -- When a rank opens: by how far this week lets one come; the next one's day under him in place of the wins, as he can not
    -- have it before.
    for limit, want in pairs({ [3] = "4 +1, 6 +2, 7 +3, 8 +4, 9 +5, 10 +6, 12 +7, 13 +8, 14 +9", [6] = "7 +1, 8 +2, 9 +3, 10 +4, 12 +5, 13 +6, 14 +7",
        [9] = "10 +1, 12 +2, 13 +3, 14 +4", [11] = "12 +1, 13 +2, 14 +3", [12] = "13 +1, 14 +2", [13] = "14 +1", [14] = "", [10] = "", [0] = "" }) do
        w = Open("week", "ranks", { game = { total = 750, limit = limit } })
        local days, last, week = {}, nil, w.ns.Game.DayOf(w.ns.Game.Week())
        for rank = 1, 14 do
            local day = w.ns.Game.Opens(rank)
            check(rank > limit or day == nil, "one that is open has no day")
            if day and day ~= last then days[#days + 1] = ("%d +%d"):format(rank, (day - week) / 7) end
            last = day
        end
        same(table.concat(days, ", "), want, "with " .. limit .. " as the highest this week")
        local past = Tip(w, w.ns.RanksPage.Parts().rows[14]):match("[^|]+$")
        same(past:find("Opens: ") ~= nil, want ~= "", "told in the tooltip: " .. past)
        same(past == " Past this week's maximum", limit == 10, "or that it is not to be had yet: " .. past)
        same(Stands(w, "the ranks open up to " .. limit), "", "nothing cut")
        same(Heads(w):find("Opens [", 1, true) ~= nil, want ~= "", "a head over the days as long as there are any")
    end
    -- Where he stands before one that is not open yet, its row says when it opens.
    w = Open("week", "ranks", { game = { total = 16700, limit = 11 } })
    same(Read.Ranks(w):match("^[^\n]+"), "[12 General], 2,400 to go, 24 wins, Opens December 22: 272509 272508", "the day it opens in its row")
    w.ns.Page("summary")
    check(Read.Person(w):find("| 2,400 to General, opens December 22 |", 1, true), "not in so many games: " .. Read.Person(w))
    local function Over() return Tip(w, w.ns.RankCaption.Parts().block.overs[1]) end
    same(Over(), "11 Lieutenant General | Rank Points: 16,700 | Weekly maximum: Lieutenant General >",
        "nor any wins under the pointer: none give Rank Points till it opens")
    -- Where the day it opens is not known, nothing in its place.
    w = Open("week", "summary", { game = { total = 14300, limit = 10 } })
    check(Read.Person(w):find("| 2,300 to Lieutenant General |", 1, true), "no day, no wins: " .. Read.Person(w))
    same(Over(), "10 Champion | Rank Points: 14,300 | Weekly maximum: Champion >", "nor under the pointer")
    -- The wins: 150 Rank Points each in the week's Call to Arms battleground, 100 in the others, none in Alterac Valley. Where
    -- they are the fewest in one battleground alone, that one is named with them.
    for _, its in ipairs({ { nil, "24 wins", { "Warsong Gulch, Arathi Basin, Darkspear Islands: 24 wins, 100 each" } },
        { 3, "16 Arathi wins", { "Arathi Basin, Call to Arms: 16 wins, 150 each", "Warsong Gulch, Darkspear Islands: 24 wins, 100 each" } },
        { 1157, "16 Darkspear wins", { "Darkspear Islands, Call to Arms: 16 wins, 150 each", "Warsong Gulch, Arathi Basin: 24 wins, 100 each" } },
        { 1, "24 wins", { "Warsong Gulch, Arathi Basin, Darkspear Islands: 24 wins, 100 each" } },
        -- The game in Forever tells none: by the game's own table, in the realm's time, Arathi Basin's week.
        { nil, "16 Arathi wins", { "Arathi Basin, Call to Arms: 16 wins, 150 each", "Warsong Gulch, Darkspear Islands: 24 wins, 100 each" },
            -8 } }) do
        w = Open("week", "summary", { game = { total = 16700, limit = 12, call = its[1], realm = its[4] } })
        check(Read.Person(w):find("| 2,400 to General, " .. its[2] .. " |", 1, true), "the fewest: " .. Read.Person(w))
        same(Over(), "11 Lieutenant General | Rank Points: 16,700 | Weekly maximum: General | "
            .. table.concat(its[3], " | ") .. " >", "under the pointer, a Call to Arms for " .. tostring(its[1]))
        w.ns.Page("ranks")
        local one = its[2]:match("%d+ (%u%l+)")
        local general
        for _, row in ipairs(w.ns.RanksPage.Parts().rows) do if row.shown and row.its.rank == 12 then general = row end end
        same(Tip(w, general), "12 General | Unlocks: Elite Legs and Shoulders | Rank Points it takes: 2,500 | Season total: 19,100 | "
            .. "To go: 2,400 | Wins: " .. its[2]:match("%d+") .. (one and " in " .. one or ""), "and on the Ranks")
    end
    w.ns.Page("summary")
    same(Read.Fields(w):match("Arathi[^|]+"), "Arathi 0–1, Call to Arms ", "and on the Summary, over the battleground's painting")
    same(Tip(w, w.ns.SummaryPvp.Parts().rows[2]), "Arathi Basin | Call to Arms: 150 Rank Points a win this week, 35 a loss.", "and under the pointer")
    -- When the season ends is told of every rank to come, where the game tells it; nowhere else.
    w.ns.Page("ranks")
    local row = w.ns.RanksPage.Parts().rows[3]
    check(not Tip(w, row):find("Season ends", 1, true), "not told")
    w.env.C_SeasonInfo = { GetTimeUntilCurrentPVPSeasonEnd = function() return 35 * 86400 end }
    same(Tip(w, row):match("| (Season ends.*)$"), "Season ends: Friday, January 22", "in five weeks")
    check(not Tip(w, w.ns.RanksPage.Parts().signs[3]):find("Season ends", 1, true), "not of one he has")
    w.env.C_SeasonInfo.GetTimeUntilCurrentPVPSeasonEnd = function() return 0 end
    check(not Tip(w, row):find("Season ends", 1, true), "nor where it tells of none")
    w.game.total, w.game.call = 19099, 2
    w.ns.Page("summary")
    check(Read.Person(w):find("| 1 to General, 1 win |", 1, true), "a single win, wherever it is: " .. Read.Person(w))
    same(Over():match("Warsong.*"), "Warsong Gulch, Call to Arms: 1 win, 150 each | Arathi Basin, Darkspear Islands: 1 win, 100 each >", "one each")
    -- At the highest: the last three are rows, his own lit, and on the stage stands he with everything.
    w = Open("day", "ranks", { game = { total = 24750, limit = 14 } })
    same(Read.Ranks(w):gsub("%d%d%d%d%d%d", "#"), "12 General, Reached: # #\n13 Warlord, Reached: # #\n"
        .. "[14 High Warlord], Reached December 18: # # # # (15 weapons)", "nothing to come")
    same(Read.Signs(w), "1 2 3 4 5 6 7 8 9 10 11", "all others over them")
    check(Read.RankStage(w):find("^High Warlord | You, with everything the ranks unlock | "), "on the stage: " .. Read.RankStage(w))
    -- The game tells less.
    w = Scenes.day(addonDir)
    w.env.C_MajorFactions = nil
    w.ns.Toggle()
    w.ns.Page("ranks")
    same(Read.Ranks(w):match("^[^\n]+"), "[1 Scout]: -", "a rank's name alone")
    same(Read.RankStage(w), "Scout", "on the stage too")
    same(Tip(w, w.ns.RanksPage.Parts().rows[6]), "", "nothing under the pointer")
    same(Stands(w, "ranks nothing is told of"), "", "nothing cut")
end

------------------------------------------------------------------ the card after a game

-- A game of Warsong Gulch: so many minutes in it, its honor, who won; then so many seconds until its Rank Points come.
local function Game(w, winner, honor, points, stay)
    w.travel(489)
    w.pass(600)
    w.kill()
    w.honor(10, 6)
    w.pass(5)
    w.matchOver(winner, 600)
    w.honor(honor, 49)
    w.pass(stay or 5)
    if points then w.points(points) end
end
local Card, Filled = Read.Card, Read.Filled

do
    -- Its Rank Points come just before the player goes.
    local w = New({ game = { total = 1000, limit = 11 } }).ready()
    Game(w, 0, 600, 100)
    w.pass(1)
    check(w.ns.ResultCard.Frame() == nil, "no card in the battleground")
    w.travel(1446)
    w.pass(4)
    same(Card(w), "Victory / Warsong Gulch | Kills 1 | Honor 610 | Rank Points 100 | 250 / 900 | 7 wins to Grunt",
        "there, its bar where it stood before the game")
    local card = w.ns.ResultCard.Frame()
    same(card.parent == w.env.UIParent and table.concat({ card.points[1][1], card.points[1][4], card.points[1][5], card.width,
        card.height }, " "), "TOP 0 -14 440 150", "at the top of the screen")
    same(card.strata, "HIGH", "above the game's windows")
    same(Filled(w, 900, true), "0-250, none", "the bar as it was")
    same(card.alpha, 0, "not to be seen in its first moment")
    w.watch(0.15)
    check(math.abs(card.alpha - 0.5) < 0.001, "it comes into view")
    w.watch(0.6)
    same(card.alpha .. " " .. Filled(w, 900, true), "1 0-250, none", "a moment as it was")
    -- The bar moves up by the hundred points.
    w.watch(0.45)
    same(Card(w):match("[^|]+|[^|]+$"), " 284 / 900 | 7 wins to Grunt", "on its way")
    same(Filled(w, 900, true), "0-284, 250-284", "what the game gave of it brighter")
    w.watch(1.4)
    same(Card(w):match("[^|]+|[^|]+$"), " 350 / 900 | 6 wins to Grunt", "where it stands now")
    same(Filled(w, 900, true), "0-350, 250-350", "all of what it gave")
    w.watch(7.35)
    same(card.alpha, 1, "there for ten seconds")
    w.watch(0.5)
    check(math.abs(card.alpha - 0.5) < 0.06, "then it fades: " .. card.alpha)
    w.watch(0.55)
    check(not card.shown, "and is gone")
    w.watch(20)
    check(not card.shown, "for good")
    w.travel(1452)
    w.watch(1)
    check(not card.shown, "another loading screen does not bring it back")
    same(#w.blocked, 0, "nothing the game forbids")

    -- They come after the player has gone. The pointer on the card keeps it there; a click opens the game.
    Game(w, 1, 0, nil, 1)
    w.travel(1446)
    w.pass(2)
    same(Card(w), "", "none before they are there")
    w.points(25)
    w.pass(4)
    same(Card(w), "Defeat / Warsong Gulch | Kills 1 | Honor 10 | Rank Points 25 | 350 / 900 | 6 wins to Grunt", "a game lost")
    same(Read.Tone(card.title), "ff7361", "in red letters")
    check(card.painting.whole[1].gray and card.painting.whole[1].gray > 0.5, "over a paler painting")
    w.watch(9.5)
    card.mouseOver = true
    same(Tip(w, card), "Warsong Gulch +", "what a click on it does")
    w.watch(60)
    same(card.alpha .. " " .. tostring(card.shown), "1 true", "it waits while the pointer is on it")
    card.mouseOver = nil
    w.watch(1.9)
    same(card.alpha, 1, "two more seconds")
    w.watch(1.3)
    check(not card.shown, "then it goes")
    Game(w, 1, 3, 25)
    w.travel(1446)
    w.pass(4)
    Click(w, card, "the card")
    check(not card.shown and Frame(w).shown, "a click on it opens the window in its place")
    local log = Char(w).log
    local clock = w.env.date("%I:%M %p", log[3].till):gsub("^0", "")
    same(Read.Tabs(w) .. " / " .. Lit(w),
        "History / Warsong Lost, " .. clock .. ": 1 13 25 - red",
        "its game lit in the History")
    Click(w, TabOf(w, "ranks"), "Ranks")
    Game(w, 0, 600, 100)
    w.travel(1446)
    w.pass(4)
    Click(w, card, "the next one's card")
    check(Frame(w).shown and Lit(w):find("^Warsong Won,"), "with the window open already")
    check(not Lit(w):find(";", 1, true), "that game alone")
    w.ns.Toggle()

    -- What comes while it is there shows in it, what is another entry's does not.
    Game(w, 0, 600, 100)
    w.travel(1446)
    w.pass(4)
    w.watch(3)
    same(Card(w):match("Honor (%S+)"), "610", "its honor")
    w.honor(40, 49)
    w.pass(4)
    same(Card(w):match("Honor (%S+)"), "650", "more of it")
    local before = Card(w)
    w.kill()
    w.honor(14, 6)
    w.pass(5)
    same(Card(w), before, "nothing of a kill in the world")
    same(log[#log].honor, 14, "which has an entry of its own")
    w.watch(10)
end

-- Behind the loading screen its time stands still: the player sees all of it.
do
    local w = New({ game = { total = 5350, limit = 11, loading = 3 } }).ready()
    Game(w, 0, 600, 100)
    w.pass(4)
    w.travel(1446)
    local card = w.ns.ResultCard.Frame()
    check(card.shown, "its reward there already: it waits behind the loading screen")
    w.watch(2.9)
    same(card.alpha .. " " .. Card(w), "0 Victory / Warsong Gulch | Kills 1 | Honor 610 | Rank Points 100 | 100 / 1,500 | 14 wins to Stone Guard",
        "not a moment of it gone")
    w.watch(0.5)
    same(card.alpha .. " " .. Filled(w, 1500, true), "1 0-100, none", "in view once the screen is gone")
    w.watch(3)
    same(Filled(w, 1500, true), "0-200, 100-200", "its bar moves where one sees it")
    w.watch(6)
    same(card.alpha, 1, "there for its ten seconds")
    w.watch(2)
    check(not card.shown, "and gone")
end

-- A game that gives a rank, in the order the real game tells it: no card, but the screen for the rank in its place. The
-- card asked for later has the bar go from the one rank into the next, and end where the window's is.
do
    local w = New({ game = { total = 8360, limit = 11 } }).ready()
    w.travel(489)
    w.pass(600)
    w.theEnd(0, 600, 100)
    w.pass(5)
    w.travel(1446)
    w.pass(8)
    same(Card(w), "", "no card")
    same(Read.Rise(w):match("^[^|]+"), "Rank 7 Blood Guard ", "the screen for the rank")
    w.ns.NewRankPage.Close()
    w.watch(20)
    same(Card(w), "", "nor one once that was closed")
    w.ns.Switches.Set({ "card:bg", "card:run" }, false)
    w.ns.ResultCard.Switch()
    w.watch(1.2)
    same(Card(w):match("[^|]+|[^|]+$") .. ", " .. Filled(w, 1650, true), " 1,644 / 1,650 | 1 win to Blood Guard, 0-1644, 1610-1644", "on its way")
    w.watch(0.2)
    same(Card(w):match("[^|]+|[^|]+$") .. ", " .. Filled(w, 1800, true), " 13 / 1,800 | 18 wins to Legionnaire, 0-13, 0-13", "from nothing")
    w.watch(3.6)
    same(Card(w) .. ", " .. Filled(w, 1800, true),
        "Victory / Warsong Gulch | Kills 0 | Honor 600 | Rank Points 100 | 60 / 1,800 | 18 wins to Legionnaire, 0-60, 0-60", "a rank gained")
    w.ns.Toggle()
    same(Read.Person(w) .. ", " .. Filled(w, 1800),
        "Blood Guard Odoba | 60 / 1,800 | 1,740 to Legionnaire, 18 wins | 1,800 honor | 812 kills | Icon-7, 0-60, none",
        "the same in the window, the wins with no game in the log yet")
end

-- A game that brings him to the week's maximum: no wins on the card, as none give Rank Points till the next rank opens.
do
    local w = New({ game = { total = 8360, limit = 7 } }).ready()
    w.travel(489)
    w.pass(600)
    w.theEnd(0, 600, 100)
    w.pass(5)
    w.travel(1446)
    w.pass(8)
    w.ns.NewRankPage.Close()
    w.ns.Switches.Set({ "card:bg", "card:run" }, false)
    w.ns.ResultCard.Switch()
    w.watch(5)
    same(Card(w), "Victory / Warsong Gulch | Kills 0 | Honor 600 | Rank Points 100 | 60 / 1,800 | 1,740 to Legionnaire", "the week's maximum reached")
end

-- No card: for a game left early, in the next battleground, at a login or a reload, or where it is turned off.
do
    local w = New({ game = { total = 5350, limit = 11 } }).ready()
    local function None(what)
        w.watch(12)
        check(Card(w) == "", what .. ": " .. Card(w))
    end
    w.travel(489)
    w.pass(60)
    w.kill()
    w.honor(10, 6)
    w.pass(5)
    w.travel(1446)
    None("a game left before its end")
    Game(w, 0, 600, 100)
    w.travel(529)
    None("from one battleground into the next")
    w.travel(1446)
    None("and out of that one, left early")
    Game(w, 0, 600, nil, 1)
    w.travel(1446)
    w.pass(1)
    w.travel(529)
    w.points(100)
    None("in the next one before its points were there")
    w.travel(1446)
    Game(w, 0, 600, 100)
    w.pass(5)
    local later = w.again(nil, 20).ready(nil, true)
    later.watch(12)
    same(Card(later), "", "none at a reload")
    later.travel(1446)
    later.watch(0.2)
    same(Card(later):match("^[^|]+| [^|]+"), "Victory / Warsong Gulch | Kills 1 ", "but once the player has left after one")
    local next = later.again(nil, 300).ready()
    next.watch(12)
    same(Card(next), "", "none of it at the next login")

    -- No Rank Points and nothing that says why: it is not waited for forever.
    w = New({ game = { total = 5350, limit = 11 } }).ready()
    Game(w, 0, 600)
    w.travel(1446)
    w.pass(9.5)
    same(Card(w), "", "they may still come")
    w.pass(1)
    same(Card(w), "Victory / Warsong Gulch | Kills 1 | Honor 610 | 100 / 1,500 | 14 wins to Stone Guard", "without them")
    w.watch(5)
    same(Filled(w, 1500, true), "0-100, none", "the bar stays")
    w.points(100)
    w.pass(4)
    same(Card(w) .. ", " .. Filled(w, 1500, true),
        "Victory / Warsong Gulch | Kills 1 | Honor 610 | Rank Points 100 | 200 / 1,500 | 13 wins to Stone Guard, 0-200, 100-200",
        "they came after all: they are on it too")
    w.watch(10)

    -- The first game of a season: from nothing.
    w = New({ game = { total = 0, limit = 11 } }).ready()
    Game(w, 0, 600, 100)
    w.travel(1446)
    w.pass(4)
    same(Card(w), "Victory / Warsong Gulch | Kills 1 | Honor 610 | Rank Points 100 | 0 / 750 | 8 wins to Scout", "a season's first")
    w.watch(12)

    -- Off, and on again.
    local card = w.ns.ResultCard.Frame()
    local slash = w.env.SlashCmdList.KINETIXPVPFOREVER
    slash("card")
    same(w.said[#w.said], "KinetixPVPForever: The result card is off. /kpp card turns it on again.", "said in the chat")
    check(not card.shown and not w.ns.IsOpen(), "gone at once, and the window stays closed")
    Game(w, 0, 600, 100)
    w.travel(1446)
    None("turned off")
    local off = w.env.KinetixPVPForeverDB.off
    same(tostring(off["card:bg"]) .. " " .. tostring(off["card:run"]), "true true", "kept for all characters, both cards")
    slash("card")
    w.watch(12)
    Game(w, 0, 600, nil, 1)
    w.travel(1446)
    w.pass(1)
    slash("card")
    w.points(100)
    w.pass(4)
    same(Card(w), "", "turned off while it was still to come")
    None("nor later")
    slash(" Card ")
    same(w.said[#w.said], "KinetixPVPForever: The result card is on.", "on again")
    same(Card(w):match("^[^|]+| [^|]+| [^|]+| [^|]+"), "Victory / Warsong Gulch, 3 wins in a row* | Kills 1 | Honor 610 | Rank Points 100 ",
        "with the last game's card, to see it")
    same(w.env.KinetixPVPForeverDB.card, nil, "nothing kept of it")
    w.watch(12)
    check(not card.shown, "gone like any other")
    w.travel(489)
    w.pass(60)
    w.travel(1446)
    slash("card")
    slash("card")
    same(Card(w), "", "none where the last game was left early")
    slash("cards")
    check(Frame(w).shown, "any other word opens the window")
end

-- Why a game gave none: said at once, without waiting for what will not come.
do
    local function After(game, field, honor, want, what)
        local w = New({ game = game }).ready()
        w.travel(field)
        w.pass(600)
        w.matchOver(0, 1200)
        if honor > 0 then w.honor(honor, 49) end
        w.pass(4)
        w.travel(1446)
        w.pass(1)
        same(Card(w), want, what)
        same(Stands(w, what, w.ns.ResultCard.Frame()), "", "nothing cut")
        return w
    end
    After({ total = 5350, limit = 11 }, 30, 300, "Victory / Alterac Valley | Kills 0 | Honor 300 | Alterac Valley gives no Rank Points",
        "a battleground that gives none")
    After({ total = 8400, limit = 7 }, 489, 300, "Victory / Warsong Gulch | Kills 0 | Honor 300 | Weekly maximum reached: no Rank Points",
        "the week's limit")
    After({ total = 5350, limit = 11, honor = 25000 }, 30, 300,
        "Victory / Alterac Valley | Kills 0 | Honor At cap | Alterac Valley gives no Rank Points",
        "neither of the two")
    local w = New({ game = { total = 5350, limit = 11, honor = 25000 } }).ready()
    Game(w, 0, 600, 100)
    w.travel(1446)
    w.pass(5)
    same(Card(w), "Victory / Warsong Gulch | Kills 1 | Honor At cap | Rank Points 100 | 100 / 1,500 | 14 wins to Stone Guard",
        "Rank Points, and no room for honor")
    same(Stands(w, "no honor", w.ns.ResultCard.Frame()), "", "nothing cut")
end

-- What a card looks like: a draw, the other side's, another battleground's, without a rank, at the highest, with the game's
-- pictures refused; nothing lies wrong in any of them.
do
    local function Look(scene, number, want, what, change, opt)
        local w = Scenes[scene](addonDir, opt)
        if change then change(w) end
        CardOf(w, number).watch(5)
        same(Card(w), want, what)
        return w, w.ns.ResultCard.Frame(), Stands(w, what, w.ns.ResultCard.Frame())
    end
    local w, card = Look("day", 1, "Victory / Warsong Gulch | Kills 18 | Honor 565 | Rank Points 100 | 1,035 / 1,650 | 7 wins to Blood Guard",
        "a game won, others after it")
    same(Filled(w, 1650, true), "0-1035, 935-1035", "the bar as it stood after that one")
    same(Read.Tone(card.title), "73e073", "in green")
    local whole = card.painting.whole[1]
    same(whole.file .. " " .. ("%.3f %.3f"):format(whole.coords[3], whole.coords[4]), "131883 0.414 0.814", "its painting, below the map's shield")
    same(("%g %g %g %g"):format(whole.points[1][4], whole.points[1][5], whole.width, whole.height), "0 0 440 150", "over all of it")
    card = select(2, Look("week", 20,
        "Draw / Darkspear Islands | Kills 20 | Honor 245 | Rank Points 60 | 35 / 1,650 | 17 wins to Blood Guard", "a draw"))
    whole = card.painting.whole[1]
    same(("%.3f %.3f"):format(whole.coords[3], whole.coords[4]), "0.277 0.723", "the middle of a painting of Forever's own")
    for _, its in ipairs({ { "bg:529", "131820 0.360 0.760" }, { "bg:30", "131861 0.246 0.646" } }) do
        w = Scenes.week(addonDir)
        for number, entry in ipairs(Char(w).log) do
            if entry.key == its[1] then
                whole = CardOf(w, number).ns.ResultCard.Frame().painting.whole[1]
                break
            end
        end
        same(("%s %.3f %.3f"):format(whole.file, whole.coords[3], whole.coords[4]), its[2], "its own part of " .. its[1])
    end
    Look("day", 2, "Defeat / Warsong Gulch | Kills 8 | Honor 15 | Rank Points 25 | 1,060 / 1,650 | 6 wins to Knight-Lieutenant",
        "the Alliance's loss", nil, { game = { faction = "Alliance" } })
    local long = { Look("long", 4,
        "Victory / The Battle for the Darkspear Islands and Beyond | Kills 44 | Deaths 103 | Honor 4,444 | Rank Points 125 | 0 / 750 | "
            .. "8 wins to Scout",
        "a season begun since: nothing below nothing") }
    same(long[3], "", "the longest name whole")
    Look("odds", 3, "Finished / Warsong Gulch | Kills 5 | Honor 50 | 1,010 / 1,650 | 7 wins to Blood Guard", "an end nobody knows")
    Look("day", 1, "Victory / Warsong Gulch | Kills 18 | Honor 565 | Rank Points 100", "no rank told: no bar",
        function(one) one.env.C_MajorFactions = nil end)
    Look("day", 1, "Victory / Warsong Gulch | Kills 18 | Honor 565 | Rank Points 100", "nor ever", function(one)
        one.env.C_MajorFactions, Char(one).total = nil, nil
    end)
    Look("day", 5, "Defeat / Warsong Gulch | Kills 7 | Deaths 5 | 1,135 / 1,650 | 6 wins to Blood Guard", "a game that gave nothing",
        function(one) Char(one).log[5].honor, Char(one).log[5].points = nil, nil end)
    for _, total in ipairs({ 24775, 30000 }) do
        w = Look("day", 5, "Defeat / Warsong Gulch | Kills 7 | Deaths 5 | Honor 14 | Rank Points 25 | Highest rank", "the highest rank", function(one)
            one.game.total, Char(one).total = total, total
            for i, entry in ipairs(Char(one).log) do if i > 5 then entry.points = nil end end
        end)
        same(Filled(w, 1000, true):match("^[^,]+"), "0-1000", "its bar full at " .. total)
    end
    w, card = Look("day", 1, "Victory / Warsong Gulch | Kills 18 | Honor 565 | Rank Points 100 | 1,035 / 1,650 | 7 wins to Blood Guard",
        "no painting", nil, { refuse = { [131883] = true } })
    check(not card.painting.whole[1].shown and Char(w).refused[131883], "on dark ground, and noted")
    -- Its final score beside how it ended, his side's first; one death, and none at all.
    for _, its in ipairs({ { { 3, 0 }, 1, "Victory 3–0 / Warsong Gulch | Kills 18 | Deaths 1" },
        { { 1600, 1590 }, 0, "Victory 1,600–1,590 / Warsong Gulch | Kills 18 | Deaths 0" } }) do
        w, card = Look("day", 1, its[3] .. " | Honor 565 | Rank Points 100 | 1,035 / 1,650 | 7 wins to Blood Guard", "its score", function(one)
            Char(one).log[1].score, Char(one).log[1].deaths = its[1], its[2]
        end)
        same(Stands(w, "with its score", card), "", "nothing cut")
        local at = Places(w, card)
        check(at.Rect(card.score)[3] + 20 < at.Rect(card.name)[1], "well before the battleground's name")
    end
    -- One in which nothing was done.
    Look("day", 1, "Victory / Warsong Gulch | Kills 0 | Deaths 2 | Honor 565 | Rank Points 100 | 1,035 / 1,650 | 7 wins to Blood Guard",
        "no kill", function(one) Char(one).log[1].kills, Char(one).log[1].deaths = nil, 2 end)
    Look("day", 1, "Victory / Warsong Gulch | Kills 0 | Honor 565 | Rank Points 100 | 1,035 / 1,650 | 7 wins to Blood Guard",
        "nothing known of what he did", function(one) Char(one).log[1].kills = nil end)
    -- More than in any game before: in gold, and for the killing blows, the damage and the healing a line of their own.
    local best = { Look("week", #Char(Scenes.week(addonDir)).log,
        "Defeat / Warsong Gulch | Best kills 1,234* | Deaths 5 | Honor 14 | Rank Points 25 | "
        .. "Best damage 30,000* | Best healing 1,234,567* | 1,135 / 1,650 | 6 wins to Blood Guard", "his best game", function(one)
        local log = Char(one).log
        for i, entry in ipairs(log) do if entry.games then entry.blows, entry.damage, entry.healing = 9, 1000 * i, 99 end end
        log[#log].kills, log[#log].blows, log[#log].healing = 1234, 8, 1234567
    end) }
    same(best[2].height .. best[3], "190", "as much higher, and nothing cut")
end

------------------------------------------------------------------ Escape, and what a fight forbids

-- A click on everything that can be clicked, and the pointer on everything that has words for it, on every page.
local function Touch(w, what)
    for _, key in ipairs({ "history", "ranks", "career", "macros", "gear", "groups", "people", "settings", "summary", "history" }) do
        Click(w, TabOf(w, key), key .. what)
        for i = 1, #w.frames do
            local f = w.frames[i]
            if f:IsVisible() and f.scripts.OnEnter and f ~= w.env.KinetixPVPForeverMinimapButton then
                w.enterFrame(f)
                w.leaveFrame(f)
            end
        end
        for _ = 1, 3 do Wheel(w, -1) end
    end
end

do
    local w = Scenes.week(addonDir)
    w.ns.Toggle()
    w.ns.Toggle()
    local f = Frame(w)
    -- Whether the game hears of the key too.
    local function Type(key)
        if not (f.shown and f.keyboard) then return true end
        f.scripts.OnKeyDown(f, key)
        return f.passing
    end
    w.ns.Toggle()
    check(Type("W"), "every other key goes on to the game")
    check(f.shown, "and leaves the window open")
    for _, page in ipairs(PAGES) do
        if not f.shown then w.ns.Toggle() end
        w.ns.Page(page)
        check(not Type("ESCAPE"), "Escape ends here, on " .. page)
        check(not f.shown, "and closes the window")
        w.pass(0.1)
        check(f.passing and Type("ESCAPE"), "after it every key is the game's again, a second press too")
    end
    w.ns.Toggle()
    w.fight()
    check(f.shown, "a fight leaves it open")
    check(Type("ESCAPE") and not f.shown, "in a fight Escape closes it and also reaches the game")
    w.ns.Toggle()
    check(f.shown, "opened in a fight")
    Touch(w, " in a fight")
    w.drag(f, 20, 20)
    w.watch(1)
    w.fire("UNIT_MODEL_CHANGED", "player")
    w.watch(1)
    w.ns.OpenGame(3)
    w.ns.Toggle()
    w.peace()
    same(#w.blocked, 0, "nothing the game forbids in a fight")
    -- Into the world in the middle of a fight: the window, whose files are not loaded in one, opens right after it. Loaded by
    -- the game's own list of addons before that, it is built at the first call for it, and the keyboard left alone.
    for _, loaded in ipairs({ false, true }) do
        local late = New({ inFight = true }).ready()
        if loaded then late.env.C_AddOns.LoadAddOn("KinetixPVPForever_Window") end
        check(Frame(late) == nil, "not built in a fight")
        late.ns.Toggle()
        if loaded then
            check(Frame(late).shown and not Frame(late).keyboard, "built when called for, without the keyboard")
        else
            check(Frame(late) == nil, "not loaded in a fight")
        end
        same(#late.blocked, 0, "nothing forbidden asked")
        late.peace()
        check(Frame(late).shown and Frame(late).keyboard and Frame(late).passing, "the keyboard once the fight is over")
        late.fire("PLAYER_ENTERING_WORLD", false, false)
        check(Frame(late).shown, "another arrival leaves it as it is")
    end
end

-- A game that tells nothing: the window opens all the same, on every page, and so does the button's tooltip.
do
    local w = New({ bare = true }).ready()
    w.ns.Toggle()
    same(Read.Person(w), " | no emblem", "no name, no rank, no kills")
    check(not TabOf(w, "mount"):IsVisible(), "no mount without a journal of them")
    for _, key in ipairs(PAGES) do
        if key ~= "mount" then Click(w, TabOf(w, key), key) end
        same(Read.Fields(w) .. "\n" .. Read.Others(w) .. Read.List(w), "Warsong Gulch, Not played\nArathi Basin, Not played\n"
            .. "Alterac Valley, Not played\nDarkspear Islands, Not played\nWorld PVP, None yet\nQuests, None yet", "nothing on " .. key)
        same(Stands(w, key), "", "nothing cut")
    end
    check(w.ns.HistoryPvp.Parts().nothing.shown, "but words for it")
    for i = 1, 4 do
        local row = w.ns.SummaryPvp.Parts().rows[i]
        Click(w, TabOf(w, "summary"), "Summary")
        Click(w, row, "row " .. i)
        same(Read.Field(w), row.its.name .. ", Not played", "its own page")
        same(Stands(w, row.its.name), "", "nothing cut")
    end
    same(Read.Ranks(w):match("^[^\n]+"), "[1 Scout]: with the emblem nil", "the ranks by their names alone")
    same(Tip(w, w.env.KinetixPVPForeverMinimapButton), "KinetixPVPForever | Drag to move", "the button's")
    Touch(w, " without a game")
    w.ns.Toggle()
end

-- None of the game's newer art: writing and paintings still.
do
    local w = Open("week", "summary", { art = "none" })
    same(Read.Fields(w):match("^[^|]+"), "Warsong 4–8 ", "the rows' words")
    for _, page in ipairs(PAGES) do
        Click(w, TabOf(w, page), page)
        same(Stands(w, "without newer art, " .. page), "", "nothing cut")
    end
    -- The window's edge the game has under those names since longer is another one: the right one is named by its file.
    for _, art in ipairs({ "new", "small", "none", false }) do
        w = Open("day", "summary", { art = art or nil })
        local files = {}
        for _, t in ipairs(w.textures) do
            if t.shown and (t.file == 8069116 or t.file == 8069118 or t.file == 8069114) then files[t.file] = (files[t.file] or 0) + 1 end
            check(t.file ~= 2406979 and t.file ~= 2406987 and t.file ~= 2406984, "none of the older edge")
        end
        same(files[8069116] .. " " .. files[8069118] .. " " .. files[8069114], "4 14 8", "its edge, the game's art " .. tostring(art))
    end
end

-- What comes many times at once is drawn once, a moment later; nothing while the window is closed.
do
    local w, drawn = Open("week", "summary"), 0
    local Draw = w.ns.RankCaption.Draw
    w.ns.RankCaption.Draw = function() drawn = drawn + 1 return Draw() end
    local function All()
        for _, event in ipairs({ "CURRENCY_DISPLAY_UPDATE", "UPDATE_FACTION", "UPDATE_MACROS", "SPELLS_CHANGED", "PLAYER_EQUIPMENT_CHANGED",
            "BAG_UPDATE_DELAYED", "GET_ITEM_INFO_RECEIVED", "ITEM_DATA_LOAD_RESULT" }) do
            for _ = 1, 3 do w.fire(event, 1) end
        end
    end
    All()
    local before = drawn
    w.pass(0.1)
    same(before .. " " .. drawn, "0 1", "once for all of them")
    All()
    w.pass(0.1)
    same(drawn, 2, "and again for the next")
    w.ns.Toggle()
    All()
    w.pass(0.1)
    same(drawn, 2, "not while it is closed")
end

-- What a column or a group is stands under the pointer at its head; on the page Settings on the stage (keys_test.lua).
do
    local w = Open("week", "summary")
    local PARTS = { summary = "SummaryPvp", history = "HistoryPvp", macros = "MacrosPage", mount = "MountsPage" }
    local TOLD = {
        summary = { "Honor | Since December 14", "Rank Points | Since December 14 | They raise your rank." },
        history = { "Kills | Every kill you had a part in. ^", "Honor | All it gave, your kills included. ^",
            "Rank Points | What raises your rank. ^",
            "Reputation | How much more the battleground's faction likes you. | Counted since December 18. ^" },
        macros = { "Gap closer | Gets you to your target.",
            "Offensive | Deals damage.", "Defensive | Keeps you alive.", "Crowd control | Stuns, slows, fears and interrupts.",
            "Other | Everything else." },
        mount = { "Not collected | PVP mounts you can still get. Click one to try it." },
    }
    for page, want in pairs(TOLD) do
        Click(w, TabOf(w, "summary"), "Summary")
        Click(w, TabOf(w, page), page)
        local parts, got = w.ns[PARTS[page]].Parts(), {}
        for _, head in pairs(parts.heads) do
            if type(head) == "table" and head.shown and head.over then got[#got + 1] = Tip(w, head.over) end
        end
        table.sort(got)
        table.sort(want)
        same(table.concat(got, "\n"), table.concat(want, "\n"), "under the pointer on " .. page)
    end
end

-- An hour with a page in view: it is not drawn more and more often, and no more and more waits to be done.
for _, page in ipairs(PAGES) do
    local w, drawn = Open("week", page), 0
    local Draw = w.ns.RankCaption.Draw
    w.ns.RankCaption.Draw = function() drawn = drawn + 1 return Draw() end
    for _ = 1, 60 do if drawn < 300 then w.pass(60) end end
    check(drawn <= 200 and #w.timers <= 3, ("an hour on %s: drawn %d times, %d waiting"):format(page, drawn, #w.timers))
end

-- Before the saved table is there nothing is drawn, and nothing fails.
do
    local w = World(addonDir, { game = { total = 5350 } })
    local fire = w.fire
    w.fire = function(event, ...) if event ~= "ADDON_LOADED" then fire(event, ...) end end
    w.load()
    w.enter()
    w.pass(20)
    w.ns.Toggle()
    w.honor(5, 6)
    w.kill()
    w.handIn(8367)
    w.matchOver(0)
    w.fire("CHAT_MSG_COMBAT_HONOR_GAIN", "x 5")
    w.fire("UPDATE_FACTION")
    w.fire("POST_MATCH_CURRENCY_REWARD_UPDATE", { currencyType = 1792, quantityChanged = 5 })
    w.fire("UPDATE_BATTLEFIELD_SCORE")
    w.fire("BAG_UPDATE_DELAYED")
    w.game.goods = { { 272480, { "currency", 1792, 9000 } } }
    w.trade(true)
    w.fire("UNIT_MODEL_CHANGED", "player")
    w.fire("PLAYER_LOGOUT")
    w.watch(2)
    w.pass(20)
    check(Frame(w).shown, "a window without a word")
    w.env.SlashCmdList.KINETIXPVPFOREVER("card")
    same(Card(w), "", "and no card")
    same(Tip(w, w.env.KinetixPVPForeverMinimapButton), "KinetixPVPForever | Drag to move", "nothing at the button")
end

------------------------------------------------------------------ the game's pictures

-- Every picture asked for, whatever the log holds, is one the game has (tests/pictures.txt), or one of its own.
do
    local known = {}
    for line in io.lines("tests/pictures.txt") do known[line:gsub("\r", "")] = true end
    for _, name in ipairs({ "Glow", "Cross", "Diamond" }) do known["Interface\\AddOns\\KinetixPVPForever\\" .. name .. ".tga"] = true end
    local used, missing, noted = 0, {}, {}
    for _, scene in ipairs({ "day", "week", "odds", "empty", "long", "turnins" }) do
        for _, side in ipairs({ "Horde", "Alliance" }) do
            local w = Scenes[scene](addonDir, { game = { faction = side, items = { [20558] = 1, [20559] = 1, [20560] = 1, [274895] = 1 } } })
            w.ns.Toggle()
            Touch(w, ", " .. scene)
            for number, entry in ipairs(Char(w).log) do if entry.games then CardOf(w, number) end end
            for file in pairs(w.pictures) do
                used = used + 1
                if not (known[tostring(file)] or noted[file]) then
                    noted[file], missing[#missing + 1] = true, tostring(file)
                end
            end
            same(Char(w).refused, nil, "none refused, none noted")
        end
    end
    check(used > 250, "enough of them asked for: " .. used)
    same(table.concat(missing, ", "), "", "each found in the game's files")
end

-- A picture the game shows no addon is noted with the log, and the window stands all the same.
do
    local w = Open("odds", "history", { refuse = { [131861] = true, ["Interface\\Icons\\INV_Misc_Coin_02"] = true } })
    Read.Whole(w)
    check(Char(w).refused[131861] and Char(w).refused["Interface\\Icons\\INV_Misc_Coin_02"], "noted")
    same(Stands(w, "a picture refused"), "", "nothing cut")
end

------------------------------------------------------------------ the button on the minimap

do
    local w = New({ game = { total = 5350, limit = 11 } }).ready()
    local b = w.env.KinetixPVPForeverMinimapButton
    check(b ~= nil and b.parent == w.env.Minimap and b.shown, "a button on the minimap")
    local function At() return ("%.1f %.1f"):format(b.points[1][4], b.points[1][5]) end
    same(b.points[1][1] .. " " .. b.points[1][3], "CENTER CENTER", "placed from the minimap's middle")
    same(At(), ("%.1f %.1f"):format(75 * math.cos(math.rad(190)), 75 * math.sin(math.rad(190))), "at its left, a little down")
    same(b.icon.file, 1455894, "with the game's picture for honor")
    w.click(b)
    check(Frame(w).shown, "a click opens the window")
    w.click(b)
    check(not Frame(w).shown, "another closes it")
    same(b.drags[1], "LeftButton", "it can be dragged")
    same(Tip(w, b), "KinetixPVPForever | Drag to move", "its name, and what it does")
    w = New().ready()
    b = w.env.KinetixPVPForeverMinimapButton
    w.enterFrame(b)
    b.scripts.OnDragStart(b)
    check(not w.tooltip.shown, "its tooltip goes as the drag begins")
    for _, spot in ipairs({ { 1700, 900, "75.0 0.0", 0 }, { 1500, 1300, "0.0 75.0", 90 }, { 1300, 900, "-75.0 0.0", 180 },
        { 1500, 800, "0.0 -75.0", 270 } }) do
        w.mouse = { spot[1], spot[2] }
        b.scripts.OnUpdate(b)
        same((At():gsub("%-0%.0", "0.0")), spot[3], "it follows the pointer around the edge")
        same(w.env.KinetixPVPForeverDB.angle, spot[4], "and its place is kept")
    end
    w.enterFrame(b)
    check(not w.tooltip.shown, "no tooltip while it is dragged")
    b.scripts.OnDragStop(b)
    check(b.scripts.OnUpdate == nil, "let go, it stays")
    local second = w.again().ready()
    same(("%.1f"):format(second.env.KinetixPVPForeverMinimapButton.points[1][5]), "-75.0", "also after the next login")
    -- A square minimap: along its sides.
    w.env.GetMinimapShape = function() return "SQUARE" end
    w.env.KinetixPVPForeverDB.angle = 45
    w.env.Minimap.scripts.OnSizeChanged(w.env.Minimap)
    same(At(), "75.0 75.0", "in a square one's corner")
    w.env.KinetixPVPForeverDB.angle = 180
    w.env.Minimap:SetSize(200, 160)
    w.env.Minimap.scripts.OnSizeChanged(w.env.Minimap)
    same((At():gsub("%-0%.0", "0.0")), "-105.0 0.0", "on the side of one made larger")
    w.leaveFrame(b)
    -- No picture told: the banner.
    local bare = New({ bare = true }).ready()
    same(bare.env.KinetixPVPForeverMinimapButton.icon.file, "Interface\\Icons\\INV_BannerPVP_01", "the banner where no picture is told")
end

------------------------------------------------------------------ the files beside the code

do
    local toc, listed = {}, {}
    for line in io.lines(addonDir .. "/KinetixPVPForever.toc") do
        line = line:gsub("\r", "")
        local key, value = line:match("^## ([%w%-]+): (.*)$")
        if key then toc[key] = value elseif line ~= "" and line:sub(1, 1) ~= "#" then listed[#listed + 1] = line end
    end
    same(toc.Title, "KinetixPVPForever", "the addon's name in the game's list")
    same(toc.SavedVariablesPerCharacter, "KinetixPVPForeverChar", "each character's own record")
    same(toc.SavedVariables, "KinetixPVPForeverDB", "and what all of them have in common")
    same(toc.Interface, "16001, 16002", "the clients it is for")
    same(toc.Version, New().ns.VERSION, "one version everywhere")
    same(toc.OptionalDeps, nil, "leaning on no other addon")
    local there = {}
    for _, name in ipairs(listed) do
        name = name:gsub("\\", "/")
        local file = io.open(addonDir .. "/" .. name)
        check(file ~= nil, "listed and there: " .. name)
        check(not there[name], "listed once: " .. name)
        if file then file:close() end
        there[name] = true
    end
    -- The words of dungeons and raids come on top of the others, and take the place of none of them.
    do
        local ns, was, twice = {}, {}, {}
        local function Words(name) assert(loadfile(addonDir .. "/" .. name))("x", ns) end
        local function Each(list, path, Take)
            for key, word in pairs(list) do
                local at = path .. tostring(key)
                if type(word) == "table" then Each(word, at .. ".", Take) else Take(at, word) end
            end
        end
        Words("Words/Words.lua")
        local whole = {}
        for key, word in pairs(ns.W) do whole[key] = word end
        Each(ns.W, "", function(path, word) was[path] = word end)
        Words("Words/WordsPve.lua")
        for key, word in pairs(whole) do if ns.W[key] ~= word then twice[#twice + 1] = key end end
        local now = {}
        Each(ns.W, "", function(path, word) now[path] = word end)
        for path, word in pairs(was) do if now[path] ~= word then twice[#twice + 1] = path end end
        table.sort(twice)
        same(table.concat(twice, ", "), "", "no word given twice")
    end
    local file = assert(io.open(addonDir .. "/Bindings.xml"))
    local xml = file:read("a")
    file:close()
    same(xml:match('<Binding name="([%w_]+)"'), "KINETIXPVPFOREVER_TOGGLE", "the key's entry")
    same(xml:match('category="([^"]+)"'), "KinetixPVPForever", "under the addon's name")
    local w = New().ready()
    local call = assert(load(xml:match("<Binding [^>]+>(.-)</Binding>"), "binding", "t", w.env))
    call()
    check(Frame(w).shown, "and its code opens the window")
    check(w.env["BINDING_NAME_" .. xml:match('<Binding name="([%w_]+)"')] ~= nil, "named for the game's window")
    check(not there["Bindings.xml"], "the game finds it without being told")
    -- Its own pictures: white ones with a strength for each dot, as large as the game takes them.
    for _, name in ipairs({ "Glow", "Cross", "Diamond" }) do
        local picture = assert(io.open(addonDir .. "/" .. name .. ".tga", "rb"))
        local bytes = picture:read("a")
        picture:close()
        local wide, high = bytes:byte(13) + 256 * bytes:byte(14), bytes:byte(15) + 256 * bytes:byte(16)
        check(bytes:byte(3) == 2 and bytes:byte(17) == 32 and #bytes >= 18 + wide * high * 4, name .. ": a plain picture")
        check(wide == high and (wide & (wide - 1)) == 0 and wide >= 16 and wide <= 512, name .. ": of a size the game takes, " .. wide)
    end
end

------------------------------------------------------------------ everything on screen, as it was drawn and looked at

-- Every piece to be seen of the window and of the minimap button (shape.lua), compared with tests/window_shape.txt, which
-- is written anew by "lua tests/window_test.lua KinetixPVPForever write" once a change was drawn (draw.lua) and looked at.
do
    local shape = dofile("tests/shape.lua")()
    local Shape = shape.Add
    local FORCES = {}
    for _, id in ipairs({ 889, 890, 510, 509, 729, 730, 2798, 2799 }) do FORCES[id] = { 5950, 5, 3000, 9000 } end
    local HIS = { reputation = FORCES, items = { [20558] = 3, [20559] = 24, [20560] = 1, [274895] = 6 } }
    local w = Open("week", "summary", { game = HIS })
    w.watch(1)
    Shape("the Summary", w)
    Click(w, TabOf(w, "history"), "History")
    w.enterFrame(TabOf(w, "ranks"))
    Shape("the History, a word under the pointer", w)
    w.leaveFrame(TabOf(w, "ranks"))
    w.ns.OpenGame(8)
    Shape("a game looked for", w)
    Pane(w).Move(9999)
    Shape("its end", w)
    Click(w, TabOf(w, "ranks"), "Ranks")
    Shape("the Ranks", w)
    for _, page in ipairs({ "summary", "history", "ranks" }) do
        HIS.faction = "Alliance"
        w = Open("day", page, { game = HIS })
        w.watch(1)
        Shape("the Alliance's " .. page, w)
    end
    w = Open("odds", "history")
    Char(w).log[1].damage = 91234
    w.ns.Redraw()
    Shape("every kind of row", w)
    Shape("with nothing in it", Open("empty", "summary"))
    Shape("nor in the History", Open("empty", "history"))
    local before = Open("week", "history", { game = { played = "140", won = "80" } })
    Pane(before).Move(9999)
    Shape("the games of before the log", before)
    Shape("names as long as none are", Open("long", "history"))
    Shape("and their Summary", Open("long", "summary"))
    Shape("the button on the minimap", w, w.env.KinetixPVPForeverMinimapButton)
    for _, its in ipairs({ { "day", 1, "a game won" }, { "week", 19, "a game of another battleground lost" },
        { "odds", 5, "a game that gave nothing" }, { "odds", 10, "a draw" }, { "long", 4, "a game of a battleground with a long name" } }) do
        w = Scenes[its[1]](addonDir)
        CardOf(w, its[2]).watch(5)
        Shape("the card of " .. its[3], w, w.ns.ResultCard.Frame())
    end

    shape.Compare(same, "tests/window_shape.txt", arg[2] == "write")
end

if failed > 0 then
    print(("pvp window: %d of %d FAILED"):format(failed, count))
    os.exit(1)
end
print(("pvp window: ok (%d checks)"):format(count))
