local _, ns = ...

-- Two of the lists of the page Groups (Groups.lua): the groups the player has queued with, and everyone who was in one of
-- them, by his own history (Mates.lua): the games won and lost together, and when the last of them was. By either of these
-- they are sorted, to begin with the latest first. A group's row has the button that invites all of it who are online and
-- can come; a click on it opens the group: everyone who was in it, one under the other, with what gets the player hold of
-- each (Contact.lua), and over them the way to the games they played together. One player's row has the same in the list of
-- all. Of a stranger, who is in none of the game's lists, nobody knows whether he is online: his buttons are there, but
-- none is lit. Last of the groups is how he does alone.
-- On the stage is the group picked, to begin with the first, or the one of it, or of all, who was clicked on (Band.lua).
-- In the window's half for dungeons and raids these are the ones he did those with, with how many they cleared together.

local Fellows = {}
ns.Fellows = Fellows
local W, Game, Look, Art, Share, Queue = ns.W, ns.Game, ns.Look, ns.Art, ns.Share, ns.Queue
local Met, Mates, Band, Totals = ns.Met, ns.Mates, ns.Band, ns.Totals

local WIDE = Look.RIGHT - Look.LEFT                 -- how wide the part is that scrolls
local ROW, WHEEL = 46, 3 * 46                       -- how high a row is; how far a turn of the wheel goes
local ONE, TWO = 15, 32                             -- the middles of its two lines
local EMBLEM, SIZE, NUMBER, NAME, FIRST = 18, 13, 48, 56, 12        -- the emblem's middle and half its size; where the
                                                    -- number ends and the name begins; where a group's names do
local TOGETHER, REACH = 256, 268                    -- where the record and the day of the last game end, and the buttons of
                                                    -- a player's row begin
local PAD, OFF, SIGN, APART = 6, 8, 12, 8           -- the room at a row's end; two lines of names, so far from its middle;
                                                    -- the sign that a row opens; between what stands beside each other
local COLUMNS, SORTS = { "record", "last" }, { record = 430, last = 504 }   -- what they are sorted by, and where that ends
local TITLE, BEGINS = 122, 142                      -- of a group opened: the middle of its title, and the top of its rows
local PARTY = 5                                     -- as many a party holds

local room, pane, plate, all, games, title, note
local heads, rows, list, nobody = {}, {}, {}, {}
local kind                                          -- the list in view: "past", "players"; nil: none of them
local order = {}                                    -- the column each of them goes by
local picked = {}                                   -- the row picked in each: a group by the number of its first game in the
                                                    -- log, one by his place in the list of those met, or "alone"
local opened, one                                   -- whether the group picked is open; who of it was clicked on, by name
local now                                           -- how it stands with everyone, for one drawing (Queue.Reach)
local pve = false                                   -- whether it is the half for dungeons and raids
local function Book() return Mates.Of(pve) end      -- the sums the lists are made from

------------------------------------------------------------------ how it stands with them now

local function Names(with)
    local names, played = {}, {}
    for i, n in ipairs(with) do
        names[i] = Met.Get(n).name
        local its = Book().With(names[i])
        played[names[i]] = its and its.games or 0
    end
    table.sort(names, function(a, b)
        if played[a] ~= played[b] then return played[a] > played[b] end
        return a < b
    end)
    return names
end

-- Those of a group who can be invited now, or suggested to who leads the player's: the group each is of, but one alone; how
-- many of them at once; how; whether some were a moment ago; and whether all of it are in his group.
local function Open(names)
    local some, way, pressed, own = {}, nil, 0, true
    for _, name in ipairs(names) do
        local how, group = now.Stands(name)
        own = own and how == "own"
        if how == "there" then
            local its = group.many == 1 and Queue.Way(group, now.mine)
            if Queue.Pressed(name) then
                pressed = pressed + 1
            elseif its == "invite" or its == "suggest" or its == "pair" then
                some[#some + 1], way = group, its == "suggest" and its or "invite"
            end
        end
    end
    local places = now.mine.raid and Queue.Room(ns.EMPTY) or math.max(PARTY, now.mine.many + 1)
    return some, math.max(0, places - now.mine.many - pressed), way, pressed > 0, own
end

-- How one stands now, in a word, and its color; nil of whom nobody knows.
local function State(name)
    local how, of = now.Stands(name)
    if how == "inside" then return W.IN_FIELD:format(Totals.Short(Game.FieldName(of) or "", of)), Look.CREAM end
    return W.NOW_STANDS[how], how == "there" and Look.GREEN or Look.COLD
end

-- One player, for a tooltip: who he is, how he stands, and their games together.
function Fellows.TellPlayer(name, there)
    return Band.Tell(Band.Cast({ name }, there or Share.There(), ns.Pve())[1])
end

------------------------------------------------------------------ the button of a group

-- What it says that it does.
local function TellSome(names)
    local some, places, way = Open(names)
    if not some[1] then return { table.concat(names, ", "), long = true } end
    local who = {}
    for i, group in ipairs(some) do who[i] = group.leader end
    local tells = { names[2] and W.WAYS_SOME[way]:format(#some) or W.WAYS_IN[way],
        { table.concat(who, ", "), tone = Look.WHITE }, who[2] and W.THEM_TIPS[way] or W.WAY_TIPS[way], long = true }
    if #some > places and not now.mine.raid then tells[#tells + 1] = W.PARTY_TIP end
    if now.mine.queues[1] and not pve then tells[#tells + 1] = W.LATE_OWN[way] end
    return tells
end

local function PressSome(names)
    Look.Sound("IG_MAINMENU_OPTION_CHECKBOX_ON")
    now = Queue.Reach()
    local some, places = Open(names)
    for i = 1, math.min(places, #some) do Queue.Act(some[i], true) end
    ns.Redraw()
end

-- The button for all of a group who can come now, its right end there. Whether there is any, and whether they are his own.
local function PutSome(chip, names, right, y)
    local some, places, way, pressed, own = Open(names)
    if some[1] and places > 0 then
        chip.Put(names[2] and W.WAYS_SOME[way]:format(#some) or W.WAYS_IN[way], "RIGHT", right, y,
            { least = ns.Crews.BUTTON, pad = 10, lit = true })
        Look.Dim(chip, false)
    elseif pressed then
        chip.Put(W.PRESSED.invite, "RIGHT", right, y, { least = ns.Crews.BUTTON, pad = 10 })
        Look.Dim(chip, true)
    else
        chip:Hide()
        return false, own
    end
    return true, own
end

------------------------------------------------------------------ a row

local function Tell(row)
    local heads_ = pve and W.RUNS_HEADS or W.TIMES_HEADS
    if row.alone then
        return { W.ALONE, pve and W.ALONE_RUNS_TIP or W.ALONE_TIP, { heads_.last, Totals.When(row.sum.last) }, long = true }
    end
    if not row.group then
        local lines = Fellows.TellPlayer(row.names[1], now.there)
        if ns.Menu.Can(row.names[1], now) then lines[#lines + 1] = W.MENU_TIP end
        return lines
    end
    local tells, there = { table.concat(row.names, ", "), long = true }, {}
    for _, name in ipairs(row.names) do
        if now.there[name] then there[#there + 1] = name end
    end
    if there[1] then tells[2] = { W.ONLINE, table.concat(ns.Crews.Firsts(there), ", ") } end
    tells[#tells + 1] = { heads_.last, Totals.When(row.sum.last) }
    tells[#tells + 1] = W.OPEN_GROUP
    return tells
end

local function NewRow(content)
    local row = CreateFrame("Button", nil, content)
    Look.Ground(row)
    row.emblem = Look.Picture(row, nil, "ARTWORK", 0)
    row.signs = { row.emblem }
    row.number, row.name = Look.Write(row, Look.PLAIN, Look.COLD), Look.Write(row, Look.PLAIN, Look.CREAM)
    row.more, row.last = Look.Write(row, Look.SMALL, Look.CREAM), Look.Write(row, Look.SMALL, Look.COLD)
    row.who, row.state = Look.Write(row, Look.SMALL, Look.COLD), Look.Write(row, Look.SMALL, Look.CREAM)
    row.record, row.sign = Look.Record(row, Look.PLAIN), Look.Write(row, Look.LARGE, Look.GRAY)
    Look.Tip(row, function() return row.its and Tell(row.its) end)
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    ns.Script(row, "OnClick", function(_, button)
        local its = row.its
        if button == "RightButton" then
            return not (its.group or its.alone) and ns.Menu.Open(row, its.names[1])
        end
        Look.Sound("IG_CHARACTER_INFO_TAB")
        if opened then
            one = one ~= its.names[1] and its.names[1] or nil
        else
            picked[kind] = its.key
            opened, one = its.group == true, nil
            if opened then pane.offset = 0 end
        end
        ns.Redraw()
    end)
    row.chip = Look.Chip(row, function() PressSome(row.its.names) end, function() return TellSome(row.its.names) end)
    row.contact = ns.Contact(row)
    return row
end

-- A group's names by the first of each, in the colors of their classes: in one line, smaller, in two, or as many as there
-- is room for and how many more.
local function PutNames(row, names, right)
    local words, wide, middle = ns.Crews.Firsts(names), right - FIRST, ROW / 2
    for i, name in ipairs(names) do words[i] = ns.Crews.Colored(words[i], Met.Facts(name, now.there)) end
    row.name.size = Look.PLAIN
    local _, cut = Look.Say(row.name, table.concat(words, ", "), "LEFT", FIRST, middle, wide, Look.SMALL)
    row.more:SetShown(cut)
    if not cut then return end
    row.name.size = Look.SMALL
    -- As many as fit in a line from one of them on; the last line tells how many more there are.
    local function Line(text, y, from, last)
        local many = #words
        while true do
            local some = table.concat(words, ", ", from, many)
            if many < #words then some = some .. (last and ", " .. W.MORE_OF:format(#words - many) or ",") end
            local _, over = Look.Say(text, some, "LEFT", FIRST, y, wide)
            if not over or many == from then return many end
            many = many - 1
        end
    end
    local many = Line(row.name, middle - OFF, 1, false)
    if many < #words then Line(row.more, middle + OFF, many + 1, true) else row.more:Hide() end
end

-- One player: his rank, or what he plays, his name, and under it who he is and how he stands now; most, under: how far these
-- may reach.
local function PutPlayer(row, name, most, under)
    local facts = Met.Facts(name, now.there)
    local rank = facts.rank or 0
    if pve then
        ns.Crews.Signs(row, ((ns.char.people[name] or ns.EMPTY).pve or ns.EMPTY).plays or "", facts.class, ROW / 2)
    else
        Look.Cut(row.emblem, Art.Emblem(rank))
        Look.Around(row.emblem, EMBLEM, ROW / 2, SIZE)
        row.number:SetShown(rank > 0)
        if rank > 0 then Look.Say(row.number, tostring(rank), "RIGHT", NUMBER, ROW / 2) end
    end
    row.name.size = Look.PLAIN
    Look.Say(row.name, name, "LEFT", NAME, ONE, most - NAME, 11)
    Look.Tone(row.name, Share.Tone(facts))
    local race, _, class = Met.Body(name, facts, now.there)
    local who, words, tone = class and Share.Who({ race = race, class = class }) or nil, State(name)
    local long, needs = 0, words and Look.Say(row.state, words, "LEFT", NAME, TWO) + 4 or 0
    row.who:SetShown(who ~= nil)
    if who then
        local comma = words and "," or ""
        long = Look.Say(row.who, who .. comma, "LEFT", NAME, TWO)
        if long + needs > under - NAME then
            long = Look.Say(row.who, Share.Who({ class = class }) .. comma, "LEFT", NAME, TWO, under - NAME, 10)
        end
        long = long + 4
    end
    row.state:SetShown(words ~= nil and long < under - NAME - 20)
    if row.state:IsShown() then
        Look.Say(row.state, words, "LEFT", NAME + long, TWO, under - NAME - long, 9)
        Look.Tone(row.state, tone)
    end
end

local function PutRow(row, its, i)
    local sum, player = its.sum, not (its.group or its.alone)
    row.its = its
    row.Ground(WIDE, ROW, opened and its.names[1] == one or not opened and its.key == picked[kind], i % 2 == 1, 0.16)
    -- What stands in the upper line at its left or right.
    local under = player or sum ~= nil and sum.won + (pve and 0 or sum.lost) > 0
    row.last:SetShown(sum ~= nil)
    local last = sum and Look.Say(row.last, Totals.Ago(sum.last) or "", "RIGHT", TOGETHER, under and TWO or ROW / 2, 84, 10)
        or 0
    local record = Band.PutRecord(row.record, sum, pve, "RIGHT", TOGETHER, ONE)
    local most = TOGETHER - APART - (player and record or math.max(record, last))
    for _, piece in ipairs({ "emblem", "number", "who", "state" }) do row[piece]:SetShown(player) end
    for n = 2, #row.signs do row.signs[n]:Hide() end
    row.more:Hide()
    row.sign:SetShown(its.group == true)
    row.chip:Hide()
    row.contact.Hide()
    if player then
        PutPlayer(row, its.names[1], most, TOGETHER - APART - last)
        return row.contact.Put(its.names[1], now, REACH, ROW / 2, true)
    end
    Look.Tone(row.name, Look.CREAM)
    if its.alone then
        row.name.size = Look.PLAIN
        Look.Say(row.name, W.ALONE, "LEFT", FIRST, ROW / 2, most - FIRST, 11)
        return
    end
    PutNames(row, its.names, most)
    Look.Say(row.sign, W.OPENS_SIGN, "RIGHT", WIDE - PAD, ROW / 2 - 1)
    local button, own = PutSome(row.chip, its.names, WIDE - PAD - SIGN, ROW / 2)
    if own and not button then
        row.state:Show()
        Look.Say(row.state, W.YOUR_GROUP, "RIGHT", WIDE - PAD - SIGN, ROW / 2, ns.Crews.BUTTON, 11)
        Look.Tone(row.state, Look.COLD)
    end
end

local function Draw(offset)
    local n = 0
    for i, its in ipairs(list) do
        local at = (i - 1) * ROW
        if at + ROW > offset and at < offset + pane.high then
            n = n + 1
            rows[n] = rows[n] or NewRow(pane.content)
            Look.Place(rows[n], 0, at, WIDE, ROW)
            PutRow(rows[n], its, i)
            rows[n]:Show()
        end
    end
    for i = n + 1, #rows do rows[i]:Hide() end
end

------------------------------------------------------------------ the list

-- The rows: { key, sum (the record), names, group (true for one), alone (true for his own games) } each.
local function Gather()
    list = {}
    if kind == "past" then
        for i, group in ipairs(Book().Groups()) do
            list[i] = { key = group.first, sum = group, names = Names(group.with), group = true }
        end
    else
        for i, its in ipairs(Book().People()) do list[i] = { key = its.n, sum = its, names = { Met.Get(its.n).name } } end
    end
    if order[kind] == "record" then
        local at = {}
        for i, its in ipairs(list) do at[its] = i end
        table.sort(list, function(a, b)
            if a.sum.won ~= b.sum.won then return a.sum.won > b.sum.won end
            if a.sum.lost ~= b.sum.lost then return a.sum.lost < b.sum.lost end
            return at[a] < at[b]
        end)
    end
    local alone = kind == "past" and list[1] and Book().Alone()
    if alone then list[#list + 1] = { key = "alone", sum = alone, names = {}, alone = true } end
end

local function DrawHeads(on)
    for _, key in ipairs(COLUMNS) do
        local head, sorted = heads[key], (order[kind] or "last") == key
        head:SetShown(on)
        if on then
            head.Put((pve and W.RUNS_HEADS or W.TIMES_HEADS)[key], Look.LEFT + SORTS[key], Look.FIRST, "RIGHT",
                sorted and Look.BRIGHT or Look.COLD)
        end
        head.arrow:SetShown(sorted)
    end
end

local function Head(key)
    local head = Look.Word(room, Look.SMALL, function()
        if (order[kind] or "last") == key then return end
        Look.Sound("IG_CHARACTER_INFO_TAB")
        order[kind], pane.offset = key, 0
        ns.Redraw()
    end, function()
        local tip = (pve and W.RUNS_TIPS or W.TIMES_TIPS)[key]
        return { tip[1], tip[2], (order[kind] or "last") ~= key and W.SORT_TIP or nil, long = true }
    end)
    head.arrow = Look.Picture(head, Art.SORTED, "ARTWORK")
    head.arrow:SetTexCoord(0, 0.5625, 0, 1)
    Look.Place(head.arrow, -8, 7, 9, 8)
    heads[key] = head
end

-- Over a group that is open: the way back, the way to its games, what invites all of it who are online, and what it is.
local function DrawOver(its)
    plate:SetShown(opened)
    for _, piece in ipairs({ title, note, games, all }) do piece:SetShown(opened) end
    if not opened then return end
    games.Put(pve and W.THEIR_RUNS or W.THEIR_GAMES, "RIGHT", Look.RIGHT, Look.FIRST - 1)
    all.names = its.names
    PutSome(all, its.names, Look.RIGHT - games.wide - 8, Look.FIRST - 1)
    local many = #its.names + 1
    local long = Look.Say(title, (many > PARTY and W.RAID_OF or W.GROUP_OF):format(many), "LEFT", Look.LEFT, TITLE)
    local ago = Totals.Ago(its.sum.last) or ""
    Look.Say(note, (pve and W.LAST_RUN or W.LAST_GAME):format(ago == W.YESTERDAY and W.YESTERDAY_IN or ago), "LEFT",
        Look.LEFT + long + 12, TITLE + 1)
end

------------------------------------------------------------------ for the page

function Fellows.Make(page)
    room = Look.Room(page, 0)
    for _, key in ipairs(COLUMNS) do Head(key) end
    pane = ns.Pane(room, Look.LEFT, WIDE, WHEEL, Draw)
    plate = ns.Stage.Back(room, function() opened, one, pane.offset = false, nil, 0 end)
    all = Look.Chip(room, function() PressSome(all.names) end, function() return TellSome(all.names) end)
    games = Look.Chip(room, function()
        Look.Sound("IG_CHARACTER_INFO_TAB")
        if pve then ns.Journal.With(all.names) else ns.Days.With(all.names) end
        ns.Page("history")
    end, function()
        return { pve and W.THEIR_RUNS or W.THEIR_GAMES, pve and W.THEIR_RUNS_TIP or W.THEIR_GAMES_TIP, long = true }
    end)
    title, note = Look.Write(room, Look.LARGE, Look.GOLD), Look.Write(room, Look.SMALL, Look.COLD)
    for _, its in ipairs({ "past", "players" }) do
        nobody[its] = ns.Nobody(room, W.NO_PAST[its], W.NO_PAST_HOW)
        nobody["pve " .. its] = ns.Nobody(room, W.NO_PAST[its], W.NO_ALLIES_HOW)
    end
end

-- One of the two in view, or neither (nil). What of it is picked goes to the stage: what the page says there (Band.Put); nil
-- where the list is empty.
function Fellows.Put(which)
    Fellows.Turned()
    if which ~= kind then
        opened, one = false, nil
        if which then pane.offset = 0 end
    end
    kind = which
    room:SetShown(kind ~= nil)
    if not kind then return nil end
    now = Queue.Reach()
    Gather()
    local its
    for _, row in ipairs(list) do
        if row.key == picked[kind] then its = row end
    end
    opened = opened and its ~= nil and its.group == true
    its = its or list[1]
    picked[kind] = its and its.key or nil
    DrawHeads(its ~= nil and not opened)
    DrawOver(its)
    if opened then
        list = {}
        for i, name in ipairs(its.names) do list[i] = { key = name, names = { name }, sum = Book().With(name) } end
    end
    pane.high = Look.FOOT - (opened and BEGINS or Look.TOP)
    pane.Put(opened and BEGINS or Look.TOP, pane.high)
    pane.Set(#list * ROW)
    for key, words in pairs(nobody) do words.Show(key == (pve and "pve " or "") .. kind and not its) end
    if not its then return nil end
    if one or kind == "players" then
        local name = one or its.names[1]
        return { names = { name }, sum = Book().With(name), does = Met.Of(name), pve = pve }
    end
    local names = { Share.Me() or "" }
    for _, name in ipairs(its.names) do names[#names + 1] = name end
    return { names = names, sum = its.sum, pve = pve }
end
-- The window's other half is in view: nothing of what was picked in the first one is there. Whether it is.
function Fellows.Turned()
    if pve == ns.Pve() then return false end
    pve = ns.Pve()
    Fellows.Off()
    return true
end
-- A group, by the number of its first game in the log: open as the list of them is put next.
function Fellows.Find(first)
    Fellows.Turned()
    kind, opened, one, picked.past, pane.offset = "past", true, nil, first, 0
end
-- Whether a group is open: its way back stands where the words of the lists are.
function Fellows.Opened() return kind ~= nil and opened == true end

-- What was picked is forgotten as the window closes.
function Fellows.Off() picked, order, opened, one = {}, {}, false, nil end

-- Its pieces, for the tests.
function Fellows.Parts()
    return { room = room, pane = pane, heads = heads, rows = rows, list = list, nobody = nobody, plate = plate, all = all,
        games = games, title = title, note = note, opened = opened, one = one, picked = picked[kind or ""] }
end
