local _, ns = ...
if not ns.NAME then return end

-- The page behind Groups where he says what he is up for: a picture for each battleground, for World PVP and for the week
-- of the Field of Honor he is at, or on the PVE tab for the raids and dungeons of his level, with the roles he plays, or
-- his group still needs. A click picks one, another one leaves it; those who see what he shares are told at once
-- (Queue.lua, DungeonGroups.lua). At the left he stands as on Groups (GroupsPage.lua), with what he is up for and the
-- button that says it in the guild's chat.

local LookPage = {}
ns.LookPage = LookPage
local W, Game, Look, Totals, Queue, GroupsPage = ns.W, ns.Game, ns.Look, ns.Totals, ns.Queue, ns.GroupsPage
local Rows, GroupRows, PlaceRows, Dungeons, DungeonGroups = ns.Rows, ns.GroupRows, ns.PlaceRows, ns.Dungeons,
    ns.DungeonGroups
local Roles, PvpQuests, Share = ns.Roles, ns.PvpQuests, ns.Share

local TWO, THREE = 2, 3                             -- so many to a line
local HIGH, RAID, DUNGEON = 92, 80, 64              -- how high they are

local mine, groups                                  -- himself (Queue.Mine), and who else is up for something

------------------------------------------------------------------ one of them

-- Whether he is inside it, in the queue for it, or up for it; and since when.
local function Stands(key)
    for _, how in ipairs(Dungeons.Is(key) and { "runs" } or { "inside", "queues", "looking" }) do
        for _, its in ipairs(how == "inside" and { mine.inside } or how ~= "inside" and mine[how] or ns.EMPTY) do
            if its.key == key then return how, its end
        end
    end
end

-- How it stands with it, what it takes, who else is up for it, and what a click does.
local function Told(key)
    local how, its = Stands(key)
    local run, week, room = Dungeons.Get(key), Game.QuestWeek(key), Game.ROOMS[key]
    local lines = run and PlaceRows.TellRun(run) or { Game.FieldName(key) or "" }
    local function Add(...) lines[#lines + 1] = ... end
    lines.long = true
    if key == Game.WORLD then
        Add(W.UP_WORLD)
    elseif week then
        local one = PvpQuests.Current()
        Add(one.words)
        if one.have > 0 then Add({ W.DONE, W.OF:format(ns.Thousands(one.have), ns.Thousands(one.need)) }) end
    elseif not run then
        Add({ W.LEVELS, room[2] < 60 and W.FROM_TO:format(room[2], 60) or "60" })
        Add({ W.TOGETHER, tostring(room[1]) })
    end
    if how == "queues" then
        Add({ W.WAITED, GroupRows.Minutes(its.at) })
        if its.average then Add({ W.USUAL, GroupRows.Minutes(Game.Time() - its.average) }) end
    elseif how == "looking" or how == "runs" then
        Add({ W.LOOKING[mine.many > 1 and 2 or 1], GroupRows.Minutes(its.at) })
    end
    for _, one in ipairs(GroupRows.Up(groups, key)) do Add(one) end
    if its and its.listed then Add(W.LISTED) end
    if not Share.On("queue") then
        Add(W.SHARES_NOTHING)
    elseif Queue.CanLook(key, mine) and not (its and its.listed and not (run and ns.char.seeks or ns.char.looking)) then
        Add(how and W.LOOK_OFF_TIP or W.LOOK_TIP)
    elseif run and mine.many >= room[1] then
        Add(W.GROUP_FULL)
    end
    return lines
end

local function Tile(key)
    local on, can = Stands(key) ~= nil, Queue.CanLook(key, mine)
    return { key = Game.QuestWeek(key) and "quest" or key, words = Totals.Short(Game.FieldName(key) or "", key), lit = on,
        shut = not (on or can), up = #GroupRows.Up(groups, key), Tip = function() return Told(key) end,
        Click = can and function()
            Look.Sound(on and "IG_MAINMENU_OPTION_CHECKBOX_OFF" or "IG_MAINMENU_OPTION_CHECKBOX_ON")
            Queue.Look(key)
            ns.Redraw()
        end or nil }
end
-- Some of them, so many to a line, under their heading; where there is none, so far under what stood last (gap).
local function Tiles(rows, keys, line, high, gap)
    for i = 1, #keys, line do
        local some = { line = line, high = high, gap = i > 1 and 8 or gap or 0 }
        for n = i, math.min(#keys, i + line - 1) do some[#some + 1] = Tile(keys[n]) end
        rows[#rows + 1] = Rows.Tiles(some)
    end
end

------------------------------------------------------------------ the list

-- Where he has the alerts off for all he can be up for, a word that says so and leads to them.
local function Hushed(keys)
    local some = false
    for _, key in ipairs(keys) do
        if Game.Range(key, mine.level) then
            if not Queue.Quiet(key) then return nil end
            some = true
        end
    end
    return some and { W.QUIET, function() ns.Go("settings", { group = "calls" }) end,
        function() return { W.QUIET, W.SWITCH_GROUPS.calls[2], W.QUIET_TIP, long = true } end } or nil
end

-- The roles: alone those of his class, where it has more than one, ticked are those he plays; where his group looks for more
-- all three, ticked those it needs. Listed by himself in the game's group finder he goes as what is ticked there.
local function Boxes(rows)
    local alone, listed = mine.many == 1, false
    for _, its in ipairs(mine.runs) do listed = listed or its.listed == true end
    listed = alone and listed and Roles.Listed() ~= nil
    local some = alone and Roles.Can(ns.Character.Class()) or ns.char.seeks and table.concat(Roles.ALL) or ""
    if #some < 2 then return end
    local boxes = {}
    for _, role in ipairs(Roles.ALL) do
        if some:find(role, 1, true) then
            local on = mine.roles:find(role, 1, true) ~= nil
            boxes[#boxes + 1] = { state = on and "on" or "off", sign = Roles.ART[role], words = W.ROLE_NAMES[role],
                Tip = function()
                    if listed then return { W.ROLE_NAMES[role], W.ROLES_LISTED, long = true } end
                    return { W.ROLE_NAMES[role], (alone and W.PLAY_TIPS or W.NEED_TIPS)[on and "on" or "off"],
                        alone and W.PLAY_TIP or nil, long = true }
                end, Click = not listed and function()
                    Look.Sound(on and "IG_MAINMENU_OPTION_CHECKBOX_OFF" or "IG_MAINMENU_OPTION_CHECKBOX_ON")
                    DungeonGroups.Role(role)
                    ns.Redraw()
                end or nil }
        end
    end
    rows[#rows + 1] = Rows.Heading({ words = alone and W.YOU_PLAY or W.WE_NEED, gap = 26 })
    rows[#rows + 1] = Rows.Boxes(boxes)
end

-- Where he shares none of this, the button leads to where that is turned on.
function LookPage.Left()
    local pve, him, reach = ns.Pve(), GroupsPage.Fresh()
    mine, groups = him, reach.groups
    local some = (pve and mine.runs or mine.looking)[1] or not pve and (mine.queues[1] or mine.inside)
    local button = GroupsPage.Say(function() ns.Go("groups") end)
    if not Share.On("queue") then
        button = { W.SHARE_FIRST, function() ns.Go("settings", { group = "share" }) end,
            function() return { W.SHARE_FIRST, W.SHARES_NOTHING, W.QUIET_TIP, long = true } end }
    end
    return GroupsPage.Together(W.PAGES.look, button, not some and W.LOOK_PICK or nil)
end

function LookPage.Right()
    local rows = {}
    if ns.Pve() then
        local raids, dungeons, keys = {}, {}, DungeonGroups.Keys(mine.level)
        for _, key in ipairs(keys) do table.insert(Dungeons.Get(key).raid and raids or dungeons, key) end
        if raids[1] then
            rows[1] = Rows.Heading({ words = W.RUN_KINDS.raid, link = Hushed(keys) })
            Tiles(rows, raids, THREE, RAID)
        end
        rows[#rows + 1] = Rows.Heading({ words = W.RUN_KINDS.now, link = { W.PAGES.dungeons,
            function() ns.Go("dungeons") end, function() return { W.PAGES.dungeons, W.RUN_ALL_TIP, long = true } end } })
        Tiles(rows, dungeons, THREE, DUNGEON)
        -- One who is too low for any.
        if not keys[1] then rows[#rows + 1] = Rows.Plain({ words = W.NO_TILES:format(Dungeons.First()), bare = true }) end
        Boxes(rows)
        return rows
    end
    local week = PvpQuests.Current()
    week = week and Queue.CanLook("week:" .. week.week, mine) and "week:" .. week.week or nil
    for _, its in ipairs(mine.looking) do week = week or Game.QuestWeek(its.key) and its.key end
    rows[1] = Rows.Heading({ words = W.FIELDS, link = Hushed(Game.LOOKS) })
    Tiles(rows, Game.FIELDS, TWO, HIGH)
    if week then rows[#rows + 1] = Rows.Heading({ words = W.LOOK_WORLD, gap = 16 }) end
    Tiles(rows, { Game.WORLD, week }, TWO, HIGH, 24)
    return rows
end

LookPage.Show = GroupsPage.Show

ns.Pages.Add(LookPage, { key = "look", under = "groups" })
