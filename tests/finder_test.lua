-- KinetixPVPForever and the game's own group finder (Activity.lua, Queue.lua, DungeonGroups.lua, GroupUp.lua, Alerts.lua):
-- what someone lists himself or his group for there is told, heard and shown like what he says in the addon or queues for:
-- all of up to sixteen at once, battlegrounds too; the card for the others, the one for him as he begins, "Group up?" for
-- two who are up for the same dungeon by themselves; what it leaves alone; and what older versions make of it. Several
-- made-up games, each a player with the addon, and what goes between them (network.lua). Every name in it is made up.
-- usage (from the project's folder): lua tests/finder_test.lua KinetixPVPForever
local C = dofile("tests/company.lua")("pvp finder")
local Read, Plain, check, same = C.Read, C.Plain, C.check, C.same
local Pass, Tip, Fine, Guild = C.Pass, C.Tip, C.Fine, C.Guild

local SETTLE = 4
local BACK = { Grimtusk = "Grimtusk Madeup", Odoba = "Odoba Madeup", Zulgar = "Zulgar Madeup", Mortis = "Mortis Madeup" }

------------------------------------------------------------------ what the tests do and look at

local function Alert(w) return Plain(Read.Alert(w)) end
local function Press(w) w.click(C.Card(w).chip) end
-- The last of what one told of his queues, and its length.
local function Said(w)
    for i = #w.sent, 1, -1 do
        local text = w.sent[i].text
        if text:find("^[QA]1;") then return text, #text end
    end
end
-- What one's addon knows of another: the dungeons and raids he is up for; and the battlegrounds, "L" where he is listed for
-- one in the group finder; since how many seconds, where asked for.
local function Keys(w, list, times)
    local words = {}
    for i, its in ipairs(list or {}) do
        words[i] = its.key .. (its.listed and " L" or "") .. (times and " " .. math.floor(w.server - its.at) or "")
    end
    return table.concat(words, ", ")
end
local function Runs(w, name, times) return Keys(w, w.ns.DungeonGroups.Held(BACK[name]), times) end
local function Fields(w, name, times)
    local its = w.ns.Queue.Heard(BACK[name])
    return Keys(w, its and its.looking, times)
end
-- All alerts one gets within so many seconds, each once.
local function Alerts(net, w, seconds)
    local list, was = {}, Alert(w)
    for _ = 1, seconds do
        Pass(net, 1)
        local now = Alert(w)
        if now ~= was and now ~= "none" then list[#list + 1] = now end
        was = now
    end
    return table.concat(list, "\n")
end

------------------------------------------------------------------ all of them are told

do
    local net, odoba, grim = Guild()
    -- Sixteen, as they lie: dungeons, raids, and one battleground of each.
    odoba.game.ticked = "TD"
    odoba.lists(816, 924, 1603, 797, 811, 813, 814, 815, 812, 837, 838, 2101, 932, 930, 1992, 808)
    Pass(net, SETTLE)
    local text, long = Said(odoba)
    same(text:gsub("%d%d%d%d%d%d%d%d%d%d", "AT"), "Q1;60;1;Odoba Madeup;;;489:AT,529:AT,30:AT,2997:AT;797,808,811,812,813,814,"
        .. "815,816,837,838,924,930,932,1603,1992,2101,AT;TD", "what he tells: in their order, and since when")
    check(long <= odoba.ns.Share.LONGEST, "in one message: " .. long)
    same(Runs(grim, "Odoba"), "run:797, run:808, run:811, run:812, run:813, run:814, run:815, run:816, run:837, run:838, "
        .. "run:1603, run:3052", "each dungeon and raid is heard")
    same(Fields(grim, "Odoba"), "bg:489 L, bg:529 L, bg:30 L, bg:2997 L", "and each battleground")
    same(grim.ns.Queue.Heard("Odoba Madeup").roles, "TD", "with the roles he has ticked there")
    -- Under the pointer each of them has a line of its own.
    local group = grim.ns.Queue.Group("Odoba Madeup")
    local words, most, names = grim.ns.Activity.Listed(group)
    same(words .. " / " .. most .. " / " .. #names, "Scholomance, Zul'Farrak, 14 more / 40 / 16", "in words: two of them, how "
        .. "many more, how many at the most")
    local lines = grim.ns.Activity.Tell(group, grim.ns.Share.There())
    same(#lines .. " " .. lines[1][1] .. ": " .. lines[1][2], "17 Listed for: Scholomance", "and all of them, then where he is")
    -- Whatever else one can be listed for is told along, and is nothing he is up for here.
    odoba.lists(866, 873)
    Pass(net, SETTLE)
    same(Runs(grim, "Odoba") .. "|" .. Fields(grim, "Odoba"), "|", "zones: up for nothing")
    same((grim.ns.Activity.Listed(grim.ns.Queue.Group("Odoba Madeup"))), "Arathi Highlands, Alterac Mountains", "but listed for them")
    odoba.lists()
    Pass(net, SETTLE)
    same(tostring(grim.ns.Activity.Listed(grim.ns.Queue.Group("Odoba Madeup"))) .. " " .. tostring(odoba.ns.char.listed), "nil nil",
        "listed for nothing any more")
    Fine(net, "sixteen of them")
end

-- The longest it can get: all of his level, picked here besides, the longest name, a letter of two bytes each.
do
    local LONG = ("\195\132"):rep(12)
    local net = Guild(function(net)
        local w = net.add(LONG, { total = 3000, class = "WARRIOR", raceID = 2, surname = LONG })
        for week = 1, 9 do w.game.finished[96911 + week] = true end     -- at the last week, whose number is the longest
        w.game.taken[96921] = { 1, 4 }
    end)
    local long, grim = net.worlds[5], net.worlds[2]
    for _, its in ipairs(long.ns.DungeonGroups.Keys(60)) do long.ns.Queue.Look(its) end
    for _, key in ipairs({ "bg:489", "bg:529", "bg:30", "bg:2997", "world", "week:10" }) do long.ns.Queue.Look(key) end
    long.game.ticked = "TD"
    long.lists(816, 924, 1603, 797, 811, 813, 814, 815, 812, 837, 838, 2101, 932, 930, 1992, 2102)
    Pass(net, SETTLE)
    local text, size = Said(long)
    check(size <= long.ns.Share.LONGEST, "the longest is in one message: " .. size)
    check(text:find(";TD;%d+,810$") ~= nil, "to its end, and what is not listed there besides: " .. text)
    same(#grim.ns.DungeonGroups.Held(long.full), 13, "what is listed is heard, whatever had no room")
    BACK.Long = long.full
    same(Fields(grim, "Long"), "bg:489 L, bg:529 L, bg:30 L, bg:2997 L, world, week:10", "and all the rest of it, the week too")
    Fine(net, "the longest")
end

------------------------------------------------------------------ the cards

-- Someone lists himself: the others get the same card as for a queue, those for a battleground, a dungeon and a raid.
do
    local net, odoba, grim, zul = Guild()
    grim.game.ticked = "D"
    grim.lists(924)
    Pass(net, SETTLE)
    same(Alert(odoba), "Grimtusk | is up for | Warsong Gulch | [Invite]", "for a battleground")
    zul.game.ticked = "H"
    zul.lists(797, 838)
    Pass(net, 65)
    same(Alert(odoba), "Zulgar | is up as healer for | Scholomance, Onyxia | [Invite]", "for a dungeon and a raid, as healer")
    Press(odoba)
    same(table.concat(odoba.invited, ", "), "Zulgar Madeup", "invited")
    Fine(net, "the cards")
end
-- For a dungeon below one's level there is none: it shows on the page alone. For one he is up for himself there is.
do
    local net, odoba, grim = Guild()
    grim.lists(805)
    same(Alerts(net, odoba, 70), "", "nothing for one of level 60")
    same(Runs(odoba, "Grimtusk"), "run:805", "though he knows of it")
    odoba.lists(805)
    Pass(net, SETTLE)
    same(Alert(odoba), "Grimtusk | is up as damage for | Scarlet Graveyard | [Group up]", "up for it himself: he is asked")
    Fine(net, "below his level")
end
-- He lists himself, or queues, and sees who is at it already: one card, that of the one most are up for.
do
    local net, odoba, grim, zul, mortis = Guild()
    net.group({ zul, mortis })
    Pass(net, SETTLE)
    net.lists(zul, 816, 797)
    grim.lists(811)
    Alerts(net, odoba, 200)
    local went = Alert(odoba)
    same(went, "none", "all of that is over")
    odoba.lists(811, 816)
    local seen = Alerts(net, odoba, 45)
    check(seen:find("^Grimtusk | is up as damage for | Blackrock Depths | %[Group up%]") ~= nil, "who is alone as he is, first: " .. seen)
    check(seen:find("\nZulgar +1 | are up for | Stratholme Main Gate", 1, true) ~= nil, "then the group: " .. seen)
    -- Nothing new is nothing to tell.
    odoba.fire("LFG_LIST_ACTIVE_ENTRY_UPDATE", false)
    same(Alerts(net, odoba, 20), "", "no second time")
    Fine(net, "who is at it already")
end
-- The same for a battleground of the group finder, and with the switch off.
for _, on in ipairs({ true, false }) do
    local net, odoba, grim, zul = Guild()
    net.group({ grim, zul })
    for _, w in ipairs({ grim, zul }) do w.queue("Arathi Basin", nil, nil, true) end
    Alerts(net, odoba, 200)
    if not on then C.Turn(odoba, "match", false) end
    odoba.lists(930)
    same(Alerts(net, odoba, 20), on and "Grimtusk +1 | queued for | Arathi Basin | [Ask to join]" or "", "listed for the one they "
        .. "are queued for, " .. (on and "on" or "off"))
    Fine(net, "a battleground there")
end

-- One he is up for here already and lists himself for there too is one thing, not two; and he still is once the listing goes.
do
    local net, odoba, grim = Guild()
    odoba.ns.Queue.Look("bg:489")
    Pass(net, SETTLE)
    odoba.lists(924, 797)
    Pass(net, SETTLE)
    same(Fields(grim, "Odoba") .. "; " .. Runs(grim, "Odoba"), "bg:489 L; run:797", "picked here and listed there")
    odoba.lists()
    Pass(net, SETTLE)
    same(Fields(grim, "Odoba") .. "; " .. Runs(grim, "Odoba"), "bg:489; ", "the listing gone")
    Fine(net, "picked and listed")
end
-- A friend without the addon whose group the game itself tells of as listed there: a dungeon's shows in dungeons and raids, a
-- battleground's in the other tab.
do
    local net, odoba = Guild()
    local function Friend(name, number)
        return { { characterName = name .. " Madeup", isOnline = true, clientProgram = "WoW", wowProjectID = 5,
            gameAccountID = number, playerGuid = "Player-9-" .. number, factionName = "Horde", className = "Mage",
            classFilename = "MAGE", characterLevel = 60, areaName = "Stonard" } }
    end
    odoba.game.bnet = { Friend("Moktar", 77), Friend("Brugg", 78) }
    odoba.fire("BN_FRIEND_INFO_CHANGED", 1)
    Pass(net, 100)
    odoba.game.social = { { guid = "Party-1", listed = { 797, 924 }, members = { "Player-9-77" } },
        { guid = "Party-2", listed = { 924 }, members = { "Player-9-78" } } }
    for i = 1, 2 do odoba.fire("SOCIAL_QUEUE_UPDATE", "Party-" .. i, 1) end
    local function Page(side)
        odoba.ns.Page("groups", side, {})
        odoba.ns.Redraw()
        C.Come(odoba)
        return Plain(Read.Seen(odoba).Right())
    end
    Pass(net, SETTLE)
    same(Alert(odoba), "Brugg, Moktar | are up for | Warsong Gulch | [Invite all (2)]", "the first card")
    same(Page("pve"), "Now | Past groups | Players\nDungeons\nMoktar / Scholomance | Invite\n3 more online ›", "listed for a dungeon")
    same(Page("pvp"), "Now | Past groups | Players\nBattlegrounds\nBrugg / Warsong | Invite\nMoktar / Warsong | Invite\n3 more online ›",
        "listed for a battleground")
    same(Alerts(net, odoba, 130), "Moktar | is up for | Scholomance | [Invite]", "and the cards")
    Fine(net, "friends listed there")
end

------------------------------------------------------------------ in the guild's chat

-- So many that the line would be too long for one: by their short names, the last of them by their number; with others in his
-- group, and whom it needs.
do
    local net, odoba, grim, zul = Guild()
    odoba.game.role = "TANK"
    net.group({ odoba, grim, zul })
    local function Says(what, pve, wanted)
        local line = odoba.ns.Queue.Words(pve)
        same(Plain(line), wanted, what)
        check(#line <= 255, "no longer than one line: " .. #line)
    end
    odoba.lists(816, 924, 1603, 797, 811, 813, 814, 815, 812, 837, 838, 2101, 932, 930, 1992, 808)
    Pass(net, SETTLE)
    Says("dungeons and raids", true, "Up for Zul'Farrak, Blackrock Depths, Dire Maul East, Dire Maul West, Dire Maul North, Lower "
        .. "Blackrock Spire, Upper Blackrock Spire, Scholomance, Stratholme Main Gate, Stratholme Service Gate, Onyxia's Lair and The "
        .. "Barrow Deeps, 3 of us, whisper me \"inv\".")
    Says("battlegrounds", false, "Up for Warsong Gulch, Arathi Basin, Alterac Valley and Darkspear Islands with Grimtusk and Zulgar. "
        .. "Room for 12 more, whisper me \"inv\".")
    odoba.lists(816, 1603, 797, 811, 813, 814, 815, 812, 837, 838, 2101, 809, 810, 808)
    Pass(net, SETTLE)
    Says("two more dungeons", true, "Up for Zul'Farrak, Maraudon, Sunken Temple, BRD, DM East, DM West, DM North, LBRS, UBRS, "
        .. "Scholomance, Strat Main, Strat Service, Onyxia, Barrow Deeps, 3 of us, whisper me \"inv\".")
    odoba.lists(816, 1603, 797, 811, 813, 814, 815, 812, 837, 838, 2101, 809, 810, 808, 827, 828)
    Pass(net, SETTLE)
    local ALL = "Up for SM Armory, SM Cathedral, Zul'Farrak, Maraudon, Sunken Temple, BRD, DM East, DM West, DM North, LBRS, UBRS, "
        .. "Scholomance, Strat Main, Strat Service, Onyxia, Barrow Deeps, 3 of us, whisper %s \"inv\"."
    Says("as many as there can be", true, ALL:format("me"))
    net.group({ zul, grim, odoba })
    odoba.lists(816, 1603, 797, 811, 813, 814, 815, 812, 837, 838, 2101, 809, 810, 808, 827, 828)
    Pass(net, SETTLE)
    Says("and another one leads", true, ALL:format("Zulgar"))
    Fine(net, "a long line")
    -- In another tongue there are no short names: the last of them by their number.
    net, odoba, grim, zul = Guild(function(_, his)
        his.game.tongue, his.game.activities = "deDE", {}
        for i, number in ipairs({ 797, 811, 812, 813, 814, 815, 816, 837 }) do
            his.game.activities[number] = { ("Ein Verlies mit langem Namen %d"):format(i), 5 }
        end
    end)
    net.group({ odoba, grim, zul })
    odoba.lists(797, 811, 812, 813, 814, 815, 816, 837)
    Pass(net, SETTLE)
    local NAME = "Ein Verlies mit langem Namen "
    Says("in another tongue", true, "Up for " .. NAME .. table.concat({ 2, 4, 5, 6, 3, 8 }, ", " .. NAME)
        .. ", 2 more, 3 of us, whisper me \"inv\".")
end

------------------------------------------------------------------ group up

-- Two by themselves for the same dungeon: each is asked; both say yes, and who was listed last invites.
do
    local net, odoba, grim, zul = Guild()
    odoba.lists(797, 816)
    Pass(net, 100)
    grim.lists(811, 797)
    Pass(net, SETTLE)
    same(Alert(grim), "Odoba | is looking for a group too | Scholomance | [Group up]", "he sees who is alone at the same; "
        .. "he has not said what he plays")
    same(Alert(odoba), "Grimtusk | is up as damage for | Scholomance | [Group up]", "and so does the other")
    same(Tip(grim, C.Card(grim).chip), "Group up | Odoba | Click: ask them. If they say yes too, you're in one group.",
        "its button")
    Press(grim)
    Pass(net, 2)
    same(Alert(odoba), "Grimtusk | wants to group up | Scholomance | [Group up]", "one yes: the other is asked in place")
    same(#odoba.invited + #grim.invited, 0, "nobody is invited yet")
    Press(odoba)
    Pass(net, SETTLE)
    same(table.concat(odoba.invited, ", ") .. "/" .. table.concat(grim.invited, ", "), "/Odoba Madeup", "who was listed last "
        .. "invites")
    same(Alert(grim), "Odoba | is in your group now | Scholomance", "together: for the one both wanted")
    same(Alert(odoba), "Grimtusk | is in your group now | Scholomance", "both see it")
    -- The group is what is listed now: by who leads it, and told by both.
    Pass(net, SETTLE)
    same(Runs(zul, "Grimtusk"), "run:797, run:811", "listed as before")
    same(Runs(zul, "Odoba"), "run:797, run:811", "and he with it: his own listing is over")
    same(tostring(zul.ns.Queue.Heard("Grimtusk Madeup").many), "2", "two of them")
    Fine(net, "grouped up for a dungeon")
end
-- Who is listed there loses that as he joins another: so he invites, though the other one wanted it first. And one who says
-- it here alone goes to him.
do
    local net, odoba, grim = Guild()
    odoba.ns.Queue.Look("run:797")
    Pass(net, 30)
    grim.lists(797)
    Pass(net, SETTLE)
    Press(odoba)
    Pass(net, 2)
    Press(grim)
    Pass(net, SETTLE)
    same(table.concat(odoba.invited, ", ") .. "/" .. table.concat(grim.invited, ", "), "/Odoba Madeup", "who is listed invites")
    same(Alert(odoba), "Grimtusk | is in your group now | Scholomance", "together")
    same(tostring(odoba.ns.char.seeks), "nil", "in his group he is up for nothing by himself")
    Fine(net, "who leads")
end
-- Both by the addon alone: by name, the same for both; no question where one says no.
do
    local net, odoba, grim = Guild()
    odoba.ns.Queue.Look("run:797")
    grim.ns.Queue.Look("run:797")
    Pass(net, SETTLE)
    Press(grim)
    Pass(net, 2)
    Press(odoba)
    Pass(net, SETTLE)
    same(#odoba.invited + #grim.invited, 1, "one of them invites")
    same(Alert(odoba) .. " / " .. Alert(grim), "Grimtusk | is in your group now | Scholomance / Odoba | is in your group now | "
        .. "Scholomance", "together")
    Fine(net, "both by the addon")
end
-- Several alone for the same: one card, one group.
do
    local net, odoba, grim, zul, mortis = Guild()
    for _, w in ipairs({ grim, zul, mortis }) do w.lists(797) end
    Alerts(net, odoba, 100)
    odoba.lists(797, 816)
    Pass(net, SETTLE)
    same(Alert(odoba), "Grimtusk, Mortis +1 | are looking for a group too | Scholomance | [Group up]", "all three of them")
    same(Tip(odoba, C.Card(odoba).chip), "Group up | Grimtusk, Mortis, Zulgar | Click: ask all of them. Whoever says yes too "
        .. "is in your group.", "its button")
    for _, w in ipairs({ odoba, grim, zul, mortis }) do
        if Alert(w):find("Group up", 1, true) then Press(w) end
        Pass(net, 2)
    end
    Pass(net, 20)
    same(odoba.ns.Queue.Mine().many, 4, "one group of four")
    Fine(net, "several alone")
end
-- Not the same dungeon, or one of them in a group: the plain card.
do
    local net, odoba, grim, zul = Guild()
    net.group({ grim, zul })
    odoba.lists(816)
    Pass(net, 30)
    net.lists(grim, 816)
    Pass(net, SETTLE)
    same(Alert(odoba), "Grimtusk +1 | are up for | Stratholme Main Gate | [Ask to join]", "a group: asked whether he may join")
    same(Alert(grim), "Odoba | is up for | Stratholme Main Gate | [Invite]", "and the group sees who is alone at it")
    Fine(net, "a group")
    net, odoba, grim = Guild()
    odoba.lists(816)
    Pass(net, 100)
    grim.lists(797)
    Pass(net, SETTLE)
    same(Alert(odoba), "Grimtusk | is up as damage for | Scholomance | [Invite]", "another dungeon: invited as before")
    Fine(net, "another dungeon")
end

------------------------------------------------------------------ over a reload, and where the game tells nothing

do
    local net, odoba, grim = Guild()
    odoba.lists(797)
    Pass(net, 1000)
    odoba.lists(797, 924)
    Pass(net, SETTLE)
    same(Runs(grim, "Odoba", true), "run:797 1004", "since then, whatever else comes to it")
    same(Fields(grim, "Odoba", true), "bg:489 L 4", "each by its own time")
    -- After a reload the game may know of it only a while later: it stays as it was.
    local ids = odoba.game.finder
    odoba = net.again(odoba, 3, { finder = false }, true)
    net.login(odoba, true)
    Pass(net, 5)
    odoba.game.finder = ids
    odoba.fire("LFG_LIST_ACTIVE_ENTRY_UPDATE", true)
    Pass(net, 30)
    check(tonumber(Runs(grim, "Odoba", true):match("^run:797 (%d+)$")) > 1030, "a reload keeps since when: " .. Runs(grim, "Odoba", true))
    -- In a dungeon the game keeps it from addons.
    odoba.dungeon(289, 77)
    odoba.game.finder = nil
    odoba.env.C_LFGList.GetActiveEntryInfo = function() return odoba.secret({}) end
    odoba.fire("LFG_LIST_ACTIVE_ENTRY_UPDATE", false)
    Pass(net, 5)
    same(tostring(odoba.ns.char.listed ~= nil), "true", "kept from addons: as it was")
    Fine(net, "a reload")
end
-- A login begins anew: what was listed an hour ago is not news, and nothing is listed that the game does not tell.
do
    local net, odoba, grim = Guild()
    grim.lists(797)
    Alerts(net, odoba, 100)
    net.logout(grim)
    grim = net.again(grim, 4000, { finder = false })
    net.login(grim)
    same(Alerts(net, odoba, 60), "", "no card")
    same(Runs(odoba, "Grimtusk"), "", "and up for nothing")
    Fine(net, "a login")
end

------------------------------------------------------------------ older versions

local OLD = dofile("tests/older.lua")("2.3.2")
if OLD then
    local net, odoba = Guild(function(net)
        net.add("Kazgar", { total = 3000, class = "HUNTER", raceID = 2 }, true, OLD)
    end)
    local kazgar = net.worlds[5]
    BACK.Kazgar = "Kazgar Madeup"
    odoba.lists(797, 805, 816, 924, 930)
    local seen = Alerts(net, kazgar, 60)
    same(Fields(kazgar, "Odoba"), "bg:489, bg:529", "it hears of the battlegrounds")
    check(seen:find("Odoba | is up for | Warsong, Arathi | [Invite]", 1, true) ~= nil, "and tells of them: " .. seen)
    check(kazgar.ns.Activity.Listed(kazgar.ns.Queue.Group("Odoba Madeup")) ~= nil, "and what he is listed for, as far as it knows")
    kazgar.lists(797, 816)
    seen = Alerts(net, odoba, 70)
    same(Runs(odoba, "Kazgar"), "run:797, run:816", "what an older version tells is heard")
    same(seen, "Kazgar | is up for | Scholomance, Strat Main | [Invite]", "and shown, without the question it does not know")
    same(#odoba.errors + #kazgar.errors, 0, "no error in either")
    Fine(net, "an older version")
end

C.Done()
