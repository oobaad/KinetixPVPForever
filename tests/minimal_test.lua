-- KinetixPVPForever's minimal view, on every page: nothing stands out of its place or is cut short in it, no figure and no
-- painting is left, and whatever the page says otherwise it says there too. The logs are those of scenes.lua; for the pages of
-- the guild and of groups several made-up games side by side (company.lua). Every name in it is made up.
-- usage (from the project's folder): lua tests/minimal_test.lua KinetixPVPForever [stop]
local C = dofile("tests/company.lua")("pvp minimal")
local check, same = C.check, C.same
local Scenes = dofile("tests/scenes.lua")
local PAGES = { "summary", "history", "ranks", "career", "challenges", "gear", "macros", "settings", "field:bg:489", "field:bg:30",
    "field:world", "field:quest" }
-- And those of the half for dungeons and raids.
local PVE = { "pve:summary", "pve:history", "pve:attune", "pve:career", "pve:challenges", "pve:people", "pve:groups", "pve:gear",
    "pve:macros", "pve:settings", "field:run:3052", "field:run:797", "field:run:811", "field:run:838", "field:run:815", "field:run:828",
    "field:run:798", "field:run:809" }

-- What may be large in it: the flat ground of its two halves, and the laurel round the medal of his rank.
local PLAIN = { ["Interface\\Buttons\\WHITE8X8"] = true, [8198435] = true }

local function Go(w, page)
    local field, half = page:match("^field:(.+)$"), page:match("^pve:(.+)$")
    if half then w.ns.Tabs.Turned("pve") end
    if field then w.ns.OpenPlace(field) else w.ns.Page(half or page) end
    w.ns.Redraw()
    C.Come(w)
end
-- All the words to be seen, each once; and what is wrong with where they stand, the figures and the paintings among them.
local function See(w, bare, what)
    local at, words, list = C.Places(w), {}, {}
    if at.wrong[1] then same(table.concat(at.wrong, "; "), "", "out of place: " .. what) end
    for _, name in ipairs(at.cut) do list[#list + 1] = name end
    for _, piece in ipairs(at.pieces) do
        local r = piece.r
        local rect = at.Rect(r)
        if piece.figure then
            if bare then check(false, "a figure is left: " .. what) end
        elseif r.kind == "FontString" then
            if r.text and r.text ~= "" and at.Alpha(r) > 0 then words[C.Plain(C.Read.Plain(r.text))] = true end
        elseif bare and r.file and not PLAIN[r.file] and at.Alpha(r) * (r.color and r.color[4] or 1) > 0.03
            and rect[3] - rect[1] > 200 and rect[4] - rect[2] > 120 and rect[3] - rect[1] < 1000 then
            list[#list + 1] = "a picture " .. tostring(r.file)
        end
    end
    return words, table.concat(list, ", ")
end

local lost = {}
local function Compare(w, page, what)
    local db = w.env.KinetixPVPForeverDB
    db.minimal = nil
    Go(w, page)
    local before = See(w, false, what)
    db.minimal = true
    Go(w, page)
    local after, cut = See(w, true, what .. ", minimal")
    if cut ~= "" and not what:find("^long") then same(cut, "", "cut short or a picture: " .. what) end
    -- Without the pictures there may be room for the whole name of a dungeon where the short one stands otherwise.
    local whole = {}
    for _, its in ipairs(w.ns.Dungeons and w.ns.Dungeons.LIST or {}) do
        whole[w.ns.Dungeons.Name(its.key, true)] = after[w.ns.Dungeons.Name(its.key)]
    end
    for words in pairs(before) do
        if not after[words] and not whole[words] then lost[page .. " | " .. words] = what end
    end
    db.minimal = nil
end

-- In the place of the last games' green and red strokes the page Summary has those games themselves.
local function Kept(what)
    for words, where in pairs(lost) do
        if not words:find("^summary | Last %d+$") then check(false, ("not said in the minimal view: %s (%s)"):format(words, where)) end
    end
    lost = {}
    same("all", "all", "said there too: " .. what)
end

for _, scene in ipairs({ "empty", "day", "week", "turnins", "odds", "veteran", "long" }) do
    local w = Scenes[scene](C.addonDir)
    for _, page in ipairs(PAGES) do Compare(w, page, scene .. ", " .. page) end
    same(#w.errors, 0, "nothing red: " .. scene)
    Kept(scene)
end

-- The other half: a tank at the highest level with runs behind him, and those who have none yet, whatever their level.
do
    local w = Scenes.runs(C.addonDir)
    for _, page in ipairs(PVE) do Compare(w, page, "runs, " .. page) end
    -- One picked by a click: a run with wipes, an attunement, one of the guild, a slot.
    Go(w, "pve:history")
    for i = 1, 6 do
        w.click(w.ns.HistoryPve.Parts().rows[i])
        Compare(w, "pve:history", "runs, the history's row " .. i)
    end
    for place = 1, 10 do
        w.ns.Page("attune", nil, w.ns.AttunementsPage.Pick, w.ns.Attunements.LIST[place])
        Compare(w, "pve:attune", "runs, attunement " .. place)
    end
    Go(w, "pve:people")
    for i, row in ipairs(w.ns.GuildPage.Parts().rows) do
        if row:IsVisible() then
            w.click(row)
            Compare(w, "pve:people", "runs, the guild's row " .. i)
        end
    end
    Go(w, "pve:gear")
    w.ns.GearPage.Open(5)
    Compare(w, "pve:gear", "runs, one slot")
    same(#w.errors, 0, "nothing red: runs")
    Kept("runs")
    for _, level in ipairs({ 9, 27, 60 }) do
        w = C.World(C.addonDir, { game = { level = level, total = 0 } }):load():ready()
        for _, page in ipairs(PVE) do Compare(w, page, "nothing yet, level " .. level .. ", " .. page) end
        same(#w.errors, 0, "nothing red: nothing yet, level " .. level)
        Kept("nothing yet, level " .. level)
    end
end

-- The guild, who is up for what, and those he has played with; somebody picked on each.
do
    local net, odoba, grim, zul, mortis = C.Guild()
    C.Played(odoba, 86400, 489, "won", "Grimtusk Velka Drozz")
    C.Played(odoba, 90000, 489, "lost", "Grimtusk Velka Drozz")
    C.Played(odoba, 180000, 529, "won", "Zulgar")
    C.Played(odoba, 190000, 529, "won", "")
    grim.queue("Warsong Gulch")
    zul.ns.Queue.Look("world")
    mortis.ns.Queue.Look("bg:489")
    C.Pass(net, 15)
    local views = odoba.ns.GroupsPage.Parts().views
    Compare(odoba, "people", "the guild")
    local rows = odoba.ns.GuildPage.Parts().rows
    for i = 1, 5 do
        if rows[i] and rows[i]:IsVisible() then
            odoba.click(rows[i])
            Compare(odoba, "people", "the guild, row " .. i)
        end
    end
    for i, choice in ipairs(views.choices) do
        if choice.shown then
            Go(odoba, "groups")
            odoba.click(choice)
            Compare(odoba, "groups", "groups, choice " .. i)
            for n = 1, 4 do
                local row = (i == 1 and odoba.ns.GroupsPage or odoba.ns.PastGroups).Parts().rows[n]
                if row and row:IsVisible() then
                    odoba.click(row)
                    Compare(odoba, "groups", ("groups, choice %d, row %d"):format(i, n))
                    local back = i == 2 and odoba.ns.PastGroups.Parts().plate
                    if back and back:IsVisible() then odoba.click(back) end
                end
            end
        end
    end
    C.Fine(net, "several players")
    Kept("several players")
end
-- Who is up for a dungeon or a raid: one alone, a group that lacks somebody, he himself.
do
    local net, odoba, grim, zul, mortis = C.Guild()
    for _, w in ipairs(net.worlds) do w.ns.Tabs.Turned("pve") end
    mortis.ns.Queue.Look("run:797")
    net.unite(grim, zul)
    net.group({ grim, zul })
    C.Pass(net, 5)
    grim.ns.Queue.Look("run:816")
    grim.ns.Queue.Look("run:3052")
    C.Pass(net, 15)
    Compare(odoba, "pve:groups", "who is up for dungeons")
    for i = 1, 4 do
        local row = odoba.ns.GroupsPage.Parts().rows[i]
        if row and row:IsVisible() then
            odoba.click(row)
            Compare(odoba, "pve:groups", "who is up for dungeons, row " .. i)
        end
    end
    odoba.ns.Queue.Look("run:797")
    C.Pass(net, 5)
    Compare(odoba, "pve:groups", "he himself up for one")
    Compare(odoba, "field:run:797", "its page")
    Compare(grim, "pve:groups", "a group's own page")
    C.Fine(net, "dungeons")
    Kept("dungeons")
end
C.Done()
