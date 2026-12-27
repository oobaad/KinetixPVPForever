-- How the made-up game loads addons (madeup_game.lua): the files a folder's .toc lists, one after the other; and the game's
-- calls for a folder that is loaded only when asked for (C_AddOns, after the client's own description), which is how the
-- window comes, KinetixPVPForever_Window beside the addon's own folder.
-- What the tests see of the addon is its own table, w.ns, or a stand-in for it:
--   of a version up to 2.2.0, which had other names for its modules, one that finds them by the names of today;
--   of a later one, one that loads the window where a test itself reaches for something of it. The addon's own files get no
--   such help: what they need of the window they have to load themselves, as in the real game. And as a test may have written
--   into the log by hand, which nobody tells the addon of, what the window keeps of the log's sums (PageTotals.lua) is
--   forgotten each time a test reaches for anything; and a page of the window it reaches for is made, though it never was
--   in view.
-- The settings: w.game.window: "DISABLED" or "MISSING", how the window's folder is there; w.game.windowVersion: the version
-- its .toc names, where that is to be another one.
local BEFORE = dofile("tests/names_before.lua")
-- What leads into the window, by the functions that did so up to 2.2.0: { module, function }.
local DOORS = { OpenGame = { nil, "Open" }, OpenPlace = { "Field", "Open" }, OpenRun = { "Journal", "Open" },
    OpenChallenge = { "Challenges", "Open" } }
-- What there may be nothing of, though the window has nothing to do with it.
local OWN = { Listed = true }

local function Exists(file)
    local handle = io.open(file)
    if handle then handle:close() end
    return handle ~= nil
end

local Addons = {}

-- Each file in turn, with the folder's name and its table; nil and why for a .toc that is not there.
function Addons.Run(dir, called, ns, env)
    for line in io.lines(dir .. "/" .. called .. ".toc") do
        line = line:gsub("\r", "")
        if line ~= "" and line:sub(1, 1) ~= "#" then
            local chunk, why = loadfile(dir .. "/" .. line:gsub("\\", "/"), "t", env)
            if not chunk then error(why) end
            chunk(called, ns)
        end
    end
end

-- What a .toc says of something: "## Version: 2.3.0".
local function Says(dir, called, what)
    for line in io.lines(dir .. "/" .. called .. ".toc") do
        local value = line:gsub("\r", ""):match("^## " .. what .. ":%s*(.-)%s*$")
        if value then return value end
    end
end

-- The game's calls. dir: the addon's own folder; w.own: its table itself.
function Addons.Calls(w, dir, name)
    local env, folder, loaded = w.env, name .. "_Window", false
    local there = Exists(dir .. "_Window/" .. folder .. ".toc")
    local function Is(asked)
        if asked ~= folder then error("no addon of that name in the test: " .. tostring(asked), 3) end
        return there and w.game.window ~= "MISSING"
    end
    env.C_AddOns = {
        GetAddOnMetadata = function(asked, what)
            if not Is(asked) then return nil end
            -- Where a test has the addon say that it is of another version, both its folders are.
            return what == "Version" and (w.game.windowVersion or w.own.VERSION) or Says(dir .. "_Window", folder, what)
        end,
        IsAddOnLoaded = function(asked)
            local is = Is(asked) and loaded
            return is, is
        end,
        EnableAddOn = function(asked) if Is(asked) and w.game.window == "DISABLED" then w.game.window = nil end end,
        -- Whether it is loaded, or why not.
        LoadAddOn = function(asked)
            if not Is(asked) then return nil, "MISSING" end
            if loaded then return true end
            if w.game.window then return nil, w.game.window end
            loaded = true
            local own = w.own
            local said = own.VERSION
            if not w.game.windowVersion then own.VERSION = Says(dir, name, "Version") end
            Addons.Run(dir .. "_Window", folder, {}, env)
            own.VERSION = said
            w.fire("ADDON_LOADED", folder)
            return true
        end,
    }
    return there
end

-- The addon's table as the tests see it.
function Addons.Seen(w, ns, dir, there)
    if Exists(dir .. "/Core.lua") then
        local function Its(_, key)
            local door = DOORS[key]
            if door then
                local from = door[1] and ns[door[1]] or not door[1] and ns
                return from and from[door[2]] or nil
            end
            return ns[BEFORE[key] or key]
        end
        return setmetatable({}, { __index = Its, __newindex = function(_, key, value) ns[BEFORE[key] or key] = value end })
    end
    if not there then return ns end
    return setmetatable({}, { __index = function(_, key)
        if ns[key] == nil and key:find("^%u") and not OWN[key] then w.env.C_AddOns.LoadAddOn("KinetixPVPForever_Window") end
        -- But not where the test looks after each thing that happens whether what is kept is right (evenings_test.lua).
        if ns.PageTotals and not w.after then ns.PageTotals.Forget() end
        local its = ns[key]
        if type(its) == "table" and ns.Pages and ns.Pages.Made then ns.Pages.Made(its) end
        if key ~= "Changed" then return its end
        -- The next picture after a change shows it: that is there at once.
        return function()
            its()
            w.pass(0)
        end
    end, __newindex = ns, __pairs = function() return pairs(ns) end })
end

return Addons
