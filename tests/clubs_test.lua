-- KinetixPVPForever with the communities: who of a WoW community is asked for his card at the login, who answers and is told
-- more after that, who is never whispered to; what is heard from one, and the Guild page's word on where each is from; the
-- community's box among the addon's options; queues, news. Several made-up games, each a player with the addon, and what
-- goes between them (network.lua, madeup_share.lua). Every name in it is made up.
-- usage (from the project's folder): lua tests/clubs_test.lua KinetixPVPForever [stop]
local addonDir = arg[1] or "KinetixPVPForever"
local World = dofile("tests/madeup_game.lua")
local Network = dofile("tests/network.lua")(World, addonDir)
local Read = dofile("tests/read_window.lua")
local Places = dofile("tests/places.lua")
-- One who takes no notice of a community: with a version from before them, or without the addon.
local OLD = dofile("tests/older.lua")("0.14.0") or "none"

local count, failed = 0, 0
local function check(ok, what)
    count = count + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. what)
        if arg[2] == "stop" then os.exit(1) end
    end
end
local function Plain(words) return (words:gsub(" Madeup", "")) end
local function same(got, want, what)
    if type(got) == "string" then got = Plain(got) end
    check(got == want, ("%s: got [%s], wanted [%s]"):format(what, tostring(got), tostring(want)))
end

-- The Rank Points each rank needs in all, as the made-up game has them; Champion is rank 10.
local RANKS = { 750, 1650, 2700, 3900, 5250, 6750, 8400, 10200, 12150, 14250, 16600, 19100, 21750, 24750 }
local function RankUp(w, rank) w.points(RANKS[rank] + 3 + rank - w.game.total) end
local WARSONG = "Warsong Gulch"

local function Card(w) return w.ns.Call and w.ns.Call.Parts().frame end
local function Pass(net, seconds)
    local step = seconds > 100 and 1 or 0.1
    for _ = 1, math.floor(seconds / step + 0.5) do
        for _, w in ipairs(net.worlds) do
            w.pass(step)
            local card = Card(w)
            if card and card:IsVisible() then card.scripts.OnUpdate(card, step) end
        end
        net.carry()
    end
end
-- The whispers one sent from that one on, of those kinds: by whom, sorted, "x2" where twice.
local function To(w, from, kinds)
    local times, list = {}, {}
    for i = from or 1, #w.sent do
        local its = w.sent[i]
        if its.how == "WHISPER" and kinds:find(its.text:sub(1, 1), 1, true) then
            local name = Plain(its.to)
            times[name] = (times[name] or 0) + 1
        end
    end
    for name, n in pairs(times) do list[#list + 1] = n > 1 and name .. " x" .. n or name end
    table.sort(list)
    return table.concat(list, ", ")
end
-- What went to the guild's channel from that one on: its kinds.
-- The same in the order they went, each once: "Drozz, Kazgar, Ashka".
local function Order(w, from, kinds)
    local list, seen = {}, {}
    for i = from or 1, #w.sent do
        local its = w.sent[i]
        if its.how == "WHISPER" and kinds:find(its.text:sub(1, 1), 1, true) and not seen[its.to] then
            seen[its.to] = true
            list[#list + 1] = Plain(its.to)
        end
    end
    return table.concat(list, ", ")
end
local function Guild(w, from)
    local list = {}
    for i = from or 1, #w.sent do
        if w.sent[i].how == "GUILD" then list[#list + 1] = w.sent[i].text:sub(1, 1) end
    end
    return table.concat(list)
end
-- Those kept of the others, sorted: "Name/how he was heard".
local function Kept(w)
    local list = {}
    for name, its in pairs(w.ns.char.people) do list[#list + 1] = Plain(name) .. "/" .. tostring(its.via) end
    table.sort(list)
    return table.concat(list, ", ")
end
-- Those on the page Guild, in its order.
local function Listed(w)
    local list = {}
    for _, one in ipairs(w.ns.Share.List()) do list[#list + 1] = Plain(one.name) end
    return table.concat(list, ", ")
end
local function Strangers(net)
    local list = {}
    for name, n in pairs(net.strangers) do list[#list + 1] = Plain(name) .. " " .. n end
    table.sort(list)
    return table.concat(list, ", ")
end
local function Fine(net, what)
    local many = 0
    for _, w in ipairs(net.worlds) do many = many + #w.blocked + #w.errors end
    same(many, 0, "nothing forbidden, nothing red: " .. what)
    for _, w in ipairs(net.worlds) do
        for _, its in ipairs(w.errors) do print("  " .. tostring(its):sub(1, 300)) end
    end
end
local function Tip(w, piece)
    w.point(piece)
    local words = {}
    for i, line in ipairs(w.tooltip.shown and w.tooltip.lines or {}) do
        words[i] = line.right and line.text .. ": " .. line.right or line.text
    end
    w.point(nil)
    return Plain(table.concat(words, " | "))
end
local opened = {}
local function Open(w, page)
    w.ns.char.tab = page
    if opened[w] then w.ns.Redraw() else w.ns.Toggle() end
    opened[w] = true
end
local function RowOf(w, name)
    for _, row in ipairs(w.ns.People.Parts().rows) do
        if row.shown and row.name:IsShown() and Plain(row.name:GetText()) == name then return row end
    end
end

-- One of the addon's own settings, by its name; and what is explained on the stage while the pointer is on it. No tooltip.
local function Box(w, name)
    for _, row in ipairs(w.ns.Settings.Parts().own) do
        if row.shown and row.name.text == name then return row end
    end
end
local function Told(w, name)
    local tip = Tip(w, Box(w, name))
    return Read.Told(w) .. (tip ~= "" and " and a tooltip: " .. tip or "")
end
-- A group of them as it stands there, "Communities: [Made Up Arena]", without the sign for the one explained; nil for none.
local function Group(w, word) return (Read.Addon(w):gsub("%*", ""):match(word .. ": [^\n]+")) end

-- Odoba, a warrior at Centurion, and Grimtusk in the guild; the community Made Up Arena with both of them, with Kazgar and Drozz, who run
-- the addon and are in no guild, Velka, Odoba's friend, who runs it too, Skarn, who runs 0.14.0, and five who play without
-- it: Gorm in the game, Ashka away, Hexla offline, Brugg in the game's app alone, Moktar of the Alliance. A Battle.net
-- community with Thrallin, who runs the addon and is nobody else of Odoba's; the guild, as the game lists it among the
-- communities too. All but Odoba in the world and settled. game: more of Odoba's figures.
local function Setup(game)
    local net = Network()
    local mine = { total = 12300, kills = 812, class = "WARRIOR", raceID = 2 }
    for key, value in pairs(game or {}) do mine[key] = value end
    local p = { net = net }
    p.odoba = net.add("Odoba", mine)
    p.grim = net.add("Grimtusk", { total = 14100, kills = 2210, class = "ROGUE", race = "Orc", raceID = 2 })
    p.kaz = net.add("Kazgar", { total = 9000, class = "SHAMAN", race = "Troll", raceID = 8 }, false)
    p.drozz = net.add("Drozz", { total = 3000, class = "MAGE", race = "Scourge", raceID = 5 }, false)
    p.velka = net.add("Velka", { total = 5000, class = "PRIEST", race = "Troll", raceID = 8 }, false)
    p.skarn = net.add("Skarn", { total = 2000, class = "HUNTER", race = "Orc", raceID = 2 }, false, OLD)
    p.thrall = net.add("Thrallin", { total = 1000, class = "SHAMAN", race = "Orc", raceID = 2 }, false)
    net.friends(p.odoba, p.velka)
    p.arena = net.club("Made Up Arena", { p.odoba, p.grim, p.kaz, p.drozz, p.velka, p.skarn }, {
        { name = "Gorm Madeup", class = "WARRIOR" }, { name = "Ashka Madeup", presence = 4, class = "ROGUE" },
        { name = "Hexla Madeup", presence = 3, class = "WARLOCK" }, { name = "Brugg Madeup", presence = 2 },
        { name = "Moktar Madeup", faction = 1, class = "PALADIN" } })
    net.club("Made Up Chat", { p.odoba, p.thrall }, nil, 0)
    net.club("The Made Up", { p.odoba, p.grim }, nil, 2)
    for _, w in ipairs({ p.grim, p.kaz, p.drozz, p.velka, p.skarn, p.thrall }) do net.login(w) end
    Pass(net, 40)
    net.offline, net.strangers = 0, {}
    return p
end
local ALL_ASKED = "Ashka, Drozz, Gorm, Kazgar, Skarn, Velka"

------------------------------------------------------------------ the login: who is asked, who answers

do
    local p = Setup()
    local net, odoba = p.net, p.odoba
    net.login(odoba)
    Pass(net, 40)
    same(To(odoba, 1, "H"), ALL_ASKED, "at the login each of the community in the game is asked once, Velka as his friend; "
        .. "not Grimtusk, the guild hears it; not Hexla, offline; not Brugg, in the app alone; not Moktar, of the Alliance; "
        .. "not Thrallin, of a Battle.net community")
    same(Guild(odoba, 1):find("H", 1, true) ~= nil, true, "the guild asked on its own channel")
    same(Strangers(net), "Ashka 1, Gorm 1", "who plays without the addon gets that one hidden whisper and nothing more")
    same(net.offline, 0, "no whisper to anyone offline")
    same(Kept(odoba), "Drozz/club, Grimtusk/friend, Kazgar/club, Velka/friend", "who runs the addon answered: kept, and "
        .. "how each was heard (the guild's answer is a whisper); not Skarn on 0.14.0, which takes no notice of a community")
    same(Kept(p.kaz):find("Odoba/club", 1, true) ~= nil, true, "Kazgar has Odoba's card")
    same(Kept(p.skarn):find("Odoba", 1, true), nil, "Skarn on 0.14.0 has nothing of him")
    same(Kept(p.thrall), "", "Thrallin, in a Battle.net community with him: nothing either way")
    same(To(odoba, 1, "A"), "Drozz, Kazgar, Velka", "told how it stands with his queues: Velka as all friends at the login, "
        .. "Kazgar and Drozz once they answered")
    same(p.kaz.ns.Share.There()["Odoba Madeup"] ~= nil, true, "Kazgar's game knows him in the game")
    same(Listed(odoba), "Grimtusk, Odoba, Kazgar, Velka, Drozz", "on his page Guild, the highest rank first")
    same(odoba.clubHeld, nil, "nothing asked of the communities while the chat was held back")
    Fine(net, "the login")

    -- Where each is from, under the pointer.
    local Share = odoba.ns.Share
    same(Share.From("Grimtusk Madeup") .. " / " .. Share.From("Kazgar Madeup") .. " / " .. Share.From("Velka Madeup"),
        "Guild, Made Up Arena / Made Up Arena / Made Up Arena, Friend", "where each is from: the guild, the community, a friend")
    same(Share.From("Zulgar Madeup"), nil, "a stranger: from nowhere")
    Open(odoba, "people")
    local function From(name)
        local row = RowOf(odoba, name)
        local tip = row and Tip(odoba, row) or "no row"
        return tip:match("^[^|]+ | [^|]+ | ([^|]+) |") or tip
    end
    same(From("Kazgar"), "Made Up Arena", "under the pointer: the community he is from")
    same(From("Grimtusk"), "Guild, Made Up Arena", "the guild first")
    same(From("Velka"), "Made Up Arena, Friend", "a friend last")
    odoba.point(RowOf(odoba, "Grimtusk"))
    local wraps
    for _, line in ipairs(odoba.tooltip.lines) do if Plain(line.text) == "Guild, Made Up Arena" then wraps = line.wrap end end
    odoba.point(nil)
    same(wraps, true, "of many of them, it takes more lines")
    same(Tip(odoba, RowOf(odoba, "Odoba")):match("^Odoba | [^|]+ | Rank: "), "Odoba | Orc Warrior | Rank: ",
        "nothing of the kind on his own")
    Fine(net, "the page")

    -- What changes is told to those who answered, and to nobody else.
    local from = #odoba.sent + 1
    odoba.points(300)
    Pass(net, 60)
    same(To(odoba, from, "HCF"), "Drozz, Kazgar, Velka", "a change: told to those who run the addon, Skarn and those "
        .. "without it nothing")
    same(Guild(odoba, from), "C", "the guild on its own channel")
    same(p.kaz.ns.char.people["Odoba Madeup"].points, 12600, "Kazgar has it")
    same(Strangers(net), "Ashka 1, Gorm 1", "nothing more to those without the addon")

    -- A stranger's whisper is not heard, nor answered.
    local zul = net.add("Zulgar", { total = 1500, class = "SHAMAN", race = "Troll", raceID = 8 }, false)
    net.login(zul)
    Pass(net, 20)
    from = #odoba.sent + 1
    zul.ns.Share.Send("WHISPER", "Odoba Madeup", zul.ns.Share.Card("H"))
    Pass(net, 5)
    same(odoba.ns.char.people["Zulgar Madeup"], nil, "a stranger's card: not kept")
    same(To(odoba, from, "HCFAQ"), "", "nor answered")

    -- Kazgar goes: nothing to him any more; he comes back and asks himself, and is answered.
    p.kaz = net.again(p.kaz, 300)
    Pass(net, 2)
    same(odoba.ns.Share.There()["Kazgar Madeup"], nil, "gone: the game told so")
    from = #odoba.sent + 1
    odoba.points(100)
    Pass(net, 60)
    same(To(odoba, from, "HCF"), "Drozz, Velka", "a change: not to Kazgar, offline")
    same(net.offline, 0, "no whisper to anyone offline")
    local function Online(name)
        for _, one in ipairs(odoba.ns.Share.List()) do if Plain(one.name) == name then return one.online end end
        return "not listed"
    end
    same(Online("Kazgar"), false, "on the page Guild: offline")
    odoba.fire("CLUB_MEMBERS_UPDATED", p.arena.id)
    Pass(net, 5)
    same(Online("Kazgar"), false, "the community's list read anew while he is away: still there, offline")
    from = #odoba.sent + 1
    net.login(p.kaz)
    Pass(net, 40)
    same(To(odoba, from, "H"), "", "Kazgar is back: not asked, he asks himself")
    same(To(odoba, from, "C"), "Kazgar", "and is answered")
    same(Online("Kazgar"), true, "online on the page again")
    odoba.fire("CLUB_MEMBERS_UPDATED", p.arena.id)
    Pass(net, 5)
    same(To(odoba, from, "H"), "", "the list read anew: he is not asked after all")
    same(p.kaz.ns.char.people["Odoba Madeup"].points, 12700, "his new card")
    same(To(odoba, from, "A"), "", "he knew him: his queues are told by Kazgar's own word as he came")
    -- Hexla, offline at his login, who plays without the addon, comes into the game: she would ask herself if she ran it.
    -- The community's list read anew has her asked no more than Kazgar.
    from = #odoba.sent + 1
    net.presence(p.arena, "Hexla Madeup", 1)
    Pass(net, 2)
    same(odoba.ns.Share.There()["Hexla Madeup"] ~= nil, true, "Hexla in the game now, as the game told")
    odoba.fire("CLUB_MEMBERS_UPDATED", p.arena.id)
    Pass(net, 5)
    same(To(odoba, from, "H"), "", "and not asked, the list read anew")
    Fine(net, "come and gone")

    -- A queue: Kazgar's alert reaches him, and Kazgar stands on his page Groups.
    p.kaz.queue(WARSONG)
    Pass(net, 6)
    same(Read.Alert(odoba), "Kazgar | queued for | Warsong Gulch | [Ask to join]", "a community member's queue: the alert")
    Open(odoba, "groups")
    same(Plain(Read.Groups(odoba)):find("Kazgar", 1, true) ~= nil, true, "and he stands on the page Groups")
    net.where(p.arena, "Gorm Madeup", WARSONG)
    Pass(net, 1)
    same(Plain(Read.Groups(odoba)):match("[^\n]+$"), "Gorm | In Warsong, In battle",
        "Gorm, who plays without the addon, in a battleground: last in the list, as one of the guild would be")
    local tone, hex, colored = odoba.ns.Share.Tone({ class = "WARRIOR" }), {}, nil
    same(tone ~= odoba.ns.Look.CREAM, true, "a warrior has a color of his own in the made-up game")
    for i = 1, 3 do hex[i] = ("%02x"):format(math.floor(tone[i] * 255 + 0.5)) end
    for _, row in ipairs(odoba.ns.Groups.Parts().rows) do
        if row.shown and row.name.text:find("Gorm", 1, true) then
            colored = row.name.text:find("|cff" .. table.concat(hex) .. "Gorm", 1, true)
        end
    end
    same(colored ~= nil, true, "in his class's color, a warrior's, as the game tells it")
    net.where(p.arena, "Gorm Madeup", "Orgrimmar")
    Pass(net, 1)
    same(Plain(Read.Groups(odoba)):find("Gorm", 1, true), nil, "and out of it again")
    Fine(net, "a queue")

    -- The news: Odoba's new rank to all who run the addon; Kazgar's, who is in no guild, to him. Once the cards of the
    -- queue have gone.
    Pass(net, 70)
    from = #odoba.sent + 1
    local said = #odoba.told
    RankUp(odoba, 10)
    Pass(net, 9)
    same(To(odoba, from, "E"), "Drozz, Kazgar, Velka", "his new rank: a word to each of the community and the friend")
    same(Guild(odoba, from):find("E", 1, true) ~= nil, true, "and to the guild")
    same(#odoba.told - said, 1, "one line in the guild's chat")
    for _, w in ipairs({ p.kaz, p.velka, p.drozz }) do
        same(Read.Alert(w), "Odoba | reached | Champion (Rank 10) | [Grats]", "the card: " .. w.short)
    end
    Pass(net, 30)
    local told = #p.kaz.told
    RankUp(p.kaz, 8)
    Pass(net, 9)
    same(#p.kaz.told, told, "Kazgar, in no guild: no line in any chat")
    same(Read.Rise(odoba):match("^[^|]+") .. "| " .. Read.Alert(odoba), "Rank 10 Champion | none", "Odoba's own new rank has the screen "
        .. "to itself, until he closes it")
    odoba.ns.Rise.Close()
    Pass(net, 4)
    same(Read.Alert(odoba), "Kazgar | reached | Legionnaire (Rank 8) | [Grats]", "then Kazgar's card")
    Fine(net, "the news")
end

------------------------------------------------------------------ the community's box among the addon's settings

do
    local p = Setup()
    local net, odoba = p.net, p.odoba
    net.login(odoba)
    Pass(net, 40)
    Open(odoba, "settings")
    same(Group(odoba, "Communities"), "Communities: [Made Up Arena]", "a box for his WoW community, "
        .. "ticked; none for the Battle.net one nor the guild")
    same(Read.Addon(odoba):match("Sharing: .-\n(%a+)"), "Communities", "under the sharing")
    same(Group(odoba, "Sharing"), "Sharing: [My progress], [Post in guild chat], [Post guild wins], [Result emote]",
        "with its four")
    same(Told(odoba, "Made Up Arena"), "Made Up Arena | " .. odoba.ns.W.OWN_CLUB, "what it does, told on the stage")

    -- Off: those of it who run the addon, and are not reached otherwise, forget him; he hears nothing of them.
    local from = #odoba.sent + 1
    odoba.click(Box(odoba, "Made Up Arena"))
    Pass(net, 10)
    same(Group(odoba, "Communities"), "Communities: Made Up Arena", "the box off")
    same(odoba.env.KinetixPVPForeverDB.clubs and odoba.env.KinetixPVPForeverDB.clubs[tostring(p.arena.id)], false, "kept")
    same(To(odoba, from, "HCFAQ") .. " / " .. To(odoba, from, "F"), "Drozz, Kazgar / Drozz, Kazgar", "Kazgar and Drozz "
        .. "asked to forget him, and nothing else; not Velka, his friend, nor Grimtusk of the guild")
    same(Kept(p.kaz):find("Odoba", 1, true), nil, "Kazgar's addon has forgotten him")
    same(Listed(odoba), "Grimtusk, Odoba, Velka", "off his page: Kazgar and Drozz")
    same(odoba.ns.Share.From("Velka Madeup"), "Friend", "Velka still his friend")
    same(odoba.ns.Report.Words():match("Turned off: [^\n]+"), "Turned off: 1 community", "the report: how many, never which")
    from = #odoba.sent + 1
    p.kaz = net.again(p.kaz, 300)
    net.login(p.kaz)
    Pass(net, 40)
    same(To(odoba, from, "HCFAQ"), "", "Kazgar comes back and asks: not answered")
    same(odoba.ns.char.people["Kazgar Madeup"] ~= nil, true, "what was kept of him stays")
    same(Listed(odoba), "Grimtusk, Odoba, Velka", "off the page still")
    Fine(net, "the box off")

    -- On again: all of it in the game are asked again.
    from = #odoba.sent + 1
    net.strangers = {}
    odoba.click(Box(odoba, "Made Up Arena"))
    Pass(net, 40)
    same(Group(odoba, "Communities"), "Communities: [Made Up Arena]", "the box on")
    same(odoba.env.KinetixPVPForeverDB.clubs, nil, "nothing kept of it")
    same(To(odoba, from, "H"), "Ashka, Drozz, Gorm, Kazgar, Skarn", "asked again, all of them in the game")
    same(Order(odoba, from, "H"), "Drozz, Kazgar, Ashka, Gorm, Skarn", "those known to run the addon first")
    same(Listed(odoba), "Grimtusk, Odoba, Kazgar, Velka, Drozz", "back on his page")
    same(Kept(p.kaz):find("Odoba/club", 1, true) ~= nil, true, "and on Kazgar's")

    -- His sharing all off, and on: the community too.
    local share = Box(odoba, "My progress")
    from = #odoba.sent + 1
    odoba.click(share)
    Pass(net, 20)
    same(To(odoba, from, "F"), "Drozz, Kazgar, Velka", "sharing off: all who have his card forget him")
    same(Kept(p.kaz):find("Odoba", 1, true), nil, "Kazgar's too")
    from = #odoba.sent + 1
    net.member(p.arena, { name = "Ulgra Madeup", class = "DRUID" })
    Pass(net, 20)
    same(To(odoba, from, "H"), "", "sharing off: one who joins is not asked")
    from = #odoba.sent + 1
    odoba.click(share)
    Pass(net, 40)
    same(To(odoba, from, "H"), "Ashka, Drozz, Gorm, Kazgar, Skarn, Ulgra, Velka", "on again: all asked again, once")
    same(Kept(p.kaz):find("Odoba/club", 1, true) ~= nil, true, "Kazgar has him again")
    Fine(net, "the box")
end

------------------------------------------------------------------ the addon's first time, by a /reload

-- had: the game has the community's members already, as where he looked at its window before.
for _, had in ipairs({ false, true }) do
    local p = Setup(had and { clubsHad = { [9001] = {} } } or nil)      -- the first community's number
    local net, odoba = p.net, p.odoba
    same(p.arena.id, 9001, "the community meant")
    local how = had and ", the community looked at before" or ""
    net.login(odoba, true)
    Pass(net, 40)
    same(To(odoba, 1, "H"), ALL_ASKED, "the addon's first time, by a /reload: each of it asked, as at a login" .. how)
    same(Kept(odoba), "Drozz/club, Grimtusk/friend, Kazgar/club, Velka/friend", "who runs it kept" .. how)
    -- Loaded anew ten minutes after it: those who run it are asked, and no one else is whispered to again.
    odoba = net.again(odoba, 5)
    p.odoba = odoba
    odoba.ns.char.called = odoba.ns.char.called - 600
    net.strangers = {}
    net.login(odoba, true)
    Pass(net, 40)
    same(To(odoba, 1, "H"), "Drozz, Kazgar, Velka", "ten minutes on, after a reload: those who run it" .. how)
    same(Strangers(net), "", "nobody without it" .. how)
    Fine(net, "the first time by a reload" .. how)
end

------------------------------------------------------------------ who joins, the game's word late, held back

do
    local p = Setup({ clubsLate = true })
    local net, odoba = p.net, p.odoba
    -- The game tells of the communities only after the login's word to all.
    net.login(odoba)
    Pass(net, 20)
    same(To(odoba, 1, "H"), "Velka", "the communities not told of yet: only his friend asked")
    odoba.clubsLoaded()
    Pass(net, 30)
    same(To(odoba, 1, "H"), ALL_ASKED, "once they are: the community's members asked, each once")
    same(Kept(odoba), "Drozz/club, Grimtusk/friend, Kazgar/club, Velka/friend", "and kept as they answered")

    -- The next session, the game's word late again: those kept stay on the page meanwhile.
    odoba = net.again(odoba, 300)
    p.odoba = odoba
    net.login(odoba)
    Pass(net, 1)
    same(Listed(odoba), "Grimtusk, Odoba, Kazgar, Velka, Drozz", "before the game told of the communities: all kept on the page")
    odoba.clubsLoaded()
    Pass(net, 40)
    same(Listed(odoba), "Grimtusk, Odoba, Kazgar, Velka, Drozz", "and after")

    -- A /reload: those who run it are told, not asked; nobody of the community in the game then is asked, even as the game
    -- tells of it anew.
    odoba = net.again(odoba, 5, { clubsLate = false })
    p.odoba = odoba
    net.login(odoba, true)
    Pass(net, 20)
    odoba.fire("CLUB_MEMBERS_UPDATED", p.arena.id)
    Pass(net, 20)
    same(To(odoba, 1, "H"), "", "a /reload: nobody asked")
    same(To(odoba, 1, "C"), "Drozz, Kazgar, Velka", "those who run it told")

    -- One who runs the addon joins the community; one who does not.
    local ulgra = net.add("Ulgra", { total = 4000, class = "DRUID", race = "Tauren", raceID = 6 }, false)
    net.login(ulgra)
    Pass(net, 20)
    local from = #odoba.sent + 1
    net.strangers = {}
    net.join(p.arena, ulgra)
    Pass(net, 30)
    same(To(odoba, from, "H"), "Ulgra", "Ulgra joins: asked")
    same(odoba.ns.char.people["Ulgra Madeup"] and odoba.ns.char.people["Ulgra Madeup"].via, "club", "and kept")
    same(Kept(ulgra):find("Odoba/club", 1, true) ~= nil, true, "Ulgra has him too")
    net.member(p.arena, { name = "Nobody Madeup", class = "PRIEST" })
    Pass(net, 30)
    same(Strangers(net), "Ashka 1, Gorm 1, Nobody 6", "Nobody joins: asked once by each of the six in the game who run it; "
        .. "Gorm and Ashka once by Ulgra as he joined")
    same(net.offline, 0, "no whisper to anyone offline")
    -- In a queue, he leaves it: nobody of it is whispered to any more as a member, and his queue is gone from the page at once.
    ulgra.queue(WARSONG)
    Pass(net, 6)
    Open(odoba, "groups")
    same(Plain(Read.Groups(odoba)):find("Ulgra", 1, true) ~= nil, true, "Ulgra queued: on the page Groups")
    net.leave(p.arena, "Ulgra Madeup")
    Pass(net, 1)
    same(Plain(Read.Groups(odoba)):find("Ulgra", 1, true), nil, "Ulgra has left: his queue gone from the page at once")
    Pass(net, 4)
    same(odoba.ns.Share.From("Ulgra Madeup"), nil, "Ulgra has left: from nowhere")
    same(Listed(odoba):find("Ulgra", 1, true), nil, "and off the page")

    -- The chat held back: nothing asked of the communities then, and what the game told meanwhile is asked once it is not.
    odoba.game.lockdown = true
    net.presence(p.arena, "Gorm Madeup", 3)
    Pass(net, 2)
    Listed(odoba)
    same(odoba.clubHeld, nil, "nothing asked of the communities while the chat is held back")
    odoba.game.lockdown = false
    Pass(net, 1)
    same(odoba.ns.Share.There()["Gorm Madeup"], nil, "afterwards: Gorm offline, as the game told meanwhile")
    Fine(net, "late, joined, held back")
end

------------------------------------------------------------------ a large community: a whisper a second, queues ahead

do
    local net = Network()
    local odoba = net.add("Odoba", { total = 11210, class = "WARRIOR", raceID = 2 })
    local grim = net.add("Grimtusk", { total = 14100, class = "ROGUE", race = "Orc", raceID = 2 })
    local many = {}
    for i = 1, 40 do many[i] = { name = ("Grunt%s Madeup"):format(string.char(96 + (i - 1) % 26 + 1) .. (i > 26 and "x" or "")) } end
    local horde = net.club("Made Up Horde", { odoba, grim }, many, nil, true)
    net.login(grim)
    Pass(net, 60)
    net.strangers = {}
    net.login(odoba)
    Pass(net, 14)
    -- The last of them by name goes before his turn comes: none to him.
    net.presence(horde, "Gruntz Madeup", 3)
    local before = #odoba.sent
    odoba.queue(WARSONG)
    local at, alert
    for i = 1, 60 do
        Pass(net, 0.5)
        for j = before + 1, #odoba.sent do
            if not at and odoba.sent[j].how == "GUILD" and odoba.sent[j].text:find("^[AQJ]") then at = i * 0.5 end
        end
        if Read.Alert(grim) ~= "none" then alert = alert or Read.Alert(grim) end
    end
    same(at and at <= 6, true, "his queue told within six seconds, ahead of the whispers still waiting (" .. tostring(at) .. ")")
    same(alert and Plain(alert), "Odoba | queued for | Warsong Gulch | [Ask to join]", "Grimtusk's alert")
    Pass(net, 40)
    local once, n = true, 0
    for _, times in pairs(net.strangers) do
        n = n + 1
        once = once and times == 1
    end
    same(n .. " " .. tostring(once), "39 true",
        "each of the thirty-nine still in the game asked once, their names written as the game writes them")
    same(net.offline, 0, "no whisper to anyone offline: not to Gruntz, gone before his turn")
    local first, last
    for _, its in ipairs(odoba.sent) do
        if its.how == "WHISPER" and its.text:sub(1, 1) == "H" then
            first, last = first or its.at, its.at
        end
    end
    same(last - first >= 38 * 1.2 - 0.01, true, "a whisper a little over a second apart: " .. (last - first) .. " seconds")
    same(#odoba.refused, 0, "none refused as too many")
    Fine(net, "a large community")
end

-- Where the game does not tell a member's side, his race does; where neither does, in a community open to both sides he is
-- left out, in one of a single side he is taken as of it.
do
    local net = Network()
    local odoba = net.add("Odoba", { total = 12300, class = "WARRIOR", raceID = 2 })
    local both = net.club("Made Up Both", { odoba }, { { name = "Hexla Madeup", faction = false, race = 1 },
        { name = "Brugg Madeup", faction = false, race = 2 }, { name = "Ashka Madeup", faction = false, race = false } })
    both.both = true
    net.club("Made Up Arena", { odoba }, { { name = "Gorm Madeup", faction = false, race = false },
        { name = "Mortis Madeup", presence = 5 }, { name = "Zulgar Madeup", missing = true },
        { name = "Ulgra Madeup", noname = true } })
    net.login(odoba)
    Pass(net, 30)
    same(To(odoba, 1, "H"), "Brugg, Gorm, Mortis", "asked: Brugg, an orc; Gorm, of a community of one side; Mortis, busy; "
        .. "not Hexla, a human, nor Ashka, of either side, nor Zulgar, of whom the game tells nothing, nor one it gives no "
        .. "name")
    same(net.offline, 0, "no whisper the game could not carry")
    Fine(net, "sides")
end

-- A Battle.net friend in the community, who runs the addon: reached through Battle.net alone, never whispered as one of it;
-- where he is from tells both, and he stands on the page once.
do
    local net = Network()
    local odoba = net.add("Odoba", { total = 12300, class = "WARRIOR", raceID = 2 })
    local thrall = net.add("Thrallin", { total = 1000, class = "SHAMAN", race = "Orc", raceID = 2 }, false)
    net.bnet(odoba, thrall)
    net.club("Made Up Arena", { odoba, thrall })
    net.login(thrall)
    Pass(net, 40)
    net.login(odoba)
    Pass(net, 40)
    local function BN(from, kinds)
        local many = 0
        for i = from, #odoba.sent do
            local its = odoba.sent[i]
            if its.how == "BN" and kinds:find(its.text:sub(1, 1), 1, true) then many = many + 1 end
        end
        return many
    end
    same(To(odoba, 1, "HCFAQ"), "", "never whispered")
    same(BN(1, "H") > 0, true, "asked through Battle.net")
    same(odoba.ns.Share.From("Thrallin Madeup"), "Made Up Arena, Friend", "from both")
    same(select(2, Listed(odoba):gsub("Thrallin", "")), 1, "on the page once")
    local from = #odoba.sent + 1
    odoba.points(100)
    Pass(net, 60)
    same(To(odoba, from, "C") .. "|" .. tostring(BN(from, "C") > 0), "|true", "a change: through Battle.net alone")
    Fine(net, "a Battle.net friend in it")
end

-- However many communities he is in, all of the addon's settings are there, in view or scrolled to, and nothing stands over
-- anything on the way: in one there is room for all of them, in more they scroll under a bar.
local function InClubs(many, first)
    local w = World(addonDir, { game = {} }).load()
    local clubs = {}
    for i = 1, many do clubs[i] = { id = first + i, name = "Made Up " .. i, members = {} } end
    w.game.clubs = clubs
    w.ready()
    w.fire("INITIAL_CLUBS_LOADED")
    w.ns.char.tab = "settings"
    w.ns.Toggle()
    w.watch(1)
    return w
end
local function Wrong(w)
    local at = Places(w)
    return table.concat(at.wrong, ", ") .. table.concat(at.cut, ", ")
end
for _, many in ipairs({ 0, 1, 5, 20 }) do
    local w = InClubs(many, 9100)
    local how = " (in " .. many .. ")"
    local parts = w.ns.Settings.Parts()
    local pane = parts.pane
    local _, boxes = (Group(w, "Communities") or ""):gsub("%[Made Up %d+%]", "")
    same(boxes, many, "a ticked box for each" .. how)
    same(tostring(pane.line:IsVisible()) .. " " .. tostring(pane.knob:IsVisible()), many > 0 and "true true" or "false false",
        "a bar where they scroll, else none" .. how)
    -- From the top on, a little at a time: which of them, and of the words over the groups, have been in view whole.
    local seen, wrong, steps = {}, "", 0
    repeat
        local at, before = Places(w), pane.offset
        local view = at.Rect(pane.scroll)
        wrong = wrong .. Wrong(w)
        for _, list in ipairs({ parts.own, parts.ownHeads }) do
            local above
            for _, piece in ipairs(list) do
                if piece.shown then
                    local its = at.Rect(piece)
                    if its[2] >= view[2] - 0.01 and its[4] <= view[4] + 0.01 then seen[piece] = true end
                    if above and its[2] < above[4] - 0.01 then wrong = wrong .. " one over the next" end
                    above = its
                end
            end
        end
        steps = steps + 1
        pane.Move(9)
    until pane.offset == before or steps > 200
    local rows, heads, missed = 0, 0, {}
    for _, row in ipairs(parts.own) do
        if row.shown then
            rows = rows + 1
            if not seen[row] then missed[#missed + 1] = row.name.text end
        end
    end
    for _, head in ipairs(parts.ownHeads) do
        if head.shown then
            heads = heads + 1
            if not seen[head] then missed[#missed + 1] = head.text end
        end
    end
    same(wrong, "", "nothing over anything, nothing cut, wherever it is scrolled to" .. how)
    same(rows .. " " .. heads .. " " .. table.concat(missed, ", "), 14 + many .. (many > 0 and " 4 " or " 3 "),
        "each of them came into view" .. how)
    same(steps > 1, many > 0, "scrolled where they do not all fit" .. how)
    same(Group(w, "Group alerts"), "Group alerts: [Warsong], [Arathi], [Alterac], [Darkspear], [World PVP], [Sound]", "the last group there" .. how)
    same(#w.errors, 0, "nothing red" .. how)
end

-- What scrolls stays where it is as a box is ticked, and starts anew with the window; the game's settings beside it do not
-- move, nor do the profiles, the sizes and the foot.
do
    local w = InClubs(20, 9100)
    local parts = w.ns.Settings.Parts()
    local pane = parts.pane
    local function Beside()
        local at, words = Places(w), {}
        for _, list in ipairs({ parts.rows, parts.heads, { parts.addon, parts.version, parts.size, parts.report } }) do
            for _, piece in ipairs(list) do if piece.shown then words[#words + 1] = table.concat(at.Rect(piece), " ") end end
        end
        return table.concat(words, ", ")
    end
    local before = Beside()
    pane.scroll.scripts.OnMouseWheel(pane.scroll, -1)
    local turn = pane.offset
    check(turn >= 2 * 24 and turn <= 4 * 24, "a turn of the wheel: about three rows: " .. turn)
    same(Beside(), before, "all else stays where it is")
    pane.Move(1000)
    local at = pane.offset
    check(at > turn, "further down there is more: " .. at)
    w.click(Box(w, "Made Up 12"))
    same(pane.offset, at, "a box ticked: the list stays where it was")
    local list = Group(w, "Communities")
    same(list:find("Made Up 12", 1, true) ~= nil and not list:find("[Made Up 12]", 1, true), true, "and that one is off")
    local places = Places(w)
    local line, right = places.Rect(pane.line), 0
    for _, row in ipairs(parts.own) do if row.shown then right = math.max(right, places.Rect(row)[3]) end end
    check(line[1] >= right and line[1] - right <= 3 and line[3] <= w.ns.Look.WIDE - w.ns.Look.RIM,
        ("the bar right beside the rows, inside the window: %g to %g, the rows end at %g"):format(line[1], line[3], right))
    w.ns.char.tab = "people"
    w.ns.Redraw()
    same(tostring(pane.scroll:IsVisible()) .. " " .. tostring(pane.line:IsVisible()), "false false", "another page: nothing of it there")
    w.ns.char.tab = "settings"
    w.ns.Redraw()
    same(pane.offset, at, "another page and back: where it was")
    w.ns.Toggle()
    w.ns.char.tab = "settings"
    w.ns.Toggle()
    same(pane.offset, 0, "the window shut and opened again: from the top")
    same(#w.errors, 0, "nothing red")

    -- As a click on "Alerts off" of the page Groups opens it: the box that is explained is in view.
    w.ns.Page("groups")
    pane.Set(pane.height, 0)
    w.ns.Settings.Pick(w.ns.Game.FIELDS[1])
    w.ns.Page("settings")
    for _, row in ipairs(parts.own) do
        if row.key == w.ns.Game.FIELDS[1] then
            local box, view = Places(w).Rect(row), Places(w).Rect(pane.scroll)
            same(box[2] >= view[2] and box[4] <= view[4], true, "the box explained as the page opens is in view, not at " .. box[2]
                .. " of " .. view[4])
        end
    end

    -- Out of all of them: their boxes are gone, and with them the bar.
    local all = w.game.clubs
    pane.Move(1000)
    w.game.clubs = {}
    for _, club in ipairs(all) do w.fire("CLUB_REMOVED", club.id) end
    w.pass(2)
    w.ns.Redraw()
    local many = 0
    for _, row in ipairs(parts.own) do many = many + (row.shown and 1 or 0) end
    same(tostring(Group(w, "Communities")) .. ", " .. many .. " " .. pane.offset .. " " .. tostring(pane.line:IsVisible()),
        "nil, 14 0 false", "none left of the twenty: fourteen rows, no bar")
    same(Wrong(w), "", "and nothing over anything")
    w.game.clubs = all

    -- After a /reload: the one turned off is still off.
    w = w.again(nil, 5)
    w.enter(nil, true)
    w.pass(1)
    w.ns.char.tab = "settings"
    w.ns.Toggle()
    list = Group(w, "Communities") or ""
    same(list:find("Made Up 12", 1, true) ~= nil and not list:find("[Made Up 12]", 1, true), true,
        "after a /reload: still there, still off")
    same(select(2, list:gsub("%[Made Up %d+%]", "")), 19, "the others on")
    same(#w.errors, 0, "nothing red after it")
end

-- All rows of the page are of one height, in a community or not; without one there is room for all of them without a bar.
do
    local function High(w)
        local parts, high, other = w.ns.Settings.Parts(), nil, false
        for _, list in ipairs({ parts.rows, parts.own }) do
            for _, row in ipairs(list) do
                if row.shown then
                    high, other = high or row.height, other or high ~= nil and row.height ~= high
                end
            end
        end
        return high .. (other and " and others" or "") .. " " .. tostring(parts.pane.line:IsVisible())
    end
    same(High(InClubs(0, 9200)), "21 false", "in none: all rows alike, no bar")
    same(High(InClubs(1, 9200)), "21 true", "in one: the same, and a bar")
end

------------------------------------------------------------------ the members the game has only once it was asked for them

-- Asked for once at the login, those of the communities he did not leave out; of one taken in again and of one he has just
-- joined as he does. After a reload the game has them still.
do
    local p = Setup()
    local net, odoba = p.net, p.odoba
    local horde = net.club("Made Up Horde", { odoba })
    odoba.env.KinetixPVPForeverDB.clubs = { [tostring(horde.id)] = false }
    net.login(odoba)
    Pass(net, 5)
    same(#odoba.focused, 0, "not before the addon has settled")
    Pass(net, 60)
    same(table.concat(odoba.focused, ", "), "Made Up Arena", "the one community he has not left out is asked for, once; not the "
        .. "Battle.net one nor the guild")
    odoba.ns.Share.Club(tostring(horde.id), true)
    Pass(net, 5)
    same(table.concat(odoba.focused, ", "), "Made Up Arena, Made Up Horde", "taken in again: asked for then")
    local new = net.club("Made Up Both", { p.kaz })
    net.join(new, odoba)
    Pass(net, 5)
    same(table.concat(odoba.focused, ", "), "Made Up Arena, Made Up Horde, Made Up Both", "one he has just joined, too")
    odoba = net.again(odoba, 5)
    net.login(odoba, true)
    Pass(net, 30)
    same(#odoba.focused, 0, "after a reload the game has them all: nothing to ask")
    same(odoba.clubHeld, nil, "nothing asked of them while the chat was held back")
    Fine(net, "the members asked for")
end

-- The game tells nothing of who of them comes and goes (nobodyComes), as may be: who is heard is in the game, and one a
-- whisper did not reach is not, until he is heard again. The game's line for such a whisper is kept out of the chat, once for
-- each; one for a whisper of the player's own is not. away: the whisper is refused instead (tellsAway).
for _, away in ipairs({ false, true }) do
    local p = Setup({ nobodyComes = true, tellsAway = away })
    local net, odoba = p.net, p.odoba
    local how = away and " (refused)" or ""
    net.login(odoba)
    Pass(net, 40)
    same(Kept(odoba), "Drozz/club, Grimtusk/friend, Kazgar/club, Velka/friend", "the login as ever" .. how)
    -- Kazgar goes. Nothing tells of it: one whisper is lost on him, then no more.
    p.kaz = net.again(p.kaz, 300)
    Pass(net, 2)
    same(odoba.ns.Share.There()["Kazgar Madeup"] ~= nil, true, "gone, and nothing told of it" .. how)
    local from = #odoba.sent + 1
    odoba.points(100)
    Pass(net, 60)
    same(To(odoba, from, "HCF"), away and "Drozz, Velka" or "Drozz, Kazgar, Velka", "a change: told to those thought to be there" .. how)
    same(net.offline, away and 0 or 1, "one of them is not" .. how)
    same(odoba.ns.Share.There()["Kazgar Madeup"], nil, "known by now" .. how)
    same(#odoba.chat, 0, "and nothing of it in the chat" .. how)
    from = #odoba.sent + 1
    odoba.points(100)
    Pass(net, 60)
    odoba.queue(WARSONG)
    Pass(net, 10)
    same(To(odoba, from, "HCFAQ"), "Drozz x2, Velka x2", "nothing more to him" .. how)
    -- The community told of anew says of him what it said at first: he is gone all the same.
    odoba.fire("CLUB_MEMBERS_UPDATED", p.arena.id)
    Pass(net, 2)
    same(odoba.ns.Share.There()["Kazgar Madeup"], nil, "still gone, whatever the game goes on saying" .. how)
    -- A line for a whisper of the player's own stays.
    odoba.system("No player named 'Kazgar Madeup' is currently playing.")
    same(table.concat(odoba.chat, " "), "No player named 'Kazgar' is currently playing.", "his own whisper's line is shown" .. how)
    odoba.system("Somebody has come online.")
    same(#odoba.chat, 2, "and any other of the game's lines" .. how)
    -- He comes back, asks, is answered, and is told what changes again.
    net.login(p.kaz)
    Pass(net, 40)
    same(odoba.ns.Share.There()["Kazgar Madeup"] ~= nil, true, "heard: he is in the game" .. how)
    from = #odoba.sent + 1
    odoba.points(100)
    Pass(net, 60)
    same(To(odoba, from, "HCF"), "Drozz, Kazgar, Velka", "and told of the change" .. how)
    same(p.kaz.ns.char.people["Odoba Madeup"].points, odoba.game.total, "he has it" .. how)
    same(#odoba.chat, 2, "no line more" .. how)
    Fine(net, "nobody comes nor goes" .. how)
end

-- The line right after a whisper of the addon's: one is its, the next is not.
do
    local p = Setup({ nobodyComes = true })
    local net, odoba = p.net, p.odoba
    net.login(odoba)
    Pass(net, 40)
    net.again(p.kaz, 300)
    Pass(net, 2)
    odoba.ns.Share.Send("WHISPER", "Kazgar Madeup", "C1;;WARLOCK;;;;;")
    Pass(net, 1)
    same(net.offline .. " " .. #odoba.chat, "1 0", "one who has gone whispered to: nothing in the chat")
    odoba.system("No player named 'Kazgar Madeup' is currently playing.")
    same(#odoba.chat, 1, "a second line about him, for a whisper of the player's own: shown")
    odoba.ns.Share.Send("WHISPER", "Kazgar Madeup", "C1;;WARLOCK;;;;;")
    Pass(net, 1)
    same(net.offline .. " " .. #odoba.chat, "1 1", "one more of the addon's: not sent")
    Pass(net, 6)
    odoba.system("No player named 'Kazgar Madeup' is currently playing.")
    same(#odoba.chat, 2, "one long after it: shown")
    Fine(net, "the lines")
end

-- Into the world in the middle of a match, the chat held back: the communities are asked once he is out of it. And who came
-- into the game while he was in one, and could not reach him, is asked then.
do
    local p = Setup({ clubsLate = false })
    local net, odoba = p.net, p.odoba
    odoba.queue(WARSONG, "active")
    odoba.game.lockdown = true
    net.login(odoba)
    Pass(net, 200)
    same(#odoba.focused .. " " .. #odoba.sent, "0 0", "in a match: nothing asked, nothing told")
    odoba.game.lockdown = false
    odoba.leaves()
    Pass(net, 60)
    same(To(odoba, 1, "H"), ALL_ASKED, "out of it: each of the community asked once")
    same(Kept(odoba), "Drozz/club, Grimtusk/friend, Kazgar/club, Velka/friend", "and those who run the addon have answered")
    -- In the next match he hears nothing at all; Kazgar comes back in it, with more Rank Points.
    p.kaz = net.again(p.kaz, 300, { total = 9500 })
    Pass(net, 5)
    odoba.queue(WARSONG, "active")
    odoba.game.lockdown = true
    local fire = odoba.fire
    odoba.fire = function(event, ...)
        if event == "CHAT_MSG_ADDON" and odoba.game.lockdown then return end
        return fire(event, ...)
    end
    Pass(net, 10)
    net.login(p.kaz)
    Pass(net, 100)
    same(odoba.ns.char.people["Kazgar Madeup"].points, 9000, "nothing of it reached him in there")
    odoba.game.lockdown = false
    odoba.leaves()
    Pass(net, 60)
    same(odoba.ns.char.people["Kazgar Madeup"].points, 9500, "asked as he came out")
    same(odoba.clubHeld, nil, "nothing asked of the communities while the chat was held back")
    Fine(net, "in a match")
end

-- One of a community who is in a queue as the player logs in: there from the first, on every day.
do
    local net = Network()
    local odoba = net.add("Odoba", { total = 11210, class = "WARRIOR", raceID = 2 }, false)
    local kazgar = net.add("Kazgar", { total = 9000, class = "WARLOCK", raceID = 2 }, false)
    net.club("Made Up Many", { odoba, kazgar })
    net.login(kazgar)
    Pass(net, 20)
    kazgar.queue(WARSONG)
    Pass(net, 5)
    for day = 1, 3 do
        net.login(odoba)
        Pass(net, 60)
        odoba.ns.Page("groups")
        same((Plain(Read.Groups(odoba)):match("\n(.*)") or "nobody"):gsub("%d+ min", "so long"),
            "Kazgar, Orc Warlock | Warsong Gulch, Queued so long, 1 of 10 | [Ask to join]", "in the queue, at login " .. day)
        same(To(odoba, 1, "H") .. " / " .. To(odoba, 1, "A"), "Kazgar / Kazgar", "asked for his card and his queues, once each")
        odoba = net.again(odoba, 300)
    end
    Fine(net, "in a queue at every login")
end

-- Members the game tells of one by one, by the hundred: the list is read once for all of them, and each new one is asked.
do
    local net = Network()
    local odoba = net.add("Odoba", { total = 11210, class = "WARRIOR", raceID = 2 }, false)
    local club = net.club("Made Up Many", { odoba })
    net.login(odoba)
    Pass(net, 40)
    local many, get = 0, odoba.env.C_Club.GetClubMembers
    odoba.env.C_Club.GetClubMembers = function(id)
        many = many + 1
        return get(id)
    end
    for i = 1, 3 do net.member(club, { name = "New" .. string.char(96 + i) .. " Elsewhere", presence = 1 }) end
    for i = 1, 200 do odoba.fire("CLUB_MEMBER_ADDED", club.id, i) end
    Pass(net, 1)
    check(many >= 1 and many <= 2, "two hundred told of in a moment: read together, " .. many)
    Pass(net, 20)
    same(To(odoba, 1, "H"), "Newa Elsewhere, Newb Elsewhere, Newc Elsewhere", "the new ones asked")
    Fine(net, "told of one by one")
end

-- What the game tells of one's coming while the chat is held back counts after that, over a whisper that found no one before;
-- what else it tells of him does not.
for _, comes in ipairs({ true, false }) do
    local p = Setup({ tellsAway = true, nobodyComes = not comes })
    local net, odoba = p.net, p.odoba
    net.login(odoba)
    Pass(net, 40)
    p.kaz.online = false
    odoba.ns.Share.Send("WHISPER", "Kazgar Madeup", "C1;;WARLOCK;;;;;")
    Pass(net, 2)
    same(odoba.ns.Share.There()["Kazgar Madeup"], nil, "a whisper found no one")
    odoba.game.lockdown = true
    if comes then net.presence(p.arena, "Kazgar Madeup", 1) else net.where(p.arena, "Kazgar Madeup", "Durotar") end
    Pass(net, 5)
    odoba.game.lockdown = false
    Pass(net, 5)
    same(odoba.ns.Share.There()["Kazgar Madeup"] ~= nil, comes, comes and "he came: the game's word" or "where he is, is no word of it")
end

-- In the guild and in a community of his: gone by the guild's list, whatever the community last said of him.
do
    local p = Setup({ nobodyComes = true })
    local net, odoba = p.net, p.odoba
    net.login(odoba)
    Pass(net, 40)
    same(odoba.ns.Share.There()["Grimtusk Madeup"] ~= nil, true, "Grimtusk is in the game")
    net.logout(p.grim)
    Pass(net, 5)
    same(odoba.ns.Share.There()["Grimtusk Madeup"], nil, "gone, by the guild's list")
    for _, group in ipairs((odoba.ns.Queue.Groups())) do
        check(group.leader ~= "Grimtusk Madeup", "and no one to invite among those online")
    end
    Fine(net, "gone from the guild")
end

-- A community open to both sides: under the pointer, whom of it this reaches.
do
    local net = Network()
    local odoba = net.add("Odoba", { total = 12300, class = "WARRIOR", raceID = 2 })
    net.club("Made Up Both", { odoba }).both = true
    net.club("Made Up Horde", { odoba })
    net.login(odoba)
    Pass(net, 20)
    Open(odoba, "settings")
    local tips = {}
    for _, row in ipairs(odoba.ns.Settings.Parts().own) do
        if row.shown and row.name.text:find("^Made Up") then tips[#tips + 1] = Told(odoba, row.name.text) end
    end
    same(table.concat(tips, " || "), "Made Up Both | " .. odoba.ns.W.OWN_CLUB .. " | Horde members only. || Made Up Horde | "
        .. odoba.ns.W.OWN_CLUB, "his side's members alone")
    Fine(net, "both sides")
end

-- A player in no community: no group of boxes for them.
do
    local w = World(addonDir, { game = {} }).load()
    w.ready()
    local keys = {}
    for _, group in ipairs(w.ns.Own.Groups()) do keys[#keys + 1] = group.key end
    same(table.concat(keys, " "), "window sharing calls", "in no community: no group for them")
    same(#w.errors, 0, "nothing red")
end

print(("pvp clubs: %s (%d checks)"):format(failed == 0 and "ok" or failed .. " FAILED", count))
if failed > 0 then os.exit(1) end
