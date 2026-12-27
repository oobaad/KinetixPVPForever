-- What there is on KinetixPVPForever's pages only now and then, each of it by itself: someone on his way to the next level, all
-- the steps to a key, a run that goes on while he looks, a place none of ours, what is not enchanted, a week that is not his
-- yet, all put back as it came. Every name in it but the game's own is made up.
-- usage (from the project's folder): lua tests/corners_test.lua KinetixPVPForever [stop]
local C = dofile("tests/company.lua")("pvp corners")
local check, same, Read, World = C.check, C.same, C.Read, C.World
local Seen, Scenes = Read.Seen, dofile("tests/scenes.lua")

local function Char(w) return w.env.KinetixPVPForeverChar end
local function Fine(w, what) same(#w.errors .. " " .. #w.blocked, "0 0", "nothing red: " .. what) end
-- What is wrong with where things stand, and what was cut short.
local function Stands(w, what)
    C.Come(w)
    local at = C.Places(w)
    if at.wrong[1] then same(table.concat(at.wrong, "; "), "", "out of place: " .. what) end
    if at.cut[1] then same(table.concat(at.cut, "; "), "", "cut short: " .. what) end
end
local function Go(w, page, side, here)
    w.ns.Page(page, side, here)
    w.ns.Redraw()
    C.Come(w)
    return Seen(w)
end

------------------------------------------------------------------ on the way to the next level

-- In dungeons and raids his level stands where at the highest one that of his gear does, with what is still to go; a click on it
-- opens the Career.
do
    local w = Scenes.empty(C.addonDir, { game = { level = 27, faction = "Horde", xp = { 12000, 41000 } } })
    local at = Go(w, "summary", "pve")
    same(at.Left(), "Level 27\n12,000 / 41,000\n27\n29,000 to level 28", "at level 27, with nothing yet")
    same(at.Tips(true), "Mount / The mount your character is shown with.\nLevel 27 / Experience = 12,000 / 41,000",
        "under the pointer, at level 27")
    Stands(w, "level 27")
    at.Click("Level 27")
    same(Read.Where(w), "pve career", "a click on his level")
    Fine(w, "level 27")
    w = Scenes.runs(C.addonDir, { game = { level = 59, faction = "Horde", xp = { 198000, 209800 } } })
    at = Go(w, "summary", "pve")
    same(at.Left(), "Level 59 | item level 61\n198,000 / 209,800\n59\n11,800 to level 60", "at level 59, with all he did")
    same(at.Tips(true), "Mount / The mount your character is shown with.\nLevel 59 / Experience = 198,000 / 209,800 / Item level = 61 / "
        .. "Bosses killed = 236 / Dungeons cleared = 142", "under the pointer, at level 59")
    Stands(w, "level 59")
    Fine(w, "level 59")
end

------------------------------------------------------------------ all the steps to one key

do
    local w = Scenes.runs(C.addonDir)
    Go(w, "attune", "pve").Click("All 15 steps ›")
    local at = Seen(w)
    same(at.Left(), "Onyxia's Lair\n14 | of | 15 | steps\nBlood of the Black Dragon Champion\nAll attunements › | in Upper Blackrock Spire",
        "all the steps of one, at the left")
    same(Seen.Whole(w), "Onyxia's Lair\n1 | Blood and Thunder\n2 | Warlord's Command\n3 | Eitrigg's Wisdom\n4 | For The Horde! | Hexla\n5 "
        .. "| What the Wind Carries\n6 | The Champion of the Horde\n7 | The Testament of Rexxar | Kazgar\n8 | Oculus Illusions\n9 | "
        .. "Emberstrife\n10 | The Test of Skulls, Scryer | Mortis\n11 | The Test of Skulls, Somnus\n12 | The Test of Skulls, Chronalis\n13 | "
        .. "The Test of Skulls, Axtroz | Zulgar\n14 | Ascension...\n15 | Blood of the Black Dragon Champion | Grimtusk\nWho has it\nVelka",
        "its steps, who is at each of them, and who has it")
    same(Seen.Tips(w), "Blood and Thunder / Where = Badlands / Done\nWarlord's Command / Where = Lower Blackrock Spire / Done / Click: "
        .. "its page\nEitrigg's Wisdom / Where = Orgrimmar / Done\nFor The Horde! / Where = Upper Blackrock Spire / Done / Click: its page\n"
        .. "On this step / Hexla Shadowbrew = Online\nWhat the Wind Carries / Where = Orgrimmar / Done\nThe Champion of the Horde / Where = "
        .. "Desolace / Done\nThe Testament of Rexxar / Where = Western Plaguelands / Done\nOn this step / Kazgar Skullsplitter\nOculus "
        .. "Illusions / Where = Blackrock Spire / Done\nEmberstrife / Where = Dustwallow Marsh / Done\nThe Test of Skulls, Scryer / Where = "
        .. "Winterspring / Done\nOn this step / Mortis Graves\nThe Test of Skulls, Somnus / Where = Swamp of Sorrows / Done\nThe Test of "
        .. "Skulls, Chronalis / Where = Tanaris / Done\nThe Test of Skulls, Axtroz / Where = Wetlands / Done\nOn this step / Zulgar "
        .. "Plainstrider = Online\nAscension... / Where = Desolace / Done\nBlood of the Black Dragon Champion / Where = Upper Blackrock "
        .. "Spire / In your quest log / Click: its page\nOn this step / Grimtusk Ironjaw = Online\nVelka Stormhoof / Tauren Shaman / Guild / "
        .. "Item level = 63 / Plays = healer or damage / Onyxia's Lair = 1 of 1 / The Barrow Deeps = 8 of 9 / Attunements: Onyxia, UBRS, "
        .. "Scholomance, BRD / 7 level 60 dungeons with 3 or fewer / 7 level 60 dungeons cleared alone / 10 deathless dungeons in a row / 3 "
        .. "raids cleared at half size / 25 raid bosses with everyone alive / 23 different raid bosses killed / Together = 5 clears / "
        .. "Right-click: whisper or invite", "its steps under the pointer")
    Stands(w, "all the steps")
    -- A step leads to where it is done, a name to him; the way back to the steps as they were.
    local before = Seen.Whole(w)
    Seen.To(w, "Warlord's Command").Click("Warlord's Command")
    same(Read.Where(w) .. " " .. tostring(w.ns.Menu.At().here.place), "pve dungeon run:812", "a click on a step")
    w.ns.Back()
    w.ns.Redraw()
    same(Seen.Whole(w), before, "and back to the steps")
    Seen.To(w, "Grimtusk").Click("Grimtusk")
    same(Read.Where(w) .. " " .. tostring(w.ns.Menu.At().here.pick), "pve people Grimtusk Ironjaw", "a click on a name")
    w.ns.Back()
    w.ns.Redraw()
    Seen(w).Click("All attunements ›")
    same(Seen.Whole(w):match("^[^\n]*"), "Attunements and keys | steps", "back to all of them")
    Fine(w, "all the steps")
end

------------------------------------------------------------------ in a dungeon as he looks

-- The dungeon he is in: who of its bosses is dead in this run stands with a check mark. In the History the run goes on; and of
-- more pieces than there is room for the rest is a number.
do
    local w = Scenes.runs(C.addonDir)
    local its = w.ns.Dungeons.Get("run:797")
    w.dungeon(289, 9001)
    w.watch(1)
    w.boss(its.bosses[1].id, its.bosses[1].name, 40)
    w.boss(its.bosses[2].id, its.bosses[2].name, 50)
    for i, id in ipairs({ 14577, 14576, 13141, 13146, 13314, 18682, 18684 }) do w.loots(id, 3, 1, 10000 + i) end
    w.pass(5)
    Go(w, "dungeon", "pve", { place = "run:797" })
    Seen.To(w, "All 14 bosses").Click("All 14 bosses ›")
    same(Seen.Whole(w), "Bosses | upgrades\nKirtonos the Herald | +3\nJandice Barov\nRattlegore | +2\nMarduk Blackpool\nVectus\nRas "
        .. "Frostwhisper | +2\nKormok\nInstructor Malicia\nDoctor Theolen Krastinov\nLorekeeper Polkelt\nThe Ravenian\nLord Alexei Barov\n"
        .. "Lady Illucia Barov\nDarkmaster Gandling | +5\nDeath Knight Darkreaver\nTrash drop | +11\nQuest: Dawn's Gambit\nQuest: The Lich, "
        .. "Ras Frostwhisper\nQuest: Kirtonos the Herald\nQuest: The Last Barov\nSkeleton Key | 3 of 8 steps ›\nOnline\nZulgar / 2 clears "
        .. "with you | Invite\nGrimtusk / 1 clear with you | Invite\nVelka / 1 clear with you | Invite", "all its bosses")
    same(Seen.To(w, "Kirtonos the Herald").Tip("Kirtonos the Herald"), "Kirtonos the Herald / Dead in this run / Not there every time / "
        .. "Killed = 1 / Last killed = Today /   / Gargoyle Slashers = Upgrade / Stoneform Shoulders = Upgrade / Windreaver Greaves = "
        .. "Upgrade / Gravestone War Axe = Upgrade / Frightalon = Upgrade / Boots of Valor = Upgrade", "one that is dead in this run")
    same(Seen.To(w, "Rattlegore").Tip("Rattlegore"), "Rattlegore / Killed = 2 / Last killed = Yesterday /   / Shadowcraft Boots = Upgrade "
        .. "/ Frightskull Shaft = Upgrade / Corpselight Greaves = Upgrade / Bone Ring Helm = Upgrade / Bone Golem Shoulders = Upgrade",
        "one that is not")
    Stands(w, "in the dungeon")
    local at = Go(w, "history", "pve")
    same(at.Left(), "Scholomance | 12:46 PM\nIn progress\n7g gold\n+2", "the run he is in, at the left")
    same(Seen.Whole(w):match("^[^\n]*\n[^\n]*\n[^\n]*"), "Friday, December 18\nScholomance | In progress | 7g\nBRD | 10 of 19 | 3g 2s",
        "the run he is in, in the list")
    Stands(w, "a run that goes on")
    w.pass(600)
    w.out()
    w.pass(5)
    at = Go(w, "history", "pve")
    same(at.Left(), "Scholomance | 12:56 PM, 11:36\n1 | of | 12 | bosses\n7g gold\n+2", "the same once he is out")
    Fine(w, "in a dungeon")
end
-- A place the addon has no list of: its name as the game has it, and how many bosses died there.
do
    local w = Scenes.runs(C.addonDir)
    w.dungeon(9999, 9002)
    w.watch(1)
    w.boss(770001, "The First of Them", 40)
    w.boss(770002, "The Second of Them", 50)
    w.pass(400)
    w.out()
    w.pass(5)
    local at = Go(w, "history", "pve")
    same(at.Left(), "Somewhere Else | 12:53 PM, 8:11\n2 | bosses", "a place none of ours, at the left")
    same(Seen.Whole(w):match("^[^\n]*\n[^\n]*\n[^\n]*"), "Friday, December 18\nSomewhere Else | 2 bosses\nBRD | 10 of 19 | 3g 2s",
        "a place none of ours, in the list")
    same(at.Tip("Somewhere Else"), "Somewhere Else / When = 12:45 PM to 12:53 PM / The First of Them = 0:41 / The Second of Them = 1:31",
        "a place none of ours, under the pointer")
    Stands(w, "a place none of ours")
    Fine(w, "a place none of ours")
end

-- A run in which some of its bosses were left alone tells how many died: the card after it, and the page History, where under the
-- pointer stand which, how long he was in it, what the gold is made of and with whom his standing is higher; beside a faster and
-- richer one that too.
do
    local w = World(C.addonDir, { game = { level = 60, reputation = { [59] = { 100, 4, 0, 3000 }, [529] = { 0, 4, 0, 3000 } } } })
        .load().ready()
    local bosses = w.ns.Dungeons.Get("run:797").bosses
    local function Through(copy, seconds, gold)
        w.dungeon(289, copy)
        w.casts()
        for i, boss in ipairs(bosses) do
            if i ~= 3 and not boss.extra then w.boss(boss.id, boss.name, seconds) end
        end
        w.earns(gold)
        w.loots(14577, 3, 1, 20000)
        w.rep(529, 40)
        w.rep(59, 15)
        w.out()
        w.pass(3)
    end
    -- What the page tells of the bosses, each so many seconds after the one before.
    local function Died(seconds)
        local words = {}
        for i, boss in ipairs(bosses) do
            if i ~= 3 and not boss.extra then
                local at = (#words + 1) * seconds
                words[#words + 1] = ("%s = %d:%02d"):format(boss.name, math.floor(at / 60), at % 60)
            end
        end
        return table.concat(words, " / ")
    end
    local function Told(what, its)
        same(Read.Card(w):gsub("|T.-|t", "g"), its.card .. " | Reputation 55 | Skullsmoke Pants | Reset all instances [Reset]", what
            .. ", the card")
        same(Seen(w, (w.ns.ResultCard.Frame())).Tip("Gold"), ("Scholomance / Coins = %s / Looted items = 2g / Click: show it"):format(
            its.coins), what .. ", the card under the pointer")
        local at = Go(w, "history", "pve")
        same(at.Left(), ("Scholomance | %s\nCleared\n%s gold | 55 rep | 11 of 12 bosses"):format(its.ends, its.gold), what
            .. ", on the page")
        same(at.Tips(true), ("Scholomance / Click: its page\nScholomance / When = %s / %s\nGold / Coins = %s / Looted items = 2g / Most "
            .. "gold = 5g\nReputation / Faction 529 = +40 / Faction 59 = +15\nBosses / %s\nSkullsmoke Pants"):format(its.span,
            Died(its.each), its.coins, Died(its.each)), what .. ", on the page under the pointer")
        Stands(w, what)
        w.ns.Close()
    end
    Through(501, 60, 30000)
    Told("a run without one of its bosses", { each = 60, coins = "3g", gold = "5g", ends = "8:11 PM, 11:00", span = "8:00 PM to 8:11 PM",
        card = "Cleared / Scholomance | Time 11:00 | Bosses 11 of 12 | Gold 5g" })
    w.pass(60)
    Through(502, 90, 10000)
    Told("a slower one", { each = 90, coins = "1g", gold = "3g", ends = "8:28 PM, 16:30", span = "8:12 PM to 8:28 PM",
        card = "Cleared / Scholomance, Cleared 2 times | Time 16:30 | Bosses 11 of 12 | Gold 3g" })
    Fine(w, "the card after a run")
end
-- What a raid's lock tells of its bosses: by their names, whatever order the game has them in; where it has other names for
-- them, as in another tongue, by their order.
for _, names in ipairs({ { "Amethrax", "Chillhowl", "Umbrinoth", dead = "3 9" }, { "Eins", "Zwei", "Drei", "Vier", dead = "1 3" } }) do
    local w = World(C.addonDir, { game = { level = 60, saves = { { map = 3052, name = "The Barrow Deeps", left = 3 * 86400,
        dead = { [names[1]] = true, [names[3]] = true }, bosses = names } } } }).load().ready()
    w.fire("UPDATE_INSTANCE_INFO")
    w.pass(1)
    local dead = {}
    for place in pairs(w.ns.Lockouts.Dead("run:3052")) do dead[#dead + 1] = place end
    table.sort(dead)
    same(table.concat(dead, " "), names.dead, "which of its bosses are dead, by " .. names[1])
    local at = Go(w, "dungeon", "pve", { place = "run:3052" })
    same(at.Left(), ("‹ Summary\nThe Barrow Deeps\n2 | of | %d | resets Sunday\nI'm up for it"):format(#names), "the raid's page, by "
        .. names[1])
    Stands(w, "a raid's lock")
    Fine(w, "a raid's lock")
end

------------------------------------------------------------------ his gear

-- On the PVE tab the level of his gear tells what of it is not enchanted, and how well he withstands the schools of magic; on
-- the PVP tab, and before he is as high as he gets, neither.
do
    local WORN = { [1] = 272491, [5] = 272490, [7] = 272532, [9] = 272637, [16] = 17076 }
    local function Told(level, side, more)
        local game = { class = "WARRIOR", level = level, worn = WORN, gearLevel = 63, charms = { [5] = 1891 }, resists = { [2] = 70, [5] = 15 } }
        for key, value in pairs(more or {}) do game[key] = value end
        local w = World(C.addonDir, { game = game }).load().ready()
        Go(w, "gear", side)
        w.pass(3)
        w.ns.Redraw()
        local at = Seen(w)
        Fine(w, "his gear's level")
        return at.Tip(at.Left():match("Item level %d+"))
    end
    same(Told(60, "pve"), "Item level / The average of everything you wear. / With the best in your bags = 64 /   / Not enchanted = "
        .. "Mortarplate Shoulders / Fire Resistance = 70 / Shadow Resistance = 15", "what is not enchanted")
    same(Told(60, "pve", { charms = { [5] = 1891, [7] = 2584, [9] = 1884, [16] = 1900 }, resists = {} }), "Item level / The average of "
        .. "everything you wear. / With the best in your bags = 64", "where all of it is")
    same(Told(60, "pvp"), "Item level / The average of everything you wear. / With the best in your bags = 64", "on the PVP tab")
    same(Told(52, "pve"), "Item level / The average of everything you wear. / With the best in your bags = 64 /   / Fire Resistance = 70 "
        .. "/ Shadow Resistance = 15", "on his way up")
end

------------------------------------------------------------------ those he played with

-- Of a group that never cleared a dungeon, how many runs they did; and of his own ones alone.
do
    local w = Scenes.runs(C.addonDir)
    local runs = Char(w).runs
    for i, run in ipairs(runs) do
        run.kills, run.clears = run.kills and { run.kills[1] }, nil
        if i > #runs - 2 then run.with, run.many = nil, 1 end
    end
    w.ns.Changed()
    w.pass(1)
    local at = Go(w, "groups", "pve", { list = "past" })
    same(at.Left(), "6 | runs together\nYour runs together › | Invite 2", "a group that never cleared one, at the left")
    same(at.Right(), "Now | Past groups | Players\nZulgar, Mortis, Kazgar and 1 more\nZulgar, Mortis, Hexla and 1 more\nZulgar, Mortis, "
        .. "Kazgar and 3 more\nAlone", "groups that never cleared one")
    at.Click("Alone")
    same(Seen(w).Left(), "2 | runs alone", "alone, none cleared")
    Stands(w, "none cleared")
    Fine(w, "none cleared")
end
-- The games with one of them, wherever he was among them; and a game from before the names were kept says how many they were.
do
    local net, odoba = C.Guild()
    C.Played(odoba, 90000, 489, "won", "Grimtusk Zulgar")
    C.Played(odoba, 80000, 529, "lost", "Zulgar")
    C.Played(odoba, 70000, 489, "won", "Grimtusk")
    C.Played(odoba, 60000, 529, "won", "")
    local log = Char(odoba).log
    log[#log].group = 3
    odoba.ns.Changed()
    odoba.pass(1)
    local at = Go(odoba, "history", "pvp", { with = { "Grimtusk Madeup" } })
    same(at.Right(), "All | Grimtusk\nFriday, October 4 | 1–0\nWarsong | Won\nThursday, October 3 | 1–0\nWarsong | Won",
        "the games with one of them")
    Stands(odoba, "with one of them")
    at = Go(odoba, "history", "pvp")
    same(at.Tips(true), "Arathi Basin / Queued = Group of 3 / Shift-click: write it in the chat", "a game whose group had no names yet")
    C.Fine(net, "with one of them")
end

------------------------------------------------------------------ weeks, ranks, weapons

-- A week of the Field of Honor that waits for the one before it.
do
    local w = World(C.addonDir, { game = { level = 60 } }).load().ready()
    local at = Go(w, "quests", "pvp", { week = 3 })
    same(at.Left(), "‹ Summary\nWeek 3 | After week 2\n25 | players killed in Warsong Gulch\n300 honor | 500 Rank Points",
        "a week he is not at yet")
    Stands(w, "a week he is not at yet")
    Fine(w, "a week he is not at yet")
end
-- A new rank whose pieces he has already: one on him, one in his bags.
do
    local w = World(C.addonDir, { game = { level = 60, class = "WARRIOR", total = 11000 } }).load().ready()
    local list = w.ns.RanksPage.Unlocks(8)
    w = World(C.addonDir, { game = { level = 60, class = "WARRIOR", total = 11000, worn = { [9] = list[1].id }, bags = { list[2].id } } })
        .load().ready()
    w.ns.OpenRank(8)
    w.watch(4)
    same(Read.Rise(w), "Rank 8 | Legionnaire | Legionnaire's Mortarplate Armguards | Equipped | Legionnaire's Mortarplate Girdle | Owned",
        "a new rank whose pieces he has")
    Fine(w, "a new rank whose pieces he has")
end

-- The weapon of a rank as he holds his own: one for both hands leaves the other hand empty; one with a shield; the same in either.
local BLADE, OTHER = "Premier High Warlord's Blade in MAINHANDSLOT", " in SECONDARYHANDSLOT"
for _, held in ipairs({
    { "WARRIOR", { [16] = 12784 }, "Premier High Warlord's Battle Axe in MAINHANDSLOT; nothing in 17" },
    { "WARRIOR", { [16] = 17075, [17] = 12602 }, BLADE .. ", Premier High Warlord's Shield Wall" .. OTHER },
    { "WARRIOR", { [16] = 17075, [17] = 17075 }, BLADE .. ", Premier High Warlord's Blade" .. OTHER },
    { "WARRIOR", { [16] = 17075 }, BLADE },
    { "MAGE", {}, "Premier High Warlord's Spellblade in MAINHANDSLOT" },
}) do
    local w = World(C.addonDir, { game = { level = 60, class = held[1], worn = held[2] } }).load().ready()
    local wear, empty = w.ns.RanksPage.Wear(14, 14)
    local words = {}
    for i, one in ipairs(wear) do
        words[i] = tostring(w.ns.Character.ItemName(one.id)) .. (one.hand and " in " .. one.hand or "")
    end
    same(table.concat(words, ", ") .. (empty[1] and "; nothing in " .. empty[1] or ""), held[3], ("a rank's weapon on a %s with %s "
        .. "and %s"):format(held[1], tostring(held[2][16]), tostring(held[2][17])))
    Fine(w, "a rank's weapon")
end

------------------------------------------------------------------ what the game does not let it do

-- One it does not let make friends, or whisper: his own Enter does it, from the chat's field.
do
    local net, odoba = C.Guild()
    C.Played(odoba, 90000, 489, "won", "Drozz")
    odoba.ns.Changed()
    odoba.pass(1)
    odoba.game.noFriends = true
    local at = Go(odoba, "groups", "pvp", { list = "players" })
    same(at.Right(), "Now | Past groups | Players\nDrozz | 1–0", "those he played with")
    at.Click("Drozz")
    same(Read.Where(odoba) .. " " .. tostring(odoba.ns.Menu.At().here.pick), "pvp people Drozz", "a click on one of them")
    same(Seen(odoba).Left(), "Drozz\n1–0 with you\nWhisper | + Friend | Invite", "one of them, at the left")
    Seen(odoba).Click("+ Friend")
    same(table.concat(odoba.chat, " / "), "opened: /friend Drozz", "no friend by the addon: what stands in the chat's field")
    odoba.errors, odoba.blocked = {}, {}
    C.Fine(net, "not let")
end

------------------------------------------------------------------ all as it came

-- The question before that names some of what changes and how many more; yes puts all of it back.
do
    local w = World(C.addonDir, { game = { level = 60 } }).load().ready()
    local Switches = w.ns.Switches
    local off = {}
    for _, group in ipairs(Switches.GROUPS) do
        if group.key == "calls" or group.key == "fights" or group.key == "news" or group.key == "sound" then
            for _, key in ipairs(Switches.Keys(group)) do off[#off + 1] = key end
        end
    end
    check(#off > 24, "more of them than the question has room for: " .. #off)
    Switches.Set(off, false)
    same(#Switches.Changed(), #off, "so many are changed")
    Go(w, "settings", "pvp").Click("Defaults")
    local parts = w.ns.Dialog.Parts()
    same(Seen(w, parts.room).All(), "Put 28 settings back?\nWarsong Gulch | Finding a group | Room as you log in | Finding a group\n"
        .. "Arathi Basin | Finding a group | Asks to join | Finding a group\nAlterac Valley | Finding a group | Someone is fighting | World "
        .. "PVP\nDarkspear Islands | Finding a group | Calls for help | World PVP\nWorld PVP | Finding a group | Need help? | World PVP\n"
        .. "Week's quest | Finding a group | Help is coming | World PVP\nRaids | Finding a group | New ranks | News\nDungeons | Finding a "
        .. "group | Exalted | News\nWho's up already | Finding a group | Win streaks | News\nGroup up? | Finding a group | Legendary "
        .. "challenges | News\nYou're a group now | Finding a group | Attunements and keys | News\nOne more? | Finding a group | and 5 more\n"
        .. "As when you first had the addon.\nPut back | Cancel", "the question before all is put back")
    Stands(w, "the question")
    w.click(parts.yes)
    same(#Switches.Changed(), 0, "all of it as it came")
    same(parts.room:IsShown(), false, "and the question is gone")
    Fine(w, "all as it came")
end

------------------------------------------------------------------ who is somewhere already

-- On the page of a battleground those who play in it right now stand with those who are up for it; on that of a dungeon those
-- the guild's list has there.
do
    local net, odoba, grim, zul, mortis = C.Guild()
    grim.queue("Warsong Gulch", "active")
    zul.queue("Warsong Gulch")
    C.Pass(net, 5)
    Go(odoba, "field", "pvp", { place = "bg:489" })
    same(C.Plain(Seen.Whole(odoba)):match("Up for it.*"), "Up for it\n1 | Zulgar / Queued <1 min | Ask to join\n9 | Grimtusk / In battle "
        .. "<1 min", "on the page of a battleground: who is up for it, and who plays in it")
    Stands(odoba, "who plays in it")
    C.Pass(net, 60)
    net.zone(mortis, "Scholomance")
    odoba.fire("GUILD_ROSTER_UPDATE", false)
    C.Pass(net, 5)
    Go(odoba, "dungeon", "pve", { place = "run:797" })
    same(C.Plain(Seen.Whole(odoba)):match("\nUp for it.*") or C.Plain(Seen.Whole(odoba)):match("\nOnline.*"), "\nUp for it\nMortis / In "
        .. "Scholomance | Invite", "on the page of a dungeon: who is in it")
    Stands(odoba, "who is in it")
    C.Fine(net, "who is there already")
end

-- One who is up for dungeons and plays a battleground meanwhile: where he is now stands with them; on a dungeon's own page
-- that alone.
do
    local net, odoba, grim = C.Guild()
    grim.ns.Queue.Look("run:797")
    grim.ns.Queue.Look("run:811")
    C.Pass(net, 5)
    grim.queue("Warsong Gulch", "active")
    C.Pass(net, 5)
    Go(odoba, "groups", "pve")
    same(C.Plain(Seen.Whole(odoba)), "Dungeons\nGrimtusk / BRD or Scholomance, now in Warsong\n2 more online ›",
        "on Groups: what for, and where he is now")
    Stands(odoba, "now in Warsong")
    Go(odoba, "dungeon", "pve", { place = "run:797" })
    same(C.Plain(Seen.Whole(odoba)):match("\nUp for it.*"), "\nUp for it\nGrimtusk / now in Warsong", "on the page of one of them: where he is now")
    Stands(odoba, "now in Warsong, on the dungeon's page")
    C.Fine(net, "now in Warsong")
end

------------------------------------------------------------------ a raid with a single boss

do
    local w = World(C.addonDir, { game = { level = 60, saves = { { map = 249, name = "Onyxia's Lair", left = 2 * 86400,
        dead = { Onyxia = true }, bosses = { "Onyxia" } } } } }).load().ready()
    w.pass(5)
    local at = Go(w, "summary", "pve")
    same(at.Right():match("[^\n]*Onyxia[^\n]*"), "Onyxia | dead", "its row on the Summary once that one is dead")
    same(at.Tip("Onyxia"), "Onyxia's Lair / Level = 60 / Players = 40 / Upgrades for you = 10 / Resets = Saturday, 8:00 PM",
        "and under the pointer")
    Stands(w, "Onyxia is dead")
    Fine(w, "Onyxia is dead")
end

------------------------------------------------------------------ a group for World PVP

-- Two who are up for World PVP alone group up: the card says where the other is; of two others only where both are in one
-- place.
do
    local net, odoba, grim = C.Guild()
    for _, w in ipairs({ odoba, grim }) do w.ns.Queue.Look("world") end
    net.zone(grim, "Hillsbrad Foothills")
    odoba.fire("GUILD_ROSTER_UPDATE", false)
    C.Pass(net, 8)
    same(Read.Alert(odoba), "Grimtusk | is playing alone too | World PVP | [Group up]", "he is asked")
    same(Read.Alert(grim), "Odoba | is playing alone too | World PVP | [Group up]", "and so is the other")
    for _, w in ipairs({ odoba, grim }) do
        w.click(C.Card(w).chip)
        C.Pass(net, 2)
    end
    C.Pass(net, 5)
    same(Read.Alert(odoba), "Grimtusk | is in your group now | In Hillsbrad Foothills", "a group: where the other is")
    same(Read.Alert(grim), "Odoba | is in your group now | In Orgrimmar", "each is told of the other")
    C.Fine(net, "a group for World PVP")
end
for area, foot in pairs({ ["Hillsbrad Foothills"] = "In Hillsbrad Foothills", Tanaris = "World PVP" }) do
    local net, odoba, grim, zul = C.Guild()
    for _, w in ipairs({ odoba, grim, zul }) do w.ns.Queue.Look("world") end
    net.zone(grim, "Hillsbrad Foothills")
    net.zone(zul, area)
    odoba.fire("GUILD_ROSTER_UPDATE", false)
    C.Pass(net, 8)
    for _, w in ipairs({ grim, zul }) do w.ns.GroupUp.Say({ "Odoba Madeup" }) end
    odoba.ns.GroupUp.Say({ "Grimtusk Madeup", "Zulgar Madeup" })
    C.Pass(net, 8)
    same(Read.Alert(odoba), "Grimtusk, Zulgar | are in your group now | " .. foot, "three of them, the others in Hillsbrad and " .. area)
    C.Fine(net, "three for World PVP")
end

------------------------------------------------------------------ a friend in no guild

-- "Grats" to a friend goes to him alone; where the game refuses that, it stands in the chat's field with his name.
do
    for _, let in ipairs({ true, false }) do
        local net, odoba = C.Guild(function(net)
            net.add("Drozz", { total = 3000, class = "WARRIOR", raceID = 2 }, false)
        end)
        local drozz = net.worlds[5]
        net.friends(odoba, drozz)
        for _, w in ipairs({ odoba, drozz }) do w.fire("FRIENDLIST_UPDATE") end
        C.Pass(net, 30)
        drozz.points(20000)
        C.Pass(net, 9)
        local card = Read.Alert(odoba)
        same(card, "Drozz | reached | Warlord (Rank 13) | [Grats]", "his new rank")
        local told = #odoba.told
        if not let then
            odoba.env.C_ChatInfo.SendChatMessage = function() odoba.fire("ADDON_ACTION_BLOCKED", "KinetixPVPForever", "SendChatMessage()") end
        end
        odoba.click(C.Card(odoba).chip)
        C.Pass(net, 3)
        local line = odoba.told[told + 1]
        same((line and ("%s to %s: %s"):format(line[2], tostring(line[3]), line[1]) or "nothing") .. " / "
            .. tostring(odoba.chat[#odoba.chat]), let and "WHISPER to Drozz: Grats! / nil" or "nothing / opened: /w Drozz: Grats!",
            let and "said to him" or "in the chat's field")
        odoba.errors, odoba.blocked = {}, {}
        C.Fine(net, "grats to a friend")
    end
end

-- One of two who are a group already and wait in the queue is not asked whether to group up with a third: he may invite him.
-- And who has said yes to one tells him once more as he gets to a battlemaster, for who stands there invites, whoever of them
-- came into the queue last.
do
    local net, odoba, grim, zul = C.Guild()
    net.group({ odoba, grim })
    C.Pass(net, 5)
    for _, w in ipairs({ odoba, grim }) do w.queue("Warsong Gulch", nil, nil, true) end
    C.Pass(net, 60)
    zul.queue("Warsong Gulch")
    C.Pass(net, 8)
    same(Read.Alert(odoba), "Zulgar | queued for | Warsong Gulch | [Invite]", "two of them are a group: what he sees of the third")
    C.Fine(net, "two and one")
end
do
    local net, odoba, grim = C.Guild()
    odoba.queue("Warsong Gulch")
    C.Pass(net, 60)
    grim.queue("Warsong Gulch")
    C.Pass(net, 5)
    odoba.ns.GroupUp.Say({ "Grimtusk Madeup" })
    C.Pass(net, 3)
    same(Read.Alert(grim), "Odoba | wants to group up | Warsong Gulch | [Group up]", "he wants to group up")
    odoba.battlemaster()
    C.Pass(net, 3)
    grim.click(C.Card(grim).chip)
    C.Pass(net, 5)
    same(table.concat(odoba.invited, ",") .. " / " .. table.concat(grim.invited, ","), "Grimtusk / ", "who stands at the battlemaster invites")
    C.Fine(net, "at a battlemaster")
end

------------------------------------------------------------------ who was on the way

-- Two come to help; the one of them who leaves the game comes no more.
do
    local net, odoba, grim, zul = C.Guild()
    for _, w in ipairs(net.worlds) do w.travel(1446) end
    for _, w in ipairs(net.worlds) do net.zone(w, w.env.GetRealZoneText()) end
    C.Pass(net, 30)
    odoba.ns.WorldFights.Call()
    C.Pass(net, 5)
    for _, w in ipairs({ grim, zul }) do
        w.ns.WorldFights.Go("Odoba Madeup")
        C.Pass(net, 3)
    end
    same(table.concat(odoba.ns.WorldFights.Coming(), ", "), "Grimtusk, Zulgar", "two come")
    net.logout(zul)
    C.Pass(net, 5)
    same(table.concat(odoba.ns.WorldFights.Coming(), ", "), "Grimtusk", "one of them has left the game")
    C.Fine(net, "who was on the way")
end

------------------------------------------------------------------ how it stands with sharing

-- What the report of a problem says of whom there is to share with: all of them, and how many are in the game.
do
    local net, odoba, _, zul, mortis = C.Guild()
    net.logout(zul)
    C.Pass(net, 5)
    local words = {}
    for _, its in ipairs((odoba.ns.Share.Stands())) do words[#words + 1] = table.concat(its, " ") end
    same(table.concat(words, ", "), "guild 6 4, friends 0 0, Battle.net 0 0, communities 0 0", "one of the guild has left the game")
    C.Fine(net, "how it stands with sharing")
    same(mortis.online, true, "the others are there")
end

------------------------------------------------------------------ his race's mount, and as many as a week's quest is for

do
    local list = {}
    for _, its in ipairs({ { "Orc", 2 }, { "Tauren", 6 }, { "Troll", 8 }, { "Scourge", 5 }, { "Human", 1, "Alliance" }, { "Dwarf", 3, "Alliance" },
        { "NightElf", 4, "Alliance" }, { "Gnome", 7, "Alliance" } }) do
        local w = World(C.addonDir, { game = { level = 60, faction = its[3] or "Horde", race = its[1], raceID = its[2] } }).load().ready()
        local mount = w.ns.Mounts.OfRace()
        list[#list + 1] = its[1] .. ": " .. (mount and mount.name or "none")
    end
    same(table.concat(list, ", "), "Orc: Black War Wolf, Tauren: Black War Kodo, Troll: Black War Raptor, Scourge: Red Skeletal Warhorse, "
        .. "Human: Black War Steed, Dwarf: Black War Ram, NightElf: Black War Tiger, Gnome: Black Battlestrider", "the war mount of each race")
    local w, rooms = World(C.addonDir, { game = { level = 60 } }).load().ready(), {}
    for week = 1, 10 do
        local room = w.ns.Game.ROOMS["week:" .. week]
        rooms[week] = room[1] .. (room.open and " open" or "")
    end
    same(table.concat(rooms, ", "), "40 open, 10, 10, 15, 15, 15, 15, 40 open, 5, 5", "how many can do each week's quest together")
end

------------------------------------------------------------------ pieces the game has yet to tell of

-- How many upgrades a dungeon has stands there once the game has told of all of them, not a part of it before.
do
    local w = Scenes.runs(C.addonDir)
    local at = Go(w, "dungeons", "pve")
    local before = at.Tip("Scholomance") or ""
    same(before, "Scholomance / Levels = 58–60 / Cleared = 17 / Best time = 43:00 / Average time = 45:30 / Upgrades for you = 51 / Last "
        .. "there = Yesterday", "all of them are known")
    w = Scenes.runs(C.addonDir, { game = { strange = { [22394] = true, [14577] = true, [13314] = true } } })
    at = Go(w, "dungeons", "pve")
    same(at.Tip("Scholomance"), "Scholomance / Levels = 58–60 / Cleared = 17 / Best time = 43:00 / Average time = 45:30 / Last there = "
        .. "Yesterday", "some of them are not yet")
    w.game.strange = {}
    w.pass(3)
    C.Come(w)
    same(Seen(w).Tip("Scholomance"), before, "and then all of them")
    Fine(w, "pieces the game has yet to tell of")
end

------------------------------------------------------------------ a game that ended while he was gone

-- One that is over as he comes into it was not his, but where it gives him something all the same: Alterac Valley marks and
-- no Rank Points.
for _, gets in ipairs({ true, false }) do
    local w = World(C.addonDir, { game = { level = 60 } }).load().ready()
    w.travel(30)
    w.game.over, w.game.winner = true, 0
    w.pass(12)
    if gets then w.marks(20560, 3) end
    w.pass(8)
    w.travel(1446)
    w.pass(10)
    local entry = Char(w).log[1]
    same(entry and ("%s %s %s"):format(entry.key, tostring(entry.result), tostring(entry.marks)) or "none", gets and "bg:30 won 3" or "none",
        gets and "it gives him marks" or "it gives him nothing")
    Fine(w, "a game that ended while he was gone")
end
C.Done()
