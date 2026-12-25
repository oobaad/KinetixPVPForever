-- KinetixPVPForever's groups for dungeons and raids (DungeonGroups.lua): who says what he is up for and what he plays, how the
-- others' addons hear it and show it (GroupsPage.lua, GroupRows.lua, GroupCaption.lua), what ends it, the alerts for it
-- (Alerts.lua), and those he did them with before (Teammates.lua, PastGroups.lua, HistoryPve.lua). Several made-up games, each
-- a player with the addon, and what goes between them (network.lua). Every name in it is made up.
-- usage (from the project's folder): lua tests/seekers_test.lua KinetixPVPForever [stop|-] [random plays: 12]
--   [other ones: 1, 2, ...]
local C = dofile("tests/company.lua")("pvp seekers")
local Places, Read, Plain, check, same = C.Places, C.Read, C.Plain, C.check, C.same
local Pass, Come, Tip, Fine, Guild = C.Pass, C.Come, C.Tip, C.Fine, C.Guild

local SETTLE, PACE, SHORT = 4, 61, 14
local SCHOLO, MAIN, DEEPS, ONYXIA, DEPTHS = "run:797", "run:816", "run:3052", "run:838", "run:811"

------------------------------------------------------------------ what the tests do and look at

-- The guild of company.lua with gear, each with the window's half for dungeons and raids in view.
local WORTH = { Odoba = 61, Grimtusk = 57, Zulgar = 63, Mortis = 55 }
local function Team(more)
    local net, odoba, grim, zul, mortis = Guild(function(net, w)
        for _, one in ipairs(net.worlds) do one.game.gearLevel = WORTH[one.short] or 50 end
        if more then more(net, w) end
    end)
    for _, w in ipairs(net.worlds) do
        if w.ns.Pve then w.ns.Tabs.Turned("pve") end          -- an older version has no such half
        w.ns.Page("groups")
        Come(w)
    end
    Pass(net, SETTLE)
    return net, odoba, grim, zul, mortis
end
local function Whole(w)
    Come(w)
    return Plain(Read.Groups(w))
end
local function Top(w) return (Whole(w):match("^[^\n]*")) end
local function Rows(w) return Whole(w):match("\n(.+)$") or "" end
local function Stage(w)
    Come(w)
    return Plain(Read.GroupsStage(w))
end
local function Alert(w) return Plain(Read.Alert(w)) end
local function Stands(w, what)
    Come(w)
    local at = Places(w)
    same(table.concat(at.wrong, "; ") .. table.concat(at.cut, "; "), "", "nothing out of place or cut: " .. what)
end
-- The last of what one told of his queues, from its aim on.
local function Tail(w)
    for i = #w.sent, 1, -1 do
        if w.sent[i].text:find("^[QA]1;") then return w.sent[i].text:match("^[QA]1;[^;]*;[^;]*;[^;]*;(.*)$") end
    end
end
local function Tile(w, name)
    for _, tile in ipairs(w.ns.GroupsPage.Parts().tiles) do
        if tile:IsVisible() and tile.name.text .. (tile.rest.shown and " " .. tile.rest.text or "") == name then return tile end
    end
    error("no tile " .. name .. " in " .. Top(w))
end
local function Sign(w, role)
    for _, sign in ipairs(w.ns.GroupsPage.Parts().signs) do
        if sign.role == role and sign.shown then return sign end
    end
    error("no sign " .. role .. " in " .. Top(w))
end
local function Row(w, name)
    local now = w.ns.GroupsPage.Parts().view == "now"
    for _, row in ipairs((now and w.ns.GroupsPage or w.ns.PastGroups).Parts().rows) do
        if row.shown and Plain(Read.Plain(row.name.text)):find(name, 1, true) == 1 then return row end
    end
    error("no row of " .. name .. " in\n" .. (now and Rows(w) or Plain(Read.Fellows(w))))
end
-- One picks what he is up for, and what he plays or his group needs.
local function Up(w, ...)
    for _, key in ipairs({ ... }) do w.ns.Queue.Look(key) end
end

------------------------------------------------------------------ nobody is up for anything

do
    local net, odoba, grim, zul = Team()
    same(Top(odoba), "I'm up for: Barrow Deeps, Hyjal, Onyxia, UBRS, Scholomance, Strat Main, Strat Service, DM West, "
        .. "DM North, LBRS, DM East, BRD, Sunken Temple | I play T D",
        "the tiles, the raids first; a warrior tanks or does damage, and has not said which")
    same(Rows(odoba), "(Shaman) Zulgar, item level 63 | In Orgrimmar, Online | Invite\n(D) Grimtusk, item level 57 | In "
        .. "Orgrimmar, Online | Invite\n(D) Mortis, item level 55 | In Orgrimmar, Online | Invite",
        "those online with the addon, the best geared first")
    same(Top(zul), "I'm up for: Barrow Deeps, Hyjal, Onyxia, UBRS, Scholomance, Strat Main, Strat Service, DM West, DM "
        .. "North, LBRS, DM East, BRD, Sunken Temple | I play T H D", "a shaman may do all of it")
    same(Top(grim), "I'm up for: Barrow Deeps, Hyjal, Onyxia, UBRS, Scholomance, Strat Main, Strat Service, DM West, DM "
        .. "North, LBRS, DM East, BRD, Sunken Temple", "a rogue does damage alone: nothing to pick")
    same(Stage(odoba), "Item level 61", "himself: how well he is geared; no run in a group yet")
    same(Tip(odoba, Tile(odoba, "Scholomance")), "Scholomance | Levels: 58–60 | Click: show your guild, communities and "
        .. "friends you're up for it", "a tile")
    same(Tip(odoba, Sign(odoba, "T")), "Tank | Click: one of my roles | Your guild, communities and friends see it next "
        .. "to your name.", "a sign of a role")
    same(Tip(odoba, odoba.ns.GroupsPage.Parts().up.over), "I'm up for | Click one to show your guild, communities and "
        .. "friends you're up for it. It ends once your group is full or has killed a boss.", "what these are")
    Stands(odoba, "nobody up")
    odoba.click(Sign(odoba, "T"))
    same(Top(odoba):match("I play.*"), "I play [T] D", "he tanks")
    same(Tip(odoba, Sign(odoba, "T")), "Tank | Click: not my role any more | Your guild, communities and friends see it "
        .. "next to your name.", "the sign, lit")
    Pass(net, 330)
    same(Rows(grim):match("[^\n]*Odoba[^\n]*"), "(T) Odoba, item level 61 | In Orgrimmar, Online | Invite",
        "the others see it once it is told")
    Fine(net, "nobody up")
end

------------------------------------------------------------------ one says what he is up for

do
    local net, odoba, grim, _, mortis = Team()
    odoba.click(Sign(odoba, "T"))
    odoba.click(Tile(odoba, "Scholomance"))
    odoba.click(Tile(odoba, "Strat Main"))
    Pass(net, SETTLE)
    same(Top(odoba), "I'm up for: Barrow Deeps, Hyjal, Onyxia, UBRS, [Scholomance], [Strat Main], Strat Service, DM "
        .. "West, DM North, LBRS, DM East, BRD, Sunken Temple | I play [T] D | Tell the guild", "lit, and what tells the guild")
    same(Stage(odoba), "Looking for group | Scholomance, Strat Main, 1 minute | As tank", "on his stage")
    same(Tail(odoba):gsub("%d%d%d%d%d%d%d%d%d%d", "AT"), ";;;;T;AT,797,816", "what he tells: as tank, since when, the numbers")
    same(Rows(grim), "(T) Odoba, Warrior, item level 61 | Scholomance, Strat Main, Looking for group | [Invite]\n"
        .. "(Shaman) Zulgar, item level 63 | In Orgrimmar, Online | Invite\n(D) Mortis, item level 55 | In "
        .. "Orgrimmar, Online | Invite", "as a rogue sees it")
    same(grim.ns.GroupsPage.Parts().view, "now", "his page")
    same(Tip(grim, Row(grim, "Odoba")), "Odoba | Orc Warrior | Level: 60 | Item level: 61 | Plays: tank | Looking for "
        .. "group | Scholomance: <1 min | Stratholme Main Gate: <1 min | Right-click: whisper or invite", "under the pointer")
    same(Tip(odoba, Tile(odoba, "Scholomance")), "Scholomance | Levels: 58–60 | Looking for group: <1 min | Click: not "
        .. "up for it any more", "his own tile, lit")
    Stands(odoba, "up for two")
    Stands(grim, "one is up for two")
    grim.click(Row(grim, "Odoba"))
    same(Stage(grim), "(T) Odoba, Warrior, item level 61 | Looking for group | Scholomance, Strat Main, 1 minute | As "
        .. "tank | Whisper", "on the stage of the others")
    Stands(grim, "one of them on the stage")
    grim.click(Row(grim, "Odoba"))
    -- The badge is that of this half, the other half's stands at its plate.
    local parts = grim.ns.Tabs.Parts()
    local badge
    for _, word in ipairs(parts.words) do badge = badge or word.many end
    same(tostring(badge.shown) .. " " .. badge.many.text .. " " .. tostring(parts.sides[1].many.shown), "true 1 false", "one here, none there")
    mortis.ns.Queue.Look("bg:489")
    Pass(net, SETTLE)
    Come(grim)
    same(tostring(badge.shown) .. " " .. badge.many.text .. " " .. tostring(parts.sides[1].many.shown) .. " " .. parts.sides[1].many.many.text,
        "true 1 true 1", "one here, one for a battleground")
    same(Tip(grim, parts.sides[1]), "PVP | Battlegrounds, World PVP, duels and ranks. | Groups: 1", "and the plate says so")
    -- On the Summary how many are up stands on the picture of each dungeon, and who that is under the pointer.
    grim.ns.Page("summary")
    Come(grim)
    local numbers, his = {}, nil
    for _, one in ipairs(grim.ns.SummaryPve.Parts().rows) do
        if one:IsVisible() and one.many.shown then
            numbers[#numbers + 1] = one.its.key .. " " .. one.many.many.text
            his = his or one
        end
    end
    table.sort(numbers)
    same(table.concat(numbers, ", "), SCHOLO .. " 1, " .. MAIN .. " 1", "on the two he is up for")
    same(Tip(grim, his):match("^[^|]+| [^|]+"), grim.ns.Dungeons.Name(his.its.key) .. " | Odoba: Looking for group ", "who")
    Stands(grim, "the numbers on the Summary")
    grim.ns.Page("groups")
    Come(grim)
    grim.ns.MinimapButton.Count()
    same(Tip(grim, grim.env.KinetixPVPForeverMinimapButton), "KinetixPVPForever | Drag to move | Mortis: Warsong Gulch "
        .. "| Odoba: Scholomance, Strat Main", "both at the minimap's button")
    -- Off again.
    odoba.click(Tile(odoba, "Scholomance"))
    odoba.click(Tile(odoba, "Strat Main"))
    Pass(net, SETTLE)
    same(Tail(odoba), ";;", "nothing of it is told")
    same(Rows(grim), "(Shaman) Zulgar, item level 63 | In Orgrimmar, Online | Invite\n(T) Odoba, item level 61 | In "
        .. "Orgrimmar, Online | Invite\n(D) Mortis, item level 55 | Up for Warsong, Online | Invite",
        "online again; who is up for a battleground says so here too")
    same(tostring(odoba.ns.char.seeks), "nil", "nothing kept")
    Fine(net, "up for two")
end

------------------------------------------------------------------ getting together

do
    local net, odoba, grim, zul, mortis = Team()
    odoba.ns.DungeonGroups.Role("T")
    zul.ns.DungeonGroups.Role("H")
    Up(odoba, SCHOLO)
    Up(zul, SCHOLO, DEPTHS)
    Pass(net, SETTLE)
    same(Rows(odoba), "(H) Zulgar, Shaman, item level 63 | BRD, Scholomance, Looking for group | [Invite]\n(D) "
        .. "Grimtusk, item level 57 | In Orgrimmar, Online | Invite\n(D) Mortis, item level 55 | In "
        .. "Orgrimmar, Online | Invite", "a healer for the same")
    odoba.click(Row(odoba, "Zulgar").chip)
    same(table.concat(odoba.invited, ", "), "Zulgar Madeup", "invited, no question first")
    Pass(net, 1)
    zul.answers(true)
    Pass(net, SETTLE)
    same(Top(odoba), "I'm up for: Barrow Deeps, Hyjal, Onyxia, UBRS, [Scholomance], Strat Main, Strat Service, DM West, "
        .. "DM North, LBRS, DM East, BRD, Sunken Temple | We need T H [D] | Tell the guild", "a group of two: what it needs, told by who is in it")
    same(Stage(odoba), "(T) Odoba, (H) Zulgar | Looking for more | Scholomance, 1 minute | Needs damage", "the two of them")
    same(Tail(odoba):gsub("%d%d%d%d%d%d%d%d%d%d", "AT"), ";;;;D;AT,797", "what the leader tells")
    same(tostring(zul.ns.char.seeks), "nil", "who came into his group is up for nothing by himself")
    same(Rows(grim), "(Warrior) Odoba, with Zulgar | Scholomance, Needs damage, 2 of 5 | [Ask to join]\n(D) Mortis, "
        .. "item level 55 | In Orgrimmar, Online | Invite", "as the rogue sees them")
    same(Tip(grim, Row(grim, "Odoba")), "Odoba | Orc Warrior | Level: 60 | Item level: 61 | Plays: tank | With: Zulgar "
        .. "| Looking for more | Scholomance: <1 min | Needs: damage | Right-click: whisper or invite", "the group under the pointer")
    grim.click(Row(grim, "Odoba"))
    same(Stage(grim), "(T) Odoba, (H) Zulgar | Looking for more | Scholomance, 1 minute | Needs damage", "and on his stage")
    Stands(grim, "a group on the stage")
    Stands(odoba, "his own group")
    -- By hand: they take a second healer.
    same(Tip(odoba, Sign(odoba, "H")), "Healer | Click: we need one", "a sign, not lit")
    odoba.click(Sign(odoba, "H"))
    Pass(net, SETTLE)
    same(Top(odoba):match("We need.*"), "We need T [H] [D] | Tell the guild", "a healer is asked for besides")
    same(Rows(grim):match("^[^\n]*"), "(Warrior) Odoba, with Zulgar | Scholomance, Needs healer, damage, 2 of 5 | [Ask "
        .. "to join]", "and told")
    odoba.click(Sign(odoba, "D"))
    Pass(net, SETTLE)
    same(Rows(grim):match("^[^\n]*"), "(Warrior) Odoba, with Zulgar | Scholomance, Needs healer, 2 of 5 | [Ask to join]",
        "no damage any more: nothing for a rogue, he may ask all the same")
    -- The line in the guild's chat.
    same(odoba.ns.Queue.Words(true), "Up for Scholomance with Zulgar. Looking for a healer, whisper me \"inv\".", "what the guild is told")
    odoba.click(odoba.ns.GroupsPage.Parts().say)
    same(odoba.told[#odoba.told][1], odoba.ns.Queue.Words(true), "in its chat")
    -- All three of them are nothing to name: they look for more.
    for _, role in ipairs({ "T", "D" }) do odoba.click(Sign(odoba, role)) end
    Pass(net, SETTLE)
    same(Top(odoba):match("We need.*"), "We need [T] [H] [D]", "all three")
    same(Rows(grim):match("^[^\n]*"), "(Warrior) Odoba, with Zulgar | Scholomance, Looking for more, 2 of 5 | [Ask to "
        .. "join]", "told as looking for more")
    same(odoba.ns.Queue.Words(true), "Up for Scholomance with Zulgar. Room for 3 more, whisper me \"inv\".",
        "and in the guild's chat how many there is room for")
    -- Full.
    net.group({ odoba, zul, grim, mortis })
    Pass(net, SETTLE)
    same(tostring(odoba.ns.char.seeks ~= nil), "true", "four: there is one place left")
    Fine(net, "getting together")
end

-- A raid, for as many as there are: nothing cut, whatever it needs.
do
    local net, odoba, grim = Team()
    local many = {}
    for i = 1, 37 do many[i] = { name = ("Comrade%d Madeup"):format(i), class = "MAGE" } end
    odoba.joins(many, true, true)
    Pass(net, SETTLE)
    Up(odoba, ONYXIA)
    Pass(net, 1)
    for _, its in ipairs({ { "T", "Needs tank" }, { "H", "Needs healer" }, { "D", "Needs damage" }, { "TH", "Needs tank, healer" },
        { "TD", "Needs tank, damage" }, { "HD", "Needs healer, damage" }, { "THD", "Looking for more" } }) do
        local needs = its[1]
        for _, role in ipairs({ "T", "H", "D" }) do
            if (needs:find(role) ~= nil) ~= (odoba.ns.Queue.Mine().roles:find(role) ~= nil) then odoba.click(Sign(odoba, role)) end
        end
        Pass(net, SETTLE)
        same(Rows(grim):match("^[^\n]*"), "(Warrior) Odoba, with 37 more | Onyxia's Lair, " .. its[2] .. ", 38 of 40 | [Ask to join]",
            "a raid that needs " .. needs)
        Stands(grim, "a raid that needs " .. needs)
        Stands(odoba, "one's own raid that needs " .. needs)
        grim.click(Row(grim, "Odoba"))
        Stands(grim, "on the stage, a raid that needs " .. needs)
        grim.click(Row(grim, "Odoba"))
    end
    same(odoba.ns.Queue.Words(true), "Up for Onyxia's Lair, 38 of us. Room for 2 more, whisper me \"inv\".", "in the guild's chat")
    Fine(net, "a raid")
end

-- What ends it: his group is full, a boss is dead, he is in somebody else's group, two hours, a login.
do
    local net, odoba, grim, zul, mortis = Team(function(net)
        net.add("Kazgar", { total = 3000, class = "HUNTER", raceID = 2 })
    end)
    local kazgar = net.worlds[5]
    Up(odoba, SCHOLO, DEEPS)
    net.group({ odoba, grim, zul, mortis, kazgar })
    Pass(net, SETTLE)
    same(Top(odoba), "I'm up for: [Barrow Deeps], Hyjal, Onyxia, UBRS, Scholomance, Strat Main, Strat Service, DM West, "
        .. "DM North, LBRS, DM East, BRD, Sunken Temple | We need T H D | Tell the guild", "five: full for the dungeon, not for the raid")
    same(tostring(odoba.ns.char.seeks[SCHOLO]) .. " " .. tostring(odoba.ns.char.seeks[DEEPS]), "nil true", "that one is over")
    same(Tip(odoba, Tile(odoba, "Scholomance")), "Scholomance | Levels: 58–60 | Your group is too large for it.", "and can not be picked")
    -- A look into a dungeon ends nothing, the first boss does.
    odoba.dungeon(289)
    Pass(net, SETTLE)
    same(tostring(odoba.ns.char.seeks ~= nil), "true", "inside: still up")
    odoba.boss(1, "Kirtonos", 40)
    Pass(net, SETTLE)
    same(tostring(odoba.ns.char.seeks), "nil", "a boss is dead")
    same(Stage(odoba), "Odoba, (D) Grimtusk, Zulgar, (D) Mortis, (D) Kazgar | On a run | Scholomance, 1 minute, 0 of 12 "
        .. "bosses", "on a run")
    odoba.out()
    net.group({ odoba })
    for _, w in ipairs({ grim, zul, mortis, kazgar }) do net.group({ w }) end
    Pass(net, SETTLE)
    -- In somebody else's.
    Up(odoba, DEEPS)
    Pass(net, SETTLE)
    net.group({ grim, odoba })
    Pass(net, SETTLE)
    same(tostring(odoba.ns.char.seeks), "nil", "in the group of another")
    net.group({ odoba })
    net.group({ grim })
    Up(odoba, DEEPS)
    Pass(net, SETTLE)
    check(Rows(grim):find("Odoba[^\n]*Barrow Deeps") ~= nil, "up again")
    Pass(net, 7200)
    same(tostring(odoba.ns.char.seeks), "nil", "two hours are over")
    check(not Rows(grim):find("Odoba[^\n]*Barrow Deeps"), "and nobody shows him as up")
    -- A reload keeps it, a login does not.
    Up(odoba, DEEPS)
    Pass(net, SETTLE)
    odoba = net.again(odoba, 2)
    net.login(odoba, true)
    Pass(net, SETTLE)
    same(tostring(odoba.ns.char.seeks and odoba.ns.char.seeks[DEEPS]), "true", "a reload keeps it")
    check(Rows(grim):find("Odoba[^\n]*Barrow Deeps") ~= nil, "and the others show him still")
    odoba = net.again(odoba, 90)
    net.login(odoba)
    Pass(net, SHORT)
    same(tostring(odoba.ns.char.seeks), "nil", "a login ends it")
    check(not Rows(grim):find("Odoba[^\n]*Barrow Deeps"), "for the others too")
    Fine(net, "what ends it")
end

------------------------------------------------------------------ older versions, and what else may come

local OLD = dofile("tests/older.lua")("1.2.0")
if OLD then
    local net, odoba = Team(function(net)
        net.add("Kazgar", { total = 3000, class = "HUNTER", raceID = 2 }, true, OLD)
    end)
    local kazgar = net.worlds[5]
    kazgar.ns.Page("groups")
    Up(odoba, SCHOLO)
    odoba.ns.Queue.Look("bg:529")
    Pass(net, SETTLE)
    Come(kazgar)
    same(Rows(kazgar):match("[^\n]*Odoba[^\n]*"), "Odoba, Orc Warrior | Arathi Basin, Looking for group, 1 of 15 | "
        .. "[Invite]", "1.2.0 hears of the battleground, and of nothing else")
    kazgar.ns.Queue.Look("bg:489")
    Pass(net, SETTLE)
    same(Rows(odoba):match("[^\n]*Kazgar[^\n]*"), "(Hunter) Kazgar, Hunter | Up for Warsong, Online | Invite",
        "he is up for no dungeon, but for that")
    Fine(net, "an older version")
end

-- Words that no addon of ours would say.
do
    local net, odoba = Team()
    local function Says(tail) odoba.fire("CHAT_MSG_ADDON", "KinetixPVP", tail, "GUILD", "Grimtusk Madeup", "", 0, 0, "", 0) end
    local now = math.floor(odoba.server)
    for _, tail in ipairs({ ";;;;TD;", ";;;;TD;x,797", ";;;;TD;" .. now + 5000 .. ",797", ";;;;TD;" .. now - 200000 .. ",797",
        ";;;;TD;" .. now .. ",1,2,3", ";;;;;" .. now .. ",", ";;;;XYZ;" .. now .. ",99999999999999999999" }) do
        Says("Q1;60;1;Grimtusk Madeup" .. tail)
        same(#odoba.ns.DungeonGroups.Held("Grimtusk Madeup"), 0, "nothing in it: " .. tail:gsub("%d%d%d%d%d%d+", "N"))
    end
    Says("Q1;60;1;Grimtusk Madeup;;;;;DTTQ;" .. now .. ",797,797,816," .. ("1984,"):rep(20))
    same(#odoba.ns.DungeonGroups.Held("Grimtusk Madeup"), 3, "each once")
    same(odoba.ns.Queue.Heard("Grimtusk Madeup").roles, "TD", "the roles in their order")
    Pass(net, 1)
    same(Rows(odoba):match("[^\n]*Grimtusk[^\n]*"), "(TD) Grimtusk, Rogue, item level 57 | Scholomance, 2 more, Looking "
        .. "for group | [Invite]", "and shown")
    Fine(net, "other words")
end

-- What a group is up for in the other half of the window is told in both, so that one knows what it is for.
do
    local net, odoba, grim, zul, mortis = Team()
    net.unite(grim, zul)
    net.group({ grim, zul })
    Pass(net, SETTLE)
    Up(grim, SCHOLO, MAIN)
    mortis.queue("Warsong Gulch")
    Pass(net, SETTLE)
    same(Rows(odoba):match("[^\n]*Mortis[^\n]*"), "(D) Mortis, item level 55 | Up for Warsong, Online | Invite", "in a queue")
    same(Tip(odoba, Row(odoba, "Mortis")), "Mortis | Undead Mage | Level: 60 | Item level: 55 | Plays: damage | Queued "
        .. "| Warsong Gulch: <1 min | Right-click: whisper or invite", "under the pointer")
    odoba.click(Row(odoba, "Mortis"))
    same(Stage(odoba), "(D) Mortis, Mage, item level 55 | In queue | Warsong Gulch, 1 minute | Whisper", "and on the stage")
    Stands(odoba, "in a queue")
    odoba.click(odoba.ns.Tabs.Parts().sides[1])
    same(Rows(odoba):match("[^\n]*Grimtusk[^\n]*"), "Grimtusk, Group of 2 | Up for Scholomance +1, Online | Ask to join",
        "up for two dungeons")
    same(Tip(odoba, Row(odoba, "Grimtusk")), "Grimtusk | Orc Rogue | Level: 60 | Rank: 9 Centurion | With: Zulgar | "
        .. "Looking for more | Scholomance: <1 min | Stratholme Main Gate: <1 min | Right-click: whisper or invite", "under the pointer")
    odoba.click(Row(odoba, "Grimtusk"))
    same(Stage(odoba), "Grimtusk 9, Zulgar 1 | Looking for more | Scholomance, Strat Main, 1 minute", "and on the stage")
    Stands(odoba, "up for dungeons")
    -- Where nothing else is known, as before.
    Up(grim, SCHOLO, MAIN)
    Pass(net, SETTLE)
    same(Rows(odoba):match("[^\n]*Grimtusk[^\n]*"), "Grimtusk, Group of 2 | In Orgrimmar, Online | Ask to join", "up for nothing any more")
    Fine(net, "what a group is up for in the other half")
end
-- The longest name with that, in both halves: the row holds all of it.
do
    local LONG = "Abcdefghijkl Mnopqrstuvwx"
    local net, odoba = Team(function(net)
        net.add("Abcdefghijkl", { total = 16000, class = "WARRIOR", raceID = 8, surname = "Mnopqrstuvwx" })
    end)
    local long = net.worlds[5]
    for _, its in ipairs({ { { SCHOLO, MAIN }, "Up for Scholomance +1" }, { { "run:837", "run:812" }, "Up for LBRS +1" } }) do
        Up(long, table.unpack(its[1]))
        Pass(net, SETTLE)
        odoba.click(odoba.ns.Tabs.Parts().sides[1])
        same(Rows(odoba):match("%f[%a]Abcdefghijkl[^\n]*"), LONG .. ", Warrior | " .. its[2] .. ", Online | Invite", "the row")
        Stands(odoba, "the longest name, " .. its[2])
        odoba.click(odoba.ns.Tabs.Parts().sides[2])
        Stands(odoba, "the longest name among the dungeons, " .. its[2])
        Up(long, table.unpack(its[1]))
        Pass(net, SETTLE)
    end
    long.queue("Warsong Gulch")
    long.queue("Darkspear Islands")
    Pass(net, SETTLE)
    same(Rows(odoba):match("%f[%a]Abcdefghijkl[^\n]*"), LONG .. ", Warrior | Up for Warsong +1, Online | Invite", "in two queues")
    Stands(odoba, "the longest name in two queues")
    Fine(net, "the longest names")
end

------------------------------------------------------------------ the alerts

do
    local net, odoba, grim, zul, mortis = Team()
    odoba.ns.DungeonGroups.Role("T")
    odoba.ns.Toggle()
    Up(zul, SCHOLO, MAIN)
    zul.ns.DungeonGroups.Role("H")
    Pass(net, SETTLE)
    same(Alert(odoba), "Zulgar | is up as healer for | Scholomance, Strat Main | [Invite]", "one alone is up")
    same(Tip(odoba, odoba.ns.Alerts.Parts().frame.chip), "Click: invite them to your group", "its button")
    odoba.ns.char.side = nil
    odoba.click(odoba.ns.Alerts.Parts().frame)
    same(tostring(odoba.ns.IsOpen()) .. " " .. odoba.ns.Tabs.Side() .. " " .. odoba.ns.Tabs.Picked(), "true pve groups",
        "a click opens the half it is about")
    odoba.ns.Toggle()
    Pass(net, PACE)
    -- For a battleground: the other half.
    mortis.ns.Queue.Look("bg:489")
    Pass(net, SETTLE)
    same(Alert(odoba), "Mortis | is up for | Warsong Gulch | [Invite]", "one for a battleground")
    odoba.click(odoba.ns.Alerts.Parts().frame)
    same(odoba.ns.Tabs.Side() .. " " .. odoba.ns.Tabs.Picked(), "pvp groups", "a click opens that half")
    odoba.ns.Toggle()
    Pass(net, PACE)
    -- A group that needs a healer is nothing for a tank who does damage; one that needs a tank is.
    net.group({ grim, mortis })
    Pass(net, PACE)
    Up(grim, DEPTHS)
    grim.ns.DungeonGroups.Role("T")
    grim.ns.DungeonGroups.Role("D")
    Pass(net, SETTLE)
    same(Alert(odoba), "none", "a healer is what they need, and he tanks: no alert")
    Up(grim, DEPTHS)
    Pass(net, 1900)
    Up(grim, DEPTHS)
    grim.ns.DungeonGroups.Role("D")
    Pass(net, SETTLE)
    same(Alert(odoba), "Grimtusk +1 | need a tank and a healer for | Blackrock Depths | [Ask to join]", "they need a tank")
    Fine(net, "alerts")
end

-- Quiet: by its switch in Settings; both off by themselves for who had none of them on.
do
    local net, odoba, grim, zul = Team(function(_, w)
        -- As 1.2.0 left it.
        w.ns.db.quiet = { ["bg:489"] = true, ["bg:529"] = true, ["bg:30"] = true, ["bg:2997"] = true, world = true }
        w.ns.db.hushed = nil
    end)
    odoba = net.again(odoba)
    Pass(net, SETTLE)
    same(tostring(odoba.ns.db.quiet.dungeon) .. " " .. tostring(odoba.ns.db.quiet.raid), "true true", "he wanted none before")
    same(tostring(grim.ns.db.quiet.dungeon) .. " " .. tostring(grim.ns.db.quiet.raid), "nil nil", "on for everyone else")
    grim.ns.Toggle()
    Up(zul, SCHOLO)
    Pass(net, SETTLE)
    same(Alert(odoba), "none", "off for dungeons")
    same(Alert(grim), "Zulgar | is up for | Scholomance | [Invite]", "on for the rogue")
    C.Turn(grim, "dungeon", false)
    same(tostring(grim.ns.db.quiet.dungeon), "true", "switched off")
    Pass(net, SHORT)
    Up(zul, SCHOLO)
    Pass(net, 1900)
    Up(zul, MAIN, ONYXIA)
    Pass(net, SETTLE)
    same(Alert(grim), "Zulgar | is up for | Strat Main, Onyxia | [Invite]", "the raid is told, the dungeon is not")
    Fine(net, "quiet")
end

------------------------------------------------------------------ those he did them with before

-- A run of his that ended so many seconds ago: the dungeon's map, the bosses killed, by their places in Dungeons.lua, whom
-- he was with.
local function Ran(w, ago, key, dead, names)
    local its, with = w.ns.Dungeons.Get(key), {}
    for name in (names or ""):gmatch("%S+") do
        local full = name .. " Madeup"
        with[#with + 1] = w.ns.KnownPlayers.Keep(full, "Player-1-" .. name, { class = name == "Drozz" and "PRIEST" or nil }, true)
    end
    local at = math.floor(w.server) - ago
    local run = { map = its.map, day = w.ns.Game.DayOf(at), at = at, till = at + 1800, inside = 1800, level = 60,
        copy = 100 + #w.ns.char.runs, many = #with + 1, with = with[1] and with or nil, kills = {} }
    for i, place in ipairs(dead) do run.kills[i] = { its.bosses[place].id, i * 200 } end
    w.ns.char.runs[#w.ns.char.runs + 1] = run
    return run
end
do
    local net, odoba = Team(function(_, w)
        local function Last(key)
            for i, boss in ipairs(w.ns.Dungeons.Get(key).bosses) do if boss.last then return i end end
        end
        Ran(w, 300000, SCHOLO, { 1, 2, Last(SCHOLO) }, "Grimtusk Zulgar Drozz")
        Ran(w, 200000, SCHOLO, { 1, 2 }, "Grimtusk Zulgar Drozz")
        Ran(w, 100000, DEPTHS, { 1, 2, Last(DEPTHS) }, "Grimtusk Zulgar Drozz")
        Ran(w, 50000, SCHOLO, { 1, Last(SCHOLO) }, "Grimtusk")
        Ran(w, 40000, MAIN, { 1, Last(MAIN) })
        w.ns.RunTotals.Anew()
    end)
    local views = odoba.ns.GroupsPage.Parts().views.choices
    odoba.click(views[2])
    Come(odoba)
    same(Plain(Read.Fellows(odoba)), "Cleared, [Last run]\nGrimtusk | 1 | 13 hours ago | [Invite] ›*\nGrimtusk, "
        .. "Drozz, Zulgar | 2 | Yesterday | [Invite 2] ›\nAlone | 1 | 10 hours ago", "past groups: how many they cleared together")
    same(Stage(odoba), "Odoba, (D) Grimtusk 3 clears | Cleared 1", "the one with his last run, on the stage")
    same(Tip(odoba, odoba.ns.PastGroups.Parts().heads.record), "Cleared | Dungeons and raids you cleared together. Sorted "
        .. "by it, the most come first. | Click: sort by it", "the head of the clears")
    Stands(odoba, "past groups")
    odoba.click(Row(odoba, "Grimtusk, Drozz"))
    Come(odoba)
    same(Plain(Read.Fellows(odoba)), "Back | Group of 4, Last run yesterday | [Invite 2] | Your runs\n(D) Grimtusk, "
        .. "Online | 3 | 13 hours ago | [Invite]\n(Priest) Drozz | 2 | Yesterday | Invite\n(Shaman) Zulgar, Online | 2 | "
        .. "Yesterday | [Invite]", "a group, open")
    same(Stage(odoba), "Odoba, (D) Grimtusk 3 clears, Drozz (an emblem) 2 clears, Zulgar 2 clears | Cleared 2 | Runs 3 "
        .. "| BRD 1 | Scholomance 1", "the group on the stage")
    Stands(odoba, "a group open")
    odoba.click(odoba.ns.PastGroups.Parts().games)
    Come(odoba)
    same(odoba.ns.Tabs.Picked() .. " " .. odoba.ns.HistoryPve.Parts().plate.text.text, "history with |cfffff569Grimtusk|r, "
        .. "|cffffffffDrozz|r and |cff4195e6Zulgar|r  ×", "their runs in the History")
    local rows = {}
    for _, row in ipairs(odoba.ns.HistoryPve.Parts().rows) do if row:IsVisible() and row.its and row.its.run then rows[#rows + 1] = 1 end end
    same(#rows, 3, "three of them")
    Stands(odoba, "the runs with a group")
    same(Tip(odoba, odoba.ns.HistoryPve.Parts().plate), "Runs together | Grimtusk | Drozz | Zulgar | Click: back to all", "what the plate says")
    -- The names under a run lead back to the group.
    same(Tip(odoba, odoba.ns.HistoryPve.Parts().over), "With | Grimtusk | Zulgar | Drozz | Click: their group, to invite "
        .. "them again", "the names under the run")
    odoba.click(odoba.ns.HistoryPve.Parts().over)
    Come(odoba)
    same(odoba.ns.Tabs.Picked() .. " " .. tostring(odoba.ns.PastGroups.Parts().opened ~= nil), "groups true", "their group, open")
    same(Plain(Read.Fellows(odoba)):match("^[^\n]*"), "Back | Group of 4, Last run yesterday | [Invite 2] | Your runs", "the same one")
    odoba.click(odoba.ns.PastGroups.Parts().plate)
    odoba.click(odoba.ns.GroupsPage.Parts().views.choices[3])
    Come(odoba)
    same(Plain(Read.Fellows(odoba)), "Cleared, [Last run]\n(D) Grimtusk, Online | 3 | 13 hours ago | [Invite]*\n"
        .. "(Shaman) Zulgar, Online | 2 | Yesterday | [Invite]\n(Priest) Drozz | 2 | Yesterday | Invite", "the players")
    same(Stage(odoba), "(D) Grimtusk, Rogue, item level 57 | Cleared 3 | Runs 4 | Scholomance 2 | BRD 1 | Whisper", "the one of the last run")
    Stands(odoba, "players")
    -- In the other half these lists are those of the battlegrounds.
    odoba.ns.Tabs.Turned("pvp")
    odoba.ns.Redraw()
    odoba.click(odoba.ns.GroupsPage.Parts().views.choices[3])
    Come(odoba)
    same(Plain(Read.Fellows(odoba)), "No players yet | Everyone you queue with from now on shows up here, | with your "
        .. "record together.", "none of them here")
    odoba.ns.Tabs.Turned("pve")
    odoba.ns.Redraw()
    odoba.click(odoba.ns.GroupsPage.Parts().views.choices[1])
    Pass(net, SETTLE)
    same(Rows(odoba), "(Shaman) Zulgar, item level 63 | In Orgrimmar, Online | Invite\n(D) Grimtusk, item level 57 | In "
        .. "Orgrimmar, Online | Invite\n(D) Mortis, item level 55 | In Orgrimmar, Online | Invite",
        "online, with what they cleared with him under the pointer")
    same(Tip(odoba, Row(odoba, "Grimtusk")), "Grimtusk | Orc Rogue | Level: 60 | Item level: 57 | Plays: damage | "
        .. "Together: 3 clears | Where: Orgrimmar | Right-click: whisper or invite", "so")
    -- On a dungeon's page: who cleared it with him and is online.
    odoba.ns.OpenPlace(SCHOLO)
    Come(odoba)
    local crews = odoba.ns.DungeonPage.Parts().crews
    local words = {}
    for _, row in ipairs(crews.rows) do if row.shown and row:IsVisible() then words[#words + 1] = Plain(Read.Crew(row)) end end
    same(table.concat(words, "\n"), "(D) Grimtusk, Rogue, item level 57 | 2 clears with you, Online | Invite\n(Shaman) "
        .. "Zulgar, Shaman, item level 63 | 1 clear with you, Online | Invite", "run it with")
    Stands(odoba, "a dungeon's page")
    Fine(net, "those before")
end

------------------------------------------------------------------ random play

-- Everyone does something every few seconds; now and then all is let settle, and each one's page has the others as they are.
local plays, seed = tonumber(arg[3]) or 12, tonumber(arg[4]) or 0
local KEYS = { SCHOLO, MAIN, DEEPS, ONYXIA, DEPTHS, "run:837", "run:1984" }
for play = 1, plays do
    math.randomseed(7919 * play + 104729 * seed)
    local net = Team(function(net)
        net.add("Kazgar", { total = 3000, class = "HUNTER", raceID = 2, level = 43 })
        net.add("Moktar", { total = 3000, class = "DRUID", raceID = 6 })
    end)
    local worlds, groups, asks = net.worlds, {}, false
    local function Of(w)
        for _, list in ipairs(groups) do
            for i, one in ipairs(list) do if one == w then return list, i end end
        end
    end
    local function Regroup(list)
        for i = #groups, 1, -1 do if groups[i] == list then table.remove(groups, i) end end
        if #list > 1 then groups[#groups + 1] = list end
        if #list > 0 then net.group(list, #list > 5) end
    end
    -- What one's group is up for: what who leads it says; where he says nothing, all that the others say. And whom they need,
    -- as he says it.
    local function Truth(one)
        local list, all, roles = Of(one) or { one }, {}, nil
        for i, its in ipairs(list) do
            local mine = its.ns.Queue.Mine()
            for _, run in ipairs((i == 1 or not roles) and mine.runs or {}) do all[run.key] = true end
            if i == 1 and mine.runs[1] then roles = mine.roles end
        end
        local keys = {}
        for key in pairs(all) do keys[#keys + 1] = key end
        table.sort(keys)
        return table.concat(keys, ","), roles and list[1].full .. " " .. #list .. " " .. roles
    end
    local done = {}
    for step = 1, 40 do
        local w = worlds[math.random(#worlds)]
        local what = math.random(10)
        done[#done + 1] = what .. w.short
        if what <= 3 then
            w.ns.Queue.Look(KEYS[math.random(#KEYS)])
        elseif what == 4 then
            w.ns.DungeonGroups.Role(({ "T", "H", "D" })[math.random(3)])
        elseif what == 5 and not Of(w) then
            local other = worlds[math.random(#worlds)]
            if other ~= w and not Of(other) then Regroup({ w, other }) end
        elseif what == 6 and Of(w) then
            local list, i = Of(w)
            table.remove(list, i)
            net.group({ w })
            Regroup(list)
        elseif what == 7 then
            w.ns.Queue.Look("bg:489")
        elseif what == 8 and not w.game.inside then
            w.dungeon(289)
            w.boss(1, "Kirtonos", 5)
            w.out()
        elseif what == 9 then
            local list = Of(w)
            local other = worlds[math.random(#worlds)]
            if list and #list < 5 and not Of(other) then
                list[#list + 1] = other
                Regroup(list)
            end
        elseif what == 10 and not Of(w) then
            local reload = math.random(2) == 1
            local next = net.again(w, reload and 2 or 60)
            net.login(next, reload)
            Pass(net, 1)
            next.ns.Tabs.Turned("pve")
            next.ns.Page("groups")
            asks = true
        end
        Pass(net, math.random(1, 12) / 2)
        if step % 10 == 0 then
            -- Who has come back is told once a minute is over by whom he has asked before.
            Pass(net, asks and 80 or 12)
            asks = false
            for _, me in ipairs(worlds) do
                for _, one in ipairs(worlds) do
                    if one ~= me and Of(one) ~= (Of(me) or 0) then
                        local want, who = Truth(one)
                        local got, group = {}, me.ns.Queue.Group(one.full, true)
                        for _, its in ipairs(group and group.fields or {}) do got[#got + 1] = its.key end
                        table.sort(got)
                        local how = ("play %d, step %d (%s): what %s knows of %s"):format(play, step, table.concat(done, " "),
                            me.short, one.short)
                        same(table.concat(got, ","), want, how)
                        if who and group then
                            same(group.leader .. " " .. group.many .. " " .. (group.roles or ""), who, how .. ", whom they need")
                        end
                    end
                end
                Stands(me, ("play %d, step %d, %s"):format(play, step, me.short))
            end
            if C.Failed() > 20 then C.Done() end
        end
    end
    Fine(net, "play " .. play)
end

C.Done()
