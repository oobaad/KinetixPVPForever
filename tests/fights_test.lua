-- KinetixPVPForever's fights out in the world and the calls for help in them (WorldFights.lua, WorldFightCards.lua), as several
-- players' addons tell each other of them: when a fight is one, how often it is told, who gets a card, what stands under "Out
-- there now" on the page of World PVP; the call, who hears it, the pin and the group it leads to. Made-up games side by side
-- (company.lua, network.lua); every name in it is made up.
-- usage (from the project's folder): lua tests/fights_test.lua KinetixPVPForever [stop]
local C = dofile("tests/company.lua")("pvp fights")
local Read, Network, check, same, Plain = C.Read, C.Network, C.check, C.same, C.Plain
local Pass, Come, Tip, Fine = C.Pass, C.Come, C.Tip, C.Fine
local TANARIS, HILLSBRAD, WINTERSPRING = 1446, 1424, 1452

local function Alert(w) return Plain(Read.Alert(w)) end
-- What stands on the page of World PVP for one of who is out there now, a line each; "nobody". Where he himself fought comes
-- after that (world_test.lua).
local function Out(w)
    w.ns.OpenPlace("world")
    w.ns.Redraw()
    Come(w)
    local at = Read.Seen(w)
    if at.wrong[1] or at.cut[1] then
        same(table.concat(at.wrong, "; ") .. table.concat(at.cut, "; "), "", "out of place on the page of World PVP")
    end
    local words = Plain(at.Right()):gsub("\n?Where you fought.*$", "")
    return words ~= "" and words or "nobody"
end
-- The button there that calls for help: "[Call for help]", or "(Called)" where it can not be clicked; "" for none. And what
-- stands under the pointer: on a row by a word in it, or on its button.
local function Help(w)
    for _, words in ipairs({ "Call for help", "Called" }) do
        if Read.Seen(w).Left():find(words, 1, true) then return Read.Seen(w).Find(words) and words end
    end
    return ""
end
local function On(w, words) return Plain(Read.Seen(w).Tip(words)) end
-- What one's addon has sent from there on of fights and calls: "GUILD W1;1446;420;370;2;0", the times left out.
local function Sent(w, from)
    local list = {}
    for i = from, #w.sent do
        local its = w.sent[i]
        if its.text:find("^[WSO]") then
            list[#list + 1] = its.how .. (its.to and " " .. Plain(tostring(its.to)) or "") .. " " .. its.text:gsub(";%d+;%d+$",
                its.text:sub(1, 1) == "W" and "" or "%0")
        end
    end
    return list[1] and table.concat(list, ", ") or "nothing"
end
local function Chat(w, from)
    local list = {}
    for i = from, #w.told do list[#list + 1] = w.told[i][2] .. ": " .. w.told[i][1] end
    return list[1] and Plain(table.concat(list, " / ")) or "nothing"
end
-- The four of the guild out in Tanaris, but one in Hillsbrad where he is told to be.
local function Afield(where)
    local net, odoba, grim, zul, mortis = C.Guild()
    for i, w in ipairs(net.worlds) do w.travel(where and where[i] or TANARIS) end
    for _, w in ipairs(net.worlds) do net.zone(w, w.env.GetRealZoneText()) end
    Pass(net, 30)
    return net, odoba, grim, zul, mortis
end
local function Kill(net, w, many)
    for _ = 1, many or 1 do
        w.kill()
        Pass(net, 2)
    end
end
local function Killed(net, w, many)
    for _ = 1, many or 1 do
        w.die("player")
        Pass(net, 10)
    end
end
-- The card on his screen away.
local function Away(net, w)
    if C.Card(w) and C.Card(w):IsVisible() then w.click(C.Card(w).cross) end
    Pass(net, 1)
end

------------------------------------------------------------------ a fight

-- One kill is no fight yet; the second makes it one, and it goes round once, with where and how it stands.
do
    local net, odoba, grim = Afield({ HILLSBRAD, TANARIS, TANARIS, WINTERSPRING })
    same(Out(odoba), "nobody", "nobody fights")
    local from = #grim.sent + 1
    Kill(net, grim)
    same(Sent(grim, from) .. " " .. Alert(odoba), "nothing none", "one kill")
    Kill(net, grim)
    Pass(net, 3)
    same(Sent(grim, from), "GUILD W1;1446;420;370;2;0", "the second")
    same(Alert(odoba), "Grimtusk | is fighting in | Tanaris | [Invite]", "the others' card")
    same(Tip(odoba, C.Card(odoba).chip), "Click: invite them to your group", "its button")
    same(Out(odoba), "Fighting now\n9 | Grimtusk / Tanaris | 2–0 | Invite", "and out there now")
    same(On(odoba, "Tanaris"), "Grimtusk / Orc Rogue / Rank = 9 Centurion / Fighting in Tanaris / Kills = 2 / Deaths = 0 / Fighting for = "
        .. "1 min / Right-click: whisper or invite / Click: where that is", "the row")
    same(On(odoba, "Invite"), "Grimtusk / Orc Rogue / Rank = 9 Centurion / Fighting in Tanaris / Kills = 2 / Deaths = 0 / Fighting for = "
        .. "1 min / Click: invite them to your group", "its button there")
    same(Alert(grim), "none", "he himself gets none")
    -- What comes within the minute waits for its end.
    Kill(net, grim, 3)
    Killed(net, grim)
    same(Sent(grim, from), "GUILD W1;1446;420;370;2;0", "within a minute: no more")
    Pass(net, 60)
    same(Sent(grim, from), "GUILD W1;1446;420;370;2;0, GUILD W1;1446;420;370;5;1", "the minute over: how it stands")
    same(Out(odoba), "Fighting now\n9 | Grimtusk / Tanaris | 5–1 | Invite", "the same there")
    -- No second card for it; ten minutes without a kill, and it is over.
    Pass(net, 20)
    same(Alert(odoba), "none", "the card has gone")
    Kill(net, grim)
    Pass(net, 70)
    same(Alert(odoba), "none", "and no other for the same fight")
    Pass(net, 610)
    same(Out(odoba), "nobody", "it is over")
    same(tostring(grim.ns.WorldFights.Mine()), "nil", "for himself too")
    -- The next within half an hour is no news, but stands there; one after that is.
    from = #grim.sent + 1
    Kill(net, grim, 2)
    Pass(net, 3)
    same(Sent(grim, from) .. " " .. Alert(odoba), "GUILD W1;1446;420;370;2;0 none", "the next, too soon for a card")
    same(Out(odoba), "Fighting now\n9 | Grimtusk / Tanaris | 2–0 | Invite", "but it stands there")
    Pass(net, 1900)
    Kill(net, grim, 2)
    Pass(net, 3)
    same(Alert(odoba), "Grimtusk | is fighting in | Tanaris | [Invite]", "one later on: a card again")
    -- In another zone it is another fight, from none on.
    Away(net, odoba)
    grim.travel(WINTERSPRING)
    Pass(net, 5)
    from = #grim.sent + 1
    Kill(net, grim)
    Pass(net, 65)
    same(Sent(grim, from), "nothing", "elsewhere: one kill is none again")
    Kill(net, grim)
    Pass(net, 65)
    same(Sent(grim, from), "GUILD W1;1452;420;370;2;0", "two there")
    same(Out(odoba), "Fighting now\n9 | Grimtusk / Winterspring | 2–0 | Invite", "there it is now")
    Fine(net, "a fight")
end

-- Two of them side by side: one card for both, one group with what each has done; and none for who is with them.
do
    local net, odoba, grim, zul, mortis = Afield({ HILLSBRAD, TANARIS, TANARIS, TANARIS })
    net.group({ grim, zul })
    Pass(net, 10)
    Kill(net, grim, 2)
    Pass(net, 1)
    same(Alert(odoba), "Grimtusk | is fighting in | Tanaris | [Ask to join]", "one of a group")
    Kill(net, zul, 2)
    Pass(net, 1)
    same(Alert(odoba), "Grimtusk, Zulgar | are fighting in | Tanaris | [Ask to join]", "both of them on one card")
    same(Alert(zul) .. " " .. Alert(grim), "none none", "they are together: no card")
    Killed(net, zul, 1)
    Pass(net, 60)
    same(Out(odoba), "Fighting now\n9 | Grimtusk / Tanaris, group of 2 | 2–1 | Ask to join", "one row, what both have done")
    same(On(odoba, "Grimtusk"), "Grimtusk / Orc Rogue / Rank = 9 Centurion / With = Zulgar / Fighting in Tanaris / Kills = 2 / Deaths = 1 "
        .. "/ Fighting for = 1 min / Right-click: whisper or invite / Click: where that is", "the row of two")
    -- Mortis, by himself in the same zone.
    Kill(net, mortis, 2)
    Pass(net, 65)
    same(Out(odoba), "Fighting now\nMortis / Tanaris | 2–0 | Invite\n9 | Grimtusk / Tanaris, group of 2 | 2–1 | Ask to join",
        "and one more by himself")
    -- Odoba joins them: what he sees of his own.
    net.group({ grim, zul, odoba })
    Pass(net, 10)
    same(Out(odoba), "Fighting now\nMortis / Tanaris | 2–0 | Suggest", "with them")
    Fine(net, "two in a group")
end

-- His alerts for World PVP off: no card, the rest as before. Sharing off: nothing goes out, nothing is known.
do
    local net, odoba, grim, zul = Afield({ HILLSBRAD, TANARIS, TANARIS, WINTERSPRING })
    C.Turn(odoba, "fight", false)
    Kill(net, grim, 2)
    Pass(net, 5)
    same(Alert(odoba), "none", "alerts off")
    same(Out(odoba), "Fighting now\n9 | Grimtusk / Tanaris | 2–0 | Invite",
        "it stands there all the same")
    C.Turn(zul, "share", false)
    Pass(net, 10)
    local from = #zul.sent + 1
    Kill(net, zul, 3)
    Pass(net, 65)
    same(Sent(zul, from), "nothing", "sharing off")
    same(Out(zul), "Fighting now\n9 | Grimtusk / Tanaris | 2–0 | Invite", "and what he sees")
    -- He goes: his fight goes with him.
    net.logout(grim)
    Pass(net, 20)
    same(Out(odoba), "nobody", "gone")
    Fine(net, "alerts off")
end

-- Who is in his zone, by the guild's list alone, without the addon: listed, once he himself is out in the world.
do
    local net, odoba = Afield({ HILLSBRAD, TANARIS, WINTERSPRING, WINTERSPRING })
    for _, its in ipairs(odoba.game.members) do
        if its.name == "Velka Madeup" then its.area = odoba.env.GetRealZoneText() end
    end
    odoba.fire("GUILD_ROSTER_UPDATE")
    Pass(net, 40)
    same(Out(odoba), "Near you\nVelka / In Hillsbrad Foothills | Invite", "Velka is where he is")
    same(On(odoba, "Velka"), "Velka / Priest / Where = Hillsbrad Foothills / Right-click: whisper or invite", "Velka's row")
    Fine(net, "in his zone")
end

------------------------------------------------------------------ a call for help

do
    local net, odoba, grim, zul, mortis = Afield({ TANARIS, HILLSBRAD, WINTERSPRING, WINTERSPRING })
    Out(odoba)
    same(On(odoba, "Call for help"), "Call for help / Click: your guild, communities and friends who run KinetixPVPForever get an alert "
        .. "with where you are. / And in guild chat: / \"Need help in Tanaris (42, 37)! Whisper me \"inv\".\"", "the button")
    local from, said = #odoba.sent + 1, #odoba.told + 1
    Read.Seen(odoba).Click("Call for help")
    Pass(net, 5)
    same(Sent(odoba, from) .. " // " .. Chat(odoba, said), "GUILD S1;1446;420;370 // GUILD: Need help in Tanaris (42, "
        .. "37)! Whisper me \"inv\".", "he calls")
    same(On(odoba, Help(odoba)), "Call for help / You can call again a minute after the last time.", "the button then")
    same(Alert(grim), "Odoba | calls for help in | Tanaris | [On my way]", "the card of one who hears it")
    same(Tip(grim, C.Card(grim).chip), "On my way | Where: Tanaris (42, 37) | Click: a pin on your map shows where they "
        .. "are, and they're told you're coming. If you're in no group, they invite you and you join by yourself.", "its button")
    same(Out(grim), "Fighting now\n8 | Odoba / Tanaris, needs help | On my way", "first of what is out there")
    same(On(grim, "Odoba"), "Odoba / Orc Warrior / Rank = 8 Legionnaire / Needs help in Tanaris / Right-click: whisper or invite / Click: "
        .. "where that is", "its row")
    same(On(grim, "On my way"), "On my way / Where = Tanaris (42, 37) / Click: a pin on your map shows where they are, and they're told "
        .. "you're coming. If you're in no group, they invite you and you join by yourself.", "and its button there")
    -- A click on the row: where that is, at the left; one more and it is gone.
    Read.Seen(grim).Click("Odoba")
    Come(grim)
    same(Plain(Read.Seen(grim).Left()), "‹ Summary\nTanaris\nOdoba\nCall for help", "where he is, at the left")
    same(Plain(Read.Seen(grim).Tips(true)), "Tanaris (42, 37)\nCall for help / Click: your guild, communities and friends who run "
        .. "KinetixPVPForever get an alert with where you are. / And in guild chat: / \"Need help in Hillsbrad Foothills (42, 37)! Whisper "
        .. "me \"inv\".\"", "and under the pointer")
    Read.Seen(grim).Click("Odoba")
    Come(grim)
    same(Plain(Read.Seen(grim).Left()), "‹ Summary\nWorld PVP\nCall for help", "a second click")
    -- Grimtusk goes: a pin, a word to him, and one group.
    from = #grim.sent + 1
    grim.click(C.Card(grim).chip)
    same(tostring(grim.pin and table.concat(grim.pin, " ")) .. " " .. tostring(grim.tracked), "1446 0.42 0.37 true", "the pin")
    -- A game without the helper that makes a point: the pin all the same.
    grim.env.UiMapPoint, grim.pin = nil, nil
    same(tostring(grim.ns.Game.Pin(1446, 0.42, 0.37)) .. " " .. tostring(grim.pin and table.concat(grim.pin, " ")),
        "true 1446 0.42 0.37", "the pin, made by itself")
    Pass(net, 3)
    same(Sent(grim, from), "WHISPER Odoba O1;1", "the word")
    same(Alert(grim), "Odoba | calls for help in | Pinned on your map | (On your way)", "his card then")
    same(Alert(odoba), "Grimtusk | is on the way to you in | Tanaris", "who comes")
    same(#odoba.ns.Queue.Mine().names .. " " .. #grim.ns.Queue.Mine().names, "2 2", "one group, without a click")
    same(tostring(grim.ns.char.wild.helped), "nil", "not there yet")
    grim.travel(TANARIS)
    Pass(net, 5)
    same(tostring(grim.ns.char.wild.helped), "1", "there: counted")
    grim.walk(HILLSBRAD)
    Pass(net, 5)
    grim.walk(TANARIS)
    Pass(net, 5)
    same(tostring(grim.ns.char.wild.helped), "1", "once")
    -- A second one comes; both stand on the caller's card.
    zul.click(C.Card(zul).chip)
    Pass(net, 5)
    same(Alert(odoba), "Grimtusk, Zulgar | are on the way to you in | Tanaris", "another one")
    same(#odoba.ns.Queue.Mine().names .. "", "3", "in the group too")
    -- Within a minute he cannot call again; after it he can.
    from, said = #odoba.sent + 1, #odoba.told + 1
    odoba.ns.WorldFights.Call()
    Pass(net, 2)
    same(Sent(odoba, from) .. " " .. Chat(odoba, said), "nothing nothing", "not again at once")
    Pass(net, 60)
    same(Help(odoba), "Call for help", "the button is back")
    odoba.ns.WorldFights.Call()
    Pass(net, 2)
    same(Sent(odoba, from), "GUILD S1;1446;420;370", "a minute later")
    -- It holds for five minutes.
    Pass(net, 310)
    same(tostring(mortis.ns.WorldFights.Calling("Odoba Madeup")), "nil", "over")
    same(Out(mortis), "nobody", "nothing of it left")
    Fine(net, "a call")
end

-- One in a queue keeps his place: he goes, but is not taken into a group unasked. One in a group goes with a "0".
do
    local net, odoba, grim, zul, mortis = Afield({ TANARIS, HILLSBRAD, WINTERSPRING, WINTERSPRING })
    grim.queue("Warsong Gulch")
    net.group({ zul, mortis })
    Pass(net, 15)
    Away(net, zul)
    odoba.ns.WorldFights.Call()
    Pass(net, 5)
    for _ = 1, 3 do
        if not Alert(grim):find("calls") then Pass(net, 60) end
    end
    same(Alert(grim), "Odoba | calls for help in | Tanaris | [On my way]", "the queued one's card")
    same(Tip(grim, C.Card(grim).chip), "On my way | Where: Tanaris (42, 37) | Click: a pin on your map shows where they "
        .. "are, and they're told you're coming. If you're in no group, they invite you and you join by yourself. | You're "
        .. "queued: you keep your place, and decide about their invitation yourself.", "its button tells it")
    local from = #grim.sent + 1
    grim.click(C.Card(grim).chip)
    Pass(net, 5)
    same(Sent(grim, from) .. " " .. #grim.ns.Queue.Mine().queues .. " " .. #grim.ns.Queue.Mine().names,
        "WHISPER Odoba O1;1 1 1", "he keeps his queue")
    from = #zul.sent + 1
    zul.ns.WorldFights.Go("Odoba Madeup")
    Pass(net, 3)
    same(Sent(zul, from) .. " " .. #zul.ns.Queue.Mine().names, "WHISPER Odoba O1;0 2", "one of a group goes too, and stays in it")
    Fine(net, "queued")
end
-- Where he lets the addon invite nobody by itself, the card about who comes asks him to.
do
    local net, odoba, grim = Afield({ TANARIS, HILLSBRAD, WINTERSPRING, WINTERSPRING })
    C.Turn(odoba, "auto:invite", false)
    odoba.ns.WorldFights.Call()
    Pass(net, 5)
    grim.click(C.Card(grim).chip)
    Pass(net, 5)
    same(#odoba.invited, 0, "not invited by itself")
    same(Alert(odoba), "Grimtusk | is on the way to you in | Tanaris | [Invite]", "who comes: with a button")
    same(Tip(odoba, C.Card(odoba).chip), "Click: invite them to your group | Grimtusk", "the button")
    odoba.click(C.Card(odoba).chip)
    Pass(net, 5)
    same(#odoba.invited, 1, "a click invites him")
    same(Alert(odoba), "Grimtusk | is on the way to you in | Tanaris", "his card then")
    Fine(net, "invited by a click")
end

-- Killed twice in one place he is asked, once a fight.
do
    local net, odoba = Afield({ TANARIS, HILLSBRAD, HILLSBRAD, HILLSBRAD })
    Killed(net, odoba)
    same(Alert(odoba), "none", "killed once")
    Killed(net, odoba)
    same(Alert(odoba), "Need help? | You were killed twice in | Tanaris | [Call for help]", "killed twice")
    same(Tip(odoba, C.Card(odoba).chip), "Call for help | Click: your guild, communities and friends who run "
        .. "KinetixPVPForever get an alert with where you are. | And in guild chat: | \"Need help in Tanaris (42, 37)! "
        .. "Whisper me \"inv\".\"", "its button")
    local from, said = #odoba.sent + 1, #odoba.told + 1
    odoba.click(C.Card(odoba).chip)
    Pass(net, 4)
    same(Sent(odoba, from) .. " // " .. Chat(odoba, said), "GUILD S1;1446;420;370 // GUILD: Need help in Tanaris (42, "
        .. "37)! Whisper me \"inv\".", "called from the card")
    same(Alert(odoba), "Need help? | You were killed twice in | Tanaris | (Called)", "the card then")
    Away(net, odoba)
    Pass(net, 70)
    Killed(net, odoba, 2)
    same(Alert(odoba), "none", "not asked again in the same fight")
    -- As a ghost at the graveyard he calls from where he fought.
    odoba.game.at, odoba.game.ghost = { 0.9, 0.9 }, true
    local Dead = odoba.env.UnitIsDeadOrGhost
    odoba.env.UnitIsDeadOrGhost = function() return true end
    from = #odoba.sent + 1
    odoba.ns.WorldFights.Call()
    Pass(net, 3)
    same(Sent(odoba, from), "GUILD S1;1446;420;370", "a ghost: where he fell")
    odoba.env.UnitIsDeadOrGhost = Dead
    Fine(net, "killed twice")
end

-- Where he cannot call: in a battleground, in a dungeon, where nobody could hear it; and with sharing off the guild alone.
do
    local net, odoba = Afield()
    local fights = odoba.ns.WorldFights
    same(tostring(fights.Can()), "true", "in the world")
    odoba.game.noSpot = true
    same(tostring(fights.Can()) .. " " .. table.concat(fights.TellCall(), " | "), "false Call for help | Only out in "
        .. "the world, where someone can hear you: your guild, or anyone you share with.", "no spot known")
    odoba.game.noSpot = nil
    C.Turn(odoba, "share", false)
    Pass(net, 5)
    local from, said = #odoba.sent + 1, #odoba.told + 1
    fights.Call()
    Pass(net, 3)
    same(Sent(odoba, from) .. " // " .. Chat(odoba, said), "nothing // GUILD: Need help in Tanaris (42, 37)! Whisper me "
        .. "\"inv\".", "sharing off: the guild's chat alone")
    Pass(net, 60)
    odoba.queue("Warsong Gulch", "active")
    odoba.travel(489)
    Pass(net, 5)
    same(tostring(fights.Can()), "false", "in a battleground")
    Fine(net, "where he cannot")
end
do
    local net = Network()
    local alone = net.add("Odoba", { total = 1000, class = "WARRIOR", raceID = 2 }, false)
    net.login(alone)
    alone.travel(TANARIS)
    Pass(net, 20)
    C.Turn(alone, "share", false)
    same(tostring(alone.ns.WorldFights.Can()), "false", "in no guild and sharing nothing")
    same(Out(alone), "nobody", "and nobody there")
    Fine(net, "alone")
end

------------------------------------------------------------------ what no message may do

do
    local net, odoba, grim = Afield({ HILLSBRAD, TANARIS, TANARIS, TANARIS })
    local now = math.floor(odoba.server)
    local function Hears(text, who) odoba.fire("CHAT_MSG_ADDON", "KinetixPVP", text, "GUILD", who or "Grimtusk Madeup") end
    for _, text in ipairs({ "W", "W1", "W1;1446", "W2;1446;1;1;2;0;" .. now - 10 .. ";" .. now, "W1;0;1;1;2;0;" .. now - 10 .. ";" .. now,
        "W1;1446;1001;1;2;0;" .. now - 10 .. ";" .. now, "W1;1446;1;1;20000;0;" .. now - 10 .. ";" .. now,
        "W1;1446;1;1;2;0;" .. now - 90000 .. ";" .. now, "W1;1446;1;1;2;0;" .. now - 10 .. ";" .. now + 4000,
        "W1;1446;1;1;2;0;" .. now .. ";" .. now - 100, "W1;1446;1;1;2;0;" .. now - 5000 .. ";" .. now - 700,
        "S", "S1", "S1;1446", "S1;1446;2000;1", "S2;1446;1;1", "S1;x;y;z", "O", "O1", "O1;2", "O2;1", "O1;1" }) do
        Hears(text)
    end
    Hears("S1;1446;1;1", "Nobody Madeup")
    Hears("W1;1446;1;1;2;0;" .. now - 10 .. ";" .. now, "Nobody Madeup")
    Pass(net, 5)
    same(Alert(odoba) .. " " .. tostring(odoba.ns.WorldFights.Of("Grimtusk Madeup")) .. " "
        .. tostring(odoba.ns.WorldFights.Calling("Grimtusk Madeup")) .. " " .. #odoba.invited, "none nil nil 0", "nonsense is nothing")
    -- A map this game does not know: said without its name.
    Hears("S1;99999;500;500")
    Pass(net, 1)
    same(Alert(odoba), "Grimtusk | calls for help in | World PVP | [On my way]", "a place it does not know")
    grim.ns.Redraw()
    same(Out(odoba), "Fighting now\n9 | Grimtusk / World PVP, needs help | On my way", "and in the list")
    Fine(net, "nonsense")
end

check(true, "all through")
C.Done()
