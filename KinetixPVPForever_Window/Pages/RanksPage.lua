local _, ns = ...
if not ns.NAME then return end

-- The page Ranks. At the right four ranks one under another, the next one the largest, with the bar of how far he is into
-- it; each with its insignia, the Rank Points still to go and the fewest wins those take, the day it opens where this week
-- stops before it, and pictures of what it lets him buy. Under them stand the insignia of all the others, dim where he has
-- not come so far. The one picked, by itself the next, he shows at the left: in all that the ranks up to it unlock, or on
-- the mount that comes with it. here.pick: its number.

local RanksPage = {}
ns.RanksPage = RanksPage
local W, Game, Character, Look, Style, Art, Rows = ns.W, ns.Game, ns.Character, ns.Look, ns.Style, ns.Art, ns.Rows
local PvpGear, Totals, PageTotals, Dates = ns.PvpGear, ns.Totals, ns.PageTotals, ns.Dates

local FEW, FIRST = 4, 66                            -- so many have a row; where the first of them begins
local LARGE, HIGH, GAP = 106, 80, 9                 -- how high the next one's row is, and the others'; how far apart
local FROM = 98                                     -- where a row's words begin
local BAR, THICK = 250, 21
local PIECE, EACH = 42, 48                          -- the pieces it unlocks, and from one to the next
local GIFT, APART = 48, 8                           -- a gift that is none of those; how far all of them are from the words
local SIGN, STRIP = 38, 66                          -- the others' insignia, and how high their line is
local STAND = { x = 262, y = 474, high = 346 }      -- where he stands
local INTO = { onehand = "MAINHANDSLOT", twohand = "MAINHANDSLOT" }
local LEFT, RIGHT, UNSEEN = 17, "SECONDARYHANDSLOT", { neck = true, trinket = true, ranged = true, offhand = true }

local ranks, shown, first                           -- all of them; the one at the left; the first of those with a row

------------------------------------------------------------------ what there is to one

-- What it unlocks, in words; "" for nothing.
local function Named(its)
    local _, many = PvpGear.Unlocks(its.rank)
    return many and W.MANY_ARMS:format(many) or its.words
end

local function Tell(its)
    local lines = { W.RANK_TITLE:format(its.rank, its.name) }
    local function Add(word, figure) lines[#lines + 1] = figure and { word, figure } or word end
    local words = Named(its)
    if words ~= "" then Add(W.UNLOCKS, words) end
    if its.takes then Add(W.IN_RANK, ns.Thousands(its.takes)) end
    if its.total then Add(W.SEASON_TOTAL, ns.Thousands(its.total)) end
    if its.reached then
        Add(W.REACHED, its.day and Dates.DayName(its.day))
        return lines
    end
    if not its.left then return lines end
    Add(W.TO_GO, ns.Thousands(its.left))
    if its.wins then
        local many = ns.Thousands(its.wins)
        Add(W.WINS, its.where and W.WINS_AT:format(many, its.where) or many)
    end
    if its.opens then Add(W.OPENS, Dates.DayName(its.opens)) elseif its.beyond then Add(W.NOT_NOW) end
    local ends = Game.SeasonEnds()
    if ends then Add(W.SEASON_ENDS, Dates.DayName(ends)) end
    return lines
end

-- What a rank lets him buy, and how many weapons there are of it, the one he would hold before the others; else what the
-- game names for it: its picture and its words.
local function Unlocks(rank)
    local list, many = PvpGear.Unlocks(rank)
    if list[1] then return list, many end
    for i, gift in ipairs(Game.RankGifts(rank)) do list[i] = { icon = gift.icon, words = gift.words } end
    return list
end

RanksPage.Unlocks = Unlocks

-- All that the ranks from one to another unlock, on him: what is seen there, and which of his places are empty with it. The
-- weapon as he holds his own: one for both hands, or one with a shield, or the same in either.
function RanksPage.Wear(from, to)
    local wear, empty = {}, {}
    for one = from, to do
        local arm, other
        for _, its in ipairs(PvpGear.Unlocks(one)) do
            if INTO[its.kind] then arm = arm or its elseif its.kind == "offhand" then other = its end
            if not (INTO[its.kind] or UNSEEN[its.kind]) then wear[#wear + 1] = { id = its.id } end
        end
        if arm then
            local held = Character.Worn(LEFT)
            wear[#wear + 1] = { id = arm.id, hand = INTO[arm.kind] }
            if arm.kind == "twohand" then
                empty[1] = LEFT
            elseif held and Character.Place(held) == "off" and other then
                wear[#wear + 1] = { id = other.id, hand = RIGHT }
            elseif held and Character.IsEither(arm.id) then
                wear[#wear + 1] = { id = arm.id, hand = RIGHT }
            end
        end
    end
    return wear, empty
end

------------------------------------------------------------------ at the left

function RanksPage.Left(here)
    ranks = PageTotals.Ranks()
    local his = (Game.Rank() or ns.EMPTY).rank or 0
    local next = math.min(Game.LAST, his + 1)
    first = math.min(next, Game.LAST - FEW + 1)
    shown = ranks[here.pick or next]
    local list, words = Unlocks(shown.rank), Named(shown)
    local line = words ~= "" and W.IT_UNLOCKS:format(words)
        or shown.day and W.REACHED_ON:format(Dates.Date(shown.day)) or nil
    local left = { x = STAND.x, y = STAND.y, high = STAND.high, Draw = function(pen)
        ns.Standing.Named(pen, shown.name, { Tip = function() return Tell(shown) end }, line)
    end }
    if shown.rank == ns.Mounts.RANK and not (list[1] and list[1].id) then left.steed = ns.Mounts.OfRace() end
    if not left.steed then left.wear, left.empty = RanksPage.Wear(1, shown.rank) end
    return left
end

------------------------------------------------------------------ the list

local function Pick(here, rank)
    Look.Sound("IG_CHARACTER_INFO_TAB")
    here.pick = rank
    ns.Redraw()
end

-- How far he is into the next rank, "1,010 / 2,500"; nil where this week stops before it or the game tells nothing.
local function Into(its)
    local now = Game.Rank()
    if not now or its.beyond or its.rank ~= now.rank + 1 or now.need <= 0 then return nil end
    local far = math.max(0, math.min(now.need, now.points))
    return far / now.need, W.PART:format(ns.Thousands(far), ns.Thousands(now.need))
end

-- What it unlocks, at a row's right end: as many pictures as there is room for beside its words, which are so long, and how
-- many more there are. Where that begins.
local function Pieces(pen, its, high, words)
    local list, many = Unlocks(its.rank)
    local right, fit = Style.WIDE - 16, #list
    if fit == 0 then return right end
    many = many or fit
    local size = list[1].id and PIECE or GIFT
    local function Wide()
        local more = many > fit and pen:Long(W.SOME_MORE:format(many - fit), Style.SMALL) + APART or 0
        return (fit - 1) * EACH + size + more
    end
    while fit > 1 and FROM + words + APART + Wide() > right do fit = fit - 1 end
    local from, top = right - (fit - 1) * EACH - size, (high - size) / 2
    for i = 1, fit do
        local one, x = list[i], from + (i - 1) * EACH
        pen:Icon(one.id and Character.ItemIcon(one.id) or one.icon, x, top, size,
            { tone = one.id and Style.Item(one.id) or Style.BRONZE })
        if one.mine then pen:Tick(x + size * 0.76, top + size * 0.76, size * 0.48) end
        if one.id then
            pen:Spot(x, top, size, size, { Click = function() ns.GearSlots.Open(one.id) end, Tip = function()
                return PvpGear.Tell(one, ns.HonorGear.Seller(Character.Place(one.id)))
            end })
        end
    end
    if many > fit then
        pen:Text(W.SOME_MORE:format(many - fit), "RIGHT", from - APART, high / 2, Style.SMALL, Style.DIM)
    end
    return right - Wide()
end

local function Rank(its, here)
    local share, figures = Into(its)
    local large = share ~= nil
    local high = large and LARGE or HIGH
    local rest = its.left and (its.wins and W.GO_WINS:format(ns.Thousands(its.left), Totals.WinsWord(its.wins))
        or W.TO_GO_ALONE:format(ns.Thousands(its.left)))
        or its.reached and (its.day and W.REACHED_ON:format(Dates.Date(its.day)) or W.REACHED) or nil
    return { high = high, gap = GAP, lit = its == shown, Tip = function() return Tell(its) end,
        Click = function() Pick(here, its.rank) end, Draw = function(pen)
            local size, x, y = large and 60 or 50, large and 16 or 20, large and 22 or 14
            pen:Piece(Art.Emblem(its.rank), x, y, size, size)
            pen:Badge(its.rank, x + size - 1, y + size - 4, 22)
            local opens = its.opens and W.OPENS_ON:format(Dates.DateShort(its.opens))
            local name = its.name .. (opens and " {" .. opens .. "}" or "")
            local long = pen:Long(its.name, Style.NAME) + (opens and pen:Long(opens, Style.SMALL) + 6 or 0)
            local room = Pieces(pen, its, high, math.max(long, rest and pen:Long(rest, Style.LINE) or 0)) - APART - FROM
            pen:Text(name, "LEFT", FROM, large and 23.4 or rest and 25.4 or high / 2, Style.NAME,
                (large or its == shown) and Style.GOLD or nil, { wide = room })
            if share then pen:Bar(FROM, 44, math.min(BAR, room), THICK, share, Style.RANK, figures) end
            if rest then pen:Text(rest, "LEFT", FROM, large and 83.7 or 53.7, Style.LINE, Style.DIM, { wide = room }) end
        end }
end

-- The others, side by side.
local function Others(list, here, his)
    local some = {}
    for _, its in ipairs(ranks) do
        if its.rank < first or its.rank >= first + FEW then some[#some + 1] = its end
    end
    local link = PageTotals.Climb()[1] and { W.YOUR_POINTS, function() ns.Go("climb") end } or nil
    list[#list + 1] = Rows.Heading({ gap = 21, link = link,
        words = his >= some[#some].rank and W.REACHED or his < some[1].rank and W.STILL_TO_COME or W.OTHER_RANKS })
    list[#list + 1] = { high = STRIP, gap = 0, bare = true, Draw = function(pen, wide)
        local step = wide / #some
        for i, its in ipairs(some) do
            local x, lit = (i - 1) * step, its == shown
            if lit then pen:Flat(x, 0, step - 2, STRIP - 2, Style.PICKED, 0.17) end
            pen:Piece(Art.Emblem(its.rank), x + (step - 2 - SIGN) / 2, 4, SIGN, SIGN,
                not its.reached and { alpha = 0.4 } or nil)
            pen:Text(tostring(its.rank), "CENTER", x + step / 2 - 1, 52.5, Style.SMALL,
                (its.now or lit) and Style.GOLD or its.reached and Style.DIM or Style.LOW)
            pen:Spot(x, 0, step - 2, STRIP - 2, { Click = function() Pick(here, its.rank) end,
                Tip = function() return Tell(its) end })
        end
    end }
end

function RanksPage.Right(here)
    local list = { top = FIRST }
    for rank = first, first + FEW - 1 do list[#list + 1] = Rank(ranks[rank], here) end
    Others(list, here, (Game.Rank() or ns.EMPTY).rank or 0)
    return list
end

ns.Pages.Add(RanksPage, { key = "ranks", side = "pvp", menu = 30 })
