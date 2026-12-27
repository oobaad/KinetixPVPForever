-- All that KinetixPVPForever does by itself has a switch (Switches.lua, SettingsPage.lua): every card, sound, line in a chat,
-- message, gesture, invitation, pin and look at others' gear, and what it writes down. For each switch a scene in which it
-- counts, played twice: with it turned off exactly that is gone, and the rest is as it was. Then all of them in a row with
-- everything turned off: nothing at all. And what a new piece of the addon has to do for it: its kind of card, of news, of
-- sound stands among the switches, and the game is made to do something only where it is known to. How the page looks and is
-- worked: pages_test.lua, clubs_test.lua and window_test.lua. Made-up games side by side (company.lua, network.lua); every
-- name in it is made up.
-- usage (from the project's folder): lua tests/switches_test.lua KinetixPVPForever [stop|show|-] [1, 2 or 3: one of its
--   parts alone, each a third of the time; or the beginning of a switch's key, for those alone]
local C = dofile("tests/company.lua")("pvp switches")
local Read, check, same, Plain = C.Read, C.check, C.same, C.Plain
local Seen = Read.Seen
local Boxes = dofile("tests/boxes.lua")
local WARSONG, ARATHI, ALTERAC, DARKSPEAR = "Warsong Gulch", "Arathi Basin", "Alterac Valley", "Darkspear Islands"
local TANARIS, HILLSBRAD, WINTERSPRING = 1446, 1424, 1452
local SCHOLO, DEEPS = "run:797", "run:3052"

------------------------------------------------------------------ what comes of it

-- Everything that has come to one, or that his addon has done, since Listen(w), each in words; a card once for as long as it
-- stands.
local ears
local LISTS = { sound = "sounds", writes = "said", emote = "emotes", invites = "invited", asks = "requested", takes = "accepted", looks = "looked" }
local function Listen(w)
    ears = { w = w, notes = {}, from = {}, cards = {} }
    for _, list in pairs(LISTS) do ears.from[list] = #w[list] end
    ears.from.told, ears.from.sent = #w.told, #w.sent
    ears.pin = w.pin
end
local function Note(words) ears.notes[#ears.notes + 1] = words end
local function Hear()
    local w = ears.w
    for kind, list in pairs(LISTS) do
        for i = ears.from[list] + 1, #w[list] do Note(kind .. " " .. Plain(tostring(w[list][i]))) end
        ears.from[list] = #w[list]
    end
    for i = ears.from.told + 1, #w.told do Note("says in " .. w.told[i][2] .. ": " .. Plain(w.told[i][1])) end
    for i = ears.from.sent + 1, #w.sent do
        local its = w.sent[i]
        Note("tells " .. its.how .. " " .. its.text:sub(1, 1))
    end
    ears.from.told, ears.from.sent = #w.told, #w.sent
    if w.pin ~= ears.pin then
        ears.pin = w.pin
        Note("pin")
    end
    -- The line under the zone's name.
    local zone = w.own.Arrivals.Parts().frame
    zone = zone and zone:IsShown() and zone.words:GetText() or ""
    -- The time left to enter, without how much it is.
    local ready = w.own.ReadyTime.Parts()
    ready = ready.frame and ready.frame:IsShown() and ready.bar:IsShown() and ready.bar.text:GetText():gsub("%d+", "N") or ""
    local result = Plain(Read.Card(w))
    for _, its in ipairs({ { "card", Plain(Read.Alert(w)) }, { "result", result }, { "foot", result:match("[^|]*%[Reset%]") },
        { "rank", Plain(Read.Rise(w)) }, { "line", zone }, { "ready", ready } }) do
        local name, words = its[1], its[2]
        words = words ~= "" and words ~= "none" and words or nil
        -- The first words of a card: what stands on it may go on.
        local short = words and (name == "card" and words or words:match("^%s*([^|]+)"):gsub("%s+$", ""))
        if short and ears.cards[name] ~= short then Note(name .. ": " .. short) end
        ears.cards[name] = short
    end
end
local function Pass(net, seconds)
    local step = seconds > 60 and 2 or 0.5
    for _ = 1, math.max(1, math.floor(seconds / step)) do
        C.Pass(net, step)
        if ears then Hear() end
    end
end

------------------------------------------------------------------ the scenes

-- Each: (net, odoba, grim, zul, mortis): what comes to pass, seen by Odoba. before: done first, before he turns anything off.
local Scenes, Before = {}, {}
local function Send(w, text) w.env.C_ChatInfo.SendAddonMessage("KinetixPVP", text, "GUILD") end
local function Press(w) w.click(C.Card(w).chip) end
local function Bosses(w, key) return w.ns.Dungeons.Get(key).bosses end
-- They go through a dungeon or raid, all in the same copy.
local copies = 900
local function Through(net, list, key)
    copies = copies + 1
    for _, w in ipairs(list) do
        w.dungeon(w.ns.Dungeons.Get(key).map, copies)
        w.casts()
    end
    Pass(net, 2)
    for place, boss in ipairs(Bosses(list[1], key)) do
        if not boss.extra then
            Pass(net, 30)
            for _, w in ipairs(list) do w.boss(boss.id > 0 and boss.id or 9000 + place, boss.name, 5) end
        end
    end
    Pass(net, 5)
    for _, w in ipairs(list) do w.out() end
    Pass(net, 8)
end
local function Battle(net, list, field, result, stay)
    if list[2] then
        for _, w in ipairs(list) do w.queue(field, nil, nil, true) end
        Pass(net, 3)
    end
    C.Play(net, list, field, result, nil, stay)
    Pass(net, list[2] and 25 or 8)
end

function Scenes.game(net, odoba) Battle(net, { odoba }, ARATHI, "won") end
function Scenes.run(net, odoba) Through(net, { odoba }, SCHOLO) end
function Scenes.rise(net, odoba)
    odoba.points(14250 - 11210)
    Pass(net, 6)
end
local FIELDS = { ["bg:489"] = WARSONG, ["bg:529"] = ARATHI, ["bg:30"] = ALTERAC, ["bg:2997"] = DARKSPEAR }
for key, name in pairs(FIELDS) do
    Scenes[key] = function(net, _, grim)
        grim.queue(name)
        Pass(net, 8)
    end
end
for key, what in pairs({ world = "world", dungeon = SCHOLO, raid = DEEPS }) do
    Scenes[key] = function(net, _, grim)
        grim.ns.Queue.Look(what)
        Pass(net, 8)
    end
end
-- Both are at the same week of the Field of Honor.
function Before.forweek(_, odoba, grim)
    for _, w in ipairs({ odoba, grim }) do
        for week = 1, 5 do w.game.finished[w.ns.Game.FieldQuest(week)] = true end
        w.game.taken[w.ns.Game.FieldQuest(6)] = { 3, 25 }
    end
end
function Scenes.forweek(net, _, grim)
    grim.ns.Queue.Look("week:6")
    Pass(net, 8)
end
function Scenes.pair(net, odoba, grim)
    odoba.queue(WARSONG)
    Pass(net, 20)
    grim.queue(ARATHI)
    Pass(net, 8)
end
-- One is in a queue already as he begins himself.
function Before.match(net, _, grim, zul)
    net.group({ grim, zul })
    for _, w in ipairs({ grim, zul }) do w.queue(ARATHI, nil, nil, true) end
    Pass(net, 200)
end
function Scenes.match(net, odoba)
    odoba.queue(ARATHI)
    Pass(net, 8)
end
function Scenes.made(net, odoba, grim)
    Scenes.pair(net, odoba, grim)
    Press(grim)
    Pass(net, 3)
    Press(odoba)
    Pass(net, 8)
end
-- The card after the game would have the same line: it is turned off here.
function Before.more(net, odoba, grim, zul)
    net.group({ odoba, grim, zul })
    odoba.ns.Switches.Set({ "card:bg", "own:step" }, false)
end
function Scenes.more(net, odoba, grim, zul)
    local all = { odoba, grim, zul }
    Battle(net, all, WARSONG, "won")
    grim.ns.GroupUp.More()
    Pass(net, 4)
end
function Scenes.room(net, odoba, grim, zul)
    net.group({ grim, zul })
    net.logout(odoba)
    for _, w in ipairs({ grim, zul }) do w.queue(WARSONG, nil, nil, true) end
    ears = nil
    Pass(net, 400)
    local w = net.again(odoba, 600)
    net.login(w)
    Listen(w)
    Pass(net, 25)
end
function Scenes.asks(net, odoba, grim, zul)
    net.group({ odoba, zul })
    Pass(net, 5)
    grim.env.C_ChatInfo.SendAddonMessage("KinetixPVP", "J1", "WHISPER", odoba.full)
    Pass(net, 5)
end

local function Afield(net, where)
    for i, w in ipairs(net.worlds) do
        w.travel(where[i])
        net.zone(w, w.env.GetRealZoneText())
    end
    Pass(net, 30)
end
function Before.fight(net) Afield(net, { HILLSBRAD, TANARIS, WINTERSPRING, WINTERSPRING }) end
Before.help, Before.offer, Before.comes, Before.pin = Before.fight, Before.fight, Before.fight, Before.fight
function Scenes.fight(net, _, grim)
    for _ = 1, 2 do
        grim.kill()
        Pass(net, 2)
    end
    Pass(net, 4)
end
function Scenes.help(net, _, grim)
    grim.ns.WorldFights.Call()
    Pass(net, 5)
end
function Scenes.offer(net, odoba)
    for _ = 1, 2 do
        odoba.die("player")
        Pass(net, 10)
    end
end
function Scenes.comes(net, odoba, grim)
    odoba.ns.WorldFights.Call()
    Pass(net, 5)
    Press(grim)
    Pass(net, 8)
end
function Scenes.pin(net, odoba, grim)
    grim.ns.WorldFights.Call()
    Pass(net, 5)
    Press(odoba)
    Pass(net, 5)
end

-- What others tell.
local function Place(w, key)
    for place, its in ipairs(w.ns.Attunements.LIST) do if its.news and (not key or its.key == key) then return place end end
end
local TELLS = { rank = "E1;r;10", exalted = "E1;x;889", run = "E1;s;10", raid = "E1;d;838",
    legend = function(w) return ("E1;c;%d;4"):format(w.ns.Challenges.Get("best").number) end,
    key = function(w) return "E1;k;" .. Place(w) end }
for kind, text in pairs(TELLS) do
    Scenes["news:" .. kind] = function(net, odoba, grim)
        Send(grim, type(text) == "string" and text or text(odoba))
        Pass(net, 6)
    end
end

-- His own.
function Scenes.step(net, odoba)
    odoba.ns.News.Feat(odoba.ns.Challenges.Get("best"), 2)
    Pass(net, 6)
end
function Scenes.mile(net, odoba)
    local feat = odoba.ns.Challenges.Get("world")
    odoba.ns.News.Feat(feat, #feat.steps)
    Pass(net, 6)
end
function Scenes.week(net, odoba, grim)
    grim.env.C_ChatInfo.SendAddonMessage("KinetixPVP", "T1;0;8;12;25", "GUILD")
    Pass(net, 2)
    odoba.ns.Alerts.Week(8)
    Pass(net, 6)
end
function Scenes.out(net, odoba)
    for _, name in ipairs({ "Grimtusk Madeup", "Zulgar Madeup" }) do odoba.ns.char.people[name].version = "3.9.0" end
    odoba.ns.NewVersion.Heard()
    Pass(net, 6)
    net.logout(odoba)
    local w = net.again(odoba, 600)
    net.login(w)
    local notes = ears.notes
    Listen(w)
    ears.notes = notes
    Pass(net, 45)
end

-- His lines in the guild's chat.
function Scenes.exalted(net, odoba)
    odoba.game.reputation[889] = { 42010, 8, 42000, 42999 }
    odoba.fire("UPDATE_FACTION")
    Pass(net, 8)
end
function Before.exalted(net, odoba)
    odoba.game.reputation[889] = { 21010, 7, 21000, 42000 }
    odoba.fire("UPDATE_FACTION")
    Pass(net, 5)
end
function Before.run(net, odoba)
    for i = 1, 4 do C.Played(odoba, 86400 - i * 3600, 529, "won") end
    odoba.ns.Changed()
    Pass(net, 4)
end
Scenes["five"] = Scenes.game
Before["five"], Before.run = Before.run, nil
function Scenes.legend(net, odoba)
    odoba.ns.News.Feat(odoba.ns.Challenges.Get("best"), 4)
    Pass(net, 6)
end
function Scenes.key(net, odoba)
    odoba.game.items = { [16309] = 1 }
    odoba.fire("BAG_UPDATE_DELAYED")
    Pass(net, 6)
end
function Before.raidfirst(net) for _, w in ipairs(net.worlds) do w.game.stats[1197] = "12" end Pass(net, 5) end
function Scenes.raidfirst(net, odoba)
    odoba.dungeon(249)
    odoba.casts()
    Pass(net, 5)
    odoba.boss(1084, "Onyxia", 5)
    odoba.game.stats[odoba.ns.Dungeons.Get("run:838").count] = "1"
    Pass(net, 10)
    odoba.out()
    Pass(net, 8)
end
-- A group of the guild is three of it. Grimtusk, the first of them by name, says no such lines.
function Before.guildwin(net, odoba, grim, zul)
    net.group({ odoba, grim, zul })
    grim.ns.Switches.Set({ "post:wins", "post:clears" }, false)
end
function Scenes.guildwin(net, odoba, grim, zul) Battle(net, { odoba, grim, zul }, ARATHI, "won") end
Before.guildrun = Before.guildwin
function Scenes.guildrun(net, odoba, grim, zul)
    Through(net, { odoba, grim, zul }, SCHOLO)
    Pass(net, 8)
end

-- What is done by itself.
Scenes.accept = Scenes.made
Scenes.invite = Scenes.comes
Before.invite = Before.comes
function Scenes.look(net, odoba)
    odoba.game.inspect = { ["Velka Madeup"] = { items = { [1] = 16963, [16] = 19334 }, suffix = {}, rank = 10, points = 300, kills = 4321 } }
    odoba.joins({ { name = "Velka Madeup", class = "PRIEST", guid = "Player-7-Velka" } }, true)
    odoba.queue(WARSONG, nil, nil, true)
    Pass(net, 15)
end

-- A macro he made here, as he has gone up a level: what is in it by then.
function Before.macros(net, odoba)
    odoba.game.level, odoba.game.bags = 12, {}
    local made
    for _, list in ipairs({ odoba.ns.MacroMaker.List(true) }) do
        for _, its in ipairs(list) do if its.name == "Healing potion" then made = its end end
    end
    odoba.ns.MacroMaker.Ready(made)
    Pass(net, 1)
end
function Scenes.macros(net, odoba)
    odoba.game.level = 21
    odoba.fire("PLAYER_LEVEL_UP", 21)
    Pass(net, 6)
    Note("macro Healing potion: " .. odoba.game.macros.own[1].body:match("[^\n]+$"))
end
-- The window opened, a page picked in the menu, and closed.
function Scenes.window(net, odoba)
    odoba.ns.Page("summary")
    if odoba.ns.IsOpen() then odoba.ns.Toggle() end
    Pass(net, 1)
    Listen(odoba)
    odoba.ns.Toggle()
    Pass(net, 1)
    Seen(odoba).Click("History")
    Pass(net, 1)
    odoba.ns.Toggle()
    Pass(net, 1)
end

-- What is written down: the last lines of the notes.
local function Written(w)
    local ns, keys = w.ns, {}
    for _, entry in ipairs(ns.char.log) do keys[#keys + 1] = entry.key end
    table.sort(keys)
    Note(("log: %s; %d duels; %d runs; %d players"):format(table.concat(keys, " "), #ns.char.duels, #ns.char.runs, #ns.char.met))
end
Before.places = function(net) Afield(net, { TANARIS, HILLSBRAD, WINTERSPRING, WINTERSPRING }) end
function Scenes.places(net, odoba)
    odoba.kill(2)
    Pass(net, 5)
    Written(odoba)
end
function Scenes.duel(net, odoba)
    odoba.duel("won", { name = "Hexla Otherplace", class = "DRUID", race = 6, level = 60 })
    Pass(net, 5)
    Written(odoba)
end
function Scenes.runs(net, odoba)
    Through(net, { odoba }, SCHOLO)
    Written(odoba)
end
Before.met = Before.guildwin
function Scenes.met(net, odoba, grim, zul)
    Battle(net, { odoba, grim, zul }, ARATHI, "won")
    Written(odoba)
end

function Scenes.zoned(net, odoba)
    odoba.dungeon(odoba.ns.Dungeons.Get(SCHOLO).map)
    Pass(net, 3)
end
function Scenes.turn(net, odoba)
    odoba.queue(ARATHI, "confirm")
    Pass(net, 1)
    local bar = odoba.own.ReadyTime.Parts().frame
    if bar then bar.scripts.OnUpdate(bar, 0.1) end
    Pass(net, 2)
end
function Scenes.late(net, odoba)
    odoba.queue(ARATHI, "active")
    odoba.travel(529)
    odoba.game.state, odoba.game.lasted = 3, 600
    Pass(net, 5)
end

------------------------------------------------------------------ a scene played, and what is gone

local VERSION
local function Play(name, off)
    local net, odoba, grim, zul, mortis = C.Guild()
    ears, VERSION = nil, odoba.ns.VERSION
    if type(off) == "function" then off = off(odoba) end
    if Before[name] then Before[name](net, odoba, grim, zul, mortis) end
    if off then odoba.ns.Switches.Set(off, false) end
    Pass(net, 5)
    Listen(odoba)
    Scenes[name](net, odoba, grim, zul, mortis)
    C.Fine(net, name .. ", " .. tostring(type(off) == "table" and #off or off) .. " off")
    return ears.notes
end
-- What the one list has more than the other, in its order.
local function Less(a, b)
    local many, list = {}, {}
    for _, words in ipairs(b) do many[words] = (many[words] or 0) + 1 end
    for _, words in ipairs(a) do
        if (many[words] or 0) > 0 then many[words] = many[words] - 1 else list[#list + 1] = words end
    end
    return table.concat(list, " / ")
end
-- A switch, the scene it counts in, what is gone with it off, and what comes instead.
local TOAST, ASK, LEGEND = "sound 79739 / ", "sound 8960 / ", "sound 63971 / "
local CASES = {
    { "in:run", "zoned", "line: New instance" }, { "in:bg", "late", "line: Game in progress" },
    { "in:time", "turn", "ready: N seconds left to enter" },
    { "card:bg", "game", "result: Victory / Arathi Basin", TOAST .. "card: A win on top of the scoreboard | Challenge | Step 1 of 5" },
    { "card:run", "run", "result: Cleared / Scholomance / foot: Reset all instances [Reset]" },
    { "reset", "run", "foot: Reset all instances [Reset]" },
    { "rise", "rise", "sound 77003 / rank: Rank 10" },
    { "emote:bg", "game", "emote CHEER" },
    { "bg:489", "bg:489", TOAST .. "card: Grimtusk | queued for | Warsong Gulch | [Ask to join]" },
    { "bg:529", "bg:529", TOAST .. "card: Grimtusk | queued for | Arathi Basin | [Ask to join]" },
    { "bg:30", "bg:30", TOAST .. "card: Grimtusk | queued for | Alterac Valley | [Ask to join]" },
    { "bg:2997", "bg:2997", TOAST .. "card: Grimtusk | queued for | Darkspear Islands | [Ask to join]" },
    { "world", "world", TOAST .. "card: Grimtusk | is up for | World PVP | [Invite]" },
    { "dungeon", "dungeon", TOAST .. "card: Grimtusk | is up as damage for | Scholomance | [Invite]" },
    { "raid", "raid", TOAST .. "card: Grimtusk | is up as damage for | The Barrow Deeps | [Invite]" },
    { "week", "forweek", TOAST .. "card: Grimtusk | is up for | Field of Honor: Week 6 | [Invite]" },
    -- Without the question there is the ordinary alert.
    { "pair", "pair", "card: Grimtusk | is playing alone too | Arathi Basin | [Group up]",
        "card: Grimtusk | queued for | Arathi Basin | [Group up]" },
    { "match", "match", TOAST .. "card: Grimtusk +1 | queued for | Arathi Basin | [Ask to join]" },
    { "made", "made", TOAST .. "card: Grimtusk | is in your group now | Grimtusk queues the group" },
    { "more", "more", TOAST .. "card: Grimtusk | is in for one more | 1 of 3 so far | [One more]" },
    { "room", "room", TOAST .. "card: Grimtusk +1 | queued for | Warsong Gulch | [Ask to join]" },
    { "asks", "asks", ASK .. "card: Grimtusk | asks to join your group | [Invite]" },
    { "fight", "fight", TOAST .. "card: Grimtusk | is fighting in | Tanaris | [Invite]" },
    { "help", "help", ASK .. "card: Grimtusk | calls for help in | Tanaris | [On my way]" },
    { "offer", "offer", TOAST .. "card: Need help? | You were killed twice in | Hillsbrad Foothills | [Call for help]" },
    { "comes", "comes", TOAST .. "card: Grimtusk | is on the way to you in | Hillsbrad Foothills" },
    { "news:rank", "news:rank", TOAST .. "card: Grimtusk | reached | Champion (Rank 10) | [Grats]" },
    { "news:exalted", "news:exalted", TOAST .. "card: Grimtusk | reached Exalted with | Warsong Gulch | [Grats]" },
    { "news:run", "news:run", TOAST .. "card: Grimtusk | reached | 10 wins in a row | [Grats]" },
    { "news:legend", "news:legend", LEGEND .. "card: Grimtusk | Legendary challenge | 30 killing blows in one game | [Grats]!" },
    { "news:key", "news:key", TOAST .. "card: Grimtusk | is attuned to | Onyxia's Lair | [Grats]" },
    { "news:raid", "news:raid", TOAST .. "card: Grimtusk | cleared for the first time | Onyxia's Lair | [Grats]" },
    { "own:step", "step", TOAST .. "card: 15 killing blows in one game | Challenge | Step 2 of 5" },
    { "own:mile", "mile", TOAST .. "card: 5,000 world kills | Milestone | Step 5 of 5" },
    { "own:week", "week", TOAST .. "card: Grimtusk | is on it too | Kill 25 players in the Battle Ring | [Invite]" },
    { "own:out", "out", TOAST .. "card: Version 3.9.0 is out | KinetixPVPForever | You have " .. "%s" .. " | [Get it] / writes "
        .. "KinetixPVPForever: version 3.9.0 is out, you have %s. Type /kpp to get it." },
    { "sound:alert", "bg:489", "sound 79739" }, { "sound:ask", "asks", "sound 8960" }, { "sound:rank", "rise", "sound 77003" },
    { "sound:click", "window", "sound 839 / sound 841 / sound 840" },
    { "post:rank", "rise", "says in GUILD: Reached Champion (Rank 10)!" },
    { "post:exalted", "exalted", "says in GUILD: Reached Exalted with Faction 889!" },
    { "post:run", "five", "says in GUILD: Won 5 battlegrounds in a row!" },
    { "post:legend", "legend", "says in GUILD: Legendary challenge done: 30 killing blows in one game!" },
    { "post:key", "key", "says in GUILD: Attuned to Onyxia's Lair!" },
    { "post:raid", "raidfirst", "says in GUILD: Cleared Onyxia's Lair for the first time!" },
    { "post:wins", "guildwin", "says in GUILD: Won Arathi Basin with Grimtusk and Zulgar! / tells GUILD D" },
    { "post:clears", "guildrun", "says in GUILD: Cleared Scholomance in 7 minutes with Grimtusk and Zulgar! / tells GUILD D" },
    -- The game asks him instead, and his addon leaves the answer to him.
    { "auto:accept", "accept", TOAST .. "takes Grimtusk / card: Grimtusk | is in your group now | Grimtusk queues the group / tells GUILD Q",
        "card: Grimtusk | wants to group up | Arathi Basin | (Asked)" },
    { "auto:invite", "invite", "invites Grimtusk / card: Grimtusk | is on the way to you in | Hillsbrad Foothills / tells GUILD Q",
        "card: Grimtusk | is on the way to you in | Hillsbrad Foothills | [Invite]" },
    { "auto:pin", "pin", "pin / card: Grimtusk | calls for help in | Pinned on your map | (On your way)",
        "card: Grimtusk | calls for help in | Tanaris | (On your way)" },
    { "auto:look", "look", "looks Velka" },
    { "auto:macros", "macros", "macro Healing potion: /use Greater Healing Potion", "macro Healing potion: /use Healing Potion" },
    { "log:world", "places", "log: zone:1446; 0 duels; 0 runs; 0 players", "log: zone:?; 0 duels; 0 runs; 0 players" },
    { "log:duels", "duel", "log: ; 1 duels; 0 runs; 0 players", "log: ; 0 duels; 0 runs; 0 players" },
    { "log:runs", "runs", "line: New instance / " .. LEGEND
        .. "says in GUILD: Legendary challenge done: A level 60 dungeon cleared alone! / "
        .. "tells GUILD E / card: A level 60 dungeon cleared alone | Legendary challenge | Step 1 of 5! / tells GUILD R / "
        .. "result: Cleared / Scholomance / foot: Reset all instances [Reset] / log: ; 0 duels; 1 runs; 0 players",
        "log: ; 0 duels; 0 runs; 0 players" },
    -- Without the names nobody knows who of the guild was in it.
    { "log:players", "met", "says in GUILD: Won Arathi Basin with Grimtusk and Zulgar! / tells GUILD D / log: bg:529; 0 duels; "
        .. "0 runs; 2 players",
        "log: bg:529; 0 duels; 0 runs; 0 players" },
}
-- In no order of their own where two come at once.
local function Sorted(words)
    local list = {}
    for one in (words .. " / "):gmatch("(.-) / ") do list[#list + 1] = one end
    table.sort(list)
    return table.concat(list, " / ")
end
local plays, part, seen = {}, tonumber(arg[3]), {}
local only = not part and arg[3] or nil
for _, its in ipairs(CASES) do seen[its[1]] = true end
for _, its in ipairs(part and part ~= 1 and {} or CASES) do if not only or its[1]:find(only) then
    local key, scene = its[1], its[2]
    plays[scene] = plays[scene] or Play(scene)
    local off = Play(scene, key)
    local gone, more = Less(plays[scene], off), Less(off, plays[scene])
    if arg[2] == "show" then print(("%s (%s)\n   gone %s\n   more %s"):format(key, scene, gone, more)) end
    same(Sorted(gone), Sorted(((its[3] or ""):gsub("%%s", VERSION))), key .. ", what is gone")
    same(Sorted(more), Sorted(its[4] or ""), key .. ", what comes instead")
end end

------------------------------------------------------------------ all of them off

-- Nothing comes up, sounds, is said, is done or is written down, whatever comes to pass; he hears of no one either way:
-- what the others' addons tell reaches his all the same. Without the sharing his addon tells nobody anything.
local function Keys(w, but)
    local list = {}
    for _, key in ipairs(w.ns.Switches.Keys()) do
        if key ~= "minimal" and not (but and key:find(but)) then list[#list + 1] = key end
    end
    return list
end
local ALONE = { "game", "run", "rise", "bg:489", "world", "dungeon", "raid", "forweek", "pair", "more", "room", "asks", "fight", "help", "offer",
    "news:rank", "news:exalted", "news:run", "news:legend", "news:key", "news:raid", "step", "mile", "week", "out", "exalted", "five",
    "legend", "key", "raidfirst", "guildwin", "guildrun", "look", "places", "duel", "runs", "met" }
for _, scene in ipairs((only or part and part ~= 2) and {} or ALONE) do
    local list = Play(scene, function(w) return Keys(w, "^[st][he][al][rl]") end)
    local some = {}
    for _, words in ipairs(list) do
        if not words:find("^tells ") and not words:find("^log: [%l:%d?]*; 0 duels; 0 runs; 0 players$") then some[#some + 1] = words end
    end
    same(table.concat(some, " / "), "", "all off but the sharing, " .. scene)
end
for _, scene in ipairs((only or part and part ~= 2) and {} or { "game", "run", "rise", "raidfirst", "guildwin", "offer" }) do
    local list = Play(scene, Keys)
    local some = {}
    -- Who asks him is told to forget him.
    for _, words in ipairs(list) do
        if not words:find("^log: ") and words ~= "tells WHISPER F" then some[#some + 1] = words end
    end
    same(table.concat(some, " / "), "", "all off, " .. scene)
end

if only or part and part ~= 3 then return C.Done() end

------------------------------------------------------------------ what others see

-- What Grimtusk's addon knows of Odoba.
local function Known(grim)
    local ns, name, words = grim.ns, "Odoba Madeup", {}
    local its = ns.char.people[name] or {}
    if its.points then words[#words + 1] = "rank" end
    if its.items and next(its.items) then words[#words + 1] = "gear" end
    local group = ns.Queue.Group(name)
    if group and group.state ~= "online" then words[#words + 1] = "queue" end
    if ns.WorldFights.Of(name) then words[#words + 1] = "fight" end
    if its.feats and next(its.feats) then words[#words + 1] = "feats" end
    if its.pve and next(its.pve.raids or {}) then words[#words + 1] = "runs" end
    return table.concat(words, " ")
end
do
    local net, odoba, grim = C.Guild(function(_, w)
        w.game.worn = C.GEAR
        w.game.stats = { [588] = "4,000", [1197] = "12", [w.ns.Dungeons.Get("run:838").count] = "3" }
    end)
    for _, w in ipairs(net.worlds) do w.travel(TANARIS) end
    odoba.queue(WARSONG)
    for _ = 1, 3 do odoba.kill() end
    C.Pass(net, 70)
    same(Known(grim), "rank gear queue fight feats runs", "all of it")
    for _, its in ipairs({ "rank", "gear", "queue", "fight", "feats", "runs" }) do
        local rest = ("rank gear queue fight feats runs"):gsub(its .. " ?", ""):gsub(" $", "")
        seen["tell:" .. its] = true
        odoba.ns.Switches.Set("tell:" .. its, false)
        C.Pass(net, 20)
        same(Known(grim), rest, "all but " .. its)
        odoba.kill()
        C.Pass(net, 65)
        same(Known(grim), rest, "still all but " .. its)
        odoba.ns.Switches.Set("tell:" .. its, true)
        C.Pass(net, 65)
        same(Known(grim), "rank gear queue fight feats runs", its .. " again")
    end
    -- With nobody of the guild: his line there is gone; and all of it comes back.
    seen["share:guild"] = true
    odoba.ns.Switches.Set("share:guild", false)
    C.Pass(net, 20)
    same(tostring(grim.ns.char.people["Odoba Madeup"]) .. " " .. Known(grim), "nil ", "the guild left out")
    odoba.kill()
    C.Pass(net, 65)
    same(tostring(grim.ns.char.people["Odoba Madeup"]) .. " " .. Known(grim), "nil ", "and stays so")
    odoba.ns.Switches.Set("share:guild", true)
    C.Pass(net, 70)
    same(Known(grim), "rank gear queue fight feats runs", "the guild again")
    C.Fine(net, "what others see")
end
-- The same of a friend.
do
    local net = C.Network()
    local odoba = net.add("Odoba", { total = 11210, class = "WARRIOR", raceID = 2 }, false)
    local mortis = net.add("Mortis", { total = 0, class = "MAGE", raceID = 5 }, false)
    net.friends(odoba, mortis)
    for _, w in ipairs(net.worlds) do net.login(w) end
    C.Pass(net, 20)
    local function Knows() return tostring(mortis.ns.char.people["Odoba Madeup"] ~= nil) end
    same(Knows(), "true", "friends")
    seen["share:friends"] = true
    odoba.ns.Switches.Set("share:friends", false)
    C.Pass(net, 20)
    same(Knows(), "false", "not with friends")
    odoba.ns.Switches.Set("share:friends", true)
    C.Pass(net, 70)
    same(Knows(), "true", "with friends again")
    C.Fine(net, "a friend")
end

------------------------------------------------------------------ the window, the menu and the minimap's button

-- The tabs and the menu's words, by the keys of their pages; the one in view in brackets.
local function Menu(w, lit)
    local at, keys = Seen(w), {}
    for key, name in pairs(w.ns.W.PAGES) do keys[name] = key end
    local words = (at.Tabs() .. ", " .. at.Menu()):gsub("[^,%[%]]+", function(word)
        word = word:gsub("^ ", "")
        return " " .. (keys[word] or word)
    end)
    words = words:gsub("[, ]+", " "):gsub("^ ", ""):gsub("%[ ", "[")
    return lit and words or (words:gsub("[%[%]]", ""))
end
do
    local net, odoba, grim, zul = C.Guild()
    local ns = odoba.ns
    local function Turn(key, on)
        seen[key] = true
        ns.Switches.Set(key, on)
        ns.Redraw()
        C.Pass(net, 1)
    end
    local function Number() local many = odoba.env.KinetixPVPForeverMinimapButton.many return many.shown and many.many.text or "none" end
    local function Beside() return Seen(odoba).Menu():match("Groups%]?, (%d+)") or "none" end
    ns.Page("summary")
    local PVP = "PVP PVE summary history ranks career challenges people groups gear macros settings"
    same(Menu(odoba), PVP, "the menu")
    for _, key in ipairs({ "history", "ranks", "career", "challenges", "people", "groups", "gear", "macros" }) do
        Turn("page:" .. key, false)
        same(Menu(odoba), (PVP:gsub(" " .. key, "")), "without " .. key)
        -- Opened from somewhere else it is there all the same, and stands in the menu for as long.
        ns.Page(key)
        same(Menu(odoba) .. " " .. tostring(ns.InView()), PVP .. " " .. key, "opened all the same: " .. key)
        check(Menu(odoba, true):find("[" .. key .. "]", 1, true) ~= nil, "and its word is the lit one: " .. key)
        ns.Page("summary")
        Turn("page:" .. key, true)
        same(Menu(odoba), PVP, "with it again")
    end
    Seen(odoba).Click("PVE")
    same(Menu(odoba, true), "PVP [PVE] [summary] history attune career challenges people groups gear macros settings", "the other tab")
    Turn("page:attune", false)
    same(Menu(odoba), "PVP PVE summary history career challenges people groups gear macros settings", "without Attunements")
    Turn("page:attune", true)
    Turn("page:pve", false)
    same(Menu(odoba) .. " " .. ns.Menu.Side(), "summary history ranks career challenges people groups gear macros settings pvp", "PVP alone")
    Turn("page:pvp", false)
    same(Menu(odoba) .. " " .. ns.Menu.Side(), "summary history attune career challenges people groups gear macros settings pve",
        "one of them always stays: PVE alone")
    Turn("page:pvp", true)
    same(Seen(odoba).Tabs(), "PVP, [PVE]", "both again")
    Seen(odoba).Click("PVP")
    -- How many groups there are.
    net.group({ grim, zul })
    for _, w in ipairs({ grim, zul }) do w.queue(WARSONG, nil, nil, true) end
    C.Pass(net, 8)
    ns.Redraw()
    same(Beside() .. " " .. Number(), "1 1", "in the menu, and on the button")
    ns.Menu.Turned("pve")
    ns.Redraw()
    same(Seen(odoba).Tabs() .. " " .. Beside(), "PVP, 1, [PVE] none", "from the other tab it is seen on this one")
    ns.Menu.Turned("pvp")
    ns.Redraw()
    Turn("badge", false)
    same(Beside() .. " " .. Number(), "none 1", "not in the menu")
    Turn("badge", true)
    Turn("count", false)
    same(Beside() .. " " .. Number(), "1 none", "not on the button")
    Turn("count", true)
    same(Beside() .. " " .. Number(), "1 1", "both again")
    -- And how many are up for each battleground, on its picture in the Summary.
    local function Up() return Seen(odoba).Right():match("[^\n]*Warsong[^\n]*") end
    same(Up(), "1 | Warsong | Not played", "beside Warsong")
    Turn("numbers", false)
    same(Up() .. " # " .. Beside(), "Warsong | Not played # 1", "not there, in the menu all the same")
    Turn("numbers", true)
    same(Up(), "1 | Warsong | Not played", "there again")
    Turn("button", false)
    same(odoba.env.KinetixPVPForeverMinimapButton.shown, false, "no button")
    Turn("button", true)
    same(odoba.env.KinetixPVPForeverMinimapButton.shown, true, "the button")
    Turn("minimal", true)
    same(ns.Minimal(), true, "the minimal view")
    Turn("minimal", false)
    same(ns.Minimal(), false, "as it was")
    -- What his character does as the window opens.
    ns.Toggle()
    Battle(net, { odoba }, ARATHI, "won")
    Turn("react", false)
    same(ns.Moves.Next(), nil, "no move")
    Turn("react", true)
    same((ns.Moves.Next() or {}).result, "won", "his move")
    C.Fine(net, "the window")
end

------------------------------------------------------------------ the page: each with its words, and found by them

do
    local net, odoba = C.Guild()
    local ns = odoba.ns
    local W, S = ns.W, ns.Switches
    ns.Page("settings")
    -- What is found, by the names; of the other tab's only how many there are is said.
    local function Look(words, side)
        if side and ns.Menu.Side() ~= side then
            ns.Menu.Turned(side)
            ns.Redraw()
        end
        Seen.Search(odoba, words)
        local list = {}
        for line in Seen.Whole(odoba):gmatch("[^\n]+") do list[#list + 1] = line:match("^(.-) | ") or line end
        return list
    end
    local function Has(list, key) for _, one in ipairs(list) do if one == key then return true end end return false end
    local names = {}
    for _, group in ipairs(S.GROUPS) do
        check(W.SWITCH_GROUPS[group.key] ~= nil, "no name for the group " .. group.key)
        for _, some in ipairs(S.Parts(group)) do
            for _, key in ipairs(some) do
                local its = W.SWITCHES[key] or {}
                local own = key:find("^bg:") or key:find("^club:") or key == "version"
                check(own or its[1] ~= nil, "no name: " .. key)
                check(own or its[2] ~= nil or its.tip ~= nil or key == "size" or key:find("^post:"), "nothing said of " .. key)
                if its[1] then
                    check(not names[group.key .. its[1]], "twice in one group: " .. its[1])
                    names[group.key .. its[1]] = true
                    local side = its.half or "pvp"
                    if key ~= "size" then check(Has(Look(its[1], side), its[1]), "not found by its name: " .. its[1]) end
                    -- By each word it has besides; and by the beginning of one.
                    for word in (its.find or ""):gmatch("%S+") do
                        if key ~= "size" and #word > 2 then
                            check(Has(Look(word:sub(1, 4), side), its[1]), "not found by " .. word .. ": " .. key)
                        end
                    end
                end
            end
        end
    end
    -- Nothing found; a click on the place of one leads there, its row lit, the field empty.
    same(table.concat(Look("zzz", "pvp"), ", "), "Nothing found. Try: sound, card, minimap", "nothing of that name")
    same(table.concat(Look("minimap"), ", "), "Minimap button, Number on the button", "two of them")
    Seen(odoba).Click("Window", 2)
    C.Pass(net, 0.3)
    local here = ns.Menu.At().here
    same(("%s %s %s"):format(here.part, here.group, here.lit), "addon window button", "led there")
    same(tostring(here.sought) .. " " .. ns.Column.Parts().field:GetText(), "nil ", "and the search is over")
    -- What is about the other tab alone is only counted, and a click leads over.
    same(table.concat(Look("Attunements"), ", "), "PVE, 4 more under PVE ›", "of the other tab")
    Seen(odoba).Click("4 more under PVE ›")
    same(ns.Menu.Side() .. " " .. Seen.Whole(odoba), "pve Attunements | Pages\nAttunements and keys | News\nAttunements and keys | Guild "
        .. "chat\nPVE | Pages\nDungeons and raids | Sharing", "over there")
    local at = C.Places(odoba)
    same(table.concat(at.wrong, "; ") .. table.concat(at.cut, "; "), "", "nothing out of place on the page")
    C.Fine(net, "the search")
end

-- What a search finds stands in the same order each time: those whose name has it, of the addon's own and then of the game's;
-- then those where it is in what they do.
do
    local w = C.World(C.addonDir, { game = { class = "WARRIOR", level = 60 } }).load().ready()
    w.ns.Page("settings", "pvp")
    Seen.Search(w, "name")
    same(Seen.Whole(w), "Enemy names | Game: Targeting\nNew or running battleground | Zoning in and out\nReport a problem | About\n"
        .. "Always show | Game: Nameplates\nClass colors | Game: Nameplates\nPets and totems | Game: Nameplates\nCast bars | Game: "
        .. "Nameplates\nFlash when targeted | Game: Nameplates\n2 more under PVE ›", "found for \"name\"")
end

-- Which of them stand on one of the two tabs alone, as they are about nothing else; all others stand on both. A heading over
-- some of them only where some stand under it, and a group only on a tab where it has something.
do
    local OF_ONE = {}
    for tab, keys in pairs({ pvp = "page:ranks in:bg in:time card:bg rise emote:bg bg:489 world bg:529 bg:30 bg:2997 week fight help offer "
        .. "comes news:rank news:exalted news:run own:week sound:rank post:rank post:exalted post:run post:wins tell:rank tell:fight "
        .. "auto:invite auto:pin log:world log:duels", pve = "page:attune in:run card:run reset dungeon raid news:key news:raid post:key "
        .. "post:raid post:clears tell:runs log:runs" }) do
        for key in keys:gmatch("%S+") do OF_ONE[key] = tab end
    end
    local _, odoba = C.Guild()
    local ns, known = odoba.ns, {}
    for _, tab in ipairs({ "pvp", "pve" }) do
        for _, group in ipairs(ns.Switches.GROUPS) do
            local keys, some = ns.Switches.Keys(group), group.key == "about"
            for _, key in ipairs(keys) do some = some or (OF_ONE[key] or tab) == tab end
            ns.Page("settings", tab, { part = "addon", group = group.key })
            ns.Redraw()
            local list, there = Boxes.List(odoba), {}
            for word in (list .. ", "):gmatch("(.-), ") do there[word:gsub("^%[(.*)%]$", "%1")] = true end
            check(group.key == "about" or not (list .. ", =="):find("== [^,|]+, =="), "a heading with nothing under it: " .. list)
            for _, key in ipairs(some and keys or {}) do
                known[key] = true
                if not key:find("^club:") then
                    same(there[Boxes.Name(odoba, key)] == true, (OF_ONE[key] or tab) == tab, key .. " on the tab " .. tab)
                end
            end
            same(Seen(odoba).Has(ns.W.SWITCH_GROUPS[group.key][1] or ""), some, "the group " .. group.key .. " on the tab " .. tab)
        end
    end
    for key in pairs(OF_ONE) do check(known[key], "no switch any more: " .. key) end
end

------------------------------------------------------------------ back to how they came

do
    local net, odoba = C.Guild()
    local ns = odoba.ns
    ns.Page("settings")
    same(Seen(odoba).Has("Defaults"), false, "nothing to put back")
    ns.Switches.Set({ "bg:489", "sound:click", "page:pve", "news:rank" }, false)
    ns.Switches.Set("minimal", true)
    ns.db.spot = { 100, 200 }
    ns.Redraw()
    Seen(odoba).Click("Defaults")
    local words = Read.Asked(odoba)
    check(words:find("Put 6 settings back?", 1, true) ~= nil, "the question: " .. words)
    for _, name in ipairs({ "Warsong", "Clicks", "PVE", "New ranks", "Minimal view", "Card position" }) do
        check(words:find(name, 1, true) ~= nil, "the question names " .. name .. ": " .. words)
    end
    same(#ns.Switches.Changed(), 6, "not before he says so")
    -- Of each switch turned off by itself: it is one that changed, and comes back.
    ns.Switches.Reset()
    same(#ns.Switches.Changed() .. " " .. tostring(ns.db.spot), "0 nil", "as they came")
    for _, key in ipairs(ns.Switches.Keys()) do
        ns.Switches.Set(key, key == "minimal")
        same(table.concat(ns.Switches.Changed(), " "), key, "changed: " .. key)
        ns.Switches.Reset()
        same(#ns.Switches.Changed(), 0, "back: " .. key)
    end
    -- A whole group, and again: what was off in it before stays off.
    ns.Switches.Set("bg:30", false)
    local group = ns.Switches.Group("bg:30")
    ns.Switches.Turn(group)
    same((ns.Switches.Many(group)), 0, "all of a group off")
    ns.Switches.Turn(group)
    same(table.concat(ns.Switches.Changed(), " "), "bg:30", "and on again, but the one that was off")
    C.Fine(net, "back")
end

------------------------------------------------------------------ where the cards come up

do
    local net, odoba, grim = C.Guild()
    local ns = odoba.ns
    -- Where they all stand: by the middle of their top from the screen's, to the right and down.
    local function At(w)
        local at
        for _, frame in ipairs(w.ns.CardSpot.Parts().frames) do
            local p = frame.points[1]
            local its = ("%s %s %d %d"):format(p[1], p[3], p[4], -p[5])
            same(at or its, its, "all of them in one place")
            at = its
        end
        return at
    end
    local function Kept(w) return w.ns.db.spot and table.concat(w.ns.db.spot, " ") or "none" end
    grim.queue(WARSONG)
    C.Pass(net, 8)
    same(At(odoba), "TOP TOP 0 14", "in the middle of the top, as a card comes up")
    -- The button in its row on the page Settings.
    local function Button()
        local at = Boxes.Open(odoba, "place")
        return at.Row("Card position | Move it") and "Move it"
    end
    same(Button(), "Move it", "on the page Settings")
    Seen(odoba).Click("Move it")
    local sample = ns.CardSpot.Parts().sample
    same(tostring(ns.CardSpot.Moving()) .. " " .. tostring(Seen(odoba).Has("Done")) .. " " .. tostring(sample.reset.shown), "true true false",
        "a sample to drag")
    odoba.drag(sample, -300, -200)
    same(Kept(odoba) .. " / " .. At(odoba), "-300 214 / TOP TOP -300 214", "dragged to the left and down")
    same(sample.reset.shown, true, "it can be put back")
    C.Pass(net, 60)
    Battle(net, { odoba }, ARATHI, "won")
    same(#odoba.ns.CardSpot.Parts().frames .. " " .. At(odoba), "2 TOP TOP -300 214", "the result comes up there too")
    ns.ResultCard.Off()
    if not ns.IsOpen() then ns.Page("settings") end
    if not ns.CardSpot.Moving() then ns.CardSpot.Move(true) end
    odoba.drag(sample, 290, 0)
    same(Kept(odoba) .. " / " .. At(odoba), "0 214 / TOP TOP 0 214", "near the middle: in the middle")
    odoba.drag(sample, 0, -5000)
    same(Kept(odoba), "0 " .. math.floor(odoba.env.UIParent:GetHeight() - sample:GetHeight() + 0.5), "never off the screen")
    odoba.click(sample.reset)
    same(Kept(odoba) .. " / " .. At(odoba) .. " " .. tostring(sample.reset.shown), "none / TOP TOP 0 14 false", "as they came")
    odoba.drag(sample, 6, -9)
    same(Kept(odoba), "none", "near where they come up: there")
    odoba.drag(sample, 200, -40)
    odoba.click(sample.done)
    same(tostring(ns.CardSpot.Moving()) .. " " .. Button(), "false Move it", "done")
    Seen(odoba).Click("Move it")
    ns.Toggle()
    same(ns.CardSpot.Moving(), false, "gone with the window")
    C.Fine(net, "the cards' place")
    -- The next time too, and with his other characters: it is one screen.
    same(table.concat(odoba.env.KinetixPVPForeverDB.spot, " "), "200 54", "kept for all of them")
    grim.leaves(WARSONG)
    C.Pass(net, 60)
    odoba = net.again(odoba, 4000)
    net.login(odoba)
    C.Pass(net, 20)
    grim.queue(WARSONG)
    C.Pass(net, 8)
    same(Read.Alert(odoba) .. " / " .. tostring(At(odoba)), "Grimtusk | queued for | Warsong Gulch | [Ask to join] / TOP TOP 200 54", "the next time")
end

------------------------------------------------------------------ the game's own Options

do
    local w = C.World(C.addonDir, { game = {} })
    local lists = {}
    w.env.Settings = { RegisterCanvasLayoutCategory = function(panel, name)
        lists[#lists + 1] = { panel = panel, name = name }
        return lists[#lists]
    end, RegisterAddOnCategory = function(category) category.there = true end }
    w.env.SettingsPanel = w.env.CreateFrame("Frame")
    w.env.HideUIPanel = function(panel) panel:Hide() end
    w = w.load().ready()
    same(#lists .. " " .. tostring(lists[1] and lists[1].name) .. " " .. tostring(lists[1] and lists[1].there), "1 KinetixPVPForever true",
        "it stands in the game's Options, once")
    local panel = lists[1].panel
    panel:Show()
    same(w.ns.IsOpen(), false, "its window is closed")
    w.click(w.ns.Listed)
    same(tostring(w.ns.IsOpen()) .. " " .. tostring(w.ns.InView()) .. " " .. tostring(w.env.SettingsPanel.shown), "true settings false",
        "a click: the page Settings, and the game's window is out of the way")
    w.ns.Toggle()
    w.env.SettingsPanel:Show()
    w.fight()
    w.click(w.ns.Listed)
    same(tostring(w.ns.IsOpen()) .. " " .. tostring(w.env.SettingsPanel.shown), "false true", "in a fight: no")
    same(#w.blocked .. " " .. #w.errors, "0 1", "nothing forbidden; the game's red line says why")
end

------------------------------------------------------------------ from a version with a few boxes, and back

local OLD = dofile("tests/older.lua")("2.0.0")
local function Off(w)
    local list = {}
    for _, key in ipairs(w.ns.Switches.Changed()) do list[#list + 1] = key end
    return table.concat(list, " ")
end
if OLD then
    local BOXES = {
        { { card = false }, "rise card:bg card:run" }, { { emote = false }, "emote:bg" },
        { { news = false }, "news:rank news:exalted news:run news:legend news:key news:raid" },
        { { post = false, wins = false }, "post:rank post:exalted post:run post:legend post:key post:raid post:wins post:clears" },
        -- In 2.0.0 the box for guild wins went with the one for all lines as long as it was not clicked itself.
        { { post = false }, "post:rank post:exalted post:run post:legend post:key post:raid post:wins post:clears" },
        { { post = false, wins = true }, "post:rank post:exalted post:run post:legend post:key post:raid" },
        { { silent = true }, "sound:alert sound:ask sound:rank" },
        { { share = false }, "share:guild share:friends" }, { { button = false }, "button" }, { { minimal = true }, "minimal" },
        { { quiet = { ["bg:30"] = true, dungeon = true } }, "bg:30 dungeon" },
        { { quiet = { world = true } }, "world fight help offer comes" }, { {}, "" },
    }
    local function Sorts(words)
        local list = {}
        for one in words:gmatch("%S+") do list[#list + 1] = one end
        table.sort(list)
        return table.concat(list, " ")
    end
    for i, its in ipairs(BOXES) do
        local w = C.World(OLD, { game = {} }).load().ready()
        for name, value in pairs(its[1]) do w.ns.db[name] = value end
        w.pass(5)
        local new = w.again(nil, 100, C.addonDir).ready()
        same(Sorts(Off(new)), Sorts(its[2]), "taken over: " .. i)
        same(#new.errors, 0, "nothing red: " .. i)
        -- Back in the old one its boxes stand as they did; and nothing more is off on the way forward again.
        local old = new.again(nil, 100, OLD).ready()
        for _, name in ipairs({ "card", "emote", "news", "post", "share" }) do
            same(old.ns.db[name] ~= false, its[1][name] ~= false, "back in 2.0.0: " .. name .. ", " .. i)
        end
        same(old.ns.db.silent == true, its[1].silent == true, "back in 2.0.0: silent, " .. i)
        same(Sorts(Off(old.again(nil, 100, C.addonDir).ready())), Sorts(its[2]), "and forward again: " .. i)
    end
    -- One of a box's switches off: the old box stays on; clicked off there, all of it is off here; clicked on again, on.
    local w = C.World(C.addonDir, { game = {} }).load().ready()
    w.ns.Switches.Set({ "news:run", "tell:gear" }, false)
    local old = w.again(nil, 100, OLD).ready()
    same(tostring(old.ns.db.news) .. " " .. tostring(old.ns.db.share), "nil false",
        "one of them off; what cannot be left out alone there is not shared")
    w = old.again(nil, 100, C.addonDir).ready()
    same(Sorts(Off(w)), Sorts("news:run tell:gear"), "just those")
    old = w.again(nil, 100, OLD).ready()
    old.ns.db.news = false
    w = old.again(nil, 100, C.addonDir).ready()
    same(Sorts(Off(w)), Sorts("news:rank news:exalted news:run news:legend news:key news:raid tell:gear"), "its box clicked there")
    old = w.again(nil, 100, OLD).ready()
    old.ns.db.news = nil
    w = old.again(nil, 100, C.addonDir).ready()
    same(Sorts(Off(w)), "tell:gear", "and again")
end

------------------------------------------------------------------ nothing without one

do
    local _, odoba = C.Guild()
    local ns = odoba.ns
    local S = ns.Switches
    for kind in pairs(ns.GroupUp.CARDS) do
        for _, feat in ipairs(kind == "step" and { ns.Challenges.Get("best"), ns.Challenges.Get("world") } or { false }) do
            local key = ns.Alerts.Switch(kind, feat)
            check(S.Group(key) ~= nil and S.Is(key), "a kind of card has no switch: " .. kind .. " (" .. tostring(key) .. ")")
        end
    end
    -- What the files say: which switches are asked for, the kinds of sounds, and where the game is made to do something.
    local files, asked, sounds, places = {}, {}, {}, {}
    for _, folder in ipairs({ "KinetixPVPForever", "KinetixPVPForever_Window" }) do
        local dir = C.addonDir:gsub("[^/]+$", folder) .. "/"
        for path in assert(io.open(dir .. folder .. ".toc")):read("a"):gmatch("([%w_\\]+)%.lua") do
            local text = assert(io.open(dir .. path:gsub("\\", "/") .. ".lua")):read("a")
            files[path:match("[^\\]+$")] = text:gsub("%-%-[^\n]*", "")
        end
    end
    local DOES = { "PlaySound", "PerformEmote", "DoEmote", "InviteUnit", "InviteFriend", "RequestInviteFromUnit", "BNRequestInviteFriend",
        "AcceptGroup", "DeclineGroup", "SetUserWaypoint", "NotifyInspect", "CreateMacro", "EditMacro", "DeleteMacro", "SendAddonMessage",
        "SendChatMessage", "DEFAULT_CHAT_FRAME", "UIErrorsFrame", "PlaceAction", "SetCVar", "SetCVarBitfield", "SetBinding", "AddFriend",
        "LeaveParty", "PlaySoundFile", "FlashClientIcon", "RaidNotice_AddMessage", "StaticPopup_Show" }
    for name, text in pairs(files) do
        for key in text:gmatch('ns%.Wants%("([^"]+)"%)') do asked[key] = name end
        for kind in text:gmatch('Look%.Sound%([^\n]-,%s*"(%a+)"%)') do sounds[kind] = name end
        for _, call in ipairs(DOES) do
            if text:find("%f[%w_]" .. call .. "%f[^%w_]") then
                places[call] = (places[call] and places[call] .. " " or "") .. name
            end
        end
    end
    for key, name in pairs(asked) do check(S.Group(key) ~= nil, "asked for, but no switch: " .. key .. " in " .. name) end
    for kind, name in pairs(sounds) do check(S.Group("sound:" .. kind) ~= nil, "a kind of sound without a switch: " .. kind .. " in " .. name) end
    -- One that stands somewhere else than here is new: does it ask a switch (a scene above), or does the player click for it?
    local WHERE = { PlaySound = "Look", PerformEmote = "Emotes", InviteUnit = "Queue", InviteFriend = "Queue", RequestInviteFromUnit = "Queue",
        BNRequestInviteFriend = "Queue", AcceptGroup = "GroupUp", SetUserWaypoint = "Game", NotifyInspect = "KnownPlayers",
        CreateMacro = "Character", EditMacro = "Character", DeleteMacro = "Character", SendAddonMessage = "Share",
        SendChatMessage = "GuildChat", UIErrorsFrame = "Character", DEFAULT_CHAT_FRAME = "Commands Loader NewVersion Profiles ResultCard",
        PlaceAction = "ActionBars", SetCVar = "GameSettings", SetCVarBitfield = "GameSettings", AddFriend = "ContactButtons",
        StaticPopup_Show = "ResultCard" }
    for _, call in ipairs(DOES) do
        local list = {}
        for name in (places[call] or ""):gmatch("%S+") do list[#list + 1] = name end
        table.sort(list)
        same(table.concat(list, " "), WHERE[call] or "", "the game's " .. call .. " stands in")
    end
    -- Each switch does something: every one of them was turned off above.
    for _, key in ipairs(S.Keys()) do check(seen[key] or key:find("^club:"), "a switch nothing here tries: " .. key) end
end
C.Done()
