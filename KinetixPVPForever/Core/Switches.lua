local _, ns = ...

-- All that can be turned on and off in the addon, by the groups they stand in on the page Settings (SettingsPage.lua); their
-- words are in the window's WordsSettings.lua (SWITCHES). Whatever comes up on his screen, makes a sound, is written in a
-- chat, is told to others, is done by itself or is written down asks here first: ns.Wants(key). What is new of that kind
-- gets a switch here, and asks for it where it would happen; the test switches_test.lua finds what has none.
-- They are the same for all of his characters. Kept is only what is not as it comes: ns.db.off, true by the key of what is
-- turned off. A few are kept where they were before there were so many of them: the minimal view, which is off as it comes
-- (ns.db.minimal), the minimap's button (ns.db.button), who is up for what (ns.db.quiet), and the communities (ns.db.clubs:
-- false or true by a community's number; rest: false where he leaves out those he joins later, too).
-- One of the window's two halves always stays: where he turns off the one, the other is on again.

local Switches = {}
ns.Switches = Switches

-- A group: its parts, each a list of keys; box: it has a switch of its own. A part: word, a small line over it
-- (SWITCH_PARTS). A switch that is about one of the two tabs alone says so with its words (half).
Switches.GROUPS = {
    { key = "window", { "size", "middle", "place", "minimal", "react", "badge", "numbers", "button", "count" } },
    { key = "pages", { "page:pvp", "page:pve", "page:history", "page:ranks", "page:attune", "page:career", "page:challenges",
        "page:people", "page:groups", "page:gear", "page:macros" } },
    { key = "zone", box = true, { word = "enter", "in:run", "in:bg", "in:time" },
        { word = "leave", "card:bg", "card:run", "reset", "rise", "emote:bg" } },
    { key = "calls", box = true, { word = "up", "bg:489", "bg:529", "bg:30", "bg:2997", "world", "week", "raid", "dungeon" },
        { word = "yours", "match", "pair", "made", "more", "room", "asks" } },
    { key = "fights", box = true, { "fight", "help", "offer", "comes" } },
    { key = "news", box = true, { "news:rank", "news:exalted", "news:run", "news:legend", "news:key", "news:raid" } },
    { key = "own", box = true, { "own:step", "own:mile", "own:week", "own:out" } },
    { key = "sound", box = true, { "sound:alert", "sound:ask", "sound:rank", "sound:click" } },
    { key = "chat", box = true, { "post:rank", "post:exalted", "post:run", "post:legend", "post:key",
        "post:raid", "post:wins", "post:clears" } },
    { key = "share", box = true, { word = "with", "share:guild", "share:friends" }, { word = "seen",
        "tell:rank", "tell:gear", "tell:queue", "tell:fight", "tell:feats", "tell:runs" } },
    { key = "auto", box = true, { "auto:accept", "auto:invite", "auto:pin", "auto:look", "auto:macros" } },
    { key = "log", box = true, { "log:world", "log:duels", "log:runs", "log:players" } },
    { key = "about", { "version", "report", "commands" } },
}
-- Those among them that are nothing to turn on and off: one of several sizes, and what a plate does.
local OTHERS = { size = true, middle = true, place = true, version = true, report = true, commands = true }
function Switches.Is(key) return not OTHERS[key] end

local QUIET = { world = true, week = true, dungeon = true, raid = true }
local function Club(key) return key:match("^club:(.+)$") end
local function Quiet(key) return QUIET[key] or key:find("^bg:") ~= nil end
local HALVES = { ["page:pvp"] = "page:pve", ["page:pve"] = "page:pvp" }

------------------------------------------------------------------ on or off

function Switches.On(key)
    local db, club = ns.db, Club(key)
    if not db then return key ~= "minimal" end
    if key == "minimal" then return db.minimal == true end
    if key == "button" then return db.button ~= false end
    if club then
        local clubs = db.clubs or ns.EMPTY
        if clubs[club] ~= nil then return clubs[club] end
        return clubs.rest ~= false
    end
    if Quiet(key) then return not db.quiet[key] end
    return not (db.off and db.off[key])
end
ns.Wants = Switches.On

local function Put(db, key, on)
    local club = Club(key)
    if key == "minimal" then
        db.minimal = on or nil
    elseif key == "button" then
        if on then db.button = nil else db.button = false end
    elseif club then
        db.clubs = db.clubs or {}
        db.clubs[club] = on
        -- As it comes, nothing is kept of it.
        if on and db.clubs.rest ~= false then db.clubs[club] = nil end
        if not next(db.clubs) then db.clubs = nil end
    elseif Quiet(key) then
        db.quiet[key] = not on or nil
    else
        db.off[key] = not on or nil
        if not on and HALVES[key] then db.off[HALVES[key]] = nil end
    end
end

-- The parts of a group as they stand on the page: his communities, by their names, go with the guild and the friends.
function Switches.Parts(group)
    local parts = {}
    for i, part in ipairs(group) do
        parts[i] = part
        if part.word == "with" then
            local all = { word = part.word }
            for n, key in ipairs(part) do all[n] = key end
            for _, its in ipairs(ns.Share.Communities()) do all[#all + 1] = "club:" .. its.key end
            parts[i] = all
        end
    end
    return parts
end
-- The keys of a group's switches; of all there are.
function Switches.Keys(group)
    local keys = {}
    for _, one in ipairs(group and { group } or Switches.GROUPS) do
        for _, part in ipairs(Switches.Parts(one)) do
            for _, key in ipairs(part) do keys[#keys + 1] = Switches.Is(key) and key or nil end
        end
    end
    return keys
end
function Switches.Group(key)
    for _, group in ipairs(Switches.GROUPS) do
        for _, part in ipairs(Switches.Parts(group)) do
            for _, its in ipairs(part) do if its == key then return group end end
        end
    end
end

------------------------------------------------------------------ turning them

-- What there is to do once some were turned, by the first word of their keys or by the key: each once, with the keys and
-- whether they are on now.
local function Cards() ns.Alerts.Off() end
local function Result(_, on) if not on then ns.ResultCard.Off() end end
local function Shares() ns.Share.Turned() end
local SOUNDS = { alert = function() return ns.Alerts.SOUND end, ask = function() return "READY_CHECK" end,
    rank = function() return ns.NewRank.SOUND end }
local AFTER = { ["log:runs"] = function() ns.Runs.Turned() end, page = function() ns.Settle() end,
    button = function() ns.MinimapButton.Show() end, count = function() ns.MinimapButton.Count() end, card = Result,
    ["in"] = function(_, on)
        if not on then ns.Arrivals.Off() end
        ns.ReadyTime.Look()
    end,
    reset = function() ns.ResultCard.Again() end,
    rise = Result, news = Cards,
    own = Cards, bg = Cards, world = Cards, week = Cards, dungeon = Cards, raid = Cards, match = Cards, pair = Cards,
    made = Cards, more = Cards, room = Cards, asks = Cards, fight = Cards, help = Cards, offer = Cards, comes = Cards,
    share = Shares, club = Shares, tell = Shares,
    auto = function(_, on)
        if not on then return end
        ns.KnownPlayers.Look()
        ns.Soon(ns.MacroMaker.Renew)
    end,
    -- How the first of them sounds.
    sound = function(keys, on)
        local kind = keys[1]:match("^sound:(%a+)$")
        if on and SOUNDS[kind] then ns.Look.Sound(SOUNDS[kind](), kind) end
    end }

-- Some of them, or one, on or off.
function Switches.Set(keys, on)
    if type(keys) == "string" then keys = { keys } end
    local some, order = {}, {}
    for _, key in ipairs(keys) do
        if Switches.On(key) ~= on then
            Put(ns.db, key, on)
            local fn = AFTER[key] or AFTER[key:match("^%a+")]
            if fn and not some[fn] then some[fn], order[#order + 1] = {}, fn end
            if fn then some[fn][#some[fn] + 1] = key end
        end
    end
    for _, fn in ipairs(order) do fn(some[fn], on) end
end

-- How many of a group, or of those keys, are on, and of how many.
function Switches.Many(group, keys)
    keys = keys or Switches.Keys(group)
    local many = 0
    for _, key in ipairs(keys) do many = many + (Switches.On(key) and 1 or 0) end
    return many, #keys
end
-- A group's own switch, for all of it or for those keys: with any on all go off, and which of them were off before is kept;
-- with none on the others are again, all of them where nothing is known of that. Of the communities those too that he joins
-- later.
local before = {}
function Switches.Turn(group, keys)
    local some = {}
    keys = keys or Switches.Keys(group)
    if Switches.Many(group, keys) > 0 then
        for _, key in ipairs(keys) do
            local on = Switches.On(key)
            before[key] = not on or nil
            if on then some[#some + 1] = key end
        end
        Switches.Set(some, false)
        if group.key == "share" then
            ns.db.clubs = ns.db.clubs or {}
            ns.db.clubs.rest = false
        end
        return
    end
    if group.key == "share" and ns.db.clubs then ns.db.clubs.rest = nil end
    for _, key in ipairs(keys) do
        if not before[key] then some[#some + 1] = key end
        before[key] = nil
    end
    -- Of those that were off to begin with nothing comes back: then all of them.
    Switches.Set(some[1] and some or keys, true)
end

-- Those that are not as they come, the window's size and what he has dragged somewhere else among them; and all of them as
-- they come again.
local MOVED = { size = function() return ns.db.scale ~= nil end, middle = function() return ns.char.place ~= nil end,
    place = function() return ns.db.spot ~= nil end }
function Switches.Changed()
    local list = {}
    for _, group in ipairs(Switches.GROUPS) do
        for _, part in ipairs(Switches.Parts(group)) do
            for _, key in ipairs(part) do
                local changed
                if Switches.Is(key) then changed = Switches.On(key) == (key == "minimal")
                else changed = MOVED[key] and MOVED[key]() end
                if changed then list[#list + 1] = key end
            end
        end
    end
    return list
end
function Switches.Reset()
    local some = {}
    for _, key in ipairs(Switches.Changed()) do
        if Switches.Is(key) and key ~= "minimal" then some[#some + 1] = key end
    end
    if ns.db.clubs then ns.db.clubs.rest = nil end
    Switches.Set(some, true)
    Switches.Set("minimal", false)
    ns.db.scale, ns.char.place = nil, nil
    ns.Resize()
    ns.CardSpot.Reset()
end

------------------------------------------------------------------ older versions

-- What a version before 2.1.0 had one box for, by the name it was kept under: false there turned off all of these.
local OLD = {
    card = { "card:bg", "card:run", "rise" }, emote = { "emote:bg" },
    news = { "news:rank", "news:exalted", "news:run", "news:legend", "news:key", "news:raid" },
    post = { "post:rank", "post:exalted", "post:run", "post:legend", "post:key", "post:raid" },
    wins = { "post:wins", "post:clears" }, sound = { "sound:alert", "sound:ask", "sound:rank" },
    world = { "fight", "help", "offer", "comes" }, share = { "share:guild", "share:friends" },
}
local TOLD = { "tell:rank", "tell:gear", "tell:queue", "tell:fight", "tell:feats", "tell:runs" }
-- One of those boxes ticked or not: all it stood for is on, or off. Without sharing he left out every community, too.
local function Turned(db, name, on)
    for _, key in ipairs(OLD[name]) do Put(db, key, on) end
    if name == "share" and not on then db.clubs = { rest = false } end
    if name == "share" and on and db.clubs then db.clubs.rest = nil end
end
-- Whether one of those versions has it ticked.
local function Ticked(db, name)
    if name == "sound" then return not db.silent end
    if name == "world" then return not db.quiet.world end
    if name == "wins" and db.wins == nil then return db.post ~= false end
    return db[name] ~= false
end

-- As the saved table is loaded (Core.lua). As this version first has it, everything is on but what was turned off in one
-- before it. From then on those boxes stand as it left them (db.kept); where one does not, he has clicked it in an older
-- version since, and that holds here, too.
function Switches.Take(db)
    if type(db.off) ~= "table" then db.off = {} end
    local kept = type(db.kept) == "table" and db.kept or ns.EMPTY
    for name in pairs(OLD) do
        local on = Ticked(db, name)
        if on ~= (kept[name] ~= false) then Turned(db, name, on) end
    end
end
-- One of those a version before 0.12.0 had left turned off with one of his characters ("share", "card").
function Switches.Old(db, name) Turned(db, name, false) end

-- As he logs out: the same fields again, for who goes back to one of those versions. They could leave out nobody and
-- nothing by itself: where he does, they share nothing.
function Switches.Keep(db)
    local function None(keys)
        for _, key in ipairs(keys) do if Switches.On(key) then return false end end
        return true
    end
    local function All(keys)
        for _, key in ipairs(keys) do if not Switches.On(key) then return false end end
        return true
    end
    for _, name in ipairs({ "card", "emote", "news", "post" }) do
        if None(OLD[name]) then db[name] = false else db[name] = nil end
    end
    db.wins, db.silent = not None(OLD.wins), None(OLD.sound) or nil
    if All(OLD.share) and All(TOLD) then db.share = nil else db.share = false end
    db.kept = {}
    for name in pairs(OLD) do db.kept[name] = Ticked(db, name) end
end
