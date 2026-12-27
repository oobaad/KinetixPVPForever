local _, ns = ...

-- The way into the window. Its pages, with their words and lists, are by far the larger part of the addon, and all of that
-- is there only to be looked at: so it has a folder of its own, KinetixPVPForever_Window, which the game loads as the player
-- first wants to see any of it, once for as long as the interface stays loaded. What has to go on while he plays, the log,
-- the sharing and the cards, is in this folder, and gets by without the other one. All it knows of the window stands here.
--
-- What opens it. The first of these that is called loads it; its own functions of the same names (Window.lua) then take the
-- place of these.
--   ns.Toggle()             opens it, or closes it
--   ns.Page(key, side, here)  on a page, by its key; side: of the tab "pvp" or "pve", else of the one he used last;
--                           here: what is picked on it, by the names that page has for it
--   ns.OpenGame(number)     on a game in the History, by its entry's number
--   ns.OpenRun(number)      on a run through a dungeon or raid there
--   ns.OpenPlace(key)       on the page of a battleground, of World PVP, of the quests or of a dungeon
--   ns.OpenChallenge(key)   on a challenge
--   ns.OpenRank(rank)       on the screen for a new rank
--   ns.OpenUpdate()         with the address where the addon's latest version is to be had
-- What is asked of it, whether it is loaded or not; as long as it is not, nothing comes of it:
--   ns.IsOpen()             whether it is open
--   ns.InView()             the page in view, by its key; nil while it is closed
--   ns.Redraw()             draws it anew; ns.Again(): the same, where it is open
--   ns.Close()              closes it
--   ns.Resize()             puts it where it belongs, in its size, both of which may be others by now
--   ns.Settle()             leaves a tab that he has turned off
--   ns.Grip(piece)          lets it be dragged by one of its pieces

local OPEN = { "Toggle", "Page", "OpenGame", "OpenRun", "OpenPlace", "OpenChallenge", "OpenRank", "OpenUpdate" }
local ASKED = { "InView", "Redraw", "Again", "Close", "Resize", "Settle", "Grip" }
local FOLDER = ns.NAME .. "_Window"

local function Say(words) DEFAULT_CHAT_FRAME:AddMessage(ns.NAME .. ": " .. words) end

-- Whether the window is there now. Turned off in the game's list of addons, it is turned on: he has just asked for it. Where
-- it is not to be had, the chat says why.
local function Load()
    if ns.Window then return true end
    local W, addons = ns.W, C_AddOns
    local version = ns.Game.Ask(addons.GetAddOnMetadata, FOLDER, "Version") or ns.VERSION
    if version ~= ns.VERSION and version ~= "" then
        Say(W.WINDOW_OTHER:format(ns.VERSION, version))
        return false
    end
    local loaded, why = addons.LoadAddOn(FOLDER)
    if not loaded and why == "DISABLED" then
        addons.EnableAddOn(FOLDER)
        loaded = addons.LoadAddOn(FOLDER)
    end
    -- Loaded, and still not there: its files are newer than what the game has of the addon in its memory (Start.lua).
    if not ns.Window then Say(loaded and W.WINDOW_NEWER or W.WINDOW_MISSING:format(FOLDER)) end
    return ns.Window ~= nil
end

-- In a fight the game stops whatever takes an addon too long, which could leave the window half loaded: it is loaded, and
-- opened, as the fight is over.
local wish                                          -- what is to be opened then: { name, what with }
for _, name in ipairs(OPEN) do
    local function Door(...)
        if not ns.Window and ns.InFight() then
            wish = { name, ... }
            return ns.Character.Refuse(ns.W.WINDOW_LATER)
        end
        if Load() and ns[name] ~= Door then return ns[name](...) end
    end
    ns[name] = Door
end
for _, name in ipairs(ASKED) do ns[name] = function() end end
function ns.IsOpen() return false end
ns.On({ "PLAYER_REGEN_ENABLED" }, function()
    local its = wish
    wish = nil
    if its then ns[its[1]](its[2], its[3], its[4]) end
end)

-- Whether the tab for dungeons and raids is the one he used last, and in front while the window is open.
function ns.Pve() return ns.char ~= nil and ns.char.side == "pve" end
