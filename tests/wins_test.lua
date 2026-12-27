-- What KinetixPVPForever says of battlegrounds won: a guild win in the guild's chat, one line for the whole group, and so many
-- won in a row; the card that tells the others of the latter, and its button "Grats"; and what is offered where the game lets
-- no addon write in the guild's chat. Of a battleground lost nothing is ever said. What his character does as it is over; how
-- many he has won in a row on the card after the game; and who queued with him, on the stage of the page History. Several
-- made-up games, each a player with the addon (company.lua). Every name in it is made up.
-- usage (from the project's folder): lua tests/wins_test.lua KinetixPVPForever [stop|-] [random plays: 12] [other ones]
local C = dofile("tests/company.lua")("pvp wins")
local check, same, Pass, Read, Card, Tip, Fine = C.check, C.same, C.Pass, C.Read, C.Card, C.Tip, C.Fine
local OLD = dofile("tests/older.lua")("1.0.0")
local WARSONG, ARATHI = "Warsong Gulch", "Arathi Basin"

local function Alert(w) return C.Plain(Read.Alert(w)) end
-- The words at the foot of the card after a game; "none" without it.
local function Foot(w)
    local words = Read.Card(w)
    if words == "" then return "none" end
    return C.Plain(words:match(" to Knight[^|]*| (.*)$") or words:match(" to [%u][^|]*| (.*)$") or "")
end
-- What was said in the guild's chat since it was asked last, and whispered: "Grimtusk: Won ...". A new rank's line only where
-- it is asked for (ranks): they come to one now and then as they play.
local marks = {}
local function Said(net, ranks)
    local list = {}
    for _, w in ipairs(net.worlds) do
        for i = (marks[w] or 0) + 1, #w.told do
            local its = w.told[i]
            if ranks or not its[1]:find("^Reached") then
                list[#list + 1] = ("%s%s: %s"):format(w.short, its[2] == "WHISPER" and " to " .. its[3] or "", its[1])
            end
        end
        marks[w] = #w.told
    end
    return C.Plain(table.concat(list, " / "))
end
-- The score as the next match of these ends, the player's side's first.
local function Score(list, own, other)
    for _, w in ipairs(list) do
        local horde = (w.game.side or 0) == 0
        w.game.widgets = { { 7, 3, { leftBarValue = horde and other or own, leftBarMax = 2000, rightBarValue = horde and own or other,
            rightBarMax = 2000 } } }
    end
end
-- Who is in a group queues with it, the others alone.
local function Queue(net, list, field)
    for _, w in ipairs(list) do w.queue(field, nil, nil, w.game.group ~= nil) end
    Pass(net, 2)
end
local function Win(net, list, field)
    Score(list, 2000, 1450)
    Queue(net, list, field or ARATHI)
    C.Play(net, list, field or ARATHI, "won")
end
local function Lose(net, list, field)
    Score(list, 1450, 2000)
    Queue(net, list, field or ARATHI)
    C.Play(net, list, field or ARATHI, "lost")
end
-- So many won before, by himself or with others of the guild.
local function Before(list, many, together)
    for _, w in ipairs(list) do
        for i = many, 1, -1 do
            local names = {}
            for _, other in ipairs(together and list or {}) do if other ~= w then names[#names + 1] = other.short end end
            C.Played(w, 3600 * i, 529, "won", table.concat(names, " "))
            w.ns.char.log[#w.ns.char.log].guild = names[2] and true or nil
        end
        w.ns.Changed()
    end
end
-- The button on a line at the foot of the card after a game.
local function Chip(w, words)
    local _, _, lines = w.ns.ResultCard.Frame()
    for _, line in ipairs(lines or {}) do
        if line.its and line.its.button == words then return line.chip end
    end
end
-- His card, once it says that; as it is then, or after so many seconds.
local function Until(net, w, words, seconds)
    for _ = 1, seconds or 20 do
        if Alert(w):find(words) then break end
        Pass(net, 1)
    end
    return Alert(w)
end
-- What waits, too, in its turn.
local function Watch(net, w, seconds)
    local seen, before = {}, nil
    for _ = 1, seconds do
        Pass(net, 1)
        local now = Alert(w)
        if now ~= "none" and now ~= before then seen[#seen + 1] = now end
        before = now
    end
    return table.concat(seen, " / ")
end

------------------------------------------------------------------ the guild's win

do
    local net, odoba, grim, zul, mortis = C.Guild()
    local all = { odoba, grim, zul, mortis }
    net.group({ grim, odoba, zul, mortis })
    Pass(net, 5)
    Said(net)
    Win(net, all)
    same(Said(net), "Grimtusk: Won Arathi Basin 2,000-1,450 with Odoba, Zulgar and Mortis!", "the first by name says it, at once")
    Pass(net, 10)
    same(Foot(odoba), "Another one with your group? [One more]", "nothing of it on the card")
    Pass(net, 50)
    same(Said(net), "", "nobody else does")
    Win(net, all, WARSONG)
    Pass(net, 30)
    same(Said(net), "Grimtusk: Won Warsong Gulch 2,000-1,450 with Odoba, Zulgar and Mortis, 2 in a row!", "how many the group has won")
    Lose(net, all)
    Pass(net, 60)
    same(Said(net), "", "never one that was lost")
    Win(net, all)
    Pass(net, 30)
    same(Said(net), "Grimtusk: Won Arathi Basin 2,000-1,450 with Odoba, Zulgar and Mortis!", "and the row begins anew")
    -- He wants none, or has nothing posted for him: the next by name, a while after.
    C.Turn(grim, "wins", false)
    Win(net, all)
    same(Said(net), "", "he does not")
    Pass(net, 30)
    same(Said(net), "Mortis: Won Arathi Basin 2,000-1,450 with Grimtusk, Odoba and Zulgar, 2 in a row!", "the next by name")
    C.Turn(mortis, "post", false)
    Win(net, all)
    Pass(net, 30)
    same(Said(net), "Mortis: Won Arathi Basin 2,000-1,450 with Grimtusk, Odoba and Zulgar, 3 in a row!",
        "his other lines off: this one has a switch of its own")
    for _, w in ipairs(all) do C.Turn(w, "wins", false) end
    Win(net, all)
    Pass(net, 60)
    same(Said(net), "", "nobody wants it")
    Fine(net, "guild wins")
end

-- Whoever leads has nothing to do with it: that changes in a game, and not all of them are told of the same one.
do
    local net, odoba, grim, zul, mortis = C.Guild()
    local all = { odoba, grim, zul, mortis }
    net.group({ zul, odoba, grim, mortis })
    Pass(net, 5)
    Win(net, all)
    Pass(net, 60)
    same(Said(net), "Grimtusk: Won Arathi Basin 2,000-1,450 with Zulgar, Odoba and Mortis!", "another one leads: the same one says it")
    for _, w in ipairs(all) do
        w.game.group.lead = true
        for _, its in ipairs(w.game.group.members) do its.lead = false end
    end
    Win(net, all)
    Pass(net, 60)
    same(Said(net), "Grimtusk: Won Arathi Basin 2,000-1,450 with Zulgar, Odoba and Mortis, 2 in a row!", "each takes himself to lead: one line")
    Fine(net, "whoever leads")
end

-- Not of the guild: whoever leads; a group too small, or with more strangers; whom he is alone; not in a guild.
do
    local net, odoba, grim, zul, mortis = C.Guild(function(net)
        for _, name in ipairs({ "Drozz", "Ulgra", "Hexla" }) do net.add(name, { total = 4000, class = "MAGE", raceID = 8 }, false) end
    end)
    local drozz, ulgra, hexla = net.worlds[5], net.worlds[6], net.worlds[7]
    net.group({ drozz, odoba, grim, zul })
    Pass(net, 5)
    Win(net, { odoba, grim, zul, drozz })
    same(Said(net), "Grimtusk: Won Arathi Basin 2,000-1,450 with Odoba, Zulgar and 1 more!", "a stranger leads: the first by name")
    net.group({ drozz, odoba, grim, zul, ulgra, hexla }, true)
    Pass(net, 5)
    Win(net, { odoba, grim, zul, drozz, ulgra, hexla })
    Pass(net, 60)
    same(Said(net), "", "as many strangers as of the guild")
    for _, w in ipairs(net.worlds) do net.group({ w }) end
    net.group({ odoba, grim })
    Pass(net, 5)
    Win(net, { odoba, grim })
    Pass(net, 60)
    same(Said(net), "", "two of it are no group of the guild")
    net.group({ drozz, ulgra, hexla })
    net.group({ odoba })
    net.group({ grim })
    Pass(net, 5)
    Win(net, { drozz, ulgra, hexla, odoba, mortis })
    Pass(net, 60)
    same(Said(net), "", "alone, or in no guild")
    Fine(net, "not of the guild")
end

-- One of them runs an older version: he says nothing, and nobody waits for him. One who shares nothing comes last.
if OLD then
    local net, odoba, grim, zul = C.Guild(function(net)
        net.add("Ashka", { total = 4000, class = "MAGE", raceID = 8 }, true, OLD)
    end)
    local ashka = net.worlds[5]
    local all = { odoba, grim, zul, ashka }
    net.group({ ashka, odoba, grim, zul })
    Pass(net, 5)
    Win(net, all)
    same(Said(net), "Grimtusk: Won Arathi Basin 2,000-1,450 with Ashka, Odoba and Zulgar!", "an older one leads: the first by name")
    C.Turn(grim, "share", false)
    C.Turn(zul, "share", false)
    Pass(net, 5)
    Win(net, all)
    same(Said(net), "Odoba: Won Arathi Basin 2,000-1,450 with Ashka and 2 more, 2 in a row!",
        "whom the others know of first; who shares nothing is not named")
    C.Turn(odoba, "wins", false)
    Win(net, all)
    Pass(net, 60)
    same(Said(net), "Grimtusk: Won Arathi Basin 2,000-1,450 with Ashka, Odoba and 1 more, 3 in a row!",
        "whoever shares nothing after those who do, and never two")
    Fine(net, "older ones, and one who shares nothing")
end

-- The chat is not free, or a loading screen up: as soon as it is; what the others said meanwhile is heard first. Not for ever.
do
    local net, odoba, grim, zul, mortis = C.Guild()
    local all = { odoba, grim, zul, mortis }
    net.group({ grim, odoba, zul, mortis })
    Pass(net, 5)
    for _, w in ipairs(all) do w.game.lockdown = true end
    Win(net, all)
    Pass(net, 40)
    same(Said(net), "", "the chat is held back")
    for _, w in ipairs(all) do w.game.lockdown = false end
    Pass(net, 10)
    same(Said(net), "Grimtusk: Won Arathi Basin 2,000-1,450 with Odoba, Zulgar and Mortis!", "free: once")
    for _, w in ipairs(all) do w.game.lockdown = true end
    Win(net, all)
    Pass(net, 200)
    for _, w in ipairs(all) do w.game.lockdown = false end
    Pass(net, 60)
    same(Said(net), "", "too late: nobody any more")
    Lose(net, all)
    -- Whoever leads is behind a loading screen as it is his turn.
    local travel = grim.travel
    grim.game.loading = 14
    Score(all, 2000, 900)
    Queue(net, all, ARATHI)
    for _, w in ipairs(all) do w.queue(ARATHI, "confirm") end
    Pass(net, 3)
    for _, w in ipairs(all) do
        w.game.over = false
        w.travel(529)
        w.queue(ARATHI, "active")
    end
    Pass(net, 300)
    for _, w in ipairs(all) do w.matchOver(0, 600) end
    grim.leaves(ARATHI)
    travel(1446)
    Pass(net, 60)
    same(Said(net), "Mortis: Won Arathi Basin 2,000-900 with Grimtusk, Odoba and Zulgar!", "the next one, and he does not say it again")
    grim.game.loading = nil
    Fine(net, "not free")
end

-- He leaves before the end, or the game goes down and tells of it later: nothing.
do
    local net, odoba, grim, zul, mortis = C.Guild()
    local all = { odoba, grim, zul, mortis }
    net.group({ grim, odoba, zul, mortis })
    Pass(net, 5)
    Queue(net, all, ARATHI)
    for _, w in ipairs(all) do
        w.queue(ARATHI, "confirm")
        w.travel(529)
        w.queue(ARATHI, "active")
    end
    Pass(net, 300)
    for _, w in ipairs(all) do
        w.leaves(ARATHI)
        w.travel(1446)
    end
    Pass(net, 60)
    same(odoba.ns.char.log[#odoba.ns.char.log].result, "left", "left early")
    same(Said(net), "", "of which nothing is said")
    Fine(net, "left early")
end

------------------------------------------------------------------ so many in a row

do
    local net, odoba, grim, zul, mortis = C.Guild(function(net)
        net.add("Kazgar", { total = 6000, class = "HUNTER", raceID = 2 })
        net.add("Drozz", { total = 4000, class = "MAGE", raceID = 8 }, false)
        net.friends(net.worlds[1], net.worlds[6])
    end)
    local drozz = net.worlds[6]
    Before({ odoba }, 3)
    Win(net, { odoba })
    Pass(net, 30)
    same(Said(net) .. Alert(grim), "none", "four in a row: nothing")
    Win(net, { odoba })
    same(Said(net), "Odoba: Won 5 battlegrounds in a row!", "five in a row")
    Pass(net, 5)
    same(Alert(grim), "Odoba | reached | 5 wins in a row | [Grats]", "the others' card")
    same(Alert(drozz), "Odoba | reached | 5 wins in a row | [Grats]", "a friend's, too")
    same(Alert(odoba), "none", "none of his own")
    local at = C.Places(grim, Card(grim))
    same(table.concat(at.wrong, "; ") .. table.concat(at.cut, "; "), "", "nothing out of place in it")
    same(Tip(grim, Card(grim).chip), "Grats | \"Grats Odoba!\" | Click: say this in guild chat", "what the button does")
    same(Tip(drozz, Card(drozz).chip), "Grats | Click: whisper \"Grats!\" to them", "for a friend")
    grim.click(Card(grim).chip)
    drozz.click(Card(drozz).chip)
    same(Said(net), "Grimtusk: Grats Odoba! / Drozz to Odoba: Grats!", "in the guild's chat; a friend whispers")
    same(Read.Button(Card(grim).chip), "(Grats)", "pressed")
    grim.click(Card(grim).chip)
    drozz.click(Card(drozz).chip)
    same(Said(net), "", "once")
    zul.click(Card(zul))
    same(Read.Where(zul) .. " " .. zul.ns.Menu.At().here.pick, "pvp challenges run", "a click on the card: that challenge")
    zul.ns.Close()
    Win(net, { odoba })
    Pass(net, 60)
    same(Said(net) .. Alert(mortis), "none", "six: nothing")
    Lose(net, { odoba })
    Before({ odoba }, 4)
    -- He wants nothing posted: the others' addons are told all the same.
    C.Turn(odoba, "post", false)
    Win(net, { odoba })
    Pass(net, 3)
    same(Said(net), "", "nothing in the guild's chat where he wants nothing there")
    Pass(net, 60)
    Fine(net, "in a row")
end
-- By steps, from the 25th on Legendary ones; the friend who is not online is not whispered; the guild's alerts are turned off.
for _, step in ipairs({ 10, 15, 25, 50 }) do
    local net, odoba, grim = C.Guild()
    Before({ odoba }, step - 1)
    Win(net, { odoba })
    Pass(net, 8)
    same(Said(net), (step < 25 and "Odoba: Won %d battlegrounds in a row!" or "Odoba: Legendary challenge done: %d wins in a row!"):format(step),
        "a step")
    same(Alert(grim), (step < 25 and "Odoba | reached | %d wins in a row | [Grats]"
        or "Odoba | Legendary challenge | %d wins in a row | [Grats]!"):format(step), "its card")
    Pass(net, 60)
    same(Said(net) .. Alert(grim), "none", "and nothing else of it")
    Fine(net, "a step")
end
do
    local net, odoba, _, zul, mortis = C.Guild(function(net)
        net.add("Drozz", { total = 4000, class = "MAGE", raceID = 8 }, false)
        net.friends(net.worlds[1], net.worlds[5])
    end)
    local drozz = net.worlds[5]
    Before({ odoba }, 4)
    C.Turn(zul, "news", false)
    Win(net, { odoba })
    Pass(net, 8)
    same(Alert(zul), "none", "no alerts of the guild's wanted")
    net.logout(odoba)
    Pass(net, 1)
    same(Alert(drozz), "Odoba | reached | 5 wins in a row", "a friend who has gone: no button")
    same(Alert(mortis), "Odoba | reached | 5 wins in a row | [Grats]", "one of the guild: the chat is still there")
    Fine(net, "a friend who has gone")
end

-- A group of the guild: its line has the number already where its run is his; else each says his own. The others have one card
-- for all of them, and none about one another.
do
    local net, odoba, grim, zul, mortis = C.Guild(function(net)
        net.add("Kazgar", { total = 6000, class = "HUNTER", raceID = 2 })
        net.add("Drozz", { total = 4000, class = "MAGE", raceID = 8 }, false)
        for i = 1, 4 do net.friends(net.worlds[6], net.worlds[i]) end
    end)
    local kazgar, drozz = net.worlds[5], net.worlds[6]
    local all = { odoba, grim, zul, mortis }
    net.group({ grim, odoba, zul, mortis })
    Pass(net, 5)
    Before(all, 4, true)
    Said(net)
    Win(net, all)
    Pass(net, 7)
    same(Said(net), "Grimtusk: Won Arathi Basin 2,000-1,450 with Odoba, Zulgar and Mortis, 5 in a row!", "one line tells all of it")
    local FOUR = "^%a+, %a+ %+2 | reached | 5 wins in a row | %[Grats%]$"
    local words = Until(net, kazgar, FOUR)
    check(words:find(FOUR), "one card for the four: " .. words)
    same(Tip(kazgar, Card(kazgar).chip), "Grats | \"Grats all!\" | Click: say this in guild chat", "of more than three")
    check(Until(net, drozz, FOUR):find(FOUR), "a friend's: " .. Alert(drozz))
    same(Tip(drozz, Card(drozz).chip), "Grats | Click: whisper \"Grats!\" to each of them", "each of them")
    kazgar.click(Card(kazgar).chip)
    drozz.click(Card(drozz).chip)
    local list = {}
    for one in (Said(net) .. " / "):gmatch("(.-) / ") do list[#list + 1] = one end
    table.sort(list)
    same(table.concat(list, " / "), "Drozz to Grimtusk: Grats! / Drozz to Mortis: Grats! / Drozz to Odoba: Grats! / "
        .. "Drozz to Zulgar: Grats! / Kazgar: Grats all!", "said")
    Fine(net, "a group's run")
end
do
    -- Of themselves each has one for his own step of a challenge, and none about another one of them.
    local net, odoba, grim, zul, mortis = C.Guild()
    local all, seen = { odoba, grim, zul, mortis }, {}
    net.group({ grim, odoba, zul, mortis })
    Pass(net, 5)
    Before(all, 4, true)
    Win(net, all)
    for _ = 1, 100 do
        Pass(net, 1)
        for _, w in ipairs(all) do
            if Alert(w) ~= "none" then seen[w] = (seen[w] or "") .. Alert(w) .. "\n" end
        end
    end
    for _, w in ipairs(all) do
        check(not (seen[w] or ""):find("reached", 1, true), "none about one another: " .. w.short .. ": " .. tostring(seen[w]))
        check((seen[w] or ""):find("| Challenge |", 1, true) ~= nil, "a step of a challenge, for himself: " .. w.short)
    end
    Fine(net, "a group's own steps")
end
do
    -- Odoba has won four by himself, the others none: the group's first.
    local net, odoba, grim, zul, mortis = C.Guild()
    local all = { odoba, grim, zul, mortis }
    net.group({ odoba, grim, zul, mortis })
    C.Turn(grim, "own:step", false)
    Pass(net, 5)
    Before({ odoba }, 4)
    Said(net)
    Win(net, all)
    Pass(net, 4)
    same(Said(net), "Odoba: Won 5 battlegrounds in a row! / Grimtusk: Won Arathi Basin 2,000-1,450 with Odoba, Zulgar and Mortis!",
        "the group's win by the first of them, and his own run")
    -- Not before the card after the game has gone.
    Pass(net, 22)
    same(Alert(grim), "Odoba | reached | 5 wins in a row | [Grats]", "his group has not won as many: the card")
    -- The same news twice, and more of it since, while he can not be told: one card, of the latest.
    grim.click(Card(grim).cross)
    Pass(net, 60)
    grim.fight()
    grim.ns.Alerts.News("Zulgar Madeup", { run = 5 })
    grim.ns.Alerts.News("Mortis Madeup", { run = 5 })
    grim.ns.Alerts.News("Zulgar Madeup", { run = 5 })
    grim.ns.Alerts.News("Mortis Madeup", { run = 10 })
    grim.inFight = false
    same(Watch(net, grim, 150), "Zulgar | reached | 5 wins in a row | [Grats] / Mortis | reached | 10 wins in a row | [Grats]",
        "each one's latest")
    -- Two and three of them by name.
    grim.ns.Alerts.News("Zulgar Madeup", { run = 15 })
    grim.ns.Alerts.News("Mortis Madeup", { run = 15 })
    Pass(net, 1)
    same(Alert(grim), "Zulgar, Mortis | reached | 15 wins in a row | [Grats]", "two on a card")
    same(Tip(grim, Card(grim).chip), "Grats | \"Grats Zulgar and Mortis!\" | Click: say this in guild chat", "both by name")
    grim.ns.Alerts.News("Odoba Madeup", { run = 15 })
    same(Alert(grim), "Zulgar, Mortis +1 | reached | 15 wins in a row | [Grats]", "one more, in place")
    grim.click(Card(grim).chip)
    same(Said(net), "Grimtusk: Grats Zulgar, Mortis and Odoba!", "all three")
    Fine(net, "his own run in a group")
end

-- What another one's addon says that is no such step, or no news at all.
do
    local net, odoba, grim = C.Guild()
    for _, text in ipairs({ "E1;s;7", "E1;s;0", "E1;s;", "E1;s;5;1", "E1;s;500", "E1;q;5", "E1;s;-5" }) do
        grim.env.C_ChatInfo.SendAddonMessage("KinetixPVP", text, "GUILD")
        Pass(net, 1)
        same(Alert(odoba), "none", text)
    end
    grim.env.C_ChatInfo.SendAddonMessage("KinetixPVP", "E1;s;5", "GUILD")
    Pass(net, 1)
    same(Alert(odoba), "Grimtusk | reached | 5 wins in a row | [Grats]", "one that is")
    Fine(net, "strange words")
end

------------------------------------------------------------------ Legendary steps

-- One line for all of his group who come to the same step together, by the first of them by name who says such lines; the
-- others have a card for them. Four in a group: who has turned these lines off does not say it, but is on it; one with a
-- version before 2.1.0 knows nothing of them.
local FULL = "Legendary challenge done%s: 25 wins in a full group!"
local function Reach(list, key, step)
    for _, w in ipairs(list) do
        if w.ns.Switches then w.ns.News.Feat(w.ns.Challenges.Get(key), step) end
    end
end
for _, off in ipairs({ "", "Grimtusk", "Grimtusk Mortis", "Grimtusk Mortis Odoba", "Grimtusk Mortis Odoba Zulgar" }) do
    local net, odoba, grim, zul, mortis = C.Guild(function(net) net.add("Kazgar", { total = 6000, class = "HUNTER", raceID = 2 }) end)
    local all = { grim, mortis, odoba, zul }
    net.group(all)
    Pass(net, 5)
    Said(net)
    local first
    for _, w in ipairs(all) do
        local out = off:find(w.short, 1, true) ~= nil
        if out then C.Turn(w, "post:legend", false) end
        first = first or not out and w or nil
    end
    Reach(all, "whole", 4)
    Pass(net, 6)
    check(Alert(net.worlds[5]):find("^%a+, %a+ %+2 | Legendary challenge | 25 wins in a full group | %[Grats%]!$"), "one card for the four: "
        .. Alert(net.worlds[5]))
    Pass(net, 24)
    local others = {}
    for _, w in ipairs(all) do if w ~= first then others[#others + 1] = w.short end end
    same(Said(net), first and first.short .. ": " .. FULL:format((" with %s, %s and %s"):format(table.unpack(others))) or "",
        "one line; without: " .. off)
    Fine(net, "a group's step, without: " .. off)
end
if OLD then
    local net, odoba = C.Guild(function(net) net.add("Drozz", { total = 4000, class = "MAGE", raceID = 8 }, nil, OLD) end)
    local drozz = net.worlds[5]
    net.group({ drozz, odoba })
    Pass(net, 5)
    Said(net)
    Reach({ drozz, odoba }, "whole", 4)
    Pass(net, 30)
    same(Said(net), "Odoba: " .. FULL:format(""), "beside a version that knows nothing of it")
    Fine(net, "a step beside an earlier version")
end
-- One who is not there any more, and one who came to it some time before: on nobody's line.
do
    local net, odoba, grim, zul = C.Guild()
    net.group({ odoba, grim, zul })
    Pass(net, 5)
    Said(net)
    Reach({ zul }, "whole", 4)
    Pass(net, 60)
    same(Said(net), "Zulgar: " .. FULL:format(""), "he alone")
    Reach({ odoba }, "whole", 4)
    Pass(net, 60)
    same(Said(net), "Odoba: " .. FULL:format(""), "a minute later: a line of his own")
    Fine(net, "one after the other")
end
-- While the chat is held back it waits, over a logout too, until it can be said; and is dropped once he wants none of them.
do
    local net, odoba = C.Guild()
    odoba.game.lockdown = true
    Reach({ odoba }, "best", 4)
    Pass(net, 300)
    same(Said(net) .. " " .. #odoba.ns.char.due, " 1", "held back: not yet")
    odoba = net.again(odoba, 100)
    odoba.game.lockdown = true
    net.login(odoba)
    Pass(net, 60)
    same(Said(net) .. " " .. #odoba.ns.char.due, " 1", "nor after the next login")
    odoba.game.lockdown = false
    Pass(net, 60)
    same(Said(net) .. " " .. tostring(odoba.ns.char.due), "Odoba: Legendary challenge done: 30 killing blows in one game! nil", "then said, once")
    odoba.game.lockdown = true
    Reach({ odoba }, "best", 5)
    Pass(net, 60)
    odoba = net.again(odoba, 100)
    C.Turn(odoba, "post:legend", false)
    net.login(odoba)
    Pass(net, 120)
    same(Said(net) .. " " .. tostring(odoba.ns.char.due), " nil", "turned off meanwhile: never")
    Fine(net, "held back")
end
-- One game with a Legendary step and three others, the figures of which come in as he is in a fight, with three guild members up for
-- a battleground meanwhile: he sees each of his own, the Legendary one first. A fight that takes one away at once, or a loading
-- screen: it comes again, once; not where he had the time to see it.
do
    local net, odoba, grim, zul, mortis = C.Guild()
    Pass(net, 60)
    odoba.fight()
    C.Played(odoba, 60, 489, "won", "Velka Drozz")
    local entry = odoba.ns.char.log[#odoba.ns.char.log]
    entry.blows, entry.deaths, entry.damage, entry.group = 31, 4, 9000, 10
    entry.stats, entry.place = { { 42, 3 } }, { damage = 1, healing = 9, of = 10 }
    odoba.ns.Changed()
    Pass(net, 5)
    for i, w in ipairs({ grim, zul, mortis }) do w.queue(({ WARSONG, ARATHI, "Darkspear Islands" })[i]) end
    Pass(net, 5)
    odoba.peace()
    local seen = Watch(net, odoba, 480)
    local KEPT = "30 killing blows in one game | Legendary challenge | Step 4 of 5!"
    same(seen:sub(1, #KEPT), KEPT, "the Legendary one first: " .. seen)
    same(select(2, seen:gsub("| Challenge |", "")), 3, "and the three others: " .. seen)
    local best = odoba.ns.Challenges.Get("best")
    for _, its in ipairs({ { 0.5, KEPT }, { 5, KEPT }, { 8, "" } }) do
        odoba.ns.Alerts.Step(best, 4)
        Pass(net, its[1])
        same(Alert(odoba), KEPT, "in view")
        odoba.fight()
        Pass(net, 20)
        same(Alert(odoba), "none", "a fight takes it away")
        odoba.peace()
        same(Watch(net, odoba, 100), its[2], "after " .. its[1] .. " seconds: " .. (its[2] ~= "" and "again" or "not again"))
    end
    Fine(net, "his own steps")
end
-- A later version is out: told once, but not before he has seen it, over a login too.
do
    local net, odoba, grim, zul = C.Guild()
    Pass(net, 60)
    -- (The two tell of their own version again with each card of theirs.)
    local function Out()
        for _, w in ipairs({ grim, zul }) do odoba.ns.char.people[w.full].version = "3.9.9" end
        odoba.ns.NewVersion.Heard()
    end
    odoba.fight()
    Out()
    Pass(net, 20)
    same(Alert(odoba) .. " " .. tostring(odoba.ns.db.told), "none nil", "in a fight: not yet")
    odoba = net.again(odoba, 100)
    Pass(net, 60)
    Out()
    local seen = Watch(net, odoba, 30)
    check(seen:find("^Version 3.9.9 is out | KinetixPVPForever | ") ~= nil, "after the next login: " .. seen)
    same(odoba.ns.db.told, "3.9.9", "that is kept")
    Out()
    same(Watch(net, odoba, 100), "", "once")
    odoba.ns.db.told = nil
    Out()
    Pass(net, 1)
    odoba.fight()
    Pass(net, 5)
    odoba.peace()
    seen = Watch(net, odoba, 100)
    same(select(2, seen:gsub("Version 3.9.9 is out", "")), 1, "seen hardly at all before a fight: once more after it: " .. seen)
    Fine(net, "a later version")
end
-- With the guild 25 in a row: the win's own line says that it is one, and there is no other. Where the first of them does not
-- know that it is one for another, who has just 24 with them, each has a line that is right for him.
do
    local net, odoba, grim, zul, mortis = C.Guild()
    local all = { grim, mortis, odoba, zul }
    net.group(all)
    Pass(net, 5)
    Before(all, 24, true)
    Said(net)
    Win(net, all)
    Pass(net, 40)
    same(Said(net), "Grimtusk: Won Arathi Basin 2,000-1,450 with Mortis, Odoba and Zulgar, a Legendary 25 in a row!", "the one line")
    Fine(net, "a guild's streak")
end
-- One of them can not read the chat as it is said, being in a dungeon by then: he says nothing as it is free again, neither the
-- win nor that it is a Legendary step for him: a hidden message has told him.
for _, many in ipairs({ 4, 24 }) do
    local net, odoba, grim, zul, mortis = C.Guild()
    local all = { grim, mortis, odoba, zul }
    net.group(all)
    Pass(net, 5)
    Before(all, many, true)
    Said(net)
    zul.game.lockdown = true
    Win(net, all)
    Pass(net, 40)
    same(Said(net), "Grimtusk: Won Arathi Basin 2,000-1,450 with Mortis, Odoba and Zulgar, " .. (many == 4 and "5 in a row!"
        or "a Legendary 25 in a row!"), "the one line, " .. many + 1)
    zul.game.lockdown = false
    Pass(net, 90)
    same(Said(net), "", "nothing of his after it, " .. many + 1)
    Fine(net, "one who can not read it")
end
-- A Legendary step they come to in a raid, where the game holds all of it back: who comes out right after the first is on one
-- line with him, who stays in there has one of his own; nobody is on two.
for _, gap in ipairs({ 0, 2, 400 }) do
    local net, odoba, grim, zul, mortis = C.Guild()
    local all = { grim, mortis, odoba, zul }
    net.group(all, true)
    Pass(net, 5)
    Said(net)
    for _, w in ipairs(all) do w.dungeon(249, 500) end
    Pass(net, 60)
    Reach(all, "whole", 4)
    Pass(net, 120)
    same(Said(net), "", "nothing as they are in there")
    for _, w in ipairs({ zul, odoba, mortis, grim }) do
        w.out()
        Pass(net, gap)
    end
    Pass(net, 120)
    local said = Said(net)
    same(select(2, said:gsub("Legendary challenge done", "")), gap == 400 and 4 or 1, gap .. " s from one to the next: lines: " .. said)
    for _, w in ipairs(all) do
        same(select(2, said:gsub(w.short, "")), 1, gap .. " s from one to the next: once about " .. w.short .. ": " .. said)
    end
    Fine(net, "a step in a raid")
end
-- Where the guild's chat is shut to addons: offered with a button on his own card, once.
do
    local net, odoba = C.Guild()
    odoba.game.linked = true
    Reach({ odoba }, "best", 4)
    Pass(net, 3)
    same(Said(net), "", "refused")
    same(Alert(odoba), "30 killing blows in one game | Legendary challenge | Step 4 of 5 | [Tell the guild]!", "on his own card")
    local LINE = "Legendary challenge done: 30 killing blows in one game!"
    same(Tip(odoba, Card(odoba).chip), "Tell the guild | \"" .. LINE .. "\" | Click: put this in your chat box, Enter sends it", "what it does")
    odoba.click(Card(odoba).chip)
    same(odoba.chat[#odoba.chat], "opened: /g " .. LINE, "in the chat's field")
    same(Alert(odoba), "30 killing blows in one game | Legendary challenge | Step 4 of 5!", "and the button has gone")
    Fine(net, "a linked chat, a Legendary step")
end

------------------------------------------------------------------ where the game lets no addon write in the guild's chat

do
    local net, odoba, grim, zul, mortis = C.Guild()
    local all = { odoba, grim, zul, mortis }
    for _, w in ipairs(net.worlds) do w.game.linked = true end
    net.group({ grim, odoba, zul, mortis })
    Pass(net, 5)
    Before(all, 4, true)
    Said(net)
    Win(net, all)
    Pass(net, 6)
    same(Said(net), "", "refused")
    local LINE = "Won Arathi Basin 2,000-1,450 with Odoba, Zulgar and Mortis, 5 in a row!"
    same(Foot(grim), "Another one with your group? [One more] | Guild win [Tell the guild]", "offered on the card")
    same(Foot(odoba), "Another one with your group? [One more]", "his turn has not come yet")
    same(Tip(grim, Chip(grim, "Tell the guild")), "Tell the guild | \"" .. LINE .. "\" | Click: put this in your chat box, Enter sends it",
        "what the button does")
    local frame = grim.ns.ResultCard.Frame()
    local at = C.Places(grim, frame)
    same(table.concat(at.wrong, "; ") .. table.concat(at.cut, "; "), "", "nothing out of place in it")
    grim.click(Chip(grim, "Tell the guild"))
    same(grim.chat[#grim.chat], "opened: /g " .. LINE, "in the chat's field")
    same(Foot(grim), "Another one with your group? [One more]", "and the line has gone")
    Pass(net, 6)
    same(Foot(mortis), "Another one with your group? [One more] | Guild win [Tell the guild]", "the next one's turn has come")
    -- Grimtusk sends it with Enter: everybody hears it.
    grim.told[#grim.told + 1] = { LINE, "GUILD" }
    Pass(net, 1)
    for _, w in ipairs(all) do same(Foot(w), "Another one with your group? [One more]", "said: no longer offered, " .. w.short) end
    Pass(net, 20)
    for _, w in ipairs(all) do same(Foot(w):find("Guild win") or "none", "none", "nor later, " .. w.short) end
    Fine(net, "a linked chat")
end
-- A new rank there: its line is offered on its screen, and on the card of the next game. "Grats" goes into the field, too.
do
    local net, odoba, grim = C.Guild()
    for _, w in ipairs(net.worlds) do w.game.linked = true end
    odoba.points(14250 - 11210)
    Pass(net, 4)
    same(Read.Rise(odoba), "Rank 10 | Tell the guild | Champion | Champion's Mortarplate Gauntlets | 9,750 | 10",
        "the new rank's screen, with a button")
    same(Read.Seen(odoba).Tip("Tell the guild"), "Tell the guild / \"Reached Champion (Rank 10)!\" / Click: put this in your chat "
        .. "box, Enter sends it", "for that line")
    Read.Seen(odoba).Click("Tell the guild")
    same(odoba.chat[#odoba.chat], "opened: /g Reached Champion (Rank 10)!", "in the chat's field")
    check(Read.Rise(odoba):find("^Rank 10 | ") ~= nil and not Read.Rise(odoba):find("Tell the guild"), "the button has gone, the "
        .. "screen has not: " .. Read.Rise(odoba))
    same(Alert(grim), "Odoba | reached | Champion (Rank 10) | [Grats]", "the others' card")
    same(Tip(grim, Card(grim).chip), "Grats | \"Grats Odoba!\" | Click: say this in guild chat", "not known yet that it is shut")
    grim.click(Card(grim).chip)
    same(grim.chat[#grim.chat], "opened: /g Grats Odoba!", "refused: into the field")
    same(Tip(grim, Card(grim).chip), "Grats | \"Grats Odoba!\" | Click: put this in your chat box, Enter sends it", "and known from then on")
    Fine(net, "a rank in a linked chat")
end
do
    -- In every other guild there is no such button.
    local net, odoba = C.Guild()
    odoba.points(14250 - 11210)
    Pass(net, 4)
    check(Read.Rise(odoba):find("^Rank 10 | ") ~= nil and not Read.Rise(odoba):find("Tell the guild"), "posted by itself: no button")
    same(Said(net, true), "Odoba: Reached Champion (Rank 10)!", "one line")
    Fine(net, "a rank")
end

------------------------------------------------------------------ what his character does as it is over

-- The next one of three, at nobody, for all to see; as the window opens he does the same again, and the time after the next.
local function Does(w)
    local words = table.concat(w.emotes, " ")
    w.emotes = {}
    return words == "" and "nothing" or words
end
local function Opens(w)
    local its = w.ns.Moves.Next()
    return its and its.result .. " " .. its.move or "nothing"
end
do
    local net, odoba = C.Guild()
    local alone = { odoba }
    for _, its in ipairs({ { "CHEER", "won 68" }, { "FLEX", "won 82" }, { "ROAR", "won 74" }, { "CHEER", "won 68" } }) do
        Win(net, alone)
        same(Does(odoba), its[1], "won")
        same(Opens(odoba), its[2], "and the same in the window")
    end
    same(Opens(odoba), "won 82", "as it opens again, the next")
    Win(net, alone)
    same(Does(odoba), "ROAR", "in the game too")
    for _, its in ipairs({ { "CRY", "lost 77" }, { "KNEEL", "lost 79" }, { "NO", "lost 186" }, { "CRY", "lost 77" } }) do
        Lose(net, alone)
        same(Does(odoba), its[1], "lost")
        same(Opens(odoba), its[2], "and the same in the window: lost")
    end
    -- Two games before he opens it: what he did after the last of them.
    Win(net, alone)
    Lose(net, alone)
    same(Does(odoba) .. " / " .. Opens(odoba), "CHEER KNEEL / lost 79", "two games, then the window")
    Win(net, alone)
    same(Does(odoba) .. " / " .. Opens(odoba), "FLEX / won 82", "and one more")

    odoba.game.dead = true
    Win(net, alone)
    same(Does(odoba) .. " / " .. Opens(odoba), "nothing / won 74", "dead: not in the game")
    odoba.game.dead = nil
    C.Turn(odoba, "emote", false)
    Win(net, alone)
    same(Does(odoba) .. " / " .. Opens(odoba), "nothing / won 68", "turned off")
    C.Turn(odoba, "emote", true)
    Win(net, alone)
    same(Does(odoba) .. " / " .. Opens(odoba), "FLEX / won 82", "and on again")
    Fine(net, "his gestures")

    -- Neither won nor lost; left before the end, or right after it.
    local function Enter()
        odoba.queue(ARATHI, "confirm")
        Pass(net, 5)
        odoba.travel(529)
        odoba.queue(ARATHI, "active")
        Pass(net, 60)
    end
    local function Out()
        odoba.leaves(ARATHI)
        odoba.travel(1446)
        Pass(net, 12)
    end
    Enter()
    odoba.matchOver(255, 600)
    Pass(net, 12)
    same(Does(odoba), "nothing", "a draw")
    Out()
    Enter()
    Out()
    same(Does(odoba), "nothing", "left early")
    Enter()
    odoba.matchOver(0, 600)
    Pass(net, 0.5)
    Out()
    same(Does(odoba), "nothing", "left at once")

    -- The game holds the chat back: as soon as it does no longer, but not long after the end.
    for _, its in ipairs({ { 4, "ROAR" }, { 9, "nothing" } }) do
        Enter()
        odoba.game.lockdown = true
        odoba.matchOver(0, 600)
        Pass(net, its[1])
        same(Does(odoba), "nothing", "held back")
        odoba.game.lockdown = false
        Pass(net, 3)
        same(Does(odoba), its[2], "free after " .. its[1] .. " seconds")
        Out()
    end
    Fine(net, "no gestures")
end
-- Where the game lets no addon do that: tried once, and not again in this version of the game.
for _, how in ipairs({ "blocked", "forbidden" }) do
    local net, odoba = C.Guild()
    odoba.game.noEmote = how
    for i = 1, 3 do
        Win(net, { odoba })
        same(Does(odoba) .. " " .. #odoba.blocked, "nothing 1", how .. ", game " .. i)
    end
    odoba = net.again(odoba)
    Pass(net, 20)
    local before = #odoba.blocked
    Win(net, { odoba })
    same(Does(odoba) .. " " .. #odoba.blocked - before, "nothing 0", how .. ", the next day")
    Fine(net, how)
end

------------------------------------------------------------------ so many in a row on the card; who queued with him

do
    local net, odoba, grim, zul, mortis = C.Guild()
    local function First() return (Read.Card(odoba):match("^[^|]+"):gsub("%s+$", "")) end
    local function Straight(what)
        local at = C.Places(odoba, (odoba.ns.ResultCard.Frame()))
        same(table.concat(at.wrong, "; ") .. table.concat(at.cut, "; "), "", "nothing out of place on the card: " .. what)
    end
    for i, words in ipairs({ "", ", 2 wins in a row*", ", 3 wins in a row*" }) do
        Win(net, { odoba })
        Pass(net, 3)
        same(First(), "Victory 2,000\u{2013}1,450 / Arathi Basin" .. words, "won: " .. i)
        Straight("won: " .. i)
        Pass(net, 20)
    end
    Lose(net, { odoba })
    Pass(net, 3)
    same(First(), "Defeat 1,450\u{2013}2,000 / Arathi Basin", "lost: none")
    Pass(net, 20)
    for i, words in ipairs({ "", ", 2 wins in a row", ", 3 wins in a row*" }) do
        Win(net, { odoba }, i == 2 and WARSONG or nil)
        Pass(net, 3)
        same(First():gsub("^.* / %a+ %a+", ""), words, "anew, in gold only from his most on: " .. i)
        Pass(net, 20)
    end

    -- On the page History: nobody for a game he queued for alone; three by name, all of them under the pointer.
    local function Names()
        odoba.ns.Page("history")
        C.Come(odoba)
        local at = Read.Seen(odoba)
        same(table.concat(at.wrong, "; ") .. table.concat(at.cut, "; "), "", "nothing out of place on the page")
        -- A sign behind them that a click opens their group.
        return at.Left():match("\n(with [^\n|]*) ›%f[\n\0]") or at.Left():match("\nwith [^\n]*") or "nobody"
    end
    same(Names(), "nobody", "alone")
    net.group({ odoba, grim })
    Pass(net, 3)
    Win(net, { odoba, grim })
    Pass(net, 25)
    same(Names(), "with Grimtusk", "one")
    -- By their whole names, each in the color of his class.
    local function Whole()
        local at = Read.Seen(odoba)
        local names = at.On(at.Left():match("\n(with [^\n]*)$"))
        odoba.enterFrame(names)
        local list = {}
        for i, line in ipairs(odoba.tooltip.lines) do
            local first, tone = line.text:match("^%a+"), nil
            for _, w in ipairs(net.worlds) do if w.short == first then tone = odoba.ns.Share.Tone({ class = w.game.class }) end end
            local wrong = i > 1 and tone and (math.abs(line.color[1] - tone[1]) > 0.01 or math.abs(line.color[2] - tone[2]) > 0.01)
            list[i] = line.text .. (wrong and " in the wrong color" or "")
        end
        odoba.leaveFrame(names)
        return table.concat(list, " | ")
    end
    local OPENS = " | Click: their group, to invite them again"
    same(Whole(), "Queued | Grimtusk Madeup" .. OPENS, "by the whole name, and what a click does")
    net.group({ odoba, grim, zul, mortis })
    Pass(net, 3)
    Lose(net, { odoba, grim, zul, mortis }, WARSONG)
    Pass(net, 25)
    same(Names(), "with Grimtusk, Mortis and Zulgar", "three")
    same(Whole(), "Queued | Grimtusk Madeup | Mortis Madeup | Zulgar Madeup" .. OPENS, "all of them")
    -- A click on them: the page Groups with that group picked, and from there their games together, a click on each.
    Read.Seen(odoba).Click(Read.Seen(odoba).Left():match("\n(with [^\n]*)$"))
    C.Come(odoba)
    same(Read.Lit(odoba), "Groups", "a click on them: the page Groups")
    same(Read.Seen(odoba).Right(), "Now | Past groups | Players\nGrimtusk, Mortis, Zulgar | 0–1\nGrimtusk | 1–0\nAlone | 6–1",
        "among those from before")
    same(Read.Seen(odoba).Left(), "0–1 | together\nYour games together ›", "their group is the one picked")
    Read.Seen(odoba).Click("Your games together ›")
    C.Come(odoba)
    same(Read.Where(odoba) .. "\n" .. Read.Seen(odoba).Right(), "pvp history\nAll | Grimtusk, Mortis and Zulgar\nThursday, December 17 | "
        .. "0–1\nWarsong | 1,450–2,000", "their games")
    C.Played(odoba, 10, 529, "won", "Grimtusk Velka Skarn Drozz Ulgra Hexla Moktar Brugg Gorm")
    odoba.ns.Changed()
    local words = Names()
    check(words:find("^with %a+, %a+ and 7 more$") or words:find("^with %a+, %a+, %a+ and 6 more$"), "nine: " .. words)
    same(select(2, Whole():gsub(" Madeup", "")), 9, "all nine")
    Fine(net, "names")
end

------------------------------------------------------------------ random play

-- Five of a guild and a stranger, one of them with an older version, play in groups as they come, win and lose, with chats
-- held back and loading screens, options on and off. After each game: at most one line about it for each group, exactly one
-- where somebody of it could say it; none about one that was lost; and each run told once, by himself or with the group's.
do
    local seed
    local function Random(n)
        seed = (seed * 1103515245 + 12345) % 2147483648
        return math.floor(seed / 65536) % n + 1
    end
    local STEPS = { [5] = true, [10] = true }
    for play = 1, tonumber(arg[3]) or 12 do                                                                         -- in parts
        seed = 20261224 + 7919 * (tonumber(arg[4]) or 0) + 104729 * play
        local games, lines, steps = 0, 0, 0
        local net, odoba, grim, zul, mortis = C.Guild(function(net)
            net.add("Ashka", { total = 4000, class = "MAGE", raceID = 8 }, true, OLD)
            net.add("Drozz", { total = 4000, class = "MAGE", raceID = 8 }, false)
        end)
        local everyone = { odoba, grim, zul, mortis, net.worlds[5], net.worlds[6] }
        local runs = {}
        for _, w in ipairs(everyone) do
            local many = Random(5) - 1
            if w.ns.Wins then Before({ w }, many) end
            runs[w] = many
        end
        Said(net)
        for _ = 1, 5 do
            -- Who plays together, the first of them leading.
            local list, rest = {}, {}
            for _, w in ipairs(everyone) do table.insert(Random(3) == 1 and rest or list, 1, w) end
            if list[2] then table.insert(list, 1, table.remove(list, Random(#list))) end
            for _, w in ipairs(everyone) do net.group({ w }) end
            if list[2] then net.group(list, #list > 5) end
            for _, w in ipairs({ odoba, grim, zul, mortis }) do
                C.Turn(w, "wins", Random(3) < 3)
                C.Turn(w, "post", Random(4) > 1)
                w.game.loading = Random(4) == 1 and Random(12) or nil
            end
            Pass(net, 3)
            local won = Random(4) > 1
            if list[1] then
                if won then Win(net, list) else Lose(net, list) end
                if Random(3) == 1 then
                    for _, w in ipairs(list) do w.game.lockdown = true end
                    Pass(net, 10)
                    for _, w in ipairs(list) do w.game.lockdown = false end
                end
                Pass(net, 45)
                games = games + 1
            end
            local said, mates, could = Said(net), 0, false
            for _, w in ipairs(list) do
                if w.game.guild then
                    mates = mates + 1
                    could = could or w.ns.Switches ~= nil and w.ns.Wants("post:wins")
                end
                runs[w] = won and runs[w] + 1 or 0
            end
            local _, many = said:gsub("Won Arathi", "")
            local guild = won and mates >= 3 and mates * 2 > #list
            same(many, guild and could and 1 or 0, ("random play: a group of %d, %d of the guild, %s: %s"):format(#list, mates,
                won and "won" or "lost", said))
            lines = lines + many
            for _, w in ipairs(list) do
                if w.ns.Wins and w.game.guild then
                    local own = said:find(w.short .. ": Won " .. runs[w] .. " battlegrounds in a row!", 1, true)
                    local group = said:find(", " .. runs[w] .. " in a row!", 1, true)
                    local due = won and STEPS[runs[w]] and w.ns.Wants("post:run")
                    if own then steps = steps + 1 end
                    check(not own or due, "random play: a run of " .. runs[w] .. " that is none: " .. said)
                    check(not due or own or group, "random play: a run of " .. runs[w] .. " nobody hears of: " .. said)
                end
            end
        end
        Fine(net, "random play")
        check(lines > 0, ("random play %d: enough of it: %d games, %d guild wins, %d runs"):format(play, games, lines, steps))
    end
end

C.Done()
