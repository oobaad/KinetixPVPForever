-- Every page of the window, one after the other, in both tabs and with each of the lists it has: for what has to hold on all
-- of them. A page about one thing, a battleground or a dungeon, comes with several of those; the page of a new rank, which
-- has the window for itself (Pages.lua: alone), is none of them.
-- usage: local Every = dofile("tests/every.lua")
--   Every(w, fn[, only])   fn(name, key, side) for each while it is in view: "pvp history", "pve career: best",
--                          "pvp field bg:489", "pve settings: addon, zone"; only: a pattern for the names
local OF = { field = { "bg:489", "bg:529", "bg:30", "bg:2997" },
    dungeon = { "run:3052", "run:797", "run:811", "run:838", "run:815", "run:828", "run:798", "run:809" } }

return function(w, fn, only)
    local ns = w.ns
    local function Do(name, its, side) if not only or name:find(only) then fn(name, its.key, side) end end
    for _, side in ipairs({ "pvp", "pve" }) do
        for _, its in ipairs(ns.Pages.List()) do
            for _, place in ipairs(((its.side or side) ~= side or its.alone) and {} or OF[its.key] or { false }) do
                local name = side .. " " .. its.key .. (place and " " .. place or "")
                ns.Page(its.key, side, { place = place or nil })
                ns.Redraw()
                local choices = ns.Column.Parts().list.choices
                if not choices then Do(name, its, side) end
                for _, choice in ipairs(choices or {}) do
                    ns.Page(its.key, side, { place = place or nil })
                    ns.Column.Parts().list.Pick(choice[1])
                    ns.Redraw()
                    -- The settings of the addon and of the game stand in groups, one of them in view.
                    local groups = its.key == "settings" and (choice[1] == "addon" and ns.Switches.GROUPS
                        or choice[1] == "game" and ns.GameSettings.Groups(side))
                    if not groups then Do(name .. ": " .. choice[1], its, side) end
                    for _, group in ipairs(groups or {}) do
                        ns.Menu.At().here.group = group.key
                        ns.Redraw()
                        if ns.Menu.At().here.group == group.key then Do(name .. ": " .. choice[1] .. ", " .. group.key, its, side) end
                    end
                end
            end
        end
    end
end
