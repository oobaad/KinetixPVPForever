local _, ns = ...
if not ns.NAME then return end

-- The page Ranks. Along its top the insignia of the ranks he has come past, his own in a light; under them a row for each of
-- those to come, the next one the largest: its insignia with the number, its title, the Rank Points still to go and the
-- fewest wins those take, the bar of how far he is into it, or the day it opens where this week stops before it, and what it
-- lets him buy; where the others are small, those figures stand in columns with a head each. A click on any of them picks
-- it, the next one is picked by itself: then he stands on the stage in all that the ranks up to it unlock, and at his feet
-- are its title and what it lets him buy, with what that takes. Under the pointer a rank tells what it unlocks, the Rank
-- Points it takes, and when he reached it, or when it opens and the season ends.

local RanksPage = {}
ns.RanksPage = RanksPage
local W, Game, Character, Look, Controls, Art, PvpGear, Totals, PageTotals, Dates = ns.W, ns.Game, ns.Character, ns.Look,
    ns.Controls, ns.Art, ns.PvpGear, ns.Totals, ns.PageTotals, ns.Dates

local WIDE = Look.RIGHT - Look.LEFT
-- Along the top: the middles of the insignia and of their numbers, how large they are, his own, and how high one's place is.
local SIGNS, NUMBERS, SIGN, OWN, PLACE = 92, 119, 34, 38, 58
-- The rows: where the first one begins, and where it does with nothing over it; how high one is at the most, and the next
-- one where there are many; how far they are apart, and how far where they are small; how many there are at the least.
local TOP, ALONE, HIGH, LESS, GAP, NEAR, LEAST = 144, 72, 136, 108, 8, 4, 3
local TALL, TWO = 88, 60                            -- so high a row is as in the picture; so high, and it has two lines
local MIDDLE, WORDS, LINE = 52, 116, 64             -- the middle of a row's insignia; where its words begin, a small one's
-- In a small one: where its number ends, and the right ends of its columns; the room for the heads of those.
local COUNT, COLUMNS, HEADS = 54, { left = 253, wins = 293, opens = 347 }, 18
local TITLES = { left = { W.TO_GO, W.TO_GO_TIP }, wins = { W.WINS, W.WINS_TIP }, opens = { W.OPENS, W.OPENS_TIP } }
local BAR, THICK = 190, 21                          -- the bar's size
local FACE, FEW, IN = 44, 22, 20                    -- the pictures of what it unlocks, how far apart; how far from its end
local SMALLER, CLOSE = 36, 9                        -- the same where there are more than two
local LITTLE, TIGHT = 32, 4                         -- the same in a small row
-- On the stage: the middle of the title, the top of the first piece and from one to the next, how large its picture is, and
-- how far beside that its name begins; how far under the last one a line may follow.
local TITLE, PIECES, STEP, ICON, NAME, UNDER = 444, 476, 46, 40, 14, 29
local LIT = { 1, 0.67, 0.3 }
local INTO = { onehand = "MAINHANDSLOT", twohand = "MAINHANDSLOT" }
local LEFT, RIGHT, UNSEEN = 17, "SECONDARYHANDSLOT", { neck = true, trinket = true, ranged = true, offhand = true }
local page, title, note, shelf
local signs, rows, heads = {}, {}, {}
local picked, shown                                 -- the rank picked, by its number, nil: none so far; and the one seen

------------------------------------------------------------------ under the pointer

local function Tell(its)
    if not its then return nil end
    local lines = { W.RANK_TITLE:format(its.rank, its.name) }
    local function Add(word, figure) lines[#lines + 1] = figure and { word, figure } or word end
    if its.words ~= "" then Add(W.UNLOCKS, its.words) end
    if its.takes then Add(W.IN_RANK, ns.Thousands(its.takes)) end
    if its.total then Add(W.SEASON_TOTAL, ns.Thousands(its.total)) end
    if its.reached then
        Add(W.REACHED, its.day and Dates.DayName(its.day))
        return lines
    end
    if not its.left then return lines[2] and lines or nil end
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

local function Pick(rank)
    Look.Sound("IG_CHARACTER_INFO_TAB")
    picked = rank
    ns.Redraw()
end

------------------------------------------------------------------ what a rank unlocks

-- What a rank lets him buy, and how many weapons there are of it; else what the game names for it, a picture and its words.
local function Unlocks(rank)
    local list, many = PvpGear.Unlocks(rank)
    if list[1] then return list, many end
    for i, gift in ipairs(Game.RankGifts(rank)) do list[i] = { icon = gift.icon, words = gift.words } end
    return list
end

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

-- All that a piece takes, but for the rank it is told under.
local function Takes(one)
    local list = {}
    for _, part in ipairs(PvpGear.Whole(one)) do
        if part.what ~= "rank" then list[#list + 1] = part end
    end
    return not list[1] and one.blue and PvpGear.ALL or list
end

-- What a rank lets him buy, piece under piece, each with what it takes: its picture, its name and that; of the weapons the
-- one he would hold. Put(rank, x, y, right, size, step): where the first picture is and the names end, how large a picture
-- is, and from one to the next. How many there are. Click(): what a click on a picture does, nothing where it is nil.
function RanksPage.Shelf(parent, Click)
    local pieces = {}
    local function Make(i)
        local piece = { name = Look.Write(parent, Look.LARGE, Look.EPIC), price = ns.ItemValues.Price(parent, Look.PLAIN),
            his = Look.Write(parent, Look.PLAIN, Look.COLD) }
        piece.icon = ns.ItemPicture.New(parent, function()
            if piece.its.id then return PvpGear.Tell(piece.its, ns.HonorGear.Seller(Character.Place(piece.its.id))) end
            return { piece.its.words }
        end, Click or function() end)
        pieces[i] = piece
        return piece
    end
    function pieces.Put(rank, left, top, right, size, step)
        local list = Unlocks(rank)
        local many = list[1] and INTO[list[1].kind] and 1 or #list
        for i = 1, math.max(many, #pieces) do
            local piece, one = pieces[i] or Make(i), i <= many and list[i] or nil
            local x, y = left + size + NAME, top + (i - 1) * step
            local first, second = y + size * 0.27, y + size * 0.8
            for _, part in ipairs({ piece.icon, piece.name }) do part:SetShown(one ~= nil) end
            piece.his:SetShown(one ~= nil and one.mine == true)
            if one and one.id and not one.mine then
                piece.price.Put(Takes(one), "LEFT", x, second, true)
            else
                piece.price.Hide()
            end
            if one then
                piece.its = one
                piece.icon.Put(one.id and Character.ItemIcon(one.id) or one.icon, left + 1, y, size,
                    { tone = one.id and ns.ItemPicture.Tone(one.id) or Look.BRONZE, dead = not Click })
                Look.Tone(piece.name, one.id and ns.ItemPicture.Tone(one.id) or Look.CREAM)
                Look.Say(piece.name, one.id and Character.Short(one.id) or one.words, "LEFT", x, one.id and first
                    or y + size / 2,
                    right - x, 12)
                if one.mine then Look.Say(piece.his, Character.Wears(one.id) and W.WORN or W.HIS, "LEFT", x, second) end
            end
        end
        return many
    end
    return pieces
end

------------------------------------------------------------------ the rank picked, on the stage

-- Its title, and under that what it lets him buy. Last that he is seen in all there is, for the highest rank; for one he has
-- the day he reached it on.
local function Caption(its)
    Look.Say(title, its.name, "LEFT", Look.SIDE, TITLE, Look.END - Look.SIDE, 24)
    local many = shelf.Put(its.rank, Look.SIDE, PIECES, Look.END, ICON, STEP)
    local words = its.rank == Game.LAST and W.ALL_UNLOCKED or its.day and W.REACHED_ON:format(Dates.Date(its.day)) or nil
    note:SetShown(words ~= nil and many < 2)
    if note:IsShown() then Look.Say(note, words, "LEFT", Look.SIDE, PIECES + math.max(0, many - 1) * STEP + ICON + UNDER) end
end

------------------------------------------------------------------ along the top

local function Sign(i)
    local sign = CreateFrame("Button", nil, page)
    Controls.Ground(sign)
    sign.glow, sign.art = Look.Glow(sign, "BACKGROUND", 2, LIT, 0.5), Look.Picture(sign, nil, "ARTWORK")
    sign.number = Look.Write(sign, Look.SMALL, Look.COLD)
    Look.Tip(sign, function() return Tell(sign.its) end)
    sign:RegisterForClicks("LeftButtonUp")
    ns.Script(sign, "OnClick", function() Pick(sign.its.rank) end)
    signs[i] = sign
    return sign
end

-- So many of them, from the first rank on, as far apart as eleven are at the least.
local function Signs(ranks, many)
    local step = (WIDE - SIGN) / math.max(10, many - 1)
    for i = 1, math.max(many, #signs) do
        local sign, its = signs[i] or Sign(i), i <= many and ranks[i] or nil
        sign:SetShown(its ~= nil)
        if its then
            local wide = step - 4
            sign.its = its
            Look.Place(sign, Look.LEFT + SIGN / 2 + (i - 1) * step - wide / 2, SIGNS - 24, wide, PLACE)
            sign.Ground(wide, PLACE, i == shown.rank, false)
            Look.Cut(sign.art, Art.Emblem(i))
            Look.Around(sign.art, wide / 2, 24, (its.now and OWN or SIGN) / 2)
            Look.Tint(sign.art, Look.WHITE, (its.now or i == shown.rank) and 1 or 0.8)
            Look.Around(sign.glow, wide / 2, 24, 34)
            sign.glow:SetShown(its.now)
            Look.Tone(sign.number, (its.now or i == shown.rank) and Look.GOLD or Look.COLD)
            Look.Say(sign.number, tostring(i), "CENTER", wide / 2, 24 + NUMBERS - SIGNS)
        end
    end
end

------------------------------------------------------------------ the rows

local function Row(i)
    local row = CreateFrame("Button", nil, page)
    Controls.Ground(row)
    row.glow, row.art = Look.Glow(page, "BACKGROUND", 0, Art.Side().shine, 0.14), Look.Picture(row, nil, "ARTWORK")
    row.rim, row.disc = Look.Flat(row, "ARTWORK", 5, Look.GOLD), Look.Flat(row, "ARTWORK", 6, Look.NIGHT)
    for _, piece in ipairs({ row.rim, row.disc }) do Look.Round(piece) end
    row.number = Look.Write(row, Look.SMALL, Look.GOLD)
    row.name, row.go, row.opens = Look.Write(row, Look.BIG, Look.CREAM), Look.Write(row, Look.PLAIN, Look.CREAM),
        Look.Write(row, Look.PLAIN, Look.COLD)
    row.faces, row.words, row.many = {}, {}, Look.Write(row, Look.SMALL, Look.COLD)
    row.figures = { left = Look.Write(row, Look.PLAIN, Look.CREAM), wins = Look.Write(row, Look.PLAIN, Look.PALE),
        opens = Look.Write(row, Look.SMALL, Look.COLD) }
    Look.Tip(row, function() return Tell(row.its) end)
    row:RegisterForClicks("LeftButtonUp")
    ns.Script(row, "OnClick", function() Pick(row.its.rank) end)
    rows[i] = row
    return row
end

-- What it unlocks at its right end: a picture each, in a large row with a word under it, or how many there are.
local function Faces(row, its, high)
    local list, many = Unlocks(its.rank)
    local large = high >= TALL
    local size = large and (#list > 2 and SMALLER or FACE) or math.min(LITTLE, high - 6)
    local apart = size == FACE and FEW or large and CLOSE or TIGHT
    local from, up = WIDE - (large and IN or 8) - #list * (size + apart) + apart, high / 2 - size / 2 - (large and 8 or 0)
    local wear = large and not many
    for i = 1, math.max(#list, #row.faces) do
        local one, face, word = list[i], row.faces[i], row.words[i]
        if one and not face then
            face = ns.ItemPicture.New(row, function(piece)
                if piece.its.id then return PvpGear.Tell(piece.its, ns.HonorGear.Seller(Character.Place(piece.its.id))) end
                return { piece.its.words }
            end, function() Pick(row.its.rank) end)
            word = Look.Write(row, Look.SMALL, Look.COLD)
            row.faces[i], row.words[i] = face, word
        end
        if face then face:SetShown(one ~= nil) end
        if word then word:SetShown(one ~= nil and wear) end
        if one then
            local x = from + (i - 1) * (size + apart)
            face.its = one
            face.Put(one.id and Character.ItemIcon(one.id) or one.icon, x, up, size,
                { tone = one.id and ns.ItemPicture.Tone(one.id) or Look.BRONZE })
            if wear then
                local words, middle = one.words or W.PLACES[one.kind] or "", x + size / 2
                local long = Look.Say(word, words, "CENTER", middle, up + size + 16)
                if middle + long / 2 > WIDE - 6 then Look.Say(word, words, "RIGHT", WIDE - 6, up + size + 16) end
            end
        end
    end
    row.many:SetShown(large and many ~= nil)
    if row.many:IsShown() then
        Look.Say(row.many, W.MANY_ARMS:format(many), "CENTER", (from + WIDE - IN) / 2, up + size + 16)
    end
    return from
end

-- How far he is into the next rank, "1,010 / 2,500"; nil where this week stops before it or the game tells nothing.
local function Into(its)
    local now = Game.Rank()
    if not now or its.beyond or its.rank ~= now.rank + 1 or now.need <= 0 then return nil end
    local far = math.max(0, math.min(now.need, now.points))
    return far / now.need, W.PART:format(ns.Thousands(far), ns.Thousands(now.need))
end

local function Put(row, its, y, high)
    local middle, lit, two = high / 2, its.rank == shown.rank, high >= TWO
    local large = high >= TALL
    row.its = its
    Look.Place(row, Look.LEFT, y, WIDE, high)
    row.Ground(WIDE, high, lit, true, large and 0.11 or nil)
    local size = two and math.min(84, high * 0.8) or math.min(SIGN, high - 3)
    local across = two and MIDDLE or 24
    row.glow:SetShown(two)
    Look.Around(row.glow, Look.LEFT + across - 3, y + middle, 75, middle + 6)
    Look.Tint(row.glow, Art.Side().shine, (its.now or its.next) and 0.26 or 0.14)
    Look.Cut(row.art, Art.Emblem(its.rank))
    Look.Around(row.art, across, middle, size / 2)
    Look.Tint(row.art, Look.WHITE, its.reached and 1 or two and 1 or 0.8)

    -- The number: on a disc at the insignia, in a small row beside it.
    local off = size * 0.357
    for _, piece in ipairs({ row.rim, row.disc }) do piece:SetShown(two) end
    Look.Around(row.rim, across + off, middle + off, 11)
    Look.Around(row.disc, across + off, middle + off, 9.5)
    Look.Tone(row.number, (two or lit or its.now) and Look.GOLD or Look.COLD)
    Look.Say(row.number, tostring(its.rank), two and "CENTER" or "RIGHT", two and across + off or COUNT,
        two and middle + off or middle)

    local from = Faces(row, its, high)
    local share, figures = Into(its)
    local x = two and WORDS or LINE
    local room = from - 12 - x
    -- What is still to go stands in a small row in columns, else in words; of one he has, the day he reached it on.
    local small = not two and its.left ~= nil
    local cells = { left = small and ns.Thousands(its.left), wins = small and its.wins and ns.Thousands(its.wins),
        opens = small and its.opens and Dates.DateShort(its.opens) }
    for key, text in pairs(row.figures) do
        text:SetShown(cells[key] ~= nil and cells[key] ~= false)
        if cells[key] then Look.Say(text, cells[key], "RIGHT", COLUMNS[key], middle) end
    end
    local go = its.left and (its.wins and W.GO_WINS:format(ns.Thousands(its.left), Totals.WinsWord(its.wins))
        or W.TO_GO_ALONE:format(ns.Thousands(its.left))) or its.day and W.REACHED_ON:format(Dates.Date(its.day))
        or its.reached and W.REACHED or nil
    if small then go = nil end
    row.go:SetShown(go ~= nil)
    row.go.size = two and Look.PLAIN or Look.SMALL
    Look.Tone(row.go, two and Look.CREAM or Look.COLD)
    if two then
        if go then Look.Say(row.go, go, "LEFT", x, large and middle or middle + 12, room, 11) end
    elseif small then
        room = COLUMNS.left - Look.Long(row.figures.left) - 10 - x
    elseif go then
        local right = math.min(COLUMNS.opens, from - 12)
        room = right - Look.Say(row.go, go, "RIGHT", right, middle) - 10 - x
    end
    local opens = its.opens and W.OPENS_AT:format(Dates.Date(its.opens)) or nil
    row.name.size = large and Look.BIG or two and Look.LARGE or Look.PLAIN
    Look.Tone(row.name, lit and Look.GOLD or Look.CREAM)
    Look.Say(row.name, its.name, "LEFT", x, large and middle - 34 * math.min(1, high / 120) or two and middle - 11 or middle,
        room, 11)
    row.opens:SetShown(large and opens ~= nil and not share)
    if row.opens:IsShown() then Look.Say(row.opens, opens, "LEFT", x, middle + 24 * math.min(1, high / 120), room, 11) end
    if share and two and not row.bar then row.bar = ns.RankBar.New(row, 0, 0, BAR, THICK) end
    if row.bar then row.bar:SetShown(share ~= nil and large) end
    if share and large then
        Look.Place(row.bar, WORDS, middle + 18 * math.min(1, high / 120), BAR, THICK)
        row.bar.Put(share, nil, figures)
    end
    row:Show()
end

------------------------------------------------------------------ the page

function RanksPage.Make(window)
    page = ns.Stage.Page(window)
    title, note = Look.Write(page.caption, Look.GREAT, Look.GOLD), Look.Write(page.caption, Look.SMALL, Look.COLD)
    for _, key in ipairs({ "left", "wins", "opens" }) do
        heads[key] = Look.Write(page, Look.SMALL, Look.COLD)
        heads[key].over = Look.Over(page, function() return TITLES[key] end)
    end
    shelf = RanksPage.Shelf(page.caption)
end

function RanksPage.Draw()
    local ranks, his = PageTotals.Ranks(), (Game.Rank() or ns.EMPTY).rank or 0
    local next = math.min(Game.LAST, his + 1)
    ranks[next].next = not ranks[next].reached
    shown = ranks[picked or next]
    -- Those he has come past stand along the top; of the rows there are three at the least, and where he has come past two
    -- only, those are rows too.
    local first = his < LEAST and 1 or math.min(next, Game.LAST - LEAST + 1)
    Signs(ranks, first - 1)
    local top, many = first > 1 and TOP or ALONE, Game.LAST - first + 1
    local room, large = Look.FOOT - top, many > 6 and LESS or HIGH
    local gap, each = GAP, math.min(HIGH, (room + GAP) / many - GAP)
    local small = false
    if many > LEAST then
        each = (room - large) / (many - 1) - gap
        small = each < TWO
        if small then gap, each = NEAR, (room - large - HEADS) / (many - 1) - NEAR end
    end
    -- The heads of the small ones' columns are over the first of those after the next one; of a column all of them leave
    -- empty there is none.
    local y, line, has = top, nil, {}
    for rank = first, Game.LAST do
        local its, high = ranks[rank], many > LEAST and rank == next and large or each
        if small and rank == next + 1 then line, y = y + (HEADS - gap) / 2, y + HEADS end
        for key in pairs(COLUMNS) do has[key] = has[key] or line ~= nil and its[key] ~= nil end
        Put(rows[rank - first + 1] or Row(rank - first + 1), its, y, high)
        y = y + high + gap
    end
    for key, head in pairs(heads) do
        head:SetShown(has[key] == true)
        head.over:SetShown(has[key] == true)
        if has[key] then
            local right = Look.LEFT + COLUMNS[key]
            local long = Look.Say(head, TITLES[key][1], "RIGHT", right, line)
            head.over.Put(right - long - 4, line - HEADS / 2, long + 8, HEADS)
        end
    end
    for i = many + 1, #rows do
        rows[i]:Hide()
        rows[i].glow:Hide()
    end
    Caption(shown)
end

function RanksPage.Stage()
    local wear, empty = RanksPage.Wear(1, shown.rank)
    return { x = 234, y = 400, high = 296, mount = { 432, 366 }, wear = wear, empty = empty, top = TITLE }
end
function RanksPage.Show(on) page.Turn(on) end

-- As the window closes: none is picked then.
function RanksPage.Off() picked = nil end

ns.Pages.Add(RanksPage, { key = "ranks", side = "pvp", menu = 30 })

-- Its pieces, for the tests.
function RanksPage.Parts()
    return { page = page, title = title, note = note, signs = signs, heads = heads, rows = rows, pieces = shelf,
        shown = shown }
end
