local _, ns = ...

-- The page Groups: to get into a battleground together. Its three lists are picked by the words above them: who is up for
-- one now (Queue.lua), the groups he has queued with, and everyone who was in one of those (Fellows.lua).
-- The first of them: at its top the four battlegrounds and World PVP as he stands to them: a click on one tells the others
-- that he is up for it, and lit are those he is up for, in the queue for or inside. Under them is one list of the others
-- (Crews.lua): who calls for help or asks to join him, then those he can join, by who leads them, with what they are for;
-- then who is online and up for no battleground, and what they do; then who is inside a battleground.
-- On the stage are he himself and his group, before the battleground it is about, with how long they have been in the queue
-- and how long that takes as a rule; his rank while he is alone and up for nothing; or whichever row he clicks on, until he
-- clicks on it again (Band.lua).
-- In the window's half for dungeons and raids it is the same page of these (Seek.lua): in place of the five the raids and
-- the dungeons for his level, lower ones, and at the end of the line over them the roles: those he plays, or, where he has
-- a group that looks for more, those it still needs. In a dungeon the stage tells how the run goes.

local Groups = {}
ns.Groups = Groups
local W, Game, Look, Share, Queue, Totals = ns.W, ns.Game, ns.Look, ns.Share, ns.Queue, ns.Totals
local Band, Fellows, Mates, Crews, Seek, Roles = ns.Band, ns.Fellows, ns.Mates, ns.Crews, ns.Seek, ns.Roles

local WIDE = Look.RIGHT - Look.LEFT                 -- how wide a row is
local LISTS = { "now", "past", "players" }
local UP = 114                                      -- the middle of the line over the five
local TILES, STEP = 126, 102                        -- the five (Tile.lua): their top, and from one to the next
local LOW, DOWN, FIVE = 36, 40, 5                   -- the dungeons: how high one is, from one line of them to the next, and
                                                    -- how many are in one
local LIST, ROW, WHEEL = 200, ns.Crews.HIGH, 3 * ns.Crews.HIGH      -- the list's top, how high a row is, how far a turn of
                                                    -- the wheel goes
local SIGN, BESIDE = 10, 27                         -- half the size of a role's sign, and from one to the next
local EACH = 20                                     -- the page counts the minutes: so often it is drawn anew
local KEYS = { inside = "inside", queue = "queues", look = "looking" }

local page, views, here, up, say, all, quiet, pane, nobody, nowhere, plays, none
local room, block                                   -- the stage while there is nothing but his rank to tell
local tiles, signs, rows, there = {}, {}, {}, {}      -- and those online, as of the last drawing
local pve, keys = false, {}                         -- whether it is the half for dungeons and raids; what the tiles are of
local list, mine = {}, nil                          -- the rows: a group (Queue.lua), or those inside one battleground
local state                                         -- how he stands: "inside", "queue", "look"; nil: up for nothing
local others, places                                -- whom "Invite all" is about, how many of them at once (Queue.lua)
local view, picked = "now", nil                     -- the list in view; of the first, the row he clicked on: by who leads
                                                    -- the group, or by the battleground
local told                                          -- whether the stage tells of someone (Band.lua), not of his rank alone

local Minutes = Crews.Minutes

------------------------------------------------------------------ himself: what he is up for

-- Whether he is inside one of them, in the queue for it, or says he is up for it; and since when.
local function Stands(key)
    if pve then
        for _, its in ipairs(mine.runs) do
            if its.key == key then return "look", its end
        end
        return nil
    end
    if mine.inside and mine.inside.key == key then return "inside", mine.inside end
    for _, how in ipairs({ "queue", "look" }) do
        for _, its in ipairs(mine[KEYS[how]]) do
            if its.key == key then return how, its end
        end
    end
end

local function Can(key) return Queue.CanLook(key, mine) end

-- A dungeon or raid, with all there is of it, and why he can not pick it, or what comes of it.
local function TellRun(key)
    local how, its = Stands(key)
    local lines = ns.Overview.Tell(ns.Dungeons.Get(key))
    lines.long = true
    if how then lines[#lines + 1] = { W.LOOKING[mine.many > 1 and 2 or 1], Minutes(its.at) } end
    if its and its.listed then lines[#lines + 1] = W.LISTED end
    if not Share.On("queue") then
        lines[#lines + 1] = W.SHARES_NOTHING
    elseif Can(key) and not (its and its.listed and not ns.char.seeks) then
        lines[#lines + 1] = how and W.LOOK_OFF_TIP or W.LOOK_TIP
    elseif mine.many >= Game.ROOMS[key][1] then
        lines[#lines + 1] = W.GROUP_FULL
    end
    return lines
end

local function TellTile(tile)
    local key = tile.key
    if pve then return TellRun(key) end
    local how, its = Stands(key)
    local size, lines = Game.ROOMS[key], { Game.FieldName(key) or "", long = true }
    if how == "queue" then
        lines[#lines + 1] = { W.WAITED, Minutes(its.at) }
        if its.average then lines[#lines + 1] = { W.USUAL, Minutes(Game.Time() - its.average) } end
    end
    lines[#lines + 1] = { W.LEVELS, size[2] < 60 and W.FROM_TO:format(size[2], 60) or "60" }
    if key == Game.WORLD then lines[2] = W.UP_WORLD else lines[#lines + 1] = { W.TOGETHER, tostring(size[1]) } end
    if not Share.On("queue") then
        lines[#lines + 1] = W.SHARES_NOTHING
    elseif Can(key) then
        lines[#lines + 1] = how == "look" and W.LOOK_OFF_TIP or W.LOOK_TIP
    end
    return lines
end

local function Tile(i)
    tiles[i] = ns.Tile(here, TellTile, function(tile)
        Look.Sound(Stands(tile.key) and "IG_MAINMENU_OPTION_CHECKBOX_OFF" or "IG_MAINMENU_OPTION_CHECKBOX_ON")
        Queue.Look(tile.key)
        ns.Redraw()
    end)
end

-- One of them: lit while he is up for it, in its queue or inside.
local function PutTile(i)
    local key = keys[i]
    if not tiles[i] then Tile(i) end
    tiles[i].Put(key, Totals.Short(Game.FieldName(key) or "", key), Look.LEFT + (i - 1) % FIVE * STEP,
        TILES + math.floor((i - 1) / FIVE) * DOWN, { lit = Stands(key) ~= nil, can = Can(key), high = pve and LOW or nil })
end

-- The signs of the roles, the last one's right end there: alone those of his class, where it has more than one, lit are
-- those he plays; where his group looks for more all three, lit those it needs. Where the words before them begin.
local function PutRoles(right)
    local some = ""
    if pve and mine.many > 1 then
        some = state == "look" and ns.char.seeks and table.concat(Roles.ALL) or ""
    elseif pve then
        some = Roles.Can(ns.Kit.Class())
        if #some == 1 then some = "" end
    end
    for i, role in ipairs(Roles.ALL) do
        local at = some:find(role, 1, true)
        signs[i]:SetShown(at ~= nil)
        if at then signs[i].Put(right - (#some - at) * BESIDE - SIGN, mine.roles:find(role, 1, true) ~= nil) end
    end
    plays:SetShown(some ~= "")
    if some == "" then return right end
    right = right - #some * BESIDE - 4
    return right - Look.Say(plays, mine.many > 1 and W.WE_NEED or W.I_PLAY, "RIGHT", right, UP) - 18
end

local function Sign(i)
    local role = Roles.ALL[i]
    local sign = CreateFrame("Button", nil, here)
    signs[i], sign.role = sign, role
    sign.art = Look.Piece(sign, Roles.ART[role], "ARTWORK", 0)
    Look.Around(sign.art, BESIDE / 2, BESIDE / 2, SIGN)
    function sign.Light(over)
        sign.art:SetDesaturation(sign.lit and 0 or 1)
        sign.art:SetAlpha(sign.lit and 1 or over and 0.7 or 0.35)
    end
    function sign.Put(x, lit)
        sign.lit = lit
        Look.Place(sign, x - BESIDE / 2, UP - BESIDE / 2, BESIDE, BESIDE)
        sign.Light(sign:IsMouseOver())
    end
    Look.Tip(sign, function()
        local how = sign.lit and "on" or "off"
        if mine.many > 1 then return { W.ROLE_NAMES[role], W.NEED_TIPS[how], long = true } end
        return { W.ROLE_NAMES[role], W.PLAY_TIPS[how], W.PLAY_TIP, long = true }
    end)
    sign:RegisterForClicks("LeftButtonUp")
    ns.Script(sign, "OnClick", function()
        Look.Sound(sign.lit and "IG_MAINMENU_OPTION_CHECKBOX_OFF" or "IG_MAINMENU_OPTION_CHECKBOX_ON")
        Seek.Role(role)
        ns.Redraw()
    end)
end

-- Whether the alerts are off for everything he can be up for.
local function Hushed()
    local some = false
    for _, key in ipairs(keys) do
        if Game.Range(key, mine.level) then
            if not Queue.Quiet(key) then return false end
            some = true
        end
    end
    return some
end

-- The line over them, what they are to him, and at its end a word where his alerts are off; above that, at the right of the
-- page's top, what tells the guild in its chat, and what invites all who are up for what he is, where there are several.
local function DrawMine()
    local right = Look.RIGHT
    if Queue.CanSay(pve) then
        say.Put(W.TELL, "RIGHT", right, Look.FIRST)
        right = right - say.wide - 8
    else
        say:Hide()
    end
    if #others > 1 and places > 0 then
        all.Put(W.INVITE_ALL_OF:format(#others), "RIGHT", right, Look.FIRST, { lit = true })
    else
        all:Hide()
    end
    local hushed = Hushed()
    right = PutRoles(Look.RIGHT)
    quiet:SetShown(hushed)
    if hushed then quiet.Put(W.QUIET, right, UP, "RIGHT", Look.COLD) end
    local long = Look.Say(up, W.MINE[not pve and state or "look"], "LEFT", Look.LEFT, UP)
    up.over.Put(Look.LEFT, UP - 10, long, 20)
    for i = 1, #keys do PutTile(i) end
    for i = #keys + 1, #tiles do tiles[i]:Hide() end
    -- One who is too low for any dungeon.
    none:SetShown(keys[1] == nil)
    if not keys[1] then Look.Say(none, W.NO_TILES:format(ns.Dungeons.First()), "LEFT", Look.LEFT, TILES + 14) end
end

-- Where the list begins, under them.
local function Top()
    if not pve then return LIST end
    return TILES + math.max(1, math.ceil(#keys / FIVE)) * DOWN + 10
end

-- What the button says that invites all of them.
local function TellAll()
    local names, lines = {}, { W.INVITE_ALL, long = true }
    for i, group in ipairs(others) do names[i] = group.leader end
    lines[2] = { table.concat(names, ", "), tone = Look.WHITE }
    lines[3] = pve and W.INVITE_ALL_RUN_TIP or W.INVITE_ALL_TIP
    if #others > places and not mine.raid then lines[#lines + 1] = W.PARTY_TIP end
    if mine.queues[1] and not pve then lines[#lines + 1] = W.LATE_OWN.invite end
    return lines
end

------------------------------------------------------------------ the list

local function Pick(its)
    Look.Sound("IG_CHARACTER_INFO_TAB")
    local key = its.leader or its.key
    picked = picked ~= key and key or nil
    ns.Redraw()
end

local function Draw(offset)
    local n, high = 0, Look.FOOT - Top()
    for i, its in ipairs(list) do
        local at = (i - 1) * ROW
        if at + ROW > offset and at < offset + high then
            n = n + 1
            rows[n] = rows[n] or Crews.Row(pane.content, Pick)
            Look.Place(rows[n], 0, at, WIDE, ROW)
            Crews.Put(rows[n], its, mine, picked ~= nil and picked == (its.leader or its.key), i % 2 == 1)
        end
    end
    for i = n + 1, #rows do rows[i]:Hide() end
end

-- All of them in the order they matter to him: who asks to join him, who calls for help, those he can join, those he can
-- invite, those there is no way with now; who is online, first those who fight, then whom he can invite; and those inside a
-- battleground. Within each as Queue.Groups has them.
local function Gather()
    local groups, playing = Queue.Groups(pve)
    others, places = Queue.Others(groups, mine, pve and mine.runs or nil)
    local asks = Queue.Wants(mine)
    for _, name in ipairs(asks) do
        for i = #groups, 1, -1 do
            if groups[i].leader == name then table.remove(groups, i) end
        end
    end
    local at, by = {}, {}
    for i, group in ipairs(groups) do
        local way = Queue.Pressed(group.leader) or Queue.Way(group, mine)
        local first = way == "ask" or way == "pair"
        local fight, online = not pve and ns.Fights.In(group) ~= nil, group.state == "online"
        at[group], by[group] = i, not pve and ns.Fights.Caller(group) and 0
            or online and (fight and 4 or way and 5 or 6) or first and 1 or way and 2 or 3
    end
    table.sort(groups, function(a, b)
        if by[a] ~= by[b] then return by[a] < by[b] end
        return at[a] < at[b]
    end)
    list = {}
    for i, name in ipairs(asks) do
        list[i] = { leader = name, names = { name }, many = 1, state = "asks", fields = {}, level = Crews.Its(name).level,
            pve = pve or nil }
    end
    for _, some in ipairs({ groups, playing }) do
        for _, its in ipairs(some) do list[#list + 1] = its end
    end
end

------------------------------------------------------------------ on the stage

-- What it tells of a row: a group by how it stands to a battleground, or those inside one; the player's record with one who
-- is by himself, or the only one of his group who is known.
local function Of(its)
    if not its.leader then
        return { names = its.names, word = W.IS_NOW.inside, lines = Band.Lines("inside", { its }), place = its.key }
    end
    -- Those who are up for something in the other half of the window alone are told by that.
    local other, how_ = ns.Aims.Other(its)
    local stands, fields = how_ or its.state, other or its.fields
    local word = stands == "asks" and W.ASKS_IN or stands == "look" and W.LOOKING[its.many > 1 and 2 or 1]
        or W.IS_NOW[stands] or its.many > 1 and W.GROUP_OF:format(its.many) or nil
    -- What they do who are up for nothing.
    local lines = Band.Lines(stands, fields)
    if stands == "online" then
        local aim, how = ns.Aims.Of(its, there)
        lines = aim and { { aim, how } } or lines
        word = word or aim and W.ONLINE or nil
    end
    if its.pve and its.state == "look" then Band.Needs(lines, its.roles, its.many) end
    local inside = its.pve and its.state == "online" and ns.Dungeons.Named(ns.Aims.Place(its, there))
    return { names = its.names, many = its.many, word = word, lines = lines, talk = true, pve = pve,
        sum = #its.names == 1 and Mates.Of(pve).With(its.leader) or nil,
        place = fields[1] and fields[1].key or inside and inside[1].key or nil }
end

-- The run he is in: how it goes, and for how long.
local function OwnRun(names, fellows)
    local run, number = ns.Runs.Now()
    local word = state == "look" and W.LOOKING[mine.many > 1 and 2 or 1] or W.YOUR_GROUP
    local lines, place = state and Band.Lines(state, mine.runs) or {}, state and mine.runs[1].key or nil
    if run then
        local its = ns.Count.Run(number)
        local note = Totals.Span(its.spent, true)
        if its.killed > 0 then
            note = W.AT_CLOCK:format(note, its.of and W.BOSSES_OF:format(its.dead, its.of)
                or its.killed > 1 and W.MANY_BOSSES:format(its.killed) or W.ONE_BOSS)
        end
        word, place, lines = W.RUNNING, its.key or place, { { its.name, note } }
    end
    if state then Band.Needs(lines, mine.roles, mine.many) end
    return { names = names, many = mine.many, word = word, lines = lines, pve = true, sum = ns.Allies.Known(fellows),
        place = place }
end

-- Himself and his group, and how they did before; nil while he is alone and up for nothing.
local function Own()
    if not state and mine.many == 1 and not (pve and ns.Runs.Now()) then return nil end
    local names, fellows = {}, {}
    for i, one in ipairs(mine.names) do
        names[i] = one.name
        if i > 1 then fellows[#fellows + 1] = one.name end
    end
    if pve then return OwnRun(names, fellows) end
    local fields = state == "inside" and { mine.inside } or state and mine[KEYS[state]] or ns.EMPTY
    return { names = names, many = mine.many, word = state == "look" and W.LOOKING[mine.many > 1 and 2 or 1]
        or state and W.IS_NOW[state] or W.YOUR_GROUP, lines = Band.Lines(state, fields, true),
        sum = Mates.Known(fellows), place = fields[1] and fields[1].key }
end

local function DrawStage(its)
    if view == "now" then
        local one
        for _, row in ipairs(list) do
            if picked and (row.leader or row.key) == picked then one = row end
        end
        picked = one and picked
        its = one and Of(one) or Own()
    end
    told = its ~= nil
    Band.Put(its)
    room:SetShown(not told)
    if not told then block.Put(pve and ns.Person.Pve() or ns.Person.Its()) end
end

function Groups.Stage() return told and Band.Stage() or (pve and ns.Overview or ns.Summary).Stage() end

------------------------------------------------------------------ the page

-- What stands in the middle of an empty list, here and on the page Guild: words, and under them how the others come there, a
-- line each. In a battleground, where the game lets nothing of theirs through, it says that instead.
function ns.Nobody(parent, words, how)
    local middle, y = (Look.LEFT + Look.RIGHT) / 2, 300
    local title, lines = Look.Write(parent, Look.LARGE, Look.CREAM), {}
    for n = 1, #how do lines[n] = Look.Write(parent, Look.PLAIN, Look.COLD) end
    local function Show(on)
        local deaf = on and Queue.Inside()
        local under = deaf and W.DEAF_HOW or how
        title:SetShown(on)
        if on then Look.Say(title, deaf and W.DEAF or words, "CENTER", middle, y, WIDE, 11) end
        for n, line in ipairs(lines) do
            local its = on and under[n]
            line:SetShown(its and true or false)
            if its then Look.Say(line, its, "CENTER", middle, y + 10 + 20 * n, WIDE, 10) end
        end
    end
    return { title = title, lines = lines, Show = Show }
end

function Groups.Make(window)
    page = ns.Stage.Page(window)
    views = Look.Switch(page, Look.PLAIN, function(key)
        view = key
        ns.Redraw()
    end, function(key) return { W.LISTS[key], (pve and W.PVE_LIST_TIPS or W.LIST_TIPS)[key], long = true } end)
    here = Look.Room(page, 0)
    up = Look.Write(here, Look.SMALL, Look.COLD)
    up.over = Look.Over(here, function()
        local queued = not pve and (state == "queue" or state == "inside")
        return { up:GetText(), not Share.On("queue") and W.SHARES_NOTHING or pve and W.UP_RUN_TIP or queued and W.QUEUED_TIP
            or W.UP_TIP, long = true }
    end)
    say = Look.Chip(here, function()
        Look.Sound("IG_MAINMENU_OPTION_CHECKBOX_ON")
        Queue.Say(pve)
        ns.Redraw()
    end, function()
        local tip = ns.Speak.Can() and W.TELL_TIP or W.TELL_FIELD_TIP
        return { ("\"%s\""):format(Queue.Words(pve)), tip, W.TELL_INV, long = true }
    end)
    all = Look.Chip(here, function()
        Look.Sound("IG_MAINMENU_OPTION_CHECKBOX_ON")
        Queue.InviteAll(pve)
        ns.Redraw()
    end, TellAll)
    for i = 1, #Game.UPS do Tile(i) end
    for i = 1, #Roles.ALL do Sign(i) end
    plays, none = Look.Write(here, Look.SMALL, Look.COLD), Look.Write(here, Look.PLAIN, Look.COLD)
    quiet = Look.Word(here, Look.SMALL, function()
        Look.Sound("IG_CHARACTER_INFO_TAB")
        ns.Settings.Pick(pve and "dungeon" or Game.FIELDS[1])
        ns.Tabs.Open("settings")
        ns.Redraw()
    end, function() return { W.QUIET, W.SWITCH_GROUPS.calls[2], W.QUIET_TIP, long = true } end)
    pane = ns.Pane(here, Look.LEFT, WIDE, WHEEL, Draw)
    nobody = ns.Nobody(here, W.NO_GROUPS, W.NO_GROUPS_HOW)
    nowhere = ns.Nobody(here, W.NO_SEEKERS, W.NO_SEEKERS_HOW)
    Fellows.Make(page)
    Band.Make(page.caption)
    room = Look.Room(page.caption, 0)
    block = ns.Block(room)
end

function Groups.Draw()
    mine, there = Queue.Mine(), Share.There()
    Crews.Fresh()
    -- What was picked in the other half's list is not in this one.
    if pve ~= ns.Pve() then
        pve, picked, pane.offset = ns.Pve(), nil, 0
        if ns.Fellows.Turned() then view = "now" end
    end
    keys = pve and Seek.Keys(mine.level) or Game.UPS
    if pve then
        state = mine.runs[1] and "look" or nil
    else
        state = mine.inside and "inside" or mine.queues[1] and "queue" or mine.looking[1] and "look" or nil
    end
    local words = {}
    for i, key in ipairs(LISTS) do words[i] = { key, W.LISTS[key] } end
    here:SetShown(view == "now")
    local its = Fellows.Put(view ~= "now" and view or nil)
    if Fellows.Opened() then views.Hide() else views.Put(words, view, "LEFT", Look.LEFT, Look.FIRST) end
    if view == "now" then
        Gather()
        DrawMine()
    end
    DrawStage(its)
    if view == "now" then
        pane.Put(Top(), Look.FOOT - Top())
        pane.Set(#list * ROW)
        nobody.Show(not pve and list[1] == nil)
        nowhere.Show(pve and list[1] == nil)
    end
end

-- The page on the group he was in for a game, by its number in the log, open there (Match.lua); or for a run, by its number
-- (Journal.lua).
function Groups.Find(number)
    local group = Mates.Of(ns.Pve()).In(number)
    if not group then return end
    view = "past"
    Fellows.Find(group.first)
    ns.Page("groups")
end

-- As the window closes it is on its first list again, and what was picked is forgotten.
function Groups.Off()
    view, picked = "now", nil
    Fellows.Off()
end

-- As the page comes into view the game is asked for the guild anew; while it is there the minutes go on.
local counting = false
local function Count()
    counting = page:IsVisible()
    if not counting then return end
    ns.Again()
    ns.After(EACH, Count)
end
function Groups.Show(on)
    if on and not page:IsShown() then Share.Ask() end
    page.Turn(on)
    if on and not counting then
        counting = true
        ns.After(EACH, Count)
    end
end

-- Its pieces, for the tests.
function Groups.Parts()
    return { page = page, views = views, all = all, up = up, say = say, tiles = tiles, quiet = quiet, pane = pane,
        rows = rows, block = block, room = room, nobody = nobody.title, how = nobody.lines, view = view, picked = picked,
        signs = signs, plays = plays, none = none, nowhere = nowhere.title, nohow = nowhere.lines }
end
