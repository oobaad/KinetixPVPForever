local _, ns = ...

-- What the challenges are (the page has them in ChallengesPage.lua), how far he is with each, and how far all others who run
-- the addon are. Each goes by one figure and has steps in it. A figure is the game's own count of all there ever was, where
-- it keeps one; else it is the log's, and counts from when that began. A challenge takes skill; its hardest steps, from the
-- one it names on (legend), are Legendary. What only adds up, however he plays, is none but a Milestone (quiet), and stands
-- in a list of its own after them. Neither counts what was too easy: a dungeon the group had outgrown, a player of a lower
-- level (RunTotals.Trivial, WorldPvp.lua).
-- A step reached is told once (News.lua): one of a challenge to himself by a card; a Legendary one to his guild, communities
-- and friends who run the addon by a card too, and to his guild in its chat; of a Milestone the last alone, and to himself.
-- What he had reached before the addon counted it is no news.
-- A message: "T1;0;8;12;25;12;;840;...": his figures; the week of the Field of Honor he is at, how far and of how many;
-- then a figure for each challenge, in the order of LIST, nothing for none. 1 in place of the 0: it asks for theirs. When it
-- goes out, and to whom, is in SharedFigures.lua.
-- Those of the window's other half, dungeons and raids, have a file of their own (ChallengesPve.lua); their figures go
-- out with all else there is to tell of that (SharePve.lua).

local Challenges = {}
ns.Challenges = Challenges
local W, Game, Share, Teammates, WorldPvp = ns.W, ns.Game, ns.Share, ns.Teammates, ns.WorldPvp

local FORM = "1"
local FROM = "1.2.0"                    -- the first version that hears them
local RUNS = Teammates.STEPS
-- In this order they are told to others: a new one comes after the last, and none is ever taken out or moved. key; steps;
-- legend: the first of these that is Legendary; quiet: it is a Milestone; log: counted by the log alone; place: where he
-- stands on the stage with it; fair: the first version that counts it as it is counted now, where older ones had another
-- way, which let in what was too easy: what they had of it is looked at anew, and what they tell of it is not taken.
local LIST = {
    { key = "run", steps = RUNS, legend = 4, log = true },
    { key = "ours", steps = RUNS, legend = 4, log = true },
    { key = "won", steps = { 25, 100, 250, 500, 1000 }, quiet = true },
    { key = "bg:489", steps = { 10, 25, 50, 100, 250 }, quiet = true, place = "bg:489" },
    { key = "bg:529", steps = { 10, 25, 50, 100, 250 }, quiet = true, place = "bg:529" },
    { key = "bg:30", steps = { 10, 25, 50, 100, 250 }, quiet = true, place = "bg:30" },
    { key = "bg:2997", steps = { 10, 25, 50, 100, 250 }, quiet = true, place = "bg:2997" },
    { key = "flags", steps = { 5, 25, 50, 100, 250 }, quiet = true },
    { key = "bases", steps = { 25, 100, 250, 500, 1000 }, quiet = true },
    { key = "held", steps = { 25, 100, 250, 500, 1000 }, quiet = true },
    { key = "blows", steps = { 100, 500, 1000, 2500, 5000 }, quiet = true },
    { key = "kills", steps = { 1000, 5000, 10000, 25000, 50000 }, quiet = true },
    { key = "best", steps = { 10, 15, 20, 30, 40 }, legend = 4, log = true },
    { key = "alive", steps = { 1, 5, 10, 25, 50 }, quiet = true, log = true },
    { key = "world", steps = { 50, 250, 1000, 2500, 5000 }, quiet = true, place = "world" },
    { key = "zones", steps = { 3, 5, 10, 15, 20 }, quiet = true, log = true, place = "world" },
    { key = "arena", steps = { 10, 25, 50, 100, 250 }, quiet = true, log = true, place = "world" },
    { key = "chests", steps = { 1, 3, 6, 9, 12 }, legend = 5, place = "world" },
    { key = "helped", steps = { 1, 5, 10, 25, 50 }, quiet = true, log = true, place = "world" },
    { key = "duels", steps = { 10, 25, 50, 100, 250 }, quiet = true, place = "world", fair = "2.3.1" },
    { key = "streak", steps = { 3, 5, 10, 15, 25 }, legend = 5, log = true, place = "world", fair = "2.1.0" },
    { key = "classes", steps = { 3, 5, 7, 9 }, quiet = true, log = true, place = "world", fair = "2.3.1" },
    { key = "mates", steps = { 5, 15, 30, 60, 100 }, quiet = true, log = true },
    { key = "guild", steps = { 5, 25, 50, 100, 250 }, quiet = true, log = true },
    { key = "weeks", steps = { 1, 4, 7, 10 }, quiet = true, place = "quest" },
    { key = "rank", steps = { 3, 7, 10, 13, 14 }, legend = 5, place = "quest" },
    { key = "exalted", steps = { 1, 2, 3, 4 }, legend = 4, place = "quest" },
    { key = "clean", steps = { 5, 10, 15, 20, 25 }, legend = 3, log = true },
    { key = "most", steps = { 1, 3, 5, 10, 25 }, legend = 4, log = true },
    { key = "three", steps = { 1, 3, 5, 10, 25 }, legend = 4, log = true, place = "bg:489" },
    { key = "spree", steps = { 5, 10, 25, 50, 100 }, legend = 4, log = true, place = "world", fair = "2.3.1" },
    { key = "whole", steps = { 1, 5, 10, 25, 50 }, legend = 4, log = true },
}
-- The order the challenges have on the page, in either half; the Milestones have that of their list.
local ORDER = { pvp = { "run", "ours", "best", "clean", "most", "three", "spree", "chests", "streak", "whole", "rank",
    "exalted" } }
local FLAGS, ALL, WARSONG = 42, 3, "bg:489"     -- the scoreboard's number for the flags one has captured there, and how many
                                        -- win a game of it
local BY = {}
for number, its in ipairs(LIST) do BY[its.key], its.number = its, number end
local MORE = 100                        -- the first of the other half's has the number after this
local lists, Others = { LIST }, nil     -- those of either half; and what reckons his figures for the other's
Challenges.LIST = LIST
-- The other half's: which there are, the order of its challenges on the page, and Reckon(sum), which puts his figures into
-- it.
function Challenges.Add(list, order, Reckon)
    lists[2], ORDER.pve, Others = list, order, Reckon
    for place, its in ipairs(list) do BY[its.key], its.number, its.pve = its, MORE + place, true end
end
function Challenges.Trials() return lists[2] or ns.EMPTY end
-- The game's numbers for what it counts itself (its statistics); of several the sum.
local COUNTS = { won = { 840 }, flags = { 395, 64352 }, bases = { 64348, 64350, 394 }, held = { 586, 64349, 64351, 393 },
    blows = { 1487 }, kills = { 588 }, world = { 381 } }
local MOST = 999999                     -- no figure is more: all of them have to go into one message

local figures                           -- his, by the challenge's key, as the log and the game's counts are now
local logged                            -- those of them that the log alone knows, kept until something in it changes

------------------------------------------------------------------ his own

-- What the log alone knows: an entry of it, added to a sum and to the zones there were kills in.
local ENDS = { won = true, lost = true, draw = true }
local function Tally(sum, zones, entry)
    local field = Game.IsField(entry.key) and Game.Field(entry.key)
    if field then
        sum.best = math.max(sum.best, entry.blows or 0)
        if ENDS[entry.result] and entry.deaths == 0 then sum.clean = math.max(sum.clean, entry.blows or 0) end
        for _, stat in ipairs(field == WARSONG and entry.stats or ns.EMPTY) do
            if stat[1] == FLAGS and stat[2] >= ALL then sum.three = sum.three + 1 end
        end
        if entry.result == "won" then
            sum[field], sum.won = (sum[field] or 0) + 1, sum.won + 1
            if entry.deaths == 0 then sum.alive = sum.alive + 1 end
            local place = entry.place or ns.EMPTY
            if place.damage == 1 or place.healing == 1 then sum.most = sum.most + 1 end
            -- Of a battleground still new to this addon it is not known how many can queue together.
            local room = Game.ROOMS[field]
            if room and (entry.group or 0) >= room[1] then sum.whole = sum.whole + 1 end
        end
    elseif (entry.kills or 0) > 0 then
        if entry.key:sub(1, 5) == "zone:" and entry.key ~= "zone:?" then zones[entry.key] = true end
        if entry.key == "arena" then sum.arena = (sum.arena or 0) + entry.kills end
        sum.world = (sum.world or 0) + entry.kills
    end
end
-- Every kill in a battleground changes the log, which may have thousands of entries. What is older than yesterday stays as
-- it is: that is counted once, and after a change only what came since.
local settled                           -- { upto: the last entry that is in, sum, zones }
local function Logged()
    local log, today = ns.char.log, Game.DayOf(Game.Time())
    settled = settled or { upto = 0, zones = {},
        sum = { best = 0, clean = 0, alive = 0, most = 0, three = 0, whole = 0, won = 0 } }
    while log[settled.upto + 1] and log[settled.upto + 1].day < today - 1 do
        settled.upto = settled.upto + 1
        Tally(settled.sum, settled.zones, log[settled.upto])
    end
    local sum, zones = {}, {}
    for key, figure in pairs(settled.sum) do sum[key] = figure end
    for zone in pairs(settled.zones) do zones[zone] = true end
    for number = settled.upto + 1, #log do Tally(sum, zones, log[number]) end
    sum.zones = 0
    for _ in pairs(zones) do sum.zones = sum.zones + 1 end
    return sum
end

local function Reckon()
    local sum = {}
    logged = logged or Logged()
    for key, figure in pairs(logged) do sum[key] = figure end
    for key, numbers in pairs(COUNTS) do
        local all = 0
        for _, number in ipairs(numbers) do all = all + (Game.Statistic(number) or 0) end
        sum[key] = math.max(sum[key] or 0, all)
    end
    for _, key in ipairs(Game.FIELDS) do sum[key] = math.max(sum[key] or 0, (Game.GamesOf(key)) or 0) end
    -- As many as his card tells the others.
    sum.kills = math.max(sum.kills, Game.Kills() or 0)
    local own, ours = Teammates.Runs()
    sum.run, sum.ours, sum.guild = own.best, ours.best, (Teammates.Guild() or ns.EMPTY).won
    sum.mates = 0
    for _, its in ipairs(Teammates.People()) do sum.mates = sum.mates + (its.won > 0 and 1 or 0) end
    sum.chests, sum.helped, sum.now = WorldPvp.Chests(), ns.char.wild.helped, { run = own.now, ours = ours.now }
    sum.duels, sum.classes = WorldPvp.Earned()
    sum.streak, sum.now.streak = WorldPvp.Fair()
    sum.spree, sum.now.spree = WorldPvp.Spree()
    sum.weeks, sum.exalted = 0, 0
    for _, its in ipairs(ns.PvpQuests.All()) do sum.weeks = sum.weeks + (its.state == "done" and 1 or 0) end
    for _, key in ipairs(Game.FIELDS) do
        local force = Game.Reputation(key)
        if force and force.level >= Game.BEST then sum.exalted = sum.exalted + 1 end
    end
    sum.rank = (Game.Rank() or ns.EMPTY).rank or 0
    for _, rank in pairs((ns.char.told or ns.EMPTY).ranks or ns.EMPTY) do sum.rank = math.max(sum.rank, rank) end
    if Others then Others(sum) end
    for key, figure in pairs(sum) do
        if key ~= "now" then sum[key] = math.min(MOST, math.floor(figure)) end
    end
    return sum
end
local function Mine()
    figures = figures or Reckon()
    return figures
end
-- One of them, by a challenge's key.
function Challenges.Figure(key) return Mine()[key] or 0 end

-- How many of a challenge's steps a figure reaches; and whether it is that of a Legendary one.
local function Reached(feat, figure)
    local many = 0
    for i, step in ipairs(feat.steps) do if figure >= step then many = i end end
    return many
end
function Challenges.Legendary(feat, figure) return feat.legend ~= nil and figure >= feat.steps[feat.legend] end

------------------------------------------------------------------ told to others

local function Words(asks)
    local at, words = ns.PvpQuests.Current(), { "T" .. FORM, asks and "1" or "0" }
    if not Share.On("feats") then return table.concat(words, ";") end
    words[3], words[4], words[5] = at and at.week or "", at and at.have or "", at and at.need or ""
    for i, feat in ipairs(LIST) do
        local figure = Mine()[feat.key] or 0
        words[5 + i] = figure > 0 and ("%d"):format(figure) or ""
    end
    return (table.concat(words, ";"):gsub(";+$", ""))
end

local telling = ns.SharedFigures.New({ from = FROM, Words = Words, Has = function(its) return its.feats end })

Share.Hear("T", function(name, text, how, to)
    local asks, rest = text:match("^T" .. FORM .. ";([01])(.*)$")
    local its = asks and ns.char and ns.char.people[name]
    if not its then return end
    local n, feats, at = 0, {}, {}
    for word in rest:gmatch(";([^;]*)") do
        n = n + 1
        if n <= 3 then
            at[n] = ns.SharedFigures.Bound(word, 9999)
        elseif LIST[n - 3] then
            feats[LIST[n - 3].key] = ns.SharedFigures.Bound(word, MOST)
        end
    end
    its.feats = feats
    its.at = at[1] and at[1] >= 1 and at[1] <= Game.WEEKS and at[3] and { week = at[1], have = at[2] or 0, need = at[3] }
        or nil
    if asks == "1" then telling.Answer(name, how, to) end
    Share.Later()
end)

-- Who of those online is at a week of the Field of Honor: { name, have, need } each, who can be grouped up with first.
function Challenges.AtWeek(week)
    local list, there, mine = {}, Share.There(), ns.Queue.Mine()
    local own, can = {}, {}
    for _, one in ipairs(mine.names) do own[one.name] = true end
    for name in pairs(there) do
        local its = (ns.char.people[name] or ns.EMPTY).at
        if its and its.week == week and not own[name] then
            local group = ns.Queue.Group(name)
            can[name] = group ~= nil and ns.Queue.Way(group, mine) ~= nil
            list[#list + 1] = { name = name, have = math.min(its.have, its.need), need = its.need }
        end
    end
    table.sort(list, function(a, b)
        if can[a.name] ~= can[b.name] then return can[a.name] end
        if a.have ~= b.have then return a.have < b.have end
        return a.name < b.name
    end)
    return list
end

------------------------------------------------------------------ steps reached

-- Which steps he has is looked at anew. ns.char.feats: by the challenge's key { step (how many were reached as it was
-- looked at last), [number of a step] = when it was seen to be reached }.
local function Look()
    -- Before the game's own counts are there every figure would be too low, and all that comes with them news.
    if not (ns.char and ns.Recorder.Calm() and Game.Counted()) then return end
    figures = nil
    local kept, news, new = ns.char.feats, false, {}
    local own, ours = Teammates.Runs()
    local runs = { run = own.steps, ours = ours.steps }
    for _, list in ipairs(lists) do for _, feat in ipairs(list) do
        local figure, its = Mine()[feat.key] or 0, kept[feat.key]
        local many = Reached(feat, figure)
        if not its or feat.fair and not its.fair then
            -- Looked at for the first time, or counted in another way until now: what there is by now is no news. A step he
            -- still has keeps its day. Of the runs the log knows when.
            local before = its or ns.EMPTY
            its = { step = many, fair = feat.fair and true }
            for i = 1, many do its[i] = before[i] end
            kept[feat.key] = its
        end
        for i = 1, many do its[i] = its[i] or (runs[feat.key] or ns.EMPTY)[feat.steps[i]] end
        for i = its.step + 1, many do
            its[i], news = its[i] or Game.Time(), true
            if i == many then new[#new + 1] = { feat, i } end
        end
        its.step = math.max(its.step, many)
    end end
    for _, legend in ipairs({ true, false }) do                 -- the Legendary ones first
        for _, one in ipairs(new) do
            if Challenges.Legendary(one[1], one[1].steps[one[2]]) == legend then ns.News.Feat(one[1], one[2]) end
        end
    end
    telling.Tell(news)
    if news then ns.Soon(ns.Again) end
end
local looking = false
function Challenges.Anew()
    figures = nil
    if looking then return end
    looking = true
    ns.After(1, function()
        looking = false
        Look()
    end)
end
local function Changed()
    logged = nil
    Challenges.Anew()
end
ns.OnChange(Changed)
ns.On({ "UPDATE_FACTION", "CRITERIA_UPDATE", "QUEST_TURNED_IN" }, function() if ns.char then Challenges.Anew() end end)
-- The figures have settled after logging in (Recorder.lua): until then an older entry may still be put right, too.
function Challenges.Settled()
    settled = nil
    Changed()
end

------------------------------------------------------------------ for the page

-- What a challenge is called, what it counts, and that a figure of it was reached: "250 battlegrounds won".
function Challenges.Name(feat) return W.FEATS[feat.key] and W.FEATS[feat.key][1] or Game.FieldName(feat.key) or feat.key end
function Challenges.Tip(feat)
    return W.FEATS[feat.key] and W.FEATS[feat.key][2] or W.FEAT_FIELD:format(Game.FieldName(feat.key) or "")
end
-- What else there is to know of what counts, where there is anything.
function Challenges.Rule(feat) return (W.FEATS[feat.key] or ns.EMPTY).rule end
function Challenges.Did(feat, figure)
    local words = W.FEATS[feat.key] and W.FEATS[feat.key][3]
    if feat.key == "rank" then return W.RANK_TITLE:format(figure, Game.RankName(figure) or "") end
    if words then return figure == 1 and W.FEATS[feat.key][4] or words:format(ns.Thousands(figure)) end
    return W.FEAT_FIELD_WON:format(ns.Thousands(figure), Game.FieldName(feat.key) or "")
end
-- How many in a row it is right now; nil for what is no streak.
function Challenges.Now(feat) return Mine().now[feat.key] end
function Challenges.Get(key) return BY[key] end
function Challenges.Number(number)
    return number and (LIST[number] or number > MORE and (lists[2] or ns.EMPTY)[number - MORE]) or nil
end

-- What one has of a challenge, by what is known of him; of an older version's only his runs are. Nothing of one that his
-- version counts in another way.
local function Has(its, key)
    local feat = BY[key]
    local figure = ((feat.pve and its.pve or its).feats or ns.EMPTY)[key]
    if figure and feat.fair and Share.Above(feat.fair, its.version or "") then return 0 end
    if figure or feat.pve then return figure or 0 end
    if key == "run" then return its.runs and its.runs.best or 0 end
    if key == "ours" then return its.ours and its.ours.best or 0 end
    if key == "kills" then return its.kills or 0 end
    if key == "rank" then return its.rank or 0 end
    return 0
end
-- Everyone who has any of it, the most first, he himself among them: { name, its, me, figure } each.
function Challenges.Of(key)
    local list = {}
    for name, its in pairs(ns.char.people) do
        local figure = Has(its, key)
        if figure > 0 then list[#list + 1] = { name = name, its = its, figure = figure } end
    end
    local figure, me = Mine()[key] or 0, Share.Me()
    if figure > 0 and me then list[#list + 1] = { name = me, its = Share.Mine(), figure = figure, me = true } end
    table.sort(list, function(a, b)
        if a.figure ~= b.figure then return a.figure > b.figure end
        if a.me ~= b.me then return a.me == true end
        return a.name < b.name
    end)
    return list
end

------------------------------------------------------------------ what is shown of them

-- The picture of each, by its key; two: the Horde's and the other one. A battleground's own has that one's mark of honor.
local ICONS = { run = "Ability_Warrior_BattleShout", ours = "INV_Shirt_GuildTabard_01",
    best = "Achievement_BG_killingblow_most", clean = "Spell_Holy_DivineIntervention",
    most = "Achievement_BG_masterofallBGs", three = { "Achievement_BG_3flagcap_nodeaths", "INV_BannerPVP_01" },
    spree = "Ability_Warrior_BloodFrenzy", chests = 133608, streak = "Ability_Warrior_SavageBlow",
    whole = "Achievement_Arena_5v5_7", rank = "Achievement_RankedPvP_07", exalted = "Achievement_Reputation_08",
    won = { "INV_Jewelry_TrinketPVP_02", "INV_Jewelry_TrinketPVP_01" }, flags = { "INV_BannerPVP_01", "INV_BannerPVP_02" },
    bases = "INV_Misc_Key_14", held = "INV_Shield_05", blows = "Ability_Rogue_Eviscerate",
    kills = "INV_Misc_Bone_HumanSkull_02", alive = "Spell_Holy_DivineIntervention", world = "Ability_DualWield",
    zones = "INV_Misc_Map_01", arena = 133599, helped = "Ability_Warrior_Charge", duels = "INV_Sword_27",
    classes = "INV_Misc_Book_09", mates = "Spell_Holy_PrayerofSpirit", guild = "INV_Shirt_GuildTabard_01",
    weeks = "INV_Scroll_03",
    few = "Achievement_Arena_3v3_7", solo = "Ability_Warrior_StrengthOfArms", unhurt = "Spell_Holy_DivineIntervention",
    wipeless = "Achievement_Dungeon_GloryoftheRaider", half = "Achievement_Boss_Onyxia",
    standing = "Achievement_GuildPerk_EverybodysFriend", heads = "INV_Misc_Head_Dragon_01",
    cleared = "INV_Misc_Bone_ElfSkull_01", kinds = "INV_Misc_Map_01", top = "INV_Misc_Head_Dragon_Black",
    flawless = "Spell_Holy_DivineIntervention", full = "Ability_Creature_Cursed_02", day = "INV_Misc_PocketWatch_01",
    bosses = "Spell_Shadow_DeathScream", raids = "INV_Shield_06", guildruns = "INV_Shirt_GuildTabard_01",
    people = "Spell_Holy_PrayerofSpirit", keys = "INV_Misc_Key_13", epics = "INV_Chest_Plate16",
    factions = "INV_Jewelry_Amulet_04" }
function Challenges.Icon(feat)
    local its = ICONS[feat.key]
    if type(its) == "table" then its = its[Game.Alliance() and 2 or 1] end
    return tonumber(its) or its and "Interface\\Icons\\" .. its or ns.Art.Face(feat.key).marks
end

-- Those of the half in view: the challenges in the order of the page, or its Milestones (quiet).
local function List(quiet)
    local list = {}
    if not quiet then
        for i, key in ipairs(ORDER[ns.Pve() and "pve" or "pvp"]) do list[i] = BY[key] end
        return list
    end
    for _, feat in ipairs(lists[ns.Pve() and 2 or 1]) do list[#list + 1] = feat.quiet and feat or nil end
    return list
end
-- How far he is with each of them: { feat, figure, reached (how many of its steps), next (the step after those; nil: none),
-- at (when each was reached, as far as it is known) } each.
function Challenges.All(quiet)
    local list = {}
    for i, feat in ipairs(List(quiet)) do
        local figure = Mine()[feat.key] or 0
        local reached = Reached(feat, figure)
        list[i] = { feat = feat, figure = figure, reached = reached, next = feat.steps[reached + 1],
            at = ns.char.feats[feat.key] or ns.EMPTY }
    end
    return list
end
-- The challenges of that half in which one has a Legendary step, by what is known of him, or he himself (me): { feat, step
-- (the figure of the last one he reached) } each, in the same order.
function Challenges.Legends(its, me)
    local list = {}
    for _, feat in ipairs(List()) do
        local figure = me and Mine()[feat.key] or not me and Has(its, feat.key) or 0
        if Challenges.Legendary(feat, figure) then
            list[#list + 1] = { feat = feat, step = feat.steps[Reached(feat, figure)] }
        end
    end
    return list
end

-- What it knows, for the tests. Logged(): what is kept of the log, the same counted anew, and up to which entry it is
-- counted once and for all.
function Challenges.Parts()
    local function Both()
        local had = settled
        settled = nil
        local fresh = Logged()
        settled = had
        return logged, fresh, had and had.upto or 0
    end
    return { list = LIST, telling = telling, Words = Words, Look = Look, Logged = Both }
end
