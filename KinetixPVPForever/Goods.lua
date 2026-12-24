local _, ns = ...

-- All there is of PVP for his places, from the vendors of honor (Wares.lua), from the battlegrounds' quartermasters and the
-- arena (Rewards.lua): what each piece takes, and how much of that he has.

local Goods = {}
ns.Goods = Goods
local W, Game, Kit, Wares, Rewards = ns.W, ns.Game, ns.Kit, ns.Wares, ns.Rewards

------------------------------------------------------------------ what a piece takes

-- One part of it: { what (honor, marks, rank, standing, gold, item, quest, chest, level), need, have, enough, key (the
-- battleground's), id (an item's), word (a quest's name) }.
local function Part(what, need, have, its)
    local part = its or {}
    part.what, part.need, part.have = what, need, have or 0
    part.enough = part.have >= need
    return part
end

-- What honor is asked for: the honor, the marks of one battleground and the rank.
local function Asked(price)
    local takes, rank = {}, Game.Rank()
    if price.honor then takes[1] = Part("honor", price.honor, (Game.Honor())) end
    if price.marks then
        takes[#takes + 1] = Part("marks", price.many or 0, Game.Marks(Game.MARKS[price.marks]), { key = price.marks })
    end
    if price.rank then takes[#takes + 1] = Part("rank", price.rank, rank and rank.rank) end
    return takes
end

-- An epic one is made of the blue one and its seal, which honor buys. What no vendor of PVP has takes nothing he could count
-- (Paths.lua).
local function Bare(piece)
    if piece.from then return {} end
    if piece.blue then
        local sealed = Kit.Has(piece.seal)
        local takes = sealed and { Part("item", 1, 1, { id = piece.seal }) } or Asked(piece.price)
        table.insert(takes, 1, Part("item", 1, Kit.Has(piece.blue) and 1 or 0, { id = piece.blue }))
        return takes
    end
    if piece.price then return Asked(piece.price) end
    if piece.chest then return { Part("chest", 1) } end
    if piece.of then return { Part("item", piece.many, Game.Marks(piece.of), { id = piece.of }) } end
    local takes = {}
    if piece.standing then
        local now = Game.Reputation(piece.key)
        takes[1] = Part("standing", piece.standing, now and now.level, { key = piece.key })
    end
    if piece.quest then
        takes[#takes + 1] = Part("quest", 1, 0, { word = piece.quest })
    else
        local told = ns.char.prices[piece.id]
        local gold = told and told.gold and math.max(1, math.floor(told.gold / 10000 + 0.5)) or Kit.Gold(piece.id)
        if gold then takes[#takes + 1] = Part("gold", gold, Game.Gold()) end
    end
    return takes
end

-- The level a piece asks for, where he has not come so far.
function Goods.Level(level)
    local his = Kit.Level()
    return level and his > 0 and his < level and Part("level", level, his) or nil
end

-- All that a piece takes, as things stand now.
function Goods.Takes(piece)
    local takes = Bare(piece)
    takes[#takes + 1] = Goods.Level(piece.level or Kit.Needs(piece.id))
    return takes
end

-- The same until it is his, each thing once: what an epic one's blue one takes with it, as long as he has not got that.
local MOST = { rank = true, level = true, standing = true }
function Goods.Whole(piece)
    local whole, by = {}, {}
    local function Add(takes)
        for _, part in ipairs(takes) do
            local key = part.what .. (part.key or part.id or "")
            local its = by[key]
            if its then
                its.need = MOST[part.what] and math.max(its.need, part.need) or its.need + part.need
                its.enough = its.have >= its.need
            elseif not (piece.blue and part.what == "item") then
                by[key], whole[#whole + 1] = part, part
            end
        end
    end
    if piece.blue and not Kit.Has(piece.blue) then Add(Asked(piece.first)) end
    Add(Goods.Takes(piece))
    return whole
end

-- What stands in the place of that for an epic one whose rare one and seal he has: that he can buy it.
Goods.ALL = { { what = "all", enough = true, say = W.CAN_NOW } }

-- Whether he has all of that, and not the piece itself.
function Goods.Ready(piece)
    if piece.mine or piece.from then return false end
    for _, part in ipairs(Goods.Takes(piece)) do
        if not part.enough then return false end
    end
    return true
end

------------------------------------------------------------------ what there is

-- One of a set's: the blue one, or the epic one (key) made of that, which is gone then.
function Goods.Piece(its, key)
    if key == "blue" then
        local mine = Kit.Has(its.blue) or Kit.Has(its.epic)
        return { id = its.blue, price = its.price, level = Wares.LEVELS.blue, mine = mine }
    end
    return { id = its.epic, blue = its.blue, seal = its.seal, price = its.more, first = its.price, level = Wares.LEVELS.epic,
        mine = Kit.Has(its.epic) }
end

-- All there is of PVP for a class, with the set of one role: each piece with what it takes, whether it is his, where it
-- comes from (key: "blue" and "epic", the sets; "rest", what else honor buys; "rank", the weapons of the last rank; a
-- battleground's; "arena"), and who sells it, and where.
function Goods.All(class, set)
    local all = {}
    local function Add(its, key, seller, place)
        its.key, its.seller, its.place, all[#all + 1] = key, seller, place, its
    end
    for _, key in ipairs({ "blue", "epic" }) do
        for _, its in ipairs(set or ns.EMPTY) do Add(Goods.Piece(its, key), key, Wares.Seller(its.slot)) end
    end
    for _, sold in ipairs({ { "rest", Wares.Others() }, { "rank", Wares.Arms(class) } }) do
        for _, its in ipairs(sold[2]) do
            for _, id in ipairs(its.ids) do
                local one = { id = id, price = its.price, level = its.level, mine = Kit.Has(id) }
                Add(one, sold[1], Wares.Seller(Kit.Place(id)))
            end
        end
    end
    local function Earned(key, pieces)
        for _, its in ipairs(pieces) do
            its.mine = Kit.Has(its.id)
            Add(its, key, Rewards.Seller(key))
        end
    end
    for _, key in ipairs(Game.FIELDS) do Earned(key, Rewards.Of(key, class)) end
    Earned("arena", Rewards.Arena())
    return all
end

-- The piece of a number, of those there are for his class, whatever his role; nil for any other.
function Goods.Find(id)
    local class = Kit.Class()
    local sets = class and Wares.Sets(class) or ns.EMPTY
    for i = 1, math.max(1, #sets) do
        for _, its in ipairs(class and Goods.All(class, sets[i]) or ns.EMPTY) do
            if its.id == id then return its end
        end
    end
end

------------------------------------------------------------------ what a rank lets him buy

-- Of some weapons of one kind the one most like what he holds, a sword for a sword; else the first.
local HELD = { onehand = 16, twohand = 16, offhand = 17, ranged = 18 }
local function Like(kind, ids)
    local worn = Kit.Worn(HELD[kind])
    for _, id in ipairs(ids) do
        if worn and Kit.Sort(id) == Kit.Sort(worn) then return id end
    end
    return ids[1]
end

-- What honor buys him from a rank on: the pieces of his set made epic by what that rank sells, what else there is for all,
-- and of the weapons one of each kind, first the one for the hands as he uses them now. Each as Goods.At has them, and kind,
-- the place it goes in ("legs") or what weapon it is ("twohand"). And how many weapons that rank has in all; nil for none.
function Goods.Unlocks(rank)
    local set, _, class = Wares.Mine()
    local list, many = {}, 0
    for _, its in ipairs(set or ns.EMPTY) do
        if its.more.rank == rank then
            list[#list + 1] = Goods.Piece(its, "epic")
            list[#list].kind = its.slot
        end
    end
    local function Add(at, its, id)
        table.insert(list, at, { id = id, price = its.price, level = its.level, mine = Kit.Has(id), kind = its.kind })
    end
    for _, its in ipairs(Wares.Others()) do
        if its.price.rank == rank then Add(#list + 1, its, its.ids[1]) end
    end
    for _, its in ipairs(class and Wares.Arms(class) or ns.EMPTY) do
        if its.price.rank == rank then
            many = many + #its.ids
            Add(its.kind == "twohand" and Kit.BothHands() and 1 or #list + 1, its, Like(its.kind, its.ids))
        end
    end
    return list, many > 0 and many or nil
end

------------------------------------------------------------------ what a tooltip tells of it

local function Of(part) return W.OF:format(ns.Thousands(part.have), ns.Thousands(part.need)) end

-- How well they think of him at a battleground, and how far he is into that: "Honored, 6,000 of 12,000"; nil where he has no
-- standing there.
function Goods.Standing(key)
    local now = Game.Reputation(key)
    if not now then return nil end
    local word = now.word or ""
    return now.of > 0 and W.STANDS:format(word, Of({ have = now.have, need = now.of })) or word
end

-- Under the game's own tooltip of a piece, which has the level it asks for: how much he has of each thing it takes until it
-- is his, and who sells it, and where; or with whom else it is to be had. goal: it is what he is after.
function Goods.Tell(piece, seller, place, goal)
    local lines = { item = piece.id }
    local function Add(one, other) lines[#lines + 1] = other and { one, other } or one end
    if piece.mine then return lines end
    Add(" ")
    if goal then Add(W.YOUR_GOAL) end
    if piece.blue then Add(W.TAKES) end
    for _, part in ipairs(Goods.Whole(piece)) do
        if part.what == "honor" then Add(W.HONOR, Of(part))
        elseif part.what == "marks" then Add(W.MARKS_OF:format(Game.FieldName(part.key) or ""), Of(part))
        elseif part.what == "rank" then Add(W.A_RANK, Of(part))
        elseif part.what == "standing" and Goods.Standing(part.key) then
            Add(Game.FieldName(part.key) or "", Goods.Standing(part.key))
        elseif part.what == "quest" then Add(W.QUEST, part.word)
        elseif part.what == "gold" then
            Add(W.GOLD, W.OF:format(ns.Thousands(part.have), ns.Look.Gold(part.need * 10000)))
        elseif part.what == "item" and part.need > 1 then Add(Kit.ItemName(part.id) or "", Of(part))
        end
    end
    if piece.from then
        for _, line in ipairs(ns.Paths.Tell(piece)) do Add(line[1], line[2]) end
    elseif seller or piece.seller then
        Add(seller or piece.seller, place or piece.place)
    end
    return lines
end
