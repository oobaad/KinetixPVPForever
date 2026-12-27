-- KinetixPVPForever's groups: who of the guild and among the friends is up for a battleground, as each player's addon tells it
-- and the others' hear and show it; the pages Groups and Look for a group, the alert at the top of the screen, and how two get
-- together. Several made-up games, each a player with the addon, and what goes between them (network.lua). Every name in it is
-- made up.
-- usage (from the project's folder): lua tests/groups_test.lua KinetixPVPForever [stop|-] [how many random plays: 12]
--   [other ones: 1, 2, ...]
local addonDir = arg[1] or "KinetixPVPForever"
local World = dofile("tests/madeup_game.lua")
local Net = dofile("tests/network.lua")(World, addonDir)
-- Everyone here tells the others a version before 1.1.0, as those do who have not updated yet: who plays alone too is not
-- asked by them, nor can they be. What there is between those who have, join_test.lua plays.
local function Network()
    local net = Net()
    local add, again = net.add, net.again
    local function Old(w)
        w.ns.VERSION = "1.0.0"
        return w
    end
    function net.add(...) return Old(add(...)) end
    function net.again(...) return Old(again(...)) end
    return net
end
local Places = dofile("tests/places.lua")
local Read = dofile("tests/read_cards.lua")
local Boxes = dofile("tests/boxes.lua")
local Seen, Turn = Read.Seen, Boxes.Turn

local count, failed = 0, 0
local function check(ok, what)
    count = count + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. what)
        if arg[2] == "stop" then os.exit(1) end
    end
end
-- Nearly everyone here has the surname Madeup: where a test does not write it, it is left out of what was got; and so it is
-- of what the page and a tooltip say.
local function Plain(words) return (words:gsub(" Madeup", "")) end
local function same(got, want, what)
    if type(got) == "string" and not tostring(want):find("Madeup", 1, true) then got = Plain(got) end
    check(got == want, ("%s: got [%s], wanted [%s]"):format(what, tostring(got), tostring(want)))
end

local WARSONG, ARATHI, ALTERAC, DARKSPEAR = "Warsong Gulch", "Arathi Basin", "Alterac Valley", "Darkspear Islands"
local TILES = { "Warsong", "Arathi", "Alterac", "Darkspear", "World PVP" }
local SETTLE, SHORT = 4, 14             -- a change has stood and gone round by then; an alert has gone by then
local SHARES_NOTHING = "You're not sharing this, so no one would see it. Turn that on in Settings."
local PACE = 60                         -- no two alerts come closer together

------------------------------------------------------------------ what the tests look at

local function Tip(w, piece)
    w.enterFrame(piece)
    local words = {}
    for i, line in ipairs(w.tooltip.shown and w.tooltip.lines or {}) do
        words[i] = line.text .. (line.right and ": " .. line.right or "")
    end
    w.leaveFrame(piece)
    return Plain(table.concat(words, " | "))
end
-- The page comes into view softly, the figure after it: the pictures of a second and a half, in no time of the game's.
local function Come(w)
    for _ = 1, 30 do
        for i = 1, #w.frames do
            local frame = w.frames[i]
            if frame.scripts.OnUpdate and frame:IsVisible() and frame ~= w.ns.Alerts.Parts().frame then
                frame.scripts.OnUpdate(frame, 0.05)
            end
        end
    end
end

-- The page Groups: what stands in its list, a line for each heading and each row, as if there were room for all of them; the
-- first row of somebody in it; and what stands at the left.
local function Groups(w) if not w.ns.IsOpen() or w.ns.InView() ~= "groups" then w.ns.Page("groups", "pvp") end end
local function List(w)
    Groups(w)
    return Plain(Seen.Whole(w))
end
local function First(w) return List(w):match("[^\n]+ / [^\n]+") or "none" end
-- The list with the surname Madeup where it stands.
local function Whole(w)
    Groups(w)
    return Seen.Whole(w)
end
local function Left(w)
    Groups(w)
    return Plain(Seen(w).Left())
end
local function Has(w, words, what)
    local list = List(w)
    check(list:find(words, 1, true) ~= nil, ("%s: %s"):format(what, list))
end
local function Lacks(w, words, what)
    local list = List(w)
    check(not list:find(words, 1, true), ("%s: %s"):format(what, list))
end
-- Somebody's row there: what takes the mouse at the name; the button in it, nil for none; and the button's words, "" for none.
-- A click on that button.
local BUTTON = 60                                   -- so far from the row's end it has a button, where it has one
local function Whose(w, name)
    Groups(w)
    local at = Seen.To(w, name)
    local rect = at.Rect(at.Row(name))
    return at, rect, (rect[2] + rect[4]) / 2
end
local function Row(w, name)
    local at, rect, middle = Whose(w, name)
    return at.At(rect[1] + 80, middle)
end
local function Chip(w, name)
    local at, rect, middle = Whose(w, name)
    local piece = at.At(rect[3] - BUTTON, middle)
    return piece ~= at.At(rect[1] + 80, middle) and piece or nil
end
local function Word(w, name)
    local at, rect = Whose(w, name)
    for _, p in ipairs(at.pieces) do
        local r = p.kind == 2 and p.seen and at.Rect(p.r)
        if r and r[1] > rect[3] - 2 * BUTTON and r[2] > rect[2] and r[4] < rect[4] then return p.r.text end
    end
    return ""
end
local function Press(w, name) return w.click(Chip(w, name)) end
-- How his row says under the pointer what he is up for, and since when: "Queued | Warsong Gulch: 5 min".
local function Up(w, name)
    local told = Tip(w, Row(w, name))
    return told:match("(Queued | .-) | Right") or told:match("(Looking for %a+ | .-) | Right") or "none"
end
-- The link that invites all of them, over those it is about: its words, "none" without it; a click on it; and what the pointer
-- is told on it.
local function All(w) return List(w):match("Invite all %(%d+%)") or "none" end
local function PressAll(w) return Seen(w).Click(All(w)) end
local function TipOfAll(w) return Tip(w, Seen(w).On(All(w))) end

-- The page Look for a group: the pictures of all he can be up for, those he is up for or in the queue for in [ ], those he can
-- not pick in ( ), then what stands at the left; a click on one of them, by its number, and whether it did something; and what
-- the pointer is told on one. Then he is on the page again on which he was.
local function Himself(w)
    w.ns.Go("look")
    local some = {}
    Seen.Each(w, function(row)
        for _, one in ipairs(row.frame.its) do
            some[#some + 1] = (one.lit and "[%s]" or one.shut and "(%s)" or "%s"):format(one.words)
        end
    end)
    local left = Plain(Seen(w).Left()):gsub("\n", " | ")
    w.ns.Back()
    return table.concat(some, ", ") .. " | " .. left
end
local function Pick(w, i)
    w.ns.Go("look")
    local done = w.click(Seen(w).On(TILES[i]))
    w.ns.Back()
    return done
end
local function TipOf(w, i)
    w.ns.Go("look")
    local words = Tip(w, Seen(w).On(TILES[i]))
    w.ns.Back()
    return words
end

-- Somebody picked on the page Guild, where whoever is up for nothing is to be found: what stands at the left there; button: a
-- click on it; or what the pointer is told on it. Then he is on the page again on which he was.
local function Of(w, name, button, tip)
    w.ns.Go("people", { pick = name .. (name:find(" ") and "" or " Madeup") })
    local at = Seen(w)
    local left = tip and Tip(w, at.On(button)) or Plain(at.Left()):gsub("\n", " | ")
    if button and not tip then at.Click(button) end
    w.ns.Back()
    return left
end

-- Everything on the page in its place, and whole; and in each row the emblem of the rank of who leads the group, or of the
-- highest of those inside a battleground; the ring of the class where there is no rank.
local function Stands(w, what, cut)
    Come(w)
    local at = Seen(w)
    same(table.concat(at.wrong, "; ") .. table.concat(at.cut, "; "), cut or "", "nothing out of place or cut: " .. what)
    if w.ns.InView() ~= "groups" then return end
    local ranks, classes = {}, {}
    for name, its in pairs(w.ns.char.people) do
        for _, called in ipairs({ name, name:match("^%S+") }) do
            ranks[called], classes[called] = its.rank or 0, its.class and its.class:lower()
        end
    end
    for _, row in ipairs(at.Rows()) do
        local names = row.words:gsub("^%d+ | ", ""):match("^(.-) / ")
        if names then
            local rank, first, rect, sign = 0, names:match("^[^,]+"), at.Rect(row.frame), "none"
            for name in names:gmatch("[^,]+") do rank = math.max(rank, ranks[name:match("^%s*(.-)$")] or 0) end
            for _, p in ipairs(at.pieces) do
                local r = p.kind == 1 and p.seen and at.Rect(p.r)
                if r and r[1] >= rect[1] and r[3] < rect[1] + 60 and r[2] >= rect[2] - 2 and r[4] <= rect[4] + 2 then
                    sign = Read.Art(p.r) or sign
                end
            end
            same(sign, rank > 0 and "Icon-" .. rank or classes[first] and "groupfinder-icon-class-" .. classes[first] or sign,
                names .. "'s sign, " .. what)
        end
    end
end
local function Card(w) return w.ns.Alerts and w.ns.Alerts.Parts().frame end
-- The emblem on the card: the rank of the art it shows; "none" where it shows none.
local function Emblem(w)
    local picture = Card(w) and Card(w).emblem
    if not (picture and picture.shown) then return "none" end
    for rank = 1, 14 do
        local art = w.env.C_Texture.GetAtlasInfo("UI-Character-Info-Honor-Icon-" .. rank)
        if art and art.file == picture.file and picture.coords and math.abs(picture.coords[1] - art.leftTexCoord) < 1e-6
            and math.abs(picture.coords[3] - art.topTexCoord) < 1e-6 then return rank end
    end
    return "another"
end
-- The color of the card's first line, as a list of three.
local function Tone(color) return ("%.3f %.3f %.3f"):format(color[1], color[2], color[3]) end
local function Number(w)
    local many = w.env.KinetixPVPForeverMinimapButton.many
    return many.shown and many.many.text or "none"
end
-- The messages one sent, from the last or that one on: how, to whom, and each without when a battleground's state began. What
-- goes out of his challenges (Challenges.lua) is none of them.
local function Told(w, from)
    local list, last = {}, #w.sent
    while not from and last > 1 and w.sent[last].text:sub(1, 1) == "T" do last = last - 1 end
    for i = from or last, #w.sent do
        local its = w.sent[i]
        if its and its.text:sub(1, 1) ~= "T" then
            list[#list + 1] = its.how .. (its.to and " " .. tostring(its.to) or "") .. " " .. its.text:gsub(":%d%d%d%d%d+", ":at")
        end
    end
    return table.concat(list, "\n")
end

-- So many seconds for all, with the pictures the alert is moved by; long ones in longer steps.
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

-- The cards that come in so many seconds, in their order: each as it first shows, apart by "||"; "" where none comes.
local function Cards(w, net, seconds)
    local seen, last = {}, Read.Alert(w)
    for _ = 1, seconds * 2 do
        Pass(net, 0.5)
        local now = Read.Alert(w)
        if now ~= last and now ~= "none" then seen[#seen + 1] = now end
        last = now
    end
    return table.concat(seen, " || ")
end

-- Until a card is in view, for so many seconds at most.
local function Until(w, net, seconds)
    for _ = 1, seconds * 2 do
        if Read.Alert(w) ~= "none" then return end
        Pass(net, 0.5)
    end
end

-- The guild of four: Odoba a warrior, Grimtusk a rogue, Zulgar a shaman, Mortis a mage; all in the world, each other's
-- cards told, Odoba's page Groups in view.
local function Guild(more)
    local net = Network()
    local odoba = net.add("Odoba", { total = 11210, class = "WARRIOR", raceID = 2 })
    local grim = net.add("Grimtusk", { total = 14100, class = "ROGUE", race = "Orc", raceID = 2 })
    local zul = net.add("Zulgar", { total = 1500, class = "SHAMAN", race = "Troll", raceID = 8 })
    local mortis = net.add("Mortis", { total = 0, class = "MAGE", race = "Scourge", raceID = 5 })
    if more then more(net, odoba, grim, zul, mortis) end
    for _, w in ipairs(net.worlds) do net.login(w) end
    Pass(net, 20)
    odoba.ns.Page("groups")
    return net, odoba, grim, zul, mortis
end
local function Fine(net, what)
    local many = 0
    for _, w in ipairs(net.worlds) do many = many + #w.blocked + #w.errors end
    same(many, 0, "nothing forbidden, nothing red: " .. what)
end

------------------------------------------------------------------ on the Summary, how many are up

-- On the picture of each battleground, and of World PVP, stands how many are up for it whom he can get together with, a group
-- once; under the pointer who they are. None for those who are online alone.
do
    local net, odoba, grim, zul, mortis = Guild()
    local function Numbers(w)
        w.ns.Page("summary")
        Stands(w, "the Summary")
        local words = {}
        for line in Seen.Whole(w):gmatch("[^\n]+") do
            local many, name = line:match("^(%d+) | ([^|]+) |")
            if many then words[#words + 1] = name .. " " .. many end
        end
        return table.concat(words, ", ")
    end
    same(Numbers(odoba), "", "nobody up for anything")
    net.group({ grim, zul })
    for _, w in ipairs({ grim, zul }) do w.queue(WARSONG, nil, nil, true) end
    mortis.ns.Queue.Look("bg:489")
    mortis.ns.Queue.Look("bg:529")
    Pass(net, SETTLE)
    same(Numbers(odoba), "Warsong 2, Arathi 1", "two in a queue together, and one who would go")
    same(Tip(odoba, Seen(odoba).On("Warsong")), "Warsong Gulch | Grimtusk +1: Queued <1 min | Mortis: Looking for group",
        "who that is")
    same(Seen(odoba).Menu():match("Groups[^%a]*"), "Groups, 2, ", "and in the menu how many they are together")
    odoba.env.KinetixPVPForeverDB.minimal = true
    same(Numbers(odoba), "Warsong 2, Arathi 1", "in the minimal view too")
    odoba.env.KinetixPVPForeverDB.minimal = nil
    -- One of them says he would go out into the world too; the other two leave their queue.
    mortis.ns.Queue.Look("world")
    for _, w in ipairs({ grim, zul }) do w.leaves(WARSONG) end
    Pass(net, SETTLE)
    same(Numbers(odoba), "Warsong 1, Arathi 1, World PVP 1", "one alone, for three things")
    net.logout(mortis)
    Pass(net, 2)
    same(Numbers(odoba), "", "and he is off")
    Fine(net, "the numbers on the Summary")
end

------------------------------------------------------------------ one enters a queue

do
    local net, odoba, grim, zul, mortis = Guild()
    same(List(odoba), "No one else is up for anything right now / Your guild, communities and friends show up here / as soon as they "
        .. "queue or look for more.\n3 online ›", "no one up for anything: a word of that, and how many are online")
    same(Left(odoba), "Look for a group", "alone, up for nothing: the way to say what he is up for")
    Stands(odoba, "no one up for anything")
    same(Read.Alert(odoba) .. " " .. Number(odoba), "none none", "no alert, no number at the minimap")
    same(Read.Lit(odoba), "Groups", "its word in the menu lit")

    -- Zulgar enters a queue: it stands two seconds, then the guild is told; all the others are alerted.
    local before = #zul.sent
    zul.queue(WARSONG, nil, 330000)
    Pass(net, 1)
    same(#zul.sent, before, "not told before it has stood")
    Pass(net, SETTLE)
    same(Told(zul, before + 1), "GUILD Q1;60;1;Zulgar Madeup;489:at;;", "one message, to the guild")
    local at = zul.sent[#zul.sent].text:match(":(%d+)")
    check(math.abs(tonumber(at) - (zul.server - 5)) <= 1, "since he entered it, by the game's time: " .. at)
    for _, w in ipairs({ odoba, grim, mortis }) do
        same(Read.Alert(w), "Zulgar | queued for | Warsong Gulch | [Ask to join]", "the alert: " .. w.short)
        same(Number(w), "1", "the number at the minimap: " .. w.short)
    end
    same(Read.Alert(zul) .. " " .. Number(zul), "none none", "he himself is not alerted")
    same(table.concat(Places(odoba, Card(odoba)).wrong, "; "), "", "the alert: nothing out of place")
    same(List(odoba), "Battlegrounds\n1 | Zulgar / Warsong | Ask to join\n2 more online ›", "and in the list of the page")
    Stands(odoba, "one in a queue")
    local HIM = "Zulgar | Troll Shaman | Rank: 1 Scout | Queued | Warsong Gulch: <1 min | "
    same(Tip(odoba, Row(odoba, "Zulgar")), HIM .. "Right-click: whisper or invite", "under the pointer: who, what for, and the menu")
    same(Tip(odoba, Chip(odoba, "Zulgar")), HIM .. "Click: ask to join them | They're queued already: to be sure of the same "
        .. "game, they have to leave their queue and queue again once you're in.", "the button's: what a click does, what to know")
    -- Zulgar's own page.
    zul.ns.Page("groups")
    same(Himself(zul), "[Warsong], (Arathi), (Alterac), (Darkspear), (World PVP) | ‹ Groups | Queued for Warsong Gulch, <1 min | "
        .. "Tell the guild", "his own page: nothing more to pick")
    same(Left(zul), "Queued for Warsong Gulch, <1 min\nTell the guild", "and for how long, at the left of Groups")
    same(TipOf(zul, 1), "Warsong Gulch | Levels: 10–60 | Largest group: 10 | Time in queue: <1 min | Average wait: 5 min",
        "the battleground he is in the queue for")
    same(TipOf(zul, 2), "Arathi Basin | Levels: 20–60 | Largest group: 15", "another: nothing to click meanwhile")
    same(Tip(zul, Seen(zul).On("Queued for Warsong Gulch, <1 min")), "In queue | Warsong Gulch: <1 min", "his line")
    Stands(zul, "himself in a queue")

    -- The alert goes by itself after twelve seconds, and stays while the pointer is on it.
    Pass(net, 5)
    odoba.point(Card(odoba))
    Pass(net, 20)
    same(Read.Alert(odoba), "Zulgar | queued for | Warsong Gulch | [Ask to join]", "under the pointer it stays")
    same(Read.Alert(grim), "none", "without it it has gone")
    odoba.point(nil)
    Pass(net, 1.7)
    same(Read.Alert(odoba) ~= "none" and ("%.1f"):format(Card(odoba).alpha), "1.0", "two seconds more once the pointer is off it")
    Pass(net, 0.8)
    same(("%.1f"):format(Card(odoba).alpha), "0.5", "then it fades, within a second")
    Pass(net, 1.5)
    same(Read.Alert(odoba), "none", "and goes")
    Pass(net, 180)
    same(Tip(odoba, Row(odoba, "Zulgar")):match("Queued | (.-) | Right"), "Warsong Gulch: 3 min", "the minutes go on by themselves")
    same(#zul.sent, before + 1, "nothing more to tell")

    -- He leaves it: all are told, off the page. Back within half an hour is no news; after that it is.
    zul.leaves(WARSONG)
    Pass(net, SETTLE)
    same(Told(zul), "GUILD Q1;;;;;;", "told that he is out")
    same(List(odoba), "No one else is up for anything right now / Your guild, communities and friends show up here / as soon as they "
        .. "queue or look for more.\n3 online ›", "off it on the page")
    same(Number(odoba), "none", "and no number")
    Pass(net, 60)
    zul.queue(ARATHI)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "none", "again so soon: no alert")
    same(First(odoba), "1 | Zulgar / Arathi | Ask to join", "but on the page")
    zul.leaves()
    Pass(net, 1801)
    zul.queue(ARATHI)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Zulgar | queued for | Arathi Basin | [Ask to join]", "after half an hour: news again")
    -- He goes offline: off the page at once, and the alert with him.
    net.logout(zul)
    Pass(net, 2)
    same(Read.Alert(odoba) .. " / " .. List(odoba), "none / No one else is up for anything right now / Your guild, communities and "
        .. "friends show up here / as soon as they queue or look for more.\n2 online ›", "offline: gone")
    Pass(net, PACE)

    -- Two queues at once: both named, in the short.
    grim.queue(WARSONG)
    grim.queue(DARKSPEAR)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Grimtusk | queued for | Warsong, Darkspear | [Ask to join]", "two at once: one alert")
    same(First(odoba), "9 | Grimtusk / Warsong or Darkspear | Ask to join", "and one row")
    same(Tip(odoba, Row(odoba, "Grimtusk")):match("Centurion | (.-) | Right.click"),
        "Queued | Warsong Gulch: <1 min | Darkspear Islands: <1 min", "each with its time")
    Stands(odoba, "two queues at once")
    -- He gets in: inside, no longer in the queue for the other either.
    grim.queue(WARSONG, "confirm")
    Pass(net, SETTLE)
    same(First(odoba), "9 | Grimtusk / Warsong or Darkspear | Ask to join", "called in: still in the queue")
    grim.queue(WARSONG, "active")
    grim.leaves(DARKSPEAR)
    Pass(net, SETTLE)
    same(Told(grim), "GUILD Q1;60;1;Grimtusk Madeup;;489:at;", "told that he plays")
    same(List(odoba), "Battlegrounds\n9 | Grimtusk / In Warsong Gulch, <1 min\n1 more online ›",
        "inside: after those he can invite")
    same(Tip(odoba, Row(odoba, "Grimtusk")), "Warsong Gulch | Playing for: <1 min | Who: Grimtusk", "for how long, and who")
    Stands(odoba, "one playing")
    same(Number(odoba), "none", "no one to join: no number")
    grim.ns.Page("groups")
    same(Himself(grim), "[Warsong], (Arathi), (Alterac), (Darkspear), (World PVP) | ‹ Groups | In Warsong Gulch, <1 min", "what he is up for there")
    same(Left(grim), "In Warsong Gulch, <1 min", "and at the left of Groups")
    same(List(grim), "Nothing can be shared inside a battleground / Others show up here a few seconds after you leave.",
        "and nothing to click in a battleground")
    -- Out again: he asks the others anew, as what they told may not have reached him.
    before = #grim.sent
    grim.leaves()
    Pass(net, SETTLE)
    same((Told(grim, before + 1):gsub("(H1);%C+", "%1")), "GUILD H1\nGUILD A1;;;;;;",
        "out of it: his card and his queue told, and theirs asked for")
    Fine(net, "one in a queue")
end

------------------------------------------------------------------ up for one, without a queue yet

do
    local net, odoba, grim, zul, mortis = Guild()
    same(TipOf(odoba, 2), "Arathi Basin | Levels: 20–60 | Largest group: 15 | "
        .. "Click: show your guild, communities and friends you're up for it", "what a click does")
    same(TipOf(odoba, 3):match("Levels: (.-) |"), "51–60", "Alterac's levels")
    same(Tip(odoba, Seen(odoba).On("Look for a group")), "Look for a group | Click: show your guild, communities and friends what you're "
        .. "up for", "what the button to them is for")
    Pick(odoba, 2)
    same(Himself(odoba), "Warsong, [Arathi], Alterac, Darkspear, World PVP, Week 1 | ‹ Groups | Up for Arathi Basin | Tell the guild",
        "a click: ticked at once")
    Pass(net, SETTLE)
    same(Told(odoba), "GUILD Q1;60;1;Odoba Madeup;;;529:at", "and told")
    same(Read.Alert(grim), "Odoba | is up for | Arathi Basin | [Invite]", "the others are alerted: he is still free, so they invite")
    grim.ns.Page("groups")
    same(First(grim), "8 | Odoba / Arathi | Invite", "on their page")
    same(Left(odoba), "Up for Arathi Basin\nLook for a group", "and at the left of his own")
    Pick(odoba, 1)
    Pass(net, SETTLE)
    same(First(grim), "8 | Odoba / Warsong or Arathi | Invite", "a second one")
    same(Left(odoba), "Up for Warsong or Arathi\nLook for a group", "both in one line")
    same(TipOf(odoba, 1):match("| (Click.*)"), "Click: not up for it any more", "what the next click does")
    Stands(odoba, "up for two")
    Pick(odoba, 1)
    Pick(odoba, 2)
    Pass(net, SETTLE)
    same(Told(odoba), "GUILD Q1;;;;;;", "both off: told")
    same(Himself(odoba), "Warsong, Arathi, Alterac, Darkspear, World PVP, Week 1 | ‹ Groups | Pick what you want to do", "and off")

    -- A queue ends it, a login too; a reload does not.
    zul.ns.Page("groups")
    Pick(zul, 4)
    Pass(net, SETTLE)
    zul = net.again(zul, 5)
    net.login(zul, true)
    Pass(net, 12)
    zul.ns.Page("groups")
    same(Himself(zul), "Warsong, Arathi, Alterac, [Darkspear], World PVP, Week 1 | ‹ Groups | Up for Darkspear Islands | Tell the guild",
        "still up for it after a reload")
    zul.queue(DARKSPEAR)
    Pass(net, SETTLE)
    zul.leaves()
    Pass(net, SETTLE)
    same(Himself(zul), "Warsong, Arathi, Alterac, Darkspear, World PVP, Week 1 | ‹ Groups | Pick what you want to do",
        "once he has queued it is over")
    Pick(zul, 4)
    zul = net.again(zul, 200)
    net.login(zul)
    Pass(net, 12)
    zul.ns.Page("groups")
    same(Himself(zul), "Warsong, Arathi, Alterac, Darkspear, World PVP, Week 1 | ‹ Groups | Pick what you want to do", "and after a login")

    -- Below a battleground's levels it can not be clicked.
    mortis.game.level = 15
    mortis.ns.Page("groups")
    same(Himself(mortis), "Warsong, (Arathi), (Alterac), (Darkspear), World PVP | ‹ Groups | Pick what you want to do",
        "at 15: Warsong Gulch alone")
    Pick(mortis, 2)
    same(Himself(mortis), "Warsong, (Arathi), (Alterac), (Darkspear), World PVP | ‹ Groups | Pick what you want to do",
        "a click on another does nothing")
    -- One he is up for has a tick; the others lie a little in the dark, one he can not be up for more. Under the pointer one
    -- he can click lights up, the others half as much, as there is something to read on them.
    local function Looks(w)
        w.ns.Go("look")
        local at, words = Seen(w), {}
        for i, name in ipairs(TILES) do
            local piece = at.On(name)
            local rect, dark, tick = at.Rect(piece), 0, ""
            for _, p in ipairs(at.pieces) do
                local r = p.kind == 1 and p.seen and at.Rect(p.r)
                if r and r[1] >= rect[1] - 1 and r[3] <= rect[3] + 1 and r[2] >= rect[2] - 1 and r[4] <= rect[4] + 1 then
                    if Read.Art(p.r) == "checkmark-minimal" then tick = " tick" end
                    if r[3] - r[1] > rect[3] - rect[1] - 1 and r[4] - r[2] > rect[4] - rect[2] - 1 and p.r.color and not p.r.gradient
                        and p.r.color[1] < 0.1 then dark = math.max(dark, p.r.color[4] or 1) end
                end
            end
            w.enterFrame(piece)
            words[i] = ("%.2f"):format(dark) .. tick .. (piece.light.shown and " " .. piece.light.alpha or "")
            w.leaveFrame(piece)
        end
        w.ns.Back()
        return table.concat(words, ", ")
    end
    same(Looks(mortis), "0.38 0.1, 0.75 0.05, 0.75 0.05, 0.75 0.05, 0.38 0.1", "up for none of them, at a low level")
    zul.ns.Page("groups")
    Pick(zul, 1)
    same(Looks(zul), "0.00 tick 0.1, 0.38 0.1, 0.38 0.1, 0.38 0.1, 0.38 0.1", "the one he is up for, and those he can add")
    Pick(zul, 1)
    Fine(net, "up for one")

    -- Where the alerts are off for all he can be up for, a word over the pictures says so; a click on it leads to them.
    local OFF = "Alerts off"
    local function Hushed(w)
        w.ns.Go("look")
        local off = Seen(w).Has(OFF)
        w.ns.Back()
        return off and OFF or "-"
    end
    same(Hushed(odoba) .. Hushed(mortis), "--", "on: no word of them")
    for i, key in ipairs({ "bg:489", "bg:529", "bg:30", "bg:2997", "world", "week:1" }) do
        same(Hushed(odoba), "-", "on for one at the least: " .. i)
        odoba.ns.db.quiet[key:match("^week") or key] = true
        odoba.ns.Redraw()
    end
    same(Hushed(odoba), OFF, "off for all of them")
    mortis.ns.db.quiet["bg:529"] = true
    same(Hushed(mortis), "-", "one he can not play yet does not matter")
    mortis.ns.db.quiet["bg:529"], mortis.ns.db.quiet["bg:489"] = nil, true
    same(Hushed(mortis), "-", "at 15 there is World PVP besides")
    mortis.ns.db.quiet.world = true
    same(Hushed(mortis), OFF, "at 15 those two are all of them")
    odoba.ns.Go("look")
    Stands(odoba, "with the alerts off")
    same(Tip(odoba, Seen(odoba).On(OFF .. " ›")), "Alerts off | A card at the top of your screen when someone of your guild, communities "
        .. "or friends is up for something. Never in combat or in a battleground. | Click: your settings", "what they are")
    Seen(odoba).Click(OFF .. " ›")
    same(Read.Where(odoba) .. " " .. tostring(odoba.ns.Menu.At().here.group), "pvp settings calls",
        "a click: to the settings, the group of the alerts")
    same(Boxes.List(odoba), "== When someone is up for, Warsong Gulch, Arathi Basin, Alterac Valley, Darkspear Islands, World PVP, Week's "
        .. "quest, == When it's about your group, [Who's up already], [Group up?], [You're a group now], [One more?], [Room as you log in], "
        .. "[Asks to join]", "with all of them there, and the others of that group")
    odoba.ns.Page("groups")
    odoba.ns.db.quiet["bg:30"] = nil
    same(Hushed(odoba), "-", "on again for one")
    Fine(net, "alerts off and on")
end

------------------------------------------------------------------ groups, and how two get together

do
    local net, odoba, grim, zul, mortis = Guild()
    -- Zulgar and Mortis queue together: one alert, one row.
    net.group({ zul, mortis })
    zul.queue(WARSONG)
    mortis.queue(WARSONG)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Zulgar +1 | queued for | Warsong Gulch | [Ask to join]", "two of them: one alert, by who leads")
    same(List(odoba), "Battlegrounds\n1 | Zulgar / Warsong, group of 2 | Ask to join\n1 more online ›",
        "one row, how many of how many")
    local lines = {}
    odoba.enterFrame(odoba.env.KinetixPVPForeverMinimapButton)
    for i, line in ipairs(odoba.tooltip.lines) do lines[i] = line.text .. (line.right and ": " .. line.right or "") end
    odoba.leaveFrame(odoba.env.KinetixPVPForeverMinimapButton)
    same(lines[#lines], "Zulgar +1: Warsong Gulch", "and at the minimap")
    same(Tip(odoba, Chip(odoba, "Zulgar")):match("Rank: 1 Scout | (.*)"), "With: Mortis | Queued | Warsong Gulch: <1 min | "
        .. "Click: ask to join them | They're queued already: to be sure of the same game, their leader has to leave the "
        .. "queue and queue again once you're in.", "with whom, and what to know")
    Pass(net, SHORT)
    same(Read.Alert(odoba), "none", "and no second one for the other of them")
    mortis.ns.Page("groups")
    same(Himself(mortis), "[Warsong], (Arathi), (Alterac), (Darkspear), (World PVP) | ‹ Groups | Zulgar | Queued for Warsong Gulch, "
        .. "<1 min | Tell the guild", "what the other of them is up for")
    same(Left(mortis), "Zulgar\nQueued for Warsong Gulch, <1 min\nTell the guild", "who is in it")
    Lacks(mortis, "Zulgar", "his own group is not in the list")

    -- He asks to join: the game asks who leads it, and the addon tells him too. The button is spent for half a minute.
    Press(odoba, "Zulgar")
    same(table.concat(odoba.requested, ","), "Zulgar", "asked by the name")
    same(First(odoba), "1 | Zulgar / Warsong, group of 2 | Asked", "the button says so, and is dim")
    Press(odoba, "Zulgar")
    same(#odoba.requested, 1, "a second click does nothing")
    Pass(net, 2)
    same(Told(odoba), "WHISPER Zulgar Madeup J1", "told to who leads")
    Pass(net, 2)
    same(Read.Alert(zul), "Odoba | asks to join your group | [Invite]", "the game did not ask him: the card does")
    same(table.concat(Places(zul, Card(zul)).wrong, "; "), "", "nothing out of place in it")
    same(Tip(zul, Card(zul).chip), "", "no more to say about its button")
    same(Read.Alert(mortis), "none", "who does not lead is not asked")
    Pass(net, 20)
    same(Read.Alert(zul), "Odoba | asks to join your group | [Invite]", "a question stays longer")
    zul.click(Card(zul).chip)
    same(table.concat(zul.invited, ","), "Odoba", "his click invites")
    same(Read.Alert(zul), "none", "and the card is gone")
    Pass(net, 10)
    same(First(odoba), "1 | Zulgar / Warsong, group of 2 | Ask to join", "after half a minute it can be asked again")

    -- The game asks him itself: no card besides.
    Press(odoba, "Zulgar")
    zul.pass(1)
    zul.fire("GROUP_INVITE_CONFIRMATION")
    Pass(net, 5)
    same(Read.Alert(zul), "none", "where the game asks, the card does not")
    -- Unanswered it goes by itself; and none for one who is in the group already.
    Pass(net, 40)
    Press(odoba, "Zulgar")
    Pass(net, 5)
    same(Read.Alert(zul), "Odoba | asks to join your group | [Invite]", "asked again")
    Pass(net, 30)
    same(Read.Alert(zul), "none", "unanswered: gone after half a minute")
    Press(odoba, "Zulgar")
    net.group({ zul, mortis, odoba })
    Pass(net, 5)
    same(Read.Alert(zul), "none", "in the group by then: nothing to ask")
    same(Himself(odoba), "Warsong, Arathi, Alterac, Darkspear, World PVP, Week 1 | ‹ Groups | Zulgar | Mortis | Pick what you want to do",
        "up for nothing himself")
    same(Left(odoba), "Zulgar | Mortis\nLook for a group", "three of them")
    grim.ns.Page("groups")
    same(List(grim), "Battlegrounds\n1 | Zulgar / Warsong, group of 3 | Ask to join",
        "the third counts, though he is not queued")

    -- A group in a queue leaves it, and falls apart: each is by himself again.
    zul.leaves()
    mortis.leaves()
    net.group({ zul })
    net.group({ mortis })
    net.group({ odoba })
    Pass(net, SETTLE)
    same(List(grim), "No one else is up for anything right now / Your guild, communities and friends show up here / as soon as they queue "
        .. "or look for more.\n3 online ›", "by themselves again")
    Fine(net, "groups")
end

-- A group that is up for nothing: one row, and few messages while it grows. Of those in it only who leads it tells how many.
do
    local net, odoba, grim, zul, mortis = Guild()
    local before = { #grim.sent, #zul.sent }
    net.group({ grim, zul })
    Pass(net, SETTLE)
    same(Told(grim, before[1] + 1), "GUILD Q1;60;2;Grimtusk Madeup;;;", "who leads: how many")
    same(Told(zul, before[2] + 1), "GUILD Q1;60;;Grimtusk Madeup;;;", "the other: whose it is")
    same(Of(odoba, "Grimtusk"), "Grimtusk | 150 to Champion | 812 kills | Whisper | Ask to join", "on Guild: he can be asked")
    same(Of(odoba, "Grimtusk", "Ask to join", true), "Grimtusk | Orc Rogue | Rank: 9 Centurion | With: Zulgar | Where: Orgrimmar | Click: "
        .. "ask to join them", "with whom")
    Lacks(odoba, "Grimtusk", "not on Groups")
    same(Read.Alert(odoba) .. Number(odoba), "nonenone", "no news")
    before = { #grim.sent, #zul.sent }
    -- A raid comes together: strangers, one after the other.
    local others = { { name = "Zulgar Madeup", class = "SHAMAN" } }
    for i = 1, 30 do
        others[#others + 1] = { name = "Stranger" .. ("abcdefghijklmnopqrstuvwxyzabcdef"):sub(i, i) .. i .. " Madeup" }
        grim.joins(others, true, true)
        zul.joins({ { name = "Grimtusk Madeup", class = "ROGUE", lead = true }, table.unpack(others, 2) }, false, true)
        Pass(net, 3)
    end
    same(#zul.sent - before[2], 0, "a raid grows: nothing to tell for who does not lead it")
    check(#grim.sent - before[1] <= 30, "and who leads it tells how many")
    same(Of(odoba, "Grimtusk", "Ask to join", true), "Grimtusk | Orc Rogue | Rank: 9 Centurion | With: Zulgar, 30 more | Where: Orgrimmar "
        .. "| Click: ask to join them", "a raid: how many they are")
    -- Up for one, he is news again; the raid gone, each is by himself.
    net.group({ grim })
    net.group({ zul })
    Pass(net, SETTLE)
    same(Of(odoba, "Grimtusk") .. " / " .. Of(odoba, "Zulgar"), "Grimtusk | 150 to Champion | 812 kills | Whisper | Invite / Zulgar | 150 "
        .. "to Grunt | 812 kills | Whisper | Invite", "each by himself again")
    net.group({ zul, mortis })
    Pass(net, SETTLE)
    zul.queue(WARSONG)
    mortis.queue(WARSONG)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Zulgar +1 | queued for | Warsong Gulch | [Ask to join]", "a group that was there and then queues: news")
    Fine(net, "a group up for nothing")
end

-- Which of them it is, invite, suggest or ask, and why there is nothing: every case of the two.
do
    local net, odoba = Guild()
    local Queue = odoba.ns.Queue
    local function Field(key) return { key = key, at = 0 } end
    local function Mine(its)
        its.queues, its.looking, its.level = its.queues or {}, its.looking or {}, its.level or 60
        its.many = its.many or 1
        if its.may == nil then its.may = true end
        return its
    end
    local function Group(its)
        its.many, its.fields = its.many or 1, its.fields or {}
        if its.level == nil then its.level = 60 end
        return its
    end
    local WSG, AB, AV = { Field("bg:489") }, { Field("bg:529") }, { Field("bg:30") }
    for _, case in ipairs({
        { "both alone, he online", {}, { state = "online" }, "invite" },
        { "both alone, he looks", {}, { state = "look", fields = WSG }, "invite" },
        { "both alone, he is queued", {}, { state = "queue", fields = WSG }, "ask" },
        { "both queued", { queues = WSG }, { state = "queue", fields = WSG }, "invite" },
        { "I queued, he looks", { queues = WSG }, { state = "look", fields = WSG }, "invite" },
        { "I alone, a group looks", {}, { state = "look", fields = WSG, many = 3 }, "ask" },
        { "I alone and queued, a group is", { queues = WSG }, { state = "queue", fields = WSG, many = 3 }, "ask" },
        { "I lead a group, he alone", { many = 3 }, { state = "queue", fields = WSG }, "invite" },
        { "I am in a group", { many = 3, may = false }, { state = "look", fields = WSG }, "suggest" },
        { "both in groups", { many = 3 }, { state = "look", fields = WSG, many = 2 }, nil, "both" },
        { "I play", { inside = Field("bg:489"), many = 3 }, { state = "look", fields = WSG }, nil, "inside" },
        { "ten for Warsong Gulch", {}, { state = "look", fields = WSG, many = 10 }, nil, "full" },
        { "nine", {}, { state = "look", fields = WSG, many = 9 }, "ask" },
        { "five for Alterac Valley", {}, { state = "queue", fields = AV, many = 5 }, nil, "full" },
        { "five for it or Arathi", {}, { state = "queue", fields = { AV[1], AB[1] }, many = 5 }, "ask" },
        { "I lead five for Alterac Valley", { many = 5, looking = AV }, { state = "online" }, nil, "own" },
        { "I lead fifteen for nothing yet: for World PVP there is room", { many = 15 }, { state = "online" }, "invite" },
        { "I lead forty", { many = 40 }, { state = "online" }, nil, "own" },
        { "I lead ten for Warsong Gulch", { many = 10, looking = WSG }, { state = "online" }, nil, "own" },
        { "I lead ten for World PVP", { many = 10, looking = { Field("world") } }, { state = "online" }, "invite" },
        { "ten for World PVP", {}, { state = "look", fields = { Field("world") }, many = 10 }, "ask" },
        { "forty for World PVP", {}, { state = "look", fields = { Field("world") }, many = 40 }, nil, "full" },
        { "he is 45, World PVP", {}, { state = "look", fields = { Field("world") }, level = 45 }, "invite" },
        { "I lead five for nothing yet, he looks for Alterac Valley", { many = 5 }, { state = "look", fields = AV }, nil, "own" },
        { "I lead five for Arathi, he looks for Alterac Valley", { many = 5, looking = AB }, { state = "look", fields = AV }, nil, "own" },
        { "I lead five for either, and so does he", { many = 5, looking = { AB[1], AV[1] } }, { state = "look", fields = { AB[1], AV[1] } },
            "invite" },
        { "I alone, a group up for nothing yet", {}, { state = "online", many = 14 }, "ask" },
        { "a raid of forty", {}, { state = "online", many = 40 }, nil, "full" },
        { "I lead five in the queue for Arathi", { many = 5, queues = AB }, { state = "online" }, "invite" },
        { "I lead five in the queue for Alterac Valley", { many = 5, queues = AV }, { state = "online" }, nil, "own" },
        { "he is 55, Warsong Gulch", {}, { state = "look", fields = WSG, level = 55 }, nil, "range" },
        { "he is 55, Alterac Valley", {}, { state = "look", fields = AV, level = 55 }, "invite" },
        { "he is 55, for nothing yet", {}, { state = "online", level = 55 }, "invite" },
        { "he is 45, for nothing yet: for World PVP the level is no matter", {}, { state = "online", level = 45 }, "invite" },
        { "I am 41, he 49", { level = 41 }, { state = "look", fields = AB, level = 49 }, "invite" },
        { "I am 39, he 40", { level = 39 }, { state = "look", fields = AB, level = 40 }, nil, "range" },
        { "I am 50, he 51, Alterac Valley", { level = 50 }, { state = "look", fields = AV, level = 51 }, nil, "range" },
        { "I am 15, he 12, Arathi", { level = 15 }, { state = "look", fields = AB, level = 12 }, nil, "range" },
        { "a level that is not known", {}, { state = "online", level = false }, "invite" },
    }) do
        local way, why = Queue.Way(Group(case[3]), Mine(case[2]))
        same(tostring(way) .. " " .. tostring(why), tostring(case[4]) .. " " .. tostring(case[5]), case[1])
    end

    -- The same by clicks: he leads a group, and he is only in one.
    local mortis, zul = net.worlds[4], net.worlds[3]
    net.group({ odoba, mortis })
    Pass(net, SETTLE)
    zul.ns.Queue.Look("bg:529")
    Pass(net, SETTLE)
    same(List(odoba), "Battlegrounds\n1 | Zulgar / Arathi | Invite\n1 more online ›", "he leads two: invites")
    Press(odoba, "Zulgar")
    same(table.concat(odoba.invited, ",") .. " " .. Word(odoba, "Zulgar"), "Zulgar Invited", "a click invites")
    same(Word(mortis, "Zulgar"), "Suggest", "who does not lead suggests")
    same(Tip(mortis, Chip(mortis, "Zulgar")):match("| (Click.*)"), "Click: suggest them to your group's leader", "it says so")
    Press(mortis, "Zulgar")
    same(table.concat(mortis.invited, ",") .. " " .. Word(mortis, "Zulgar"), "Zulgar Suggested", "the game passes it on")
    -- Who can not be invited: why, under the pointer.
    Pass(net, 31)
    zul.game.level = 45
    zul.queue(ARATHI)
    Pass(net, SETTLE)
    same(First(odoba), "1 | Zulgar / Arathi", "another range of levels: no button")
    same(Tip(odoba, Row(odoba, "Zulgar")):match("([^|]+) | Right.click"), " They're in another level bracket.", "and why")
    same(Read.Alert(odoba), "none", "and no alert: they can not play together")
    same(Number(odoba), "none", "not among the number at the minimap")
    Fine(net, "every case")
end

-- "Invite all": who is among them, and how many of them one click invites.
do
    local _, odoba = Guild()
    local Queue = odoba.ns.Queue
    local function Fields(...)
        local fields = {}
        for i, key in ipairs({ ... }) do fields[i] = { key = "bg:" .. key, at = 0 } end
        return fields
    end
    local list = { { leader = "Queued", state = "queue", fields = Fields(489) }, { leader = "Warsong", state = "look", fields = Fields(489) },
        { leader = "Arathi", state = "look", fields = Fields(529) }, { leader = "Both", state = "look", fields = Fields(489, 529) },
        { leader = "Three", state = "look", fields = Fields(489), many = 3 }, { leader = "Low", state = "look", fields = Fields(489), level = 45 },
        { leader = "Alterac", state = "look", fields = Fields(30) }, { leader = "Online", state = "online", fields = {} } }
    for _, group in ipairs(list) do group.many, group.level = group.many or 1, group.level or 60 end
    for _, case in ipairs({
        { "up for nothing himself", {}, "", 4 },
        { "for Warsong Gulch, alone", { looking = Fields(489) }, "Warsong Both", 4 },
        { "for two of them", { looking = Fields(489, 529) }, "Warsong Arathi Both", 4 },
        { "in the queue for one, up for another: the queue counts", { queues = Fields(529), looking = Fields(489) }, "Arathi Both", 4 },
        { "for Alterac Valley: five at most", { looking = Fields(30) }, "Alterac", 4 },
        { "a party of four", { looking = Fields(489), many = 4 }, "Warsong Both", 1 },
        { "a full party: one, and the game asks about a raid", { looking = Fields(489), many = 5 }, "Warsong Both", 1 },
        { "a raid of six", { looking = Fields(489), many = 6, raid = true }, "Warsong Both", 4 },
        { "a raid of six for Arathi", { looking = Fields(529), many = 6, raid = true }, "Arathi Both", 9 },
        { "a raid of ten for Warsong Gulch: full", { looking = Fields(489), many = 10, raid = true }, "", 0 },
        { "a raid of seven, for Alterac Valley too: none who wants that alone", { looking = Fields(30, 489), many = 7, raid = true },
            "Warsong Both", 3 },
        { "in a group another one leads", { looking = Fields(489), many = 3, may = false }, "", 2 },
        { "inside a battleground", { looking = Fields(489), inside = Fields(489)[1] }, "", 4 },
        { "at level 45: the one of his own bracket", { looking = Fields(489), level = 45 }, "Low", 4 },
    }) do
        local mine, names = case[2], {}
        mine.queues, mine.looking, mine.level, mine.many = mine.queues or {}, mine.looking or {}, mine.level or 60, mine.many or 1
        if mine.may == nil then mine.may = true end
        local some, room = Queue.Others(list, mine)
        for i, group in ipairs(some) do names[i] = group.leader end
        same(table.concat(names, " ") .. ", " .. room, case[3] .. ", " .. case[4], case[1])
    end
end

-- The same by clicks. One alone has his own button; several one for all of them besides, at the top right of the page.
do
    local names = { "Velka", "Kazgar", "Skarn", "Hexla", "Moktar" }
    local net, odoba, grim, zul, mortis = Guild(function(net)
        for i, name in ipairs(names) do net.add(name, { total = 1000 * i, class = "MAGE", race = "Troll", raceID = 8 }) end
    end)
    zul.ns.Queue.Look("bg:489")
    grim.ns.Queue.Look("bg:489")
    Pass(net, SETTLE)
    same(All(odoba), "none", "up for nothing himself: no button for all")
    Pick(odoba, 1)
    same(All(odoba), "Invite all (2)", "up for the same: one for both")
    grim.ns.Queue.Look("bg:489")
    grim.ns.Queue.Look("bg:529")
    Pass(net, SETTLE)
    same(All(odoba), "none", "one for the same, one for another: none")
    grim.ns.Queue.Look("bg:489")
    mortis.ns.Queue.Look("bg:489")
    Pass(net, SETTLE)
    same(All(odoba), "Invite all (3)", "three")
    same(TipOfAll(odoba), "Invite all | Zulgar, Grimtusk, Mortis | Click: invite everyone who's up for the same battleground as you",
        "whom, in the order of the list, and what a click does")
    Stands(odoba, "a button for all")
    -- In the queue himself: that one more has to be done then.
    odoba.queue(WARSONG)
    Pass(net, SETTLE)
    same(TipOfAll(odoba):match("| ([^|]+)$"), "You're queued already: to be sure of the same game, you have to leave your queue and "
        .. "queue again once they're in.", "queued himself: said so")
    same(Tip(odoba, Chip(odoba, "Zulgar")):match("Click: (.+)$"), "invite them to your group | You're queued already: to be sure of the "
        .. "same game, you have to leave your queue and queue again once they're in.", "at each one too")
    odoba.leaves()
    Pass(net, SETTLE)
    same(All(odoba), "none", "out of it, and up for nothing any more")
    Pick(odoba, 1)
    local many = #odoba.sounds
    PressAll(odoba)
    same(table.concat(odoba.invited, ",") .. " " .. #odoba.sounds - many, "Zulgar,Grimtusk,Mortis 1", "a click invites them, with a sound")
    same(List(odoba), "Battlegrounds\n1 | Zulgar / Warsong | Invited\n9 | Grimtusk / Warsong or Arathi | Invited\nMortis / Warsong | "
        .. "Invited\n5 more online ›", "each told so")
    same(All(odoba), "none", "and no button for all")
    Pass(net, 31)
    same(All(odoba), "Invite all (3)", "no one came: there again")

    -- Eight of them: a party has room for four. Those in, the next alone, for which the game asks about a raid; then the rest.
    for i = 5, 9 do net.worlds[i].ns.Queue.Look("bg:489") end
    Pass(net, SETTLE)
    same(All(odoba), "Invite all (8)", "eight of them")
    same(TipOfAll(odoba):match("as you | (.+)$"), "A party holds 5. Once it's full, click again: the game asks to make it a raid.",
        "more than a party holds: said so")
    odoba.invited = {}
    PressAll(odoba)
    same(#odoba.invited, 4, "four at once")
    same(All(odoba), "none", "none more as long as those may come")
    local function In(some, raid)
        local members = {}
        for i = 1, some do members[i] = { name = odoba.invited[i], class = "MAGE" } end
        odoba.joins(members, true, raid)
        Pass(net, SETTLE)
    end
    In(3)
    same(All(odoba), "none", "three came, one may yet")
    In(4)
    same(All(odoba), "Invite all (4)", "a full party: the rest of them")
    PressAll(odoba)
    same(#odoba.invited, 5, "one of them")
    same(All(odoba), "none", "and the game asks")
    In(4, true)
    same(All(odoba), "Invite all (3)", "a raid now")
    check(not TipOfAll(odoba):find("A party holds", 1, true), "nothing of a party any more")
    PressAll(odoba)
    same(#odoba.invited, 8, "all the others")
    local twice, seen = 0, {}
    for _, name in ipairs(odoba.invited) do
        twice, seen[name] = twice + (seen[name] and 1 or 0), true
    end
    same(twice, 0, "no one twice")
    In(8, true)
    same(List(odoba), "No one else is up for anything right now / Your guild, communities and friends show up here / as soon as they "
        .. "queue or look for more.", "all of them in: no one left to look")
    Fine(net, "a button for all")
end

-- An alert whose group fills up while it is in view: nothing to click any more. And none at all for a group that is full, for
-- one of another range, or where both of them are in groups.
do
    local net, odoba, grim, zul, mortis = Guild()
    zul.joins({ { name = "Drozz Madeup", class = "MAGE" }, { name = "Ulgra Madeup", class = "MAGE" },
        { name = "Ashka Madeup", class = "MAGE" } }, true)
    zul.queue(ALTERAC)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Zulgar +3 | queued for | Alterac Valley | [Ask to join]", "four of five: one more can")
    zul.joins({ { name = "Drozz Madeup", class = "MAGE" }, { name = "Ulgra Madeup", class = "MAGE" }, { name = "Ashka Madeup", class = "MAGE" },
        { name = "Brugg Madeup", class = "MAGE" } }, true)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Zulgar +4 | queued for | Alterac Valley", "full now: nothing to click")
    Pass(net, PACE)
    grim.joins({ { name = "Kazgar Madeup", class = "MAGE" }, { name = "Velka Madeup", class = "MAGE" }, { name = "Moktar Madeup", class = "MAGE" },
        { name = "Hexla Madeup", class = "MAGE" } }, true)
    grim.queue(ALTERAC)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "none", "full from the start: no alert")
    Has(odoba, "9 | Grimtusk / Alterac, group of 5\n", "though on the page, without a button")
    net.group({ odoba, mortis })
    zul.leaves()
    grim.leaves()
    Pass(net, 1801)
    zul.queue(WARSONG)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "none", "both in groups: no alert")
    net.group({ odoba })
    Pass(net, 1801)
    grim.joins(nil)
    grim.queue(ARATHI)
    Pass(net, SETTLE)
    same(Read.Alert(odoba):match("^%S+"), "Grimtusk", "alone again, both of them: an alert")
    Fine(net, "groups that are full")
end

------------------------------------------------------------------ when the alert waits, and for which it comes

do
    local net, odoba, grim, zul, mortis = Guild()
    -- In a fight: held back, and told after it.
    odoba.fight()
    zul.queue(WARSONG)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "none", "none in a fight")
    odoba.inFight = false
    Pass(net, 4)
    same(Read.Alert(odoba), "Zulgar | queued for | Warsong Gulch | [Ask to join]", "after it: told")
    odoba.fight()
    Pass(net, 0.2)
    same(Read.Alert(odoba), "none", "a fight takes it away")
    odoba.inFight = false
    Pass(net, 5)
    same(Read.Alert(odoba), "none", "and it does not come twice")
    -- What no longer holds by then is not told.
    odoba.fight()
    grim.queue(WARSONG)
    Pass(net, SETTLE)
    grim.leaves()
    Pass(net, SETTLE)
    odoba.inFight = false
    Pass(net, 5)
    same(Read.Alert(odoba), "none", "over by then: not told")
    -- Behind a loading screen; in a battleground.
    Pass(net, PACE)
    odoba.fire("LOADING_SCREEN_ENABLED")
    mortis.queue(ARATHI)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "none", "none behind a loading screen")
    odoba.fire("LOADING_SCREEN_DISABLED")
    Pass(net, 4)
    same(Read.Alert(odoba), "Mortis | queued for | Arathi Basin | [Ask to join]", "after it: told")
    -- A click on the card opens the page; the cross closes it.
    odoba.ns.Toggle()
    same(odoba.env.KinetixPVPForeverFrame.shown, false, "the window closed")
    odoba.click(Card(odoba))
    same(Read.Alert(odoba) .. " " .. Read.Lit(odoba), "none Groups", "a click on it opens the page")
    zul.leaves()
    mortis.leaves()
    Pass(net, 1810)
    zul.queue(WARSONG)
    Pass(net, SETTLE)
    odoba.click(Card(odoba).cross)
    same(Read.Alert(odoba), "none", "the cross closes it")
    Pass(net, 5)
    same(Read.Alert(odoba), "none", "for good")

    -- Several at once: one after the other.
    zul.leaves()
    Pass(net, 1810)
    zul.queue(WARSONG)
    grim.queue(ARATHI)
    mortis.queue(ALTERAC)
    Pass(net, SETTLE)
    local seen, at = {}, {}
    for second = 1, 200 do
        local name = Plain(Read.Alert(odoba)):match("^(%S+) | ")
        if name and seen[#seen] ~= name then seen[#seen + 1], at[#at + 1] = name, second end
        Pass(net, 1)
    end
    table.sort(seen)
    same(table.concat(seen, " "), "Grimtusk Mortis Zulgar", "three at once: each once, one after the other")
    check(at[2] - at[1] >= PACE and at[3] - at[2] >= PACE and at[3] - at[1] <= 2 * PACE + 8,
        "a minute between one and the next: " .. table.concat(at, " "))

    -- More than there is time for while they are news: the last of them are on the page alone. What waited longer than three
    -- minutes since they began is no news any more.
    for _, w in ipairs({ zul, grim, mortis }) do w.leaves() end
    Pass(net, 1810)
    odoba.fight()
    zul.queue(WARSONG)
    Pass(net, 100)
    grim.queue(ARATHI)
    Pass(net, 90)
    odoba.inFight = false
    Pass(net, 5)
    same(Read.Alert(odoba):match("^%S+"), "Grimtusk", "a long fight: who began three minutes ago is no news, who began since is")
    Pass(net, 120)
    same(Read.Alert(odoba), "none", "and that is all")
    same(Up(odoba, "Zulgar") .. " / " .. Up(odoba, "Grimtusk"), "Queued | Warsong Gulch: 5 min / Queued | Arathi Basin: 3 min",
        "the page has both")

    -- One up for all four: every name stands beside the button, none under it.
    for _, w in ipairs({ zul, grim, mortis }) do w.leaves() end
    Pass(net, 1810)
    grim.ns.Page("groups")
    for i = 1, 4 do Pick(grim, i) end
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Grimtusk | is up for | Warsong, Arathi, Alterac, Darkspear | [Invite]", "up for all four")
    local field, chip = Card(odoba).field, Card(odoba).chip
    local ends, starts = field.points[1][4] + field:GetUnboundedStringWidth(), chip.points[1][4]
    check(ends <= starts, ("its battlegrounds end before the button: %g, %g"):format(ends, starts))
    same(table.concat(Places(odoba, Card(odoba)).wrong, "; "), "", "nothing out of place in it")
    for i = 1, 4 do Pick(grim, i) end
    Pass(net, SETTLE)

    -- Each battleground by itself: off for one, what is in view of it goes, and none comes for it; the others' still do.
    for _, w in ipairs({ zul, grim, mortis }) do w.leaves() end
    Pass(net, 1810)
    local quiet, Alerts = odoba.ns.db.quiet, odoba.ns.Alerts
    same(next(quiet), nil, "alerts for all of them at first")
    zul.queue(WARSONG)
    Pass(net, SETTLE)
    same(Read.Alert(odoba):match("^%S+"), "Zulgar", "one in view")
    quiet["bg:529"] = true
    Alerts.Off()
    same(Read.Alert(odoba):match("^%S+"), "Zulgar", "Arathi Basin off: it stays")
    quiet["bg:489"] = true
    Alerts.Off()
    same(Read.Alert(odoba), "none", "its own off: it goes at once")
    zul.leaves()
    Pass(net, 1810)
    zul.queue(ARATHI)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "none", "none for one that is off")
    Has(odoba, "1 | Zulgar / Arathi | Ask to join", "the page still shows them")
    grim.queue(ARATHI)
    grim.queue(ALTERAC)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Grimtusk | queued for | Arathi, Alterac | [Ask to join]", "one of two is not off: it comes")
    quiet["bg:529"], quiet["bg:489"] = nil, nil
    Fine(net, "the alert")
end

------------------------------------------------------------------ a group forming, and who is up for what he begins

-- Several of his for one battleground: one card, which counts them in place and stays as long again; one more soon after it
-- is on the next, a minute after the first, all of them on it; another battleground has its own; after a lull one by himself
-- again.
do
    local net, odoba, grim, zul, mortis = Guild(function(net)
        for _, name in ipairs({ "Velka", "Kazgar", "Skarn", "Hexla" }) do
            net.add(name, { total = 2000, class = "MAGE", race = "Troll", raceID = 8 })
        end
    end)
    local velka, kazgar, skarn, hexla = net.worlds[5], net.worlds[6], net.worlds[7], net.worlds[8]
    zul.queue(ARATHI)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Zulgar | queued for | Arathi Basin | [Ask to join]", "the first of them: his own card")
    grim.queue(ARATHI)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Zulgar, Grimtusk | queued for | Arathi Basin | [Ask to join]", "a second: the same card, both on it")
    mortis.queue(ARATHI)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Zulgar, Grimtusk +1 | queued for | Arathi Basin | [Ask to join]", "a third: counted")
    same(table.concat(Places(odoba, Card(odoba)).wrong, "; "), "", "nothing out of place in it")
    same(Card(odoba).name.text:find("|c", 1, true) ~= nil, true, "each name in his class's color")
    Pass(net, 8)
    same(Read.Alert(odoba):match("^%S+"), "Zulgar,", "it stays as long again")
    Pass(net, SHORT)
    same(Read.Alert(odoba), "none", "then it goes")
    kazgar.queue(ARATHI)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "none", "one more soon after, within the minute between two alerts: not yet")
    Pass(net, PACE - SHORT - SETTLE - 8)
    same(Read.Alert(odoba), "Zulgar, Grimtusk +2 | queued for | Arathi Basin | [Ask to join]", "a minute after the first: all of them")
    velka.queue(WARSONG)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Zulgar, Grimtusk +2 | queued for | Arathi Basin | [Ask to join]", "another battleground: not counted in")
    Pass(net, SHORT)
    same(Read.Alert(odoba), "none", "nor shown at once")
    Pass(net, PACE - SHORT - SETTLE)
    same(Read.Alert(odoba), "Velka | queued for | Warsong Gulch | [Ask to join]", "its own card, in its turn")
    Pass(net, SHORT)
    hexla.queue(WARSONG)
    same(Cards(odoba, net, PACE - SHORT - 8), "", "one more soon after one's own card: not yet")
    same(Cards(odoba, net, 8), "Velka, Hexla | queued for | Warsong Gulch | [Ask to join]", "a minute after it: both on it")
    Pass(net, 620)
    skarn.queue(ARATHI)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Skarn | queued for | Arathi Basin | [Ask to join]", "after a lull: his own card again")
    Pass(net, SHORT)
    -- One who queues for two at once, the second of which a card is about: counted on it.
    for _, w in ipairs({ zul, grim, mortis, velka, kazgar, skarn, hexla }) do w.leaves() end
    Pass(net, 1810)
    zul.queue(ARATHI)
    Pass(net, SETTLE)
    grim.queue(WARSONG)
    grim.queue(ARATHI)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Zulgar, Grimtusk | queued for | Arathi Basin | [Ask to join]", "up for two: on the card of the one it is about")
    same(Cards(odoba, net, SHORT + PACE), "", "and no card of his own after it")
    for _, w in ipairs({ zul, grim }) do w.leaves() end
    Pass(net, 1810)
    zul.queue(WARSONG)
    Pass(net, SETTLE)
    grim.queue(WARSONG)
    grim.queue(ARATHI)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Zulgar, Grimtusk | queued for | Warsong Gulch | [Ask to join]", "up for two: on the card of the first")
    same(Cards(odoba, net, SHORT + PACE), "", "and no card of his own after it")
    Fine(net, "a group forming")
end

-- However many come one after the other: a card a minute after the first, two after that, then five, each with all who are
-- up for it; no card stays on without end; and a battleground of theirs that had none has one now.
do
    local names = {}
    local net, odoba = Guild(function(net)
        for i = 1, 30 do
            names[i] = "Mate" .. string.char(96 + (i - 1) // 26 + 1) .. string.char(96 + (i - 1) % 26 + 1)
            net.add(names[i], { total = 1000, class = "MAGE", race = "Troll", raceID = 8 })
        end
    end)
    local at, cards, long, longest, card = 0, {}, 0, 0, Card(odoba)
    local function Watch(seconds)
        for _ = 1, seconds * 2 do
            Pass(net, 0.5)
            at, card = at + 0.5, Card(odoba)
            local there = card ~= nil and card:IsVisible()
            if there and long == 0 then cards[#cards + 1] = math.floor(at / 10 + 0.5) * 10 end
            long = there and long + 0.5 or 0
            longest = math.max(longest, long)
        end
    end
    for i = 1, 30 do
        net.worlds[i + 4].queue(ARATHI)
        Watch(20)
    end
    same(table.concat(cards, " "), "0 60 180 480", "thirty in ten minutes: four cards, a minute, two and five apart")
    check(longest > 12 and longest < 28, "none of them stays much longer than one alone: " .. longest)
    same(#odoba.ns.Alerts.Parts().waiting, 1, "those who came after the last wait for the next")
    net.worlds[1 + 4].queue(WARSONG)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "none", "one who has been there for long is no news for another battleground")
    -- Up for two, one of which had a card just now: a card of the other alone.
    for i = 1, 30 do net.worlds[i + 4].leaves() end
    Pass(net, 1810)
    local one, other = net.worlds[5], net.worlds[6]
    one.queue(ARATHI)
    Pass(net, SETTLE)
    same(Read.Alert(odoba):match("Arathi Basin"), ARATHI, "Arathi Basin's card")
    Pass(net, SHORT)
    other.queue(ARATHI)
    other.queue(WARSONG)
    Pass(net, PACE - SHORT)
    same(Read.Alert(odoba), names[2] .. " | queued for | Warsong Gulch | [Ask to join]", "up for that one too: a card of Warsong Gulch, in its turn")
    -- The same where the next card of the one waits for its time already: that has nothing to do with the other one's.
    for i = 1, 30 do net.worlds[i + 4].leaves() end
    Pass(net, 1810)
    for i = 5, 6 do
        net.worlds[i].queue(ARATHI)
        Pass(net, SHORT + SETTLE)
    end
    same(#odoba.ns.Alerts.Parts().waiting, 1, "Arathi Basin had its card, and the next one waits")
    net.worlds[7].queue(ARATHI)
    net.worlds[7].queue(WARSONG)
    same(Cards(odoba, net, 200), names[3] .. " | queued for | Warsong Gulch | [Ask to join] || " .. names[1] .. ", " .. names[2]
        .. " +1 | queued for | Arathi Basin | [Ask to join]", "a card of Warsong Gulch in its turn, and Arathi Basin's next with all three")
    Fine(net, "many, one after the other")
end

-- Who leaves a queue or a battleground while the player is in one tells so, and nothing of it reaches him there. He asks all
-- as he comes out: who is still at it answers, and of whom nothing is heard nothing holds any more.
do
    local net, odoba, grim, zul, mortis = Guild()
    local fire = odoba.fire
    odoba.fire = function(event, ...)
        if event == "CHAT_MSG_ADDON" and odoba.game.lockdown then return end
        return fire(event, ...)
    end
    grim.queue(WARSONG)
    mortis.queue(DARKSPEAR)
    zul.queue(ARATHI, "active")
    Pass(net, 10)
    odoba.queue(ARATHI, "active")
    odoba.game.lockdown = true
    Pass(net, 300)
    grim.leaves()
    zul.leaves()
    Pass(net, 60)
    odoba.game.lockdown = false
    odoba.leaves()
    Pass(net, 100)
    same(List(odoba), "Battlegrounds\nMortis / Darkspear | Ask to join\n2 more online ›",
        "a hundred seconds after his match: who is in a queue, and no one else")
    same(Number(odoba), "1", "and so at the minimap")
    odoba.queue(WARSONG)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "none", "he queues where one was before: nobody is up for it")
    Fine(net, "who left while he was in a match")
end

-- A friend of the other side in the game's own list of queues: no alert, no group of his; one of his own side is.
do
    local net, odoba = Guild()
    local function Friend(name, number, side)
        return { { characterName = name .. " Madeup", isOnline = true, clientProgram = "WoW", wowProjectID = 5,
            gameAccountID = number, playerGuid = "Player-9-" .. number, factionName = side, className = "Mage",
            classFilename = "MAGE", characterLevel = 60, areaName = "Stonard" } }
    end
    odoba.game.bnet = { Friend("Moonwhisper", 77, "Alliance"), Friend("Plainstrider", 78, "Horde") }
    odoba.fire("BN_FRIEND_INFO_CHANGED", 1)
    Pass(net, 1)
    odoba.game.social = { { guid = "Party-1", queue = WARSONG, members = { "Player-9-77" } } }
    odoba.fire("SOCIAL_QUEUE_UPDATE", "Party-1", 1)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "none", "of the other side: no alert")
    for _, group in ipairs((odoba.ns.Queue.Groups())) do
        check(not group.leader:find("Moonwhisper"), "nor a group on the page")
    end
    odoba.game.social[2] = { guid = "Party-2", queue = ARATHI, members = { "Player-9-78" } }
    odoba.fire("SOCIAL_QUEUE_UPDATE", "Party-2", 1)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Plainstrider | queued for | Arathi Basin | [Ask to join]", "of his own side: one")
    Fine(net, "friends of the other side")
end

-- One of a full party who does not lead it has no one to suggest: no alert, no button. Who leads it has, as it may become a
-- raid; and one of a party with room.
do
    local net, odoba, grim, zul, mortis = Guild(function(net)
        for _, name in ipairs({ "Velka", "Kazgar" }) do net.add(name, { total = 2000, class = "MAGE", race = "Troll", raceID = 8 }) end
    end)
    local velka, kazgar = net.worlds[5], net.worlds[6]
    net.group({ zul, odoba, grim, mortis, velka })
    Pass(net, SETTLE)
    kazgar.queue(WARSONG)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "none", "a member of a full party: no alert")
    local group = odoba.ns.Queue.Group(kazgar.full)
    same(table.concat({ tostring(odoba.ns.Queue.Way(group)), (select(2, odoba.ns.Queue.Way(group))) }, " "), "nil own", "his own group is full")
    same(zul.ns.Queue.Way(zul.ns.Queue.Group(kazgar.full)), "invite", "who leads it can: the game asks to make it a raid")
    net.group({ velka })
    net.group({ zul, odoba, grim, mortis })
    Pass(net, SETTLE)
    same(odoba.ns.Queue.Way(odoba.ns.Queue.Group(kazgar.full)), "suggest", "with room for one more he can suggest")
    Fine(net, "a full party")
end

-- Where he would invite each of them: one button for all, as many at once as his party has room for.
do
    local names = { "Velka", "Kazgar", "Skarn", "Hexla", "Moktar" }
    local net, odoba = Guild(function(net)
        for i, name in ipairs(names) do net.add(name, { total = 1000 * i, class = "MAGE", race = "Troll", raceID = 8 }) end
    end)
    for i = 1, 4 do
        net.worlds[i + 4].ns.Queue.Look("bg:489")
        Pass(net, SETTLE)
    end
    same(Read.Alert(odoba), "Velka, Kazgar +2 | are up for | Warsong Gulch | [Invite all (4)]", "four of them: one button")
    same(Tip(odoba, Card(odoba).chip), "Invite all | Velka, Kazgar, Skarn, Hexla | Click: invite all of them",
        "whom it invites: as many as his party has room for, and nothing more to say")
    same(table.concat(Places(odoba, Card(odoba)).wrong, "; "), "", "nothing out of place in it")
    odoba.click(Card(odoba).chip)
    same(table.concat(odoba.invited, ","), "Velka,Kazgar,Skarn,Hexla", "a click invites all four")
    same(Read.Alert(odoba), "Velka, Kazgar +2 | are up for | Warsong Gulch | (Invited)", "and says so")
    same(Tip(odoba, Card(odoba).chip), "Click: invite them to your group", "the button now the first one's own")
    Pass(net, SHORT)
    same(Read.Alert(odoba), "none", "then it goes")
    Pass(net, 31)
    net.worlds[9].ns.Queue.Look("bg:489")
    Pass(net, 20)
    same(Read.Alert(odoba), "Velka, Kazgar +3 | are up for | Warsong Gulch | [Invite all (5)]", "one more: all five again")
    same(Tip(odoba, Card(odoba).chip):match("of them | (.+)$"),
        "A party holds 5. Once it's full, click again: the game asks to make it a raid.", "more than a party holds: said so")
    odoba.invited = {}
    odoba.click(Card(odoba).chip)
    same(#odoba.invited, 4, "four at once")
    Fine(net, "invite all on the card")
end

-- As he begins one himself, who of his is up for it already, at once; none where there is nobody, nor as he comes into the
-- world, nor for a queue he is still in as he comes out of a battleground.
do
    local net, odoba, _, zul, mortis = Guild(function(net)
        net.add("Velka", { total = 2000, class = "MAGE", race = "Troll", raceID = 8 })
    end)
    zul.ns.Queue.Look("bg:489")
    Pass(net, 1)
    net.worlds[5].ns.Queue.Look("bg:489")
    mortis.queue(ALTERAC)
    Pass(net, 400)
    same(Read.Alert(odoba), "none", "their own cards have come and gone")
    odoba.queue(ARATHI)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "none", "in Arathi's queue, which nobody else is in: none")
    odoba.fight()
    odoba.queue(WARSONG)
    Pass(net, SETTLE)
    odoba.leaves(WARSONG)
    Pass(net, SETTLE)
    odoba.inFight = false
    Pass(net, 5)
    same(Read.Alert(odoba), "none", "out of Warsong's queue by the end of a fight, still in Arathi's: none")
    odoba.leaves()
    Pass(net, SETTLE)
    odoba.fight()
    Pick(odoba, 1)
    Pass(net, 0.5)
    same(Read.Alert(odoba), "none", "up for Warsong in a fight: held back")
    Pick(odoba, 1)
    odoba.inFight = false
    Pass(net, 5)
    same(Read.Alert(odoba), "none", "not up for it any more once out of the fight: none")
    Pick(odoba, 2)
    Pass(net, 0.5)
    same(Read.Alert(odoba), "none", "up for Arathi, which nobody is: none")
    Pick(odoba, 1)
    Pass(net, 0.5)
    same(Read.Alert(odoba), "Zulgar, Velka | are up for | Warsong Gulch | [Invite all (2)]", "up for Warsong: at once, who is too")
    Pass(net, SHORT)
    odoba.queue(ALTERAC)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Mortis | queued for | Alterac Valley | [Invite]", "in a queue himself: at once, within the minute")
    Pass(net, SHORT)
    odoba = net.again(odoba, 5)
    net.login(odoba, true)
    Pass(net, 20)
    same(Read.Alert(odoba), "none", "a reload: nothing he has just begun")
    odoba.leaves(ALTERAC)
    Pass(net, SETTLE)
    odoba.queue(WARSONG)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Zulgar, Velka | are up for | Warsong Gulch | [Invite all (2)]", "out of Alterac's queue, into Warsong's")
    same(Tip(odoba, Card(odoba).chip):match("of them | (.+)$"), "You're queued already: to be sure of the same game, you have "
        .. "to leave your queue and queue again once they're in.", "queued himself: said so, as on the page")
    Pass(net, SHORT)
    odoba.queue(ALTERAC, "active")
    Pass(net, 60)
    odoba.leaves(ALTERAC)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "none", "out of Alterac, still in Warsong's queue: no news")
    Pass(net, SHORT)
    same(Read.Alert(odoba), "none", "nor later")
    Fine(net, "what he begins")
end

-- Behind a loading screen on his way about the world the game may tell of no queue for some seconds: the one he has been in
-- all the while is no news then, neither to him nor to the others; one he came into right before the screen is.
do
    local net, odoba, grim, zul = Guild()
    zul.ns.Queue.Look("bg:529")
    Pass(net, 400)
    -- So many seconds in the queue, then on a journey, and so many until the game tells of it again.
    local function Journey(long, gap)
        odoba.leaves()
        Pass(net, SETTLE)
        odoba.queue(ARATHI)
        if long > 0 then Pass(net, long) end
        local its = odoba.game.queues[1]
        odoba.game.queues[1] = false
        odoba.travel(odoba.game.map == 1454 and 1446 or 1454)
        Pass(net, gap)
        same(Read.Alert(odoba), "none", "nothing in view behind the loading screen")
        odoba.game.queues[1] = its
        odoba.fire("UPDATE_BATTLEFIELD_STATUS", 1)
        return Cards(odoba, net, 30)
    end
    local CARD = "Zulgar | is up for | Arathi Basin | [Invite]"
    same(Journey(120, 3), "", "in it for two minutes: the card has been, and does not come again")
    same(Journey(0, 20), CARD, "in it since right before the loading screen: it comes behind it")
    same(Journey(0, 50), CARD, "and behind a slow one")
    same(Journey(0, 70), "", "but not after more than a minute")
    same(Read.Alert(grim), "none", "nor is any of it news to the others")
    Fine(net, "loading screens in a queue")
end

-- What waits: a question first, the card in view stays; then what he has just begun himself, in the order it came, without
-- the minute between; the rest in their turn, a battleground's next card not before its time. A waiting card all of which a
-- card of a battleground shows goes. Too many: of what matters least the oldest goes.
-- Darkspear Islands with a Call to Arms and a button for all: everything in its place, the emblem of who leads the first.
do
    local net, odoba, grim, zul, mortis = Guild(function(net)
        net.add("Velka", { total = 2000, class = "MAGE", race = "Troll", raceID = 8 })
        net.add("Kazgar", { total = 30000, class = "HUNTER", race = "Orc", raceID = 2 })
        net.add("Hexla", { total = 5000, class = "WARLOCK", race = "Scourge", raceID = 5 })
        net.add("Skarn", { total = 2000, class = "MAGE", race = "Troll", raceID = 8 })
        net.add("Ashka", { total = 2000, class = "MAGE", race = "Troll", raceID = 8 })
    end)
    local velka, kazgar, hexla, skarn, ashka = net.worlds[5], net.worlds[6], net.worlds[7], net.worlds[8], net.worlds[9]
    odoba.game.call = 1157
    kazgar.ns.Queue.Look("bg:2997")
    Pass(net, 1)
    hexla.ns.Queue.Look("bg:2997")
    Pass(net, PACE + SHORT + SETTLE)
    same(Read.Alert(odoba), "none", "their card has come and gone")
    zul.queue(ALTERAC)
    Pass(net, SETTLE)
    same(Read.Alert(odoba):match("^%S+"), "Zulgar", "one in view")
    velka.env.C_ChatInfo.SendAddonMessage("KinetixPVP", "J1", "WHISPER", "Odoba Madeup")
    Pass(net, 3)
    same(Read.Alert(odoba):match("^%S+"), "Zulgar", "a question: the one in view stays")
    Pick(odoba, 4)
    Pass(net, 0.5)
    same(Read.Alert(odoba):match("^%S+"), "Zulgar", "and what he begins")
    Pass(net, SHORT)
    same(Read.Alert(odoba), "Velka | asks to join your group | [Invite]", "then the question, before what he began")
    grim.queue(WARSONG)
    Pass(net, SETTLE)
    mortis.queue(ARATHI)
    Pass(net, SETTLE)
    Pick(odoba, 1)
    Pass(net, 0.5)
    skarn.queue(ALTERAC)
    Pass(net, SETTLE)
    ashka.queue(ARATHI)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Velka | asks to join your group | [Invite]", "the question stays")
    odoba.click(Card(odoba).cross)
    Pass(net, 2)
    same(Read.Alert(odoba), "Kazgar, Hexla | are up for | Darkspear | Call to Arms | [Invite all (2)]",
        "then what he has just begun, without waiting for the minute")
    local card = Card(odoba)
    local field, called = card.field.points[1][4] + card.field:GetUnboundedStringWidth(), card.called.points[1][4]
    check(field < called, ("the name ends before its Call to Arms: %g, %g"):format(field, called))
    local ends, chip = called + card.called:GetUnboundedStringWidth(), card.chip.points[1][4]
    check(ends <= chip, ("which ends before the button: %g, %g"):format(ends, chip))
    same(table.concat(Places(odoba, card).wrong, "; "), "", "nothing out of place in it")
    same(Emblem(odoba), odoba.ns.char.people["Kazgar Madeup"].rank, "the emblem of who leads the first of them")
    same(Cards(odoba, net, 2 * PACE + 3 * SHORT), "Grimtusk | queued for | Warsong Gulch | [Ask to join] || Mortis, Ashka"
        .. " | queued for | Arathi Basin | [Ask to join] || Zulgar, Skarn | queued for | Alterac Valley | [Ask to join]",
        "then the next he began, with Grimtusk's own in it; then Arathi's, two in one; Alterac's second, which had its first")
    Fine(net, "what waits")
end
do
    local net, odoba, grim, zul, mortis = Guild(function(net)
        net.add("Velka", { total = 2000, class = "MAGE", race = "Troll", raceID = 8 })
        net.add("Kazgar", { total = 30000, class = "HUNTER", race = "Orc", raceID = 2 })
    end)
    -- In a fight nothing comes. A card for each battleground: three wait, of the four the first has gone; Alterac's second,
    -- not due yet, is none of the three.
    net.worlds[5].queue(ALTERAC)
    Pass(net, SETTLE + SHORT)
    odoba.fight()
    for i, w in ipairs({ net.worlds[6], zul, mortis, grim }) do
        w.queue(({ ALTERAC, WARSONG, ARATHI, "Darkspear Islands" })[i])
        Pass(net, SETTLE)
    end
    same(#odoba.ns.Alerts.Parts().waiting, 4, "three, and the next of Alterac's")
    net.worlds[6].queue(WARSONG)
    Pass(net, SETTLE)
    same(#odoba.ns.Alerts.Parts().waiting, 4, "one more for one of them: on its card")
    -- A group with room, up for nothing yet: a fourth.
    odoba.ns.Alerts.Greet("Skarn Madeup")
    same(#odoba.ns.Alerts.Parts().waiting, 4, "one more of its own: the oldest of the least has gone")
    -- News waits besides, as many again.
    for i = 1, 4 do odoba.ns.Alerts.News(({ "Velka", "Kazgar", "Zulgar", "Mortis" })[i] .. " Madeup", { rank = 8 + i }) end
    same(#odoba.ns.Alerts.Parts().waiting, 7, "four news: the oldest of those has gone")
    odoba.inFight = false
    local seen = Cards(odoba, net, 8 * PACE)
    check(not seen:find("Warsong"), "that was Warsong Gulch's: " .. seen)
    local at = 0
    for _, word in ipairs({ "Alterac Valley", "Arathi Basin", "Darkspear Islands", "Rank 10", "Rank 11", "Rank 12" }) do
        local found = seen:find(word, 1, true)
        check(found and found > at, word .. " in its turn: " .. seen)
        at = found or at
    end
    check(not seen:find("Rank 9", 1, true), "but the oldest news: " .. seen)
    Fine(net, "too many wait")
end

-- One comes for a battleground a waiting card is about: that card is the battleground's now, and counts them all; a waiting
-- card all of which it shows goes; the rest keep their turn. One comes for one a card in view is about: the same.
do
    local net, odoba, grim, zul, mortis = Guild(function(net)
        for _, name in ipairs({ "Velka", "Kazgar", "Hexla", "Skarn" }) do
            net.add(name, { total = 2000, class = "MAGE", race = "Troll", raceID = 8 })
        end
    end)
    local velka, kazgar, hexla, skarn = net.worlds[5], net.worlds[6], net.worlds[7], net.worlds[8]
    velka.env.C_ChatInfo.SendAddonMessage("KinetixPVP", "J1", "WHISPER", "Odoba Madeup")
    Pass(net, 3)
    same(Read.Alert(odoba), "Velka | asks to join your group | [Invite]", "a question in view")
    grim.queue(WARSONG)
    Pass(net, SETTLE)
    zul.queue(ARATHI)
    Pass(net, SETTLE)
    mortis.queue(ALTERAC)
    Pass(net, SETTLE)
    grim.queue(ARATHI)
    Pass(net, SETTLE)
    kazgar.queue(ARATHI)
    Pass(net, SETTLE)
    odoba.click(Card(odoba).cross)
    same(Cards(odoba, net, PACE + SHORT + PACE + SHORT), "Grimtusk, Zulgar +1 | queued for | Arathi Basin | [Ask to join] || "
        .. "Mortis | queued for | Alterac Valley | [Ask to join]", "Grimtusk's card is Arathi's now, with Kazgar, by who "
        .. "has been queued longest; Zulgar's own goes, it is all on it; Mortis's keeps its turn")
    for _, w in ipairs({ grim, zul, mortis, kazgar }) do w.leaves() end
    Pass(net, SETTLE)
    velka.env.C_ChatInfo.SendAddonMessage("KinetixPVP", "J1", "WHISPER", "Odoba Madeup")
    Pass(net, 3)
    same(Read.Alert(odoba), "Velka | asks to join your group | [Invite]", "a question in view again")
    hexla.queue(DARKSPEAR)
    Pass(net, SETTLE)
    skarn.queue(WARSONG)
    Pass(net, SETTLE)
    hexla.queue(WARSONG)
    Pass(net, SETTLE)
    odoba.click(Card(odoba).cross)
    Pass(net, 2)
    same(Read.Alert(odoba), "Hexla | queued for | Darkspear, Warsong | [Ask to join]", "Hexla's at once: the last was long ago")
    velka.queue(WARSONG)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Hexla, Skarn +1 | queued for | Warsong Gulch | [Ask to join]", "Velka for Warsong: Warsong's")
    same(Cards(odoba, net, SHORT + PACE + SHORT), "", "Skarn's own goes, it is all on it")
    Fine(net, "a card turns")
end

-- A battleground's card and its alerts: off for another one, it stays; off for its own, it goes at once, and one that waits
-- does not come. Begun twice while another card is in view: it comes once. One group of two: by who leads it, in his
-- class's color.
do
    local net, odoba, grim, zul, mortis = Guild(function(net)
        for _, name in ipairs({ "Velka", "Kazgar" }) do
            net.add(name, { total = 2000, class = "MAGE", race = "Troll", raceID = 8 })
        end
    end)
    local velka, kazgar = net.worlds[5], net.worlds[6]
    net.group({ grim, mortis })
    grim.ns.Queue.Look("bg:529")
    Pass(net, 1)
    zul.ns.Queue.Look("bg:489")
    Pass(net, PACE + SHORT)
    Pass(net, PACE)
    same(Read.Alert(odoba), "none", "their own cards have come and gone")
    Pick(odoba, 2)
    Pass(net, 0.5)
    same(Read.Alert(odoba), "Grimtusk +1 | are up for | Arathi Basin | [Ask to join]", "one group of two: by who leads it")
    same(Tone(Card(odoba).name.color), Tone(odoba.ns.Share.Tone(odoba.ns.char.people["Grimtusk Madeup"])),
        "in his class's color")
    local quiet, Alerts = odoba.ns.db.quiet, odoba.ns.Alerts
    quiet["bg:489"] = true
    Alerts.Off()
    same(Read.Alert(odoba):match("^%S+"), "Grimtusk", "Warsong off: it stays")
    quiet["bg:529"] = true
    Alerts.Off()
    same(Read.Alert(odoba), "none", "Arathi off: it goes at once")
    quiet["bg:489"], quiet["bg:529"] = nil, nil
    Pick(odoba, 2)
    Pass(net, PACE)
    velka.queue(ALTERAC)
    Pass(net, SETTLE)
    same(Read.Alert(odoba):match("^%S+"), "Velka", "another one in view")
    for _ = 1, 3 do Pick(odoba, 1) end
    Pass(net, 0.5)
    same(Read.Alert(odoba):match("^%S+"), "Velka", "up for Warsong, not, and again: the one in view stays")
    Pass(net, SHORT)
    same(Read.Alert(odoba), "Zulgar | is up for | Warsong Gulch | [Invite]", "then Warsong's")
    Pass(net, SHORT)
    same(Read.Alert(odoba), "none", "once")
    kazgar.queue(ALTERAC)
    Until(odoba, net, PACE)
    same(Read.Alert(odoba), "Velka, Kazgar | queued for | Alterac Valley | [Ask to join]", "Alterac's in view")
    Pick(odoba, 1)
    Pick(odoba, 1)
    Pass(net, 0.5)
    quiet["bg:489"] = true
    Alerts.Off()
    same(Read.Alert(odoba):match("^%S+"), "Velka,", "Warsong off: Alterac's stays")
    Pass(net, SHORT)
    same(Read.Alert(odoba), "none", "and Warsong's, which waited, does not come")
    quiet["bg:489"] = nil
    Fine(net, "alerts off")
end

-- A question in view stays a question, whoever comes for a battleground of the one who asks.
do
    local net, odoba, grim, zul = Guild()
    zul.queue(WARSONG)
    Pass(net, PACE + SHORT)
    same(Read.Alert(odoba), "none", "his card has come and gone")
    zul.env.C_ChatInfo.SendAddonMessage("KinetixPVP", "J1", "WHISPER", "Odoba Madeup")
    Pass(net, 3)
    same(Read.Alert(odoba), "Zulgar | asks to join your group | [Invite]", "a question")
    grim.queue(WARSONG)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Zulgar | asks to join your group | [Invite]", "one more for the battleground he is queued for: "
        .. "still the question")
    Fine(net, "a question in view")
end

-- He begins one a waiting card is about: that card goes into his, which comes at once; and for theirs, though he is no
-- longer up for it by then.
do
    local net, odoba, grim, zul = Guild(function(net)
        net.add("Velka", { total = 2000, class = "MAGE", race = "Troll", raceID = 8 })
    end)
    local velka = net.worlds[5]
    zul.queue(ALTERAC)
    Pass(net, SETTLE)
    velka.env.C_ChatInfo.SendAddonMessage("KinetixPVP", "J1", "WHISPER", "Odoba Madeup")
    Pass(net, 3)
    Pass(net, SHORT)
    same(Read.Alert(odoba), "Velka | asks to join your group | [Invite]", "a question in view, a card just before it")
    grim.queue(WARSONG)
    Pass(net, SETTLE)
    Pick(odoba, 1)
    Pass(net, 0.5)
    Pick(odoba, 1)
    Pass(net, 0.5)
    odoba.click(Card(odoba).cross)
    Pass(net, 2)
    same(Read.Alert(odoba), "Grimtusk | queued for | Warsong Gulch | [Ask to join]", "his card, at once, for Grimtusk's sake")
    same(Cards(odoba, net, SHORT + PACE + SHORT), "", "Grimtusk's own does not come after it")
    Fine(net, "into his")
end

-- He begins one the card in view is about: it counts them all in place, and stays as long again; none after it.
do
    local net, odoba, _, zul = Guild()
    zul.queue(ARATHI)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Zulgar | queued for | Arathi Basin | [Ask to join]", "a card in view")
    Pass(net, 6)
    odoba.ns.Go("look")
    local many = #odoba.sounds
    Seen(odoba).Click("Arathi")
    same(Cards(odoba, net, 8), "", "he clicks Arathi: it stays")
    same(#odoba.sounds - many, 1, "the click's sound alone: no new card")
    same(Read.Alert(odoba), "Zulgar | queued for | Arathi Basin | [Ask to join]", "as long again")
    same(Cards(odoba, net, SHORT + PACE), "", "none after it")
    Fine(net, "he begins one in view")
end

-- Too many wait: of what matters least the oldest goes; a question waits whatever else does.
do
    local net, odoba, grim, zul, mortis = Guild(function(net)
        for _, name in ipairs({ "Velka", "Kazgar", "Hexla" }) do
            net.add(name, { total = 2000, class = "MAGE", race = "Troll", raceID = 8 })
        end
    end)
    local velka, kazgar, hexla = net.worlds[5], net.worlds[6], net.worlds[7]
    velka.env.C_ChatInfo.SendAddonMessage("KinetixPVP", "J1", "WHISPER", "Odoba Madeup")
    Pass(net, 3)
    same(Read.Alert(odoba), "Velka | asks to join your group | [Invite]", "a question in view")
    grim.queue(WARSONG)
    Pass(net, SETTLE)
    zul.queue(ARATHI)
    Pass(net, SETTLE)
    mortis.queue(ALTERAC)
    Pass(net, SETTLE)
    kazgar.queue(DARKSPEAR)
    Pass(net, SETTLE)
    hexla.env.C_ChatInfo.SendAddonMessage("KinetixPVP", "J1", "WHISPER", "Odoba Madeup")
    Pass(net, 3)
    hexla.env.C_ChatInfo.SendAddonMessage("KinetixPVP", "J1", "WHISPER", "Odoba Madeup")
    Pass(net, 3)
    odoba.click(Card(odoba).cross)
    Pass(net, 2)
    same(Read.Alert(odoba), "Hexla | asks to join your group | [Invite]", "the other question next, once though she asked twice")
    odoba.click(Card(odoba).cross)
    Pass(net, 0.5)
    same(Read.Alert(odoba), "Zulgar | queued for | Arathi Basin | [Ask to join]", "then the oldest that is left, at once")
    same(Cards(odoba, net, 2 * PACE + 4), "Mortis | queued for | Alterac Valley | [Ask to join] || Kazgar | queued for | "
        .. "Darkspear Islands | [Ask to join]", "Grimtusk's, the oldest, went for Kazgar's; the rest in their turn")
    Fine(net, "too many wait")
end

-- A Call to Arms this week: beside the battleground's name; of one up for several, the card names that one alone, while he
-- wants alerts for it.
do
    local net, odoba, grim, zul = Guild()
    odoba.game.call = 3
    zul.queue(ARATHI)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Zulgar | queued for | Arathi | Call to Arms | [Ask to join]", "beside its name")
    local card = Card(odoba)
    local field, called = card.field.points[1][4] + card.field:GetUnboundedStringWidth(), card.called.points[1][4]
    check(field < called, ("the name ends before it: %g, %g"):format(field, called))
    local ends, chip = called + card.called:GetUnboundedStringWidth(), card.chip.points[1][4]
    check(ends <= chip, ("it ends before the button: %g, %g"):format(ends, chip))
    same(table.concat(Places(odoba, card).wrong, "; "), "", "nothing out of place in it")
    Pass(net, 330)
    grim.queue(WARSONG)
    grim.queue(ARATHI)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Grimtusk | queued for | Arathi | Call to Arms | [Ask to join]", "up for two: that one alone")
    odoba.ns.db.quiet["bg:529"] = true
    odoba.ns.Alerts.Off()
    same(Read.Alert(odoba), "Grimtusk | queued for | Warsong, Arathi | [Ask to join]", "its alerts off: both, and nothing more")
    odoba.ns.db.quiet["bg:529"] = nil
    odoba.game.call = 2
    Pass(net, SHORT)
    zul.leaves()
    Pass(net, 1810)
    zul.queue(ARATHI)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Zulgar | queued for | Arathi Basin | [Ask to join]", "none for Arathi any more: no word of it")
    Fine(net, "the Call to Arms")
end

-- The sound: with each alert and each question, and none once it is off.
do
    local net, odoba, grim, zul = Guild()
    local heard, names = {}, {}
    for name, id in pairs(odoba.env.SOUNDKIT) do names[id] = name end
    odoba.env.PlaySound = function(id) heard[#heard + 1] = names[id] end
    zul.queue(WARSONG)
    Pass(net, SETTLE)
    same(table.concat(heard, " "), "UI_71_SOCIAL_QUEUEING_TOAST", "an alert is heard")
    -- A question comes at once, whatever alert waits for its minute.
    grim.queue(ARATHI)
    Pass(net, SHORT)
    same(Read.Alert(odoba), "none", "the next alert waits for its minute")
    zul.env.C_ChatInfo.SendAddonMessage("KinetixPVP", "J1", "WHISPER", "Odoba Madeup")
    Pass(net, 3)
    same(Read.Alert(odoba), "Zulgar | asks to join your group | [Invite]", "a question does not")
    same(heard[2], "READY_CHECK", "and is heard")
    odoba.click(Card(odoba).cross)
    Turn(odoba, "sound", false)
    Pass(net, PACE - 10)
    same(Read.Alert(odoba):match("^%S+") .. " " .. #heard, "Grimtusk 2", "off: seen, not heard")
    Fine(net, "the sound")
end

-- What gives no alert keeps back none that comes after it: a battleground whose alerts are off, and then one more; one who
-- plays as he comes into the world, and queues anew.
do
    local net, odoba, _, zul, mortis = Guild()
    odoba.ns.db.quiet["bg:30"] = true
    zul.queue(ALTERAC)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "none", "Alterac Valley is off")
    Pass(net, 200)
    zul.queue(WARSONG)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Zulgar | queued for | Alterac, Warsong | [Ask to join]", "a queue more, which is not off: it comes")
    Pass(net, 200)
    zul.queue(ARATHI)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "none", "and a third one within the half hour is no news")
    mortis.queue(WARSONG, "active")
    Pass(net, SETTLE)
    odoba = net.again(odoba, 100)
    net.login(odoba)
    Pass(net, 20)
    same(Read.Alert(odoba), "none", "he plays")
    mortis.leaves()
    mortis.queue(ARATHI)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Mortis | queued for | Arathi Basin | [Ask to join]", "and queues anew: nothing was told of him yet")
    Pass(net, SHORT)
    mortis.leaves()
    mortis.queue(WARSONG, "active")
    Pass(net, 1200)
    mortis.leaves()
    Pass(net, 700)
    mortis.queue(ARATHI)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "none", "but once it was, not after each battleground")
    Fine(net, "what gives no alert")
end

-- The boxes on the page Settings: an alert in view goes as one for a battleground is turned off; sharing turned off there tells
-- the others at once.
do
    local net, odoba, _, zul = Guild()
    local function Box(key)
        Boxes.Click(odoba, key)
    end
    zul.queue(WARSONG)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Zulgar | queued for | Warsong Gulch | [Ask to join]", "in view")
    Box("bg:489")
    same(Read.Alert(odoba) .. " " .. tostring(odoba.ns.db.quiet["bg:489"]), "none true", "off: gone")
    local before = #odoba.sent
    Box("share:guild")
    Pass(net, 5)
    same(net.said(odoba, before + 1) .. " " .. tostring(zul.ns.char.people["Odoba Madeup"]), "GUILD F nil", "sharing off: they forget him")
    before = #odoba.sent
    Box("share:guild")
    Pass(net, 5)
    same(net.said(odoba, before + 1):sub(1, 7) .. " " .. type(zul.ns.char.people["Odoba Madeup"]), "GUILD H table", "on again: told")
    Fine(net, "the boxes")
end

-- The game's own list of who is in a queue, and what his addon tells: whichever of the two comes first, there is one alert.
do
    local net, odoba, _, zul = Guild()
    local function Tells(name)
        odoba.game.social = name and { { guid = "Party-1", queue = name, members = { "Player-1-Zulgar" } } } or {}
        odoba.fire("SOCIAL_QUEUE_UPDATE")
    end
    zul.queue(WARSONG)
    Tells(WARSONG)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Zulgar | queued for | Warsong Gulch | [Ask to join]", "the game's list, then his own word")
    odoba.click(Card(odoba).cross)
    Tells(WARSONG)
    Pass(net, PACE + 5)
    same(Read.Alert(odoba), "none", "and no second one")
    -- One who runs the addon and shares nothing: the game's list is all there is of him.
    zul.leaves()
    Tells()
    Turn(zul, "share", false)
    Pass(net, 1810)
    zul = net.again(zul, 60)
    net.login(zul)
    Pass(net, 20)
    zul.queue(WARSONG)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "none", "he tells nothing himself")
    Tells(WARSONG)
    Pass(net, 1)
    same(Read.Alert(odoba), "Zulgar | queued for | Warsong Gulch | [Ask to join]", "the game does")
    Fine(net, "the game's own list")
end

-- A question that a fight took away comes again after it, as long as it is not a minute old.
do
    local net, odoba, _, zul = Guild()
    local function Ask() zul.env.C_ChatInfo.SendAddonMessage("KinetixPVP", "J1", "WHISPER", "Odoba Madeup") end
    Ask()
    Pass(net, 4)
    same(Read.Alert(odoba), "Zulgar | asks to join your group | [Invite]", "asked")
    odoba.fight()
    Pass(net, 10)
    same(Read.Alert(odoba), "none", "a fight begins: no time for it")
    odoba.peace()
    Pass(net, 5)
    same(Read.Alert(odoba), "Zulgar | asks to join your group | [Invite]", "after it: asked again")
    odoba.click(Card(odoba).cross)
    Pass(net, 5)
    same(Read.Alert(odoba), "none", "answered: gone for good")
    Ask()
    Pass(net, 4)
    odoba.fight()
    Pass(net, 65)
    odoba.peace()
    Pass(net, 5)
    same(Read.Alert(odoba), "none", "a long fight: it is over by then")
    Fine(net, "a question in a fight")
end

-- One who comes out of a battleground and queues again: in the queue at once, though the guild's list still has him in there.
-- One who has gone, and comes back up for nothing: nothing is left of what he was.
do
    local net, odoba, _, zul = Guild()
    zul.queue(WARSONG, "active")
    net.zone(zul, WARSONG)
    Pass(net, SETTLE)
    odoba.fire("GUILD_ROSTER_UPDATE", false)
    Pass(net, 1)
    same(First(odoba), "1 | Zulgar / In Warsong Gulch, <1 min", "he plays")
    zul.leaves()
    zul.queue(ARATHI)
    Pass(net, SETTLE)
    same(First(odoba), "1 | Zulgar / Arathi | Ask to join", "queued again: in the queue, by his own word")
    Lacks(odoba, "In Warsong", "and nowhere else")
    -- The list read anew has him inside again, before he could tell it himself: that is newer.
    Pass(net, 20)
    odoba.fire("GUILD_ROSTER_UPDATE", false)
    Pass(net, 1)
    same(First(odoba), "1 | Zulgar / In Warsong Gulch", "the zone, once it is the newer of the two")
    net.zone(zul, nil)
    odoba.fire("GUILD_ROSTER_UPDATE", false)
    Pass(net, 1)
    same(First(odoba), "1 | Zulgar / Arathi | Ask to join", "out of it: in the queue still")
    -- Gone without a word, as after a crash, right after he was heard; back again, and up for nothing.
    zul.queue(WARSONG)
    Pass(net, 3)
    net.logout(zul)
    Pass(net, 5)
    Lacks(odoba, "Zulgar", "offline: gone")
    -- Without the addon now: he is back in the guild's list, and says nothing.
    for _, its in ipairs(odoba.game.members) do
        if its.name == zul.full then its.online = true end
    end
    odoba.fire("GUILD_ROSTER_UPDATE", false)
    Pass(net, 1)
    Lacks(odoba, "Zulgar", "back: not in the queue he was in before")
    same(Of(odoba, "Zulgar"), "Zulgar | 150 to Grunt | 812 kills | Whisper | Invite", "but online, on Guild")
    Fine(net, "playing, and queued again")
end

-- What he is up for lasts two hours, then it is over for him and for the others; told again it lasts anew. A reload does not
-- make it longer.
do
    local net, odoba, _, zul = Guild()
    zul.ns.Page("groups")
    Pick(zul, 1)
    Pass(net, 3600)
    same(Up(odoba, "Zulgar"), "Looking for group | Warsong Gulch: 1 h 0 min", "an hour later: still")
    Pick(zul, 2)
    Pass(net, 4000)
    same(Up(odoba, "Zulgar"), "Looking for group | Warsong Gulch: 1 h 6 min | Arathi Basin: 1 h 6 min", "one more clicked: two hours from then")
    local again = net.again(zul, 5)
    net.login(again, true)
    Pass(net, 20)
    again.ns.Page("groups")
    local BOTH = "[Warsong], [Arathi], Alterac, Darkspear, World PVP, Week 1 | ‹ Groups | Up for Warsong or Arathi | Tell the guild"
    same(Himself(again), BOTH, "a reload keeps it")
    local from = #again.sent
    Pass(net, 3100)
    same(Himself(again), BOTH, "just before")
    Pass(net, 200)
    same(Himself(again), "Warsong, Arathi, Alterac, Darkspear, World PVP, Week 1 | ‹ Groups | Pick what you want to do", "two hours: over")
    same(Told(again, from + 1), "GUILD Q1;;;;;;", "and told, once")
    Lacks(odoba, "Zulgar", "the others know")
    same(again.env.KinetixPVPForeverChar.looking, nil, "and nothing is kept of it")
    -- One whose word never came: the others' own clocks end it.
    odoba.fire("CHAT_MSG_ADDON", "KinetixPVP", "Q1;60;1;Grimtusk Madeup;;;489:" .. math.floor(odoba.server) - 7100, "GUILD",
        "Grimtusk Madeup")
    Pass(net, 1)
    same(Up(odoba, "Grimtusk"), "Looking for group | Warsong Gulch: 1 h 58 min", "nearly two hours")
    Pass(net, 160)
    Lacks(odoba, "Grimtusk", "over, though nobody said so")
    Fine(net, "two hours")
end

-- In a battleground there is none; the ones that came meanwhile are told once he is out, if they hold.
do
    local net, odoba, _, zul = Guild(function(net)
        for _, name in ipairs({ "Ashka", "Ulgra" }) do net.add(name, { total = 3000, class = "MAGE", raceID = 2 }) end
    end)
    odoba.queue(WARSONG, "active")
    zul.queue(ARATHI)
    Pass(net, 20)
    same(Read.Alert(odoba), "none", "none in a battleground")
    same(Himself(odoba), "[Warsong], (Arathi), (Alterac), (Darkspear), (World PVP) | ‹ Groups | In Warsong Gulch, <1 min",
        "nothing more to be up for in there")
    odoba.leaves()
    Pass(net, 5)
    same(Read.Alert(odoba), "Zulgar | queued for | Arathi Basin | [Ask to join]", "out of it: told")
    -- A long game, and more have queued meanwhile than wait: one card of each battleground. Of Alterac, where both began long
    -- ago, none; of Arathi, where the last of them has just queued, one that counts all three in its queue.
    zul.leaves()
    Pass(net, 1810)
    odoba.queue(WARSONG, "active")
    for i, w in ipairs({ zul, net.worlds[2], net.worlds[4], net.worlds[5] }) do
        w.queue(i % 2 == 0 and ARATHI or ALTERAC)
        Pass(net, 300)
    end
    net.worlds[6].queue(ARATHI)
    Pass(net, 30)
    odoba.leaves()
    Pass(net, 5)
    same(Read.Alert(odoba), "Grimtusk, Ashka +1 | queued for | Arathi Basin | [Ask to join]",
        "after a long game: Arathi's card, all three in its queue, the longest there first")
    Pass(net, 100)
    same(Read.Alert(odoba), "none", "none of those before")
    Fine(net, "in a battleground")
end

-- Inside, the game's own list of a group is of those he was put together with there: his own is still the one he came with.
do
    local net, odoba = Guild()
    -- Who stands with him there: their names, and the class by whose color the first one's is told.
    local function Mates(w) return (Left(w):gsub("\n.*", "")) end
    local function Class(w, name)
        local its = Read.Tone(Seen(w).Find(name).r)
        for _, class in ipairs({ "ROGUE", "MAGE" }) do
            if its == Read.Tone({ color = w.ns.Style.Class(class) }) then return class end
        end
        return its
    end
    odoba.joins({ { name = "Grimtusk Madeup", class = "ROGUE", lead = true }, { name = "Zulgar Madeup", class = "SHAMAN" } })
    Pass(net, SETTLE)
    same(Mates(odoba), "Grimtusk | Zulgar", "his group, before")
    same(Class(odoba, "Grimtusk"), "ROGUE", "a name in its class's color")
    odoba.joins({ { name = "Drozz Madeup", class = "MAGE", lead = true } })
    Pass(net, SETTLE)
    same(Mates(odoba) .. " " .. Class(odoba, "Drozz"), "Drozz MAGE", "one who is of no list too, by what the game tells of him")
    odoba.joins({ { name = "Grimtusk Madeup", class = "ROGUE", lead = true }, { name = "Zulgar Madeup", class = "SHAMAN" } })
    Pass(net, SETTLE)
    odoba.queue(WARSONG, "active")
    Pass(net, SETTLE)
    same(Himself(odoba), "[Warsong], (Arathi), (Alterac), (Darkspear), (World PVP) | ‹ Groups | Grimtusk | Zulgar | In Warsong Gulch, <1 "
        .. "min", "inside with them")
    same(Left(odoba), "Grimtusk | Zulgar\nIn Warsong Gulch, <1 min", "no stranger is of it")
    same(Told(odoba), "GUILD Q1;60;3;Grimtusk Madeup;;489:at;", "and the others hear who leads it")
    -- A reload in there loses none of it.
    odoba = net.again(odoba, 5)
    net.login(odoba, true)
    Pass(net, 12)
    odoba.ns.Page("groups")
    same(Mates(odoba), "Grimtusk | Zulgar", "the same after a reload")
    Lacks(odoba, "Grimtusk", "and those of it are in no list")
    -- One of them leaves it while he is inside, and the lead goes to him: how many they are is known, not who.
    odoba.joins({ { name = "Zulgar Madeup", class = "SHAMAN" } }, true)
    Pass(net, SETTLE)
    same(Mates(odoba), "group of 2", "who is left of it is not known in there, but how many they are")
    same(Told(odoba), "GUILD Q1;60;2;Odoba Madeup;;489:at;", "but that he leads it")
    odoba.leaves()
    Pass(net, SETTLE)
    same(Mates(odoba), "Zulgar", "out again: as the game has it")
    -- Alone inside, he is in no group.
    odoba.joins(nil)
    odoba.queue(WARSONG, "active")
    Pass(net, SETTLE)
    same(Mates(odoba), "In Warsong Gulch, <1 min", "alone inside: with nobody")
    Fine(net, "a group inside")
end

-- The whole interface hidden (Alt-Z) while an alert is in view, and shown again: it goes on where it was; what is over
-- meanwhile goes, and the next one comes.
do
    local net, odoba, grim, zul = Guild()
    odoba.ns.Toggle()                                -- the window closed, so that nothing but the alert is there
    grim.queue(WARSONG)
    Pass(net, SETTLE)
    check(Card(odoba):IsVisible(), "the alert in view")
    odoba.env.UIParent:Hide()
    Pass(net, 3)
    check(not Card(odoba):IsVisible(), "hidden with everything else")
    odoba.env.UIParent:Show()
    Pass(net, 1)
    same(Read.Alert(odoba):match("^Grimtusk") ~= nil and Card(odoba):IsVisible(), true, "back with it, and still his")
    Pass(net, SHORT)
    check(not Card(odoba):IsVisible(), "gone after its time")
    -- Its button dragged moves nothing, neither the alert nor the window; a tile of the window moves that.
    local chip, window = Card(odoba).chip, odoba.env.KinetixPVPForeverFrame
    chip.scripts.OnDragStart(chip)
    check(not window.moving, "the alert's button is no grip of the window")
    chip.scripts.OnDragStop(chip)
    odoba.ns.Page("look")
    local picture = Seen(odoba).On("Warsong")
    picture.scripts.OnDragStart(picture)
    check(window.moving, "a picture in the window is one")
    odoba.dragged = { 0, 0 }
    picture.scripts.OnDragStop(picture)
    odoba.ns.Page("groups")
    -- Hidden again as the next one is there, who leaves the queue before the interface is back.
    Pass(net, PACE)
    zul.queue(ARATHI)
    Pass(net, SETTLE)
    check(Card(odoba):IsVisible(), "the next one")
    odoba.env.UIParent:Hide()
    zul.leaves()
    Pass(net, SETTLE)
    odoba.env.UIParent:Show()
    Pass(net, 1)
    check(not Card(odoba):IsVisible(), "over by then: nothing of it is seen")
    local mortis = net.worlds[4]
    Pass(net, PACE)
    mortis.queue(ALTERAC)
    Pass(net, SETTLE)
    check(Card(odoba):IsVisible() and Read.Alert(odoba):match("^Mortis") ~= nil, "and the next one still comes")
    -- One that comes while nothing is to be seen waits for it.
    odoba.ns.Alerts.Parts().frame.cross.scripts.OnClick()
    mortis.leaves()
    Pass(net, 5)
    Fine(net, "the interface hidden and back")
end

------------------------------------------------------------------ after a login and a reload

do
    local net, odoba, _, zul = Guild()
    zul.queue(WARSONG)
    Pass(net, SHORT)
    -- A reload: they are asked anew, who is up for one answers, and it is no news.
    local next = net.again(odoba, 5)
    net.login(next, true)
    local from = #zul.sent + 1
    Pass(net, 12)
    check(Told(next, 1):find("GUILD A1;;;;;;", 1, true) ~= nil, "a reload asks anew: " .. Told(next, 1))
    same(Told(zul, from), "WHISPER Odoba Madeup Q1;60;1;Zulgar Madeup;489:at;;", "answered by the one who is up for one, to him alone")
    next.ns.Page("groups")
    same(First(next), "1 | Zulgar / Warsong | Ask to join", "on the page again")
    same(Read.Alert(next), "none", "and no second alert")
    -- Another reload within the minute: answered once that is over.
    local third = net.again(next, 5)
    net.login(third, true)
    from = #zul.sent + 1
    Pass(net, 12)
    third.ns.Page("groups")
    same(Told(zul, from), "", "asked again so soon: not answered yet")
    Pass(net, 50)
    same(Told(zul, from), "WHISPER Odoba Madeup Q1;60;1;Zulgar Madeup;489:at;;", "but then")
    same(Up(third, "Zulgar"), "Queued | Warsong Gulch: 1 min", "and on the page there")
    same(third.env.KinetixPVPForeverChar.up["Zulgar Madeup"] ~= nil, true, "kept for half an hour")
    -- One who logs in while others are in a queue hears of them; an alert comes for those alone who have just begun.
    third.env.KinetixPVPForeverChar.up["Grimtusk Madeup"] = math.floor(third.server)
    local fourth = net.again(third, 3600)
    net.login(fourth)
    Pass(net, 12)
    same(fourth.env.KinetixPVPForeverChar.up["Grimtusk Madeup"], nil, "older ones are forgotten")
    same(Read.Alert(fourth) .. " " .. Number(fourth), "none 1", "a login: no alert for one who has been in the queue for an hour")
    fourth.ns.Page("groups")
    same(Up(fourth, "Zulgar"), "Queued | Warsong Gulch: 1 h 1 min", "for how long by now")
    local grim = net.worlds[2]
    local fifth = net.again(fourth, 3600)
    grim.queue(ARATHI)
    Pass(net, 100)
    net.login(fifth)
    Pass(net, 12)
    same(Read.Alert(fifth), "Grimtusk | queued for | Arathi Basin | [Ask to join]", "but for one who began a minute or two ago")
    Pass(net, 2 * PACE)
    same(Read.Alert(fifth), "none", "and for him alone")
    Fine(net, "logins and reloads")
end

------------------------------------------------------------------ sharing turned off, and what is told in the guild's chat

do
    local net, odoba, grim, zul = Guild()
    zul.queue(WARSONG)
    Pass(net, SHORT)
    Turn(zul, "share", false)
    Pass(net, 5)
    Lacks(odoba, "Zulgar", "he shares nothing any more: off the page")
    same(odoba.env.KinetixPVPForeverChar.up["Zulgar Madeup"], nil, "and nothing is kept of him")
    local from = #zul.sent + 1
    zul.queue(ARATHI)
    Pass(net, SETTLE)
    same(Told(zul, from), "", "and nothing is told")
    zul.leaves()
    zul.ns.Page("groups")
    same(Himself(zul), "(Warsong), (Arathi), (Alterac), (Darkspear), (World PVP) | ‹ Groups | Turn on sharing", "nothing for him to click")
    Pick(zul, 1)
    same(Himself(zul), "(Warsong), (Arathi), (Alterac), (Darkspear), (World PVP) | ‹ Groups | Turn on sharing", "a click does nothing")
    same(TipOf(zul, 1):match("([^|]+)$"), " " .. SHARES_NOTHING, "why")
    zul.ns.Go("look")
    same(Tip(zul, Seen(zul).On("Turn on sharing")), "Turn on sharing | You're not sharing this, so no one would see it. Turn that on in "
        .. "Settings. | Click: your settings", "the button for that")
    Stands(zul, "nothing to pick")
    Seen(zul).Click("Turn on sharing")
    same(Read.Where(zul) .. " " .. tostring(zul.ns.Menu.At().here.group), "pvp settings share", "a click: to where it is turned on")
    zul.ns.Page("groups")
    same(Tip(zul, Seen(zul).On("Look for a group")), "Look for a group | You're not sharing this, so no one would see it. Turn that on in "
        .. "Settings.", "the button to them says why, too")
    grim.queue(WARSONG)
    Pass(net, SETTLE)
    same(First(zul), "9 | Grimtusk / Warsong | Ask to join", "he still hears the others")
    Stands(zul, "not sharing")
    zul.queue(WARSONG)
    Turn(zul, "share", true)
    Pass(net, 8)
    Has(odoba, "1 | Zulgar / Warsong | Ask to join", "on again: told at once")

    -- One line in the guild's chat, on a click: what it says is under the pointer; once a minute.
    local SAY = "Tell the guild"
    local function Can(w)
        Groups(w)
        return Seen(w).Has(SAY)
    end
    local INV = "Whoever whispers you \"inv\" in the next 15 minutes shows up here with an Invite button."
    same(Tip(zul, Seen(zul).On(SAY)), SAY .. " | Queued for Warsong Gulch. Anyone else? Whisper me \"inv\". | Click: say this in guild "
        .. "chat | " .. INV, "what it would say")
    same(#zul.told, 0, "nothing said by itself")
    Seen(zul).Click(SAY)
    same(#zul.told .. " " .. zul.told[1][2] .. " " .. zul.told[1][1],
        "1 GUILD Queued for Warsong Gulch. Anyone else? Whisper me \"inv\".", "said, once")
    same(Can(zul), false, "and gone for a while")
    Pass(net, 55)
    same(Can(zul), false, "for a minute")
    Pass(net, 8)
    same(Can(zul), true, "then back")
    zul.queue(ARATHI)
    zul.queue(ALTERAC)
    Pass(net, SETTLE)
    same(zul.ns.Queue.Words(), "Queued for Warsong Gulch, Arathi Basin and Alterac Valley. Anyone else? Whisper me \"inv\".",
        "three at once")
    net.group({ zul, odoba })
    same(zul.ns.Queue.Words(), "Queued for Warsong Gulch, Arathi Basin and Alterac Valley with Odoba. Room for 13 more, whisper me "
        .. "\"inv\".", "two of them")
    zul.leaves()
    Pass(net, 1)
    Pick(zul, 2)
    same(zul.ns.Queue.Words(), "Up for Arathi Basin with Odoba. Room for 13 more, whisper me \"inv\".", "up for one, two of them")
    net.group({ zul })
    net.group({ odoba })
    Pass(net, 1)
    same(zul.ns.Queue.Words(), "Up for Arathi Basin. Anyone else? Whisper me \"inv\".", "and alone")
    zul.queue(ARATHI, "active")
    Pass(net, 1)
    zul.ns.Redraw()
    same(Can(zul), false, "nothing to say in a battleground")
    zul.leaves()
    Pass(net, 1)
    zul.game.guild = nil
    Pick(zul, 2)
    zul.ns.Redraw()
    same(Can(zul), false, "nor without a guild")
    Fine(net, "sharing and the chat")
end

------------------------------------------------------------------ friends, the game's own word, and older versions

do
    local net, odoba, _, zul = Guild(function(net, odoba)
        local gorm = net.add("Gorm", { total = 9000, class = "WARRIOR", raceID = 2 }, false)
        local kaz = net.add("Kazgar", { total = 13000, class = "WARLOCK", surname = "Otherplace" }, false)
        net.friends(odoba, gorm)
        net.bnet(odoba, kaz)
    end)
    local gorm, kaz = net.worlds[5], net.worlds[6]
    gorm.queue(WARSONG)
    Pass(net, SETTLE)
    same(Told(gorm), "WHISPER Odoba Madeup Q1;60;1;Gorm Madeup;489:at;;", "without a guild: his friends are told")
    same(Read.Alert(odoba), "Gorm | queued for | Warsong Gulch | [Ask to join]", "a friend's alert")
    Pass(net, PACE)
    kaz.queue(ARATHI)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Kazgar Otherplace | queued for | Arathi Basin | [Ask to join]", "a Battle.net friend's, by his whole name")
    odoba.click(Card(odoba).chip)
    same(math.type(odoba.requested[1]), "integer", "asked by his account's number")
    Pass(net, 5)
    same(Read.Alert(kaz):match(" | (.*)"), "asks to join your group | [Invite]", "and he hears of it")
    kaz.click(Card(kaz).chip)
    same(math.type(kaz.invited[1]), "integer", "invited in the same way")
    -- Of the other side: no one to play with.
    Has(odoba, "Kazgar", "there before")
    odoba.ns.char.people["Kazgar Otherplace"].race = 1
    odoba.ns.Redraw()
    Lacks(odoba, "Kazgar", "one of the other side is not listed")

    -- A guildmate without the addon, in a battleground by the zone he stands in; one without it in a queue, by the game's word.
    local members = odoba.game.members
    members[#members + 1] = { name = "Hexla Madeup", online = true, class = "PRIEST", area = WARSONG }
    members[#members + 1] = { name = "Skarn Madeup", online = true, class = "HUNTER", level = 60 }
    odoba.fire("GUILD_ROSTER_UPDATE")
    Pass(net, 2)
    Has(odoba, "Hexla / In Warsong Gulch\n", "one inside by his zone")
    same(Tip(odoba, Row(odoba, "Hexla")), "Warsong Gulch | Who: Hexla", "since when is not known")
    Lacks(odoba, "Skarn", "one without the addon, up for nothing: not listed")
    Pass(net, PACE)
    local skarn = "Player-1-" .. #members
    odoba.game.social = { { guid = "Party-1", queue = DARKSPEAR, members = { skarn, "Player-9-1" } } }
    odoba.fire("SOCIAL_QUEUE_UPDATE")
    Pass(net, 1)
    same(Read.Alert(odoba), "Skarn +1 | queued for | Darkspear Islands | [Ask to join]", "the game tells of a queue: an alert too")
    same(Tone(Card(odoba).name.color), Tone(odoba.ns.Share.Tone({ class = "HUNTER" })), "in his class's color, without the addon")
    Has(odoba, "Skarn / Darkspear, group of 2 | Ask to join", "and a row")
    same(Tip(odoba, Row(odoba, "Skarn")):match("With: ([^|]+) |"), "1 more", "one of them is not known")
    local from = #odoba.sent + 1
    Press(odoba, "Skarn")
    Pass(net, 3)
    same(odoba.requested[#odoba.requested] .. Told(odoba, from), "Skarn", "asked by the game alone: he has no addon to tell")
    odoba.fire("SOCIAL_QUEUE_UPDATE")
    Pass(net, 20)
    same(Read.Alert(odoba), "none", "told once")
    odoba.game.social = {}
    odoba.fire("SOCIAL_QUEUE_UPDATE")
    Pass(net, 1)
    Lacks(odoba, "Skarn", "out of it: gone")
    -- A Battle.net friend without the addon, by the game's word: his name in the color of his class, told by the class's name
    -- in the player's language, or by the game's own word for it; where neither is told, as any other text.
    odoba.game.bnet[#odoba.game.bnet + 1] = { { characterName = "Velka Bloodeye", isOnline = true, clientProgram = "WoW",
        wowProjectID = 5, gameAccountID = 900, playerGuid = "Player-9-7", factionName = "Horde", characterLevel = 60 } }
    local friend = odoba.game.bnet[#odoba.game.bnet][1]
    odoba.game.social = { { guid = "Party-9", queue = DARKSPEAR, members = { "Player-9-7" } } }
    for _, told in ipairs({ { "Mage", nil, "MAGE" }, { nil, "PRIEST", "PRIEST" }, { "Hunter", "HUNTER", "HUNTER" }, {} }) do
        friend.className, friend.classFilename = told[1], told[2]
        odoba.fire("BN_FRIEND_INFO_CHANGED", #odoba.game.bnet)
        odoba.fire("SOCIAL_QUEUE_UPDATE")
        Pass(net, 2)
        odoba.ns.Redraw()
        Groups(odoba)
        same(Read.Tone(Seen.To(odoba, "Velka").Find("Velka").r), Read.Tone({ color = odoba.ns.Style.Class(told[3]) }),
            "a friend's color: " .. (told[3] or "none told"))
    end
    same(Tip(odoba, Row(odoba, "Velka")):match("^[^|]+"), "Velka Bloodeye ", "under the pointer the whole name")
    Press(odoba, "Velka")
    same(odoba.requested[#odoba.requested], 900, "asked by his account's number")
    table.remove(odoba.game.bnet)
    odoba.game.social = {}
    odoba.fire("SOCIAL_QUEUE_UPDATE")
    Pass(net, 1)
    -- One who runs the addon and has not told it yet: the game's word, and no second row for him.
    Lacks(odoba, "Grimtusk", "one who is up for nothing")
    odoba.game.social = { { guid = "Party-5", queue = DARKSPEAR, members = { "Player-1-Grimtusk" } } }
    odoba.fire("SOCIAL_QUEUE_UPDATE")
    Pass(net, 330)
    Has(odoba, "9 | Grimtusk / Darkspear | Ask to join", "the game tells of his queue")
    same(Up(odoba, "Grimtusk"), "Queued | Darkspear Islands: 5 min", "since when")
    same(select(2, List(odoba):gsub("Grimtusk", "")), 1, "once")
    odoba.game.social = {}
    odoba.fire("SOCIAL_QUEUE_UPDATE")
    Pass(net, 5)
    Lacks(odoba, "Grimtusk", "out of it again")
    odoba.game.social = { { guid = "Party-5", queue = DARKSPEAR, members = { "Player-1-Grimtusk" } } }
    odoba.fire("SOCIAL_QUEUE_UPDATE")
    Pass(net, 5)
    same(Up(odoba, "Grimtusk"), "Queued | Darkspear Islands: <1 min", "and in it anew: from then on")
    -- What the game tells of one who told it himself is no second row; what is no battleground is nothing.
    odoba.game.social = { { guid = "Party-2", queue = WARSONG, members = { "Player-1-Zulgar" } },
        { guid = "Party-3", queue = "Zul'Farrak", kind = "lfg", members = { skarn } },
        { guid = "Party-4", queue = "A Skirmish", members = { skarn } } }
    zul.queue(WARSONG)
    Pass(net, SETTLE)
    same(select(2, List(odoba):gsub("Zulgar", "")), 1, "one told by both: one row")
    Lacks(odoba, "Skarn", "a dungeon's queue is none")
    -- Those the game tells of right after a login or a reload began before it: on the page, no alert, though he was not told of
    -- them lately; but as he logs in one group with room for him has a card all the same. Those it tells of later have just
    -- begun.
    zul.leaves()
    Pass(net, SETTLE)
    local card = "Skarn +1 | queued for | Darkspear Islands | [Ask to join]"
    for _, its in ipairs({ { "login", 10, card }, { "reload", 10, "none" }, { "reload", 30, card } }) do
        odoba.env.KinetixPVPForeverChar.up, odoba.game.social = {}, {}
        local next = net.again(odoba, 100)
        net.login(next, its[1] == "reload")
        Pass(net, its[2])
        next.game.social = { { guid = "Party-7", queue = DARKSPEAR, members = { skarn, "Player-9-1" } } }
        next.fire("SOCIAL_QUEUE_UPDATE")
        Pass(net, 5)
        same(Read.Alert(next), its[3], ("%d seconds after a %s"):format(its[2], its[1]))
        next.ns.Page("groups")
        Has(next, "Skarn / Darkspear, group of 2 | Ask to join", "on the page")
        odoba = next
    end
    odoba.game.noSocial = true
    odoba.game.social = { { guid = "Party-1", queue = DARKSPEAR, members = { skarn } } }
    odoba.ns.Redraw()
    Lacks(odoba, "Skarn", "where the game says it has no such thing it is not asked")
    Fine(net, "friends and the game's word")
end

-- With one who still runs the version before the groups: neither trips over what the other sends, and he is there to invite.
local Older, There = dofile("tests/older.lua")
for _, build in ipairs(There({ "0.10.0" })) do
    local net, odoba, _, zul = Guild(function(net)
        net.add("Velka", { total = 5000, class = "HUNTER", raceID = 2 }, true, Older(build))
    end)
    local velka = net.worlds[5]
    same(Of(odoba, "Velka"), "Velka | 250 to First Sergeant | 812 kills | Whisper | Invite", "one with the version before: online, to invite")
    zul.queue(WARSONG)
    velka.queue(WARSONG)
    Pass(net, 20)
    local known = 0
    for _ in pairs(velka.env.KinetixPVPForeverChar.people) do known = known + 1 end
    same(known, 5, "he knows all four still, and nothing else but himself, as that version did")
    local asked = #velka.sent
    Of(odoba, "Velka", "Invite")
    Pass(net, 5)
    same(table.concat(odoba.invited, ","), "Velka", "invited by the game")
    same(#velka.sent, asked, "he sends nothing for what he does not know")
    Fine(net, "an older version")
end

-- With one who still runs 0.12.0 or 0.11.0, whose own messages have the first name alone: his queue, his group and his
-- question are read rightly.
for _, build in ipairs(There({ "0.12.0", "0.11.0" })) do
    local net, odoba, _, zul = Guild(function(net)
        net.add("Velka", { total = 5000, class = "HUNTER", raceID = 2 }, true, Older(build))
    end)
    local velka = net.worlds[5]
    velka.queue(WARSONG)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), "Velka | queued for | Warsong Gulch | [Ask to join]", build .. ": her queue calls an alert")
    Has(odoba, "4 | Velka / Warsong | Ask to join", build .. ": and has a row")
    same(Up(odoba, "Velka"), "Queued | Warsong Gulch: <1 min", build .. ": since when")
    same(select(2, List(odoba):gsub("Velka", "")), 1, build .. ": one row")
    Press(odoba, "Velka")
    same(odoba.requested[1], "Velka", build .. ": asked by her whole name")
    velka.leaves()
    net.group({ velka, zul })
    velka.queue(ARATHI)
    zul.queue(ARATHI)
    Pass(net, SETTLE)
    Has(odoba, "4 | Velka / Arathi, group of 2 | Asked", build .. ": her group is one row")
    same(("\n" .. List(odoba)):find("\nZulgar"), nil, build .. ": and who is in it has none of his own")
    Fine(net, "with one who runs " .. build)
end

------------------------------------------------------------------ whole names

-- Two of one first name, and the longest names there can be: each row, the alert, the invites and the questions are about the
-- right one, and nothing is cut. A friend in this game alone is asked and invited by the game as any Battle.net friend is, and
-- told of it in a whisper.
do
    local LONG, MATE = "Abcdefghijkl Mnopqrstuvwx", "Bcdefghijklm Nopqrstuvwxy"
    local net, odoba, _, zul = Guild(function(net, odoba)
        net.add("Zulgar", { total = 14100, class = "ROGUE", raceID = 2, surname = "Bloodeye" })
        net.add("Abcdefghijkl", { total = 16000, class = "PRIEST", raceID = 8, surname = "Mnopqrstuvwx" })
        net.add("Bcdefghijklm", { total = 900, class = "WARLOCK", raceID = 2, surname = "Nopqrstuvwxy" })
        local kaz = net.add("Kazgar", { total = 13000, class = "WARLOCK", raceID = 2, surname = "Otherplace" }, false)
        net.bnet(odoba, kaz, nil, nil, true)
    end)
    local other, long, mate, kaz = net.worlds[5], net.worlds[6], net.worlds[7], net.worlds[8]
    zul.queue(ARATHI)
    Pass(net, SETTLE)
    same(Read.Alert(odoba) .. " ", "Zulgar Madeup | queued for | Arathi Basin | [Ask to join] ", "the alert says which of them")
    same(Whole(odoba), "Battlegrounds\n1 | Zulgar Madeup / Arathi | Ask to join\n6 more online ›", "and so does the row")
    zul.leaves()
    Pass(net, SETTLE)
    for _, w in ipairs({ zul, other }) do w.ns.Queue.Look("bg:529") end
    Pass(net, SETTLE)
    same(Whole(odoba), "Battlegrounds\n9 | Zulgar Bloodeye / Arathi | Invite\n1 | Zulgar Madeup / Arathi | Invite\n5 more online ›",
        "two of one first name: both by their whole names")
    Press(odoba, "Zulgar Bloodeye")
    Press(odoba, "Zulgar Madeup")
    same(table.concat(odoba.invited, ", ") .. " ", "Zulgar Bloodeye, Zulgar Madeup ", "each invited by it")
    for _, w in ipairs({ zul, other }) do w.ns.Queue.Look("bg:529") end
    -- A party of the two with the longest names: in no queue yet, then in one.
    net.group({ long, mate })
    Pass(net, SETTLE)
    same(Of(odoba, LONG), "Abcdefghijkl Mnopqrstuvwx | 600 to Lieutenant General | 812 kills | Whisper | Ask to join",
        "the longest name: on Guild, as whole as there is room for")
    -- Those he has played a battleground with stand on its page while they are online.
    do
        local Known = odoba.ns.KnownPlayers
        local log, with = odoba.ns.char.log, {}
        for i, name in ipairs({ LONG, MATE, "Zulgar Bloodeye" }) do
            with[i] = Known.Keep(name, "Player-7-" .. i, { class = i == 3 and "ROGUE" or "PRIEST" }, true)
        end
        log[#log + 1] = { key = "bg:489", at = math.floor(odoba.server) - 9000, day = 1, games = 1, result = "won", won = 1, with = with }
        odoba.ns.Page("field", "pvp", { place = "bg:489" })
        same(Seen.Whole(odoba):match("Online\n.*"), "Online\n10 | Abcdefghijkl / 1–0 here with you | Ask to join\n9 | Zulgar Bloodeye / "
            .. "1–0 here with you | Invited", "whom he has played it with")
        Stands(odoba, "the longest names, online")
        table.remove(log)
        Pass(net, PACE)
    end
    long.queue(WARSONG)
    mate.queue(WARSONG)
    Pass(net, SETTLE)
    same(Read.Alert(odoba), LONG .. " +1 | queued for | Warsong Gulch | [Ask to join]", "the longest name, with one more")
    local at = Places(odoba, Card(odoba))
    same(table.concat(at.wrong, "; ") .. table.concat(at.cut, "; "), "", "the alert holds it")
    same(First(odoba), "10 | Abcdefghijkl / Warsong, group of 2 | Ask to join", "and so does the row")
    same(Tip(odoba, Row(odoba, "Abcdefghijkl")):match("^[^|]+"):sub(1, -2) .. ", " .. Tip(odoba, Row(odoba, "Abcdefghijkl")):match("With: ([^|]+) |"),
        LONG .. ", " .. MATE, "under the pointer their whole names")
    Stands(odoba, "the longest names, in a queue")
    long.queue(WARSONG, "active")
    mate.queue(WARSONG, "active")
    zul.queue(WARSONG, "active")
    Pass(net, SETTLE)
    same(First(odoba), "10 | Abcdefghijkl, Bcdefghijklm, Zulgar / In Warsong Gulch, <1 min", "inside: all three in one line, by their first names")
    same(Tip(odoba, Row(odoba, "In Warsong Gulch")) .. " ", "Warsong Gulch | Playing for: <1 min | Who: Abcdefghijkl Mnopqrstuvwx, "
        .. "Bcdefghijklm Nopqrstuvwxy, Zulgar ", "under the pointer their whole names")
    Stands(odoba, "the longest names, inside")
    other.queue(WARSONG, "active")
    Pass(net, SETTLE)
    same(First(odoba), "10 | Abcdefghijkl, Zulgar Bloodeye and 2 more / In Warsong Gulch, <1 min",
        "one more in there: as many as there is room for, and how many more")
    same(table.concat(odoba.ns.GroupText.Firsts({ "Zulgar Madeup", "Velka Madeup", "Zulgar Bloodeye" }), ", ") .. " ",
        "Zulgar Madeup, Velka, Zulgar Bloodeye ", "but for two who have the same first name")
    -- The friend in this game alone.
    odoba.ns.Queue.Invite("Kazgar Otherplace")
    Pass(net, 3)
    same(math.type(odoba.invited[#odoba.invited]), "integer", "invited by his account's number")
    kaz.queue(ALTERAC)
    Pass(net, SETTLE)
    local from = #odoba.sent + 1
    Press(odoba, "Kazgar")
    Pass(net, 5)
    same(math.type(odoba.requested[#odoba.requested]), "integer", "asked in the same way")
    same(Told(odoba, from), "WHISPER Kazgar Otherplace J1", "and told of it in a whisper")
    same(Read.Alert(kaz):match(" | (.*)"), "asks to join your group | [Invite]", "he hears of it")
    kaz.click(Card(kaz).chip)
    same(math.type(kaz.invited[1]), "integer", "and invites in the same way")
    Fine(net, "whole names")
end

------------------------------------------------------------------ what is no such message

do
    local _, odoba = Guild()
    local now = math.floor(odoba.server)
    local function Hear(text, from, how)
        odoba.fire("CHAT_MSG_ADDON", "KinetixPVP", text, how or "GUILD", from or "Zulgar Madeup")
    end
    -- What his row says, and what the pointer is told on it: who is with him, for how long.
    local function Says()
        local list = List(odoba)
        local row = list:match("[^\n]*Zulgar / ([^\n]*)")
        if not row then return "none" end
        local tip = Tip(odoba, Row(odoba, "Zulgar"))
        return row .. (tip:find("With: ", 1, true) and " | with " .. tip:match("With: ([^|]+) |") or "") .. " | " .. tip:match("Gulch: ([^|]+) |")
    end
    local QUEUED = "Warsong | Ask to join | <1 min"
    local function With(who, many) return ("Warsong, group of %d | Ask to join | with %s | <1 min"):format(many, who) end
    for _, case in ipairs({
        { "as it should be", "Q1;60;1;Zulgar Madeup;489:%d;;", 0, QUEUED },
        { "with a later version's more at the end", "Q1;60;1;Zulgar Madeup;489:%d;;;more;to;come", 0, QUEUED },
        { "of a later form", "Q2;60;1;Zulgar Madeup;489:%d;;", 0 },
        { "cut short", "Q1;60;1;Zulgar Madeup;489:%d", 0 },
        { "no such battleground", "Q1;60;1;Zulgar Madeup;999:%d;;", 0 },
        { "since more than a day ago", "Q1;60;1;Zulgar Madeup;489:%d;;", -90000 },
        { "from an hour ahead", "Q1;60;1;Zulgar Madeup;489:%d;;", 3600 },
        { "clocks a little apart", "Q1;60;1;Zulgar Madeup;489:%d;;", 30, QUEUED },
        { "a group of 99: taken as one", "Q1;60;99;Zulgar Madeup;489:%d;;", 0, QUEUED },
        { "a group of none: himself", "Q1;60;0;Zulgar Madeup;489:%d;;", 0, QUEUED },
        { "for an hour", "Q1;60;1;Zulgar Madeup;489:%d;;", -3600, (QUEUED:gsub("<1 min", "1 h 0 min")) },
        { "for a minute less", "Q1;60;1;Zulgar Madeup;489:%d;;", -3570, (QUEUED:gsub("<1 min", "59 min")) },
        { "a leader with signs in the name: himself then", "Q1;60;2;|cffff0000Boo;489:%d;;", 0, With("1 more", 2) },
        { "level and leader not known", "Q1;;1;;489:%d;;", 0, QUEUED },
        { "led by himself, as the versions before 0.12.1 say it", "Q1;60;3;Zulgar;489:%d;;", 0, With("2 more", 3) },
        { "his leader's name as a link has it", "Q1;60;3;Zulgar-Madeup;489:%d;;", 0, With("2 more", 3) },
        { "a first name that is another's: he goes for the group", "Q1;60;3;Ulgra;489:%d;;", 0, With("Ulgra, 1 more", 3) },
        { "a name of three words: himself then", "Q1;60;2;Boo Boo Boo;489:%d;;", 0, With("1 more", 2) },
        { "the same six times: once", "Q1;60;1;Zulgar Madeup;" .. ("489:%d,"):rep(6):gsub("%%d", "%%1$d") .. ";;", 0, QUEUED },
    }) do
        local text = case[2]:gsub("%%1?%$?d", tostring(now + case[3]))
        Hear(text)
        odoba.pass(1)
        same(Says(), case[4] or "none", case[1])
        Hear("Q1;;;;;;")
        odoba.pass(1)
    end
    -- From someone who is not of the guild, nor a friend, nor asked: nothing.
    odoba.pass(400)
    Hear("Q1;60;1;Drozz Madeup;489:" .. now .. ";;", "Drozz Madeup", "WHISPER")
    Hear("J1", "Drozz Madeup", "WHISPER")
    odoba.pass(5)
    same(Read.Alert(odoba), "none", "from a stranger: no alert")
    Lacks(odoba, "Drozz", "and no row")
    -- A group led by one who is neither of the guild nor a friend: it goes by the one of it who is.
    Hear("Q1;60;3;Ulgra Madeup;489:" .. now + 400 .. ";;")
    odoba.pass(1)
    Has(odoba, "1 | Zulgar / Warsong, group of 3 | Ask to join", "led by one who is not known")
    same(Tip(odoba, Row(odoba, "Zulgar")):match("With: ([^|]+) |"), "Ulgra, 1 more", "who is known of it, and how many more")
    Press(odoba, "Zulgar")
    same(odoba.requested[1], "Zulgar", "the one who is known is asked: the game passes it on")
    same(#odoba.blocked + #odoba.errors, 0, "nothing forbidden, nothing red")
end

------------------------------------------------------------------ the game slow, or without these calls

do
    -- The names of his group come late.
    local net, odoba, grim, zul = Guild()
    zul.game.slowNames = 3
    net.group({ grim, zul })
    zul.queue(WARSONG)
    grim.queue(WARSONG)
    Pass(net, SETTLE)
    Has(odoba, "9 | Grimtusk / Warsong, group of 2 | Ask to join", "names that come late")
    -- What the game says for a name it does not know yet is told to no one: without a leader until he is known.
    local mortis = net.worlds[4]
    mortis.game.slowNames = 9999
    local from = #mortis.sent + 1
    net.group({ grim, zul, mortis })
    mortis.queue(WARSONG)
    Pass(net, SETTLE)
    same(Told(mortis, from), "GUILD Q1;60;3;;489:at;;", "whose name is not known yet does not lead")
    mortis.game.slowNames = nil
    from = #mortis.sent + 1
    mortis.fire("GROUP_ROSTER_UPDATE")
    Pass(net, PACE)
    same(Told(mortis, from), "GUILD Q1;60;3;Grimtusk Madeup;489:at;;", "told as soon as he is known")
    net.group({ mortis })
    net.group({ grim, zul })
    mortis.leaves()
    Pass(net, PACE)
    -- Messages the game holds back in a battleground: told once it lets them through; meanwhile his zone tells.
    net.group({ grim })
    net.group({ zul })
    grim.leaves()
    zul.queue(WARSONG, "active")
    zul.game.lockdown = true
    net.zone(zul, WARSONG)
    odoba.fire("GUILD_ROSTER_UPDATE")
    Pass(net, 20)
    Has(odoba, "1 | Zulgar / In Warsong Gulch\n", "held back: his zone tells it")
    zul.leaves()
    zul.game.lockdown = nil
    net.zone(zul, nil)
    odoba.fire("GUILD_ROSTER_UPDATE")
    Pass(net, 20)
    Lacks(odoba, "Zulgar", "out of it: free again")
    Fine(net, "a slow game")
end
do
    -- One is playing and nobody else is there: he is shown, and no word of nobody.
    local net = Network()
    local odoba = net.add("Odoba", { total = 11210 })
    local zul = net.add("Zulgar", { total = 1500, class = "SHAMAN", race = "Troll", raceID = 8 })
    net.login(odoba)
    net.login(zul)
    Pass(net, 20)
    odoba.ns.Page("groups")
    zul.queue(WARSONG, "active")
    Pass(net, 20)
    same(List(odoba), "Battlegrounds\n1 | Zulgar / In Warsong Gulch, <1 min", "one playing and nobody else")
    Fine(net, "one playing alone")
end
do
    -- A game without any of these calls: the page opens, no one is there, and there is nothing to be up for without a level.
    local w = World(addonDir, { bare = true }).load().ready()
    w.ns.Page("groups")
    same(List(w), "No one else is up for anything right now / Your guild, communities and friends show up here / as soon as they queue or "
        .. "look for more.", "a bare game: nobody, with how it fills")
    same(Himself(w), "(Warsong Gulch), (Arathi Basin), (Alterac Valley), (Darkspear Islands), (World PVP) | ‹ Groups | Pick what you want "
        .. "to do", "nothing to click there")
    w.ns.Page("look")
    Stands(w, "nothing to be up for")
    Stands(w, "no one there at all")
    same(#w.blocked + #w.errors, 0, "nothing forbidden, nothing red")
end

------------------------------------------------------------------ the list with one of each kind, and himself on the stage

-- One group of each kind at once: those he can ask to join, those he can invite, those there is no way with; then a row for
-- each battleground some of them are inside, by their first names, by the emblem of the highest of them; those who are out in
-- the world under a heading of their own; and how many more are online.
do
    local net, odoba, grim, zul, mortis = Guild(function(net)
        for i, name in ipairs({ "Velka", "Skarn", "Kazgar", "Hexla", "Ashka" }) do
            net.add(name, { total = 3000 * i, class = "MAGE", race = "Troll", raceID = 8 })
        end
    end)
    local velka, skarn, kazgar, hexla, ashka = table.unpack(net.worlds, 5)
    for _, w in ipairs({ mortis, skarn }) do
        w.game.level = 45
        w.fire("PLAYER_LEVEL_UP", 45)
    end
    net.group({ skarn, velka })
    mortis.queue(WARSONG)
    grim.ns.Queue.Look("bg:529")
    zul.queue(ALTERAC)
    for _, w in ipairs({ kazgar, hexla }) do w.queue(ARATHI, "active") end
    ashka.queue(WARSONG, "active")
    Pass(net, SETTLE)
    -- Mortis is alone and queued, but of another range of levels; so is Skarn, who leads a group that is up for nothing.
    same(List(odoba), "Battlegrounds\n1 | Zulgar / Alterac | Ask to join\n9 | Grimtusk / Arathi | Invite\nMortis / Warsong\n10 | Ashka / "
        .. "In Warsong Gulch, <1 min\n8 | Hexla, Kazgar / In Arathi Basin, <1 min\n2 more online ›", "in the order they matter to him")
    same(Seen(odoba).Menu():match("%[Groups%][^%a]*"), "[Groups], 2, ", "in the menu: how many he can get together with")
    Stands(odoba, "one of each kind")
    same(Of(odoba, "Skarn"), "Skarn | 750 to Stone Guard | 812 kills | Whisper | Ask to join", "who leads a group that is up for nothing: on Guild")
    -- One of them goes out into the world too: he stands where what he is up for first is; who is up for that alone under its
    -- own heading.
    zul.leaves()
    Pass(net, SETTLE)
    zul.ns.Queue.Look("world")
    grim.ns.Queue.Look("world")
    Pass(net, SETTLE)
    same(List(odoba), "Battlegrounds\n9 | Grimtusk / Arathi or World PVP | Invite\nMortis / Warsong\n10 | Ashka / In Warsong Gulch, <1 "
        .. "min\n8 | Hexla, Kazgar / In Arathi Basin, <1 min\nWorld PVP\n1 | Zulgar / In Orgrimmar | Invite\n2 more online ›",
        "World PVP has a heading of its own")
    Stands(odoba, "one out in the world")
    zul.ns.Queue.Look("world")
    grim.ns.Queue.Look("world")
    net.group({ velka })
    net.group({ skarn })
    Pass(net, SETTLE)
    -- More of them inside one than two: still one row.
    for _, w in ipairs({ velka, grim }) do w.queue(ARATHI, "active") end
    Pass(net, SETTLE)
    same(List(odoba):match("[^\n]*Hexla[^\n]*"), "9 | Grimtusk, Hexla, Kazgar, Velka / In Arathi Basin, <1 min", "four inside one: one row")
    Stands(odoba, "four inside one battleground")
    Fine(net, "one of each kind")
end

-- One in the queue for three, the most there can be, and one up for all four, or for everything there is: as many of them
-- are named in the row as there is room for, all of them on the card and under the pointer.
do
    local net, odoba, grim, zul = Guild()
    for _, name in ipairs({ WARSONG, ARATHI, DARKSPEAR }) do zul.queue(name) end
    Pass(net, SETTLE)
    same(First(odoba), "1 | Zulgar / Warsong, Arathi or Darkspear | Ask to join", "queued for three")
    Stands(odoba, "one in the queue for three")
    zul.leaves()
    for _, key in ipairs({ "bg:489", "bg:529", "bg:30", "bg:2997" }) do grim.ns.Queue.Look(key) end
    Pass(net, SETTLE)
    same(First(odoba), "9 | Grimtusk / Warsong, Arathi or 2 more | Invite", "up for all four")
    Stands(odoba, "one up for all four")
    Pass(net, PACE)
    for _, key in ipairs({ "bg:489", "bg:529", "bg:30", "bg:2997" }) do grim.ns.Queue.Look(key) end
    Pass(net, 1810)
    grim.ns.Page("groups")
    for i = 1, 5 do Pick(grim, i) end
    Pass(net, SETTLE)
    same(First(odoba), "9 | Grimtusk / Warsong, Arathi or 3 more | Invite", "up for all five")
    same(Up(odoba, "Grimtusk"), "Looking for group | Warsong Gulch: <1 min | Arathi Basin: <1 min | Alterac Valley: <1 min | Darkspear "
        .. "Islands: <1 min | World PVP: <1 min", "under the pointer each of them")
    Stands(odoba, "one up for all five")
    same(Read.Alert(odoba), "Grimtusk | is up for | Warsong, Arathi, Alterac, 2 more | [Invite]", "as many as fit on the card")
    local at = Places(odoba, Card(odoba))
    same(table.concat(at.wrong, "; ") .. table.concat(at.cut, "; "), "", "the card holds them")
    same(Left(grim), "Up for Warsong, Arathi or 3 more\nLook for a group", "and at the left of his own")
    same(Tip(grim, Seen(grim).On(Left(grim):match("^[^\n]+"))), "Looking for group | Warsong Gulch: <1 min | Arathi Basin: <1 min | "
        .. "Alterac Valley: <1 min | Darkspear Islands: <1 min | World PVP: <1 min", "each of them under the pointer")
    Stands(grim, "himself up for all five")
    -- On the page of each of the five he is told once, with nothing of the other four.
    for _, place in ipairs({ "bg:489", "bg:529", "bg:30", "bg:2997" }) do
        odoba.ns.Page("field", "pvp", { place = place })
        same(Plain(Seen.Whole(odoba)):match("Up for it\n.*"), "Up for it\n9 | Grimtusk / Looking for group | Invite", "on the page of " .. place)
        Stands(odoba, "up for it, on the page of " .. place)
    end
    odoba.ns.Page("world", "pvp")
    same(Plain(Seen.Whole(odoba)):match("[^\n]*Up for it[^\n]*\n[^\n]*"), "Up for it\n9 | Grimtusk / In Orgrimmar | Invite",
        "and of World PVP, where he is")
    Fine(net, "three, four and five at once")
end

-- "Invite all" invites those it names, in their order, as many as there are places.
do
    local net, odoba = Guild(function(net)
        for i, name in ipairs({ "Velka", "Skarn", "Kazgar" }) do net.add(name, { total = 3000 * i, class = "MAGE", raceID = 8 }) end
    end)
    for i = 2, 7 do net.worlds[i].ns.Queue.Look("bg:529") end
    Pick(odoba, 2)
    Pass(net, SETTLE)
    same(All(odoba), "Invite all (6)", "six of them")
    local named = {}
    for name in TipOfAll(odoba):match("^Invite all | ([^|]+) |"):gmatch("[^, ]+") do named[#named + 1] = name end
    same(#named, 6, "each of them named")
    PressAll(odoba)
    same(table.concat(odoba.invited, ","), table.concat(named, ",", 1, 4), "the first four of those: a party has no more places")
    same(select(2, List(odoba):gsub("| Invited", "")), 4, "and four rows say so")
    Fine(net, "invite all, and no more")
end

-- Himself at the left: in the queue for two battlegrounds, for each how long, and how long he waits as a rule where his log
-- tells it, under the pointer; looking for a group; inside one.
do
    local net, odoba = Guild()
    local log = odoba.ns.char.log
    for i, wait in ipairs({ 200, 400, nil }) do
        log[#log + 1] = { key = "bg:489", at = math.floor(odoba.server) - 9000 + 1000 * i, day = 1, games = 1, result = "won", won = 1, wait = wait }
    end
    log[#log + 1] = { key = "bg:30", at = math.floor(odoba.server) - 3000, day = 1, games = 1, result = "lost", wait = 900 }
    -- (His line, and what the pointer is told on it.)
    local function Line()
        local line = Left(odoba):match("^[^\n]+")
        return line .. " / " .. Tip(odoba, Seen(odoba).On(line))
    end
    odoba.queue(WARSONG)
    Pass(net, 130)
    odoba.queue(ARATHI)
    Pass(net, 50)
    same(Line(), "Queued for Warsong or Arathi, 3 min / In queue | Warsong Gulch: 3 min, you usually wait 5 min | Arathi Basin: <1 min",
        "in two queues: each with its time, and the usual one where the log has any")
    Stands(odoba, "himself in two queues")
    odoba.queue(ALTERAC)
    Pass(net, 3700)
    same(Line(), "Queued for Warsong, Arathi or Alterac, 1 h 4 min / In queue | Warsong Gulch: 1 h 4 min, you usually wait 5 min | Arathi "
        .. "Basin: 1 h 2 min | Alterac Valley: 1 h 1 min, you usually wait 15 min", "in three, for more than an hour")
    Stands(odoba, "himself in three queues")
    odoba.queue(WARSONG, "active")
    Pass(net, SETTLE)
    same(Line(), "In Warsong Gulch, <1 min / In battle | Warsong Gulch: <1 min", "inside one: that alone, though he is in the queue for others")
    Stands(odoba, "himself inside")
    odoba.leaves()
    Pass(net, SETTLE)
    Pick(odoba, 3)
    Pass(net, 125)
    same(Line(), "Up for Alterac Valley / Looking for group | Alterac Valley: 1 min", "looking for a group: no word of waiting")
    Stands(odoba, "himself looking for a group")
    Pick(odoba, 3)
    Pass(net, 1)
    same(Left(odoba), "Look for a group", "up for nothing: himself alone again")
    for i = 1, 4 do Pick(odoba, i) end
    same(Line(), "Up for Warsong, Arathi or 2 more / Looking for group | Warsong Gulch: <1 min | Arathi Basin: <1 min | Alterac Valley: "
        .. "<1 min | Darkspear Islands: <1 min", "up for all four: in one line")
    Stands(odoba, "himself up for all four")
    for i = 1, 4 do Pick(odoba, i) end
    Fine(net, "himself at the left")
end

-- A group: up to four others stand with him, each with the name under the feet; of more than that how many more there are.
do
    local net, odoba = Guild()
    local others = { { name = "Grimtusk Madeup", class = "ROGUE" }, { name = "Zulgar Madeup", class = "SHAMAN" } }
    for i, name in ipairs({ "Drozz", "Ulgra", "Ashka", "Brugg", "Gorm", "Borgul", "Thrallin", "Moktar", "Kazgar", "Hexla", "Skarn", "Velka" }) do
        others[i + 2] = { name = name .. " Madeup", class = "MAGE" }
    end
    -- So many of them besides himself: what stands at the left then.
    local function With(many)
        odoba.joins({ table.unpack(others, 1, many) }, true, many > 4)
        Pass(net, SETTLE)
        local said = Left(odoba)
        Stands(odoba, "a group of " .. many + 1)
        return said
    end
    local HOW = "\nLook for a group"
    same(With(1), "Grimtusk" .. HOW, "one with him")
    same(With(2), "Grimtusk | Zulgar" .. HOW, "two with him")
    same(With(3), "Grimtusk | Zulgar | Drozz" .. HOW, "three with him")
    same(With(4), "Grimtusk | Zulgar | Drozz | Ulgra" .. HOW, "a full party")
    same(With(5), "Grimtusk | Zulgar | Drozz | Ulgra\nraid of 6" .. HOW, "a raid of six: how many they are")
    same(With(14), "Grimtusk | Zulgar | Drozz | Ulgra\nraid of 15" .. HOW, "a raid of fifteen")
    odoba.queue(WARSONG)
    same(With(4), "Grimtusk | Zulgar | Drozz | Ulgra\nQueued for Warsong Gulch, <1 min\nTell the guild", "a party in a queue")
    same(With(9), "Grimtusk | Zulgar | Drozz | Ulgra\nraid of 10\nQueued for Warsong Gulch, <1 min",
        "ten of them in a queue: no room there for more, so nothing to say in the guild's chat")
    odoba.leaves()
    Pass(net, 1)
    Pick(odoba, 1)
    same(With(2), "Grimtusk | Zulgar\nUp for Warsong Gulch\nLook for a group", "with others he is up for one")
    same(Tip(odoba, Seen(odoba).On("Up for Warsong Gulch")), "Looking for more | Warsong Gulch: <1 min", "he looks for more")
    same(Tip(odoba, Seen(odoba).On("Zulgar")), "Zulgar | Troll Shaman | Guild | Rank: 1 Scout | Rank Points: 1,500 | Kills: 812",
        "under the pointer who that is")
    Seen(odoba).Click("Zulgar")
    same(Read.Where(odoba) .. " " .. tostring(odoba.ns.Menu.At().here.pick), "pvp people Zulgar", "a click: on Guild")
    Fine(net, "a large group")
end

-- More rows than the page holds: a turn of the wheel leads to the rest.
do
    local net, odoba = Guild(function(net)
        for i = 1, 14 do net.add("Mate" .. string.char(96 + i), { total = 1000, class = "MAGE", race = "Troll", raceID = 8 }) end
    end)
    for i = 2, #net.worlds do net.worlds[i].ns.Queue.Look("bg:529") end
    Pass(net, 2 * SETTLE)
    Groups(odoba)
    local pane = odoba.ns.Column.Parts().pane
    pane.Move(-1e6)
    local function InView(name) return Seen(odoba).Right():find(name .. " /", 1, true) ~= nil end
    local first, last = nil, nil
    for name in Seen.Whole(odoba):gmatch("(%a+) / ") do first, last = first or name, name end
    check(InView(first) and not InView(last), "seventeen of them: the last one is not in view")
    Stands(odoba, "more than there is room for")
    for _ = 1, 12 do pane.scroll.scripts.OnMouseWheel(pane.scroll, -1) end
    check(not InView(first) and InView(last), "the wheel leads to him")
    Stands(odoba, "at the list's end")
    local rows = Seen(odoba).Rows()
    local rect = Seen(odoba).Rect(rows[#rows].frame)
    odoba.click(Seen(odoba).At(rect[3] - BUTTON, (rect[2] + rect[4]) / 2))
    same(table.concat(odoba.invited, ","), last, "whose button is his own")
    Fine(net, "a long list")
end

-- Inside a battleground nothing of the others' comes: an empty page says why, and how they come there again once he is out.
do
    local net = Network()
    local odoba = net.add("Odoba", { total = 11210, class = "WARRIOR", raceID = 2 })
    net.login(odoba)
    Pass(net, 20)
    odoba.ns.Page("groups")
    local USUAL = "No one else is up for anything right now / Your guild, communities and friends show up here / as soon as they queue or "
        .. "look for more."
    same(List(odoba), USUAL, "nobody there")
    odoba.queue(WARSONG, "active")
    Pass(net, SETTLE)
    same(List(odoba), "Nothing can be shared inside a battleground / Others show up here a few seconds after you leave.", "inside: why")
    Stands(odoba, "nobody, inside a battleground")
    odoba.leaves()
    Pass(net, SETTLE)
    same(List(odoba), USUAL, "out of it: as before")
    Fine(net, "nobody, inside")
end

------------------------------------------------------------------ random play

-- Five of a guild queue, look for more, get together and part, play, reload, log out and in, stop sharing and share again, in
-- any order; after each of these everyone's page has to say how it stands, by the tests' own reckoning from what each did.
do
    local NAMES = { "Odoba", "Grimtusk", "Zulgar", "Mortis", "Skarn" }
    local FIELDS = { WARSONG, ARATHI, ALTERAC, DARKSPEAR, "World PVP" }
    local SHORTLY = { "Warsong", "Arathi", "Alterac", "Darkspear", "World PVP" }
    local PARTS = { "Battlegrounds", "World PVP" }
    local ROOM = { 10, 15, 5, 15, 40 }
    local NOBODY = "No one else is up for anything right now / Your guild, communities and friends show up here / as soon as they queue "
        .. "or look for more."
    local DEAF = "Nothing can be shared inside a battleground / Others show up here a few seconds after you leave."
    local alls = 0                          -- how often there was a button for all of them
    local seed
    local function Random(n)
        seed = (seed * 1103515245 + 12345) % 2147483648
        return math.floor(seed / 65536) % n + 1
    end

    local function Play(rounds)
        local net, all, ranks = Network(), {}, {}
        for i, name in ipairs(NAMES) do
            ranks[name] = net.add(name, { total = 1000 * i, class = "WARRIOR", raceID = 2 }).ns.Game.RankAt(1000 * i)
            -- How it stands: his group (whose it is), what he is queued and up for, what he plays, whether he is there and
            -- shares; lost: one has left his group while he plays, and the game does not tell who is still in it until he is
            -- out.
            all[i] = { name = name, leads = i, queues = {}, looks = {}, on = true, shares = true }
        end
        for _, w in ipairs(net.worlds) do net.login(w) end
        Pass(net, 20)
        local function Open(w)
            w.ns.Page("groups", "pvp")
            Come(w)
        end
        for _, w in ipairs(net.worlds) do Open(w) end

        local function Group(i)
            local list = {}
            for j, its in ipairs(all) do if its.on and its.leads == all[i].leads then list[#list + 1] = j end end
            table.sort(list, function(a, b)
                if (a == all[i].leads) ~= (b == all[i].leads) then return a == all[i].leads end
                return a < b
            end)
            return list
        end
        local function Tell(list)
            local worlds = {}
            for n, i in ipairs(list) do worlds[n] = net.worlds[i] end
            net.group(worlds)
        end
        local function Busy(its) return its.plays or next(its.queues) end
        local function Free(i)
            for _, j in ipairs(Group(i)) do if Busy(all[j]) then return false end end
            return true
        end
        -- One is by himself from now on: what he was up for as one of another's group is over.
        local function Alone(i)
            local rest = Group(i)
            if #rest == 1 then return end
            local leads = all[i].leads == i
            table.remove(rest, leads and 1 or nil)
            if not leads then
                for n, j in ipairs(rest) do if j == i then table.remove(rest, n) end end
                rest = {}
                for _, j in ipairs(Group(i)) do if j ~= i then rest[#rest + 1] = j end end
            end
            all[i].leads = i
            if not leads then all[i].looks = {} end
            for _, j in ipairs(rest) do
                if leads then all[j].looks = {} end
                all[j].leads = rest[1]
                if all[j].plays then all[j].lost = true end
            end
            Tell({ i })
            Tell(rest)
        end

        -- What one's page has to say of the others.
        local function Reckon(viewer)
            local me, lines, groups, order = all[viewer], {}, {}, { queue = 1, look = 2, online = 3 }
            local playing = {}
            for i, its in ipairs(all) do
                if i ~= viewer and its.on and its.shares and (its.leads ~= me.leads or me.lost) then
                    if its.plays then
                        playing[its.plays] = playing[its.plays] or {}
                        table.insert(playing[its.plays], its.name)
                    else
                        local fields, state = {}, next(its.queues) and "queue" or next(its.looks) and "look" or "online"
                        for n = 1, 5 do
                            if state == "queue" and its.queues[n] or state == "look" and its.looks[n] then fields[#fields + 1] = n end
                        end
                        local group = groups[its.leads] or { state = "online", fields = {}, many = 1, names = {} }
                        groups[its.leads] = group
                        local led = i == its.leads and state ~= "online"
                        if led or order[state] < order[group.state] then
                            group.state, group.fields, group.led = state, fields, led
                        elseif state == "look" and group.state == "look" and not group.led then
                            -- Who leads says nothing: all that the others are up for.
                            local either = {}
                            for _, n in ipairs(fields) do either[n] = true end
                            for _, n in ipairs(group.fields) do either[n] = true end
                            group.fields = {}
                            for n = 1, 5 do if either[n] then table.insert(group.fields, n) end end
                        end
                        -- How many they are is told by who leads them, and by each one who is up for something.
                        if i == its.leads or state ~= "online" then group.many = #Group(i) end
                        group.names[#group.names + 1] = its.name
                        if i ~= its.leads and not (all[its.leads].shares and not all[its.leads].plays) then group.names[0] = true end
                    end
                end
            end
            -- A row for each that is up for something, under what it is up for first; who is in none of them, and not with him,
            -- is counted.
            local shown, more = {}, 0
            for leads, group in pairs(groups) do
                local head = all[leads].name
                local many = math.max(group.many, #group.names + (group.names[0] and 1 or 0))
                if group.state ~= "online" then
                    local names = {}
                    for n, f in ipairs(group.fields) do names[n] = FIELDS[f] end
                    lines[#lines + 1] = ("%s: %s %s, %s%s"):format(PARTS[group.fields[1] == 5 and 2 or 1], group.state, head,
                        table.concat(names, ", "), many > 1 and " | " .. many or "")
                    for _, name in ipairs(group.names) do shown[name] = true end
                end
            end
            for f, names in pairs(playing) do
                table.sort(names, function(a, b)            -- the highest rank first
                    if ranks[a] ~= ranks[b] then return ranks[a] > ranks[b] end
                    return a < b
                end)
                lines[#lines + 1] = PARTS[1] .. ": in " .. FIELDS[f] .. ": " .. table.concat(names, ", ")
            end
            for i, its in ipairs(all) do
                if i ~= viewer and its.on and its.shares and its.leads ~= me.leads and not its.plays and not shown[its.name] then
                    more = more + 1
                end
            end
            local nobody = #lines == 0
            if nobody then lines[1] = me.plays and DEAF or NOBODY end
            if more > 0 and not me.plays then lines[#lines + 1] = more .. (nobody and " online" or " more online") end
            -- Those he could invite all at once: up for the same as he, each alone, and he alone or the one who leads.
            local mine, some, room = next(me.queues) and me.queues or me.looks, 0, 0
            for n in pairs(mine) do room = math.max(room, ROOM[n]) end
            for i, its in ipairs(all) do
                local alike = false
                for n in pairs(its.looks) do alike = alike or mine[n] end
                if i ~= viewer and alike and its.on and its.shares and its.leads ~= me.leads and #Group(i) == 1 and not next(its.queues)
                    and not its.plays then
                    some = some + 1
                end
            end
            if some > 1 and me.leads == viewer and not me.plays and #Group(viewer) < math.min(room, 5) then
                lines[#lines + 1] = PARTS[next(mine) == 5 and not next(mine, 5) and 2 or 1] .. ": Invite all (" .. some .. ")"
            end
            table.sort(lines)
            return table.concat(lines, "\n")
        end
        -- What it says: by the words of each row, and by what the pointer is told on it, which has everything whole.
        local function Says(at)
            local lines, part, last = {}, "none", 0
            for _, row in ipairs(at.Rows()) do
                local words, told = Plain(row.words), {}
                for i, line in ipairs(row.frame.its.Tip and row.frame.its.Tip() or {}) do
                    told[i] = type(line) == "table" and line[1] .. (line[2] and ": " .. line[2] or "") or line
                end
                told = " | " .. Plain(table.concat(told, " | ")) .. " | "
                local head, link = words:match("^([^|/\n]+) | (Invite all %(%d+%))$")
                if head or words == PARTS[1] or words == PARTS[2] then
                    part, last = head or words, 0
                    if link then
                        lines[#lines + 1] = part .. ": " .. link
                        alls = alls + 1
                    end
                elseif words:find(" ›", 1, true) then
                    lines[#lines + 1] = words:sub(1, -5)
                elseif not words:find(" / ", 1, true) or words == NOBODY or words == DEAF then
                    lines[#lines + 1] = words
                elseif told:find(" | Who: ", 1, true) then
                    -- Those inside one: their names, the same under the pointer; how long, where that is known.
                    local names, field = words:gsub("^%d+ | ", ""):match("^(.-) / In ([^,]+)")
                    lines[#lines + 1] = part .. ": in " .. field .. ": " .. names
                    if told:match("Who: ([^|]+) |") ~= names or not told:find("^ | " .. field .. " | ") then
                        lines[#lines + 1] = "another word under the pointer: " .. told
                    end
                    last = 4
                else
                    local name, line, button = words:gsub("^%d+ | ", ""):match("^(%a+) / ([^|]+) ?|? ?(.*)$")
                    line = line:gsub(" $", "")
                    local state = told:find(" | Queued | ", 1, true) and "queue" or told:find(" | Looking for ", 1, true) and "look" or "none"
                    local with = told:match(" | With: ([^|]+) |")
                    local many = 1
                    for one in (with or ""):gmatch("[^,]+") do many = many + (tonumber(one:match("^ ?(%d+) more$")) or 1) end
                    local fields, short = {}, {}
                    for n, field in ipairs(FIELDS) do
                        if told:find(" | " .. field .. ": <?%d") then
                            fields[#fields + 1], short[#short + 1] = field, SHORTLY[n]
                        end
                    end
                    -- For the world alone, under its own heading, where he is; else what it is for: three by name, or two and how
                    -- many more; then how many they are.
                    local want = part == PARTS[2] and "In Orgrimmar" or #short > 3 and ("%s, %s or %d more"):format(short[1], short[2], #short - 2)
                        or table.concat(short, ", "):gsub(", ([^,]+)$", " or %1")
                    if many > 1 then want = want .. ", group of " .. many end
                    if line ~= want then lines[#lines + 1] = ("another line: %s, wanted: %s"):format(line, want) end
                    if state == "look" and not told:find(with and " | Looking for more | " or " | Looking for group | ", 1, true) then
                        lines[#lines + 1] = "another word: " .. told
                    end
                    lines[#lines + 1] = ("%s: %s %s, %s%s"):format(part, state, name, table.concat(fields, ", "), many > 1 and " | " .. many or "")
                    -- Those he can ask to join, those he can invite, those there is no way with; then who is inside.
                    local place = (button == "Ask to join" or button == "Asked") and 1 or button ~= "" and 2 or 3
                    if place < last then lines[#lines + 1] = "out of its place: " .. name end
                    last = place
                end
            end
            table.sort(lines)
            return table.concat(lines, "\n")
        end

        local done = {}
        for _ = 1, rounds do
            local i, act, wait = Random(5), Random(15), 6
            local its, w = all[i], net.worlds[i]
            local what
            if act == 1 and not its.on then
                its.on, its.looks, wait, what = true, {}, 72, "logs in"
                net.login(w)
                Pass(net, 1)
                Open(w)
            elseif not its.on then
                what = nil
            elseif act <= 4 and Free(i) then
                -- The whole group queues, for one or two.
                local n = Random(4)
                for _, j in ipairs(Group(i)) do
                    all[j].queues[n], all[j].looks = true, {}
                    net.worlds[j].queue(FIELDS[n])
                end
                what = "queues for " .. FIELDS[n]
            elseif act == 5 and next(its.queues) then
                for _, j in ipairs(Group(i)) do
                    all[j].queues = {}
                    net.worlds[j].leaves()
                end
                what = "leaves the queue"
            elseif act == 6 and its.plays then
                its.plays, its.lost = nil, nil
                w.leaves()
                wait, what = 8, "comes out"
            elseif act == 6 and next(its.queues) then
                local n = next(its.queues)
                for _, j in ipairs(Group(i)) do
                    all[j].queues, all[j].plays = {}, n
                    net.worlds[j].leaves()
                    net.worlds[j].queue(FIELDS[n], "active")
                end
                what = "goes in"
            elseif (act == 7 or act == 8 or act > 12) and Free(i) and its.shares then
                -- For Warsong Gulch more often than for the others, so that several are up for the same.
                local n = math.min(Random(5), Random(5))
                Pick(w, n)
                its.looks[n] = not its.looks[n] or nil
                what = "looks for " .. FIELDS[n]
            elseif act == 9 and Free(i) then
                -- He joins another one's group, or leaves his.
                local j = Random(5)
                if j == i or its.leads == all[j].leads then
                    Alone(i)
                    what = "goes his way"
                elseif all[j].on and Free(j) and #Group(i) == 1 then
                    its.leads, its.looks = all[j].leads, {}
                    Tell(Group(j))
                    what = "joins " .. NAMES[j]
                end
            elseif act == 10 and not Busy(its) then
                Alone(i)
                its.on, what = false, "logs out"
                net.logout(w)
                net.worlds[i] = net.again(w, 90)
            elseif act == 11 then
                local next = net.again(w, 5)
                net.login(next, true)
                Pass(net, 1)
                Open(next)
                wait, what = 72, "reloads"
            elseif act == 12 then
                its.shares = not its.shares
                if not its.shares then its.looks = its.looks end
                Turn(w, "share", its.shares)
                wait, what = 8, its.shares and "shares" or "shares no more"
            end
            if what then
                done[#done + 1] = NAMES[i] .. " " .. what
                Pass(net, wait)
                for j, viewer in ipairs(net.worlds) do
                    if all[j].on then
                        viewer.ns.Redraw()
                        local at = Seen(viewer)
                        local got, want = Says(at), Reckon(j)
                        if got ~= want then
                            same(got, want, ("random play, %s's page after: %s"):format(NAMES[j], table.concat(done, "; ")))
                            return false
                        end
                        if at.wrong[1] or at.cut[1] then
                            same(table.concat(at.wrong, "; ") .. table.concat(at.cut, "; "), "", "random play, out of place: " .. NAMES[j])
                            return false
                        end
                    end
                end
            end
        end
        count = count + #done
        Fine(net, "random play")
        return true
    end
    for play = 1, tonumber(arg[3]) or 12 do                                                                         -- in parts
        seed = 20261220 + 7919 * (tonumber(arg[4]) or 2) + 104729 * play
        if not Play(40) then break end
    end
    check(alls > 0 or _G.PART or arg[3] ~= nil, "a button for all in some of them")
    if arg[3] then print("a button for all, so often: " .. alls) end
end

print(failed == 0 and ("pvp groups: ok (%d checks)"):format(count) or ("pvp groups: %d of %d FAILED"):format(failed, count))
if failed > 0 then os.exit(1) end
