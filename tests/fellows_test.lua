-- KinetixPVPForever's page Groups about those he has queued with: its lists Past groups and Players (PastGroups.lua), who stands
-- on its stage and what is written there (GroupCaption.lua, Party.lua), a row of Now clicked (GroupsPage.lua), and the line in
-- the guild's chat with who whispers "inv" to it (OpenSpots.lua, GuildChat.lua). Several made-up games, each a player with the
-- addon, and what goes between them (network.lua). Every name in it is made up.
-- usage (from the project's folder): lua tests/fellows_test.lua KinetixPVPForever [stop|write|-] [random plays: 12]
--   [other ones: 1, 2, ...]
local C = dofile("tests/company.lua")("pvp fellows")
local Places, Read, Plain, check, same = C.Places, C.Read, C.Plain, C.check, C.same
local Pass, Come, Tip, Fine, Guild, GEAR, Played = C.Pass, C.Come, C.Tip, C.Fine, C.Guild, C.GEAR, C.Played
local shape = dofile("tests/shape.lua")()

local WARSONG, ARATHI, ALTERAC = "Warsong Gulch", "Arathi Basin", "Alterac Valley"
local SETTLE, DAY = 4, 86400

------------------------------------------------------------------ what the tests do and look at

local function Alert(w) return Plain(Read.Alert(w)) end
local function Now(w) return (Plain(Read.Groups(w)):match("\n(.+)$") or "") end
local function List(w) return Plain(Read.Fellows(w)) end
local function Stage(w)
    Come(w)
    return Plain(Read.GroupsStage(w))
end
local function Stands(w, what)
    Come(w)
    local at = Places(w)
    same(table.concat(at.wrong, "; ") .. table.concat(at.cut, "; "), "", "nothing out of place or cut: " .. what)
    same(tostring(w.ns.char.figures) .. " " .. tostring(w.ns.char.figure):match("^%a+"), "nil foot", "all of them stand there: " .. what)
end
-- One of the three lists; a row of it, by its first words; a click on it.
local LISTS = { now = 1, past = 2, players = 3 }
local function Open(w, list)
    w.click(w.ns.GroupsPage.Parts().views.choices[LISTS[list]])
    Come(w)
end
local function Row(w, name)
    local now = w.ns.GroupsPage.Parts().view == "now"
    for _, row in ipairs((now and w.ns.GroupsPage or w.ns.PastGroups).Parts().rows) do
        if row.shown and Plain(Read.Plain(row.name.text)):find(name, 1, true) == 1 then return row end
    end
    error("no such row: " .. name .. " in\n" .. (now and Now(w) or List(w)))
end
local function Pick(w, name)
    w.click(Row(w, name))
    Come(w)
end
-- A click on a group opens it; the way back from there.
local function Back(w)
    w.click(w.ns.PastGroups.Parts().plate)
    Come(w)
end
-- Who stands side by side: "Odoba: himself, Grimtusk: as he is, Zulgar: 8 with 2 pieces": the number of the race; and how
-- far each is from the middle, how many steps behind.
local function Party(w)
    Come(w)
    local list = {}
    for i, its in ipairs(w.ns.Party.Parts().cast) do
        local model = its.actor.model
        local how = its.its.me and "himself" or model.of and "as he is" or model.extra and "a stand-in"
            .. (its.actor.wears[1] and " in something" or "") .. (model.extra ~= its.its.extra and ", another one" or "")
            or ("%s with %d pieces"):format(model.race or "his own race", #(its.actor.wears or {}))
        if model.of and model.of ~= its.its.name then how = "another one" end
        if its.actor.sheathed ~= "back" and not model.extra then how = how .. ", armed" end
        if not (its.there and its.actor.shown) then how = how .. ", not there" end
        list[i] = its.its.name:match("^%S+") .. ": " .. how
    end
    return table.concat(list, ", ")
end
local function Spots(w)
    local list = {}
    for i, its in ipairs(w.ns.Party.Parts().cast) do list[i] = ("%g/%g"):format(its.aside, its.back) end
    return table.concat(list, " ")
end


------------------------------------------------------------------ nobody yet

do
    local net, odoba = Guild()
    Open(odoba, "past")
    same(List(odoba), "No groups yet | Everyone you queue with from now on shows up here, | with your record together.", "no groups")
    same(Stage(odoba), "", "himself on the stage, and nothing to tell of him")
    Stands(odoba, "no groups")
    Open(odoba, "players")
    same(List(odoba), "No players yet | Everyone you queue with from now on shows up here, | with your record together.", "no players")
    Stands(odoba, "no players")
    -- Alone is no group: to compare with there has to be one.
    Played(odoba, 5000, 489, "won")
    odoba.ns.Changed()
    Open(odoba, "past")
    same(List(odoba):match("^[^|]+"), "No groups yet ", "nor are the games he queued for alone")
    -- The window opens on the first list.
    odoba.ns.Toggle()
    odoba.ns.Toggle()
    odoba.ns.Page("groups")
    same(odoba.ns.GroupsPage.Parts().view, "now", "opened again: the first list")
    Fine(net, "nobody yet")
end

------------------------------------------------------------------ the groups he has queued with

local function History(w)
    Played(w, 9 * DAY, 529, "won", "Grimtusk Skarn")
    Played(w, 9 * DAY - 2000, 529, "lost", "Grimtusk Skarn")
    Played(w, 8 * DAY, 489, "won", "Drozz")
    Played(w, 3 * DAY, 489, "won")
    Played(w, 3 * DAY - 2000, 30, "lost")
    Played(w, 3 * DAY - 4000, 489, "won")
    Played(w, 2 * DAY, 489, "won", "Grimtusk Zulgar Velka")
    Played(w, 2 * DAY - 1200, 489, "won", "Grimtusk Zulgar Velka")
    Played(w, 7200, 529, "lost", "Grimtusk Zulgar Velka", { 1, 12000, 40000 })
    Played(w, 3600, 529, "won", "Grimtusk Zulgar Velka")
    Played(w, 1800, 529, "won", "Grimtusk Zulgar Velka")
    w.ns.Changed()
end

do
    local net, odoba, grim, zul = Guild(function(_, w) History(w) end)
    Open(odoba, "past")
    same(List(odoba), "Record, [Last game]\nGrimtusk, Velka, Zulgar | 4–1 | 30 min ago | [Invite 3] ›*\nDrozz | 1–0 | 8 "
        .. "days ago ›\nGrimtusk, Skarn | 1–1 | 9 days ago | [Invite 1] ›\nAlone | 2–1 | 3 days ago", "the groups, the latest first, alone last")
    Stands(odoba, "past groups")
    shape.Add("past groups", odoba)
    -- The latest stands there: himself and those who can be shown side by side, in the place of who can not the class's emblem.
    same(Stage(odoba), "Odoba 8, Grimtusk 9 5–2, Velka (an emblem) 4–1, Zulgar 1 4–1 | Together 4–1 | Win streak 2 | Warsong 2–0 | "
        .. "Arathi 2–1", "on the stage: each with their record, the group's own, in a row, by battleground")
    same(Party(odoba), "Odoba: himself, Grimtusk: his own race with 3 pieces, Zulgar: 8 with 3 pieces", "who stands there, how")
    same(Spots(odoba), "-80/0 80/0 164/1", "where")
    same(odoba.ns.GroupsPage.Stage().place, "bg:529", "before the battleground they were in most")
    same(Tip(odoba, Row(odoba, "Grimtusk, Velka")), "Grimtusk, Velka, Zulgar | Online: Grimtusk, Velka, Zulgar | Last "
        .. "game: Today, 7:30 PM | Click: everyone in it, to invite or whisper them one by one",
        "under the pointer: by their whole names, who is online, when")
    same(Tip(odoba, Row(odoba, "Grimtusk, Velka").chip), "Invite 3 | Grimtusk, Velka, Zulgar | Click: invite all of them",
        "the button's")
    same(Tip(odoba, odoba.ns.PastGroups.Parts().heads.record), "Record | Battlegrounds you won and lost together. Sorted by it, the "
        .. "most wins come first. | Click: sort by it", "a head's")
    same(Tip(odoba, odoba.ns.PastGroups.Parts().heads.last), "Last game | When you last played together.", "the one it goes by")
    odoba.click(odoba.ns.PastGroups.Parts().heads.record)
    same(List(odoba), "[Record], Last game\nGrimtusk, Velka, Zulgar | 4–1 | 30 min ago | [Invite 3] ›*\nDrozz | 1–0 | 8 "
        .. "days ago ›\nGrimtusk, Skarn | 1–1 | 9 days ago | [Invite 1] ›\nAlone | 2–1 | 3 days ago",
        "sorted by the record: the wins, then the losses")

    -- A click opens a group: who was in it, and how to get hold of each. Whether one who is of none of his lists is online
    -- nobody knows, so his buttons are there, but none is lit, and none is for the group.
    Pick(odoba, "Drozz")
    same(List(odoba), "Back | Group of 2, Last game 8 days ago | Your games\nDrozz | 1–0 | 8 days ago | Invite", "a click opens it")
    same(Stage(odoba), "Odoba 8, Drozz (an emblem) 1–0 | Together in Warsong 1–0", "one battleground: named beside the record, in no "
        .. "line of its own")
    Stands(odoba, "one stranger")
    Back(odoba)
    same(List(odoba):match("\n(Drozz[^\n]+)"), "Drozz | 1–0 | 8 days ago ›*", "and back: still picked")
    -- One of his own guild and friends, and one who is not online.
    Pick(odoba, "Grimtusk, Skarn")
    same(List(odoba), "Back | Group of 3, Last game 9 days ago | [Invite 1] | Your games\n9 Grimtusk, Online | 5–2 | "
        .. "30 min ago | [Invite]\nSkarn, Offline | 1–1 | 9 days ago",
        "whoever is there can be invited; who is not has no button; the record with each over all their games")
    same(Stage(odoba), "Odoba 8, Grimtusk 9 5–2, Skarn (an emblem) 1–1 | Together in Arathi 1–1", "all of it on the stage")
    Stands(odoba, "a group opened")
    shape.Add("a group opened", odoba)
    -- A click on one of them: that one alone on the stage; once more: all of them again.
    Pick(odoba, "Grimtusk")
    same(List(odoba):match("\n(9 Grimtusk[^\n]+)"), "9 Grimtusk, Online | 5–2 | 30 min ago | [Invite]*", "one of it picked")
    same(Stage(odoba), "Grimtusk 9 Centurion | Together 5–2 | Warsong 2–0 | Arathi 3–2 | Killing blows a game 2.7 | "
        .. "Damage a game 18,857 | Healing a game 5,714 | Whisper", "by himself, with what writes to him")
    Stands(odoba, "one of a group opened")
    -- Who stands there can be written to.
    same(Tip(odoba, odoba.ns.GroupCaption.Parts().contact.write), "Grimtusk | Click: write to them", "the button's")
    odoba.click(odoba.ns.GroupCaption.Parts().contact.write)
    same(odoba.chat[#odoba.chat], "opened: /w Grimtusk Madeup: ", "a whisper begun")
    Pick(odoba, "Grimtusk")
    same(Stage(odoba):match("^[^|]+"), "Odoba 8, Grimtusk 9 5–2, Skarn (an emblem) 1–1 ", "clicked again: all of them")
    same(odoba.ns.GroupCaption.Parts().contact.write.shown, false, "several of them: no button for one")
    -- Their games: the page History with nothing else; and back here the group is open still.
    odoba.click(odoba.ns.PastGroups.Parts().games)
    Come(odoba)
    same(Read.Tabs(odoba), "History", "the way to their games")
    local whole = Plain(Read.Whole(odoba))
    same(whole:gsub("== [^\n]+\n", ""):gsub(": [^\n]+", ""), "Arathi Lost, 8:33 PM\nArathi Won, 8:00 PM", "the two they played together")
    odoba.ns.Page("groups")
    Come(odoba)
    check(List(odoba):find("^Back | Group of 3") ~= nil, "back on the page: still open: " .. List(odoba))
    Back(odoba)
    -- He himself, alone.
    Pick(odoba, "Alone")
    same(Stage(odoba), "Odoba 8 Legionnaire | Alone 2–1 | Warsong 2–0 | Alterac 0–1", "alone: himself and his own")
    same(Tip(odoba, Row(odoba, "Alone")), "Alone | The battlegrounds you queued for alone | Last game: Monday, December 14", "and what it is")
    Stands(odoba, "alone")
    -- What is picked stays so while he looks at another list, and is forgotten as the window closes.
    Open(odoba, "players")
    Open(odoba, "past")
    same(List(odoba):match("\n(Alone[^\n]+)"), "Alone | 2–1 | 3 days ago*", "still picked")
    -- While a group is open the way out of it stands in the place of the three lists. Closed and opened, the window has none
    -- open.
    Pick(odoba, "Drozz")
    same(odoba.ns.GroupsPage.Parts().views.choices[1]:IsVisible(), false, "the way back alone")
    odoba.ns.Toggle()
    odoba.ns.Toggle()
    odoba.ns.Page("groups")
    Open(odoba, "past")
    check(List(odoba):find("%[Last game%]\nGrimtusk, Velka, Zulgar [^\n]+%*\n") ~= nil, "opened again: the first, the latest first: " .. List(odoba))

    -- A click invites those of it who are online: each row about them says so; in his group they need none.
    Come(odoba)
    local before = #odoba.sounds
    odoba.click(Row(odoba, "Grimtusk, Velka").chip)
    same(table.concat(odoba.invited, ", ") .. " " .. #odoba.sounds - before, "Grimtusk, Velka, Zulgar 1", "three invites and a sound")
    same(List(odoba):match("\n(Grimtusk, V[^\n]+)"), "Grimtusk, Velka, Zulgar | 4–1 | 30 min ago | (Invited) ›*", "said so")
    same(List(odoba):match("\n(Grimtusk, S[^\n]+)"), "Grimtusk, Skarn | 1–1 | 9 days ago | (Invited) ›", "in the other group too")
    net.group({ odoba, grim, zul })
    Pass(net, 32)
    same(List(odoba):match("\n(Grimtusk, V[^\n]+)"), "Grimtusk, Velka, Zulgar | 4–1 | 30 min ago | [Invite 1] ›*", "two came: the third")
    -- In one group now the two of them are seen as the game has them, their weapons put away.
    same(Party(odoba), "Odoba: himself, Grimtusk: as he is, Zulgar: as he is", "as they are")
    odoba.joins({ { name = "Grimtusk Madeup", class = "ROGUE" }, { name = "Zulgar Madeup", class = "SHAMAN" },
        { name = "Velka Madeup", class = "PRIEST" } }, true)
    Pass(net, 2)
    same(List(odoba):match("\n(Grimtusk, V[^\n]+)"), "Grimtusk, Velka, Zulgar | 4–1 | 30 min ago | Your group ›*", "all of it with him")
    same(Party(odoba), "Odoba: himself, Grimtusk: as he is, Velka: as he is, Zulgar: as he is", "all four as they are")
    Stands(odoba, "his group is one from before")
    odoba.game.far = { ["Velka Madeup"] = true, ["Zulgar Madeup"] = true }
    odoba.ns.Redraw()
    Come(odoba)
    same(Party(odoba), "Odoba: himself, Grimtusk: as he is, Zulgar: 8 with 3 pieces", "out of view: by his own model, or his emblem")
    Stands(odoba, "two of them far away")
    odoba.game.far = nil
    -- Who does not lead suggests them to who does.
    odoba.joins({ { name = "Grimtusk Madeup", class = "ROGUE", lead = true } }, false)
    Pass(net, 32)
    same(List(odoba):match("\n(Grimtusk, V[^\n]+)"), "Grimtusk, Velka, Zulgar | 4–1 | 31 min ago | [Suggest 2] ›*", "suggested to who leads")
    same(Tip(odoba, Row(odoba, "Grimtusk, Velka").chip), "Suggest 2 | Velka, Zulgar | Click: suggest all of them to your group's leader", "said so")
    Fine(net, "past groups")
end

-- A large group: five of them stand there, all of them by name under that; more than a party holds are invited by turns.
do
    local names = "Grimtusk Zulgar Mortis Velka Skarn Drozz Kazgar Hexla Moktar"
    local net, odoba = Guild(function(net, w)
        for _, name in ipairs({ "Kazgar", "Hexla", "Moktar" }) do net.add(name, { total = 3000, class = "HUNTER", raceID = 2, worn = GEAR }) end
        Played(w, 5000, 489, "won", names)
        Played(w, 3000, 489, "won", names)
        Played(w, 1000, 529, "lost", names)
        w.ns.Changed()
    end)
    Open(odoba, "past")
    same(List(odoba), "Record, [Last game]\nDrozz, Grimtusk, Hexla, Kazgar, Moktar, Mortis, Skarn, Velka, Zulgar | 2–1 | "
        .. "16 min ago | [Invite 7] ›*", "everyone in two lines, and how many can come")
    same(Stage(odoba), "Together 2–1 | Warsong 2–0 | Arathi 0–1", "their names are in the list beside it")
    same(Party(odoba), "Odoba: himself, Grimtusk: his own race with 3 pieces, Hexla: his own race with 3 pieces, "
        .. "Kazgar: his own race with 3 pieces, Moktar: his own race with 3 pieces", "five of them")
    same(Spots(odoba), "0/0 -152/0 152/0 -76/1 76/1", "he himself in the middle, the others to both sides, each a step back")
    Stands(odoba, "a large group from before")
    shape.Add("a large group from before", odoba)
    odoba.click(Row(odoba, "Drozz").chip)
    same(#odoba.invited, 4, "a party holds five: four of them at once")
    same(List(odoba):match("| ([^|]+)%*$"), "(Invited) ›", "no more until they have come, or not")
    Fine(net, "a large group from before")
end

------------------------------------------------------------------ everyone who was in one of them

do
    local net, odoba, grim, zul, mortis = Guild(function(net, w)
        History(w)
        Played(w, 900, 489, "won", "Mortis Skarn", { 2, 0, 0 })
        w.ns.Changed()
        net.friends(w, net.add("Ashka", { total = 4000, class = "DRUID", raceID = 6, worn = GEAR }, false))
        Played(w, 700, 489, "lost", "Ashka", { 0, 500, 60500 })
        w.ns.Changed()
    end)
    Open(odoba, "players")
    same(List(odoba), "Record, [Last game]\n4 Ashka, Online | 0–1 | 11 min ago | [Invite]*\nSkarn, Offline | 2–1 | "
        .. "15 min ago\nMortis, Online | 1–0 | 15 min ago | [Invite]\n9 Grimtusk, Online | 5–2 | 30 min ago | [Invite]\n"
        .. "1 Zulgar, Online | 4–1 | 30 min ago | [Invite]\nVelka, Online | 4–1 | 30 min ago | [Invite]\nDrozz | 1–0 | "
        .. "8 days ago | Invite",
        "each by rank and name, the latest first; not lit where nobody knows whether he is online; none for who is not")
    Stands(odoba, "players")
    shape.Add("players", odoba)
    same(Stage(odoba), "Ashka 4 Senior Sergeant | Together in Warsong 0–1 | Damage a game 500 | Healing a game 60,500 | "
        .. "Whisper", "who is picked: the rank, the record, what he does in a game")
    same(Party(odoba) .. "|" .. tostring(odoba.ns.GroupsPage.Stage().none) .. "|" .. odoba.ns.GroupsPage.Stage().who.race, "|nil|6",
        "one by himself stands there as on the page Guild")
    Pick(odoba, "Grimtusk")
    same(Stage(odoba), "Grimtusk 9 Centurion | Together 5–2 | Warsong 2–0 | Arathi 3–2 | Killing blows a game 2.7 | "
        .. "Damage a game 18,857 | Healing a game 5,714 | Whisper", "over all his games with him")
    same(Tip(odoba, Row(odoba, "Grimtusk")), "Grimtusk | Orc Rogue | Rank: 9 Centurion | Together: 5–2 | Last game: Today, 7:30 PM | "
        .. "Right-click: whisper or invite", "under the pointer")
    same(Tip(odoba, Row(odoba, "Grimtusk").contact.join), "Grimtusk | Click: invite them to your group", "the button's")
    Stands(odoba, "one of the players")
    shape.Add("one of the players", odoba)
    odoba.click(odoba.ns.PastGroups.Parts().heads.record)
    same(List(odoba):gsub(" |[^\n]*", ""), "[Record], Last game\n9 Grimtusk, Online\n1 Zulgar, Online\nVelka, Online\n"
        .. "Skarn, Offline\nMortis, Online\nDrozz\n4 Ashka, Online",
        "by the record: the most wins first, of as many the fewer losses, then the latest")
    -- A stranger's button invites him all the same; on the stage he can be made a friend.
    Pick(odoba, "Drozz")
    same(Stage(odoba):match("Whisper.*"), "Whisper / + Friend", "one who is in none of his lists")
    same(Tip(odoba, odoba.ns.GroupCaption.Parts().contact.friend),
        "Drozz | Click: add them to your friends. From then on you see when they're online.", "the button's")
    Pick(odoba, "Grimtusk")
    odoba.click(Row(odoba, "Drozz").contact.join)
    same(table.concat(odoba.invited, ", "), "Drozz", "a stranger invited")
    same(List(odoba):match("\n(Drozz[^\n]+)"), "Drozz | 1–0 | 8 days ago | (Invited)", "said so")
    -- What each of them is doing: in his group, inside a battleground, in a group of another's, queued.
    net.group({ odoba, mortis })
    zul.queue(WARSONG)
    grim.queue(ARATHI, "active")
    Pass(net, 32)
    same(List(odoba):gsub("([^\n|]+)|[^\n]*| ([^|\n]+)", "%1| %2"), "[Record], Last game\n9 Grimtusk, In Arathi | "
        .. "30 min ago*\n1 Zulgar, Online | [Invite]\nVelka, Online | [Invite]\nSkarn, Offline | 15 min ago\nMortis, In "
        .. "your group | 15 min ago\nDrozz | Invite\n4 Ashka, Online | [Invite]", "each as it stands with him")
    Stands(odoba, "players, each otherwise")
    net.group({ odoba })
    net.group({ mortis })
    Pass(net, SETTLE)
    same(List(odoba):match("\n1 (Zulgar[^\n]+)"), "Zulgar, Online | 4–1 | 30 min ago | [Ask to join]",
        "alone himself: ask to join who is queued")
    same(("%g %g"):format(Row(odoba, "Zulgar").contact.join.width, Row(odoba, "Velka").contact.join.width), "76 76",
        "no wider than the others' buttons")
    odoba.click(Row(odoba, "Zulgar").contact.join)
    Pass(net, 1)
    same(List(odoba):match("\n1 (Zulgar[^\n]+)"), "Zulgar, Online | 4–1 | 30 min ago | (Asked)", "asked")
    -- A stranger made a friend: asked of the game once, and said so.
    Pick(odoba, "Drozz")
    odoba.click(odoba.ns.GroupCaption.Parts().contact.friend)
    Pass(net, 1)
    same(table.concat(odoba.befriended, ", "), "Drozz", "a stranger made a friend")
    same(Stage(odoba):match("Whisper.*"), "Whisper / (Added)", "said so")
    same(List(odoba):match("\n(Drozz[^\n]+)"), "Drozz | 1–0 | 8 days ago | Invite*", "not invited any more")
    Pick(odoba, "Grimtusk")
    -- One who asked to be forgotten stands there by name alone.
    odoba.ns.KnownPlayers.Out("Drozz Madeup")
    odoba.ns.Changed()
    Pick(odoba, "Drozz")
    same(Stage(odoba), "Drozz (an emblem) | Together in Warsong 1–0 | Whisper / (Added)", "one of whom nothing is kept but the games with him")
    Stands(odoba, "one of whom nothing is kept")
    Fine(net, "players")
end

-- As soon as one more game is over the list has it, and what was picked stays picked, in a group that changed a little too.
do
    local net, odoba = Guild(function(_, w)
        Played(w, 9000, 489, "won", "Drozz Skarn Velka Zulgar")
        Played(w, 7000, 489, "won", "Grimtusk")
        w.ns.Changed()
    end)
    Open(odoba, "past")
    Pick(odoba, "Drozz")
    Played(odoba, 100, 529, "won", "Mortis")
    Played(odoba, 50, 529, "lost", "Drozz Skarn Velka Mortis")
    odoba.ns.Changed()
    Pass(net, 1)
    same(List(odoba), "Back | Group of 5, Last game 1 min ago | [Invite 2] | Your games\nDrozz | 1–1 | 1 min ago "
        .. "| Invite\nMortis, Online | 1–1 | 1 min ago | [Invite]\nSkarn, Offline | 1–1 | 1 min ago\nVelka, Online | 1–1 | "
        .. "1 min ago | [Invite]",
        "one of four is another: the same group, still picked, with who was in it last")
    Fine(net, "a group that changed")
end

------------------------------------------------------------------ on the stage

-- The game may show nobody of another race, or tell nothing of where a point is: then the emblems stand there, or nobody.
do
    local net, odoba = Guild(function(_, w) History(w) end)
    odoba.game.figure.races = "none"
    Open(odoba, "past")
    for _ = 1, 40 do
        odoba.pass(0.2)
        Come(odoba)
    end
    same(Stage(odoba):match("^[^|]+"), "Odoba 8, Grimtusk 9 5–2, Velka (an emblem) 4–1, Zulgar 1 4–1 ",
        "a game that shows no other race: his emblem")
    same(Party(odoba), "Odoba: himself, Grimtusk: his own race with 3 pieces, Zulgar: a stand-in", "the others stand there")
    Stands(odoba, "no other race")
    Fine(net, "no other race")

    -- One that takes no other race at all; one whose scene does not tell where a point is seen.
    net, odoba = Guild(function(_, w) History(w) end)
    odoba.game.figure.races = "error"
    Open(odoba, "past")
    same(Stage(odoba):match("^[^|]+"), "Odoba 8, Grimtusk 9 5–2, Velka (an emblem) 4–1, Zulgar 1 4–1 ",
        "a game that takes no other race: his emblem")
    same(Party(odoba), "Odoba: himself, Grimtusk: his own race with 3 pieces, Zulgar: a stand-in", "the others stand there all the same")
    Stands(odoba, "no other race taken")
    Fine(net, "no other race taken")
    net, odoba = Guild(function(_, w) History(w) end)
    odoba.game.figure.mute = true
    Open(odoba, "past")
    same(Party(odoba), "Odoba: himself, Grimtusk: his own race with 3 pieces, Zulgar: 8 with 3 pieces", "a scene that tells no places")
    Fine(net, "a scene that tells no places")

    -- Something else the game refuses: the stage without them, why is kept with the log, and the words stand.
    net, odoba = Guild(function(_, w) History(w) end)
    local scene = odoba.ns.Party.Parts().scene
    scene.SetAlpha = function() error("no such thing here") end
    Open(odoba, "past")
    same(tostring(odoba.ns.Party.Parts().scene) .. " " .. tostring(scene.shown), "nil false", "nobody")
    check(tostring(odoba.ns.char.figures):find("no such thing here", 1, true) ~= nil, "why is kept with the log")
    same(Stage(odoba):match("^[^|]+"), "Odoba 8, Grimtusk 9 5–2, Velka (an emblem) 4–1, Zulgar 1 4–1 ", "and the words stand all the same")
    Pick(odoba, "Drozz")
    Open(odoba, "now")
    Fine(net, "no scene")
end

-- Nobody is made anew while nothing about them has changed; whoever puts something else on is.
do
    local net, odoba, grim = Guild(function(_, w) History(w) end)
    net.group({ odoba, grim })
    Pass(net, SETTLE)
    same(Stage(odoba), "Odoba 8, Grimtusk 9 5–2 | Your group", "his group, up for nothing")
    same(Party(odoba) .. " " .. Spots(odoba), "Odoba: himself, Grimtusk: as he is -92/0 92/0", "both as they are")
    local function Times()
        local times = 0
        for _, its in ipairs(odoba.ns.Party.Parts().cast) do times = times + its.actor.times end
        return times
    end
    local before = Times()
    for _ = 1, 3 do odoba.ns.Redraw() end
    Pass(net, 25)
    same(Times() - before, 0, "drawn again: the same models")
    odoba.fire("UNIT_MODEL_CHANGED", "party1")
    Come(odoba)
    same(Times() - before, 2, "one put something on: made anew")
    odoba.fire("UNIT_MODEL_CHANGED", "party4")
    odoba.fire("UNIT_MODEL_CHANGED", "nameplate3")
    same(Times() - before, 2, "somebody else did: not")
    -- On another page he stands alone again.
    odoba.ns.Page("summary")
    Come(odoba)
    same(odoba.ns.Party.Parts().scene.shown, false, "on the Summary he is by himself")
    odoba.ns.Page("groups")
    Come(odoba)
    same(odoba.ns.Party.Parts().scene.shown == true and Party(odoba), "Odoba: himself, Grimtusk: as he is", "back with him")
    Fine(net, "made once")
end

-- Whoever heals: the role the game has him down for, or what he did last; in the group and in a group from before.
do
    local net, odoba = Guild(function(_, w)
        History(w)
        w.ns.KnownPlayers.Keep("Velka Madeup", nil, { heals = true })
    end)
    odoba.joins({ { name = "Velka Madeup", class = "PRIEST" }, { name = "Zulgar Madeup", class = "SHAMAN", role = "HEALER" } }, true)
    Pass(net, SETTLE)
    same(Stage(odoba), "Odoba 8, Velka + 4–1, Zulgar 1 + 4–1 | Your group 4–1", "both heal; three of the four from before: that group")
    same(Tip(odoba, odoba.ns.GroupCaption.Parts().labels[3].over), "Zulgar | Troll Shaman | Rank: 1 Scout | Role: Healer | Together: 4–1 | "
        .. "Last game: Today, 7:30 PM", "said under the pointer")
    Stands(odoba, "two who heal")
    Open(odoba, "past")
    same(Stage(odoba):match("^[^|]+"), "Odoba 8, Grimtusk 9 5–2, Velka + 4–1, Zulgar 1 + 4–1 ", "in the group from before too")
    Fine(net, "who heals")
end

------------------------------------------------------------------ a row of the first list clicked

do
    local net, odoba, grim, zul, mortis = Guild(function(net, w)
        History(w)
        net.add("Kazgar", { total = 3000, class = "HUNTER", raceID = 2, worn = GEAR })
    end)
    local kazgar = net.worlds[5]
    net.group({ grim, zul })
    for _, w in ipairs({ grim, zul }) do w.queue(WARSONG) end
    mortis.ns.Queue.Look("bg:529")
    mortis.ns.Queue.Look("bg:489")
    kazgar.queue(ALTERAC, "active")
    Pass(net, SETTLE)
    -- Velka runs no addon, but has queued with him: she is there, as she is online.
    same(Now(odoba), "Grimtusk, with Zulgar | Warsong Gulch, Queued <1 min, 2 of 10 | [Ask to join]\nMortis, Undead "
        .. "Mage | Warsong, Arathi, Looking for group, 1 of 15 | [Invite]\nVelka, Priest | In Orgrimmar, Online | Invite\n"
        .. "Kazgar | In Alterac, <1 min", "all of them")
    same(Stage(odoba), "Alone, 67% won 2–1 | In a group, 75% won 6–2", "himself, before any is clicked: how he does alone and in a group")
    Pick(odoba, "Grimtusk")
    same(Stage(odoba), "Grimtusk 9 5–2, Zulgar 1 4–1 | In queue | Warsong Gulch, 1 minute", "the group: who, and for how long")
    same(Party(odoba), "Grimtusk: his own race with 3 pieces, Zulgar: 8 with 3 pieces", "side by side")
    same(odoba.ns.GroupsPage.Stage().place, "bg:489", "before what they are up for")
    Stands(odoba, "a group clicked")
    shape.Add("a group clicked", odoba)
    Pick(odoba, "Mortis")
    same(Stage(odoba), "Mortis | Looking for group | Warsong, Arathi, 1 minute | Whisper", "one who looks for a group")
    Stands(odoba, "one who looks clicked")
    Pick(odoba, "Velka")
    same(Stage(odoba), "Velka (an emblem) | Online 4–1 | In Orgrimmar | Whisper", "one who is online: the record together")
    Pick(odoba, "Kazgar")
    same(Stage(odoba), "Kazgar 3 Sergeant | In battle | Alterac Valley, 1 minute", "one who is inside")
    Stands(odoba, "one inside clicked")
    Pick(odoba, "Kazgar")
    same(Stage(odoba):match("^[^|]+"), "Alone, 67% won 2–1 ", "clicked again: himself")
    -- Whom he had clicked on goes: he himself again.
    Pick(odoba, "Velka")
    for _, its in ipairs(odoba.game.members) do if its.name == "Velka Madeup" then its.online = false end end
    odoba.comes("Velka Madeup", true)
    odoba.fire("GUILD_ROSTER_UPDATE", false)
    Pass(net, 2)
    same(Stage(odoba):match("^[^|]+") .. tostring(odoba.ns.GroupsPage.Parts().picked), "Alone, 67% won 2–1 nil", "gone: himself")
    -- The row's button does not pick it.
    odoba.click(Row(odoba, "Mortis").chip)
    same(tostring(odoba.ns.GroupsPage.Parts().picked), "nil", "a click on the button is none on the row")
    Fine(net, "a row clicked")
end

-- One of his group the game has in view, but does not give all the same: he stands there by what is known of him, or as the
-- emblem of his class where that is too little; nobody else is another one for it, and after a while he is tried again.
do
    local net, odoba, grim, zul, mortis = Guild()
    net.group({ odoba, grim, zul, mortis })
    Pass(net, SETTLE)
    same(Party(odoba), "Odoba: himself, Grimtusk: as he is, Zulgar: as he is, Mortis: as he is", "his own group as they are")
    odoba.game.figure.refuses = "Mortis Madeup"
    odoba.fire("UNIT_MODEL_CHANGED", "party3")
    Come(odoba)
    Pass(net, 1)
    same(Party(odoba), "Odoba: himself, Grimtusk: as he is, Zulgar: as he is, Mortis: a stand-in", "one of whom no gear is known")
    same(Stage(odoba), "Odoba 8, Grimtusk 9, Zulgar 1, Mortis | Your group", "nothing else is another one for it")
    Stands(odoba, "one the game does not give")
    odoba.game.figure.refuses = "Zulgar Madeup"
    Pass(net, 61)
    odoba.ns.Redraw()
    Come(odoba)
    Pass(net, 1)
    same(Party(odoba), "Odoba: himself, Grimtusk: as he is, Zulgar: 8 with 3 pieces, Mortis: as he is",
        "another one in his gear, and the first one is there again")
    check(odoba.ns.Figure.Can(8, 2), "those of another race can still be shown")
    Fine(net, "not given")
end

-- Whom the game tells to be online is looked up once for a drawing, not for each of them: with many it would take long.
do
    local net, odoba = Guild(function(_, w)
        for i = 1, 24 do
            table.insert(w.game.members, { name = "Comrade" .. i .. " Madeup", class = "MAGE", online = true, level = 60,
                guid = "Player-7-" .. i })
        end
    end)
    local asked, before = 0, odoba.env.C_FriendList.GetNumFriends
    odoba.env.C_FriendList.GetNumFriends = function()
        asked = asked + 1
        return before()
    end
    local function Drawing(many)
        odoba.game.social = {}
        for i = 1, many do
            odoba.game.social[i] = { guid = "Party-" .. i, queue = WARSONG, members = { "Player-7-" .. i } }
        end
        odoba.fire("SOCIAL_QUEUE_UPDATE")
        Pass(net, 1)
        asked = 0
        odoba.ns.Redraw()
        return asked
    end
    local two, all = Drawing(2), Drawing(24)
    check(#odoba.ns.GroupsPage.Parts().rows >= 8, "the list is full")
    same(all, two, "as often for twenty-four as for two")
    -- A group from before, of ten, one of whom is nobody's any more.
    local names = {}
    for i = 1, 10 do names[i] = "Comrade" .. i end
    Played(odoba, 5000, 489, "won", table.concat(names, " "))
    Played(odoba, 9000, 489, "won", "Drozz Ulgra")
    odoba.ns.Changed()
    Open(odoba, "past")
    asked = 0
    odoba.ns.Redraw()
    check(asked <= two + 4, "nor for each of a group from before: " .. asked .. " times")
    Fine(net, "looked up once")
end

-- Of a group of others only who leads it is known: how many more there are; and more than five in no battleground.
do
    local net, odoba, grim = Guild(function(_, w) History(w) end)
    local with = {}
    for i, name in ipairs({ "Drozz", "Ulgra", "Ashka", "Brugg", "Gorm", "Borgul", "Thrallin" }) do
        with[i] = { name = name .. " Madeup", class = "MAGE" }
    end
    grim.joins({ with[1], with[2] }, true)
    Pass(net, SETTLE)
    Pick(odoba, "Grimtusk")
    same(Stage(odoba), "Grimtusk 9 Centurion, 2 more | Group of 3 5–2 | In Orgrimmar", "one of three known: how many more")
    Stands(odoba, "one of three known")
    grim.joins(with, true, true)
    grim.queue(ARATHI)
    Pass(net, SETTLE)
    same(Stage(odoba), "In queue 5–2 | Arathi Basin, 1 minute | List: Grimtusk 5–2, 7 more", "one of eight known")
    Stands(odoba, "one of eight known")
    grim.leaves()
    Pass(net, SETTLE)
    same(Stage(odoba), "Group of 8 5–2 | In Orgrimmar | List: Grimtusk 5–2, 7 more", "up for nothing")
    Stands(odoba, "one of eight known, up for nothing")
    Fine(net, "a group of others")
end

------------------------------------------------------------------ the line in the guild's chat, and who whispers "inv"

do
    local net, odoba, grim, zul, mortis = Guild()
    local say = odoba.ns.GroupsPage.Parts().say
    odoba.click(odoba.ns.GroupsPage.Parts().tiles[2])
    same(odoba.ns.Queue.Words(), "Up for Arathi Basin. Anyone else? Whisper me \"inv\".", "alone")
    net.group({ odoba, grim, zul, mortis })
    Pass(net, 2)
    same(odoba.ns.Queue.Words(), "Up for Arathi Basin with Grimtusk, Zulgar and Mortis. Room for 11 more, whisper me \"inv\".",
        "with whom of the guild")
    grim.ns.Page("groups")
    grim.click(grim.ns.GroupsPage.Parts().tiles[2])
    same(grim.ns.Queue.Words():match("with.*"), "with Odoba, Zulgar and Mortis. Room for 11 more, whisper Odoba Madeup \"inv\".",
        "one who does not lead: whom to whisper")
    -- A stranger of the group is counted; more than three of the guild too.
    odoba.joins({ { name = "Drozz Madeup", class = "MAGE" }, { name = "Grimtusk Madeup", class = "ROGUE" } }, true)
    Pass(net, 2)
    same(odoba.ns.Queue.Words(), "Up for Arathi Basin with Grimtusk and 1 more. Room for 12 more, whisper me \"inv\".", "a stranger counted")
    odoba.joins({ { name = "Drozz Madeup", class = "MAGE" } }, true)
    Pass(net, 2)
    same(odoba.ns.Queue.Words(), "Up for Arathi Basin, 2 of us. Room for 13 more, whisper me \"inv\".", "nobody of the guild: how many")
    odoba.joins({ { name = "Velka Madeup", class = "PRIEST" }, { name = "Grimtusk Madeup", class = "ROGUE" },
        { name = "Zulgar Madeup", class = "SHAMAN" }, { name = "Mortis Madeup", class = "MAGE" } }, true)
    odoba.ns.KnownPlayers.Keep("Zulgar Madeup", nil, {}, true)
    odoba.ns.KnownPlayers.Out("Zulgar Madeup")
    Pass(net, 2)
    same(odoba.ns.Queue.Words(), "Up for Arathi Basin with Velka, Grimtusk, Mortis and 1 more. Room for 10 more, whisper me \"inv\".",
        "one who asked to be forgotten is not named")
    odoba.click(say)
    same(odoba.told[1][1], "Up for Arathi Basin with Velka, Grimtusk, Mortis and 1 more. Room for 10 more, whisper me \"inv\".", "said")
    -- A group that is full has nothing to tell.
    local many = {}
    for i = 1, 14 do many[i] = { name = ("Mate%s Madeup"):format(("a"):rep(i)), class = "MAGE" } end
    odoba.joins(many, true, true)
    Pass(net, 70)
    same(say.shown, false, "fifteen of fifteen: nothing to tell")
    Fine(net, "what the line says")
end

-- Names as long as they may be, in letters of two bytes each: the line stays as short as the game takes it.
do
    local net, odoba = Guild(function(net)
        for _, name in ipairs({ "Ääääääääääää", "Öööööööööööö", "Üüüüüüüüüüüü" }) do
            net.add(name, { class = "MAGE", surname = "Shadowmoonvalley", total = 1000 })
            net.add(name, { class = "MAGE", surname = "Moonshadowvalley", total = 1000 })
        end
    end)
    local with = {}
    for i = 5, 10 do with[i - 4] = { name = net.worlds[i].full, class = "MAGE", lead = i == 5 } end
    odoba.joins(with, false, true)
    for _, field in ipairs({ WARSONG, ARATHI, "Darkspear Islands" }) do odoba.queue(field, nil, nil, true) end
    Pass(net, 2)
    same(odoba.ns.Queue.Words(), "Queued for Warsong Gulch, Arathi Basin and Darkspear Islands, 7 of us. Room for 8 more, whisper "
        .. net.worlds[5].full .. " \"inv\".", "in place of the names how many they are")
    Fine(net, "a long line")
end

-- Who whispers "inv" after it asks to join: a card with Invite, and on the page first of all, until he is invited.
do
    local net, odoba = Guild(function(net, w)
        net.friends(w, net.add("Ashka", { total = 4000, class = "DRUID", raceID = 6 }, false))
    end)
    local say = odoba.ns.GroupsPage.Parts().say
    odoba.whispers("inv", "Velka Madeup", "Player-7-Velka")
    Pass(net, 1)
    same(Alert(odoba), "none", "before he has told the guild it is a whisper like any other")
    odoba.click(odoba.ns.GroupsPage.Parts().tiles[1])
    odoba.click(say)
    Pass(net, 1)
    for _, words in ipairs({ "what's up", "invalid", "inv me to that", "" }) do odoba.whispers(words, "Velka Madeup", "Player-7-Velka") end
    odoba.whispers("inv", "Drozz Madeup", "Player-7-Drozz")
    Pass(net, 1)
    same(Alert(odoba), "none", "other words, and a stranger's")
    odoba.whispers("Inv!", "Velka Madeup", "Player-7-Velka")
    Pass(net, 1)
    same(Alert(odoba), "Velka | asks to join your group | [Invite]", "one of the guild asks")
    same(Now(odoba):match("^[^\n]+"), "Velka, Priest | Asks to join | [Invite]", "and is the first on the page")
    Pick(odoba, "Velka")
    same(Stage(odoba), "Velka (an emblem) | Asks to join | Whisper", "clicked")
    same(Tip(odoba, Row(odoba, "Velka").chip), "Velka | Priest | Level: 60 | They want to join your group. | Click: invite them to "
        .. "your group", "under the pointer")
    Stands(odoba, "one asks to join")
    shape.Add("one asks to join", odoba)
    odoba.whispers("  invite ", "Ashka Madeup", net.worlds[5].game.guid)
    Pass(net, 40)
    same(Now(odoba):match("^[^\n]+\n[^\n]+"), "Velka, Priest | Asks to join | [Invite]\nAshka, Tauren Druid | Asks to "
        .. "join | [Invite]", "a friend too, after her")
    odoba.click(Row(odoba, "Velka").chip)
    same(odoba.invited[1], "Velka", "invited")
    Pass(net, 1)
    same(Now(odoba):match("^[^\n]+"), "Ashka, Tauren Druid | Asks to join | [Invite]", "asks no more")
    Pass(net, 610)
    check(not Now(odoba):find("Asks to join", 1, true), "ten minutes later it is over: " .. Now(odoba))
    Pass(net, 300)
    odoba.whispers("inv", "Velka Madeup", "Player-7-Velka")
    Pass(net, 1)
    check(not Now(odoba):find("Asks to join", 1, true), "fifteen minutes after the line it is a whisper like any other")
    Fine(net, "who whispers inv")
end

-- A guild whose chat is one with Discord's: the game lets no addon write there. The line stands in the chat's own field.
do
    local net, odoba = Guild(function(_, w) w.game.linked = true end)
    local say = odoba.ns.GroupsPage.Parts().say
    odoba.click(odoba.ns.GroupsPage.Parts().tiles[1])
    odoba.click(say)
    Pass(net, 2)
    same(#odoba.told .. " " .. tostring(odoba.chat[#odoba.chat]), "0 opened: /g Up for Warsong Gulch. Anyone else? Whisper me \"inv\".",
        "in the field, for his Enter")
    same(#odoba.blocked, 1, "tried once")
    Pass(net, 65)
    odoba.chat = {}
    same(Tip(odoba, say):match("| ([^|]+) |"), "Click: put this in your chat box, Enter sends it", "from now on the button says so")
    odoba.click(say)
    same(tostring(odoba.chat[#odoba.chat]), "opened: /g Up for Warsong Gulch. Anyone else? Whisper me \"inv\".", "at once this time")
    same(#odoba.blocked, 1, "and not tried again")
    Fine(net, "a guild on Discord")
end

------------------------------------------------------------------ random play

-- Random histories with a few others, some of the guild and online, some not, some of no list, some with him in his group:
-- each row has the record and the button it should, reckoned here from the log anew; and nothing is out of its place.
do
    local PEOPLE = { "Grimtusk", "Zulgar", "Mortis", "Velka", "Skarn", "Drozz", "Ulgra", "Kazgar", "Hexla", "Moktar", "Brugg", "Gorm" }
    local seed = 12345 + 7919 * (tonumber(arg[4]) or 0)
    local function Random(n)
        seed = (seed * 1103515245 + 12345) % 2147483648
        return seed // 65536 % n + 1
    end
    local FIELDS = { 489, 529, 30, 2997 }
    local function Play()
        local net, odoba, grim, zul, mortis = Guild(function(net) net.add("Kazgar", { total = 5000, class = "HUNTER", raceID = 2, worn = GEAR }) end)
        local games = {}
        for i = 1, 5 + Random(25) do
            local with, had = {}, {}
            for _ = 1, Random(4) == 1 and 0 or Random(3) == 1 and Random(12) or Random(4) do
                local name = PEOPLE[Random(#PEOPLE)]
                if not had[name] then with[#with + 1], had[name] = name, true end
            end
            local result = ({ "won", "lost", "won", "lost", "draw", "left" })[Random(6)]
            games[i] = { with = with, result = result }
            Played(odoba, 90000 - i * 2500, FIELDS[Random(4)], result, table.concat(with, " "))
        end
        odoba.ns.Changed()
        -- How it stands with the four who run the addon.
        local how = { Velka = "there", Skarn = "away" }
        for _, name in ipairs({ "Drozz", "Ulgra", "Hexla", "Moktar", "Brugg", "Gorm" }) do how[name] = "stranger" end
        local own = { odoba }
        for _, w in ipairs({ grim, zul, mortis, net.worlds[5] }) do
            how[w.short] = "there"
            local act = Random(5)
            if act == 1 then
                own[#own + 1], how[w.short] = w, "own"
            elseif act == 2 then
                w.queue(WARSONG, "active")
                how[w.short] = "inside"
            elseif act == 3 then
                net.logout(w)
                how[w.short] = "away"
            end
        end
        if own[2] then net.group(own) end
        Pass(net, SETTLE)
        -- Each one's record, reckoned from the games.
        local record, last = {}, {}
        for i, game in ipairs(games) do
            for _, name in ipairs(game.result ~= "left" and game.with or {}) do
                record[name] = record[name] or { won = 0, lost = 0 }
                record[name][game.result] = (record[name][game.result] or 0) + 1
                last[name] = i
            end
        end
        local want = {}
        for name, its in pairs(record) do
            local state = how[name]
            local HOW = { own = "In your group | ", inside = "In Warsong | ", there = "Online | [Invite]", stranger = " | Invite",
                away = "Offline | " }
            want[#want + 1] = ("%s | %s | %s"):format(name, its.won + its.lost > 0 and its.won .. "–" .. its.lost or "", HOW[state])
        end
        table.sort(want)
        local got, before = {}, math.huge
        Open(odoba, "players")
        local pane = odoba.ns.PastGroups.Parts().pane
        for page = 0, 1 do
            pane.Move(page * 420)
            for _, row in ipairs(odoba.ns.PastGroups.Parts().rows) do
                if row.shown then
                    local name = Plain(row.name.text)
                    local words = ("%s | %s | %s | %s"):format(name, Read.Record(row.record):gsub("^ ", ""),
                        row.state.shown and row.state.text or "", Read.Contact(row.contact))
                    if not got[words] then got[#got + 1], got[words] = words, true end
                end
            end
            local at = Places(odoba)
            if at.wrong[1] or at.cut[1] then
                same(table.concat(at.wrong, "; ") .. table.concat(at.cut, "; "), "", "random play: out of place")
                return false
            end
        end
        table.sort(got)
        same(table.concat(got, "\n"), table.concat(want, "\n"), "random play: everyone he has queued with")
        for _, its in ipairs(odoba.ns.PastGroups.Parts().list) do
            local at = last[its.names[1]:gsub(" Madeup", "")]
            check(at <= before, "random play: the latest first")
            before = at
        end
        -- The groups: every row's button for as many as are online in none of his ways; opened, everyone who was in it, and
        -- each of them by himself on the stage.
        Open(odoba, "past")
        pane.Move(-1000)
        local shown = {}
        for _, row in ipairs(odoba.ns.PastGroups.Parts().rows) do
            if row.shown and row.its.group then
                shown[#shown + 1] = { key = row.its.key, names = row.its.names, got = row.chip.shown and Read.Button(row.chip)
                    or row.state.shown and row.state.text or "" }
            end
        end
        local function Fits_(where)
            Come(odoba)
            local at = Places(odoba)
            if not (at.wrong[1] or at.cut[1] or odoba.ns.char.figures) then return true end
            same(table.concat(at.wrong, "; ") .. table.concat(at.cut, "; ") .. tostring(odoba.ns.char.figures), "",
                "random play: out of place on the stage: " .. where .. ": " .. Stage(odoba))
            return false
        end
        for _, its in ipairs(shown) do
            local some, all = 0, true
            for _, name in ipairs(its.names) do
                local state = how[Plain(name)]
                some, all = some + (state == "there" and 1 or 0), all and state == "own"
            end
            local button = some > 0 and (its.names[2] and "[Invite " .. some .. "]" or "[Invite]") or ""
            same(its.got, button ~= "" and button or all and "Your group" or "", "random play: a group's button")
            for _, row in ipairs(odoba.ns.PastGroups.Parts().rows) do
                if row.shown and row.its.key == its.key then
                    odoba.click(row)
                    break
                end
            end
            if not Fits_("opened") then return false end
            local parts, names = odoba.ns.PastGroups.Parts(), {}
            for n, one in ipairs(parts.list) do names[n] = one.names[1] end
            same(tostring(parts.opened) .. " " .. table.concat(names, ", "), "true " .. table.concat(its.names, ", "),
                "random play: opened, everyone who was in it")
            same(parts.all.shown and Read.Button(parts.all) or "", button, "random play: the button for all of them")
            local first = parts.rows[1]
            odoba.click(first)
            if not Fits_("one of them") then return false end
            same(Stage(odoba):match("^%S+"), first.its.names[1]:match("^%S+"), "random play: one of them alone on the stage")
            local state = how[Plain(first.its.names[1])]
            same(Read.Contact(odoba.ns.GroupCaption.Parts().contact), state == "stranger" and "Whisper / + Friend" or state ~= "away"
                and "Whisper" or "", "random play: with what writes to him")
            Back(odoba)
        end
        Fine(net, "random play")
        return C.Failed() == 0
    end
    for _ = 1, tonumber(arg[3]) or 12 do
        if not Play() then break end
    end
end

shape.Compare(same, "tests/fellows_shape.txt", arg[2] == "write")

C.Done()
