-- KinetixPVPForever: being up for the week's quest of the Field of Honor, as for a battleground (Queue.lua, PvpQuests.lua). Who
-- says so, on Look for a group or on the page Quests; who hears it, and whom a card tells it: those at the same week alone;
-- "Group up?" for two of them; that it is over by itself once the quest has all it asks for or is handed in; and an older
-- version beside it, which knows nothing of it. Several made-up games at once; every name in it is made up.
-- usage (from the project's folder): lua tests/weeks_test.lua KinetixPVPForever [stop]
local C = dofile("tests/company.lua")("pvp weeks")
local same, Plain, Pass, Tip, Fine, Read = C.same, C.Plain, C.Pass, C.Tip, C.Fine, C.Read
local Seen, Alert = Read.Seen, Read.Alert
local Older = dofile("tests/older.lua")

local SETTLE, PACE = 5, 60              -- a change has stood and gone round by then; no two alerts come closer together
local WEEK_SIX = 96917                  -- its quest: three battles in the Darkspear Islands

-- He has done the weeks before one, and has so many of the three battles that one asks for; without these it is not in his log.
local function At(w, week, have)
    for n = 1, week - 1 do w.game.finished[96911 + n] = true end
    if have then w.game.taken[96911 + week] = { have, 3 } end
end
-- The made-up guild: Grimtusk and the player at week 6, Zulgar too, though he has not taken the quest yet; Mortis at the first.
local function Guild(more)
    return C.Guild(function(net, odoba)
        At(odoba, 6, 1)
        At(net.worlds[2], 6, 2)
        At(net.worlds[3], 6)
        if more then more(net, odoba) end
    end)
end
-- What stands in the list of a page and at its left; the pictures on Look for a group, the lit one in [ ], those that can not
-- be picked in ( ).
local function List(w, page)
    w.ns.Page(page or "groups", "pvp")
    return Plain(Seen.Whole(w))
end
local function Left(w, page)
    w.ns.Page(page or "groups", "pvp")
    return Plain(Seen(w).Left())
end
local function Looks(w)
    w.ns.Page("look", "pvp")
    local some = {}
    Seen.Each(w, function(row)
        for _, one in ipairs(row.frame.its) do
            some[#some + 1] = (one.lit and "[%s]" or one.shut and "(%s)" or "%s"):format(one.words)
        end
    end)
    return table.concat(some, ", ")
end
local function Pick(w, words)
    w.ns.Page("look", "pvp")
    Seen(w).Click(words)
end
-- The last message about what he is up for: how, and what, without when it began.
local function Told(w)
    for i = #w.sent, 1, -1 do
        local its = w.sent[i]
        if its.text:find("^[AQ]1") then return its.how .. " " .. its.text:gsub(":%d%d%d%d%d+", ":at") end
    end
    return "nothing"
end
local function Stands(w, what)
    C.Come(w)
    local at = Seen(w)
    same(table.concat(at.wrong, "; ") .. table.concat(at.cut, "; "), "", "in its place, and whole: " .. what)
end

------------------------------------------------------------------ saying it, and hearing it

do
    local net, odoba, grim, zul, mortis = Guild()
    same(Looks(grim), "Warsong, Arathi, Alterac, Darkspear, World PVP, Week 6", "Look for a group: the week he is at")
    same(Looks(mortis), "Warsong, Arathi, Alterac, Darkspear, World PVP, Week 1", "another one's is another")
    Stands(grim, "Look for a group with a week")
    same(Tip(grim, Seen(grim).On("Week 6")), "Field of Honor: Week 6 | Complete 3 Darkspear Islands battles | Done: 2 of 3 | Click: show "
        .. "your guild, communities and friends you're up for it", "under the pointer")
    Pick(grim, "Week 6")
    same(Looks(grim), "Warsong, Arathi, Alterac, Darkspear, World PVP, [Week 6]", "picked")
    same(Left(grim, "look"), "‹ Groups\nUp for Field of Honor: Week 6\nTell the guild", "at the left")
    same(Tip(grim, Seen(grim).On("Week 6")), "Field of Honor: Week 6 | Complete 3 Darkspear Islands battles | Done: 2 of 3 | Looking for "
        .. "group: <1 min | Click: not up for it any more", "under the pointer, picked")
    Stands(grim, "Look for a group, a week picked")
    Pass(net, SETTLE)
    same(Told(grim), "GUILD Q1;60;1;Grimtusk;;;6:at", "its number says it")
    -- A card for those at the same week, taken or not, and for nobody else.
    same(Alert(odoba), "Grimtusk | is up for | Field of Honor: Week 6 | [Invite]", "a card for one at the same week")
    same(Alert(zul), "Grimtusk | is up for | Field of Honor: Week 6 | [Invite]", "and for one who has yet to take the quest")
    same(Alert(mortis), "none", "none for one at another week")
    -- On everybody's page Groups.
    same(List(odoba), "Quests\n9 | Grimtusk / Week 6 | Invite\n2 more online ›", "the page Groups")
    same(Tip(odoba, Seen(odoba).On("Week 6")), "Grimtusk | Orc Rogue | Rank: 9 Centurion | Looking for group | Field of Honor: Week 6: <1 "
        .. "min | Right-click: whisper or invite", "his row under the pointer")
    Stands(odoba, "Groups with a week")
    same(List(mortis), "Quests\n9 | Grimtusk / Week 6 | Invite\n2 more online ›", "for one at another week too: he may well come along")
    same(Left(grim), "Up for Field of Honor: Week 6\nLook for a group", "himself at the left")
    -- On the Summary and on the page Quests.
    same(List(odoba, "summary"):match("[^\n]*Quests[^\n]*"), "1 | Quests | 5 of 10 | 1,500", "the Summary: how many")
    same(Tip(odoba, Seen(odoba).On("Quests")), "Quests | Grimtusk: Looking for group | Weekly: 5 of 10 | One-time: 0 of 13 | Rank Points: "
        .. "3,000 | Before December 17: 1,500 honor, 3,000 Rank Points", "under the pointer who")
    same(List(odoba, "quests"), "Field of Honor | 5 of 10 weeks\n1 | 6 | 2 | 7 | 3 | 8 | 4 | 9 | 5 | 10\nOn week 6 too\n9 | Grimtusk / "
        .. "Looking for group, 2 of 3 | Invite\n1 | Zulgar / 0 of 3 | Invite\nOne-time quests | 0 of 13 done ›", "the page Quests: he is up for it")
    same(Left(odoba, "quests"), "‹ Summary\nWeek 6 | Wizzik Dustfizz, Gadgetzan\n1 | of | 3 | battles in Darkspear Islands\n300 honor | "
        .. "750 Rank Points\nI'm up for it", "and the player can say so there")
    Stands(odoba, "Quests with one who is up for it")
    same(List(mortis, "quests"), "Field of Honor | 0 of 10 weeks\n1 / 6 | 2 / 7 | 3 / 8 | 4 / 9 | 10 | 5\nOne-time quests | 0 of 13 done ›",
        "at another week: nobody else is")
    Fine(net, "saying it")
end

------------------------------------------------------------------ the button on Quests, and the guild's chat

do
    local net, odoba, grim = Guild()
    odoba.ns.Page("quests", "pvp")
    Seen(odoba).Click("I'm up for it")
    same(odoba.ns.InView(), "look", "said on Quests: all he can be up for comes into view")
    same(Looks(odoba), "Warsong, Arathi, Alterac, Darkspear, World PVP, [Week 6]", "picked there")
    Pass(net, SETTLE)
    same(Alert(grim), "Odoba | is up for | Field of Honor: Week 6 | [Invite]", "heard")
    same(Left(odoba, "quests"), "‹ Look for a group\nWeek 6 | Wizzik Dustfizz, Gadgetzan\n1 | of | 3 | battles in Darkspear Islands\n300 "
        .. "honor | 750 Rank Points\nYou're up for it", "on Quests: he is")
    odoba.ns.Page("look", "pvp")
    Seen(odoba).Click("Tell the guild")
    local line = odoba.told[#odoba.told]
    same(#odoba.told .. " " .. line[2] .. " " .. line[1], "1 GUILD Up for Field of Honor: Week 6. Anyone else? Whisper me \"inv\".",
        "what the guild's chat says")
    -- Another week he only looks at: nothing to say there.
    odoba.ns.Page("quests", "pvp", { week = 8 })
    same(Plain(Seen(odoba).Left()), "‹ Groups\nWeek 8 | Opens Dec 22\n25 | players killed in the Battle Ring\n300 honor | 1,000 Rank "
        .. "Points", "a week to come")
    Fine(net, "the button on Quests")
end

------------------------------------------------------------------ until it is done

do
    local net, odoba, grim, zul = Guild()
    Pick(grim, "Week 6")
    Pass(net, PACE)
    -- One more battle that is not the last is no end of it.
    grim.game.taken[WEEK_SIX] = { 2, 3 }
    grim.fire("QUEST_WATCH_UPDATE", WEEK_SIX)
    Pass(net, SETTLE)
    same(List(odoba):match("[^\n]*Grimtusk[^\n]*"), "9 | Grimtusk / Week 6 | Invite", "with 2 of 3 he still is")
    grim.game.taken[WEEK_SIX] = { 3, 3, true }
    grim.fire("QUEST_WATCH_UPDATE", WEEK_SIX)
    Pass(net, SETTLE)
    same(Told(grim), "GUILD Q1;;;;;;", "with all of it he is no more, and says so")
    same(List(odoba), "No one else is up for anything right now / Your guild, communities and friends show up here / as soon as they "
        .. "queue or look for more.\n3 online ›", "nobody is any more")
    same(Looks(grim), "Warsong, Arathi, Alterac, Darkspear, World PVP", "nor can he be: it only has to be handed in")
    -- Handed in: he is at the week after it.
    zul.ns.Queue.Look("week:6")
    Pass(net, SETTLE)
    same(List(odoba):match("[^\n]*Zulgar[^\n]*"), "1 | Zulgar / Week 6 | Invite", "another one is")
    zul.game.finished[WEEK_SIX], zul.game.taken[WEEK_SIX] = true, nil
    zul.fire("QUEST_TURNED_IN", WEEK_SIX, 0, 0)
    Pass(net, SETTLE)
    same(List(odoba):find("Zulgar", 1, true), nil, "handed in: no more")
    same(Looks(zul), "Warsong, Arathi, Alterac, Darkspear, World PVP, Week 7", "the week after it is what he can be up for now")
    Fine(net, "until it is done")
end

-- As he takes the week's quest from who gives it he sees who else is at that week.
do
    local net, odoba = Guild()
    Pass(net, 100)
    odoba.game.taken[WEEK_SIX] = nil
    odoba.fire("QUEST_REMOVED", WEEK_SIX)
    Pass(net, SETTLE)
    odoba.game.taken[WEEK_SIX] = { 0, 3 }
    odoba.fire("QUEST_ACCEPTED", WEEK_SIX)
    Pass(net, SETTLE)
    same(Plain(Alert(odoba)), "Zulgar, Grimtusk | are on it too | Complete 3 Darkspear Islands battles | [Invite]", "who is at it too")
    same(Tip(odoba, C.Card(odoba).chip), "Click: invite them to your group", "its button")
    -- Any other quest is none of its.
    Pass(net, 100)
    odoba.fire("QUEST_ACCEPTED", 5098)
    Pass(net, SETTLE)
    same(Plain(Alert(odoba)), "none", "another quest")
    Fine(net, "taking it")
end

-- Over a /reload he still is; as he logs in again he is not.
do
    local net, odoba, grim = Guild()
    Pick(grim, "Week 6")
    Pass(net, PACE)
    grim = net.reload(grim)
    Pass(net, 20)
    same(Looks(grim), "Warsong, Arathi, Alterac, Darkspear, World PVP, [Week 6]", "after a /reload")
    same(List(odoba):match("[^\n]*Grimtusk[^\n]*"), "9 | Grimtusk / Week 6 | Invite", "and to the others")
    net.logout(grim)
    Pass(net, 5)
    grim = net.again(grim, 60)
    net.login(grim)
    Pass(net, 25)
    same(Looks(grim), "Warsong, Arathi, Alterac, Darkspear, World PVP, Week 6", "after a login")
    same(List(odoba):find("Grimtusk", 1, true), nil, "and to the others")
    Fine(net, "a reload and a login")
end

------------------------------------------------------------------ two who are both up for it

do
    local net, odoba, grim = Guild()
    odoba.ns.Queue.Look("week:6")
    Pass(net, PACE)
    grim.ns.Queue.Look("week:6")
    Pass(net, SETTLE)
    same(Alert(grim) .. " / " .. Alert(odoba), "Odoba | is playing alone too | Field of Honor: Week 6 | [Group up] / Grimtusk | is "
        .. "playing alone too | Field of Honor: Week 6 | [Group up]", "each is asked")
    for _, w in ipairs({ grim, odoba }) do
        local chip = C.Card(w).chip
        if chip and chip:IsVisible() then w.click(chip) end
        Pass(net, 2)
    end
    same(table.concat(odoba.invited, ",") .. "|" .. table.concat(grim.invited, ","), "|Odoba", "both want to: one invites the other")
    Fine(net, "two who are up for it")
end

------------------------------------------------------------------ with others

-- For more than the week: what he is up for first says where he stands; the week is told with the rest.
do
    local net, odoba, grim = Guild()
    for _, key in ipairs({ "bg:489", "bg:529", "bg:30", "bg:2997", "world", "week:6" }) do grim.ns.Queue.Look(key) end
    Pass(net, SETTLE)
    same(Told(grim), "GUILD Q1;60;1;Grimtusk;;;489:at,529:at,30:at,2997:at,0:at,6:at", "all he can be up for")
    same(List(odoba), "Battlegrounds\n9 | Grimtusk / Warsong, Arathi or 4 more | Invite\n2 more online ›", "all of it in a row")
    same(Tip(odoba, Seen(odoba).On("Warsong, Arathi or 4 more")), "Grimtusk | Orc Rogue | Rank: 9 Centurion | Looking for group | Warsong "
        .. "Gulch: <1 min | Arathi Basin: <1 min | Alterac Valley: <1 min | Darkspear Islands: <1 min | World PVP: <1 min | Field of Honor: "
        .. "Week 6: <1 min | Right-click: whisper or invite", "each under the pointer")
    same(Alert(odoba), "Grimtusk | is up for | Warsong, Arathi, Alterac, 3 more | [Invite]", "on the card")
    same(Left(grim), "Up for Warsong, Arathi or 4 more\nLook for a group", "at the left, shorter")
    Stands(odoba, "one up for all of it")
    Fine(net, "for more than the week")
end

-- An older version knows no such thing: it hears of the rest, and stays quiet about the week.
if Older("2.3.2") then
    local net, _, grim = Guild(function(net)
        net.add("Velka", { total = 5000, class = "HUNTER", raceID = 2 }, true, Older("2.3.2"))
    end)
    local velka = net.worlds[5]
    At(velka, 6, 1)
    grim.ns.Queue.Look("week:6")
    Pass(net, SETTLE)
    local function Heard()
        local its = velka.ns.Queue.Heard("Grimtusk Madeup")
        if not its then return "nothing" end
        local keys = {}
        for i, one in ipairs(its.looking) do keys[i] = one.key end
        return table.concat(keys, ", ")
    end
    same(Heard(), "", "2.3.2: nothing heard of the week")
    same(Alert(velka), "none", "and no card")
    grim.ns.Queue.Look("bg:489")
    Pass(net, SETTLE)
    same(Heard(), "bg:489", "of the battleground beside it")
    Fine(net, "beside an older version")
end

C.Done()
