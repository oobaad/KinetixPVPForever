-- KinetixPVPForever's page Guild (GuildPage.lua): those of the guild who do not run the addon, the games won and lost with each
-- of them, and the runs of games won that everyone tells of himself (Share.lua); and the small menu of a right click there
-- and on the page Groups (PlayerMenu.lua). The challenges have a suite of their own (feats_test.lua). Several made-up games,
-- each a player with the addon, and what goes between them (network.lua). Every name in it is made up.
-- usage (from the project's folder): lua tests/members_test.lua KinetixPVPForever [stop|write|-]
local C = dofile("tests/company.lua")("pvp members")
local World, Places, Read, Plain, check, same = C.World, C.Places, C.Read, C.Plain, C.check, C.same
local Pass, Come, Tip, Fine, Guild, Played = C.Pass, C.Come, C.Tip, C.Fine, C.Guild, C.Played
local shape = dofile("tests/shape.lua")()

local SETTLE, HOUR = 4, 3600
local WARSONG = "Warsong Gulch"
local MENU = "Right-click: whisper or invite"

------------------------------------------------------------------ what the tests do and look at

local function Members(w) return Plain(Read.People(w)) end
local function Stage(w)
    Come(w)
    return Plain(Read.PeopleStage(w))
end
local function Stands(w, what)
    Come(w)
    local at = Places(w)
    same(table.concat(at.wrong, "; ") .. table.concat(at.cut, "; "), "", "nothing out of place or cut: " .. what)
end
local function Row(w, name)
    for _, row in ipairs(w.ns.GuildPage.Parts().rows) do
        if row:IsVisible() and Plain(row.one.name) == name then return row end
    end
    error("no such row: " .. name .. " in\n" .. Members(w))
end
local function Pick(w, name)
    w.click(Row(w, name))
    Come(w)
end
-- So many games won one after another, or how else each of them ended ("won won lost"), the last so many seconds ago, an hour
-- apart; with whom, and whether that was a group of the guild.
local function Row_(w, ago, results, names, guild)
    local list = {}
    for result in results:gmatch("%a+") do list[#list + 1] = result end
    for i, result in ipairs(list) do
        Played(w, ago + (#list - i) * HOUR, 489, result, names)
        w.ns.char.log[#w.ns.char.log].guild = guild or nil
    end
    w.ns.Changed()
end
local function Wins(n) return ("won "):rep(n) end

------------------------------------------------------------------ what is told of the runs

do
    local w = World(C.addonDir, { game = { total = 11210, kills = 812 } }).load()
    local Share = w.ns.Share
    local function Tail() return Share.Card("C"):match(";" .. w.ns.VERSION:gsub("%.", "%%.") .. ";(.*)$") end
    same(Tail(), "0;2", "no games: nothing told of any")
    local now = math.floor(w.server)
    Row_(w, 100, Wins(3))
    same(Tail(), "0;2;3:3", "three won in a row, no step reached")
    Row_(w, 90, "lost " .. Wins(6) .. "lost won won")
    local card = Share.Read(Share.Card("C"))
    local when = math.floor((now - 90 - 4 * HOUR) / HOUR)
    same(Tail(), "0;2;6:2:" .. when, "the most, the ones now, and when it was five first, by the hour")
    same(card.runs.best .. " " .. card.runs.now .. " " .. card.runs.steps[5] // HOUR .. " " .. tostring(card.runs.steps[10]) .. " "
        .. tostring(card.ours), "6 2 " .. when .. " nil nil", "and read back")
    -- With the guild: two of its games in a row with others between them.
    Row_(w, 80, "won won", "Grimtusk Zulgar", true)
    Row_(w, 70, "lost")
    Row_(w, 60, Wins(3), "Grimtusk Zulgar", true)
    same(Tail():gsub("%d%d%d%d%d%d", "then"), "0;2;6:3:then;5:5:then", "those with the guild go on whatever comes between them")
    card = Share.Read(Share.Card("C"))
    same(card.ours.best .. " " .. card.ours.now .. " " .. card.ours.steps[5], "5 5 " .. math.floor((now - 60) / HOUR) * HOUR, "read back")
    same(select(2, Tail():gsub(";", "")), 3, "nothing behind them")

    -- What can not be is taken as not told; what there is besides is read all the same.
    local HEAD = "C1;2;WARRIOR;8;400;7;272498;1.1.0;0;2;"
    local function Reads(tail)
        local its = Share.Read(HEAD .. tail)
        local words = {}
        for i, run in ipairs({ its.runs or false, its.ours or false }) do
            local steps = {}
            for _, step in ipairs({ 5, 10, 15, 25, 50 }) do steps[#steps + 1] = run and run.steps[step] and step .. "" or nil end
            words[i] = run and run.best .. "/" .. run.now .. " " .. table.concat(steps, ",") or "none"
        end
        return table.concat(words, " | ") .. " | " .. its.rank .. its.points .. its.kills .. its.items[1] .. its.sex
    end
    local REST = " | 840072724982"
    for tail, want in pairs({ ["11:2:499000:499500"] = "11/2 5,10 | none", [";7:7:499000"] = "none | 7/7 5",
        ["11:2:499000:499500;5:0:499100"] = "11/2 5,10 | 5/0 5", ["2:3"] = "none | none", ["0:0"] = "none | none",
        ["4:4:499000"] = "4/4  | none", ["60:1:1:2:3:4:5:6:7"] = "60/1 5,10,15,25,50 | none", ["60:1::2::4"] = "60/1 10,25 | none",
        ["12"] = "none | none", ["x"] = "none | none", ["99999:1"] = "none | none", ["11:2:99999999"] = "11/2  | none",
        ["11:2:499000;5:5:499000;and more"] = "11/2 5 | 5/5 5", [":::;:::"] = "none | none" }) do
        same(Reads(tail), want .. REST, "read: " .. tail)
    end
    same(#w.errors, 0, "nothing red")
end

-- One with 1.0.0 beside one with this version: each has the other as ever.
local OLD = dofile("tests/older.lua")("1.0.0")
if OLD then
    local net = C.Network()
    local odoba = net.add("Odoba", { total = 11210, class = "WARRIOR", raceID = 2, worn = C.GEAR })
    local grim = net.add("Grimtusk", { total = 12500, class = "ROGUE", raceID = 2, worn = C.GEAR }, nil, OLD)
    Row_(odoba, 100, Wins(12), "Grimtusk Zulgar", true)
    net.login(odoba)
    net.login(grim)
    Pass(net, 20)
    local its = grim.ns.char.people["Odoba Madeup"]
    same(its.rank .. " " .. its.points .. " " .. its.sex .. " " .. its.items[1] .. " " .. its.week, "8 11210 2 " .. C.GEAR[1] .. " 0",
        "the older one reads all it knows of")
    its = odoba.ns.char.people["Grimtusk Madeup"]
    same(its.rank .. " " .. its.version .. " " .. tostring(its.runs) .. tostring(its.ours), "9 1.0.0 nilnil", "and tells of no runs")
    Fine(net, "an older version")
end

------------------------------------------------------------------ the members

do
    local net, odoba, grim, zul = Guild()
    odoba.ns.Page("people")
    Come(odoba)
    local HEADS = "[To next rank], Kills, Epic\n"
    same(Members(odoba), HEADS .. "9 Grimtusk: 1,750, 812, 1 | Online*\n8 Odoba: 940, 812, - | You\n1 Zulgar: 150, 812, 1 | Online\n"
        .. "Mortis: 750, 812, - | Online", "those with the addon, as ever: nobody else was met")
    -- Velka and Skarn, of the guild without the addon, and Drozz, of no list, were seen in battlegrounds; Brugg, a stranger,
    -- too. Of Hexla of the guild no rank is known.
    local met, members = odoba.ns.KnownPlayers, odoba.game.members
    members[#members + 1] = { name = "Hexla Madeup", class = "DRUID", online = true, level = 60, guid = "Player-7-Hexla" }
    met.Keep("Velka Madeup", "Player-7-Velka", { class = "PRIEST", rank = 11, race = 5, sex = 2 }, true)
    met.Keep("Skarn Madeup", "Player-7-Skarn", { class = "HUNTER", rank = 8, race = 2, sex = 2, points = 11400, kills = 2300,
        items = C.GEAR }, true)
    met.Keep("Drozz Madeup", "Player-7-Drozz", { class = "MAGE", rank = 12 }, true)
    met.Keep("Hexla Madeup", "Player-7-Hexla", { class = "DRUID" }, true)
    odoba.fire("GUILD_ROSTER_UPDATE")
    Pass(net, SETTLE)
    Come(odoba)
    same(Members(odoba), HEADS .. "11 Velka: -, -, - | Online\n9 Grimtusk: 1,750, 812, 1 | Online*\n8 Skarn: 750, 2,300, 1 | \n"
        .. "8 Odoba: 940, 812, - | You\n1 Zulgar: 150, 812, 1 | Online\nMortis: 750, 812, - | Online",
        "the guild's own among them by their ranks, with what is known; no stranger, nobody without a rank")
    Pick(odoba, "Velka")
    same(Stage(odoba), "Lieutenant General Velka | Icon-11 | [Invite] / Whisper", "one of whom only the rank is known: no bar, no figures")
    same(Read.Doll(odoba, "GuildPage"), "no places", "and no empty places around him: nobody knows of them")
    Stands(odoba, "one of whom only the rank is known")
    shape.Add("one without the addon, of whom only the rank is known", odoba)
    same(Tip(odoba, Row(odoba, "Velka")), "Velka | Undead Priest | Guild | Rank: 11 Lieutenant General | As of: Today, 8:00 PM | " .. MENU,
        "under the pointer: since when that is known")
    same(Tip(odoba, Row(odoba, "Skarn")), "Skarn | Orc Hunter | Guild | Rank: 8 Legionnaire | Rank Points: 11,400 | "
        .. "Rare set: 3 of 8 | Epic set: 1 of 8 | As of: Today, 8:00 PM", "one who is not there: no menu")
    Pick(odoba, "Skarn")
    same(Stage(odoba), "Legionnaire Skarn | 1,200 / 1,950 | 750 to Centurion | 2,300 kills | 1 of 8 epic set | Icon-8",
        "whom he had near him: all of it, and he himself")
    same(odoba.ns.GuildPage.Stage().who.name, "Skarn Madeup", "he stands there")
    Stands(odoba, "one without the addon, of whom all is known")

    -- How they did together: a line under all else, with the record of the guild's groups for himself.
    Row_(odoba, 9 * HOUR, "won won lost won", "Grimtusk Zulgar", true)
    Row_(odoba, 2 * HOUR, "won lost lost", "Skarn")
    same(Stage(odoba), "Legionnaire Skarn | 1,200 / 1,950 | 750 to Centurion | 2,300 kills | 1 of 8 epic set | 1–2 with you | Icon-8", "with him")
    local record = odoba.ns.GuildPage.Parts().block.record
    same(Tip(odoba, record.over), "Together | Battlegrounds you won and lost together | Last game: Today, 6:00 PM", "what it is")
    same(Tip(odoba, Row(odoba, "Skarn")):match("8 | (Together.*)$"), "Together: 1–2 | As of: Today, 8:00 PM", "and on his row")
    Stands(odoba, "a record under it")
    shape.Add("the games together under all else", odoba)
    Pick(odoba, "Odoba")
    same(Stage(odoba), "Legionnaire Odoba | 1,010 / 1,950 | 940 to Centurion | 812 kills | 3–1 with the guild | Icon-8",
        "himself: with the guild, where the other line would be")
    same(Tip(odoba, record.over), "With the guild | Battlegrounds you won and lost in a group with at least 3 of your guild, more than half of it "
        .. "yours | Last game: Today, 11:00 AM", "what that is")
    same(Tip(odoba, Row(odoba, "Odoba")):match("Legionnaire.*"), "Legionnaire | Rank Points: 11,210 | With the guild: 3–1", "on his row")
    Stands(odoba, "his own with the guild")
    Pick(odoba, "Velka")
    same(Stage(odoba), "Lieutenant General Velka | Icon-11 | [Invite] / Whisper", "nobody else's record is left there")
    Row_(odoba, 1800, "won", "Velka")
    same(Stage(odoba), "Lieutenant General Velka | 1–0 with you | Icon-11 | [Invite] / Whisper", "nothing else known: right under his name")
    Stands(odoba, "a record right under his name")
    shape.Add("the games together, and nothing else known", odoba)

    -- He gets the addon: what he tells himself takes the place of what was seen; he asks to be forgotten: gone, though he is
    -- known from the battlegrounds.
    odoba.fire("CHAT_MSG_ADDON", "KinetixPVP", "C1;5;PRIEST;11;17000;400;;1.1.0;0;2", "GUILD", "Velka Madeup")
    Pass(net, 1)
    same(Members(odoba):match("11 Velka[^\n]*"), "11 Velka: 2,100, 400, - | Online*", "his own word")
    odoba.fire("CHAT_MSG_ADDON", "KinetixPVP", "F1", "GUILD", "Velka Madeup")
    Pass(net, 1)
    same(Members(odoba):find("Velka", 1, true), nil, "asked to be forgotten: gone from here")
    -- Who leaves the guild goes too.
    for i, its in ipairs(members) do
        if its.name == "Skarn Madeup" then table.remove(members, i) break end
    end
    odoba.fire("GUILD_ROSTER_UPDATE")
    Pass(net, SETTLE)
    same(Members(odoba):find("Skarn", 1, true), nil, "no longer of the guild: gone")
    -- Sorting by what some have no figure for.
    for _, key in ipairs({ "kills", "epic", "rank" }) do
        odoba.click(odoba.ns.GuildPage.Parts().heads[key])
        Stands(odoba, "sorted by " .. key)
    end
    Fine(net, "the members")
    same(#grim.errors + #zul.errors, 0, "nor with the others")
end

-- Nobody with the addon, but one of the guild met in a battleground: he is there, with the player himself.
do
    local w = World(C.addonDir, { game = { total = 11210, guild = "The Made Up", class = "WARRIOR", members = {
        { name = "Velka Madeup", class = "PRIEST", online = true, level = 60, guid = "Player-7-Velka" } } } }).load().ready()
    w.ns.Page("people")
    Come(w)
    same(Members(w):match("^[^|]+"), "No one here yet ", "nobody yet")
    w.ns.KnownPlayers.Keep("Velka Madeup", "Player-7-Velka", { class = "PRIEST", rank = 6 }, true)
    w.ns.Changed()
    w.pass(1)
    same(Members(w), "[To next rank], Kills\n8 Odoba: 940, 812, - | You*\n6 Velka: -, -, - | Online",
        "he, and himself; no head over a column that is empty")
    Stands(w, "one without the addon alone")
    same(#w.errors + #w.blocked, 0, "nothing red, nothing forbidden")
end

------------------------------------------------------------------ a right click

do
    local net, odoba, grim, zul, mortis = Guild()
    local function Right(piece)
        odoba.menu = nil
        odoba.click(piece, "RightButton")
        return Plain(odoba.menuWords())
    end
    odoba.ns.Page("people")
    Come(odoba)
    local before = odoba.ns.GuildPage.Parts().shown.name
    same(Right(Row(odoba, "Zulgar")), "Zulgar: Whisper, Invite", "one who is up for nothing")
    same(odoba.ns.GuildPage.Parts().shown.name, before, "he is not put on the stage by that")
    same(odoba.menu.title, "Zulgar Madeup", "his whole name over it")
    check(odoba.chooses("Whisper"), "chosen")
    same(odoba.chat[#odoba.chat], "opened: /w Zulgar Madeup: ", "a whisper to him is begun, by his whole name")
    same(Right(Row(odoba, "Odoba")), "none", "none for himself")
    -- One invited: said so, and not again at once.
    odoba.joins({ { name = "Velka Madeup", class = "PRIEST", guid = "Player-7-Velka" } }, true)
    Pass(net, SETTLE)
    same(Right(Row(odoba, "Zulgar")), "Zulgar: Whisper, Invite", "leading a group: an invitation")
    odoba.chooses("Invite")
    Pass(net, 1)
    same(table.concat(odoba.invited, ","), "Zulgar", "invited")
    same(Right(Row(odoba, "Zulgar")), "Zulgar: Whisper, (Invited)", "said so")
    same(odoba.chooses("Invited"), false, "and not again")
    -- One in a battleground, one offline.
    grim.travel(489)
    grim.queue(WARSONG, "active")
    net.logout(mortis)
    Pass(net, SETTLE)
    Come(odoba)
    same(Right(Row(odoba, "Grimtusk")), "Grimtusk: Whisper", "in a battleground: a whisper alone")
    same(Right(Row(odoba, "Mortis")), "none", "not in the game: none")
    -- The page Groups: a row of Now; one of Players, a stranger too; none for the groups of before.
    odoba.ns.Page("groups")
    Come(odoba)
    local function Of(rows, name)
        for _, row in ipairs(rows) do
            if row.shown and Plain(Read.Plain(row.name.text)):find(name, 1, true) == 1 then return row end
        end
        error("no such row: " .. name)
    end
    same(Right(Of(odoba.ns.GroupsPage.Parts().rows, "Zulgar")), "Zulgar: Whisper, (Invited)", "on the page Groups the same")
    same(Right(Of(odoba.ns.GroupsPage.Parts().rows, "Grimtusk")), "none", "none for those inside together")
    Played(odoba, 5000, 489, "won", "Drozz Skarn")
    Played(odoba, 4000, 489, "won", "Drozz")
    odoba.ns.Changed()
    odoba.click(odoba.ns.GroupsPage.Parts().views.choices[3])
    Come(odoba)
    same(Right(Of(odoba.ns.PastGroups.Parts().rows, "Drozz")), "Drozz: Whisper, Invite", "a stranger he played with")
    same(Right(Of(odoba.ns.PastGroups.Parts().rows, "Skarn")), "none", "one of the guild who is not there")
    odoba.click(odoba.ns.GroupsPage.Parts().views.choices[2])
    Come(odoba)
    same(Right(Of(odoba.ns.PastGroups.Parts().rows, "Drozz, Skarn")), "none", "a group of before: none")
    same(Right(Of(odoba.ns.PastGroups.Parts().rows, "Drozz")), "none", "nor that of one other")
    same(Tip(odoba, Of(odoba.ns.PastGroups.Parts().rows, "Drozz")):find(MENU, 1, true), nil, "and none is told of")
    -- A game without such a menu, or without its whispers: nothing happens.
    odoba.ns.Page("people")
    Come(odoba)
    local utility, chat = odoba.env.MenuUtil, odoba.env.ChatFrameUtil
    odoba.env.MenuUtil = nil
    same(Right(Row(odoba, "Zulgar")), "none", "no such menu in the game")
    odoba.env.MenuUtil, odoba.env.ChatFrameUtil = utility, nil
    Right(Row(odoba, "Zulgar"))
    same(odoba.chooses("Whisper"), true, "no whispers from there: nothing happens")
    odoba.env.ChatFrameUtil = chat
    Fine(net, "a right click")
    same(#zul.errors, 0, "nor with the others")
end

shape.Compare(same, "tests/members_shape.txt", arg[2] == "write")
C.Done()
