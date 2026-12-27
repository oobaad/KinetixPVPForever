local _, ns = ...

-- Whether there is a later version of the addon. An addon has no internet: all it can go by is which version the others have
-- who run it too, as they tell it (Share.lua). As whoever makes it has each one before it can be had, one alone with a later
-- version does not count yet: there have to be two of them, or one who has had it for a week. Nor does one count that is
-- further off than the first number's next.
-- Of one that is out a word at the end of the menu tells, on every page (Menu.lua); a card once (Alerts.lua); and from his
-- next login on a line in the chat, once a session, as long as he has not got it: all three where he wants to know
-- (Switches.lua: "own:out"); the page Settings tells it anyway. A click on the word or the card shows
-- where to get it (ns.OpenUpdate).

local NewVersion = {}
ns.NewVersion = NewVersion
local W, Game, Share = ns.W, ns.Game, ns.Share

local ENOUGH, WEEK = 2, 7 * 86400                   -- so many who have it; or so long that one has had it
local WAIT = 30                                     -- from his login to the line in the chat
local out, checked = nil, false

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
function NewVersion.Newest()
    if not checked and ns.char then Check() end
    return out
end

-- The same where he wants to be told of it.
function NewVersion.News() return ns.Wants("own:out") and NewVersion.Newest() or nil end

-- Once for each, as soon as he has seen it (Shown): true where that is still to come.
local function Card()
    if not out or ns.db.told == out or not ns.Wants("own:out") then return false end
    ns.Alerts.Release(out)
    return true
end
-- Somebody's version has just been told.
function NewVersion.Heard()
    Check()
    Card()
end
ns.On({ "PLAYER_ENTERING_WORLD" }, function(_, login)
    if ns.Hidden(login) or not login then return end
    ns.After(WAIT, function()
        if not ns.char then return end
        Check()
        if Card() or not NewVersion.News() then return end
        DEFAULT_CHAT_FRAME:AddMessage(ns.NAME .. ": " .. W.NEWER:format(out, ns.VERSION))
    end)
end)

------------------------------------------------------------------ the card, and what it says

function NewVersion.Tell()
    return { W.VERSION_OUT:format(out or ""), W.YOU_HAVE:format(ns.VERSION), { W.GET_IT_TIP, tone = ns.Look.GRAY } }
end

local function Get() ns.OpenUpdate() end
ns.GroupUp.CARDS.release = { calm = true, once = true, Open = Get, Press = Get,
    Shown = function(its) ns.db.told = its.mark end }
function ns.GroupUp.CARDS.release.Now(its)
    if NewVersion.Newest() ~= its.mark then return nil end
    local rank = Game.Rank()
    return { names = { Share.Me() }, title = W.VERSION_OUT:format(its.mark), rank = rank and rank.rank, what = ns.NAME,
        line = W.YOU_HAVE:format(ns.VERSION), button = W.GET_IT }
end
function ns.GroupUp.CARDS.release.Tell() return { W.GET_IT_TIP } end
