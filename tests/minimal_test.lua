-- KinetixPVPForever's minimal view, on every page and each of its lists (every.lua): no figure and no painting is left, and
-- whatever the page says otherwise it says there too. The logs are those of scenes.lua; for the pages of the guild and of
-- groups several made-up games side by side (company.lua). That nothing stands out of its place or is cut short in it is
-- looked at in tour_test.lua. Every name in it is made up.
-- usage (from the project's folder): lua tests/minimal_test.lua KinetixPVPForever [stop]
local C = dofile("tests/company.lua")("pvp minimal")
local check, same = C.check, C.same
local Scenes, Every = dofile("tests/scenes.lua"), dofile("tests/every.lua")

-- What may be large in it: the flat ground of its two halves. Where the list begins: the mounts stand in it as they look,
-- in the minimal view too. The pages with the names of those who stand at the left under them: they are in the list as well,
-- or on the page Groups.
local PLAIN, LIST = { ["Interface\\Buttons\\WHITE8X8"] = true }, 489
local STAND = { look = true, groups = true }

-- All the words to be seen, each once; and the figures and paintings among them, where it is to be bare.
local function See(w, bare, what, key)
    local at, words, list = C.Places(w), {}, {}
    for _, piece in ipairs(at.pieces) do
        local r = piece.r
        local rect = at.Rect(r)
        if piece.figure then
            if bare and rect[1] < LIST then check(false, "a figure is left: " .. what) end
        elseif r.kind == "FontString" then
            if r.text and r.text ~= "" and at.Alpha(r) > 0 and not (STAND[key] and rect[1] < LIST) then
                words[C.Plain(C.Read.Plain(r.text))] = true
            end
        elseif bare and r.file and not PLAIN[r.file] and at.Alpha(r) * (r.color and r.color[4] or 1) > 0.03
            and rect[3] - rect[1] > 200 and rect[4] - rect[2] > 120 and rect[3] - rect[1] < 1000 then
            list[#list + 1] = "a picture " .. tostring(r.file)
        end
    end
    return words, table.concat(list, ", ")
end

local lost = {}
local function Compare(w, what, only)
    local db = w.env.KinetixPVPForeverDB
    Every(w, function(name, key)
        local before = See(w, false, what .. ", " .. name, key)
        db.minimal = true
        w.ns.Redraw()
        local after, large = See(w, true, what .. ", " .. name .. ", minimal", key)
        if large ~= "" then same(large, "", "a picture is left: " .. what .. ", " .. name) end
        for words in pairs(before) do
            if not after[words] then lost[name .. " | " .. words] = what end
        end
        db.minimal = nil
    end, only)
end
local function Kept(what)
    local some = {}
    for words in pairs(lost) do some[#some + 1] = words end
    table.sort(some)
    for _, words in ipairs(some) do check(false, ("not said in the minimal view: %s (%s)"):format(words, lost[words])) end
    lost = {}
    same("all", "all", "said there too: " .. what)
end

for _, scene in ipairs({ "empty", "day", "week", "turnins", "odds", "veteran", "long", "runs" }) do
    local w = Scenes[scene](C.addonDir)
    Compare(w, scene)
    same(#w.errors, 0, "nothing red: " .. scene)
    Kept(scene)
end
-- Those who have no runs behind them yet, whatever their level.
for _, level in ipairs({ 9, 27 }) do
    local w = C.World(C.addonDir, { game = { level = level, total = 0 } }):load():ready()
    Compare(w, "nothing yet, level " .. level)
    same(#w.errors, 0, "nothing red: nothing yet, level " .. level)
    Kept("nothing yet, level " .. level)
end

-- The guild, who is up for what, and those he has played with; who is up for a dungeon or a raid: one alone, a group that
-- lacks somebody, he himself.
do
    local net, odoba, grim, zul, mortis = C.Guild()
    C.Played(odoba, 86400, 489, "won", "Grimtusk Velka Drozz")
    C.Played(odoba, 90000, 489, "lost", "Grimtusk Velka Drozz")
    C.Played(odoba, 180000, 529, "won", "Zulgar")
    C.Played(odoba, 190000, 529, "won", "")
    odoba.ns.Changed()
    grim.queue("Warsong Gulch")
    zul.ns.Queue.Look("world")
    mortis.ns.Queue.Look("bg:489")
    C.Pass(net, 15)
    Compare(odoba, "several players", "people")
    Compare(odoba, "several players", "groups")
    Compare(odoba, "several players", "look")
    grim.leaves("Warsong Gulch")
    for _, w in ipairs(net.worlds) do w.ns.Menu.Turned("pve") end
    mortis.ns.Queue.Look("run:797")
    net.unite(grim, zul)
    net.group({ grim, zul })
    C.Pass(net, 5)
    grim.ns.Queue.Look("run:816")
    grim.ns.Queue.Look("run:3052")
    odoba.ns.Queue.Look("run:797")
    C.Pass(net, 15)
    Compare(odoba, "he himself up for one", "pve %a+$")
    Compare(odoba, "he himself up for one", "pve groups")
    Compare(grim, "a group's own page", "pve groups")
    -- With whom he is there is at the left, where they would stand.
    grim.env.KinetixPVPForeverDB.minimal = true
    grim.ns.Page("groups", "pve")
    same(C.Read.Seen(grim).Left(), "Zulgar\nUp for Strat Main or Barrow Deeps\nLook for a group", "his group, in words")
    C.Fine(net, "several players")
    Kept("several players")
end
C.Done()
