-- What comes after a run through a dungeon or raid: the card, as he is out of it (ResultCard.lua); the line a group of the
-- guild has in its chat for one cleared (Wins.lua); the news of a raid cleared for the first time and of an attunement
-- (News.lua), with the cards the others get of it (Alerts.lua); and what his character does (Moves.lua). Several made-up
-- games, each a player with the addon (company.lua). Every name in it is made up.
-- usage (from the project's folder): lua tests/after_test.lua KinetixPVPForever [stop|-]
local C = dofile("tests/company.lua")("pvp after a run")
local Places, Read, Plain, check, same = C.Places, C.Read, C.Plain, C.check, C.same
local Pass, Come, Tip, Fine = C.Pass, C.Come, C.Tip, C.Fine
local OLD = dofile("tests/older.lua")("1.2.0")
local SCHOLO, ONYXIA, DEEPS, LIBRARY = "run:797", "run:838", "run:3052", "run:829"

local function Guild(more)
    local net, odoba, grim, zul, mortis = C.Guild(more)
    for _, w in ipairs(net.worlds) do w.game.stats[1197] = "12" end
    Pass(net, 5)
    return net, odoba, grim, zul, mortis
end
local function Card(w) return Plain(Read.Card(w)) end
local function Alert(w) return Plain(Read.Alert(w)) end
-- All that comes in so many seconds, one after the other; those of a challenge's step apart.
local function Watch(net, w, seconds, steps)
    local seen, before = {}, nil
    for _ = 1, seconds do
        Pass(net, 1)
        local now = Alert(w)
        if now ~= "none" and now ~= before and (steps or not now:find("| Step ") and not now:find("| reached |")) then
            seen[#seen + 1] = now
        end
        before = now
    end
    return table.concat(seen, " / ")
end
local function Frame(w) return (w.ns.ResultCard.Frame()) end
-- What was said in the guild's chat since it was asked last: "Grimtusk: Cleared ...".
local marks = {}
local function Said(net)
    local list = {}
    for _, w in ipairs(net.worlds) do
        for i = (marks[w] or 0) + 1, #w.told do
            local its = w.told[i]
            if not its[1]:find("^Reached") then list[#list + 1] = ("%s: %s"):format(w.short, its[1]) end
        end
        marks[w] = #w.told
    end
    return Plain(table.concat(list, " / "))
end
local function Bosses(w, key) return w.ns.Dungeons.Get(key).bosses end
-- They go into it, all into the same copy, and kill its bosses from one place to another, so many seconds each.
local function Into(net, list, key, copy)
    for _, w in ipairs(list) do
        w.dungeon(w.ns.Dungeons.Get(key).map, copy or 500)
        w.casts()
    end
    Pass(net, 1)
end
local function Kill(net, list, key, from, to, seconds)
    for place = from, to do
        Pass(net, seconds or 120)
        for _, w in ipairs(list) do
            local boss = Bosses(w, key)[place]
            if not boss.extra then w.boss(boss.id > 0 and boss.id or 9000 + place, boss.name, 0) end      -- some have no number yet
        end
    end
end
local function Out(net, list, seconds)
    for _, w in ipairs(list) do w.out() end
    Pass(net, seconds or 3)
end
local function Last(w, key)
    for place, boss in ipairs(Bosses(w, key)) do if boss.last then return place end end
end
local function Count(w, key, many) w.game.stats[w.ns.Dungeons.Get(key).count] = tostring(many) end

------------------------------------------------------------------ the card

do
    local net, odoba = Guild()
    local last = Last(odoba, SCHOLO)
    Into(net, { odoba }, SCHOLO)
    Kill(net, { odoba }, SCHOLO, 1, last)
    Count(odoba, SCHOLO, 7)
    odoba.loots(13141, 4)
    Pass(net, 3)
    same(Card(odoba), "", "none while he is in it")
    Out(net, { odoba }, 1)
    same(Card(odoba), "", "nor at once")
    Pass(net, 2)
    local words = Card(odoba)
    check(words:find("^Cleared / Scholomance, Cleared 7 times | Time %d+:%d%d | "), "cleared: " .. words)
    check(words:find("Tooth of Gnarr | Reset all instances %[Reset%]$") ~= nil, "what he got, by its name: " .. words)
    local COIN = "|TInterface\\MoneyFrame\\UI-%sIcon:0:0:2:0|t"
    same(Tip(odoba, Frame(odoba)), ("Scholomance | Looted items: 1%s 21%s | Click: show it"):format(COIN:format("Gold"),
        COIN:format("Silver")), "under the pointer")
    local at = Places(odoba)
    same(table.concat(at.wrong, "; ") .. table.concat(at.cut, "; "), "", "nothing out of place or cut on it")
    Pass(net, 16)
    check(Card(odoba) ~= "", "it stays, as there is a button on it")
    Pass(net, 6)
    same(Card(odoba), "", "and goes")
    -- In again for a look, and out: nothing new.
    Into(net, { odoba }, SCHOLO)
    Pass(net, 30)
    Out(net, { odoba }, 5)
    same(Card(odoba), "", "nothing new: none again")

    -- A second one, faster: the best time, in gold; more pieces have no names.
    Into(net, { odoba }, SCHOLO, 501)
    Kill(net, { odoba }, SCHOLO, 1, last, 60)
    Count(odoba, SCHOLO, 8)
    for _, id in ipairs({ 13141, 18810, 13964 }) do odoba.loots(id, 3) end
    Out(net, { odoba })
    words = Card(odoba)
    check(words:find("^Cleared / Scholomance, Cleared 8 times | Best time %d+:%d%d%* | ") ~= nil, "the best time: " .. words)
    check(words:find("3 pieces | ") ~= nil, "three pieces: " .. words)
    -- A click opens that run in the half for dungeons and raids.
    odoba.ns.Menu.Turned("pvp")
    odoba.click(Frame(odoba))
    Come(odoba)
    same(Read.Where(odoba), "pve history", "a click: the History of that half")
    same(odoba.ns.Menu.At().here.pick, 2, "that run")
    same(Card(odoba), "", "and the card is gone")
    Fine(net, "the card")
end

-- To begin it anew: the game asks him first, and tells of it once it is done.
do
    local net, odoba, grim = Guild()
    local last = Last(odoba, SCHOLO)
    local LINE, TIP = "Reset all instances %[Reset%]", "Resets every dungeon that nobody of your group is in | "
        .. "Runs begun in the last hour: %d | Click: the game asks you first"
    -- The line for it on the card, with where its button is, and what is told under the pointer.
    local function Reset(w)
        local _, _, lines = w.ns.ResultCard.Frame()
        for _, line in ipairs(lines) do
            if line.words.shown and (line.words.text:find("eset")) then return line end
        end
    end
    Into(net, { odoba }, SCHOLO)
    Kill(net, { odoba }, SCHOLO, 1, last, 10)
    Out(net, { odoba })
    check(Card(odoba):find(LINE), "alone: " .. Card(odoba))
    same(Tip(odoba, Reset(odoba).chip), TIP:format(1), "under the pointer")
    same(Tip(odoba, Reset(odoba).over), TIP:format(1), "and at its words")
    local at = Places(odoba)
    same(table.concat(at.wrong, "; ") .. table.concat(at.cut, "; "), "", "nothing out of place or cut on it")
    odoba.click(Reset(odoba).chip)
    Pass(net, 1)
    same(tostring(odoba.resets) .. " " .. tostring(Card(odoba):find(LINE) ~= nil), "true true", "asked, and not done yet")
    odoba.agrees()
    Pass(net, 1)
    same(Reset(odoba).words.text .. tostring(Reset(odoba).chip.shown), "It has been resetfalse", "done")
    same(Tip(odoba, Reset(odoba).over), "It has been reset | Runs begun in the last hour: 1", "what is told then")
    Pass(net, 30)
    same(Card(odoba), "", "and the card goes")

    -- A second one within the hour, of a dungeon left before its end.
    Into(net, { odoba }, SCHOLO, 501)
    Kill(net, { odoba }, SCHOLO, 1, 3, 10)
    Out(net, { odoba })
    same(Tip(odoba, Reset(odoba).chip), TIP:format(2), "the second of the hour")
    -- He does not want the button.
    C.Turn(odoba, "reset", false)
    check(Card(odoba) ~= "" and not Reset(odoba), "turned off: gone from the card at once: " .. Card(odoba))
    C.Turn(odoba, "reset", true)
    check(Reset(odoba), "and there again")
    -- Where the game knows of none that can be reset there is no button.
    odoba.env.CanShowResetInstances = function() return false end
    odoba.ns.ResultCard.Again()
    check(not Reset(odoba), "nothing to reset")
    Pass(net, 30)

    -- In a group only he who leads it; the others see that it was done.
    net.group({ grim, odoba })
    Pass(net, 5)
    Into(net, { odoba, grim }, SCHOLO, 502)
    Kill(net, { odoba, grim }, SCHOLO, 1, 3, 10)
    odoba.env.CanShowResetInstances = grim.env.CanShowResetInstances
    Out(net, { odoba, grim })
    check(Card(odoba) ~= "" and not Reset(odoba), "he does not lead: " .. Card(odoba))
    check(Reset(grim), "she does: " .. Card(grim))
    grim.click(Reset(grim).chip)
    grim.agrees()
    Pass(net, 2)
    same(Reset(odoba) and Reset(odoba).words.text, "It has been reset", "and tells the others")
    Pass(net, 30)

    -- A raid's is nobody's to reset.
    net.group({ odoba, grim }, true)
    Pass(net, 5)
    Into(net, { odoba, grim }, ONYXIA, 503)
    Kill(net, { odoba, grim }, ONYXIA, 1, 1, 10)
    Out(net, { odoba, grim })
    check(Card(odoba) ~= "" and not Reset(odoba), "a raid: " .. Card(odoba))
    Fine(net, "the reset")
end

-- Not cleared; dead on the way out: it comes once he lives again, and not where he is back in before.
do
    local net, odoba = Guild()
    Into(net, { odoba }, SCHOLO)
    Kill(net, { odoba }, SCHOLO, 1, 3)
    odoba.boss(Bosses(odoba, SCHOLO)[4].id, Bosses(odoba, SCHOLO)[4].name, 30, 40)
    odoba.game.dead = true
    odoba.die("player")
    Out(net, { odoba })
    same(Card(odoba), "", "dead: none")
    Into(net, { odoba }, SCHOLO)
    odoba.game.dead = false
    odoba.fire("PLAYER_ALIVE")
    odoba.fire("PLAYER_UNGHOST")
    Pass(net, 5)
    same(Card(odoba), "", "back in it: none")
    odoba.game.dead = true
    odoba.die("player")
    Out(net, { odoba })
    same(Card(odoba), "", "dead again: none")
    odoba.game.dead = false
    odoba.fire("PLAYER_UNGHOST")
    Pass(net, 3)
    local words = Card(odoba)
    check(words:find("^%d of %d+ bosses / Scholomance | Time %d+:%d%d | Wipes 1 | Deaths 2") ~= nil, "alive outside: " .. words)
    -- Turned off, and on again: the last one's.
    odoba.ns.ResultCard.Switch()
    same(Card(odoba), "", "turned off: it goes")
    Into(net, { odoba }, SCHOLO)
    Kill(net, { odoba }, SCHOLO, 4, 4)
    Out(net, { odoba })
    same(Card(odoba), "", "off: none")
    odoba.ns.ResultCard.Switch()
    check(Card(odoba):find("bosses / Scholomance") ~= nil, "on again: the last run's")
    Pass(net, 20)
    -- Nothing killed: none.
    Into(net, { odoba }, LIBRARY, 900)
    Pass(net, 400)
    Out(net, { odoba })
    same(Card(odoba), "", "no boss: none")
    Fine(net, "not cleared")
end

-- A battleground after it has its own card, with nothing of the run's; and a click on that leads to the other half.
do
    local net, odoba = Guild()
    Into(net, { odoba }, SCHOLO)
    Kill(net, { odoba }, SCHOLO, 1, 2)
    odoba.loots(13141, 4)
    Out(net, { odoba })
    check(Card(odoba):find("Tooth of Gnarr") ~= nil, "a run first")
    odoba.queue("Arathi Basin")
    Pass(net, 2)
    C.Play(net, { odoba }, "Arathi Basin", "won")
    Pass(net, 3)
    local words = Card(odoba)
    check(words:find("^Victory") ~= nil and not words:find("Gnarr") and not words:find("Time"), "a battleground's own: " .. words)
    odoba.ns.Menu.Turned("pve")
    odoba.click(Frame(odoba))
    same(Read.Where(odoba), "pvp history", "its click: the PVP half")
    Fine(net, "a battleground after it")
end

------------------------------------------------------------------ the guild's line

do
    local net, odoba, grim, zul, mortis = Guild()
    local all = { odoba, grim, zul, mortis }
    net.group({ zul, odoba, grim, mortis })
    Pass(net, 5)
    Said(net)
    local last = Last(odoba, SCHOLO)
    Into(net, all, SCHOLO)
    Kill(net, all, SCHOLO, 1, last - 1)
    Pass(net, 30)
    same(Said(net), "", "nothing before the last boss")
    Kill(net, all, SCHOLO, last, last)
    Pass(net, 200)
    same(Said(net), "", "nor in there: the game lets no addon write as long as they are inside")
    Out(net, { grim }, 5)
    local words = Said(net)
    check(words:find("^Grimtusk: Cleared Scholomance in %d+ minutes with Zulgar, Odoba and Mortis!$") ~= nil, "one says it: " .. words)
    Pass(net, 300)
    Out(net, { odoba, zul, mortis }, 60)
    same(Said(net), "", "nobody else, though they could not read it")
    -- He wants none: the next by name; in a lower dungeon nobody of level 60.
    C.Turn(grim, "wins", false)
    Into(net, all, SCHOLO, 600)
    Kill(net, all, SCHOLO, 1, last, 60)
    Pass(net, 10)
    Out(net, all, 30)
    words = Said(net)
    check(words:find("^Mortis: Cleared Scholomance in %d+ minutes with ") ~= nil and not words:find(" / "), "the next one: " .. words)
    Into(net, all, LIBRARY, 700)
    Kill(net, all, LIBRARY, 1, Last(odoba, LIBRARY))
    Out(net, all, 60)
    same(Said(net), "", "a dungeon far below their level: nothing")
    -- Two of the guild alone are no group of it.
    net.group({ odoba, zul })
    Pass(net, 5)
    Into(net, { odoba, zul }, SCHOLO, 800)
    Kill(net, { odoba, zul }, SCHOLO, 1, last, 60)
    Out(net, { odoba, zul }, 60)
    same(Said(net), "", "two alone: nothing")
    Fine(net, "the guild's line")
end

-- They come out one after the other, so many seconds between them, the first by name or the last, with the group gone by
-- then or not, and one of them shares with nobody: one line. Who stays in there for more than an hour says nothing of it.
for _, gap in ipairs({ 0, 1, 5, 20, 40, 400 }) do
    for turn = 1, 3 do
        local net, odoba, grim, zul, mortis = Guild()
        local all = { odoba, grim, zul, mortis }
        net.group(all)
        if turn == 3 then C.Turn(zul, "share", false) end
        Pass(net, 5)
        Said(net)
        Into(net, all, SCHOLO)
        Kill(net, all, SCHOLO, 1, Last(odoba, SCHOLO), 60)
        Pass(net, 5)
        for _, w in ipairs(turn == 1 and { grim, mortis, odoba, zul } or turn == 2 and { zul, odoba, mortis, grim }
            or { odoba, zul, grim, mortis }) do
            Out(net, { w }, gap)
            if turn == 2 and w == zul then for _, one in ipairs(all) do net.group({ one }) end end
        end
        Pass(net, 240)
        local _, many = Said(net):gsub("Cleared Scholomance", "")
        same(many, 1, ("%d s from one to the next, %s"):format(gap, turn == 1 and "the first by name first" or turn == 2
            and "the last first, and the group is gone" or "one of them shares nothing"))
        Fine(net, "one line")
    end
end
do
    local net, odoba, grim, zul, mortis = Guild()
    local all = { odoba, grim, zul, mortis }
    net.group(all)
    Pass(net, 5)
    Said(net)
    Into(net, all, SCHOLO)
    Kill(net, all, SCHOLO, 1, Last(odoba, SCHOLO), 60)
    Pass(net, 3700)
    Out(net, all, 60)
    same(Said(net), "", "more than an hour later: nothing")
    Fine(net, "no line")
end

-- A guild whose chat is one with Discord's: the line is offered at the foot of the card, once.
do
    local net, odoba, grim, zul, mortis = Guild()
    local all = { odoba, grim, zul, mortis }
    for _, w in ipairs(all) do w.game.linked = true end
    net.group({ grim, odoba, zul, mortis })
    Pass(net, 5)
    Into(net, all, SCHOLO)
    Kill(net, all, SCHOLO, 1, Last(odoba, SCHOLO), 60)
    Pass(net, 30)
    Out(net, all, 5)
    local words = Card(grim)
    check(words:find("| Guild clear %[lit%]?") ~= nil or words:find("Guild clear") ~= nil, "offered: " .. words)
    Fine(net, "a linked chat")
end

------------------------------------------------------------------ the news

-- A raid cleared for the first time, by all of a group: one card for who was not there, none for those who were; and by one
-- who had been there before, none.
do
    local net, odoba, grim, zul, mortis = Guild(function(net)
        net.add("Moktar", { total = 6000, class = "HUNTER", raceID = 2 })
    end)
    local all = { odoba, grim, zul, mortis }
    for _, w in ipairs(all) do Count(w, ONYXIA, 0) end
    Count(mortis, ONYXIA, 4)
    net.group(all, true)
    Pass(net, 5)
    Said(net)
    Into(net, all, ONYXIA)
    Pass(net, 60)
    for _, w in ipairs(all) do w.boss(1084, "Onyxia", 0) end
    for _, w in ipairs(all) do Count(w, ONYXIA, w == mortis and 5 or 1) end
    Pass(net, 40)
    Out(net, all, 0)
    local seen = {}
    for _ = 1, 150 do
        Pass(net, 1)
        for _, w in ipairs(net.worlds) do
            local now = Alert(w)
            if now:find("first time") then seen[w.short] = now end
        end
    end
    same(seen.Moktar, "Odoba, Grimtusk +1 | cleared for the first time | Onyxia's Lair | [Grats]", "one card for all of them")
    for _, w in ipairs(all) do same(seen[w.short], nil, "none for " .. w.short) end
    same(Said(net), "Grimtusk: Cleared Onyxia's Lair with Odoba, Zulgar and Mortis!", "the guild's line, without a time")
    Fine(net, "a raid for the first time")
end

-- Not with the guild: his own line. The click on the card: Guild, in the half for dungeons and raids.
do
    local net, odoba, grim = Guild()
    Count(odoba, ONYXIA, 0)
    odoba.joins({ { name = "Drozz Madeup", class = "MAGE" }, { name = "Ulgra Madeup", class = "WARLOCK" } }, true, true)
    Pass(net, 5)
    Said(net)
    Into(net, { odoba }, ONYXIA)
    odoba.boss(1084, "Onyxia", 0)
    Count(odoba, ONYXIA, 1)
    Pass(net, 10)
    same(Said(net) .. Alert(grim), "none", "nothing as long as he is in there")
    Out(net, { odoba }, 7)
    same(Said(net), "Odoba: Cleared Onyxia's Lair for the first time!", "his own line")
    same(Alert(grim), "Odoba | cleared for the first time | Onyxia's Lair | [Grats]", "the card")
    grim.click(C.Card(grim).chip)
    Pass(net, 2)
    same(Said(net), "Grimtusk: Grats Odoba!", "the button")
    grim.ns.Menu.Turned("pvp")
    grim.click(C.Card(grim))
    Come(grim)
    same(Read.Where(grim), "pve people", "a click: Guild in that half")
    -- A second time it is none.
    Into(net, { odoba }, ONYXIA, 501)
    odoba.boss(1084, "Onyxia", 0)
    Count(odoba, ONYXIA, 2)
    Pass(net, 5)
    Out(net, { odoba }, 70)
    same(Said(net), "", "the second time: no line")
    same(Alert(grim), "none", "and no card")
    -- Without the game's own count it can not be known.
    local zul = net.worlds[3]
    Into(net, { zul }, ONYXIA, 502)
    zul.game.stats[1197] = nil
    zul.boss(1084, "Onyxia", 0)
    Pass(net, 5)
    Out(net, { zul }, 70)
    same(Said(net) .. Alert(grim), "none", "the game's count is not known: nothing")
    Fine(net, "his own first one")
end

-- A card with the button "Grats" as he is in a dungeon: the game lets no addon write there, so his line stands in the chat's
-- field; and that is not remembered: outside it is said at once.
do
    local net, odoba, grim, zul = Guild()
    Into(net, { grim }, SCHOLO)
    Said(net)
    for turn, w in ipairs({ odoba, zul }) do
        w.game.items = { [16309] = 1 }
        w.fire("BAG_UPDATE_DELAYED")
        Pass(net, 5)
        -- A minute after the last one.
        for _ = 1, 70 do
            if Alert(grim) ~= "none" then break end
            Pass(net, 1)
        end
        check(Alert(grim):find("is attuned to | Onyxia's Lair | [Grats]", 1, true) ~= nil, "a card: " .. Alert(grim))
        local fields = #grim.chat
        grim.click(C.Card(grim).chip)
        Pass(net, 3)
        local line = ("Grats %s!"):format(w.short)
        if turn == 1 then
            same(Said(net), "Odoba: Attuned to Onyxia's Lair!", "in there: not said")
            same(#grim.chat .. " " .. tostring(grim.chat[#grim.chat]), fields + 1 .. " opened: /g " .. line, "but written into the field")
            same(#grim.blocked, 0, "and nothing the game would have to refuse")
            Out(net, { grim }, 5)
        else
            same(Said(net), "Grimtusk: " .. line .. " / Zulgar: Attuned to Onyxia's Lair!", "outside: said")
        end
    end
    Fine(net, "grats from a dungeon")
end

-- An attunement: once he has the thing, not where he had it as he logged in, and once.
do
    local net, odoba, grim, zul = Guild(function(_, w) w.game.items = { [12344] = 1 } end)
    Said(net)
    odoba.fire("BAG_UPDATE_DELAYED")
    Pass(net, 10)
    same(Said(net) .. Alert(grim), "none", "what he had before is no news")
    odoba.game.items[16309] = 1
    odoba.fire("BAG_UPDATE_DELAYED")
    Pass(net, 5)
    same(Said(net), "Odoba: Attuned to Onyxia's Lair!", "his line")
    same(Alert(grim), "Odoba | is attuned to | Onyxia's Lair | [Grats]", "the card")
    -- In the bank and out again, and after a login: nothing.
    odoba.game.items[16309] = nil
    odoba.fire("BAG_UPDATE_DELAYED")
    Pass(net, 5)
    odoba.game.items[16309] = 1
    odoba.fire("BAG_UPDATE_DELAYED")
    Pass(net, 20)
    same(Said(net) .. Watch(net, grim, 70), "", "once alone")
    zul.game.items = zul.game.items or {}
    zul.game.items[13704] = 1
    zul.fire("BAG_UPDATE_DELAYED")
    Pass(net, 5)
    same(Said(net), "Zulgar: Got the key to Scholomance!", "a key")
    same(Alert(grim), "Zulgar | has the key to | Scholomance | [Grats]", "its card")
    zul.game.items[7146] = 1
    zul.fire("BAG_UPDATE_DELAYED")
    Pass(net, 70)
    same(Said(net), "", "a key that is found in a chest is no news")
    -- He wants neither.
    C.Turn(odoba, "post", false)
    C.Turn(grim, "news", false)
    odoba.game.items[13704] = 1
    odoba.fire("BAG_UPDATE_DELAYED")
    Pass(net, 70)
    same(Said(net) .. Alert(grim), "none", "not posted, and no cards")
    Fine(net, "attunements")
end

-- A version that knows nothing of it.
if OLD then
    local net, odoba = Guild(function(net)
        net.worlds[2] = nil
        net.add("Grimtusk", { total = 12500, class = "ROGUE", raceID = 2 }, nil, OLD)
    end)
    local grim = net.worlds[#net.worlds]
    odoba.game.items = { [16309] = 1 }
    odoba.fire("BAG_UPDATE_DELAYED")
    Pass(net, 70)
    same(grim.ns.VERSION .. " " .. Alert(grim), "1.2.0 none", "an older version takes no notice")
    Fine(net, "an older version")
end

------------------------------------------------------------------ what his character does

-- Nothing in there, where the game lets no addon do that; in the window he does.
do
    local net, odoba = Guild()
    local last = Last(odoba, SCHOLO)
    odoba.emotes = {}
    Into(net, { odoba }, SCHOLO)
    Kill(net, { odoba }, SCHOLO, 1, last)
    Pass(net, 10)
    odoba.ns.Menu.Turned("pve")
    same((odoba.ns.Moves.Next() or {}).result, "won", "the window opens with it")
    odoba.ns.Menu.Turned("pvp")
    same(odoba.ns.Moves.Next(), nil, "the other half goes by the battlegrounds")
    Out(net, { odoba })
    Into(net, { odoba }, DEEPS, 900)
    Kill(net, { odoba }, DEEPS, 1, 2)
    same(#(odoba.ns.Runs.Now() or { kills = {} }).kills, 2, "two of a raid's")
    odoba.ns.Menu.Turned("pve")
    same(odoba.ns.Moves.Next(), nil, "a raid not cleared yet: nothing")
    Kill(net, { odoba }, DEEPS, 3, Last(odoba, DEEPS))
    Out(net, { odoba }, 10)
    same(#odoba.emotes, 0, "and no gesture for others to see")
    Fine(net, "what he does")
end

C.Done()
