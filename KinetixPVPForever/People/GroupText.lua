local _, ns = ...

-- How a group and those in it are written, wherever that is: on the cards, under the pointer on the minimap button, and in
-- the window's rows (GroupRows.lua). And the button that gets the player together with them.

local GroupText = {}
ns.GroupText = GroupText
local W, Game, Look, Share, Queue, WorldFights = ns.W, ns.Game, ns.Look, ns.Share, ns.Queue, ns.WorldFights

GroupText.BUTTON = 98                               -- how wide that button is, whatever it says

-- Words in one's class's color within a line.
function GroupText.Colored(words, its) return its.class and Look.Signed(words, Share.Tone(its)) or words end

-- Several in one line go by their first names, but for two who have the same one.
function GroupText.Firsts(names)
    local firsts, many = {}, {}
    for i, name in ipairs(names) do
        firsts[i] = name:match("^%S+") or name
        many[firsts[i]] = (many[firsts[i]] or 0) + 1
    end
    for i, name in ipairs(names) do
        if many[firsts[i]] > 1 then firsts[i] = name end
    end
    return firsts
end

-- As many of some words as there is room for in a line, and how many more there are: "Hexla, Moktar, 3 more"; form: what
-- they stand in ("with %s"); more: so many are not among them.
function GroupText.Some(text, words, x, y, wide, least, form, more)
    local many = #words
    while true do
        local some, left = table.concat(words, ", ", 1, many), #words - many + (more or 0)
        if left > 0 then some = (some ~= "" and some .. ", " or "") .. W.MORE_OF:format(left) end
        local long, cut = Look.Say(text, form and form:format(some) or some, "LEFT", x, y, wide, least)
        if not cut or many <= 1 then return long end
        many = many - 1
    end
end

-- One, or who leads some: "Grimtusk Ironjaw", "Velka Stormhoof +2".
function GroupText.Led(group)
    return group.many > 1 and group.leader .. " " .. W.PLUS:format(group.many - 1) or group.leader
end

-- Where on a map something is, as players write it: 52, 36.
function GroupText.Percent(its) return math.floor(its.x * 100 + 0.5), math.floor(its.y * 100 + 0.5) end

-- One who calls for help, on the button that sends the player there.
function GroupText.TellCall(name)
    local call = WorldFights.Calling(name)
    if not call then return nil end
    local spot = W.AT_SPOT:format(Game.MapName(call.map) or W.WORLD, GroupText.Percent(call))
    local lines = { W.ON_WAY, { W.WHERE, spot }, long = true }
    if call.going then
        lines[3] = call.pinned and W.NEXT.pin or nil
        return lines
    end
    lines[3] = W.ON_WAY_TIP
    if Queue.Mine().queues[1] then lines[4] = W.ON_WAY_QUEUED end
    return lines
end

-- The button about a group: what is to be done, or that it was; lit: whether it is, where that does not go by whether they
-- are up for anything. Whether there is any.
function GroupText.Button(chip, group, right, y, mine, lit)
    local way, name = Queue.Way(group, mine), group.leader
    local pressed = Queue.Pressed(name)
    chip:SetShown((way or pressed) ~= nil)
    if not chip:IsShown() then return false end
    chip.Put(pressed and W.PRESSED[pressed] or W.WAYS_IN[way], "RIGHT", right, y, { least = GroupText.BUTTON, pad = 10,
        lit = not pressed and (lit or lit == nil and group.state ~= "online") })
    Look.Dim(chip, pressed ~= nil)
    return true
end
