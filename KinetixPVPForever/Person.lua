local _, ns = ...

-- Who stands on the stage, at his feet: the medal of his rank with its number on it, its title with his name, the bar of how
-- far he is into it with those figures on it, what remains to the next rank with the fewest wins that takes, or the day that
-- rank opens, and in one line more what else there is of him. On the Summary that is the player, with the honor he has to
-- spend, whether that is all he can have, and his kills; on the page of his guild whoever is picked there (People.lua).

local Person = {}
ns.Person = Person
local W, Game, Look, Art = ns.W, ns.Game, ns.Look, ns.Art

local ACROSS, DOWN, LARGE = 88, 512, 104           -- the medal's middle, and how large it is
local LEFT, WIDE, GAP = 152, Look.END - 152, 8     -- where the writing begins, how wide the bar is; between title and name
local NAMES, BAR, TALL = 459, 481, 21              -- the middle of the title and the name; the bar's top, how high it is
local REST, LAST = 520.5, 545                      -- the middles of the line of what remains and of the last one; that one
local HIGHER, MORE = 490, 24.5                      -- where there is no bar; and from it to one more line
Person.TOP, Person.FOOT = NAMES, DOWN + LARGE / 2   -- the middle of its first line; where the medal ends
local ICON, IN, APART = 17, 23, 24                 -- an icon before a line, where its words begin; between two in the last
local LOW = 0.35                                   -- how far under its middle writing stands on its line, by its size

------------------------------------------------------------------ the block

-- Put(its): { rank (its number, 0 for none), sign (what is on the medal in place of the rank's; rank is then the number on
-- it), title, name, tone (the name's color), size (the name's, beside the title's),
-- share (how far the bar is filled, nil: no bar), figures (on it), rest (what remains), facts: the last line: { picture (a
-- piece of the game's art) or icon (a file), words, note (after them, small), tone (the note's color), Tell } each; with: a
-- line under that, { won, lost, or words in their place, word, Tell }: games won and lost, or what was cleared; Tell (the
-- tooltip of all but those) }.
function ns.Block(parent)
    local block = { medal = ns.Medal(parent, LARGE), facts = {} }
    local its = ns.EMPTY
    local function Tell() return its.Tell and its.Tell() end
    local title, name = Look.Write(parent, Look.BIG, Look.GOLD), Look.Write(parent, Look.BIG, Look.CREAM)
    local bar, rest = ns.RankBar(parent, LEFT, BAR, WIDE, TALL), Look.Write(parent, Look.PLAIN, Look.CREAM)
    local points = Look.Picture(parent, nil, "ARTWORK")
    Look.Icon(points, Art.POINTS)
    Look.Place(points, LEFT, REST - ICON / 2, ICON, ICON)
    block.title, block.name, block.bar, block.rest, block.points = title, name, bar, rest, points
    block.overs = { Look.Over(parent, Tell), Look.Over(parent, Tell), Look.Over(parent, Tell) }
    block.record, block.with = Look.Record(parent, Look.PLAIN), Look.Write(parent, Look.PLAIN, Look.CREAM)
    block.record.over = Look.Over(parent, function() return its.with and its.with.Tell() end)

    -- The title and the name in one line as wide as the bar under it, smaller where they are too long for that.
    local function Names()
        local part, long = its.size / Look.BIG, 0
        local function Write(size)
            title.size, name.size = size, size * part
            long = its.title and Look.Say(title, its.title, "LEFT", LEFT, NAMES) + GAP * size / Look.BIG or 0
            long = long + Look.Say(name, its.name, "LEFT", LEFT + long, NAMES + size * (1 - part) * LOW)
        end
        title:SetShown(its.title ~= nil)
        Write(Look.BIG)
        if long > WIDE then Write(math.floor(Look.BIG * WIDE / long * 2) / 2) end
        title:SetShown(its.title ~= nil)
        Look.Tone(name, its.tone)
        return long
    end

    local function Fact(i)
        local fact = { icon = Look.Picture(parent, nil, "ARTWORK"), words = Look.Write(parent, Look.PLAIN, Look.CREAM),
            note = Look.Write(parent, Look.SMALL, Look.GOLD) }
        fact.over = Look.Over(parent, function() return fact.its and fact.its.Tell and fact.its.Tell() end)
        block.facts[i] = fact
        return fact
    end
    local function Facts(last)
        local x = LEFT
        for i, one in ipairs(its.facts) do
            local fact = block.facts[i] or Fact(i)
            local from = x
            fact.its = one
            fact.icon:SetShown(one.picture ~= nil or one.icon ~= nil)
            if one.picture then Look.Cut(fact.icon, one.picture) elseif one.icon then Look.Icon(fact.icon, one.icon) end
            Look.Around(fact.icon, x + ICON / 2, last, one.picture and 10 or 8)
            if one.picture or one.icon then x = x + IN end
            x = x + Look.Say(fact.words, one.words, "LEFT", x, last)
            fact.note:SetShown(one.note ~= nil)
            if one.note then
                Look.Tone(fact.note, one.tone or Look.GOLD)
                fact.note.size = one.large or Look.SMALL
                x = x + 6 + Look.Say(fact.note, one.note, "LEFT", x + 6, last)
            end
            fact.over.Put(from - 2, last - 11, x - from + 4, 22)
            x = x + APART
        end
        for i = #its.facts + 1, #block.facts do
            for _, piece in ipairs({ "icon", "words", "note", "over" }) do block.facts[i][piece]:Hide() end
        end
        local with, y = its.with, its.facts[1] and last + MORE or last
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
        block.medal.Put(its.rank, ACROSS, DOWN, its.sign)
        block.overs[1].Put(ACROSS - 45, DOWN - 45, 90, 90)
        block.overs[2].Put(LEFT, NAMES - 14, Names(), 28)
        local some = its.share ~= nil
        for _, piece in ipairs({ bar, rest, points }) do piece:SetShown(some) end
        points:SetShown(some and not its.sign)
        block.overs[3]:SetShown(some)
        if some then
            bar.Put(its.share, nil, its.figures)
            block.overs[3].Put(LEFT, BAR - 2, WIDE, REST + 11 - BAR + 2)
            local from = its.sign and 0 or IN
            Look.Say(rest, its.rest, "LEFT", LEFT + from, REST, WIDE - from, 10)
        end
        Facts(some and LAST or HIGHER)
    end
    return block
end

------------------------------------------------------------------ the player

-- The rank, where the game tells one: { rank, points, need, total, limit }.
local room, block, rank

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
function Person.Honor()
    local now, most = Game.Honor()
    if not now then return nil end
    local lines = { { W.HONOR, most > 0 and W.OF:format(ns.Thousands(now), ns.Thousands(most)) or ns.Thousands(now) } }
    if most > 0 and now >= most then lines[2] = W.AT_CAP_TIP end
    return lines
end

-- His kills by where they were, as far as the game counts them apart.
local function Kills()
    local fields, world = ns.Career.Kills()
    local lines = { W.CAREER.kills }
    if fields > 0 then lines[2] = { W.IN_GAMES, ns.Thousands(fields) } end
    if world > 0 then lines[#lines + 1] = { W.WORLD, ns.Thousands(world) } end
    return lines[2] and lines or nil
end

function Person.Make(caption)
    room = Look.Room(caption, 0)
    block = ns.Block(room)
end

-- What the block has of the player, on the page Groups too, while he is up for nothing.
function Person.Its()
    rank = Game.Rank()
    local its = { rank = rank and rank.rank or 0, name = Game.Name() or "", tone = Look.CREAM, size = Look.LARGE, facts = {},
        Tell = Tell }
    its.title = its.rank > 0 and Game.RankName(its.rank) or nil
    if rank then
        local left, reached = Left(), math.max(0, math.min(rank.need, rank.points))
        its.share = left and reached / rank.need or 1
        its.figures = left and W.PART:format(ns.Thousands(reached), ns.Thousands(rank.need)) or nil
        its.rest = left and W.LEFT_TO:format(ns.Thousands(left), Game.RankName(rank.rank + 1)) or W.TOP
        local opens = left and Game.Opens(rank.rank + 1)
        local note = opens and W.OPENS_ON:format(ns.Totals.Date(opens)) or left and ns.Totals.Fewest(left, rank.rank + 1)
        if note then its.rest = its.rest .. ", " .. note end
    end
    local now, most = Game.Honor()
    local many = Game.Kills() or 0
    if (now or 0) > 0 then
        its.facts[1] = { picture = Art.Side().crest, words = W.HONOR_NOW:format(ns.Thousands(now)),
            note = (most or 0) > 0 and now >= most and W.AT_CAP or nil, Tell = Person.Honor }
    end
    if many > 0 then
        its.facts[#its.facts + 1] = { icon = Art.KILLS, Tell = Kills,
            words = many == 1 and W.ONE_KILL or W.KILLS:format(ns.Thousands(many)) }
    end
    return its
end
function Person.Draw() block.Put(Person.Its()) end

-- The same for the half for dungeons and raids: his class on the medal with his level, his experience as long as there is a
-- level to come, and what his gear is worth.
function Person.Pve()
    local class, level = ns.Kit.Class(), ns.Kit.Level()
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
            Tell = function() return W.ITEM_LEVEL_TIP end }
    end
    return its
end

-- Its pieces, for the tests.
function Person.Parts() return { room = room, block = block } end
