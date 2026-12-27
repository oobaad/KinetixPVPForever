-- KinetixPVPForever's page Groups about those he has queued with: its lists Past groups and Players (GroupsPage.lua), who
-- stands at the left and what is written there (Party.lua), a row of Now clicked, and the line in the guild's chat with who
-- whispers "inv" to it (OpenSpots.lua, GuildChat.lua). Several made-up games, each a player with the addon, and what goes
-- between them (network.lua). Every name in it is made up.
-- usage (from the project's folder): lua tests/fellows_test.lua KinetixPVPForever [stop|-] [random plays: 12]
--   [other ones: 1, 2, ...]
local C = dofile("tests/company.lua")("pvp fellows")
local Places, Read, Plain, check, same = C.Places, C.Read, C.Plain, C.check, C.same
local Pass, Come, Fine, Guild, GEAR, Played = C.Pass, C.Come, C.Fine, C.Guild, C.GEAR, C.Played
local Seen = Read.Seen

local WARSONG, ARATHI, ALTERAC = "Warsong Gulch", "Arathi Basin", "Alterac Valley"
local SETTLE, DAY = 4, 86400

------------------------------------------------------------------ what the tests do and look at

local function Alert(w) return Plain(Read.Alert(w)) end
-- All of the list, a line each, and what stands at the left.
local function List(w)
    Come(w)
    return Plain(Seen.Whole(w))
end
local function Left(w)
    Come(w)
    return Plain(Seen(w).Left())
end
local function Tip(w, words, n)
    Come(w)
    return Plain(Seen(w).Tip(words, n))
end
local function Stands(w, what)
    Come(w)
    local at = Places(w)
    same(table.concat(at.wrong, "; ") .. table.concat(at.cut, "; "), "", "nothing out of place or cut: " .. what)
    same(tostring(w.ns.char.figures) .. " " .. tostring(w.ns.char.figure):match("^%a+"), "nil foot", "all of them stand there: " .. what)
end
-- One of the three lists, by its word; and a click on anything, by its words.
local function Open(w, list)
    if w.ns.InView() ~= "groups" then w.ns.Page("groups") end
    Seen(w).Click(w.ns.W.LISTS[list])
    Come(w)
end
local function Pick(w, words, n)
    Seen(w).Click(words, n)
    Come(w)
end
-- What he is up for, said on the page for that, by its picture; and what tells the guild.
local function Look(w, words)
    w.ns.Page("look")
    Pick(w, words)
end
local function Tell(w)
    w.ns.Page("look")
    Come(w)
    Seen(w).Click("Tell the guild")
end
-- Who stands side by side: "Odoba: himself, Grimtusk: as he is, Zulgar: 8 with 2 pieces": the number of the race; and where
-- the middle of each of the others is, and how tall he is there.
local function Party(w)
    Come(w)
    local list = {}
    for i, its in ipairs(w.ns.Party.Parts().cast) do
        local model = its.actor.model
        local how = its.its.me and "himself" or model.of and "as he is" or model.extra and "a stand-in"
            .. (its.actor.wears[1] and " in something" or "") .. (model.extra ~= its.its.extra and ", another one" or "")
            or ("%s with %d pieces"):format(model.race or "his own race", #(its.actor.wears or {}))
        if model.of and model.of ~= its.its.name then how = "another one" end
        if its.actor.sheathed ~= "back" and not model.extra then how = how .. ", armed" end
        if not (its.there and its.actor.shown) then how = how .. ", not there" end
        list[i] = its.its.name:match("^%S+") .. ": " .. how
    end
    return table.concat(list, ", ")
end
local function Spots(w)
    local list = {}
    for i, its in ipairs(w.ns.Party.Parts().cast) do list[i] = its.x and ("%g/%g"):format(its.x, its.high) or "he" end
    return table.concat(list, " ")
end

------------------------------------------------------------------ nobody yet

do
    local net, odoba = Guild()
    Open(odoba, "past")
    same(List(odoba), "No groups yet / Everyone you queue with from now on shows up here, / with your record together.", "no groups")
    same(Left(odoba), "", "himself alone, and nothing to tell of him")
    Stands(odoba, "no groups")
    Open(odoba, "players")
    same(List(odoba), "No players yet / Everyone you queue with from now on shows up here, / with your record together.", "no players")
    Stands(odoba, "no players")
    -- Alone is no group: to compare with there has to be one.
    Played(odoba, 5000, 489, "won")
    odoba.ns.Changed()
    Open(odoba, "past")
    same(List(odoba):match("^[^\n]+"), "No groups yet / Everyone you queue with from now on shows up here, / with your record together.",
        "nor are the games he queued for alone")
    -- The page opens on the first list.
    odoba.ns.Toggle()
    odoba.ns.Toggle()
    odoba.ns.Page("groups")
    same(odoba.ns.Menu.At().here.list, "now", "opened again: the first list")
    Fine(net, "nobody yet")
end

------------------------------------------------------------------ the groups he has queued with

local function History(w)
    Played(w, 9 * DAY, 529, "won", "Grimtusk Skarn")
    Played(w, 9 * DAY - 2000, 529, "lost", "Grimtusk Skarn")
    Played(w, 8 * DAY, 489, "won", "Drozz")
    Played(w, 3 * DAY, 489, "won")
    Played(w, 3 * DAY - 2000, 30, "lost")
    Played(w, 3 * DAY - 4000, 489, "won")
    Played(w, 2 * DAY, 489, "won", "Grimtusk Zulgar Velka")
    Played(w, 2 * DAY - 1200, 489, "won", "Grimtusk Zulgar Velka")
    Played(w, 7200, 529, "lost", "Grimtusk Zulgar Velka", { 1, 12000, 40000 })
    Played(w, 3600, 529, "won", "Grimtusk Zulgar Velka")
    Played(w, 1800, 529, "won", "Grimtusk Zulgar Velka")
    w.ns.Changed()
end
local FOUR = "Grimtusk, Velka, Zulgar"

do
    local net, odoba, grim, zul = Guild(function(_, w) History(w) end)
    Open(odoba, "past")
    same(List(odoba), "Grimtusk, Velka, Zulgar | 4–1\nGrimtusk, Skarn | 1–1\nDrozz | 1–0\nAlone | 2–1",
        "the groups, the one he has played with most first, alone last")
    Stands(odoba, "past groups")
    -- The first stands there: himself and those who can be shown side by side, in the place of who can not the class's emblem.
    same(Left(odoba), "4–1 | together\nYour games together › | Invite all", "at the left: their record, their games, and what invites them")
    same(Party(odoba), "Odoba: himself, Grimtusk: his own race with 3 pieces, Zulgar: 8 with 3 pieces", "who stands there, how")
    same(Spots(odoba), "he 79/198 390/214", "where")
    same(Tip(odoba, FOUR), "Grimtusk, Velka, Zulgar and you / Online = Grimtusk, Velka, Zulgar / Arathi = 2–1 / Warsong = 2–0 / Last game "
        .. "= Today, 7:30 PM", "under the pointer: who, who is online, by battleground, when")
    same(Tip(odoba, "Invite all"), "Invite all / Grimtusk, Velka, Zulgar / Click: invite all of them", "the button's")
    same(Tip(odoba, "4–1") .. " # " .. Tip(odoba, "Your games together ›"), "Grimtusk, Velka, Zulgar and you / Online = Grimtusk, Velka, "
        .. "Zulgar / Arathi = 2–1 / Warsong = 2–0 / Last game = Today, 7:30 PM # Click: the games you played with this group, in History",
        "the record's, and that of the way to their games")

    -- A click on a group: it is told of at the left. Whether one who is of none of his lists is online nobody knows: no button.
    Pick(odoba, "Drozz")
    same(Left(odoba) .. " # " .. Party(odoba), "1–0 | together\nYour games together › # Odoba: himself, armed", "one stranger")
    same(odoba.ns.Menu.At().here.pick ~= nil and Seen(odoba).Row("Drozz | 1–0").its.lit, true, "its row is lit")
    Stands(odoba, "one stranger")
    -- One of his own guild and friends, and one who is not online.
    Pick(odoba, "Grimtusk, Skarn")
    same(Left(odoba) .. " # " .. Party(odoba), "1–1 | together\nYour games together › | Invite # Odoba: himself, armed, Grimtusk: his own "
        .. "race with 3 pieces, armed", "whoever is there can be invited")
    Stands(odoba, "a group of three")
    -- Their games: the page History with nothing else.
    Pick(odoba, "Your games together ›")
    same(Read.Where(odoba), "pvp history", "the way to their games")
    same(List(odoba), "Tuesday, December 8 | 1–1\nArathi | Lost\nArathi | Won", "the two they played together")
    Open(odoba, "past")
    -- He himself, alone.
    Pick(odoba, "Alone")
    same(Left(odoba), "2–1 | alone", "alone: himself and his own")
    same(Tip(odoba, "Alone"), "Alone / The battlegrounds you queued for alone / Warsong = 2–0 / Alterac = 0–1 / Last game = Monday, "
        .. "December 14", "and what it is")
    Stands(odoba, "alone")
    -- Another list, and back: the first again. So it is as the window opens anew.
    Open(odoba, "players")
    Open(odoba, "past")
    check(Seen(odoba).Row(FOUR .. " | 4–1").its.lit, "back from another list: the first")
    Pick(odoba, "Drozz")
    odoba.ns.Toggle()
    odoba.ns.Toggle()
    Open(odoba, "past")
    check(Seen(odoba).Row(FOUR .. " | 4–1").its.lit, "opened again: the first")

    -- A click invites those of it who are online; in his group they need none.
    Come(odoba)
    local before = #odoba.sounds
    Pick(odoba, "Invite all")
    same(table.concat(odoba.invited, ", ") .. " " .. #odoba.sounds - before, "Grimtusk, Velka, Zulgar 1", "three invites and a sound")
    same(Left(odoba), "4–1 | together\nYour games together › | Invited", "said so")
    Pick(odoba, "Grimtusk, Skarn")
    same(Left(odoba), "1–1 | together\nYour games together › | Invited", "of the other group too")
    Pick(odoba, FOUR)
    net.group({ odoba, grim, zul })
    Pass(net, 32)
    same(Left(odoba), "4–1 | together\nYour games together › | Invite", "two came: the third")
    -- In one group now the two of them are seen as the game has them, their weapons put away.
    same(Party(odoba), "Odoba: himself, Grimtusk: as he is, Zulgar: as he is", "as they are")
    odoba.joins({ { name = "Grimtusk Madeup", class = "ROGUE" }, { name = "Zulgar Madeup", class = "SHAMAN" },
        { name = "Velka Madeup", class = "PRIEST" } }, true)
    Pass(net, 2)
    same(Left(odoba), "4–1 | together\nYour games together ›", "all of it with him: nobody to invite")
    same(Party(odoba), "Odoba: himself, Grimtusk: as he is, Velka: as he is, Zulgar: as he is", "all four as they are")
    Stands(odoba, "his group is one from before")
    odoba.game.far = { ["Velka Madeup"] = true, ["Zulgar Madeup"] = true }
    odoba.ns.Redraw()
    same(Party(odoba), "Odoba: himself, Grimtusk: as he is, Zulgar: 8 with 3 pieces", "out of view: by his own model, or his emblem")
    Stands(odoba, "two of them far away")
    odoba.game.far = nil
    -- Who does not lead suggests them to who does.
    odoba.joins({ { name = "Grimtusk Madeup", class = "ROGUE", lead = true } }, false)
    Pass(net, 32)
    same(Left(odoba) .. " # " .. Tip(odoba, "Suggest 2"), "4–1 | together\nYour games together › | Suggest 2 # Suggest 2 / Velka, Zulgar "
        .. "/ Click: suggest all of them to your group's leader", "suggested to who leads")
    Fine(net, "past groups")
end

-- A large group: five of them stand there; more than a party holds are invited by turns.
do
    local names = "Grimtusk Zulgar Mortis Velka Skarn Drozz Kazgar Hexla Moktar"
    local net, odoba = Guild(function(net, w)
        for _, name in ipairs({ "Kazgar", "Hexla", "Moktar" }) do net.add(name, { total = 3000, class = "HUNTER", raceID = 2, worn = GEAR }) end
        Played(w, 5000, 489, "won", names)
        Played(w, 3000, 489, "won", names)
        Played(w, 1000, 529, "lost", names)
        w.ns.Changed()
    end)
    Open(odoba, "past")
    same(List(odoba) .. " # " .. Left(odoba), "Drozz, Grimtusk, Hexla and 6 more | 2–1 # 2–1 | together\nYour games together › | Invite 7",
        "the first of them and how many more, and how many can come")
    same(Party(odoba), "Odoba: himself, Grimtusk: his own race with 3 pieces, Hexla: his own race with 3 pieces, Kazgar: his own race "
        .. "with 3 pieces, Moktar: his own race with 3 pieces", "five of them")
    same(Spots(odoba), "he 79/198 161/214 365/214 447/198", "two at each side of him")
    same(Tip(odoba, "Drozz, Grimtusk, Hexla"), "Drozz, Grimtusk, Hexla, Kazgar, Moktar, Mortis, Skarn, Velka, Zulgar and you / Online = "
        .. "Grimtusk, Hexla, Kazgar, Moktar, Mortis, Velka, Zulgar / Warsong = 2–0 / Arathi = 0–1 / Last game = Today, 7:43 PM",
        "everyone under the pointer")
    Stands(odoba, "a large group from before")
    Pick(odoba, "Invite 7")
    same(#odoba.invited .. " " .. Left(odoba), "4 2–1 | together\nYour games together › | Invited",
        "a party holds five: four of them at once; no more until they have come, or not")
    Fine(net, "a large group from before")
end

------------------------------------------------------------------ everyone who was in one of them

do
    local net, odoba = Guild(function(net, w)
        History(w)
        Played(w, 900, 489, "won", "Mortis Skarn", { 2, 0, 0 })
        w.ns.Changed()
        net.friends(w, net.add("Ashka", { total = 4000, class = "DRUID", raceID = 6, worn = GEAR }, false))
        Played(w, 700, 489, "lost", "Ashka", { 0, 500, 60500 })
        w.ns.Changed()
    end)
    Open(odoba, "players")
    same(List(odoba), "9 | Grimtusk | 5–2\n1 | Zulgar | 4–1\nVelka | 4–1\nSkarn | 2–1\n4 | Ashka | 0–1\nMortis | 1–0\nDrozz | 1–0",
        "each by rank and name, the one he has played with most first, of as many the latest")
    Stands(odoba, "players")
    same(Left(odoba) .. " # " .. Party(odoba), "Grimtusk | Zulgar\n5–2 | 4–1 # Odoba: himself, armed, Grimtusk: his own race with 3 "
        .. "pieces, armed, Zulgar: 8 with 3 pieces, armed", "the two he has played with most, and how that went")
    same(Tip(odoba, "Grimtusk", 2), "Grimtusk / Orc Rogue / Guild / Rank = 9 Centurion / Rank Points = 12,500 / Kills = 812 / Rare set = "
        .. "3 of 8 / Epic set = 1 of 8 / Together = 5–2", "under the pointer at the left")
    same(Tip(odoba, "Ashka") .. " # " .. Tip(odoba, "Drozz"), "Ashka / Tauren Druid / Friend / Rank = 4 Senior Sergeant / Rank Points = "
        .. "4,000 / Kills = 812 / Rare set = 3 of 8 / Epic set = 1 of 8 / Together = 0–1 / Right-click: whisper or invite # Drozz / Mage / "
        .. "Together = 1–0 / As of = Today, 8:00 PM / Right-click: whisper or invite", "and at a row of a friend, and of a stranger")
    -- A click opens one on the page Guild, with the way back; a stranger too, of whom nothing but the games is known.
    Pick(odoba, "Drozz")
    same(Read.Where(odoba) .. " " .. odoba.ns.Menu.At().here.pick, "pvp people Drozz Madeup", "a click on a row")
    same(Left(odoba), "Drozz\n1–0 with you\nWhisper | + Friend | Invite", "what is known of a stranger")
    Stands(odoba, "a stranger opened")
    Pick(odoba, "+ Friend")
    same(table.concat(odoba.befriended or {}, ", "), "Drozz", "a stranger made a friend")
    same(Tip(odoba, "Invite"), "Drozz / Mage / Together = 1–0 / Click: invite them to your group / The game doesn't tell if they're "
        .. "online. An invitation finds out.", "the button to get together with one of whom the game does not tell if he is there")
    -- One who asked to be forgotten stands there by name alone.
    odoba.ns.KnownPlayers.Out("Drozz Madeup")
    odoba.ns.Changed()
    Open(odoba, "players")
    check(List(odoba):find("Drozz | 1–0", 1, true) ~= nil, "one of whom nothing is kept but the games with him: " .. List(odoba))
    Stands(odoba, "one of whom nothing is kept")
    Fine(net, "players")
end

-- As soon as one more game is over the list has it, and what was picked stays picked, in a group that changed a little too.
do
    local net, odoba = Guild(function(_, w)
        Played(w, 9000, 489, "won", "Drozz Skarn Velka Zulgar")
        Played(w, 7000, 489, "won", "Grimtusk")
        w.ns.Changed()
    end)
    Open(odoba, "past")
    same(List(odoba), "Grimtusk | 1–0\nDrozz, Skarn, Velka and 1 more | 1–0", "two groups")
    Pick(odoba, "Drozz, Skarn, Velka")
    Played(odoba, 100, 529, "won", "Mortis")
    Played(odoba, 50, 529, "lost", "Drozz Skarn Velka Mortis")
    odoba.ns.Changed()
    Pass(net, 1)
    same(List(odoba) .. " # " .. Left(odoba), "Drozz, Mortis, Skarn and 1 more | 1–1\nMortis | 1–0\nGrimtusk | 1–0 # 1–1 | together\nYour "
        .. "games together › | Invite 2", "one of four is another: the same group, still picked, with who was in it last")
    Fine(net, "a group that changed")
end

------------------------------------------------------------------ who stands there

-- The game may show nobody of another race, or tell nothing of where a point is: then the emblems stand there, or nobody.
do
    local net, odoba = Guild(function(_, w) History(w) end)
    odoba.game.figure.races = "none"
    Open(odoba, "past")
    for _ = 1, 40 do
        odoba.pass(0.2)
        Come(odoba)
    end
    same(Party(odoba), "Odoba: himself, Grimtusk: his own race with 3 pieces, Zulgar: a stand-in",
        "a game that shows no other race: the others stand there")
    Stands(odoba, "no other race")
    Fine(net, "no other race")

    -- One that takes no other race at all; one whose scene does not tell where a point is seen.
    net, odoba = Guild(function(_, w) History(w) end)
    odoba.game.figure.races = "error"
    Open(odoba, "past")
    same(Party(odoba), "Odoba: himself, Grimtusk: his own race with 3 pieces, Zulgar: a stand-in",
        "a game that takes no other race: the others stand there all the same")
    Stands(odoba, "no other race taken")
    Fine(net, "no other race taken")
    net, odoba = Guild(function(_, w) History(w) end)
    odoba.game.figure.mute = true
    Open(odoba, "past")
    same(Party(odoba), "Odoba: himself, Grimtusk: his own race with 3 pieces, Zulgar: 8 with 3 pieces", "a scene that tells no places")
    Fine(net, "a scene that tells no places")

    -- Something else the game refuses: the page without them, why is kept with the log, and the words stand.
    net, odoba = Guild(function(_, w) History(w) end)
    local scene = odoba.ns.Party.Parts().scene
    scene.SetAlpha = function() error("no such thing here") end
    Open(odoba, "past")
    same(tostring(odoba.ns.Party.Parts().scene) .. " " .. tostring(scene.shown), "nil false", "nobody")
    check(tostring(odoba.ns.char.figures):find("no such thing here", 1, true) ~= nil, "why is kept with the log")
    same(Left(odoba), "4–1 | together\nYour games together › | Invite all", "and the words stand all the same")
    Pick(odoba, "Drozz")
    Open(odoba, "now")
    Fine(net, "no scene")
end

-- Nobody is made anew while nothing about them has changed; whoever puts something else on is.
do
    local net, odoba, grim = Guild(function(_, w) History(w) end)
    net.group({ odoba, grim })
    Pass(net, SETTLE)
    odoba.ns.Page("groups")
    same(Left(odoba), "Grimtusk\nLook for a group", "his group, up for nothing")
    same(Party(odoba) .. " " .. Spots(odoba), "Odoba: himself, armed, Grimtusk: as he is, armed he 428/224", "both as they are")
    local function Times()
        local times = 0
        for _, its in ipairs(odoba.ns.Party.Parts().cast) do times = times + its.actor.times end
        return times
    end
    local before = Times()
    for _ = 1, 3 do odoba.ns.Redraw() end
    Pass(net, 25)
    same(Times() - before, 0, "drawn again: the same models")
    odoba.fire("UNIT_MODEL_CHANGED", "party1")
    Come(odoba)
    same(Times() - before, 2, "one put something on: made anew")
    odoba.fire("UNIT_MODEL_CHANGED", "party4")
    odoba.fire("UNIT_MODEL_CHANGED", "nameplate3")
    same(Times() - before, 2, "somebody else did: not")
    -- On another page he stands alone again.
    odoba.ns.Page("summary")
    Come(odoba)
    same(odoba.ns.Party.Parts().scene.shown, false, "on the Summary he is by himself")
    odoba.ns.Page("groups")
    Come(odoba)
    same(odoba.ns.Party.Parts().scene.shown == true and Party(odoba), "Odoba: himself, armed, Grimtusk: as he is, armed", "back with him")
    Fine(net, "made once")
end

-- Whoever heals: the role the game has him down for, or what he did last.
do
    local net, odoba = Guild(function(_, w)
        History(w)
        w.ns.KnownPlayers.Keep("Velka Madeup", nil, { heals = true })
    end)
    odoba.joins({ { name = "Velka Madeup", class = "PRIEST" }, { name = "Zulgar Madeup", class = "SHAMAN", role = "HEALER" } }, true)
    Pass(net, SETTLE)
    odoba.ns.Page("groups")
    same(Left(odoba) .. " # " .. Tip(odoba, "Zulgar"), "Velka | Zulgar\nLook for a group # Zulgar / Troll Shaman / Guild / Rank = 1 Scout "
        .. "/ Rank Points = 1,500 / Kills = 812 / Rare set = 3 of 8 / Epic set = 1 of 8 / Role = Healer / Together = 4–1", "said under the pointer")
    Stands(odoba, "two who heal")
    Fine(net, "who heals")
end

-- One of his group the game has in view, but does not give all the same: he stands there by what is known of him, or as the
-- emblem of his class where that is too little; nobody else is another one for it, and after a while he is tried again.
do
    local net, odoba, grim, zul, mortis = Guild()
    net.group({ odoba, grim, zul, mortis })
    Pass(net, SETTLE)
    odoba.ns.Page("groups")
    same(Party(odoba), "Odoba: himself, Grimtusk: as he is, Zulgar: as he is, Mortis: as he is", "his own group as they are")
    odoba.game.figure.refuses = "Mortis Madeup"
    odoba.fire("UNIT_MODEL_CHANGED", "party3")
    Come(odoba)
    Pass(net, 1)
    same(Party(odoba), "Odoba: himself, Grimtusk: as he is, Zulgar: as he is, Mortis: a stand-in", "one of whom no gear is known")
    same(Left(odoba), "Grimtusk | Zulgar | Mortis\nLook for a group", "nothing else is another one for it")
    Stands(odoba, "one the game does not give")
    odoba.game.figure.refuses = "Zulgar Madeup"
    Pass(net, 61)
    odoba.ns.Redraw()
    Come(odoba)
    Pass(net, 1)
    same(Party(odoba), "Odoba: himself, Grimtusk: as he is, Zulgar: 8 with 3 pieces, Mortis: as he is",
        "another one in his gear, and the first one is there again")
    check(odoba.ns.Figure.Can(8, 2), "those of another race can still be shown")
    Fine(net, "not given")
end

------------------------------------------------------------------ the first list

do
    local net, odoba, grim, zul, mortis = Guild(function(net, w)
        History(w)
        net.add("Kazgar", { total = 3000, class = "HUNTER", raceID = 2, worn = GEAR })
    end)
    local kazgar = net.worlds[5]
    net.group({ grim, zul })
    for _, w in ipairs({ grim, zul }) do w.queue(WARSONG) end
    mortis.ns.Queue.Look("bg:529")
    mortis.ns.Queue.Look("bg:489")
    kazgar.queue(ALTERAC, "active")
    Pass(net, SETTLE)
    odoba.ns.Page("groups")
    same(List(odoba), "Battlegrounds\n9 | Grimtusk / Warsong, group of 2 | Ask to join\nMortis / Warsong or Arathi | Invite\n3 | Kazgar / "
        .. "In Alterac Valley, <1 min", "all of them")
    same(Left(odoba) .. " # " .. Party(odoba), "Grimtusk | Mortis\nLook for a group # Odoba: himself, armed, Grimtusk: his own race with "
        .. "3 pieces, armed, Mortis: a stand-in", "at the left he with two he can get together with")
    same(Tip(odoba, "Grimtusk"), "Grimtusk / Orc Rogue / Rank = 9 Centurion / With = Zulgar / Together = 5–2 / Queued / Warsong Gulch = "
        .. "<1 min / Right-click: whisper or invite", "a group under the pointer")
    same(Tip(odoba, "Mortis"), "Mortis / Undead Mage / Looking for group / Warsong Gulch = <1 min / Arathi Basin = <1 min / Right-click: "
        .. "whisper or invite", "one who looks for a group")
    Stands(odoba, "the first list")
    -- A click on a row opens who leads it on the page Guild; one on its button does not.
    Pick(odoba, "Mortis")
    same(Read.Where(odoba) .. " " .. odoba.ns.Menu.At().here.pick, "pvp people Mortis Madeup", "a row clicked")
    odoba.ns.Page("groups")
    Come(odoba)
    Pick(odoba, "Invite")
    same(Read.Where(odoba) .. " " .. table.concat(odoba.invited, ", "), "pvp groups Mortis", "a click on the button is none on the row")
    Fine(net, "the first list")
end

-- Whom the game tells to be online is looked up once for a drawing, not for each of them: with many it would take long.
do
    local net, odoba = Guild(function(_, w)
        for i = 1, 24 do
            table.insert(w.game.members, { name = "Comrade" .. i .. " Madeup", class = "MAGE", online = true, level = 60,
                guid = "Player-7-" .. i })
        end
    end)
    odoba.ns.Page("groups")
    local asked, before = 0, odoba.env.C_FriendList.GetNumFriends
    odoba.env.C_FriendList.GetNumFriends = function()
        asked = asked + 1
        return before()
    end
    local function Drawing(many)
        odoba.game.social = {}
        for i = 1, many do
            odoba.game.social[i] = { guid = "Party-" .. i, queue = WARSONG, members = { "Player-7-" .. i } }
        end
        odoba.fire("SOCIAL_QUEUE_UPDATE")
        Pass(net, 1)
        asked = 0
        odoba.ns.Redraw()
        return asked
    end
    local two, all = Drawing(2), Drawing(24)
    check(select(2, List(odoba):gsub("Comrade", "")) >= 8, "the list is full")
    same(all, two, "as often for twenty-four as for two")
    -- A group from before, of ten, one of whom is nobody's any more.
    local names = {}
    for i = 1, 10 do names[i] = "Comrade" .. i end
    Played(odoba, 5000, 489, "won", table.concat(names, " "))
    Played(odoba, 9000, 489, "won", "Drozz Ulgra")
    odoba.ns.Changed()
    Open(odoba, "past")
    asked = 0
    odoba.ns.Redraw()
    check(asked <= two + 4, "nor for each of a group from before: " .. asked .. " times")
    Fine(net, "looked up once")
end

-- Of a group of others only who leads it is known: how many more there are; and more than five in no battleground.
do
    local net, odoba, grim = Guild(function(_, w) History(w) end)
    local with = {}
    for i, name in ipairs({ "Drozz", "Ulgra", "Ashka", "Brugg", "Gorm", "Borgul", "Thrallin" }) do
        with[i] = { name = name .. " Madeup", class = "MAGE" }
    end
    grim.joins({ with[1], with[2] }, true)
    Pass(net, SETTLE)
    odoba.ns.Page("groups")
    same(List(odoba), "No one else is up for anything right now / Your guild, communities and friends show up here / as soon as they queue or "
        .. "look for more.\n3 online ›", "three who are up for nothing: not told of here")
    grim.ns.Queue.Look("bg:489")
    Pass(net, SETTLE)
    same(List(odoba) .. " # " .. Tip(odoba, "Grimtusk"), "Battlegrounds\n9 | Grimtusk / Warsong, group of 3 | Ask to join\n2 more online "
        .. "› # Grimtusk / Orc Rogue / Rank = 9 Centurion / With = 2 more / Together = 5–2 / Looking for more / Warsong Gulch = <1 min / "
        .. "Right-click: whisper or invite", "one of three known: how many more")
    Stands(odoba, "one of three known")
    grim.joins(with, true, true)
    grim.queue(ARATHI)
    Pass(net, SETTLE)
    same(List(odoba) .. " # " .. Tip(odoba, "Grimtusk"), "Battlegrounds\n9 | Grimtusk / Arathi, raid of 8 | Ask to join\n2 more online › "
        .. "# Grimtusk / Orc Rogue / Rank = 9 Centurion / With = 7 more / Together = 5–2 / Queued / Arathi Basin = <1 min / Right-click: "
        .. "whisper or invite", "one of eight known")
    Stands(odoba, "one of eight known")
    Fine(net, "a group of others")
end

------------------------------------------------------------------ the line in the guild's chat, and who whispers "inv"

do
    local net, odoba, grim, zul, mortis = Guild()
    Look(odoba, "Arathi")
    same(odoba.ns.Queue.Words(), "Up for Arathi Basin. Anyone else? Whisper me \"inv\".", "alone")
    net.group({ odoba, grim, zul, mortis })
    Pass(net, 2)
    same(odoba.ns.Queue.Words(), "Up for Arathi Basin with Grimtusk, Zulgar and Mortis. Room for 11 more, whisper me \"inv\".",
        "with whom of the guild")
    Look(grim, "Arathi")
    same(grim.ns.Queue.Words():match("with.*"), "with Odoba, Zulgar and Mortis. Room for 11 more, whisper Odoba Madeup \"inv\".",
        "one who does not lead: whom to whisper")
    -- A stranger of the group is counted; more than three of the guild too.
    odoba.joins({ { name = "Drozz Madeup", class = "MAGE" }, { name = "Grimtusk Madeup", class = "ROGUE" } }, true)
    Pass(net, 2)
    same(odoba.ns.Queue.Words(), "Up for Arathi Basin with Grimtusk and 1 more. Room for 12 more, whisper me \"inv\".", "a stranger counted")
    odoba.joins({ { name = "Drozz Madeup", class = "MAGE" } }, true)
    Pass(net, 2)
    same(odoba.ns.Queue.Words(), "Up for Arathi Basin, 2 of us. Room for 13 more, whisper me \"inv\".", "nobody of the guild: how many")
    odoba.joins({ { name = "Velka Madeup", class = "PRIEST" }, { name = "Grimtusk Madeup", class = "ROGUE" },
        { name = "Zulgar Madeup", class = "SHAMAN" }, { name = "Mortis Madeup", class = "MAGE" } }, true)
    odoba.ns.KnownPlayers.Keep("Zulgar Madeup", nil, {}, true)
    odoba.ns.KnownPlayers.Out("Zulgar Madeup")
    Pass(net, 2)
    same(odoba.ns.Queue.Words(), "Up for Arathi Basin with Velka, Grimtusk, Mortis and 1 more. Room for 10 more, whisper me \"inv\".",
        "one who asked to be forgotten is not named")
    Tell(odoba)
    same(odoba.told[1][1], "Up for Arathi Basin with Velka, Grimtusk, Mortis and 1 more. Room for 10 more, whisper me \"inv\".", "said")
    -- A group that is full has nothing to tell.
    local many = {}
    for i = 1, 14 do many[i] = { name = ("Mate%s Madeup"):format(("a"):rep(i)), class = "MAGE" } end
    odoba.joins(many, true, true)
    Pass(net, 70)
    same(tostring(odoba.ns.Queue.CanSay()), "false", "fifteen of fifteen: nothing to tell")
    Fine(net, "what the line says")
end

-- Names as long as they may be, in letters of two bytes each: the line stays as short as the game takes it.
do
    local net, odoba = Guild(function(net)
        for _, name in ipairs({ "Ääääääääääää", "Öööööööööööö", "Üüüüüüüüüüüü" }) do
            net.add(name, { class = "MAGE", surname = "Shadowmoonvalley", total = 1000 })
            net.add(name, { class = "MAGE", surname = "Moonshadowvalley", total = 1000 })
        end
    end)
    local with = {}
    for i = 5, 10 do with[i - 4] = { name = net.worlds[i].full, class = "MAGE", lead = i == 5 } end
    odoba.joins(with, false, true)
    for _, field in ipairs({ WARSONG, ARATHI, "Darkspear Islands" }) do odoba.queue(field, nil, nil, true) end
    Pass(net, 2)
    same(odoba.ns.Queue.Words(), "Queued for Warsong Gulch, Arathi Basin and Darkspear Islands, 7 of us. Room for 8 more, whisper "
        .. net.worlds[5].full .. " \"inv\".", "in place of the names how many they are")
    -- Where two share a first name both have their whole one; under a figure it ends where the next one's begins.
    odoba.ns.Page("groups")
    Come(odoba)
    same(table.concat(Places(odoba).wrong, "; "), "", "nothing out of place: seven with the longest names")
    Fine(net, "a long line")
end

-- Who whispers "inv" after it asks to join: a card with Invite, and on the page first of all, until he is invited.
do
    local net, odoba = Guild(function(net, w)
        net.friends(w, net.add("Ashka", { total = 4000, class = "DRUID", raceID = 6 }, false))
    end)
    odoba.whispers("inv", "Velka Madeup", "Player-7-Velka")
    Pass(net, 1)
    same(Alert(odoba), "none", "before he has told the guild it is a whisper like any other")
    Look(odoba, "Warsong")
    Tell(odoba)
    Pass(net, 1)
    for _, words in ipairs({ "what's up", "invalid", "inv me to that", "" }) do odoba.whispers(words, "Velka Madeup", "Player-7-Velka") end
    odoba.whispers("inv", "Drozz Madeup", "Player-7-Drozz")
    Pass(net, 1)
    same(Alert(odoba), "none", "other words, and a stranger's")
    odoba.whispers("Inv!", "Velka Madeup", "Player-7-Velka")
    Pass(net, 1)
    same(Alert(odoba), "Velka | asks to join your group | [Invite]", "one of the guild asks")
    odoba.ns.Page("groups")
    same(List(odoba), "Your group\nVelka / Asks to join | Invite\n4 more online ›", "and is the first on the page")
    same(Tip(odoba, "Velka") .. " # " .. Tip(odoba, "Invite"), "Velka / Priest / They want to join your group. / Right-click: whisper or "
        .. "invite # Velka / Priest / They want to join your group. / Click: invite them to your group", "under the pointer")
    Stands(odoba, "one asks to join")
    odoba.whispers("  invite ", "Ashka Madeup", net.worlds[5].game.guid)
    Pass(net, 40)
    same(List(odoba), "Your group\nVelka / Asks to join | Invite\n4 | Ashka / Asks to join | Invite\n3 more online ›", "a friend too, after her")
    Pick(odoba, "Invite")
    same(odoba.invited[1], "Velka", "invited")
    Pass(net, 1)
    same(List(odoba), "Your group\n4 | Ashka / Asks to join | Invite\n3 more online ›", "asks no more")
    Pass(net, 610)
    check(not List(odoba):find("Asks to join", 1, true), "ten minutes later it is over: " .. List(odoba))
    Pass(net, 300)
    odoba.whispers("inv", "Velka Madeup", "Player-7-Velka")
    Pass(net, 1)
    check(not List(odoba):find("Asks to join", 1, true), "fifteen minutes after the line it is a whisper like any other")
    Fine(net, "who whispers inv")
end

-- A guild whose chat is one with Discord's: the game lets no addon write there. The line stands in the chat's own field.
do
    local net, odoba = Guild(function(_, w) w.game.linked = true end)
    Look(odoba, "Warsong")
    Tell(odoba)
    Pass(net, 2)
    same(#odoba.told .. " " .. tostring(odoba.chat[#odoba.chat]), "0 opened: /g Up for Warsong Gulch. Anyone else? Whisper me \"inv\".",
        "in the field, for his Enter")
    same(#odoba.blocked, 1, "tried once")
    Pass(net, 65)
    odoba.chat = {}
    odoba.ns.Page("look")
    same(Tip(odoba, "Tell the guild"), "Tell the guild / Up for Warsong Gulch. Anyone else? Whisper me \"inv\". / Click: put this in your "
        .. "chat box, Enter sends it / Whoever whispers you \"inv\" in the next 15 minutes shows up here with an Invite button.",
        "from now on the button says so")
    Tell(odoba)
    same(tostring(odoba.chat[#odoba.chat]), "opened: /g Up for Warsong Gulch. Anyone else? Whisper me \"inv\".", "at once this time")
    same(#odoba.blocked, 1, "and not tried again")
    Fine(net, "a guild on Discord")
end

------------------------------------------------------------------ random play

-- Random histories with a few others, some of the guild and online, some not, some of no list, some with him in his group:
-- each row has the record it should, and each group the button, reckoned here from the log anew; and nothing is out of its
-- place.
do
    local PEOPLE = { "Grimtusk", "Zulgar", "Mortis", "Velka", "Skarn", "Drozz", "Ulgra", "Kazgar", "Hexla", "Moktar", "Brugg", "Gorm" }
    local seed = 12345 + 7919 * (tonumber(arg[4]) or 0)
    local function Random(n)
        seed = (seed * 1103515245 + 12345) % 2147483648
        return seed // 65536 % n + 1
    end
    local FIELDS = { 489, 529, 30, 2997 }
    local function Play()
        local net, odoba, grim, zul, mortis = Guild(function(net) net.add("Kazgar", { total = 5000, class = "HUNTER", raceID = 2, worn = GEAR }) end)
        local games = {}
        for i = 1, 5 + Random(25) do
            local with, had = {}, {}
            for _ = 1, Random(4) == 1 and 0 or Random(3) == 1 and Random(12) or Random(4) do
                local name = PEOPLE[Random(#PEOPLE)]
                if not had[name] then with[#with + 1], had[name] = name, true end
            end
            local result = ({ "won", "lost", "won", "lost", "draw", "left" })[Random(6)]
            games[i] = { with = with, result = result }
            Played(odoba, 90000 - i * 2500, FIELDS[Random(4)], result, table.concat(with, " "))
        end
        odoba.ns.Changed()
        -- How it stands with the four who run the addon.
        local how = { Velka = "there", Skarn = "away" }
        for _, name in ipairs({ "Drozz", "Ulgra", "Hexla", "Moktar", "Brugg", "Gorm" }) do how[name] = "stranger" end
        local own = { odoba }
        for _, w in ipairs({ grim, zul, mortis, net.worlds[5] }) do
            how[w.short] = "there"
            local act = Random(5)
            if act == 1 then
                own[#own + 1], how[w.short] = w, "own"
            elseif act == 2 then
                w.queue(WARSONG, "active")
                how[w.short] = "inside"
            elseif act == 3 then
                net.logout(w)
                how[w.short] = "away"
            end
        end
        if own[2] then net.group(own) end
        Pass(net, SETTLE)
        -- Each one's record, reckoned from the games; the most games first, of as many the latest.
        local record, want = {}, {}
        for i, game in ipairs(games) do
            for _, name in ipairs(game.result ~= "left" and game.with or {}) do
                record[name] = record[name] or { name = name, won = 0, lost = 0, games = 0 }
                local its = record[name]
                its[game.result], its.games, its.last = (its[game.result] or 0) + 1, its.games + 1, i
            end
        end
        for _, its in pairs(record) do want[#want + 1] = its end
        table.sort(want, function(a, b)
            if a.games ~= b.games then return a.games > b.games end
            return a.last > b.last
        end)
        local got = {}
        Open(odoba, "players")
        Seen.Each(odoba, function(row)
            local name, figure = Plain(row.words):match("(%a+) | (%d+–%d+)")
            got[#got + 1] = { name = name, figure = figure }
        end)
        same(#got, #want, "random play: as many as he has queued with")
        for i, its in ipairs(want) do
            local other = got[i] and got[i].name
            -- Two who were last in the same game may stand either way.
            same(other and record[other] and record[other].games .. " " .. record[other].last, its.games .. " " .. its.last,
                "random play: the order of those he has queued with")
            same(other and got[i].figure, record[other].won .. "–" .. record[other].lost, "random play: the record with " .. other)
        end
        local function Fits(where)
            Come(odoba)
            local at = Places(odoba)
            if not (at.wrong[1] or at.cut[1] or odoba.ns.char.figures) then return true end
            same(table.concat(at.wrong, "; ") .. table.concat(at.cut, "; ") .. tostring(odoba.ns.char.figures), "",
                "random play: out of place: " .. where .. ": " .. Left(odoba))
            return false
        end
        if not Fits("the players") then return false end
        -- The groups: each picked has a button for as many as are online in none of his ways.
        Open(odoba, "past")
        local groups = {}
        for i, group in ipairs(odoba.ns.Teammates.Groups()) do
            local its = { key = group.first }
            for n, number in ipairs(group.with) do its[n] = odoba.ns.KnownPlayers.Get(number).name end
            groups[i] = its
        end
        for _, its in ipairs(groups) do
            odoba.ns.Page("groups", "pvp", { list = "past", pick = its.key })
            if not Fits("a group") then return false end
            local some = 0
            for _, name in ipairs(its) do some = some + (how[Plain(name)] == "there" and 1 or 0) end
            local button = some == 0 and "" or some == 1 and "Invite" or some == #its and "Invite all" or "Invite " .. some
            local words = Left(odoba)
            same(words:match("Invite[^\n|]*") or "", button, "random play: a group's button: " .. table.concat(its, ", "))
        end
        Fine(net, "random play")
        return C.Failed() == 0
    end
    for _ = 1, tonumber(arg[3]) or 12 do
        if not Play() then break end
    end
end

C.Done()
