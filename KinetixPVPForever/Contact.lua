local _, ns = ...

-- What gets him hold of another player, as buttons side by side: to get together (Queue.Way), to write to him, and, of one
-- who is in none of the game's lists, to have him among the friends, by which the game tells from then on when he is
-- online. On the pages Groups and Guild they are in the rows of single players, and on the stage over whoever stands there
-- alone. Of one who is not in the game, and of the player himself, there are none.

local W, Look, Queue = ns.W, ns.Look, ns.Queue

local ROWS = { 74, 80 }                             -- in rows under each other the second and the third begin so far on
local PAD, APART = 10, 6                            -- the room at either side of a button's word; between two of them
local FRIEND = "friends"                            -- what the game refuses then (ns.Attempt)
local added = {}                                    -- those he has asked the game to add, in this session

-- The chat's own field opens, to him.
function ns.Write(name)
    local tell = ChatFrameUtil and ChatFrameUtil.SendTell
    if type(tell) == "function" then pcall(tell, name) end
end

local function Befriend(name)
    added[name] = true
    if ns.Attempt(FRIEND, true, C_FriendList and C_FriendList.AddFriend, name) then return end
    -- Where the game lets no addon do that, his Enter does it.
    local open = ChatFrameUtil and ChatFrameUtil.OpenChat
    if type(open) == "function" then pcall(open, "/friend " .. name) end
end

-- Whether there are any for him, as it stands with him now (Queue.Reach).
function ns.CanReach(name, reach) return name ~= ns.Share.Me() and reach.Stands(name) ~= "away" end

-- Put(name, reach, x, y, rows, bare): from there on, their middle at that height; rows: as in rows under each other; bare:
-- without the first of them. How far to the right they reach; x where there are none.
function ns.Contact(parent)
    local contact = {}
    local name, reach

    local function Group()
        local how, group = reach.Stands(name)
        if how ~= "there" and how ~= "stranger" then return nil end
        return group, Queue.Way(group, reach.mine), how
    end
    local join = Look.Chip(parent, function()
        Look.Sound("IG_MAINMENU_OPTION_CHECKBOX_ON")
        reach = Queue.Reach()
        local group = Group()
        if group then Queue.Act(group) end
        ns.Redraw()
    end, function()
        local group, way, how = Group()
        if not way then return { name } end
        local lines = { name, W.WAY_TIPS[way], long = true }
        if how == "stranger" then lines[#lines + 1] = W.STRANGER_TIP end
        if way == "ask" and group.state == "queue" then lines[#lines + 1] = W.LATE_TIPS[math.min(2, group.many)] end
        if way ~= "ask" and reach.mine.queues[1] then lines[#lines + 1] = W.LATE_OWN[way] end
        return lines
    end)
    local write = Look.Chip(parent, function()
        Look.Sound("IG_MAINMENU_OPTION_CHECKBOX_ON")
        ns.Write(name)
    end, function() return { name, W.WHISPER_TIP, long = true } end)
    local friend = Look.Chip(parent, function()
        Look.Sound("IG_MAINMENU_OPTION_CHECKBOX_ON")
        Befriend(name)
        ns.Redraw()
    end, function() return { name, W.FRIEND_TIP, long = true } end)
    contact.join, contact.write, contact.friend = join, write, friend

    function contact.Hide()
        for _, chip in ipairs({ join, write, friend }) do chip:Hide() end
    end
    function contact.Put(who, with, x, y, rows, bare)
        name, reach = who, with
        contact.Hide()
        if not ns.CanReach(name, reach) then return x end
        local at, right = x, x
        local function Put(chip, words, dim, lit, least)
            chip.Put(words, "LEFT", at, y, { pad = PAD, least = least, lit = lit })
            Look.Dim(chip, dim)
            right = at + chip.wide
            at = right + APART
        end
        local group, way, how = Group()
        local pressed = group and Queue.Pressed(name)
        if not bare and (way or pressed) then
            Put(join, pressed and W.PRESSED[pressed] or W.WAYS_IN[way], pressed ~= nil, how == "there" and not pressed,
                rows and ROWS[1] - APART)
        end
        if rows then at = math.max(at, x + ROWS[1]) end
        Put(write, W.WHISPER, false, false, rows and ROWS[2] - APART)
        if reach.Stands(name) == "stranger" then
            Put(friend, added[name] and W.FRIEND_ADDED or W.FRIEND, added[name] == true, false)
        end
        return right
    end
    contact.Hide()
    return contact
end
