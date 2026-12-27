local _, ns = ...
if not ns.NAME then return end

-- The first page of the PVP tab: at the left the player himself, his rank and how far it is to the next one (Standing.lua);
-- at the right the battlegrounds with his record and the honor each gave him, under them World PVP and the quests. A click
-- on any of them opens its own page (PlaceRows.lua), one on his rank the page Ranks.

local SummaryPvp = {}
ns.SummaryPvp = SummaryPvp
local W, Game, Look, Style, Art, Totals = ns.W, ns.Game, ns.Look, ns.Style, ns.Art, ns.Totals
local Rows, PlaceRows = ns.Rows, ns.PlaceRows

local MOUNT = { 406, 450 }                          -- where the button for his mount stands
local APART = 25                                    -- from the battlegrounds to what else there is

------------------------------------------------------------------ his rank

-- The Rank Points that are still missing to the next rank; nil at the last one.
local function Left(rank)
    if not (rank.need > 0 and rank.rank < Game.LAST) then return nil end
    return rank.need - math.max(0, math.min(rank.need, rank.points))
end

-- The honor he can spend, with how much he can have; whether no more fits.
local function Honor()
    local now, most = Game.Honor()
    if (now or 0) <= 0 then return nil end
    most = most or 0
    return most > 0 and W.OF:format(ns.Thousands(now), ns.Thousands(most)) or ns.Thousands(now), most > 0 and now >= most
end

-- All that is known of his rank: what he has, the week's highest, and how many wins the next one takes in each kind of
-- battleground, where this week lets him have it; the honor, and his kills.
local function Tell(rank, left)
    local named = rank and rank.rank > 0
    local lines = { named and W.RANK_TITLE:format(rank.rank, Game.RankName(rank.rank)) or Game.Name() or "" }
    if rank and (rank.total or 0) > 0 then lines[2] = { W.POINTS, ns.Thousands(rank.total) } end
    if rank and rank.limit > 0 and rank.limit < Game.LAST then
        lines[#lines + 1] = { W.LIMIT_IS, Game.RankName(rank.limit) }
    end
    for _, its in ipairs(left and Totals.Wins(left, rank.rank + 1) or ns.EMPTY) do
        local names = table.concat(its.names, ", ")
        lines[#lines + 1] = { its.called and W.CALLED_AT:format(names) or names,
            W.WINS_EACH:format(Totals.WinsWord(its.wins), ns.Thousands(its.each)) }
    end
    local honor, full = Honor()
    if honor then lines[#lines + 1] = { W.HONOR, honor } end
    if full then lines[#lines + 1] = W.AT_CAP_TIP end
    local kills = Game.Kills() or 0
    if kills > 0 then lines[#lines + 1] = { W.CAREER.kills, ns.Thousands(kills) } end
    return lines
end

local function Mine()
    local rank = Game.Rank()
    local left = rank and Left(rank)
    local named = rank and rank.rank > 0
    local its = { name = named and Game.RankName(rank.rank) or Game.Name() or "", sign = Art.Emblem(rank and rank.rank),
        number = rank and rank.rank, Click = function() ns.Go("ranks") end, Tip = function() return Tell(rank, left) end }
    if rank then
        local reached = math.max(0, math.min(rank.need, rank.points))
        its.share = left and reached / rank.need or 1
        its.figures = left and W.PART:format(ns.Thousands(reached), ns.Thousands(rank.need)) or nil
        its.rest = left and W.LEFT_TO:format(ns.Thousands(left), Game.RankName(rank.rank + 1)) or W.TOP
        local opens = left and Game.Opens(rank.rank + 1)
        local note = opens and W.OPENS_ON:format(ns.Dates.Date(opens)) or left and Totals.Fewest(left, rank.rank + 1)
        if note then its.rest = W.AT_CLOCK:format(its.rest, note) end
    end
    -- As much honor as he can have is red, as the game itself writes what is at its most.
    local now, _, full = Game.Honor() or 0, Honor()
    if now > 0 then
        local words = W.HONOR_NOW:format(ns.Thousands(now))
        its.right = full and Look.Signed(words, Style.LOSS) or words
    end
    return its
end

function SummaryPvp.Left()
    return { ride = true, mount = MOUNT, Draw = function(pen) ns.Standing.Draw(pen, Mine()) end }
end

------------------------------------------------------------------ where it all came from

-- All the honor since the log began, and how much of it came in other ways than those that have a row.
local function Sum(fields, rest)
    local sum, other = 0, 0
    for _, list in ipairs({ fields, rest }) do
        for _, its in ipairs(list) do
            sum = sum + its.honor
            if its.key == "other" then other = its.honor end
        end
    end
    return sum, other
end
local function TellHonor(sum, other)
    local lines = { W.HONOR, { W.SINCE:format(PlaceRows.Began()), ns.Thousands(sum) } }
    if other > 0 then lines[3] = { W.OTHER_WAYS, ns.Thousands(other) } end
    return lines
end

function SummaryPvp.Right()
    local fields, rest = ns.PageTotals.Summary()
    PlaceRows.Fresh(false)
    local sum, other = Sum(fields, rest)
    local list, first = { Rows.Heading({ words = W.FIELDS,
        columns = { sum > 0 and { Style.WIDE - Style.INSET, W.FIGURES.honor } or nil },
        Tip = sum > 0 and function() return TellHonor(sum, other) end or nil }) }, true
    for _, its in ipairs(fields) do list[#list + 1] = PlaceRows.Field(its) end
    for _, its in ipairs(rest) do
        local Make = its.key == Game.WORLD and PlaceRows.World or its.key == "quest" and PlaceRows.Quests
        local row = Make and Make(its) or its.key ~= "other" and PlaceRows.Field(its) or nil
        if row and Make and first then row.gap, first = APART, false end
        list[#list + 1] = row
    end
    return list
end

ns.Pages.Add(SummaryPvp, { key = "summary", side = "pvp", menu = 10, stays = true })
