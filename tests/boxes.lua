-- What the suites turn on and off in the addon, and where it stands on the page Settings.
-- usage: local Boxes = dofile("tests/boxes.lua")
--   Boxes.Turn(w, name, on)  a switch by its key (Switches.lua: "news:rank"), or all of what one box stood for before version
--                            2.1.0, by the name it had: "post", "wins", "news", "emote", "card", "sound", or "share", the
--                            whole of the sharing. An older version beside this one gets its own box.
--   Boxes.Row(w, key)        the row of a switch, its group in view: the window is open on the page Settings
--   Boxes.Every(w, fn)       every group of each part of that page in view, one after the other: fn(name, row) for each row
local Boxes = {}

local ALL = { post = { "post:rank", "post:exalted", "post:run", "post:legend", "post:key", "post:raid" },
    wins = { "post:wins", "post:clears" }, card = { "card:bg", "card:run", "rise" }, emote = { "emote:bg", "emote:run" },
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

function Boxes.Row(w, key)
    local settings = w.ns.SettingsPage
    settings.Parts().Lead("addon", w.ns.Switches.Group(key).key)
    w.ns.Redraw()
    for _, row in ipairs(settings.Parts().rows) do
        if row.shown and row.its.key == key then return row end
    end
end

function Boxes.Every(w, fn)
    local settings = w.ns.SettingsPage
    local function Rows(name)
        w.ns.Redraw()
        w.watch(0.2)
        for _, list in ipairs({ settings.Parts().rows, settings.Parts().cards }) do
            for _, row in ipairs(list) do if row.shown then fn(name .. ", " .. row.name.text, row) end end
        end
        fn(name)
    end
    for _, part in ipairs({ { "addon", w.ns.Switches.GROUPS }, { "game", w.ns.GameSettings.Groups() } }) do
        for _, group in ipairs(part[2]) do
            settings.Parts().Lead(part[1], group.key)
            Rows(part[1] .. ", " .. group.key)
        end
    end
    settings.Parts().Lead("profiles")
    Rows("profiles")
end

return Boxes
