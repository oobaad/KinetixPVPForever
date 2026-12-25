local _, ns = ...
if not ns.NAME then return end

-- What gets him hold of another player, as buttons side by side: to get together (Queue.Way), to write to him, and, of one
-- who is in none of the game's lists, to have him among the friends, by which the game tells from then on when he is
-- online. On the stage they are with whoever stands there alone; in a list a player's row has one of them at its end. Of
-- one who is not in the game, and of the player himself, there are none.

local ContactButtons = {}
ns.ContactButtons = ContactButtons
local W, Look, Queue = ns.W, ns.Look, ns.Queue

local PAD, APART = 10, 6                            -- the room at either side of a button's word; between two
local FRIEND = "friends"                            -- what the game refuses then (ns.Attempt)
local added = {}                                    -- those he has asked the game to add, in this session

-- The chat's own field opens, to him.
function ContactButtons.Write(name)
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
function ContactButtons.CanReach(name, reach) return name ~= ns.Share.Me() and reach.Stands(name) ~= "away" end

-- Put(name, reach, x, y, bare): from there on, their middle at that height; bare: without the first of them. How far to the
-- right they reach; x where there are none.
-- One(name, reach, right, y, beside): in a row of one line the one that gets them together, its right end there; beside:
-- with the one for a whisper beside it: in a list in which nobody is picked to stand on the stage.
function ContactButtons.New(parent)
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
        ContactButtons.Write(name)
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
    function contact.Put(who, with, x, y, bare)
        name, reach = who, with
        contact.Hide()
        if not ContactButtons.CanReach(name, reach) then return x end
        local at, right = x, x
        local function Put(chip, words, dim, lit)
            chip.Put(words, "LEFT", at, y, { pad = PAD, lit = lit })
            Look.Dim(chip, dim)
            right = at + chip.wide
            at = right + APART
        end
        local group, way, how = Group()
        local pressed = group and Queue.Pressed(name)
        if not bare and (way or pressed) then
            Put(join, pressed and W.PRESSED[pressed] or W.WAYS_IN[way], pressed ~= nil, how == "there" and not pressed)
        end
        Put(write, W.WHISPER, false, false)
        if reach.Stands(name) == "stranger" then
            Put(friend, added[name] and W.FRIEND_ADDED or W.FRIEND, added[name] == true, false)
        end
        return right
    end
    function contact.One(who, with, right, y, beside)
        name, reach = who, with
        contact.Hide()
        if not ContactButtons.CanReach(name, reach) then return end
        local group, way, how = Group()
        local pressed = group and Queue.Pressed(name)
        if beside then write.Low(W.WHISPER, right - Look.NARROW - APART, y) end
        if not (way or pressed) then return end
        join.Low(pressed and W.PRESSED[pressed] or W.WAYS_IN[way], right, y, how == "there" and not pressed)
        Look.Dim(join, pressed ~= nil)
    end
    contact.Hide()
    return contact
end
