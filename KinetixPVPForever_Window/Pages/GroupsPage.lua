local _, ns = ...
if not ns.NAME then return end

-- The page Groups, to get together with others. At the right one of three lists: who is up for something now (Queue.lua), in
-- a part for each kind of place, those who ask to join him before all of them; the groups he has played with, by his own
-- history (Teammates.lua); and everyone who was in one of those. On the PVE tab these are the dungeons and raids.
-- At the left he stands with his group, or while he is alone with the first of those who are up for something; under them
-- what he is up for himself, or in the queue for, and the button to the page where he says so (LookPage.lua). Of the groups
-- he has played with it is the one picked that stands there, with how they did together, the way to those games, and the
-- button that invites all of it who can come.
-- here.list: "now", "past" or "players"; here.pick: the group picked, by the number of its first game in the log, or
-- "alone".

local GroupsPage = {}
ns.GroupsPage = GroupsPage
local W, Game, Look, Style, Share, Queue = ns.W, ns.Game, ns.Look, ns.Style, ns.Share, ns.Queue
local Rows, GroupRows, GroupText, PersonRows, Party = ns.Rows, ns.GroupRows, ns.GroupText, ns.PersonRows, ns.Party
local Teammates, WorldFights, Dungeons, Totals, PageTotals, Dates, KnownPlayers = ns.Teammates, ns.WorldFights, ns.Dungeons,
    ns.Totals, ns.PageTotals, ns.Dates, ns.KnownPlayers

local LISTS = { "now", "past", "players" }
local HE, THEN = { 262, 478, 329 }, { 262, 474, 300 }   -- where he stands, and how tall, now and in a group of the past;
local ASIDE = 200                                   -- with one other alone he stands here
local DIM, FALLS = { pvp = 0.92, pve = 0.72 }, 420  -- how bright what is behind them is, and where it begins to go dark
local MIDDLE, NAMES, UNDER = 262, 479.4, 501.7      -- the middle of all that is written; under them their names, and their
                                                    -- records
local LINE, BUTTON = 521, { 162, 540, 200, 34 }     -- what he is up for; and the button
local BIG, LINK = 523, 571.7                        -- how they did together; the way to those games
local MOST = 3                                      -- so many of a group are named in a row
local PARTY = 5                                     -- as many a party holds
local EACH = 20                                     -- the page counts the minutes: so often it is drawn anew
-- The parts of the first list, by what they are for, and the names over them; the first is of who asks to join him.
local PARTS = { pvp = { "asks", "bg", "world", "week" }, pve = { "asks", "raid", "dungeon" } }
local TITLES = { asks = W.YOUR_GROUP, bg = W.FIELDS, world = W.WORLD, week = W.QUESTS, raid = W.RUN_KINDS.raid,
    dungeon = W.RUN_KINDS.now }

local mine, reach                                   -- himself (Queue.Mine), and how it stands with everyone (Queue.Reach)
local parts, more, others, places                   -- who is up for something, by the part; how many are online besides;
                                                    -- whom "Invite all" is about, and how many of them at once
local list, picked                                  -- the groups or the players of the other two lists; the group picked
local people                                        -- who stands at the left (Party.Of)
local asked = false                                 -- he is on the page, and the game was asked for the guild anew

local function Half() return ns.Pve() and "pve" or "pvp" end
local function Book() return Teammates.Of(ns.Pve()) end     -- the sums of his games, or of his runs

------------------------------------------------------------------ who is up for something now

-- In which part a group stands: by what it is up for first, or that it fights somewhere; nil for one that is only online.
local function Part(group)
    if not group.pve and WorldFights.In(group) then return "world" end
    if group.state == "online" then return nil end
    local key = group.fields[1] and group.fields[1].key
    local its = Dungeons.Get(key)
    if its then return its.raid and "raid" or "dungeon" end
    return key == Game.WORLD and "world" or key and key:find("^week") and "week" or "bg"
end

-- Within a part who calls for help comes first, then those he can join, those he can invite, and those there is no way with.
local function Place(group)
    if not group.pve and WorldFights.Caller(group) then return 0 end
    local way = Queue.Pressed(group.leader) or Queue.Way(group, mine)
    return (way == "ask" or way == "pair") and 1 or way and 2 or 3
end

local function Gather()
    local pve, at, seen = ns.Pve(), {}, {}
    parts, more = {}, 0
    others, places = Queue.Others(reach.groups, mine, pve and mine.runs or nil)
    local function Add(part, group)
        parts[part] = parts[part] or {}
        table.insert(parts[part], group)
        for _, name in ipairs(group.names) do seen[name] = true end
    end
    for i, name in ipairs(Queue.Wants(mine)) do
        local group = { leader = name, names = { name }, many = 1, state = "asks", fields = {}, pve = pve or nil,
            level = GroupRows.Its(name).level }
        at[group] = i
        Add("asks", group)
    end
    for i, group in ipairs(reach.groups) do
        local part = not seen[group.leader] and Part(group)
        at[group] = Place(group) * 1000 + i
        if part then Add(part, group) end
    end
    for _, some in pairs(parts) do table.sort(some, function(a, b) return at[a] < at[b] end) end
    -- Those inside a battleground stand behind them.
    for _, its in ipairs(reach.playing) do Add("bg", its) end
    for _, one in ipairs(mine.names) do seen[one.name] = true end
    for _, one in ipairs(Share.List(not pve and KnownPlayers.Others() or nil)) do
        if one.online and not one.me and not seen[one.name] then more = more + 1 end
    end
end

------------------------------------------------------------------ himself, at the left

-- What he is up for, in the queue for or inside, in a line; its tooltip; and whether he can still say what he is up for.
local function Own()
    local run, number = nil, nil
    if ns.Pve() then run, number = ns.Runs.Now() end
    if run then
        local its = ns.RunTotals.Run(number)
        local name = W.IN_FIELD:format(Dungeons.Brief(its.name))
        return its.killed > 0 and its.of and W.AT_CLOCK:format(name, W.BOSSES_OF:format(its.dead, its.of)) or name,
            { its.name, Totals.Span(its.spent, true) }, true
    end
    local fields = ns.Pve() and mine.runs or mine.inside and { mine.inside } or mine.queues[1] and mine.queues
        or mine.looking
    if not fields[1] then return nil, nil, true end
    local waits = fields == mine.queues
    local lines = { mine.inside and not ns.Pve() and W.IS_NOW.inside or waits and W.IS_NOW.queue
        or W.LOOKING[mine.many > 1 and 2 or 1], long = true }
    for _, its in ipairs(fields) do
        local long, usual = GroupRows.Minutes(its.at), waits and PageTotals.Queued(its.key).wait
        if usual then long = W.USUALLY:format(long, GroupRows.Minutes(Game.Time() - usual)) end
        lines[#lines + 1] = { Game.FieldName(its.key) or "", long }
        if its.listed then lines[#lines + 1] = W.LISTED end
    end
    if mine.inside and not ns.Pve() then
        return W.AT_CLOCK:format(W.IN_FIELD:format(Game.FieldName(mine.inside.key) or ""),
            GroupRows.Minutes(mine.inside.at)),
            lines, false
    end
    local words = W.TELL_GUILD[waits and "queue" or "look"]:format(GroupRows.Names(fields))
    if waits then words = W.AT_CLOCK:format(words, GroupRows.Minutes(fields[1].at)) end
    return words, lines, not waits
end

-- What tells the guild in its chat what he is up for; nil where he can not now.
local function Tell(After)
    local pve = ns.Pve()
    if not Queue.CanSay(pve) then return nil end
    return { W.TELL, function()
        Look.Sound("IG_MAINMENU_OPTION_CHECKBOX_ON")
        Queue.Say(pve)
        if After then After() end
        ns.Redraw()
    end, function()
        local free = ns.GuildChat.Can()
        return { W.TELL, { Queue.Words(pve), tone = Look.WHITE }, free and W.TELL_TIP or W.TELL_FIELD_TIP, W.TELL_INV,
            long = true }
    end }
end
GroupsPage.Say = Tell

-- Under everyone but himself his name; with: how they did with him, too; many: how many the group is, told where they do not
-- all stand there.
local function Named(pen, with, many)
    if ns.Minimal() then return end
    Party.Crests(pen, people)
    if (many or 0) > #people then
        pen:Text(W.SIZES[many > PARTY and 2 or 1]:format(many), "CENTER", MIDDLE, UNDER, Style.LINE, Style.DIM)
    end
    local its = #people > 3 and { wide = 80, least = 12 } or { wide = 160 }
    for i = 2, #people do
        local one = people[i]
        local x, sum = Party.Place(i - 1, #people - 1), with and Book().With(one.name)
        pen:Text(GroupRows.Short(one.name), "CENTER", x, NAMES, Style.NAME, Style.Class(one.class), its)
        if sum then
            local words = ns.Pve() and W.SMALL:format(GroupRows.Record(sum, true)) or Style.Record(sum.won, sum.lost)
            pen:Text(words, "CENTER", x, UNDER, Style.LINE)
        end
        pen:Spot(x - 42, NAMES - 14, 84, sum and 46 or 28, { Click = function() ns.Go("people", { pick = one.name }) end,
            Tip = function() return PersonRows.Tell(PersonRows.One(one.name)) end })
    end
end

-- Who stands there: the player with some others, or alone, as he does on the pages about himself.
local function On(names, stand, x)
    people = Party.Of(names, reach.there)
    local left = { dim = DIM[Half()], falls = FALLS, x = x or stand[1], y = stand[2],
        high = #people > 3 and Party.FULL or stand[3] }
    if #people > 1 then left.none, left.party = true, { people = people, x = left.x, y = left.y, high = left.high } end
    return left
end

-- The left of this page and of the one where he says what he is up for (name: of the page): he with his group, or with
-- those he can get together with, unless he is inside something without them; under them what he is up for, and button, or
-- what is said in its place (words). In the minimal view, where nobody stands, his group's names or that of the page.
function GroupsPage.Together(name, button, words)
    local names = {}
    for i = 2, #mine.names do names[i - 1] = mine.names[i].name end
    local called = names[1] and ns.GroupUp.Names(names, true) or name
    if not (names[1] or mine.inside or ns.Runs.Now()) then
        for _, part in ipairs(PARTS[Half()]) do
            for _, group in ipairs(parts[part] or ns.EMPTY) do
                if #names < 2 then names[#names + 1] = group.leader end
            end
        end
    end
    local line, tip = Own()
    local left = On(names, HE)
    if ns.Minimal() then
        left.name, left.line, left.button = called, line or words, button
        return left
    end
    function left.Draw(pen)
        Named(pen, nil, mine.many)
        if line then
            local long = pen:Text(line, "CENTER", MIDDLE, LINE, Style.LINE, nil, { wide = Style.LAST - 2 * Style.LEFT })
            pen:Spot(MIDDLE - long / 2 - 8, LINE - 13, long + 16, 26, { Tip = function() return tip end })
        end
        if button then
            pen:Button(button[1], BUTTON[1], BUTTON[2], BUTTON[3], BUTTON[4],
                { lit = true, Click = button[2], Tip = button[3], dim = button.dim })
        elseif words then
            pen:Text(words, "CENTER", MIDDLE, BUTTON[2] + BUTTON[4] / 2, Style.LINE, nil,
                { wide = Style.LAST - 2 * Style.LEFT })
        end
    end
    return left
end

-- All that both are drawn from, once for each drawing.
function GroupsPage.Fresh()
    reach = PersonRows.Fresh()
    mine = reach.mine
    Gather()
    return mine, reach, parts
end

local function Now()
    local _, _, open = Own()
    return GroupsPage.Together(W.PAGES.groups, open and { W.PAGES.look, function() ns.Go("look") end,
        function() return { W.PAGES.look, Share.On("queue") and W.LOOK_PAGE_TIP or W.SHARES_NOTHING, long = true } end }
        or Tell())
end

------------------------------------------------------------------ the groups of the past, at the left

-- Those of a group who can be invited now, or suggested to who leads the player's: the group each is of, but one alone; how
-- many of them at once; how; and whether some were a moment ago.
local function Open(names)
    local some, way, pressed = {}, nil, 0
    for _, name in ipairs(names) do
        local how, group = reach.Stands(name)
        if how == "there" then
            local its = group.many == 1 and Queue.Way(group, mine)
            if Queue.Pressed(name) then
                pressed = pressed + 1
            elseif its == "invite" or its == "suggest" or its == "pair" then
                some[#some + 1], way = group, its == "suggest" and its or "invite"
            end
        end
    end
    local room = mine.raid and Queue.Room(ns.EMPTY) or math.max(PARTY, mine.many + 1)
    return some, math.max(0, room - mine.many - pressed), way, pressed > 0
end

-- The button for all of them who can come: { words, Click, Tip, dim }; nil for nobody.
local function Again(names)
    local some, room, way, pressed = Open(names)
    if not some[1] or room == 0 then
        return pressed and { W.PRESSED.invite, nil, function() return { table.concat(names, ", "), long = true } end,
            dim = true } or nil
    end
    local words = W.WAYS_IN[way]
    if some[2] then words = way == "invite" and #some == #names and W.INVITE_ALL or W.WAYS_SOME[way]:format(#some) end
    return { words, function()
        Look.Sound("IG_MAINMENU_OPTION_CHECKBOX_ON")
        for i = 1, math.min(room, #some) do Queue.Act(some[i], true) end
        ns.Redraw()
    end, function()
        local who = {}
        for i, group in ipairs(some) do who[i] = group.leader end
        local lines = { words, { table.concat(who, ", "), tone = Look.WHITE },
            who[2] and W.THEM_TIPS[way] or W.WAY_TIPS[way], long = true }
        if #some > room and not mine.raid then lines[#lines + 1] = W.PARTY_TIP end
        if mine.queues[1] and not ns.Pve() then lines[#lines + 1] = W.LATE_OWN[way] end
        return lines
    end }
end

-- How many of them he played, by the place, for a tooltip.
local function Each(lines, sum)
    local keys = {}
    for key in pairs(sum.fields) do keys[#keys + 1] = key end
    table.sort(keys, function(a, b)
        local one, two = sum.fields[a].games, sum.fields[b].games
        if one ~= two then return one > two end
        return a < b
    end)
    for _, key in ipairs(keys) do
        lines[#lines + 1] = { Totals.Short(Game.FieldName(key) or "", key), GroupRows.Record(sum.fields[key], ns.Pve()) }
    end
end
local function Told(its)
    if its.key == "alone" then
        return { W.ALONE, ns.Pve() and W.ALONE_RUNS_TIP or W.ALONE_TIP, long = true }
    end
    local lines, there = { W.AND_YOU:format(table.concat(its.names, ", ")), long = true }, {}
    for _, name in ipairs(its.names) do there[#there + 1] = reach.there[name] and name or nil end
    if there[1] then lines[2] = { W.ONLINE, table.concat(GroupText.Firsts(there), ", "), tone = Look.GREEN } end
    return lines
end
local function TellSum(its)
    local lines = Told(its)
    Each(lines, its.sum)
    lines[#lines + 1] = { ns.Pve() and W.LAST_RUN or W.LAST_GAME, Dates.When(its.sum.last) }
    return lines
end

-- The large figure: how they did, or how he does alone. In dungeons and raids how many they have cleared; where that is
-- none, how many they were in.
local function Sum(its)
    local sum, alone = its.sum, its.key == "alone"
    local big, after = Style.Record(sum.won, sum.lost), alone and W.SO_ALONE or W.SO_TOGETHER
    if ns.Pve() and sum.won > 0 then
        big, after = sum.won, alone and W.CLEARED_ALONE or W.CLEARED_TOGETHER
    elseif ns.Pve() then
        big, after = sum.games, (alone and W.TRIED_ALONE or W.TRIED_TOGETHER)[sum.games == 1 and 1 or 2]
    end
    return { big = big, after = after, Tip = function() return TellSum(its) end }
end

local function Past()
    if not picked then return On(ns.EMPTY, HE) end
    local its, pve, alone = picked, ns.Pve(), picked.key == "alone"
    local left, sum = On(its.names, THEN, #its.names == 1 and ASIDE or nil), Sum(its)
    local link = not alone and { pve and W.RUNS_TOGETHER or W.GAMES_TOGETHER, function()
        ns.Go("history", { with = its.names })
    end, function() return { pve and W.THEIR_RUNS_TIP or W.THEIR_GAMES_TIP, long = true } end } or nil
    local button = not alone and Again(its.names) or nil
    if ns.Minimal() then
        for key, value in pairs(sum) do left[key] = value end
        left.name, left.link, left.button = alone and W.ALONE or ns.GroupUp.Names(its.names, true), link, button
        return left
    end
    function left.Draw(pen)
        Party.Crests(pen, people)
        ns.Stage.Big(pen, sum, BIG)
        if link then
            pen:Word(link[1], "LEFT", Style.LEFT, LINK, Style.LINE, { arrow = true, Click = link[2], Tip = link[3] })
        end
        if button then ns.Stage.Button(pen, button) end
    end
    return left
end

-- Of the players the two he has played with most.
local function Players()
    local names = {}
    for i = 1, math.min(2, #list) do names[i] = list[i].names[1] end
    local left = On(names, HE)
    if ns.Minimal() then left.name = W.LISTS.players end
    function left.Draw(pen) Named(pen, true) end
    return left
end

-- The groups or the players, those he has played with most first, of these the latest: { key, sum (the record), names }
-- each; behind the groups how he does alone.
local function Before(here)
    list, picked = {}, nil
    if here.list == "past" then
        for i, group in ipairs(Book().Groups()) do
            list[i] = { key = group.first, sum = group, names = Book().Names(group.with) }
        end
    else
        for i, its in ipairs(Book().People()) do
            list[i] = { key = its.n, sum = its, names = { KnownPlayers.Get(its.n).name } }
        end
    end
    local at = {}
    for i, its in ipairs(list) do at[its] = i end
    table.sort(list, function(a, b)
        if a.sum.games ~= b.sum.games then return a.sum.games > b.sum.games end
        return at[a] < at[b]
    end)
    if here.list ~= "past" then return end
    local alone = list[1] and Book().Alone()
    if alone then list[#list + 1] = { key = "alone", sum = alone, names = {} } end
    for _, its in ipairs(list) do
        if its.key == here.pick or not picked then picked = its end
    end
end

function GroupsPage.Left(here)
    here.list = here.list or "now"
    GroupsPage.Fresh()
    if here.list == "now" then return Now() end
    Before(here)
    return here.list == "past" and Past() or Players()
end

------------------------------------------------------------------ the lists

-- What invites all who are up for the same as he is, where there are several; over the part they are in.
local function InviteAll(part)
    if #others < 2 or places == 0 then return nil end
    for _, group in ipairs(parts[part]) do
        if group == others[1] then
            return { W.INVITE_ALL_OF:format(#others), function()
                Look.Sound("IG_MAINMENU_OPTION_CHECKBOX_ON")
                Queue.InviteAll(ns.Pve())
                ns.Redraw()
            end, function()
                local names, lines = {}, { W.INVITE_ALL, long = true }
                for i, its in ipairs(others) do names[i] = its.leader end
                lines[2] = { table.concat(names, ", "), tone = Look.WHITE }
                lines[3] = ns.Pve() and W.INVITE_ALL_RUN_TIP or W.INVITE_ALL_TIP
                if #others > places and not mine.raid then lines[#lines + 1] = W.PARTY_TIP end
                if mine.queues[1] and not ns.Pve() then lines[#lines + 1] = W.LATE_OWN.invite end
                return lines
            end, plain = true }
        end
    end
end

local function ListNow(rows)
    for _, part in ipairs(PARTS[Half()]) do
        local some = parts[part]
        if some then
            rows[#rows + 1] = Rows.Heading({ words = TITLES[part], gap = 17, link = InviteAll(part) })
            for i, group in ipairs(some) do
                -- One who is up for the world alone needs no word of that under its heading, but where he is.
                local row = GroupRows.Row(group, mine, part == "world" and not group.fields[2] and Game.WORLD or nil)
                row.high, row.gap = 52, i == 1 and 0 or 5
                rows[#rows + 1] = row
            end
        end
    end
    local some = rows[1] ~= nil
    if not some then
        rows[1] = Rows.Nobody(ns.Pve() and W.NO_SEEKERS or W.NO_GROUPS, ns.Pve() and W.NO_SEEKERS_HOW or W.NO_GROUPS_HOW)
    end
    if more > 0 and not mine.inside then
        local words = (some and W.MORE_ONLINE or W.MANY_ONLINE):format(more)
        rows[#rows + 1] = Rows.Links({ gap = 14, { words, function() ns.Go("people") end,
            function() return { W.PAGES.people, W.PAGE_TIPS.people, long = true } end } })
    end
end

-- "7–3", or "3 cleared".
local function Record(sum)
    if not ns.Pve() then return Style.Record(sum.won, sum.lost) end
    return sum.won > 0 and W.SO_CLEARED_MANY:format(ns.Thousands(sum.won)) or nil
end

-- Of a group those named by whom he has played with most, and how many more there are.
local function Group(its, here)
    local words = {}
    for i, first in ipairs(GroupText.Firsts(its.names)) do
        words[i] = i <= MOST and GroupText.Colored(first, KnownPlayers.Facts(its.names[i], reach.there)) or nil
    end
    local named = table.concat(words, ", ")
    if #its.names > MOST then named = W.NAMES_MORE:format(named, #its.names - MOST) end
    local there = false
    for _, name in ipairs(its.names) do there = there or reach.there[name] ~= nil end
    return Rows.Plain({ words = its.key == "alone" and W.ALONE or named, on = there, lit = its == picked,
        figure = Record(its.sum), Tip = function() return TellSum(its) end, Click = function()
            Look.Sound("IG_CHARACTER_INFO_TAB")
            here.pick = its.key
            ns.Redraw()
        end })
end
local function Player(its)
    local row = PersonRows.Row(PersonRows.One(its.names[1]), { figure = Record(its.sum), state = "" })
    row.high, row.gap = 41, 5
    return row
end

function GroupsPage.Right(here)
    local rows = { choices = {}, picked = here.list }
    for i, key in ipairs(LISTS) do rows.choices[i] = { key, W.LISTS[key] } end
    function rows.Pick(key) here.list, here.pick = key, nil end
    function rows.Tip(key) return { W.LISTS[key], (ns.Pve() and W.PVE_LIST_TIPS or W.LIST_TIPS)[key], long = true } end
    if here.list == "now" then
        ListNow(rows)
        return rows
    end
    for i, its in ipairs(list) do rows[i] = here.list == "past" and Group(its, here) or Player(its) end
    if not rows[1] then rows[1] = Rows.Nobody(W.NO_PAST[here.list], ns.Pve() and W.NO_ALLIES_HOW or W.NO_PAST_HOW) end
    return rows
end

------------------------------------------------------------------ the page

-- As it comes into view the game is asked for the guild anew; while it is there the minutes go on.
local function Count()
    local key = ns.InView()
    asked = key == "groups" or key == "look"
    if not asked then return end
    ns.Again()
    ns.After(EACH, Count)
end
function GroupsPage.Show(on)
    if not on or asked then return end
    asked = true
    Share.Ask()
    ns.After(EACH, Count)
end

ns.Pages.Add(GroupsPage, { key = "groups", menu = 70, many = Queue.Count })
