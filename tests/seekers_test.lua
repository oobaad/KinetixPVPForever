-- KinetixPVPForever's groups for dungeons and raids (DungeonGroups.lua): who says what he is up for and what he plays
-- (LookPage.lua), how the others' addons hear it and show it (GroupsPage.lua, GroupRows.lua), what ends it, the alerts for
-- it (Alerts.lua), and those he did them with before (Teammates.lua, HistoryPve.lua). Several made-up games, each a player
-- with the addon, and what goes between them (network.lua). Every name in it is made up.
-- usage (from the project's folder): lua tests/seekers_test.lua KinetixPVPForever [stop|-] [random plays: 12]
--   [other ones: 1, 2, ...]
local C = dofile("tests/company.lua")("pvp seekers")
local Places, Read, Plain, same = C.Places, C.Read, C.Plain, C.same
local Pass, Come, Fine, Guild = C.Pass, C.Come, C.Fine, C.Guild
local Seen = Read.Seen

local SETTLE, PACE, SHORT = 4, 61, 14
local SCHOLO, MAIN, DEEPS, ONYXIA, DEPTHS = "run:797", "run:816", "run:3052", "run:838", "run:811"

------------------------------------------------------------------ what the tests do and look at

-- The guild of company.lua with gear, each with the window's tab PVE in front.
local WORTH = { Odoba = 61, Grimtusk = 57, Zulgar = 63, Mortis = 55 }
local function Team(more)
    local net, odoba, grim, zul, mortis = Guild(function(net, w)
        for _, one in ipairs(net.worlds) do one.game.gearLevel = WORTH[one.short] or 50 end
        if more then more(net, w) end
    end)
    for _, w in ipairs(net.worlds) do
        if w.ns.Pve then w.ns.Menu.Turned("pve") end          -- an older version has no such half
        w.ns.Page("groups")
        Come(w)
    end
    Pass(net, SETTLE)
    return net, odoba, grim, zul, mortis
end
-- A page: the list Now of Groups, by itself; what is in the list at the right, and what stands at the left.
local function Open(w, key, side, here)
    w.ns.Page(key or "groups", side or "pve", here)
    Come(w)
    return Seen(w)
end
local function List(w, ...)
    Open(w, ...)
    return Plain(Seen.Whole(w))
end
local function Left(w, ...) return Plain(Open(w, ...).Left()) end
-- The row of somebody or something in it, in words.
local function Row(w, name, ...)
    for line in (List(w, ...) .. "\n"):gmatch("([^\n]*)\n") do
        if line:find("%f[%w]" .. name .. "%f[^%w]") then return line end
    end
    return "none"
end
-- The same of a group, with the signs of what its leader plays and of whom they need.
local function Group(w, name) return Row(w, name) .. " " .. Seen(w).Roles(name) end
local function Tip(w, words, n)
    Come(w)
    return Plain(Seen(w).Tip(words, n))
end
local function Pick(w, words, n)
    Seen(w).Click(words, n)
    Come(w)
end
-- The page where he says what he is up for: the pictures, those picked in brackets, those that can not be in round ones; and
-- the boxes of the roles, ticked or not. A click on one of either.
local function Offers(w)
    Open(w, "look")
    local lines = {}
    Seen.Each(w, function(row)
        local some = {}
        for i, one in ipairs(row.frame.its) do
            some[i] = ((one.lit or one.state == "on") and "[%s]" or one.shut and "(%s)" or "%s"):format(one.words)
        end
        lines[#lines + 1] = some[1] and table.concat(some, ", ") or row.words
    end)
    return table.concat(lines, " | ")
end
local function Roles(w) return Offers(w):match("| ([YW][oe]u? [pn][le][ae][yd] | .*)") or "none" end
local function Say(w, ...)
    Open(w, "look")
    for _, words in ipairs({ ... }) do Pick(w, words) end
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
-- One picks what he is up for, and what he plays or his group needs.
local function Up(w, ...)
    for _, key in ipairs({ ... }) do w.ns.Queue.Look(key) end
end

------------------------------------------------------------------ nobody is up for anything

do
    local net, odoba, grim, zul = Team()
    same(Offers(odoba), "Raids | Barrow Deeps, Hyjal, Onyxia | Dungeons | All dungeons › | UBRS, Scholomance, Strat Main | Strat Service, "
        .. "DM West, DM North | LBRS, DM East, BRD | Sunken Temple | You play | Tank, Damage",
        "the pictures, the raids first; a warrior tanks or does damage, and has not said which")
    same(List(odoba), "No one is up for a dungeon or raid right now / Your guild, communities and friends show up here / as soon as they "
        .. "say what they're up for.\n3 online ›", "nobody is up for anything; how many are online with the addon")
    same(Roles(zul), "You play | Tank, Healer, Damage", "a shaman may do all of it")
    same(Roles(grim), "none", "a rogue does damage alone: nothing to pick")
    same(Left(odoba), "Look for a group", "himself")
    Open(odoba, "look")
    same(Tip(odoba, "Scholomance"), "Scholomance / Levels = 58–60 / Upgrades for you = 51 / Click: show your guild, communities and "
        .. "friends you're up for it", "a dungeon")
    same(Tip(odoba, "Barrow Deeps"), "The Barrow Deeps / Level = 60 / Players = 10 / Upgrades for you = 35 / Click: show your guild, "
        .. "communities and friends you're up for it", "a raid")
    same(Tip(odoba, "Tank"), "Tank / Click: one of my roles / Your guild, communities and friends see it next to your name.", "a role")
    Stands(odoba, "nobody up")
    Pick(odoba, "Tank")
    same(Roles(odoba), "You play | [Tank], Damage", "he tanks")
    same(Seen(odoba).Box("Tank") .. " " .. Seen(odoba).Box("Damage"), "on off", "the box is ticked")
    same(Tip(odoba, "Tank"), "Tank / Click: not my role any more / Your guild, communities and friends see it next to your name.",
        "the box, ticked")
    Pass(net, 330)
    Open(grim, "people")
    same(Seen(grim).Roles("Odoba") .. " " .. Tip(grim, "Odoba"), "T Odoba / Orc Warrior / Guild / Item level = 61 / Plays = tank / "
        .. "Right-click: whisper or invite", "the others see it once it is told")
    Fine(net, "nobody up")
end

------------------------------------------------------------------ one says what he is up for

do
    local net, odoba, grim, _, mortis = Team()
    Say(odoba, "Tank", "Scholomance", "Strat Main")
    Pass(net, SETTLE)
    same(Offers(odoba), "Raids | Barrow Deeps, Hyjal, Onyxia | Dungeons | All dungeons › | UBRS, [Scholomance], [Strat Main] | Strat "
        .. "Service, DM West, DM North | LBRS, DM East, BRD | Sunken Temple | You play | [Tank], Damage", "lit")
    same(Left(odoba, "look"), "‹ Groups\nUp for Scholomance or Strat Main\nTell the guild", "and what tells the guild")
    same(Left(odoba), "Up for Scholomance or Strat Main\nLook for a group", "at the left of Groups")
    same(Tail(odoba):gsub("%d%d%d%d%d%d%d%d%d%d", "AT"), ";;;;T;AT,797,816", "what he tells: as tank, since when, the numbers")
    same(List(grim), "Dungeons\nOdoba / Scholomance or Strat Main | Invite\n2 more online ›", "as a rogue sees it")
    same(Seen(grim).Roles("Odoba"), "T", "with the sign of a tank")
    same(Tip(grim, "Odoba"), "Odoba / Orc Warrior / Item level = 61 / Plays = tank / Looking for group / Scholomance = <1 min / "
        .. "Stratholme Main Gate = <1 min / Right-click: whisper or invite", "his row under the pointer")
    same(Tip(grim, "Odoba", 2), "Odoba / Orc Warrior / Guild / Item level = 61 / Plays = tank / Up for it = Scholomance or Strat Main",
        "his name under the figure")
    Open(odoba, "look")
    same(Tip(odoba, "Scholomance"), "Scholomance / Levels = 58–60 / Upgrades for you = 32 / Looking for group = <1 min / Click: not up "
        .. "for it any more", "his own picture of it, lit")
    Stands(odoba, "up for two")
    Open(grim)
    Stands(grim, "one is up for two")
    -- He stands there with him, and a click opens him on the page Guild.
    same(grim.ns.Party.Parts().cast[2].its.name, "Odoba Madeup", "beside the one who looks")
    Pick(grim, "Odoba")
    same(Read.Where(grim), "pve people", "a click on his row: the page Guild")
    same(Plain(Seen(grim).Left()), "Odoba\nWhisper | Invite", "with him at the left")
    same(Tip(grim, "Odoba"), "Odoba / Orc Warrior / Guild / Item level = 61 / Plays = tank / Up for it = Scholomance or Strat Main / "
        .. "Right-click: whisper or invite", "and what he is up for under the pointer")
    -- How many are up stands at the word Groups, that of the other tab at that tab.
    same(Seen(grim).Tabs() .. " " .. Seen(grim).Menu():match("Groups[^A-Z]*"), "PVP, [PVE] Groups, 1, ", "one here, none there")
    mortis.ns.Queue.Look("bg:489")
    Pass(net, SETTLE)
    Open(grim)
    same(Seen(grim).Tabs() .. " " .. Seen(grim).Menu():match("Groups[^A-Z]*"), "PVP, 1, [PVE] Groups], 1, ", "one here, one for a battleground")
    same(Tip(grim, "PVP"), "PVP / Battlegrounds, World PVP, duels and ranks. / Groups = 1", "and that tab says so")
    -- On the Summary how many are up stands on the picture of each dungeon, and who that is under the pointer.
    same(List(grim, "summary"), "Raids | this week\nBarrow Deeps | not entered\nHyjal | not entered\nOnyxia | 0 of 15 steps to attune\n"
        .. "Dungeons\nUBRS | level 59–60\n1 | Scholomance | level 58–60\n1 | Strat Main | level 58–60\nStrat Service | level 58–60\nAll "
        .. "dungeons ›", "on the two he is up for")
    same(Tip(grim, "Scholomance"), "Scholomance / Odoba = Looking for group / Levels = 58–60 / Upgrades for you = 24", "who")
    Stands(grim, "the numbers on the Summary")
    grim.ns.MinimapButton.Count()
    same(C.Tip(grim, grim.env.KinetixPVPForeverMinimapButton), "KinetixPVPForever | Drag to move | Mortis: Warsong Gulch | Odoba: "
        .. "Scholomance, Strat Main", "both at the minimap's button")
    -- On the dungeon's page.
    same(List(grim, "dungeon", "pve", { place = SCHOLO }):match("Up for it.*"), "Up for it\nOdoba / Warrior, item level 61 | Invite",
        "on the dungeon's page")
    -- Off again.
    Say(odoba, "Scholomance", "Strat Main")
    Pass(net, SETTLE)
    same(Tail(odoba), ";;", "nothing of it is told")
    same(List(grim), "No one is up for a dungeon or raid right now / Your guild, communities and friends show up here / as soon as they "
        .. "say what they're up for.\n3 online ›", "nobody is up for a dungeon any more")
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
    same(List(odoba) .. " " .. Seen(odoba).Roles("Zulgar"), "Dungeons\nZulgar / BRD or Scholomance | Group up\n2 more online › H",
        "a healer for the same: he can be asked")
    Pick(odoba, "Group up")
    Pass(net, 2)
    same(table.concat(odoba.invited, ", "), "", "asked, not invited yet")
    same(Alert(zul), "Odoba | wants to group up | Scholomance | [Group up]", "he is asked on a card")
    zul.click(zul.ns.Alerts.Parts().frame.chip)
    Pass(net, SETTLE)
    same(Roles(odoba), "We need | Tank, Healer, [Damage]", "a group of two: what it needs, told by who is in it")
    same(Left(odoba), "Zulgar\nUp for Scholomance\nLook for a group", "the two of them")
    same(Tail(odoba):gsub("%d%d%d%d%d%d%d%d%d%d", "AT"), ";;;;D;AT,797", "what the leader tells")
    same(tostring(zul.ns.char.seeks), "nil", "who came into his group is up for nothing by himself")
    same(List(grim), "Dungeons\nOdoba / Scholomance | needs | Ask to join\n1 more online ›", "as the rogue sees them")
    same(Seen(grim).Roles("Odoba"), "T D", "a tank, who needs damage")
    same(Tip(grim, "Odoba"), "Odoba / Orc Warrior / Item level = 61 / Plays = tank / With = Zulgar / Looking for more / Scholomance = <1 "
        .. "min / Needs = damage / Right-click: whisper or invite", "the group under the pointer")
    Stands(grim, "a group in the list")
    Open(odoba, "look")
    Stands(odoba, "his own group")
    -- By hand: they take a second healer.
    same(Tip(odoba, "Healer"), "Healer / Click: we need one", "a box, not ticked")
    Pick(odoba, "Healer")
    Pass(net, SETTLE)
    same(Roles(odoba), "We need | Tank, [Healer], [Damage]", "a healer is asked for besides")
    same(Group(grim, "Odoba"), "Odoba / Scholomance | needs | Ask to join T HD", "and told")
    Say(odoba, "Damage")
    Pass(net, SETTLE)
    same(Group(grim, "Odoba"), "Odoba / Scholomance | needs | Ask to join T H",
        "no damage any more: nothing for a rogue, he may ask all the same")
    -- The line in the guild's chat.
    same(odoba.ns.Queue.Words(true), "Up for Scholomance with Zulgar. Looking for a healer, whisper me \"inv\".", "what the guild is told")
    Say(odoba, "Tell the guild")
    same(odoba.told[#odoba.told][1], odoba.ns.Queue.Words(true), "in its chat")
    -- All three of them are nothing to name: they look for more.
    Say(odoba, "Tank", "Damage")
    Pass(net, SETTLE)
    same(Roles(odoba), "We need | [Tank], [Healer], [Damage]", "all three")
    same(Row(grim, "Odoba"), "Odoba / Scholomance, group of 2 | Ask to join", "told as looking for more")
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
    for _, needs in ipairs({ "T", "H", "D", "TH", "TD", "HD", "THD" }) do
        for role, words in pairs({ T = "Tank", H = "Healer", D = "Damage" }) do
            if (needs:find(role) ~= nil) ~= (odoba.ns.Queue.Mine().roles:find(role) ~= nil) then Say(odoba, words) end
        end
        Pass(net, SETTLE)
        -- He has not said what he plays himself: no sign before his name.
        same(Group(grim, "Odoba"), needs == "THD" and "Odoba / Onyxia, raid of 38 | Ask to join "
            or "Odoba / Onyxia | needs | Ask to join  " .. needs, "a raid that needs " .. needs)
        Stands(grim, "a raid that needs " .. needs)
        Stands(odoba, "one's own raid that needs " .. needs)
        Open(odoba)
        Stands(odoba, "on Groups, one's own raid that needs " .. needs)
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
    same(Offers(odoba), "Raids | [Barrow Deeps], Hyjal, Onyxia | Dungeons | All dungeons › | UBRS, (Scholomance), (Strat Main) | (Strat "
        .. "Service), (DM West), (DM North) | (LBRS), (DM East), (BRD) | (Sunken Temple) | We need | Tank, Healer, Damage",
        "five: full for the dungeon, not for the raid")
    same(tostring(odoba.ns.char.seeks[SCHOLO]) .. " " .. tostring(odoba.ns.char.seeks[DEEPS]), "nil true", "that one is over")
    same(Tip(odoba, "Scholomance"), "Scholomance / Levels = 58–60 / Upgrades for you = 51 / Your group is too large for it.",
        "and can not be picked")
    Stands(odoba, "none of the dungeons for five")
    -- A look into a dungeon ends nothing, the first boss does.
    odoba.dungeon(289)
    Pass(net, SETTLE)
    same(tostring(odoba.ns.char.seeks ~= nil), "true", "inside: still up")
    odoba.boss(1, "Kirtonos", 40)
    Pass(net, SETTLE)
    same(tostring(odoba.ns.char.seeks), "nil", "a boss is dead")
    same(Left(odoba), "Grimtusk | Zulgar | Mortis | Kazgar\nIn Scholomance, 0 of 12 bosses\nLook for a group", "on a run")
    Stands(odoba, "on a run, with four others")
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
    same(Row(grim, "Odoba"), "Odoba / Barrow Deeps | Invite", "up again")
    Pass(net, 7200)
    same(tostring(odoba.ns.char.seeks), "nil", "two hours are over")
    same(Row(grim, "Odoba"), "none", "and nobody shows him as up")
    -- A reload keeps it, a login does not.
    Up(odoba, DEEPS)
    Pass(net, SETTLE)
    odoba = net.again(odoba, 2)
    net.login(odoba, true)
    Pass(net, SETTLE)
    same(tostring(odoba.ns.char.seeks and odoba.ns.char.seeks[DEEPS]), "true", "a reload keeps it")
    same(Row(grim, "Odoba"), "Odoba / Barrow Deeps | Invite", "and the others show him still")
    odoba = net.again(odoba, 90)
    net.login(odoba)
    Pass(net, SHORT)
    same(tostring(odoba.ns.char.seeks), "nil", "a login ends it")
    same(Row(grim, "Odoba"), "none", "for the others too")
    Fine(net, "what ends it")
end

------------------------------------------------------------------ older versions, and what else may come

-- One page's text of a version from before, as far as it goes: what stands in its window, by the words.
local OLD = dofile("tests/older.lua")("1.2.0")
if OLD then
    local net, odoba = Team(function(net)
        net.add("Kazgar", { total = 3000, class = "HUNTER", raceID = 2 }, true, OLD)
    end)
    local kazgar = net.worlds[5]
    Up(odoba, SCHOLO)
    odoba.ns.Queue.Look("bg:529")
    Pass(net, SETTLE)
    local group = kazgar.ns.Queue.Group("Odoba Madeup")
    same(group.state .. " " .. #group.fields .. " " .. group.fields[1].key, "look 1 bg:529",
        "1.2.0 hears of the battleground, and of nothing else")
    kazgar.ns.Queue.Look("bg:489")
    Pass(net, SETTLE)
    same(Row(odoba, "Kazgar"), "none", "he is up for no dungeon")
    same(Row(odoba, "Kazgar", "groups", "pvp"), "3 | Kazgar / Warsong | Group up", "but for that")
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
    same(Row(odoba, "Grimtusk") .. " " .. Seen(odoba).Roles("Grimtusk"), "Grimtusk / Scholomance, Strat Main or Thanes | Invite TD", "and shown")
    Stands(odoba, "up for three")
    Fine(net, "other words")
end

-- What somebody is up for in the other tab is told under the pointer, so that one knows what he is at.
do
    local net, odoba, grim, zul, mortis = Team()
    net.unite(grim, zul)
    net.group({ grim, zul })
    Pass(net, SETTLE)
    Up(grim, SCHOLO, MAIN)
    mortis.queue("Warsong Gulch")
    Pass(net, SETTLE)
    same(Row(odoba, "Mortis"), "none", "in a queue for a battleground: not among those for dungeons")
    Open(odoba, "people")
    same(Tip(odoba, "Mortis"), "Mortis / Undead Mage / Guild / Item level = 55 / Plays = damage / Queued = Warsong Gulch / Right-click: "
        .. "whisper or invite", "under the pointer on the page Guild")
    mortis.queue("Warsong Gulch", "active")
    Pass(net, SETTLE)
    Open(odoba, "people")
    same(Tip(odoba, "Mortis"), "Mortis / Undead Mage / Guild / Item level = 55 / Plays = damage / In Warsong Gulch / Right-click: whisper "
        .. "or invite", "inside it")
    net.zone(zul, "Scholomance")
    odoba.fire("GUILD_ROSTER_UPDATE", false)
    Pass(net, SETTLE)
    Open(odoba, "people")
    same(Tip(odoba, "Zulgar"), "Zulgar / Troll Shaman / Guild / Item level = 63 / In Scholomance / Right-click: whisper or invite", "in a dungeon")
    Open(odoba, "people", "pvp")
    same(Tip(odoba, "Zulgar"), "Zulgar / Troll Shaman / Guild / Rank = 1 Scout / Rank Points = 1,500 / Kills = 812 / Rare set = 3 of 8 / "
        .. "Epic set = 1 of 8 / In Scholomance / Right-click: whisper or invite", "the same from the tab PVP")
    net.zone(zul, nil)
    odoba.fire("GUILD_ROSTER_UPDATE", false)
    Pass(net, SETTLE)
    same(Row(odoba, "Grimtusk", "groups", "pvp"), "none", "up for two dungeons: not among those for battlegrounds")
    Open(odoba, "people", "pvp")
    same(Tip(odoba, "Grimtusk"), "Grimtusk / Orc Rogue / Guild / Rank = 9 Centurion / Rank Points = 12,500 / Kills = 812 / Rare set = 3 "
        .. "of 8 / Epic set = 1 of 8 / Up for it = Scholomance or Strat Main / Right-click: whisper or invite", "under the pointer")
    -- Where nothing else is known, as before.
    Up(grim, SCHOLO, MAIN)
    Pass(net, SETTLE)
    Open(odoba, "people", "pvp")
    same(Tip(odoba, "Grimtusk"), "Grimtusk / Orc Rogue / Guild / Rank = 9 Centurion / Rank Points = 12,500 / Kills = 812 / Rare set = 3 "
        .. "of 8 / Epic set = 1 of 8 / Right-click: whisper or invite", "up for nothing any more")
    Fine(net, "what a group is up for in the other half")
end
-- The longest name with the longest of them, in both tabs: the row holds all of it.
do
    local LONG = "Abcdefghijkl"
    local net, odoba = Team(function(net)
        net.add("Abcdefghijkl", { total = 16000, class = "WARRIOR", raceID = 8, surname = "Mnopqrstuvwx" })
    end)
    local long = net.worlds[5]
    for _, its in ipairs({ { { SCHOLO, MAIN }, "Scholomance or Strat Main" }, { { "run:837", "run:812" }, "LBRS or UBRS" },
        { { "run:1603", "run:814", "run:815" }, "DM West, DM North or Strat Service" } }) do
        Up(long, table.unpack(its[1]))
        Pass(net, SETTLE)
        same(Row(odoba, LONG), LONG .. " / " .. its[2] .. " | Invite", "the row of the longest name, " .. table.concat(its[1], ", "))
        Stands(odoba, "the longest name, " .. table.concat(its[1], ", "))
        Open(odoba, "people")
        Stands(odoba, "the longest name on the page Guild")
        Up(long, table.unpack(its[1]))
        Pass(net, SETTLE)
    end
    long.queue("Warsong Gulch")
    long.queue("Darkspear Islands")
    Pass(net, SETTLE)
    same(Row(odoba, LONG, "groups", "pvp"), "10 | Abcdefghijkl / Warsong or Darkspear | Ask to join", "in two queues")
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
    same(C.Tip(odoba, odoba.ns.Alerts.Parts().frame.chip), "Click: invite them to your group", "its button")
    odoba.ns.char.side = nil
    odoba.click(odoba.ns.Alerts.Parts().frame)
    same(tostring(odoba.ns.IsOpen()) .. " " .. Read.Where(odoba), "true pve groups", "a click opens the tab it is about")
    odoba.ns.Toggle()
    Pass(net, PACE)
    -- For a battleground: the other tab.
    mortis.ns.Queue.Look("bg:489")
    Pass(net, SETTLE)
    same(Alert(odoba), "Mortis | is up for | Warsong Gulch | [Invite]", "one for a battleground")
    odoba.click(odoba.ns.Alerts.Parts().frame)
    same(Read.Where(odoba), "pvp groups", "a click opens that tab")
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
    same(tostring(odoba.ns.db.quiet.dungeon) .. " " .. tostring(odoba.ns.db.quiet.raid) .. " " .. tostring(odoba.ns.db.quiet.week),
        "true true true", "he wanted none before")
    same(tostring(grim.ns.db.quiet.dungeon) .. " " .. tostring(grim.ns.db.quiet.raid) .. " " .. tostring(grim.ns.db.quiet.week),
        "nil nil nil", "on for everyone else")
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
    same(Alert(grim), "Zulgar | is up for | Onyxia's Lair | [Invite]", "the raid is told, the dungeon is not")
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
    Open(odoba)
    Pick(odoba, "Past groups")
    same(Plain(Seen.Whole(odoba)), "Grimtusk, Drozz, Zulgar | 2 cleared\nGrimtusk | 1 cleared\nAlone | 1 cleared",
        "past groups: how many they cleared together")
    same(Plain(Seen(odoba).Left()), "2 | cleared together\nYour runs together › | Invite 2", "the first of them at the left")
    Stands(odoba, "past groups")
    Pick(odoba, "Grimtusk")
    same(Plain(Seen(odoba).Left()), "1 | cleared together\nYour runs together › | Invite", "the one with him alone")
    same(Tip(odoba, "1"), "Grimtusk and you / Online = Grimtusk / Scholomance = 1 clear / Last run = Today, 6:36 AM",
        "what they did, under the pointer")
    Stands(odoba, "another group")
    Pick(odoba, "Grimtusk, Drozz, Zulgar")
    Pick(odoba, "Your runs together ›")
    same(Read.Where(odoba) .. " " .. Seen(odoba).Right():match("^[^\n]*"), "pve history All | Grimtusk, Drozz and Zulgar",
        "their runs in the History")
    local rows = 0
    Seen.Each(odoba, function(row) rows = rows + (row.frame.its.heads and 0 or 1) end)
    same(rows, 3, "three of them")
    Stands(odoba, "the runs with a group")
    -- The names under a run lead back to the group.
    same(Plain(Seen(odoba).Left()), "Blackrock Depths | 4:43 PM, 10:00\nCleared\n3 of 19 bosses\nwith Grimtusk, Drozz and Zulgar ›",
        "the run at the left")
    same(Tip(odoba, "with Grimtusk, Drozz and Zulgar ›"), "With / Grimtusk / Drozz / Zulgar / Click: their group, to invite them again",
        "the names under the run")
    Pick(odoba, "with Grimtusk, Drozz and Zulgar ›")
    same(Read.Where(odoba) .. " " .. odoba.ns.Menu.At().here.list, "pve groups past", "their group")
    same(Plain(Seen(odoba).Left()), "2 | cleared together\nYour runs together › | Invite 2", "the same one")
    Pick(odoba, "Players")
    same(Plain(Seen.Whole(odoba)), "Grimtusk | 3 cleared\nZulgar | 2 cleared\nDrozz | 2 cleared", "the players")
    same(Plain(Seen(odoba).Left()), "Grimtusk | Zulgar\n3 clears | 2 clears", "the two he cleared most with")
    Stands(odoba, "players")
    same(Tip(odoba, "Grimtusk", 2), "Grimtusk / Orc Rogue / Guild / Item level = 57 / Plays = damage / Together = 3 clears",
        "one under the pointer")
    -- In the other tab these lists are those of the battlegrounds.
    same(List(odoba, "groups", "pvp", { list = "players" }), "No players yet / Everyone you queue with from now on shows up here, / with "
        .. "your record together.", "none of them there")
    Pass(net, SETTLE)
    -- On a dungeon's page: who cleared it with him.
    same(List(odoba, "dungeon", "pve", { place = SCHOLO }):match("Online.*"), "Online\nGrimtusk / 2 clears with you | Invite\n"
        .. "Zulgar / 1 clear with you | Invite", "a dungeon's page: who cleared it with him")
    same(Plain(Seen.To(odoba, "Grimtusk").Tip("Grimtusk")), "Grimtusk / Orc Rogue / Item level = 57 / Plays = damage / Together = 3 "
        .. "clears / Where = Orgrimmar / Right-click: whisper or invite", "one of them under the pointer")
    same(Seen.To(odoba, "Online").Tip("Online"), "Online / They have cleared it with you before", "and what they are there for")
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
            next.ns.Menu.Turned("pve")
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
