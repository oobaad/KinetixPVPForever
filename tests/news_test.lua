-- KinetixPVPForever's news: a new rank, and Exalted with a battleground's faction. Of his own, one line in the guild's chat
-- and a word to the guild, the communities and the friends who run the addon (the communities: clubs_test.lua); of theirs,
-- the card at the top of the screen. Each once, and only what was seen to change: nothing as the addon first looks,
-- nothing twice, nothing of a season's start. Several made-up games, each a player with the addon, and what goes between
-- them (network.lua). Every name in it is made up.
-- usage (from the project's folder): lua tests/news_test.lua KinetixPVPForever [stop]
local addonDir = arg[1] or "KinetixPVPForever"
local World = dofile("tests/madeup_game.lua")
local Network = dofile("tests/network.lua")(World, addonDir)
local Read = dofile("tests/read_cards.lua")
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

local PACE = 60
-- The Rank Points each rank needs in all, as the made-up game has them; Centurion is rank 9, Champion 10.
local RANKS = { 750, 1650, 2700, 3900, 5250, 6750, 8400, 10200, 12150, 14250, 16600, 19100, 21750, 24750 }
-- Those a battleground is fought for, Horde's: Warsong Outriders, The Defilers, Frostwolf Clan; another faction.
local WARSONG, DEFILERS, FROSTWOLF, OTHER = 889, 510, 729, 1234

local function Card(w) return w.ns.Alerts.Parts().frame end
-- The emblem on the card: the rank of the art it shows, by the art's file and part; "none" where it shows none.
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
local function Pass(net, seconds)
    local step = seconds > 100 and 1 or 0.1
    for _ = 1, math.floor(seconds / step + 0.5) do
        for _, w in ipairs(net.worlds) do
            w.pass(step)
            for _, card in pairs({ news = Card(w), game = w.ns.ResultCard and (w.ns.ResultCard.Frame()) or nil }) do
                if card:IsVisible() then card.scripts.OnUpdate(card, step) end
            end
        end
        net.carry()
    end
end
-- The lines he posted in the guild's chat, from that one on.
local function Chat(w, from)
    local list = {}
    for i = from or 1, #w.told do list[#list + 1] = w.told[i][2] .. " " .. w.told[i][1] end
    return table.concat(list, " / ")
end
-- His news among the messages he sent, from that one on.
local function Words(w, from)
    local list = {}
    for i = from or 1, #w.sent do
        if w.sent[i].text:sub(1, 1) == "E" then list[#list + 1] = w.sent[i].how .. " " .. w.sent[i].text end
    end
    return table.concat(list, " / ")
end
local function Refused(w)
    local list = {}
    for _, its in ipairs(w.refused) do
        if its.text:sub(1, 1) == "E" then list[#list + 1] = its.text end
    end
    return table.concat(list, " / ")
end
-- A reputation: level (1 to 8), as the made-up game keeps them: { standing, level, from, to }.
local LEVELS = { { -42000, -6000 }, { -6000, -3000 }, { -3000, 0 }, { 0, 3000 }, { 3000, 9000 }, { 9000, 21000 },
    { 21000, 42000 }, { 42000, 42999 } }
local function Stand(w, id, level, quietly)
    local from, to = LEVELS[level][1], LEVELS[level][2]
    w.game.reputation[id] = { from + 10, level, from, to }
    if not quietly then w.fire("UPDATE_FACTION") end
end
-- Rank Points to reach that rank, or a few more in the one he has.
-- The log believes a new rank a moment after the game tells it (Recorder.lua): the tests wait 4 seconds for it. So many
-- points into it as into the one before, it can not tell them from those for a while: each rank gets another number.
local function RankUp(w, rank) w.points(RANKS[rank] + 3 + rank - w.game.total) end
-- The screen for his own new rank (NewRankPage.lua): "Rank 10 | Champion"; "none" while it is not in view. A click closes it.
local function Rise(w) return Read.Rise(w):match("^Rank %d+ | [^|]+%f[ \0]") or Read.Rise(w) end
local function Close(w) w.click(w.ns.NewRankPage.Parts().click) end
-- The cards one sees in so many seconds, each once, in their order.
local function Watch(net, w, seconds)
    local seen, before = {}, nil
    for _ = 1, seconds do
        Pass(net, 1)
        local now = Read.Alert(w)
        if now ~= "none" and now ~= before then seen[#seen + 1] = now end
        before = now
    end
    return table.concat(seen, " / ")
end
local function Fine(net, what)
    local many = 0
    for _, w in ipairs(net.worlds) do many = many + #w.blocked + #w.errors end
    same(many, 0, "nothing forbidden, nothing red: " .. what)
    for _, w in ipairs(net.worlds) do
        for _, its in ipairs(w.errors) do print("  " .. tostring(its):sub(1, 300)) end
    end
end

-- The guild: Odoba a warrior at Centurion, Grimtusk a rogue, Zulgar a shaman; Mortis a mage, Odoba's friend, in no guild.
-- All in the world, Odoba Exalted with the Frostwolf Clan already, Revered with the Warsong Outriders.
local function Guild(more)
    local net = Network()
    local odoba = net.add("Odoba", { total = RANKS[9] + 100, class = "WARRIOR", raceID = 2 })
    local grim = net.add("Grimtusk", { total = 14100, class = "ROGUE", race = "Orc", raceID = 2 })
    local zul = net.add("Zulgar", { total = 1500, class = "SHAMAN", race = "Troll", raceID = 8 })
    local mortis = net.add("Mortis", { total = 0, class = "MAGE", race = "Scourge", raceID = 5,
        friends = { { name = "Odoba Madeup", class = "WARRIOR", level = 60, area = "" } } }, false)
    odoba.game.friends[1] = { name = "Mortis Madeup", class = "MAGE", level = 60, area = "" }
    Stand(odoba, FROSTWOLF, 8, true)
    Stand(odoba, WARSONG, 7, true)
    Stand(odoba, DEFILERS, 5, true)
    Stand(grim, WARSONG, 6, true)
    if more then more(net, odoba, grim, zul, mortis) end
    for _, w in ipairs(net.worlds) do net.login(w) end
    Pass(net, 20)
    return net, odoba, grim, zul, mortis
end

------------------------------------------------------------------ his own: told once, and only what changed

do
    local net, odoba, grim, zul, mortis = Guild()
    same(Chat(odoba) .. "|" .. Words(odoba), "|", "nothing as the addon first looks: the rank and Exalted he has")
    same(Read.Alert(grim) .. " " .. Read.Alert(zul), "none none", "nor any card of it")
    local told = odoba.ns.char.told
    same(("%s %s %s %s"):format(told.ranks["-"], told.seen, told.stand[FROSTWOLF], told.stand[WARSONG]), "9 9 8 7",
        "what he has, kept as told")

    -- A new rank: one line in his name, and one word to the guild's addons.
    local heard = #odoba.told
    RankUp(odoba, 10)
    Pass(net, 4)
    same(Chat(odoba, heard + 1), "GUILD Reached Champion (Rank 10)!", "a new rank: one line in the guild's chat")
    Pass(net, 2)
    same(Words(odoba), "GUILD E1;r;10 / WHISPER E1;r;10", "and one word to the addons: the guild's, and his friend's")
    same(Read.Alert(grim), "Odoba | reached | Champion (Rank 10) | [Grats]", "a guild member's card")
    same(Read.Face(grim), "Icon-10", "with the emblem of the rank he has now")
    same(Read.Alert(zul), "Odoba | reached | Champion (Rank 10) | [Grats]", "each one's")
    same(Read.Alert(mortis), "Odoba | reached | Champion (Rank 10) | [Grats]", "his friend's too, who is in no guild")
    same(Read.Alert(odoba) .. ", " .. Rise(odoba), "none, Rank 10 | Champion", "none of his own: that rank has a screen")
    same(Emblem(grim), 10, "the card with the emblem of that rank")
    same(Card(grim).painting[1].file, 7963779, "over the painting of the world")
    same(Card(grim).chip.shown, true, "and a button")
    local function Tint(color) return color and ("%.2f %.2f %.2f"):format(color[1], color[2], color[3]) or "none" end
    same(Tint(Card(grim).name.color), Tint(grim.ns.Share.Tone({ class = "WARRIOR" })), "his name in his class's color")

    -- More points in that rank, a reload, a logout: nothing again.
    odoba.points(300)
    Pass(net, 5)
    odoba = net.again(odoba, 30)
    net.login(odoba, true)
    Pass(net, 20)
    odoba = net.again(odoba, 3600)
    net.login(odoba)
    Pass(net, 20)
    same(Chat(odoba) .. "|" .. Words(odoba), "|", "the same rank again, after a reload, after a logout: nothing")

    -- As many points into the new rank as there were into the one before: the log believes it later, and it is told then.
    odoba.points(RANKS[11] + (odoba.game.total - RANKS[10]) - odoba.game.total)
    Pass(net, 4)
    same(Chat(odoba), "", "a new rank the log is not sure of yet: not yet")
    Pass(net, 15)
    same(Chat(odoba), "GUILD Reached Lieutenant General (Rank 11)!", "once it is")
    Pass(net, PACE)

    -- Two ranks at once: the higher alone.
    local said, sent = #odoba.told, #odoba.sent
    RankUp(odoba, 13)
    Pass(net, 6)
    same(Chat(odoba, said + 1) .. " | " .. Words(odoba, sent + 1), "GUILD Reached Warlord (Rank 13)! | GUILD E1;r;13 / "
        .. "WHISPER E1;r;13", "two ranks at once: the higher")

    -- Exalted: with those of a battleground, each once; Revered is no news, nor another faction.
    Pass(net, PACE)
    local before, words = #odoba.told, #odoba.sent
    Stand(odoba, WARSONG, 8)
    Pass(net, 1)
    same(Chat(odoba, before + 1), "GUILD Reached Exalted with Faction 889!", "Exalted: one line")
    same(Words(odoba, words + 1), "GUILD E1;x;889", "and one word, to the guild at once")
    same(Read.Alert(grim), "Odoba | reached Exalted with | Faction 889 | [Grats]", "and the card")
    same(Emblem(grim), 13, "with the emblem of his rank")
    same(Read.Alert(zul), "Odoba | reached Exalted with | Warsong Gulch | [Grats]", "where the game has no name for those: the battleground's")
    Pass(net, 2)
    same(Words(odoba, words + 1), "GUILD E1;x;889 / WHISPER E1;x;889", "and to his friend")
    local since = #odoba.sent
    Stand(odoba, DEFILERS, 7)
    Stand(odoba, OTHER, 8)
    Stand(odoba, WARSONG, 8)
    Stand(odoba, FROSTWOLF, 8)
    Pass(net, 5)
    same(Chat(odoba, before + 2) .. "|" .. Words(odoba, since + 1), "|", "Revered, another faction, Exalted again: nothing")
    Fine(net, "his own")
end

------------------------------------------------------------------ what the game is slow to tell, and a new season

do
    -- A faction the game tells of only later: taken as it is, even Exalted; then seen to change, told.
    local net, odoba, grim = Guild(function(_, odoba)
        odoba.game.reputation[WARSONG] = nil
        odoba.game.reputation[DEFILERS] = nil
    end)
    Stand(odoba, WARSONG, 8)
    Stand(odoba, DEFILERS, 7)
    Pass(net, 5)
    same(Chat(odoba) .. "|" .. Words(odoba), "|", "a faction told of late: taken as it is")
    Stand(odoba, DEFILERS, 8)
    Pass(net, 1)
    same(Chat(odoba), "GUILD Reached Exalted with Faction 510!", "and its next level is news")

    -- Before the figures have settled after logging in: nothing; what changed meanwhile is told then.
    odoba = net.again(odoba, 100)
    odoba.game.total = RANKS[11] + 1
    net.login(odoba)
    Pass(net, 1)
    same(Chat(odoba), "", "nothing before the figures have settled")
    Pass(net, 10)
    same(Chat(odoba), "GUILD Reached Lieutenant General (Rank 11)!", "a rank gained while away: told once settled")

    -- A rank the game tells too low a moment: no news, and none as it is back.
    Pass(net, PACE)
    local total = odoba.game.total
    odoba.game.total = 100
    odoba.fire("UPDATE_FACTION")
    Pass(net, 2)
    odoba.game.total = total
    odoba.fire("UPDATE_FACTION")
    Pass(net, 5)
    same(Chat(odoba, 2), "", "a rank too low a moment: nothing as it is back")

    -- A new season: the ranks start again; each is news again as it comes, the first too, however late the log is sure of
    -- the season; those of the season before are not news again.
    odoba.game.season, odoba.game.total = 2, 0
    odoba.fire("UPDATE_FACTION")
    Pass(net, 400)
    same(Chat(odoba, 2) .. "|" .. Words(odoba, 4), "|", "a new season: nothing of its start")
    RankUp(odoba, 1)
    Pass(net, 4)
    same(Chat(odoba, 2), "GUILD Reached Scout (Rank 1)!", "its first rank is news")
    same(Watch(net, grim, 20), "Odoba | reached | Scout (Rank 1) | [Grats]", "and a card")
    RankUp(odoba, 3)
    Pass(net, 4)
    same(Chat(odoba, 3), "GUILD Reached Sergeant (Rank 3)!", "and the next")
    -- One the log took for a new season and was not: the old total back at once, nothing told of it.
    local net2, ozz = Guild()
    local total2 = ozz.game.total
    ozz.game.total = 0
    ozz.fire("UPDATE_FACTION")
    Pass(net2, 200)
    ozz.fire("UPDATE_FACTION")
    Pass(net2, 2)
    ozz.game.total = total2
    ozz.fire("UPDATE_FACTION")
    Pass(net2, 5)
    same(Chat(ozz) .. "|" .. Words(ozz), "|", "a season that was none: its rank back is no news")
    RankUp(ozz, 10)
    Pass(net2, 4)
    same(Chat(ozz), "GUILD Reached Champion (Rank 10)!", "the next one is")
    Fine(net2, "a season that was none")
    Fine(net, "late, and a new season")
end

------------------------------------------------------------------ the chat held back, a logout, no guild

do
    local net, odoba, grim = Guild()
    -- The game holds back what addons say: the line waits, and so does the word; then both go.
    odoba.game.lockdown = true
    RankUp(odoba, 10)
    Pass(net, 30)
    same(Chat(odoba) .. "|" .. Words(odoba), "|", "held back: nothing yet")
    same(#odoba.ns.char.lines, 1, "the line waits")
    same(Read.Alert(grim), "none", "nor a card")
    odoba.game.lockdown = false
    Pass(net, 12)
    same(Chat(odoba), "GUILD Reached Champion (Rank 10)!", "free again: the line goes")
    same(Words(odoba), "GUILD E1;r;10 / WHISPER E1;r;10", "and the word")
    same(Read.Alert(grim), "Odoba | reached | Champion (Rank 10) | [Grats]", "and the card comes")
    same(tostring(odoba.ns.char.lines), "nil", "nothing waits any more")
    same(Refused(odoba), "", "nothing tried while it was held")

    -- Held back as he logs out: the line goes after the next login, once.
    Pass(net, PACE)
    odoba.game.lockdown = true
    RankUp(odoba, 11)
    Pass(net, 10)
    odoba = net.again(odoba, 600)
    odoba.game.lockdown = false
    net.login(odoba)
    Pass(net, 30)
    same(Chat(odoba), "GUILD Reached Lieutenant General (Rank 11)!", "after a logout: the line goes after the next login")
    odoba = net.again(odoba, 600)
    net.login(odoba)
    Pass(net, 30)
    same(Chat(odoba), "", "and once")

    -- Two at once: one after the other, as they came.
    Stand(odoba, WARSONG, 8)
    RankUp(odoba, 12)
    Pass(net, 10)
    same(Chat(odoba), "GUILD Reached Exalted with Faction 889! / GUILD Reached General (Rank 12)!", "two: one after the other")
    Fine(net, "held back")
end

do
    -- No guild: no line in any chat, the word to his friend alone; nothing later of what was then.
    local net, odoba, _, _, mortis = Guild()
    RankUp(mortis, 3)
    Pass(net, 6)
    same(Chat(mortis) .. "|" .. Words(mortis), "|WHISPER E1;r;3", "in no guild: no line, the word to his friend")
    same(Read.Alert(odoba), "Mortis | reached | Sergeant (Rank 3) | [Grats]", "whose card it is")
    net.enlist(mortis)
    Pass(net, 30)
    same(Chat(mortis) .. "|" .. Words(mortis), "|WHISPER E1;r;3", "nor anything more once in one")
    RankUp(mortis, 4)
    Pass(net, 4)
    same(Chat(mortis), "GUILD Reached Senior Sergeant (Rank 4)!", "his next rank then is news")
    Fine(net, "no guild")
end

------------------------------------------------------------------ the options

do
    local net, odoba, grim, zul = Guild()
    -- Post in guild chat, off: the word goes, no line.
    Turn(odoba, "post", false)
    RankUp(odoba, 10)
    Pass(net, 6)
    same(Chat(odoba) .. "|" .. Words(odoba), "|GUILD E1;r;10 / WHISPER E1;r;10", "not posted: the word alone")
    same(Read.Alert(grim), "Odoba | reached | Champion (Rank 10) | [Grats]", "the card still comes")
    -- Sharing off: the line, no word.
    Turn(odoba, "post", true)
    Turn(odoba, "share", false)
    Pass(net, PACE)
    local words = #odoba.sent
    RankUp(odoba, 11)
    Pass(net, 5)
    same(Chat(odoba) .. "|" .. Words(odoba, words + 1), "GUILD Reached Lieutenant General (Rank 11)!|", "not sharing: the line alone")
    -- Lines waiting as posting is turned off: they go.
    Turn(odoba, "share", true)
    odoba.game.lockdown = true
    RankUp(odoba, 12)
    Pass(net, 4)
    Turn(odoba, "post", false)
    odoba.game.lockdown = false
    Pass(net, 20)
    same(Chat(odoba, 2), "", "turned off while one waits: it goes")

    -- Guild alerts, off: none; turned off while one is in view, it goes; on again, the next one comes.
    Pass(net, PACE)
    Turn(zul, "news", false)
    RankUp(grim, 13)
    Pass(net, 4)
    same(Read.Alert(zul), "none", "alerts off: no card")
    same(Read.Alert(odoba) .. ", " .. Rise(odoba), "none, Rank 12 | General", "behind the screen for his own new rank it waits")
    Close(odoba)
    same(Rise(odoba), "none", "that closed")
    Pass(net, 3)
    same(Read.Alert(odoba), "Grimtusk | reached | Warlord (Rank 13) | [Grats]", "a guild member's on")
    Turn(odoba, "news", false)
    same(Read.Alert(odoba), "none", "turned off while it is in view: it goes")
    Turn(odoba, "news", true)
    Pass(net, 30)
    same(Read.Alert(odoba), "none", "on again: not that one again")
    same(Chat(grim), "GUILD Reached Warlord (Rank 13)!", "his own line, whatever the others chose")
    Fine(net, "the options")
end

------------------------------------------------------------------ when the card comes

do
    local net, odoba, grim, zul = Guild()
    -- In a fight: after it. In a battleground: after it.
    grim.fight()
    RankUp(odoba, 10)
    Pass(net, 4)
    same(Read.Alert(grim), "none", "none in a fight")
    grim.peace()
    Pass(net, 3)
    same(Read.Alert(grim), "Odoba | reached | Champion (Rank 10) | [Grats]", "after it")
    -- Seen hardly a moment before a fight: it comes again after.
    grim.fight()
    Pass(net, 3)
    same(Read.Alert(grim), "none", "a fight takes it away")
    grim.peace()
    Pass(net, 3)
    same(Read.Alert(grim), "Odoba | reached | Champion (Rank 10) | [Grats]", "seen hardly at all: again after the fight")
    Pass(net, 30)
    same(Read.Alert(grim), "none", "then gone")
    grim.fight()
    grim.peace()
    Pass(net, 5)
    same(Read.Alert(grim), "none", "and not again")
    Close(odoba)
    same(odoba.ns.IsOpen(), false, "his own screen closed: the window, which came for it alone, goes with it")

    -- The sound, and the click that opens the page Guild.
    zul.queue("Warsong Gulch", "active")
    zul.travel(489)
    local heard = {}
    local Sound = odoba.ns.Look.Sound
    odoba.ns.Look.Sound = function(name) heard[#heard + 1] = name return Sound(name) end
    Pass(net, PACE)
    Stand(zul, WARSONG, 7, true)
    zul.fire("UPDATE_FACTION")
    Pass(net, 2)
    Stand(zul, WARSONG, 8)
    Pass(net, 5)
    same(Read.Alert(odoba), "none", "Exalted in a battleground: not told as long as it goes on")
    zul.matchOver(0)
    Pass(net, 6)
    same(Read.Alert(odoba), "Zulgar | reached Exalted with | Faction 889 | [Grats]", "but as soon as it is over")
    same(table.concat(heard, " "), "UI_71_SOCIAL_QUEUEING_TOAST", "with the alert's sound")
    same(Card(odoba).painting[1].file, 131883, "over the painting of that battleground")
    odoba.click(Card(odoba))
    same(Read.Alert(odoba) .. " " .. Read.Lit(odoba), "none Guild", "a click opens the page Guild")

    -- In a battleground: none; out of it, one after the other, a minute apart.
    Pass(net, PACE)
    RankUp(grim, 13)
    Pass(net, 4)
    RankUp(odoba, 11)
    Pass(net, 4)
    same(Read.Alert(zul), "none", "in a battleground: none")
    zul.leaves()
    zul.travel(1637)
    same(Watch(net, zul, 100), "Grimtusk | reached | Warlord (Rank 13) | [Grats] / Odoba | reached | Lieutenant General (Rank 11) | [Grats]",
        "out of it: one after the other")
    -- His own screen for a new rank over the page he had open: a guild member's news waits for its end, however long that
    -- takes within the minutes it is news, and comes once.
    same(Rise(odoba), "Rank 11 | Lieutenant General", "his own screen is in view all the while")
    same(Read.Alert(odoba), "none", "and no card with it")
    Close(odoba)
    same(Rise(odoba) .. " " .. Read.Lit(odoba), "none Guild", "closed: the page he was on")
    same(Watch(net, odoba, 60), "Grimtusk | reached | Warlord (Rank 13) | [Grats]", "then the card, once")
    Fine(net, "when it comes")
end

------------------------------------------------------------------ what is heard, and from whom

do
    local net, odoba, grim, zul, mortis = Guild()
    local function Say(from, text, how, to)
        from.env.C_ChatInfo.SendAddonMessage("KinetixPVP", text, how, to)
        Pass(net, 3)
    end
    -- From a friend in a whisper: his card, as a guild member's; and a guild member's whispered. Not news, or out of shape:
    -- nothing.
    Say(mortis, "E1;r;10", "WHISPER", "Odoba-Madeup")
    same(Read.Alert(odoba), "Mortis | reached | Champion (Rank 10) | [Grats]", "a friend's whisper: his card")
    Pass(net, PACE)
    Say(grim, "E1;r;10", "WHISPER", "Odoba-Madeup")
    same(Read.Alert(odoba), "Grimtusk | reached | Champion (Rank 10) | [Grats]", "a guild member's whisper: his card too")
    Pass(net, PACE)
    for _, text in ipairs({ "E1;r;0", "E1;r;15", "E1;r;-3", "E1;x;" .. OTHER, "E1;y;10", "E2;r;10", "E1;r;10;more", "E1;r",
        "E1;r;9999999999999999999", "E1;x;" .. DEFILERS .. "x", "E" }) do
        Say(grim, text, "GUILD")
        same(Read.Alert(odoba), "none", "out of shape, no card: " .. text)
    end
    -- One said twice: once.
    Say(grim, "E1;r;12", "GUILD")
    Say(grim, "E1;r;12", "GUILD")
    same(Read.Alert(odoba), "Grimtusk | reached | General (Rank 12) | [Grats]", "news of the guild's")
    Pass(net, 30)
    same(Read.Alert(odoba), "none", "once")
    -- The Alliance's factions are battlegrounds' too: Exalted with the Frostwolf Clan's rivals is told as theirs.
    Pass(net, PACE)
    Say(zul, "E1;x;730", "GUILD")
    same(Read.Alert(odoba), "Zulgar | reached Exalted with | Alterac Valley | [Grats]", "either side's faction")
    -- Several at once wait their turn: of one, his last rank; Exalted besides.
    Pass(net, PACE)
    for i = 1, 5 do Say(grim, "E1;r;" .. i, "GUILD") end
    Say(zul, "E1;x;" .. WARSONG, "GUILD")
    Say(zul, "E1;r;7", "GUILD")
    same(Watch(net, odoba, 200), "Grimtusk | reached | First Sergeant (Rank 5) | [Grats] / Zulgar | reached Exalted with | Faction 889 | [Grats] / "
        .. "Zulgar | reached | Blood Guard (Rank 7) | [Grats]", "several at once: each in its turn")
    Fine(net, "what is heard")
end

------------------------------------------------------------------ an older version among them

local OLD = dofile("tests/older.lua")("0.13.0")
if OLD then
    local net, odoba, grim = Guild(function(net)
        net.add("Kazgar", { total = 3000, class = "WARRIOR", raceID = 2 }, true, OLD)
    end)
    local kaz = net.worlds[5]
    RankUp(odoba, 10)
    Pass(net, 5)
    same(Read.Alert(grim), "Odoba | reached | Champion (Rank 10) | [Grats]", "the newer one's card")
    same(Read.Alert(kaz), "none", "0.13.0 takes no notice of it")
    Fine(net, "an older version")
end

print(("pvp news: %s (%d checks)"):format(failed == 0 and "ok" or failed .. " FAILED", count))
if failed > 0 then os.exit(1) end
