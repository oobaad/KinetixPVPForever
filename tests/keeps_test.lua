-- Tests what must not get lost on the way between several who run the addon: a friend who is in the guild as well, where only
-- the friends are told; what waits to go out as a switch is turned; what a group is up for as its lead is handed over, and
-- whom it needs; a wish to join; a call for help over a reload. In each of these something did get lost up to 2.3.2.
-- usage: lua tests/keeps_test.lua [KinetixPVPForever [stop]]   (from the project folder)
local C = dofile("tests/company.lua")("pvp keeps")
local Pass, same, check, Fine = C.Pass, C.same, C.check, C.Fine

-- Who is up for something, as one sees it: "Odoba queue bg:489".
local function Up(w, pve)
    local words = {}
    for _, group in ipairs((w.ns.Queue.Groups(pve))) do
        local keys = {}
        for i, its in ipairs(group.fields) do keys[i] = its.key end
        if keys[1] then words[#words + 1] = group.leader .. " " .. group.state .. " " .. table.concat(keys, ",") end
    end
    return table.concat(words, " | ")
end
local function Knows(w, other) return w.ns.char.people[other.full] ~= nil end
local function Alert(w) return C.Plain(C.Read.Alert(w)) end
-- Odoba and Grimtusk are friends, too.
local function Friends(net) net.friends(net.worlds[1], net.worlds[2]) end

-- He shares with his friends, not with the guild: who is both sees him still, after the switch, after each reload and login
-- of his, with all that was known of him; the others of the guild do not.
do
    local net, odoba, grim, zul = C.Guild(Friends)
    C.Played(grim, 86400, 489, "won", "Odoba")
    C.Played(grim, 86000, 489, "won", "Odoba")
    grim.ns.char.people[odoba.full].mark = "kept"
    local function Did()
        local its = grim.ns.KnownPlayers.Of(odoba.full)
        return ("%s %s %s %s"):format(tostring(its.of), tostring(its.blows), tostring(its.damage), tostring(its.out))
    end
    local before = Did()
    same(before, "2 6 40000 nil", "what he did in their games")
    odoba.ns.Switches.Set("share:guild", false)
    Pass(net, 30)
    same(tostring(Knows(grim, odoba)) .. " " .. tostring(Knows(zul, odoba)), "true false", "his friend sees him still, Zulgar not")
    same(Did(), before, "and what he did stays")
    odoba.queue("Warsong Gulch")
    Pass(net, 6)
    same(Up(grim) .. " / " .. Up(zul), "Odoba queue bg:489 / ", "in a queue: the friend alone sees it")
    odoba.fire("PLAYER_ENTERING_WORLD", false, true)
    Pass(net, 30)
    same(Up(grim) .. " / " .. Up(zul), "Odoba queue bg:489 / ", "the same after he has loaded the interface anew")
    same(Did() .. " " .. tostring(Knows(grim, odoba)), before .. " true", "nothing of him is gone")
    same(grim.ns.char.people[odoba.full].mark, "kept", "what was known besides his card, too")
    -- A card alone: any other switch of what he shares tells the guild anew to forget him.
    odoba.ns.Switches.Set("tell:gear", false)
    Pass(net, 30)
    same(tostring(Knows(grim, odoba)) .. " " .. Up(grim), "true Odoba queue bg:489", "nor as he turns another switch")
    local new = net.again(odoba, 60)
    net.login(new)
    Pass(net, 60)
    same(tostring(Knows(grim, new)) .. " " .. tostring(Knows(zul, new)) .. " " .. Did(), "true false " .. before,
        "nor by a login of his")
    -- He shares with nobody of them any more: what was kept goes, out of sight at once, and for good a while later.
    new.ns.Switches.Set("share:friends", false)
    Pass(net, 30)
    same(Did() .. " " .. tostring(Knows(grim, new)), "nil nil nil true false", "with nobody: he is forgotten")
    local its = grim.ns.KnownPlayers.Of(new.full)
    check(its.was ~= nil, "kept out of sight for a moment")
    Pass(net, 1000)
    check(its.was == nil and its.name == new.full, "then nothing but his name is")
    Fine(net, "friends, not the guild")
end
-- The interface loaded anew meanwhile: it goes at the next look.
do
    local net, odoba, grim = C.Guild(Friends)
    C.Played(grim, 86400, 489, "won", "Odoba")
    odoba.ns.Switches.Set("share:guild", false)
    odoba.ns.Switches.Set("share:friends", false)
    Pass(net, 30)
    local new = net.again(grim, 2000)
    net.login(new)
    Pass(net, 20)
    local its = new.ns.KnownPlayers.Of(odoba.full)
    same(tostring(its.out) .. " " .. tostring(its.was) .. " " .. tostring(its.of), "true nil nil", "gone after a login, too")
    Fine(net, "forgotten over a login")
end

-- A switch turned while messages wait: nobody is left out.
do
    -- A large community, whose members are asked one after the other, among them one who runs the addon.
    local function Run(toggle)
        local net = C.Network()
        local odoba = net.add("Odoba", { total = 11210, class = "WARRIOR", raceID = 2 }, false)
        local zul = net.add("Zulgar", { total = 3000, class = "SHAMAN", raceID = 8 }, false)
        local others = {}
        for i = 1, 60 do others[i] = { name = ("A%s%s Nobody"):format(string.char(97 + i // 26), string.char(97 + i % 26)) } end
        net.club("Made Up Arena", { odoba, zul }, others)
        net.login(zul)
        Pass(net, 120)
        net.login(odoba)
        Pass(net, 30)
        if toggle then odoba.ns.Switches.Set("tell:gear", false) end
        Pass(net, 300)
        local many = 0
        for _ in pairs(net.strangers) do many = many + 1 end
        same(("%s %s %d"):format(tostring(Knows(odoba, zul)), tostring(Knows(zul, odoba)), many), "true true 60",
            toggle and "a switch turned as he asks: all are asked all the same" or "all of a community are asked")
        Fine(net, "a community asked")
    end
    Run(false)
    Run(true)
    -- What he is in a queue for, on its way to six friends.
    local net = C.Network()
    local odoba, pals = net.add("Odoba", { class = "WARRIOR", raceID = 2 }, false), {}
    for i, name in ipairs({ "Velka", "Skarn", "Hexla", "Moktar", "Brugg", "Ashka" }) do
        pals[i] = net.add(name, { class = "MAGE", raceID = 5 }, false)
        net.friends(odoba, pals[i])
    end
    for _, w in ipairs(net.worlds) do net.login(w) end
    Pass(net, 120)
    odoba.queue("Warsong Gulch")
    Pass(net, 4)
    odoba.ns.Switches.Set("tell:feats", false)
    Pass(net, 60)
    local words = {}
    for i, w in ipairs(pals) do words[i] = tostring(w.ns.Queue.State(odoba.full)) end
    same(table.concat(words, " "), "queue queue queue queue queue queue", "his queue reaches each of them")
    -- News and a wish to join are told but once: they go out all the same, where he still shares that with them.
    local function Waiting()
        local kinds = {}
        for _, its in ipairs(odoba.sent) do kinds[#kinds + 1] = its.text:sub(1, 1) end
        return table.concat(kinds)
    end
    odoba.game.lockdown = true
    odoba.ns.News.Out("r12")
    odoba.ns.Switches.Set("tell:gear", false)
    Pass(net, 5)
    odoba.game.lockdown = false
    local from = #Waiting()
    Pass(net, 60)
    local _, many = Waiting():sub(from + 1):gsub("E", "")
    same(many, 6, "his news go out all the same")
    odoba.game.lockdown = true
    odoba.ns.News.Out("r12")
    odoba.ns.Switches.Set("tell:rank", false)
    Pass(net, 5)
    odoba.game.lockdown = false
    from = #Waiting()
    Pass(net, 60)
    _, many = Waiting():sub(from + 1):gsub("E", "")
    same(many, 0, "but not what he does not share any more")
    Fine(net, "queues on their way")
end
-- Who of a community he left out is to forget him: all of them do, a second one left out right after it or not.
do
    local net = C.Network()
    local odoba, list = net.add("Odoba", { class = "WARRIOR", raceID = 2 }, false), {}
    for i, name in ipairs({ "Velka", "Skarn", "Hexla", "Moktar", "Brugg", "Ashka", "Drozz", "Ulgra" }) do
        list[i] = net.add(name, { class = "MAGE", raceID = 5 }, false)
    end
    local one, two = net.club("Made Up Arena", { odoba, table.unpack(list) }), net.club("Made Up Chat", { odoba })
    for _, w in ipairs(net.worlds) do net.login(w) end
    Pass(net, 200)
    odoba.ns.Switches.Set("club:" .. tostring(one.id), false)
    Pass(net, 3)
    odoba.ns.Switches.Set("club:" .. tostring(two.id), false)
    Pass(net, 60)
    local many = 0
    for _, w in ipairs(list) do many = many + (Knows(w, odoba) and 1 or 0) end
    same(many, 0, "a community left out: nobody has him any more")
    Fine(net, "a community left out")
end

-- What a group is up for goes on where its lead is handed over, not where he is in somebody else's.
do
    local net, odoba, grim, zul, mortis = C.Guild()
    net.group({ odoba, grim })
    Pass(net, 4)
    odoba.ns.Queue.Look("bg:489")
    odoba.ns.Queue.Look("run:797")
    Pass(net, 4)
    same(Up(zul) .. " / " .. Up(zul, true), "Odoba look bg:489 / Odoba look run:797", "two are up for both")
    net.group({ grim, odoba })
    Pass(net, 6)
    same(Up(zul) .. " / " .. Up(zul, true), "Grimtusk look bg:489 / Grimtusk look run:797", "the lead handed over: they still are")
    local new = net.reload(odoba)
    net.group({ new, grim })
    Pass(net, 15)
    same(Up(zul) .. " / " .. Up(zul, true), "Odoba look bg:489 / Odoba look run:797", "and handed back, over a reload")
    net.group({ grim })
    net.group({ new })
    Pass(net, 6)
    same(Up(zul), "Odoba look bg:489", "the other one leaves: he who said so is up for it still")
    net.group({ mortis, new })
    Pass(net, 6)
    same(Up(zul) .. " / " .. Up(zul, true), " / ", "in somebody else's group: it is over")
    -- He is one of a group and says so; he leaves it.
    net.group({ grim, new })
    Pass(net, 4)
    new.ns.Queue.Look("bg:489")
    Pass(net, 4)
    same(Up(zul), "Grimtusk look bg:489", "one of a group says it")
    net.group({ grim })
    net.group({ new })
    Pass(net, 6)
    same(Up(zul), "", "out of the group: it is over")
    Fine(net, "the lead handed over")
end

-- Whom a group needs: only who is new to it changes that.
do
    local net, odoba = C.Guild()
    local roles = {}
    odoba.env.UnitGroupRolesAssigned = function(unit)
        local one = unit ~= "player" and odoba.unit(unit)
        return one and roles[one.name] or "NONE"
    end
    local function Joins(names, raid, lead)
        local list = {}
        for name in names:gmatch("%S+") do list[#list + 1] = { name = name .. " Madeup", class = "WARRIOR" } end
        odoba.joins(list[1] and list or nil, raid, lead ~= false)
        Pass(net, 4)
    end
    local function Needs(role)
        if role then odoba.ns.DungeonGroups.Role(role) end
        return odoba.ns.Queue.Mine().roles
    end
    roles["Velka Madeup"], roles["Hexla Madeup"], roles["Skarn Madeup"] = "TANK", "HEALER", "DAMAGER"
    Joins("Velka Hexla", true)
    odoba.ns.Queue.Look("run:838")
    Pass(net, 4)
    Needs("T")
    same(Needs("H"), "TH", "a raid with a tank and a healer in it needs one more of each")
    Joins("Velka Hexla Skarn", true)
    same(Needs(), "TH", "one who does damage has come: it still does")
    roles["Moktar Madeup"] = "TANK"
    Joins("Velka Hexla Moktar", true)
    same(Needs(), "H", "a tank in his place: it needs no more of these")
    Joins("Velka Hexla Moktar Brugg", true)
    same(Needs(), "H", "of the next one the role is not known yet")
    roles["Brugg Madeup"] = "HEALER"
    odoba.fire("GROUP_ROSTER_UPDATE")
    Pass(net, 4)
    same(Needs(), "", "now it is: the healer")
    Joins("", false, false)
    Fine(net, "whom a group needs")
end

-- What stood in the game's group finder before he logged in is no news to him.
do
    local net, odoba, grim, zul = C.Guild()
    grim.game.listed = { 797, "Scholomance", 5 }
    net.group({ grim, zul })
    grim.fire("LFG_LIST_ACTIVE_ENTRY_UPDATE")
    Pass(net, 10)
    check(Alert(odoba):find("Scholomance", 1, true) ~= nil, "just listed: he is told of it: " .. Alert(odoba))
    odoba.ns.Switches.Set("room", false)
    Pass(net, 5400)
    local new = net.again(odoba, 2400)
    net.login(new)
    local seen = "none"
    for _ = 1, 60 do
        Pass(net, 1)
        if Alert(new) ~= "none" then seen = Alert(new) end
    end
    same(seen, "none", "two hours later he logs in: no card says they have just begun")
    same(Up(new, true), "Grimtusk look run:797", "but they are there")
    Fine(net, "listed before")
end

-- How many a group is whose leader does not run the addon: full is full.
do
    local net, odoba, grim, zul, mortis = C.Guild()
    local function Others(me, all, many)
        local list = { { name = "Boss Stranger", class = "WARRIOR", lead = true } }
        for _, w in ipairs(all) do
            if w ~= me then list[#list + 1] = { name = w.full, class = w.game.class, guid = w.game.guid } end
        end
        while #list < many - 1 do list[#list + 1] = { name = "S" .. string.char(97 + #list) .. " Stranger", class = "MAGE" } end
        return list
    end
    local function Of(name, pve)
        local group = odoba.ns.Queue.Group(name .. " Madeup", pve)
        local way, why = odoba.ns.Queue.Way(group)
        return ("%d %s"):format(group.many, tostring(way or why))
    end
    grim.joins(Others(grim, {}, 5), false, false)
    Pass(net, 10)
    same(Of("Grimtusk", true) .. ", " .. Of("Grimtusk"), "5 full, 5 ask", "a full party has room only for a battleground")
    local from = #grim.sent
    local all = { grim, zul, mortis }
    for many = 6, 25 do
        for _, w in ipairs(all) do w.joins(Others(w, all, many), false, true) end
        Pass(net, 5)
    end
    Pass(net, 70)
    same(Of("Grimtusk"):match("^%d+"), "25", "a raid that has come together one by one")
    local many = 0
    for i = from + 1, #grim.sent do many = many + (grim.sent[i].text:find("^Q") and 1 or 0) end
    check(many <= 4, "in less than three minutes it was told no more often than once in each: " .. many)
    for _, w in ipairs(all) do w.joins(nil, false, false) end
    Pass(net, 10)
    -- Where who leads runs the addon, he tells it, and the others do not.
    net.group({ grim, zul })
    Pass(net, 10)
    local last
    for _, its in ipairs(zul.sent) do last = its.text:find("^Q") and its.text or last end
    same(last, "Q1;60;;Grimtusk Madeup;;;", "one of a group whose leader tells it himself")
    Fine(net, "how many they are")
end

-- A wish to join is not lost because the game has just asked about somebody else.
do
    local function Run(who)
        local net, odoba, grim, zul = C.Guild()
        net.group({ odoba, zul })
        Pass(net, 5)
        odoba.ns.Queue.Look("bg:489")
        Pass(net, 5)
        if who then
            odoba.env.GetNextPendingInviteConfirmation = function() return 7 end
            odoba.env.GetInviteConfirmationInfo = function(invite)
                if invite == 7 and who ~= "nobody" then return 1, who, nil end
            end
            odoba.fire("GROUP_INVITE_CONFIRMATION")
        end
        Pass(net, 1)
        grim.ns.Queue.Act(grim.ns.Queue.Group(odoba.full))
        Pass(net, 4)
        local wants = table.concat(odoba.ns.Queue.Wants(odoba.ns.Queue.Mine()), ",")
        Fine(net, "asking to join")
        return (Alert(odoba):find("Grimtusk", 1, true) and "a card" or "no card") .. ", " .. C.Plain(wants)
    end
    same(Run(), "a card, Grimtusk", "he asks to join")
    same(Run("Boss Stranger"), "a card, Grimtusk", "somebody else asked the game's own way before")
    same(Run("Grimtusk Madeup"), "no card, Grimtusk", "he did himself: the game asks, and the page has him")
    same(Run("Grimtusk"), "no card, Grimtusk", "the same without his surname")
    same(Run("nobody"), "no card, Grimtusk", "of whom the game does not tell")
end

-- Asked whether he wants to group up while he is in a battleground, he is asked again as he comes out, whatever of it was
-- told before: as he goes in, that may not get out any more.
do
    for _, at_once in ipairs({ true, false }) do
        local net, odoba, grim = C.Guild()
        local fire = grim.fire
        grim.fire = function(event, ...)                -- nothing reaches him in there
            if event == "CHAT_MSG_ADDON" and grim.game.lockdown then return end
            return fire(event, ...)
        end
        grim.queue("Warsong Gulch")
        Pass(net, 70)
        grim.queue("Warsong Gulch", "confirm")
        Pass(net, 5)
        grim.game.lockdown = at_once
        grim.travel(489)
        net.zone(grim, "Warsong Gulch")
        grim.queue("Warsong Gulch", "active")
        Pass(net, 10)
        grim.game.lockdown = true
        odoba.queue("Warsong Gulch")
        Pass(net, 5)
        odoba.click(C.Card(odoba).chip)
        Pass(net, 200)
        grim.leaves()
        grim.travel(1446)
        net.zone(grim, nil)
        grim.game.lockdown = false
        Pass(net, 40)
        check(grim.ns.GroupUp.Parts().theirs[odoba.full] ~= nil, "asked again as he comes out: "
            .. (at_once and "that he went in was not told" or "told that he went in"))
        Fine(net, "out of a battleground")
    end
end

-- A call for help and a fight go on over a reload of the interface, on both sides; a login ends them.
do
    local net, odoba, grim = C.Guild()
    for _, w in ipairs(net.worlds) do w.travel(1446) end
    Pass(net, 10)
    for _ = 1, 5 do
        odoba.kill()
        Pass(net, 2)
    end
    odoba.ns.WorldFights.Call()
    Pass(net, 5)
    local new = net.reload(odoba)
    Pass(net, 12)
    check(new.ns.WorldFights.Called(), "he has just called, over a reload, too")
    local two = net.reload(grim)
    Pass(net, 12)
    check(two.ns.WorldFights.Calling(new.full) ~= nil, "and who heard it knows of it still")
    two.ns.WorldFights.Go(new.full)
    Pass(net, 6)
    same(C.Plain(table.concat((new.ns.WorldFights.Coming()), ",")) .. " " .. #new.invited .. " " .. two.ns.Queue.Mine().many,
        "Grimtusk 1 2", "on his way: invited, and together")
    new.kill()
    new.kill()
    Pass(net, 65)
    same(two.ns.WorldFights.Of(new.full).kills, 7, "the fight goes on where it was")
    local later = net.again(new, 5)
    net.login(later)
    Pass(net, 12)
    same(tostring(later.ns.WorldFights.Mine()) .. " " .. tostring(later.ns.WorldFights.Called()), "nil false", "a login ends both")
    Fine(net, "a call over a reload")
end
-- "On my way" is no wish to group up later: with no invitation nothing comes of it.
do
    local net, odoba, grim = C.Guild()
    for _, w in ipairs(net.worlds) do w.travel(1446) end
    Pass(net, 10)
    odoba.ns.Switches.Set("auto:invite", false)
    odoba.ns.WorldFights.Call()
    Pass(net, 5)
    grim.ns.WorldFights.Go(odoba.full)
    Pass(net, 60)
    same(#odoba.invited .. " " .. grim.ns.Queue.Mine().many, "0 1", "he comes, and was not invited")
    Pass(net, 600)
    grim.queue("Warsong Gulch", "active")
    Pass(net, 400)
    grim.leaves()
    local seen = "none"
    for _ = 1, 40 do
        Pass(net, 1)
        if Alert(odoba) ~= "none" then seen = Alert(odoba) end
    end
    local asked = 0
    for _, its in ipairs(grim.sent) do asked = asked + (its.text:find("^G") and 1 or 0) end
    same(asked .. " " .. seen, "0 none", "a battleground later: no word that he wants to group up")
    Fine(net, "on his way")
end

-- What waits in a dungeon goes out as he is out of it: at once where the game tells that the chat is free, and within seconds
-- where it does not; and it is nothing he has to ask for again.
for _, untold in ipairs({ false, true }) do
    local net, odoba, grim = C.Guild()
    Pass(net, 30)
    odoba.game.untold = untold
    odoba.dungeon(209, 500)
    Pass(net, 60)
    odoba.ns.Queue.Look("bg:489", odoba.ns.Queue.Mine())
    Pass(net, 30)
    same(Up(grim), "", "in there: nothing gets out")
    odoba.out()
    Pass(net, 3)
    if not untold then same(Up(grim), "Odoba look bg:489", "out: at once") end
    Pass(net, 6)
    same(Up(grim), "Odoba look bg:489", "out: soon, " .. (untold and "though the game told nothing" or "told"))
    Fine(net, "what waited in a dungeon")
end
-- His communities, as he logs in or loads the interface anew in a dungeon: nothing is asked of them in there, where the game
-- hides who they are, and all of them are known once he is out.
for _, reload in ipairs({ true, false }) do
    local net, odoba = C.Guild(function(net)
        net.add("Hexla", { total = 9000, class = "MAGE", raceID = 8 }, false)
        net.club("Made Up Horde", { net.worlds[1], net.worlds[5] })
    end)
    local hexla = net.worlds[5]
    Pass(net, 60)
    same(tostring(Knows(odoba, hexla)) .. " " .. tostring(Knows(hexla, odoba)), "true true", "of one community")
    odoba.dungeon(209, 500)
    Pass(net, 30)
    if reload then odoba = net.reload(odoba) else odoba = net.again(odoba, 60) end
    net.login(odoba, reload)
    Pass(net, 60)
    same(tostring(odoba.locked()) .. " " .. tostring(odoba.clubHeld), "true nil",
        "in there again, and nothing asked: " .. (reload and "a reload" or "a login"))
    odoba.ns.char.people[hexla.full], hexla.ns.char.people[odoba.full] = nil, nil
    odoba.out()
    Pass(net, 60)
    same(tostring(odoba.ns.Share.Tie(hexla.full)) .. " " .. tostring(Knows(odoba, hexla)) .. " " .. tostring(Knows(hexla, odoba)),
        "club true true", "out: known, " .. (reload and "after a reload" or "after a login"))
    Fine(net, "communities")
end

C.Done()
