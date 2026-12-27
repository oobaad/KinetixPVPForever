-- What the suites turn on and off in the addon, and where it stands on the page Settings.
-- usage: local Boxes = dofile("tests/boxes.lua")
--   Boxes.Turn(w, name, on)  a switch by its key (Switches.lua: "news:rank"), or all of what one box stood for before version
--                            2.1.0, by the name it had: "post", "wins", "news", "emote", "card", "sound", or "share", the
--                            whole of the sharing. An older version beside this one gets its own box.
--   Boxes.Open(w, key)       the page Settings, with the group of a switch in view, in the tab it is about; hands back what
--                            is seen then (seen.lua)
--   Boxes.Name(w, key)       what is written at a switch
--   Boxes.State(w, key)      its box there: "on" or "off"; and the piece a click on it goes to
--   Boxes.Click(w, key)      a click on it
--   Boxes.List(w, key)       all that stands in its group: "== With, [Guild], Friends, ...", in brackets what is on
--   Boxes.Every(w, fn)       every group of each part of that page in view, in both tabs, one after the other: fn(name)
local Seen = dofile("tests/seen.lua")
local Boxes = {}

local ALL = { post = { "post:rank", "post:exalted", "post:run", "post:legend", "post:key", "post:raid" },
    wins = { "post:wins", "post:clears" }, card = { "card:bg", "card:run", "rise" }, emote = { "emote:bg" },
    news = { "news:rank", "news:exalted", "news:run", "news:legend", "news:key", "news:raid" },
    sound = { "sound:alert", "sound:ask", "sound:rank" } }

function Boxes.Turn(w, name, on)
    local ns, switches = w.ns, w.ns.Switches
    if switches then
        if name ~= "share" then return switches.Set(ALL[name] or name, on) end
        local group = switches.Group("share:guild")
        if (switches.Many(group) > 0) ~= on then switches.Turn(group) end
        return on and switches.Set({ "share:guild", "share:friends" }, true)
    end
    if name == "share" and ns.Share.Switch then return ns.Share.Switch(on) end
    if name == "sound" then ns.db.silent = not on or nil return end
    if on then ns.db[name] = nil else ns.db[name] = false end
end

function Boxes.Name(w, key)
    local ns = w.ns
    if key:find("^bg:") then return ns.Game.FieldName(key) end
    if key:find("^club:") then return ns.Share.Community(key:sub(6)).name end
    return key == "version" and ns.W.VERSION:format(ns.VERSION) or ns.W.SWITCHES[key][1]
end

function Boxes.Open(w, key)
    local ns = w.ns
    local side = (ns.W and ns.W.SWITCHES and ns.W.SWITCHES[key] or {}).half or key:find("^bg:") and "pvp" or nil
    ns.Page("settings", side, { part = "addon", group = ns.Switches.Group(key).key })
    ns.Redraw()
    return Seen(w)
end

function Boxes.State(w, key)
    local at, name = Boxes.Open(w, key), Boxes.Name(w, key)
    local state, piece = at.Box(name)
    if state then return state, piece end
    return at.Box(name, 2)                          -- (the menu has a word of that name too: "Guild")
end
function Boxes.Click(w, key)
    return w.click(select(2, Boxes.State(w, key)))
end

function Boxes.List(w, key)
    if key then Boxes.Open(w, key) end
    local list = {}
    for line in Seen.Whole(w, true):gmatch("[^\n]+") do
        local on, words = line:match("^%[(.)%] (.*)$")
        list[#list + 1] = not on and "== " .. line or on == "x" and "[" .. words .. "]" or words
    end
    return table.concat(list, ", ")
end

function Boxes.Every(w, fn)
    for _, side in ipairs({ "pvp", "pve" }) do
        for _, part in ipairs({ { "addon", w.ns.Switches.GROUPS }, { "game", w.ns.GameSettings.Groups(side) }, { "profiles", { {} } } }) do
            for _, group in ipairs(part[2]) do
                w.ns.Page("settings", side, { part = part[1], group = group.key })
                w.ns.Redraw()
                w.watch(0.2)
                fn(("%s, %s, %s"):format(side, part[1], group.key or "all"))
            end
        end
    end
end

return Boxes
