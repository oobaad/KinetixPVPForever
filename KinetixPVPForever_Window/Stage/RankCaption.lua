local _, ns = ...
if not ns.NAME then return end

-- Who stands on the stage, at his feet: the medal of his rank with its number on it, its title with his name, the bar of how
-- far he is into it with those figures on it, what remains to the next rank with the fewest wins that takes, or the day that
-- rank opens, and in a line or two more what else there is of him. On the Summary that is the player, with the honor he has
-- to spend, whether that is all he can have, and his kills; there a click on any of it opens the page that has all of it. On
-- the page of his guild it is whoever is picked there (GuildPage.lua).

local RankCaption = {}
ns.RankCaption = RankCaption
local W, Game, Look, Controls, Art = ns.W, ns.Game, ns.Look, ns.Controls, ns.Art

local ACROSS, DOWN, LARGE = 88, 520, 104           -- the medal's middle, and how large it is
local LEFT, WIDE, GAP = 152, Look.END - 152, 8     -- where the writing begins, how wide the bar is; between title and name
local NAMES, BAR, TALL = 467, 489, 21              -- the middle of the title and the name; the bar's top, how high it is
local REST, LAST = 528.5, 553                      -- the middles of the line of what remains and of the last one; that one
local HIGHER, MORE = 498, 24.5                      -- where there is no bar; and from it to one more line
RankCaption.TOP, RankCaption.FOOT = NAMES, DOWN + LARGE / 2   -- the middle of its first line; where the medal ends
local ICON, IN, APART = 17, 23, 24                 -- an icon before a line, where its words begin; between two in one line
local LOW = 0.35                                   -- how far under its middle writing stands on its line, by its size

------------------------------------------------------------------ the block

-- Put(its): { rank (its number, 0 for none), sign (what is on the medal in place of the rank's; rank is then the number on
-- it), title, name, tone (the name's color), size (the name's, beside the title's),
-- share (how far the bar is filled, nil: no bar), figures (on it), rest (what remains), right: { words, tone, Tell }: at the
-- other end of that line, or, without a bar, of the first one; facts: the last lines: { picture (a piece of the game's art)
-- or icon (a file), words, note (after them, small), tone (the note's color), below (it begins a line of its own), Tell,
-- Go } each; with: a line under that, { won, lost, or words in their place, word, Tell }: games won and lost, or what was
-- cleared; Tell (the tooltip of all but those), Go }. Go(): what a click there does.
function RankCaption.New(parent)
    local block = { medal = ns.RankBar.Medal(parent, LARGE), facts = {} }
    local its = ns.EMPTY
    local function Tell() return its.Tell and its.Tell() end
    local function Go() if its.Go then its.Go() end end
    local title, name = Look.Write(parent, Look.BIG, Look.GOLD), Look.Write(parent, Look.BIG, Look.CREAM)
    local bar, rest = ns.RankBar.New(parent, LEFT, BAR, WIDE, TALL), Look.Write(parent, Look.PLAIN, Look.CREAM)
    local points = Look.Picture(parent, nil, "ARTWORK")
    Look.Icon(points, Art.POINTS)
    Look.Place(points, LEFT, REST - ICON / 2, ICON, ICON)
    block.title, block.name, block.bar, block.rest, block.points = title, name, bar, rest, points
    block.right = Look.Write(parent, Look.PLAIN, Look.CREAM)
    block.right.over = Look.Over(parent, function() return its.right and its.right.Tell() end)
    block.overs = { Look.Over(parent, Tell, Go), Look.Over(parent, Tell, Go), Look.Over(parent, Tell, Go) }
    block.record, block.with = Controls.Record(parent, Look.PLAIN), Look.Write(parent, Look.PLAIN, Look.CREAM)
    block.record.over = Look.Over(parent, function() return its.with and its.with.Tell() end)

    -- What stands at the right end of a line, its middle at y. How much room that takes.
    local function Right(y)
        local one = its.right
        block.right:SetShown(one ~= nil)
        block.right.over:SetShown(one ~= nil)
        if not one then return 0 end
        local long = Look.Say(block.right, one.words, "RIGHT", LEFT + WIDE, y)
        Look.Tone(block.right, one.tone)
        block.right.over.Put(LEFT + WIDE - long - 2, y - 10, long + 4, 20)
        return long + APART / 2
    end

    -- The title and the name in one line as wide as the bar under it, or as there is room, smaller where they are too long
    -- for that.
    local function Names(room)
        local part = its.size / Look.BIG
        local function Write(size)
            title.size, name.size = size, size * part
            local long = its.title and Look.Say(title, its.title, "LEFT", LEFT, NAMES) + GAP * size / Look.BIG or 0
            return long + Look.Say(name, its.name, "LEFT", LEFT + long, NAMES + size * (1 - part) * LOW)
        end
        local long = Look.Fit(Look.BIG, Write(Look.BIG), room, 1, Write)
        title:SetShown(its.title ~= nil)
        Look.Tone(name, its.tone)
        return long
    end

    local function Fact(i)
        local fact = { icon = Look.Picture(parent, nil, "ARTWORK"), words = Look.Write(parent, Look.PLAIN, Look.CREAM),
            note = Look.Write(parent, Look.SMALL, Look.GOLD) }
        fact.over = Look.Over(parent, function() return fact.its and fact.its.Tell and fact.its.Tell() end, function()
            if fact.its and fact.its.Go then fact.its.Go() end
        end)
        block.facts[i] = fact
        return fact
    end
    local function Facts(y)
        local x = LEFT
        for i, one in ipairs(its.facts) do
            local fact = block.facts[i] or Fact(i)
            if one.below and i > 1 then x, y = LEFT, y + MORE end
            local from = x
            fact.its = one
            fact.icon:SetShown(one.picture ~= nil or one.icon ~= nil)
            if one.picture then Look.Cut(fact.icon, one.picture) elseif one.icon then Look.Icon(fact.icon, one.icon) end
            Look.Around(fact.icon, x + ICON / 2, y, one.picture and 10 or 8)
            if one.picture or one.icon then x = x + IN end
            x = x + Look.Say(fact.words, one.words, "LEFT", x, y)
            fact.note:SetShown(one.note ~= nil)
            if one.note then
                Look.Tone(fact.note, one.tone or Look.GOLD)
                fact.note.size = one.large or Look.SMALL
                x = x + 6 + Look.Say(fact.note, one.note, "LEFT", x + 6, y)
            end
            fact.over.Put(from - 2, y - 11, x - from + 4, 22)
            x = x + APART
        end
        for i = #its.facts + 1, #block.facts do
            for _, piece in ipairs({ "icon", "words", "note", "over" }) do block.facts[i][piece]:Hide() end
        end
        local with = its.with
        y = its.facts[1] and y + MORE or y
        local long = with and with.words and block.record.Say(with.words, "LEFT", LEFT, y)
            or block.record.Put(with and with.won or 0, with and with.lost or 0, "LEFT", LEFT, y)
        block.with:SetShown(long > 0)
        block.record.over:SetShown(long > 0)
        if long > 0 then
            long = long + 7 + Look.Say(block.with, with.word, "LEFT", LEFT + long + 7, y, WIDE - long - 7, 10)
            block.record.over.Put(LEFT - 2, y - 11, long + 4, 22)
        end
    end

    function block.Put(one)
        its = one
        local some = its.share ~= nil
        local taken = Right(some and REST or NAMES + (Look.BIG - Look.PLAIN) * LOW)
        block.medal.Put(its.rank, ACROSS, DOWN, its.sign)
        block.overs[1].Put(ACROSS - 45, DOWN - 45, 90, 90)
        block.overs[2].Put(LEFT, NAMES - 14, Names(some and WIDE or WIDE - taken), 28)
        for _, piece in ipairs({ bar, rest, points }) do piece:SetShown(some) end
        points:SetShown(some and not its.sign)
        block.overs[3]:SetShown(some)
        if some then
            bar.Put(its.share, nil, its.figures)
            block.overs[3].Put(LEFT, BAR - 2, WIDE, REST + 11 - BAR + 2)
            local from = its.sign and 0 or IN
            Look.Say(rest, its.rest, "LEFT", LEFT + from, REST, WIDE - from - taken, 10)
        end
        Facts(some and LAST or HIGHER)
    end
    return block
end

------------------------------------------------------------------ the player

-- The rank, where the game tells one: { rank, points, need, total, limit }.
local room, block, rank

-- A click leads to another page, by its key; the last line of what is told there says so.
local function To(key, Then)
    return function()
        Look.Sound("IG_CHARACTER_INFO_TAB")
        ns.Tabs.Open(key)
        if Then then Then() end
        ns.Redraw()
    end
end
local function Says(What, words)
    return function()
        local told = What()
        if not told then return nil end
        local lines = { long = told.long }
        for i, line in ipairs(told) do lines[i] = line end
        lines[#lines + 1] = { words, tone = Look.GRAY }
        return lines
    end
end

-- The Rank Points still to come to the next rank; nil at the highest, and where the game tells nothing of the next.
local function Left()
    if not (rank.need > 0 and rank.rank < Game.LAST) then return nil end
    return rank.need - math.max(0, math.min(rank.need, rank.points))
end

-- The rank, the Rank Points of all, the week's maximum; the wins the next rank takes in each kind of battleground, where
-- this week lets him have it.
local function Tell()
    if not (rank and rank.rank > 0) then return nil end
    local lines = { W.RANK_TITLE:format(rank.rank, Game.RankName(rank.rank)) }
    if rank.total then lines[2] = { W.POINTS, ns.Thousands(rank.total) } end
    if rank.limit > 0 and rank.limit < Game.LAST then
        lines[#lines + 1] = { W.LIMIT_IS, Game.RankName(rank.limit) }
    end
    for _, its in ipairs(ns.Totals.Wins(Left(), rank.rank + 1)) do
        local names = table.concat(its.names, ", ")
        lines[#lines + 1] = { its.called and W.CALLED_AT:format(names) or names,
            W.WINS_EACH:format(ns.Totals.WinsWord(its.wins), ns.Thousands(its.each)) }
    end
    return lines
end

-- The honor he has to spend, and whether no more fits; also at the slots on the page Gear.
function RankCaption.Honor()
    local now, most = Game.Honor()
    if not now then return nil end
    local lines = { { W.HONOR, most > 0 and W.OF:format(ns.Thousands(now), ns.Thousands(most)) or ns.Thousands(now) } }
    if most > 0 and now >= most then lines[2] = W.AT_CAP_TIP end
    return lines
end

-- His kills by where they were, as far as the game counts them apart.
local function Kills()
    local fields, world = ns.CareerPvp.Kills()
    local lines = { W.CAREER.kills }
    if fields > 0 then lines[2] = { W.IN_GAMES, ns.Thousands(fields) } end
    if world > 0 then lines[#lines + 1] = { W.WORLD, ns.Thousands(world) } end
    return lines
end

function RankCaption.Make(caption)
    room = Look.Room(caption, 0)
    block = RankCaption.New(room)
end

-- What the block has of the player.
local function Mine()
    rank = Game.Rank()
    local its = { rank = rank and rank.rank or 0, name = Game.Name() or "", tone = Look.CREAM, size = Look.LARGE, facts = {},
        Tell = Says(Tell, W.TO_RANKS), Go = To("ranks") }
    its.title = its.rank > 0 and Game.RankName(its.rank) or nil
    if rank then
        local left, reached = Left(), math.max(0, math.min(rank.need, rank.points))
        its.share = left and reached / rank.need or 1
        its.figures = left and W.PART:format(ns.Thousands(reached), ns.Thousands(rank.need)) or nil
        its.rest = left and W.LEFT_TO:format(ns.Thousands(left), Game.RankName(rank.rank + 1)) or W.TOP
        local opens = left and Game.Opens(rank.rank + 1)
        local note = opens and W.OPENS_ON:format(ns.Dates.Date(opens)) or left and ns.Totals.Fewest(left, rank.rank + 1)
        if note then its.rest = its.rest .. ", " .. note end
    end
    local now, most = Game.Honor()
    local many = Game.Kills() or 0
    if (now or 0) > 0 then
        its.facts[1] = { picture = Art.Side().crest, words = W.HONOR_NOW:format(ns.Thousands(now)),
            note = (most or 0) > 0 and now >= most and W.AT_CAP or nil, Tell = Says(RankCaption.Honor, W.BUYS_TIP),
            Go = To("gear", function() ns.GearPage.From("honor") end) }
    end
    if many > 0 then
        its.facts[#its.facts + 1] = { icon = Art.KILLS, Tell = Says(Kills, W.TO_CAREER), Go = To("career"),
            words = many == 1 and W.ONE_KILL or W.KILLS:format(ns.Thousands(many)) }
    end
    return its
end
function RankCaption.Draw() block.Put(Mine()) end

-- The same for the half for dungeons and raids (SummaryPve.lua): his class on the medal with his level, his experience as
-- long as there is a level to come, what his gear is worth, how many bosses he has killed and how much he has cleared.
function RankCaption.Pve()
    local class, level = ns.Character.Class(), ns.Character.Level()
    local its = { rank = level, sign = class and Art.Class(class), name = Game.Name() or "", size = Look.BIG, facts = {},
        tone = ns.Share.Tone({ class = class }) }
    local have, of = Game.Experience()
    if of then
        its.share, its.figures = have / of, W.PART:format(ns.Thousands(have), ns.Thousands(of))
        its.rest = W.TO_LEVEL:format(ns.Thousands(of - have), level + 1)
        its.Tell = function() return { W.XP, { W.AT_LEVEL:format(level), its.figures } } end
    end
    local worth = Game.GearLevel()
    if worth then
        its.facts[1] = { icon = Art.ARMOR, words = W.ITEM_LEVEL:format(worth),
            Tell = Says(function() return W.ITEM_LEVEL_TIP end, W.TO_GEAR), Go = To("gear") }
    end
    for i, one in ipairs(ns.SummaryPve.Facts()) do
        one.Tell, one.Go = Says(one.Tell, W.TO_CAREER), To("career")
        one.icon, one.below = i == 1 and Art.KILLS or nil, i == 1
        its.facts[#its.facts + 1] = one
    end
    return its
end

-- Its pieces, for the tests.
function RankCaption.Parts() return { room = room, block = block } end
