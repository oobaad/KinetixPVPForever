local _, ns = ...

-- What the cards about fights out in the world say (WorldFights.lua): that one of his guild, communities or friends has
-- begun to fight, where, and how he gets together with him; that one calls for help, with the button that sends him
-- there; that he could call himself, having been killed twice in one place; and who is on his way to him. Alerts.lua puts
-- them on the screen with all its others, each kind only where he wants it (Switches.lua); a click on one opens the page
-- of World PVP.

local CARDS = ns.GroupUp.CARDS
local W, Game, Share, Queue, WorldFights = ns.W, ns.Game, ns.Share, ns.Queue, ns.WorldFights

local function Open() ns.OpenPlace(Game.WORLD) end

-- The group one is of, or he by himself.
local function Of(name)
    return Queue.Group(name) or { leader = name, names = { name }, many = 1, state = "online", fields = {} }
end

-- Those who fight on one map (mark).
CARDS.fight = { calm = true, Open = Open }
function CARDS.fight.Now(its)
    local names = WorldFights.There(its.names, its.mark)
    if not names[1] then return nil end
    local group = Of(names[1])
    local way, pressed = Queue.Way(group), Queue.Pressed(group.leader)
    return { names = names, what = W.FIGHTS[names[2] and 2 or 1], line = Game.MapName(its.mark) or W.WORLD,
        button = pressed and W.PRESSED[pressed] or way and W.WAYS_IN[way] or nil, pressed = pressed ~= nil }
end
function CARDS.fight.Press(its) Queue.Act(Of(WorldFights.There(its.names, its.mark)[1])) end
function CARDS.fight.Tell(its)
    local first = WorldFights.There(its.names, its.mark)[1]
    local way = first and Queue.Way(Of(first))
    if not way then return nil end
    local lines = { W.WAY_TIPS[way], long = true }
    if way ~= "ask" and Queue.Mine().queues[1] then lines[2] = W.LATE_OWN[way] end
    return lines
end

-- One who calls for help (mark); once he goes there, that the pin shows where.
CARDS.help = { Open = Open }
function CARDS.help.Now(its)
    local call = WorldFights.Calling(its.mark)
    if not call then return nil end
    return { names = { its.mark }, what = W.CALLS_HELP,
        line = call.pinned and W.NEXT.pin or Game.MapName(call.map) or W.WORLD, button = call.going and W.ON_WAY_SAID
            or W.ON_WAY,
        pressed = call.going ~= nil }
end
function CARDS.help.Press(its) WorldFights.Go(its.mark) end
function CARDS.help.Tell(its) return ns.GroupText.TellCall(its.mark) end

-- He himself, killed twice where he fights.
CARDS.offer = { Open = Open }
function CARDS.offer.Now()
    local its, called = WorldFights.Mine(), WorldFights.Called()
    if not its or not (called or WorldFights.Can()) then return nil end
    local rank = Game.Rank()
    return { names = { Share.Me() }, title = W.NEED_HELP, rank = rank and rank.rank, what = W.KILLED_TWICE,
        line = Game.MapName(its.map) or W.WORLD, button = called and W.HELP_DONE or W.HELP, pressed = called }
end
function CARDS.offer.Press() WorldFights.Call() end
function CARDS.offer.Tell() return WorldFights.TellCall() end

-- Those on their way to him. Where they are not invited by themselves, a button does that, one after the other.
CARDS.comes = { Open = Open }
local function Way() return Queue.Mine().may and "invite" or "suggest" end
function CARDS.comes.Now()
    local names, map = WorldFights.Coming()
    if not names[1] then return nil end
    local alone = WorldFights.Alone()
    local pressed = alone and Queue.Pressed(alone)
    return { names = names, what = W.COMES[names[2] and 2 or 1], line = Game.MapName(map) or W.WORLD,
        button = pressed and W.PRESSED[pressed] or alone and W.WAYS_IN[Way()] or nil, pressed = pressed ~= nil }
end
function CARDS.comes.Press() Queue.Ask(WorldFights.Alone(), Way()) end
function CARDS.comes.Tell()
    local alone = WorldFights.Alone()
    return alone and { W.WAY_TIPS[Way()], alone, long = true } or nil
end

------------------------------------------------------------------ challenges and weeks

-- A step of a challenge he has just reached himself (Challenges.lua), or the last of a Milestone; a click opens that on
-- the page Challenges. Where a Legendary one is for the guild's chat, but the game lets no addon write there, a button
-- puts it into the chat's field (Wins.lua).
CARDS.step = { calm = true, once = true }
function CARDS.step.Open(its) ns.OpenChallenge(its.mark.key) end
function CARDS.step.Now(its)
    local feat = its.mark
    local figure, offer = feat.steps[its.nth], ns.Wins.Offered(feat, its.nth)
    local legend = ns.Challenges.Legendary(feat, figure)
    return { names = { Share.Me() }, title = ns.Challenges.Did(feat, figure), feat = feat, legend = legend,
        what = legend and W.NEWS_LEGEND or feat.quiet and W.MILE_DONE or W.STEP_DONE,
        line = W.STEP_OF:format(its.nth, #feat.steps), button = offer and offer.button or nil,
        step = (offer or its.told) and "tell" or nil }
end
function CARDS.step.Press(its)
    local offer = ns.Wins.Offered(its.mark, its.nth)
    its.told = true
    if offer then offer.Press() end
end
function CARDS.step.Tell(its)
    local offer = ns.Wins.Offered(its.mark, its.nth)
    return offer and offer.Tell() or nil
end

-- Who is at the same week of the Field of Honor as he, who has just taken its quest.
CARDS.week = { calm = true, once = true, Open = function() ns.OpenPlace("quest") end }
local function At(its)
    local list = {}
    for i, one in ipairs(ns.Challenges.AtWeek(its.mark)) do list[i] = one.name end
    return list
end
function CARDS.week.Now(its)
    local names = At(its)
    if not names[1] then return nil end
    local group = Of(names[1])
    local way, pressed = Queue.Way(group), Queue.Pressed(group.leader)
    return { names = names, what = W.WEEK_TOO[names[2] and 2 or 1], line = W.WEEK_ASKS[its.mark],
        button = pressed and W.PRESSED[pressed] or way and W.WAYS_IN[way] or nil, pressed = pressed ~= nil }
end
function CARDS.week.Press(its) Queue.Act(Of(At(its)[1])) end
function CARDS.week.Tell(its)
    local way = Queue.Way(Of(At(its)[1]))
    return way and { W.WAY_TIPS[way], long = true } or nil
end
ns.On({ "QUEST_ACCEPTED" }, function(_, one, two)
    -- The quest's number is the last of what the event tells.
    local week = ns.char and Game.FieldWeek(ns.Number(two) or ns.Number(one) or 0)
    if week then ns.After(1, function() ns.Alerts.Week(week) end) end
end)
