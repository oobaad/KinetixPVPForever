local _, ns = ...
if not ns.NAME then return end

-- The first page of the PVE tab: at the left the player himself, before the dungeon or raid he was in last, with what he
-- wears on average and all he has killed and cleared, or his level as long as he has not the highest (Standing.lua); at the
-- right the raids with how far he is with each this week, and the four dungeons he was in last with how often he has
-- cleared them and the gold in a run (PlaceRows.lua). All dungeons have a page of their own (DungeonsPage.lua).

local SummaryPve = {}
ns.SummaryPve = SummaryPve
local W, Game, Style, Art, Rows, PlaceRows = ns.W, ns.Game, ns.Style, ns.Art, ns.Rows, ns.PlaceRows
local Dungeons, RunTotals, Character = ns.Dungeons, ns.RunTotals, ns.Character

local MOUNT = { 406, 450 }                          -- where the button for his mount stands
SummaryPve.DIM = 0.66                               -- how bright the painting is where he stands before it
local SOME, MANY = 4, 9                             -- so many dungeons, beside the raids, and without them
local GOLD, CLEARED = Style.WIDE - Style.INSET, 322 -- the right ends of the words over the figures

------------------------------------------------------------------ himself

-- All the bosses he has killed and all he has cleared, for the foot of the picture.
function SummaryPve.Facts()
    local cleared, _, killed, ever = ns.CareerTotals.Cleared()
    local first = ns.char.runs[1]
    local since = first and W.SINCE:format(ns.Dates.Date(first.day)) or nil
    local function To() ns.Go("career") end
    local list = {}
    if killed > 0 then
        list[1] = { killed, W.SO_BOSSES[killed == 1 and 1 or 2], function()
            local lines = { W.DEEDS.bosses, ever and W.BOSSES_EVER or nil, long = true }
            lines[#lines + 1] = since
            return lines
        end, To }
    end
    if cleared > 0 then
        list[#list + 1] = { cleared, W.SO_CLEARED[cleared == 1 and 1 or 2], function()
            return { W.DUNGEONS_CLEARED, ever and W.EVER or since }
        end, To }
    end
    for _, its in ipairs(list) do its.Tip, its.Click = its[3], its[4] end
    return list
end

local WORN = { Tip = function() return W.ITEM_LEVEL_TIP end, Click = function() ns.Go("gear") end }

function SummaryPve.Left()
    return { ride = true, mount = MOUNT, dim = SummaryPve.DIM, Draw = function(pen)
        local have, of = Game.Experience()
        local worth = Game.GearLevel()
        if not of then
            return ns.Standing.Named(pen, worth and W.ITEM_LEVEL:format(worth) or Game.Name() or "", worth and WORN,
                SummaryPve.Facts())
        end
        local class, level = Character.Class(), Character.Level()
        local figures = W.PART:format(ns.Thousands(have), ns.Thousands(of))
        ns.Standing.Draw(pen, { sign = class and Art.Class(class), number = level, name = W.AT_LEVEL:format(level),
            right = worth and W.ITEM_LEVEL_LOW:format(worth) or nil, share = have / of, figures = figures,
            rest = W.TO_LEVEL:format(ns.Thousands(of - have), level + 1), Click = function() ns.Go("career") end,
            Tip = function()
                local lines = { W.AT_LEVEL:format(level), { W.XP, figures } }
                if worth then lines[3] = { W.ITEM_LEVEL_TIP[1], tostring(worth) } end
                for _, its in ipairs(SummaryPve.Facts()) do lines[#lines + 1] = { its.Tip()[1], ns.Thousands(its[1]) } end
                return lines
            end })
    end }
end

------------------------------------------------------------------ raids and dungeons

-- The dungeons he was in last, so many of them, and where there were not that many, others for his level; the one he has
-- cleared most often first.
local function Last(now, most)
    local list, has = {}, {}
    for key in pairs(RunTotals.Seen()) do
        local its = Dungeons.Get(key)
        if its and not its.raid then list[#list + 1] = its end
    end
    table.sort(list, function(a, b)
        local one, other = RunTotals.Of(a.key).last or 0, RunTotals.Of(b.key).last or 0
        if one ~= other then return one > other end
        return a.key < b.key
    end)
    for i = #list, most + 1, -1 do list[i] = nil end
    for _, its in ipairs(list) do has[its] = true end
    local place = {}
    for i, its in ipairs(now) do
        place[its] = i
        if #list < most and not has[its] then list[#list + 1] = its end
    end
    table.sort(list, function(a, b)
        local one, other = RunTotals.Cleared(a.key), RunTotals.Cleared(b.key)
        if one ~= other then return one > other end
        if place[a] ~= place[b] then return (place[a] or 0) < (place[b] or 0) end
        return a.key < b.key
    end)
    return list
end

-- The raids there are; nil as long as he is too low for all of them and has been in none.
function SummaryPve.Raids()
    local raids = Dungeons.For(Character.Level(), RunTotals.Seen())
    for _, its in ipairs(raids) do
        if Dungeons.Fits(its, Character.Level()) or RunTotals.Of(its.key) then return raids end
    end
end

function SummaryPve.Right()
    PlaceRows.Fresh(true)
    local _, now = Dungeons.For(Character.Level(), RunTotals.Seen())
    local list, raids = {}, SummaryPve.Raids()
    if raids then
        list[1] = Rows.Heading({ words = W.RUN_KINDS.raid, columns = { { GOLD, W.FIGURES.week } } })
        for _, its in ipairs(raids) do list[#list + 1] = PlaceRows.Raid(its) end
    end
    local gold = false
    local head = Rows.Heading({ words = W.RUN_KINDS.now, gap = 20 })
    list[#list + 1] = head
    local cleared, last = false, Last(now, raids and SOME or MANY)
    -- One who is too low for any.
    if not last[1] then list[#list + 1] = Rows.Plain({ words = W.NO_TILES:format(Dungeons.First()), bare = true }) end
    for _, its in ipairs(last) do
        local sum = RunTotals.Of(its.key)
        gold, cleared = gold or sum ~= nil and sum.gold > 0, cleared or RunTotals.Cleared(its.key) > 0
        list[#list + 1] = PlaceRows.Dungeon(its)
    end
    head.columns = { cleared and { CLEARED, W.FIGURES.cleared } or nil }
    if gold then head.columns[#head.columns + 1] = { GOLD, W.FIGURES.gold } end
    list[#list + 1] = Rows.Links({ { W.PAGES.dungeons, function() ns.Go("dungeons") end }, gap = 7 })
    return list
end

ns.Pages.Add(SummaryPve, { key = "summary", side = "pve", menu = 10, stays = true })
