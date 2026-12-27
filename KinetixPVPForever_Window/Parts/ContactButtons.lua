local _, ns = ...
if not ns.NAME then return end

-- What gets the player hold of another one, each as a button has it, { words, Click, Tip, dim: it was done a moment ago }:
-- to get together (Queue.Way), to write to him, and, of one who is in none of the game's lists, to have him among the
-- friends, by which the game tells from then on when he is online. Of one who is not in the game, and of the player himself,
-- there are none. reach: how it stands with everyone now (Queue.Reach).

local ContactButtons = {}
ns.ContactButtons = ContactButtons
local W, Look = ns.W, ns.Look

local FRIEND = "friends"                            -- what the game refuses then (ns.Attempt)
local added = {}                                    -- those he has asked the game to add, in this session

local function Pressed(Do, name)
    return function()
        Look.Sound("IG_MAINMENU_OPTION_CHECKBOX_ON")
        Do(name)
        ns.Redraw()
    end
end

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

function ContactButtons.CanReach(name, reach) return name ~= ns.Share.Me() and reach.Stands(name) ~= "away" end

function ContactButtons.Whisper(name, reach)
    if not ContactButtons.CanReach(name, reach) then return nil end
    return { W.WHISPER, Pressed(ContactButtons.Write, name), function() return { name, W.WHISPER_TIP } end }
end
function ContactButtons.Friend(name, reach)
    if not ContactButtons.CanReach(name, reach) or reach.Stands(name) ~= "stranger" then return nil end
    return { added[name] and W.FRIEND_ADDED or W.FRIEND, Pressed(Befriend, name),
        function() return { name, W.FRIEND_TIP, long = true } end, dim = added[name] }
end
-- The one that gets them together, he alone or the group he is of (GroupRows.lua).
function ContactButtons.Join(name, reach)
    if not ContactButtons.CanReach(name, reach) then return nil end
    local how, group = reach.Stands(name)
    local button = (how == "there" or how == "stranger") and ns.GroupRows.Button(group, reach.mine) or nil
    if not button or how == "there" then return button end
    local Tip = button[3]
    button[3] = function()
        local lines = Tip()
        lines[#lines + 1] = W.STRANGER_TIP
        return lines
    end
    return button
end
