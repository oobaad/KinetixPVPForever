-- KinetixPVPForever's grouping up (GroupUp.lua, GroupUpCards.lua): who plays alone is asked whether he wants to group up with who
-- does too, and where both say yes they are in one group; "One more" with the same one after a game; who else was in it; and
-- the group with room as he logs in. Several made-up games, each a player with the addon, and what goes between them
-- (network.lua). Every name in it is made up.
-- usage (from the project's folder): lua tests/join_test.lua KinetixPVPForever [stop|-] [how many random plays: 12]
--   [other ones: 1, 2, ...]
local addonDir = arg[1] or "KinetixPVPForever"
local World = dofile("tests/madeup_game.lua")
local Network = dofile("tests/network.lua")(World, addonDir)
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
local function Plain(words) return (words:gsub(" Madeup", "")) end
local function same(got, want, what)
    if type(got) == "string" then got = Plain(got) end
    check(got == want, ("%s: got [%s], wanted [%s]"):format(what, tostring(got), tostring(want)))
end

local WARSONG, ARATHI, ALTERAC = "Warsong Gulch", "Arathi Basin", "Alterac Valley"
local MAPS = { [WARSONG] = 489, [ARATHI] = 529, [ALTERAC] = 30 }
local SETTLE, CARD = 4, 32              -- a change has stood and gone round by then; a question has gone by then

------------------------------------------------------------------ what the tests do and look at

local function Card(w) return w.ns.Alerts.Parts().frame end
-- So many seconds for all, with the pictures the cards are moved by.
local function Pass(net, seconds)
    local step = seconds > 100 and 1 or 0.1
    for _ = 1, math.floor(seconds / step + 0.5) do
        for _, w in ipairs(net.worlds) do
            w.pass(step)
            for _, card in pairs({ call = Card(w), game = (w.ns.ResultCard.Frame()) }) do
                for _ = 1, step * 10 do
                    if card:IsVisible() then card.scripts.OnUpdate(card, 0.1) end
                end
            end
        end
        net.carry()
    end
end
local function Alert(w) return Plain(Read.Alert(w)) end
-- The words at the foot of the card after a game; "none" without it.
local function Foot(w)
    local words = Read.Card(w)
    if words == "" then return "none" end
    return Plain(words:match(" to Knight[^|]*| (.*)$") or words:match(" to [%u][^|]*| (.*)$") or "")
end
local function Tip(w, piece)
    w.enterFrame(piece)
    local words = {}
    for i, line in ipairs(w.tooltip.shown and w.tooltip.lines or {}) do
        words[i] = line.text .. (line.right and ": " .. line.right or "")
    end
    w.leaveFrame(piece)
    return Plain(table.concat(words, " | "))
end
local function Fits(w, what)
    for _, card in pairs({ Card(w), (w.ns.ResultCard.Frame()) }) do
        if card:IsVisible() then
            local at = Places(w, card)
            same(table.concat(at.wrong, "; ") .. table.concat(at.cut, "; "), "", "nothing out of place or cut: " .. what)
        end
    end
end
local function Press(w) w.click(Card(w).chip) end
local function Close(w) w.click(Card(w).cross) end
local function Group(w)
    local names = {}
    for i, its in ipairs(w.game.group and w.game.group.members or {}) do names[i] = its.name:match("^%S+") end
    table.sort(names)
    return table.concat(names, " ")
end
local function Fine(net, what)
    local many = 0
    for _, w in ipairs(net.worlds) do many = many + #w.blocked + #w.errors end
    same(many, 0, "nothing forbidden, nothing red: " .. what)
end
local function Sound(w) return #w.sounds end

-- The guild of four, all in the world and each other's cards told.
local FACES = { { "Odoba", "WARRIOR", 2, 11210 }, { "Grimtusk", "ROGUE", 2, 12500 }, { "Zulgar", "SHAMAN", 8, 1500 },
    { "Mortis", "MAGE", 5, 0 }, { "Skarn", "HUNTER", 2, 5000 } }
local function Guild(many, more)
    local net = Network()
    for i = 1, many or 4 do
        net.add(FACES[i][1], { total = FACES[i][4], class = FACES[i][2], raceID = FACES[i][3] })
    end
    if more then more(net) end
    for _, w in ipairs(net.worlds) do net.login(w) end
    Pass(net, 20)
    return net, net.worlds[1], net.worlds[2], net.worlds[3], net.worlds[4]
end
-- A match for those of a list from their queue to the way out, each side by side; how it ends for them. All stand on the
-- scoreboard, with those named besides ({ name, guid } each).
local function Play(net, list, field, result, more, stay)
    for _, w in ipairs(list) do w.queue(field, "confirm") end
    Pass(net, 5)
    for _, w in ipairs(list) do
        w.game.over = false
        w.travel(MAPS[field])
        w.queue(field, "active")
    end
    Pass(net, 300)
    for _, w in ipairs(list) do
        local side, lines = w.game.side or 0, {}
        for _, other in ipairs(list) do
            if other ~= w then
                lines[#lines + 1] = { side, 100, 0, name = other.full, guid = other.game.guid, class = other.game.class, race = 2,
                    sex = 2, rank = 1 }
            end
        end
        for _, its in ipairs(more or {}) do lines[#lines + 1] = { side, 100, 0, name = its[1], guid = its[2], class = "WARRIOR", race = 2 } end
        lines[#lines + 1] = { 1 - side, 500, 10 }
        w.game.score = { blows = 3, deaths = 2, kills = 20, honor = 200, damage = 9000, healing = 0, others = lines }
        w.matchOver(result == "won" and side or 1 - side, 600)
        w.scored(w.game.score)
        w.points(100, nil, "faction")
    end
    Pass(net, 5)
    for _, w in ipairs(list) do
        if not (stay and stay[w]) then
            w.leaves(field)
            w.travel(1446)
        end
    end
end

------------------------------------------------------------------ two who queue alone

do
    local net, odoba, grim, zul = Guild()
    odoba.queue(WARSONG)
    Pass(net, SETTLE)
    same(Alert(odoba), "none", "alone in the queue, and nobody else is: no question")
    same(Alert(zul), "Odoba | queued for | Warsong Gulch | [Ask to join]", "one who is up for nothing: the alert there was")
    Pass(net, 20)
    local before = Sound(odoba)
    grim.queue(ARATHI)
    Pass(net, SETTLE)
    same(Alert(grim), "Odoba | is playing alone too | Warsong Gulch | [Group up]", "who comes second is asked")
    same(Alert(odoba), "Grimtusk | is playing alone too | Arathi Basin | [Group up]", "and so is who was first")
    same(Sound(odoba) - before, 1, "with a sound")
    same(Tip(grim, Card(grim).chip), "Group up | Odoba | Click: ask them. If they say yes too, you're in one group. | You queue "
        .. "again together then: the game takes no group while one of you is queued alone.", "what a click does, and what comes then")
    Fits(grim, "the question")
    Pass(net, 15)
    same(Alert(grim), "Odoba | is playing alone too | Warsong Gulch | [Group up]", "a question stays longer than an alert")
    -- On the page the same words.
    odoba.ns.Page("groups")
    check(Plain(Read.Groups(odoba)):find("Grimtusk, Orc Rogue | Arathi Basin, Queued <1 min, 1 of 15 | [Group up]", 1, true) ~= nil, "on the page: "
        .. Plain(Read.Groups(odoba)))
    -- One says yes: the other one hears of it, louder.
    before = Sound(grim)
    Press(odoba)
    Pass(net, 2)
    same(Alert(odoba), "Grimtusk | is playing alone too | Arathi Basin | (Asked)", "he has said yes")
    same(Alert(grim), "Odoba | wants to group up | Warsong Gulch | [Group up]", "the other one hears of it")
    same(grim.sounds[#grim.sounds] .. " " .. Sound(grim) - before, "8960 1", "with the game's sound for a question")
    Fits(grim, "one who wants it")
    Pass(net, 20)
    same(Alert(grim), "Odoba | wants to group up | Warsong Gulch | [Group up]", "with as long again to answer")
    same(Group(odoba) .. Group(grim), "", "no group before both have")
    -- Both have: one group, by itself, led by who came into the queue last.
    Press(grim)
    Pass(net, 2)
    same(Group(odoba) .. " / " .. Group(grim), "Grimtusk / Odoba", "both: one group")
    same(table.concat(grim.invited, ",") .. " / " .. table.concat(odoba.invited, ","), "Odoba / ", "who queued last invites, once")
    same(table.concat(odoba.accepted, ",") .. " / " .. #odoba.declined .. " " .. tostring(odoba.question()), "Grimtusk / 0 nil",
        "the other one's addon takes it, and nothing is left of the game's question")
    same(Alert(grim), "Odoba | is in your group now | Leave your queue, then queue together", "what comes next, for who leads")
    same(Alert(odoba), "Grimtusk | is in your group now | Grimtusk queues the group", "and for the other one")
    Fits(grim, "together")
    Fits(odoba, "together, not leading")
    grim.leaves()
    Pass(net, 1)
    same(Alert(grim), "Odoba | is in your group now | Queue as a group at a battlemaster", "out of his queue: the next step")
    Pass(net, 20)
    grim.battlemaster()
    Pass(net, 1)
    same(Alert(grim), "Odoba | is in your group now | Queue now as a group", "at the battlemaster")
    grim.queue(WARSONG, nil, nil, true)
    odoba.queue(WARSONG, nil, nil, true)
    grim.silent()
    Pass(net, SETTLE)
    same(Alert(grim) .. " " .. Alert(odoba), "none none", "queued together: done")
    same(odoba.ns.char.yes, nil, "nothing left of it")
    Fine(net, "two who queue alone")
end

-- Who stands at a battlemaster is asked before he takes his place, and leads; who waits already is out of his own queue.
for _, late in ipairs({ false, true }) do
    local net, odoba, grim = Guild(2)
    odoba.game.popupLate, grim.game.popupLate = late, late
    grim.queue(WARSONG)
    Pass(net, CARD)
    odoba.talk({ { gossipOptionID = 7, name = "Where is the bank?", icon = 132053, status = 0, flags = 0, orderIndex = 0 } })
    Pass(net, 1)
    same(Alert(odoba), "none", "a guard is no battlemaster")
    odoba.silent()
    odoba.battlemaster(late)
    Pass(net, 1)
    same(Alert(odoba), "Grimtusk | is playing alone too | Warsong Gulch | [Group up]", "at the battlemaster, in no queue yet")
    same(Alert(grim), "none", "he is asked nothing before the other one has done something")
    Press(odoba)
    Pass(net, 2)
    same(Alert(grim), "Odoba | wants to group up | At a battlemaster | [Group up]", "who wants it, and where he is")
    Press(grim)
    Pass(net, 2)
    same(table.concat(odoba.invited, ",") .. " / " .. table.concat(grim.invited, ","), "Grimtusk / ", "who stands there leads")
    same(grim.ns.Queue.Mine().queues[1], nil, "the other one has left his queue with it")
    same(Alert(odoba), "Grimtusk | is in your group now | Queue now as a group", "and can queue at once")
    Fine(net, "at the battlemaster")
end

------------------------------------------------------------------ no

-- Closed, he is not asked about that one again until his next login; the other one may still ask, and is not answered.
do
    local net, odoba, grim, zul = Guild(3)
    odoba.queue(WARSONG)
    Pass(net, SETTLE)
    grim.queue(WARSONG)
    Pass(net, SETTLE)
    Close(odoba)
    Pass(net, 1)
    same(Alert(odoba), "none", "closed")
    odoba.leaves()
    Pass(net, 20)
    odoba.queue(ARATHI)
    Pass(net, SETTLE)
    same(Alert(odoba), "none", "not asked about him again with the next queue")
    Press(grim)
    Pass(net, SETTLE)
    same(Alert(odoba), "none", "nor as he says yes")
    same(odoba.ns.Queue.Pressed("Grimtusk Madeup"), nil, "nothing said yes to")
    odoba.ns.Page("groups")
    check(Plain(Read.Groups(odoba)):find("Grimtusk, Orc Rogue | Warsong Gulch, Queued <1 min, 1 of 10 | [Group up]", 1, true) ~= nil,
        "on the page he still can: " .. Plain(Read.Groups(odoba)))
    -- Another one is asked about.
    Pass(net, 60)
    zul.queue(WARSONG)
    Pass(net, SETTLE)
    same(Alert(odoba), "Zulgar | is playing alone too | Warsong Gulch | [Group up]", "about another one he is")
    -- A reload changes nothing of it; the next login does.
    local next = net.again(odoba, 5)
    net.login(next, true)
    Pass(net, 20)
    next.leaves()
    Pass(net, SETTLE)
    next.queue(ARATHI)
    Pass(net, SETTLE)
    same(Alert(next), "Zulgar | is playing alone too | Warsong Gulch | [Group up]", "after a reload: about the one he has not closed")
    Pass(net, CARD)
    next.leaves()
    local third = net.again(next, 600)
    net.login(third)
    Pass(net, 20)
    third.queue(ARATHI)
    Pass(net, SETTLE)
    same(Alert(third), "Grimtusk, Zulgar | are playing alone too | Warsong Gulch | [Group up]", "after a login: about both")
    Fine(net, "no")
end

-- Not answered, the card goes, and comes again once he has played; not before.
do
    local net, odoba, grim = Guild(2)
    grim.queue(WARSONG)
    Pass(net, SETTLE)
    odoba.queue(WARSONG)
    Pass(net, SETTLE + CARD)
    same(Alert(odoba), "none", "gone by itself")
    odoba.leaves()
    Pass(net, 20)
    odoba.queue(WARSONG)
    Pass(net, SETTLE)
    same(Alert(odoba), "none", "not asked twice as long as he is at it")
    Play(net, { odoba }, WARSONG, "lost")
    Pass(net, 25)
    same(Alert(odoba), "Grimtusk | is playing alone too | Warsong Gulch | [Group up]", "out of a battleground: asked again")
    Fine(net, "not answered")
end

------------------------------------------------------------------ one who plays right now

do
    local net, odoba, grim = Guild(2)
    grim.queue(WARSONG)
    Pass(net, SETTLE)
    grim.queue(WARSONG, "active")
    Pass(net, 60)
    odoba.queue(ARATHI)
    Pass(net, SETTLE)
    same(Alert(odoba), "Grimtusk | is playing alone too | Warsong Gulch | [Group up]", "who is in a battleground counts too")
    check(Tip(odoba, Card(odoba).chip):find("In a battleground nobody can be asked: they see it once they're out.", 1, true) ~= nil,
        "and what that means: " .. Tip(odoba, Card(odoba).chip))
    Press(odoba)
    Pass(net, 5)
    same(Alert(odoba) .. " / " .. Alert(grim), "Grimtusk | is playing alone too | Warsong Gulch | (Asked) / none", "nothing in there")
    Pass(net, 120)
    grim.leaves()
    Pass(net, 10)
    same(Alert(grim), "Odoba | wants to group up | Arathi Basin | [Group up]", "as he comes out he is asked")
    Press(grim)
    Pass(net, 12)
    same(Group(odoba) .. " / " .. Group(grim), "Grimtusk / Odoba", "and they are together")
    Fine(net, "one who plays right now")
end

-- What was said yes to long ago makes no group by itself any more: he is asked himself.
do
    local net, odoba, grim = Guild(2)
    grim.queue(WARSONG)
    Pass(net, SETTLE)
    grim.queue(WARSONG, "active")
    Pass(net, 60)
    odoba.queue(ARATHI)
    Pass(net, SETTLE)
    Press(odoba)
    Pass(net, 600)
    same(odoba.ns.Queue.Pressed("Grimtusk Madeup"), nil, "the button is there again after five minutes")
    grim.leaves()
    Pass(net, 10)
    same(Alert(grim), "Odoba | wants to group up | Arathi Basin | [Group up]", "he is asked all the same")
    Press(grim)
    Pass(net, 12)
    same(Group(odoba), "", "but no group by itself")
    same(Alert(odoba), "Grimtusk | wants to group up | For the next battleground | [Group up]", "the first one is asked anew")
    Press(odoba)
    Pass(net, 12)
    same(Group(odoba), "Grimtusk", "then they are together")
    Fine(net, "long ago")
end

------------------------------------------------------------------ several

do
    local net, odoba, grim, zul, mortis = Guild(4)
    for _, w in ipairs({ odoba, grim, zul, mortis }) do
        w.queue(WARSONG)
        Pass(net, SETTLE)
    end
    Pass(net, 5)
    same(Alert(mortis), "Odoba, Grimtusk +1 | are playing alone too | Warsong Gulch | [Group up]", "three others: one question")
    same(Tip(mortis, Card(mortis).chip):match("^(.-) | You queue"), "Group up | Odoba, Grimtusk, Zulgar | Click: ask all of them. "
        .. "Whoever says yes too is in your group.", "all of them under the pointer")
    same(Alert(odoba), "Grimtusk, Zulgar +1 | are playing alone too | Warsong Gulch | [Group up]", "who comes later is on the card in view")
    Fits(mortis, "several")
    Press(mortis)
    Pass(net, 2)
    same(Alert(odoba), "Mortis, Grimtusk +1 | are playing alone too, 1 said yes | Warsong Gulch | [Group up]", "one of them wants it")
    Fits(odoba, "one of several wants it")
    Press(odoba)
    Pass(net, 12)
    same(Group(odoba) .. " / " .. Group(mortis), "Mortis / Odoba", "the first two are together")
    same(Alert(grim), "Odoba, Mortis +1 | are playing alone too, 2 said yes | Warsong Gulch | [Group up]", "the third is still asked")
    Press(grim)
    Pass(net, 12)
    same(Group(grim), "Mortis Odoba", "and comes to them")
    Press(zul)
    Pass(net, 12)
    same(Group(zul), "Grimtusk Mortis Odoba", "so does the fourth: one group")
    local invited = 0
    for _, w in ipairs(net.worlds) do invited = invited + #w.invited end
    same(invited, 3, "each invited once")
    Fine(net, "several")
end

-- One says yes to one of a group that another one leads: who is in it suggests him, and the game asks him, as he has said
-- nothing of who leads it.
do
    local net, odoba, grim, zul = Guild(3)
    zul.queue(WARSONG)
    Pass(net, SETTLE)
    odoba.queue(WARSONG)
    Pass(net, SETTLE)
    Press(zul)
    Pass(net, 1)
    grim.battlemaster()
    Pass(net, 1)
    grim.click(Card(grim).chip)
    Pass(net, 3)
    same(Alert(odoba), "Grimtusk, Zulgar | want to group up | Warsong Gulch | [Group up]", "both want him")
    Press(odoba)
    Pass(net, 3)
    same(Group(odoba), "Grimtusk", "who stands at the battlemaster has him first")
    same(Group(zul), "", "the other one is still alone")
    Pass(net, 8)
    same(table.concat(net.hints[1] or {}, " for "), "Odoba for Zulgar", "he is suggested to who leads the group")
    same((zul.question() or {}).from, "Grimtusk", "whose invitation he gets")
    zul.answers(true)
    Pass(net, 5)
    same(Group(zul), "Grimtusk Odoba", "and he is one of them")
    same(#net.hints, 1, "suggested once")
    Fine(net, "one of a group")
end

-- Three who say yes at the same moment.
do
    local net, odoba, grim, zul = Guild(3)
    for _, w in ipairs({ odoba, grim, zul }) do w.queue(WARSONG) end
    Pass(net, SETTLE)
    for _, w in ipairs({ odoba, grim, zul }) do Press(w) end
    Pass(net, 20)
    same(Group(odoba), "Grimtusk Zulgar", "all at once: one group")
    same(Group(grim) .. " / " .. Group(zul), "Odoba Zulgar / Grimtusk Odoba", "for each of them")
    for _, w in ipairs({ odoba, grim, zul }) do same(w.question(), nil, "no question left for " .. w.short) end
    Fine(net, "at the same moment")
end

------------------------------------------------------------------ who is not asked, or can not be

-- Older versions, no sharing, alerts turned off, levels too far apart, the other side's.
do
    local function Asked(change, what, want)
        local net, odoba, grim = Guild(2, function(net) change(net.worlds[1], net.worlds[2]) end)
        grim.queue(WARSONG)
        Pass(net, SETTLE)
        odoba.queue(WARSONG)
        Pass(net, SETTLE)
        same(Alert(odoba), want or "none", what)
        Fine(net, what)
        return net, odoba, grim
    end
    Asked(function(_, grim) grim.ns.VERSION = "1.0.0" end, "who has an older version", "Grimtusk | queued for | Warsong Gulch | [Invite]")
    Asked(function(_, grim) Turn(grim, "share", false) end, "who shares nothing")
    Asked(function(odoba) Turn(odoba, "share", false) end, "he shares nothing himself", "Grimtusk | queued for | Warsong Gulch | [Invite]")
    Asked(function(odoba) odoba.ns.db.quiet["bg:489"] = true end, "no alerts for that battleground")
    Asked(function(_, grim) grim.game.level = 45 end, "of another level range")
end

-- In a fight, in a battleground, behind a loading screen: the question waits.
do
    local net, odoba, grim = Guild(2)
    grim.queue(WARSONG)
    Pass(net, SETTLE)
    odoba.fight()
    odoba.queue(WARSONG)
    Pass(net, 10)
    same(Alert(odoba), "none", "in a fight: later")
    odoba.peace()
    Pass(net, SETTLE)
    same(Alert(odoba), "Grimtusk | is playing alone too | Warsong Gulch | [Group up]", "after it")
    Pass(net, 5)
    odoba.fight()
    Pass(net, 1)
    same(Alert(odoba), "none", "a fight again: gone")
    odoba.peace()
    Pass(net, SETTLE)
    same(Alert(odoba), "Grimtusk | is playing alone too | Warsong Gulch | [Group up]", "and back after it")
    grim.leaves()
    Pass(net, SETTLE)
    same(Alert(odoba), "none", "he has left the queue: gone")
    Fine(net, "not now")
end

-- One fight after the other: it comes again after each, but not without end; about somebody new it does, with its own time.
do
    local net, odoba, grim, zul = Guild(3)
    grim.queue(WARSONG)
    Pass(net, SETTLE)
    odoba.queue(WARSONG)
    Pass(net, 5)
    local function Fights(many)
        local seen = 0
        for _ = 1, many do
            if Alert(odoba) ~= "none" then seen = seen + 1 end
            odoba.fight()
            Pass(net, 1)
            odoba.peace()
            Pass(net, 5)
        end
        return seen
    end
    local seen = Fights(12)
    check(seen >= 3 and seen <= 6, "seen for a while in all, then no more: " .. seen .. " times")
    same(Alert(odoba), "none", "gone")
    zul.queue(ARATHI)
    Pass(net, 5)
    same(Alert(odoba), "Zulgar | is playing alone too | Arathi Basin | [Group up]", "somebody new: asked again")
    seen = Fights(12)
    check(seen >= 3 and seen <= 6, "and again for as long: " .. seen .. " times")
    Fine(net, "fight after fight")
end

-- The game tells of one in a queue who has said nothing in this session yet: he is asked about once he has told it himself.
do
    local net, odoba, grim = Guild(2)
    odoba.queue(ARATHI)
    Pass(net, SETTLE)
    odoba.ns.Queue.Gone("Grimtusk Madeup")
    odoba.game.social = { { guid = "Party-1", queue = WARSONG, members = { grim.game.guid } } }
    odoba.fire("SOCIAL_QUEUE_UPDATE", "Party-1", 1)
    Pass(net, 1)
    same(Alert(odoba), "none", "by the game alone: not yet")
    grim.queue(WARSONG)
    Pass(net, SETTLE)
    same(Alert(odoba), "Grimtusk | is playing alone too | Warsong Gulch | [Group up]", "and he is asked about, not lost")
    Fine(net, "the game first")
end

-- Within a group: who said yes to one, and does not lead, suggests him once, whatever changes in the group after that; who is
-- in another group by then is not invited; and a full party is made a raid by nobody but the player.
do
    local net, odoba, grim, zul = Guild(3)
    net.group({ zul, odoba })
    grim.queue(WARSONG)
    Pass(net, SETTLE)
    odoba.ns.char.yes = { ["Grimtusk Madeup"] = odoba.ns.Game.Time() }
    grim.ns.GroupUp.Say({ "Odoba Madeup" })
    Pass(net, 12)
    same(#net.hints .. " " .. (net.hints[1] or { "-" })[1], "1 Odoba", "suggested to who leads")
    for _ = 1, 25 do
        odoba.fire("GROUP_ROSTER_UPDATE")
        Pass(net, 5)
    end
    same(#net.hints, 1, "once for each yes, though the leader does nothing")
    Fine(net, "suggested once")
end
do
    local net, odoba, grim, zul, mortis = Guild(4)
    net.group({ odoba, zul })
    grim.queue(WARSONG)
    Pass(net, SETTLE)
    odoba.ns.char.yes = { ["Grimtusk Madeup"] = odoba.ns.Game.Time() }
    grim.ns.GroupUp.Say({ "Odoba Madeup" })
    net.group({ grim, mortis })
    Pass(net, 5)
    local before = #odoba.invited
    for _ = 1, 20 do
        odoba.fire("GROUP_ROSTER_UPDATE")
        Pass(net, 5)
    end
    check(before <= 1 and #odoba.invited == before, "in another group by then: invited no more (" .. #odoba.invited .. ")")
    Fine(net, "in another group")
end
do
    local net, odoba, grim = Guild(5)
    local list = { odoba }
    for i = 3, 5 do list[#list + 1] = net.worlds[i] end
    net.add("Kazgar", { total = 100, class = "HUNTER", raceID = 2 })
    net.login(net.worlds[6])
    list[5] = net.worlds[6]
    net.group(list)
    grim.queue(WARSONG)
    Pass(net, SETTLE)
    odoba.ns.char.yes = { ["Grimtusk Madeup"] = odoba.ns.Game.Time() }
    grim.ns.GroupUp.Say({ "Odoba Madeup" })
    Pass(net, 20)
    same(#odoba.invited, 0, "a full party: not invited by itself")
    same(Alert(odoba):match("^Grimtusk | [^|]+"), "Grimtusk | asks to join your group ", "he is asked")
    Pass(net, CARD)
    for _ = 1, 20 do
        odoba.fire("GROUP_ROSTER_UPDATE")
        Pass(net, 5)
    end
    same(#odoba.invited .. " " .. Alert(odoba), "0 none", "once")
    Fine(net, "a full party")
end

-- He closed the card on one, and leads a group later: that one does not come back as one who wants to join.
do
    local net, odoba, grim, zul = Guild(3)
    grim.queue(WARSONG)
    Pass(net, SETTLE)
    odoba.queue(WARSONG)
    Pass(net, SETTLE)
    Close(odoba)
    Pass(net, 1)
    net.group({ odoba, zul })
    Pass(net, SETTLE)
    grim.ns.GroupUp.Say({ "Odoba Madeup" })
    Pass(net, SETTLE)
    same(Alert(odoba), "none", "closed: no more of him")
    -- A click on "Ask to join" is another matter, once his yes is an old one.
    Pass(net, 310)
    grim.ns.Queue.Act({ leader = "Odoba Madeup", names = { "Odoba Madeup", "Zulgar Madeup" }, many = 2, state = "look",
        fields = { { key = "bg:489", at = grim.ns.Game.Time() } } })
    Pass(net, SETTLE)
    check(Alert(odoba):find("^Grimtusk"), "he asks to join: " .. Alert(odoba))
    Fine(net, "closed, then in a group")
end

-- He turns sharing off after a yes: nobody is told of it any more.
do
    local net, odoba, grim = Guild(2)
    grim.queue(WARSONG)
    Pass(net, SETTLE)
    grim.queue(WARSONG, "active")
    Pass(net, 60)
    odoba.queue(ARATHI)
    Pass(net, SETTLE)
    Press(odoba)
    Pass(net, 2)
    Turn(odoba, "share", false)
    Pass(net, 2)
    local sent = #odoba.sent
    grim.leaves()
    odoba.battlemaster()
    Pass(net, 20)
    for i = sent + 1, #odoba.sent do
        check(not tostring(odoba.sent[i].text):find("^G"), "nothing of it is sent: " .. tostring(odoba.sent[i].text))
    end
    same(odoba.ns.char.yes, nil, "nor kept")
    check(not Alert(grim):find("wants to group up", 1, true), "and the other one is not asked: " .. Alert(grim))
    Fine(net, "sharing turned off")
end

-- Called into the match while they are about to group up: nothing takes them out of it.
do
    local net, odoba, grim = Guild(2)
    grim.queue(WARSONG)
    Pass(net, SETTLE)
    odoba.queue(WARSONG)
    Pass(net, SETTLE)
    Press(odoba)
    Pass(net, 2)
    odoba.queue(WARSONG, "confirm")
    Pass(net, 1)
    Press(grim)
    Pass(net, 15)
    same(Group(odoba) .. tostring(odoba.accepted[1]), "nil", "asked to enter: his addon takes no invitation")
    Fine(net, "called in")
end

------------------------------------------------------------------ the game takes no invitation from an addon

for _, how in ipairs({ "blocked", "forbidden" }) do
    local net, odoba, grim = Guild(2)
    odoba.game.noAccept = how
    odoba.queue(WARSONG)
    Pass(net, SETTLE)
    grim.queue(WARSONG)
    Pass(net, SETTLE)
    Press(odoba)
    Press(grim)
    Pass(net, 3)
    check(odoba.question() ~= nil and #odoba.declined == 0, how .. ": the game's own question stands")
    odoba.answers(true)
    Pass(net, 2)
    same(Group(odoba), "Grimtusk", how .. ": he answers it himself")
    same(odoba.ns.Shut("accept"), true, how .. ": and it is not tried again")
    same(#odoba.blocked, 1, how .. ": the game said no once")
    -- Not with the next one either.
    net.group({ odoba })
    net.group({ grim })
    Pass(net, 5)
    local next = net.again(odoba, 100)
    net.login(next)
    Pass(net, 20)
    next.queue(WARSONG)
    Pass(net, SETTLE)
    grim.leaves()
    grim.queue(ARATHI)
    Pass(net, SETTLE)
    Press(next)
    Pass(net, 2)
    Press(grim)
    Pass(net, 3)
    same(#next.blocked, 0, how .. ": not in the next session either")
    check(next.question() ~= nil, how .. ": the question is his to answer")
end

------------------------------------------------------------------ after a game

-- Who else was in it is on the card after it: one with the addon, and one without.
do
    local net, odoba, grim, zul = Guild(3)
    local fields = { odoba, grim }
    for _, w in ipairs(fields) do w.queue(WARSONG) end
    Pass(net, SETTLE)
    Pass(net, CARD)
    Play(net, fields, WARSONG, "won")
    Pass(net, 6)
    same(Foot(odoba), "Grimtusk was in it too [Group up]", "who was in it too, with a button")
    Fits(odoba, "the card after a game with a line")
    same(Alert(odoba), "none", "one card at a time")
    local _, _, lines = odoba.ns.ResultCard.Frame()
    same(Tip(odoba, lines[1].chip), "Group up | Grimtusk | Click: ask them to group up with you", "what the button does")
    odoba.click(lines[1].chip)
    Pass(net, 2)
    same(Foot(odoba), "Grimtusk was in it too (Asked)", "asked")
    same(Foot(grim), "Odoba wants to group up [Group up]", "the other one's card tells it")
    _, _, lines = grim.ns.ResultCard.Frame()
    grim.click(lines[1].chip)
    Pass(net, 3)
    same(Group(odoba) .. " / " .. Group(grim), "Grimtusk / Odoba", "together")
    same(Foot(odoba), "Another one with your group? [One more]", "and what the card says then")
    Pass(net, CARD)
    -- With his group, one of whom has the addon; Zulgar, who was in it too, can be invited.
    grim.leaves()
    odoba.leaves()
    for _, w in ipairs(fields) do w.queue(WARSONG, nil, nil, true) end
    zul.queue(WARSONG)
    Pass(net, SETTLE + CARD)
    Play(net, { odoba, grim, zul }, WARSONG, "won")
    Pass(net, 6)
    same(Foot(grim), "Another one with your group? [One more] | Zulgar was in it too [Invite]", "one more, and who else was in it")
    same(Foot(odoba), "Another one with your group? [One more] | Zulgar was in it too [Suggest]", "the same for who does not lead it")
    same(Foot(zul), "Grimtusk and Odoba were in it too [Group up]", "and who was alone in it is told of both")
    Fits(odoba, "the card after a game with two lines")
    Fits(zul, "the card after a game with two names")
    _, _, lines = odoba.ns.ResultCard.Frame()
    same(Tip(odoba, lines[1].chip), "One more | Click: tell your group you're in for one more", "what one more is")
    grim.click((select(3, grim.ns.ResultCard.Frame()))[1].chip)
    Pass(net, 2)
    same(Foot(odoba):match("^(.-) | "), "Grimtusk is in for one more [One more]", "he is in: told on the card")
    same(Foot(grim):match("^(.-) | "), "1 of 2 are in for one more", "how many, for himself")
    odoba.click(lines[1].chip)
    Pass(net, 2)
    same(Foot(odoba):match("^(.-) | ") .. " / " .. Foot(grim):match("^(.-) | "), "Everyone's in for one more / Everyone's in for one more",
        "both")
    -- The third asks to join them: who leads the group is asked by the game, or by the card.
    zul.click((select(3, zul.ns.ResultCard.Frame()))[1].chip)
    Pass(net, 1)
    same(Foot(zul) .. " / " .. table.concat(zul.requested, ","), "Grimtusk and Odoba were in it too (Asked) / Grimtusk", "he asks")
    grim.click((select(3, grim.ns.ResultCard.Frame()))[2].chip)
    Pass(net, 1)
    same(table.concat(grim.invited, ","):match("[^,]+$"), "Zulgar", "the third is invited by the game")
    same(Foot(grim):match(" | (.*)$"), "Zulgar was in it too (Invited)", "and the button says so")
    same(zul.question() ~= nil, true, "whom the game asks")
    zul.answers(true)
    Pass(net, 2)
    same(Group(odoba), "Grimtusk Zulgar", "three of them")
    same(Foot(odoba), "2 of 3 are in for one more", "and the line counts him")
    Pass(net, 7)
    same(Foot(odoba), "none", "nothing to click any more: it goes a few seconds later")
    Fine(net, "after a game")
end

-- Of those who do not run the addon the game's own invitation asks; who is in no guild, community or friend is not named.
do
    local net, odoba = Guild(1, function(net)
        table.insert(net.worlds[1].game.members, { name = "Kazgar Madeup", online = true, class = "WARRIOR", level = 60, guid = "Player-1-Kazgar" })
        table.insert(net.worlds[1].game.members, { name = "Gorm Madeup", online = false, class = "WARRIOR", level = 60, guid = "Player-1-Gorm" })
    end)
    odoba.queue(ARATHI)
    Pass(net, SETTLE)
    Play(net, { odoba }, ARATHI, "lost", { { "Kazgar Madeup", "Player-1-Kazgar" }, { "Gorm Madeup", "Player-1-Gorm" },
        { "Hexla Elsewhere", "Player-8-Hexla" } })
    Pass(net, 6)
    same(Foot(odoba), "Kazgar was in it too [Group up]", "a guildmate without the addon who is still there; no stranger")
    local _, _, lines = odoba.ns.ResultCard.Frame()
    odoba.click(lines[1].chip)
    Pass(net, 1)
    same(table.concat(odoba.invited, ","), "Kazgar", "the game asks him")
    same(Foot(odoba), "Kazgar was in it too (Asked)", "and the button says so")
    Fine(net, "without the addon")
end

-- One more where the card after a game is turned off, or gone: a card of its own; over once they queue again.
do
    local net, odoba, grim, zul = Guild(3)
    net.group({ odoba, grim, zul })
    Turn(odoba, "card", false)
    Turn(odoba, "own:step", false)
    for _, w in ipairs({ odoba, grim, zul }) do w.queue(WARSONG, nil, nil, true) end
    Pass(net, SETTLE + CARD)
    Play(net, { odoba, grim, zul }, WARSONG, "won")
    Pass(net, 6)
    same(Alert(odoba), "none", "nobody has said so")
    grim.click((select(3, grim.ns.ResultCard.Frame()))[1].chip)
    Pass(net, 2)
    same(Alert(odoba), "Grimtusk | is in for one more | 1 of 3 so far | [One more]", "a card of its own")
    same(Tip(odoba, Card(odoba).chip), "One more | Grimtusk | Click: tell your group you're in for one more", "what the button does")
    Fits(odoba, "one more")
    zul.click((select(3, zul.ns.ResultCard.Frame()))[1].chip)
    Pass(net, 2)
    same(Alert(odoba), "Grimtusk, Zulgar | are in for one more | 2 of 3 so far | [One more]", "the next one on the same card")
    Press(odoba)
    Pass(net, 1)
    same(Alert(odoba), "Grimtusk, Zulgar | are in for one more | That's everyone", "all of them")
    Fits(odoba, "everyone")
    for _, w in ipairs({ odoba, grim, zul }) do w.queue(WARSONG, nil, nil, true) end
    Pass(net, SETTLE)
    same(Alert(odoba), "none", "queued again: over")
    same(next(odoba.ns.GroupUp.Parts().ins), nil, "and nobody is in for anything any more")
    Fine(net, "one more")
end

-- The group is still in the queue for another battleground as it comes out of one: who is in for one more stays so. Queued
-- again for something new it is over.
do
    local net, odoba, grim, zul = Guild(3)
    local all = { odoba, grim, zul }
    net.group(all)
    for _, w in ipairs(all) do
        Turn(w, "card", false)
        Turn(w, "own:step", false)
        w.queue(WARSONG, nil, nil, true)
        w.queue(ARATHI, nil, nil, true)
    end
    Pass(net, SETTLE + CARD)
    Play(net, all, WARSONG, "won")
    Pass(net, 6)
    grim.ns.GroupUp.More()
    Pass(net, 2)
    same(Alert(odoba), "Grimtusk | is in for one more | 1 of 3 so far | [One more]", "still queued for Arathi: he says it")
    for _ = 1, 3 do
        odoba.fire("UPDATE_BATTLEFIELD_STATUS", 1)
        Pass(net, 2)
    end
    same(table.concat((odoba.ns.GroupUp.In()), ","), "Grimtusk", "and it holds")
    for _, w in ipairs(all) do w.queue(ALTERAC, nil, nil, true) end
    Pass(net, SETTLE)
    same(#(odoba.ns.GroupUp.In()), 0, "queued for another one: over")
    Fine(net, "still in a queue")
end

------------------------------------------------------------------ as he logs in

-- One card of a group with room for him, who looks for more before who is queued; none where there is none.
do
    local net, odoba, grim, zul, mortis = Guild(4)
    net.group({ grim, zul })
    net.logout(odoba)
    for _, w in ipairs({ grim, zul }) do w.queue(WARSONG, nil, nil, true) end
    Pass(net, 400)
    local next = net.again(odoba, 600)
    net.login(next)
    Pass(net, 25)
    same(Alert(next), "Grimtusk +1 | queued for | Warsong Gulch | [Ask to join]", "a group with room, though it queued long ago")
    Pass(net, 60)
    same(Alert(next), "none", "once")
    for _, w in ipairs({ grim, zul }) do w.leaves() end
    Pass(net, SETTLE)
    grim.ns.Queue.Look("bg:529")
    mortis.queue(WARSONG)
    Pass(net, 400)
    local third = net.again(next, 600)
    net.login(third)
    Pass(net, 25)
    same(Alert(third), "Grimtusk +1 | are up for | Arathi Basin | [Ask to join]", "one that looks for more; not who plays alone")
    -- After a reload there is none.
    Pass(net, 60)
    local fourth = net.again(third, 5)
    net.login(fourth, true)
    Pass(net, 25)
    same(Alert(fourth), "none", "a reload is no login")
    Fine(net, "as he logs in")
end

------------------------------------------------------------------ random play

-- Four of a guild queue alone, stand at battlemasters, play, come out, press the card or close it, get together and part, log
-- out and in, in any order. After each: who has said yes to each other a moment ago is together; nobody is in a group with
-- one he has not said yes to; no card in a battleground, none about one he has closed it on; nothing red.
do
    local seed = 20261223 + 7919 * (tonumber(arg[4]) or 0)
    local function Random(n)
        seed = (seed * 1103515245 + 12345) % 2147483648
        return math.floor(seed / 65536) % n + 1
    end
    local FIELDS = { WARSONG, ARATHI }
    local met = 0
    local function Play4(rounds)
        local net = Guild(4)
        local all, done, parted = {}, {}, 0
        for i = 1, 4 do all[i] = { yes = {}, no = {} } end
        local function Name(i) return net.worlds[i].full end
        local function Index(name)
            for i, w in ipairs(net.worlds) do if w.full == name then return i end end
        end
        local function Inside(w)
            for i = 1, 3 do if w.game.queues[i] and w.game.queues[i].status == "active" then return true end end
        end
        local function Called(w)
            for i = 1, 3 do if w.game.queues[i] and w.game.queues[i].status == "confirm" then return true end end
        end
        local function Queued(w) return w.game.queues[1] or w.game.queues[2] or w.game.queues[3] end
        local function With(i, j)
            for _, its in ipairs(net.worlds[i].game.group and net.worlds[i].game.group.members or {}) do
                if its.name == Name(j) then return true end
            end
            return false
        end
        local function Bad(what) same(what, "", "random play: " .. table.concat(done, "; ")) end
        for _ = 1, rounds do
            local i, act, wait = Random(4), Random(16), 3
            local w, its, what = net.worlds[i], all[i], nil
            local card = w.online and Card(w)
            local shown = card and card.shown and w.ns.Alerts.Parts().shown
            -- Those on it now: who has left it is not asked, and not closed.
            if shown and shown.kind == "pair" then
                local names = {}
                for n, one in ipairs(w.ns.GroupUp.List(shown.names)) do names[n] = one.name end
                shown = { kind = "pair", names = names }
            end
            if not w.online then
                if act <= 4 then
                    net.login(w)
                    its.yes, its.no, wait, what = {}, {}, 12, "logs in"
                end
            elseif act <= 3 and not Queued(w) and not w.game.group then
                w.queue(FIELDS[Random(2)])
                what = "queues"
            elseif act == 4 and Queued(w) and not Inside(w) then
                w.leaves()
                what = "leaves the queue"
            elseif act == 5 and Queued(w) and not Inside(w) then
                w.queue((w.game.queues[1] or w.game.queues[2] or w.game.queues[3]).name, "active")
                what = "goes in"
            elseif act == 6 and Inside(w) then
                w.leaves()
                wait, what = 8, "comes out"
            elseif act == 7 and not Inside(w) then
                w.battlemaster(Random(2) == 1)
                what = "is at the battlemaster"
            elseif (act == 8 or act == 9 or act == 10 or act == 11) and shown and shown.kind == "pair" then
                for _, name in ipairs(shown.names) do
                    if not w.ns.GroupUp.Said(name) then its.yes[Index(name)] = w.server end
                end
                Press(w)
                what = "says yes to " .. table.concat(shown.names, " and ")
            elseif act == 12 and shown and shown.kind == "pair" then
                for _, name in ipairs(shown.names) do
                    if not w.ns.GroupUp.Said(name) then its.no[Index(name)] = true end
                end
                Close(w)
                what = "closes the card about " .. table.concat(shown.names, " and ")
            elseif act == 13 and w.game.group and not Inside(w) then
                -- He goes his way; the rest stay together.
                local rest = {}
                for j = 1, 4 do if j ~= i and With(i, j) then rest[#rest + 1] = net.worlds[j] end end
                net.group({ w })
                net.group(rest)
                for j = 1, 4 do all[i].yes[j], all[j].yes[i] = nil, nil end
                parted, what = w.server, "goes his way"
            elseif act == 13 and w.question() then
                -- He takes what the game asks him, of who leads a group he was suggested to.
                w.answers(true)
                what = "takes the invitation"
            elseif act == 14 and not Inside(w) and not w.game.group then
                net.logout(w)
                local next = net.again(w, 30)
                net.worlds[i] = next
                for j = 1, 4 do all[j].yes[i] = nil end
                its.yes, what = {}, "logs out"
            elseif act == 15 and not w.game.group and not Inside(w) then
                w.ns.Queue.Look("bg:489")
                what = "is up for Warsong Gulch, or not any more"
            elseif act == 16 then
                wait, what = 40, "waits"
            end
            if what then
                done[#done + 1] = w.short .. " " .. what
                Pass(net, wait)
                for a = 1, 4 do
                    local one = net.worlds[a]
                    local parts = one.online and one.ns.Alerts.Parts() or {}
                    if one.online and Inside(one) and parts.shown then return Bad("a card in a battleground: " .. one.short) end
                    if parts.shown and parts.shown.kind == "pair" then
                        for _, them in ipairs(one.ns.GroupUp.List(parts.shown.names)) do
                            local name, b = them.name, Index(them.name)
                            if all[a].no[b] and not all[a].yes[b] then
                                return Bad(one.short .. " is asked about " .. name .. ", whom he closed the card on")
                            end
                        end
                    end
                    for b = 1, 4 do
                        if a ~= b and With(a, b) then
                            if not With(b, a) then return Bad(one.short .. " is in a group with one who is not") end
                            met = met + 1
                        end
                        -- Both have said yes, and nothing holds them back: together, some time after the later one did.
                        local at, other = all[a].yes[b], all[b].yes[a]
                        if a < b and at and other and one.online and net.worlds[b].online then
                            local later = math.max(at, other)
                            local both = one.server - math.min(at, other) < 280 and one.server - math.max(later, parted) > 20
                            local two = net.worlds[b]
                            if both and not (Inside(one) or Inside(two) or Called(one) or Called(two)) and not one.game.group
                                and not two.game.group and not all[a].busy and not all[b].busy then
                                return Bad(one.short .. " and " .. two.short .. " both said yes, and are not together")
                            end
                        end
                    end
                    if one.online and one.question() and one.ns.GroupUp.Said(one.question().from) and not Called(one) and not Inside(one) then
                        return Bad(one.short .. " has the game's question before him still")
                    end
                end
                -- Whoever is or was in a battleground has the word of the others only once he is out of it: his yes is told anew.
                for a = 1, 4 do
                    all[a].busy = net.worlds[a].online and (Inside(net.worlds[a]) or Called(net.worlds[a])) or false
                    if all[a].busy then
                        for b = 1, 4 do all[a].yes[b], all[b].yes[a] = nil, nil end
                    end
                end
            end
        end
        Fine(net, "random play: " .. table.concat(done, "; "))
        count = count + #done
        return true
    end
    for _ = 1, tonumber(arg[3]) or 12 do
        if not Play4(60) then break end
    end
    check(met > 0 or arg[3] ~= nil, "some of them got together")
    if arg[3] then print("so often one stood in a group with another: " .. met) end
end

print(failed == 0 and ("pvp join: ok (%d checks)"):format(count) or ("pvp join: %d of %d FAILED"):format(failed, count))
if failed > 0 then os.exit(1) end
