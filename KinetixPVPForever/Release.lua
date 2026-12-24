local _, ns = ...

-- Whether there is a later version of the addon. An addon has no internet: all it can go by is which version the others have
-- who run it too, as they tell it (Share.lua). As whoever makes it has each one before it can be had, one alone with a later
-- version does not count yet: there have to be two of them, or one who has had it for a week. Nor does one count that is
-- further off than the first number's next.
-- Of one that is out a plate at the end of the menu tells, on every page (Tabs.lua); a card once (Call.lua); and from his
-- next login on a line in the chat, once a session, as long as he has not got it: all three where he wants to know
-- (Switches.lua: "own:out"); the page Settings tells it anyway. A click on the plate or the card shows
-- where to get it, an address to copy, as no addon can open a page.

local Release = {}
ns.Release = Release
local W, Game, Share = ns.W, ns.Game, ns.Share

local PLACE = "https://www.curseforge.com/wow/addons/kinetixpvpforever"
local ENOUGH, WEEK = 2, 7 * 86400                   -- so many who have it; or so long that one has had it
local WAIT = 30                                     -- from his login to the line in the chat
local FIELD = 28                                    -- how high the field with the address is
local out, checked = nil, false
local window

local function First(version) return tonumber(version:match("^%d+")) or 0 end

-- The latest of those that count.
local function Check()
    local now, later, best = Game.Time(), {}, nil
    for _, its in pairs(ns.char.people) do
        local version = its.version
        if version and Share.Above(version, ns.VERSION) and First(version) <= First(ns.VERSION) + 1 then
            later[#later + 1] = its
        end
    end
    for _, one in ipairs(later) do
        local many = 0
        for _, other in ipairs(later) do many = many + (Share.Above(one.version, other.version) and 0 or 1) end
        if (many >= ENOUGH or now - (one.since or now) >= WEEK) and (not best or Share.Above(one.version, best)) then
            best = one.version
        end
    end
    out, checked = best, true
end

-- The one that is out; nil where he has the latest there is.
function Release.Newest()
    if not checked and ns.char then Check() end
    return out
end

-- The same where he wants to be told of it.
function Release.News() return ns.Wants("own:out") and Release.Newest() or nil end

-- Once for each: true where that is now.
local function Card()
    if not out or ns.db.told == out or not ns.Wants("own:out") then return false end
    ns.db.told = out
    ns.Call.Release(out)
    return true
end
-- Somebody's version has just been told.
function Release.Heard()
    Check()
    Card()
end
ns.On({ "PLAYER_ENTERING_WORLD" }, function(_, login)
    if ns.Hidden(login) or not login then return end
    ns.After(WAIT, function()
        if not ns.char then return end
        Check()
        if Card() or not Release.News() then return end
        DEFAULT_CHAT_FRAME:AddMessage(ns.NAME .. ": " .. W.NEWER:format(out, ns.VERSION))
    end)
end)

------------------------------------------------------------------ where to get it

function Release.Make(frame) window = frame end

function Release.Get()
    if not Release.Newest() then return end
    if not ns.IsOpen() then ns.Toggle() end
    if not ns.IsOpen() then return end
    ns.Ask.Copy(window, W.GET_VERSION:format(out), PLACE, W.GET_NOTE:format(ns.Report.Mac() and "Cmd" or "Ctrl"), FIELD)
end
function Release.Tell()
    return { W.VERSION_OUT:format(out or ""), W.YOU_HAVE:format(ns.VERSION), { W.GET_IT_TIP, tone = ns.Look.GRAY } }
end

ns.Join.CARDS.release = { calm = true, Open = Release.Get, Press = Release.Get }
function ns.Join.CARDS.release.Now(its)
    if Release.Newest() ~= its.mark then return nil end
    local rank = Game.Rank()
    return { names = { Share.Me() }, title = W.VERSION_OUT:format(its.mark), rank = rank and rank.rank, what = ns.NAME,
        line = W.YOU_HAVE:format(ns.VERSION), button = W.GET_IT }
end
function ns.Join.CARDS.release.Tell() return { W.GET_IT_TIP } end
