-- KinetixPVPForever's guild and friends: what each player's addon tells the others and hears from them over the game's hidden
-- channel for addons (madeup_share.lua), carried here between several made-up games as the real game carries it between
-- players; and the page Guild that shows them, with whoever is picked there on the stage. Every name in it is made up.
-- usage (from the project's folder): lua tests/people_test.lua KinetixPVPForever [stop]
local addonDir = arg[1] or "KinetixPVPForever"
local World = dofile("tests/madeup_game.lua")
local Places = dofile("tests/places.lua")
local Read = dofile("tests/read_window.lua")
local Turn = dofile("tests/boxes.lua").Turn

local count, failed = 0, 0
local function check(ok, what)
    count = count + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. what)
        if arg[2] == "stop" then os.exit(1) end
    end
end
-- Nearly everyone here has the surname Madeup: where a test does not write it, it is left out of what was got.
local function same(got, want, what)
    if type(got) == "string" and not tostring(want):find("Madeup", 1, true) then got = got:gsub(" Madeup", "") end
    check(got == want, ("%s: got [%s], wanted [%s]"):format(what, tostring(got), tostring(want)))
end

local BLUE, EPIC = { 272453, 272454, 272455, 272456, 272457 }, { 272498, 272499 }   -- pieces of sets (HonorGear.Kind)
local SLOTS = { 1, 2, 3, 15, 5, 9, 10, 6, 7, 8, 11, 12, 13, 14, 16, 17, 18 }

local function Char(w) return w.env.KinetixPVPForeverChar end
local function People(w) return Char(w).people end
local function Count(t)
    local n = 0
    for _ in pairs(t) do n = n + 1 end
    return n
end
-- What one tells with that worn, in the order of the places.
local function Items(worn, suffixes)
    local list = {}
    for i, slot in ipairs(SLOTS) do
        local id, suffix = worn[slot], suffixes and suffixes[slot]
        list[i] = id and (suffix and id .. ":" .. suffix or tostring(id)) or ""
    end
    return table.concat(list, ",")
end

------------------------------------------------------------------ the made-up players, and what goes between them

local Network = dofile("tests/network.lua")(World, addonDir)

-- The guild of four, and their figures: Odoba a Legionnaire 1,010 into his rank, Grimtusk higher, Zulgar lower, Mortis
-- with no rank.
local function Guild()
    local net = Network()
    local odoba = net.add("Odoba", { total = 11210, kills = 812, class = "WARRIOR", raceID = 2,
        worn = { [1] = EPIC[1], [3] = BLUE[1], [5] = BLUE[2] }, suffixes = { [3] = -19 } })
    local grim = net.add("Grimtusk", { total = 14100, kills = 2210, class = "ROGUE", race = "Orc", raceID = 2,
        worn = { [1] = BLUE[1], [3] = BLUE[2], [5] = BLUE[3], [10] = BLUE[4], [7] = BLUE[5], [8] = EPIC[2] } })
    local zul = net.add("Zulgar", { total = 1500, kills = 37, class = "SHAMAN", race = "Troll", raceID = 8, worn = {} })
    local mortis = net.add("Mortis", { total = 0, kills = 0, class = "MAGE", race = "Scourge", raceID = 5, worn = {} })
    return net, odoba, grim, zul, mortis
end

------------------------------------------------------------------ the addon's first time, and the interface loaded anew

-- One who was playing already loads the addon for the first time with a /reload: he asks all of them as at a login, and has
-- them at once, as they have him. Loaded anew after that he only tells them, until it is ten minutes since he asked.
do
    local net, odoba, grim, zul = Guild()
    net.login(odoba)
    net.login(grim)
    net.pass(20)
    net.login(zul, true)
    net.pass(12)
    same(net.said(zul), "GUILD H, GUILD A", "the addon's first time, by a /reload: all asked")
    same(Count(People(zul)) .. " " .. Count(People(odoba)) .. " " .. Count(People(grim)), "2 2 2", "he has them, and they him")
    local Time = zul.ns.Game.Time
    check(Time() - Char(zul).called <= 12, "when he asked is kept")
    for _, its in ipairs({ { 0, "C", 0, "right after" }, { 590, "C", 0, "ten minutes not over" }, { 592, "H", 1, "ten minutes over" },
        { 0, "C", 0, "right after that" }, { 9000, "H", 1, "hours after" }, { -9000, "H", 1, "a clock put back" } }) do
        net.pass(61)                             -- each of them answers him once a minute at most
        if its[1] ~= 0 then Char(zul).called = Time() - its[1] end
        local from, before = #zul.sent + 1, #grim.sent
        zul.fire("PLAYER_ENTERING_WORLD", false, true)
        net.pass(12)
        same(net.said(zul, from), "GUILD " .. its[2] .. ", GUILD A", "loaded anew, " .. its[4])
        same(#grim.sent - before, its[3], "answered or not, " .. its[4])
    end
    -- Something else than a number there, as only a broken file has it.
    local next = net.again(zul, 5)
    next.env.KinetixPVPForeverChar.called = "yes"
    next.fire("ADDON_LOADED", "KinetixPVPForever")
    same(Char(next).called, nil, "no number: as if he never had")
end

-- The first time in a battleground, where the game holds it all back: it has not gone out, and loaded anew in there he asks
-- all the same, once he is out.
do
    local net, odoba, grim = Guild()
    net.login(grim)
    net.pass(20)
    odoba.game.lockdown = true
    net.login(odoba, true)
    net.pass(20)
    same(tostring(Char(odoba).called) .. " " .. #odoba.sent, "nil 0", "held back: not asked yet")
    odoba = net.again(odoba, 5)
    net.login(odoba, true)
    net.pass(20)
    same(#odoba.sent, 0, "nor after a reload in there")
    odoba.game.lockdown = nil
    net.pass(14)
    same(net.said(odoba):find("GUILD H", 1, true) ~= nil, true, "but once he is out")
    same(Count(People(odoba)) .. " " .. Count(People(grim)), "1 1", "and heard, both ways")
end

------------------------------------------------------------------ his card, and what is read

do
    local w = World(addonDir, { game = { total = 11210, kills = 812, worn = { [1] = EPIC[1], [3] = BLUE[1], [16] = EPIC[2] },
        suffixes = { [16] = -36 } } }).load()
    local Share = w.ns.Share
    same(Share.Card("C"), "C1;2;WARRIOR;8;11210;812;" .. Items(w.game.worn, w.game.suffixes) .. ";" .. w.ns.VERSION
        .. ";0;2", "his card, its suffix and all, which version he runs, what he gained this week, and that he is a man")
    same(Share.Card("H"):sub(1, 3), "H1;", "and asking for theirs")
    local card = Share.Read(Share.Card("C"))
    same(card.kind .. card.race .. card.class .. card.rank .. card.points .. card.kills, "C2WARRIOR811210812", "read back")
    same(card.version .. " " .. card.week .. " " .. card.sex, w.ns.VERSION .. " 0 2", "the version, the week and the sex")
    w.game.sex = 3
    same(Share.Card("C"):match(";0;%d$") .. " " .. Share.Read(Share.Card("C")).sex, ";0;3 3", "a woman's")
    w.game.sex = 2
    for last, sex in pairs({ [";0;2"] = "2", [";0;3"] = "3", [";;3"] = "3", [";0;3;more to come"] = "3", [";0"] = "nil", [""] = "nil",
        [";0;"] = "nil", [";0;1"] = "nil", [";0;23"] = "nil", [";0;x"] = "nil" }) do
        local its = Share.Read("C1;2;WARRIOR;8;400;7;" .. EPIC[1] .. ";0.17.2" .. last)
        same(tostring(its and its.sex) .. " " .. its.rank .. its.points .. its.kills .. its.items[1] .. its.version,
            sex .. " 84007" .. EPIC[1] .. "0.17.2", "the sex, none of a version before this one or of no sense, all "
            .. "else read as ever: [" .. last .. "]")
    end
    same(card.items[1] .. " " .. card.items[3] .. " " .. card.items[16] .. " " .. card.suffix[16], EPIC[1] .. " " .. BLUE[1]
        .. " " .. EPIC[2] .. " -36", "with what he wears where")
    same(Count(card.items) .. Count(card.suffix), "31", "and nothing else")
    same(Share.Link(card, 16), ("item:%d::::::-36"):format(EPIC[2]), "the link for a tooltip, with the suffix in its place")
    same(Share.Link(card, 1), ("item:%d::::::0"):format(EPIC[1]), "and without")
    same(Share.Link(card, 2), nil, "none where nothing is worn")
    -- Everything worn with long suffixes: still one message, without the suffixes then.
    local worn, suffixes = {}, {}
    for _, slot in ipairs(SLOTS) do worn[slot], suffixes[slot] = EPIC[1], -999999 end
    w.game.worn, w.game.suffixes = worn, suffixes
    check(#Share.Card("C") <= 255, "never longer than the game sends: " .. #Share.Card("C"))
    same(Share.Card("C"):find(":", 1, true), nil, "too long with the suffixes: without them")
    same(Count(Share.Read(Share.Card("C")).items), 17, "every place still told")
    -- To the letter: 255 are sent and read, 256 are not. All seventeen without a suffix, and what each suffix adds (":-12345").
    local many, more = 0, 255 - #Share.Card("C", true)
    for _, slot in ipairs(SLOTS) do
        local long = math.min(6, more - 1)
        suffixes[slot] = long >= 2 and -tonumber(("9"):rep(long - 1)) or nil
        if suffixes[slot] then many, more = many + 1, more - long - 1 end
    end
    same(more .. " " .. #Share.Card("C") .. " " .. select(2, Share.Card("C"):gsub(":", "")), "0 255 " .. many,
        "as long as a message may be: all told")
    suffixes[SLOTS[2]] = suffixes[SLOTS[2]] * 10
    same(select(2, Share.Card("C"):gsub(":", "")), 0, "one letter more: without the suffixes")
    local head = "C1;2;WARRIOR;8;1;1;"
    same(Share.Read(head .. ("1"):rep(255 - #head)) ~= nil, true, "one of 255 letters is read")
    same(Share.Read(head .. ("1"):rep(256 - #head)), nil, "one of 256 is none the game sends")
    for _, slot in ipairs(SLOTS) do suffixes[slot] = 0 end
    same(Share.Card("C"):find(":", 1, true), nil, "a link that says there is no suffix: none told")
    -- Nothing known of the rank or kills yet: those are left empty, the rest is told.
    w.game.total, w.game.kills = nil, nil
    same(Share.Card("C"):match("^C1;2;WARRIOR;;;;"), "C1;2;WARRIOR;;;;", "no rank or kills known, none told")
    -- Of this week's points there are no more than of the season's.
    for week, want in pairs({ ["300"] = "300", ["400"] = "400", ["401"] = "nil", ["42996533"] = "nil", ["-3"] = "nil", [""] = "nil" }) do
        same(tostring(Share.Read("C1;2;WARRIOR;8;400;1;;0.12.0;" .. week).week), want, "a week of [" .. week .. "] out of 400")
    end
    same(Share.Read("C1;2;WARRIOR;8;;1;;0.12.0;300").week, nil, "nor any where the season's are not told")
    -- What is not a message of this addon's form is nothing; figures out of bounds are not told.
    for text, why in pairs({ [""] = "empty", ["X1;2;WARRIOR;8;1;1;"] = "a kind of no meaning", ["H2;2;WARRIOR;8;1;1;"] =
        "a later form", ["C1;2;warrior;8;1;1;"] = "a class not as the game writes it", ["C1;2;W;8;1;1;"] = "too short a class",
        ["C1;2;WARRIOR;8;1"] = "cut short", [("C1;2;WARRIOR;8;1;1;" .. ("1,"):rep(130))] = "too long",
        ["C1;2;ABCDEFGHIJKLMNOPQ;8;1;1;"] = "too long a class" }) do
        same(Share.Read(text), nil, "read as nothing: " .. why)
    end
    for _, text in ipairs({ 42, true, {} }) do same(Share.Read(text), nil, "nor what is not words: " .. type(text)) end
    local odd = Share.Read("C1;99999;DRUID;15;123456789;9999999999;0,-5,abc,7:x,8:-1234567,9:12,,,,,,,,,,,,,,,,,,,1")
    same(odd and odd.class, "DRUID", "odd figures: still read")
    same(tostring(odd.race) .. tostring(odd.rank) .. tostring(odd.points) .. tostring(odd.kills), "nilnilnilnil",
        "but none of those out of bounds")
    same(Count(odd.items), 0, "and no item of no sense")
    local some = Share.Read("C1;2;WARRIOR;3;3000;5;5,6,7:-12,8:1234567;and more to come")
    same(some and some.items[1] .. some.items[2] .. some.items[3] .. some.items[15], "5678", "a later version's more at the end")
    for words, version in pairs({ [";0.11.0"] = "0.11.0", [";1.2.34;more"] = "1.2.34", [";0.11"] = "nil", [";x0.11.0"] = "nil", [""] = "nil",
        [";0.11.0000"] = "nil" }) do
        same(tostring(Share.Read("C1;2;WARRIOR;3;3000;5;5" .. words).version), version, "the version in: " .. words)
    end
    same(some.suffix[3] .. tostring(some.suffix[15]), "-12nil", "a suffix out of bounds left out")
    same(Share.Read("F1").kind .. Share.Read("F1;later").kind, "FF", "asked to forget")
    same(Share.Read("F2"), nil, "but not of a later form")

    -- A name whole, in every way the game tells one: as its lists have it, as a link does, the surname apart.
    for _, its in ipairs({ { "Zulgar Madeup" }, { "Zulgar-Madeup" }, { "Zulgar", "Madeup" }, { "Zulgar Madeup", "Madeup" } }) do
        same(Share.Full(its[1], its[2]), "Zulgar Madeup", "a whole name of " .. table.concat(its, " and "))
    end
    same(tostring(Share.Full("Zulgar", "")) .. tostring(Share.Full("")) .. tostring(Share.Full(nil, "Madeup")), "Zulgarnilnil",
        "without a surname the name alone; of no name none")
    same(tostring(Share.Full("|cffff0000Zulgar|r Madeup")) .. tostring(Share.Full("Zul\ngar", "Madeup")), "nilnil",
        "nor one with the game's own signs in it")
    same(Share.Me(), "Odoba Madeup", "his own")
    -- The side by the race, his own where that is not told: the ranks have other names there.
    same(tostring(Share.Alliance({ race = 1 })) .. tostring(Share.Alliance({ race = 8 })) .. tostring(Share.Alliance({})),
        "truefalsefalse", "a human's side, a troll's, his own")
    same(w.ns.Game.RankName(8, true) ~= w.ns.Game.RankName(8, false), true, "the ranks' names differ")
    same(Share.Who({ race = 2, class = "WARRIOR" }), "Orc Warrior", "race and class")
    w.env.LOCALIZED_CLASS_NAMES_MALE, w.env.RAID_CLASS_COLORS = nil, nil
    same(Share.Who({ race = 2, class = "WARRIOR" }) .. ", " .. Share.Who({ class = "MAGE" }), "Orc Warrior, Mage", "without the game's words")
    same(Share.Tone({ class = "WARRIOR" }), w.ns.Look.CREAM, "and without its colors")
end

------------------------------------------------------------------ a guild

do
    local net, odoba, grim, zul, mortis = Guild()
    net.login(odoba)
    net.pass(5)
    same(#odoba.sent, 0, "nothing before he has settled in the world")
    net.pass(5)
    same(net.said(odoba), "GUILD H, GUILD A", "then one hello to the guild, asking for theirs, and who is up for what")
    same(odoba.rosterAsked, 1, "and the game asked for the guild's members")
    same(odoba.prefixes.KinetixPVP, true, "its prefix known to the game")
    net.login(grim)
    net.pass(12)
    same(net.said(grim), "GUILD H, GUILD A", "the next one's hello")
    same(net.said(odoba, 3), "GUILD T, GUILD R, WHISPER Grimtusk Madeup C, WHISPER Grimtusk Madeup T, WHISPER Grimtusk Madeup R",
        "how far he is with the challenges, and in dungeons and raids, to all once he has logged in; answered by whispers, his "
        .. "card and these, without asking back")
    local its = People(odoba)["Grimtusk Madeup"]
    same(its and its.rank .. " " .. its.points .. " " .. its.kills .. " " .. its.class .. " " .. its.race .. " " .. its.via,
        "9 14100 2210 ROGUE 2 guild", "each heard from")
    same(People(grim)["Odoba Madeup"] and People(grim)["Odoba Madeup"].rank, 8, "both ways")
    same(People(grim)["Odoba Madeup"].suffix[3], -19, "the suffix of what he wears too")
    same(People(odoba)["Odoba Madeup"], nil, "never himself")
    net.login(zul)
    net.login(mortis)
    net.pass(40)
    same(Count(People(odoba)) .. Count(People(grim)) .. Count(People(zul)) .. Count(People(mortis)), "3333", "all of them")
    same(People(odoba)["Mortis Madeup"].rank, 0, "no rank is a rank of none")
    local messages = 0
    for _, w in ipairs(net.worlds) do messages = messages + #w.sent end
    same(messages, 4 * 4 + 3 * (3 + 2 + 2), "a hello, a question, how far they are with the challenges, and in dungeons and "
        .. "raids, and an answer of three to each who came later, by the two who came at once to each other, no more")
    for _, w in ipairs(net.worlds) do
        same(#w.said + #w.chat + #w.errors + #w.refused, 2, "nothing red, nothing refused, two lines in the chat: " .. w.short)
        same(w.said[1], "KinetixPVPForever: Type /kpp or click its minimap button to open it.", "how to open it, as he logs in for the first time")
        same(w.said[2], "Your guild, communities and friends who have it too see your progress, gear and what you're up for. You "
            .. "can turn that off in its Settings, under Sharing.", "and what others see of him")
    end
    same(net.offline, 0, "no whisper to anyone offline")
    -- Each one's list: the highest rank first, himself among them.
    local list = odoba.ns.Share.List()
    local names = {}
    for i, one in ipairs(list) do names[i] = one.name .. (one.me and "*" or "") .. (one.online and "" or "-") end
    same(table.concat(names, " "), "Grimtusk Odoba* Zulgar Mortis", "the list: by rank")
    same(odoba.ns.Share.Progress(list[2].its), 1010, "how far into his rank")
    same(select(2, odoba.ns.Share.Progress(list[2].its)), 1950, "of how much")
    same(odoba.ns.Share.Progress({ rank = 14, points = 30000 }), nil, "none at the highest rank")
    same(odoba.ns.Share.Who(list[3].its), "Troll Shaman", "race and class, as the game names them")
    same(table.concat(odoba.ns.Share.Tone(list[1].its), " "), "1 0.96 0.41", "in the class's color")
    same(odoba.ns.Share.Alliance(list[1].its), false, "of the Horde")

    -- Logged out: still listed, as last told, no longer online.
    net.logout(zul)
    net.pass(2)
    for _, one in ipairs(odoba.ns.Share.List()) do
        if one.name == "Zulgar Madeup" then same(one.online, false, "gone: not online") end
    end
    same(People(odoba)["Zulgar Madeup"].rank, 1, "but kept")

    -- A change that stands is told once; one that comes back to what was told is not.
    local before, heard = #odoba.sent, #grim.sent
    odoba.game.total = 11300
    odoba.ns.Changed()
    net.pass(20)
    odoba.game.total = 11400
    odoba.ns.Changed()
    net.pass(44)
    same(#odoba.sent, before, "not while it keeps changing")
    net.pass(2)
    same(net.said(odoba, before + 1), "GUILD C", "then once, to the guild, asking nothing")
    same(People(grim)["Odoba Madeup"].points, 11400, "the others know")
    same(#grim.sent, heard, "and do not answer a mere telling")
    before = #odoba.sent
    odoba.game.total = 11500
    odoba.ns.Changed()
    net.pass(10)
    odoba.game.total = 11400
    odoba.ns.Changed()
    net.pass(60)
    same(#odoba.sent, before, "back to what was told: nothing to tell")
    odoba.game.worn[10] = BLUE[3]
    odoba.fire("PLAYER_EQUIPMENT_CHANGED", 10, false)
    net.pass(50)
    same(net.said(odoba, before + 1), "GUILD C", "a piece put on is told")
    same(People(grim)["Odoba Madeup"].items[10], BLUE[3], "and known")
    same(#odoba.timers, 0, "nothing left waiting")

    -- After the interface is loaded anew he only tells.
    before = #grim.sent
    local reloaded = #odoba.sent
    odoba.fire("PLAYER_ENTERING_WORLD", false, true)
    net.pass(10)
    same(net.said(odoba, reloaded + 1), "GUILD C, GUILD A", "after a reload: told, not asked; but who is up for what is asked anew")
    same(#grim.sent, before, "so nobody answers")
    odoba.fire("PLAYER_ENTERING_WORLD", false, false)
    net.pass(10)
    same(#odoba.sent, reloaded + 2, "nothing after a mere loading screen")

    -- Asked twice within a minute: answered once.
    before = #grim.sent
    odoba.ns.Share.Hello(true)
    net.pass(5)
    odoba.ns.Share.Hello(true)
    net.pass(5)
    same(net.said(grim, before + 1), "WHISPER Odoba Madeup C, WHISPER Odoba Madeup T, WHISPER Odoba Madeup R",
        "one answer a minute to each")
    net.pass(60)
    odoba.ns.Share.Hello(true)
    net.pass(5)
    same(net.said(grim, before + 4), "WHISPER Odoba Madeup C", "and again after that; how far he is with the challenges only as "
        .. "something of it has changed")

    -- The game's limits: held back, then sent; in order, apart.
    odoba.game.throttle = 2
    before = #odoba.sent
    odoba.ns.Share.Hello(false)
    net.pass(5)
    same(#odoba.sent, before, "refused as too many: not yet")
    same(#odoba.refused, 1, "the game said so")
    net.pass(25)
    same(#odoba.sent, before + 1, "sent once the game takes it")
    odoba.game.lockdown = true
    before = #odoba.sent
    local refused = #odoba.refused
    odoba.ns.Share.Hello(false)
    net.pass(120)
    same(#odoba.sent .. " " .. #odoba.refused, before .. " " .. refused, "where the game locks them: not even tried")
    odoba.game.lockdown = nil
    net.pass(11)
    same(#odoba.sent, before + 1, "and sent once that is over")
    for _, w in ipairs(net.worlds) do
        for i = 2, #w.sent do
            check(w.sent[i].at - w.sent[i - 1].at >= 1.2 - 1e-6, "a message after another a moment later: " .. w.short)
        end
    end
    -- What waits for the same ones is told anew, not twice: a hello still asks, and all of it is as it is now.
    for _, ask in ipairs({ true, false }) do
        odoba.game.throttle = 1
        before = #odoba.sent
        odoba.ns.Share.Hello(ask)
        odoba.game.total = odoba.game.total + 10
        odoba.ns.Share.Hello(false)
        net.pass(15)
        same(net.said(odoba, before + 1), ask and "GUILD H" or "GUILD C", "one message for two" .. (ask and ", still asking" or ""))
        same(odoba.sent[#odoba.sent].text:match("^%u1;2;WARRIOR;8;(%d+);"), tostring(odoba.game.total), "with the newest figures")
        same(People(grim)["Odoba Madeup"].points, odoba.game.total, "and so heard")
    end
    -- Two who ask while the game holds messages back: each is answered.
    net.pass(70)
    odoba.game.throttle = 1
    before = #odoba.sent
    grim.ns.Share.Hello(true)
    mortis.ns.Share.Hello(true)
    net.pass(20)
    same(net.said(odoba, before + 1), "WHISPER Grimtusk Madeup C, WHISPER Mortis Madeup C", "two answers, one after the other")
    -- One that the game keeps refusing is given up in the end.
    odoba.game.throttle = 1000
    before = #odoba.refused
    odoba.ns.Share.Hello(false)
    net.pass(600)
    same(#odoba.refused - before, 31, "tried so often, no more")
    odoba.game.throttle = 0
    net.pass(5)
    same(#odoba.timers, 0, "and nothing left waiting")

    -- Sharing turned off: those online forget him, nobody is answered; he still hears them.
    before = #odoba.sent
    Turn(odoba, "share", false)
    same(tostring(odoba.ns.Share.On()) .. " " .. tostring(odoba.env.KinetixPVPForeverDB.off["share:guild"]) .. " " .. tostring(Char(odoba).share),
        "false true nil", "turned off, and kept so for all his characters")
    net.pass(2)
    same(net.said(odoba, before + 1), "GUILD F", "those online asked to forget him")
    same(People(grim)["Odoba Madeup"], nil, "and they do")
    same(odoba.ns.Share.Card("C") ~= nil, true, "his card still made, for his own row")
    before = #odoba.sent
    grim.ns.Share.Hello(true)
    net.pass(70)
    same(#odoba.sent, before, "he answers nobody")
    same(People(odoba)["Grimtusk Madeup"].rank, 9, "but hears them")
    odoba.game.total = 12000
    odoba.ns.Changed()
    net.pass(60)
    same(#odoba.sent, before, "and tells no change")
    -- One who comes into the world now, and may not have been there as it was turned off: asked to forget him, once.
    for i = 1, 2 do
        grim.ns.Queue.Arrive()
        net.pass(70)
        same(net.said(odoba, before + 1), "WHISPER Grimtusk Madeup F", "asked how it stands, the " .. i .. ". time")
    end
    before = #odoba.sent
    Turn(odoba, "share", true)
    same(tostring(odoba.env.KinetixPVPForeverDB.off["share:guild"]), "nil", "on again")
    net.pass(5)
    same(net.said(odoba, before + 1), "GUILD H, GUILD A, GUILD T, GUILD R", "his hello again, asking for theirs; and all else he tells of himself")
    same(People(grim)["Odoba Madeup"] and People(grim)["Odoba Madeup"].points, 12000, "and they know him again")
    same(#odoba.blocked, 0, "nothing the game forbids")
end

-- Sharing off: who was not there as it was turned off is asked to forget him at the next login, and so is who knows another
-- of his characters, at that one's.
do
    local net, odoba, _, zul = Guild()
    local other = net.add("Gorm", { total = 5400, class = "MAGE", raceID = 8 })
    for _, w in ipairs({ odoba, zul, other }) do net.login(w) end
    net.pass(20)
    net.logout(other)
    zul = net.again(zul, 100)
    Turn(odoba, "share", false)
    net.pass(5)
    odoba = net.again(odoba, 100)
    net.login(zul)
    net.pass(20)
    same(tostring(People(zul)["Odoba Madeup"] ~= nil) .. tostring(People(zul)["Gorm Madeup"] ~= nil), "truetrue", "he was not there: he has both")
    net.login(odoba)
    net.pass(20)
    same(net.said(odoba), "GUILD F, GUILD A", "at the login: they are to forget him, and how do they stand")
    same(People(zul)["Odoba Madeup"], nil, "and he does")
    -- The other character, on the same account.
    other = net.again(other, 100)
    for _, key in ipairs({ "share:guild", "share:friends" }) do other.env.KinetixPVPForeverDB.off[key] = true end
    net.login(other)
    net.pass(20)
    same(net.said(other) .. " " .. tostring(People(zul)["Gorm Madeup"]), "GUILD F, GUILD A nil", "the other one as well")
    same(#odoba.blocked + #other.blocked + #zul.errors, 0, "nothing the game forbids")
end

-- Where the guild's list has only those who are online, as the player can have it, who goes stays on the page.
do
    local net, odoba, grim, zul = Guild()
    for _, w in ipairs({ odoba, grim, zul }) do net.login(w) end
    net.pass(20)
    odoba.game.onlineOnly = true
    odoba.fire("GUILD_ROSTER_UPDATE", false)
    net.logout(zul)
    net.pass(5)
    local list = {}
    for i, one in ipairs(odoba.ns.Share.List()) do list[i] = one.name:match("^%a+") .. " " .. tostring(one.online) end
    table.sort(list)
    same(table.concat(list, ", "), "Grimtusk true, Odoba true, Zulgar false", "he is there still, offline")
    odoba.game.onlineOnly = nil
    for i = #odoba.game.members, 1, -1 do
        if odoba.game.members[i].name == "Zulgar Madeup" then table.remove(odoba.game.members, i) end
    end
    odoba.fire("GUILD_ROSTER_UPDATE", false)
    net.pass(1)
    same(#odoba.ns.Share.List(), 2, "all of them listed: one who has left the guild goes")
end

------------------------------------------------------------------ friends, Battle.net, and strangers

do
    local net = Network()
    local odoba = net.add("Odoba", { total = 11210, class = "WARRIOR" }, false)
    local pal = net.add("Thrallin", { total = 6800, class = "HUNTER", race = "Orc", raceID = 2 }, false)
    local far = net.add("Kazgar", { total = 13000, class = "WARLOCK", race = "Orc", raceID = 2, surname = "Elsewhere" }, false)
    local away = net.add("Gorm", { total = 4000, class = "WARRIOR" }, false)
    local other = net.add("Velka", { total = 9000, class = "PRIEST", race = "Troll", raceID = 8 }, false)
    local stranger = net.add("Nobody", { total = 14250, class = "ROGUE" }, false)
    net.friends(odoba, pal)
    net.friends(odoba, away)
    net.bnet(odoba, far)
    net.bnet(odoba, other, 2)             -- in another of the game's versions
    net.login(pal)
    net.login(far)
    net.login(other)
    net.login(stranger)
    net.pass(12)
    net.login(odoba)
    net.pass(12)
    local said = net.said(odoba)
    check(said:find("WHISPER Thrallin Madeup H", 1, true) ~= nil, "a friend online whispered: " .. said)
    check(said:find("BN %d+ H") ~= nil, "a Battle.net friend in this game told by Battle.net: " .. said)
    same(select(2, said:gsub(",", "")) + 1, 4, "two each, and to nobody else: not the friend offline, not the one in another version")
    same(People(odoba)["Thrallin Madeup"] and People(odoba)["Thrallin Madeup"].via, "friend", "the friend heard")
    same(People(odoba)["Kazgar Elsewhere"] and People(odoba)["Kazgar Elsewhere"].via, "bnet", "the Battle.net friend too")
    same(People(far)["Odoba Madeup"] and People(far)["Odoba Madeup"].via, "bnet", "both ways")
    same(net.offline, 0, "no whisper to anyone offline")
    local names = {}
    for i, one in ipairs(odoba.ns.Share.List()) do names[i] = one.name .. (one.online and "" or "-") end
    same(table.concat(names, " "), "Kazgar Elsewhere Odoba Thrallin", "listed, online")
    -- A friend who comes online later says hello.
    net.login(away)
    net.pass(30)
    same(People(odoba)["Gorm Madeup"] and People(odoba)["Gorm Madeup"].rank, 4, "the friend who came later")
    -- Someone not of his guild or friends: neither heard nor answered, whatever he sends, right after a hello or long after;
    -- nor does he call an alert, nor is the player told of a later version by him.
    for _, seconds in ipairs({ 0, 400 }) do
        net.pass(seconds)
        local lines, sent = #odoba.said, #odoba.sent
        stranger.fire("CHAT_MSG_ADDON", "x", "y", "WHISPER", "z")
        for _, text in ipairs({ stranger.ns.Share.Card("H"), "A1;60;1;Nobody Madeup;489:" .. math.floor(odoba.server) .. ";;", "J1",
            "C1;2;ROGUE;1;800;1;;99.0.0;0" }) do
            stranger.env.C_ChatInfo.SendAddonMessage("KinetixPVP", text, "WHISPER", "Odoba Madeup")
        end
        net.pass(5)
        odoba.fire("FRIENDLIST_UPDATE")
        net.pass(5)
        same(People(odoba)["Nobody Madeup"], nil, "a stranger's whisper: nothing, after " .. seconds)
        same(#odoba.sent - sent .. " " .. #odoba.said - lines .. " " .. tostring(odoba.ns.Alerts.Parts().shown), "0 0 nil", "and not answered")
    end
    -- The one name his messages go under, no longer than the game takes: that of the versions before it had its name is
    -- another addon's, as any is.
    local known = {}
    for prefix in pairs(odoba.prefixes) do known[#known + 1] = prefix .. " " .. #prefix end
    same(table.concat(known, ", "), "KinetixPVP 10", "listens for the messages of its own")
    local others = 0
    for _, its in ipairs(odoba.sent) do if its.prefix ~= "KinetixPVP" then others = others + 1 end end
    same(others, 0, "and sends no others")
    -- What does not come from the addon, or comes from himself, is nothing.
    for _, prefix in ipairs({ "OtherAddon", "AnotherAddon", "KinetixPVPForever" }) do
        odoba.fire("CHAT_MSG_ADDON", prefix, "C1;2;WARRIOR;14;30000;1;", "GUILD", "Thrallin Madeup")
        odoba.fire("BN_CHAT_MSG_ADDON", prefix, "C1;2;WARRIOR;14;30000;1;", "WHISPER", odoba.game.bnet[1][1].gameAccountID)
    end
    odoba.fire("CHAT_MSG_ADDON", "KinetixPVP", "C1;2;WARRIOR;14;30000;1;", "GUILD", "Odoba Madeup")
    odoba.fire("CHAT_MSG_ADDON", "KinetixPVP", "C1;2;WARRIOR;14;30000;1;", "SAY", "Thrallin Madeup")
    odoba.fire("BN_CHAT_MSG_ADDON", "KinetixPVP", "C1;2;WARRIOR;14;30000;1;", "WHISPER", 999)
    odoba.fire("CHAT_MSG_ADDON", "KinetixPVP", "what else there is", "WHISPER", "Thrallin Madeup")
    odoba.fire("BN_CHAT_MSG_ADDON", "KinetixPVP", "what else there is", "WHISPER", odoba.game.bnet[1][1].gameAccountID)
    same(People(odoba)["Thrallin Madeup"].rank, 6, "another addon's, his own, one said aloud, an unknown account: nothing")
    same(People(odoba)["Kazgar Elsewhere"].rank, 9, "nor what cannot be read")
    same(People(odoba)["Odoba Madeup"], nil, "never himself")
    -- Asked to forget: forgotten.
    odoba.fire("CHAT_MSG_ADDON", "KinetixPVP", "F1", "WHISPER", "Thrallin Madeup")
    same(People(odoba)["Thrallin Madeup"], nil, "forgotten when asked")
    -- A friend no longer a friend: off the page, though kept.
    pal.ns.Share.Hello(true)
    net.pass(5)
    table.remove(odoba.game.friends, 1)
    odoba.fire("FRIENDLIST_UPDATE")
    names = {}
    for i, one in ipairs(odoba.ns.Share.List()) do names[i] = one.name end
    same(table.concat(names, " "), "Kazgar Elsewhere Odoba Gorm", "a friend removed: off the page")
    same(People(odoba)["Thrallin Madeup"] ~= nil, true, "though kept")
end

-- The guild's first member is another; a Battle.net friend's realm is no part of his name.
do
    local net = Network()
    local grim = net.add("Grimtusk", { total = 14100, class = "ROGUE" })
    local odoba = net.add("Odoba", { total = 11210 })
    local far = net.add("Kazgar", { total = 13000, class = "WARLOCK", surname = "Otherplace" }, false)
    net.bnet(odoba, far)
    odoba.game.bnet[1][1].realmName = "New Mad-eup"
    for _, w in ipairs({ grim, far, odoba }) do
        net.login(w)
        net.pass(12)
    end
    local names = {}
    for i, one in ipairs(odoba.ns.Share.List()) do names[i] = one.name .. (one.online and "" or "-") end
    same(table.concat(names, " "), "Grimtusk Kazgar Otherplace Odoba", "both listed, both online")
end

------------------------------------------------------------------ names: everyone has a surname in this game

-- What he tells the guild the game brings to him too: he is never one of the others. The versions before 0.12.1 took him for
-- one, by the first name alone: what they kept of him goes at the login, and as the interface is loaded anew.
do
    local net, odoba, grim = Guild()
    local own, Fire = 0, odoba.fire
    odoba.fire = function(event, ...)
        if event == "CHAT_MSG_ADDON" and select(4, ...) == "Odoba Madeup" then own = own + 1 end
        return Fire(event, ...)
    end
    net.login(grim)
    net.login(odoba)
    net.pass(12)
    check(own >= 2, "his own messages come back to him: " .. own)
    same(People(odoba)["Odoba Madeup"], nil, "and are not kept")
    same(People(odoba)["Odoba"], nil, "by no other name either")
    same(#odoba.ns.Share.List(), 2, "listed once")
    for _, reload in ipairs({ false, true }) do
        local now = math.floor(odoba.server)
        People(odoba)["Odoba Madeup"] = { rank = 9, points = 13080, heard = now, seen = now, via = "guild", items = {} }
        Char(odoba).up["Odoba Madeup"] = { many = 1, queues = { { key = "bg:489", at = now } }, inside = {}, looking = {}, heard = now }
        same(#odoba.ns.Share.List(), 3, "as those versions left it: twice there")
        if not reload then odoba = net.again(odoba) end
        net.login(odoba, reload)
        net.pass(12)
        local how = reload and "loaded anew" or "logged in"
        same(tostring(People(odoba)["Odoba Madeup"]) .. tostring(Char(odoba).up["Odoba Madeup"]), "nilnil", "gone once " .. how)
        same(#odoba.ns.Share.List(), 2, "listed once, " .. how)
        same(People(odoba)["Grimtusk Madeup"] ~= nil, true, "the others stay, " .. how)
    end
end

-- Two of the guild with the same first name: each his own row, his own place on the stage, his own answer.
do
    local net, odoba, _, zul = Guild()
    local other = net.add("Zulgar", { total = 14100, class = "ROGUE", race = "Orc", raceID = 2, surname = "Bloodeye", worn = {} })
    for _, w in ipairs({ odoba, zul, other }) do net.login(w) end
    net.pass(20)
    same(tostring(People(odoba)["Zulgar Madeup"].rank) .. " " .. tostring(People(odoba)["Zulgar Bloodeye"].rank), "1 9",
        "two of one first name: both kept, each his own")
    same(tostring(People(other)["Zulgar Madeup"] ~= nil) .. tostring(People(other)["Zulgar Bloodeye"]), "truenil",
        "and of these each knows the other, and not himself")
    odoba.ns.Page("people")
    local parts, view = odoba.ns.GuildPage.Parts(), {}
    for _, row in ipairs(parts.rows) do
        if row:IsVisible() and row.one.name:find("^Zulgar") then view[#view + 1] = row.name:GetText() end
    end
    same(table.concat(view, ", ") .. " ", "Zulgar Bloodeye, Zulgar Madeup ", "both on the page, by their whole names")
    for _, row in ipairs(parts.rows) do
        if row:IsVisible() and row.one.name == "Zulgar Bloodeye" then
            odoba.click(row)
            break
        end
    end
    same(odoba.ns.GuildPage.Parts().shown.name .. ", " .. Read.PeopleStage(odoba):match("^[^|]+"), "Zulgar Bloodeye, Centurion Zulgar ",
        "the one clicked is the one shown")
    odoba.enterFrame(parts.block.overs[2])
    same(odoba.tooltip.lines[1].text, "Zulgar Bloodeye", "by his whole name under the pointer there")
    odoba.leaveFrame(parts.block.overs[2])
end

-- Friends in this game alone, whom the game whispers to by name: told and heard so, answered so; none whispered to who has
-- gone; across the sides, where a whisper finds no one, only by Battle.net.
do
    local net = Network()
    local odoba = net.add("Odoba", { total = 11210, class = "WARRIOR" }, false)
    local pal = net.add("Thrallin", { total = 6800, class = "HUNTER", race = "Orc", raceID = 2 }, false)
    local foe = net.add("Velka", { total = 9000, class = "PRIEST", race = "Human", raceID = 1 }, false)
    net.bnet(odoba, pal, nil, nil, true)
    net.bnet(odoba, foe, nil, nil, true)
    odoba.game.bnet[2][1].factionName = "Alliance"
    net.login(pal)
    net.login(foe)
    net.pass(12)
    net.login(odoba)
    net.pass(12)
    local said = net.said(odoba)
    check(said:find("WHISPER Thrallin Madeup H", 1, true) ~= nil, "a friend in this game alone: whispered to by name: " .. said)
    check(not said:find("BN 1%d0 ") and not said:find("WHISPER Velka", 1, true), "the other side's: by Battle.net alone: " .. said)
    same(People(odoba)["Thrallin Madeup"] and People(odoba)["Thrallin Madeup"].via, "bnet", "he is heard")
    same(People(pal)["Odoba Madeup"] and People(pal)["Odoba Madeup"].rank, 8, "and hears")
    check(net.said(pal):find("WHISPER Odoba Madeup C", 1, true) ~= nil, "asked, he answers in the same way: " .. net.said(pal))
    -- He has gone, and something is told: nothing goes to him, who would be named in the chat as one not there.
    net.logout(pal)
    net.pass(1)
    local before = #odoba.sent
    odoba.ns.Share.Hello(false)
    net.pass(5)
    check(not net.said(odoba, before + 1):find("Thrallin", 1, true), "gone: not whispered to: " .. net.said(odoba, before + 1))
    same(net.offline, 0, "no whisper to anyone offline")
    -- A message that waits as he goes is not sent any more.
    net.login(pal)
    net.pass(12)
    before = #odoba.sent
    odoba.game.throttle = 3
    odoba.ns.Share.Hello(false)
    net.logout(pal)
    odoba.game.throttle = nil
    net.pass(10)
    same(net.offline, 0, "nor what was waiting: " .. net.said(odoba, before + 1))
end

-- A friend by his name who is one by Battle.net as well is told once.
do
    local net = Network()
    local odoba = net.add("Odoba", { total = 11210, class = "WARRIOR" }, false)
    local pal = net.add("Thrallin", { total = 6800, class = "HUNTER", race = "Orc", raceID = 2 }, false)
    net.friends(odoba, pal)
    net.bnet(odoba, pal)
    net.login(pal)
    net.pass(12)
    net.login(odoba)
    net.pass(12)
    same(net.said(odoba), "WHISPER Thrallin Madeup H, WHISPER Thrallin Madeup A", "a friend in both ways: told once")
    same(People(pal)["Odoba Madeup"] and People(pal)["Odoba Madeup"].rank, 8, "and he knows")
end

-- A later version is out once two have it, or a later one still, or once one has had it for a week: a plate in the menu on
-- every page, a card once, the address on a click, and from the next login on one line in the chat. An addon has no internet:
-- it goes by what the others who run it have.
do
    local net = Network()
    local odoba = net.add("Odoba", { total = 11210 })
    local others = {}
    for i, name in ipairs({ "Zulgar", "Grimtusk", "Mortis" }) do
        others[i] = net.add(name, { total = 1500, class = "SHAMAN" })
        net.login(others[i])
    end
    net.login(odoba)
    net.pass(40)
    local mine = odoba.ns.VERSION
    local first = tonumber(mine:match("^%d+"))
    local function V(rest, more) return first + (more or 0) .. rest end
    local function Hear(name, version)
        odoba.fire("CHAT_MSG_ADDON", "KinetixPVP", "C1;8;SHAMAN;1;1500;37;;" .. (version or ""), "GUILD", name .. " Madeup")
        net.pass(1)
        return Read.Newer(odoba) .. " / " .. Read.Alert(odoba)
    end
    local function Tip(piece)
        odoba.enterFrame(piece)
        local words = {}
        for i, line in ipairs(odoba.tooltip.lines) do words[i] = line.text end
        odoba.leaveFrame(piece)
        return table.concat(words, " | ")
    end
    -- Time goes by for the card too.
    local function Pass(seconds)
        local card = odoba.ns.Alerts.Parts().frame
        for _ = 1, seconds * 10 do
            net.pass(0.1)
            if card and card:IsVisible() then card.scripts.OnUpdate(card, 0.1) end
        end
    end
    local function All(version)
        for _, w in ipairs(others) do w.ns.VERSION = version end
    end
    local before = #odoba.said
    odoba.ns.Page("summary")
    same(Hear("Zulgar", mine) .. Hear("Zulgar") .. Hear("Zulgar", "0.10.0") .. Hear("Zulgar", "0.9.9"), ("none / none"):rep(4),
        "his own version, none told, an earlier one: nothing")
    same(Hear("Zulgar", V(".99.0")), "none / none", "a later one that a single one has: not yet")
    local CARD = " is out | KinetixPVPForever | You have " .. mine .. " | [Get it]"
    same(Hear("Grimtusk", V(".98.7")), V(".98.7 is out") .. " / Version " .. V(".98.7") .. CARD, "two have that one, or a later one still")
    same(Tip(odoba.ns.Tabs.Parts().newer), "Version " .. V(".98.7") .. " is out | You have " .. mine .. " | Click: where to get it",
        "what the plate says")
    for _, key in ipairs({ "history", "ranks", "career", "challenges", "people", "groups", "gear", "macros", "settings", "summary" }) do
        odoba.ns.Page(key)
        local at = Places(odoba)
        same(Read.Newer(odoba) .. table.concat(at.wrong, "; ") .. table.concat(at.cut, "; "), V(".98.7 is out"), "on the page " .. key)
    end
    -- Where to get it: the address, ready to be copied.
    odoba.click(odoba.ns.Tabs.Parts().newer)
    local ask = odoba.ns.Dialog.Parts()
    same(ask.room:IsVisible(), true, "a click: a small window")
    same(ask.copied.field:GetText(), "https://www.curseforge.com/wow/addons/kinetixpvpforever", "with the address")
    local at = Places(odoba)
    same(table.concat(at.wrong, "; ") .. table.concat(at.cut, "; "), "", "nothing out of place in it")
    odoba.click(ask.no)
    same(ask.room:IsVisible(), false, "and shut again")
    Pass(70)
    same(Hear("Grimtusk", V(".98.7")), V(".98.7 is out") .. " / none", "its card once")
    same(Hear("Grimtusk", V(".99.0")), V(".99.0 is out") .. " / Version " .. V(".99.0") .. CARD, "the next one: its own card")
    odoba.ns.Close()
    odoba.click(odoba.ns.Alerts.Parts().frame.chip)
    same(tostring(odoba.ns.IsOpen()) .. " " .. ask.copied.field:GetText(), "true https://www.curseforge.com/wow/addons/kinetixpvpforever",
        "the card's button: the window, with the address")
    odoba.click(ask.no)
    Pass(70)
    Hear("Zulgar", V(".0.0", 2))
    same(Hear("Grimtusk", V(".0.0", 2)):match("^[^/]+"), "none ", "two with one that can not be yet: made up, it does not count")
    Hear("Zulgar", V(".99.0"))
    Hear("Grimtusk", V(".99.0"))
    net.pass(100)
    same(#odoba.said - before, 0, "nothing in the chat in the session it came out")

    -- From the next login on: known at once, one line in the chat, no card any more.
    All(V(".99.0"))
    odoba = net.again(odoba, 100)
    net.login(odoba)
    before = #odoba.said
    Pass(25)
    odoba.ns.Page("summary")
    same(Read.Newer(odoba) .. " / " .. Read.Alert(odoba) .. " / " .. #odoba.said - before, V(".99.0 is out / none / 0"), "the next login")
    net.pass(10)
    same(tostring(odoba.said[before + 1]), "KinetixPVPForever: version " .. V(".99.0") .. " is out, you have " .. mine
        .. ". Type /kpp to get it.", "a line in the chat, after a while")
    odoba.fire("PLAYER_ENTERING_WORLD", false, false)
    net.pass(100)
    same(#odoba.said - before, 1, "once")
    -- Once he has it himself: nothing any more.
    odoba = net.again(odoba, 100)
    odoba.ns.VERSION = V(".99.0")
    net.login(odoba)
    before = #odoba.said
    net.pass(100)
    odoba.ns.Page("summary")
    same(Read.Newer(odoba) .. " / " .. Read.Alert(odoba) .. " / " .. #odoba.said - before, "none / none / 0", "he has got it")

    -- One alone who has had it for a week.
    All(mine)
    for _, its in pairs(People(odoba)) do its.version, its.since = mine, nil end
    odoba = net.again(odoba, 100)
    net.login(odoba)
    Pass(20)
    odoba.ns.Page("summary")
    same(Hear("Mortis", V(".97.0")), "none / none", "one alone")
    People(odoba)["Mortis Madeup"].since = People(odoba)["Mortis Madeup"].since - 6 * 86400
    same(Hear("Mortis", V(".97.0")), "none / none", "for six days")
    People(odoba)["Mortis Madeup"].since = People(odoba)["Mortis Madeup"].since - 86400
    same(Hear("Mortis", V(".97.0")), V(".97.0 is out") .. " / Version " .. V(".97.0") .. CARD, "for a week")
    same(#odoba.blocked + #odoba.errors, 0, "nothing forbidden, nothing red")

    -- A class's color as it is written in: the game's own, lighter where that is too dark to be read, as the shaman's blue is.
    local dark = {}
    for class, its in pairs(odoba.env.RAID_CLASS_COLORS) do
        local tone = odoba.ns.Share.Tone({ class = class })
        local light = 0.3 * tone[1] + 0.59 * tone[2] + 0.11 * tone[3]
        check(light > 0.51, class .. " can be read: " .. light)
        if math.abs(tone[1] - its.r) + math.abs(tone[2] - its.g) + math.abs(tone[3] - its.b) > 0.001 then
            dark[#dark + 1] = class
            check(tone[3] > tone[2] and tone[2] > tone[1], class .. " blue as before")
        end
    end
    same(table.concat(dark, " "), "SHAMAN", "only the one that is too dark is made lighter")
end

------------------------------------------------------------------ the guild not known yet, and the most kept

do
    local net = Network()
    local odoba = net.add("Odoba", { total = 11210, rosterLate = true })
    local grim = net.add("Grimtusk", { total = 14100, class = "ROGUE" })
    net.login(grim)
    net.pass(12)
    net.login(odoba)
    net.pass(9)
    same(People(odoba)["Grimtusk Madeup"], nil, "an answer by whisper before the game told the guild's members: it waits")
    net.pass(5)
    same(People(odoba)["Grimtusk Madeup"] and People(odoba)["Grimtusk Madeup"].rank, 9, "and is taken once it has")
    same(#odoba.ns.Share.List(), 2, "and shown")
    -- One heard from the guild who has left it since: off the page.
    table.remove(odoba.game.members, 2)
    odoba.fire("GUILD_ROSTER_UPDATE")
    same(#odoba.ns.Share.List(), 0, "left the guild: off the page, and nobody to list beside himself")
    -- Of more than a thousand heard the latest thousand are kept, and whoever is online however long ago he was heard.
    local members = odoba.game.members
    for i = 1, 1005 do members[#members + 1] = { name = "Someone" .. i .. " Madeup", online = i == 3, class = "ROGUE", level = 60 } end
    odoba.fire("GUILD_ROSTER_UPDATE", false)
    for i = 1, 1005 do
        odoba.fire("CHAT_MSG_ADDON", "KinetixPVP", "C1;2;WARRIOR;1;800;1;", "GUILD", "Someone" .. i .. " Madeup")
        odoba.server = odoba.server + 1
    end
    same(Count(People(odoba)), 1000, "no more than a thousand kept")
    local gone = {}
    for i = 1, 1005 do
        if not People(odoba)["Someone" .. i .. " Madeup"] then gone[#gone + 1] = i end
    end
    same(table.concat(gone, " "), "1 2 4 5 6", "those heard of longest ago go, but for the one who is online")
end

------------------------------------------------------------------ a busy guild, newcomers, and the week

-- However much is heard of others, what has changed is told within two minutes; what has stood is told as before.
do
    local net, odoba, grim = Guild()
    net.login(odoba)
    net.login(grim)
    net.pass(20)
    net.pass(130)                        -- what the login changed has been told
    local before = #odoba.sent
    odoba.game.total = odoba.game.total + 100
    odoba.ns.Changed()
    local at
    for second = 1, 300 do
        -- Something of his own changes every ten seconds, and something is heard every second.
        if second % 10 == 0 then odoba.ns.Changed() end
        grim.ns.Share.ToAll(grim.ns.Share.Card("C"))
        net.pass(1)
        if not at and #odoba.sent > before then at = second end
    end
    check(at and at >= 119 and at <= 122, "told two minutes after the first change at the latest: " .. tostring(at))
    before = #odoba.sent
    odoba.game.total = odoba.game.total + 100
    odoba.ns.Changed()
    at = nil
    for second = 1, 100 do
        grim.ns.Share.ToAll(grim.ns.Share.Card("C"))
        net.pass(1)
        if not at and #odoba.sent > before then at = second end
    end
    check(at and at >= 44 and at <= 47, "what others tell makes it wait no longer: " .. tostring(at))
end

-- Gone from the world while a message waits for him: it is not sent, as the game would say in the chat that he is not there.
do
    local net, odoba, grim, zul = Guild()
    net.login(odoba)
    net.pass(20)
    odoba.game.throttle = 1
    net.login(grim)
    net.login(zul)
    net.pass(9)                          -- both have asked; his answers wait
    net.logout(grim)
    net.pass(20)
    same(net.offline, 0, "no whisper to one who has left")
    same(People(zul)["Odoba Madeup"] ~= nil, true, "the other one is answered")
end
-- The same of a friend who is not in the guild.
do
    local net = Network()
    local odoba = net.add("Odoba", { total = 11210, class = "WARRIOR" }, false)
    local pals = {}
    for i, name in ipairs({ "Thrallin", "Gorm", "Kazgar" }) do
        pals[i] = net.add(name, { total = 6800, class = "HUNTER", race = "Orc", raceID = 2 }, false)
        net.friends(odoba, pals[i])
    end
    net.login(odoba)
    net.pass(20)
    odoba.game.throttle = 1
    for _, pal in ipairs(pals) do net.login(pal) end
    net.pass(11)                         -- all have said what they had to say; his answers wait
    net.logout(pals[1])
    net.logout(pals[2])
    net.pass(20)
    same(net.offline, 0, "no whisper to friends who have left")
    same(People(pals[3])["Odoba Madeup"] ~= nil, true, "the third is answered")
end

-- One who comes into the guild while he plays: he greets the whole of it, and is known there; they answer.
do
    local net, odoba, grim = Guild()
    local new = net.add("Brugg", { total = 5000, class = "HUNTER", race = "Tauren", raceID = 6, kills = 5 }, false)
    net.login(odoba)
    net.login(grim)
    net.login(new)
    net.pass(20)
    same(#new.sent, 0, "in no guild, with no friends: nothing sent")
    net.enlist(new)
    net.pass(20)
    same(net.said(new, 1), "GUILD H, GUILD A", "in the guild now: his hello, asking for theirs")
    same(People(odoba)["Brugg Madeup"] and People(odoba)["Brugg Madeup"].kills, 5, "known to the others at once")
    same(People(new)["Odoba Madeup"] ~= nil and People(new)["Grimtusk Madeup"] ~= nil, true, "and they to him")
    local names = {}
    for i, one in ipairs(odoba.ns.Share.List()) do names[i] = one.name end
    same(table.concat(names, " "), "Grimtusk Odoba Brugg", "on the page, though the guild's list was older")
    net.pass(60)
    local before = #new.sent
    new.fire("PLAYER_GUILD_UPDATE", "player")
    new.fire("GUILD_ROSTER_UPDATE", false)
    net.pass(20)
    same(#new.sent, before, "greeted once")
end

-- A friend he makes while he plays is greeted, and answers; one who is in the guild already has all of it from there.
do
    local net, odoba, grim = Guild()
    local pal = net.add("Thrallin", { total = 6800, class = "HUNTER", race = "Orc", raceID = 2 }, false)
    local far = net.add("Kazgar", { total = 13000, class = "WARLOCK", race = "Orc", raceID = 2, surname = "Elsewhere" }, false)
    for _, w in ipairs({ odoba, grim, pal, far }) do net.login(w) end
    net.pass(20)
    local before = #odoba.sent
    net.friends(odoba, grim)
    odoba.fire("FRIENDLIST_UPDATE")
    net.pass(20)
    same(#odoba.sent, before, "a guild member made a friend: nothing more to say")
    net.friends(odoba, pal)
    odoba.fire("FRIENDLIST_UPDATE")
    net.pass(5)
    same(net.said(odoba, before + 1), "WHISPER Thrallin Madeup H, WHISPER Thrallin Madeup A", "a new friend: greeted")
    same(People(odoba)["Thrallin Madeup"] ~= nil and People(pal)["Odoba Madeup"] ~= nil, true, "each knows the other")
    before = #odoba.sent
    net.bnet(odoba, far)
    odoba.fire("BN_FRIEND_LIST_SIZE_CHANGED", 1)
    net.pass(5)
    check(net.said(odoba, before + 1):find("^BN %d+ H, BN %d+ A$") ~= nil, "a new Battle.net friend too: " .. net.said(odoba, before + 1))
    same(People(odoba)["Kazgar Elsewhere"] ~= nil and People(far)["Odoba Madeup"] ~= nil, true, "and is known")
    before = #odoba.sent
    for _, event in ipairs({ "FRIENDLIST_UPDATE", "BN_FRIEND_LIST_SIZE_CHANGED", "GUILD_ROSTER_UPDATE" }) do odoba.fire(event) end
    net.pass(20)
    same(#odoba.sent, before, "each greeted once")
    -- A friend in the guild is told by the guild alone: one message for him, not two.
    odoba.ns.Share.Hello(false)
    net.pass(20)
    local words = net.said(odoba, before + 1)
    same(words:find("Grimtusk", 1, true), nil, "a friend who is in the guild is told by it alone: " .. words)
    -- What two friends tell each other: off for him, he greets nobody.
    Turn(odoba, "share", false)
    net.pass(20)
    before = #odoba.sent
    local other = net.add("Gorm", { total = 4000, class = "WARRIOR" }, false)
    net.login(other)
    net.friends(odoba, other)
    odoba.fire("FRIENDLIST_UPDATE")
    net.pass(20)
    same((net.said(odoba, before + 1) .. ","):find(" [HA],"), nil, "sharing off: a new friend is not greeted")
end

-- What is about a queue goes out before the cards that wait: it is of use only now.
do
    local net, odoba, grim, zul, mortis = Guild()
    net.login(odoba)
    net.pass(20)
    odoba.game.throttle = 1
    for _, w in ipairs({ grim, zul, mortis }) do w.online = true end
    local before = #odoba.sent
    for _, w in ipairs({ grim, zul, mortis }) do
        odoba.fire("CHAT_MSG_ADDON", "KinetixPVP", w.ns.Share.Card("H"), "GUILD", w.full)
    end
    odoba.queue("Warsong Gulch")
    net.pass(30)
    same(net.said(odoba, before + 1), "GUILD Q, WHISPER Grimtusk Madeup C, WHISPER Zulgar Madeup C, WHISPER Mortis Madeup C, "
        .. "WHISPER Grimtusk Madeup T, WHISPER Grimtusk Madeup R, WHISPER Zulgar Madeup T, WHISPER Zulgar Madeup R, "
        .. "WHISPER Mortis Madeup T, WHISPER Mortis Madeup R",
        "his queue first, then the answers in their order, how far he is with the challenges last")
end

-- The Rank Points of the week: from the reset on, by his own log; one who told it before the reset has none yet.
do
    local net, odoba, grim = Guild()
    net.login(odoba)
    net.login(grim)
    net.pass(20)
    local Game, Share, Totals = odoba.ns.Game, odoba.ns.Share, odoba.ns.Totals
    local from = Game.Week()
    for _, its in ipairs({ { -200000, 500 }, { -3600, 40, 60 }, { -3600, 88 }, { 60, 88 }, { 4000, 35 }, { 9000 } }) do
        table.insert(Char(odoba).log, { key = "bg:489", at = from + its[1], till = its[3] and from + its[3], points = its[2], day = 1 })
    end
    same(Totals.Week(), 40 + 88 + 35, "what came since the reset, a game that ended after it among it")
    same(Share.Card("C"):match(";(%d+);2$"), "163", "told near the end of his card")
    odoba.ns.Share.Hello(false)
    net.pass(5)
    local its = People(grim)["Odoba Madeup"]
    same(its.week .. " " .. grim.ns.Share.Week(its), "163 163", "heard")
    same(tostring(grim.ns.Share.Week({ rank = 3 })) .. " " .. grim.ns.Share.Week({ week = 5 }), "nil 5", "one who tells nothing of it; himself")
    its.heard = grim.ns.Game.Week() - 1
    same(grim.ns.Share.Week(its), 0, "told before the reset: none since")
end

-- What each character had chosen before 0.12.0 is the account's: off for one, off for all. Once: what is chosen later stays.
do
    local first = World(addonDir, { saved = { share = false, card = false, alerts = false, angle = 77 }, shared = { newer = "9.0.0" } }).load()
    local db, char = first.env.KinetixPVPForeverDB, first.env.KinetixPVPForeverChar
    local quiet = {}
    for _, key in ipairs(first.ns.Game.FIELDS) do quiet[#quiet + 1] = tostring(db.quiet[key]) end
    local KEYS = { "share:guild", "share:friends", "card:bg", "card:run", "rise", "post:rank", "news:rank" }
    local function On(w)
        local list = {}
        for _, key in ipairs(KEYS) do list[#list + 1] = w.ns.Switches.On(key) and key or nil end
        return table.concat(list, " ")
    end
    same(On(first) .. " " .. db.angle .. " " .. table.concat(quiet, " ") .. " " .. tostring(db.newer),
        "post:rank news:rank 77 true true true true nil", "the account's now")
    same(tostring(char.share) .. tostring(char.alerts) .. char.angle, "falsefalse77", "and kept with him, for a version before this one")
    same(first.ns.db, db, "in use")
    Turn(first, "share", true)
    Turn(first, "card", true)
    db.quiet = {}
    local next = first.again(nil, 100)
    same(On(next) .. " " .. tostring(next.env.KinetixPVPForeverDB.quiet["bg:489"]), table.concat(KEYS, " ") .. " nil", "turned on again: it stays so")
    local other = World(addonDir, { saved = { angle = 10 }, shared = { angle = 77, share = false } }).load()
    same(On(other) .. " " .. other.env.KinetixPVPForeverDB.angle, "card:bg card:run rise post:rank news:rank 77",
        "another character, who had chosen nothing: as the account has it")
end
-- Back to the version before, and here again: what was turned off here is off there, and what is turned off there here.
local Older, There = dofile("tests/older.lua")
local function Now(w)
    local all, its, switches = w.env.KinetixPVPForeverDB, Char(w), w.ns.Switches
    -- Whether he shares, and has the card after a game: "nil" on, "false" off, as the older ones keep it.
    local function Is(name, key)
        if not switches then return tostring(all[name]) end
        return switches.On(key) and "nil" or "false"
    end
    return Is("share", "share:guild") .. " " .. Is("card", "card:bg") .. " " .. tostring(all.quiet["bg:489"]) .. " "
        .. tostring(all.quiet["bg:30"]) .. " / "
        .. tostring(its.share) .. " " .. tostring(its.card) .. " " .. tostring(its.alerts) .. " " .. tostring(its.angle)
end
if Older("0.11.0") then
    local w = World(addonDir, {}).load()
    Turn(w, "share", false)
    Turn(w, "card", false)
    w.env.KinetixPVPForeverDB.angle = 33
    for _, key in ipairs(w.ns.Game.FIELDS) do w.env.KinetixPVPForeverDB.quiet[key] = true end
    local before = w.again(nil, 100, Older("0.11.0"))
    same(Now(before) .. " " .. tostring(before.ns.Share.On()), "false false true true / false false false 33 false",
        "off here: off in the version before")
    Char(before).share, Char(before).card, Char(before).alerts = nil, nil, nil
    same(Now(before.again(nil, 100, addonDir)), "false false true true / nil nil nil 33", "turned on there for one: the account's stays as it is")
    w = World(addonDir, {}).load()
    w.env.KinetixPVPForeverDB.quiet["bg:30"] = true
    before = w.again(nil, 100, Older("0.11.0"))
    same(Now(before) .. " " .. tostring(before.ns.Share.On()), "nil nil nil true / nil nil nil nil true",
        "one battleground's alerts off: there it has them")
    Char(before).share = false
    w = before.again(nil, 100, addonDir)
    same(Now(w), "false nil nil true / false nil nil nil", "turned off there: off here, though he had been here before")
    Turn(w, "share", true)
    same(Now(w.again(nil, 100)), "nil nil nil true / nil nil nil nil", "and turned on again here it stays on")
end
-- Off as he leaves, and turned on with another of the account's characters since: on for him too.
do
    local w = World(addonDir, {}).load()
    Turn(w, "share", false)
    Turn(w, "card", false)
    for _, key in ipairs(w.ns.Game.FIELDS) do w.env.KinetixPVPForeverDB.quiet[key] = true end
    local his, all = w.logout(true)
    -- (With an older version or this one: the fields both know.)
    all.share, all.card, all.quiet = nil, nil, {}
    same(Now(World(addonDir, { saved = his, shared = all }).load()), "nil nil nil nil / false false false nil",
        "off with him, on with the other one since: on")
end

-- Earlier versions still read what this one tells, and this one them.
for _, version in ipairs(There({ "0.10.0", "0.11.0", "0.17.2" })) do
    local net = Network()
    local odoba = net.add("Odoba", { total = 11210, kills = 812, class = "WARRIOR", raceID = 2, worn = { [1] = EPIC[1], [17] = BLUE[1] },
        suffixes = { [17] = -36 } })
    local old = net.add("Zulgar", { total = 1500, kills = 37, class = "SHAMAN", raceID = 8, worn = { [1] = BLUE[2] } }, nil, Older(version))
    net.login(odoba)
    net.login(old)
    net.pass(20)
    local its, his = People(old)["Odoba Madeup"], People(odoba)["Zulgar Madeup"]
    same(its and its.rank .. " " .. its.points .. " " .. its.kills .. " " .. its.items[1] .. " " .. its.items[17] .. " " .. its.suffix[17],
        "8 11210 812 " .. EPIC[1] .. " " .. BLUE[1] .. " -36", version .. " reads all of it")
    same(his and his.rank .. " " .. his.points .. " " .. his.items[1] .. " " .. tostring(odoba.ns.Share.Week(his)) .. " " .. tostring(his.sex),
        "1 1500 " .. BLUE[2] .. (version == "0.17.2" and " 0" or " nil") .. " nil", version .. " is read, though it tells nothing of the sex, "
        .. "and one before 0.12.0 nothing of the week")
    same(#odoba.errors + #old.errors, 0, "nothing red")
end

------------------------------------------------------------------ the page

local function Tip(w, piece)
    w.enterFrame(piece)
    local words = {}
    for i, line in ipairs(w.tooltip.shown and w.tooltip.lines or {}) do words[i] = line.text .. (line.right and ": " .. line.right or "") end
    w.leaveFrame(piece)
    return table.concat(words, " | ")
end
-- Every piece in its place, no word cut short but those said.
local function Stands(w, what, cut)
    local at = Places(w)
    same(table.concat(at.wrong, "; ") .. table.concat(at.cut, "; "), cut or "", "nothing out of place or cut: " .. what)
end
-- The row of one in view, by his whole name; nil where there is none.
local function RowOf(w, name)
    for _, row in ipairs(w.ns.GuildPage.Parts().rows) do
        if row:IsVisible() and row.one.name == name then return row end
    end
end
-- Whose turn on the stage it is, by his whole name.
local function Picked(w) return w.ns.GuildPage.Parts().shown.name end
-- He is clicked, and all has come to rest.
local function Pick(w, name)
    check(w.click(RowOf(w, name)), "a click on " .. name)
    w.watch(1)
end
-- Who stands on the stage: "himself", in all that is his; another as the player's own body or that of a race by its number,
-- in what was put on him: "a body in 272453, 647 MAINHANDSLOT", "race 8 in nothing"; one of the game's own characters for
-- him, "a stand-in"; or the emblem in his place, "Shaman".
local function Body(w)
    local parts = w.ns.GuildPage.Parts()
    local scene, grip, he = w.ns.Figure.Scene()
    local words, crest = "nobody", parts.crest:IsVisible()
    if scene and scene:IsVisible() then
        local model = he.model
        words = model.dressed and not model.race and "himself"
            or model.extra and "a stand-in" .. (he.wears[1] and " in something" or "")
            or (model.race and "race " .. model.race or "a body") .. (model.dressed and " in the player's own gear and" or "") .. " in "
                .. (he.wears[1] and table.concat(he.wears, ", ") or "nothing")
        if scene.alpha ~= 1 then words = words .. ", not yet in view" end
    end
    if scene and scene:IsVisible() ~= grip:IsVisible() then words = words .. ", the mouse finds him elsewhere" end
    if crest then
        local class = tostring(Read.Art(parts.crest)):match("^ClassTrial%-(%a+)%-Ring$") or "no class"
        words = words == "nobody" and class or words .. " and an emblem"
    end
    return words
end

local shape = dofile("tests/shape.lua")()

do
    local net, odoba, grim, zul, mortis = Guild()
    -- The empty page first: nobody has shared. He himself stands there, as he is, with his own rank.
    net.login(odoba)
    net.pass(12)
    odoba.env.KinetixPVPForeverChar.tab = "people"
    odoba.ns.Toggle()
    odoba.watch(1)
    local parts = odoba.ns.GuildPage.Parts()
    local HOW = " | Your guild, communities and friends who run KinetixPVPForever | show up here once you've both been online."
    same(Read.People(odoba), "No one here yet" .. HOW, "nobody yet: said so, and how they come; no heads over nothing")
    local mine = "Legionnaire Odoba | 1,010 / 1,950 | 940 to Centurion | 812 kills | 1 of 8 epic set | Icon-8"
    same(Read.PeopleStage(odoba) .. " / " .. Body(odoba), mine .. " / himself", "he himself on the stage, with his rank")
    local GEAR = "head 272498, neck -, shoulders 272453, cloak -, chest 272454, wrist -, main -, off -, ranged -, hands -, "
        .. "waist -, legs -, feet -, ring -, ring -, trinket -, trinket -"
    same(Read.Doll(odoba, "GuildPage"), GEAR, "and what he wears around him")
    Stands(odoba, "the empty page")
    shape.Add("nobody has shared yet", odoba)
    local mark
    for _, its in ipairs(odoba.ns.Tabs.Parts().words) do
        if its.key == "people" then mark = its end
    end
    same(mark and mark:IsVisible(), true, "its word in the menu")
    same(mark and Tip(odoba, mark), "Your guild, communities and friends: their ranks, kills and gear.",
        "what it is")

    -- The others come. The first of the list is on the stage, before one is picked.
    net.login(grim)
    net.login(zul)
    net.login(mortis)
    net.pass(12)
    net.logout(mortis)
    net.pass(1)
    odoba.watch(1)
    local HEADS = "[To next rank], Kills, Epic\n"
    local function Lines(grims, his, zuls, morts)
        return HEADS .. "9 Grimtusk: 150, 2,210, 1 | Online" .. (grims or "") .. "\n8 Odoba: 940, 812, 1 | You" .. (his or "")
            .. "\n1 Zulgar: 150, 37, - | Online" .. (zuls or "") .. "\nMortis: 750, -, - | 1 min ago" .. (morts or "")
    end
    same(Read.People(odoba), Lines("*"), "drawn anew as they come, the highest rank first: what remains to the next rank, the "
        .. "kills, the pieces of an epic set, and whether he is there; the first of them picked")
    local tones = {}
    for i, name in ipairs({ "Grimtusk Madeup", "Odoba Madeup", "Zulgar Madeup", "Mortis Madeup" }) do
        tones[i] = Read.Tone(RowOf(odoba, name).state)
    end
    same(table.concat(tones, " "), "73e073 ffd27d 73e073 b0a8bd", "green for those online, gold for him, cold for one gone")
    local tone = RowOf(odoba, "Grimtusk Madeup").name.color
    same(("%.2f %.2f %.2f"):format(tone[1], tone[2], tone[3]), "1.00 0.96 0.41", "a name in its class's color")
    local GRIM = "Grimtusk | Orc Rogue | Guild | Rank: 9 Centurion | Rank Points: 14,100 | Rare set: 6 of 8 | Epic set: 1 of 8"
    same(Tip(odoba, RowOf(odoba, "Grimtusk Madeup")), GRIM .. " | Right-click: whisper or invite",
        "a row's tooltip: where he is from under his race and class, and what the "
        .. "row has no room for")
    same((Tip(odoba, RowOf(odoba, "Mortis Madeup")):gsub("%d+:%d%d [AP]M", "then")), "Mortis | Undead Mage | Guild | Rank Points: 0 | "
        .. "Last seen: Today, then", "one gone: when last seen")
    same(Tip(odoba, RowOf(odoba, "Odoba Madeup")), "Odoba | Orc Warrior | Rank: 8 Legionnaire | Rank Points: 11,210 | Rare set: 3 of 8 | "
        .. "Epic set: 1 of 8", "his own")
    Stands(odoba, "the list")
    odoba.enterFrame(RowOf(odoba, "Zulgar Madeup"))
    shape.Add("the list, the mouse on one", odoba)
    odoba.leaveFrame(RowOf(odoba, "Zulgar Madeup"))

    -- The one on the stage: his rank with its bar, his kills, how much of a set; what he wears around him, on one of his race.
    local block = parts.block
    same(Read.PeopleStage(odoba), "Centurion Grimtusk | 1,950 / 2,100 | 150 to Champion | 2,210 kills | 1 of 8 epic set "
        .. "| Icon-9 | [Invite] / Whisper",
        "his rank, how far he is into it, what remains, his kills and his set")
    same(Read.Round(block.bar.fill.width / 314 * 2100), 1950, "the bar filled as far")
    same(Read.Tone(block.name) .. " " .. Read.Tone(block.facts[2].note), "fff569 c07bff", "his name in his class's color, the epic set in its own")
    for i, over in ipairs(block.overs) do same(Tip(odoba, over), GRIM, "the same under the pointer as on his row: " .. i) end
    same(Tip(odoba, block.facts[1].over) .. " / " .. Tip(odoba, block.facts[2].over), "Kills | All they ever had, by the game's own count. / "
        .. "Epic set | How much of an epic PVP set they wear.", "and what his kills and his set are")
    same(Read.Doll(odoba, "GuildPage"), "head 272453, neck -, shoulders 272454, cloak -, chest 272455, wrist -, main -, off -, ranged -, "
        .. "hands 272456, waist -, legs 272457, feet 272499, ring -, ring -, trinket -, trinket -", "every place, with what he wears there")
    same(Body(odoba), "a body in 272453, 272454, 272455, 272457, 272499, 272456", "one of his race in that, and nothing of the player's")
    local squares = parts.doll.squares
    same((Tip(odoba, squares[8]):gsub(" | .*", "")), odoba.env.C_Item.GetItemNameByID(EPIC[2]), "a piece's own tooltip")
    same(odoba.tooltip.link, ("item:%d::::::0"):format(EPIC[2]), "from its link")
    same(Tip(odoba, squares[2]) .. ", " .. Tip(odoba, squares[12]), "Neck, Ring", "an empty place: its name")
    same(Read.Tone(squares[8].rim) .. " " .. Read.Tone(squares[1].rim), "c07bff 4a9dff", "rims in the colors of the pieces")
    odoba.click(squares[8])
    same(Read.People(odoba) .. odoba.ns.Tabs.Picked(), Lines("*") .. "people", "a click on one of them does nothing")

    -- What each gained this week, where he told it since the week began, is under the pointer.
    local people = Char(odoba).people
    people["Grimtusk Madeup"].week, people["Mortis Madeup"].week = 880, 300
    people["Mortis Madeup"].heard = odoba.ns.Game.Week() - 1
    odoba.ns.Redraw()
    same(Tip(odoba, RowOf(odoba, "Grimtusk Madeup")):match("14,100 | (.-) | Rare"), "This week: +880", "the week's points")
    same(Tip(odoba, RowOf(odoba, "Mortis Madeup")):find("This week", 1, true), nil, "none of one who told them before the reset")
    people["Grimtusk Madeup"].week, people["Mortis Madeup"].week = nil, nil

    -- A click on a column's word sorts by it, the most first; whoever is on the stage stays there.
    -- The one column lit, with the arrow beside its word.
    local function Lit()
        local words = {}
        for _, key in ipairs({ "rank", "kills", "epic" }) do
            local head = parts.heads[key]
            local lit = Read.Tone(head.text) == Read.Tone({ color = odoba.ns.Look.BRIGHT })
            words[#words + 1] = head.text:GetText() .. (head.arrow:IsVisible() and " v" or "") .. (lit and " lit" or "")
        end
        return table.concat(words, " | ")
    end
    local function Order()
        local names = {}
        for name in Read.People(odoba):gmatch("\n%d* ?(%a+) Madeup:[^\n]*") do names[#names + 1] = name end
        return table.concat(names, ", ") .. " / " .. Picked(odoba)
    end
    same(Lit(), "To next rank v lit | Kills | Epic", "by the rank to begin with")
    same(Tip(odoba, parts.heads.rank), "To next rank | Rank Points still to come. Sorted by it, the highest rank is first.",
        "sorted by it already: nothing to click")
    same(Tip(odoba, parts.heads.kills) .. " / " .. Tip(odoba, parts.heads.epic), "Kills | All they ever had, by the game's own count. | "
        .. "Click: sort by it / Epic set | How much of an epic PVP set they wear. | Click: sort by it", "what the others are")
    people["Zulgar Madeup"].kills = 900
    people["Mortis Madeup"].items = { [1] = EPIC[1], [8] = EPIC[2] }
    odoba.ns.Redraw()
    Pick(odoba, "Zulgar Madeup")
    for _, case in ipairs({
        { "kills", "Grimtusk, Zulgar, Odoba, Mortis / Zulgar", "To next rank | Kills v lit | Epic" },
        { "epic", "Mortis, Grimtusk, Odoba, Zulgar / Zulgar", "To next rank | Kills | Epic v lit" },
        { "rank", "Grimtusk, Odoba, Zulgar, Mortis / Zulgar", "To next rank v lit | Kills | Epic" },
        { "epic", "Mortis, Grimtusk, Odoba, Zulgar / Zulgar", "To next rank | Kills | Epic v lit" },
    }) do
        local many = #odoba.sounds
        odoba.click(parts.heads[case[1]])
        same(Order() .. " / " .. Lit(), case[2] .. " / " .. case[3], "sorted by " .. case[1])
        same(#odoba.sounds - many, 1, "with a sound")
        odoba.click(parts.heads[case[1]])
        same(Order() .. " " .. #odoba.sounds - many, case[2] .. " 1", "once more: nothing")
        Stands(odoba, "sorted by " .. case[1])
    end
    odoba.click(odoba.ns.Tabs.Parts().words[1])
    odoba.click(mark)
    odoba.watch(1)
    same(Lit(), "To next rank | Kills | Epic v lit", "it stays as he has it")
    shape.Add("sorted by the epic set", odoba)
    -- Who wears as much of the epic set stands by the rare one, then by the rank.
    people["Mortis Madeup"].items[3], people["Zulgar Madeup"].items = BLUE[1], { [1] = EPIC[1], [8] = EPIC[2] }
    odoba.ns.Redraw()
    same(Order():match("^[^/]+"), "Mortis, Zulgar, Grimtusk, Odoba ", "two of the epic set each: by the rare one, not by the rank")
    people["Mortis Madeup"].items = { [1] = EPIC[1] }
    people["Zulgar Madeup"].items = { [1] = EPIC[1] }
    odoba.ns.Redraw()
    same(Order():match("^[^/]+"), "Grimtusk, Odoba, Zulgar, Mortis ", "one each: by the rare one, and there by the rank")
    people["Mortis Madeup"].items, people["Zulgar Madeup"].items, people["Zulgar Madeup"].kills = {}, {}, 37
    odoba.click(parts.heads.rank)
    same(Order():match("^[^/]+"), "Grimtusk, Odoba, Zulgar, Mortis ", "by the rank again")
    -- Nothing stands over a column in which nobody has anything; with something in it its head is there. Sorted by it and
    -- empty again, the list goes by the rank.
    same(parts.heads.legend:IsVisible(), false, "nobody has a Legendary one: no head over nothing")
    local feats = people["Zulgar Madeup"].feats
    people["Zulgar Madeup"].feats = { run = 30 }
    odoba.ns.Redraw()
    same(parts.heads.legend:IsVisible(), true, "one has: the head is there")
    odoba.click(parts.heads.legend)
    same(Order():match("^[^/]+"), "Zulgar, Grimtusk, Odoba, Mortis ", "sorted by it")
    people["Zulgar Madeup"].feats = feats
    odoba.ns.Redraw()
    same(Order():match("^[^/]+") .. "/ " .. Lit() .. " / " .. tostring(parts.heads.legend:IsVisible()),
        "Grimtusk, Odoba, Zulgar, Mortis / To next rank v lit | Kills | Epic / false", "nobody has any more: by the rank")

    -- A click puts one on the stage, with a sound; himself too. He stays there until the window closes, as the game picked in
    -- the history does.
    for _, case in ipairs({ { "Odoba Madeup", nil, "*" }, { "Zulgar Madeup", nil, nil, "*" }, { "Mortis Madeup", nil, nil, nil, "*" },
        { "Grimtusk Madeup", "*" } }) do
        Pick(odoba, case[1])
        same(odoba.sounds[#odoba.sounds], odoba.env.SOUNDKIT.IG_CHARACTER_INFO_TAB, "with the sound of a page")
        same(Read.People(odoba), Lines(case[2], case[3], case[4], case[5]), "the one clicked lit: " .. case[1])
        same(Picked(odoba), case[1], "and on the stage")
        Stands(odoba, case[1] .. " on the stage")
    end
    Pick(odoba, "Odoba Madeup")
    same(Read.PeopleStage(odoba) .. " / " .. Read.Doll(odoba, "GuildPage") .. " / " .. Body(odoba), mine .. " / " .. GEAR .. " / himself",
        "himself: as with nobody there")
    same(Tip(odoba, squares[3]):gsub(" | .*", "") .. " " .. odoba.tooltip.link, odoba.env.C_Item.GetItemNameByID(BLUE[1]) .. " item:"
        .. BLUE[1] .. "::::::-19", "his own piece, with its suffix")
    odoba.click(odoba.ns.Tabs.Parts().words[1])
    local asked = odoba.rosterAsked
    odoba.click(mark)
    same(Picked(odoba) .. " " .. odoba.rosterAsked - asked, "Odoba 1", "another page and back: he still, the guild asked for")
    odoba.ns.Redraw()
    same(odoba.rosterAsked - asked, 1, "but not each time it is drawn")
    Pick(odoba, "Zulgar Madeup")
    odoba.click(mark)
    same(Picked(odoba), "Zulgar", "the word clicked again: he stays")
    odoba.ns.Toggle()
    odoba.ns.Toggle()
    same(parts.page:IsVisible() or parts.page.caption:IsVisible(), false, "the window closed and opened: on Summary")
    odoba.click(mark)
    same(Picked(odoba), "Grimtusk", "and here the first again")

    -- One gone, of no rank and without a kill: nothing where there is nothing.
    Pick(odoba, "Mortis Madeup")
    same(Read.PeopleStage(odoba), "Mortis | 0 / 750 | 750 to Scout | Icon-Horde",
        "no rank, no kills, nothing of a set; nobody stands there with nothing on")
    same(tostring(block.title:IsVisible()) .. " " .. Read.Doll(odoba, "GuildPage"):gsub("%a+ %-,? ?", ""), "false ", "and nothing worn")
    shape.Add("one gone, with nothing", odoba)
    -- One who told his rank but no points, one who told neither: what is known, the first by his rank above the others.
    odoba.fire("CHAT_MSG_ADDON", "KinetixPVP", "C1;8;HUNTER;10;;1;", "GUILD", "Zulgar Madeup")
    odoba.fire("CHAT_MSG_ADDON", "KinetixPVP", "C1;5;MAGE;;;;", "GUILD", "Mortis Madeup")
    odoba.watch(1)
    same(Read.People(odoba), HEADS .. "10 Zulgar: -, 1, - | Online\n9 Grimtusk: 150, 2,210, 1 | Online\n8 Odoba: 940, 812, 1 | You\n"
        .. "Mortis: -, -, - | 1 min ago*", "a rank without its points: by the rank; of the other nothing but who he is")
    local THERE = " | [Invite] / Whisper"
    for _, case in ipairs({ { "Grimtusk Madeup", "Centurion Grimtusk | 1,950 / 2,100 | 150 to Champion | 2,210 kills | 1 of 8 epic set | Icon-9"
        .. THERE }, { "Zulgar Madeup", "Champion Zulgar | 1 kill | Icon-10" .. THERE }, { "Odoba Madeup", mine },
        { "Mortis Madeup", "Mortis | Icon-Horde" } }) do
        Pick(odoba, case[1])
        same(Read.PeopleStage(odoba), case[2], "one after another: what each has, and nothing of the one before; "
            .. "those online can be invited and written to")
        Stands(odoba, case[1] .. " with what he told")
    end
    -- One of the Alliance: his rank by its name there. One piece of the rare set.
    odoba.fire("CHAT_MSG_ADDON", "KinetixPVP", "C1;1;PALADIN;10;;1;" .. BLUE[1], "GUILD", "Zulgar Madeup")
    odoba.watch(1)
    Pick(odoba, "Zulgar Madeup")
    local rank = odoba.ns.Game.RankName(10, true)
    check(rank ~= odoba.ns.Game.RankName(10, false), "a rank with another name there: " .. rank)
    same(Read.PeopleStage(odoba), rank .. " Zulgar | 1 kill | 1 of 8 rare set | Icon-10" .. THERE,
        "a rank of the Alliance, one piece")
    same(Read.Tone(block.facts[2].note) .. " / " .. Tip(odoba, block.facts[2].over), "4a9dff / Rare set | How much of a rare PVP set they wear.",
        "the rare set in its color, and what it is")
    check(Tip(odoba, RowOf(odoba, "Zulgar Madeup")):find("| Rank: 10 " .. rank .. " |", 1, true) ~= nil, "on his row too")
    -- The one on the stage asks to be forgotten: a row less, and the first stands there; he comes back: a row more.
    odoba.fire("CHAT_MSG_ADDON", "KinetixPVP", "F1", "GUILD", "Zulgar Madeup")
    odoba.watch(1)
    same(Order(), "Grimtusk, Odoba, Mortis / Grimtusk", "forgotten while on the stage: gone from both")
    odoba.fire("CHAT_MSG_ADDON", "KinetixPVP", zul.ns.Share.Card("C"), "GUILD", "Zulgar Madeup")
    odoba.fire("CHAT_MSG_ADDON", "KinetixPVP", mortis.ns.Share.Card("C"), "GUILD", "Mortis Madeup")
    odoba.watch(1)
    same(Order(), "Grimtusk, Odoba, Zulgar, Mortis / Grimtusk", "back again, and nobody pushed off the stage")

    -- One with the highest rank: nothing to go, his bar full without figures. Race and class as they are told now.
    odoba.fire("CHAT_MSG_ADDON", "KinetixPVP", "C1;5;WARLOCK;14;30000;123456;", "GUILD", "Grimtusk Madeup")
    odoba.watch(1)
    same(Read.People(odoba):match("\n([^\n]+)"), "14 Grimtusk: -, 123,456, -, 1! | Online*", "the highest rank: nothing to go, and a Legendary step")
    same(Read.PeopleStage(odoba), "High Warlord Grimtusk | Highest rank | 1 Legendary! | 123,456 kills | Icon-14 | [Invite] "
        .. "/ Whisper", "said so, and in how many challenges he has a Legendary step, in orange")
    local legend = odoba.ns.GuildPage.Parts().block.right.over
    same(Tip(odoba, legend), "Legendary | 14 High Warlord", "under the pointer which that is")
    same(Read.Round(block.bar.fill.width), 314, "the bar full")
    same(Tip(odoba, block.overs[1]):match("^[^|]+| ([^|]+) |"), "Undead Warlock", "race and class changed with what was told")
    Stands(odoba, "the highest rank")
    shape.Add("the highest rank, another one in his place", odoba)
    -- Saved: the next login finds them, as last told, none online yet.
    local next = net.again(odoba, 3600 * 20)
    next.enter(next)
    next.pass(1)
    local list = next.ns.Share.List()
    same(#list, 4, "kept for the next session")
    for _, one in ipairs(list) do
        if one.name == "Zulgar Madeup" then same(one.online, true, "online still, as the game says") end
    end
    net.logout(zul)
    next.env.KinetixPVPForeverChar.tab = "people"
    next.ns.Toggle()
    local his = RowOf(next, "Mortis Madeup")
    check(Tip(next, his):find("Last seen: Yesterday, ", 1, true) ~= nil, "seen yesterday: " .. Tip(next, his))
    same(his.state:GetText(), "Yesterday", "and on his row")
    same(#odoba.errors + #next.errors + #next.blocked, 0, "nothing red, nothing the game forbids")
end

------------------------------------------------------------------ who stands on the stage

-- What the others wear there: what he holds in the hand it is for, what he shoots with only where he holds nothing; nothing
-- that is not seen on anyone. Beside a weapon for both hands there is no place for another.
do
    local net = Network()
    local odoba = net.add("Odoba", { total = 11210, class = "WARRIOR", raceID = 2 })
    local function Add(name, worn, total, more)
        local game = { total = total, class = "WARRIOR", race = "Orc", raceID = 2, worn = worn }
        for key, value in pairs(more or {}) do game[key] = value end
        return net.add(name, game)
    end
    Add("Kazgar", { [16] = 647, [18] = 274643, [2] = 19095, [11] = 17713, [13] = 274444, [15] = 13203 }, 9000)
    Add("Gorm", { [16] = 272604, [17] = 272591, [18] = 274643 }, 8000)
    Add("Skarn", { [18] = 274643 }, 7000)
    for _, w in ipairs(net.worlds) do net.login(w) end
    net.pass(20)
    odoba.ns.Page("people")
    odoba.watch(1)
    for _, case in ipairs({
        { "Kazgar", "a body in 13203, 647 MAINHANDSLOT", "main 647, ranged 274643", "a weapon for both hands" },
        { "Gorm", "a body in 272604 MAINHANDSLOT, 272591 SECONDARYHANDSLOT", "main 272604, off 272591, ranged 274643", "one in each hand" },
        { "Skarn", "a body in 274643", "main -, off -, ranged 274643", "nothing in his hands" },
    }) do
        Pick(odoba, case[1] .. " Madeup")
        same(Body(odoba) .. " / " .. Read.Doll(odoba, "GuildPage"):match("main.-ranged [%d%-]+"), case[2] .. " / " .. case[3], case[4])
        Stands(odoba, case[4])
    end
    same(#odoba.errors, 0, "nothing red")
end

-- One of another race stands there as one of it, once the player himself was seen; before that, and where the game shows
-- the player's own race all the same (none) or refuses (error), one of the game's own characters stands there for him; so
-- it does for one of the other sex, and one of whom no gear is known. Where the game has none of these to show either
-- (nobody), the emblem of his class is there. On the next page the player stands as he is.
for _, races in ipairs({ "shown", "none", "error", "late", "nobody" }) do
    local net = Network()
    local how = " (another race: " .. races .. ")"
    local odoba = net.add("Odoba", { total = 11210, class = "WARRIOR", raceID = 2, worn = { [1] = EPIC[1] },
        figure = { tall = 2.2, loads = 3, races = (races == "none" or races == "error") and races or races == "nobody" and "none" or nil,
            extras = races == "nobody" and "none" or nil, late = races == "late" and 6 or 0 } })
    local function Other(class) return races == "nobody" and class or "a stand-in" end
    if races == "late" then races, how = "shown", " (the model before it told of for a while)" end
    local all = { odoba, net.add("Zulgar", { total = 20000, class = "SHAMAN", race = "Troll", raceID = 8, worn = { [1] = BLUE[1] } }),
        net.add("Mortis", { total = 15000, class = "MAGE", race = "Scourge", raceID = 5, worn = { [5] = BLUE[3] } }),
        net.add("Grimtusk", { total = 9000, class = "ROGUE", race = "Orc", raceID = 2, worn = { [3] = BLUE[2] } }),
        net.add("Velka", { total = 8000, class = "PRIEST", race = "Orc", raceID = 2, sex = 3, worn = { [3] = BLUE[2] } }) }
    local dir = Older("0.17.2")
    if dir then all[#all + 1] = net.add("Skarn", { total = 7000, class = "HUNTER", race = "Orc", raceID = 2 }, nil, dir) end
    for _, w in ipairs(all) do net.login(w) end
    net.pass(20)
    odoba.env.KinetixPVPForeverChar.tab = "people"
    odoba.ns.Toggle()
    odoba.watch(1)
    same(Picked(odoba) .. " " .. Body(odoba), "Zulgar " .. Other("Shaman"), "the first of them a troll, and the player not seen yet" .. how)
    same(Read.Doll(odoba, "GuildPage"):sub(1, 11), "head 272453", "what he wears beside it" .. how)
    Stands(odoba, "an emblem" .. how)
    Pick(odoba, "Odoba Madeup")
    same(Body(odoba), "himself", "the player" .. how)
    Pick(odoba, "Zulgar Madeup")
    same(Body(odoba), races == "shown" and "race 8 in 272453" or Other("Shaman"), "then the troll" .. how)
    Stands(odoba, "a troll" .. how)
    Pick(odoba, "Mortis Madeup")
    same(Body(odoba), races == "shown" and "race 5 in 272455" or Other("Mage"), "one more of another race" .. how)
    Pick(odoba, "Grimtusk Madeup")
    same(Body(odoba), "a body in 272454", "one of his own is there whatever the game does with others" .. how)
    Pick(odoba, "Velka Madeup")
    same(Body(odoba), Other("Priest"), "a woman, where he is a man" .. how)
    if dir then
        Pick(odoba, "Skarn Madeup")
        same(Body(odoba), Other("Hunter"), "one of an older version, of whom no gear is known" .. how)
    end
    for _, from in ipairs({ dir and "Skarn Madeup" or "Velka Madeup", "Zulgar Madeup", "Grimtusk Madeup" }) do
        odoba.ns.Page("people")
        Pick(odoba, from)
        odoba.ns.Page("summary")
        odoba.watch(1)
        same(Body(odoba), "himself", "another page after " .. from .. ": the player as he is" .. how)
    end
    -- The window closed with another one there: open again it is the player's.
    odoba.ns.Page("people")
    Pick(odoba, "Grimtusk Madeup")
    odoba.ns.Toggle()
    odoba.ns.Toggle()
    odoba.watch(1)
    same(Body(odoba), "himself", "closed and opened: the player" .. how)
    for _, w in ipairs(net.worlds) do same(#w.errors + #w.blocked, 0, "nothing red, nothing forbidden: " .. w.short .. how) end
end

-- A woman has the women there as they are and not the men; and where the game has no scene for a figure, all but the words are
-- as ever.
do
    local function Alone(opt, sex)
        opt.game = { total = 11210, guild = "The Made Up", sex = sex, members = { { name = "Velka Madeup", online = true },
            { name = "Gorm Madeup", online = true } } }
        local w = World(addonDir, opt).load().ready()
        w.fire("CHAT_MSG_ADDON", "KinetixPVP", "C1;2;PRIEST;9;13000;5;272453;1.0.0;0;3", "GUILD", "Velka Madeup")
        w.fire("CHAT_MSG_ADDON", "KinetixPVP", "C1;2;WARRIOR;8;12000;5;272453;1.0.0;0;2", "GUILD", "Gorm Madeup")
        w.ns.Page("people")
        w.watch(1)
        local words = {}
        for i, name in ipairs({ "Velka", "Gorm", "Odoba" }) do
            Pick(w, name .. " Madeup")
            words[i] = name .. " " .. Body(w)
            Stands(w, name .. " on the stage")
        end
        same(#w.errors + #w.blocked, 0, "nothing red, nothing forbidden")
        return table.concat(words, ", ")
    end
    same(Alone({}, 3), "Velka a body in 272453, Gorm a stand-in, Odoba himself", "a woman playing")
    same(Alone({}, 2), "Velka a stand-in, Gorm a body in 272453, Odoba himself", "a man playing")
    same(Alone({ noScene = true }, 2), "Velka Priest, Gorm Warrior, Odoba nobody", "no scene: an emblem for each of the others")
end

------------------------------------------------------------------ whether he is there

-- In a queue, in a battleground, online: on his row as he tells it, the page drawn anew by itself.
do
    local net, odoba, grim, zul = Guild()
    for _, w in ipairs({ odoba, grim, zul }) do net.login(w) end
    net.pass(20)
    odoba.ns.Page("people")
    local function State(name)
        local text = RowOf(odoba, name .. " Madeup").state
        return text:GetText() .. " " .. Read.Tone(text)
    end
    same(State("Grimtusk") .. ", " .. State("Odoba"), "Online 73e073, You ffd27d", "online, and himself")
    grim.queue("Warsong Gulch")
    net.pass(6)
    same(State("Grimtusk") .. ", " .. State("Zulgar"), "Queued ffdf9a, Online 73e073", "in a queue, he alone")
    grim.queue("Arathi Basin")
    net.pass(6)
    same(State("Grimtusk"), "Queued ffdf9a", "in two")
    grim.queue("Arathi Basin", "active")
    net.pass(6)
    same(State("Grimtusk"), "In Arathi f6ecd9", "in a battleground")
    Stands(odoba, "one in a battleground")
    net.logout(grim)
    net.pass(6)
    same(State("Grimtusk"), "1 min ago b0a8bd", "gone")
    same(#odoba.errors, 0, "nothing red")
end

-- Nobody there while he is in a battleground, where nothing of theirs can come: it says so, and the usual once he is out.
for _, page in ipairs({ { "people", "GuildPage", "No one here yet" }, { "groups", "GroupsPage", "No one is up for a battleground right now" } }) do
    local w = World(addonDir, { game = { total = 11210, guild = "The Made Up", members = {} } }).load().ready()
    w.env.KinetixPVPForeverChar.tab = page[1]
    w.ns.Toggle()
    w.watch(1)
    local parts = w.ns[page[2]].Parts()
    local function Words()
        local list = {}
        for _, text in ipairs({ parts.nobody, parts.how[1], parts.how[2] }) do
            if text:IsVisible() then list[#list + 1] = text:GetText() end
        end
        return table.concat(list, " / ")
    end
    local usual = Words()
    same(parts.nobody:GetText(), page[3], page[1] .. ": empty")
    w.queue("Warsong Gulch")
    w.pass(1)
    same(Words(), usual, page[1] .. ": in a queue as ever")
    w.queue("Warsong Gulch", "active")
    w.pass(1)
    same(Words(), "Nothing can be shared inside a battleground / Others show up here a few seconds after you leave.",
        page[1] .. ": in a battleground")
    w.watch(1)
    Stands(w, page[1] .. " empty, in a battleground")
    shape.Add(page[1] .. " empty, in a battleground", w)
    w.leaves()
    w.pass(1)
    same(Words(), usual, page[1] .. ": and out of it")
    same(#w.blocked + #w.errors, 0, "nothing forbidden, nothing red")
end

-- Online or not, as the guild's list has it: of one who comes or goes the game tells only that its list is an old one, and is
-- asked for the new one; a friend's going it tells at once. One who had nothing to tell for hours was last seen when he went.
do
    local net = Network()
    local odoba = net.add("Odoba", { total = 11210 })
    local zul = net.add("Zulgar", { total = 1500, class = "SHAMAN", race = "Troll", raceId = 8 })
    local gorm = net.add("Gorm", { total = 9000 }, false)
    net.friends(odoba, gorm)
    net.login(odoba)
    net.login(zul)
    net.login(gorm)
    net.pass(20)
    local its, friend = odoba.ns.char.people["Zulgar Madeup"], odoba.ns.char.people["Gorm Madeup"]
    local heard = its.heard
    local function On()
        for _, one in ipairs(odoba.ns.Share.List()) do
            if one.name == "Zulgar Madeup" then return one.online end
        end
    end
    same(On(), true, "online")
    for _, w in ipairs({ odoba, zul, gorm }) do w.pass(3 * 3600) end
    net.carry()
    local asked = odoba.rosterAsked
    net.logout(gorm)
    net.pass(1)
    check(odoba.server - friend.seen >= 0 and odoba.server - friend.seen < 3, "a friend: last seen when he went, "
        .. odoba.server - friend.seen .. " s ago")
    same(odoba.rosterAsked, asked, "and the guild not asked for")
    net.logout(zul)
    net.pass(3)
    same(odoba.rosterAsked - asked, 1, "the guild's list an old one: the game asked for the new one, once")
    same(On(), false, "gone")
    same(its.heard, heard, "nothing heard of him for three hours")
    check(odoba.server - its.seen >= 0 and odoba.server - its.seen < 5, "last seen when he went: " .. odoba.server - its.seen .. " s ago")
    net.login(zul)
    net.pass(3)
    same(On(), true, "online again before he has said a word")
    same(odoba.rosterAsked - asked, 2, "asked for once more")
    net.logout(zul)
    net.pass(3)
    local seen = its.seen
    odoba.pass(600)
    odoba.fire("GUILD_ROSTER_UPDATE", false)
    odoba.fire("FRIENDLIST_UPDATE")
    odoba.pass(3)
    same(its.seen, seen, "one gone is seen no more")
    same(odoba.rosterAsked - asked, 3, "a list that is new is not asked for")

    -- When that was, by the calendar: a day ends at midnight here, not at four as a day of games does. On his row how long ago:
    -- the hours of the same day or of less than half a one, else the day.
    odoba.env.KinetixPVPForeverChar.tab = "people"
    odoba.ns.Toggle()
    -- (The made-up game's clock is six hours behind the world's.)
    local function At(day, hour, minute) return 1797552000 + (day - 18) * 86400 + (hour + 6) * 3600 + (minute or 0) * 60 end
    for _, case in ipairs({
        { At(18, 10), At(18, 10), "Today, 10:00 AM", "1 min ago" },
        { At(18, 10), At(18, 9, 48), "Today, 9:48 AM", "12 min ago" },
        { At(18, 1), At(18, 0, 10), "Today, 12:10 AM", "50 min ago" },
        { At(18, 10), At(18, 9), "Today, 9:00 AM", "1 hour ago" },
        { At(18, 1), At(17, 23, 40), "Yesterday, 11:40 PM", "1 hour ago" },
        { At(18, 10), At(18, 7, 59), "Today, 7:59 AM", "2 hours ago" },
        { At(18, 23), At(18, 1), "Today, 1:00 AM", "22 hours ago" },
        { At(18, 10), At(17, 22, 30), "Yesterday, 10:30 PM", "11 hours ago" },
        { At(18, 11), At(17, 22, 30), "Yesterday, 10:30 PM", "Yesterday" },
        { At(18, 10), At(17, 0, 5), "Yesterday, 12:05 AM", "Yesterday" },
        { At(18, 10), At(16, 23, 59), "Wednesday, December 16", "2 days ago" },
        { At(18, 10), At(15, 9), "Tuesday, December 15", "3 days ago" },
        { At(18, 1), At(5, 2), "Saturday, December 5", "13 days ago" },
    }) do
        odoba.server, its.seen = case[1], case[2]
        odoba.ns.Redraw()
        local row = RowOf(odoba, "Zulgar Madeup")
        same(Tip(odoba, row):match("Last seen: (.*)$"), case[3], "last seen, by the calendar")
        same(row.state:GetText(), case[4], "and on his row")
    end
    same(#odoba.blocked + #odoba.errors, 0, "nothing forbidden, nothing red")
end

-- Long names, many people: rows scroll, nothing is cut that should not be.
do
    local w = World(addonDir, { game = { total = 11210, guild = "The Made Up", members = {} } }).load()
    for i = 1, 30 do
        w.game.members[i] = { name = ("Abcdefghijkl%d"):format(i) .. (i > 1 and " Madeup" or "-Madeup"), online = i % 2 == 0 }
    end
    w.game.members[31] = { name = "Mmmmmmmmmmmm Shadowmoonvalley", online = true }
    w.ready()
    for i = 1, 30 do
        w.fire("CHAT_MSG_ADDON", "KinetixPVP", ("C1;2;WARRIOR;%d;%d;%d;"):format(i % 15, i * 800, i * 1000), "GUILD",
            ("Abcdefghijkl%d Madeup"):format(i))
    end
    w.fire("CHAT_MSG_ADDON", "KinetixPVP", "C1;2;WARRIOR;13;24000;99999;", "GUILD", "Mmmmmmmmmmmm Shadowmoonvalley")
    same(#w.ns.Share.List(), 32, "all of them, one named as a link has it")
    w.env.KinetixPVPForeverChar.tab = "people"
    w.ns.Toggle()
    local parts = w.ns.GuildPage.Parts()
    w.watch(1)
    local shown = 0
    for _, row in ipairs(parts.rows) do shown = shown + (row:IsVisible() and 1 or 0) end
    check(shown >= 13 and shown <= 15, "as many rows as there is room for: " .. shown)
    same(parts.pane.scroll:IsVisible() and parts.pane.line:IsVisible(), true, "the rest a turn of the wheel away")
    -- (The longest name of all does not fit: its tooltip has it whole.)
    Stands(w, "a long list", "Mmmmmmmmmmmm Shadowmoonvalley")
    -- The longest name there can be ends before the figures; on the stage it is his first one, beside the title.
    local long = RowOf(w, "Mmmmmmmmmmmm Shadowmoonvalley")
    local at = Places(w)
    check(at.Rect(long.name)[3] <= at.Rect(long.rank)[1] - 4, "a long name ends before the points")
    same(Tip(w, long):match("^[^|]+"), "Mmmmmmmmmmmm Shadowmoonvalley ", "whole under the pointer")
    Pick(w, "Mmmmmmmmmmmm Shadowmoonvalley")
    at = Places(w)
    check(at.Rect(parts.block.name)[3] <= w.ns.Look.END + 0.5, "and on the stage it ends where that does")
    -- All of them come into view on the way down, each of them once.
    local function InView()
        local list = {}
        for _, row in ipairs(parts.rows) do if row:IsVisible() then list[#list + 1] = row.one.name end end
        return list
    end
    local seen, many = {}, 0
    repeat
        for _, name in ipairs(InView()) do
            if not seen[name] then seen[name], many = true, many + 1 end
        end
        local before = parts.pane.offset
        parts.pane.scroll.scripts.OnMouseWheel(parts.pane.scroll, -1)
        Stands(w, "scrolled to " .. parts.pane.offset, seen["Mmmmmmmmmmmm Shadowmoonvalley"] and RowOf(w, "Mmmmmmmmmmmm Shadowmoonvalley")
            and "Mmmmmmmmmmmm Shadowmoonvalley" or "")
    until parts.pane.offset == before
    same(many, 32, "all of them, scrolled to")
    shape.Add("a long list, scrolled", w)
    -- Sorted anew it is seen from the top; opened anew too, as the first of it is on the stage then. Left for another page it
    -- stays where it was.
    w.click(parts.heads.kills)
    same(parts.pane.offset .. " " .. InView()[1], "0 Mmmmmmmmmmmm Shadowmoonvalley", "sorted by the kills: from the top")
    parts.pane.Move(1000)
    local far, last = parts.pane.offset, InView()[1]
    w.ns.Page("summary")
    w.ns.Page("people")
    same(parts.pane.offset .. " " .. InView()[1], far .. " " .. last, "another page and back: where he left it")
    w.ns.Toggle()
    w.ns.Page("people")
    same(parts.pane.offset .. " " .. tostring(RowOf(w, Picked(w)) ~= nil), "0 true",
        "the window closed and opened: from the top, the one on the stage in view")
    same(#w.blocked + #w.errors, 0, "nothing forbidden, nothing red")
end

shape.Compare(same, "tests/people_shape.txt", arg[2] == "write")

print(failed == 0 and ("pvp people: ok (%d checks)"):format(count) or ("pvp people: %d of %d FAILED"):format(failed, count))
if failed > 0 then os.exit(1) end
